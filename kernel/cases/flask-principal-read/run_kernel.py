#!/usr/bin/env python3
"""Run the Flask IDENT-6 cases with the pinned CPython runtime and kernel."""

import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent
TREE = HERE.parents[2]
fixture_data = json.loads(subprocess.check_output([sys.executable, "-I", "-B", HERE / "fixtures.py", "--json"]))
CASES = [SimpleNamespace(**row) for row in fixture_data["cases"]]
LIBRARIES = fixture_data["libraries"]

CLAIM = "IDENT-6"
SUMMARY = "flask.principal_read"
SITE = "flask.principal_read_site"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def command(args, work):
    subprocess.run(
        args, cwd=work, env={"PATH": "/usr/bin:/bin", "TMPDIR": str(work)},
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        timeout=120, check=True,
    )


def inspect_assumption(claim, facts, summary, floor, expected_place, *, answers_only=False):
    rows = [row for row in facts if row["kind"] == SUMMARY + "_assumption"]
    if expected_place is None:
        return ["unexpected principal-read assumption"] if rows else []
    if len(rows) != 1:
        return [f"expected one anchored principal-read assumption, received {len(rows)}"]
    row = rows[0]
    values = row["values"]
    if (row["status"], values["shape"], values["on_kind"], values["on"],
        values["path"], values["line"]) != (
            "known", "external view wrapper", SUMMARY, summary["id"], *expected_place):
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
    if floor != "general" and claim.get("reason") != "assumed_code_not_read":
        return ["the public floor does not identify its missing proof"]
    return []


def inspect(case, output, *, answers_only=False, floor=None):
    floor = floor or "general"
    claims = [claim for claim in read(output / "claims.json")["claims"]
              if claim["obligation_id"] == CLAIM]
    if len(claims) != 1:
        return f"expected one {CLAIM} claim, found {len(claims)}"
    claim = claims[0]
    differences = []
    if answers_only:
        answer_words = {"fails": "disproven", "route_form_unread": "not_established"}
        actual = answer_words.get(claim["answer_word"], claim["answer_word"])
    else:
        actual = "no_case" if claim["reason"] == "no_case" else claim["word"]
    expected = case.word
    if case.general_word:
        expected = "holds" if answers_only else case.general_word if floor == "general" else case.word
    strict_stop = floor == "strict" and not answers_only and (case.word in ("holds", "disproven") or case.general_word)
    if strict_stop:
        expected = "not_established"
        if claim.get("reason") != "premise_unfooted" or not claim.get("premise_id"):
            differences.append("strict claim did not identify its unmet release premise")
    if actual != expected:
        differences.append(f"expected {expected}, received {actual} ({claim['reason']})")
    facts = read(output / "facts.json")
    summaries = [fact for fact in facts if fact["kind"] == SUMMARY]
    if len(summaries) != 1:
        differences.append(f"expected one summary, found {len(summaries)}")
        return "; ".join(differences)
    summary = summaries[0]
    expected_place = ("app.py", case.shape_at) if case.shape_anchor else None
    differences.extend(inspect_assumption(claim, facts, summary, floor, expected_place,
                                          answers_only=answers_only))
    values = summary["values"]
    if summary["status"] != "known" or values["count"] != case.count:
        differences.append(f"expected read count {case.count}, received {values['count']}")
    if case.gap and case.gap not in values["gap"]:
        differences.append(f"expected gap containing {case.gap!r}, received {values['gap']!r}")
    if not case.gap and case.word in ("holds", "no_case") and values["gap"]:
        differences.append(f"unexpected stopping gap {values['gap']!r}")
    sites = [f["values"] for f in facts if f["kind"] == SITE]
    if case.safe_site:
        anchor, detail = case.safe_site
        expected_site = ("app.py", case.safe_at, case.route, "safe", detail)
        if not any(tuple(site[field] for field in ("path", "line", "at", "state", "detail"))
                   == expected_site for site in sites):
            differences.append(f"the site facts omit {expected_site!r}")
    if case.word == "disproven":
        expected = ("app.py", case.read_at, case.route, "account")
        actual = tuple(values[field] for field in ("path", "line", "route", "view"))
        if expected != actual:
            differences.append(f"expected read {expected!r}, received {actual!r}")
        if not any((site["path"], site["line"], site["at"], site["state"])
                   == (*expected[:3], "unguarded") for site in sites):
            differences.append("the site facts omit the unguarded read")
        counterexample = (claim.get("counterexample") or {}).get("facts", [])
        if not answers_only and not strict_stop and not any(item["id"] == summary["id"] for item in counterexample):
            differences.append("the counterexample omits the deciding summary")
    return "; ".join(differences)


