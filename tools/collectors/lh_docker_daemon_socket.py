#!/usr/bin/env python3
"""The Docker daemon configuration lists a single local Unix socket and enables no-new-privileges and live restore.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This does not establish socket ownership, group membership, systemd flags, effective runtime defaults or network isolation.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "docker-daemon-socket"
FACT = "l1d7bb.site"
PRODUCER = "docker_daemon_socket_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('{"hosts":', "listeners", ('["unix:///var/run/docker.sock"]', '["tcp://198.51.100.1:2375"]', '["fd://"]', '["unix:///run/docker.sock"]', '["unix:///var/run/docker.sock","tcp://198.51.100.1:2375"]', '["tcp://203.0.113.1:2375"]', '[]', '["tcp://198.51.100.1:2376"]')),
    (',"no-new-privileges":', "noNewPrivileges", ('true', 'false')),
    (',"live-restore":', "liveRestore", ('true', 'false')),
)
END = '}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["listeners"] in ('["unix:///var/run/docker.sock"]', '["unix:///run/docker.sock"]')
            and m["noNewPrivileges"] in ('true',)
            and m["liveRestore"] in ('true',))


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
