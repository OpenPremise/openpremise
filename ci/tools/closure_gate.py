#!/usr/bin/env python3
"""The comparator's closure gate as a command: per profile, the observed reach must equal the declared
closure. It runs oracle/compare.py's own closure_gate() from the same gate copy: it runs as a module from the gate
root, as public_compare does, so `oracle` is that copy and no other can stand in.

    cd GATE && python3 -E -s -B -m ci.tools.closure_gate --declared DECLARED.json --observed OBSERVED.json --out REPORT.json

DECLARED and OBSERVED are {profile: [path, ...]}. REPORT is {"problems": [line, ...]}, each line as closure_gate()
gives it (CLOSURE <profile> unreached -<path> / undeclared +<path>).
Exit 0: no problem. Exit 1: a profile's reach is not its closure. Exit 2: setup (an unreadable or malformed input).
Stdlib only."""
import argparse
import json
import sys
from pathlib import Path

from oracle import compare   # the gate copy's comparator: run with -m from the gate root


def read(p: str, what: str) -> dict:
    doc = json.loads(Path(p).read_text(encoding="utf-8"))
    if not isinstance(doc, dict) or not all(isinstance(k, str) and isinstance(v, list) and all(isinstance(x, str) for x in v)
                                            for k, v in doc.items()):
        raise ValueError(f"{what} is not {{profile: [path, ...]}}")
    return doc


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="the comparator's closure gate over a declared and an observed reach")
    ap.add_argument("--declared", required=True)
    ap.add_argument("--observed", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    try:
        declared, observed = read(a.declared, "the declared closure"), read(a.observed, "the observed reach")
        problems = compare.closure_gate(declared, observed)
    except (OSError, ValueError) as e:
        print(f"closure_gate: setup error: {e}", file=sys.stderr)
        return 2
    Path(a.out).write_text(json.dumps({"problems": problems}, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    for line in problems:
        print(line)
    print(f"closure_gate: {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
