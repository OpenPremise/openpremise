#!/usr/bin/env python3
"""The argon2 PasswordHasher call selects Argon2id with the specified bounds for iterations, memory, parallelism, digest length and salt length.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The bounds are a local policy. They do not establish entropy, deployed cost, package provenance or use of this instance for authentication.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "argon2id-params"
FACT = "l3a89f.site"
PRODUCER = "argon2id_params_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('from argon2 import PasswordHasher\nfrom argon2.low_level import Type\n\nhasher = PasswordHasher(type=Type.', "variant", ('ID', 'I', 'D')),
    (', time_cost=', "timeCost", ('3', '2', '6', '7')),
    (', memory_cost=', "memoryKiB", ('65536', '65535', '262144', '262145')),
    (', parallelism=', "parallelism", ('1', '4', '5')),
    (', hash_len=', "digestBytes", ('32', '31', '64', '65')),
    (', salt_len=', "saltBytes", ('16', '15', '32', '33')),
)
END = ')\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["variant"] in ('ID',)
            and int(m["timeCost"]) >= 3
            and int(m["timeCost"]) <= 6
            and int(m["memoryKiB"]) >= 65536
            and int(m["memoryKiB"]) <= 262144
            and int(m["parallelism"]) >= 1
            and int(m["parallelism"]) <= 4
            and int(m["digestBytes"]) >= 32
            and int(m["digestBytes"]) <= 64
            and int(m["saltBytes"]) >= 16
            and int(m["saltBytes"]) <= 32)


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
