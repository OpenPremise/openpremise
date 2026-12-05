#!/usr/bin/env python3
"""Replay the archived 19 Flask/Django apps at general and strict on one built kernel.

    python3 tools/flask_integrated_replay.py --kernel BIN --flask-pin DIR --django-pin DIR \
        --inputs STAGED --out NEW_DIR

STAGED/<A-label>/ must contain snapshot.json, declaration.json and LOOKED.json.
Use LOOKED.json generated against the original complete checkout with the staged
snapshot/declaration. A sent-only directory cannot establish absence. This
driver only consumes the supplied record. The caller establishes its origin.
The two --*-pin folders are the ordinarily laid production folders for this
binary. Compare baseline and candidate with separate new output directories.
Use --all-flask-obligations to require and score all eight obligations in each
Flask document. Each app and floor still uses a single kernel invocation.
Exit 0 means all slots yielded the requested claims or a checker declaration refusal.
"""
import argparse
import concurrent.futures
import hashlib
import json
import os
import subprocess
from collections import Counter
from pathlib import Path


ROSTER = {
    "flask": ("A-a", "A-b", "A-c", "A-d", "A-e", "A-f", "A-g", "A-h", "A-i", "A-k", "A-l", "A-m", "A-s"),
    "django": ("A-ai", "A-aj", "A-ak", "A-al", "A-u", "A-x"),
}
FLASK_OBLIGATIONS = ("AUTH-1", "AUTH-2", "AUTH-3", "AUTH-4", "AUTH-5", "AUTH-6", "IDENT-6", "IDENT-8")
FLOORS = ("general", "strict")
FILES = ("snapshot.json", "declaration.json", "LOOKED.json")
REFUSAL = "assure-core.check.declaration-refusal/v1"
ERRORS = (ValueError, OSError, TypeError, KeyError, AttributeError)


def checked_path(path):
    if ".." in path.parts or ".git" in path.parts:
        raise ValueError("ambiguous input or output path")
    if any(part.is_symlink() for part in (path, *path.parents)):
        raise ValueError("linked input or output path")
    return path.absolute()


