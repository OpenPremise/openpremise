#!/usr/bin/env python3
"""Run kernel/cases/flask-bearer/ acceptance cases against an assure-kernel binary."""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    parser.add_argument("tree")
    parser.add_argument("kernel_bin")
    parser.add_argument("work_dir")
    parser.add_argument("cases", nargs="*")
    args = parser.parse_args()
    tree, kbin, work = (os.path.abspath(a) for a in (args.tree, args.kernel_bin, args.work_dir))
    only = set(args.cases)
    py = sys.executable
    cdir = os.path.join(tree, "kernel", "cases", "flask-bearer")
    manifest = json.load(open(os.path.join(cdir, "INPUTS.json"), encoding="utf-8"))
    unknown = only.difference(item["case"] for item in manifest["cases"])
    if unknown:
        parser.error("unknown case " + ", ".join(sorted(unknown)))
    floor_args = ["--premise-floor", args.premise_floor] if args.premise_floor else []
    pin = os.path.join(work, "pin")
    if os.path.exists(pin):
        shutil.rmtree(pin)
    os.makedirs(work, exist_ok=True)
    r = subprocess.run(
        [py, "-I", "-B", os.path.join(tree, "tools", "profile_folder.py"),
         "lay", "--repo", tree, "--profile", "python/flask", "--served", "yes", "--out", pin],
        capture_output=True, text=True,
    )
    if r.returncode != 0:
        print("lay failed:", r.stderr[:500], file=sys.stderr)
        return 2

    ok = bad = 0
    for item in manifest["cases"]:
        cid = item["case"]
        if only and cid not in only:
            continue
        src = json.load(open(os.path.join(cdir, item["sources"]), encoding="utf-8"))
        exp = json.load(open(os.path.join(cdir, item["expected"]), encoding="utf-8"))
        d = os.path.join(work, "cases", cid)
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
            [kbin, "check", "--profile", "python/flask", "--pinned", pin,
             "--snapshot", snap, "--declaration", os.path.join(cdir, item["declaration"]),
             "--out", os.path.join(out, "claims.json"), *floor_args],
            capture_output=True, text=True, env={},
        )
        if kr.returncode != 0:
            bad += 1
            print(f"CASE {cid} KERNEL_EXIT {kr.returncode}: {kr.stderr[:300]}")
            continue
        claims_doc = json.load(open(os.path.join(out, "claims.json"), encoding="utf-8"))
        ans_doc = json.load(open(os.path.join(out, "answer.json"), encoding="utf-8"))
        facts_doc = json.load(open(os.path.join(out, "facts.json"), encoding="utf-8"))
        claims_list = claims_doc if isinstance(claims_doc, list) else claims_doc.get("claims", [])
        ans_list = ans_doc if isinstance(ans_doc, list) else ans_doc.get("facts", [])
        facts_list = facts_doc if isinstance(facts_doc, list) else facts_doc.get("facts", [])
        claims_by_id = {c["obligation_id"]: c for c in claims_list if isinstance(c, dict) and "obligation_id" in c}
        ans_a6 = None
        for f in ans_list:
            if isinstance(f, dict) and f.get("kind") in ("flaska.bearer_obligation", "flaska.obligation"):
                v = f.get("values") or {}
                if v.get("obligation") == "AUTH-6":
                    ans_a6 = v.get("word") if f.get("status") == "known" else None
        bt_fact = None
        for f in facts_list:
            if isinstance(f, dict) and f.get("kind") == "flask.bearer_token":
                bt_fact = f.get("values") or {}
        cl = claims_by_id.get("AUTH-6", {})
        want = exp.get(args.premise_floor or "general", exp)["AUTH-6"]
        got_claim = cl.get("word")
        got_reason = cl.get("reason")
        mismatches = []
        if args.premise_floor and claims_doc.get("premise_floor") != args.premise_floor:
            mismatches.append(f"claim document did not report the requested {args.premise_floor} floor")
        if got_claim != want["claim"]:
            mismatches.append(f"AUTH-6.claim got={got_claim}({got_reason}) want={want['claim']}")
        if "reason" in want and got_reason != want["reason"]:
            mismatches.append(f"AUTH-6.reason got={got_reason} want={want['reason']}")
        if ans_a6 != want["answer"]:
            mismatches.append(f"AUTH-6.answer got={ans_a6} want={want['answer']}")
        if mismatches:
            bad += 1
            print(f"CASE {cid} DIFFERS: " + "; ".join(mismatches) + f" | bt={bt_fact}")
        else:
            ok += 1
            print(f"CASE {cid} OK: AUTH-6={got_claim}({got_reason})/{ans_a6}")
    print(f"CASES matched {ok} differ {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
