#!/usr/bin/env python3
"""A single Kubernetes NetworkPolicy selects every pod in its namespace and has no ingress or egress allows in either explicitly selected direction.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This is a default-deny declaration. Kubernetes combines grants across policies. Effective isolation also depends on the network plugin, exceptions, policy selection and the rest of the cluster.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "k8s-network-policy"
FACT = "l24744.site"
PRODUCER = "k8s_network_policy_sites"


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


def label(name):
    require(type(name) is str and re.fullmatch(r"[a-z0-9](?:[-a-z0-9]{0,61}[a-z0-9])?", name))


def decide(text):
    obj = fields(document(text), "apiVersion kind metadata spec")
    require(obj["apiVersion"] == "networking.k8s.io/v1" and obj["kind"] == "NetworkPolicy")
    meta = fields(obj["metadata"], "name namespace")
    label(meta["name"])
    label(meta["namespace"])
    spec = fields(obj["spec"], "podSelector policyTypes", "ingress egress")
    selector = fields(spec["podSelector"], "", "matchLabels")
    labels = selector.get("matchLabels", {})
    require(type(labels) is dict and len(labels) <= 8)
    for key, value in labels.items():
        label(key)
        label(value)
    types = array(spec["policyTypes"], 2)
    require(types and len(set(types)) == len(types) and set(types) <= {"Ingress", "Egress"})
    for which in ("ingress", "egress"):
        rules = array(spec.get(which, []), 8)
        require(not rules or which.title() in types)
        for rule in rules:
            fields(rule, "")
    return (not labels and len(types) == 2 and not spec.get("ingress") and not spec.get("egress"))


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
