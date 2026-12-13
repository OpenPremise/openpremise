#!/usr/bin/env python3
"""The migration enables and forces row security and adds a restrictive all-command policy with tenant equality comparisons in USING and WITH CHECK.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This does not establish a trustworthy session setting, permissive policy availability, role inheritance, owner behavior or bypass rights.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "postgres-tenant-rls"
FACT = "lc158f.site"
PRODUCER = "postgres_tenant_rls_sites"


# Every literal and field is consumed. An unsupported spelling has no verdict.
PARTS = (
    ('ALTER TABLE public.invoices ', "rlsMode", ('ENABLE', 'DISABLE')),
    (' ROW LEVEL SECURITY;\nALTER TABLE public.invoices ', "ownerMode", ('FORCE', 'NO FORCE')),
    (' ROW LEVEL SECURITY;\nCREATE POLICY tenant_gate ON public.invoices AS ', "combination", ('RESTRICTIVE', 'PERMISSIVE')),
    (' FOR ALL TO app_user\nUSING (', "readFilter", ("tenant_id = current_setting('app.tenant')::uuid", 'true', "tenant_id = current_setting('app.tenant', true)::uuid", "tenant_id <> current_setting('app.tenant')::uuid")),
    (')\nWITH CHECK (', "writeFilter", ("tenant_id = current_setting('app.tenant')::uuid", 'true', "tenant_id = current_setting('app.tenant', true)::uuid", "tenant_id <> current_setting('app.tenant')::uuid")),
)
END = ');\n'

UNIT = re.compile("".join(
    re.escape(literal) + "(?P<" + field + ">" + "|".join(map(re.escape, values)) + ")"
    for literal, field, values in PARTS) + re.escape(END), re.ASCII)


def decide(text):
    m = UNIT.fullmatch(text)
    if m is None:
        return None
    return (m["rlsMode"] in ('ENABLE',)
            and m["ownerMode"] in ('FORCE',)
            and m["combination"] in ('RESTRICTIVE',)
            and m["readFilter"] in ("tenant_id = current_setting('app.tenant')::uuid", "tenant_id = current_setting('app.tenant', true)::uuid")
            and m["writeFilter"] in ("tenant_id = current_setting('app.tenant')::uuid", "tenant_id = current_setting('app.tenant', true)::uuid"))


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
