"""Run the production stdlib profile on complete, isolated fixture repositories."""
import argparse
import ast
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
PROFILE = "python/stdlib-http"
SELECTED = "selected-entry.ident-1"
RELEASES = ("3.11.18", "3.12.3", "3.12.16", "3.13.18", "3.14.8", "3.14.10")
BASE = "3.14.8"
GUARD_RECEIPT = hashlib.sha256(b"stdhttp.selected_entry/status_at_entry=denied/v1").hexdigest()


def check(condition, message):
    if not condition:
        raise ValueError(message)


def read(path):
    return json.loads(path.read_bytes())


def write(path, data):
    path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def cases():
    fixtures = ROOT / "ci/fixtures/stdlib_selected_entry"
    http = (fixtures / "http.py").read_text(encoding="utf-8")
    wsgi = (fixtures / "wsgi.py").read_text(encoding="utf-8")
    for release in RELEASES:
        for family, source in (("http", http), ("wsgi", wsgi)):
            yield family + "-" + release, family, source, release, True
    yield "never-served", "http", http.replace("server.serve_forever()", "pass"), BASE, False
    yield "interrupted", "http", http.replace("server = ", "raise RuntimeError()\nserver = "), BASE, False
    yield "unresolvable-address", "http", http.replace('("", 0)', '("bad\\x00host", 0)'), BASE, False
    yield "inherited-header", "wsgi", wsgi.replace(", ServerHandler", "").replace(
        "ServerHandler.os_environ = {}\n", ""), BASE, False
    yield "wsgi-header-collision", "wsgi", wsgi.replace("HTTP_AUTHORIZATION", "HTTP_X_API_KEY"), BASE, False
    yield "unread-release", "http", http, "3.12.4", False


def prepare(folder, case, family, text, release):
    source = folder / "source"
    source.mkdir(parents=True)
    (source / "server.py").write_text(text, encoding="utf-8")
    (source / ".python-version").write_text(release + "\n", encoding="ascii")
    app = {"kind": "app", "module": "server", "name": "application"}
    if family == "http":
        app.update(name="Handler", func="do_GET")
    manifest = {"schema": "assure.identity.declaration/v1", "id": "case-stdlib-" + case,
                "stack": PROFILE, "app_roots": ["."], "app_objects": [app],
                "interpreter_release": release, "public_routes": [], "guards": [], "libraries": [],
                "credentials": [{"id": "request-key", "kind": "api_key", "carrier": "header",
                                 "carrier_name": "X-Api-Key" if case == "wsgi-header-collision" else "Authorization"}]}
    decl = source / "declaration.json"
    write(decl, manifest)
    snap, looked = folder / "snapshot.json", folder / "LOOKED.json"
    for tool, args in (("py_ast_snapshot.py", ["--input", source, "--out", snap]),
                       ("looked_record.py", ["--repo", source, "--declaration", decl, "--snapshot", snap, "--out", looked])):
        subprocess.run([sys.executable, "-I", "-B", ROOT / "tools" / tool, *args], check=True, timeout=120)
    snapshot = read(snap)
    check(set(snapshot["files"]) == {"server.py", "declaration.json", ".python-version"}
          and not any(snapshot["walk_left_out"].values()), "incomplete snapshot in " + case)
    for name, item in snapshot["files"].items():
        check(item["sha256"] == sha(source / name), "source/snapshot mismatch in " + case)
    coverage = read(looked)
    check(coverage["schema"] == "assure-core.looked/v1" and
          {place["place"] for place in coverage["places"]} == {".", "**"}, "incomplete LOOKED in " + case)
    return decl, snap, looked


def premise_map(pinned):
    table = read(pinned / "CLAIMS-TABLE.json")
    foot = {p["id"]: p for p in read(pinned / "FOOTINGS.json")["premises"]}
    out = {}
    primary, = (line for line in table["lines"] if line["obligation_id"] == "IDENT-1")
    check(primary["answer_kind"] == "stdhttpa.obligation" and primary["answer_rule"] == "fold.ident-1",
          "missing historical primary rule")
    for row in table["alternative_lines"]:
        if row["obligation_id"] != "IDENT-1" or row["answer_rule"] != SELECTED:
            continue
        pid, = row["premise_ids"]
        entry = foot[pid]
        release, = entry["footing"]["releases"]
        check(row["answer_kind"] == "stdhttpa.selected_entry" and row["release"] == {
            "kind": "pysyn.declared_interpreter_release", "operand": "release",
            "where": {"operand": "release", "text": release}}, "wrong selected rule or release predicate")
        check(release not in out and entry["why"] == "meets-genesis" and entry["meets_floor"] is True,
              "duplicate release or missing genesis footing")
        out[release] = entry
    check(set(out) == set(RELEASES), "selected rule must name all six release-specific premises")
    ledger = {entry["alias"]: entry["id"] for entry in read(ROOT / "premises/PREMISES.json")["premises"]}
    for release, entry in out.items():
        alias = "READ" if release == BASE else "SAME-" + release.replace(".", "-")
        check(entry["id"] == ledger["P-LIB-CPYTHON-HTTP-SELECTED-ENTRY-" + alias],
              "selected rule names a different release premise for " + release)
    guard, = (item for item in table["under"] if item["subject"] == "selected.guard")
    receipt_filters = ({"operand": "status_at_entry", "text": "denied"},
                       {"operand": "guard_receipt", "text": GUARD_RECEIPT})
    check(guard["kind"] == "stdhttp.selected_entry" and guard["operand"] == "guard_receipt"
          and guard["where"] in receipt_filters
          and set(guard["premises"]) == {entry["id"] for entry in out.values()},
          "selected premises are not bound to the positive source receipt")
    return out


