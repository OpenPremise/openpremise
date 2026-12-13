#!/usr/bin/env python3
"""The SQLAlchemy text call uses a fixed query and passes the lookup value separately in the parameter mapping.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The connection, imported module, backend, transaction context and data access policy are assumed.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "sqlalchemy-binds"
FACT = "l0c77a.site"
PRODUCER = "sqlalchemy_binds_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('from sqlalchemy import text\n\n\ndef lookup(conn, value):\n    return conn.execute(text(', "stringKind", ('"', 'f"', 'r"')),
    ('SELECT ', "column", ('id', '*', 'label')),
    (' FROM ', "table", ('reports', 'credentials', 'archives')),
    (' WHERE ', "whereKey", ('id', 'owner', 'label')),
    (' = ', "binding", (':value"), {"value": value}', '" + value)', '{value}")', '%s" % value)', '{}" .format(value))')),
)
END = ')\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["stringKind"] in ('"', 'r"')
            and m["column"] in ('id', 'label')
            and m["table"] in ('reports', 'archives')
            and m["whereKey"] in ('id', 'label')
            and m["binding"] in (':value"), {"value": value}',))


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
