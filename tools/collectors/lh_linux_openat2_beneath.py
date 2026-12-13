#!/usr/bin/env python3
"""A sole openat2 wrapper requests read-only close-on-exec and explicitly sets BENEATH, NO_SYMLINKS and NO_MAGICLINKS without a fallback.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The model establishes a descendant result for a successful modeled walk under BENEATH. The source check assumes the system definitions, correct ABI, trusted directory descriptor and caller handling of failures.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "linux-openat2-beneath"
FACT = "la5fdd.site"
PRODUCER = "linux_openat2_beneath_sites"


HEADERS = """#define _GNU_SOURCE
#include <fcntl.h>
#include <linux/openat2.h>
#include <sys/syscall.h>
#include <unistd.h>
"""
SHAPE = re.compile(
    r"\s*long\s+open_beneath\s*\(\s*int\s+dirfd\s*,\s*const\s+char\s*\*\s*path\s*\)\s*\{\s*"
    r"struct\s+open_how\s+how\s*=\s*\{\s*\.flags\s*=\s*([A-Z_][A-Z_| \t\n]*),\s*"
    r"\.resolve\s*=\s*([A-Z_0-9][A-Z_0-9| \t\n]*)\}\s*;\s*return\s+syscall\s*\(\s*"
    r"SYS_openat2\s*,\s*dirfd\s*,\s*path\s*,\s*&how\s*,\s*sizeof\s*\(\s*how\s*\)\s*\)\s*;\s*\}\s*")
REQUIRED = {"RESOLVE_BENEATH", "RESOLVE_NO_SYMLINKS", "RESOLVE_NO_MAGICLINKS"}


def flags(expr, table):
    parts = [x.strip() for x in expr.split("|")]
    if not set(parts) <= table or len(set(parts)) != len(parts):
        raise ValueError
    return set(parts)


def decide(text):
    if not text.startswith(HEADERS):
        return None
    shape = SHAPE.fullmatch(text[len(HEADERS):])
    if not shape:
        return None
    mode = flags(shape[1], {"O_RDONLY", "O_CLOEXEC", "O_DIRECTORY", "O_NOFOLLOW"})
    resolve = (set() if shape[2].strip() == "0"
               else flags(shape[2], REQUIRED | {"RESOLVE_NO_XDEV"}))
    if "O_RDONLY" not in mode:
        return None
    return "O_CLOEXEC" in mode and REQUIRED <= resolve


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