def assess(pinned, folder, expected, release, floor, premise):
    doc = read(folder / "claims.json")
    check(doc["schema"] == "assure-core.claims/v3" and doc["premise_floor"] == floor and
          doc["profile_id"] == PROFILE and doc["closed_list_sha256"] == sha(pinned / "CLAIMS-TABLE.json"),
          "claim document binding")
    claim, = (c for c in doc["claims"] if c["obligation_id"] == "IDENT-1")
    raw, = (fact for fact in read(folder / "facts.json") if fact["kind"] == "stdhttp.selected_entry")
    value = raw["values"]
    check(raw["status"] == "known" and value["obligation"] == "IDENT-1" and
          value["status_at_entry"] == ("denied" if expected else "unread"), "selected maker value")
    check(value["guard_receipt"] == (GUARD_RECEIPT if expected else None), "unchecked guard receipt")
    want = "holds" if expected and floor == "general" else "not_established"
    check(claim["word"] == want and claim.get("counterexample") is None and not claim.get("assumed_code"),
          "unexpected claim " + str(claim))
    if expected:
        check(value["path"] == "server.py" and type(value["line"]) is int and value["line"] > 0,
              "missing selected guard locator")
        pid = premise["id"]
        check(claim["premise_ids"] == [pid], "wrong release-specific premise")
        receipt, = (r for r in doc["premises"] if r["id"] == pid)
        check(receipt["footing"]["record_sha256"] == premise["footing"]["record_sha256"],
              "missing release evidence")
        if floor == "general":
            hold, = claim["held_at"]
            check(hold["release"] == release and hold["premise_id"] == pid and hold["grade"] == "genesis"
                  and hold["subjects"] == [{"subject": "selected.guard", "text": GUARD_RECEIPT}]
                  and receipt["meets_floor"] is True, "incorrect general release receipt")
        else:
            check(claim["reason"] == "premise_unfooted" and claim["premise_id"] == pid
                  and receipt["why"] == "genesis-refused" and receipt["meets_floor"] is False,
                  "incorrect strict refusal receipt")
    else:
        check(value["path"] is None and value["line"] is None, "unread case carried a positive locator")
    return {"word": claim["word"], "reason": claim.get("reason"), "premise_ids": claim["premise_ids"],
            "claim_sha256": sha(folder / "claims.json"), "fact_sha256": sha(folder / "facts.json"),
            "source_locator": {"path": value["path"], "line": value["line"]},
            "names_sha256": sha(folder / "names.json")}


