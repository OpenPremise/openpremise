#!/usr/bin/env python3
"""An explicit AllowUsers list admits at least one literal non-root account while the combined user filters exclude the name root.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The result concerns the name root. It cannot rule out other UID-zero identities or establish group rules, account validity, authentication methods, includes or the effective configuration on a host.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "openssh-allow-users"
FACT = "lc84d6.site"
PRODUCER = "openssh_allow_users_sites"


def lines(text):
    rows = [line.strip(" \t") for line in text.split("\n") if line.strip(" \t")]
    if not 1 <= len(rows) <= 64 or any(len(x) > 512 for x in rows):
        raise ValueError
    return rows


def decide(text):
    filters = {}
    for line in lines(text):
        kind, *users = line.split()
        name = kind.lower()
        if (name not in ("allowusers", "denyusers") or name in filters
                or not 1 <= len(users) <= 32 or len(set(users)) != len(users)):
            return None
        if any(not re.fullmatch(r"[a-z_][a-z0-9_-]{0,30}", user) for user in users):
            return None
        filters[name] = set(users)
    effective = filters.get("allowusers", set()) - filters.get("denyusers", set())
    return bool(effective) and "root" not in effective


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
