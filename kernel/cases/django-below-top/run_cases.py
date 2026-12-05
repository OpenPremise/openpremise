#!/usr/bin/env python3
"""Run the 8 planted Django below-top claim-cause cases and compare against pinned documents/*.json + EXPECTED.txt.

    python3.14 -I -B kernel/cases/django-below-top/run_cases.py --kernel BIN --work WORK [--profile-repo REPO]
    python3.14 -I -B kernel/cases/django-below-top/run_cases.py --self-check
    python3.14 -I -B kernel/cases/django-below-top/run_cases.py --self-test-red

Standard library only.
"""
from __future__ import annotations

import argparse
import collections
import copy
import hashlib
import json
import pathlib
import shutil
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[2]


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def canonical_bytes(doc: dict) -> bytes:
    return (json.dumps(doc, indent=1, sort_keys=True) + "\n").encode("utf-8")


def read_sources(path: pathlib.Path) -> dict[str, bytes]:
    doc = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(doc, dict) or "SHA256SUMS" not in doc:
        raise ValueError(f"{path}: missing SHA256SUMS")
    out: dict[str, bytes] = {}
    expected: dict[str, str] = {}
    for line in doc["SHA256SUMS"]:
        line = line.strip()
        if not line:
            continue
        digest, rel = line.split("  ", 1)
        expected[rel] = digest
    for rel, lines in doc.items():
        if rel == "SHA256SUMS":
            continue
        raw = "\n".join(lines).encode("utf-8")
        if expected.get(rel) != sha256_bytes(raw):
            raise ValueError(f"{path}: sha256 mismatch for {rel}")
        out[rel] = raw
    if set(out.keys()) != set(expected.keys()):
        raise ValueError(f"{path}: SHA256SUMS key mismatch")
    return out


def parse_expected(path: pathlib.Path) -> dict[str, str]:
    out: dict[str, str] = {}
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line:
            continue
        digest, rel = line.split("  ", 1)
        out[rel] = digest
    return out


def lay_django(profile_repo: pathlib.Path, work: pathlib.Path) -> pathlib.Path:
    pin = work / "pin-python-django"
    if pin.exists():
        shutil.rmtree(pin)
    p = subprocess.run(
        [
            sys.executable, "-I", "-B",
            str(profile_repo / "tools/profile_folder.py"),
            "lay", "--repo", str(profile_repo),
            "--profile", "python/django", "--served", "yes",
            "--out", str(pin),
        ],
        cwd=str(profile_repo),
        capture_output=True,
        text=True,
        timeout=180,
    )
    if p.returncode != 0:
        raise RuntimeError(f"profile_folder lay failed: {p.stderr.strip()}")
    return pin


def extract_document(case_id: str, group: str, facts_doc, claims_doc: dict) -> dict:
    facts = facts_doc if isinstance(facts_doc, list) else (facts_doc.get("facts") or [])
    declared_roots = []
    modules = []
    syn_gaps = []
    settings_read = []
    routes_read = []
    for f in facts:
        if not isinstance(f, dict):
            continue
        k = f.get("kind")
        v = f.get("values") or {}
        if k == "pysyn.declared_import_root":
            declared_roots.append({"place": v.get("place"), "root": v.get("root"), "status": f.get("status")})
        elif k == "pysyn.module_name":
            modules.append({
                "is_package_init": v.get("is_package_init"),
                "module": v.get("module"),
                "parts": v.get("parts"),
                "path": v.get("path"),
                "root": v.get("root"),
                "status": f.get("status"),
            })
        elif k == "django.settings_state":
            settings_read.append(v.get("settings_read"))
        elif k == "django.listing_state":
            routes_read.append(v.get("routes_read"))
        elif k == "syn.gap":
            syn_gaps.append({
                "construct": v.get("construct"),
                "extent": v.get("extent"),
                "gap_reason": v.get("gap_reason"),
                "path": v.get("path"),
                "withholds_field": v.get("withholds_field"),
                "withholds_kind": v.get("withholds_kind"),
                "withholds_name": v.get("withholds_name"),
                "withholds_path": v.get("withholds_path"),
            })
    declared_roots.sort(key=lambda r: (str(r.get("place")), str(r.get("root"))))
    modules.sort(key=lambda r: (str(r.get("path")), str(r.get("module"))))
    syn_gaps.sort(
        key=lambda r: (
            str(r.get("construct")),
            str(r.get("withholds_kind")),
            str(r.get("withholds_name")),
            str(r.get("withholds_path")),
            str(r.get("path")),
            str(r.get("withholds_field")),
        )
    )
    syn_gap_counts = dict(sorted(collections.Counter(g["construct"] for g in syn_gaps).items()))
    ident1 = [c for c in claims_doc.get("claims", []) if c.get("obligation_id") == "IDENT-1"]
    if len(ident1) != 1:
        raise ValueError(f"{case_id}: expected 1 IDENT-1 claim, got {len(ident1)}")
    c = ident1[0]
    causes = c.get("gap_causes") or []
    claim_cause_counts = dict(sorted(collections.Counter(g.get("construct") for g in causes).items()))
    top_cause_counts = dict(
        sorted(collections.Counter(g.get("construct") for g in (claims_doc.get("gap_causes") or [])).items())
    )
    return {
        "case": case_id,
        "declared_import_roots": declared_roots,
        "group": group,
        "modules": modules,
        "primary_claim": {
            "answer_reason": c.get("answer_reason"),
            "answer_word": c.get("answer_word"),
            "gap_causes_construct_counts": claim_cause_counts,
            "gap_count": len(c.get("gaps") or []),
            "obligation_id": "IDENT-1",
            "reason": c.get("reason"),
            "word": c.get("word"),
        },
        "profile": "python/django",
        "routes_read": routes_read,
        "schema": "assure-core.cases.django-below-top.document/v1",
        "settings_read": settings_read,
        "syn_gap_construct_counts": syn_gap_counts,
        "syn_gaps": syn_gaps,
        "top_gap_causes_construct_counts": top_cause_counts,
    }


