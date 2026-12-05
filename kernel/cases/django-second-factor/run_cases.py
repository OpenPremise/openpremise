#!/usr/bin/env python3
"""Run Django IDENT-3 (second-factor and credential-issuance) acceptance cases against a kernel binary.

Stdlib only; no module search path edits.
Usage: run_cases.py TREE KERNEL_BIN WORK_DIR [CASE_ID ...] [--premise-floor general|strict]
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tree")
    parser.add_argument("kbin")
    parser.add_argument("work")
    parser.add_argument("cases", nargs="*")
    parser.add_argument("--premise-floor", choices=["general", "strict"])
    args = parser.parse_intermixed_args()
    tree, kbin, work = args.tree, args.kbin, args.work
    only = set(args.cases)
    py = sys.executable
    cdir = os.path.join(tree, "kernel", "cases", "django-second-factor")
    manifest = json.load(open(os.path.join(cdir, "INPUTS.json"), encoding="utf-8"))
    pin = os.path.join(work, "pin")
    if os.path.exists(pin):
        shutil.rmtree(pin)
    os.makedirs(work, exist_ok=True)
    r = subprocess.run(
        [py, "-I", "-B", os.path.join(tree, "tools", "profile_folder.py"),
         "lay", "--repo", tree, "--profile", "python/django", "--served", "yes", "--out", pin],
        capture_output=True, text=True,
    )
    if r.returncode != 0:
        print("lay failed:", r.stderr[:500], file=sys.stderr)
        return 2

    ok = bad = 0
    runs = [(item, floor) for item in manifest["cases"]
            for floor in ([args.premise_floor] if args.premise_floor else [None, *item.get("floors", [])])]
    if only.difference(item["case"] for item in manifest["cases"]):
        parser.error("unrecognized case")
    for item, floor in runs:
        cid = item["case"]
        if only and cid not in only:
            continue
        src = json.load(open(os.path.join(cdir, item["sources"]), encoding="utf-8"))
        exp = json.load(open(os.path.join(cdir, item["expected"]), encoding="utf-8"))
        d = os.path.join(work, "cases", floor or "base", cid)
        if os.path.exists(d):
            shutil.rmtree(d)
        inp = os.path.join(d, "in")
        for rel, lines in src.items():
            fp = os.path.join(inp, rel)
            os.makedirs(os.path.dirname(fp), exist_ok=True)
            with open(fp, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lines))
        snap = os.path.join(d, "snapshot.json")
        sr = subprocess.run(
            [py, "-I", "-B", os.path.join(tree, "tools", "py_ast_snapshot.py"),
             "--input", inp, "--out", snap],
            capture_output=True, text=True,
        )
        if sr.returncode != 0:
            bad += 1
            print(f"CASE {cid} SNAPSHOT_FAIL: {sr.stderr[:300]}")
            continue
        out = os.path.join(d, "out")
        os.makedirs(out, exist_ok=True)
        kr = subprocess.run(
            [kbin, "check", "--profile", "python/django", "--pinned", pin,
             "--snapshot", snap, "--declaration", os.path.join(cdir, item["declaration"]),
             "--out", os.path.join(out, "claims.json"), *(["--premise-floor", floor] if floor else [])],
            capture_output=True, text=True, env={},
        )
        if kr.returncode != 0:
            bad += 1
            print(f"CASE {cid} KERNEL_EXIT {kr.returncode}: {kr.stderr[:300]}")
            continue
        claims_doc = json.load(open(os.path.join(out, "claims.json"), encoding="utf-8"))
        ans_doc = json.load(open(os.path.join(out, "answer.json"), encoding="utf-8"))
        facts_doc = json.load(open(os.path.join(out, "facts.json"), encoding="utf-8"))

        claims_by_id = {c["obligation_id"]: c for c in claims_doc.get("claims", [])}
        ans_word = None
        for f in ans_doc.get("facts", []):
            if f.get("kind") in ("djangoa.second_factor_obligation", "djangoa.obligation"):
                v = f.get("values") or {}
                if v.get("obligation") == "IDENT-3":
                    ans_word = v.get("word") if f.get("status") == "known" else None
        sf_fact = None
        fact_items = facts_doc if isinstance(facts_doc, list) else facts_doc.get("facts", [])
        for f in fact_items:
            if isinstance(f, dict) and f.get("kind") == "django.second_factor":
                sf_fact = f.get("values") or {}
                break

        want = exp["IDENT-3"]
        cl = claims_by_id.get("IDENT-3", {})
        got_claim = cl.get("word")
        got_reason = cl.get("reason")
        got_finding = (sf_fact or {}).get("first_finding")
        mismatches = []
        want_claim = want.get("floors", {}).get(floor or "general", want["claim"])
        stricter_library_footing = (
            floor == "strict" and want_claim in ("holds", "disproven") and got_claim == "not_established"
            and got_reason == "premise_unfooted" and (cl.get("premise_id") or cl.get("turned_by"))
        )
        if got_claim != want_claim and not stricter_library_footing:
            mismatches.append(f"claim got={got_claim}({got_reason}) want={want_claim}")
        if floor != "strict" and "site" in want:
            shapes = cl.get("assumed_code") or []
            if not any(item.get("class") == "second_factor_wrapper" and want["site"] in item.get("places", [])
                       and item.get("closer", "").startswith("On Enterprise: ") for item in shapes):
                mismatches.append("missing second-factor wrapper premise, source location, or Enterprise action")
        if "reason" in want and got_reason != want["reason"]:
            mismatches.append(f"reason got={got_reason} want={want['reason']}")
        if ans_word != want["answer"]:
            mismatches.append(f"answer got={ans_word} want={want['answer']}")
        if "witness" in want:
            if not got_finding or want["witness"] not in got_finding:
                mismatches.append(f"witness got={got_finding!r} want_substr={want['witness']!r}")
        if mismatches:
            bad += 1
            print(f"CASE {cid} DIFFERS: " + "; ".join(mismatches) + f" | detail={(sf_fact or {}).get('detail')}")
        else:
            ok += 1
            print(f"CASE {cid} OK: IDENT-3={got_claim}/{ans_word} finding={got_finding}")
    print(f"CASES matched {ok} differ {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
