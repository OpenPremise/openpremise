#!/usr/bin/env python3
"""Measure the outstanding default-floor claims on the release host and write a reviewable Git patch."""

import argparse
import copy
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

BASE = "4528f9d7860680598d9bea5943be483efac47e8e"
GROUPS = {"kernel_pd_rls": 99, "kernel_pd_sd": 23, "kernel_pysyn": 264}
COHORT = "a1879f242e8cfe89a39e1afa1125d5556feac2a7ce79a3f48a95de2a1cebf8d2"


def git(repo, *args, data=None, env=None):
    return subprocess.run(["git", *args], cwd=repo, input=data, stdout=subprocess.PIPE,
                          check=True, env=env).stdout


def sha(data):
    return hashlib.sha256(data).hexdigest()


def encoded(doc, indent=1):
    return (json.dumps(doc, indent=indent) + "\n").encode()


def require(test, message):
    if not test:
        raise ValueError(message)


def cohort(repo):
    rows = {}
    receipt = []
    for group, count in GROUPS.items():
        path = f"ci/spec/{group}/ROWS.json"
        old = {r["id"]: r for r in json.loads(git(repo, "show", BASE + ":" + path))}
        raw = (repo / path).read_bytes()
        require(raw == git(repo, "show", "HEAD:" + path), f"uncommitted rows in {group}")
        selected = []
        for row in json.loads(raw):
            args = row.get("args", [])
            claims = row["expect"].get("state_files", {}).get("claims.json")
            if (row["tool"] == "kernel" and args[:1] == ["check"] and "--premise-floor" not in args
                    and row["expect"]["exit"] == 0 and claims and old.get(row["id"]) == row):
                selected.append(row)
                receipt.append([group, row["id"], row["fixture_sha256"], claims["sha256"]])
        require(len(selected) == count, f"{group} has {len(selected)} qualifying rows, expected {count}")
        rows[group] = selected
    digest = sha(json.dumps(sorted(receipt), separators=(",", ":")).encode())
    require(digest == COHORT, f"row cohort changed to {digest}")
    return rows


def fixture_environment(work):
    return {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": str(work), "TMPDIR": str(work),
            "LC_ALL": "C.UTF-8", "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_AUTHOR_NAME": "spec", "GIT_COMMITTER_NAME": "spec", "GIT_AUTHOR_EMAIL": "spec@example.com",
            "GIT_COMMITTER_EMAIL": "spec@example.com", "GIT_AUTHOR_DATE": "2026-11-07T00:00:00Z",
            "GIT_COMMITTER_DATE": "2026-11-07T00:00:00Z", "GIT_CONFIG_COUNT": "2",
            "GIT_CONFIG_KEY_0": "gc.auto", "GIT_CONFIG_VALUE_0": "0",
            "GIT_CONFIG_KEY_1": "maintenance.auto", "GIT_CONFIG_VALUE_1": "false"}


def measure(gate, repo, group, row, tools, vals, kern, floor):
    case = dict(row, args=row["args"] + (["--premise-floor", floor] if floor else []))
    view = tools[case["tool"]]
    gate.kernel_row_check(case, view, vals, True, group)
    with tempfile.TemporaryDirectory(dir=kern.root) as wd:
        work = Path(wd)
        env = fixture_environment(work)
        tree, aux, pin = gate.materialize(case, group, vals, work, env)
        require(pin == row["fixture_sha256"], f"fixture changed for {row['id']}")
        got, _, _ = gate.verdict(case, tools, repo, tree, aux, work, env, vals, kern=kern)
        files = {p.relative_to(work / "state").as_posix(): sha(p.read_bytes())
                 for p in (work / "state").rglob("*") if p.is_file()}
        return got, files


def changed(left, right, prefix=""):
    if isinstance(left, dict) and isinstance(right, dict):
        result = []
        for key in sorted(left.keys() | right.keys()):
            path = f"{prefix}.{key}" if prefix else key
            if key not in left or key not in right:
                result.append(path)
            else:
                result.extend(changed(left[key], right[key], path))
        return result
    return [] if left == right else [prefix]


def compare(old, new):
    verdict, files = changed(old[0], new[0]), changed(old[1], new[1])
    return verdict + ["state/" + path for path in files]


def verify(row, observe, expected):
    base = observe("base", None)
    old_general = observe("base", "general")
    old_strict = observe("base", "strict")
    candidate = observe("candidate", None)
    new_general = observe("candidate", "general")
    new_strict = observe("candidate", "strict")
    findings = {}
    for label, mismatches in [
        ("recorded base", changed(expected, base[0])),
        ("omitted versus general", compare(candidate, new_general)),
        ("explicit strict across kernels", compare(old_strict, new_strict)),
        ("explicit general across kernels", compare(old_general, new_general)),
        ("unrelated default changes", [p for p in compare(base, candidate)
                                       if p != "state/claims.json" and not p.startswith("state_files.claims.json.")])]:
        if mismatches:
            findings[label] = mismatches
    if not findings and candidate[0]["state_files"]["claims.json"] == row["expect"]["state_files"]["claims.json"]:
        findings["unchanged claims"] = [row["id"]]
    return candidate[0]["state_files"].get("claims.json"), findings


def next_id(old, taken):
    match = re.fullmatch(r"(.+?)(?:-v([0-9]+))?", old)
    stem, version = match[1], int(match[2] or 1) + 1
    while True:
        suffix = "-v" + str(version)
        excess = max(0, len((stem + suffix).replace("/", "--")) - 64)
        name = stem[:len(stem) - excess] + suffix
        flat = name.replace("/", "--").lower()
        if flat not in taken:
            taken.add(flat)
            return name
        version += 1


