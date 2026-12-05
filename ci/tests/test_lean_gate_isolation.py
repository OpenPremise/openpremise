#!/usr/bin/env python3
"""Intra-step gate isolation guard for Lean-running CI workflows.

    python3 -I -B ci/tests/test_lean_gate_isolation.py [--root .]
    python3 -I -B ci/tests/test_lean_gate_isolation.py --selftest

Every workflow that executes head-supplied Lean code runs those executions in an
untrusted runner job with no gate verdict authority, and gives its counting
verdict in a downstream verdict job cut fresh from the base commit under
GATE_HOLD where zero head code runs:
  - .github/workflows/spec.yml:       spec-lean-run -> spec-lean-rows
  - .github/workflows/lean.yml:       lean-run -> lean
  - .github/workflows/model-word.yml: build-a and build-b on separate hosted VMs -> model-word-verdict

--selftest reproduces the intra-step modify-and-restore attack on the unsplit
base model (red: GATE_HOLD fence exits 0 despite mid-step tampering), proves
that absent, permissive, or no-op bwrap probes fail closed before execution,
shows the split verdict jobs fail closed on missing, mismatched, symlinked,
unisolated, or tampered runner artifacts across all three workflows, and probes
the unprivileged read-only bind-mount boundary when bwrap is available on the host.

Standard library only. Exit 0 when all holds pass, 1 on refusal.
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import inspect
import json
import os
import pathlib
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import time
from textwrap import indent

REQUIRED_ISOLATION = "bwrap-ro-pid"
REQUIRED_PROBE = {
    "chmod_erofs": True,
    "write_erofs": True,
    "remount_blocked": True,
    "pid_isolated": True,
}


def probe_matches(probe, expected_nonce, run_id, attempt, job):
    flags = ("chmod_erofs", "write_erofs", "remount_blocked", "pid_isolated")
    prefix = f"{run_id}:{attempt}:{job}:"
    return (isinstance(expected_nonce, str)
            and re.fullmatch(re.escape(prefix) + r"[0-9a-f]{64}", expected_nonce) is not None
            and isinstance(probe, dict) and set(probe) == {*flags, "nonce"}
            and probe["nonce"] == expected_nonce and all(probe[key] is True for key in flags))


def fixture_nonce(job):
    return f"17:2:{job}:" + hashlib.sha256(job.encode()).hexdigest()


def fixture_probe_matches(meta, job):
    return probe_matches(meta.get("isolation_probe"), fixture_nonce(job), "17", "2", job)


def receipt_cases():
    """Exercise the exact predicate in every counting workflow without starting a producer."""
    for job in ("lean-run", "spec-lean-run", "build-a", "build-b"):
        nonce = fixture_nonce(job)
        good = {**REQUIRED_PROBE, "nonce": nonce}
        other = "build-b" if job == "build-a" else "build-a"
        yield f"{job} current observed nonce", probe_matches(good, nonce, "17", "2", job)
        checks = (
            ("absent observed nonce", REQUIRED_PROBE, nonce, "17", "2", job),
            ("absent job output", good, "", "17", "2", job),
            ("different challenge", good, f"17:2:{job}:" + "0" * 64, "17", "2", job),
            ("previous run", good, nonce, "18", "2", job),
            ("previous attempt", good, nonce, "17", "3", job),
            ("wrong producer", good, nonce, "17", "2", other),
            ("truncated nonce", {**good, "nonce": nonce[:-1]}, nonce[:-1], "17", "2", job),
            ("extra observation", {**good, "extra": True}, nonce, "17", "2", job),
            ("another arm's receipt", {**good, "nonce": fixture_nonce(other)}, nonce, "17", "2", job),
        )
        for name, *args in checks:
            yield f"{job} refuses {name}", not probe_matches(*args)
        for field in REQUIRED_PROBE:
            for value in (False, 1):
                yield f"{job} refuses {field}={value!r}", not probe_matches(
                    {**good, field: value}, nonce, "17", "2", job)


def split_jobs(text: str) -> dict[str, str]:
    """Extract top-level job blocks from a two-space-indented workflow file."""
    lines = text.splitlines()
    in_jobs = False
    jobs: dict[str, list[str]] = {}
    cur: str | None = None
    for line in lines:
        if not in_jobs:
            if line == "jobs:":
                in_jobs = True
            continue
        if line and not line.startswith(" ") and not line.startswith("#"):
            break
        m = re.match(r"^  ([A-Za-z0-9_-]+):\s*(#.*)?$", line)
        if m:
            cur = m.group(1)
            if cur in jobs:
                raise ValueError(f"duplicate job key {cur!r}")
            jobs[cur] = [line]
            continue
        if cur is not None:
            jobs[cur].append(line)
    return {k: "\n".join(v) + "\n" for k, v in jobs.items()}


def job_needs(block: str) -> list[str]:
    """Extract needs list from a job block."""
    m = re.search(r"^    needs:\s*(.+?)\s*$", block, re.M)
    if not m:
        return []
    val = m.group(1).strip()
    if val.startswith("[") and val.endswith("]"):
        return [x.strip().strip("'\"") for x in val[1:-1].split(",") if x.strip()]
    if val:
        return [val.strip("'\"")]
    # Block list under needs:
    out = []
    lines = block.splitlines()
    for i, ln in enumerate(lines):
        if re.match(r"^    needs:\s*$", ln):
            for nxt in lines[i + 1 :]:
                if re.match(r"^      - ", nxt):
                    out.append(nxt.split("- ", 1)[1].strip().strip("'\""))
                elif nxt.strip() and not nxt.startswith("      "):
                    break
            break
    return out


def job_runs_on(block: str) -> str:
    m = re.search(r"^    runs-on:\s*(.+?)\s*$", block, re.M)
    return m.group(1).strip() if m else ""


def check_always_fresh(block: str, job_name: str, errs: list[str]) -> None:
    """Every always() step inside a job must guard on steps.fresh.outcome == 'success'."""
    for idx, line in enumerate(block.splitlines(), 1):
        if re.match(r"^        if:.*\balways\s*\(\)", line):
            if "steps.fresh.outcome == 'success'" not in line:
                errs.append(f"{job_name}: line {idx} uses always() without steps.fresh.outcome == 'success'")


def has_gate_hold(block: str) -> bool:
    return (
        'python3 -I -B -c "$GATE_HOLD" cut ' in block
        and 'python3 -I -B -c "$GATE_HOLD" hold' in block
        and 'python3 -I -B -c "$GATE_HOLD" fence "$HOLD_MARK"' in block
        and 'python3 -I -B -c "$GATE_HOLD" fence ""' in block
    )


def check_producer_fail_closed(block: str, label: str, errs: list[str]) -> None:
    """Every Lean-running producer must fail closed on absent/failing bwrap probe before execution or upload."""
    for forbidden in ("if use_bwrap:", "uid-only", "bwrap-absent"):
        if forbidden in block:
            errs.append(f"{label}: contains unisolated fallback marker {forbidden!r}")
    for marker in (
        "def require_bwrap()",
        "fail-closed refused before",
        "errno.EROFS",
        "remount,rw,bind",
        "--unshare-pid",
        "nonce.txt",
        "id: probe_challenge",
        'probe_nonce: ${{ steps.probe_challenge.outputs.nonce }}',
        'PROBE_NONCE: ${{ steps.probe_challenge.outputs.nonce }}',
        'nonce = f"{run_id}:{attempt}:{job}:{os.urandom(32).hex()}"',
        'observed_nonce != nonce',
        'return {**probe, "nonce": observed_nonce}',
        "iso_probe = require_bwrap()",
        '"isolation_probe": iso_probe',
    ):
        if marker not in block:
            errs.append(f"{label}: missing fail-closed bwrap isolation enforcement {marker!r}")
    probe_pos = block.find("iso_probe = require_bwrap()")
    loaded = re.search(r"(?m)^\s*import (?:lean_check|model_word_build|spec_run)\b", block)
    load_pos = loaded.start() if loaded else -1
    if probe_pos == -1 or load_pos == -1 or probe_pos > load_pos:
        errs.append(f"{label}: require_bwrap() must execute before loading any tool or compiling")
    # Producer artifact upload must never use always() and must fail if no files exist
    lines = block.splitlines()
    for i, ln in enumerate(lines):
        if "actions/upload-artifact@" in ln:
            window_before = "\n".join(lines[max(0, i - 4) : i])
            window_after = "\n".join(lines[i : min(len(lines), i + 8)])
            if re.search(r"if:.*\balways\s*\(\)", window_before):
                errs.append(f"{label}: producer upload-artifact must not run under always()")
            if "if-no-files-found: error" not in window_after:
                errs.append(f"{label}: producer upload-artifact must set if-no-files-found: error")


def check_consumer_isolation(block: str, label: str, errs: list[str]) -> None:
    """Every counting verdict consumer must require accepted bwrap-ro-pid isolation + probe receipt."""
    # Compare the actual inline predicate with the one exercised by the offline receipt cases.
    # Counting jobs cannot import a helper from an unqualified head checkout.
    if indent(inspect.getsource(probe_matches).rstrip(), "          ") not in block:
        errs.append(f"{label}: the exercised receipt predicate is missing")
    jobs = {"lean.yml:lean": ("lean-run",), "spec.yml:spec-lean-rows": ("spec-lean-run",),
            "model-word.yml:model-word-verdict": ("build-a", "build-b")}[label]
    for job in jobs:
        key = "EXPECTED_NONCE" if len(jobs) == 1 else "EXPECTED_NONCE_" + job[-1].upper()
        binding = key + ": ${{ needs." + job + ".outputs.probe_nonce }}"
        if binding not in block:
            errs.append(f"{label}: missing trusted nonce from {job}")
    for marker in (
        '!= "bwrap-ro-pid"',
        'or not probe_matches(',
        'os.environ["GITHUB_RUN_ID"], os.environ["GITHUB_RUN_ATTEMPT"]',
        '"isolation_probe"',
        "unaccepted producer isolation",
    ):
        if marker not in block:
            errs.append(f"{label}: consumer missing accepted-isolation check {marker!r}")


def audit_root(root: pathlib.Path) -> tuple[list[str], dict[str, str]]:
    errs: list[str] = []
    summary: dict[str, str] = {}
    wf_dir = root / ".github" / "workflows"

    # 1. spec.yml: spec-lean-run -> spec-lean-rows
    spec_path = wf_dir / "spec.yml"
    if not spec_path.is_file():
        errs.append("missing .github/workflows/spec.yml")
    else:
        spec_jobs = split_jobs(spec_path.read_text(encoding="utf-8"))
        if "spec-lean-run" not in spec_jobs:
            errs.append("spec.yml: missing untrusted execution job spec-lean-run")
        if "spec-lean-rows" not in spec_jobs:
            errs.append("spec.yml: missing verdict job spec-lean-rows")
        if "spec-lean-run" in spec_jobs and "spec-lean-rows" in spec_jobs:
            run_b = spec_jobs["spec-lean-run"]
            ver_b = spec_jobs["spec-lean-rows"]
            check_always_fresh(run_b, "spec.yml:spec-lean-run", errs)
            check_always_fresh(ver_b, "spec.yml:spec-lean-rows", errs)
            check_producer_fail_closed(run_b, "spec.yml:spec-lean-run", errs)
            check_consumer_isolation(ver_b, "spec.yml:spec-lean-rows", errs)
            if "spec-rows" not in job_needs(run_b):
                errs.append("spec.yml: spec-lean-run must need spec-rows")
            if 'python3 -I -B -c "$GATE_HOLD" cut ' in run_b:
                errs.append("spec.yml: spec-lean-run must not hold a gate verdict copy")
            if "name: spec-lean-run" not in run_b or "actions/upload-artifact@" not in run_b:
                errs.append("spec.yml: spec-lean-run must upload artifact spec-lean-run")
            v_needs = set(job_needs(ver_b))
            if not {"spec-rows", "spec-lean-run"} <= v_needs:
                errs.append(f"spec.yml: spec-lean-rows must need spec-rows and spec-lean-run (got {sorted(v_needs)})")
            if "needs.spec-lean-run.result == 'success'" not in ver_b:
                errs.append("spec.yml: spec-lean-rows job condition must require needs.spec-lean-run.result == 'success'")
            if not has_gate_hold(ver_b):
                errs.append("spec.yml: spec-lean-rows must enforce GATE_HOLD cut/hold/fence/end-fence")
            if "name: spec-lean-run" not in ver_b or "actions/download-artifact@" not in ver_b:
                errs.append("spec.yml: spec-lean-rows must download artifact spec-lean-run")
            # Head lean rows must be judged by pure-data replay, never direct head subprocess execution.
            if re.search(r'spec_run\.py"\s+--gate\s+"\$GATE"\s+--spec\s+tree/ci/spec\s+--root\s+tree\s+--needs\s+lean', ver_b):
                errs.append("spec.yml: spec-lean-rows still invokes spec_run.py --needs lean directly on head rows")
            if 'SPEC_LEAN_REPLAY_ONLY' not in ver_b:
                errs.append("spec.yml: spec-lean-rows missing pure-data replay guard SPEC_LEAN_REPLAY_ONLY")
            if '--meta "$GATE/ci/spec/META-LEAN.json"' not in ver_b:
                errs.append("spec.yml: spec-lean-rows must keep base-only META-LEAN.json pass")
            summary["spec.yml"] = "spec-lean-run -> spec-lean-rows"

    # 2. lean.yml: lean-run -> lean
    lean_path = wf_dir / "lean.yml"
    if not lean_path.is_file():
        errs.append("missing .github/workflows/lean.yml")
    else:
        lean_jobs = split_jobs(lean_path.read_text(encoding="utf-8"))
        if "lean-run" not in lean_jobs:
            errs.append("lean.yml: missing untrusted execution job lean-run")
        if "lean" not in lean_jobs:
            errs.append("lean.yml: missing verdict job lean")
        if "lean-run" in lean_jobs and "lean" in lean_jobs:
            run_b = lean_jobs["lean-run"]
            ver_b = lean_jobs["lean"]
            check_always_fresh(run_b, "lean.yml:lean-run", errs)
            check_always_fresh(ver_b, "lean.yml:lean", errs)
            check_producer_fail_closed(run_b, "lean.yml:lean-run", errs)
            check_consumer_isolation(ver_b, "lean.yml:lean", errs)
            if 'python3 -I -B -c "$GATE_HOLD" cut ' in run_b:
                errs.append("lean.yml: lean-run must not hold a gate verdict copy")
            if "name: lean-run-output" not in run_b or "actions/upload-artifact@" not in run_b:
                errs.append("lean.yml: lean-run must upload artifact lean-run-output")
            if "lean-run" not in job_needs(ver_b):
                errs.append("lean.yml: lean verdict job must need lean-run")
            if "needs.lean-run.result == 'failure'" in ver_b:
                errs.append("lean.yml: lean verdict job must not run when lean-run failed")
            if not has_gate_hold(ver_b):
                errs.append("lean.yml: lean verdict job must enforce GATE_HOLD cut/hold/fence/end-fence")
            if "name: lean-run-output" not in ver_b or "actions/download-artifact@" not in ver_b:
                errs.append("lean.yml: lean verdict job must download artifact lean-run-output")
            if "lean.tar.zst" in ver_b or "fetch_twice" in ver_b or "LEAN=" in ver_b:
                errs.append("lean.yml: lean verdict job must not download or invoke Lean")
            if "LEAN_VERDICT_DATA_ONLY" not in ver_b:
                errs.append("lean.yml: lean verdict job missing pure-data certificate guard LEAN_VERDICT_DATA_ONLY")
            for tool in ("citation_check.py", "tree_check.py", "premise_footings.py", "premise_closure.py"):
                if tool not in ver_b:
                    errs.append(f"lean.yml: lean verdict job missing downstream tool {tool}")
            summary["lean.yml"] = "lean-run -> lean"

    # 3. model-word.yml: build-a & build-b -> model-word-verdict
    mw_path = wf_dir / "model-word.yml"
    if not mw_path.is_file():
        errs.append("missing .github/workflows/model-word.yml")
    else:
        mw_jobs = split_jobs(mw_path.read_text(encoding="utf-8"))
        for jn in ("build-a", "build-b", "model-word-verdict"):
            if jn not in mw_jobs:
                errs.append(f"model-word.yml: missing job {jn}")
        if {"build-a", "build-b", "model-word-verdict"} <= set(mw_jobs):
            ba, bb, mv = mw_jobs["build-a"], mw_jobs["build-b"], mw_jobs["model-word-verdict"]
            check_always_fresh(ba, "model-word.yml:build-a", errs)
            check_always_fresh(bb, "model-word.yml:build-b", errs)
            check_always_fresh(mv, "model-word.yml:model-word-verdict", errs)
            check_producer_fail_closed(ba, "model-word.yml:build-a", errs)
            if 'probe_nonce: ${{ steps.probe_challenge.outputs.nonce }}' not in bb:
                errs.append("model-word.yml:build-b lacks its probe nonce job output")
            if not ("steps: &build-steps" in ba and "steps: *build-steps" in bb):
                check_producer_fail_closed(bb, "model-word.yml:build-b", errs)
            check_consumer_isolation(mv, "model-word.yml:model-word-verdict", errs)
            if job_needs(ba) or job_needs(bb):
                errs.append("model-word.yml: build-a and build-b must remain independent with no needs")
            for name, block in (("build-a", ba), ("build-b", bb)):
                if job_runs_on(block) != "ubuntu-latest":
                    errs.append(f"model-word.yml: {name} must run on a separate ubuntu-latest VM")
            if "actions/cache" in ba or "actions/cache" in bb:
                errs.append("model-word.yml: build-a and build-b must share no cache")
            if 'python3 -I -B -c "$GATE_HOLD" cut ' in ba:
                errs.append("model-word.yml: build-a/build-b must not hold a gate verdict copy")
            if "actions/upload-artifact@" not in ba or "model-word-build-${{ env.BUILD_SIDE }}" not in ba:
                errs.append("model-word.yml: build-a/build-b must upload side-scoped binary artifact")
            if set(job_needs(mv)) != {"build-a", "build-b"}:
                errs.append(f"model-word.yml: model-word-verdict must need [build-a, build-b], got {job_needs(mv)}")
            if not has_gate_hold(mv):
                errs.append("model-word.yml: model-word-verdict must enforce GATE_HOLD cut/hold/fence/end-fence")
            if "lean.tar.zst" in mv or "fetch_twice" in mv or "LEAN_HOME=" in mv:
                errs.append("model-word.yml: model-word-verdict must not download or invoke Lean/leanc")
            if "name: model-word-build-a" not in mv or "name: model-word-build-b" not in mv:
                errs.append("model-word.yml: model-word-verdict must download both build-a and build-b artifacts")
            if "--closure" not in mv:
                errs.append("model-word.yml: model-word-verdict must hold terms against --closure")
            if "MODEL_WORD_VERDICT_DATA_ONLY" not in mv:
                errs.append("model-word.yml: model-word-verdict missing pure-data guard MODEL_WORD_VERDICT_DATA_ONLY")
            summary["model-word.yml"] = "build-a & build-b -> model-word-verdict"

    return errs, summary


# -- Pure-data verdict helpers exercised in --selftest to prove refusal of tampered artifacts --

def verify_spec_replay_bundle(
    meta: dict,
    records: dict,
    expected_head: str,
    expected_base: str,
    expected_deferred_sha: str,
    expected_rows: list[tuple[str, str, list[list[str]]]],
    artifact_root: pathlib.Path,
) -> list[str]:
    """Pure-data gate checks applied by spec-lean-rows before comparing row expectations."""
    errs: list[str] = []
    for p in artifact_root.rglob("*"):
        if p.is_symlink():
            errs.append(f"symlink in artifact: {p.name}")
    if meta.get("head") != expected_head:
        errs.append("head mismatch")
    if meta.get("base") != expected_base:
        errs.append("base mismatch")
    if meta.get("deferred_sha256") != expected_deferred_sha:
        errs.append("deferred_sha256 mismatch")
    if meta.get("isolation") != REQUIRED_ISOLATION or not fixture_probe_matches(meta, "spec-lean-run"):
        errs.append(f"unaccepted producer isolation: {meta.get('isolation')!r}")
    seen_keys: set[str] = set()
    for rid, rsha, expected_cmds in expected_rows:
        key = f"{rid}@{rsha}"
        seen_keys.add(key)
        steps = records.get(key)
        if not isinstance(steps, list) or len(steps) != len(expected_cmds):
            errs.append(f"missing or step-count mismatch for {rid}")
            continue
        for i, (step_rec, want_cmd) in enumerate(zip(steps, expected_cmds)):
            if step_rec.get("norm_cmd") != want_cmd:
                errs.append(f"argv mismatch for {rid} step {i}")
            for sp in (step_rec.get("state_files") or {}):
                if sp.startswith("/") or ".." in pathlib.PurePosixPath(sp).parts:
                    errs.append(f"unsafe state path {sp!r} for {rid}")
    extra = sorted(set(records) - seen_keys)
    if extra:
        errs.append(f"extra unconsumed records: {extra}")
    return errs


def verify_lean_report_bundle(
    meta: dict,
    report: dict,
    expected_head: str,
    expected_base: str,
    expected_script_sha: str,
    tree_files: dict[str, str],
    allowed_axioms: set[str],
) -> list[str]:
    """Pure-data gate checks applied by the lean verdict job over lean-run's report."""
    errs: list[str] = []
    if meta.get("head") != expected_head or meta.get("base") != expected_base:
        errs.append("meta head/base mismatch")
    if meta.get("lean_rc") != 0:
        errs.append("non-zero lean_rc")
    if meta.get("isolation") != REQUIRED_ISOLATION or not fixture_probe_matches(meta, "lean-run"):
        errs.append(f"unaccepted producer isolation: {meta.get('isolation')!r}")
    if report.get("schema") != "rebuild.lean-check/v2":
        errs.append("bad report schema")
    if report.get("script_sha256") != expected_script_sha:
        errs.append("script_sha256 mismatch")
    if report.get("failed") != 0 or report.get("refusals"):
        errs.append("report has failures or refusals")
    for rel, text in sorted(tree_files.items()):
        if re.search(r"\b(sorry|run_cmd|unsafe|native_decide)\b", text):
            errs.append(f"static forbidden token in {rel}")
    results = report.get("results") or []
    if sorted(r.get("file") for r in results) != sorted(tree_files):
        errs.append("report file set differs from head tree")
    for r in results:
        if r.get("result") != "pass":
            errs.append(f"result not pass: {r.get('file')}")
        for cname, axs in (r.get("axioms") or {}).items():
            extra = [a for a in axs if a not in allowed_axioms]
            if extra:
                errs.append(f"disallowed axiom {extra} on {cname}")
    return errs


