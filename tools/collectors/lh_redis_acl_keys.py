#!/usr/bin/env python3
"""After the last resetkeys, the Redis ACL selector retains at least one scoped read grant and no write or allkeys grant.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The reader covers one selector and the model treats key patterns symbolically. This does not check command permissions, other selectors, the full ACL or which production keys match a namespace.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "redis-acl-keys"
FACT = "l31517.site"
PRODUCER = "redis_acl_keys_sites"


def lines(text):
    rows = [line.strip(" \t") for line in text.split("\n") if line.strip(" \t")]
    if not 1 <= len(rows) <= 64 or any(len(x) > 512 for x in rows):
        raise ValueError
    return rows


def decide(text):
    seq = lines(text)
    if len(seq) != 1:
        return None
    words = seq[0].split()
    if not words or words[0] != "resetkeys" or len(words) > 32:
        return None
    grants = {}
    wide = False
    for word in words:
        if word == "resetkeys":
            grants.clear()
            wide = False
        elif word in ("allkeys", "~*"):
            grants.clear()
            wide = True
        else:
            match = re.fullmatch(r"(%R|%W|%RW)?~([a-z][a-z0-9_-]{0,39}):\*", word)
            if not match or wide:
                return None
            bits = {"%R": 1, "%W": 2, "%RW": 3, None: 3}[match[1]]
            grants[match[2]] = grants.get(match[2], 0) | bits
    return bool(grants) and not wide and all(bits == 1 for bits in grants.values())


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