def documents(repo, gate, spec, tools, measurements):
    taken = set()
    for group in gate.groups(spec, set(tools.get("other_row_kinds", []))):
        rows, superseded, retired, _ = gate.read_group(group)
        for row in rows + [entry["row"] for entry in superseded + retired]:
            taken.add(row["id"].replace("/", "--").lower())
    files = {}
    for group in GROUPS:
        path = Path("ci/spec") / group / "ROWS.json"
        original = (repo / path).read_bytes()
        rows = json.loads(original)
        indent = next(n for n in (1, 2) if encoded(rows, n) == original)
        ledger = []
        for i, row in enumerate(rows):
            if row["id"] not in measurements:
                continue
            replacement = copy.deepcopy(row)
            replacement["id"] = next_id(row["id"], taken)
            replacement["expect"]["state_files"]["claims.json"] = measurements[row["id"]]
            gate.check_row(replacement)
            entry = {"row": row, "by": replacement["id"],
                     "why": "An omitted premise floor emits the measured general-floor claims document."}
            gate.check_replaced(repo / path.parent, entry)
            ledger.append(entry)
            rows[i] = replacement
        require(len(ledger) == GROUPS[group], f"incomplete measurement for {group}")
        files[path] = encoded(rows, indent)
        _, _, _, parts = gate.read_group(repo / path.parent)
        name = path.with_name("REPLACED-" + str(len(parts) + 1) + ".json") if parts else path.with_name("REPLACED.json")
        require(not (repo / name).exists(), f"ledger already exists: {name}")
        files[name] = encoded(ledger)
        require(len(files[name]) < gate.REPLACED_BOUND, f"ledger too large: {name}")
    return files


def make_patch(repo, files, destination):
    with tempfile.TemporaryDirectory() as td:
        objects = Path(td) / "objects"
        objects.mkdir()
        source = git(repo, "rev-parse", "--path-format=absolute", "--git-path", "objects").decode().strip()
        env = dict(os.environ, GIT_INDEX_FILE=str(Path(td) / "index"), GIT_OBJECT_DIRECTORY=str(objects),
                   GIT_ALTERNATE_OBJECT_DIRECTORIES=source)
        git(repo, "read-tree", "HEAD", env=env)
        for path, raw in sorted(files.items()):
            blob = git(repo, "hash-object", "-w", "--stdin", data=raw, env=env).decode().strip()
            git(repo, "update-index", "--add", "--cacheinfo", f"100644,{blob},{path}", env=env)
        patch = git(repo, "diff", "--no-ext-diff", "--binary", "--cached", "HEAD", "--", *map(str, files), env=env)
        require(patch, "empty patch")
        git(repo, "read-tree", "HEAD", env=env)
        git(repo, "apply", "--check", "--cached", "-", data=patch, env=env)
        with destination.open("xb") as handle:
            handle.write(patch)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--base-kernel", type=Path, required=True)
    ap.add_argument("--candidate-kernel", type=Path, required=True)
    ap.add_argument("--patch", type=Path, required=True)
    args = ap.parse_args()
    require(sys.platform == "linux" and os.geteuid() == 0,
            "the isolated kernel harness requires Linux and a privileged runner")
    require(not args.patch.exists(), "choose an unused output path")
    repo = Path(__file__).resolve().parents[1]
    spec = repo / "ci/spec"
    head = git(repo, "rev-parse", "HEAD").decode().strip()
    git(repo, "merge-base", "--is-ancestor", BASE, head)
    for path in ("ci/tools/spec_run.py", "ci/spec/TOOLS.json", "ci/spec/VALUES.json"):
        require((repo / path).read_bytes() == git(repo, "show", BASE + ":" + path), f"gate input changed: {path}")
    import ci.tools.spec_run as gate
    selected = cohort(repo)
    table = gate.load_json(spec / "TOOLS.json")
    tools, vals = table["tools"], gate.load_values(spec)
    kernels = {}
    for name, binary in (("base", args.base_kernel.absolute()), ("candidate", args.candidate_kernel.absolute())):
        gate.check_kernel_copy(str(binary))
        kern = gate.Kern(kernel=binary, head=repo)
        kern.user = tools["kernel"]["run_as"]
        kern.uid, kern.gid = gate.kernel_user(kern.user, "qualified kernel user")
        kernels[name] = kern
        print(f"{name} kernel sha256 {sha(binary.read_bytes())}")
    require(kernels["candidate"].kernel != kernels["base"].kernel, "supply the two separately built binaries")
    print(f"base {BASE} candidate {head} cohort {COHORT}", flush=True)
    measurements, errors = {}, {}
    with tempfile.TemporaryDirectory(prefix="spec-kernel-") as td:
        os.chmod(td, 0o711)
        for kernel in kernels.values():
            kernel.root = Path(td)
        for group, cases in selected.items():
            for row in cases:
                def observe(name, floor):
                    return measure(gate, repo, spec / group, row, tools, vals, kernels[name], floor)
                value, findings = verify(row, observe, gate.subst_obj(row["expect"], vals))
                if findings:
                    errors[row["id"]] = findings
                    print(json.dumps({"id": row["id"], "differences": findings}), flush=True)
                else:
                    measurements[row["id"]] = value
            print(f"{group} finished, {len(measurements)} qualified, {len(errors)} require review", flush=True)
    require(not errors, f"{len(errors)} rows need individual review; no patch written")
    make_patch(repo, documents(repo, gate, spec, table, measurements), args.patch)
    print(f"{len(measurements)} rows; patch sha256 {sha(args.patch.read_bytes())}")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        sys.exit(str(exc))
