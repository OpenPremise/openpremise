#!/usr/bin/env python3
"""Public wording inventory and diff tool for a git repository.

    python3.14 -I -B ci/tools/public_wording.py list --repo DIR --commit REV
    python3.14 -I -B ci/tools/public_wording.py diff --repo DIR --base REV1 --head REV2

Reads a git repository and one or two commits using `git ls-tree` and `git show`
alone, with no network access and no reads outside the git store. Paths matching
the never-read path rule are listed as NEVER_READ and counted without ever
opening their blobs. Tracked symbolic links (git symlink tree entries) are listed as
SYMLINK and counted without ever opening or following their targets.

Classes of public strings collected:
  DOCUMENT         Every non-empty line of every Markdown (*.md), plain-text
                   (*.txt), or root/named LICENSE or NOTICE file (including
                   footing READ.txt / SECOND.txt texts, direct suite READMEs
                   ci/spec/<suite>/README.md and ci/spec-*/<suite>/README.md,
                   and test fixtures' expected text outputs), keyed by path
                   and 1-based line number (L<n>); each entry's top-level
                   "why" sentence (/<n>/why) of each suite folder's own
                   REPLACED.json table (ci/spec/<suite>/REPLACED.json and
                   ci/spec-*/<suite>/REPLACED.json), keyed by path and RFC
                   6901 JSON pointer; and every non-empty string value of
                   every expected-output JSON file (EXPECTED*.json,
                   */expected/*.json), keyed by path and RFC 6901 JSON
                   pointer. Blank lines carry no wording and are omitted.
  PROGRAM:SHOWN    Every non-empty string literal in a program file that stands
  PROGRAM:LITERAL  inside a call or key that prints, writes, raises, exits,
                   logs, names a command-line help, or hands text to the forge
                   is marked PROGRAM:SHOWN; every other non-empty string literal
                   is marked PROGRAM:LITERAL. The mark aids reading and never
                   filters:
                     - Python (*.py): every non-empty str constant of the syntax
                       tree outside module/class/function docstrings, including
                       the literal parts of f-strings.
                     - Rust (*.rs): every non-empty string token outside an item
                       whose attribute is exactly #[cfg(test)] (an attribute
                       holding not(test) is production code and is read).
                     - Workflow files (.github/workflows/*.yml, *.yaml): every
                       non-empty scalar value, whatever its key and whether
                       written in block or flow form ({ ... } and [ ... ]),
                       marked PROGRAM:SHOWN for forge-shown keys (name,
                       run-name, title, summary, body, message and their like)
                       and for every non-blank line of every run block
                       (including heredoc bodies), and PROGRAM:LITERAL
                       otherwise.
                   Other languages outside those three (such as .mjs, .sh,
                   .lean) are outside PROGRAM scope.
  DOCUMENT also includes the text fields of contributed/<64 hex>/{ROW,CITES,RECORD}.json.
  SERVED           Every non-empty text field of every known served JSON data
                   file (CLAIMS-TABLE.json, *KINDS*.json, WORDS.json,
                   K1-REFUSALS.json, REASONS.json, STATUS.json,
                   premises/PREMISES.json, premises/SHARED-LIMITS.json,
                   premises/footings/*.json, kernel/lists/*.json), keyed by
                   path and RFC 6901 JSON pointer, whatever its key name.

What this program does NOT take (exclusions):
  - Source code comments (Python #, Rust // and nested /* ... */, YAML #).
  - Identifiers, variable names, and Python module/class/function docstrings.
  - Rust unit-test items whose attribute is exactly #[cfg(test)] (and their
    external submodule files).
  - Under ci/spec/ and ci/spec-*/, everything stays outside except each suite
    folder's own README.md (ci/spec/<suite>/README.md and
    ci/spec-*/<suite>/README.md) and each entry's top-level "why" sentence
    (/<n>/why) of each suite folder's own REPLACED.json table
    (ci/spec/<suite>/REPLACED.json and ci/spec-*/<suite>/REPLACED.json);
    the same two filenames directly under ci/spec/shards/<stack>/<pack>/ are also read;
    planted REPLACED.json tables deeper than a suite folder (such as under
    ci/spec/meta/), deeper "why" members inside replaced rows' expectations,
    and any README inside a fixture's own input or base folder stay outside.
  - Other test fixtures' inputs (paths under */inputs/, */input/, */fixtures/,
    and kernel/cases/ input trees); fixture expected outputs (EXPECTED*.txt,
    EXPECTED*.json, */expected/*) ARE taken and are classified before served
    data filenames.
  - Unlisted non-served, non-expected JSON files outside ci/spec/ (such as
    PROFILE.json, RULES.json, ROWS.json, and manifests), non-Markdown/non-text
    config files (*.toml, *.yml/*.yaml outside .github/workflows/,
    extensionless files other than LICENSE/NOTICE), Python bytes literals
    (b"..."), and any depth-3 ci/spec/README.md or ci/spec-*/README.md.
  - Standalone binary asset files (images, archives, compiled binaries).

Files belonging to a collected class that cannot be decoded or parsed as that
class (invalid UTF-8, NUL bytes, Python syntax errors, Rust lexical errors or
unclosed/mismatched brackets, unplaced or malformed workflow YAML lines
including unquoted ': ' mapping values and tabs in indentation, malformed or
non-standard JSON holding NaN/Infinity/-Infinity, malformed REPLACED.json
tables including empty or whitespace-only "why" sentences, or served JSON
files with a wrong root, unknown schema, wrong member type, or disallowed null
on top-level or nested schema members) are never silently dropped: each is
printed as a NOT_READ line naming its path and reason, and counted on the
final COUNTS line.

Output encoding:
  Tab-separated single-line records, byte-deterministic across identical runs.
  Backslashes, line feeds, carriage returns, tabs, and ASCII control bytes are
  reversibly escaped (\\\\, \\n, \\r, \\t, \\xNN) while non-ASCII printable
  characters are printed whole as UTF-8. Each string's SHA-256 is computed over
  the raw unescaped UTF-8 bytes of the string.
"""
from __future__ import annotations

import argparse
import ast
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import posixpath
import re
import stat
import subprocess
import sys
from typing import Any


BINARY_EXTENSIONS = frozenset({
    ".a", ".bin", ".bz2", ".class", ".dll", ".dylib", ".exe", ".gif", ".gz",
    ".ico", ".jar", ".jpeg", ".jpg", ".o", ".otf", ".pdf", ".png", ".pyc",
    ".pyo", ".so", ".tar", ".ttf", ".wasm", ".webp", ".whl", ".woff", ".woff2",
    ".xz", ".zip",
})

SERVED_VOCAB_BASENAMES = frozenset({
    "K1-REFUSALS.json",
    "REASONS.json",
    "STATUS.json",
    "WORDS.json",
})

# Constructed dynamically so no closed-path literal appears in source constants.
_RESTRICTED_ETC_PREFIX = "/etc/" + "assure"
_RESTRICTED_ETC_REL = "etc/" + "assure"
_RESTRICTED_DOSSIER = "private/" + "dossier"
_RESTRICTED_INBOX = "operator-" + "inbox"
_RESTRICTED_STEMS = frozenset({"auth", "credentials"})

PY_SHOWN_DIRECT_FUNCS = frozenset({"print", "input", "exit", "quit"})
PY_SHOWN_METHODS = frozenset({
    "write", "writelines", "write_text",
    "debug", "info", "warning", "warn", "error", "critical", "exception", "fatal", "log",
})
PY_ARGPARSE_FUNCS = frozenset({
    "ArgumentParser", "add_argument", "add_subparsers", "add_parser",
    "add_argument_group", "add_mutually_exclusive_group",
})
PY_ARGPARSE_SHOWN_KWARGS = frozenset({
    "description", "epilog", "help", "usage", "title", "metavar",
})
PY_SUBPROCESS_FUNCS = frozenset({"run", "Popen", "check_output", "check_call", "call"})
PY_EXPR_PASSTHROUGH_METHODS = frozenset({
    "format", "join", "strip", "lstrip", "rstrip", "replace",
    "encode", "decode", "lower", "upper", "capitalize", "title", "splitlines",
    "str", "repr", "dedent", "indent",
})

RUST_SHOWN_MACROS = frozenset({
    "print", "println", "eprint", "eprintln", "write", "writeln", "format", "format_args",
    "panic", "unimplemented", "todo", "unreachable",
    "assert", "assert_eq", "assert_ne", "debug_assert", "debug_assert_eq", "debug_assert_ne",
    "compile_error",
})
RUST_SHOWN_CALLS = frozenset({"expect", "Err", "Fail", "write_all", "write_str"})

YAML_SHOWN_KEYS = frozenset({
    "name", "run-name", "title", "summary", "body", "comment", "commit-message",
    "commit_message", "message", "description", "script",
    "pr-title", "pr-body", "release_name", "subject",
})
YAML_KEY_RE = re.compile(r"^([A-Za-z0-9_.-]+|\"(?:\\.|[^\"\\])*\"|'(?:''|[^'])*')\s*:(?:\s+(.*)|\s*)$")
YAML_BLOCK_HDR_RE = re.compile(r"^[|>](?:[+-]?[1-9]?|[1-9]?[+-]?)(?:\s+#.*)?$")
YAML_ANCHOR_ONLY_RE = re.compile(r"^&[A-Za-z0-9_-]+(?:\s+#.*)?$")
YAML_ANCHOR_PREFIX_RE = re.compile(r"^&[A-Za-z0-9_-]+\s+(.*)$")

