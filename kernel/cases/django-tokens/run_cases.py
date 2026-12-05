#!/usr/bin/env python3
"""Run all kernel/cases/django-tokens acceptance cases against TREE and KERNEL binary."""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys


def main() -> int:
    if len(sys.argv) < 4:
        print("usage: run_cases.py TREE KERNEL WORK [CASE ...]", file=sys.stderr)
        return 2
    tree, kbin, work = (os.path.abspath(a) for a in sys.argv[1:4])
    only = set(sys.argv[4:])
    py = sys.executable
    cdir = os.path.join(tree, "kernel", "cases", "django-tokens")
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
        for floor in ("general", "strict"):
            out = os.path.join(d, floor)
            os.makedirs(out, exist_ok=True)
            kr = subprocess.run(
                [kbin, "check", "--profile", "python/django", "--pinned", pin,
                 "--premise-floor", floor, "--snapshot", snap, "--declaration", os.path.join(cdir, item["declaration"]),
                 "--out", os.path.join(out, "claims.json")],
                capture_output=True, text=True, env={},
            )
            if kr.returncode != 0:
                bad += 1
                print(f"CASE {cid} {floor} KERNEL_EXIT {kr.returncode}: {kr.stderr[:300]}")
                continue
            claims_doc = json.load(open(os.path.join(out, "claims.json"), encoding="utf-8"))
            ans_doc = json.load(open(os.path.join(out, "answer.json"), encoding="utf-8"))
            claims_by_id = {c["obligation_id"]: c for c in claims_doc.get("claims", [])}
            with open(os.path.join(out, "facts.json"), encoding="utf-8") as stream:
                maker_facts = json.load(stream)
            ans_by_id = {}
            for f in ans_doc.get("facts", []):
                if f.get("kind") in ("djangoa.token_obligation", "djangoa.obligation"):
                    v = f.get("values") or {}
                    if v.get("obligation") in ("IDENT-7", "IDENT-9"):
                        ans_by_id[v["obligation"]] = v.get("word") if f.get("status") == "known" else None
            mismatches = []
            maker_kinds = {"django.token_expiry", "django.token_verifier"}
            token_makers = [f for f in maker_facts if f.get("kind") in maker_kinds]
            if {f["kind"] for f in token_makers} != maker_kinds:
                mismatches.append("one or both token maker facts are missing")
            token_answers = [f for f in ans_doc.get("facts", []) if f.get("kind") == "djangoa.token_obligation"]
            marker = "test-fixture-signing-material-0000"
            if marker in json.dumps([list(claims_by_id.values()), token_makers, token_answers]):
                mismatches.append("token evidence exposed the fixture signing value")
            for oid in ("IDENT-7", "IDENT-9"):
                cl = claims_by_id.get(oid, {})
                want = exp[oid].get(floor, exp[oid])
                got_claim = cl.get("word")
                got_reason = cl.get("reason")
                got_ans = ans_by_id.get(oid)
                condition = want.get("assumption_class")
                if condition and not any(
                    item.get("class") == condition and item.get("places")
                    and item.get("closer", "").startswith("On Enterprise: ")
                    for item in cl.get("assumed_code", [])
                ):
                    mismatches.append(f"{oid} missing source-bound {condition}")
                if got_claim != want["claim"]:
                    mismatches.append(f"{oid}.claim got={got_claim}({got_reason}) want={want['claim']}")
                if "reason" in want and got_reason != want["reason"]:
                    mismatches.append(f"{oid}.reason got={got_reason} want={want['reason']}")
                if got_ans != want["answer"]:
                    mismatches.append(f"{oid}.answer got={got_ans} want={want['answer']}")
            if mismatches:
                bad += 1
                print(f"CASE {cid} {floor} DIFFERS: " + "; ".join(mismatches))
            else:
                ok += 1
                print(f"CASE {cid} {floor} OK: IDENT-7={claims_by_id['IDENT-7']['word']}/{ans_by_id.get('IDENT-7')} IDENT-9={claims_by_id['IDENT-9']['word']}/{ans_by_id.get('IDENT-9')}")
    print(f"CASES matched {ok} differ {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
