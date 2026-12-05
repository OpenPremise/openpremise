#!/usr/bin/env python3
"""Run kernel/cases/flask-second-factor against a given assure-kernel binary.

Red at main 83e4b9a8 (AUTH-3 unit_not_built) and green at head (21/21 cases OK,
including write-site witness verification on every disproven break).
Stdlib-only.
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
    parser.add_argument("kernel")
    parser.add_argument("work")
    parser.add_argument("cases", nargs="*")
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    opts = parser.parse_intermixed_args()
    tree, kbin, work = map(os.path.abspath, (opts.tree, opts.kernel, opts.work))
    only = set(opts.cases)
    py = sys.executable
    cdir = os.path.join(tree, "kernel", "cases", "flask-second-factor")
    manifest = json.load(open(os.path.join(cdir, "INPUTS.json"), encoding="utf-8"))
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
             "--out", os.path.join(out, "claims.json"),
             *(["--premise-floor", opts.premise_floor] if opts.premise_floor else [])],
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
        ans_a3 = None
        for f in ans_list:
            if isinstance(f, dict) and f.get("kind") in ("flaska.second_factor_obligation", "flaska.obligation"):
                v = f.get("values") or {}
                if v.get("obligation") == "AUTH-3":
                    ans_a3 = v.get("word") if f.get("status") == "known" else None
        sf_fact = None
        for f in facts_list:
            if isinstance(f, dict) and f.get("kind") == "flask.second_factor":
                sf_fact = f.get("values") or {}
        cl = claims_by_id.get("AUTH-3", {})
        want = exp["AUTH-3"]
        got_claim = cl.get("word")
        got_reason = cl.get("reason")
        mismatches = []
        expected_word = want.get(opts.premise_floor or "general", want["claim"])
        strict_stop = opts.premise_floor == "strict" and (
            want["claim"] in ("holds", "disproven") or "shape" in want)
        if strict_stop:
            expected_word = "not_established"
            if got_reason != "premise_unfooted" or not cl.get("premise_id"):
                mismatches.append("strict claim did not identify its unmet release premise")
        if "shape" in want and not strict_stop:
            attached = cl.get("assumed_code") or []
            if not any(entry.get("closer", "").startswith("On Enterprise:") for entry in attached):
                mismatches.append("missing source premise or Enterprise closer")
        if got_claim != expected_word:
            mismatches.append(f"AUTH-3.claim got={got_claim}({got_reason}) want={expected_word}")
        if "reason" in want and got_reason != want["reason"]:
            mismatches.append(f"AUTH-3.reason got={got_reason} want={want['reason']}")
        if ans_a3 != want["answer"]:
            mismatches.append(f"AUTH-3.answer got={ans_a3} want={want['answer']}")
        if "witness" in want:
            ff = (sf_fact or {}).get("first_finding") or ""
            if want["witness"] not in ff:
                mismatches.append(f"AUTH-3.witness got={ff!r} want_substr={want['witness']!r}")
        if mismatches:
            bad += 1
            print(f"CASE {cid} DIFFERS: " + "; ".join(mismatches) + f" | sf={sf_fact}")
        else:
            ok += 1
            wit = (sf_fact or {}).get("first_finding")
            wtag = f" witness={wit}" if wit and want.get("witness") else ""
            print(f"CASE {cid} OK: AUTH-3={got_claim}({got_reason})/{ans_a3}{wtag}")
    print(f"CASES matched {ok} differ {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
