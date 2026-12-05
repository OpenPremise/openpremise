"""Read immutable spec leaves into the existing row groups."""
import hashlib
import json
import re
import stat
from pathlib import Path

SCHEMA = "openpremise.spec-shard/v1"
HISTORY_SCHEMA = "openpremise.spec-history/v1"
UNIT = re.compile(r"[a-z][a-z0-9-]{0,47}")
GROUP = re.compile(r"[a-z][a-z0-9_]{0,47}")
DIGEST = re.compile(r"[0-9a-f]{64}")
ROW_NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}")
SUBJECT = re.compile(r"[A-Za-z0-9][A-Za-z0-9._:/@-]{0,159}")
ROLES = {"positive", "contradiction"}
MAX_LEAF_BYTES = 1024 * 1024
MAX_SHARDS = 8192
MAX_TOTAL_BYTES = 64 * 1024 * 1024


class ShardError(ValueError):
    pass


def canonical_bytes(value):
    return (json.dumps(value, ensure_ascii=False, allow_nan=False, sort_keys=True,
                       separators=(",", ":")) + "\n").encode("utf-8")


def _object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ShardError("duplicate_json_key")
        result[key] = value
    return result


def parse_shard(path_string, raw_bytes):
    """Check one Git blob at its exact repository-relative name."""
    parts = str(path_string).split("/")
    if (len(parts) != 5 or parts[:3] != ["ci", "spec", "shards"]
            or not UNIT.fullmatch(parts[3]) or not parts[4].endswith(".json")
            or not DIGEST.fullmatch(parts[4][:-5])):
        raise ShardError("invalid_shard_path")
    if len(raw_bytes) > MAX_LEAF_BYTES:
        raise ShardError("shard_too_large")
    if hashlib.sha256(raw_bytes).hexdigest() != parts[4][:-5]:
        raise ShardError("shard_digest_mismatch")
    try:
        value = json.loads(raw_bytes.decode("utf-8"), object_pairs_hook=_object)
        if not isinstance(value, dict) or canonical_bytes(value) != raw_bytes:
            raise ShardError("noncanonical_shard")
    except ShardError:
        raise
    except (ValueError, UnicodeError, RecursionError) as error:
        raise ShardError("invalid_shard_json") from error
    if value.get("unit") != parts[3] or not isinstance(value.get("group"), str) or not GROUP.fullmatch(value["group"]):
        raise ShardError("shard_scope_mismatch")
    if value.get("schema") == HISTORY_SCHEMA:
        if set(value) != {"schema", "group", "unit", "entry"} or not isinstance(value["entry"], dict):
            raise ShardError("invalid_history_shard")
        entry = value["entry"]
        if (set(entry) != {"row", "by", "why"} or not isinstance(entry["row"], dict)
                or not isinstance(entry["row"].get("id"), str)):
            raise ShardError("invalid_history_shard")
    elif value.get("schema") == SCHEMA:
        if (set(value) != {"schema", "group", "unit", "subject", "role", "row"}
                or not isinstance(value["subject"], str) or not SUBJECT.fullmatch(value["subject"])
                or not isinstance(value["role"], str) or value["role"] not in ROLES):
            raise ShardError("invalid_witness_shard")
        row = value["row"]
        if (not isinstance(row, dict)
                or not {"id", "plant", "tool", "fixture", "formal", "fixture_sha256", "expect"} <= set(row)
                or set(row) - {"id", "plant", "tool", "fixture", "formal", "fixture_sha256", "expect", "args"}
                or not isinstance(row["fixture"], dict) or not isinstance(row["expect"], dict)
                or type(row["expect"].get("exit")) is not int
                or not isinstance(row["fixture_sha256"], str) or not DIGEST.fullmatch(row["fixture_sha256"])):
            raise ShardError("invalid_spec_row")
        rid = row["id"]
        if (not isinstance(rid, str) or not ROW_NAME.fullmatch(rid.replace("/", "--"))
                or not rid.startswith(value["group"] + "/" + value["unit"] + "-")):
            raise ShardError("row_outside_shard_namespace")
    else:
        raise ShardError("unknown_shard_schema")
    return value


def _directory(path):
    return stat.S_ISDIR(path.lstat().st_mode)


