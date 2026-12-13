#!/usr/bin/env python3
"""Every route on the mounted Express router has an earlier required express-jwt guard with one pinned algorithm.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The result assumes the named Express packages, uncompromised key and normal error propagation. It does not cover other mounts, request rewriting, key suitability or issuer policy.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "express-jwt-router"
FACT = "lbab41.site"
PRODUCER = "express_jwt_router_sites"


def tokens(text):
    """Tokenize only a small ASCII sublanguage. Never discard an unmatched character."""
    if "\\" in text or "\x60" in text or "//" in text or "/*" in text or "#" in text:
        raise ValueError
    pattern = re.compile(r"""[A-Za-z_][A-Za-z0-9_]*|[0-9]+|'[A-Za-z0-9_./ @:-]*'|"[A-Za-z0-9_./ @:-]*"|=>|[=!?(){}\[\],;:.]""")
    out = []
    i = 0
    while i < len(text):
        if text[i] in " \t\n":
            i += 1
            continue
        m = pattern.match(text, i)
        if not m or len(out) >= 512:
            raise ValueError
        word = m[0]
        out.append('"' + word[1:-1] + '"' if word.startswith("'") else word)
        i = m.end()
    return out


HEADER = """import express from "express";
import { expressjwt } from "express-jwt";
export function create(key, handler) {
  const app = express();
  const router = express.Router();
  const guard = expressjwt({ secret: key, algorithms: ["""
TAIL = tokens("app.use(\"/api\", router); return app; }")
MOUNT = tokens("app.use(\"/api\", guard, router); return app; }")
GLOBAL = tokens("router.use(guard);")


def decide(text):
    if re.search(r"\b(?:return|export)[ \t]*\n", text):
        return None
    parts = tokens(text)
    head = tokens(HEADER)
    if parts[:len(head)] != head:
        return None
    rest = parts[len(head):]
    if rest[0] not in ('"RS256"', '"HS256"', '"ES256"'):
        return None
    rest = rest[1:]
    if rest[:4] != ["]", "}", ")", ";"]:
        return None
    rest = rest[4:]
    mounted = rest[-len(MOUNT):] == MOUNT
    tail = MOUNT if mounted else TAIL
    if rest[-len(tail):] != tail:
        return None
    rest = rest[:-len(tail)]
    seen = set()
    guarded = mounted
    protected = []
    while rest:
        if rest[:len(GLOBAL)] == GLOBAL:
            guarded = True
            rest = rest[len(GLOBAL):]
            continue
        if (rest[:2] != ["router", "."] or rest[2] not in ("get", "post", "put", "patch", "delete")
                or rest[3] != "(" or not re.fullmatch(r'"/[a-z][a-z0-9_-]{0,47}"', rest[4])
                or rest[5] != "," or rest[4] in seen or len(seen) >= 12):
            return None
        seen.add(rest[4])
        rest = rest[6:]
        own = rest[:2] == ["guard", ","]
        if own:
            rest = rest[2:]
        if rest[:3] != ["handler", ")", ";"]:
            return None
        protected.append(guarded or own)
        rest = rest[3:]
    return all(protected) if protected else None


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
