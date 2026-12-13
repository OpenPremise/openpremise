#!/usr/bin/env python3
"""The Python verifier uses hmac.compare_digest on both full 64-character tags and a nonempty validity window of at most five minutes.

One bounded unit in, one digest-bound fact out. No submitted code is run.
Assumes trusted hmac, immutable ASCII hexadecimal SHA-256 tags, a genuine expected tag and integer seconds. The model covers aggregate tag equality and validity bounds. It cannot prove machine timing, key management, scope or revocation at a deployment.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import ast
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "hmac-timing-safe"
FACT = "l4a1a7.site"
PRODUCER = "hmac_timing_safe_sites"


def module(text: str) -> ast.Module:
    # No source codec switch, comment directive, continuation or parser recovery.
    if "#" in text or "\\" in text or text.count("(") > 128 or text.count("[") > 128:
        raise ValueError
    tree = ast.parse(text)
    if sum(1 for _ in ast.walk(tree)) > 512:
        raise ValueError
    return tree


def same(tree: ast.AST, pattern: str) -> bool:
    return ast.dump(tree) == ast.dump(ast.parse(pattern))


def literal(node: ast.AST, kind: type = str):
    if type(node) is ast.Constant and type(node.value) is kind:
        return node.value
    raise ValueError


COMPARISONS = (
    "hmac.compare_digest(provided, expected)",
    "provided == expected",
    "hmac.compare_digest(provided, provided)",
    "hmac.compare_digest(provided[:32], expected[:32])",
    "hmac.compare_digest(expected, provided)",
)
SHAPE = """import hmac
def verify(provided, expected, issued, now):
    return (len(provided) == 64 and len(expected) == 64 and %s
            and issued <= now < issued + %d)
"""


def decide(text):
    tree = module(text)
    if len(tree.body) != 2:
        return None
    test = tree.body[1].body[0].value
    period = literal(test.values[-1].comparators[-1].right, int)
    if not 0 <= period <= 86400:
        return None
    for i, expr in enumerate(COMPARISONS):
        if same(tree, SHAPE % (expr, period)):
            return i in (0, 4) and 0 < period <= 300
    return None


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