def check(case, work, kernel, pinned, *, answers_only=False, floor=None):
    source, output = work / "source", work / "output"
    source.mkdir()
    output.mkdir()
    (source / "app.py").write_text(case.source, encoding="utf-8")
    (source / "requirements.txt").write_text(
        "".join(f"{name}=={release}\n" for name, release in LIBRARIES), encoding="utf-8",
    )
    application = {"module": "unavailable" if case.incomplete else "app", "name": "app"}
    if case.factory:
        application["factory"] = "create_app"
    declaration = work / "declaration.json"
    declaration.write_text(json.dumps({
        "schema": "assure.python-auth.declaration/v1",
        "id": case.name,
        "language": "python",
        "idiom": "flask-session-decorator",
        "app_roots": ["app.py"],
        "import_roots": ["."],
        "app_objects": [application],
        "registrations_complete": True,
        "interpreter_release": "3.14.8",
        "libraries": [{"name": name, "version": release, "lock_locator": f"requirements.txt:{line}"}
                      for line, (name, release) in enumerate(LIBRARIES, 1)],
        "session_identity_key": "member_id",
        "session_state_keys": [],
        "guards": [],
        "identity_writers": [],
        "elevation_writers": [],
        "signout_views": [],
        "public_routes": [],
        "simulation": True,
        "physical_validation": False,
        "self_approved": False,
        "release_allowed": False,
        "execution_authorized": False,
        "hardware_authorized": False,
        "industrial_release_authorized": False,
        "machinery": "as_sent",
    }), encoding="utf-8")
    snapshot = work / "snapshot.json"
    command([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
             "--input", source, "--out", snapshot], work)
    args = [kernel, "check", "--profile", "python/flask", "--pinned", pinned, "--snapshot", snapshot,
             "--declaration", declaration, "--out", output / "claims.json"]
    if floor:
        args.extend(("--premise-floor", floor))
    command(args, work)
    return inspect(case, output, answers_only=answers_only, floor=floor)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--pinned", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument(
        "--answers-only", action="store_true",
        help="check reader facts and rule answers separately from public claim footings",
    )
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    parser.add_argument("--case", action="append", choices=[case.name for case in CASES])
    opts = parser.parse_args()
    selected = [case for case in CASES if not opts.case or case.name in opts.case]
    if opts.answers_only:
        print("Reader and rule answers. Public claim footings are outside this run.")
    differing = errors = 0
    with TemporaryDirectory(prefix="flask-principal-read-", dir=opts.work.resolve()) as scratch:
        for case in selected:
            work = Path(scratch) / case.name
            work.mkdir()
            try:
                difference = check(
                    case, work, opts.kernel.resolve(), opts.pinned.resolve(), answers_only=opts.answers_only, floor=opts.premise_floor,
                )
            except subprocess.CalledProcessError as error:
                stage = "kernel check" if error.cmd[1] == "check" else "Python snapshot"
                print(f"ERROR {case.name} {stage} exited {error.returncode}")
                errors += 1
                continue
            except (OSError, subprocess.TimeoutExpired, ValueError, TypeError, KeyError) as error:
                print(f"ERROR {case.name} {type(error).__name__}")
                errors += 1
                continue
            if difference:
                print(f"DIFFERS {case.name} {difference}")
                differing += 1
            else:
                print(f"EQUAL {case.name}")
    print(f"{len(selected) - differing - errors} equal, {differing} differ, {errors} errors")
    return 2 if errors else int(differing > 0)


if __name__ == "__main__":
    sys.exit(main())
