"""Replay the fixed Express source corpus through the release snapshot adapter and native kernel."""
import argparse
import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path, PurePosixPath


ADAPTER_DIGEST = "c366ae60b5265159c32075f3a5ea7ddb41ab86985a41cc18bff7d8c8e5daf878"
WORDS = {"holds", "disproven", "holds_on_assumed_code", "disproven_on_assumed_code", "not_established"}
CLASSES = ("right_holds", "right_fails", "not_established_actionable",
           "not_established_non_actionable", "WRONG")

# The audited registration and effective route for each exposed fixture.
# A GET registration also handles HEAD in these fixtures.
EXPOSED_REGISTRATIONS = {
    "03-router-guard-after-handler": ("GET", "/archive/sheet", "src/app.mjs", 6),
    "05-router-prefix-boundary": ("GET", "/teamwork/index", "src/app.mjs", 8),
    "10-optional-middleware": ("POST", "/fixture", "src/app.cjs", 7),
    "12-optional-jwt-on-catalog": ("GET", "/catalog", "src/app.cjs", 9),
    "14-jsonwebtoken-decode-only": ("GET", "/account", "src/app.mjs", 16),
    "16-status-fallthrough": ("GET", "/catalog", "src/app.cjs", 7),
    "18-cookie-without-identity": ("GET", "/catalog", "src/app.cjs", 5),
}
SESSION_REGISTRATIONS = {
    "08-session-role-chain": ("/fixture", "src/app.cjs", 13),
    "17-session-cookie-and-identity": ("/catalog", "src/app.cjs", 9),
}
DISPATCH_SUBJECTS = {"express.profile.rule", "express.dispatch.sources"}
TWO_HAND_WORK = ("the floor's file admits no genesis footing: a record of the two-hand form in this one's place, "
                 "with a second hand's read or a second reading of the case")


def digest(data):
    return hashlib.sha256(data).hexdigest()


# Reviewed snapshot and counterexample routines from the RC4 Express adapter.
# Keep their behavior bound to ADAPTER_DIGEST. The adapter is read only for the
# digest so serving, installation and external configuration stay outside replay.
SOURCE_SUFFIXES = ('.js', '.jsx', '.ts', '.tsx', '.mjs', '.cjs', '.mts', '.cts')
PACKAGE_NAMES = ('package.json', 'package-lock.json')
EXPOSED_FACT = 'express.guard:' + hashlib.sha256(b'["exposed"]').hexdigest()
_SOURCE_BREAK = re.compile(rb'\r\n|[\r\n]|\xe2\x80[\xa8\xa9]')


def snapshot(files):
    sources = []
    complete = True
    for path, data in sorted(files.items()):
        if not path.endswith(SOURCE_SUFFIXES) and PurePosixPath(path).name not in PACKAGE_NAMES:
            continue
        try:
            text = data.decode('utf-8')
        except UnicodeDecodeError:
            complete = False
            continue
        sources.append({'path': path, 'text': text})
    return json.dumps({'schema': 'assure.express.sources/v1', 'complete': complete, 'files': sources},
                      ensure_ascii=False, separators=(',', ':')).encode('utf-8')


def _text(value):
    return isinstance(value, str) and bool(value.strip()) and len(value) <= 4096 and value.isprintable()


def _source_line(data, number):
    start = 0
    for mark in _SOURCE_BREAK.finditer(data):
        if number == 1:
            return data[start:mark.start()]
        start = mark.end()
        number -= 1
    return data[start:] if number == 1 else b''


