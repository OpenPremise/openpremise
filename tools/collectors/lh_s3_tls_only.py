#!/usr/bin/env python3
"""The bucket policy denies all S3 actions to all principals on the reports bucket and its objects when SecureTransport is false.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This checks a written deny pattern. Policy installation and transport on any endpoint remain unverified.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "s3-tls-only"
FACT = "l7a9c1.site"
PRODUCER = "s3_tls_only_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"Version":"2012-10-17","Statement":[{"Effect":"', "effect", ('Deny', 'Allow')),
    ('","Principal":', "principal", ('"*"', '{"AWS":"arn:aws:iam::111122223333:root"}')),
    (',"Action":"', "action", ('s3:*', 's3:GetObject', '*')),
    ('","Resource":', "resources", ('["arn:aws:s3:::reports","arn:aws:s3:::reports/*"]', '"arn:aws:s3:::reports"', '"arn:aws:s3:::reports/*"', '["arn:aws:s3:::reports/*","arn:aws:s3:::reports"]')),
    (',"Condition":{"Bool":{"aws:SecureTransport":"', "transportFlag", ('false', 'true')),
)
END = '"}}}]}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["effect"] in ('Deny',)
            and m["principal"] in ('"*"',)
            and m["action"] in ('s3:*', '*')
            and m["resources"] in ('["arn:aws:s3:::reports","arn:aws:s3:::reports/*"]', '["arn:aws:s3:::reports/*","arn:aws:s3:::reports"]')
            and m["transportFlag"] in ('false',))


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
