#!/usr/bin/env python3
"""At every redirect, observed Authorization presence matches the Requests model, including default port equivalence, HTTP upgrade and permanent removal after stripping.

One bounded unit in, one digest-bound fact out. No submitted code is run.
No header values, URLs or credentials are needed. This checks exact agreement, so an extra removal also disagrees. Relative parsing, proxy headers, cookies, netrc reinjection and transport behavior are outside the model.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "requests-redirect-auth"
FACT = "l5157a.site"
PRODUCER = "requests_redirect_auth_sites"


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


def origin(obj):
    fields(obj, "scheme host port")
    proto = obj["scheme"]
    name = obj["host"]
    require(proto in ("http", "https") and type(name) is str and 0 < len(name) <= 253)
    parts = name.split(".")
    require(len(parts) >= 2 and re.fullmatch(r"[a-z]{2,63}", parts[-1]))
    for label in parts:
        require(re.fullmatch(r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?", label))
    port = obj["port"]
    default = 80 if proto == "http" else 443
    require(port is None or natural(port, 65535) >= 1)
    return proto, name, port if port is not None else default


def decide(text):
    trace = fields(document(text), "origin authPresent hops")
    start = origin(trace["origin"])
    auth = trace["authPresent"]
    hops = array(trace["hops"], 12)
    require(type(auth) is bool and hops)
    matches = True
    for hop in hops:
        fields(hop, "origin status authPresent")
        require(natural(hop["status"]) in (301, 302, 303, 307, 308) and type(hop["authPresent"]) is bool)
        end = origin(hop["origin"])
        upgrade = (start[0] == "http" and start[2] == 80 and end[0] == "https"
                   and end[2] == 443 and start[1] == end[1])
        auth = auth and (end == start or upgrade)
        matches = matches and auth == hop["authPresent"]
        start = end
    return matches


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
