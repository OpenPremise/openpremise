#!/usr/bin/env python3
"""The normalized absolute POSIX path starts with the complete segment sequence of its non-root jail.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This is lexical containment of the final normalized result. No decoding, symlink resolution, mount checks, filesystem access or guarantee of staying inside during intermediate traversal is implied.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "posixpath-traversal"
FACT = "lc7683.site"
PRODUCER = "posixpath_traversal_sites"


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
    root, candidate = text.removesuffix("\n").split("\t")
    anchor = parts(root)
    path = parts(candidate)
    if not anchor or root != "/" + "/".join(anchor):
        return None
    return path[:len(anchor)] == anchor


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
