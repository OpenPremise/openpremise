#!/usr/bin/env python3
"""Check Django principal-read source twins through the pinned Python frontend and kernel."""

import argparse
from contextlib import nullcontext
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent


TREE = HERE.parents[2]
REQUIREMENT = "IDENT-6"
FACT_KIND = "django.principal_read"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def run(command, work):
    subprocess.run(command, cwd=work, env={"PATH": "/usr/bin:/bin", "TMPDIR": str(work)},
                   stdin=subprocess.DEVNULL, capture_output=True, check=True, timeout=120)


def inspect_assumption(claim, facts, summary, floor, expected_place, *, answers_only=False):
    rows = [row for row in facts if row["kind"] == FACT_KIND + "_assumption"]
    if expected_place is None:
        return ["unexpected principal-read assumption"] if rows else []
    if len(rows) != 1:
        return [f"expected one anchored principal-read assumption, received {len(rows)}"]
    row = rows[0]
    values = row["values"]
    if (row["status"], values["shape"], values["on_kind"], values["on"],
        values["path"], values["line"]) != (
            "known", "external principal machinery", FACT_KIND, summary["id"], *expected_place):
        return ["principal-read assumption is not attached to the expected source and summary"]
    if answers_only:
        return []
    if floor == "strict" and claim.get("reason") == "premise_unfooted":
        if not (claim.get("premise_id") or claim.get("turned_by")):
            return ["strict footing stop does not identify its dependency"]
        return []
    items = claim.get("assumed_code") or []
    place = {"path": expected_place[0], "line": expected_place[1]}
    if len(items) != 1:
        return ["expected a single named code assumption in the public claim"]
    item = items[0]
    if (item.get("places") != [place] or item.get("grade") != "assumed"
            or item.get("bearing") != "decider" or not item.get("sentence")
            or not item.get("closer", "").startswith("On Enterprise: ")):
        return ["public condition does not identify its deciding fact, place and Enterprise action"]
    if floor == "strict" and claim.get("reason") != "assumed_code_not_read":
        return ["the public floor does not identify its missing proof"]
    return []


def strict_genesis(pinned, release):
    """Find strict stops on the served release's positive and failure lines."""
    table = read(pinned / "CLAIMS-TABLE.json")
    rows = [r for r in table["lines"] if r["obligation_id"] == REQUIREMENT]
    footings = {r["id"]: r for r in read(pinned / "FOOTINGS.json")["premises"]}

    def at_release(premise):
        record = footings[premise]["footing"] or {}
        stated = record.get("releases")
        return (stated is None or release in stated
                or any(r["release"] == release for r in record.get("carried") or []))

    blockers = {}
    for raw, field in (("holds", "premise_ids"), ("fails", "disproven_premise_ids")):
        candidates = []
        all_genesis = set()
        for row in rows:
            ids = row[field]
            genesis = {pid for pid in ids if footings[pid]["why"] == "meets-genesis"}
            all_genesis.update(genesis)
            if all(at_release(pid) for pid in ids):
                candidates.append(genesis)
        if not candidates:
            raise ValueError(f"no release-selected IDENT-6 {raw} line at {release}")
        # When every line is turned, claims can cite its first tried line.
        blockers[raw] = all_genesis if all(candidates) else set()
    return blockers


def fixture_answer(case):
    if case.shape_anchor:
        return "holds"
    return {"disproven": "fails", "holds": "holds", "no_case": "no_case",
            "not_established": "walk_not_read"}[case.word]


