#!/usr/bin/env python3
"""The session cookie has Secure and HttpOnly flags and exactly one SameSite value of Lax or Strict.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The result describes these header bytes. It cannot establish transport security, browser behavior, host scope, cache policy or which headers a proxy emits. Use synthetic or redacted cookie values.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "http-cookie-flags"
FACT = "lf115f.site"
PRODUCER = "http_cookie_flags_sites"


def decide(text):
    line = text.removesuffix("\n")
    found = re.fullmatch(r"(?i:Set-Cookie):[ \t]*(session=[A-Za-z0-9._~-]{1,160}(?:;[^\n]*)?)", line)
    if not found:
        return None
    attrs = {}
    for piece in found[1].split(";")[1:]:
        item = piece.strip(" \t").lower()
        name, sep, value = item.partition("=")
        if name in attrs:
            return None
        if name in ("secure", "httponly"):
            if sep:
                return None
        elif name == "samesite":
            if value not in ("strict", "lax", "none"):
                return None
        elif name == "path":
            if not re.fullmatch(r"/[a-z0-9_/-]{0,80}", value):
                return None
        elif name == "max-age":
            if not re.fullmatch(r"0|[1-9][0-9]{0,7}", value):
                return None
        else:
            return None
        attrs[name] = value
    return "secure" in attrs and "httponly" in attrs and attrs.get("samesite") in ("lax", "strict")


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
