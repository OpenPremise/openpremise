#!/usr/bin/env python3
"""Produce an IDENT-6 binding patch from fresh elaboration on the Linux qualification host."""
import argparse
import difflib
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


BASE = "fd7a4f80c19edec2a704f3e5b75c3127b9539a40"
PROOF = "profiles/PythonPrincipalReadSoundness.lean"
GATE = "ci/tools/lean_check.py"
MODULES = (
    "grammar/Vocab", "grammar/VocabKinds", "grammar/Ops", "grammar/OpsEach",
    "grammar/OpsFold", "grammar/OpsCover", "grammar/OpsCoverExtent", "grammar/OpsLookup",
    "profiles/RuleSetGaps", "profiles/RuleSet", "profiles/RuleSetLookups",
    "profiles/PythonDjangoPrincipalReadRules", "profiles/PythonFlaskPrincipalReadRules",
    "profiles/PythonPrincipalReadSoundness",
)
SOURCES = sorted(f"{module}.lean" for module in MODULES)
SOURCE_SEAL = "c5114b9aecf63a83afd0a8e41dedce6686cff8f641fdfff4085a50690e682a70"
RULE_PINS = {
    "flask": "8d5f7080fd16267918bfaadcad53f0c94bcd1205a4255959bb98e503dde84590",
    "django": "7e62a1fdce8b4fa114907ae62bba1a5c3e720f007d1d2d67cb6e2d0fa2b04dc4",
}
TABLE_PINS = {
    "flask": "061e810b0a9e2590d344231faa0c62cea993e7506d99e08dd79bc839e1f369cf",
    "django": "04dc2d853ad790990241ad13f0f73f0286553e3636a5d2c6c72500bfb5097c08",
}
NAMES = {fw: f"Assure.PrincipalReadSoundness.{fw}_ident6_sound" for fw in TABLE_PINS}
STANDARD = {"propext", "Quot.sound", "Classical.choice"}


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def encoded(obj):
    return (json.dumps(obj, indent=1) + "\n").encode()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def source_seal(blobs):
    return sha(encoded([[path, sha(blobs[path])] for path in SOURCES]))


def statement_bindings(report, gate_digest):
    require(report["schema"] == "rebuild.lean-check/v2" and report["script_sha256"] == gate_digest
            and "version 4.35.0," in report["lean_version"], "different checker or Lean release")
    require(report["files"] == report["passed"] == len(SOURCES)
            and all(report[key] == 0 for key in ("cached_hits", "failed", "not_finished"))
            and all(report[key] == [] for key in ("refusals", "premises_problems", "premises_admitted")),
            "incomplete or conditional elaboration")
    rows = report["results"]
    require(sorted(row["file"] for row in rows) == SOURCES
            and all(row["result"] == "pass" and "cached" not in row for row in rows),
            "closure results differ from reviewed source set")
    proof = next(row for row in rows if row["file"] == PROOF)
    bindings = {}
    for fw, name in NAMES.items():
        digest = proof["statements"].get(name, "")
        dependencies = proof["axioms"].get(name)
        require(isinstance(dependencies, list) and set(dependencies) <= STANDARD
                and re.fullmatch("[0-9a-f]{64}", digest), f"missing qualified statement for {fw}")
        bindings[fw] = {"file": PROOF, "name": name, "statement_sha256": digest}
    return bindings


def update_table(fw, raw, manifest_raw, binding):
    require(sha(raw) == TABLE_PINS[fw], f"{fw} claims table changed since review")
    table = json.loads(raw)
    manifest = json.loads(manifest_raw)
    rules = [row for row in table["lines"] if row["answer_rule"] == f"{fw}_principal_read"]
    require(len(rules) == {"django": 20, "flask": 1}[fw], f"{fw} release coverage differs")
    for row in rules:
        require(row["obligation_id"] == "IDENT-6" and row["answer_kind"] == f"{fw}a.principal_read"
                and row["theorem"] is None and row["unproved"], "unexpected claim or outstanding work")
        row["theorem"] = binding
    changed = encoded(table)
    [part] = [part for part in manifest["parts"] if part["part"] == "claims_table"]
    require(part == {"file": "CLAIMS-TABLE.json", "part": "claims_table",
                     "sha256": sha(raw), "bytes": len(raw)}, "stale profile manifest")
    part.update(sha256=sha(changed), bytes=len(changed))
    return changed, encoded(manifest)


