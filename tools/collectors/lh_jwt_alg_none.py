#!/usr/bin/env python3
"""The PyJWT call checks the signature and fixes a nonempty algorithm list that excludes none in every letter case.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The result concerns the written policy. It assumes PyJWT and the supplied key and does not establish key provenance, family compatibility, issuer, audience or token acceptance.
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
KIND = "jwt-alg-none"
FACT = "lf7446.site"
PRODUCER = "jwt_alg_none_sites"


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


ALGORITHMS = {"HS256", "HS384", "HS512", "RS256", "RS384", "RS512",
              "PS256", "PS384", "PS512", "ES256", "ES384", "ES512", "EdDSA"}


def decide(text):
    tree = module(text)
    if len(tree.body) != 2:
        return None
    imp, fn = tree.body
    if not isinstance(imp, ast.Import) or len(imp.names) != 1 or imp.names[0].name != "jwt":
        return None
    alias = imp.names[0].asname or "jwt"
    if alias in {"token", "key", "decode", "__debug__"} or not re.fullmatch(r"[a-zA-Z][a-zA-Z0-9_]{0,39}", alias):
        return None
    call = fn.body[0].value
    if type(call) is not ast.Call:
        return None
    words = [kw.arg for kw in call.keywords]
    if len(set(words)) != len(words) or not set(words) <= {"algorithms", "options"}:
        return None
    options = {kw.arg: kw.value for kw in call.keywords}
    call.keywords = []
    use = "import jwt" + (" as " + alias if imp.names[0].asname else "")
    if not same(tree, use + "\ndef decode(token, key):\n    return " + alias + ".decode(token, key)"):
        return None
    verify = True
    if "options" in options:
        opts = options["options"]
        if type(opts) is not ast.Dict or len(opts.keys) != 1 or literal(opts.keys[0]) != "verify_signature":
            return None
        verify = literal(opts.values[0], bool)
    if "algorithms" not in options:
        return False
    items = options["algorithms"]
    if type(items) not in (ast.List, ast.Tuple) or not 1 <= len(items.elts) <= 8:
        return None
    algs = [literal(e) for e in items.elts]
    if len(set(algs)) != len(algs) or any(s not in ALGORITHMS and s.lower() != "none" for s in algs):
        return None
    return verify and all(s.lower() != "none" for s in algs)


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
