#!/usr/bin/env python3
"""The Azure storage properties disable public blob access and shared key authorization and require HTTPS with TLS 1.2.

One bounded unit in, one digest-bound fact out. No submitted code is run.
These fields do not establish effective network rules, endpoint access, identity grants, API version support or deployed account settings.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "azure-storage-guard"
FACT = "l04a09.site"
PRODUCER = "azure_storage_guard_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"allowBlobPublicAccess":', "publicBlob", ('false', 'true')),
    (',"allowSharedKeyAccess":', "sharedKey", ('false', 'true')),
    (',"supportsHttpsTrafficOnly":', "httpsOnly", ('true', 'false')),
    (',"minimumTlsVersion":"', "minimumTls", ('TLS1_2', 'TLS1_0', 'TLS1_1')),
    ('","networkAcls":{"defaultAction":"', "networkDefault", ('Deny', 'Allow')),
    ('","bypass":"', "networkBypass", ('None', 'AzureServices', 'Logging')),
)
END = '"}}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["publicBlob"] in ('false',)
            and m["sharedKey"] in ('false',)
            and m["httpsOnly"] in ('true',)
            and m["minimumTls"] in ('TLS1_2',)
            and m["networkDefault"] in ('Deny',)
            and m["networkBypass"] in ('None', 'Logging'))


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
