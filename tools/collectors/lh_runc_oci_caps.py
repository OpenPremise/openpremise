#!/usr/bin/env python3
"""The OCI process requests no new privileges, no ambient or inheritable capabilities and at most CAP_NET_BIND_SERVICE, with effective contained in permitted and permitted in bounding.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This describes the supplied process fields and the modeled transitions. It does not inspect the runtime, namespaces, UID mapping, mounts, other processes or the Linux capability implementation.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "runc-oci-caps"
FACT = "lbf55e.site"
PRODUCER = "runc_oci_caps_sites"


def require(condition: bool) -> None:
    if not condition:
        raise ValueError


def object_fields(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result)
        result[key] = value
    return result


def bad_number(_):
    raise ValueError


def document(text):
    # A closed ASCII subset. Escaped names, hidden directives and duplicate keys abstain.
    require("\\" not in text and text.count("{") + text.count("[") <= 256)
    return json.loads(text, object_pairs_hook=object_fields, parse_constant=bad_number,
                      parse_float=bad_number)


def fields(value, required: str, optional: str = ""):
    require(type(value) is dict and set(required.split()) <= set(value)
            <= set((required + " " + optional).split()))
    return value


def array(value, limit=32):
    require(type(value) is list and len(value) <= limit)
    return value


def natural(value, high=2147483647):
    require(type(value) is int and 0 <= value <= high)
    return value


CAPS = {"CAP_" + part for part in (
    "CHOWN DAC_OVERRIDE DAC_READ_SEARCH FOWNER FSETID KILL SETGID SETUID SETPCAP "
    "NET_BIND_SERVICE NET_RAW SYS_CHROOT SYS_ADMIN SYS_PTRACE SYS_BOOT SYS_RESOURCE "
    "MKNOD AUDIT_WRITE SETFCAP"
).split()}


def decide(text):
    obj = fields(document(text), "noNewPrivileges capabilities")
    require(type(obj["noNewPrivileges"]) is bool)
    caps = fields(obj["capabilities"], "bounding permitted effective ambient inheritable")
    for name in caps:
        items = array(caps[name], len(CAPS))
        require(len(set(items)) == len(items) and set(items) <= CAPS)
    return (obj["noNewPrivileges"] and not caps["ambient"] and not caps["inheritable"]
            and set(caps["effective"]) <= set(caps["permitted"])
            <= set(caps["bounding"]) <= {"CAP_NET_BIND_SERVICE"})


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
