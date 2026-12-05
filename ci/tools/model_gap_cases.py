#!/usr/bin/env python3
"""Exercise chained-gap admission through the registered ModelWordMain CLI.

    python3 -IB ci/tools/model_gap_cases.py --binary /path/to/ModelWordMain
    python3 -IB ci/tools/model_gap_cases.py --materialize /path/to/new-directory
    python3 -IB ci/tools/model_gap_cases.py --self-check
    python3 -IB ci/tools/model_gap_cases.py --frameworks --binary /path/to/ModelWordMain
"""

import argparse
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[2]
FASTAPI = "python/fastapi"
STDLIB = "python/stdlib-http"
IDENT = "IDENT-1"
GAP = "syn.gap"
FIRST = "syn.gap:plant-1"
SECOND = "syn.gap:plant-2"
ROUTE = "fastapi.route"
GROUP = "stdhttp.in_n2_g"
UNDECLARED = "plant.undeclared_construct"
FILE_ONLY = "fastapi.registration_unread"
WIDTH = "fastapi.width_unread"
LIMITED = "syn.control_not_covered"
READ = "pysyn.file_not_read"
NO_TERM = b"ModelWordMain: no term for the requirement\n"


@dataclass(frozen=True)
class Case:
    name: str
    profile: str
    facts: bytes
    exit_code: int
    word: str | None = None
    requirement: str = IDENT

    def record(self):
        return {
            "facts_sha256": hashlib.sha256(self.facts).hexdigest(),
            "profile": self.profile,
            "requirement": self.requirement,
            "schema": "assure-core.model-word/v2",
            "word": self.word,
        }


def json_bytes(value):
    return (json.dumps(value, ensure_ascii=False, separators=(",", ":")) + "\n").encode()


def facts_bytes(facts):
    # The facts writer sorts each fact's outer keys and preserves the written operand order.
    return json_bytes([dict(sorted(fact.items())) for fact in facts])


def read_json(path):
    return json.loads(path.read_bytes())


