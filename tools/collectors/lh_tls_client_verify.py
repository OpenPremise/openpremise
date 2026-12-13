#!/usr/bin/env python3
"""The Python client requests a default TLS context, enables hostname checks, requires certificates and supplies an approved reference hostname.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The source does not establish trust-store content, module provenance, name resolution or a successful handshake.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "tls-client-verify"
FACT = "l69bb1.site"
PRODUCER = "tls_client_verify_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('import ssl\n\n\ndef connect(sock):\n    ctx = ssl.create_default_context()\n    ctx.check_hostname = ', "checkHostname", ('True', 'False')),
    ('\n    ctx.verify_mode = ssl.', "verifyMode", ('CERT_REQUIRED', 'CERT_NONE', 'CERT_OPTIONAL')),
    ('\n    return ctx.wrap_socket(sock, server_hostname=', "hostname", ('"api.example"', 'None', '""', '"api.example.other"', '"admin.example"', '"localhost"')),
)
END = ')\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["checkHostname"] in ('True',)
            and m["verifyMode"] in ('CERT_REQUIRED',)
            and m["hostname"] in ('"api.example"', '"admin.example"'))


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