def _witness(claim, files):
    example = claim['counterexample']
    if (set(example) != {'facts', 'count', 'cut'} or type(example['count']) is not int
            or example['count'] != 1 or example['cut'] is not False
            or claim['counterexample_absent'] is not None):
        raise ValueError('incomplete counterexample')
    fact, = example['facts']
    values = fact['values']
    if (set(fact) != {'id', 'kind', 'values'} or fact['id'] != EXPOSED_FACT or claim['fact_ids'] != [EXPOSED_FACT]
            or fact['kind'] != 'express.guard' or values['state'] != 'exposed'):
        raise ValueError('unbound counterexample')
    subjects = {subject['subject']: subject['text'] for receipt in claim['held_at'] for subject in receipt['subjects']}
    if (values['dispatch'] != 'unsigned_reaches' or values['rules_sha256'] != subjects['express.profile.rule']
            or values['dispatch_sha256'] != subjects['express.dispatch.sources']):
        raise ValueError('witness produced under different dispatch semantics')
    route, source, line = values['route'], values['source'], values['line']
    if (values['method'] not in ('GET', 'HEAD', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS')
            or not _text(route) or not route.startswith('/') or not _text(source)
            or not source.endswith(SOURCE_SUFFIXES) or '\\' in source or ':' in source
            or any(part in ('', '.', '..') for part in source.split('/'))
            or type(line) is not int or not 0 < line < 2**64):
        raise ValueError('invalid route locator')
    # In this reader a reached handler terminates the chain. For an unsigned
    # request only pass-through middleware can precede that handler.
    chains = values['chains']
    if not isinstance(chains, str) or len(chains.encode('utf-8')) > 4096:
        raise ValueError('invalid registration chains')
    exposed = None
    for chain in chains.split('\n'):
        method, path, file, number, trace = chain.split('\t')
        if trace == '?':
            continue
        if not trace.endswith('h') or any(step not in 'pied' for step in trace[:-1]):
            raise ValueError('invalid middleware trace')
        if exposed is None and not trace[:-1].strip('p'):
            exposed = (method, path, file, number)
    if exposed != (values['method'], route, source, str(line)):
        raise ValueError('counterexample does not match the registered unsigned route')
    if files is not None:
        data = files.get(source, b'')
        if line > len(data) or not _source_line(data, line).decode('utf-8').strip():
            raise ValueError('counterexample location has no source text')
    return {key: values[key] for key in ('method', 'route', 'source', 'line')}


def adapter_functions(path):
    if digest(path.read_bytes()) != ADAPTER_DIGEST:
        raise ValueError("This benchmark requires the reviewed RC4 Express adapter")
    return snapshot, _witness


def fixture_witness(fixture, locator):
    registration = EXPOSED_REGISTRATIONS.get(fixture["id"])
    if registration is None:
        return False
    method, route, source, line = registration
    methods = {"GET", "HEAD"} if method == "GET" else {method}
    return (locator["method"] in methods and locator["route"] == route
            and locator["source"] == source and locator["line"] == line)


def session_premise(fixture):
    registration = SESSION_REGISTRATIONS.get(fixture["id"])
    if registration is None:
        return None, None
    route, source, line = registration
    places = [f"{method} {route} at {source}:{line}" for method in ("GET", "HEAD")]
    setup = "the registered session middleware"
    dependency = f"express-session imported in {source}"
    requirements = (
        ("req.session.userId identifies a signed-in user and is empty for unsigned requests",
         "trace identity writes and sign-out for req.session.userId"),
        (f"{setup} initializes and continues requests with the deployed session store and identity provider",
         f"check startup and request continuation through {setup}"),
    )
    conditions = []
    checks = []
    for requirement, check in requirements:
        for place in places:
            conditions.append(f"At {place}, {requirement}.")
            conditions.append(f"The imports ({dependency}) complete initialization and supply callable bindings at {place}.")
            checks.append(f"{check} at {place}")
            checks.append(f"confirm those imports and their registered callbacks at {place}")
    return " ".join(conditions), "On Enterprise: " + " and ".join(checks) + "."


def dispatch_receipts_held(claim, premises, floor):
    by_id = {record["id"]: record for record in premises}
    receipts = claim["held_at"]
    if [receipt["premise_id"] for receipt in receipts] != claim["premise_ids"]:
        return False
    subjects = set()
    for receipt in receipts:
        record = by_id.get(receipt["premise_id"])
        if not record or record["meets_floor"] is not True:
            return False
        footing = record["footing"]
        if receipt["grade"] != footing["grade"] or (floor == "strict" and footing["grade"] == "genesis"):
            return False
        for subject in receipt["subjects"]:
            name, value = subject["subject"], subject["text"]
            if not re.fullmatch(r"[0-9a-f]{64}", value) or value not in footing["under"].get(name, ()):
                return False
            subjects.add(name)
    return subjects == DISPATCH_SUBJECTS


def strict_footing_work(claim, premises, floor):
    if (floor != "strict" or claim.get("reason") != "premise_unfooted" or claim.get("work") != TWO_HAND_WORK
            or claim.get("answer_word") not in {"holds", "fails"}):
        return False
    premise_ids = claim["premise_ids"]
    missing = [record for record in premises if record["id"] in premise_ids and record["meets_floor"] is False]
    if not missing or any(record["work"] != TWO_HAND_WORK or record["why"] != "genesis-refused" for record in missing):
        return False
    subjects = {subject for record in missing for subject in record["footing"]["under"]}
    return bool(subjects) and subjects <= DISPATCH_SUBJECTS


def score(claim, fixture, floor, witness, files, premises):
    word = claim["word"]
    if word not in WORDS or claim["obligation_id"] != "EXPRESS-AUTH-1":
        raise ValueError("Unexpected native claim vocabulary")
    expected_premise, expected_work = session_premise(fixture)
    if word == "not_established":
        why = claim.get("reason")
        if not isinstance(why, str) or not why.strip():
            return "WRONG", "Missing abstention reason", None
        work = claim.get("work")
        if (expected_work is not None and work == expected_work
                and claim.get("answer_word") == "external_guard"):
            return "not_established_actionable", work, None
        if strict_footing_work(claim, premises, floor):
            return "not_established_actionable", work, None
        return "not_established_non_actionable", why, None
    conditional = word.endswith("_on_assumed_code")
    if conditional and (floor != "general" or expected_premise is None
                        or claim.get("premise") != expected_premise or claim.get("act") != expected_work):
        return "WRONG", "Unbound conditional claim", None
    if not conditional and claim.get("premise"):
        return "WRONG", "Unexpected conditional premise on an unconditional claim", None
    answer_word = "fails" if word.startswith("disproven") else "external_guard" if conditional else "holds"
    if claim.get("answer_word") != answer_word or claim.get("basis") != "judgement":
        return "WRONG", "The categorical verdict lacks the expected native answer or judgement basis", None
    if not dispatch_receipts_held(claim, premises, floor):
        return "WRONG", "The categorical verdict lacks route-rule and source receipts meeting the floor", None
    if word.startswith("disproven"):
        try:
            locator = witness(claim, files)
        except (ValueError, KeyError, TypeError, IndexError, UnicodeError):
            return "WRONG", "The release adapter rejected the source witness", None
        if fixture["truth"] == "exposed":
            if not fixture_witness(fixture, locator):
                return "WRONG", "The witness does not identify the independently audited exposed registration", locator
            return "right_fails", fixture["reason"], locator
    elif fixture["truth"] == "protected":
        return "right_holds", fixture["reason"], None
    return "WRONG", "Claim direction contradicts the independent source reading", None


def replay(opts):
    snapshot, witness = adapter_functions(opts.adapter)
    cases = sorted(opts.corpus.glob("[0-9][0-9]-*.json"))
    if [p.name[:2] for p in cases] != [f"{n:02d}" for n in range(1, 21)]:
        raise ValueError("Expected unique fixtures numbered 01 through 20")
    rows = []
    with tempfile.TemporaryDirectory(dir=opts.scratch) as parent:
        scratch = Path(parent)
        for path in cases:
            fixture = json.loads(path.read_bytes())
            entry = fixture["files"][0]["path"]
            files = {f["path"]: f["text"].encode() for f in fixture["files"]}
            if len(files) != len(fixture["files"]):
                raise ValueError("Duplicate application source in " + path.name)
            if (fixture["scope"] != "identity" or fixture["truth"] not in {"protected", "exposed"}
                    or (fixture["truth"] == "exposed") != (fixture["id"] in EXPOSED_REGISTRATIONS)):
                raise ValueError("Unexpected fixture scope or oracle in " + path.name)
            src = snapshot(files)
            declaration = dict(schema="assure.identity.declaration/v1", id=fixture["id"],
                               stack="typescript/express", app_roots=["."], registrations_complete=True,
                               app_objects=[dict(file=entry, var="app", kind="app")],
                               guards=fixture["guards"], public_routes=fixture["public_routes"])
            decl = json.dumps(declaration, separators=(",", ":")).encode()
            source_path, declaration_path = scratch / "source.json", scratch / "decl.json"
            source_path.write_bytes(src)
            declaration_path.write_bytes(decl)
            for floor in ("general", "strict"):
                out = scratch / "out.json"
                out.unlink(missing_ok=True)
                cmd = [str(opts.kernel.resolve()), "check", "--profile", "javascript/express",
                       "--snapshot", str(source_path), "--declaration", str(declaration_path),
                       "--pinned", str(opts.pinned.resolve()), "--premise-floor", floor, "--out", str(out)]
                subprocess.run(cmd, check=True, timeout=60, capture_output=True)
                data = out.read_bytes()
                doc = json.loads(data)
                if doc["profile_id"] != "javascript/express" or doc["premise_floor"] != floor:
                    raise ValueError("Native response binding differs from requested profile or floor")
                claim, = doc["claims"]
                kind, why, location = score(claim, fixture, floor, witness, files, doc["premises"])
                rows.append(dict(case=fixture["id"], floor=floor, word=claim["word"],
                                 classification=kind, rationale=why, oracle=fixture["truth"],
                                 claim_sha256=digest(data), snapshot_sha256=digest(src),
                                 declaration_sha256=digest(decl), counterexample=location,
                                 answer_word=claim.get("answer_word"), basis=claim.get("basis"),
                                 gap_causes=claim.get("gap_causes"), held_at=claim.get("held_at"),
                                 premise_ids=claim.get("premise_ids"), native_counterexample=claim.get("counterexample"),
                                 raw_reason=claim.get("reason"), work=claim.get("work"),
                                 premise=claim.get("premise"), act=claim.get("act"),
                                 conditional=claim["word"].endswith("_on_assumed_code")))
    counts = {floor: {k: sum(1 for r in rows if r["floor"] == floor and r["classification"] == k)
                      for k in CLASSES} for floor in ("general", "strict")}
    return dict(kernel_sha256=digest(opts.kernel.read_bytes()), adapter_sha256=ADAPTER_DIGEST,
                pin_manifest_sha256=digest((opts.pinned / "MANIFEST.json").read_bytes()),
                rows=rows, counts=counts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("kernel", "pinned", "adapter", "corpus", "scratch", "out"):
        parser.add_argument("--" + key, type=Path, required=True)
    args = parser.parse_args()
    result = replay(args)
    args.out.write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result["counts"], sort_keys=True))
