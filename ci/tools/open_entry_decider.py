#!/usr/bin/env python3
"""Prepare or decide public contribution data and derive its finite proof views."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

# Isolated file entry points resolve sibling modules through the installed directory.
if __name__ == "__main__" and sys.flags.isolated:
    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                             "open_entry_decider", *sys.argv[1:]])
if __package__:
    from . import contributed_admit as public, spec_shard_format as shards
else:
    import contributed_admit as public
    import spec_shard_format as shards


class Refused(ValueError):
    def __init__(self, reason, path=None):
        super().__init__(reason)
        self.reason = reason
        self.path = path


PREFIX = "contributed/" + public.FINITE_ID + "/"
REGISTRY = "ci/open-entry/slots"
SOURCE = public.FINITE_SOURCE
UNIT = "route-access"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def public_files(outputs=None):
    model = public.finite_outputs() if outputs is None else outputs
    if not isinstance(model, list) or len(model) != 4 or any(type(v) is not bool for v in model):
        raise Refused("invalid_model_outputs")
    values = public.finite_values(model)
    return {PREFIX + name: value if name == "READ.txt" else public.canonical(value)
            for name, value in values.items()}


def make_leaf(role, models):
    witness = shards.canonical_bytes({"subject": public.FINITE_ID, "models": models})
    fixture_digest = digest(("tree 100644 " + digest(witness) + " witness.json\n").encode())
    row = {"id": f"open_entry/{UNIT}-{role}", "plant": "open_entry_decider.py#route-access-twins",
           "tool": "open_entry_witness", "formal": "none yet", "fixture_sha256": fixture_digest,
           "fixture": {"kind": "git-tree", "overlay": {"witness.json": witness.decode()}},
           "expect": {"exit": 0 if role == "positive" else 1}}
    return shards.canonical_bytes({"schema": "openpremise.spec-shard/v1", "unit": UNIT,
                                   "subject": public.FINITE_ID, "role": role, "group": "open_entry", "row": row})


def project(files):
    """Project the validated four-file submission into its deterministic proof and shard views."""
    if set(files) != {PREFIX + name for name in public.REQUIRED}:
        raise Refused("finite_file_set_mismatch")
    values = {}
    for name in public.REQUIRED:
        path = PREFIX + name
        raw = files[path]
        if not isinstance(raw, bytes) or len(raw) > public.BOUND[name]:
            raise Refused("bytes_form", path)
        why, value = public.bytes_fault(name, raw)
        if why is not None:
            raise Refused("bytes_form", path)
        values[name] = value
    for name, reason in public.finite_faults(values):
        raise Refused(reason, PREFIX + name)
    proof = values["RECORD.json"]["certificate"].encode("utf-8")
    result = {f"premises/discharges/{public.FINITE_ID}/Proof.lean": proof}
    for role in ("positive", "contradiction"):
        models = values["CITES.json"][role]
        for model in models:
            if shards.witness_result({"subject": public.FINITE_ID, "models": [model]}) != (role == "positive"):
                raise Refused("witness_replay_disagrees", PREFIX + "CITES.json")
        leaf = make_leaf(role, models)
        result[f"ci/spec/shards/{UNIT}/{digest(leaf)}.json"] = leaf
    return result


def prepare(root, unit, outputs):
    if unit != UNIT:
        raise Refused("unrecognized_slot")
    parts = outputs.split(",")
    if len(parts) != 4 or any(part not in ("true", "false") for part in parts):
        raise Refused("invalid_model_outputs")
    files = public_files([p == "true" for p in parts])
    root = Path(root).resolve(strict=True)
    # Use descriptor-relative creates so an existing link cannot redirect any writes.
    directory = os.open(root, os.O_DIRECTORY | os.O_RDONLY | os.O_NOFOLLOW)
    installed = False
    created = []
    try:
        try:
            os.mkdir("contributed", dir_fd=directory)
        except FileExistsError:
            pass
        parent = os.open("contributed", os.O_DIRECTORY | os.O_RDONLY | os.O_NOFOLLOW, dir_fd=directory)
        try:
            try:
                os.mkdir(public.FINITE_ID, dir_fd=parent)
            except FileExistsError as exc:
                raise Refused("destination_exists", PREFIX) from exc
            child = os.open(public.FINITE_ID, os.O_DIRECTORY | os.O_RDONLY | os.O_NOFOLLOW, dir_fd=parent)
            try:
                for path, data in files.items():
                    name = path.rsplit("/", 1)[1]
                    fd = os.open(name, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
                                 0o644, dir_fd=child)
                    created.append(name)
                    with os.fdopen(fd, "wb") as stream:
                        stream.write(data)
                installed = True
            finally:
                if not installed:
                    for name in created:
                        os.unlink(name, dir_fd=child)
                os.close(child)
                if not installed:
                    os.rmdir(public.FINITE_ID, dir_fd=parent)
        finally:
            os.close(parent)
    finally:
        os.close(directory)
    return {"paths": sorted(files)}


def admission_store(repo, installation):
    """Use the registered common store for a trusted tool running in its own linked checkout.

    Other inputs go directly to the bounded decider, including its rejection of
    links, alternate object stores and externally redirected checkout metadata.
    """
    repo = Path(os.path.abspath(repo))
    if repo != installation:
        return repo
    dot = repo / ".git"
    if dot.is_symlink() or not dot.is_file():
        return repo

    def pointer(path):
        if path.is_symlink() or not path.is_file():
            raise Refused("invalid_worktree_registration")
        with path.open("rb") as handle:
            line = handle.read(4097)
        if len(line) > 4096 or not line.endswith(b"\n") or b"\n" in line[:-1] or b"\0" in line:
            raise Refused("invalid_worktree_registration")
        return os.fsdecode(line[:-1])

    link = pointer(dot)
    admin = Path(link.removeprefix("gitdir: "))
    if (not link.startswith("gitdir: ") or not admin.is_absolute()
            or admin.resolve(strict=True) != admin or admin.parent.name != "worktrees"
            or pointer(admin / "commondir") != os.path.relpath(admin.parent.parent, admin)
            or pointer(admin / "gitdir") != str(dot)):
        raise Refused("invalid_worktree_registration")
    return admin.parent.parent


def decide(repo, base, head):
    """The protected E2 subprocess owns every admission decision and every refusal."""
    clean_env = {"PATH": os.defpath, "HOME": os.devnull, "LC_ALL": "C", "GIT_CONFIG_NOSYSTEM": "1",
                 "GIT_CONFIG_GLOBAL": os.devnull, "GIT_NO_REPLACE_OBJECTS": "1",
                 "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0", "GIT_ALLOW_PROTOCOL": ""}
    store = admission_store(repo, Path(__file__).resolve().parents[2])
    with tempfile.TemporaryDirectory() as folder:
        clean_env["TMPDIR"] = folder
        report = Path(folder) / "admission.json"
        child = subprocess.run([sys.executable, "-I", "-S", "-B", str(Path(public.__file__).resolve()),
                                "admit", "--repo", str(store),
                                "--base", base, "--head", head, "--out", str(report)],
                               stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                               stderr=subprocess.PIPE, env=clean_env)
        if child.returncode not in (0, 1) or not report.is_file():
            raise Refused("admission_setup_failed")
        doc = json.loads(report.read_bytes())
    if doc["admit"] is not True or child.returncode != 0:
        fault = doc["refused"][0]
        raise Refused(fault["code"], fault["at"])
    paths = []
    for fid in doc["ids"]:
        if not re.fullmatch("[a-f0-9]{64}", fid):
            raise Refused("invalid_admission_receipt")
        prefix = f"contributed/{fid}/"
        # The canonical gate already bounded and authenticated this directory's exact regular files.
        names = subprocess.check_output(["git", "-C", str(store), "-c", "protocol.allow=never",
                                         "--no-replace-objects", "ls-tree", "-z", "--name-only",
                                         f"{doc['head']}:{prefix[:-1]}"], stdin=subprocess.DEVNULL, env=clean_env)
        paths.extend(prefix + name.decode("ascii") for name in names.split(b"\0") if name)
    return {"decision": "ADMITTED", "reason": "admitted", "base": doc["base"], "head": doc["head"],
            "ids": doc["ids"], "paths": sorted(paths)}


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    parser = argparse.ArgumentParser(description=__doc__)
    command = argv[0] if argv and not argv[0].startswith("-") else "admit"
    arguments = argv[1:] if argv and argv[0] == command else argv
    if command == "admit":
        parser.add_argument("--repo", required=True)
        parser.add_argument("--base", required=True)
        parser.add_argument("--head", required=True)
    elif command == "prepare":
        parser.add_argument("--root", required=True)
        parser.add_argument("--unit", required=True)
        parser.add_argument("--outputs", required=True)
    elif command == "witness":
        parser.add_argument("--input", required=True, type=Path)
    else:
        parser.error("expected admit, prepare or witness")
    args = parser.parse_args(arguments)
    try:
        if command == "admit":
            result = decide(args.repo, args.base, args.head)
        elif command == "prepare":
            result = prepare(args.root, args.unit, args.outputs)
        else:
            with os.fdopen(os.open(args.input, os.O_RDONLY | os.O_NONBLOCK | os.O_NOFOLLOW), "rb") as stream:
                if not os.path.isfile(stream.fileno()):
                    raise Refused("invalid_witness")
                raw = stream.read(1024 * 1024 + 1)
            if len(raw) > 1024 * 1024 or not shards.witness_result(json.loads(raw, object_pairs_hook=public.no_twice)):
                raise Refused("witness_counterexample")
            result = {"decision": "ADMITTED", "reason": "witness_agrees"}
    except Refused as exc:
        result = {"decision": "REFUSED", "reason": exc.reason}
        if exc.path:
            result["path"] = exc.path
    except (OSError, ValueError, KeyError, TypeError, RecursionError, subprocess.SubprocessError, public.Twice):
        result = {"decision": "REFUSED", "reason": "invalid_input"}
    print(json.dumps(result, ensure_ascii=True, sort_keys=True, separators=(",", ":")))
    return int(result.get("decision") == "REFUSED")


if __name__ == "__main__":
    raise SystemExit(main())
