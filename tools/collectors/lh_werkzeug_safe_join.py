#!/usr/bin/env python3
"""Each pathname passed to POSIX safe_join is relative and normalizes without climbing above its own starting point.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This checks the modeled Werkzeug POSIX lexical decision on the supplied, already-decoded components. It does not inspect symlinks, Windows device names, file types, mounts or mutations between a check and a file open.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "werkzeug-safe-join"
FACT = "l6b922.site"
PRODUCER = "werkzeug_safe_join_sites"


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


def parts(path):
    if not re.fullmatch(r"/[a-zA-Z0-9_./-]{0,191}", path) or path.startswith("//"):
        raise ValueError
    result = []
    for part in path.split("/"):
        if part == "..":
            if result:
                result.pop()
        elif part and part != ".":
            result.append(part)
    return result


def decide(text):
    obj = fields(document(text), "directory parts")
    root = obj["directory"]
    segments = parts(root)
    require(segments and root == "/" + "/".join(segments))
    pathnames = array(obj["parts"], 16)
    require(pathnames)
    safe = True
    for path in pathnames:
        require(type(path) is str and re.fullmatch(r"[A-Za-z0-9_./-]{0,191}", path))
        if path.startswith("/"):
            safe = False
        depth = 0
        for token in path.split("/"):
            if token == "..":
                if depth == 0:
                    safe = False
                else:
                    depth -= 1
            elif token not in ("", "."):
                depth += 1
    return safe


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