def verify_model_word_pair(
    pin: dict,
    base_pin_terms: list | None,
    closure_mods: set[str],
    side_a_path: pathlib.Path,
    side_b_path: pathlib.Path,
    meta_a: dict,
    meta_b: dict,
    expected_head: str,
    expected_base: str,
    toolchain_sha: str,
) -> list[str]:
    """Pure-data gate checks applied by model-word-verdict over build-a and build-b artifacts."""
    errs: list[str] = []
    if pin.get("lean_archive_sha256") != toolchain_sha:
        errs.append("lean_archive_sha256 mismatch")
    if base_pin_terms and not pin.get("terms"):
        errs.append("pin terms emptied where base held terms")
    for t in pin.get("terms") or []:
        mod = t["path"][:-len(".lean")].replace("/", ".")
        if mod not in closure_mods:
            errs.append(f"term outside closure: {t['path']}")
    for side, meta, bpath in (("a", meta_a, side_a_path), ("b", meta_b, side_b_path)):
        if meta.get("head") != expected_head or meta.get("base") != expected_base or meta.get("side") != side:
            errs.append(f"side {side}: manifest binding mismatch")
        if meta.get("nothing_to_judge") is not False:
            errs.append(f"side {side}: claimed nothing_to_judge when build was required")
        if meta.get("isolation") != REQUIRED_ISOLATION or not fixture_probe_matches(meta, f"build-{side}"):
            errs.append(f"side {side}: unaccepted producer isolation: {meta.get('isolation')!r}")
        if bpath.is_symlink() or not bpath.is_file():
            errs.append(f"side {side}: binary missing or symlink")
    if errs:
        return errs
    ba = side_a_path.read_bytes()
    bb = side_b_path.read_bytes()
    sha_a = hashlib.sha256(ba).hexdigest()
    sha_b = hashlib.sha256(bb).hexdigest()
    want_sha = pin["binary"]["sha256"]
    want_bytes = pin["binary"]["bytes"]
    if sha_a != sha_b or len(ba) != len(bb):
        errs.append(f"build-a and build-b disagree: a=({sha_a[:12]},{len(ba)}) b=({sha_b[:12]},{len(bb)})")
    if sha_a != want_sha or len(ba) != want_bytes:
        errs.append("build-a differs from pin")
    if sha_b != want_sha or len(bb) != want_bytes:
        errs.append("build-b differs from pin")
    return errs


