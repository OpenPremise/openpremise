#!/usr/bin/env python3
"""The explicit Django REST Framework permission list refuses anonymous requests on both safe and write methods.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The claim concerns the declared permission expression under standard DRF semantics. Dispatch, custom permissions, authentication backends, URL routing and per-object policy remain open.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import ast
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "django-drf-perms"
FACT = "l78c6b.site"
PRODUCER = "django_drf_perms_sites"


def module(text: str) -> ast.Module:
    # No source codec switch, comment directive, continuation or parser recovery.
    if "#" in text or "\\" in text or text.count("(") > 128 or text.count("[") > 128:
        raise ValueError
    tree = ast.parse(text)
    if sum(1 for _ in ast.walk(tree)) > 512:
        raise ValueError
    return tree


def same(tree: ast.AST, pattern: str) -> bool:
    return ast.dump(tree) == ast.dump(ast.parse(pattern))


def literal(node: ast.AST, kind: type = str):
    if type(node) is ast.Constant and type(node.value) is kind:
        return node.value
    raise ValueError


PERMISSIONS = {
    "IsAuthenticated": (False, False), "IsAdminUser": (False, False),
    "IsAuthenticatedOrReadOnly": (True, False), "BasePermission": (True, True),
    "AllowAny": (True, True),
}


def anonymous(node, alias, depth=0):
    if depth > 8:
        raise ValueError
    if isinstance(node, ast.Attribute) and isinstance(node.value, ast.Name) and node.value.id == alias:
        return PERMISSIONS[node.attr]
    if isinstance(node, ast.UnaryOp) and type(node.op) is ast.Invert:
        safe, write = anonymous(node.operand, alias, depth + 1)
        return not safe, not write
    if isinstance(node, ast.BinOp):
        left = anonymous(node.left, alias, depth + 1)
        right = anonymous(node.right, alias, depth + 1)
        if type(node.op) is ast.BitOr:
            return left[0] or right[0], left[1] or right[1]
        if type(node.op) is ast.BitAnd:
            return left[0] and right[0], left[1] and right[1]
    raise ValueError


def decide(text):
    tree = module(text)
    if len(tree.body) != 3:
        return None
    _, imp, cls = tree.body
    if not isinstance(imp, ast.ImportFrom) or len(imp.names) != 1 or not isinstance(cls, ast.ClassDef):
        return None
    alias = imp.names[0].asname or "permissions"
    if alias in ("APIView", "permission_classes", cls.name) or cls.name == "APIView":
        return None
    if not all(re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,62}", s) for s in (cls.name, alias)):
        return None
    decl = cls.body[0]
    if not isinstance(decl, ast.Assign) or type(decl.value) not in (ast.List, ast.Tuple):
        return None
    items = decl.value.elts
    if len(items) > 8:
        return None
    result = [anonymous(e, alias) for e in items]
    decl.value = ast.List(elts=[], ctx=ast.Load())
    use = " as " + alias if imp.names[0].asname else ""
    pattern = ("from rest_framework.views import APIView\nfrom rest_framework import permissions" + use +
               "\nclass " + cls.name + "(APIView):\n    permission_classes = []")
    if not same(tree, pattern):
        return None
    return not all(a for a, _ in result) and not all(b for _, b in result)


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