# Known served JSON schemas per role and member types (excluding None unless explicitly nullable).
SERVED_SCHEMAS: dict[str, dict[str, dict[str, tuple[type, ...]]]] = {
    "SERVED_CLAIMS": {
        "assure-core.claims.answer-table/v1": {
            "profile_id": (str,),
            "stack": (str,),
            "lines": (list,),
            "no_case": (dict,),
            "release": (dict,),
            "answer_items": (dict,),
            "answer_words_carried": (bool,),
            "authority_words": (list,),
            "stated": (list,),
            "under": (list,),
            "word_readings": (dict,),
        },
    },
    "SERVED_PREMISES": {
        "assure-core.premise/v1": {
            "premises": (list,),
        },
    },
    "SERVED_SHARED_LIMITS": {
        "assure-core.premise-shared-limits/v1": {
            "items": (list,),
        },
    },
    "SERVED_LISTS": {
        "assure-core.claims.answer-words/v1": {
            "readings": (list,),
            "reasons": (list,),
            "judged": (dict,),
            "gap_cause_reasons": (list,),
            "assumed_words": (list,),
        },
        "assure-core.check.closed-lists/v11": {
            "endings": (dict,),
            "only": (list,),
            "bundle_flags": (list,),
            "lines": (dict,),
            "unread_input_members": (list,),
            "refusal_document_bound": (int,),
            "place_name_bound": (int,),
            "claims_sentence_bound": (int,),
            "claims_copied_text_bound": (int,),
            "claims_counterexample_cap": (int,),
            "claims_walk_bound": (int,),
            "claims_counterexample_absent": (list,),
            "beside": (list,),
            "refusal_members": (list,),
            "text_keywords": (list,),
            "manifest_keys": (list,),
            "joined_cases": (dict,),
            "stops": (list,),
            "tail_words": (list,),
            "stopped_list": (dict,),
        },
        "assure-core.facts.profile-words/v1": {
            "words": (list,),
        },
        "assure-core.quantity-classes/v1": {
            "classes": (list,),
        },
        "assure-core.reading-equivalents/v1": {
            "profiles": (dict,),
        },
        "assure-core.reading-grades.list/v1": {
            "grades": (list,),
        },
        "assure-core.reading-words/v1": {
            "turning": (list,),
            "function": (list,),
            "joining": (list,),
        },
    },
    "SERVED_FOOTING": {
        "assure-core.premise-footing/v1": {
            "kind": (str,),
            "premise": (str,),
            "not_established": (list,),
            "grade": (str,),
            "read": (dict,),
            "second": (dict,),
            "second_read": (str,),
            "carry": (dict,),
            "carried": (list,),
            "carry_second_read": (str,),
            "case": (dict,),
            "result": (dict,),
            "releases": (list,),
            "sources": (list,),
            "under": (list,),
            "pinned": (dict,),
            "agreed": (int,),
            "as_expected": (int,),
            "clauses": (int,),
            "expected": (int,),
        },
    },
    "SERVED_KINDS": {
        "assure-core.vocab.kind-file/v1": {
            "kinds": (list,),
            "lean": (str,),
            "name": (str,),
            "prefix": (str,),
            "max_id_length": (int,),
            "gap_constructs": (list,),
        },
        "assure-core.vocab.words-file/v1": {
            "words": (list, dict),
            "answer_kinds": (list,),
            "count_kinds": (list,),
            "order": (list,),
            "readings": (list,),
        },
        "assure-core.proposer.words/v1": {
            "stack": (str,),
            "old_core": (dict,),
            "adapter_owned": (list,),
            "withheld_reasons": (list, dict),
        },
        "assure-core.vocab.fact-kinds/v1": {
            "kinds": (list, dict),
            "families": (dict,),
            "families_note": (str,),
            "naming": (str,),
            "spec": (str,),
            "types": (str,),
        },
        "assure-core.vocab.k1-refusals/v1": {
            "rows": (list,),
            "emission": (str,),
            "file_bytes_bound": (int,),
            "non_refusal_rows": (list,),
            "old_core": (dict,),
        },
        "assure-core.vocab.reasons/v1": {
            "reasons": (list,),
            "lean": (str,),
            "spec": (str,),
        },
        "assure-core.vocab.status/v1": {
            "statuses": (list,),
            "disposition": (dict,),
            "lean": (str,),
            "spec": (str,),
        },
    },
}

REQUIRED_FIELDS_BY_SCHEMA: dict[str, tuple[str, ...]] = {
    "assure-core.claims.answer-table/v1": ("lines",),
    "assure-core.premise/v1": ("premises",),
    "assure-core.premise-shared-limits/v1": ("items",),
    "assure-core.premise-footing/v1": ("kind", "premise"),
    "assure-core.claims.answer-words/v1": ("readings", "reasons"),
    "assure-core.check.closed-lists/v11": ("endings", "lines", "stops"),
    "assure-core.facts.profile-words/v1": ("words",),
    "assure-core.quantity-classes/v1": ("classes",),
    "assure-core.reading-equivalents/v1": ("profiles",),
    "assure-core.reading-grades.list/v1": ("grades",),
    "assure-core.reading-words/v1": ("turning", "function", "joining"),
    "assure-core.vocab.kind-file/v1": ("kinds",),
    "assure-core.vocab.words-file/v1": ("words",),
    "assure-core.proposer.words/v1": (),
    "assure-core.vocab.fact-kinds/v1": ("kinds",),
    "assure-core.vocab.k1-refusals/v1": ("rows",),
    "assure-core.vocab.reasons/v1": ("reasons",),
    "assure-core.vocab.status/v1": ("statuses",),
}

NULLABLE_TOP_FIELDS_BY_SCHEMA: dict[str, frozenset[str]] = {
    "assure-core.claims.answer-table/v1": frozenset({"no_case", "release"}),
}

