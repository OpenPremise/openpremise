#!/usr/bin/env python3
"""Write a truthful looked-at record (assure-core.looked/v1) from a repository checkout.

    python3.14 -I -B tools/looked_record.py --repo DIR --declaration DECL.json --out LOOKED.json [--snapshot SNAP.json]

Places follow kernel/src/claims.rs (`RESERVED_PLACES`, `PLACE_KINDS`, `CONTAINER_KINDS`):
  - "." (repository top): the seven PLACE_KINDS directly inside DIR, nothing deeper;
  - each entry of declaration.app_roots (trimmed of leading and trailing "/"; "" and "." collapse to ".",
    duplicates kept once, reserved places "**" and "app roots, not handed" refused exit 2): the seven
    PLACE_KINDS directly inside that folder, nothing deeper;
  - "**" (every depth of DIR): the three CONTAINER_KINDS ("Dockerfile", "Dockerfile.*", "Containerfile"),
    where "Dockerfile.*" covers both Dockerfile.<x> and <x>.Dockerfile (kernel/src/pysyn/interpreter_files.rs).

A record describes this inspection. A missing or non-directory checkout or app root is uninspected.
With --snapshot a listed path and a missing checkout entry disagree, including capped
snapshot entries. A present entry must be readable and carry a string content_b64
in the snapshot to count as sent. This tool does not compare their bytes.

Stdlib only; never executes input code; never writes --out on exit 2.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import stat
import sys
from pathlib import Path

LOOKED_SCHEMA = "assure-core.looked/v1"
TOP = "."
RESERVED_PLACE = "**"
ROOTS_NOT_HANDED = "app roots, not handed"
RESERVED_REASONS = {
    RESERVED_PLACE: 'the app root "**" is refused: "**" is reserved for every depth of the repository and cannot name an app root',
    ROOTS_NOT_HANDED: 'the app root "app roots, not handed" is refused: it is reserved for the app roots where none is handed and cannot name an app root',
}
PLACE_KINDS = (
    ".python-version",
    "runtime.txt",
    ".tool-versions",
    "Pipfile",
    "pyproject.toml",
    "setup.cfg",
    "setup.py",
)
CONTAINER_KINDS = (
    "Dockerfile",
    "Dockerfile.*",
    "Containerfile",
)
SENTENCE_MAX_BYTES = 1024


class Refusal(Exception):
    pass


def is_sentence(s: str) -> bool:
    try:
        b = s.encode("utf-8")
    except UnicodeEncodeError:
        return False
    if not (0 < len(b) <= SENTENCE_MAX_BYTES):
        return False
    if not all(0x20 <= c <= 0x7E for c in b):
        return False
    return any(c != 0x20 for c in b)


def container_kind(name: str) -> str | None:
    if name == "Dockerfile":
        return "Dockerfile"
    if name == "Containerfile":
        return "Containerfile"
    if (name.startswith("Dockerfile.") and len(name) > len("Dockerfile.")) or (
        name.endswith(".Dockerfile") and len(name) > len(".Dockerfile")
    ):
        return "Dockerfile.*"
    return None


def is_valid_utf8(s: str) -> bool:
    try:
        s.encode("utf-8")
        return True
    except UnicodeEncodeError:
        return False


def observed_container_kind(name: str) -> str | None:
    if not is_valid_utf8(name) and name.startswith("Dockerfile"):
        return "Dockerfile.*"
    return container_kind(name)


def parse_places(decl: object) -> list[str]:
    if not isinstance(decl, dict):
        raise Refusal("declaration is not a JSON object")
    raw_roots = decl.get("app_roots")
    if raw_roots is None:
        roots_list: list = []
    elif isinstance(raw_roots, list):
        roots_list = raw_roots
    else:
        raise Refusal("declaration app_roots must be a list of strings")

    places = [TOP]
    for item in roots_list:
        if not isinstance(item, str):
            raise Refusal("declaration app_roots contains a non-string entry")
        trimmed = item.strip("/")
        if trimmed in RESERVED_REASONS:
            raise Refusal(RESERVED_REASONS[trimmed])
        place = TOP if trimmed in ("", TOP) else trimmed
        if not is_sentence(place):
            raise Refusal(f"app root is not a valid place text: {item!r}")
        if "\\" in place or "\x00" in place:
            raise Refusal(f"app root carries a disallowed path separator: {item!r}")
        parts = place.split("/")
        if place != TOP and any(part in ("", ".", "..") for part in parts):
            raise Refusal(f"app root carries an invalid path segment: {item!r}")
        if place not in places:
            places.append(place)
    return places


def load_snapshot_files(snap_path: Path) -> tuple[dict[str, bool], frozenset[tuple[int, str]]]:
    try:
        raw = snap_path.read_text(encoding="utf-8")
        doc = json.loads(raw)
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as e:
        raise Refusal(f"snapshot cannot be read: {e}") from None
    if not isinstance(doc, dict) or not isinstance(doc.get("files"), dict):
        raise Refusal("snapshot is not a valid snapshot document")
    anonymous = doc.get("files_path_form", [])
    if not isinstance(anonymous, list):
        raise Refusal("snapshot files_path_form is not a list")
    observations = set()
    for row in anonymous:
        count = row.get("path_byte_count") if isinstance(row, dict) else None
        digest = row.get("path_sha256") if isinstance(row, dict) else None
        if (type(count) is not int or count <= 0 or not isinstance(digest, str) or len(digest) != 64
                or any(c not in "0123456789abcdef" for c in digest) or (count, digest) in observations):
            raise Refusal("invalid anonymous pathname observation")
        observations.add((count, digest))
    return {path: isinstance(entry, dict) and isinstance(entry.get("content_b64"), str)
            for path, entry in doc["files"].items()}, frozenset(observations)


def file_is_readable(path: str) -> bool:
    try:
        with open(path, "rb") as f:
            f.read(1)
        return True
    except OSError:
        return False


def inspect_place(repo: Path, place: str, snapshot: dict[str, bool] | None) -> dict[str, str]:
    all_not_looked = {k: "not_looked_for" for k in PLACE_KINDS}

    cur = repo
    if place != TOP:
        parts = place.split("/")
        if "__pycache__" in parts:
            return all_not_looked
        for idx, part in enumerate(parts):
            nxt = cur / part
            try:
                st = os.lstat(nxt)
            except (FileNotFoundError, NotADirectoryError):
                return all_not_looked
            except OSError:
                return all_not_looked
            if stat.S_ISLNK(st.st_mode):
                return all_not_looked
            if stat.S_ISDIR(st.st_mode):
                cur = nxt
                continue
            if stat.S_ISREG(st.st_mode):
                # The declared directory could not be inspected.
                return all_not_looked
            return all_not_looked

    try:
        entries_list = list(os.scandir(cur))
    except OSError:
        return all_not_looked

    by_name: dict[str, os.DirEntry] = {}
    for ent in entries_list:
        if is_valid_utf8(ent.name):
            by_name[ent.name] = ent

    out: dict[str, str] = {}
    for kind in PLACE_KINDS:
        rel_posix = kind if place == TOP else f"{place}/{kind}"
        ent = by_name.get(kind)
        if ent is None:
            out[kind] = "not_looked_for" if snapshot is not None and rel_posix in snapshot else "absent"
            continue
        try:
            st = os.lstat(ent.path)
        except OSError:
            out[kind] = "not_looked_for"
            continue
        if not stat.S_ISREG(st.st_mode):
            # Symlink, directory, FIFO, socket, or device at a kind name: never claim absent or sent.
            out[kind] = "not_looked_for"
            continue
        if not file_is_readable(ent.path):
            out[kind] = "not_looked_for"
            continue
        if snapshot is not None and not snapshot.get(rel_posix):
            out[kind] = "not_looked_for"
        else:
            out[kind] = "sent"
    return out


def inspect_containers(repo: Path, snapshot: dict[str, bool] | None, anonymous=frozenset()) -> dict[str, str]:
    unresolved = set(anonymous)
    walk_incomplete = False
    seen_sent = {k: False for k in CONTAINER_KINDS}
    seen_unsent = {k: False for k in CONTAINER_KINDS}

    # A second match of the same kind cannot cover a missing snapshot path.
    pending = {path for path in snapshot or () if observed_container_kind(path.rsplit("/", 1)[-1])}

    # Explicit iterative walk without following symlinks.
    # Each stack item: (dir_path, rel_parts_tuple, under_pycache)
    stack: list[tuple[Path, tuple[str, ...], bool]] = [(repo, (), False)]
    while stack:
        cur_dir, rel_parts, under_pycache = stack.pop()
        try:
            entries = sorted(os.scandir(cur_dir), key=lambda e: os.fsencode(e.name))
        except OSError:
            walk_incomplete = True
            continue

        for ent in entries:
            name = ent.name
            if not rel_parts and name == ".git":
                # Git metadata directory at repository top is not part of tracked source files.
                continue
            if not is_valid_utf8(name):
                raw_path = os.fsencode("/".join((*rel_parts, name)))
                undecodable_kind = observed_container_kind(name)
                if undecodable_kind is not None:
                    seen_unsent[undecodable_kind] = True
                # Non-UTF-8 path cannot be listed in snapshot.files; if it is a dir or link it may hide files.
                try:
                    st = os.lstat(ent.path)
                    if stat.S_ISREG(st.st_mode):
                        unresolved.discard((len(raw_path), hashlib.sha256(raw_path).hexdigest()))
                    if stat.S_ISDIR(st.st_mode) or stat.S_ISLNK(st.st_mode):
                        walk_incomplete = True
                except OSError:
                    walk_incomplete = True
                continue

            try:
                st = os.lstat(ent.path)
            except OSError:
                walk_incomplete = True
                continue

            ck = container_kind(name)
            if stat.S_ISLNK(st.st_mode):
                if ck is not None:
                    seen_unsent[ck] = True
                # A symlink pointing to a directory, or a broken/unreadable symlink, may hide container files.
                try:
                    target_st = os.stat(ent.path)
                    if not stat.S_ISREG(target_st.st_mode):
                        walk_incomplete = True
                except OSError:
                    walk_incomplete = True
                continue

            if stat.S_ISDIR(st.st_mode):
                if ck is not None:
                    seen_unsent[ck] = True
                child_pycache = under_pycache or (name == "__pycache__")
                stack.append((Path(ent.path), rel_parts + (name,), child_pycache))
                continue

            if not stat.S_ISREG(st.st_mode):
                if ck is not None:
                    seen_unsent[ck] = True
                continue

            if ck is None:
                continue

            rel_posix = "/".join(rel_parts + (name,))
            pending.discard(rel_posix)
            if under_pycache or not file_is_readable(ent.path):
                seen_unsent[ck] = True
            elif snapshot is not None and not snapshot.get(rel_posix):
                seen_unsent[ck] = True
            else:
                seen_sent[ck] = True

    out: dict[str, str] = {}
    missing_kinds = {observed_container_kind(path.rsplit("/", 1)[-1]) for path in pending}
    for ck in CONTAINER_KINDS:
        # An undecodable ancestor can hide even an ASCII basename. For an
        # unmatched digest only the byte length can exclude a candidate kind.
        # Dockerfile + one undecodable suffix byte is also treated as a wildcard.
        minimum = len("Dockerfile") + 1 if ck == "Dockerfile.*" else len(ck) + 2
        could_match = any(count >= minimum for count, _ in unresolved)
        if ck in missing_kinds or could_match or walk_incomplete or seen_unsent[ck]:
            out[ck] = "not_looked_for"
        elif seen_sent[ck]:
            out[ck] = "sent"
        else:
            out[ck] = "absent"
    return out


def build_record(repo: Path, decl: object, snapshot: dict[str, bool] | None = None, anonymous=frozenset()) -> dict:
    place_names = parse_places(decl)
    places = []
    for p in place_names:
        places.append({"place": p, "kinds": inspect_place(repo, p, snapshot)})
    places.append({"place": RESERVED_PLACE, "kinds": inspect_containers(repo, snapshot, anonymous)})
    return {"schema": LOOKED_SCHEMA, "places": places}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Write an assure-core.looked/v1 record from a repository checkout.")
    ap.add_argument("--repo", required=True, help="Path to the whole repository checkout directory.")
    ap.add_argument("--declaration", required=True, help="Path to the check declaration JSON file.")
    ap.add_argument("--out", required=True, help="Output path for the looked-at record JSON.")
    ap.add_argument(
        "--snapshot",
        default=None,
        help="Optional py_ast_snapshot JSON; any matching file absent or capped without bytes becomes not_looked_for.",
    )
    args = ap.parse_args(argv)

    try:
        decl_path = Path(args.declaration)
        try:
            decl = json.loads(decl_path.read_text(encoding="utf-8-sig"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError) as e:
            raise Refusal(f"declaration cannot be read: {e}") from None

        snapshot, anonymous = load_snapshot_files(Path(args.snapshot)) if args.snapshot is not None else (None, frozenset())
        rec = build_record(Path(args.repo), decl, snapshot, anonymous)
        body = json.dumps(rec, indent=1, ensure_ascii=True) + "\n"
        out_path = Path(args.out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        tmp_path = out_path.with_name(f".{out_path.name}.tmp.{os.getpid()}")
        try:
            tmp_path.write_text(body, encoding="utf-8", newline="\n")
            os.replace(tmp_path, out_path)
        except OSError as e:
            try:
                if tmp_path.exists():
                    tmp_path.unlink()
            except OSError:
                pass
            raise Refusal(f"output cannot be written: {e}") from None
    except Refusal as e:
        print(f"looked_record: refused: {e}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