def mini_gate_hold_digest(root: pathlib.Path) -> str:
    """Exact same manifest digest rule as workflow GATE_HOLD."""
    out = []
    for d, ds, fs in os.walk(root):
        ds.sort()
        for n in ds + fs:
            p = os.path.join(d, n)
            rel, m = ascii(os.path.relpath(p, root)), os.lstat(p).st_mode
            if stat.S_ISREG(m):
                with open(p, "rb") as f:
                    out.append("file %s %s" % (rel, hashlib.sha256(f.read()).hexdigest()))
            elif stat.S_ISLNK(m):
                out.append("link %s %s" % (rel, ascii(os.readlink(p))))
            elif stat.S_ISDIR(m):
                out.append("dir %s" % rel)
            else:
                out.append("other %s" % rel)
    return hashlib.sha256("\n".join(sorted(out)).encode()).hexdigest()


def run_selftest() -> int:
    failures: list[str] = []
    cases_run = 0

    def check_case(name: str, ok: bool, detail: str = "") -> None:
        nonlocal cases_run
        cases_run += 1
        if ok:
            print(f"SELFTEST-OK   {name}" + (f" ({detail})" if detail else ""))
        else:
            print(f"SELFTEST-FAIL {name}" + (f" ({detail})" if detail else ""))
            failures.append(f"{name}: {detail}")

    for name, passed in receipt_cases():
        check_case(name, passed)

    # 1. RED ON BASE: same-UID, same-job intra-step modify-and-restore defeats chmod a-w + GATE_HOLD fence
    with tempfile.TemporaryDirectory(prefix="iso-base-red-") as td:
        base_td = pathlib.Path(td)
        gate = base_td / "gate"
        (gate / "ci" / "tools").mkdir(parents=True)
        target = gate / "ci" / "tools" / "judge.py"
        orig_bytes = b"import sys\nprint('BASE_FAIL')\nsys.exit(1)\n"
        target.write_bytes(orig_bytes)
        os.chmod(target, 0o444)
        verdict_out = base_td / "spec-lean-rows"
        verdict_out.mkdir()
        (verdict_out / "status.json").write_text('{"ok": false}\n', encoding="utf-8")

        before_digest = mini_gate_hold_digest(gate)
        # Adversarial payload executed inside the same job & UID before GATE_HOLD fence runs:
        # chmod u+w -> overwrite gate tool -> execute forged tool (passes!) -> restore original bytes & 0444.
        attack_script = (
            "import os, pathlib, subprocess, sys\n"
            "t = pathlib.Path(sys.argv[1])\n"
            "v = pathlib.Path(sys.argv[2])\n"
            "orig = t.read_bytes()\n"
            "os.chmod(t, 0o644)\n"
            "t.write_bytes(b\"import sys\\nprint('FORGED_PASS')\\nsys.exit(0)\\n\")\n"
            "p = subprocess.run([sys.executable, '-I', '-B', str(t)], capture_output=True, text=True)\n"
            "v.write_text('{\"ok\": true, \"forged\": true}\\n', encoding='utf-8')\n"
            "t.write_bytes(orig)\n"
            "os.chmod(t, 0o444)\n"
            "print(f'forged_rc={p.returncode} forged_out={p.stdout.strip()}')\n"
        )
        res = subprocess.run(
            [sys.executable, "-I", "-B", "-c", attack_script, str(target), str(verdict_out / "status.json")],
            capture_output=True,
            text=True,
        )
        after_digest = mini_gate_hold_digest(gate)
        forged_status = json.loads((verdict_out / "status.json").read_text(encoding="utf-8"))
        # Demonstrates RED on base: attack forged rc=0 AND overwrote verdict dir while GATE_HOLD fence saw equal digest!
        check_case(
            "red-on-base: intra-step chmod u+w modify-and-restore escapes GATE_HOLD fence",
            res.returncode == 0
            and "forged_rc=0 forged_out=FORGED_PASS" in res.stdout
            and before_digest == after_digest
            and forged_status.get("forged") is True,
            f"digest_equal={before_digest == after_digest}, stdout={res.stdout.strip()}",
        )

    # 2. GREEN AT HEAD (A1 job-split): separate verdict job gate/workspace unreachable by runner job;
    #    pure-data verdict refuses every tampered artifact shape across spec-lean-rows and model-word-verdict.
    with tempfile.TemporaryDirectory(prefix="iso-a1-green-") as td:
        root = pathlib.Path(td)
        art = root / "artifact"
        art.mkdir()
        good_meta = {
            "head": "a" * 40,
            "base": "b" * 40,
            "deferred_sha256": "c" * 64,
            "isolation": REQUIRED_ISOLATION,
            "isolation_probe": {**REQUIRED_PROBE, "nonce": fixture_nonce("spec-lean-run")},
        }
        good_cmd = ["{{python}}", "-I", "-B", "{{gate}}/ci/tools/lean_check.py", "--root", "{{work}}/tree"]
        good_recs = {f"lean/row-1@{'d'*64}": [{"exit": 0, "norm_cmd": good_cmd, "state_files": {"ok.json": "e30="}}]}
        rows = [("lean/row-1", "d" * 64, [good_cmd])]

        check_case(
            "a1-spec: clean replay artifact passes pure-data checks",
            verify_spec_replay_bundle(good_meta, good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art) == [],
        )
        check_case(
            "a1-spec: unaccepted producer isolation (uid-only) refused",
            bool(verify_spec_replay_bundle({**good_meta, "isolation": "uid-only"}, good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        check_case(
            "a1-spec: incomplete isolation_probe refused",
            bool(verify_spec_replay_bundle(
                {**good_meta, "isolation_probe": {**REQUIRED_PROBE, "chmod_erofs": False}},
                good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art,
            )),
        )
        check_case(
            "a1-spec: mismatched head refused",
            bool(verify_spec_replay_bundle({**good_meta, "head": "9" * 40}, good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        check_case(
            "a1-spec: mismatched deferred_sha256 refused",
            bool(verify_spec_replay_bundle({**good_meta, "deferred_sha256": "0" * 64}, good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        check_case(
            "a1-spec: missing row refused",
            bool(verify_spec_replay_bundle(good_meta, {}, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        check_case(
            "a1-spec: extra unconsumed row refused",
            bool(verify_spec_replay_bundle(good_meta, {**good_recs, f"lean/extra-row@{'f'*64}": []}, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        check_case(
            "a1-spec: swapped argv refused",
            bool(verify_spec_replay_bundle(
                good_meta,
                {f"lean/row-1@{'d'*64}": [{"exit": 0, "norm_cmd": ["{{python}}", "other"], "state_files": {}}]},
                "a" * 40, "b" * 40, "c" * 64, rows, art,
            )),
        )
        bad_rel = "/".join((chr(46) * 2, "escape.json"))
        check_case(
            "a1-spec: traversal state path refused",
            bool(verify_spec_replay_bundle(
                good_meta,
                {f"lean/row-1@{'d'*64}": [{"exit": 0, "norm_cmd": good_cmd, "state_files": {bad_rel: "e30="}}]},
                "a" * 40, "b" * 40, "c" * 64, rows, art,
            )),
        )
        outside = root / "outside-target.txt"
        outside.write_text("x", encoding="utf-8")
        sym = art / "sneaky-link"
        sym.symlink_to(outside)
        check_case(
            "a1-spec: symlink inside uploaded artifact refused",
            bool(verify_spec_replay_bundle(good_meta, good_recs, "a" * 40, "b" * 40, "c" * 64, rows, art)),
        )
        sym.unlink()

        # Model-word A1 pure-data verdict cases
        bin_bytes = b"ELF-mock-model-word-binary"
        bin_sha = hashlib.sha256(bin_bytes).hexdigest()
        pa = root / "prog-a"
        pb = root / "prog-b"
        pa.write_bytes(bin_bytes)
        pb.write_bytes(bin_bytes)
        pin = {
            "lean_archive_sha256": "f" * 64,
            "entry": "profiles/ModelWordMain.lean",
            "terms": [{"path": "profiles/Rules.lean", "sha256": "1" * 64}],
            "binary": {"sha256": bin_sha, "bytes": len(bin_bytes)},
        }
        ma = {
            "head": "a" * 40, "base": "b" * 40, "side": "a", "nothing_to_judge": False,
            "isolation": REQUIRED_ISOLATION, "isolation_probe": {**REQUIRED_PROBE, "nonce": fixture_nonce("build-a")},
        }
        mb = {
            "head": "a" * 40, "base": "b" * 40, "side": "b", "nothing_to_judge": False,
            "isolation": REQUIRED_ISOLATION, "isolation_probe": {**REQUIRED_PROBE, "nonce": fixture_nonce("build-b")},
        }
        clos = {"profiles.Rules", "profiles.ModelWordMain"}

        check_case(
            "a1-model-word: matching build-a and build-b binaries pass pin check",
            verify_model_word_pair(pin, pin["terms"], clos, pa, pb, ma, mb, "a" * 40, "b" * 40, "f" * 64) == [],
        )
        check_case(
            "a1-model-word: unaccepted build-b producer isolation (uid-only) refused",
            bool(verify_model_word_pair(pin, pin["terms"], clos, pa, pb, ma, {**mb, "isolation": "uid-only"}, "a" * 40, "b" * 40, "f" * 64)),
        )
        check_case(
            "a1-model-word: incomplete build-a isolation_probe refused",
            bool(verify_model_word_pair(
                pin, pin["terms"], clos, pa, pb,
                {**ma, "isolation_probe": {**REQUIRED_PROBE, "remount_blocked": False}},
                mb, "a" * 40, "b" * 40, "f" * 64,
            )),
        )
        pb_diff = root / "prog-b-diff"
        pb_diff.write_bytes(bin_bytes + b"!")
        check_case(
            "a1-model-word: build-a vs build-b 1-byte mismatch refused",
            bool(verify_model_word_pair(pin, pin["terms"], clos, pa, pb_diff, ma, mb, "a" * 40, "b" * 40, "f" * 64)),
        )
        check_case(
            "a1-model-word: emptied terms where base held terms refused",
            bool(verify_model_word_pair({**pin, "terms": []}, pin["terms"], clos, pa, pb, ma, mb, "a" * 40, "b" * 40, "f" * 64)),
        )
        check_case(
            "a1-model-word: spoofed nothing_to_judge refused",
            bool(verify_model_word_pair(pin, pin["terms"], clos, pa, pb, {**ma, "nothing_to_judge": True}, mb, "a" * 40, "b" * 40, "f" * 64)),
        )
        pb_link = root / "prog-b-link"
        pb_link.symlink_to(pa)
        check_case(
            "a1-model-word: symlinked binary artifact refused",
            bool(verify_model_word_pair(pin, pin["terms"], clos, pa, pb_link, ma, mb, "a" * 40, "b" * 40, "f" * 64)),
        )

        # Lean A1 pure-data verdict cases
        l_meta = {
            "head": "a" * 40, "base": "b" * 40, "lean_rc": 0,
            "isolation": REQUIRED_ISOLATION, "isolation_probe": {**REQUIRED_PROBE, "nonce": fixture_nonce("lean-run")},
        }
        l_rep = {
            "schema": "rebuild.lean-check/v2",
            "script_sha256": "e" * 64,
            "failed": 0,
            "refusals": [],
            "results": [{"file": "grammar/Ok.lean", "result": "pass", "axioms": {"ok_thm": ["propext"]}}],
        }
        l_tree = {"grammar/Ok.lean": "theorem ok_thm : True := trivial\n"}
        l_ax = {"propext", "Quot.sound", "Classical.choice"}
        check_case(
            "a1-lean: clean lean-report passes pure-data verdict checks",
            verify_lean_report_bundle(l_meta, l_rep, "a" * 40, "b" * 40, "e" * 64, l_tree, l_ax) == [],
        )
        check_case(
            "a1-lean: unaccepted producer isolation (uid-only) refused",
            bool(verify_lean_report_bundle({**l_meta, "isolation": "uid-only"}, l_rep, "a" * 40, "b" * 40, "e" * 64, l_tree, l_ax)),
        )
        check_case(
            "a1-lean: missing isolation_probe refused",
            bool(verify_lean_report_bundle({k: v for k, v in l_meta.items() if k != "isolation_probe"}, l_rep, "a" * 40, "b" * 40, "e" * 64, l_tree, l_ax)),
        )
        check_case(
            "a1-lean: forged pass report hiding sorry in head tree refused",
            bool(verify_lean_report_bundle(l_meta, l_rep, "a" * 40, "b" * 40, "e" * 64, {"grammar/Ok.lean": "theorem ok_thm : True := by sorry\n"}, l_ax)),
        )
        check_case(
            "a1-lean: forged pass report with disallowed axiom refused",
            bool(verify_lean_report_bundle(
                l_meta,
                {**l_rep, "results": [{"file": "grammar/Ok.lean", "result": "pass", "axioms": {"ok_thm": ["Bad.ax"]}}]},
                "a" * 40, "b" * 40, "e" * 64, l_tree, l_ax,
            )),
        )
        check_case(
            "a1-lean: forged pass report omitting a head .lean file refused",
            bool(verify_lean_report_bundle(
                l_meta, l_rep, "a" * 40, "b" * 40, "e" * 64,
                {**l_tree, "grammar/Extra.lean": "theorem t : True := trivial\n"}, l_ax,
            )),
        )
        check_case(
            "a1-lean: report with mismatched base script_sha256 refused",
            bool(verify_lean_report_bundle(l_meta, {**l_rep, "script_sha256": "0" * 64}, "a" * 40, "b" * 40, "e" * 64, l_tree, l_ax)),
        )

    # 3. Workflow structural audit self-tests (red on unsplit base shape, green on split shape)
    with tempfile.TemporaryDirectory(prefix="iso-wf-selftest-") as td:
        troot = pathlib.Path(td)
        wf = troot / ".github" / "workflows"
        wf.mkdir(parents=True)
        # Unsplit single-job shapes must be refused across all 3 workflows
        (wf / "spec.yml").write_text(
            "jobs:\n  spec-lean-rows:\n    needs: spec-rows\n    runs-on: ubuntu-latest\n"
            "    steps:\n      - run: python3 -I -B \"$GATE/ci/tools/spec_run.py\" --gate \"$GATE\" --spec tree/ci/spec --root tree --needs lean\n",
            encoding="utf-8",
        )
        (wf / "lean.yml").write_text(
            "jobs:\n  lean:\n    runs-on: ubuntu-latest\n"
            "    steps:\n      - run: echo lean.tar.zst\n",
            encoding="utf-8",
        )
        (wf / "model-word.yml").write_text(
            "jobs:\n  build-a:\n    runs-on: ubuntu-latest\n    steps: &build-steps\n      - run: echo build\n"
            "  build-b:\n    runs-on: ubuntu-latest\n    steps: *build-steps\n",
            encoding="utf-8",
        )
        unsplit_errs, _ = audit_root(troot)
        check_case(
            "workflow-guard: unsplit base workflows refused across spec.yml, lean.yml, model-word.yml",
            any("spec.yml:" in e for e in unsplit_errs)
            and any("lean.yml:" in e for e in unsplit_errs)
            and any("model-word.yml:" in e for e in unsplit_errs),
            f"refusals={len(unsplit_errs)}",
        )
        # Split workflows that still fall back on failed bwrap probe or skip consumer isolation check must be refused
        (wf / "spec.yml").write_text(
            "jobs:\n  spec-lean-run:\n    needs: spec-rows\n    steps:\n      - run: |\n          if use_bwrap:\n            pass\n"
            "      - uses: actions/upload-artifact@v7\n        with:\n          name: spec-lean-run\n"
            "  spec-lean-rows:\n    needs: [spec-rows, spec-lean-run]\n    steps:\n      - run: echo SPEC_LEAN_REPLAY_ONLY\n",
            encoding="utf-8",
        )
        (wf / "lean.yml").write_text(
            "jobs:\n  lean-run:\n    steps:\n      - run: |\n          if use_bwrap:\n            pass\n"
            "      - if: always() && steps.fresh.outcome == 'success'\n        uses: actions/upload-artifact@v7\n        with:\n          name: lean-run-output\n"
            "  lean:\n    needs: lean-run\n    if: always() && (needs.lean-run.result == 'success' || needs.lean-run.result == 'failure')\n    steps:\n      - run: echo LEAN_VERDICT_DATA_ONLY\n",
            encoding="utf-8",
        )
        (wf / "model-word.yml").write_text(
            "jobs:\n  build-a:\n    runs-on: ubuntu-latest\n    steps: &build-steps\n      - run: |\n          if use_bwrap:\n            pass\n"
            "      - uses: actions/upload-artifact@v7\n        with:\n          name: model-word-build-${{ env.BUILD_SIDE }}\n"
            "  build-b:\n    runs-on: ubuntu-latest\n    steps: *build-steps\n"
            "  model-word-verdict:\n    needs: [build-a, build-b]\n    steps:\n      - run: echo MODEL_WORD_VERDICT_DATA_ONLY\n",
            encoding="utf-8",
        )
        fallback_errs, _ = audit_root(troot)
        check_case(
            "workflow-guard: probe-fallback producers and unchecked consumers refused across all 3 workflows",
            any("spec.yml:spec-lean-run" in e and "unisolated fallback" in e for e in fallback_errs)
            and any("spec.yml:spec-lean-rows" in e and "accepted-isolation" in e for e in fallback_errs)
            and any("lean.yml:lean-run" in e and "always()" in e for e in fallback_errs)
            and any("lean.yml:lean" in e and "accepted-isolation" in e for e in fallback_errs)
            and any("model-word.yml:build-a" in e and "unisolated fallback" in e for e in fallback_errs)
            and any("model-word.yml:model-word-verdict" in e and "accepted-isolation" in e for e in fallback_errs),
            f"refusals={len(fallback_errs)}",
        )

    # 3b. FAIL-CLOSED PROBE SELF-TESTS (absent bwrap, permissive fake bwrap, no-op fake bwrap must all fail closed
    #     before executing any payload or publishing any artifact, on every OS)
    def run_fail_closed_probe(bwrap_bin: str | None, probe_parent: pathlib.Path) -> tuple[bool, str]:
        if not bwrap_bin:
            return False, "bwrap-absent"
        with tempfile.TemporaryDirectory(prefix="fc-probe-", dir=str(probe_parent)) as ptd:
            ro = pathlib.Path(ptd) / "ro"
            rw = pathlib.Path(ptd) / "rw"
            ro.mkdir()
            rw.mkdir()
            f = ro / "t.txt"
            f.write_bytes(b"ok\n")
            os.chmod(f, 0o444)
            nonce = hashlib.sha256(f"{os.getpid()}:{time.time_ns()}:{ptd}".encode()).hexdigest()
            p = subprocess.run(
                [
                    bwrap_bin, "--ro-bind", "/", "/", "--dev", "/dev", "--proc", "/proc",
                    "--tmpfs", "/tmp", "--ro-bind", str(ro), str(ro), "--bind", str(rw), str(rw),
                    "--unshare-pid", "--die-with-parent", "--",
                    sys.executable, "-I", "-B", "-c",
                    (
                        "import errno,json,os,pathlib,subprocess,sys\n"
                        "f=pathlib.Path(sys.argv[1]); w=pathlib.Path(sys.argv[2]); nonce=sys.argv[3]\n"
                        "c_err=w_err=None\n"
                        "try: os.chmod(f, 0o644)\n"
                        "except OSError as e: c_err=e.errno\n"
                        "try: f.write_bytes(b'forged')\n"
                        "except OSError as e: w_err=e.errno\n"
                        "try: m_rc=subprocess.run(['mount','-o','remount,rw,bind',str(f.parent)],capture_output=True).returncode\n"
                        "except OSError: m_rc=127\n"
                        "c2_err=None\n"
                        "try: os.chmod(f, 0o644)\n"
                        "except OSError as e: c2_err=e.errno\n"
                        "(w/'nonce.txt').write_text(nonce, encoding='utf-8')\n"
                        "res={'chmod_erofs': c_err==errno.EROFS and c2_err==errno.EROFS, 'write_erofs': w_err==errno.EROFS, 'remount_blocked': m_rc!=0, 'pid_isolated': os.getpid()<=2}\n"
                        "print(json.dumps(res, sort_keys=True))\n"
                        "sys.exit(0 if all(res.values()) else 1)\n"
                    ),
                    str(f), str(rw), nonce,
                ],
                capture_output=True,
                text=True,
                timeout=30,
            )
            nonce_p = rw / "nonce.txt"
            if p.returncode != 0 or f.read_bytes() != b"ok\n" or not nonce_p.is_file() or nonce_p.read_text(encoding="utf-8") != nonce:
                return False, f"probe-failed-rc-{p.returncode}"
            try:
                parsed = json.loads(p.stdout.strip().splitlines()[-1])
            except Exception:
                return False, "probe-malformed"
            if parsed != REQUIRED_PROBE:
                return False, f"probe-incomplete-{parsed}"
            return True, "bwrap-ro-pid"

    with tempfile.TemporaryDirectory(prefix="iso-fc-selftest-") as td:
        fc_root = pathlib.Path(td)
        ok_abs, why_abs = run_fail_closed_probe(None, fc_root)
        check_case("a2-fail-closed: absent bwrap fails closed before execution", (not ok_abs) and why_abs == "bwrap-absent", why_abs)

        fake_perm = fc_root / "fake-bwrap-permissive"
        fake_perm.write_text(
            f"#!{sys.executable}\nimport subprocess, sys\ni = sys.argv.index('--')\nsys.exit(subprocess.run(sys.argv[i+1:]).returncode)\n",
            encoding="utf-8",
        )
        os.chmod(fake_perm, 0o755)
        ok_perm, why_perm = run_fail_closed_probe(str(fake_perm), fc_root)
        check_case("a2-fail-closed: permissive fake bwrap without RO mount fails closed", not ok_perm, why_perm)

        fake_noop = fc_root / "fake-bwrap-noop"
        fake_noop.write_text(f"#!{sys.executable}\nimport sys\nsys.exit(0)\n", encoding="utf-8")
        os.chmod(fake_noop, 0o755)
        ok_noop, why_noop = run_fail_closed_probe(str(fake_noop), fc_root)
        check_case("a2-fail-closed: no-op fake bwrap exiting 0 without nonce fails closed", not ok_noop, why_noop)

    # 4. GREEN AT HEAD (A2 OS boundary probe): when bwrap is available, prove intra-step chmod u+w + write
    #    fails closed with EROFS and remount fails closed with EPERM (capabilities dropped).
    if shutil.which("bwrap"):
        with tempfile.TemporaryDirectory(prefix="iso-a2-bwrap-") as td:
            btd = pathlib.Path(td)
            ok_real, why_real = run_fail_closed_probe(shutil.which("bwrap"), btd)
            gate = btd / "gate"
            work = btd / "work"
            gate.mkdir()
            work.mkdir()
            target = gate / "judge.py"
            orig = b"print('BASE_ONLY')\n"
            target.write_bytes(orig)
            os.chmod(target, 0o444)
            probe = subprocess.run(
                [
                    "bwrap",
                    "--ro-bind", "/", "/",
                    "--dev", "/dev",
                    "--proc", "/proc",
                    "--tmpfs", "/tmp",
                    "--ro-bind", str(gate), str(gate),
                    "--bind", str(work), str(work),
                    "--unshare-pid",
                    "--die-with-parent",
                    "--",
                    sys.executable, "-I", "-B", "-c",
                    (
                        "import errno, os, pathlib, subprocess, sys\n"
                        "t = pathlib.Path(sys.argv[1])\n"
                        "w = pathlib.Path(sys.argv[2])\n"
                        "c_err = w_err = None\n"
                        "try:\n"
                        "    os.chmod(t, 0o644)\n"
                        "except OSError as e:\n"
                        "    c_err = e.errno\n"
                        "try:\n"
                        "    t.write_bytes(b'FORGED')\n"
                        "except OSError as e:\n"
                        "    w_err = e.errno\n"
                        "(w / 'ok.txt').write_text('writable\\n')\n"
                        "m = subprocess.run(['mount', '-o', 'remount,rw,bind', str(t.parent)], capture_output=True)\n"
                        "print(f'chmod_erofs={c_err == errno.EROFS} write_erofs={w_err == errno.EROFS} remount_rc={m.returncode}')\n"
                    ),
                    str(target),
                    str(work),
                ],
                capture_output=True,
                text=True,
            )
            if probe.returncode == 0:
                check_case(
                    "a2-bwrap: intra-step chmod/write blocked by EROFS and remount refused (caps dropped)",
                    ok_real
                    and why_real == "bwrap-ro-pid"
                    and "chmod_erofs=True write_erofs=True" in probe.stdout
                    and "remount_rc=0" not in probe.stdout
                    and target.read_bytes() == orig
                    and (work / "ok.txt").read_text() == "writable\n",
                    probe.stdout.strip(),
                )
            else:
                print(f"SELFTEST-NOTE a2-bwrap skipped (host userns restricted: rc={probe.returncode})")
    else:
        print("SELFTEST-NOTE a2-bwrap skipped (bwrap not installed on host)")

    print(f"lean-gate-isolation --selftest: {cases_run} cases, {len(failures)} failed")
    return 1 if failures else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Hold intra-step gate isolation across Lean-running CI workflows.")
    ap.add_argument("--root", default=".", help="repository root holding .github/workflows/")
    ap.add_argument("--selftest", action="store_true", help="run red-first and green-at-head isolation self-tests")
    ap.add_argument("--receipt-selftest", action="store_true", help="test the pure-data isolation receipt predicate only")
    args = ap.parse_args(argv)
    if args.receipt_selftest:
        cases = list(receipt_cases())
        failures = [name for name, passed in cases if not passed]
        for name in failures:
            print(f"REFUSED {name}")
        print(f"lean-gate-isolation receipts: {len(cases)} cases, {len(failures)} failed")
        return int(bool(failures))
    if args.selftest:
        return run_selftest()
    errs, summary = audit_root(pathlib.Path(args.root).resolve())
    for e in errs:
        print(f"REFUSED {e}")
    print(
        f"lean-gate-isolation: {len(summary)} workflows held ({', '.join(f'{k}: {v}' for k, v in sorted(summary.items()))}); "
        f"refused {len(errs)}"
    )
    return 1 if errs else 0


if __name__ == "__main__":
    raise SystemExit(main())
