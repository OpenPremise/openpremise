#!/usr/bin/env python3
"""Every non-loopback TCP record uses SCRAM, a client certificate on hostssl, or reject. This also checks shadowed entries.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This policy excludes MD5 even though the source model groups it with strong methods. It does not establish which file PostgreSQL loaded, TLS negotiation or server role membership.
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
KIND = "pg-hba-strict"
FACT = "l99ece.site"
PRODUCER = "pg_hba_strict_sites"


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
    # PostgreSQL can continue a record across a physical line boundary.
    if "\\" in text:
        return None
    decisions = []
    for line in lines(text):
        if line.startswith("#"):
            continue
        part = line.split()
        if part[0] == "local":
            if len(part) != 4 or part[3] not in ("peer", "reject", "scram-sha-256", "trust"):
                return None
            if not all(re.fullmatch(r"[a-z_][a-z_0-9]{0,62}", name) for name in part[1:3]):
                return None
            continue
        if len(part) != 5:
            return None
        kind, db, user, addr, method = part
        if kind not in ("host", "hostssl", "hostnossl"):
            return None
        if not all(re.fullmatch(r"[a-z_][a-z_0-9]{0,62}", name) for name in (db, user)):
            return None
        if method not in ("trust", "password", "md5", "scram-sha-256", "cert", "reject"):
            return None
        if method == "cert" and kind != "hostssl":
            return None
        if addr != "all":
            if not re.fullmatch(r"[0-9a-f:.]+/(0|[1-9][0-9]{0,2})", addr):
                return None
            net = ipaddress.ip_network(addr, strict=True)
            if str(net) != addr:
                return None
            if net.is_loopback:
                continue
        decisions.append(method in ("reject", "scram-sha-256", "cert"))
    return all(decisions) if decisions else None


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
