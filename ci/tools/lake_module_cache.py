#!/usr/bin/env python3
"""Reuse only Lake facets of unchanged modules in the reviewed, dependency-free project."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import zipfile

from ci.tools import lean_cache_anchor as anchor
from ci.tools import lean_check as checker

# Adding a target, external package, custom option or different compiler needs review.
PINS = {
    "lakefile.toml": "5308c06caf58f500770ca776fd62b6ac142ea0d38349106d7117978845bfb15b",
    "lake-manifest.json": "b2580bb8ff2fc5c3c58030af774c1be837ca042b0388a9bb95bcddca505bc291",
    "lean-toolchain": "ca5f1f601d34c49079e38d7e7041eb0f2a9c227fbc1df0f404820069a052330c",
}
TOOLCHAIN = "7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d"
MODULE = re.compile(r"(grammar|claims|premises|profiles)(/[A-Za-z_][A-Za-z_0-9]*)+")
MAX_MODULES = 2048
MAX_FILE = 128 << 20
MAX_ARCHIVE = 1 << 30
MAX_EXPANDED = 3 << 30


def plain(root, rel):
    path = root / rel
    if path.resolve(strict=True) != path or not path.is_file():
        raise ValueError("expected a regular file under the project")
    return path


def keys(root):
    if os.path.lexists(root / "lakefile.lean"):
        raise ValueError("alternate configuration")
    for rel, expected in PINS.items():
        p = plain(root, rel)
        if p.stat().st_size > 8192 or hashlib.sha256(p.read_bytes()).hexdigest() != expected:
            raise ValueError("different project configuration")
    # Called on a fresh checkout, before a program of the tree runs.
    names = subprocess.check_output(["git", "-C", str(root), "ls-files", "-z", "--", "*.lean"]).decode().split("\0")[:-1]
    if not 0 < len(names) <= MAX_MODULES:
        raise ValueError("source count outside bound")
    source, imports = {}, {}
    pack_proof = re.compile(r"packs/[a-z][a-z0-9]*(?:-[a-z0-9]+)*/[a-z][a-z0-9]*(?:-[a-z0-9]+)*\.oppack/Proof\.lean")
    for name in names:
        if pack_proof.fullmatch(name):
            # Pack proofs live outside Lake's roots and are staged into claims/OppackSources at check time.
            plain(root, name)
            plain(root, str(Path(name).with_name("OPPACK.json")))
            continue
        mod = name.removesuffix(".lean")
        if not MODULE.fullmatch(mod):
            raise ValueError("module outside the declared roots")
        file = plain(root, name)
        if file.stat().st_size > MAX_FILE:
            raise ValueError("source exceeds bound")
        raw = file.read_bytes()
        txt = raw.decode()
        code, err = checker.read_lean(txt)
        mods, problems = checker.header_imports(txt, code)
        tokens = checker.token_hits({"code": code, "raw": txt, "code_and_strings": checker.read_lean(txt, True)[0]},
                                    name.startswith("premises/"))
        if err or problems or tokens:
            raise ValueError("source outside the gate reader")
        imports[mod] = [m.replace(".", "/") for m in mods if m != "Init" and not m.startswith("Init.")]
        source[mod] = hashlib.sha256(raw).hexdigest()
    context = [TOOLCHAIN, list(PINS.values()), checker.SELF_SHA, hashlib.sha256(Path(__file__).read_bytes()).hexdigest()]
    result = {}

    def visit(mod, active):
        if mod in result:
            return result[mod]
        if mod in active or mod not in source:
            raise ValueError("cyclic or external import")
        deps = sorted((d, visit(d, active | {mod})) for d in imports[mod])
        result[mod] = hashlib.sha256(json.dumps([context, mod, source[mod], deps]).encode()).hexdigest()
        return result[mod]
    for mod in source:
        visit(mod, set())
    return result


def facets(mod):
    # Omit setup.json: it contains absolute import paths. Lake regenerates local setup data.
    return (["lib/lean/" + mod + ext for ext in (".olean", ".olean.hash", ".ilean", ".ilean.hash", ".trace")] +
            ["ir/" + mod + ext for ext in (".c", ".c.hash")])


def publish(root, index, output):
    build = root / ".lake/build"
    total = 0
    output.mkdir()
    for mod in sorted(index):
        for rel in facets(mod):
            src = plain(build, rel)
            size = src.stat().st_size
            total += size
            if size > MAX_FILE or total > MAX_EXPANDED:
                raise ValueError("artifact exceeds bound")
            dst = output / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            # Same runner temp/workspace can be on different filesystems.
            shutil.copyfile(src, dst)
    (output / "index.json").write_text(json.dumps(index, sort_keys=True))


def restore(root, current, file, expected):
    if os.path.lexists(root / ".lake"):
        raise ValueError("existing Lake state")
    file.seek(0)
    if "sha256:" + hashlib.file_digest(file, "sha256").hexdigest() != expected:
        raise ValueError("archive differs from the service digest")
    file.seek(0)
    with zipfile.ZipFile(file) as archive:
        info = archive.infolist()
        if len(info) > 8 * MAX_MODULES + 1 or sum(i.file_size for i in info) > MAX_EXPANDED:
            raise ValueError("archive size outside bound")
        names = set()
        for i in info:
            # The upload action may include explicit directories. Never extract those.
            if i.filename.startswith("/") or ".." in i.filename.split("/") or "\\" in i.filename:
                raise ValueError("invalid member path")
            kind = stat.S_IFMT(i.external_attr >> 16)
            if i.filename in names or i.file_size > MAX_FILE or kind not in (0, stat.S_IFREG, stat.S_IFDIR):
                raise ValueError("unexpected archive entry")
            names.add(i.filename)
        if archive.getinfo("index.json").file_size > (1 << 20):
            raise ValueError("oversize index")
        index = json.loads(archive.read("index.json"))
        if not isinstance(index, dict) or len(index) > MAX_MODULES or not all(MODULE.fullmatch(m) and
                  isinstance(k, str) and re.fullmatch(r"[0-9a-f]{64}", k) for m, k in index.items()):
            raise ValueError("invalid index")
        expected_files = {"index.json"} | {f for m in index for f in facets(m)}
        if {i.filename for i in info if not i.is_dir()} != expected_files:
            raise ValueError("incomplete or unexpected facet")
        matching = [m for m in current if current[m] == index.get(m)]
        with tempfile.TemporaryDirectory(dir=root) as temp:
            stage = Path(temp) / ".lake"
            (stage / "build").mkdir(parents=True)
            for m in matching:
                for rel in facets(m):
                    dest = stage / "build" / rel
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    with archive.open(rel) as src, dest.open("xb") as out:
                        shutil.copyfileobj(src, out, 1 << 20)
            if matching:
                stage.rename(root / ".lake")
    return len(matching)


def download(root, index):
    identity = anchor.main_artifact(os.environ["GITHUB_REPOSITORY"], "build.yml", "lake-module-build", MAX_ARCHIVE)
    if identity is None:
        return 0
    url, digest = identity
    with anchor.open_download(url) as stream, tempfile.TemporaryFile() as buf:
        while chunk := stream.read(1 << 20):
            if buf.tell() + len(chunk) > MAX_ARCHIVE:
                raise ValueError("download exceeds bound")
            buf.write(chunk)
        return restore(root, index, buf, digest)


def main():
    cmd, repo, snapshot = sys.argv[1:4]
    root = Path(repo).resolve()
    path = Path(snapshot)
    try:
        if cmd == "prepare":
            if os.path.lexists(root / ".lake"):
                raise ValueError("existing Lake state")
            index = keys(root)
            path.write_text(json.dumps(index, sort_keys=True))
            print("Verified Lake modules restored:", download(root, index))
        elif cmd == "publish":
            original = json.loads(path.read_bytes())
            if original != keys(root):
                raise ValueError("source changed during the build")
            publish(root, original, Path(sys.argv[4]))
        else:
            raise ValueError("unknown command")
    except (OSError, KeyError, ValueError, TypeError, RecursionError, RuntimeError, subprocess.SubprocessError,
            zipfile.BadZipFile) as exc:
        print("Lake module cache unavailable (%s)" % type(exc).__name__, file=sys.stderr)
        # A partial publication must never be uploaded.
        return 1 if cmd == "publish" else 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
