#!/usr/bin/env python3
"""The Docker create request leaves privileged mode off, requests a private PID namespace, drops all capabilities and sets a read-only root filesystem.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This does not establish image provenance, runtime interpretation, mount security, sandbox strength or actual process privileges.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "docker-isolation"
FACT = "l7b863.site"
PRODUCER = "docker_isolation_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"Image":"', "image", ('reports:1', 'other:1', 'reports:2')),
    ('","HostConfig":{"Privileged":', "privileged", ('false', 'true')),
    (',"PidMode":"', "pidMode", ('', 'host', 'container:another')),
    ('","CapDrop":', "dropCapabilities", ('["ALL"]', '[]', '["NET_RAW"]')),
    (',"ReadonlyRootfs":', "readOnly", ('true', 'false')),
)
END = '}}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["image"] in ('reports:1', 'reports:2')
            and m["privileged"] in ('false',)
            and m["pidMode"] in ('',)
            and m["dropCapabilities"] in ('["ALL"]',)
            and m["readOnly"] in ('true',))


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
