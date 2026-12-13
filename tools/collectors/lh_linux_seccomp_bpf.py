#!/usr/bin/env python3
"""The seccomp profile defaults to errno or process termination and its unconditional allow rules stay within a narrow I/O and memory baseline.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This compares symbolic syscall names and action precedence in the model. It does not verify BPF compilation, syscall numbers, process installation, argument filters or that an application can run with these restrictions.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "linux-seccomp-bpf"
FACT = "l827a6.site"
PRODUCER = "linux_seccomp_bpf_sites"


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


BASELINE = set("read write close fstat lseek mmap mprotect munmap brk exit exit_group".split())
KNOWN = BASELINE | set("socket connect openat clone execve unlink rename chmod fork mount ptrace".split())


def decide(text):
    obj = fields(document(text), "defaultAction architectures syscalls")
    default = obj["defaultAction"]
    require(default in ("SCMP_ACT_ERRNO", "SCMP_ACT_KILL_PROCESS", "SCMP_ACT_ALLOW", "SCMP_ACT_LOG"))
    require(obj["architectures"] in (["SCMP_ARCH_X86_64"], ["SCMP_ARCH_AARCH64"]))
    allowed = set()
    for rule in array(obj["syscalls"]):
        fields(rule, "names action")
        require(rule["action"] == "SCMP_ACT_ALLOW")
        names = array(rule["names"])
        require(names and len(set(names)) == len(names) and set(names) <= KNOWN)
        require(allowed.isdisjoint(names))
        allowed.update(names)
    return default in ("SCMP_ACT_ERRNO", "SCMP_ACT_KILL_PROCESS") and allowed <= BASELINE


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