def check_assessor(out, pinned):
    """Check the verifier on planted receipts; this does not execute the native reader."""
    premises = premise_map(pinned)
    for case, _, source, _, _ in cases():
        ast.parse(source, filename=case + "/server.py")
    release = BASE
    premise = premises[release]
    pid = premise["id"]
    for floor in ("general", "strict"):
        folder = out / floor
        folder.mkdir()
        raw = {"kind": "stdhttp.selected_entry", "status": "known",
               "values": {"obligation": "IDENT-1", "status_at_entry": "denied", "guard_receipt": GUARD_RECEIPT, "path": "server.py", "line": 4}}
        write(folder / "facts.json", [raw])
        write(folder / "names.json", [])
        receipt = deepcopy(premise)
        strict = floor == "strict"
        if strict:
            receipt.update(why="genesis-refused", meets_floor=False)
        claim = {"obligation_id": "IDENT-1", "word": "not_established" if strict else "holds",
                 "reason": "premise_unfooted" if strict else None, "premise_id": pid if strict else None,
                 "premise_ids": [pid], "held_at": [] if strict else [
                     {"release": release, "grade": "genesis", "premise_id": pid,
                      "subjects": [{"subject": "selected.guard", "text": GUARD_RECEIPT}]}]}
        doc = {"schema": "assure-core.claims/v3", "premise_floor": floor, "profile_id": PROFILE,
               "closed_list_sha256": sha(pinned / "CLAIMS-TABLE.json"), "claims": [claim], "premises": [receipt]}
        write(folder / "claims.json", doc)
        assess(pinned, folder, True, release, floor, premise)
        for mutation in ("swapped-premise", "stripped-receipt", "wrong-floor", "unread-source", "wrong-guard-receipt"):
            broken = deepcopy(doc)
            facts = deepcopy(raw)
            if mutation == "swapped-premise":
                broken["claims"][0]["premise_ids"] = [premises["3.12.3"]["id"]]
            elif mutation == "stripped-receipt":
                broken["premises"] = []
            elif mutation == "wrong-floor":
                broken["premise_floor"] = "general" if strict else "strict"
            elif mutation == "unread-source":
                facts["values"]["status_at_entry"] = "unread"
            else:
                facts["values"]["guard_receipt"] = "0" * 64
            write(folder / "claims.json", broken)
            write(folder / "facts.json", [facts])
            try:
                assess(pinned, folder, True, release, floor, premise)
            except (KeyError, ValueError):
                continue
            raise ValueError("verifier accepted mutation " + mutation)
    write(out / "self-check.json", {"mode": "planted-receipt-controls", "cases_parsed": len(list(cases())),
                                    "valid_receipts": 2, "invalid_receipts_rejected": 10})
    print("18 sources parsed; 2 valid and 10 invalid planted receipt controls matched")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", required=True, type=Path, help="new directory for all replay evidence")
    ap.add_argument("--kernel", type=Path)
    ap.add_argument("--pinned", type=Path)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--prepare-only", action="store_true")
    mode.add_argument("--self-check", action="store_true", help="verify planted receipt controls against the supplied pinned profile")
    args = ap.parse_args()
    if args.self_check:
        if not args.pinned or args.kernel:
            ap.error("--self-check takes --pinned and --out")
        out = args.out.resolve()
        out.mkdir(parents=True, exist_ok=False)
        check_assessor(out, args.pinned.resolve())
        return
    if not args.prepare_only and not (args.kernel and args.pinned):
        ap.error("native replay requires --kernel and --pinned")
    if args.prepare_only and (args.kernel or args.pinned):
        ap.error("--prepare-only takes neither native option")
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    native = not args.prepare_only
    report = {"profile": PROFILE, "mode": "native" if native else "prepare", "cases": []}
    if native:
        kernel, pinned = args.kernel.resolve(), args.pinned.resolve()
        release_premises = premise_map(pinned)
        report.update(kernel_sha256=sha(kernel), pin_sha256=sha(pinned / "MANIFEST.json"))
    for case, family, source, release, expected in cases():
        folder = out / case
        decl, snapshot, looked = prepare(folder, case, family, source, release)
        item = {"case": case, "release": release, "family": family, "source_sha256": sha(decl.parent / "server.py"),
                "declaration_sha256": sha(decl), "snapshot_sha256": sha(snapshot), "looked_sha256": sha(looked)}
        if native:
            for floor in ("general", "strict", "default"):
                result = folder / floor
                result.mkdir()
                floor_args = [] if floor == "default" else ["--premise-floor", floor]
                cmd = [kernel, "check", "--profile", PROFILE, "--pinned", pinned, "--snapshot", snapshot,
                       "--declaration", decl, "--looked", looked, *floor_args, "--out", result / "claims.json"]
                with (result / "stdout").open("wb") as stdout, (result / "stderr").open("wb") as stderr:
                    subprocess.run(cmd, check=True, timeout=180, stdout=stdout, stderr=stderr)
                if floor == "default":
                    check((result / "claims.json").read_bytes() == (folder / "general" / "claims.json").read_bytes(),
                          f"{case}: omitted floor differs from general")
                    continue
                try:
                    item[floor] = assess(pinned, result, expected, release, floor, release_premises.get(release))
                    if expected:
                        guard_line, = (i for i, line in enumerate(source.splitlines(), 1)
                                       if line.lstrip().startswith("if not "))
                        check(item[floor]["source_locator"] == {"path": "server.py", "line": guard_line},
                              "guard did not resolve to its source line")
                except (ValueError, KeyError) as exc:
                    raise ValueError(f"{case} on {floor}: {exc}") from exc
        report["cases"].append(item)
        write(out / "replay.json", report)
    print(f"{len(report['cases'])} cases {report['mode']}; evidence in {out}")


if __name__ == "__main__":
    main()