def load_shards(spec_dir):
    """Read regular leaves in lexical path order. Symlinks and special files are refused."""
    root = Path(spec_dir) / "shards"
    try:
        directory = _directory(root)
    except FileNotFoundError:
        return []
    if not directory:
        raise ShardError("invalid_shard_directory")
    result = []
    total = 0
    for folder in sorted(root.iterdir()):
        if not UNIT.fullmatch(folder.name) or not _directory(folder):
            raise ShardError("invalid_shard_directory")
        leaves = sorted(folder.iterdir())
        if leaves and all(_directory(leaf) for leaf in leaves):
            for ledger in leaves:
                if (not ROW_NAME.fullmatch(ledger.name) or
                        any(not stat.S_ISREG((ledger / name).lstat().st_mode)
                            for name in ("ROWS.json", "REPLACED.json"))):
                    raise ShardError("invalid_stacked_ledger")
            continue
        for leaf in leaves:
            st = leaf.lstat()
            if not stat.S_ISREG(st.st_mode):
                raise ShardError("nonregular_shard")
            total += st.st_size
            if st.st_size > MAX_LEAF_BYTES or total > MAX_TOTAL_BYTES or len(result) >= MAX_SHARDS:
                raise ShardError("shard_budget_exceeded")
            result.append(parse_shard("ci/spec/shards/" + folder.name + "/" + leaf.name, leaf.read_bytes()))
    return result


def _id(name):
    return name.replace("/", "--").lower()


def compatibility(group, legacy_rows, superseded, replaced, shards):
    """Project a validated set onto one v0.2 group, keeping legacy order and history."""
    selected = [s for s in shards if s["group"] == group]
    if not selected:
        return legacy_rows
    try:
        occupied = {_id(row["id"]) for row in legacy_rows}
        occupied.update(_id(entry["row"]["id"]) for entry in [*superseded, *replaced])
        history = {entry["row"]["id"]: entry for entry in replaced}
    except (AttributeError, KeyError, TypeError) as error:
        raise ShardError("invalid_legacy_group") from error
    pairs = {}
    additions = []
    for shard in selected:
        if shard["schema"] == HISTORY_SCHEMA:
            entry = shard["entry"]
            old = history.get(entry["row"]["id"])
            if old is None or canonical_bytes(old) != canonical_bytes(entry):
                raise ShardError("baseline_history_mismatch")
            continue
        row = shard["row"]
        rid = _id(row["id"])
        if rid in occupied:
            raise ShardError("existing_expectation_id")
        occupied.add(rid)
        pair = pairs.setdefault((shard["unit"], shard["subject"]), {})
        if shard["role"] in pair:
            raise ShardError("duplicate_witness_role")
        pair[shard["role"]] = row
        additions.append(row)
    for pair in pairs.values():
        if set(pair) != ROLES:
            raise ShardError("missing_witness_twin")
        positive, negative = pair["positive"], pair["contradiction"]
        if positive["tool"] != negative["tool"] or positive["plant"] != negative["plant"]:
            raise ShardError("witness_target_mismatch")
        if (positive["fixture_sha256"] == negative["fixture_sha256"]
                or canonical_bytes(positive["fixture"]) == canonical_bytes(negative["fixture"])
                or canonical_bytes(positive["expect"]) == canonical_bytes(negative["expect"])):
            raise ShardError("indistinguishable_witness_twins")
    return [*legacy_rows, *sorted(additions, key=lambda row: row["id"])]


def check_groups(shards, groups):
    available = set(groups)
    if any(shard["group"] not in available for shard in shards):
        raise ShardError("unknown_shard_group")


def witness_result(document):
    """Test the required sign-in behavior on public and protected requests, unsigned and signed."""
    if (not isinstance(document, dict) or set(document) != {"subject", "models"}
            or not isinstance(document["subject"], str) or not DIGEST.fullmatch(document["subject"])):
        raise ShardError("unknown_witness_subject")
    models = document["models"]
    if (type(models) is not list or not 1 <= len(models) <= 16
            or any(type(model) is not list or len(model) != 4 or any(type(v) is not bool for v in model)
                   for model in models)):
        raise ShardError("invalid_witness_model")
    expected = [public or signed for public in (True, False) for signed in (False, True)]
    return all(model == expected for model in models)


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Evaluate a public and protected route access model.")
    parser.add_argument("command", choices=["witness"])
    parser.add_argument("--input", type=Path, required=True)
    arguments = parser.parse_args()
    try:
        with arguments.input.open("rb") as source:
            raw = source.read(MAX_LEAF_BYTES + 1)
        if len(raw) > MAX_LEAF_BYTES:
            raise ShardError("witness_too_large")
        result = witness_result(json.loads(raw, object_pairs_hook=_object))
    except (OSError, ValueError, RecursionError) as error:
        parser.exit(2, f"spec witness: {error}\n")
    parser.exit(0 if result else 1)