def compare_document(actual: dict, expected: dict, expected_sha: str) -> list[str]:
    errs: list[str] = []
    actual_raw = canonical_bytes(actual)
    actual_sha = sha256_bytes(actual_raw)
    if actual_sha != expected_sha:
        ap, ep = actual.get("primary_claim") or {}, expected.get("primary_claim") or {}
        for k in ("word", "reason", "answer_word", "answer_reason"):
            if ap.get(k) != ep.get(k):
                errs.append(f"{k}={ap.get(k)!r} != {ep.get(k)!r}")
        if ap.get("gap_causes_construct_counts") != ep.get("gap_causes_construct_counts"):
            errs.append(
                f"claim_gap_causes={ap.get('gap_causes_construct_counts')} != {ep.get('gap_causes_construct_counts')}"
            )
        ab = sorted(
            (g.get("withholds_name"), g.get("withholds_path"))
            for g in (actual.get("syn_gaps") or [])
            if g.get("construct") == "django.declared_module_below_top"
        )
        eb = sorted(
            (g.get("withholds_name"), g.get("withholds_path"))
            for g in (expected.get("syn_gaps") or [])
            if g.get("construct") == "django.declared_module_below_top"
        )
        if ab != eb:
            errs.append(f"django.declared_module_below_top pairs={ab} != {eb}")
        errs.append(f"sha256 {actual_sha} != {expected_sha}")
    return errs


