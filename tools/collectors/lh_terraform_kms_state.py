#!/usr/bin/env python3
"""The Terraform S3 backend enables encryption, names a listed KMS key ARN and uses a designated state object.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The text does not establish initialization inputs, bucket permissions, applied key policy or encryption of historical versions.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "terraform-kms-state"
FACT = "l0fe38.site"
PRODUCER = "terraform_kms_state_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('terraform {\n  backend "s3" {\n    bucket     = "reports-state"\n    region     = "us-east-1"\n    key        = "', "objectKey", ('prod/main.tfstate', 'tmp/state', 'staging/main.tfstate', 'public/main.tfstate')),
    ('"\n    encrypt    = ', "encrypt", ('true', 'false')),
    ('\n    kms_key_id = "', "kmsKey", ('arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111', '', 'alias/unreviewed', 'arn:aws:kms:us-east-1:999900001111:key/22222222-2222-2222-2222-222222222222')),
)
END = '"\n  }\n}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["objectKey"] in ('prod/main.tfstate', 'staging/main.tfstate')
            and m["encrypt"] in ('true',)
            and m["kmsKey"] in ('arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111',))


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
