#!/usr/bin/env python3
"""Every exported action checks an awaited nullable session and terminates signed-out calls before the store write.

One bounded unit in, one digest-bound fact out. No submitted code is run.
The nullable contract of auth and the effect of save are premises. This does not establish identity, resource ownership, CSRF protection or what any other module exports.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

MAX_BYTES = 32768
KIND = "nextjs-server-action"
FACT = "lcf0c9.site"
PRODUCER = "nextjs_server_action_sites"


def tokens(text):
    """Tokenize only a small ASCII sublanguage. Never discard an unmatched character."""
    if "\\" in text or "\x60" in text or "//" in text or "/*" in text or "#" in text:
        raise ValueError
    pattern = re.compile(r"""[A-Za-z_][A-Za-z0-9_]*|[0-9]+|'[A-Za-z0-9_./ @:-]*'|"[A-Za-z0-9_./ @:-]*"|=>|[=!?(){}\[\],;:.]""")
    out = []
    i = 0
    while i < len(text):
        if text[i] in " \t\n":
            i += 1
            continue
        m = pattern.match(text, i)
        if not m or len(out) >= 512:
            raise ValueError
        word = m[0]
        out.append('"' + word[1:-1] + '"' if word.startswith("'") else word)
        i = m.end()
    return out


START = tokens('"use server"; import { auth } from "./auth"; import { save } from "./store";')
READ = tokens('const session = await auth();')
CHECK = tokens('if (!session) throw new Error("Unauthorized");')
FIELD = tokens('if (!session?.user) throw new Error("Unauthorized");')
WRITE = tokens('await save(data);')


def decide(text):
    if re.search(r"\b(?:async|throw)[ \t]*\n|\?\s+\.", text):
        return None
    parts = tokens(text)
    if parts[:len(START)] != START:
        return None
    parts = parts[len(START):]
    bodies = [
        (READ + CHECK + WRITE, True), (READ + FIELD + WRITE, True),
        (WRITE, False), (READ + WRITE, False), (READ + WRITE + CHECK, False),
        (WRITE + READ + CHECK, False), (READ + WRITE + FIELD, False),
    ]
    actions = {}
    while parts:
        if (len(actions) == 8 or parts[:3] != ["export", "async", "function"]
                or not re.fullmatch(r"(?:submit|create|update|remove|publish|action)[0-9]{0,3}", parts[3])
                or parts[3] in actions or parts[4:8] != ["(", "data", ")", "{"]):
            return None
        key, parts = parts[3], parts[8:]
        end = parts.index("}")
        body, parts = parts[:end], parts[end + 1:]
        verdict = next((result for shape, result in bodies if body == shape), None)
        if verdict is None:
            return None
        actions[key] = verdict
    return all(actions.values()) if actions else None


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
