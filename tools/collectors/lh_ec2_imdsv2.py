#!/usr/bin/env python3
"""The EC2 metadata options require tokens, limit PUT responses to one hop, disable IPv6 metadata and select a listed instance.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The request does not establish actual instance settings, token confinement, credential scope or resistance to arbitrary relays.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "ec2-imdsv2"
FACT = "ld6a2b.site"
PRODUCER = "ec2_imdsv2_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"InstanceId":"', "instanceId", ('i-0123456789abcdef0', 'i-0123456789abcdef1', 'i-0123456789abcdef2')),
    ('","HttpEndpoint":"enabled","HttpTokens":"', "tokens", ('required', 'optional')),
    ('","HttpPutResponseHopLimit":', "hops", ('1', '2', '3', '16', '32', '64')),
    (',"HttpProtocolIpv6":"', "ipv6", ('disabled', 'enabled')),
)
END = '"}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["instanceId"] in ('i-0123456789abcdef0', 'i-0123456789abcdef2')
            and m["tokens"] in ('required',)
            and int(m["hops"]) >= 1
            and int(m["hops"]) <= 1
            and m["ipv6"] in ('disabled',))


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
