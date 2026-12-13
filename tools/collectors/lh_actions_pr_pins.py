#!/usr/bin/env python3
"""The workflow uses pull_request, grants contents read, pins checkout to a listed 40-digit hex revision and disables persisted credentials.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The revision is a literal pin. Commit provenance, runner integrity, repository settings and other workflows are unverified.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "actions-pr-pins"
FACT = "l42618.site"
PRODUCER = "actions_pr_pins_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('name: Validate\non: ', "trigger", ('pull_request', 'pull_request_target', 'push', 'workflow_dispatch')),
    ('\npermissions:\n  contents: ', "permission", ('read', 'write', 'none')),
    ('\njobs:\n  check:\n    runs-on: ubuntu-24.04\n    steps:\n      - uses: actions/checkout', "revision", ('@11bd71901bbe5b1630ceea73d27597364c9af683', '@v4', '@main', '@11bd719', '@3df4ab11eba7bda6032a0b82a6bb43b11571feac')),
    ('\n        with:\n          persist-credentials: ', "persist", ('false', 'true')),
)
END = '\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["trigger"] in ('pull_request',)
            and m["permission"] in ('read',)
            and m["revision"] in ('@11bd71901bbe5b1630ceea73d27597364c9af683', '@3df4ab11eba7bda6032a0b82a6bb43b11571feac')
            and m["persist"] in ('false',))


def facts(source: bytes) -> list[dict[str, object]]:
    """A single closed unit. Reject malformed encodings and ambiguous source shapes."""
    bounded = source[:MAX_BYTES + 1]
    value = "unknown"
    if 0 < len(source) <= MAX_BYTES and source.isascii():
        try:
            text = source.decode("ascii").replace("\r\n", "\n")
            if re.fullmatch(r"[\t\n -~]+", text) and len(text.splitlines()) <= 512:
                verdict = decide(text)
                if verdict is True:
                    value = "satisfies"
                elif verdict is False:
                    value = "violates"
        except (ValueError, TypeError, KeyError, IndexError, AttributeError,
                SyntaxError, RecursionError, OverflowError, MemoryError):
            pass
    site = ("source:" if len(source) <= MAX_BYTES else "over-limit:") + hashlib.sha256(bounded).hexdigest()
    identity = json.dumps([site], separators=(",", ":")).encode("ascii")
    witness = hashlib.sha256(identity).hexdigest()
    return [{
        "certificate": None, "evidence": [], "id": FACT + ":" + witness,
        "kind": FACT, "producer": PRODUCER, "reason": None, "status": "known",
        "values": {"site": site, "decision": value},
    }]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kind", choices=[KIND], required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    data = sys.stdin.buffer.read(MAX_BYTES + 1)
    with args.out.open("x", encoding="ascii") as output:
        json.dump(facts(data), output)
        output.write("\n")


if __name__ == "__main__":
    main()
