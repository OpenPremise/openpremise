#!/usr/bin/env python3
"""Structured v2. Each named table enables and forces RLS and declares exactly one policy, a restrictive ALL policy with matching USING and WITH CHECK tenant_id equality to a UUID current_setting. The setting ends in tenant, tenant_id, current_tenant or current_tenant_id.

One complete bounded file per invocation. Unsupported inputs abstain.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "postgres-tenant-rls-v2"
POLICY = "postgres-tenant-rls"
FACT = "lea90e.site"
PRODUCER = "postgres_tenant_rls_v2_sites"


from decimal import Decimal


def require(condition):
    if not condition:
        raise ValueError("outside the structured subset")

def _fields(obj, mandatory="", optional=""):
    """Reject unknown/missing fields, including unsupported control paths."""
    require(type(obj) is dict)
    needed = set(mandatory.split())
    require(needed <= obj.keys() <= needed.union(optional.split()))
    return obj


def _str(value, pattern=r"[^\x00-\x1f\x7f]+"):
    require(type(value) is str and re.fullmatch(pattern, value, re.ASCII))
    require("$" not in value and "{{" not in value and "%{" not in value)
    return value


def _bool(value):
    require(type(value) is bool)
    return value


def _list(value):
    require(type(value) is list and value)
    return value


def _strings(value, pattern=r"[^\x00-\x1f\x7f]+"):
    items = [_str(v, pattern) for v in _list(value)]
    require(len(items) == len(set(items)))
    return items


def _mapping(obj):
    require(type(obj) is dict and obj)
    return obj.items()

FIELDS_sql = {
    "postgres-tenant-rls": ("enabled", "forced", "restrictiveAll", "usingTenant", "matchingCheck"),
}

# Lex the entire file, keeping comments as token boundaries. Quoted identifiers
# are case-sensitive. No backslash escapes, nested comments or dollar quoting.
_PG_TOKEN = re.compile(
    r'''\s+|--[^\n]*|/\*.*?\*/|"[A-Za-z_][\w -]{0,62}"|'[\w.-]+'|'''
    r"[A-Za-z_]\w*|\d+|::|<>|[=().,;]", re.ASCII | re.DOTALL)


def _pg_tokens(s):
    pos = 0
    while pos < len(s):
        m = _PG_TOKEN.match(s, pos)
        require(m)
        pos = m.end()
        t = m.group()
        if t.startswith("/*"):
            require("/*" not in t[2:])
        elif not (t.startswith("--") or t.isspace()):
            yield t if t[0] in ("'", '"') else t.lower()
    yield ""


class _Migration:
    def __init__(self, source):
        self.tokens = _pg_tokens(source)
        self.t = next(self.tokens)
        self.tables = {}

    def accept(self, keyword):
        if self.t != keyword:
            return False
        self.t = next(self.tokens)
        return True

    def take(self, *keywords):
        for keyword in keywords:
            require(self.accept(keyword))

    def identifier(self):
        value = self.t
        self.t = next(self.tokens)
        if value.startswith('"'):
            return value[1:-1]
        return _str(value, r"[a-z_]\w{0,62}")

    def table(self):
        name = (self.identifier(),)
        if self.accept("."):
            name += (self.identifier(),)
        self.current = name
        return self.tables.setdefault(name, {})

    def alter(self):
        self.take("table")
        table = self.table()
        if self.t in ("enable", "disable"):
            require("enable" not in table)
            table["enable"] = self.accept("enable")
            if not table["enable"]:
                self.take("disable")
        else:
            require("force" not in table)
            table["force"] = not self.accept("no")
            self.take("force")
        self.take("row", "level", "security")

    def atom(self):
        if self.accept("("):
            value = self.expression()
            self.take(")")
            return value
        if self.accept("true") or self.accept("false"):
            return None
        field = self.identifier()
        if self.accept("."):
            require(field == self.current[-1])
            field = self.identifier()
        if self.accept("is"):
            self.accept("not")
            self.take("null")
            return None
        equal = self.accept("=")
        if not equal:
            self.take("<>")
        if self.t.isdigit():
            self.t = next(self.tokens)
            return None
        nested = self.accept("(")
        if self.accept("pg_catalog"):
            self.take(".")
        self.take("current_setting", "(")
        setting = _str(self.t, r"'[A-Za-z_]\w*\.[A-Za-z_]\w*'")
        self.t = next(self.tokens)
        if self.accept(","):
            self.take("true")
        self.take(")")
        if nested:
            self.take(")")
        uuid = False
        if self.accept("::"):
            uuid = self.accept("uuid")
            if not uuid:
                self.take("integer")
        tenant = re.fullmatch(r"'[A-Za-z_]\w*\.(?:current_)?tenant(?:_id)?'", setting)
        require(field == "tenant_id" or not uuid)
        return setting if equal and uuid and tenant else None

    def expression(self):
        value = self.atom()
        # A compound predicate cannot witness the exact equality contract.
        while self.accept("and") or self.accept("or"):
            self.atom()
            value = None
        return value

    def clause(self):
        self.take("(")
        value = self.expression()
        self.take(")")
        return value

    def policy(self):
        self.take("policy")
        name = self.identifier()
        self.take("on")
        table = self.table()
        policies = table.setdefault("policies", {})
        require(name not in policies)
        restrictive = self.accept("as") and not self.accept("permissive")
        if restrictive:
            self.take("restrictive")
        command = "all"
        if self.accept("for"):
            command = self.t
            require(command in ("all", "select", "insert", "update", "delete"))
            self.take(command)
        if self.accept("to"):
            role = self.identifier()
            require(role not in ("current_user", "current_role", "session_user"))
        using = check = None
        if self.accept("using"):
            require(command != "insert")
            using = self.clause()
        if self.accept("with"):
            require(command not in ("select", "delete"))
            self.take("check")
            check = self.clause()
        policies[name] = (restrictive and command == "all", using is not None,
                          check is not None and check == using)

    def project(self):
        transaction = self.accept("begin")
        if transaction:
            self.take(";")
        while self.t and self.t != "commit":
            if self.accept("alter"):
                self.alter()
            else:
                self.take("create")
                self.policy()
            self.take(";")
        if transaction:
            self.take("commit", ";")
        require(not self.t and self.tables)
        rows = []
        for table in self.tables.values():
            policies = list(table["policies"].values())
            require(policies)
            # An additional policy must never create a positive witness.
            # Require a single explicit policy for this bounded profile.
            rows.append((table.get("enable", False), table.get("force", False),
                         len(policies) == 1 and policies[0][0],
                         all(p[1] for p in policies), all(p[2] for p in policies)))
        return tuple(map(all, zip(*rows)))


def parse_postgres_tenant_rls(s):
    return _Migration(s).project()


PREDICATES = FIELDS_sql[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_postgres_tenant_rls(text)
        require(type(checks) is tuple and len(checks) == len(PREDICATES) > 0)
        require(all(type(x) is bool for x in checks))
        return checks
    except (ValueError, TypeError, KeyError, IndexError, AttributeError,
            SyntaxError, RecursionError, OverflowError, MemoryError, StopIteration):
        return None


def facts(source: bytes) -> list[dict[str, object]]:
    bounded = source[:MAX_BYTES + 1]
    checks = project(source)
    value = "unknown" if checks is None else "satisfies" if all(checks) else "violates"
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
