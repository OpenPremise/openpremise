#!/usr/bin/env python3
"""The fetch record selects a listed documentation address, HTTPS on port 443 and zero redirects.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The supplied classification is assumed. This example does not derive CIDR membership or verify DNS responses, IPv6, proxies or network reachability.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "egress-ipv4"
FACT = "l2a6e7.site"
PRODUCER = "egress_ipv4_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"destination":"', "destination", ('192.0.2.34', 'private-8', 'private-12', 'private-16', 'link-local', 'metadata', 'loopback', 'unspecified', '192.0.2.35', '198.51.100.34')),
    ('","scheme":"', "scheme", ('https', 'http', 'ftp')),
    ('","port":', "port", ('443', '80', '8080', '8443')),
    (',"max_redirects":', "redirects", ('0', '1', '2', '10')),
)
END = '}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["destination"] in ('192.0.2.34', '192.0.2.35')
            and m["scheme"] in ('https',)
            and m["port"] in ('443',)
            and int(m["redirects"]) <= 0)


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
