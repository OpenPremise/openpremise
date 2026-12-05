#!/usr/bin/env python3
"""Run the Django IDENT-5 elevation planted cases against an assure-kernel binary.

    python3 -I -B kernel/cases/django-elevation/run_cases.py --kernel BIN --work DIR [--pinned DIR] [--repo DIR] [--floor general|strict]

Stdlib only, no module-path manipulation. Exits 0 when every case matches its expected
IDENT-5 claim word and reason (and answer_word where specified), 1 when any case differs,
2 on bad arguments or setup failure.
"""

import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_TREE = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))


def run_cmd(argv):
    proc = subprocess.run(argv, capture_output=True, text=True)
    return proc.returncode, proc.stdout, proc.stderr


def lay_pinned(tree, work):
    pinned = os.path.join(work, "pinned")
    rc, out, err = run_cmd([
        sys.executable, "-I", "-B",
        os.path.join(tree, "tools", "profile_folder.py"),
        "lay", "--repo", tree, "--profile", "python/django",
        "--served", "yes", "--out", pinned,
    ])
    if rc != 0:
        sys.stderr.write("profile_folder lay failed (rc %d):\n%s\n%s\n" % (rc, out, err))
        sys.exit(2)
    return pinned


def find_claim(claims_doc, obligation_id):
    claims = claims_doc.get("claims", []) if isinstance(claims_doc, dict) else claims_doc
    for c in claims:
        if isinstance(c, dict) and c.get("obligation_id") == obligation_id:
            return c
    return None


def summarize_elev_facts(facts_path):
    if not os.path.isfile(facts_path):
        return ""
    try:
        doc = json.loads(open(facts_path, encoding="utf-8").read())
    except Exception:
        return ""
    bits = []
    items = doc if isinstance(doc, list) else (doc.get("facts", []) if isinstance(doc, dict) else [])
    for f in items:
        if not isinstance(f, dict):
            continue
        k = f.get("kind")
        if k in ("django.elevation_app", "django.elevation_entry", "django.settings_state", "django.listing_state"):
            bits.append("%s=%s" % (k, json.dumps(f.get("values", {}), sort_keys=True)))
    return "; ".join(bits[:6])


def main(argv):
    ap = argparse.ArgumentParser(description="Run Django IDENT-5 elevation cases")
    ap.add_argument("--kernel", required=True, help="Path to assure-kernel binary")
    ap.add_argument("--work", required=True, help="Scratch directory (created if absent)")
    ap.add_argument("--repo", default=DEFAULT_TREE, help="Repo tree for tools/")
    ap.add_argument("--pinned", default=None, help="Optional pre-laid python/django pinned dir")
    ap.add_argument("--floor", default=None, choices=["strict", "general"], help="Optional premise floor")
    args = ap.parse_args(argv)

    kernel = os.path.abspath(args.kernel)
    work = os.path.abspath(args.work)
    tree = os.path.abspath(args.repo)
    if not os.path.isfile(kernel):
        sys.stderr.write("run_cases: --kernel not found: %s\n" % kernel)
        return 2
    os.makedirs(work, exist_ok=True)
    pinned = os.path.abspath(args.pinned) if args.pinned else lay_pinned(tree, work)

    with open(os.path.join(HERE, "CASES.json"), encoding="utf-8") as f:
        cases = json.load(f)["cases"]

    passed = 0
    failed = 0
    for case in cases:
        cid = case["id"]
        cdir = os.path.join(work, cid)
        in_dir = os.path.join(cdir, "in")
        out_dir = os.path.join(cdir, "out")
        os.makedirs(in_dir, exist_ok=True)
        os.makedirs(out_dir, exist_ok=True)
        for rel, body in case["files"].items():
            full = os.path.join(in_dir, rel)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            text = "\n".join(body) + "\n" if isinstance(body, list) else body
            with open(full, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
        decl_path = os.path.join(cdir, "declaration.json")
        with open(decl_path, "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(case["declaration"], indent=2) + "\n")
        snap_path = os.path.join(cdir, "snapshot.json")
        rc, out, err = run_cmd([
            sys.executable, "-I", "-B",
            os.path.join(tree, "tools", "py_ast_snapshot.py"),
            "--input", in_dir, "--out", snap_path,
        ])
        if rc != 0:
            print("FAIL %s: snapshot rc=%d err=%s" % (cid, rc, err.strip()))
            failed += 1
            continue

        claims_path = os.path.join(out_dir, "claims.json")
        check_cmd = [
            kernel, "check",
            "--profile", "python/django",
            "--pinned", pinned,
            "--snapshot", snap_path,
            "--declaration", decl_path,
            "--out", claims_path,
        ]
        if args.floor:
            check_cmd += ["--premise-floor", args.floor]
        rc, out, err = run_cmd(check_cmd)
        if rc != 0 or not os.path.isfile(claims_path):
            print("FAIL %s: check rc=%d err=%s" % (cid, rc, (err or out).strip()[:300]))
            failed += 1
            continue
        try:
            with open(claims_path, encoding="utf-8") as cf:
                doc = json.load(cf)
        except ValueError as e:
            print("FAIL %s: invalid claims JSON: %s" % (cid, e))
            failed += 1
            continue
        claim = find_claim(doc, "IDENT-5")
        if claim is None:
            print("FAIL %s: IDENT-5 claim missing" % cid)
            failed += 1
            continue

        got_word = claim.get("word")
        got_reason = claim.get("reason")
        got_answer = claim.get("answer_word")
        wanted = case["expect"].get(args.floor or "general", case["expect"])
        want_word = wanted["word"]
        want_reason = wanted.get("reason")
        want_answers = wanted.get("answer_words")

        strict_footing = (args.floor == "strict" and want_word in ("holds", "disproven")
                          and got_word == "not_established" and got_reason == "premise_unfooted"
                          and (claim.get("premise_id") or claim.get("turned_by")))
        ok = got_word == want_word or bool(strict_footing)
        if wanted.get("place"):
            ok = ok and any(item.get("class") == "elevation_wrapper"
                            and item.get("places") == [wanted["place"]]
                            and item.get("closer", "").startswith("On Enterprise: ")
                            for item in claim.get("assumed_code") or [])
        if want_reason is not None and got_reason != want_reason:
            ok = False
        if want_answers is not None and got_answer not in want_answers:
            ok = False

        if ok:
            print("PASS %s: word=%s reason=%s answer=%s" % (cid, got_word, got_reason, got_answer))
            passed += 1
        else:
            diag = summarize_elev_facts(os.path.join(out_dir, "facts.json"))
            print("FAIL %s: want=(%s,%s,%s) got=(%s,%s,%s) | %s" % (
                cid, want_word, want_reason, want_answers, got_word, got_reason, got_answer, diag))
            failed += 1

    print("SUMMARY total=%d pass=%d fail=%d" % (len(cases), passed, failed))
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