def cases():
    tree_vocab = ROOT / "kernel/vocab"
    shared = [tree_vocab / f"{name}-KINDS.json" for name in ("SYN", "PYSYN", "TRUNK")]
    profiles = {p: ROOT / "kernel/profiles" / p / "identity" for p in (FASTAPI, STDLIB)}
    files = {p: [read_json(path) for path in [*shared, folder / "KINDS.maker.json"]]
             for p, folder in profiles.items()}
    operands = {p: {k["id"]: [o["name"] for o in k["operands"]] for f in docs for k in f["kinds"]}
                for p, docs in files.items()}
    constructs = {p: {c["id"]: c for f in docs for c in f.get("gap_constructs", [])}
                  for p, docs in files.items()}

    def fact(profile, kind, id, values, status="known"):
        names = operands[profile][kind]
        if not values.keys() <= set(names):
            raise ValueError(f"fixture names an undeclared operand of {kind}")
        return {"id": id, "kind": kind, "status": status, "reason": None if status == "known" else "unread",
                "certificate": None, "evidence": [], "producer": "test_fixture",
                "values": {name: values.get(name) for name in names}}

    def gap(profile, id, construct, kind, extent, named=None, ground=None, ground_kind=None):
        return fact(profile, GAP, id, {
            "construct": construct, "withholds_kind": kind, "extent": extent, "withholds_fact": named,
            "met_by_kind": GAP if ground else ground_kind, "met_by": ground,
            "gap_reason": "unread", "index": 1 if id == FIRST else 2, "language": "python",
        })

    def route(id, construct, extent="fact", ground=None):
        return gap(FASTAPI, id, construct, ROUTE, extent, unread_route["id"], ground)

    def group(construct, ground=FIRST):
        return gap(STDLIB, SECOND, construct, GROUP, "fact", unread_group["id"], ground)

    def refusal(name, profile, *facts):
        return Case(name, profile, facts_bytes(facts), 1)

    def admitted(name, word, *facts):
        return Case(name, FASTAPI, facts_bytes(facts), 0, word)

    # stdlib HTTP has two readers of the same relation. The named fact below has a null member:
    # n2.g keys on member, while n2.d leaves the fact's width uncovered with an empty key.
    def readers(profile, kind):
        return [r for r in read_json(profiles[profile] / "RULES.json")
                if kind in r["input_kind"] or any(b["fact_kind"] == kind for b in r["bindings"])]

    mixed = readers(STDLIB, GROUP)
    key_fields = {r["rule_id"]: [k["field"]["name"] for k in r["parameters"]["keys"]] for r in mixed}
    if key_fields != {"n2.g": ["member"], "n2.d": []} or any(
        r["operation"] != "O14" or r["bindings"] != [{"name": "over", "fact_kind": GROUP, "key": "id"}]
        or r["parameters"]["relation"]["facts"] != "over" for r in mixed
    ) or len(readers(FASTAPI, ROUTE)) != 1:
        raise ValueError("the registered rows no longer give the planted mixed and unmixed cases")
    if any(constructs[p][LIMITED]["kinds"] != ["syn.control_reach"]
           or constructs[p][LIMITED]["extents"] != ["fact"] for p in (FASTAPI, STDLIB)):
        raise ValueError("the registered construct no longer gives the planted D5 cases")

    unread_route = fact(FASTAPI, ROUTE, "fastapi.route:plant", {}, "uncertain")
    unread_group = fact(STDLIB, GROUP, "stdhttp.in_n2_g:plant", {}, "uncertain")
    unread_node = fact(FASTAPI, "syn.node", "syn.node:plant", {}, "uncertain")
    yield refusal("D1", FASTAPI, route(FIRST, UNDECLARED, ground=FIRST), unread_route)
    yield refusal("D2", FASTAPI, route(FIRST, FILE_ONLY, ground=FIRST), unread_route)
    yield refusal("D3", FASTAPI, route(FIRST, WIDTH, ground=SECOND),
                  route(SECOND, WIDTH, ground=FIRST), unread_route)
    yield refusal("D4-mixed", STDLIB, gap(STDLIB, FIRST, "trunk.maker_stopped", "syn.enclosure", "input"),
                  group("trunk.maker_stopped"), unread_group)
    yield refusal("D5-mixed", STDLIB, gap(STDLIB, FIRST, LIMITED, "syn.control_reach", "fact"),
                  group(LIMITED), unread_group)
    yield refusal("D5-unmixed", FASTAPI, gap(FASTAPI, FIRST, LIMITED, "syn.control_reach", "fact"),
                  route(SECOND, LIMITED, ground=FIRST), unread_route)
    yield refusal("direct-undeclared-construct", FASTAPI, route(FIRST, UNDECLARED), unread_route)
    yield refusal("direct-undeclared-kind", FASTAPI, route(FIRST, LIMITED), unread_route)
    yield refusal("direct-undeclared-extent", FASTAPI, route(FIRST, FILE_ONLY), unread_route)
    yield refusal("D0b", FASTAPI, gap(FASTAPI, FIRST, UNDECLARED, ROUTE, "fact"))
    yield refusal("D2u", FASTAPI, gap(FASTAPI, FIRST, FILE_ONLY, ROUTE, "fact"))
    yield refusal("D4u", STDLIB, gap(STDLIB, FIRST, "pysyn.cap_reached", "syn.enclosure", "file"),
                  group("pysyn.cap_reached", None), unread_group)
    yield admitted("plain-null-ground", "neither",
                   gap(FASTAPI, FIRST, WIDTH, ROUTE, "fact", unread_route["id"], ground_kind=GAP), unread_route)
    yield admitted("declared-derived-forward", "neither",
                   gap(FASTAPI, SECOND, READ, "syn.node", "fact", unread_node["id"], FIRST),
                   unread_node, gap(FASTAPI, FIRST, READ, "syn.enclosure", "file"))
    yield admitted("no-gap-neither", "neither")
    documents = ROOT / "kernel/cases/fastapi-guard/documents"
    for word, fixture in [
        ("holds", "handed-wide-gap-module-names-not-whole"),
        ("fails", "handed-handler-statement-list-short-by-a-gap"),
    ]:
        doc = read_json(documents / f"{fixture}.json")
        yield admitted(f"no-gap-{word}", word, *(f for f in doc if f["kind"] != GAP))
    yield Case("invalid-bytes", FASTAPI, b"[\xff]\n", 1)
    yield Case("unsupported-dispatch", FASTAPI, facts_bytes([]), 2, requirement="UNREGISTERED")



