#!/usr/bin/env python3
"""Index pack and spec-row manifests without writing a repository file.

Print the derived index to stdout. To verify a saved copy byte for byte, use
--check FILE. An empty registry is valid. Index digests bind the manifest
bytes; the pack compiler and spec runner judge their contents independently.

packs/<id>/pack.json carries {"id":"<id>"} and may add pack-specific keys.
Native packs/<profile>/<id>.oppack/OPPACK.json carries its profile and pack_id.
A ci/spec/groups/<owner>.json contains {"group":"<fixture-group>","rows":[...]}.
The native runner reads those rows with that group's BASES, even when there
is no legacy ROWS.json. Contributors can add rows to the same fixture group
under distinct owner filenames.
"""

import argparse
import hashlib
import json
import re
import stat
import sys
from pathlib import Path

LABEL = re.compile(r"[a-z0-9][a-z0-9_-]{0,95}")
ROW = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}")


def directory(path):
    try:
        mode = path.lstat().st_mode
    except FileNotFoundError:
        return False
    if not stat.S_ISDIR(mode):
        raise ValueError(f"{path}: expected a directory without symlinks")
    return True


def checked_path(path):
    path = Path(path).absolute()
    if ".." in path.parts:
        raise ValueError("parent traversal in discovery input")
    for parent in reversed(path.parents):
        directory(parent)
    return path


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"repeated JSON field {key!r}")
        result[key] = value
    return result


def read_file(path):
    info = path.lstat()
    if not stat.S_ISREG(info.st_mode) or info.st_size >= 16 * 1024 * 1024:
        raise ValueError(f"{path}: expected a regular file below 16 MiB")
    return path.read_bytes()


def manifest(path):
    raw = read_file(path)
    try:
        value = json.loads(raw.decode("utf-8"), object_pairs_hook=unique_keys,
                           parse_constant=invalid_number)
    except ValueError as error:
        raise ValueError(f"{path}: {error}") from error
    if not isinstance(value, dict):
        raise ValueError(f"{path}: expected an object")
    return value, hashlib.sha256(raw).hexdigest()


def invalid_number(value):
    raise ValueError(f"invalid JSON number {value}")


def group_fragments(spec):
    folder = checked_path(spec / "groups")
    seen = set()
    if directory(folder):
        for path in sorted(folder.iterdir()):
            if path.suffix != ".json":
                continue
            if not LABEL.fullmatch(path.stem):
                raise ValueError(f"{path}: invalid group manifest name")
            doc, digest = manifest(path)
            group, rows = doc.get("group"), doc.get("rows")
            if (set(doc) != {"group", "rows"} or not isinstance(group, str)
                    or not LABEL.fullmatch(group) or group == "groups"
                    or not isinstance(rows, list) or not rows):
                raise ValueError(f"{path}: expected a fixture group and a nonempty row list")
            for row in rows:
                rid = row.get("id") if isinstance(row, dict) else None
                name = rid.replace("/", "--") if isinstance(rid, str) else ""
                if not ROW.fullmatch(name) or name.lower() in seen:
                    raise ValueError(f"{path}: invalid or repeated row id {rid!r}")
                seen.add(name.lower())
            yield path, group, rows, digest


def packs(root):
    folder = root / "packs"
    if not directory(folder):
        return
    for owner in sorted(folder.iterdir()):
        mode = owner.lstat().st_mode
        if stat.S_ISREG(mode):
            continue
        if not stat.S_ISDIR(mode) or not LABEL.fullmatch(owner.name):
            raise ValueError(f"{owner}: expected a lower-case pack directory")

        flat = owner / "pack.json"
        try:
            doc, digest = manifest(flat)
        except FileNotFoundError:
            pass
        else:
            if doc.get("id") != owner.name:
                raise ValueError(f"{flat}: id must match its folder")
            yield flat, owner.name, digest
        for item in sorted(owner.iterdir()):
            if item.suffix != ".oppack":
                continue
            if not LABEL.fullmatch(item.stem) or not directory(item):
                raise ValueError(f"{item}: invalid pack directory")
            path = item / "OPPACK.json"
            doc, digest = manifest(path)
            if (doc.get("schema") != "assure-core.oppack/v1" or doc.get("pack_id") != item.stem
                    or doc.get("profile") != owner.name):
                raise ValueError(f"{path}: native pack identity disagrees with its directory")
            yield path, f"{owner.name}/{item.stem}", digest


def index(root):
    root = checked_path(root)
    if not directory(root):
        raise ValueError(f"{root}: missing repository root")
    pack_index = [{"path": str(path.relative_to(root)), "id": key, "sha256": digest}
                  for path, key, digest in packs(root)]
    pack_index.sort(key=lambda entry: entry["path"])
    groups = [{"path": str(path.relative_to(root)), "group": group, "rows": [row["id"] for row in rows],
               "sha256": digest} for path, group, rows, digest in group_fragments(root / "ci/spec")]
    return {"schema": "openpremise.dropin-index/v1", "packs": pack_index, "groups": groups}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", type=Path, default=Path("."))
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", "--verify", dest="check", type=Path, metavar="FILE")
    mode.add_argument("--group-fragments", type=Path, metavar="SPEC", help=argparse.SUPPRESS)
    args = parser.parse_args()
    if args.group_fragments is not None:
        try:
            fragments = [[str(path), group, rows] for path, group, rows, _digest in group_fragments(args.group_fragments)]
        except (OSError, ValueError) as error:
            parser.exit(1, f"{error}\n")
        json.dump(fragments, sys.stdout, separators=(",", ":"))
        sys.stdout.write("\n")
        return
    try:
        data = (json.dumps(index(args.root), indent=2, sort_keys=True) + "\n").encode("utf-8")
        if args.check is None:
            sys.stdout.buffer.write(data)
        elif read_file(checked_path(args.check)) != data:
            raise ValueError(f"{args.check}: stale index")
    except (OSError, ValueError) as error:
        parser.exit(1, f"discover_dropins: {error}\n")


if __name__ == "__main__":
    main()
