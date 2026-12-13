#!/usr/bin/env python3
"""The Pod disables host PID sharing, requests non-root execution and RuntimeDefault seccomp, disables privilege escalation and sets a read-only root.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This does not cover admission mutations, host volumes, image contents, capabilities, container runtime behavior or effective UID.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "k8s-pod-secctx"
FACT = "lfa88b.site"
PRODUCER = "k8s_pod_secctx_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('apiVersion: v1\nkind: Pod\nmetadata: {name: reports}\nspec:\n  hostPID: ', "hostPid", ('false', 'true')),
    ('\n  securityContext:\n    runAsNonRoot: ', "nonRoot", ('true', 'false')),
    ('\n    seccompProfile:\n      type: ', "seccomp", ('RuntimeDefault', 'Unconfined')),
    ('\n  containers:\n    - name: reports\n      image: registry.example/reports:', "imageTag", ('v1', 'latest', 'v2')),
    ('\n      securityContext:\n        allowPrivilegeEscalation: ', "escalation", ('false', 'true')),
    ('\n        readOnlyRootFilesystem: ', "readOnly", ('true', 'false')),
)
END = '\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["hostPid"] in ('false',)
            and m["nonRoot"] in ('true',)
            and m["seccomp"] in ('RuntimeDefault',)
            and m["imageTag"] in ('v1', 'v2')
            and m["escalation"] in ('false',)
            and m["readOnly"] in ('true',))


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
