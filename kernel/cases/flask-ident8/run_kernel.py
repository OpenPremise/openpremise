"""Run the Flask IDENT-8 source twins through the snapshot and check commands.

Use the pinned CPython 3.14.8 to invoke this script with -I -B. Pass a built
assure-kernel and its pinned python/flask folder. Temporary files are isolated
under --work and removed on exit. Exit 1 means a case differs from its expected
answer or evidence. Exit 2 means a tool failed to produce a result.
"""

import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent
TREE = HERE.parents[2]


STATES = {
    "holds": "environment",
    "disproven": "literal",
    "not_established": "unread",
}
UNDECIDED = {
    "choose-at-runtime": "choice",
    "choose-at-runtime-if-else": "choice",
    "cross-module-override": "choice",
    "cross-module-qualified-override": "choice",
    "fallback-without-primary": "missing",
    "fallback-with-none-primary": "missing",
    "fallback-with-unknown-primary": "choice",
    "missing-slot": "missing",
    "test-config-only": "missing",
    "dead-helper-env": "missing",
    "selector-unrelated-candidate": "choice",
}
SIGNING_KEY = "flask.signing_key"
REQUIREMENT = "IDENT-8"


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def run(command, work):
    return subprocess.run(
        command, cwd=work, env={"PATH": "/usr/bin:/bin", "TMPDIR": str(work)},
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        timeout=120, check=True,
    )


def source_places(fact, case):
    places = json.loads(fact["values"]["places"])
    if not isinstance(places, list):
        return None
    with_columns = any(place.count(":") == 2 for place in case.places)
    result = []
    for place in places:
        if not isinstance(place, str):
            return None
        parts = place.rsplit(":", 2)
        if len(parts) != 3:
            return None
        path, line, col = parts
        if path not in case.sources or not line.isdecimal() or not col.isdecimal():
            return None
        lines = case.sources[path].splitlines()
        if not 1 <= int(line) <= len(lines) or int(col) > len(lines[int(line) - 1].encode("utf-8")):
            return None
        result.append(place if with_columns else f"{path}:{line}")
    return sorted(result)


def inspect(case, output, premise_floor=None):
    premise_floor = premise_floor or "general"
    document = read(output / "claims.json")
    if premise_floor and document.get("premise_floor") != premise_floor:
        return f"expected a claims document for the {premise_floor} floor"
    claims = [claim for claim in document["claims"]
              if claim["obligation_id"] == REQUIREMENT]
    if len(claims) != 1:
        return f"expected one {REQUIREMENT} claim, found {len(claims)}"
    claim = claims[0]
    failures = []
    # All single selected application fixtures have a source place for each
    # remaining subject-code condition. Multiple selections remain unresolved.
    conditional = case.word == "not_established" and bool(case.places) and not case.extra_apps
    expected = "holds_on_assumed_code" if conditional and premise_floor == "general" else case.word
    strict_stop = premise_floor == "strict" and (conditional or case.word in ("holds", "disproven"))
    if strict_stop:
        expected = "not_established"
        if claim.get("reason") != "premise_unfooted" or not claim.get("premise_id"):
            failures.append("strict claim did not identify its unmet release premise")
    if claim["word"] != expected:
        failures.append(f"expected {expected}, received {claim['word']}")
    if conditional and not strict_stop:
        assumed = claim.get("assumed_code") or []
        if not any(item.get("closer", "").startswith("On Enterprise:") for item in assumed):
            failures.append("missing the signing-key source premise or Enterprise closer")
    elif not conditional and case.word == "not_established" and (
        claim.get("reason"), claim.get("answer_reason"),
    ) != ("answer_uncertain", "unread"):
        failures.append("expected the existing unread answer reason")
    facts = [fact for fact in read(output / "facts.json")
             if fact["kind"] == SIGNING_KEY]
    if len(facts) != 1:
        failures.append(f"expected one signing-key fact, found {len(facts)}")
        return ", ".join(failures)
    fact = facts[0]
    state = "ident8_" + UNDECIDED.get(case.name, STATES[case.word])
    if fact["status"] != "known" or fact["values"]["state"] != state:
        failures.append(f"expected signing-key state {state}")
    places = source_places(fact, case)
    if places != sorted(case.places):
        failures.append("signing-key places differ from the fixture")
    if case.word == "disproven" and not strict_stop:
        counterexample = (claim.get("counterexample") or {}).get("facts", [])
        if not any(item["id"] == fact["id"] for item in counterexample):
            failures.append("counterexample omits the signing-key fact")
    return ", ".join(failures)


def check(case, work, kernel, pinned, premise_floor=None):
    source = work / "source"
    output = work / "output"
    output.mkdir()
    for name, content in case.sources.items():
        path = source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
    app = {"module": "app", "name": "app"}
    if case.factory:
        app["factory"] = "create_app"
    declaration = work / "declaration.json"
    declaration.write_text(json.dumps({
        "schema": "assure.python-auth.declaration/v1",
        "id": case.name,
        "language": "python",
        "idiom": "flask-session-decorator",
        "app_roots": sorted(name for name in case.sources
                            if name.endswith(".py") and name != "support.py"),
        "import_roots": ["."],
        "interpreter_release": "3.14.8",
        "app_objects": [app, *({"module": "app", "name": name} for name in case.extra_apps)],
        "registrations_complete": True,
        "libraries": [{"name": "flask", "version": "3.1.2", "lock_locator": "requirements.txt:1"}],
        "session_identity_key": None,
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
    run([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
         "--input", source, "--out", snapshot], work)
    floor_args = ["--premise-floor", premise_floor] if premise_floor else []
    run([kernel, "check", "--profile", "python/flask", "--pinned", pinned, "--snapshot", snapshot,
         "--declaration", declaration, "--out", output / "claims.json", *floor_args], work)
    return inspect(case, output, premise_floor)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--pinned", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True, help="existing directory for temporary fixture files")
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    opts = parser.parse_args()

    # The fixture generator runs in the same isolated interpreter as the runner.
    data = subprocess.check_output([sys.executable, "-I", "-B", HERE / "fixtures.py"])
    cases = [SimpleNamespace(**item) for item in json.loads(data)]
    failed, errors = 0, 0
    with TemporaryDirectory(prefix="flask-ident8-", dir=opts.work.resolve()) as scratch:
        for case in cases:
            work = Path(scratch) / case.name
            work.mkdir()
            try:
                difference = check(case, work, opts.kernel.resolve(), opts.pinned.resolve(), opts.premise_floor)
            except subprocess.CalledProcessError as error:
                stage = "kernel check" if error.cmd[1] == "check" else "Python snapshot"
                print(f"ERROR {case.name}: {stage} exited {error.returncode}")
                errors += 1
                continue
            except (OSError, subprocess.TimeoutExpired, ValueError, KeyError, TypeError) as error:
                print(f"ERROR {case.name}: {type(error).__name__}")
                errors += 1
                continue
            if difference:
                print(f"DIFFERS {case.name}: {difference}")
                failed += 1
            else:
                print(f"EQUAL {case.name}: {case.word}")
    print(f"{len(cases) - failed - errors} equal, {failed} differ, {errors} errors")
    return 2 if errors else int(failed > 0)


if __name__ == "__main__":
    sys.exit(main())
