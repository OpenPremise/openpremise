#!/usr/bin/env python3
"""The Stripe verification adapter passes a raw payload and signature to the SDK with a positive or default tolerance and propagates failure.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The check assumes the genuine SDK, the expected request interface and unmodified raw inputs. It cannot establish registration, upstream middleware, key validity, clock accuracy or replay protection.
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
KIND = "stripe-webhook-hmac"
FACT = "laf794.site"
PRODUCER = "stripe_webhook_hmac_sites"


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


NODE = re.compile(
    r'import Stripe from "stripe";\s*export function verify\(apiKey, raw, signature, signingKey\) \{\s*'
    r'const client = new Stripe\(apiKey\);\s*return client\.webhooks\.constructEvent\('
    r'(raw|JSON\.parse\(raw\)), signature, signingKey, (0|[1-9][0-9]{0,4})\);\s*\}\s*'
)


def decide(text):
    node = NODE.fullmatch(text)
    if node:
        seconds = int(node[2])
        if seconds > 86400:
            return None
        return node[1] == "raw" and seconds > 0
    tree = module(text)
    if len(tree.body) != 2:
        return None
    imp, fn = tree.body
    if type(imp) is not ast.Import or len(imp.names) != 1 or imp.names[0].name != "stripe":
        return None
    alias = imp.names[0].asname or "stripe"
    if alias in ("request", "signing_key", "verify") or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,39}", alias):
        return None
    call = fn.body[0].value
    if type(call) is not ast.Call or len(call.args) != 3:
        return None
    seconds = None
    if call.keywords:
        if len(call.keywords) != 1 or call.keywords[0].arg != "tolerance":
            return None
        seconds = literal(call.keywords[0].value, int)
        if not 0 <= seconds <= 86400:
            return None
    use = "import stripe" + (" as " + alias if imp.names[0].asname else "")
    for body in ("get_data", "get_json"):
        expected = (use + "\ndef verify(request, signing_key):\n    return " + alias +
                    ".Webhook.construct_event(request." + body +
                    "(), request.headers['Stripe-Signature'], signing_key" +
                    (", tolerance=" + str(seconds) if seconds is not None else "") + ")")
        if same(tree, expected):
            return seconds != 0 and body == "get_data"
    return None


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