# Independent release inventory. A new served pair must acquire a black-box case.
FRAMEWORK_IDS = {
    "python/flask": ("AUTH-1", "AUTH-2", "AUTH-3", "AUTH-4", "AUTH-5", "AUTH-6", "IDENT-6", "IDENT-8"),
    "python/django": ("IDENT-1", "IDENT-2", "IDENT-3", "IDENT-4", "IDENT-5", "IDENT-6",
                     "IDENT-7", "IDENT-8", "IDENT-9", "IDENT-10", "IDENT-11"),
}


def maker_fact(profile, group, kind, values):
    """Use the release declaration for operand order and nullable fields, never for the expected word."""
    path = ROOT / "kernel/profiles" / profile / group / "KINDS.maker.json"
    decl, = (k for k in read_json(path)["kinds"] if k["id"] == kind)
    operands = {}
    for field in decl["operands"]:
        name = field["name"]
        if name in values:
            operands[name] = values[name]
        elif field["nullable"]:
            operands[name] = None
        elif field["type"] == "integer":
            operands[name] = 0
        elif field["type"] == "boolean":
            operands[name] = False
        else:
            raise ValueError(f"fixture needs an explicit {kind}.{name}")
    if values.keys() - operands.keys():
        raise ValueError(f"fixture uses undeclared operands of {kind}")
    return {"id": f"{kind}:case", "kind": kind, "status": "known", "reason": None,
            "certificate": None, "evidence": [], "producer": "test_fixture", "values": operands}


def framework_cases():
    for profile, requirements in FRAMEWORK_IDS.items():
        framework = profile.split("/")[1]
        lines = read_json(ROOT / "kernel/profiles" / profile / "CLAIMS-TABLE.json")["lines"]
        served = {line["obligation_id"] for line in lines if line.get("answer_kind")}
        if served != set(requirements):
            raise ValueError(f"{profile} built claims changed: {sorted(served)}")
        for req in requirements:
            yield Case(f"{framework}-{req}-empty", profile, facts_bytes([]), 0, "neither", req)
            yield Case(f"{framework}-{req}-malformed", profile, b"[!]", 1, requirement=req)

        # Both frameworks serve IDENT-6. Changing just the reachable-absence
        # flag flips its word. Contradiction also dominates an unrelated gap.
        kind = f"{framework}.principal_read"
        for name, count, gap, absent, word in [
            ("positive", 1, "", False, "holds"),
            ("negative", 1, "", True, "fails"),
            ("gap", 1, "outside_form", False, "neither"),
            ("negative-with-gap", 1, "outside_form", True, "fails"),
            ("no-reads", 0, "", False, "neither"),
        ]:
            fact = maker_fact(profile, "principal-read", kind,
                              {"doc": "app", "count": count, "gap": gap, "absence_reaches_read": absent})
            yield Case(f"{framework}-principal-{name}", profile, facts_bytes([fact]), 0, word, "IDENT-6")
        bad = maker_fact(profile, "principal-read", kind,
                         {"doc": "app", "count": 1, "gap": "", "absence_reaches_read": "false"})
        yield Case(f"{framework}-principal-wrong-type", profile, facts_bytes([bad]), 1, requirement="IDENT-6")

    # Frozen expected readings of the maker summaries, independent of the
    # rule tables and the program under test. Each also exercises a third reading.
    for profile, req, group, kind, doc, unread, counts in [
        ("python/flask", "AUTH-3", "second-factor", "flask.second_factor", "second_factor",
         "route_form_unread", {"routes_read": 1, "writer_routes_seen": 1, "listing_closed": True,
                               "second_factor_declared": True, "auth3_claimed": True}),
        ("python/flask", "AUTH-6", "bearer-token", "flask.bearer_token", "bearer",
         "route_form_unread", {"routes_read": 1, "bearer_routes_seen": 1, "listing_closed": True}),
        ("python/django", "IDENT-7", "token-rules", "django.token_expiry", "tokens",
         "file_not_read", {"credentials_seen": 1}),
        ("python/django", "IDENT-9", "token-rules", "django.token_verifier", "tokens",
         "file_not_read", {"decode_sites": 1}),
    ]:
        for outcome, expected in [("holds", "holds"), ("fails", "fails"), (unread, "neither")]:
            fact = maker_fact(profile, group, kind, {"doc": doc, "outcome": outcome, **counts})
            yield Case(f"{kind}-{outcome}", profile, facts_bytes([fact]), 0, expected, req)

    for framework, requirement in [("flask", "AUTH-4"), ("django", "IDENT-4")]:
        profile = f"python/{framework}"
        for state, word in [("signout_holds", "holds"), ("signout_uncleared", "fails"),
                            ("signout_form_unread", "neither")]:
            fact = maker_fact(profile, "sign-out", f"{framework}.signout",
                              {"state": state, "entry_found": "yes", "places": "app.py:1", "detail": ""})
            yield Case(f"{framework}-{state}", profile, facts_bytes([fact]), 0, word, requirement)

    for state, word in [("ident8_environment", "holds"), ("ident8_literal", "fails"), ("ident8_unread", "neither")]:
        fact = maker_fact("python/flask", "signing-key", "flask.signing_key",
                          {"state": state, "places": "app.py:1", "subject_condition": "none"})
        yield Case(f"flask-{state}", "python/flask", facts_bytes([fact]), 0, word, "IDENT-8")

    for state, word in [("enforced", "holds"), ("unauthorized_reach", "fails"), ("unread_guard", "neither")]:
        route = maker_fact("python/flask", "role-guard", "flask.role_guard_route",
                           {"at": "app:1", "route_kind": "role_guarded", "guard_state": state})
        listing = maker_fact("python/flask", "role-guard", "flask.role_guard_listing",
                             {"scope": "application", "listing_complete": "complete",
                              "total_route_count": 1, "role_route_count": 1})
        yield Case(f"flask-role-{state}", "python/flask", facts_bytes([route, listing]), 0, word, "AUTH-2")

    for state, word in [("holds", "holds"), ("disproven_fallthrough", "fails"), ("unread_predicate", "neither")]:
        entry = maker_fact("python/django", "role-guard", "django.role_guard_entry",
                           {"entry": "one", "module": "app", "route": "/", "view_kind": "function_def",
                            "guard_form": "permission_required", "guard_state": state})
        listing = maker_fact("python/django", "role-guard", "django.role_guard_listing",
                             {"doc": "app", "listing_read": "complete", "entries_total": 1, "role_guarded_count": 1,
                              "disproven_count": int(word == "fails"), "unread_count": int(word == "neither")})
        yield Case(f"django-role-{state}", "python/django", facts_bytes([entry, listing]), 0, word, "IDENT-2")

    # Each requirement actually exists in the other framework. Checking only
    # the requirement half of a key would write a record for these calls.
    yield Case("flask-django-only", "python/flask", facts_bytes([]), 2, requirement="IDENT-7")
    yield Case("django-flask-only", "python/django", facts_bytes([]), 2, requirement="AUTH-2")

