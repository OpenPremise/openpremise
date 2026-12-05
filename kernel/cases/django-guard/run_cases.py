"""Replay the composite Django guard manifest from source against a supplied served profile."""

import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
TREE = HERE.parents[2]


def read(path):
    return json.loads(path.read_bytes())


def relative(path):
    value = Path(path)
    if value.is_absolute() or ".." in value.parts:
        raise ValueError(f"fixture path outside case: {path}")
    return value


def from_case(row):
    sources = read(HERE / relative(row["sources"]))
    declaration = HERE / relative(row["declaration"])
    expected = read(HERE / relative(row["document"]))
    if expected["case"] != row["case"] or not isinstance(read(declaration), dict):
        raise ValueError("inconsistent manifest")
    for name, lines in sources.items():
        relative(name)
        if not isinstance(lines, list) or not all(isinstance(line, str) for line in lines):
            raise ValueError(f"bad source lines for {name}")
    return sources, declaration, expected


def compare(folder, expected, floor):
    facts_doc = read(folder / "facts.json")
    facts = {f["id"]: f for f in (facts_doc if isinstance(facts_doc, list) else facts_doc["facts"])}
    answers = read(folder / "answer.json")["facts"]
    claims = {c["obligation_id"]: c for c in read(folder / "claims.json")["claims"]}
    diffs = []

    def equal(label, got, want):
        if got != want:
            diffs.append(f"{label} got {got!r}, expected {want!r}")

    entries = {}
    parts = {"entries": None, "listing": None}
    obligations = {}
    listing_word = "walk_not_read"
    for f in answers:
        values = f.get("values") or {}
        word = values.get("word") if f["status"] == "known" else None
        if f["kind"] == "djangoa.entry1" and word is not None:
            at = facts[values["entry"]]
            while at["kind"] in ("django.entry_guard", "django.view_ref"):
                at = facts[at["values"]["entry"]]
            entries[at["values"]["route_value"]] = word
        elif f["kind"] == "djangoa.listing1":
            listing_word = word
        elif f["kind"] == "djangoa.fold_part" and values.get("for") == "IDENT-1":
            parts[values["part"]] = word
        elif f["kind"] == "djangoa.obligation":
            obligations[values["obligation"]] = word
    equal("entry words", entries, expected["entries"])
    equal("listing word", listing_word, expected["listing"])
    for group in ("entries", "listing"):
        equal(f"{group} part", parts[group], expected["parts"][group])
    listing = next(f["values"] for f in facts.values() if f["kind"] == "django.listing_state")
    if listing.get("routes_read") == "complete":
        rejected = any(f["kind"] == "syn.file_outcome" and f["values"].get("outcome") != "accepted"
                       for f in facts.values())
        files = ("file_not_read" if rejected or listing.get("files_not_read") else
                 "import_not_modelled" if listing.get("imports_not_modelled") else "no_case")
        equal("files part", files, expected["parts"]["files"])
    for number, suffix in ((1, ""), (8, "_ident8")):
        if "requirement" + suffix not in expected:
            continue
        obligation = f"IDENT-{number}"
        equal(f"{obligation} answer", obligations.get(obligation), expected["requirement" + suffix])
        claim = claims[obligation]
        premise = expected.get(f"ident{number}_assumed_code")
        # The stored reading is the requirement word's interpretation. The claims engine may
        # separately withhold it for an actual named footing or interpreter requirement.
        reading = expected["reading" + suffix].split(" ")[0]
        reading = "not_established" if reading == "none" else reading
        if premise:
            reading = premise["general_if_other_premises_hold"] if floor == "general" else "not_established"
        footing_gap = (reading in ("holds", "disproven", "holds_on_assumed_code")
                       and claim["word"] == "not_established"
                       and claim.get("reason") in ("premise_unfooted", "interpreter_not_stated")
                       and (claim.get("premise_id") or claim.get("turned_by") or claim.get("assumed")))
        if not footing_gap:
            equal(f"{obligation} claim", claim["word"], reading)
            if premise:
                place = {key: premise[key] for key in ("path", "line")}
                items = [i for i in claim.get("assumed_code") or [] if i["class"] == premise["shape"]]
                equal(f"{obligation} source premise", any(place in i["places"] and
                      i["closer"].startswith("On Enterprise: ") for i in items), True)
    if "key_place" in expected:
        summary, = (f["values"] for f in facts.values() if f["kind"] == "django.key_form")
        equal("key source", {k: summary[k] for k in ("path", "line")}, expected["key_place"])
    return diffs


def replay(args, row, cases):
    sources, declaration, expected = cases
    with TemporaryDirectory(prefix=row["case"] + "-", dir=args.work) as directory:
        base = Path(directory)
        source = base / "source"
        for name, lines in sources.items():
            path = source / relative(name)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("\n".join(lines), encoding="utf-8")
        snapshot = base / "snapshot.json"
        subprocess.run([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
                        "--input", source, "--out", snapshot], capture_output=True, check=True)
        out = base / "out"
        out.mkdir()
        command = [args.kernel.resolve(), "check", "--profile", "python/django", "--pinned", args.pinned.resolve(),
                   "--snapshot", snapshot, "--declaration", declaration, "--out", out / "claims.json"]
        if args.premise_floor:
            command.extend(("--premise-floor", args.premise_floor))
        subprocess.run(command, env={}, capture_output=True, check=True)
        return compare(out, expected, args.premise_floor or "general")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path)
    parser.add_argument("--pinned", type=Path)
    parser.add_argument("--work", type=Path)
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    parser.add_argument("--case", action="append")
    parser.add_argument("--self-check", action="store_true")
    args = parser.parse_args()
    rows = read(HERE / "INPUTS.json")["cases"]
    names = {r["case"] for r in rows}
    if len(names) != len(rows) or set(args.case or []) - names:
        parser.error("duplicate manifest entry or unknown case")
    if not args.self_check:
        if not (args.kernel and args.pinned and args.work):
            parser.error("replay requires --kernel, --pinned and --work")
        args.work.mkdir(parents=True, exist_ok=True)
    checked = failed = 0
    for row in rows:
        if args.case and row["case"] not in args.case:
            continue
        checked += 1
        try:
            cases = from_case(row)
            differences = [] if args.self_check else replay(args, row, cases)
        except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
            differences = [str(error)]
            if isinstance(error, subprocess.CalledProcessError) and error.stderr:
                differences.append(error.stderr.decode(errors="replace")[:1000])
        if differences:
            failed += 1
            print(row["case"], *differences, sep="\n  ")
    print(f"checked {checked} cases, {failed} differing")
    return int(bool(failed))


if __name__ == "__main__":
    raise SystemExit(main())
