#!/usr/bin/env python3
"""Move published root spec ledgers to bounded segments without changing their rows or witness bases.

python3 -I -B tools/spec_shard_pack.py --repo . --group kernel_pysyn [--check]
Existing segments are immutable. A retry after an interrupted migration verifies the published
prefix before clearing the original. New root records can be appended in further segments.
"""
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import tempfile

LIMIT = 4 * 1024 * 1024
NAMES = ("ROWS.json", "REPLACED.json", "SUPERSEDED.json")
WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}")


def unique_keys(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("duplicate JSON object key")
    return obj


def read_records(path, limit=None):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"{path}: expected a regular ledger")
    with path.open("rb") as stream:
        raw = stream.read() if limit is None else stream.read(limit)
    if limit is not None and len(raw) >= limit:
        raise ValueError(f"{path}: must be smaller than {limit} bytes")
    rows = json.loads(raw.decode("utf-8"), object_pairs_hook=unique_keys)
    if not isinstance(rows, list):
        raise ValueError(f"{path}: expected a list")
    return rows, raw


def row_id(name, entry):
    row = entry if name == "ROWS.json" else entry.get("row") if isinstance(entry, dict) else None
    if not isinstance(row, dict) or not isinstance(row.get("id"), str):
        raise ValueError(f"{name}: expected a row with a text id")
    key = row["id"].replace("/", "--")
    if not WORD.fullmatch(key):
        raise ValueError(f"{name}: invalid row id {row['id']!r}")
    return key.lower()


def encoded(entry):
    return json.dumps(entry, sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False).encode("utf-8")


def ledger_bytes(entries):
    return b"[\n" + b",\n".join(entries) + b"\n]\n" if entries else b"[]\n"


def partition(records, limit):
    """Greedy partition in input order. The two mandatory empty ledgers together occupy six bytes."""
    parts = {}
    size = 6
    for name in NAMES:
        for entry in records.get(name, []):
            value = encoded(entry)
            extra = len(value) + 2 + (3 if name == "SUPERSEDED.json" and name not in parts else 0)
            if size + extra >= limit:
                if parts:
                    yield {n: ledger_bytes(parts.get(n, [])) for n in NAMES if n != "SUPERSEDED.json" or n in parts}
                parts = {}
                size = 6
                extra = len(value) + 2 + (3 if name == "SUPERSEDED.json" else 0)
                if size + extra >= limit:
                    raise ValueError(f"{name}: row {row_id(name, entry)!r} cannot fit in a {limit}-byte segment")
            parts.setdefault(name, []).append(value)
            size += extra
    if parts:
        yield {n: ledger_bytes(parts.get(n, [])) for n in NAMES if n != "SUPERSEDED.json" or n in parts}


def plain_dir(path, optional=False):
    if path.is_symlink() or (not path.is_dir() and (not optional or path.exists())):
        raise ValueError(f"{path}: expected a directory reached without a link")