def run_self_test_red(entries: list[dict], expected_map: dict[str, str]) -> int:
    by_id = {e["case"]: e for e in entries}

    def load_doc(cid: str) -> tuple[dict, str]:
        rel = by_id[cid]["document"]
        raw = (HERE / rel).read_bytes()
        return json.loads(raw.decode("utf-8")), expected_map[rel]

    tests = []

    # Mutation 1: drop django.declared_module_below_top on django-subpath-parent-unstated
    doc1, sha1 = load_doc("django-subpath-parent-unstated")
    mut1 = copy.deepcopy(doc1)
    mut1["primary_claim"]["reason"] = "answer_uncertain"
    mut1["primary_claim"]["answer_reason"] = "unread"
    mut1["primary_claim"]["gap_causes_construct_counts"] = {}
    mut1["syn_gaps"] = [g for g in mut1["syn_gaps"] if g["construct"] != "django.declared_module_below_top"]
    tests.append(("drop-below-top", "django-subpath-parent-unstated", mut1, doc1, sha1))

    # Mutation 2: drop second candidate on django-subpath-two-candidates
    doc2, sha2 = load_doc("django-subpath-two-candidates")
    mut2 = copy.deepcopy(doc2)
    mut2["primary_claim"]["gap_causes_construct_counts"] = {"django.declared_module_below_top": 1}
    tests.append(("drop-second-candidate", "django-subpath-two-candidates", mut2, doc2, sha2))

    # Mutation 3: inject spurious django.declared_module_below_top on django-missing-module-nowhere
    doc3, sha3 = load_doc("django-missing-module-nowhere")
    mut3 = copy.deepcopy(doc3)
    mut3["primary_claim"]["reason"] = "gap"
    mut3["primary_claim"]["answer_reason"] = None
    mut3["primary_claim"]["gap_causes_construct_counts"] = {"django.declared_module_below_top": 1}
    tests.append(("spurious-below-top-nowhere", "django-missing-module-nowhere", mut3, doc3, sha3))

    caught = 0
    for name, cid, mutated, expected, exp_sha in tests:
        errs = compare_document(mutated, expected, exp_sha)
        if errs:
            caught += 1
            print(f"SELF-TEST-RED CAUGHT {name} ({cid}): {'; '.join(errs)}")
        else:
            print(f"SELF-TEST-RED MISSED {name} ({cid})", file=sys.stderr)
    print(f"SELF-TEST-RED SUMMARY caught={caught}/{len(tests)}")
    return 0 if caught == len(tests) else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kernel", help="Path to built assure-kernel binary")
    ap.add_argument("--work", help="Scratch directory")
    ap.add_argument("--profile-repo", help="Repo to lay python/django from (defaults to this tree)")
    ap.add_argument("--self-check", action="store_true", help="Inspect INPUTS.json, SOURCES.json, documents, EXPECTED.txt")
    ap.add_argument("--self-test-red", action="store_true", help="Confirm planted document mutations fail comparison")
    args = ap.parse_args()

    inputs = json.loads((HERE / "INPUTS.json").read_text(encoding="utf-8"))
    entries = inputs["cases"]
    expected_map = parse_expected(HERE / "EXPECTED.txt")

    if len(expected_map) != len(entries):
        print(f"FAIL EXPECTED.txt count {len(expected_map)} != INPUTS count {len(entries)}", file=sys.stderr)
        return 1

    for entry in entries:
        read_sources(HERE / entry["sources"])
        json.loads((HERE / entry["declaration"]).read_text(encoding="utf-8"))
        doc_rel = entry["document"]
        raw = (HERE / doc_rel).read_bytes()
        obj = json.loads(raw.decode("utf-8"))
        if canonical_bytes(obj) != raw:
            print(f"FAIL {doc_rel}: not canonical JSON", file=sys.stderr)
            return 1
        if expected_map.get(doc_rel) != sha256_bytes(raw):
            print(f"FAIL {doc_rel}: EXPECTED.txt sha256 mismatch", file=sys.stderr)
            return 1

    if args.self_check:
        print(f"SELF-CHECK EQUAL cases={len(entries)}")
        return 0

    if args.self_test_red:
        return run_self_test_red(entries, expected_map)

    if not args.kernel or not args.work:
        ap.error("--kernel and --work are required unless --self-check or --self-test-red is given")

    kernel = pathlib.Path(args.kernel).resolve()
    work = pathlib.Path(args.work).resolve()
    profile_repo = pathlib.Path(args.profile_repo).resolve() if args.profile_repo else REPO
    work.mkdir(parents=True, exist_ok=True)

    pin = lay_django(profile_repo, work)
    failures = 0
    for entry in entries:
        cid = entry["case"]
        doc_rel = entry["document"]
        expected_doc = json.loads((HERE / doc_rel).read_text(encoding="utf-8"))
        expected_sha = expected_map[doc_rel]

        rd = work / cid
        if rd.exists():
            shutil.rmtree(rd)
        src_dir, out_dir = rd / "src", rd / "out"
        src_dir.mkdir(parents=True)
        out_dir.mkdir(parents=True)
        for rel, data in read_sources(HERE / entry["sources"]).items():
            dest = src_dir / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
        snap = rd / "snapshot.json"
        sp = subprocess.run(
            [sys.executable, "-I", "-B", str(profile_repo / "tools/py_ast_snapshot.py"), "--input", str(src_dir), "--out", str(snap)],
            cwd=str(profile_repo), capture_output=True, text=True, timeout=180,
        )
        if sp.returncode != 0 or not snap.is_file():
            print(f"FAIL {cid}: py_ast_snapshot exit {sp.returncode}: {sp.stderr.strip()}", file=sys.stderr)
            failures += 1
            continue
        out_claims = out_dir / "claims.json"
        cp = subprocess.run(
            [
                str(kernel), "check", "--profile", "python/django",
                "--pinned", str(pin), "--snapshot", str(snap),
                "--declaration", str((HERE / entry["declaration"]).resolve()),
                "--out", str(out_claims),
            ],
            cwd=str(rd), env={}, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300,
        )
        if cp.returncode != 0 or not out_claims.is_file() or not (out_dir / "facts.json").is_file():
            print(f"FAIL {cid}: kernel check exit {cp.returncode}: {cp.stderr.strip()}", file=sys.stderr)
            failures += 1
            continue
        facts_doc = json.loads((out_dir / "facts.json").read_text(encoding="utf-8"))
        claims_doc = json.loads(out_claims.read_text(encoding="utf-8"))
        actual_doc = extract_document(cid, entry["group"], facts_doc, claims_doc)
        errs = compare_document(actual_doc, expected_doc, expected_sha)
        if errs:
            failures += 1
            print(f"FAIL {cid}: {'; '.join(errs)}")
        else:
            pc = actual_doc["primary_claim"]
            print(
                f"PASS {cid}: sha256={expected_sha[:12]} claim=IDENT-1:{pc['word']} reason={pc['reason']} "
                f"answer_reason={pc['answer_reason']} claim_gap_causes={json.dumps(pc['gap_causes_construct_counts'], sort_keys=True)}"
            )

    print(f"SUMMARY total={len(entries)} passed={len(entries) - failures} failed={failures}")
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