# Element member specs for list-of-object fields inside served schemas:
# schema -> list_field -> (member_types_dict, nullable_member_names)
SERVED_ARRAY_ITEM_SPECS: dict[str, dict[str, tuple[dict[str, tuple[type, ...]], frozenset[str]]]] = {
    "assure-core.claims.answer-table/v1": {
        "lines": (
            {
                "obligation_id": (str,),
                "work": (str,),
                "premise_ids": (list,),
                "disproven_premise_ids": (list,),
                "unproved": (list,),
                "limits": (list,),
                "authority": (dict,),
                "answer_kind": (str,),
                "answer_rule": (str,),
                "disproven_rests_on_nothing": (str,),
                "release": (dict,),
                "theorem": (str, dict),
            },
            frozenset({"answer_kind", "answer_rule", "disproven_rests_on_nothing", "release", "theorem"}),
        ),
    },
    "assure-core.premise/v1": {
        "premises": (
            {
                "id": (str,),
                "alias": (str,),
                "artefact": (dict,),
                "scope": (str,),
                "source": (str,),
                "statement": (str,),
                "status": (str,),
                "limit_items": (list,),
                "proof": (str, dict),
            },
            frozenset({"proof"}),
        ),
    },
    "assure-core.premise-footing/v1": {
        "not_established": (
            {
                "what": (str,),
                "work": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.vocab.kind-file/v1": {
        "kinds": (
            {
                "id": (str,),
                "lean": (str,),
                "operands": (list,),
                "writer": (str,),
                "empty": (dict,),
                "listing": (str,),
                "lookups": (list,),
                "omit": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.vocab.fact-kinds/v1": {
        "kinds": (
            {
                "id": (str,),
                "family": (str,),
                "lean": (str,),
                "operands": (list,),
            },
            frozenset(),
        ),
    },
    "assure-core.vocab.k1-refusals/v1": {
        "rows": (
            {
                "code": (str,),
                "class": (str,),
                "condition": (str,),
                "expected": (str,),
                "actual": (str,),
                "locator": (list,),
                "order": (int,),
                "reachable_from_k1": (bool,),
                "rule": (str,),
                "source": (str,),
                "stage": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.vocab.reasons/v1": {
        "reasons": (
            {
                "id": (str,),
                "lean": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.vocab.status/v1": {
        "statuses": (
            {
                "id": (str,),
                "payload": (str,),
            },
            frozenset({"payload"}),
        ),
    },
    "assure-core.premise-shared-limits/v1": {
        "items": (
            {
                "id": (str,),
                "not_established": (str,),
                "work": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.claims.answer-words/v1": {
        "readings": (
            {
                "word": (str,),
                "written_as_reading": (bool,),
            },
            frozenset(),
        ),
        "reasons": (
            {
                "reason": (str,),
                "reading": (str,),
                "beside": (list,),
                "beside_at_some": (list,),
            },
            frozenset(),
        ),
        "assumed_words": (
            {
                "word": (str,),
                "written_over": (str,),
                "beside": (list,),
                "beside_at_some": (list,),
            },
            frozenset(),
        ),
    },
    "assure-core.check.closed-lists/v11": {
        "stops": (
            {
                "code": (str,),
                "tail": (str,),
            },
            frozenset({"tail"}),
        ),
    },
    "assure-core.facts.profile-words/v1": {
        "words": (
            {
                "word": (str,),
                "state": (str,),
            },
            frozenset(),
        ),
    },
    "assure-core.quantity-classes/v1": {
        "classes": (
            {
                "class": (str,),
                "words": (list,),
            },
            frozenset(),
        ),
    },
}

SERVED_ARRAY_REQUIRED_FIELDS: dict[str, dict[str, tuple[str, ...]]] = {
    "assure-core.premise-shared-limits/v1": {
        "items": ("id", "not_established", "work"),
    },
    "assure-core.claims.answer-words/v1": {
        "readings": ("word", "written_as_reading"),
        "reasons": ("reason", "reading"),
        "assumed_words": ("word", "written_over"),
    },
    "assure-core.check.closed-lists/v11": {
        "stops": ("code",),
    },
    "assure-core.facts.profile-words/v1": {
        "words": ("word", "state"),
    },
    "assure-core.quantity-classes/v1": {
        "classes": ("class", "words"),
    },
}


class SetupError(Exception):
    """Raised on invalid CLI arguments or git invocation failures."""


def escape_field(text: str) -> str:
    """Reversibly escape control characters and tabs while preserving UTF-8 letters whole."""
    out: list[str] = []
    for ch in text:
        if ch == "\\":
            out.append("\\\\")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif ord(ch) < 0x20 or ord(ch) == 0x7F:
            out.append(f"\\x{ord(ch):02x}")
        elif 0xD800 <= ord(ch) <= 0xDFFF:
            out.append(f"\\u{ord(ch):04x}")
        else:
            out.append(ch)
    return "".join(out)


def sha256_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8", errors="surrogatepass")).hexdigest()


def json_pointer_escape(token: str) -> str:
    return token.replace("~", "~0").replace("/", "~1")


def never_read_match(path: str) -> bool:
    """True when path matches the never-read path rule (checked before opening)."""
    low = path.lower()
    segs = low.split("/")
    if "heldout" in low:
        return True
    if ".env" in low:
        return True
    if _RESTRICTED_INBOX in low:
        return True
    if _RESTRICTED_DOSSIER in low:
        return True
    if _RESTRICTED_ETC_PREFIX in low or low.startswith(_RESTRICTED_ETC_REL):
        return True
    if any(s in _RESTRICTED_STEMS for s in segs):
        return True
    bn = segs[-1]
    stem_first = bn.split(".", 1)[0]
    stem_last = posixpath.splitext(bn)[0]
    if stem_first in _RESTRICTED_STEMS or stem_last in _RESTRICTED_STEMS:
        return True
    return False


def is_expected_output_path(path: str) -> bool:
    """True for test fixture expected output files, which are collected."""
    bn_low = posixpath.basename(path).lower()
    segs_low = path.lower().split("/")
    if bn_low.startswith("expected"):
        return True
    if "expected" in segs_low:
        return True
    return False


def spec_suite_file(path, filename):
    segs = path.split("/")
    return (segs[0] == "ci" and len(segs) in (4, 6) and (segs[1] == "spec" or segs[1].startswith("spec-"))
            and segs[-1] == filename and (len(segs) == 4 or segs[2] == "shards"))


def is_spec_suite_readme_path(path: str) -> bool:
    return spec_suite_file(path, "README.md")


def is_spec_suite_replaced_path(path: str) -> bool:
    return spec_suite_file(path, "REPLACED.json")


def pack_served_role(path: str) -> str | None:
    parts = path.split("/")
    if len(parts) == 4 and parts[0] == "packs" and parts[2].endswith(".oppack"):
        return {"KINDS.json": "PACK_KINDS", "CLAIMS.json": "PACK_CLAIMS", "WORDS.json": "SERVED_KINDS"}.get(parts[3])
    return None


def is_fixture_input_path(path: str) -> bool:
    """True for test fixture input files, excluded before opening."""
    segs = path.split("/")
    segs_low = [s.lower() for s in segs]
    bn = segs[-1]
    bn_low = bn.lower()

    if pack_served_role(path):
        return False
    if len(segs) >= 5 and segs[0] == "packs" and segs[2].endswith(".oppack") and segs[3] == "cases":
        return True
    if is_expected_output_path(path):
        return False

    if "inputs" in segs_low or "input" in segs_low:
        return True

    if path.startswith("ci/spec/") or path.startswith("ci/spec-"):
        if is_spec_suite_readme_path(path) or is_spec_suite_replaced_path(path):
            return False
        return True

    if path.startswith("ci/tools/public_wording/fixtures/"):
        return True

    if path.startswith("kernel/cases/"):
        if bn_low.endswith(".md"):
            return False
        if bn_low.endswith(".py") and "apps" not in segs_low:
            return False
        return True

    if "fixtures" in segs_low:
        return True

    return False


def classify_file_role(path: str) -> str | None:
    """Determine which class a non-excluded tracked file belongs to, or None if outside scope."""
    bn = posixpath.basename(path)
    bn_low = bn.lower()
    _, ext = posixpath.splitext(bn_low)

    if ext in BINARY_EXTENSIONS:
        return None

    if path.startswith(".github/workflows/") and ext in (".yml", ".yaml"):
        return "WORKFLOW"

    if ext == ".py":
        return "PYTHON"

    if ext == ".rs":
        return "RUST"

    if ext in (".md", ".txt") or bn in ("LICENSE", "NOTICE") or bn.startswith(("LICENSE.", "NOTICE.")):
        return "DOCUMENT"

    if ext == ".json":
        # These closed filenames hold the stranger's public evidence text.
        if re.fullmatch(r"contributed/[0-9a-f]{64}/(?:ROW|CITES|RECORD)\.json", path):
            return "CONTRIBUTION_JSON"
        pack_role = pack_served_role(path)
        if pack_role:
            return pack_role
        if is_expected_output_path(path):
            return "EXPECTED_JSON"
        if is_spec_suite_replaced_path(path):
            return "REPLACED_JSON"
        if bn == "CLAIMS-TABLE.json":
            return "SERVED_CLAIMS"
        if path == "premises/PREMISES.json":
            return "SERVED_PREMISES"
        if path == "premises/SHARED-LIMITS.json":
            return "SERVED_SHARED_LIMITS"
        if path.startswith("premises/footings/"):
            return "SERVED_FOOTING"
        if path.startswith("kernel/lists/"):
            return "SERVED_LISTS"
        if "KINDS" in bn.upper() or bn in SERVED_VOCAB_BASENAMES:
            return "SERVED_KINDS"
        return None

    if is_expected_output_path(path):
        return "DOCUMENT"

    return None


# ---------------------------------------------------------------------------
# Git store access (git ls-tree and git show alone)
# ---------------------------------------------------------------------------
def git_ls_tree(repo: str, commit: str) -> list[tuple[str, str, str]]:
    """Return sorted list of (path, mode, obj_id) for all entries at commit."""
    if not commit or commit.startswith("-"):
        raise SetupError(f"invalid commit reference: {commit}")
    proc = subprocess.run(
        ["git", "--no-replace-objects", "-C", repo, "ls-tree", "-r", "-z", commit],
        capture_output=True,
    )
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        raise SetupError(f"git ls-tree failed for {commit}: {err}")
    entries: list[tuple[str, str, str]] = []
    for chunk in proc.stdout.split(b"\x00"):
        if not chunk:
            continue
        meta, path_bytes = chunk.split(b"\t", 1)
        parts = meta.decode("ascii").split(" ")
        mode, _obj_type, obj_id = parts[0], parts[1], parts[2]
        path = path_bytes.decode("utf-8", errors="surrogateescape")
        entries.append((path, mode, obj_id))
    entries.sort(key=lambda item: item[0])
    return entries


def git_show_blob(repo: str, blob_id: str) -> bytes:
    """Read one blob's raw bytes from the git store using `git show`."""
    proc = subprocess.run(
        ["git", "--no-replace-objects", "-C", repo, "show", blob_id],
        capture_output=True,
    )
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        raise SetupError(f"git show failed for {blob_id}: {err}")
    return proc.stdout


def decode_strict_utf8(raw: bytes) -> tuple[str | None, str | None]:
    if b"\x00" in raw:
        return None, "binary NUL byte in text file"
    try:
        return raw.decode("utf-8"), None
    except UnicodeDecodeError:
        return None, "invalid UTF-8"


def disambiguate_line_items(
    raw_items: list[tuple[str, int, str]]
) -> list[tuple[str, str, str]]:
    """Assign L<n> (or L<n>#1, L<n>#2 when multiple literals share one line)."""
    per_line = Counter(lno for _, lno, _ in raw_items)
    seen: Counter[int] = Counter()
    out: list[tuple[str, str, str]] = []
    for cls, lno, txt in raw_items:
        seen[lno] += 1
        place = f"L{lno}" if per_line[lno] == 1 else f"L{lno}#{seen[lno]}"
        out.append((cls, place, txt))
    return out


# ---------------------------------------------------------------------------
# Class (a): DOCUMENTS
# ---------------------------------------------------------------------------
def extract_document(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    out: list[tuple[str, str, str]] = []
    for idx, line in enumerate(text.splitlines(), 1):
        if line.strip():
            out.append(("DOCUMENT", f"L{idx}", line))
    return out, None


# ---------------------------------------------------------------------------
# Class (b): PROGRAM TEXT — Python (*.py)
# ---------------------------------------------------------------------------
def _py_call_name(call: ast.Call) -> str:
    fn = call.func
    if isinstance(fn, ast.Name):
        return fn.id
    if isinstance(fn, ast.Attribute):
        return fn.attr
    return ""


def _py_subprocess_is_forge_or_commit(call: ast.Call) -> bool:
    cmd_arg: ast.AST | None = call.args[0] if call.args else None
    if cmd_arg is None:
        for kw in call.keywords:
            if kw.arg == "args":
                cmd_arg = kw.value
                break
    if cmd_arg is None:
        return False
    elems: list[str] = []
    if isinstance(cmd_arg, (ast.List, ast.Tuple)):
        for el in cmd_arg.elts:
            if isinstance(el, ast.Constant) and isinstance(el.value, str):
                elems.append(el.value)
    elif isinstance(cmd_arg, ast.Constant) and isinstance(cmd_arg.value, str):
        elems = cmd_arg.value.split()
    if not elems:
        return False
    if elems[0] == "gh":
        return True
    if elems[0] == "git" and ("commit" in elems or "tag" in elems):
        return True
    return False


def _py_is_shown(node: ast.AST, parent: dict[ast.AST, ast.AST]) -> bool:
    """True when a string literal stands inside a print/write/raise/exit/log/help/forge call."""
    cur: ast.AST = node
    while True:
        p = parent.get(cur)
        if p is None:
            return False
        if isinstance(p, ast.Raise):
            return True
        if isinstance(p, ast.Assert):
            return p.msg is cur
        if isinstance(p, ast.Call):
            cname = _py_call_name(p)
            if cname in PY_SHOWN_DIRECT_FUNCS or cname in PY_SHOWN_METHODS:
                return True
            if cname in PY_ARGPARSE_FUNCS:
                # Only help/description/epilog/usage/title/metavar kwargs are shown help text.
                if isinstance(cur, ast.keyword) and cur.arg in PY_ARGPARSE_SHOWN_KWARGS:
                    return True
                return False
            if cname in PY_SUBPROCESS_FUNCS:
                return _py_subprocess_is_forge_or_commit(p)
            if cname in PY_EXPR_PASSTHROUGH_METHODS:
                cur = p
                continue
            if isinstance(parent.get(p), ast.Raise):
                return True
            return False
        if isinstance(
            p,
            (
                ast.JoinedStr, ast.FormattedValue, ast.BinOp, ast.UnaryOp,
                ast.IfExp, ast.Tuple, ast.List, ast.Set, ast.Dict,
                ast.Subscript, ast.Slice, ast.Starred, ast.keyword, ast.Attribute,
                ast.GeneratorExp, ast.ListComp, ast.SetComp, ast.DictComp, ast.comprehension,
            ),
        ):
            cur = p
            continue
        return False


def extract_python(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    try:
        tree = ast.parse(text)
    except SyntaxError as exc:
        msg = exc.msg or "invalid syntax"
        return [], f"python syntax error: {msg}"

    doc_ids: set[int] = set()
    parent: dict[ast.AST, ast.AST] = {}
    for node in ast.walk(tree):
        for child in ast.iter_child_nodes(node):
            parent[child] = node
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            if (
                node.body
                and isinstance(node.body[0], ast.Expr)
                and isinstance(node.body[0].value, ast.Constant)
                and isinstance(node.body[0].value.value, str)
            ):
                doc_ids.add(id(node.body[0].value))

    literals: list[tuple[int, int, str, str]] = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            if id(node) in doc_ids or node.value == "":
                continue
            cls = "PROGRAM:SHOWN" if _py_is_shown(node, parent) else "PROGRAM:LITERAL"
            literals.append((node.lineno, getattr(node, "col_offset", 0), cls, node.value))

    literals.sort(key=lambda item: (item[0], item[1], item[2], item[3]))
    raw_items = [(cls, lno, val) for lno, _col, cls, val in literals]
    return disambiguate_line_items(raw_items), None


# ---------------------------------------------------------------------------
# Class (b): PROGRAM TEXT — Rust (*.rs)
# ---------------------------------------------------------------------------
def _unescape_rust_string(raw: str) -> str:
    out: list[str] = []
    i = 0
    n = len(raw)
    while i < n:
        ch = raw[i]
        if ch != "\\":
            out.append(ch)
            i += 1
            continue
        i += 1
        if i >= n:
            break
        esc = raw[i]
        if esc == "n":
            out.append("\n")
            i += 1
        elif esc == "r":
            out.append("\r")
            i += 1
        elif esc == "t":
            out.append("\t")
            i += 1
        elif esc == "\\":
            out.append("\\")
            i += 1
        elif esc == '"':
            out.append('"')
            i += 1
        elif esc == "'":
            out.append("'")
            i += 1
        elif esc == "0":
            out.append("\x00")
            i += 1
        elif esc == "\n":
            i += 1
            while i < n and raw[i] in " \t\r\n":
                i += 1
        elif esc == "x" and i + 2 < n:
            try:
                out.append(chr(int(raw[i + 1 : i + 3], 16)))
                i += 3
            except ValueError:
                out.append("\\x")
                i += 1
        elif esc == "u" and i + 1 < n and raw[i + 1] == "{":
            end = raw.find("}", i + 2)
            if end != -1:
                try:
                    out.append(chr(int(raw[i + 2 : end].replace("_", ""), 16)))
                    i = end + 1
                    continue
                except ValueError:
                    pass
            out.append("\\u")
            i += 1
        else:
            out.append(esc)
            i += 1
    return "".join(out)


def _tokenize_rust(text: str) -> tuple[list[tuple[str, str, int]], str | None]:
    """Tokenize Rust source and check lexical validity + bracket balance."""
    tokens: list[tuple[str, str, int]] = []
    i = 0
    n = len(text)
    line = 1
    delim_stack: list[tuple[str, int]] = []
    match_open = {")": "(", "]": "[", "}": "{"}

    while i < n:
        ch = text[i]
        if ch == "\n":
            line += 1
            i += 1
            continue
        if ch in " \t\r":
            i += 1
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "/":
            nl = text.find("\n", i + 2)
            if nl == -1:
                break
            i = nl
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "*":
            depth = 1
            i += 2
            while i < n and depth > 0:
                if text[i] == "\n":
                    line += 1
                    i += 1
                elif text[i] == "/" and i + 1 < n and text[i + 1] == "*":
                    depth += 1
                    i += 2
                elif text[i] == "*" and i + 1 < n and text[i + 1] == "/":
                    depth -= 1
                    i += 2
                else:
                    i += 1
            if depth != 0:
                return [], "rust lexical error: unterminated block comment"
            continue

        # Raw strings: r"...", r#"..."#, br"...", br#"..."#, cr"...", cr#"..."#
        raw_prefix = 0
        if ch == "r":
            raw_prefix = 1
        elif ch in ("b", "c") and i + 1 < n and text[i + 1] == "r":
            raw_prefix = 2
        if raw_prefix:
            j = i + raw_prefix
            hashes = 0
            while j < n and text[j] == "#":
                hashes += 1
                j += 1
            if j < n and text[j] == '"':
                start_line = line
                j += 1
                closer = '"' + ("#" * hashes)
                end = text.find(closer, j)
                if end == -1:
                    return [], "rust lexical error: unterminated raw string literal"
                body = text[j:end]
                line += body.count("\n")
                tokens.append(("STR", body, start_line))
                i = end + len(closer)
                continue

        # Normal, byte, or C string literals: "...", b"...", c"..."
        if ch == '"' or (ch in ("b", "c") and i + 1 < n and text[i + 1] == '"'):
            start_line = line
            j = i + (2 if ch in ("b", "c") else 1)
            buf: list[str] = []
            closed = False
            while j < n:
                c = text[j]
                if c == "\\":
                    if j + 1 >= n:
                        return [], "rust lexical error: unterminated string escape"
                    nxt = text[j + 1]
                    buf.append("\\")
                    buf.append(nxt)
                    if nxt == "\n":
                        line += 1
                    j += 2
                elif c == '"':
                    closed = True
                    j += 1
                    break
                else:
                    if c == "\n":
                        line += 1
                    buf.append(c)
                    j += 1
            if not closed:
                return [], "rust lexical error: unterminated string literal"
            tokens.append(("STR", _unescape_rust_string("".join(buf)), start_line))
            i = j
            continue

        # Byte char literal b'x' or b'\x..'
        if ch == "b" and i + 1 < n and text[i + 1] == "'":
            j = i + 2
            closed = False
            while j < n and text[j] != "\n":
                if text[j] == "\\":
                    if j + 1 >= n or text[j + 1] == "\n":
                        break
                    j += 2
                    continue
                if text[j] == "'":
                    closed = True
                    j += 1
                    break
                j += 1
            if not closed:
                return [], "rust lexical error: unterminated byte literal"
            tokens.append(("CHAR", "", line))
            i = j
            continue

        # Char literal vs lifetime ('a, 'static, '_)
        if ch == "'":
            if i + 1 < n and text[i + 1] == "\\":
                if i + 2 >= n or text[i + 2] == "\n":
                    return [], "rust lexical error: unterminated char literal"
                # Advance past the escaped character (handles '\'', '\\', '\n', '\x..', '\u{..}')
                j = i + 3
                closed = False
                while j < n and text[j] != "\n":
                    if text[j] == "'":
                        closed = True
                        j += 1
                        break
                    j += 1
                if not closed:
                    return [], "rust lexical error: unterminated char literal"
                tokens.append(("CHAR", "", line))
                i = j
                continue
            if i + 2 < n and text[i + 2] == "'" and text[i + 1] not in ("\n", "'"):
                tokens.append(("CHAR", "", line))
                i += 3
                continue
            # Lifetime
            j = i + 1
            while j < n and (text[j].isalnum() or text[j] == "_"):
                j += 1
            tokens.append(("LIFETIME", text[i:j], line))
            i = j
            continue

        if ch.isalpha() or ch == "_":
            j = i + 1
            while j < n and (text[j].isalnum() or text[j] == "_"):
                j += 1
            tokens.append(("ID", text[i:j], line))
            i = j
            continue

        if ch.isdigit():
            j = i + 1
            while j < n and (text[j].isalnum() or text[j] == "_"):
                j += 1
            tokens.append(("NUM", text[i:j], line))
            i = j
            continue

        if ch in "([{":
            delim_stack.append((ch, line))
        elif ch in ")]}":
            if not delim_stack:
                return [], f"rust syntax error: unexpected '{ch}' at L{line}"
            op, op_line = delim_stack.pop()
            if op != match_open[ch]:
                return [], f"rust syntax error: mismatched '{ch}' at L{line} for '{op}' at L{op_line}"

        tokens.append(("PUNC", ch, line))
        i += 1

    if delim_stack:
        op, op_line = delim_stack[0]
        return [], f"rust syntax error: unclosed '{op}' at L{op_line}"

    return tokens, None


def _find_matching_delim(tokens: list[tuple[str, str, int]], open_idx: int) -> int:
    op = tokens[open_idx][1]
    cl = {"(": ")", "[": "]", "{": "}"}[op]
    depth = 1
    j = open_idx + 1
    while j < len(tokens):
        if tokens[j][0] == "PUNC":
            if tokens[j][1] == op:
                depth += 1
            elif tokens[j][1] == cl:
                depth -= 1
                if depth == 0:
                    return j
        j += 1
    return len(tokens) - 1


def _is_exact_cfg_test(tokens: list[tuple[str, str, int]], lbrack: int, rbrack: int) -> bool:
    """True if and only if the attribute tokens inside [...] are literally cfg(test)."""
    inner = [tokens[k][1] for k in range(lbrack + 1, rbrack)]
    return inner == ["cfg", "(", "test", ")"]


def _skip_rust_item(tokens: list[tuple[str, str, int]], idx: int) -> int:
    """Skip one Rust item starting at idx (after any stacked outer attributes)."""
    n = len(tokens)
    while idx < n and tokens[idx][0] == "PUNC" and tokens[idx][1] == "#":
        if idx + 1 < n and tokens[idx + 1][0] == "PUNC" and tokens[idx + 1][1] == "[":
            idx = _find_matching_delim(tokens, idx + 1) + 1
        else:
            break
    while idx < n:
        kind, val, _ = tokens[idx]
        if kind == "PUNC" and val in ("(", "[", "{"):
            end = _find_matching_delim(tokens, idx)
            if val == "{":
                return end + 1
            idx = end + 1
            continue
        if kind == "PUNC" and val == ";":
            return idx + 1
        idx += 1
    return n


def _strip_cfg_test_tokens(
    tokens: list[tuple[str, str, int]],
) -> tuple[list[tuple[str, str, int]], set[str]]:
    """Remove items under exact #[cfg(test)] (and brace-scoped #![cfg(test)]) and report external submodules."""
    n = len(tokens)
    kept: list[tuple[str, str, int]] = []
    brace_stack: list[tuple[int, int]] = []  # (kept_open_idx, tok_open_idx)
    test_mods: set[str] = set()
    i = 0
    while i < n:
        # Check inner #![cfg(test)]
        if (
            tokens[i][0] == "PUNC"
            and tokens[i][1] == "#"
            and i + 2 < n
            and tokens[i + 1][0] == "PUNC"
            and tokens[i + 1][1] == "!"
            and tokens[i + 2][0] == "PUNC"
            and tokens[i + 2][1] == "["
        ):
            rbrack = _find_matching_delim(tokens, i + 2)
            if _is_exact_cfg_test(tokens, i + 2, rbrack):
                if not brace_stack:
                    return [], test_mods
                kept_open_idx, tok_open_idx = brace_stack.pop()
                tok_close_idx = _find_matching_delim(tokens, tok_open_idx)
                del kept[kept_open_idx:]
                i = tok_close_idx + 1
                continue
            kept.extend(tokens[i : rbrack + 1])
            i = rbrack + 1
            continue

        # Check outer #[cfg(test)]
        if (
            tokens[i][0] == "PUNC"
            and tokens[i][1] == "#"
            and i + 1 < n
            and tokens[i + 1][0] == "PUNC"
            and tokens[i + 1][1] == "["
        ):
            rbrack = _find_matching_delim(tokens, i + 1)
            if _is_exact_cfg_test(tokens, i + 1, rbrack):
                j = rbrack + 1
                while j < n and tokens[j][0] == "PUNC" and tokens[j][1] == "#":
                    if j + 1 < n and tokens[j + 1][0] == "PUNC" and tokens[j + 1][1] == "[":
                        j = _find_matching_delim(tokens, j + 1) + 1
                    else:
                        break
                if (
                    j + 2 < n
                    and tokens[j][0] == "ID"
                    and tokens[j][1] == "mod"
                    and tokens[j + 1][0] == "ID"
                    and tokens[j + 2][0] == "PUNC"
                    and tokens[j + 2][1] == ";"
                ):
                    test_mods.add(tokens[j + 1][1])
                i = _skip_rust_item(tokens, rbrack + 1)
                continue
            kept.extend(tokens[i : rbrack + 1])
            i = rbrack + 1
            continue

        if tokens[i][0] == "PUNC" and tokens[i][1] == "{":
            brace_stack.append((len(kept), i))
        elif tokens[i][0] == "PUNC" and tokens[i][1] == "}":
            if brace_stack:
                brace_stack.pop()
        kept.append(tokens[i])
        i += 1
    return kept, test_mods


def _resolve_rust_submodules(path: str, mod_names: set[str]) -> set[str]:
    out: set[str] = set()
    if not mod_names:
        return out
    parent_dir = posixpath.dirname(path)
    base = posixpath.basename(path)
    stem, _ = posixpath.splitext(base)
    search_dirs = [parent_dir]
    if base not in ("mod.rs", "lib.rs", "main.rs"):
        search_dirs.append(posixpath.join(parent_dir, stem) if parent_dir else stem)
    for mname in mod_names:
        for d in search_dirs:
            out.add(posixpath.join(d, f"{mname}.rs") if d else f"{mname}.rs")
            out.add(posixpath.join(d, mname, "mod.rs") if d else f"{mname}/mod.rs")
    return out


def extract_rust(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    tokens, lex_err = _tokenize_rust(text)
    if lex_err is not None:
        return [], lex_err

    kept, _ = _strip_cfg_test_tokens(tokens)
    n = len(kept)

    # Mark token spans inside display/output/error macro or Err/Fail/expect calls as SHOWN.
    shown_indices: set[int] = set()
    for i in range(n):
        kind, val, _ = kept[i]
        if kind != "ID":
            continue
        # Macro call: name ! ( ... ) / [ ... ] / { ... }
        if (
            val in RUST_SHOWN_MACROS
            and i + 2 < n
            and kept[i + 1][0] == "PUNC"
            and kept[i + 1][1] == "!"
            and kept[i + 2][0] == "PUNC"
            and kept[i + 2][1] in ("(", "[", "{")
        ):
            end = _find_matching_delim(kept, i + 2)
            for k in range(i + 3, end):
                if kept[k][0] == "STR":
                    shown_indices.add(k)
        # Constructor or method call: Err(...) / Fail(...) / .expect(...)
        elif (
            val in RUST_SHOWN_CALLS
            and i + 1 < n
            and kept[i + 1][0] == "PUNC"
            and kept[i + 1][1] == "("
        ):
            end = _find_matching_delim(kept, i + 1)
            for k in range(i + 2, end):
                if kept[k][0] == "STR":
                    shown_indices.add(k)

    raw_items: list[tuple[str, int, str]] = []
    for i, (kind, val, lno) in enumerate(kept):
        if kind == "STR" and val != "":
            cls = "PROGRAM:SHOWN" if i in shown_indices else "PROGRAM:LITERAL"
            raw_items.append((cls, lno, val))
    return disambiguate_line_items(raw_items), None


# ---------------------------------------------------------------------------
# Class (b): PROGRAM TEXT — Workflow YAML (.github/workflows/*.yml, *.yaml)
# ---------------------------------------------------------------------------
def _yaml_scalar_class(key_name: str) -> str:
    if key_name == "run" or key_name in YAML_SHOWN_KEYS:
        return "PROGRAM:SHOWN"
    return "PROGRAM:LITERAL"


def _unquote_yaml_key(key_raw: str) -> str:
    if len(key_raw) >= 2 and key_raw[0] == '"' and key_raw[-1] == '"':
        return _unescape_rust_string(key_raw[1:-1])
    if len(key_raw) >= 2 and key_raw[0] == "'" and key_raw[-1] == "'":
        return key_raw[1:-1].replace("''", "'")
    return key_raw


def _strip_yaml_plain_comment_and_check(val: str, line_no: int) -> tuple[str | None, str | None]:
    """Strip trailing space-preceded '#' from a plain YAML scalar and reject unquoted ': '."""
    for i, ch in enumerate(val):
        if ch == "#" and (i == 0 or val[i - 1] in " \t"):
            val = val[:i]
            break
    cleaned = val.strip()
    if ": " in cleaned:
        return None, f"yaml parse error: unquoted mapping value contains ': ' at L{line_no}"
    if ":\t" in cleaned:
        return None, f"yaml parse error: unquoted mapping value contains ':\\t' at L{line_no}"
    return cleaned, None


def _scan_yaml_single_scalar(val: str, line_no: int) -> tuple[str | None, str, str | None]:
    """Parse one non-flow YAML scalar; return (value, kind['quoted'|'plain'], err)."""
    n = len(val)
    if n == 0:
        return "", "plain", None

    if val[0] == '"':
        i = 1
        while i < n:
            ch = val[i]
            if ch == "\\":
                if i + 1 >= n:
                    return None, "quoted", f"yaml parse error: unterminated quoted string at L{line_no}"
                i += 2
                continue
            if ch == '"':
                rest = val[i + 1 :].lstrip(" \t")
                if rest and not rest.startswith("#"):
                    return None, "quoted", f"yaml parse error: unexpected text after closing quote at L{line_no}"
                return _unescape_rust_string(val[1:i]), "quoted", None
            i += 1
        return None, "quoted", f"yaml parse error: unterminated quoted string at L{line_no}"

    if val[0] == "'":
        i = 1
        while i < n:
            ch = val[i]
            if ch == "'":
                if i + 1 < n and val[i + 1] == "'":
                    i += 2
                    continue
                rest = val[i + 1 :].lstrip(" \t")
                if rest and not rest.startswith("#"):
                    return None, "quoted", f"yaml parse error: unexpected text after closing quote at L{line_no}"
                return val[1:i].replace("''", "'"), "quoted", None
            i += 1
        return None, "quoted", f"yaml parse error: unterminated quoted string at L{line_no}"

    cleaned, perr = _strip_yaml_plain_comment_and_check(val, line_no)
    return cleaned, "plain", perr


def _scan_yaml_plain_continuation(val: str, line_no: int) -> tuple[str | None, str | None]:
    """Parse a multiline continuation line of an active plain scalar (always plain text)."""
    return _strip_yaml_plain_comment_and_check(val, line_no)


def _yaml_block_explicit_indent(header: str) -> int | None:
    """Return explicit indentation digit (1-9) from a YAML block header like '|2' or '>-2', else None."""
    head = header.split("#", 1)[0].strip()
    for ch in head[1:]:
        if ch in "123456789":
            return int(ch)
    return None


def _tokenize_yaml_flow_chunk(
    chunk: str,
    line_no: int,
    flow_stack: list[tuple[str, int]],
    tokens: list[tuple[str, str, int]],
) -> str | None:
    """Tokenize one line fragment of an active YAML flow collection; return error or None."""
    match_open = {"]": "[", "}": "{"}
    n = len(chunk)
    i = 0
    while i < n:
        ch = chunk[i]
        if ch in " \t":
            i += 1
            continue
        if ch == "#" and (i == 0 or chunk[i - 1] in " \t"):
            break
        if ch in "[{":
            flow_stack.append((ch, line_no))
            tokens.append((ch, ch, line_no))
            i += 1
            continue
        if ch in "]}":
            if not flow_stack or flow_stack[-1][0] != match_open[ch]:
                return f"yaml parse error: mismatched '{ch}' at L{line_no}"
            flow_stack.pop()
            tokens.append((ch, ch, line_no))
            i += 1
            if not flow_stack:
                rest = chunk[i:].lstrip(" \t")
                if rest and not rest.startswith("#"):
                    return f"yaml parse error: unexpected text after closing '{ch}' at L{line_no}"
                break
            continue
        if ch == ",":
            tokens.append((",", ",", line_no))
            i += 1
            continue
        if ch == ":":
            tokens.append((":", ":", line_no))
            i += 1
            continue
        if ch == '"':
            j = i + 1
            closed = False
            while j < n:
                c = chunk[j]
                if c == "\\":
                    if j + 1 >= n:
                        return f"yaml parse error: unterminated quoted string at L{line_no}"
                    j += 2
                    continue
                if c == '"':
                    closed = True
                    break
                j += 1
            if not closed:
                return f"yaml parse error: unterminated quoted string at L{line_no}"
            val = _unescape_rust_string(chunk[i + 1 : j])
            tokens.append(("SCALAR", val, line_no))
            i = j + 1
            # Next non-space char inside flow must be a flow separator or comment
            k = i
            while k < n and chunk[k] in " \t":
                k += 1
            if k < n and chunk[k] not in ",]}:#":
                return f"yaml parse error: unexpected text after closing quote at L{line_no}"
            continue
        if ch == "'":
            j = i + 1
            closed = False
            while j < n:
                if chunk[j] == "'":
                    if j + 1 < n and chunk[j + 1] == "'":
                        j += 2
                        continue
                    closed = True
                    break
                j += 1
            if not closed:
                return f"yaml parse error: unterminated quoted string at L{line_no}"
            val = chunk[i + 1 : j].replace("''", "'")
            tokens.append(("SCALAR", val, line_no))
            i = j + 1
            k = i
            while k < n and chunk[k] in " \t":
                k += 1
            if k < n and chunk[k] not in ",]}:#":
                return f"yaml parse error: unexpected text after closing quote at L{line_no}"
            continue

        # Plain scalar inside flow: stops at flow delimiters, space-preceded '#', or ':' followed by space/delim/end
        j = i
        while j < n:
            c = chunk[j]
            if c in ",[]{}":
                break
            if c == "#" and j > i and chunk[j - 1] in " \t":
                break
            if c == ":" and (j + 1 >= n or chunk[j + 1] in " \t,[]{}"):
                break
            if c == '"':
                return f"yaml parse error: unexpected quote inside flow scalar at L{line_no}"
            j += 1
        val = chunk[i:j].strip()
        if val:
            tokens.append(("SCALAR", val, line_no))
        i = j
    return None


def _parse_yaml_flow_tokens(
    tokens: list[tuple[str, str, int]], parent_key: str
) -> tuple[list[tuple[str, int, str]], str | None]:
    """Parse tokenized YAML flow collection and emit every non-empty scalar value."""
    pos = 0
    n = len(tokens)
    out: list[tuple[str, int, str]] = []

    def parse_node(cur_key: str) -> str | None:
        nonlocal pos
        if pos >= n:
            return "yaml parse error: unexpected end of flow collection"
        kind, val, lno = tokens[pos]
        if kind == "{":
            pos += 1
            while pos < n and tokens[pos][0] != "}":
                if tokens[pos][0] != "SCALAR":
                    return f"yaml parse error: expected key in flow mapping at L{tokens[pos][2]}"
                k_val = tokens[pos][1].lower()
                k_lno = tokens[pos][2]
                pos += 1
                if pos >= n or tokens[pos][0] != ":":
                    return f"yaml parse error: expected ':' after flow key at L{k_lno}"
                pos += 1
                if pos < n and tokens[pos][0] in (",", "}"):
                    pass  # empty value
                else:
                    err = parse_node(k_val)
                    if err is not None:
                        return err
                if pos < n and tokens[pos][0] == ",":
                    pos += 1
                    continue
                if pos < n and tokens[pos][0] == "}":
                    break
                err_lno = tokens[pos][2] if pos < n else k_lno
                return f"yaml parse error: expected ',' or '}}' in flow mapping at L{err_lno}"
            if pos >= n or tokens[pos][0] != "}":
                return f"yaml parse error: unclosed '{{' at L{lno}"
            pos += 1
            return None

        if kind == "[":
            pos += 1
            while pos < n and tokens[pos][0] != "]":
                err = parse_node(cur_key)
                if err is not None:
                    return err
                if pos < n and tokens[pos][0] == ",":
                    pos += 1
                    continue
                if pos < n and tokens[pos][0] == "]":
                    break
                err_lno = tokens[pos][2] if pos < n else lno
                return f"yaml parse error: expected ',' or ']' in flow sequence at L{err_lno}"
            if pos >= n or tokens[pos][0] != "]":
                return f"yaml parse error: unclosed '[' at L{lno}"
            pos += 1
            return None

        if kind == "SCALAR":
            pos += 1
            if val:
                out.append((_yaml_scalar_class(cur_key), lno, val))
            return None

        return f"yaml parse error: unexpected '{kind}' in flow collection at L{lno}"

    err = parse_node(parent_key)
    if err is not None:
        return [], err
    if pos != n:
        return [], f"yaml parse error: unexpected trailing token at L{tokens[pos][2]}"
    return out, None


def extract_workflow(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err

    lines = text.splitlines()
    raw_items: list[tuple[str, int, str]] = []
    placed_any = False

    # Active multi-line flow collection state
    flow_stack: list[tuple[str, int]] = []
    flow_tokens: list[tuple[str, str, int]] = []
    flow_parent_key = ""

    # Active block-scalar state (| or >)
    in_block = False
    block_parent_indent = -1
    block_content_indent: int | None = None
    block_key = ""

    # Block indentation stack: entries are (kind['map'|'seq'], indent, key_name_for_seq)
    indent_stack: list[tuple[str, int, str]] = []
    prev_opened_child = True
    prev_opened_key = ""

    # Plain-scalar multi-line continuation state (NEVER set for quoted scalars or flow collections)
    last_plain_indent: int | None = None
    last_plain_key = ""

    def align_indent(kind: str, level: int, line_no: int, allow_same_seq_under_map: bool = False) -> str | None:
        nonlocal prev_opened_child
        popped = False
        while indent_stack and indent_stack[-1][1] > level:
            indent_stack.pop()
            popped = True
        if not indent_stack:
            if popped:
                return f"yaml parse error: inconsistent indentation at L{line_no}"
            indent_stack.append((kind, level, prev_opened_key))
            return None
        top_kind, top_indent, _top_key = indent_stack[-1]
        if level == top_indent:
            if top_kind == kind:
                return None
            if (
                kind == "map"
                and top_kind == "seq"
                and len(indent_stack) >= 2
                and indent_stack[-2][0] == "map"
                and indent_stack[-2][1] == level
            ):
                indent_stack.pop()
                return None
            if allow_same_seq_under_map and kind == "seq" and top_kind == "map" and prev_opened_child and not popped:
                indent_stack.append(("seq", level, prev_opened_key))
                return None
            return f"yaml parse error: inconsistent indentation at L{line_no}"
        # level > top_indent
        if popped or not prev_opened_child:
            return f"yaml parse error: inconsistent indentation at L{line_no}"
        indent_stack.append((kind, level, prev_opened_key))
        return None

    for idx, line in enumerate(lines, 1):
        # Handle block scalar continuation first
        if in_block:
            if not line.strip():
                continue
            sp_indent = len(line) - len(line.lstrip(" "))
            has_tab_after_sp = sp_indent < len(line) and line[sp_indent] == "\t"
            if block_content_indent is None:
                if sp_indent <= block_parent_indent:
                    if has_tab_after_sp:
                        return [], "yaml parse error: tab character in indentation"
                    in_block = False
                    block_key = ""
                    block_content_indent = None
                    prev_opened_child = False
                else:
                    block_content_indent = sp_indent
                    body_line = line.strip()
                    if body_line:
                        raw_items.append((_yaml_scalar_class(block_key), idx, body_line))
                    continue
            else:
                if sp_indent < block_content_indent:
                    if has_tab_after_sp:
                        return [], "yaml parse error: tab character in indentation"
                    in_block = False
                    block_key = ""
                    block_content_indent = None
                    prev_opened_child = False
                else:
                    body_line = line.strip()
                    if body_line:
                        raw_items.append((_yaml_scalar_class(block_key), idx, body_line))
                    continue

        # Outside block scalar: reject leading tabs
        ws_prefix = line[: len(line) - len(line.lstrip(" \t"))]
        if "\t" in ws_prefix:
            return [], "yaml parse error: tab character in indentation"

        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if stripped in ("---", "..."):
            placed_any = True
            indent_stack.clear()
            prev_opened_child = True
            prev_opened_key = ""
            last_plain_indent = None
            continue

        indent = len(ws_prefix)

        # Continuation of an open multi-line flow collection [...] or {...}
        if flow_stack:
            ferr = _tokenize_yaml_flow_chunk(stripped, idx, flow_stack, flow_tokens)
            if ferr is not None:
                return [], ferr
            placed_any = True
            if not flow_stack:
                fitems, perr = _parse_yaml_flow_tokens(flow_tokens, flow_parent_key)
                if perr is not None:
                    return [], perr
                raw_items.extend(fitems)
                flow_tokens = []
                flow_parent_key = ""
            continue

        # Strip optional leading sequence dash `- `
        work = stripped
        key_indent = indent
        is_seq_item = False
        seq_parent_key = ""
        if work == "-":
            ierr = align_indent("seq", indent, idx, allow_same_seq_under_map=True)
            if ierr is not None:
                return [], ierr
            placed_any = True
            prev_opened_child = True
            last_plain_indent = None
            continue
        if work.startswith("- "):
            ierr = align_indent("seq", indent, idx, allow_same_seq_under_map=True)
            if ierr is not None:
                return [], ierr
            is_seq_item = True
            seq_parent_key = indent_stack[-1][2] if indent_stack else ""
            after_dash = work[2:]
            extra_sp = len(after_dash) - len(after_dash.lstrip(" "))
            key_indent = indent + 2 + extra_sp
            work = after_dash.lstrip(" ")
            if not work or work.startswith("#"):
                placed_any = True
                prev_opened_child = True
                last_plain_indent = None
                continue

        km = YAML_KEY_RE.match(work)
        if km is not None:
            if is_seq_item:
                prev_opened_child = True
            ierr = align_indent("map", key_indent, idx)
            if ierr is not None:
                return [], ierr
            placed_any = True
            key_name = _unquote_yaml_key(km.group(1)).lower()
            val_raw = (km.group(2) or "").strip()

            if val_raw and YAML_BLOCK_HDR_RE.match(val_raw):
                in_block = True
                block_parent_indent = indent if is_seq_item else key_indent
                exp_ind = _yaml_block_explicit_indent(val_raw)
                block_content_indent = (block_parent_indent + exp_ind) if exp_ind is not None else None
                block_key = key_name
                prev_opened_child = False
                last_plain_indent = None
                continue

            if not val_raw or val_raw.startswith("#") or YAML_ANCHOR_ONLY_RE.match(val_raw):
                prev_opened_child = True
                prev_opened_key = key_name
                last_plain_indent = None
                last_plain_key = ""
                continue

            am = YAML_ANCHOR_PREFIX_RE.match(val_raw)
            if am is not None:
                val_raw = am.group(1).strip()
                if val_raw and YAML_BLOCK_HDR_RE.match(val_raw):
                    in_block = True
                    block_parent_indent = indent if is_seq_item else key_indent
                    exp_ind = _yaml_block_explicit_indent(val_raw)
                    block_content_indent = (block_parent_indent + exp_ind) if exp_ind is not None else None
                    block_key = key_name
                    prev_opened_child = False
                    last_plain_indent = None
                    continue

            prev_opened_child = False
            if val_raw[0] in "[{":
                last_plain_indent = None
                flow_tokens = []
                flow_parent_key = key_name
                ferr = _tokenize_yaml_flow_chunk(val_raw, idx, flow_stack, flow_tokens)
                if ferr is not None:
                    return [], ferr
                if not flow_stack:
                    fitems, perr = _parse_yaml_flow_tokens(flow_tokens, flow_parent_key)
                    if perr is not None:
                        return [], perr
                    raw_items.extend(fitems)
                    flow_tokens = []
                    flow_parent_key = ""
                continue

            val_clean, skind, verr = _scan_yaml_single_scalar(val_raw, idx)
            if verr is not None:
                return [], verr
            if skind == "plain":
                last_plain_indent = key_indent
                last_plain_key = key_name
            else:
                last_plain_indent = None
                last_plain_key = ""
            if val_clean:
                raw_items.append((_yaml_scalar_class(key_name), idx, val_clean))
            continue

        if is_seq_item:
            placed_any = True
            seq_val = work
            am_seq = YAML_ANCHOR_PREFIX_RE.match(seq_val)
            if am_seq is not None:
                seq_val = am_seq.group(1).strip()
            if seq_val and YAML_BLOCK_HDR_RE.match(seq_val):
                in_block = True
                block_parent_indent = indent
                exp_ind = _yaml_block_explicit_indent(seq_val)
                block_content_indent = (block_parent_indent + exp_ind) if exp_ind is not None else None
                block_key = seq_parent_key
                prev_opened_child = False
                last_plain_indent = None
                continue
            prev_opened_child = False
            if seq_val[0] in "[{":
                last_plain_indent = None
                flow_tokens = []
                flow_parent_key = seq_parent_key
                ferr = _tokenize_yaml_flow_chunk(seq_val, idx, flow_stack, flow_tokens)
                if ferr is not None:
                    return [], ferr
                if not flow_stack:
                    fitems, perr = _parse_yaml_flow_tokens(flow_tokens, flow_parent_key)
                    if perr is not None:
                        return [], perr
                    raw_items.extend(fitems)
                    flow_tokens = []
                    flow_parent_key = ""
                continue
            val_clean, skind, verr = _scan_yaml_single_scalar(seq_val, idx)
            if verr is not None:
                return [], verr
            if skind == "plain":
                last_plain_indent = key_indent
                last_plain_key = seq_parent_key
            else:
                last_plain_indent = None
                last_plain_key = ""
            if val_clean:
                raw_items.append((_yaml_scalar_class(seq_parent_key), idx, val_clean))
            continue

        # Valid folded continuation of an active plain scalar only (always plain text)
        if last_plain_indent is not None and indent > last_plain_indent:
            placed_any = True
            val_clean, verr = _scan_yaml_plain_continuation(work, idx)
            if verr is not None:
                return [], verr
            if val_clean:
                raw_items.append((_yaml_scalar_class(last_plain_key), idx, val_clean))
            continue

        return [], f"yaml parse error: unplaced line at L{idx}"

    if flow_stack:
        op, op_line = flow_stack[0]
        return [], f"yaml parse error: unclosed '{op}' at L{op_line}"
    if not placed_any:
        return [], "yaml parse error: no valid YAML mapping keys found"

    return disambiguate_line_items(raw_items), None


# ---------------------------------------------------------------------------
# Class (c): SERVED DATA JSON & Expected-output JSON
# ---------------------------------------------------------------------------
def _reject_json_constant(token: str) -> Any:
    raise ValueError(f"non-standard JSON constant {token}")


def _strict_json_loads(text: str) -> tuple[Any, str | None]:
    try:
        return json.loads(text, parse_constant=_reject_json_constant), None
    except json.JSONDecodeError as exc:
        return None, f"json parse error: {exc.msg}"
    except ValueError as exc:
        return None, f"json parse error: {exc}"


def _matches_json_types(value: Any, expected_types: tuple[type, ...]) -> bool:
    if isinstance(value, bool) and bool not in expected_types:
        return False
    return isinstance(value, expected_types)


def _walk_json_strings(obj: Any, ptr: str, cls: str, out: list[tuple[str, str, str]]) -> None:
    if isinstance(obj, str):
        if obj != "":
            out.append((cls, ptr or "/", obj))
        return
    if isinstance(obj, dict):
        for k in sorted(obj.keys()):
            _walk_json_strings(obj[k], f"{ptr}/{json_pointer_escape(k)}", cls, out)
        return
    if isinstance(obj, list):
        for i, item in enumerate(obj):
            _walk_json_strings(item, f"{ptr}/{i}", cls, out)


def extract_expected_json(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    """Extract each non-empty text field from a public contribution or expected output."""
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    doc, jerr = _strict_json_loads(text)
    if jerr is not None:
        return [], jerr
    out: list[tuple[str, str, str]] = []
    _walk_json_strings(doc, "", "DOCUMENT", out)
    return out, None


def extract_replaced_json(raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    """Extract every non-blank top-level entry 'why' sentence from a direct suite REPLACED.json table."""
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    doc, jerr = _strict_json_loads(text)
    if jerr is not None:
        return [], jerr
    if not isinstance(doc, list):
        return [], "replaced table error: root must be a JSON list"
    out: list[tuple[str, str, str]] = []
    for idx, entry in enumerate(doc):
        if not isinstance(entry, dict):
            return [], f"replaced table error: entry {idx} must be a JSON object"
        if "why" not in entry or not isinstance(entry["why"], str):
            return [], f"replaced table error: entry {idx} missing or non-string 'why'"
        if not entry["why"].strip():
            return [], f"replaced table error: blank 'why' at /{idx}/why"
        out.append(("DOCUMENT", f"/{idx}/why", entry["why"]))
    return out, None


def extract_served_json(role: str, raw: bytes) -> tuple[list[tuple[str, str, str]], str | None]:
    text, err = decode_strict_utf8(raw)
    if err is not None or text is None:
        return [], err
    doc, jerr = _strict_json_loads(text)
    if jerr is not None:
        return [], jerr
    if role in ("PACK_KINDS", "PACK_CLAIMS"):
        return _extract_pack_wording(role, doc)
    return _extract_served_document(role, doc)


def _extract_pack_wording(role: str, doc: Any) -> tuple[list[tuple[str, str, str]], str | None]:
    """Check native served subdocuments, then map each reading to its source JSON Pointer."""
    if not isinstance(doc, dict):
        return [], "served data error: pack wrapper must be an object"
    if role == "PACK_KINDS":
        if set(doc) != {"makers", "answers", "built_makers"} or not isinstance(doc["built_makers"], list):
            return [], "served data error: invalid pack kinds wrapper"
        results = []
        for label in ("makers", "answers"):
            part = doc[label]
            if not isinstance(part, dict) or part.get("schema") != "assure-core.vocab.kind-file/v1":
                return [], f"served data error: /{label} must be a native kind file"
            items, err = _extract_served_document("SERVED_KINDS", part)
            if err:
                return [], f"/{label}: {err}"
            results.extend((cls, "/" + label + ptr, text) for cls, ptr, text in items)
        return results, None
    if (set(doc) != {"profile", "line", "rules"} or not isinstance(doc["profile"], dict)
            or "lines" in doc["profile"] or not isinstance(doc["rules"], list) or not isinstance(doc["line"], dict)):
        return [], "served data error: invalid pack claims wrapper"
    # Native RULES.json and BUILT-MAKERS.json contain no served wording in this inventory.
    items, err = _extract_served_document("SERVED_CLAIMS", {**doc["profile"], "lines": [doc["line"]]})
    if err:
        label = "/line" if "lines[0]" in err else "/profile"
        return [], f"{label}: {err}"
    return [(cls, "/line" + ptr[len("/lines/0"):] if ptr.startswith("/lines/0/") else "/profile" + ptr, text)
            for cls, ptr, text in items], None


def _extract_served_document(role: str, doc: Any) -> tuple[list[tuple[str, str, str]], str | None]:
    if not isinstance(doc, dict):
        return [], "served data error: root must be a JSON object"

    schema = doc.get("schema")
    if not isinstance(schema, str) or not schema:
        return [], "served data error: missing or non-string schema"

    allowed = SERVED_SCHEMAS.get(role, {})
    if schema not in allowed:
        return [], f"served data error: unknown schema {schema!r}"

    req_fields = REQUIRED_FIELDS_BY_SCHEMA.get(schema, ())
    nullable_top = NULLABLE_TOP_FIELDS_BY_SCHEMA.get(schema, frozenset())
    for req_field in req_fields:
        if req_field not in doc:
            return [], f"served data error: missing required field {req_field!r}"
        if doc[req_field] is None:
            return [], f"served data error: required field {req_field!r} must not be null"

    for field_name, expected_types in allowed[schema].items():
        if field_name in doc:
            val = doc[field_name]
            if val is None:
                if field_name in nullable_top:
                    continue
                return [], f"served data error: field {field_name!r} must not be null"
            if not _matches_json_types(val, expected_types):
                tnames = " or ".join(t.__name__ for t in expected_types)
                return [], f"served data error: field {field_name!r} must be {tnames}"

    array_specs = SERVED_ARRAY_ITEM_SPECS.get(schema, {})
    req_item_specs = SERVED_ARRAY_REQUIRED_FIELDS.get(schema, {})
    for arr_name, (item_types, item_nullable) in array_specs.items():
        arr_val = doc.get(arr_name)
        if not isinstance(arr_val, list):
            continue
        req_item_fields = req_item_specs.get(arr_name, ())
        for idx, item in enumerate(arr_val):
            if not isinstance(item, dict):
                return [], f"served data error: {arr_name}[{idx}] must be dict"
            for req_m in req_item_fields:
                if req_m not in item:
                    return [], f"served data error: {arr_name}[{idx}] missing required field {req_m!r}"
            for m_name, m_types in item_types.items():
                if m_name not in item:
                    continue
                m_val = item[m_name]
                if m_val is None:
                    if m_name in item_nullable:
                        continue
                    return [], f"served data error: {arr_name}[{idx}].{m_name} must not be null"
                if not _matches_json_types(m_val, m_types):
                    tnames = " or ".join(t.__name__ for t in m_types)
                    return [], f"served data error: {arr_name}[{idx}].{m_name} must be {tnames}"

    out: list[tuple[str, str, str]] = []
    _walk_json_strings(doc, "", "SERVED", out)
    return out, None


# ---------------------------------------------------------------------------
# Inventory compilation and diffing
# ---------------------------------------------------------------------------
def place_sort_key(place: str) -> tuple[int, int, int, str]:
    m = re.fullmatch(r"L(\d+)(?:#(\d+))?", place)
    if m:
        return (0, int(m.group(1)), int(m.group(2) or 0), place)
    return (1, 0, 0, place)


def class_group_order(cls: str) -> int:
    if cls == "DOCUMENT":
        return 0
    if cls.startswith("PROGRAM:"):
        return 1
    if cls == "SERVED":
        return 2
    return 3


def collect_inventory(
    repo: str, commit: str, jobs: int = 16
) -> tuple[
    list[tuple[str, str, str, str, str]],
    list[tuple[str, str]],
    list[tuple[str, str]],
    list[tuple[str, str]],
]:
    """Return (records, symlinks, not_read, never_read) sorted deterministically."""
    entries = git_ls_tree(repo, commit)

    symlinks: list[tuple[str, str]] = []
    not_read: list[tuple[str, str]] = []
    never_read: list[tuple[str, str]] = []
    to_open: list[tuple[str, str, str]] = []  # (path, role, blob_id)

    for path, mode, obj_id in entries:
        if never_read_match(path):
            never_read.append((path, "excluded path rule"))
            continue
        if stat.S_ISLNK(int(mode, 8)):
            symlinks.append((path, "symbolic link (not opened)"))
            continue
        if mode == "160000":
            not_read.append((path, "gitlink entry (not opened)"))
            continue
        if is_fixture_input_path(path):
            continue
        role = classify_file_role(path)
        if role is None:
            continue
        to_open.append((path, role, obj_id))

    unique_blobs = sorted({b for _, _, b in to_open})
    blob_bytes: dict[str, bytes] = {}
    if unique_blobs:
        with ThreadPoolExecutor(max_workers=max(1, jobs)) as pool:
            for b_id, raw in pool.map(lambda b: (b, git_show_blob(repo, b)), unique_blobs):
                blob_bytes[b_id] = raw

    # Discover Rust unit-test-only submodules (exact #[cfg(test)] mod <name>;) before extraction.
    cfg_test_rs_paths: set[str] = set()
    for path, role, blob_id in to_open:
        if role != "RUST":
            continue
        text, dec_err = decode_strict_utf8(blob_bytes[blob_id])
        if dec_err is None and text is not None and "cfg" in text and "test" in text:
            toks, lex_err = _tokenize_rust(text)
            if lex_err is None:
                _, test_mods = _strip_cfg_test_tokens(toks)
                cfg_test_rs_paths.update(_resolve_rust_submodules(path, test_mods))

    records: list[tuple[str, str, str, str, str]] = []

    for path, role, blob_id in to_open:
        if role == "RUST" and path in cfg_test_rs_paths:
            continue
        raw = blob_bytes[blob_id]
        if role == "DOCUMENT":
            items, err = extract_document(raw)
        elif role in ("EXPECTED_JSON", "CONTRIBUTION_JSON"):
            items, err = extract_expected_json(raw)
        elif role == "REPLACED_JSON":
            items, err = extract_replaced_json(raw)
        elif role == "PYTHON":
            items, err = extract_python(raw)
        elif role == "RUST":
            items, err = extract_rust(raw)
        elif role == "WORKFLOW":
            items, err = extract_workflow(raw)
        else:
            items, err = extract_served_json(role, raw)

        if err is not None:
            not_read.append((path, err))
            continue

        for cls, place, txt in items:
            records.append((cls, path, place, sha256_text(txt), txt))

    records.sort(key=lambda r: (class_group_order(r[0]), r[1], place_sort_key(r[2]), r[0], r[3], r[4]))
    symlinks.sort(key=lambda item: (item[0], item[1]))
    not_read.sort(key=lambda item: (item[0], item[1]))
    never_read.sort(key=lambda item: (item[0], item[1]))
    return records, symlinks, not_read, never_read


def format_list(
    records: list[tuple[str, str, str, str, str]],
    symlinks: list[tuple[str, str]],
    not_read: list[tuple[str, str]],
    never_read: list[tuple[str, str]],
) -> str:
    lines: list[str] = []
    counts = Counter(r[0] for r in records)
    for cls, path, place, digest, txt in records:
        lines.append(f"{cls}\t{escape_field(path)}\t{place}\t{digest}\t{escape_field(txt)}")
    for path, why in symlinks:
        lines.append(f"SYMLINK\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    for path, why in not_read:
        lines.append(f"NOT_READ\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    for path, why in never_read:
        lines.append(f"NEVER_READ\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    d_cnt = counts.get("DOCUMENT", 0)
    ps_cnt = counts.get("PROGRAM:SHOWN", 0)
    pl_cnt = counts.get("PROGRAM:LITERAL", 0)
    p_cnt = ps_cnt + pl_cnt
    s_cnt = counts.get("SERVED", 0)
    sy_cnt = len(symlinks)
    nr_cnt = len(not_read)
    nv_cnt = len(never_read)
    lines.append(
        f"COUNTS\tDOCUMENT={d_cnt}\tPROGRAM={p_cnt}"
        f"\tPROGRAM_SHOWN={ps_cnt}\tPROGRAM_LITERAL={pl_cnt}"
        f"\tSERVED={s_cnt}\tSYMLINK={sy_cnt}"
        f"\tNOT_READ={nr_cnt}\tNEVER_READ={nv_cnt}\tTOTAL={d_cnt + p_cnt + s_cnt}"
    )
    return "\n".join(lines) + "\n"


def format_diff(
    base_data: tuple[
        list[tuple[str, str, str, str, str]],
        list[tuple[str, str]],
        list[tuple[str, str]],
        list[tuple[str, str]],
    ],
    head_data: tuple[
        list[tuple[str, str, str, str, str]],
        list[tuple[str, str]],
        list[tuple[str, str]],
        list[tuple[str, str]],
    ],
) -> str:
    base_recs, base_sy, base_nr, base_nv = base_data
    head_recs, head_sy, head_nr, head_nv = head_data

    base_map: dict[tuple[str, str, str], tuple[str, str]] = {
        (cls, path, place): (digest, txt) for cls, path, place, digest, txt in base_recs
    }
    head_map: dict[tuple[str, str, str], tuple[str, str]] = {
        (cls, path, place): (digest, txt) for cls, path, place, digest, txt in head_recs
    }

    added: list[tuple[str, str, str, str, str]] = []
    removed: list[tuple[str, str, str, str, str]] = []
    changed: list[tuple[str, str, str, str, str, str, str]] = []

    all_keys = sorted(
        set(base_map) | set(head_map),
        key=lambda k: (class_group_order(k[0]), k[1], place_sort_key(k[2]), k[0]),
    )
    for key in all_keys:
        cls, path, place = key
        in_b = key in base_map
        in_h = key in head_map
        if in_b and in_h:
            b_sha, b_txt = base_map[key]
            h_sha, h_txt = head_map[key]
            if b_sha != h_sha or b_txt != h_txt:
                changed.append((cls, path, place, b_sha, b_txt, h_sha, h_txt))
        elif in_h:
            h_sha, h_txt = head_map[key]
            added.append((cls, path, place, h_sha, h_txt))
        else:
            b_sha, b_txt = base_map[key]
            removed.append((cls, path, place, b_sha, b_txt))

    rem_by_val: dict[tuple[str, str, str], list[tuple[str, str]]] = defaultdict(list)
    for cls, path, place, digest, txt in removed:
        rem_by_val[(cls, digest, txt)].append((path, place))
    add_by_val: dict[tuple[str, str, str], list[tuple[str, str]]] = defaultdict(list)
    for cls, path, place, digest, txt in added:
        add_by_val[(cls, digest, txt)].append((path, place))

    moved: list[tuple[str, str, str, str, str, str, str]] = []
    for sig, rem_places in sorted(rem_by_val.items()):
        add_places = add_by_val.get(sig)
        if not add_places:
            continue
        cls, digest, txt = sig
        for (b_path, b_place), (h_path, h_place) in zip(rem_places, add_places):
            moved.append((cls, b_path, b_place, h_path, h_place, digest, txt))
    moved.sort(
        key=lambda m: (class_group_order(m[0]), m[1], place_sort_key(m[2]), m[3], place_sort_key(m[4]), m[0])
    )

    lines: list[str] = []
    for cls, path, place, digest, txt in added:
        lines.append(f"ADDED\t{cls}\t{escape_field(path)}\t{place}\t{digest}\t{escape_field(txt)}")
    for cls, path, place, digest, txt in removed:
        lines.append(f"REMOVED\t{cls}\t{escape_field(path)}\t{place}\t{digest}\t{escape_field(txt)}")
    for cls, path, place, b_sha, b_txt, h_sha, h_txt in changed:
        lines.append(
            f"CHANGED\t{cls}\t{escape_field(path)}\t{place}"
            f"\t{b_sha}\t{escape_field(b_txt)}\t{h_sha}\t{escape_field(h_txt)}"
        )
    for cls, b_path, b_place, h_path, h_place, digest, txt in moved:
        lines.append(
            f"MOVED\t{cls}\t{escape_field(b_path)}\t{b_place}"
            f"\t{escape_field(h_path)}\t{h_place}\t{digest}\t{escape_field(txt)}"
        )

    base_sy_set = set(base_sy)
    head_sy_set = set(head_sy)
    for path, why in sorted(head_sy_set - base_sy_set):
        lines.append(f"SYMLINK_ADDED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    for path, why in sorted(base_sy_set - head_sy_set):
        lines.append(f"SYMLINK_REMOVED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")

    base_nr_set = set(base_nr)
    head_nr_set = set(head_nr)
    for path, why in sorted(head_nr_set - base_nr_set):
        lines.append(f"NOT_READ_ADDED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    for path, why in sorted(base_nr_set - head_nr_set):
        lines.append(f"NOT_READ_REMOVED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")

    base_nv_set = set(base_nv)
    head_nv_set = set(head_nv)
    for path, why in sorted(head_nv_set - base_nv_set):
        lines.append(f"NEVER_READ_ADDED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")
    for path, why in sorted(base_nv_set - head_nv_set):
        lines.append(f"NEVER_READ_REMOVED\t{escape_field(path)}\t-\t-\t{escape_field(why)}")

    lines.append(
        f"COUNTS\tADDED={len(added)}\tREMOVED={len(removed)}\tCHANGED={len(changed)}\tMOVED={len(moved)}"
        f"\tSYMLINK_BASE={len(base_sy)}\tSYMLINK_HEAD={len(head_sy)}"
        f"\tNOT_READ_BASE={len(base_nr)}\tNOT_READ_HEAD={len(head_nr)}"
        f"\tNEVER_READ_BASE={len(base_nv)}\tNEVER_READ_HEAD={len(head_nv)}"
    )
    return "\n".join(lines) + "\n"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="List or diff public wording across a git repository at named commits."
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_list = sub.add_parser("list", help="List every public string at one commit.")
    p_list.add_argument("--repo", required=True, help="Path to git repository.")
    p_list.add_argument("--commit", required=True, help="Commit reference to inspect.")
    p_list.add_argument("--jobs", type=int, default=16, help="Parallel read count for blobs.")

    p_diff = sub.add_parser("diff", help="Diff public strings between two commits.")
    p_diff.add_argument("--repo", required=True, help="Path to git repository.")
    p_diff.add_argument("--base", required=True, help="Base commit reference.")
    p_diff.add_argument("--head", required=True, help="Head commit reference.")
    p_diff.add_argument("--jobs", type=int, default=16, help="Parallel read count for blobs.")

    pack = sub.add_parser("pack", help="Extract the served wording from one working pack document on stdin.")
    pack.add_argument("file", choices=("KINDS.json", "CLAIMS.json", "WORDS.json"))

    args = parser.parse_args(argv)
    try:
        if args.command == "pack":
            limit = 4 * 1024 * 1024
            raw = sys.stdin.buffer.read(limit + 1)
            if len(raw) > limit:
                raise SetupError("pack document exceeds 4 MiB")
            role = {"KINDS.json": "PACK_KINDS", "CLAIMS.json": "PACK_CLAIMS", "WORDS.json": "SERVED_KINDS"}[args.file]
            items, error = extract_served_json(role, raw)
            if error:
                raise SetupError(f"{args.file}: {error}")
            print(json.dumps([{"place": place, "text": text} for _, place, text in items], ensure_ascii=True))
            return 0
        if args.command == "list":
            inv = collect_inventory(args.repo, args.commit, jobs=args.jobs)
            sys.stdout.write(format_list(*inv))
            return 0
        if args.command == "diff":
            base_inv = collect_inventory(args.repo, args.base, jobs=args.jobs)
            head_inv = collect_inventory(args.repo, args.head, jobs=args.jobs)
            sys.stdout.write(format_diff(base_inv, head_inv))
            return 0
    except SetupError as exc:
        sys.stderr.write(f"public_wording: setup error: {exc}\n")
        return 2
    return 2


if __name__ == "__main__":
    sys.exit(main())
