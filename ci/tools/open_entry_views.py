"""Render finite proof and witness views from the four admitted public files."""
import os
import argparse
import hashlib
import json
from pathlib import Path
import stat
import sys

# Isolated file entry points resolve sibling modules through the installed directory.
if __name__ == "__main__" and sys.flags.isolated:
    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                             "open_entry_views", *sys.argv[1:]])
if __package__:
    from . import open_entry_decider
else:
    import open_entry_decider

AUTHORITY = Path(__file__).resolve().parents[2]
SLOT = "ci/open-entry/slots/route-access.json"
SOURCE = "profiles/OpenRouteAccess.lean"
LIMIT = 1024 * 1024


def regular(root, name, *, optional=False, directory=False):
    root = Path(root).absolute()
    path = root
    for parent in (*reversed(root.parents), root):
        if parent.is_symlink():
            raise ValueError("linked view root")
    for part in name.split("/"):
        path = path / part
        try:
            mode = path.lstat().st_mode
        except FileNotFoundError:
            if optional:
                return None
            raise ValueError(f"missing view input: {name}") from None
        if stat.S_ISLNK(mode):
            raise ValueError(f"linked view path: {name}")
    if directory:
        if not stat.S_ISDIR(mode):
            raise ValueError(f"expected a view directory: {name}")
        return path
    if not stat.S_ISREG(mode) or path.stat().st_size > LIMIT:
        raise ValueError(f"expected a bounded regular view input: {name}")
    with path.open("rb") as source:
        data = source.read(LIMIT + 1)
    if len(data) > LIMIT:
        raise ValueError(f"oversized view input: {name}")
    return data


def read_view(root):
    enrolled = regular(AUTHORITY, SLOT)
    if regular(root, SLOT) != enrolled:
        raise ValueError("finite slot differs from the installed slot")
    slot = json.loads(enrolled)
    if slot["source"] != SOURCE or hashlib.sha256(regular(root, SOURCE)).hexdigest() != slot["source_sha256"]:
        raise ValueError("finite reference differs from its enrolled source")
    row = {key: slot[key] for key in ("unit", "premise", "statement", "profile", "source", "source_sha256")}
    row.update(subject=slot["premise"], status="open", proof_sha256=None, shards=[])
    folder = "contributed/" + slot["premise"]
    directory = regular(root, folder, optional=True, directory=True)
    if directory is None:
        return row, []
    allowed = {"ROW.json", "RECORD.json", "CITES.json", "READ.txt"}
    names = {item.name for item in directory.iterdir()}
    if names != allowed:
        raise ValueError("finite contribution has an unexpected file set")
    files = {folder + "/" + name: regular(root, folder + "/" + name) for name in sorted(names)}
    evidence = open_entry_decider.project(files)
    proof = f"premises/discharges/{slot['premise']}/Proof.lean"
    leaf_names = sorted(path for path in evidence if path.startswith("ci/spec/shards/"))
    if proof not in evidence or len(evidence) != 3 or len(leaf_names) != 2:
        raise ValueError("finite adapter produced incomplete evidence")
    leaves = []
    for path in leaf_names:
        digest = hashlib.sha256(evidence[path]).hexdigest()
        if path != f"ci/spec/shards/{slot['unit']}/{digest}.json":
            raise ValueError("finite adapter produced an unaddressed witness")
        leaves.append(json.loads(evidence[path]))
    row.update(status="discharged", proof_sha256=hashlib.sha256(evidence[proof]).hexdigest(), shards=leaf_names)
    return row, leaves


def catalog(root):
    return [read_view(root)[0]]


def shards(root):
    if regular(root, open_entry_decider.PREFIX.rstrip("/"), optional=True, directory=True) is None:
        return []
    return read_view(root)[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("view", choices=("catalog", "shards"))
    parser.add_argument("--root", required=True, type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps((catalog if args.view == "catalog" else shards)(args.root), sort_keys=True))
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"finite contribution: {error}\n")


if __name__ == "__main__":
    main()