def materialize(tests, directory):
    expected = {}
    for case in tests:
        folder = directory / case.name
        folder.mkdir()
        (folder / "facts.json").write_bytes(case.facts)
        expected[case.name] = {"exit": case.exit_code, **case.record()}
    (directory / "EXPECTED.json").write_bytes(json_bytes(expected))


def check(binary, tests, directory):
    success = True
    for case in tests:
        folder = directory / case.name
        output = folder / "record.json"
        observed = subprocess.run(
            [binary, case.profile, case.requirement, folder / "facts.json", output],
            capture_output=True, timeout=30, check=False,
        )
        matches = observed.returncode == case.exit_code
        if case.exit_code == 2:
            matches &= not output.exists() and observed.stdout == b"" and observed.stderr == NO_TERM
        else:
            record = json_bytes(case.record())
            matches &= output.is_file() and output.read_bytes() == record
            matches &= observed.stdout == record and observed.stderr == b""
        print(f"{case.name}: {'pass' if matches else 'mismatch'} (exit {observed.returncode}, expected {case.exit_code})")
        success &= matches
    return 0 if success else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--binary", type=Path)
    mode.add_argument("--materialize", type=Path)
    mode.add_argument("--self-check", action="store_true")
    parser.add_argument("--frameworks", action="store_true", help="exercise every served Flask and Django pair")
    args = parser.parse_args()
    tests = list(framework_cases() if args.frameworks else cases())
    if args.self_check:
        print(f"{len(tests)} model CLI cases ready")
        return 0
    if args.materialize:
        args.materialize.mkdir()
        materialize(tests, args.materialize)
        return 0
    with TemporaryDirectory(prefix="model-gap-cases-") as scratch:
        directory = Path(scratch)
        materialize(tests, directory)
        return check(args.binary.resolve(strict=True), tests, directory)


if __name__ == "__main__":
    raise SystemExit(main())
