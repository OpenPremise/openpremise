#!/usr/bin/env python3
"""Every registered blueprint view wraps the function with login_required before route registration and LOGIN_DISABLED is explicitly false.

One bounded unit in, one digest-bound fact out. No submitted code is run.
This checks the wrapper chain under the normal Flask-Login contract for non-exempt requests. It does not check login setup, loaders, other modules, framework overrides, role checks or returned data.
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
KIND = "flask-blueprint-auth"
FACT = "la077f.site"
PRODUCER = "flask_blueprint_auth_sites"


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


HEAD = """from flask import Flask, Blueprint
from flask_login import LoginManager, login_required
app = Flask(__name__)
app.config["LOGIN_DISABLED"] = False
login = LoginManager(app)
bp = Blueprint("account", __name__)
"""
REGISTRATION = "app.register_blueprint(bp)"
RESERVED = {"login", "login_required", "app", "bp"}


def decide(text):
    tree = module(text)
    if not 8 <= len(tree.body) <= 19:
        return None
    prefix = ast.Module(tree.body[:6], [])
    enabled = same(prefix, HEAD)
    if not enabled and not same(prefix, HEAD.replace("False", "True")):
        return None
    if not same(ast.Module(tree.body[-1:], []), REGISTRATION):
        return None
    paths, names = set(), set()
    for fn in tree.body[6:-1]:
        if (not isinstance(fn, ast.FunctionDef) or len(fn.decorator_list) not in (1, 2)
                or not re.fullmatch(r"[a-z][a-z0-9_]{0,30}", fn.name)
                or fn.name in names | RESERVED):
            return None
        names.add(fn.name)
        wraps = ["login" if isinstance(d, ast.Name) and d.id == "login_required"
                 else "route" for d in fn.decorator_list]
        if wraps not in (["route"], ["route", "login"], ["login", "route"]):
            return None
        route = fn.decorator_list[wraps.index("route")]
        method = route.func.attr
        path = literal(route.args[0])
        value = literal(fn.body[0].value)
        if (method not in ("get", "post") or not re.fullmatch(r"/[a-z][a-z0-9_-]{0,47}", path)
                or path in paths or not re.fullmatch(r"[A-Za-z0-9 _-]{1,80}", value)):
            return None
        paths.add(path)
        decorators = {"route": "@bp." + method + "(" + repr(path) + ")\n",
                      "login": "@login_required\n"}
        shape = ("".join(decorators[w] for w in wraps) + "def " + fn.name
                 + "():\n    return " + repr(value))
        if not same(ast.Module([fn], []), shape):
            return None
        enabled = enabled and wraps == ["route", "login"]
    return enabled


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