def digest(path):
    h = hashlib.sha256()
    with checked_path(path).open("rb") as data:
        for chunk in iter(lambda: data.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def pin_identity(folder, profile):
    folder = checked_path(folder)
    manifest = json.loads(checked_path(folder / "MANIFEST.json").read_bytes())
    if manifest.get("profile") != f"python/{profile}":
        raise ValueError(f"expected production pin for python/{profile}")
    members = {}
    for entry in sorted(folder.iterdir()):
        if entry.is_symlink() or not checked_path(entry).is_file():
            raise ValueError("production pin requires regular files")
        members[entry.name] = digest(entry)
    record = json.dumps(members, sort_keys=True, separators=(",", ":")).encode()
    return {"directory": str(folder), "sha256": hashlib.sha256(record).hexdigest(), "files": members}


def input_identity(directory):
    return {name: digest(directory / name) for name in FILES}


def inspect_slot(row, out, all_flask=False):
    claims_file = out / "claims.json"
    doc = json.loads(claims_file.read_bytes()) if claims_file.is_file() else {}
    if not isinstance(doc, dict):
        raise ValueError("claims file must be an object")
    if row["rc"] == 3 and doc.get("schema") == REFUSAL and isinstance(doc.get("refusals"), list):
        row.update(status="declaration_refused", refusal_count=doc.get("count"))
        return
    if row["rc"] != 0:
        row["status"] = "checker_error"
        return
    if (doc.get("schema") != "assure-core.claims/v3" or doc.get("premise_floor") != row["floor"]
            or doc.get("profile_id") != f"python/{row['stack']}"):
        raise ValueError("claim document schema, floor or profile does not match invocation")
    expected = FLASK_OBLIGATIONS if all_flask and row["stack"] == "flask" else (row["obligation"],)
    readings = {}
    for oid in expected:
        matches = [c for c in doc.get("claims", []) if c.get("obligation_id") == oid]
        if len(matches) != 1 or not isinstance(matches[0].get("word"), str):
            raise ValueError(f"expected one {oid} claim with a word")
        readings[oid] = {k: matches[0].get(k) for k in
                         ("word", "answer_word", "reason", "assumed_code", "turned_by")}
    facts = json.loads((out / "facts.json").read_bytes())
    if not isinstance(facts, list):
        raise ValueError("expected a list of raw facts")
    gaps = Counter()
    route_kind = "flask.route" if row["stack"] == "flask" else "django.url_entry"
    routes = 0
    for fact in facts:
        if fact["kind"] == "syn.gap":
            construct = fact["values"].get("construct")
            if isinstance(construct, str):
                gaps[construct] += 1
        if fact["kind"] == route_kind:
            routes += 1
    row.update(status="claim", routes=routes, gaps=dict(gaps), **readings[row["obligation"]])
    if all_flask:
        row["readings"] = readings
    with (out / "stderr").open("rb") as stream:
        if any(b"stopped on a fault of ours" in line for line in stream):
            row["status"] = "checker_error"


def run_slot(args, stack, label, floor, pins, preflight):
    row = {"app": label, "stack": stack, "floor": floor, "obligation": "AUTH-1" if stack == "flask" else "IDENT-1",
           "artifacts": f"{label}/{floor}", "status": "input_error", "rc": None}
    out = args.out / row["artifacts"]
    out.mkdir(parents=True)
    try:
        if "kernel" in preflight or stack in preflight:
            raise ValueError(preflight.get("kernel") or preflight[stack])
        directory = checked_path(args.inputs / label)
        before = input_identity(directory)
        row["input_sha256"] = before
        looked = json.loads(checked_path(directory / "LOOKED.json").read_bytes())
        if not isinstance(looked, dict) or looked.get("schema") != "assure-core.looked/v1" or not isinstance(looked.get("places"), list):
            raise ValueError("bad LOOKED record")
        command = [str(args.kernel), "check", "--profile", f"python/{stack}", "--pinned", pins[stack]["directory"],
                   "--snapshot", str(directory / "snapshot.json"), "--declaration", str(directory / "declaration.json"),
                   "--looked", str(directory / "LOOKED.json"), "--premise-floor", floor, "--out", str(out / "claims.json")]
        row["command"] = command
        row["status"] = "checker_error"
        with (out / "stdout").open("wb") as stdout, (out / "stderr").open("wb") as stderr:
            p = subprocess.run(command, env={}, stdin=subprocess.DEVNULL, stdout=stdout, stderr=stderr, timeout=args.timeout)
        row["rc"] = p.returncode
        inspect_slot(row, out, args.all_flask_obligations)
        if before != input_identity(directory):
            row.update(status="input_changed", error="staged inputs changed during this check")
    except subprocess.TimeoutExpired:
        row.update(status="timeout", error=f"exceeded {args.timeout}s")
    except ERRORS as exc:
        row["error"] = str(exc)
    try:
        row["artifact_sha256"] = {p.name: digest(p) for p in sorted(out.iterdir()) if p.is_file()}
    except ERRORS as exc:
        row.update(status="artifact_error", error=str(exc))
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for flag in ("kernel", "flask-pin", "django-pin", "inputs", "out"):
        parser.add_argument("--" + flag, type=Path, required=True)
    parser.add_argument("--all-flask-obligations", action="store_true",
                        help="require all eight Flask claims and tally their words separately")
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--timeout", type=int, default=900, help="seconds per slot")
    args = parser.parse_args()
    if args.jobs < 1 or args.timeout < 1:
        parser.error("jobs and timeout must be positive")
    args.out = checked_path(args.out)
    args.out.mkdir(parents=True, exist_ok=False)
    pins, errors = {}, {}
    kernel_sha = None
    try:
        args.kernel = checked_path(args.kernel)
        kernel_sha = digest(args.kernel)
        if not os.access(args.kernel, os.X_OK):
            raise ValueError("kernel is not executable")
    except ERRORS as exc:
        errors["kernel"] = str(exc)
    for stack in ROSTER:
        try:
            pins[stack] = pin_identity(getattr(args, f"{stack}_pin"), stack)
        except ERRORS as exc:
            errors[stack] = str(exc)
    slots = [(stack, label, floor) for stack, labels in ROSTER.items() for label in labels for floor in FLOORS]
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        rows = list(pool.map(lambda s: run_slot(args, *s, pins, errors), slots))
    for stack, before in pins.items():
        try:
            if before != pin_identity(Path(before["directory"]), stack):
                raise ValueError("pin changed during replay")
        except ERRORS as exc:
            errors[stack] = str(exc)
    if kernel_sha is not None:
        try:
            if kernel_sha != digest(args.kernel):
                raise ValueError("kernel changed during replay")
        except ERRORS as exc:
            errors["kernel"] = str(exc)
    totals = {}
    obligation_totals = {}
    for row in rows:
        if row["status"] != "input_error" and ("kernel" in errors or row["stack"] in errors):
            row.update(status="input_changed", error=errors.get("kernel") or errors[row["stack"]])
        folder = args.out / row["artifacts"]
        write_json(folder / "result.json", row)
        key = f"{row['stack']}/{row['floor']}"
        count = totals.setdefault(key, {"status": Counter(), "words": Counter(), "unturned_words": Counter(), "turned_claims": 0})
        count["status"][row["status"]] += 1
        if row["status"] == "claim":
            for oid, reading in row.get("readings", {}).items():
                key_by_obligation = f"{key}/{oid}"
                tally = obligation_totals.setdefault(key_by_obligation, Counter())
                tally[reading["word"]] += 1
            count["words"][row["word"]] += 1
            if row["turned_by"] is None:
                count["unturned_words"][row["word"]] += 1
            else:
                count["turned_claims"] += 1
        print("APP19", row["floor"], row["stack"], row["app"], row["obligation"], row["status"],
              row.get("word", "-"), row.get("answer_word") or "-", flush=True)
    write_json(args.out / "replay.json", {"kernel": str(args.kernel), "kernel_sha256": kernel_sha, "pins": pins,
                                         "errors": errors, "summary": totals, "rows": rows,
                                         "words_by_obligation": obligation_totals})
    return int(any(r["status"] not in ("claim", "declaration_refused") for r in rows))


if __name__ == "__main__":
    raise SystemExit(main())
