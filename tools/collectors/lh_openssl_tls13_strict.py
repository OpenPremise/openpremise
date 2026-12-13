#!/usr/bin/env python3
"""OpenSSL system_default explicitly pins the protocol floor and ceiling to TLS 1.3.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The check covers explicit version bounds in this file. It does not guarantee that a process loads the file, uses this library build, retains the defaults, negotiates a connection or validates certificates.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "openssl-tls13-strict"
FACT = "ld40cb.site"
PRODUCER = "openssl_tls13_strict_sites"


def lines(text):
    rows = [line.strip(" \t") for line in text.split("\n") if line.strip(" \t")]
    if not 1 <= len(rows) <= 64 or any(len(x) > 512 for x in rows):
        raise ValueError
    return rows


ID = r"([a-z][a-z0-9_]{0,39})"


def decide(text):
    seq = lines(text)
    if len(seq) != 8:
        return None
    names = set()
    for i, directive in enumerate(("openssl_conf", "ssl_conf", "system_default")):
        item = re.fullmatch(directive + r"[ \t]*=[ \t]*" + ID, seq[i * 2])
        if not item or item[1] in names or item[1] == "default":
            return None
        if seq[i * 2 + 1] != "[" + item[1] + "]":
            return None
        names.add(item[1])
    bounds = {}
    for line in seq[6:]:
        pair = re.fullmatch(r"(MinProtocol|MaxProtocol)[ \t]*=[ \t]*(TLSv1(?:\.[123])?)", line)
        if not pair or pair[1] in bounds:
            return None
        bounds[pair[1]] = pair[2]
    return bounds["MinProtocol"] == bounds["MaxProtocol"] == "TLSv1.3"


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
