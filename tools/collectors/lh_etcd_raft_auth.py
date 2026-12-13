#!/usr/bin/env python3
"""At the applied authorization revision, authentication is enabled, both opaque references are live and an assigned role covers the requested key.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This checks one redacted authorization projection. It neither authenticates a request nor proves the exporter, Raft agreement, freshness of the supplied revision, key mapping, grant type or completeness of revocations.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "etcd-raft-auth"
FACT = "l709bc.site"
PRODUCER = "etcd_raft_auth_sites"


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


def references(items):
    values = [natural(x) for x in array(items)]
    require(len(values) == len(set(values)) and all(values))
    return values


def decide(text):
    obj = fields(document(text), "authEnabled appliedRevision checkedRevision roles userRoles "
                 "key tokenRef leaseRef revokedTokenRefs revokedLeaseRefs")
    require(type(obj["authEnabled"]) is bool)
    current, checked = natural(obj["appliedRevision"]), natural(obj["checkedRevision"])
    require(current and checked)
    key = natural(obj["key"])
    assigned = array(obj["userRoles"])
    roles = obj["roles"]
    require(type(roles) is dict and len(roles) <= 32)
    require(len(assigned) == len(set(assigned)) and set(assigned) <= set(roles))
    granted = False
    for role, ranges in roles.items():
        require(re.fullmatch(r"[a-z][a-z0-9_-]{0,47}", role))
        for item in array(ranges):
            start, stop = array(item, 2)
            require(natural(start) < natural(stop))
            if role in assigned and start <= key < stop:
                granted = True
    handle = natural(obj["tokenRef"])
    lease = obj["leaseRef"]
    require(handle and (lease is None or natural(lease)))
    bad_handles = references(obj["revokedTokenRefs"])
    bad_leases = references(obj["revokedLeaseRefs"])
    return (current == checked and obj["authEnabled"] and granted and handle not in bad_handles
            and lease not in bad_leases)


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