def migrate(repo, group, check=False, limit=LIMIT):
    if not 6 < limit <= LIMIT or not isinstance(group, str) or not WORD.fullmatch(group) or len(group) > 58:
        raise ValueError("invalid group or segment byte budget")
    spec = repo / "ci" / "spec"
    root = spec / group
    legacy = spec / "shards" / "legacy"
    for folder in (repo, repo / "ci", spec, root):
        plain_dir(folder)
    for folder in (legacy.parent, legacy):
        plain_dir(folder, optional=True)
    table = spec / "TOOLS.json"
    if table.is_symlink():
        raise ValueError("TOOLS.json: symlink refused")
    if group in ("shards", "meta") or (table.exists() and group in json.loads(table.read_bytes()).get("other_row_kinds", {})):
        raise ValueError("this directory is not a spec-run row group")
    fd = os.open(root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        fcntl.flock(fd, fcntl.LOCK_SH if check else fcntl.LOCK_EX)
        return migrate_locked(repo, root, legacy, check, limit)
    finally:
        os.close(fd)


def migrate_locked(repo, root, legacy, check, limit):
    group = root.name
    if any(p.name.lower().startswith("replaced") and p.suffix.lower() == ".json" and p.name != "REPLACED.json"
           for p in root.iterdir()):
        raise ValueError(f"{group}: a split replacement ledger retains its published file positions")
    docs, original = {}, {}
    for name in NAMES:
        p = root / name
        if name == "ROWS.json" or p.exists() or p.is_symlink():
            docs[name], original[name] = read_records(p)

    # A continued migration can see both the verified shard prefix and its original still at the root.
    previous = {n: [] for n in NAMES}
    seen = {}
    pattern = re.compile(re.escape(group) + r"--([0-9]{4,})")
    segments = []
    if legacy.exists():
        segments = sorted((p for p in legacy.iterdir() if pattern.fullmatch(p.name)),
                          key=lambda p: int(p.name.rsplit("--", 1)[1]))
    for index, folder in enumerate(segments, 1):
        if folder.name != f"{group}--{index:04d}":
            raise ValueError(f"{group}: nonconsecutive migration segments")
        plain_dir(folder)
        actual = {p.name for p in folder.iterdir()}
        if not set(NAMES[:2]) <= actual <= set(NAMES):
            raise ValueError(f"{folder}: unexpected segment members")
        used = 0
        for name in NAMES:
            if name not in actual:
                continue
            entries, raw = read_records(folder / name, limit - used)
            if raw != ledger_bytes([encoded(entry) for entry in entries]):
                raise ValueError(f"{folder}/{name}: noncanonical migration ledger")
            used += len(raw)
            for entry in entries:
                key = row_id(name, entry)
                if key in seen:
                    raise ValueError(f"duplicate row id {key}")
                seen[key] = (name, hashlib.sha256(encoded(entry)).digest())
                previous[name].append(key)

    delta = {}
    root_seen = set()
    for name, entries in docs.items():
        overlaps = []
        extra = []
        for entry in entries:
            key = row_id(name, entry)
            if key in root_seen:
                raise ValueError(f"duplicate root row id {key}")
            root_seen.add(key)
            if key in seen:
                if extra or seen[key] != (name, hashlib.sha256(encoded(entry)).digest()):
                    raise ValueError(f"{name}: retained segment differs at {key}")
                overlaps.append(key)
            else:
                extra.append(entry)
        if overlaps and overlaps != previous[name][-len(overlaps):]:
            raise ValueError(f"{name}: inconsistent partial migration")
        delta[name] = extra

    proposed = list(partition(delta, limit))
    anchors = [name for name, data in original.items() if data != b"[]\n"]
    report = {"group": group, "segments": len(segments) + len(proposed),
              "records": {n: len(previous[n]) + len(delta.get(n, [])) for n in NAMES},
              "pending": bool(anchors)}
    if check or not report["pending"]:
        return report
    with tempfile.TemporaryDirectory(prefix=".spec-shard-", dir=repo) as scratch:
        scratch = Path(scratch)
        next_dirs = []
        for i, files in enumerate(proposed, len(segments) + 1):
            stage = scratch / f"{group}--{i:04d}"
            if not WORD.fullmatch(stage.name):
                raise ValueError(f"{group}: segment name is too long")
            stage.mkdir()
            for n, data in files.items():
                (stage / n).write_bytes(data)
            next_dirs.append(stage)
        if any((root / n).read_bytes() != data for n, data in original.items()):
            raise ValueError("source ledger changed during migration")
        legacy.mkdir(parents=True, exist_ok=True)
        for stage in next_dirs:
            target = legacy / stage.name
            if target.exists() or target.is_symlink():
                raise ValueError(f"{target}: already exists")
            stage.rename(target)
        for n in anchors:
            empty = scratch / n
            empty.write_bytes(b"[]\n")
            empty.replace(root / n)
    report["pending"] = False
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path("."))
    parser.add_argument("--group", required=True)
    parser.add_argument("--check", action="store_true", help="verify fully migrated; exit 1 when root rows still need migration")
    args = parser.parse_args()
    try:
        report = migrate(args.repo.absolute(), args.group, args.check)
    except (OSError, ValueError, RecursionError) as exc:
        print(f"spec shard: {exc}", file=sys.stderr)
        return 2
    print(json.dumps(report, sort_keys=True))
    return int(report["pending"])


if __name__ == "__main__":
    sys.exit(main())
