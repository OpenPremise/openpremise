"""Prewritten Flask fact comparisons. Run from a verified checkout with the Linux build receipt."""
import argparse
import hashlib
import json
import platform
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIXTURES = ROOT / "kernel" / "cases" / "flask-guard"
EXPECTED = ("direct-refusal.json", "dead-refusal.json")
FILES = ("app.py", "requirements.txt")
RELATIONS = {
    "guard_basis": "flask.guard_basis",
    "declared_public": "flask.decl_public",
    "assumed_shapes": "flask.assumed_shape",
    "factory_conditions": "flask.factory_extension_condition",
}


def require(test, message):
    if not test:
        raise ValueError(message)


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def unique(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, f"duplicate JSON key {key!r}")
        result[key] = value
    return result


def load(path):
    return json.loads(path.read_bytes(), object_pairs_hook=unique)


def write(path, value):
    path.write_text(json.dumps(value, sort_keys=True, indent=2) + "\n", encoding="utf-8")


def canonical(value):
    return json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(",", ":"), allow_nan=False)


def inputs(path):
    case = load(path)
    name = case["case"]
    require(name in {"01-guard-expr-shortcircuit-and", "01-guard-expr-shortcircuit-and-twin"}, "unknown fixture")
    folder = FIXTURES / "apps" / name
    source = folder / "SOURCES.json"
    declaration = folder / "declaration.json"
    require(sha(source) == case["source_document_sha256"], f"{name}: source document changed")
    require(sha(declaration) == case["declaration_sha256"], f"{name}: declaration changed")
    sources = load(source)
    require(set(sources) == {*FILES, "SHA256SUMS"}, f"{name}: unexpected source inventory")
    files = {f: "\n".join(sources[f]).encode() for f in FILES}
    all_bytes = {**files, "declaration.json": declaration.read_bytes()}
    expected_sums = sorted(f"{hashlib.sha256(data).hexdigest()}  {f}" for f, data in all_bytes.items())
    require(sorted(line for line in sources["SHA256SUMS"] if line) == expected_sums, f"{name}: input seal mismatch")
    return case, files, declaration


def premise():
    pid = (HERE / "PREMISE-ID.txt").read_text().strip()
    matches = [r for r in load(ROOT / "premises/PREMISES.json")["premises"] if r["id"] == pid]
    require(len(matches) == 1, "maker successor is absent from the production ledger")
    row = matches[0]
    path = "kernel/profiles/python/flask/identity/KINDS.maker.json"
    pin = sha(ROOT / path)
    require(row["artefact"] == {"kind":"file", "path":path, "sha":pin}, "maker vocabulary pin changed")
    key = hashlib.sha256(canonical({"pin": pin, "statement": row["statement"]}).encode()).hexdigest()
    require(key == pid, "maker statement or its vocabulary differs from the content key")
    for name in EXPECTED:
        require(f"{name} (SHA-256 {sha(HERE/name)})" in row["statement"], f"{name}: expectation changed")
    return row


def check_identity_vocabulary(pin, row):
    """The production lay joins all Flask groups. The premise pins the source identity group."""
    source_path = ROOT / row["artefact"]["path"]
    source_digest = sha(source_path)
    require(source_digest == row["artefact"]["sha"], "identity maker source changed")
    source = load(source_path)
    manifest = load(pin / "MANIFEST.json")
    require(manifest["profile"] == "python/flask" and manifest["served"] is True
            and "identity" in manifest["groups"], "served Flask identity group missing")
    name = "KINDS.maker.json"
    digest = sha(pin / name)
    entries = [item for item in manifest["vocabulary"] if item["file"] == name]
    require(len(entries) == 1 and entries[0]["sha256"] == digest, "maker pin differs from its manifest")
    if manifest["groups"] == ["identity"]:
        require(digest == source_digest, "single-group maker vocabulary changed")
    joined = load(pin / name)
    require(joined["schema"] == source["schema"] and joined["prefix"] == source["prefix"]
            and joined["max_id_length"] >= source["max_id_length"], "maker vocabulary header differs")
    for member in ("kinds", "gap_constructs"):
        actual = {}
        for item in joined.get(member, []):
            require(item["id"] not in actual, f"duplicate joined {member}: {item['id']}")
            actual[item["id"]] = canonical(item)
        for item in source.get(member, []):
            require(actual.get(item["id"]) == canonical(item), f"joined {member} differs: {item['id']}")
    return source_digest


