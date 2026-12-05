"""Copy pinned source archives from a read-only host store into a fresh job.

The store names each archive by SHA-256. Cargo.lock pins registry sources;
build outputs and compiler caches have no such pin. Read no cache metadata.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import stat
import sys
import tarfile
import tempfile
from pathlib import Path


def verified_copy(store, digest, dst):
    if not isinstance(digest, str) or not re.fullmatch(r"[0-9a-f]{64}", digest):
        raise ValueError("invalid pinned SHA-256")
    flags = os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK
    with os.fdopen(os.open(store / digest, flags), "rb") as src:
        mode = os.fstat(src.fileno()).st_mode
        if not stat.S_ISREG(mode) or mode & 0o222:
            raise ValueError("archive must be a read-only regular file")
        h = hashlib.sha256()
        with dst.open("xb") as out:
            while chunk := src.read(1024 * 1024):
                h.update(chunk)
                out.write(chunk)
        if h.hexdigest() != digest:
            raise ValueError("archive differs from pinned SHA-256")


def unpack_crate(archive, vendor, package, digest):
    """Materialize a Cargo directory source from exactly the verified crate."""
    crate = vendor / package
    crate.mkdir()
    sums = {}
    with tarfile.open(archive, "r:gz") as src:
        for item in src:
            parts = item.name.split("/")
            if (parts[0] != package or any(s in ("", ".", "..") for s in parts)
                    or "\\" in item.name or not (item.isdir() or item.isreg())):
                raise ValueError("unexpected crate member")
            rel = "/".join(parts[1:])
            if not rel:
                if item.isdir():
                    continue
                raise ValueError("crate root must be a directory")
            dest = crate / rel
            if item.isdir():
                dest.mkdir(parents=True, exist_ok=True)
                continue
            if rel == ".cargo-checksum.json":
                raise ValueError("unexpected checksum manifest in crate")
            dest.parent.mkdir(parents=True, exist_ok=True)
            with src.extractfile(item) as source, dest.open("xb") as out:
                shutil.copyfileobj(source, out)
            if item.mode & 0o111:
                dest.chmod(0o755)
            with dest.open("rb") as f:
                sums[rel] = hashlib.file_digest(f, "sha256").hexdigest()
    (crate / ".cargo-checksum.json").write_text(
        json.dumps({"files": sums, "package": digest}, sort_keys=True), encoding="utf-8")


def prepare(kind, pin, store, output):
    if os.path.lexists(output):
        raise ValueError("destination must be fresh")
    with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
        work = Path(tmp)
        data = work / "data"
        if kind == "lean":
            digest = json.loads(pin.read_bytes())["sha256"]
            verified_copy(store, digest, data)
        else:
            import tomllib
            data.mkdir()
            with pin.open("rb") as f:
                packages = tomllib.load(f)["package"]
            for row in packages:
                if "source" not in row:
                    continue
                if row["source"] != "registry+https://github.com/rust-lang/crates.io-index":
                    raise ValueError("unsupported registry source")
                name, version = row["name"], row["version"]
                if not re.fullmatch(r"[a-zA-Z0-9_-]+", name) or not re.fullmatch(r"[0-9][0-9a-zA-Z.+-]*", version):
                    raise ValueError("invalid crate name or version")
                archive = work / "archive"
                verified_copy(store, row["checksum"], archive)
                unpack_crate(archive, data, f"{name}-{version}", row["checksum"])
                archive.unlink()
        data.rename(output)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("kind", choices=("lean", "cargo"))
    ap.add_argument("pin", type=Path)
    ap.add_argument("store", type=Path)
    ap.add_argument("output", type=Path)
    args = ap.parse_args()
    try:
        prepare(args.kind, args.pin, args.store, args.output)
    except (ValueError, KeyError, TypeError, OSError, tarfile.TarError, EOFError) as exc:
        print(f"host archive miss: {exc}", file=sys.stderr)
        return 1
    print(f"verified {args.kind} source from its pinned SHA-256")
    return 0


if __name__ == "__main__":
    sys.exit(main())
