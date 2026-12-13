#!/usr/bin/env python3
"""A checked UID transition from the modeled privileged start removes all root user IDs and CAP_SETUID on success and terminates on error.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This is the LinuxCred UID and CAP_SETUID model with default securebits, a root start and ordinary exec. It does not establish call reachability, group or supplementary group removal, other capabilities, namespaces or file privileges.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "linux-posix-cred-drop"
FACT = "l40500.site"
PRODUCER = "linux_posix_cred_drop_sites"


HEAD = "#define _GNU_SOURCE\n#include <unistd.h>\n"
SHAPE = re.compile(
    r"\s*void\s+drop_uid\s*\(\s*void\s*\)\s*\{\s*if\s*\(\s*"
    r"(setuid|seteuid|setresuid)\s*\(([^()]{1,96})\)\s*!=\s*0\s*\)\s*"
    r"_exit\s*\(\s*1\s*\)\s*;\s*\}\s*")


def decide(text):
    if not text.startswith(HEAD):
        return None
    m = SHAPE.fullmatch(text[len(HEAD):])
    if not m:
        return None
    ids = [part.strip() for part in m[2].split(",")]
    if len(ids) != (3 if m[1] == "setresuid" else 1):
        return None
    for uid in ids:
        if uid == "-1" and m[1] == "setresuid":
            continue
        if not re.fullmatch(r"0|[1-9][0-9]{0,9}", uid) or int(uid) > 2147483647:
            return None
    return m[1] != "seteuid" and all(int(uid) > 0 for uid in ids)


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
