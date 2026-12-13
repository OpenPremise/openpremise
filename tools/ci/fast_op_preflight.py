#!/usr/bin/env python3
"""Fast local smoke for trusted, committed OpenPremise changes. Run from the repository root.

Once per anchor, after building the locked release kernel and running lean_check
on the CI overlay (stage_oppacks.py --scope lean in a disposable copy):
  python3.14 -IBS tools/ci/fast_op_preflight.py --state ../smoke.json \
    --prepare "$(git rev-parse HEAD)" --base "$PR_BASE" --lean-report ../lean-report.json \
    --kernel target/release/assure-kernel
Preparation runs the full boundary gate. To reuse independent CI results from this
exact clean commit, also supply --boundary-report ../boundary.json. The operator
must authenticate all imported artifacts and their source commit before preparation.
Keep the printed state hash separately. Reuse on the anchor or a clean descendant:
  python3.14 -IBS tools/ci/fast_op_preflight.py --state ../smoke.json --sha256 "$STATE_SHA"

This is a development check, never release evidence. Reuses clean boundary findings
for unchanged paths only with identical inventory, manifest, scanner and interpreter.
Scopes changes to existing tool Python and ordinary text or JSON data. New paths,
mode changes, gate, model, compiler or kernel changes require fresh qualification.
Run full CI, including the whole input-road suite, before merging.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]
SELF = "tools/ci/fast_op_preflight.py"
MANIFEST = "ci/boundary/BOUNDARY.json"
AXIOMS = ["Classical.choice", "Quot.sound", "propext"]
SAMPLE = "2bd52ee06bd6394d21b1c5c35b0fd1239cfa76641ce9ba26eb7cbeb5cf8095e1"
PY = [sys.executable, "-IBS"]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def git(*args):
    return subprocess.check_output(["git", "--no-replace-objects", *args], text=True).strip()


def clean():
    require(not git("status", "--porcelain", "--untracked-files=all"), "commit changes before checking HEAD")
    require(all(row.startswith("H ") for row in git("ls-files", "-v", "-z").split("\0") if row),
            "sparse or assume-unchanged checkout")
    return git("rev-parse", "HEAD")


def run(*args):
    subprocess.run(args, check=True)


def prepare(a, head):
    require(a.prepare == head and a.base and a.kernel and a.lean_report, "need exact HEAD, base, kernel and Lean report")
    require(git("rev-parse", "--verify", a.base + "^{commit}") == a.base != head, "need strict PR base id")
    git("merge-base", "--is-ancestor", a.base, head)
    require(not git("diff", "--name-only", a.base, head, "--", MANIFEST, "ci/tools/boundary.py",
                    "ci/tools/iplit.py", "ci/tools/lean_check.py", "ci/tools/citation_check.py",
                    "ci/tools/premise_footings.py", "ci/tools/tree_check.py"), "gate drift from PR base")
    lean = json.loads(a.lean_report.read_bytes())
    files = set(git("ls-files", "*.lean").splitlines())
    # CI links each pack's proof to its declared profile and OppackSources.
    # Those generated modules need not be tracked in the clean checkout.
    links = {}
    for name in sorted(files):
        if name.startswith("packs/"):
            term = json.loads(Path(name).with_name("OPPACK.json").read_bytes())["term"]
            links[name] = "claims/OppackSources/" + Path(term).name
            files.update((term, links[name], "profiles/OppackModules.lean"))
    require(lean.get("pack_proof_modules", {}) == links, "Lean pack links differ")
    rows = lean["results"]
    require(lean["schema"] == "rebuild.lean-check/v2" and "4.35.0" in lean["lean_version"]
            and lean["script_sha256"] == sha("ci/tools/lean_check.py")
            and not (lean["refusals"] or lean["premises_problems"] or lean["failed"] or lean["not_finished"])
            and rows and len(rows) == lean["passed"] == lean["files"]
            and {r["file"] for r in rows} | set(lean.get("pack_proof_modules", {})) == files
            and all(r["result"] == "pass" and all(set(x) <= set(AXIOMS) for x in r["axioms"].values())
                    for r in rows), "wrong or incomplete Lean report")
    report = a.boundary_report
    if not report:
        report = a.state.with_suffix(".boundary.json")
        require(not report.exists(), "choose a fresh state path")
        run(*PY, "ci/tools/boundary.py", "--repo", ".", "--manifest", MANIFEST, "--out", report)
    b = json.loads(report.read_bytes())
    require(b["schema"] == "assure-core.boundary-report/v1" and b["manifest_sha256"] == sha(MANIFEST)
            and b["files"] == len(git("ls-files").splitlines()) and b["files_read"] == b["open_files"]
            and b["refused"] == [] and b["edges_checked"] > 0, "incomplete boundary report")
    require(clean() == head, "checkout changed during preparation")
    paths = {"boundary": report, "lean": a.lean_report, "kernel": a.kernel}
    state = {"version": 1, "anchor": head, "base": a.base, "python": sys.version, "runner": sha(SELF),
             "inputs": {k: [str(p.resolve()), sha(p)] for k, p in paths.items()}}
    with a.state.open("x") as out:
        json.dump(state, out, sort_keys=True)
    print(f"Prepared anchor {head} state sha256={sha(a.state)}")


def boundary_delta(anchor, head):
    from ci.tools import boundary
    git("merge-base", "--is-ancestor", anchor, head)
    require(not git("diff", "--no-renames", "--summary", anchor, head),
            "path inventory or modes changed, rerun full gates")
    paths = set(git("diff", "--name-only", "-z", anchor, head).split("\0")) - {""}
    # Always exercise the real reader on this runner. Its import resolution sees
    # every tracked path. No synthetic tree, modified rule, or exemption is used.
    guard = boundary.Guard(ROOT, MANIFEST)
    for p in sorted(paths | {SELF}):
        require(p in guard.tracked and guard.side(p) == "open" and not guard.is_public(p)
                and p.startswith(("tools/", "kernel/roads/", "premises/footings/"))
                and p.endswith((".json", ".md", ".txt", ".py")), f"full checks required for {p}")
        data = Path(p).read_bytes().decode("utf-8")
        if p.endswith(".py"):
            guard.read_python(p, data)
        else:
            guard.check_text_tokens(data, p)
    for r in guard.refused:
        print("REFUSED", r["rule"], r["path"], r["line"], r["target"])
    print(f"boundary.py incremental anchor={anchor} changed={len(paths)} refused={len(guard.refused)}")
    require(not guard.refused, "boundary refused")


def kernel_smoke(kernel, tmp):
    pinned = tmp / "pinned"
    sample = Path("kernel/samples/pg-declared/collected/administrators-only")
    run(*PY, "tools/profile_folder.py", "lay", "--repo", ".", "--profile", "pg-declared",
        "--served", "yes", "--out", pinned)
    out = tmp / "out"
    out.mkdir()
    run(kernel, "check", "--profile", "pg-declared", "--snapshot", sample / "bundle/raw/catalog_snapshot.json",
        "--declaration", sample / "declaration.json", "--side-file", sample / "bundle/COLLECTION-SIDECAR.json",
        "--pinned", pinned, "--out", out / "claims.json")
    require(sha(out / "claims.json") == SAMPLE, "kernel sample verdict changed")
    print(f"assure-kernel pg-declared 40 claims, 3 holds, 37 unresolved sha256={SAMPLE}")


def smoke(a, head, tmp):
    require(sha(a.state) == a.sha256, "state hash mismatch")
    state = json.loads(a.state.read_bytes())
    require(state["version"] == 1 and state["runner"] == sha(SELF) and state["python"] == sys.version,
            "runner or Python changed")
    files = {}
    for key, (path, digest) in state["inputs"].items():
        require(sha(path) == digest, f"{key} hash mismatch")
        files[key] = path
    boundary_delta(state["anchor"], head)
    # The committed checker spells refuse-stale by omitting --report-stale.
    cites = tmp / "citations.json"
    run(*PY, "ci/tools/citation_check.py", "--repo", ".", "--out", cites)
    c = json.loads(cites.read_bytes())
    require(c["head"] == head and not c["report_stale"] and c["stale_count"] == c["count"] == 0,
            "strict citations required")
    axioms = tmp / "axioms.json"
    axioms.write_text(json.dumps(AXIOMS))
    suite = "tools.tests.test_input_road."
    with ThreadPoolExecutor(4) as pool:
        jobs = [
            pool.submit(run, *PY, "ci/tools/premise_footings.py", "check", "--repo", "."),
            pool.submit(run, *PY, "ci/tools/tree_check.py", "--repo", ".", "--lean-report", files["lean"],
                        "--base", state["base"], "--axioms", axioms, "--out", tmp / "tree.json"),
            pool.submit(run, sys.executable, "-EBS", "-m", "unittest", "-v", suite + "TreeRoads",
                        suite + "Refusals.test_collector_sha_mismatch", suite + "Messages"),
            pool.submit(kernel_smoke, files["kernel"], tmp),
        ]
        for job in jobs:
            job.result()
    require(clean() == head, "checkout changed during smoke")


def main():
    start = time.monotonic()
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--state", required=True, type=Path)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--prepare", metavar="HEAD")
    group.add_argument("--sha256", metavar="STATE_HASH")
    parser.add_argument("--base")
    for name in ("kernel", "lean-report", "boundary-report"):
        parser.add_argument("--" + name, type=Path)
    a = parser.parse_args()
    require(Path.cwd() == ROOT and not a.state.resolve().is_relative_to(ROOT), "run at root with external state")
    head = clean()
    print(f"OpenPremise preflight head={head}", flush=True)
    if a.prepare:
        prepare(a, head)
        return
    with tempfile.TemporaryDirectory() as scratch:
        smoke(a, head, Path(scratch))
    print(f"PASS local smoke elapsed={time.monotonic() - start:.3f}s")


if __name__ == "__main__":
    if not __package__:
        # Use a static module import from the trusted checkout, with user sites
        # and Python environment overrides disabled, like the input-road suite.
        sys.exit(subprocess.call([sys.executable, "-EBS", "-m", "tools.ci.fast_op_preflight", *sys.argv[1:]]))
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        sys.exit(f"REFUSED {exc}")
