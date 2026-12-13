#!/usr/bin/env python3
"""The namespaced Role lists one read verb on pods or services and the RoleBinding targets that Role instead of cluster-admin.

One bounded unit in, one digest-bound fact out. No submitted code is run.
Other bindings, resource sensitivity, aggregation, namespace contents and effective privileges are outside this check.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "k8s-rbac-reader"
FACT = "l38823.site"
PRODUCER = "k8s_rbac_reader_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('apiVersion: rbac.authorization.k8s.io/v1\nkind: Role\nmetadata: {name: reader, namespace: reports}\nrules:\n  - apiGroups: [""]\n    resources: ["', "resource", ('pods', '*', 'secrets', 'pods/exec', 'services')),
    ('"]\n    verbs: ["', "verb", ('get', '*', 'create', 'delete', 'list', 'watch', 'patch')),
    ('"]\n---\napiVersion: rbac.authorization.k8s.io/v1\nkind: RoleBinding\nmetadata: {name: report-binding, namespace: reports}\nroleRef: {apiGroup: rbac.authorization.k8s.io, kind: ', "roleKind", ('Role', 'ClusterRole')),
    (', name: ', "roleName", ('reader', 'cluster-admin', 'admin')),
)
END = '}\nsubjects:\n  - {kind: ServiceAccount, name: report-reader, namespace: reports}\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["resource"] in ('pods', 'services')
            and m["verb"] in ('get', 'list', 'watch')
            and m["roleKind"] in ('Role',)
            and m["roleName"] in ('reader',))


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
