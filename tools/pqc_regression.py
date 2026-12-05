#!/usr/bin/env python3
"""Replay the sealed source corpus through the native PQC command."""
import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
FIXTURES = REPO / "kernel" / "cases" / "pqc-regression"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import pqc_check

COLLECTOR = "pqc-native-reader"
SOURCES = (
    "pqc_collect.rs",
    "pqc_collect/aws_edge.rs",
    "pqc_collect/go.rs",
    "pqc_collect/java.rs",
    "pqc_collect/k8s.rs",
    "pqc_collect/kms.rs",
    "pqc_collect/python.rs",
)
STATES = {"strict": "holds", "transition": "disproven", "unsafe": "disproven", "unknown": "not_established"}
WORDS = {"holds": "HOLDS", "disproven": "DISPROVEN", "not_established": "NOT ESTABLISHED"}
SECOND_COUNTS = {"aws-edge": 48, "go": 46, "java": 53, "k8s": 56}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def collector_pin():
    source = REPO / "kernel" / "src"
    return digest(b"".join(hashlib.sha256((source / name).read_bytes()).digest() for name in SOURCES))


def payload(case):
    if "source" in case:
        return case["source"].encode()
    return pqc_check.frame_sources({name: text.encode() for name, text in case["files"].items()})


def load_cases():
    cases = json.loads((FIXTURES / "cases.json").read_bytes())
    origins = set()
    phase_counts = Counter()
    for case in cases:
        if not case["origins"]:
            raise ValueError("missing fixture origins for " + case["id"])
        for origin in case["origins"]:
            key = origin["phase"], origin["id"]
            if key in origins or origin["expected"] not in WORDS.values():
                raise ValueError(f"invalid origin {key}")
            origins.add(key)
            phase_counts[origin["phase"]] += 1
            if origin["expected"] != case["expected"] and not case.get("review"):
                raise ValueError("missing adjudication for " + origin["id"])
    if len(cases) != 522 or phase_counts != {"phase1": 257, "phase2": 288, "contract": 56}:
        raise ValueError(f"first corpus differs from its sealed row counts: {phase_counts}")

    adversarial = 0
    for family, count in SECOND_COUNTS.items():
        rows = json.loads((FIXTURES / "expanded" / (family + ".json")).read_bytes())
        if len(rows) != count:
            raise ValueError("incorrect source count for " + family)
        for row in rows:
            if set(row) != {"id", "kind", "source", "expected", "adversarial"} or type(row["adversarial"]) is not bool:
                raise ValueError("invalid expanded fixture for " + family)
            adversarial += row["adversarial"]
            state = row["expected"]
            cases.append({
                "id": row["id"],
                "kind": row["kind"],
                "source": row["source"],
                "expected": WORDS[STATES[state]],
                "state": "disallowed" if state == "unsafe" else state,
                "origins": [],
            })

    if len({(row["kind"], payload(row)) for row in cases}) != len(cases):
        raise ValueError("duplicate fixture input")
    if len({row["id"] for row in cases}) != len(cases):
        raise ValueError("duplicate fixture identifier")
    if adversarial < 60:
        raise ValueError("expanded corpus lost adversarial fixtures")
    return cases, phase_counts, adversarial


def grade(case, bins, profiles, work, pin):
    raw = payload(case)
    kind = case["kind"]
    profile = pqc_check.PROFILE[kind]
    with tempfile.TemporaryDirectory(dir=work) as name:
        out = Path(name)
        claim = pqc_check.check_source(kind, raw, bins, profiles / profile, out)
        receipt = json.loads((out / "names.json").read_bytes())
        facts = (out / "facts.json").read_bytes()
    actual = WORDS[claim["word"]]
    collector, = receipt["collectors"]
    fact, = json.loads(facts)
    if receipt["facts_sha256"] != digest(facts) or collector != {"kind": fact["kind"], "name": COLLECTOR, "sha256": pin}:
        raise ValueError("native receipt differs from facts or collector identity for " + case["id"])
    site = digest(raw if "source" in case else kind.encode() + b"\0" + raw)
    if "files" in case:
        identity = site
    else:
        parts = [kind, site] if "state" in case else [site]
        identity = digest(json.dumps(parts, separators=(",", ":")).encode())
    producer = "pqc_rust_maker" if fact["kind"].endswith("_summary") else "pqc_collector"
    if (fact["values"]["site"], fact["id"], fact["producer"], fact["status"]) != (
        site, fact["kind"] + ":" + identity, producer, "known"
    ):
        raise ValueError("native fact does not identify the submitted source for " + case["id"])
    if claim["basis"] != (None if actual == "NOT ESTABLISHED" else "judgement"):
        raise ValueError("incorrect claim basis for " + case["id"])
    state = fact["values"].get("state")
    return {"id": case["id"], "kind": kind, "site_sha256": site, "facts_sha256": digest(facts),
            "expected": case["expected"], "actual": actual, "state": state,
            "state_matched": "state" not in case or state == case["state"]}


