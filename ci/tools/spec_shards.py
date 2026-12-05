#!/usr/bin/env python3
"""Export an additive spec group in the v0.2 format."""
import os
import argparse
import hashlib
import json
from pathlib import Path
import sys
import tempfile

# Imports are from the protected installation. The selected spec supplies data.
# Isolated file entry points resolve sibling modules through the installed directory.
if __name__ == "__main__" and sys.flags.isolated:
    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                             "spec_shards", *sys.argv[1:]])
if __package__:
    from . import spec_shard_format as format
else:
    import spec_shard_format as format

HISTORY_SCHEMA, SCHEMA, ShardError = format.HISTORY_SCHEMA, format.SCHEMA, format.ShardError
canonical_bytes, check_groups = format.canonical_bytes, format.check_groups
compatibility, parse_shard, witness_result = format.compatibility, format.parse_shard, format.witness_result


def load_shards(spec):
    spec = Path(spec)
    physical = format.load_shards(spec)
    if spec.name != "spec" or spec.parent.name != "ci":
        return physical
    contributed = spec.parent.parent / "contributed"
    if not contributed.exists() and not contributed.is_symlink():
        return physical
    if __package__:
        from . import open_entry_views
    else:
        import open_entry_views
    return physical + open_entry_views.shards(spec.parent.parent)


def _leaves(unit, shards):
    if not isinstance(unit, str) or not format.UNIT.fullmatch(unit):
        raise ShardError("invalid_unit")
    selected = [s for s in shards if s["unit"] == unit]
    if not selected:
        raise ShardError("no_matching_unit")
    return selected


def pack_manifest(unit, shards):
    """The canonical portable expectation index for one existing namespace."""
    digests = sorted(hashlib.sha256(canonical_bytes(s)).hexdigest() for s in _leaves(unit, shards))
    if len(digests) != len(set(digests)):
        raise ShardError("duplicate_pack_leaf")
    return {"schema": "openpremise.spec-oppack/v1", "unit": unit, "shards": digests}


def select_packs(shards, documents):
    """Bind every manifest member to available content and require complete namespaces."""
    selected = set()
    for raw in documents:
        if len(raw) > format.MAX_LEAF_BYTES:
            raise ShardError("manifest_too_large")
        try:
            doc = json.loads(raw.decode("utf-8"))
            if not isinstance(doc, dict) or canonical_bytes(doc) != raw:
                raise ShardError("noncanonical_pack_manifest")
        except ShardError:
            raise
        except (ValueError, UnicodeError, RecursionError) as error:
            raise ShardError("invalid_pack_manifest") from error
        unit = doc.get("unit")
        if doc != pack_manifest(unit, shards):
            raise ShardError("pack_content_mismatch")
        if unit in selected:
            raise ShardError("duplicate_pack_unit")
        selected.add(unit)
    return sorted((s for s in shards if s["unit"] in selected),
                  key=lambda s: (s["group"], s["unit"], canonical_bytes(s)))


def write_pack(spec, unit, target):
    if target.name != "manifest.oppack" or spec.resolve() in target.resolve().parents:
        raise ShardError("choose_a_new_external_manifest_oppack")
    shards = load_shards(spec)
    for group in sorted({s["group"] for s in _leaves(unit, shards)}):
        docs, _ = _legacy(spec / group)
        compatibility(group, docs["ROWS"], docs["SUPERSEDED"], docs["REPLACED"], shards)
    data = canonical_bytes(pack_manifest(unit, shards))
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open("xb") as out:
        out.write(data)


def _read_pack(path):
    with path.open("rb") as source:
        return source.read(format.MAX_LEAF_BYTES + 1)


def _legacy(folder):
    """Reassemble a root ledger and its numbered pages without folding archive entries."""
    if __package__:
        from . import spec_run
    else:
        import spec_run
    spec = folder.parent
    try:
        directories = [path for path, group, _ in spec_run.groups(spec, set())
                       if path is not None and group == folder]
        if not directories:
            raise ShardError("invalid_legacy_group")
        docs = {"ROWS": [], "SUPERSEDED": [], "REPLACED": []}
        for directory in directories:
            rows, superseded, replaced, _ = spec_run.read_group(directory)
            docs["ROWS"].extend(rows)
            docs["SUPERSEDED"].extend(superseded)
            docs["REPLACED"].extend(replaced)
    except spec_run.SetupError as error:
        raise ShardError(str(error)) from error
    raw = {}
    if directories == [folder]:
        for name in docs:
            path = folder / (name + ".json")
            if path.is_file() and json.loads(path.read_bytes()) == docs[name]:
                raw[name] = path.read_bytes()
    return docs, raw


def export(spec, group, out, unit=None, packs=()):
    if not format.GROUP.fullmatch(group):
        raise ShardError("invalid_group")
    if unit is not None and not format.UNIT.fullmatch(unit):
        raise ShardError("invalid_unit")
    spec = spec.resolve(strict=True)
    out = out.resolve()
    if out == spec or spec in out.parents:
        raise ShardError("export_outside_spec_required")
    docs, raw = _legacy(spec / group)
    shards = load_shards(spec)
    if packs:
        if unit is not None:
            raise ShardError("choose_unit_or_packs")
        shards = select_packs(shards, (_read_pack(path) for path in packs))
    rows = compatibility(group, docs["ROWS"], docs["SUPERSEDED"], docs["REPLACED"], shards)
    if unit is None:
        projected = dict(docs, ROWS=rows)
    else:
        selected = [s for s in shards if s["group"] == group and s["unit"] == unit]
        if not selected:
            raise ShardError("no_matching_unit")
        projected = {"ROWS": sorted([s["row"] for s in selected if s["schema"] == SCHEMA], key=lambda r: r["id"]),
                     "REPLACED": sorted([s["entry"] for s in selected if s["schema"] == HISTORY_SCHEMA],
                                        key=lambda e: e["row"]["id"]),
                     "SUPERSEDED": []}
    if out.exists():
        raise ShardError("export_directory_exists")
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out.parent) as temp:
        staged = Path(temp) / "group"
        staged.mkdir()
        for name, records in projected.items():
            if unit is None and name in raw and records == docs[name]:
                data = raw[name]
            else:
                data = (json.dumps(records, ensure_ascii=False, indent=1) + "\n").encode("utf-8")
            (staged / (name + ".json")).write_bytes(data)
        staged.rename(out)


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--spec", type=Path, required=True)
    args.add_argument("--group")
    args.add_argument("--unit")
    args.add_argument("--pack", type=Path, action="append", default=[])
    outputs = args.add_mutually_exclusive_group(required=True)
    outputs.add_argument("--out", type=Path)
    outputs.add_argument("--write-pack", type=Path)
    opts = args.parse_args()
    try:
        if opts.write_pack:
            if opts.group or opts.pack or not opts.unit:
                args.error("--write-pack takes --spec and --unit")
            write_pack(opts.spec, opts.unit, opts.write_pack)
        else:
            if not opts.group:
                args.error("--out requires --group")
            export(opts.spec, opts.group, opts.out, opts.unit, opts.pack)
    except (OSError, ValueError) as error:
        args.exit(2, f"spec shards: {error}\n")


if __name__ == "__main__":
    main()