def checked_fields(rules, case):
    rule, = (r for r in rules if r["rule_id"] == "auth1_route")
    group = rule["parameters"]["keys"]
    fields = {g["field"]["name"] for g in group}
    fields.update(condition["field"]["name"] for row in rule["parameters"]["table"]["rows"] for condition in row["when"])
    for at, values in case["routes"].items():
        require(fields <= values.keys(), f"{at}: prewritten document lacks tested fields {sorted(fields-values.keys())}")


def compare(case, facts):
    require(isinstance(facts, list) and facts, "no raw fact list")
    by_id = {}
    for fact in facts:
        fid = fact["id"]
        require(isinstance(fid, str) and fid not in by_id, f"duplicate or invalid fact id {fid!r}")
        by_id[fid] = fact
    routes = {}
    gaps = []
    relations = {key: [] for key in RELATIONS}
    for fact in facts:
        kind, values = fact["kind"], fact["values"]
        if kind == "flask.route":
            at = values["at"]
            require(at in case["routes"] and at not in routes, f"unexpected or duplicated route group {at!r}")
            require(fact["status"] == "known", f"{at}: unresolved route identity")
            identity = hashlib.sha256(canonical([at]).encode()).hexdigest()
            require(fact["id"] == kind + ":" + identity, f"{at}: wrong route identity")
            routes[at] = {f: values[f] for f in case["routes"][at]}
        elif kind in RELATIONS.values():
            require(fact["status"] == "known", f"{kind}: unresolved record")
            for key, target in RELATIONS.items():
                if kind == target:
                    relations[key].append(values)
                    break
        elif kind == "syn.gap" and values.get("withholds_kind") == "flask.route":
            route = None
            if values["withholds_fact"] is not None:
                target = by_id[values["withholds_fact"]]
                require(target["kind"] == "flask.route" and values["extent"] == "fact", "invalid covering route gap")
                route = target["values"]["at"]
            require(fact["status"] == "known", "unresolved covering gap")
            gaps.append([route, values["withholds_field"], values["construct"]])
    got = {"routes": routes, "route_gaps": sorted(gaps, key=canonical)}
    got.update({key: sorted(rows, key=canonical) for key, rows in relations.items()})
    for relation, actual in got.items():
        want = case[relation]
        if isinstance(want, list):
            want = sorted(want, key=canonical)
        # JSON has distinct boolean and number types, unlike Python equality.
        require(canonical(want) == canonical(actual),
                f"{case['case']} {relation} differs\nexpected {canonical(want)}\nobserved {canonical(actual)}")
    return got


def run(command, cwd=ROOT, silent=False):
    proc = subprocess.run(command, cwd=cwd, stdin=subprocess.DEVNULL, capture_output=True, timeout=600)
    require(proc.returncode == 0 and b"stopped on a fault of ours" not in proc.stderr,
            f"{command[0]} {command[1]} rc {proc.returncode}: {proc.stderr[-1500:].decode(errors='replace')}")
    if not silent and proc.stderr:
        sys.stderr.buffer.write(proc.stderr)
    return proc.stdout.decode().strip()


def frozen_document(row, cases):
    return {"premise":row["id"], "vocabulary_sha256":row["artefact"]["sha"], "cases":[
        {"expectation_sha256":sha(path), "document":case} for path, case, _, _ in cases]}


