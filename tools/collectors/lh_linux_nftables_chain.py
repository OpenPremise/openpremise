#!/usr/bin/env python3
"""The inet input chain has a drop policy and its first matching verdict drops both new and invalid traffic.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The result covers this chain for the two connection states. It cannot establish how packets are classified, who loaded the rules or what happens at other hooks, tables or namespaces.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "linux-nftables-chain"
FACT = "lb6554.site"
PRODUCER = "linux_nftables_chain_sites"


def lines(text):
    rows = [line.strip(" \t") for line in text.split("\n") if line.strip(" \t")]
    if not 1 <= len(rows) <= 64 or any(len(x) > 512 for x in rows):
        raise ValueError
    return rows


def decide(text):
    block = lines(text)
    if (not 5 <= len(block) <= 37 or block[:2] != ["table inet filter {", "chain input {"]
            or block[-2:] != ["}", "}"]):
        return None
    policy = re.fullmatch(r"type filter hook input priority 0; policy (accept|drop);", block[2])
    if not policy:
        return None
    decisions = {}
    for line in block[3:-2]:
        m = re.fullmatch(r"(?:ct state (new|established|invalid) )?(accept|drop)", line)
        if not m:
            return None
        for state in ("new", "invalid"):
            if m[1] is None or m[1] == state:
                decisions.setdefault(state, m[2])
    return policy[1] == "drop" and "accept" not in decisions.values()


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
