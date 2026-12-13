#!/usr/bin/env python3
"""The proxy fragment buffers requests, fixes the upstream, clears Connection and Transfer-Encoding and leaves Content-Length to the proxy.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The fragment does not establish parser agreement, effective upstream framing, inheritance, request rejection or resistance to request smuggling.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "nginx-proxy-framing"
FACT = "la1f95.site"
PRODUCER = "nginx_proxy_framing_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('location /reports/ {\n    proxy_http_version 1.1;\n    proxy_request_buffering ', "buffering", ('on', 'off')),
    (';\n    proxy_set_header Connection "', "connectionHeader", ('', '$http_connection', 'upgrade', 'keep-alive')),
    ('";\n    proxy_set_header Transfer-Encoding "', "transferEncoding", ('', '$http_transfer_encoding', 'chunked')),
    ('";\n', "contentLengthLine", ('', '    proxy_set_header Content-Length $http_content_length;\n', '    proxy_set_header Content-Length "";\n')),
    ('    proxy_pass ', "upstream", ('http://reports', 'http://$host', 'http://reports_backup')),
)
END = ';\n}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["buffering"] in ('on',)
            and m["connectionHeader"] in ('',)
            and m["transferEncoding"] in ('',)
            and m["contentLengthLine"] in ('',)
            and m["upstream"] in ('http://reports', 'http://reports_backup'))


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