def run_case(kernel, pinned, directory, path, case, files, decl):
    directory.mkdir()
    src = directory / "source"
    src.mkdir()
    for filename, content in files.items():
        (src / filename).write_bytes(content)
    decl_path = directory / "declaration.json"
    decl_path.write_bytes(decl.read_bytes())
    snap = directory / "snapshot.json"
    looked = directory / "LOOKED.json"
    py = [sys.executable, "-I", "-B"]
    run([*py, ROOT/"tools/py_ast_snapshot.py", "--input", src, "--scope-declaration", decl_path, "--out", snap])
    run([*py, ROOT/"tools/looked_record.py", "--repo", src, "--snapshot", snap, "--declaration", decl_path, "--out", looked])
    run([kernel, "check", "--profile", "python/flask", "--premise-floor", "general", "--pinned", pinned,
         "--snapshot", snap, "--declaration", decl_path, "--looked", looked, "--out", directory/"claims.json"])
    facts = directory / "facts.json"
    claims = load(directory / "claims.json")
    require(claims.get("schema") == "assure-core.claims/v3" and claims.get("profile_id") == "python/flask"
            and claims.get("premise_floor") == "general", "kernel did not produce the requested profile and floor")
    result = compare(case, load(facts))
    projected = directory / "observed.json"
    write(projected, result)
    return {"case": case["case"], "expectation_sha256": sha(path), "source_document_sha256": case["source_document_sha256"],
            "declaration_sha256": sha(decl_path), "snapshot_sha256": sha(snap), "looked_sha256": sha(looked),
            "facts_sha256": sha(facts), "claims_sha256": sha(directory / "claims.json"), "observed_sha256": sha(projected)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preflight", action="store_true")
    parser.add_argument("--kernel", type=Path)
    parser.add_argument("--build-receipt", type=Path)
    parser.add_argument("--out", type=Path)
    parser.add_argument("--compare-receipt", type=Path, help="Require equality with an earlier complete raw run.")
    args = parser.parse_args()
    cases = [(HERE / name, *inputs(HERE / name)) for name in EXPECTED]
    row = premise()
    rules = load(ROOT / "kernel/profiles/python/flask/identity/RULES.json")
    for _, case, _, _ in cases:
        checked_fields(rules, case)
    if args.preflight:
        require(not any((args.kernel, args.build_receipt, args.out, args.compare_receipt)), "choose preflight or a run")
        with tempfile.TemporaryDirectory() as work:
            pin = Path(work) / "pinned"
            run([sys.executable, "-I", "-B", ROOT/"tools/profile_folder.py", "lay", "--repo", ROOT,
                 "--profile", "python/flask", "--served", "yes", "--out", pin])
            check_identity_vocabulary(pin, row)
        print(f"{len(cases)} prewritten fact documents, source seals and served maker vocabulary verified")
        return
    require(all((args.kernel, args.build_receipt, args.out)), "--kernel, --build-receipt and --out are required")
    require(platform.python_implementation() == "CPython" and platform.python_version() == "3.14.8", "CPython 3.14.8 required")
    kernel, out = args.kernel.resolve(strict=True), args.out.resolve()
    build = load(args.build_receipt)
    head = run(["git", "rev-parse", "HEAD"])
    require(build["git_head"] == head and build["kernel_sha256"] == sha(kernel), "kernel or source differs from build receipt")
    paths = [HERE.relative_to(ROOT), "tools/py_ast_snapshot.py", "tools/looked_record.py", "tools/profile_folder.py",
             "ci/tools/premise_footings.py", "ci/tools/tree_check.py", "premises/PREMISES.json",
             "kernel/profiles/python/flask/PROFILE.json", "kernel/profiles/python/flask/identity"]
    require(not run(["git", "diff", "--name-only", "HEAD", "--", *paths]), "evidence inputs differ from the build checkout")
    out.mkdir(parents=True, exist_ok=False)
    pin = out / "pinned"
    run([sys.executable, "-I", "-B", ROOT/"tools/profile_folder.py", "lay", "--repo", ROOT, "--profile", "python/flask",
         "--served", "yes", "--out", pin])
    pinned = {f.name: sha(f) for f in sorted(pin.iterdir())}
    identity_digest = check_identity_vocabulary(pin, row)
    write(out/"CASE.txt", frozen_document(row, cases))
    complete = {"premise":row["id"], "case_sha256":sha(out/"CASE.txt"), "git_head":head, "kernel_sha256":sha(kernel), "verifier_sha256":sha(Path(__file__)),
                "build_receipt_sha256":sha(args.build_receipt), "identity_vocabulary_sha256":identity_digest,
                "production_pins":pinned, "cases":[]}
    for path, case, files, decl in cases:
        complete["cases"].append(run_case(kernel, pin, out/path.stem, path, case, files, decl))
    require(sha(kernel) == build["kernel_sha256"] and pinned == {f.name: sha(f) for f in sorted(pin.iterdir())},
            "kernel or production pins changed during comparison")
    if args.compare_receipt:
        require(canonical(complete) == canonical(load(args.compare_receipt)), "independent run receipt differs")
    write(out/"RESULT.json", complete)
    print(f"{len(cases)} comparisons agreed; complete evidence in {out}")


def verify_files(folder, receipt):
    require(sha(folder / "CASE.txt") == receipt["case_sha256"], "case document changed")
    pin = folder / "pinned"
    require(receipt["production_pins"] == {p.name:sha(p) for p in sorted(pin.iterdir())}, "production pins changed")
    expected = []
    for name in EXPECTED:
        path = HERE / name
        case, files, decl = inputs(path)
        result = folder / path.stem
        for filename, content in files.items():
            require((result / "source" / filename).read_bytes() == content, f"{case['case']} source changed")
        require((result / "declaration.json").read_bytes() == decl.read_bytes(), "declaration changed")
        facts = load(result / "facts.json")
        observed = compare(case, facts)
        require(canonical(observed) == canonical(load(result / "observed.json")), "projection changed")
        expected.append({"case":case["case"], "expectation_sha256":sha(path),
                         "source_document_sha256":case["source_document_sha256"],
                         **{key + "_sha256": sha(result / filename) for key, filename in (
                             ("declaration","declaration.json"), ("snapshot","snapshot.json"), ("looked","LOOKED.json"),
                             ("facts","facts.json"), ("claims","claims.json"), ("observed","observed.json"))}})
    require(canonical(expected) == canonical(receipt["cases"]), "raw run differs from receipt")


def assemble(args):
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("first", "repeat", "review", "out"):
        parser.add_argument("--"+name, required=True, type=Path)
    args = parser.parse_args(args)
    first, repeat = args.first.resolve(strict=True), args.repeat.resolve(strict=True)
    require(not first.samefile(repeat), "distinct run directories required")
    row = premise()
    receipt = load(first / "RESULT.json")
    require(receipt["premise"] == row["id"], "wrong maker premise")
    require(receipt["git_head"] == run(["git","rev-parse","HEAD"]), "wrong source head")
    require(receipt["verifier_sha256"] == sha(HERE/"verify.py"), "wrong comparison program")
    require(receipt["identity_vocabulary_sha256"] == row["artefact"]["sha"], "wrong identity maker vocabulary")
    require((first/"RESULT.json").read_bytes() == (repeat/"RESULT.json").read_bytes(), "repeat result differs")
    cases = [(HERE/name, *inputs(HERE/name)) for name in EXPECTED]
    frozen = frozen_document(row, cases)
    for directory in (first, repeat):
        require(canonical(load(directory/"CASE.txt")) == canonical(frozen), "frozen case document differs")
        check_identity_vocabulary(directory / "pinned", row)
        verify_files(directory, receipt)
    review = load(args.review)
    require(review["second_read"] == "another-model-or-a-person", "independent reading required")
    for key, expected in (("git_head",receipt["git_head"]), ("premise",row["id"]), ("case_sha256",receipt["case_sha256"]),
                          ("result_sha256",sha(first/"RESULT.json"))):
        require(review[key] == expected, f"review did not bind {key}")
    require(isinstance(review["reviewer"], str) and review["reviewer"].strip(), "reviewer is missing")
    observations = review["case_readings"]
    require(isinstance(observations,dict) and set(observations) == {r["case"] for r in receipt["cases"]},
              "a case lacks an independent reading")
    for case, comment in observations.items():
        require(isinstance(comment,str) and comment.strip(), f"{case}: empty independent comparison")
    # Assemble privately. A failed footing check cannot leave a partly publishable record directory.
    out = args.out.resolve()
    require(not out.exists(), "output already exists")
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out.parent) as temp:
        stage = Path(temp) / "candidate"
        evidence = stage / "premises" / "footings" / row["id"]
        evidence.mkdir(parents=True)
        rel = row["artefact"]["path"]
        (stage/rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT/rel,stage/rel)
        write(stage/"premises/PREMISES.json", {"schema":"assure-core.premise/v1", "premises":[row]})
        shutil.copyfile(first/"CASE.txt", evidence/"CASE.txt")
        write(evidence/"RESULT.txt", {"run":receipt, "independent_read":review,
                "run_receipt_sha256":sha(first/"RESULT.json"), "review_bytes_sha256":sha(args.review)})
        cited = lambda f: {"path":(evidence/f).relative_to(stage).as_posix(), "sha256":sha(evidence/f)}
        form = {"schema":"assure-core.premise-footing/v1", "kind":"run", "premise":row["id"],
                "pinned":{"path":rel,"sha256":row["artefact"]["sha"]}, "expected":len(receipt["cases"]),
                "as_expected":len(receipt["cases"]), "second_read":review["second_read"],
                "case":cited("CASE.txt"), "result":cited("RESULT.txt"),
                "not_established":[{"what":d["not_established"],"work":d["work"]} for d in row["limit_items"]]}
        write(evidence.with_suffix(".json"), form)
        run([sys.executable,"-I","-B",ROOT/"ci/tools/premise_footings.py","check","--repo",stage])
        # Only the three production record files are delivered. The scratch ledger served the disposable gate.
        (stage/"premises/footings").rename(out)
    print(f"Verified record {row['id']} under {out}")


if __name__ == "__main__":
    try:
        if sys.argv[1:2] == ["record"]:
            assemble(sys.argv[2:])
        else:
            main()
    except (OSError, ValueError, TypeError, KeyError, subprocess.TimeoutExpired) as error:
        raise SystemExit(str(error)) from error