def refusals(kernel, profiles, work, pin):
    pg = profiles / "pqc" / "pg"
    substitute = work / "substituted"
    shutil.copytree(pg, substitute)
    table = substitute / "BUILT-MAKERS.json"
    table.write_bytes(table.read_bytes().replace(pin.encode(), b"0" * 64))
    manifest = substitute / "MANIFEST.json"
    obj = json.loads(manifest.read_bytes())
    obj["table"]["sha256"] = digest(table.read_bytes())
    manifest.write_text(json.dumps(obj))
    cases = [
        ("substituted-collector", ["--kind", "pg", "--pinned", substitute], b"", "collector identity"),
        ("wrong-profile", ["--kind", "pg", "--pinned", pg.parent / "mysql"], b"", "profile_not_the_pinned"),
        ("truncated-frame", ["--kind", "pg", "--pinned", pg], b"\x00", "collector refused"),
        ("external-facts", ["--kind", "pg", "--pinned", pg, "--facts-file", "missing.json"], b"", "pqc-check takes"),
        ("duplicate-kind", ["--kind", "pg", "--kind", "pg", "--pinned", pg], b"", "pqc-check takes"),
        ("unknown-kind", ["--kind", "unknown", "--pinned", pg], b"", "unsupported source kind"),
    ]
    for label, flags, raw, reason in cases:
        out = work / label
        out.mkdir()
        result = subprocess.run([kernel, "pqc-check", *flags, "--out", out / "claims.json"],
                                input=raw, capture_output=True, timeout=30)
        if result.returncode != 2 or reason.encode() not in result.stderr or any(out.iterdir()):
            raise ValueError("incorrect refusal for " + label)
    return [label for label, *_ in cases]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    target = Path(os.environ.get("CARGO_TARGET_DIR", REPO / "target"))
    parser.add_argument("--bin-dir", type=Path, default=target / "debug")
    parser.add_argument("--profiles-dir", type=Path, default=FIXTURES / "profiles")
    parser.add_argument("--report", type=Path, help="write the native receipt index as JSON")
    args = parser.parse_args()
    bins = args.bin_dir.resolve()
    profiles = args.profiles_dir.resolve()
    kernel = bins / "assure-kernel"
    pin = collector_pin()
    cases, phase_counts, adversarial = load_cases()
    with tempfile.TemporaryDirectory(prefix="pqc-regression-") as name:
        work = Path(name)
        with ThreadPoolExecutor(max_workers=4) as pool:
            results = list(pool.map(lambda case: grade(case, bins, profiles, work, pin), cases))
        refused = refusals(kernel, profiles, work, pin)

    mismatches = [r for r in results if r["expected"] != r["actual"] or not r["state_matched"]]
    proposal_differences = sum(o["phase"] == "phase2" and o["expected"] != r["actual"]
                               for c, r in zip(cases, results, strict=True) for o in c["origins"])
    proposal_false_holds = sum(o["phase"] == "phase2" and o["expected"] != "HOLDS" and r["actual"] == "HOLDS"
                              for c, r in zip(cases, results, strict=True) for o in c["origins"])
    summary = {"unique_sources": len(results), "original_origins": dict(phase_counts),
               "expanded_sources": sum(SECOND_COUNTS.values()), "expanded_adversarial": adversarial,
               "passed": len(results) - len(mismatches), "failed": len(mismatches),
               "false_holds": sum(r["expected"] != "HOLDS" and r["actual"] == "HOLDS" for r in results),
               "proposal_disagreements": proposal_differences, "proposal_unexpected_holds": proposal_false_holds,
               "verdicts": dict(Counter(r["actual"] for r in results)), "clean_refusals": len(refused),
               "kernel_sha256": digest(kernel.read_bytes()), "collector_sha256": pin,
               "original_corpus_sha256": digest((FIXTURES / "cases.json").read_bytes()),
               "expanded_corpus_sha256": {
                   family: digest((FIXTURES / "expanded" / (family + ".json")).read_bytes()) for family in SECOND_COUNTS
               }}
    if args.report:
        args.report.write_text(json.dumps({"summary": summary, "refusals": refused, "results": results}, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    for row in mismatches:
        print(row["id"], row["expected"], row["actual"], row["state"])
    return int(bool(mismatches or proposal_false_holds))


if __name__ == "__main__":
    sys.exit(main())
