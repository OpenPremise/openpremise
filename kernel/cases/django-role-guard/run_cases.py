"""Replay the role-guard manifest through the Python snapshot and the served Django profile."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
SNAPSHOT = HERE.parents[2] / "tools/py_ast_snapshot.py"


def read(path):
    return json.loads(path.read_bytes())


def execute(command):
    subprocess.run(command, check=True, stdin=subprocess.DEVNULL, capture_output=True, timeout=120)


def check_case(case, work, kernel, pinned):
    folder = HERE / "apps" / case["id"]
    source = work / "source"
    source.mkdir(parents=True)
    for relative, lines in read(folder / "SOURCES.json").items():
        path = source / relative
        if not path.resolve().is_relative_to(source):
            raise ValueError("fixture path outside case")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("".join(lines), encoding="utf-8")
    snapshot = work / "snapshot.json"
    execute([sys.executable, "-I", "-B", SNAPSHOT, "--input", source, "--out", snapshot])
    failures = []
    for floor in ("general", "strict"):
        out = work / floor
        out.mkdir()
        execute([kernel, "check", "--profile", "python/django", "--pinned", pinned,
                 "--snapshot", snapshot, "--declaration", folder / "declaration.json",
                 "--premise-floor", floor, "--out", out / "claims.json"])
        claim, = [c for c in read(out / "claims.json")["claims"] if c["obligation_id"] == "IDENT-2"]
        answer, = [a for a in read(out / "answer.json")["facts"] if a["kind"] == "djangoa.role_obligation"]
        expected = case.get("expected_general_word", case["expected_claim_word"])
        # Both directions of this obligation use the stock role-source genesis footing.
        if floor == "strict" and expected != "not_established":
            if not ((claim.get("reason") == "premise_unfooted" and claim.get("premise_id"))
                    or (expected.endswith("_on_assumed_code") and claim.get("reason") == "assumed_code_not_read")):
                failures.append(f"{floor} did not name the withheld footing")
            expected = "not_established"
        detail = case["expected_detail"]
        if claim["word"] != expected:
            failures.append(f"{floor} claim {claim['word']} expected {expected}")
        if detail is not None and answer["values"].get("word") != detail:
            failures.append(f"{floor} rule answer {answer['values'].get('word')} expected {detail}")
        if floor == "general" and expected.endswith("_on_assumed_code"):
            assumptions = claim.get("assumed_code") or []
            if not assumptions or any(not a.get("places") or not a.get("closer", "").startswith("On Enterprise: ")
                                      for a in assumptions):
                failures.append("general code condition lacks a location or an Enterprise closer")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--pinned", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True)
    args = parser.parse_args()
    cases = read(HERE / "MANIFEST.json")["cases"]
    if not cases or len(set(c["id"] for c in cases)) != len(cases):
        parser.error("empty manifest or duplicate case")
    bad = 0
    with TemporaryDirectory(dir=args.work.resolve()) as scratch:
        for case in cases:
            try:
                failures = check_case(case, Path(scratch) / case["id"], args.kernel.resolve(), args.pinned.resolve())
            except (OSError, ValueError, KeyError, subprocess.SubprocessError) as error:
                failures = [type(error).__name__ + " during fixture replay"]
            bad += bool(failures)
            print(case["id"], ", ".join(failures) if failures else "OK", flush=True)
    print(f"{len(cases) - bad} matched, {bad} differed")
    return int(bad > 0)


if __name__ == "__main__":
    sys.exit(main())
