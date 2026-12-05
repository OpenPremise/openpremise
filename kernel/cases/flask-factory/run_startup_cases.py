#!/usr/bin/env python3
"""Check the selected Flask startup and literal argument in the WF-54aa/b fixtures."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
CASES = ("WF-54aa-default-overridden-by-export", "WF-54ab-default-conflicts-with-export")


def load(path):
    return json.loads(path.read_bytes())


def require(value, message):
    if not value:
        raise ValueError(message)


def verify(facts, expected):
    known = {f["id"]: f for f in facts if f["status"] == "known"}
    require(len(known) == sum(f["status"] == "known" for f in facts), "duplicate known fact ID")
    routes = {f["values"]["at"]: f["values"] for f in known.values() if f["kind"] == "flask.route"}
    gaps = {f["values"]["construct"] for f in facts if f["kind"] == "syn.gap"}
    if expected["required_gaps"]:
        require(set(expected["required_gaps"]) <= gaps, "missing factory-argument contradiction")
        require(not routes, "a mismatched declared argument selected a route")
        return

    def fields(key, kind):
        require(key in known and known[key]["kind"] == kind, f"missing known {kind} witness")
        return known[key]["values"]

    for method in ("GET", "HEAD"):
        route = routes[f"{method} /items/list"]
        require(route["view_form"] == "repository", "witness belongs to a different view")
        proof = json.loads(route["factory_startup_binding"])
        invocation = proof["invocation"]
        require(fields(invocation["export"], "syn.binding")["name"] == "app", "wrong export")
        require(fields(invocation["definition"], "syn.definition")["name"] == "create_app", "wrong factory")
        fields(invocation["callee"], "syn.reference")
        fields(proof["constructor"], "syn.call")
        fields(proof["return_value"], "syn.reference")
        fields(proof["returned_binding"], "syn.binding")
        call = fields(invocation["call"], "syn.call")
        require(call["positional"] == 1 and call["keywords"] == 0, "wrong invocation arity")
        [(name, operand)] = invocation["arguments"]
        require(name == "mode", "wrong factory parameter")
        arg = fields(operand, "syn.call_argument")
        require(arg["call"] == invocation["call"] and arg["position"] == 0, "wrong call argument")
        literal = fields(arg["literal"], "syn.literal")
        require(literal["literal_type"] == "str" and literal["value_str"] == "prod", "default used in place of supplied value")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", required=True, type=Path)
    parser.add_argument("--pinned", required=True, type=Path)
    parser.add_argument("--work", required=True, type=Path)
    parser.add_argument("--premise-floor", required=True, choices=("general", "strict"))
    args = parser.parse_args()
    manifest = {row["case"]: row for row in load(HERE / "INPUTS.json")["cases"]}
    work = args.work.resolve()
    work.mkdir(parents=True, exist_ok=False)
    for case in CASES:
        row = manifest[case]
        out = work / case
        src = out / "src"
        src.mkdir(parents=True)
        for name, lines in load(HERE / row["sources"]).items():
            path = Path(name)
            require(not path.is_absolute() and ".." not in path.parts, "invalid fixture path")
            target = src / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text("\n".join(lines), encoding="utf-8")
        decl = HERE / row["declaration"]
        snap = out / "snapshot.json"
        looked = out / "LOOKED.json"
        py = [sys.executable, "-I", "-B"]
        commands = [
            [*py, ROOT / "tools/py_ast_snapshot.py", "--input", src, "--scope-declaration", decl, "--out", snap],
            [*py, ROOT / "tools/looked_record.py", "--repo", src, "--snapshot", snap, "--declaration", decl, "--out", looked],
            [args.kernel.resolve(), "check", "--profile", "python/flask", "--pinned", args.pinned.resolve(),
             "--snapshot", snap, "--declaration", decl, "--looked", looked, "--premise-floor", args.premise_floor,
             "--out", out / "claims.json"],
        ]
        for command in commands:
            subprocess.run(command, check=True, timeout=900, cwd=out, stdin=subprocess.DEVNULL)
        claims = load(out / "claims.json")
        require(claims["premise_floor"] == args.premise_floor, "wrong served floor")
        [claim] = [c for c in claims["claims"] if c["obligation_id"] == "AUTH-1"]
        expected = load(HERE / row["document"])
        verify(load(out / "facts.json"), expected)
        if expected["required_gaps"]:
            require(claim["word"] == "not_established", "mismatched export received claim credit")
        print(case, args.premise_floor, claim["word"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
