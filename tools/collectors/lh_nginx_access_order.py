#!/usr/bin/env python3
"""The nginx IPv4 access list ends with deny all, grants at most a /24 per allow and honors each explicit host denial under first-match order.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The model checks the access module in directive order. It cannot establish the client address seen by nginx, inherited or replaced locations, IPv6 behavior, satisfy composition or total access across multiple grants.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import ipaddress
import json
import re
import sys

MAX_BYTES = 32768
KIND = "nginx-access-order"
FACT = "lfd86f.site"
PRODUCER = "nginx_access_order_sites"


def lines(text):
    rows = [line.strip(" \t") for line in text.split("\n") if line.strip(" \t")]
    if not 1 <= len(rows) <= 64 or any(len(x) > 512 for x in rows):
        raise ValueError
    return rows


def ipv4(value):
    if not re.fullmatch(r"[0-9.]{7,15}", value):
        raise ValueError
    return int(ipaddress.IPv4Address(value))


def decide(text):
    rows = lines(text)
    if len(rows) > 32:
        return None
    rules = []
    wide = False
    for i, row in enumerate(rows):
        match = re.fullmatch(r"(allow|deny)[ \t]+(all|[0-9.]{7,15}(?:/[0-9]{1,2})?);", row)
        if not match:
            return None
        deny = match[1] == "deny"
        target = match[2]
        if target == "all":
            if i != len(rows) - 1:
                return None
            net = ipaddress.IPv4Network((0, 0))
        else:
            addr, sep, mask = target.partition("/")
            ip = ipv4(addr)
            if sep and (not mask or str(int(mask)) != mask or int(mask) > 32):
                return None
            net = ipaddress.IPv4Network((ip, int(mask) if sep else 32), strict=True)
            if deny and net.prefixlen < 32:
                return None
        if not deny and net.prefixlen < 24:
            wide = True
        rules.append((net, deny))
    if wide or target != "all" or not deny:
        return False
    for net, denied in rules[:-1]:
        if denied and not next(word for prior, word in rules if net.network_address in prior):
            return False
    return True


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