def git(repo, *args):
    env = {**os.environ, "GIT_NO_REPLACE_OBJECTS": "1", "GIT_ALLOW_PROTOCOL": "file",
           "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0"}
    return subprocess.check_output(["git", "-C", str(repo), *args], env=env)


def blob(repo, commit, path):
    row = git(repo, "ls-tree", "-z", commit, "--", path)
    require(row.startswith(b"100644 blob ") and row.endswith(b"\t" + path.encode() + b"\0"),
            f"expected a regular tracked file at {path}")
    return git(repo, "cat-file", "blob", row.split(b"\t")[0].split()[2].decode())


def qualify(repo, commit, lean, dest):
    require(re.fullmatch(r"[0-9a-f]{40}", commit), "supply a full commit ID")
    require(git(repo, "rev-parse", commit + "^{commit}").decode().strip() == commit, "expected a commit")
    git(repo, "merge-base", "--is-ancestor", BASE, commit)
    source = {path: blob(repo, commit, path) for path in SOURCES}
    require(source_seal(source) == SOURCE_SEAL, "reviewed proof closure differs")
    require(not dest.exists(), "output directory already exists")
    with tempfile.TemporaryDirectory(dir=dest.parent) as temporary:
        scratch = Path(temporary)
        proof_root = scratch / "proof"
        output = scratch / "receipt"
        output.mkdir()
        for path, data in source.items():
            file = proof_root / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(data)
        layout = blob(repo, BASE, "lakefile.toml")
        require(blob(repo, commit, "lakefile.toml") == layout, "proof root layout differs")
        (proof_root / "lakefile.toml").write_bytes(layout)
        checker = scratch / "lean_check.py"
        policy = blob(repo, BASE, GATE)
        checker.write_bytes(policy)
        report_file = output / "LEAN-REPORT.json"
        subprocess.run([sys.executable, "-I", "-B", str(checker), "--root", str(proof_root),
                        "--lakefile-base", str(proof_root / "lakefile.toml"), "--lean", str(lean),
                        "--out", str(report_file)], check=True, cwd=scratch,
                       env={k: v for k, v in os.environ.items() if not k.startswith("LEAN_")})
        bindings = statement_bindings(json.loads(report_file.read_bytes()), sha(policy))
        patches = []
        hashes = {}
        for fw, binding in bindings.items():
            prefix = f"kernel/profiles/python/{fw}/"
            rule_path = prefix + "principal-read/RULES.json"
            require(sha(blob(repo, commit, rule_path)) == RULE_PINS[fw], "decision table changed")
            paths = [prefix + name for name in ("CLAIMS-TABLE.json", "PROFILE.json")]
            originals = [blob(repo, commit, path) for path in paths]
            updates = update_table(fw, *originals, binding)
            for path, old, new in zip(paths, originals, updates):
                patches.extend(difflib.diff_bytes(difflib.unified_diff, old.splitlines(True),
                               new.splitlines(True), b"a/" + path.encode(), b"b/" + path.encode()))
                hashes[path] = {"before": sha(old), "after": sha(new)}
        patch = b"".join(patches)
        (output / "principal-read-bindings.patch").write_bytes(patch)
        receipt = {"commit": commit, "proof_closure_sha256": SOURCE_SEAL, "bindings": bindings,
                   "files": hashes, "report_sha256": sha(report_file.read_bytes()), "patch_sha256": sha(patch)}
        (output / "BINDINGS.json").write_bytes(encoded(receipt))
        output.rename(dest)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path("."))
    parser.add_argument("--commit", required=True)
    parser.add_argument("--lean", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    if sys.platform != "linux":
        parser.error("Linux qualification host required")
    qualify(args.repo.resolve(), args.commit, args.lean.resolve(strict=True), args.out.absolute())


if __name__ == "__main__":
    main()