def make_report(case, work, opts):
    source = work / "source"
    output = work / "output"
    output.mkdir()
    for name, content in case.sources.items():
        path = source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
    declaration = work / "declaration.json"
    declaration.write_text(json.dumps(case.declaration), encoding="utf-8")
    snapshot = work / "snapshot.json"
    run([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
         "--input", source, "--out", snapshot], work)
    command = [opts.kernel, "check", "--profile", "python/django", "--pinned", opts.pinned,
               "--snapshot", snapshot, "--declaration", declaration, "--out", output / "claims.json"]
    if opts.premise_floor:
        command.extend(("--premise-floor", opts.premise_floor))
    run(command, work)
    claims = [claim for claim in read(output / "claims.json")["claims"]
              if claim["obligation_id"] == REQUIREMENT]
    all_facts = read(output / "facts.json")
    facts = [fact for fact in all_facts if fact["kind"] == FACT_KIND]
    answers = [fact for fact in read(output / "answer.json")["facts"]
               if fact["kind"] == "djangoa.principal_read" and fact["values"].get("obligation") == REQUIREMENT]
    raw = fixture_answer(case)
    expected = case.general_word if opts.premise_floor != "strict" and case.general_word else case.word
    strict_stop = opts.strict_genesis.get(raw)
    if strict_stop:
        expected = "not_established"
    result = {
        "case": case.name,
        "expected_answer": raw,
        "expected": expected,
        "claim_rows": len(claims),
        "principal_facts": len(facts),
        "snapshot_sha256": hashlib.sha256(snapshot.read_bytes()).hexdigest(),
        "declaration_sha256": hashlib.sha256(declaration.read_bytes()).hexdigest(),
    }
    if len(claims) == 1:
        result["claim_reason"] = claims[0].get("reason")
    if len(claims) != 1 or len(facts) != 1:
        result["word"] = claims[0]["word"] if len(claims) == 1 else "missing"
        return result, ["expected one claim and one principal-read fact"]
    claim, fact = claims[0], facts[0]
    values = fact["values"]
    word = claim["word"]
    if (word, claim.get("reason"), claim.get("answer_word")) == ("not_established", "no_case", "no_case"):
        word = "no_case"
    result.update(word=word, count=values.get("count"), gap=values.get("gap"),
                  path=values.get("path"), line=values.get("line"),
                  route=values.get("route"), view=values.get("view"))
    expected_place = None
    if case.shape_anchor:
        path = "sample/views.py"
        lines = [i for i, line in enumerate(case.sources[path].splitlines(), 1)
                 if line.strip() == case.shape_anchor]
        if len(lines) != 1:
            return result, ["ambiguous assumption location in the fixture"]
        expected_place = (path, lines[0])
    failures = inspect_assumption(claim, all_facts, fact, opts.premise_floor, expected_place)
    if len(answers) != 1 or answers[0]["status"] != "known" or answers[0]["values"].get("word") != raw:
        failures.append(f"expected one known IDENT-6 answer with word {raw}")
    else:
        result["answer"] = raw
    if values.get("absence_reaches_read") is not (raw == "fails"):
        failures.append("maker reach witness disagrees with the expected raw answer")
    if strict_stop:
        pid = claim.get("premise_id")
        if claim.get("reason") != "premise_unfooted" or pid not in strict_stop:
            failures.append("strict did not cite a genesis premise on an IDENT-6 line for this answer")
        result["premise_id"] = pid
    if word != expected:
        failures.append(f"expected {expected}, received {word}")
    if fact["status"] != "known" or values.get("count") != case.count:
        failures.append(f"expected a known reading count of {case.count}")
    if case.gap and case.gap not in (values.get("gap") or "").casefold():
        failures.append(f"expected a named {case.gap} gap")
    if not case.gap and values.get("gap"):
        failures.append("unexpected reading gap")
    if case.anchor and [values.get("path"), values.get("line")] != case.anchor:
        failures.append(f"expected source location {case.anchor[0]}:{case.anchor[1]}")
    if case.anchor and (values.get("route"), values.get("view")) != ("home/", "sample.views.home"):
        failures.append("expected route home/ and view sample.views.home")
    if word == "disproven":
        evidence = (claim.get("counterexample") or {}).get("facts", [])
        if not any(row["id"] == fact["id"] for row in evidence):
            failures.append("counterexample omits the principal-read fact")
    return result, failures


def main():
    fixture_bytes = subprocess.check_output([sys.executable, "-I", "-B", HERE / "fixtures.py", "--json"])
    cases = [SimpleNamespace(**row) for row in json.loads(fixture_bytes)]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--pinned", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--case", action="append", choices=[case.name for case in cases])
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    parser.add_argument("--preserve", type=Path, help="create this directory and retain the synthetic outputs")
    parser.add_argument("--expect-red", action="store_true",
                        help="require each fixture to produce base output with no principal-read fact")
    opts = parser.parse_args()
    opts.kernel = opts.kernel.resolve()
    opts.pinned = opts.pinned.resolve()
    with opts.kernel.open("rb") as binary:
        kernel_digest = hashlib.file_digest(binary, "sha256").hexdigest()
    print(json.dumps({
        "interpreter": ".".join(str(part) for part in sys.version_info[:3]),
        "kernel_sha256": kernel_digest,
        "profile_manifest_sha256": hashlib.sha256((opts.pinned / "MANIFEST.json").read_bytes()).hexdigest(),
        "premise_floor": opts.premise_floor or "nofloor",
        "expect_red": opts.expect_red,
    }, sort_keys=True), flush=True)
    opts.strict_genesis = {}
    if opts.premise_floor == "strict" and not opts.expect_red:
        releases = {lib["version"] for case in cases for lib in case.declaration["libraries"] if lib["name"] == "django"}
        if len(releases) != 1:
            parser.error("strict fixture footing inspection requires a single declared Django release")
        opts.strict_genesis = strict_genesis(opts.pinned, releases.pop())
    opts.work.mkdir(parents=True, exist_ok=True)
    cases = [case for case in cases if not opts.case or case.name in opts.case]
    passed = errors = 0
    if opts.preserve:
        opts.preserve.mkdir()
        workspace = nullcontext(opts.preserve.resolve())
    else:
        workspace = TemporaryDirectory(prefix="django-principal-read-", dir=opts.work.resolve())
    with workspace as scratch:
        for case in cases:
            work = Path(scratch) / case.name
            work.mkdir()
            try:
                result, failures = make_report(case, work, opts)
                if opts.expect_red:
                    failures = [] if failures and result["principal_facts"] == 0 else ["expected a missing maker at base"]
                result["failures"] = failures
                passed += not failures
            except subprocess.CalledProcessError as error:
                stage = "kernel check" if error.cmd[1] == "check" else "snapshot"
                result = {"case": case.name, "error": f"{stage} exited {error.returncode}",
                          "stage_output": error.stderr.decode("utf-8", errors="replace")[:500]}
                errors += 1
            except (OSError, subprocess.TimeoutExpired, ValueError, KeyError, TypeError) as error:
                result = {"case": case.name, "error": type(error).__name__}
                errors += 1
            print(json.dumps(result, sort_keys=True), flush=True)
    print(json.dumps({"accepted": passed, "different": len(cases) - passed - errors, "errors": errors}), flush=True)
    return 2 if errors else int(passed != len(cases))


if __name__ == "__main__":
    sys.exit(main())
