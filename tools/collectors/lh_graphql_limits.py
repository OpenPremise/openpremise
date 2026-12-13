#!/usr/bin/env python3
"""The GraphQL policy requires authorization on each field, disables introspection and sets finite depth and complexity budgets.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This policy record does not establish resolver coverage, fragment expansion costs or behavior of a GraphQL implementation.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "graphql-limits"
FACT = "la34fa.site"
PRODUCER = "graphql_limits_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"authorization":"', "authorization", ('per-field', 'none', 'root-only')),
    ('","introspection":', "introspection", ('false', 'true')),
    (',"max_depth":', "depth", ('8', '0', '1', '2', '7', '9', '10', '100')),
    (',"max_complexity":', "complexity", ('500', '0', '1', '20', '499', '501', '1000', '10000')),
)
END = '}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["authorization"] in ('per-field',)
            and m["introspection"] in ('false',)
            and int(m["depth"]) >= 1
            and int(m["depth"]) <= 8
            and int(m["complexity"]) >= 1
            and int(m["complexity"]) <= 500)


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
