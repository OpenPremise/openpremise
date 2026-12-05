#!/usr/bin/env python3
"""Lean certificate gate. Every certificate in the tree is checked by Lean 4.35.0, and nothing else.

    python3 -I -B ci/tools/lean_check.py --root . [--lean /opt/lean-4.35.0/bin/lean] [--claims requirements/claims.json]
                                         [--premises premises/MANIFEST.json] [--cache DIR] [--run-id ID]
                                         [--out lean-report.json] [--lean-timeout-s N] [--jobs auto|N]

For each *.lean file under --root (outside .lake/, build/ and any path naming heldout, held_out or sealed):

1. Words, before Lean runs. Each word is searched in the least-stripped text in which the base tree had no hit: the
   raw text (nothing blanked), the text with comments blanked and strings kept, or the code (comments, strings and
   character literals blanked); the base's Lean text is its tree and the fixtures of its spec rows. Comments and literals are read as Lean reads them: the two documentation openers
   `/--` and `/-!` are each one word of three characters (the body starts after the third, so `/--/` does not close),
   a character literal (also of the double quote), a raw string (`r"..."`, `r#"..."#`) and a name in guillemets open no string and no comment; a comment
   mark inside a string opens no comment; the code in an interpolated string's braces is code. A literal or comment that
   does not close fails the file. In the raw text, anywhere: `skipKernelTC`, `autoImplicit`, `relaxedAutoImplicit`
   (these three as plain runs of characters, each a rule of its own name), an `@[extern ...]` or
   `@[implemented_by ...]` attribute, `prelude`, `notation`, and every command that runs code while the file compiles:
   `#eval`, `run_cmd`, `run_elab`, `run_meta`, `run_tac`, `elab`, `macro`, `macro_rules`, `elab_rules`, `initialize`,
   `builtin_initialize`. Also in the raw text: `native_decide`, `unsafe`, and the name of the constant Lean puts behind
   the placeholder proof. These three are searched as plain runs of characters, with no edge on either side, each under
   a rule of its own name (the constant's is `sorryAx`); outside premises/, `opaque` is searched in the raw text too.
   In the text
   with comments blanked and strings kept: `include_str` (the base tree has it once, in a comment). In the code: `syntax`, `admit`, `sorry` and, outside premises/, `axiom` (the base has them in strings or comments). Options: `set_option` may name only `linter.unusedSimpArgs`,
   `maxHeartbeats` or `maxRecDepth` (the options the base tree sets); any other name is refused, in the code
   (the word and the name after it both read there; a `debug.*` name is reported as `set_option debug.*`).
   Attributes: none; the bracket form `@[` and the command form (the word `attribute` followed, after any white
   space, by `[`) are refused in the raw text, nothing blanked
   (the extern rule keeps its own name for an `@[extern ...]` or `@[implemented_by ...]`); the bare word `attribute`
   used as a name is neither. A hit fails the file before Lean runs.
   The decide tactic's native option carries no listed word; the axiom it adds is refused after Lean (axioms_outside).
   Imports, read from the raw text by one exact reader: from the file's start, past white space and comments, each
   header line is exactly `import`, one space, one name of ASCII letters, digits, underscores and dots, then the
   line's end. Any other import line (a name in guillemets, a second name or a second `import` on the line, a word
   before `import`), a module or prelude header word, and the word `import` anywhere in code after the header fail the
   file. A certificate file may import only `Init` / `Init.*` and files the walk lists. `Lean`,
   `Lean.*`, `Lake.*`, `Std`, `Std.*` or any module outside the tree fails, so no certificate can reach the elaborator's
   environment API (addDecl, environment edits that skip the kernel); the check file the gate generates is the only file
   that imports Lean. An import that resolves to a skipped path (heldout, held_out, sealed) fails, and so does an
   import of a file in the tree the walk does not list (under .lake/, build/ or .git/, or outside the roots). A file
   that fails before Lean runs is never compiled, so a file that imports it fails `import_failed`: nothing reaches the
   compiler that the word rules did not pass.
   Not established: that no accepted file runs code while it compiles; the rules read words. Work that would
   establish it: a judge that replays the proof without the file's own elaboration.
   Not established: that the word list is complete for the pinned release. Work that would establish it: the same.
   Not established: that the reader reads every file as Lean's lexer does. The words searched as plain runs of
   characters in the raw bytes, nothing blanked, do not rest on it: `native_decide`, `unsafe`, `sorryAx`,
   `skipKernelTC`, `autoImplicit` and `relaxedAutoImplicit` (each a rule of its own name). The other words searched
   in the raw text keep a word edge until a later change narrows it: no hit
   directly after a word character, an apostrophe or a full stop (`#eval`, `opaque` and the command
   form of `attribute`), nor after a hash either (`run_cmd`, `run_elab`, `run_meta`, `run_tac`, `elab`, `macro`,
   `macro_rules`, `elab_rules`, `initialize`, `builtin_initialize`, `prelude`, `notation`); and, the command form of
   `attribute` aside, no hit directly before a word character or an apostrophe. So what stands directly beside one
   of them is still the lexer's to say: for `prelude`, the import reader also refuses it as a header word where the
   header is; for the others no later rule that catches a miss is named.
   The words that rest on it: the placeholder word, `admit`, `axiom` and `syntax`, searched
   in the code (the axiom list catches any use of the first three after Lean, and the placeholder warning of step 2
   also catches the placeholder word; `syntax` alone runs nothing, while everything that gives it a meaning is
   refused in the raw text); and `include_str`, searched with comments blanked and strings kept, which rests on the
   comment reader only, with no later rule named that catches a miss of it; and the options rule, whose word
   `set_option` and the name after it are both read in the code. What catches a miss of the options rule: the raw
   rule on `skipKernelTC` (the one option that would switch the kernel's check off is refused anywhere in the raw
   text, so it cannot be set unseen); the raw rules on `autoImplicit` and `relaxedAutoImplicit` (the two options
   that make an unbound name in a statement a variable it is quantified over, which no kernel check and no
   placeholder shows, are each refused anywhere in the raw text); and the axiom list after Lean for an option that
   turns a proof into the placeholder. Not established: that an option that is none of these is caught when the
   reader misreads the text around it; such an option is held by the reader alone. Work that would establish it: the same
   words searched in the token stream of Lean's own lexer for the pinned release.
2. Compile: the tree's modules in import order into a scratch build directory
   (`lean -j1 -s8192 -DautoImplicit=false -DrelaxedAutoImplicit=false -o <build>/<Mod>.olean <Mod>.lean`,
   LEAN_PATH = the build directory plus Lean's own library; one thread and an 8 MiB thread stack because it was
   measured that with no options Lean 4.35.0 cannot start under a 4 GiB RLIMIT_AS; the two options stated off,
   COMPILE_OPTIONS, because with the release's default an unbound name in a declaration's header is bound silently,
   made an implicit variable with no error). The two go to the compile alone: the version call and the check file of
   step 3 take LEAN_ARGS only. Exit 0 and no `error:` line.
   Each run of Lean (the compile, and the check file of step 3) is ended once it has run for the bound, LEAN_TIMEOUT_S
   seconds, or N with `--lean-timeout-s N` (N written in one to three digits and naming a number from 1 to
   LEAN_TIMEOUT_S; any other text, a greater number or four digits or more included, is a setup error before any file
   is read: a caller may shorten the bound, never lengthen it).
   A compile the bound ends fails as `lean_not_finished`, never as `lean_rejected`; a file that imports it fails
   `import_failed`, its why naming after each import that import's own why code in square brackets. The report's
   `lean_timeout_s` is the bound used and `not_finished` the count of results under `lean_not_finished`; the closing line
   names the bound wherever it is not LEAN_TIMEOUT_S, so a shortened run is never taken for a whole one.
   The files are compiled JOBS at a time (`--jobs N`, N a positive integer; `--jobs auto`, the default, is the count of
   processors the gate may run on, at most JOBS_AUTO_MOST). Each file waits for every in-tree file it imports that
   comes before it in import order, and a file is read, compiled and checked as the serial order reads it: an import
   that failed, or that the bound ended, fails it as `import_failed`, and an import after it in import order (an
   import cycle) reads as not built. Each run of Lean is its own process with its own bound. The report is the same
   at every JOBS, the results, cache_untrusted and the module index in import order or by name as with one, but for
   each result's `seconds` (the wall time of that file's own runs, which differs from run to run at any JOBS); the
   printed lines are the same. `--jobs 1` is the serial order, one file after another.
   A file whose compile prints Lean's warning that a declaration uses the placeholder proof fails as `lean_rejected`,
   with Lean's output kept, before the axiom check runs. The release prints "warning: declaration uses", then between
   backquotes the expression it found, or the bare word when it has none; the tool matches the warning up to the
   opening backquote and not the term after it.
3. Axioms, from Lean's own environment: a check file imports Lean and the module, and for EVERY constant
   the module defines whose type is a Prop (theorem, lemma, instance, auxiliary proof) prints Lean.collectAxioms and the
   statement's canonical text (Expr.dbgToString). Each constant is one line: a marker holding a value the gate draws
   for that run, then one JSON record (names and statements are JSON strings); the last record carries the count. The
   output is split on the line feed alone. An error in the check file's run fails the check, and the file fails as
   `axiom_check_incomplete`. Not established: that the Prop test can raise any other error on a type the kernel
   accepted. A marker line that does not parse, a constant named twice, an empty
   constant name or an empty axiom name (never dropped), a count that differs, or no last record fails the file as
   `axiom_check_incomplete`. Allowed: propext, Quot.sound, Classical.choice; a Premises.* axiom only
   when premises/MANIFEST.json lists it (name, file, line, file_sha256, release, constant), the listed file's bytes have
   that sha256, the line declares it, and the manifest's `c2_guards` is true. Until C2's three guards land (opaque
   constants, the lint, the consistency witness) `c2_guards` is false and no Premises axiom is admitted: fail closed.
   The record form closes one thing: names and statements are JSON strings, so a line of the report's own form
   inside a constant's name or statement cannot stand in for a record.
   Each record also lists the constants the statement uses whose module is another module of the tree (neither this
   module itself nor any of Init, Lean, Std and Lake), and a result reports them, sorted, as
   `statement_constants` beside `statements`. An empty list is a statement that mentions nothing of the tree (`True`,
   `1 = 1`): tree_check refuses a proved premise whose proof states one (statement-vacuous). A record without the
   list, or with a list that is not of names, fails the file as `axiom_check_incomplete`.
   Not established: that a checked file cannot change the report; a file that declares a class instance on the
   library's own types has its code run inside the check. Work that would establish it: the report read from the
   kernel's export of the checked module.
4. Claims: a constant named `Claims.<id>.<...>` binds to claim <id> of requirements.md v2;
   requirements/claims.json lists each id with its statement template's sha256 (P2). An unlisted id fails its file.
   The ids are read from Lean's own constant names (every Prop constant the module declares, as the axiom check lists
   it), so `namespace Claims.<id>` binds exactly as the full spelling does, in every binding mode; a cached pass is
   held to the same check from the statements it recorded, and is checked again when it fails it. The text form
   `Claims.<id>.` is also refused before Lean runs, as an early refusal.
   Statement binding: each claim constant's statement is hashed as
   sha256("lean 4.35.0|Expr.dbgToString|" + its Expr.dbgToString text) and reported; the version and the print routine
   are in the key because that string form is not a stable interface. With claims.json `"statement_binding": "exact"` a claim certifies only when every one
   of its constants' statement hash equals the claim's template_sha256, and a mismatch fails the file. Without it
   (until a template instantiation format is defined for machine checking) `claims_certified` is 0 with the reason
   "statement binding not checked (P2)", never the count of named theorems.
   Not established: that statement_sha256 binds a whole statement; the text is Lean's printer's, which stops a string literal at a zero character and writes a line feed inside one as a space. Work that would establish it: the judge's digest over the export's records.
5. Toolchain: --lean must realpath to a binary reporting `version 4.35.0,`.

Cache: a PR reads only. A push to main can publish successful module artifacts and a separate index. The key
binds the pinned toolchain archive, actual compiler, lakefile, script, compile and verification policy, module bytes
and sorted transitive import paths and bytes. The index's digest comes from the successful lean.yml main push's
separate workflow artifact, authenticated outside the cache. Its entries bind certificate bytes; each certificate
binds its compiled module bytes. On a hit, entry_trusted checks the writer, main ancestry, and source bytes at
that commit. The current claim and axiom rules are applied again. Any miss recompiles from source. Callers using
only the older certificate interface independently re-elaborate the module before confirming a cached certificate.

A failed file's result keeps its prose `why` and also names the failure from a closed set, so a spec row can state it
by key: `why_code` (the first, in the order below) and `why_codes` (the ones that applied, in that order: the checks
before Lean stop at the first hit; after Lean every one is listed), with the offending items as sorted lists where they
apply:
  forbidden_token         `tokens`: the token rules that hit
  forbidden_import        `imports`: the modules it may not import
  claim_unbound           `claims`: the claim ids the claims file does not list
  import_failed           `imports`: the in-tree modules it imports that did not build (its why names each one with
                          that import's own why code in square brackets)
  lean_not_finished       (no list) the bound ended Lean's compile of the file, or its axiom check, before Lean ended.
                          A result under it says nothing about the file's proof; the same file may pass on a host that
                          gives it time.
  lean_rejected           (no list; Lean's output is in `lean_output`) Lean ended and refused the file (an exit that is
                          not 0, or an error line), or printed the placeholder warning
  axiom_check_incomplete  (no list)
  axioms_outside          `axioms_outside`: {constant: [axioms outside the allowed set]}
  statement_mismatch      `constants`: the claim constants whose statement is not the claim's template

Exit 0 when every file passes, 1 when any fails, 2 on a setup error. Stdlib only."""
from __future__ import annotations

import argparse
import hashlib
import heapq
import json
import os
import re
import secrets
import shutil
import stat
import subprocess
import sys
import tempfile
import threading
import time
import tomllib
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
from pathlib import Path

LEAN_VERSION = "4.35.0"
DEFAULT_LEAN = "/opt/lean-4.35.0/bin/lean"
LEAN_ARGS = ("-j1", "-s8192")
# handed to every compile (the call with -o), directly after LEAN_ARGS: with the release's default an unbound name in a
# declaration's header is bound silently
COMPILE_OPTIONS = ("-DautoImplicit=false", "-DrelaxedAutoImplicit=false")
LEAN_TIMEOUT_S = 300
# --jobs auto: the processors the gate may run on, at most this many Lean runs at a time (each run holds its own memory)
JOBS_AUTO_MOST = 8
ALLOWED_AXIOMS = ("propext", "Quot.sound", "Classical.choice")
WHY_CODES = ("forbidden_token", "forbidden_import", "claim_unbound", "import_failed", "lean_not_finished",
             "lean_rejected", "axiom_check_incomplete", "axioms_outside", "statement_mismatch")
SKIP_DIRS = {".lake", "build", ".git"}
# The proof tree is what the BASE commit's lakefile.toml declares (--lakefile-base, taken from base with the gate code):
# every .lean under its lean_lib roots is checked; a .lean anywhere else is refused (lean_outside_roots); a head whose
# lean_lib declaration differs from base's (or any other target or dependency table: lean_exe, require, ...) is refused
# (lakefile_roots_changed): a root change modifies protected gate inputs and lands under separate review. Where the base commit's lean_lib
# states both auto-bound options false in its leanOptions, each of the head's lean_libs must state them so, each
# exactly the boolean false (lakefile_options_not_off): a head that takes the line out, or states either otherwise, is
# refused, so `lake build` keeps compiling the tree as the compile of step 2 does. Not established: that no other
# lakefile key (moreLeanArgs, weakLeanArgs, a package-level option) sets either option again; such a key is held
# only where it is a target table compared whole.
OPTIONS_OFF = ("autoImplicit", "relaxedAutoImplicit")


def options_off(lakefile: Path):
    """True when every lean_lib of the lakefile states each of OPTIONS_OFF false in its leanOptions, each exactly the
    boolean false; False when one does not or there is no lean_lib."""
    doc = tomllib.loads(lakefile.read_text(encoding="utf-8"))
    libs = doc.get("lean_lib") or []
    return bool(libs) and all(isinstance(l, dict) and isinstance(l.get("leanOptions"), dict)
                              and all(l["leanOptions"].get(k, None) is False for k in OPTIONS_OFF) for l in libs)


def pack_proof_module(root, source):
    """Return the independently checked module containing this pack's exact proof bytes."""
    if re.fullmatch(r"packs/[a-z][a-z0-9]*(?:-[a-z0-9]+)*/[a-z][a-z0-9]*(?:-[a-z0-9]+)*\.oppack/Proof\.lean",
                    source.relative_to(root).as_posix()) is None:
        return None
    manifest = source.with_name("OPPACK.json")
    try:
        if any(parent.is_symlink() for parent in source.parents if parent.is_relative_to(root)):
            return None
        if manifest.is_symlink() or not manifest.is_file() or source.is_symlink() or not source.is_file():
            return None
        term = json.loads(manifest.read_text(encoding="utf-8"))["term"]
        match = re.fullmatch(r"profiles/([A-Z][a-zA-Z0-9]*Rules\.lean)", term)
        if match is None:
            return None
        target = root / "claims" / "OppackSources" / match[1]
        if target.parent.parent.is_symlink() or target.parent.is_symlink() or target.is_symlink() or not target.is_file():
            return None
        return target if target.read_bytes() == source.read_bytes() else None
    except (KeyError, OSError, TypeError, ValueError):
        return None


def lean_lib_decl(lakefile: Path):
    """(the lean_lib declaration as a canonical value, the paths it covers: a root or glob X.Y covers X/ and X.lean,
    under srcDir) from a lakefile.toml."""
    doc = tomllib.loads(lakefile.read_text(encoding="utf-8"))
    src = str(doc.get("srcDir") or ".").strip("/")
    libs = sorted(({"name": l.get("name"), "roots": sorted(l.get("roots") or []), "globs": sorted(l.get("globs") or [])}
                   for l in doc.get("lean_lib") or []), key=lambda l: str(l["name"]))
    # every other build target or dependency (lean_exe, require, ...) is part of the declaration too, compared whole:
    # a head that adds one builds Lean the base commit did not declare
    other = {k: json.dumps(v, sort_keys=True) for k, v in doc.items() if isinstance(v, list) and k != "lean_lib"}
    dirs = set()
    for l in libs:
        for m in l["roots"] + l["globs"]:
            top = str(m).split(".")[0]
            dirs.add(top if src in ("", ".") else "%s/%s" % (src, top))
    return {"srcDir": src, "lean_lib": libs, "other_targets": other}, dirs
NEVER = re.compile(r"(?i)(heldout|held_out|sealed)")
SELF = Path(__file__).resolve()
# The word rules (a closed set): each word is searched in the least-stripped text in which the base tree has no hit.
# RAW: the file's bytes as written, nothing blanked. CODE_AND_STRINGS: comments blanked, strings kept. CODE: comments,
# strings and character literals blanked, as Lean reads them (read_lean).
W = r"(?<![\w.'])%s(?![\w'])"
CT = r"(?<![\w.'#])%s(?![\w'])"
# The base's Lean text is its tree and the fixtures of its rows, which keep their results: a row fixture holds `sorry`
# and `axiom` in a string and in a comment, so those two are searched in the code. `native_decide`, `unsafe` and the
# placeholder's constant `sorryAx` are searched in the raw text, nothing blanked, as plain runs of characters (the
# pattern is the word itself, with no edge on either side). So are the options `autoImplicit` and
# `relaxedAutoImplicit` (they change what a statement says, and no later check catches them), after `sorryAx` so the
# extern rule keeps its place in the table.
EVERYWHERE = (("sorry", W % "sorry", "code"), ("native_decide", r"native_decide", "raw"),
              ("admit", W % "admit", "code"), ("skipKernelTC", r"skipKernelTC", "raw"),
              ("unsafe", r"unsafe", "raw"),
              ("@[extern]/@[implemented_by]", r"@\[[^\]]*\b(extern|implemented_by)\b", "raw"),
              ("#eval", r"(?<![\w.'])#eval(?![\w'])", "raw"), ("sorryAx", r"sorryAx", "raw"),
              ("autoImplicit", r"autoImplicit", "raw"), ("relaxedAutoImplicit", r"relaxedAutoImplicit", "raw"))
OUTSIDE_PREMISES = (("axiom", W % "axiom", "code"), ("opaque", W % "opaque", "raw"))
COMPILE_TIME = ("run_cmd", "run_elab", "run_meta", "elab", "macro", "syntax", "macro_rules", "elab_rules",
                "initialize", "builtin_initialize", "prelude", "run_tac", "notation")
EVERYWHERE = EVERYWHERE + tuple((t, CT % t, "code" if t == "syntax" else "raw") for t in COMPILE_TIME) + (
    ("include_str", W % "include_str", "code_and_strings"),)
# Options: set_option may name only these (the census of the base tree); the word set_option in the code (comments,
# strings and character literals blanked, read_lean) followed by anything else is refused. A debug.* name keeps the
# rule's earlier report name.
ALLOWED_OPTIONS = ("linter.unusedSimpArgs", "maxHeartbeats", "maxRecDepth")
OPTION_RX = r"(?<![\w.'])set_option(?![\w'])"
OPTION_OK_RX = r"set_option\s+(%s)(?![\w.'])" % "|".join(re.escape(o) for o in ALLOWED_OPTIONS)
# Attributes: none. The bracket form and the command form, in the raw text (nothing blanked).
ATTRIBUTE_RX = r"@\[|(?<![\w.'])attribute\s*\["
# The header: each line exactly `import`, one space, one name, the line's end.
IMPORT_LINE = re.compile(r"import ([A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*)")
IMPORT_WORD = r"(?<![\w.'«])import(?![\w'»])"
HEADER_WORDS = ("module", "prelude")
SELF_SHA = hashlib.sha256(SELF.read_bytes()).hexdigest()
NO_BINDING = "statement binding not checked (P2)"
# Expr.dbgToString is not a stable interface, so the statement hash is keyed on the Lean version and the
# print routine; a Lean bump re-derives every expected hash through a reviewed change, never silently. The target, once
# templates are given as Lean terms, is Expr equality inside Lean after instantiateMVars (no string form at all).
STATEMENT_KEY = "lean %s|Expr.dbgToString|" % LEAN_VERSION
# Lean's warning that a declaration uses the placeholder proof, on a compile: Lean 4.35.0 prints the expression it found
# between backquotes (the bare word when it has none), so the pattern ends at the opening backquote.
PLACEHOLDER_WARNING = re.compile(r"(^|\s)warning: declaration uses `")


def _ident_char(c):
    return c.isalnum() or c in "_'!?»"


def read_lean(text, keep_strings=False):
    """(code, problems): Lean source as Lean reads it, with `--` line comments and nested `/- -/` block comments
    blanked and, unless keep_strings, string literals (interpolated ones: their text, not the code in their braces),
    raw strings (`r"..."`, `r#"..."#`) and character literals blanked; a name in guillemets is code and is kept. Each
    blanked character becomes a space (a line feed stays), so offsets hold. A comment mark, quote or brace inside a
    string, a character literal, a raw string or a guillemet name opens nothing. problems: each literal or comment
    that does not close (the rest of the file is then blanked)."""
    out, n, problems = list(text), len(text), []

    def blank(a, b):
        for k in range(a, b):
            if out[k] != "\n":
                out[k] = " "

    def string_body(i, interp):
        start = i - 1
        while i < n:
            c = text[i]
            if c == "\\":
                i += 2
                continue
            if c == '"':
                if not keep_strings:
                    blank(start, i + 1)
                return i + 1
            if interp and c == "{":
                if not keep_strings:
                    blank(start, i + 1)
                j = code(i + 1, True)
                if j is None:
                    return None
                start, i = j - 1, j
                continue
            i += 1
        return None

    def code(i, in_brace):
        braces = 0
        while i < n:
            c = text[i]
            prev = text[i - 1] if i else ""
            if text.startswith("--", i):
                j = text.find("\n", i)
                j = n if j < 0 else j
                blank(i, j)
                i = j
                continue
            if text.startswith("/-", i):
                # the two documentation openers `/--` and `/-!` are each one word of three characters, as Lean reads
                # them: the body starts after the third, so the opener's second dash never serves as a closer's dash
                s0, d, i = i, 1, i + (3 if text.startswith(("/--", "/-!"), i) else 2)
                while i < n and d:
                    if text.startswith("/-", i):
                        d, i = d + 1, i + 2
                    elif text.startswith("-/", i):
                        d, i = d - 1, i + 2
                    else:
                        i += 1
                blank(s0, i)
                if d:
                    problems.append("a block comment that does not close (offset %d)" % s0)
                    return None
                continue
            if c == '"':
                p = i - 1
                while p >= 0 and text[p] in " \t\r\n":
                    p -= 1
                interp = (p >= 1 and text[p] == "!" and _ident_char(text[p - 1])) or text[max(0, p - 8):p + 1] == "dbg_trace"
                j = string_body(i + 1, interp)
                if j is None:
                    problems.append("a string literal that does not close (offset %d)" % i)
                    blank(i, n)
                    return None
                i = j
                continue
            if c == "r" and not (prev and _ident_char(prev)):
                k = i + 1
                while k < n and text[k] == "#":
                    k += 1
                if k < n and text[k] == '"':
                    end = text.find('"' + "#" * (k - i - 1), k + 1)
                    if end < 0:
                        problems.append("a raw string that does not close (offset %d)" % i)
                        blank(i, n)
                        return None
                    if not keep_strings:
                        blank(i, end + k - i)
                    i = end + k - i
                    continue
            # a character literal starts where a token starts (not inside a name, not the token `]'`), as Lean's
            # tokenizer reads it: a quote not followed by a second quote
            if c == "'" and not (prev and (_ident_char(prev) or prev == "]")) and i + 1 < n and text[i + 1] != "'":
                k = i + 1
                k += {"x": 4, "u": 6}.get(text[k + 1] if k + 1 < n else "", 2) if text[k] == "\\" else 1
                if k < n and text[k] == "'":
                    if not keep_strings:
                        blank(i, k + 1)
                    i = k + 1
                    continue
                problems.append("a character literal that does not close (offset %d)" % i)
                blank(i, n)
                return None
            if c == "«":
                j = text.find("»", i + 1)
                if j < 0:
                    problems.append("a name in guillemets that does not close (offset %d)" % i)
                    blank(i, n)
                    return None
                i = j + 1
                continue
            if in_brace:
                if c == "{":
                    braces += 1
                elif c == "}":
                    if not braces:
                        return i + 1
                    braces -= 1
            i += 1
        if in_brace:
            problems.append("an interpolated string that does not close")
            return None
        return i

    code(0, False)
    return "".join(out), problems


def strip_comments_and_strings(text):
    """Lean source with comments, string literals and character literals blanked, as read_lean reads it."""
    return read_lean(text)[0]


def token_hits(texts, in_premises):
    """The word rules that hit, by name. texts: {"raw", "code_and_strings", "code"} as read_lean gives them."""
    rules = EVERYWHERE + (() if in_premises else OUTSIDE_PREMISES)
    hits = {name for name, rx, where in rules if re.search(rx, texts[where])}
    for m in re.finditer(OPTION_RX, texts["code"]):
        if not re.match(OPTION_OK_RX, texts["code"][m.start():]):
            debug = re.match(r"set_option\s+debug\.", texts["code"][m.start():])
            hits.add("set_option debug.*" if debug else "set_option (an option outside the allowed set)")
    extern = EVERYWHERE[5][1]
    for m in re.finditer(ATTRIBUTE_RX, texts["raw"]):
        # an attribute the extern rule already names is reported by that rule alone
        if not (m.group(0) == "@[" and re.match(extern, texts["raw"][m.start():])):
            hits.add("attribute")
    return sorted(hits)


def header_imports(text, code=None):
    """(modules, problems) from the raw text, by one exact reader: from the file's start, past white space and
    comments, each header line is exactly `import`, one space, one name of ASCII letters, digits, underscores and dots,
    then the line's end. Any other line that starts with the word import, a header word (module, prelude) where the
    header is, or the word import anywhere in code after the header, is a problem, as (item, why)."""
    mods, problems, i, n = [], [], 0, len(text)
    while True:
        while i < n and text[i] in " \t\r\n":
            i += 1
        if text.startswith("--", i):
            j = text.find("\n", i)
            i = n if j < 0 else j
            continue
        if text.startswith("/-", i) and not text.startswith(("/--", "/-!"), i):
            d, i = 1, i + 2
            while i < n and d:
                if text.startswith("/-", i):
                    d, i = d + 1, i + 2
                elif text.startswith("-/", i):
                    d, i = d - 1, i + 2
                else:
                    i += 1
            continue
        if re.match(IMPORT_WORD, text[i:]):
            j = text.find("\n", i)
            line = text[i:n if j < 0 else j]
            m = IMPORT_LINE.fullmatch(line)
            if m and (i == 0 or text[i - 1] == "\n"):
                mods.append(m.group(1))
                i = n if j < 0 else j
                continue
            problems.append((line.strip()[:80], "%s (an import line not of the form `import Name`)" % line.strip()[:80]))
            i = n if j < 0 else j
            continue
        break
    w = re.match(r"[^\s]+", text[i:])
    if w and w.group(0) in HEADER_WORDS:
        problems.append((w.group(0), "%s (a header word)" % w.group(0)))
    if code is None:
        code = read_lean(text)[0]
    for m in re.finditer(IMPORT_WORD, code[i:]):
        problems.append(("import", "import (the word import after the header, line %d)" % (text.count("\n", 0, i + m.start()) + 1)))
        break
    return mods, problems


def module_file(root, mod):
    return root.joinpath(*mod.split(".")).with_suffix(".lean")


def import_problems(root, text, walked=None, header=None):
    """Imports a certificate file may not have, as (module or line, why): a header the exact reader refuses, and any
    module but Init/Init.* and a file the walk listed (walked; a file in a pruned directory or outside the roots is
    refused) that is not a skipped path."""
    mods, problems = header_imports(text) if header is None else header
    bad = list(problems)
    for mod in mods:
        if mod == "Init" or mod.startswith("Init."):
            continue
        f = module_file(root, mod)
        if NEVER.search(mod) or NEVER.search(str(f.relative_to(root)) if f.is_relative_to(root) else mod):
            bad.append((mod, "%s (a skipped held-out or sealed path)" % mod))
        elif walked is not None and f.is_file() and f not in walked:
            bad.append((mod, "%s (a file the walk does not list: a pruned directory or outside the roots)" % mod))
        elif not f.is_file():
            bad.append((mod, "%s (not Init and not in the tree)" % mod))
    return bad


def local_imports(root, text, walked=None):
    """The in-tree files a file imports, transitively, by the header reader; never past a file the walk did not list."""
    seen, todo = set(), [text]
    while todo:
        for mod in header_imports(todo.pop())[0]:
            f = module_file(root, mod)
            if f.is_file() and f not in seen and (walked is None or f in walked):
                seen.add(f)
                todo.append(f.read_text(encoding="utf-8"))
    return sorted(seen)


def resolve_lean(path):
    real = os.path.realpath(path)
    try:
        out = subprocess.run([real, *LEAN_ARGS, "--version"], capture_output=True, timeout=60).stdout.decode("utf-8", "replace")
    except (OSError, subprocess.TimeoutExpired):
        return None, ""
    return (real, out.strip()) if ("version " + LEAN_VERSION + ",") in out else (None, out.strip())


def claim_of(name):
    """The claim id a constant binds to: the segment after `Claims.` in its qualified name, or None."""
    parts = name.split(".")
    return parts[parts.index("Claims") + 1] if "Claims" in parts[:-1] else None


def claim_problems(constants, stmts, claims, binding):
    """The claim checks over Lean's constant names: (why, codes, items) for the ids the claims file does not list
    (claim_unbound) and, under exact binding, the claim constants whose statement is not the template
    (statement_mismatch). Applied to a fresh check and to a cached pass alike."""
    why, codes, items = [], [], {}
    unbound = sorted({claim_of(n) for n in constants if claim_of(n)} - set(claims)) if claims is not None else []
    if unbound:
        why.append("constant(s) bound to claim id(s) the claims file does not list: " + ", ".join(unbound))
        codes.append("claim_unbound")
        items["claims"] = unbound
    if binding == "exact":
        wrong = {n: s for n, s in stmts.items() if claim_of(n) and
                 s != (claims or {}).get(claim_of(n), {}).get("template_sha256")}
        if wrong:
            why.append("statement(s) not equal to the claim template: " + ", ".join(sorted(wrong)))
            codes.append("statement_mismatch")
            items["constants"] = sorted(wrong)
    return why, codes, items


def module_name(path, root):
    return ".".join(path.relative_to(root).with_suffix("").parts)


def run_lean(lean, args, cwd, lean_path, timeout_s=LEAN_TIMEOUT_S):
    """(exit, output, seconds) of one run of Lean, ended once it has run for timeout_s seconds: the exit is None
    exactly when the bound ended it, and each caller reads that as lean_not_finished before any exit."""
    env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "LEAN_PATH": lean_path}
    started = time.monotonic()
    try:
        proc = subprocess.run([lean, *LEAN_ARGS, *args], capture_output=True, timeout=timeout_s, cwd=cwd, env=env)
    except subprocess.TimeoutExpired:
        return None, "Lean did not finish in %d s" % timeout_s, round(time.monotonic() - started, 3)
    return proc.returncode, (proc.stdout + proc.stderr).decode("utf-8", "replace"), round(time.monotonic() - started, 3)


# The check file: every Prop-typed constant the module itself defines, its axioms and its canonical statement, each as
# one line: a marker holding a value drawn for this run, then one JSON record; the last record carries the count.
CHECK_FILE = """import Lean
import {mod}
open Lean Meta in
#eval show MetaM Unit from do
  let env ← getEnv
  let mark := "{marker}"
  match env.getModuleIdx? `{mod} with
  | none => IO.println (mark ++ (Json.mkObj [("nomodule", Json.bool true)]).compress)
  | some idx =>
    let mut count := 0
    for n in env.header.moduleData[idx.toNat]!.constNames do
      let some ci := env.find? n | continue
      let isP ← isProp ci.type
      if isP then
        let axs ← collectAxioms n
        let own := ci.type.getUsedConstants.filter (fun c => match env.getModuleIdxFor? c with
          | some i => i.toNat != idx.toNat && !([`Init, `Lean, `Std, `Lake].contains (env.header.moduleNames[i.toNat]!).getRoot)
          | none => false)
        IO.println (mark ++ (Json.mkObj [("constant", Json.str (toString n)),
          ("axioms", Json.arr (axs.toList.map (fun a => Json.str (toString a))).toArray),
          ("statement", Json.str ((toString ci.type).replace "\\n" " ")),
          ("consts", Json.arr (own.toList.map (fun c => Json.str (toString c))).toArray)]).compress)
        count := count + 1
    IO.println (mark ++ (Json.mkObj [("end", Json.bool true), ("count", toJson count)]).compress)
"""


def new_marker():
    """The marker for one run of the check file: a value the file under check cannot know."""
    return "LCHK %s " % secrets.token_hex(16)


def parse_check(out, marker):
    """(axioms, stmts, complete, consts) from the check file's output, consts each constant's sorted tree constants.
    The output is split on the line feed alone; only lines
    that begin with this run's marker are records. complete is False for a marker line whose record does not parse or
    is not of the expected shape, a constant named twice, a record after the last, no last record, a count that
    differs from the records read, or a module the check could not find."""
    axioms, stmts, consts, complete, ended = {}, {}, {}, True, False
    for line in out.split("\n"):
        if not line.startswith(marker):
            continue
        try:
            rec = json.loads(line[len(marker):])
        except ValueError:
            complete = False
            continue
        if ended or not isinstance(rec, dict):
            complete = False
        elif set(rec) == {"end", "count"} and rec["end"] is True:
            ended = True
            if type(rec["count"]) is not int or rec["count"] != len(axioms):
                complete = False
        elif (set(rec) == {"constant", "axioms", "statement", "consts"} and isinstance(rec["constant"], str)
              and isinstance(rec["statement"], str) and isinstance(rec["axioms"], list)
              and all(isinstance(x, str) for x in rec["axioms"]) and isinstance(rec["consts"], list)
              and all(isinstance(x, str) and x.strip() for x in rec["consts"])):
            n = rec["constant"]
            if n in axioms or not n.strip() or not all(x.strip() for x in rec["axioms"]):
                complete = False  # an empty constant or axiom name is never dropped: the check is incomplete
            if n in axioms:
                continue
            axioms[n] = [x.strip() for x in rec["axioms"]]
            stmts[n] = hashlib.sha256((STATEMENT_KEY + rec["statement"]).encode("utf-8")).hexdigest()
            consts[n] = sorted(set(rec["consts"]))
        else:
            complete = False
    return axioms, stmts, complete and ended, consts


def load_premises(path, root):
    """(allowed {axiom name: why}, manifest sha256 or None, problems [str]) from premises/MANIFEST.json."""
    p = Path(path) if path else root / "premises" / "MANIFEST.json"
    if not p.is_file():
        return {}, None, []
    raw = p.read_bytes()
    doc = json.loads(raw)
    allowed, problems = {}, []
    if not doc.get("c2_guards"):
        return {}, hashlib.sha256(raw).hexdigest(), (["c2_guards is false: no Premises axiom is admitted until C2's three "
                                                      "guards land"] if doc.get("axioms") else [])
    for e in doc.get("axioms", []):
        f = root / e["file"]
        if not str(e["file"]).startswith("premises/") or not f.is_file():
            problems.append("%s: listed file %s is not under premises/ or missing" % (e["name"], e["file"]))
            continue
        if hashlib.sha256(f.read_bytes()).hexdigest() != e.get("file_sha256"):
            problems.append("%s: %s does not have the listed sha256" % (e["name"], e["file"]))
            continue
        lines = f.read_text(encoding="utf-8").splitlines()
        short = e["name"].rsplit(".", 1)[-1]
        ln = int(e.get("line", 0))
        if not (0 < ln <= len(lines) and re.search(r"\baxiom\s+%s\b" % re.escape(short), lines[ln - 1])):
            problems.append("%s: %s:%s does not declare it" % (e["name"], e["file"], ln))
            continue
        allowed[e["name"]] = "%s:%s (%s)" % (e["file"], ln, e.get("release", "?"))
    return allowed, hashlib.sha256(raw).hexdigest(), problems


def cache_key(parts, path, root, deps):
    h = hashlib.sha256()
    for part in parts:
        h.update(str(part).encode() + b"\0")
    h.update(bytes.fromhex(SELF_SHA))
    for f in [path] + deps:
        h.update(str(f.relative_to(root)).encode() + b"\0" + hashlib.sha256(f.read_bytes()).digest())
    return h.hexdigest()


VERIFIED_LOCK = threading.Lock()


def entry_trusted(rec, root, main_ref, vouched, verified=None):
    """A cache entry counts only if a main push wrote it with this script, its commit is on main, AND every file it
    vouches for (the checked file and each in-tree import, the bytes hashed into the key) is byte-identical at that
    commit: an entry anyone forges can then only vouch for content main itself
    held at a main commit, which passed main's own required check."""
    if rec.get("event") != "push" or rec.get("ref") != "refs/heads/main" or rec.get("script_sha256") != SELF_SHA:
        return False
    commit = rec.get("commit")
    if not main_ref or not isinstance(commit, str) or not re.fullmatch(r"[0-9a-f]{40}", commit):
        return False
    # Scope this memo to one gate invocation and unchanged input digest (guarded for parallel workers).
    verified = {} if verified is None else verified
    ancestry = (commit, main_ref)
    with VERIFIED_LOCK:
        anc_ok = verified.get(ancestry)
    if anc_ok is None:
        anc_ok = subprocess.run(["git", "-C", str(root), "merge-base", "--is-ancestor", commit, main_ref],
                                capture_output=True).returncode == 0
        with VERIFIED_LOCK:
            verified[ancestry] = anc_ok
    if not anc_ok:
        return False
    for f in vouched:
        rel = f.relative_to(root).as_posix()
        current = hashlib.sha256(f.read_bytes()).digest()
        identity = (commit, rel, current)
        with VERIFIED_LOCK:
            id_ok = verified.get(identity)
        if id_ok is None:
            got = subprocess.run(["git", "-C", str(root), "show", "%s:%s" % (commit, rel)], capture_output=True)
            id_ok = got.returncode == 0 and hashlib.sha256(got.stdout).digest() == current
            with VERIFIED_LOCK:
                verified[identity] = id_ok
        if not id_ok:
            return False
    return True


def cached_bytes(path, expected):
    """Hash the exact bytes returned. Refuse links, pipes and absent or malformed pins."""
    if not isinstance(expected, str) or not re.fullmatch(r"[0-9a-f]{64}", expected):
        return None
    try:
        with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK), "rb") as stream:
            if not stat.S_ISREG(os.fstat(stream.fileno()).st_mode):
                return None
            raw = stream.read()
    except OSError:
        return None
    return raw if hashlib.sha256(raw).hexdigest() == expected else None


def load_module(cache, index, key, rel, root, main_ref, vouched, verified, claims, binding, allowed):
    raw = cached_bytes(cache / (key + ".json"), index.get(key))
    if raw is None:
        return None
    rec = json.loads(raw)
    if rec["key"] != key or rec["file"] != rel or not entry_trusted(rec, root, main_ref, vouched, verified):
        return None
    axioms, statements = rec["axioms"], rec["statements"]
    if set(axioms) != set(statements) or any(a not in allowed for values in axioms.values() for a in values):
        return None
    if not isinstance(rec.get("statement_constants"), dict) or set(rec["statement_constants"]) != set(statements):
        return None   # a record without the statements' tree constants (an older script's) is a miss
    if claim_problems(axioms, statements, claims, binding)[0]:
        return None
    binary = cached_bytes(cache / (key + ".olean"), rec["olean_sha256"])
    return None if binary is None else (rec, binary)


def publish(path, raw):
    # Replace atomically even when two runs publish the same key.
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        stream.write(raw)
    os.replace(stream.name, path)


def job_count(text):
    """The --jobs value: `auto` (the processors the gate may run on, at most JOBS_AUTO_MOST) or a positive integer."""
    if text == "auto":
        count = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else (os.cpu_count() or 1)
        return min(JOBS_AUTO_MOST, max(1, count))
    if not re.fullmatch(r"[1-9][0-9]{0,3}", text):
        return None
    return int(text)


def in_order(order, deps, take, jobs):
    """take(f) for every f of order: one after another, in order, where jobs is 1; else up to jobs at a time, each f
    once every file of deps[f] that comes before it in order has been taken. An import after f in order (only an import
    cycle gives one) is not waited for: it cannot have been taken, for it waits for f, so take reads it as not built,
    as the serial order does. Among the files ready, the one with the longest chain of files waiting on it goes first,
    then the earlier in order. The first fault of a take is raised once the runs already started have ended."""
    if jobs <= 1:
        for f in order:
            take(f)
        return
    rank = {f: i for i, f in enumerate(order)}
    waits = {f: {d for d in deps.get(f, ()) if rank.get(d, len(order)) < rank[f]} for f in order}
    after = {f: [] for f in order}
    for f in order:
        for d in waits[f]:
            after[d].append(f)
    chain = {}
    for f in reversed(order):
        chain[f] = 1 + max((chain[g] for g in after[f]), default=0)
    ready = [(-chain[f], rank[f], f) for f in order if not waits[f]]
    heapq.heapify(ready)
    with ThreadPoolExecutor(max_workers=jobs, thread_name_prefix="lean-check") as pool:
        running = {}
        try:
            while ready or running:
                while ready and len(running) < jobs:
                    f = heapq.heappop(ready)[2]
                    running[pool.submit(take, f)] = f
                done, _ = wait(running, return_when=FIRST_COMPLETED)
                for future in sorted(done, key=lambda x: rank[running[x]]):
                    f = running.pop(future)
                    future.result()
                    for g in after[f]:
                        waits[g].discard(f)
                        if not waits[g]:
                            heapq.heappush(ready, (-chain[g], rank[g], g))
        except BaseException:
            for future in running:
                future.cancel()
            raise


def check_tree(files, root, lean, version_line, cache, run_id, claims, binding, premises_allowed, premises_sha,
               writer=None, main_ref=None, timeout_s=LEAN_TIMEOUT_S, index=None, output_index=None, jobs=1):
    libdir = subprocess.run([lean, "--print-libdir"], capture_output=True, text=True).stdout.strip()
    walked = set(files)
    texts = {f: f.read_text(encoding="utf-8") for f in files}
    read = {f: read_lean(t) for f, t in texts.items()}
    codes = {f: read[f][0] for f in files}
    headers = {f: header_imports(texts[f], codes[f]) for f in files}
    direct = {f: {module_file(root, mod) for mod in headers[f][0]} & walked for f in files}
    deps = {}
    for f in files:
        seen, pending = set(), list(direct[f])
        while pending:
            dep = pending.pop()
            if dep not in seen:
                seen.add(dep)
                pending.extend(direct[dep] - seen)
        deps[f] = sorted(seen)
    results, keys = {}, {}
    legacy = index is None and output_index is None
    index = {} if index is None else index
    verified = {}
    allowed = set(ALLOWED_AXIOMS) | set(premises_allowed)
    context = []
    if not legacy:
        pin = json.loads((SELF.parent.parent / "lean" / "TOOLCHAIN.json").read_bytes())["sha256"]
        lake = root / "lakefile.toml"
        lake_sha = hashlib.sha256(lake.read_bytes()).hexdigest() if lake.is_file() else "-"
        context = [pin, hashlib.sha256(Path(lean).read_bytes()).hexdigest(), lake_sha]
    for f in files:
        rel = str(f.relative_to(root))
        bad = token_hits({"raw": texts[f], "code": codes[f], "code_and_strings": read_lean(texts[f], keep_strings=True)[0]},
                         rel.startswith("premises/"))
        if read[f][1]:
            bad = sorted(set(bad) | {"a literal or comment that does not close"})
        if bad:
            results[f] = {"file": rel, "result": "fail", "why": "forbidden token(s): " + ", ".join(bad),
                          "why_code": "forbidden_token", "why_codes": ["forbidden_token"], "tokens": sorted(set(bad))}
            continue
        bad_imp = import_problems(root, texts[f], walked, headers[f])
        if bad_imp:
            results[f] = {"file": rel, "result": "fail", "why": "import(s) a certificate may not have: " +
                          ", ".join(why for _, why in bad_imp),
                          "why_code": "forbidden_import", "why_codes": ["forbidden_import"],
                          "imports": sorted({item for item, _ in bad_imp})}
            continue
        named = set(re.findall(r"Claims\.([\w']+)\.", codes[f]))
        unknown = sorted(c for c in named if claims is not None and c not in claims)
        if unknown:
            results[f] = {"file": rel, "result": "fail", "why": "constant(s) bound to claim id(s) the claims file does "
                          "not list: " + ", ".join(unknown), "why_code": "claim_unbound", "why_codes": ["claim_unbound"],
                          "claims": unknown}
            continue
        keys[f] = cache_key(context + [version_line, " ".join(LEAN_ARGS), " ".join(COMPILE_OPTIONS), ",".join(ALLOWED_AXIOMS),
                             premises_sha or "-", binding or "-"] + ["claim %s %s" % (c, (claims or {}).get(c, {}).get("template_sha256", ""))
                                                for c in sorted(named)], f, root, deps[f])
    prelean = set(results)
    order, done = [], set()

    def visit(f, trail=()):
        if f in done or f in trail:
            return
        for d in deps.get(f, []):
            visit(d, trail + (f,))
        done.add(f)
        order.append(f)
    for f in sorted(files):
        visit(f)
    with tempfile.TemporaryDirectory(prefix="lean-build-") as build:
        lean_path = os.pathsep.join([build, libdir])
        built = set()
        untrusted_of = {}

        def take(f):
            """The serial order's step for one file: every import of it that comes before it in order is taken."""
            rel = str(f.relative_to(root))
            if f in prelean or f not in walked:
                return  # refused before Lean: never compiled, so a file that imports it fails import_failed
            failed_deps = [d for d in deps.get(f, []) if d not in built]
            if failed_deps:
                # each import named with its own why code, so a lost import reads apart from a refused one
                results.setdefault(f, {"file": rel, "result": "fail", "why": "an import failed: " +
                                       ", ".join("%s [%s]" % (d.relative_to(root), results.get(d, {}).get("why_code",
                                                                                                 "not built"))
                                                 for d in failed_deps),
                                       "why_code": "import_failed", "why_codes": ["import_failed"],
                                       "imports": sorted(module_name(d, root) for d in failed_deps)})
                return
            olean = Path(build).joinpath(*f.relative_to(root).with_suffix(".olean").parts)
            olean.parent.mkdir(parents=True, exist_ok=True)
            key = keys[f]
            if cache is not None and key in index:
                hit = load_module(cache, index, key, rel, root, main_ref, [f] + deps[f], verified,
                                  claims, binding, allowed)
                if hit is not None:
                    rec, binary = hit
                    tmp_hit = olean.with_name(olean.name + ".tmp." + secrets.token_hex(6))
                    tmp_hit.write_bytes(binary)
                    os.replace(tmp_hit, olean)
                    built.add(f)
                    results[f] = {"file": rel, "result": "pass", "key": key, "axioms": rec["axioms"],
                                  "statements": rec["statements"],
                                  "statement_constants": rec["statement_constants"], "cached":
                                  "cached hit %s from main push run %s at %s" % (key, rec["run"], rec["commit"][:12])}
                    if output_index is not None:
                        output_index[key] = index[key]
                    return
                untrusted_of.setdefault(f, []).append(rel)
            # Each compile writes its .olean into a private per-file scratch dir so shared build_dir stays
            # strictly read-only across all concurrent bwrap workers, then trusted Python promotes it atomically.
            with tempfile.TemporaryDirectory(prefix="lean-out-") as out_dir:
                scratch_olean = Path(out_dir) / (hashlib.sha256(rel.encode()).hexdigest()[:12] + ".olean")
                rc, out, secs = run_lean(lean, [*COMPILE_OPTIONS, "-o", str(scratch_olean), str(f)], str(root),
                                         lean_path, timeout_s)
                if rc is None:
                    results.setdefault(f, {"file": rel, "result": "fail", "why": "Lean did not finish in %d s" % timeout_s,
                                           "why_code": "lean_not_finished", "why_codes": ["lean_not_finished"],
                                           "lean_output": out[-4000:], "seconds": secs})
                    return
                if rc != 0 or re.search(r"(^|\s)error:", out):
                    results.setdefault(f, {"file": rel, "result": "fail", "why": "Lean rejected it (exit %s)" % rc,
                                           "why_code": "lean_rejected", "why_codes": ["lean_rejected"],
                                           "lean_output": out[-4000:], "seconds": secs})
                    return
                if PLACEHOLDER_WARNING.search(out):
                    results.setdefault(f, {"file": rel, "result": "fail", "why": "Lean warned that a declaration uses the "
                                           "placeholder proof",
                                           "why_code": "lean_rejected", "why_codes": ["lean_rejected"],
                                           "lean_output": out[-4000:], "seconds": secs})
                    return
                if scratch_olean.is_symlink() or not scratch_olean.is_file():
                    results.setdefault(f, {"file": rel, "result": "fail", "why": "Lean did not write a regular .olean",
                                           "why_code": "lean_rejected", "why_codes": ["lean_rejected"],
                                           "lean_output": out[-4000:], "seconds": secs})
                    return
                tmp_dst = olean.with_name(olean.name + ".tmp." + secrets.token_hex(6))
                shutil.copyfile(scratch_olean, tmp_dst)
                os.replace(tmp_dst, olean)
            built.add(f)
            mod = module_name(f, root)
            with tempfile.TemporaryDirectory(prefix="lean-chk-") as chk_dir:
                check = Path(chk_dir) / ("LeanCheck_%s.lean" % hashlib.sha256(rel.encode()).hexdigest()[:12])
                marker = new_marker()
                check.write_text(CHECK_FILE.format(mod=mod, marker=marker), encoding="utf-8")
                crc, cout, csecs = run_lean(lean, [str(check)], str(root), lean_path, timeout_s)
            axioms, stmts, complete, consts = parse_check(cout, marker)
            why, wcodes, items = claim_problems(set(axioms) | set(stmts), {}, claims, binding)
            if crc is None:
                # the bound ended the check: listed before any other code of this result
                why.insert(0, "the axiom check did not finish in %d s" % timeout_s)
                wcodes.insert(0, "lean_not_finished")
            elif crc != 0 or not complete:
                why.append("the axiom check did not complete (exit %s)" % crc)
                wcodes.append("axiom_check_incomplete")
            bad_ax = {n: [a for a in ax if a not in ALLOWED_AXIOMS and a not in premises_allowed]
                      for n, ax in axioms.items()}
            bad_ax = {n: ax for n, ax in bad_ax.items() if ax}
            if bad_ax:
                why.append("axioms outside the allowed set: " + json.dumps(bad_ax, sort_keys=True))
                wcodes.append("axioms_outside")
                items["axioms_outside"] = {n: sorted(ax) for n, ax in sorted(bad_ax.items())}
            swhy, scodes, sitems = claim_problems((), stmts, claims, binding)
            why += swhy
            wcodes += scodes
            items.update(sitems)
            if why:
                results[f] = dict({"file": rel, "result": "fail", "why": "; ".join(why), "why_code": wcodes[0],
                                   "why_codes": wcodes, "axioms": axioms, "statements": stmts,
                                   "statement_constants": consts, "lean_output": cout[-4000:],
                                   "seconds": round(secs + csecs, 3)}, **items)
                return
            results[f] = {"file": rel, "result": "pass", "key": keys[f], "axioms": axioms, "statements": stmts,
                          "statement_constants": consts, "seconds": round(secs + csecs, 3)}
            if cache is None:
                return
            certificate = cache / (key + ".json")
            if legacy and certificate.is_file():
                # Preserve the certificate-only command and report contract. With no independent
                # anchor, compare the record to THIS compilation before reporting confirmation.
                try:
                    rec = json.loads(certificate.read_bytes())
                    trusted = (isinstance(rec, dict) and rec.get("file") == rel and rec.get("axioms") == axioms and
                               rec.get("statements") == stmts and entry_trusted(rec, root, main_ref, [f] + deps[f], verified))
                except (OSError, ValueError):
                    trusted = False
                if trusted:
                    results[f]["cached"] = "cached hit %s from main push run %s, confirmed by fresh elaboration" % (key, rec.get("run"))
                else:
                    untrusted_of.setdefault(f, []).append(rel)
            if writer is not None:
                cache.mkdir(parents=True, exist_ok=True)
                rec = dict(writer, file=rel, axioms=axioms, statements=stmts, script_sha256=SELF_SHA)
                if not legacy:
                    # an indexed record stands in for a compile, so it carries the statements' tree constants; a
                    # certificate-only record is confirmed by a fresh elaboration, whose own result carries them
                    binary = olean.read_bytes()
                    rec.update(key=key, olean_sha256=hashlib.sha256(binary).hexdigest(), statement_constants=consts)
                    publish(cache / (key + ".olean"), binary)
                raw = json.dumps(rec, sort_keys=True).encode()
                publish(certificate, raw)
                if output_index is not None:
                    output_index[key] = hashlib.sha256(raw).hexdigest()

        in_order(order, deps, take, jobs)
    untrusted = [rel for f in order for rel in untrusted_of.get(f, ())]
    return [results[f] for f in files], untrusted


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="Lean 4.35.0 certificate checker over the repository.")
    ap.add_argument("--root", default=".")
    ap.add_argument("--lean", default=os.environ.get("REBUILD_LEAN", DEFAULT_LEAN))
    ap.add_argument("--claims", help="requirements/claims.json: claim ids with template sha256, and statement_binding")
    ap.add_argument("--premises", help="premises/MANIFEST.json (default: <root>/premises/MANIFEST.json)")
    ap.add_argument("--cache", default=None)
    ap.add_argument("--cache-index", help="module index from a verified successful main-push workflow artifact")
    ap.add_argument("--cache-index-sha256", help="digest computed independently of the restored cache")
    ap.add_argument("--write-cache-index", help="main-push output for the separate workflow artifact")
    ap.add_argument("--cache-mode", choices=("read", "write"), default="read",
                    help="read (every PR job) never writes; write records entries only on a push to main")
    ap.add_argument("--event", default=os.environ.get("GITHUB_EVENT_NAME", "local"))
    ap.add_argument("--ref", default=os.environ.get("GITHUB_REF", ""))
    ap.add_argument("--commit", default=os.environ.get("GITHUB_SHA", ""))
    ap.add_argument("--main-ref", default=None, help="a ref in the checked tree naming main (e.g. origin/main)")
    ap.add_argument("--run-id", default=os.environ.get("GITHUB_RUN_ID", "local"))
    ap.add_argument("--out", default="lean-report.json")
    ap.add_argument("--lakefile-base", help="the base commit's lakefile.toml: its lean_lib roots are the proof tree")
    ap.add_argument("--claims-required", action="store_true",
                    help="the base commit has requirements/claims.json, so the head must (else claims_removed)")
    ap.add_argument("--lean-timeout-s", default=None,
                    help="the bound of each run of Lean in seconds: one to three digits naming a number from 1 to %d (default %d): shorter only" % (
                        LEAN_TIMEOUT_S, LEAN_TIMEOUT_S))
    ap.add_argument("--jobs", default="auto",
                    help="files compiled at a time: auto (the processors the gate may run on, at most %d) or a positive "
                         "integer; 1 is the serial order. The report is the same at every count but for each result's "
                         "seconds" % JOBS_AUTO_MOST)
    a = ap.parse_args(argv)
    jobs = job_count(a.jobs)
    if jobs is None:
        print("lean_check: --jobs takes auto or a positive integer of one to four digits, not %r" % a.jobs,
              file=sys.stderr)
        return 2
    # the bound may be shortened, never lengthened: anything but one to three digits naming 1 to LEAN_TIMEOUT_S is a
    # setup error, before any file is read
    timeout_s = LEAN_TIMEOUT_S
    if a.lean_timeout_s is not None:
        if not re.fullmatch(r"[0-9]{1,3}", a.lean_timeout_s) or not 1 <= int(a.lean_timeout_s) <= LEAN_TIMEOUT_S:
            print("lean_check: --lean-timeout-s takes one to three digits naming a number from 1 to %d, not %r" % (
                LEAN_TIMEOUT_S, a.lean_timeout_s), file=sys.stderr)
            return 2
        timeout_s = int(a.lean_timeout_s)
    root = Path(a.root).resolve()
    if not root.is_dir():
        print("lean_check: no such root %s" % root, file=sys.stderr)
        return 2
    lean, version_line = resolve_lean(a.lean)
    if lean is None:
        print("lean_check: %s is not Lean %s (%s)" % (a.lean, LEAN_VERSION, version_line or "no version"), file=sys.stderr)
        return 2
    refusals = []
    if a.claims_required and not (a.claims and Path(a.claims).is_file()):
        refusals.append({"rule": "claims_removed", "path": "requirements/claims.json",
                         "why": "the base commit has a claims file and this head does not"})
        a.claims = None
    claims, binding = None, None
    if a.claims:
        try:
            cdoc = json.loads(Path(a.claims).read_text(encoding="utf-8"))
            claims, binding = cdoc["claims"], cdoc.get("statement_binding")
        except (OSError, ValueError, KeyError) as e:
            print("lean_check: unreadable claims file %s: %s" % (a.claims, e), file=sys.stderr)
            return 2
    try:
        premises_allowed, premises_sha, premises_problems = load_premises(a.premises, root)
    except (OSError, ValueError, KeyError) as e:
        print("lean_check: unreadable premises manifest: %s" % e, file=sys.stderr)
        return 2
    proof_dirs = None
    if a.lakefile_base:
        try:
            base_decl, proof_dirs = lean_lib_decl(Path(a.lakefile_base))
            head_lake = root / "lakefile.toml"
            head_decl = lean_lib_decl(head_lake)[0] if head_lake.is_file() else None
            hold_options = options_off(Path(a.lakefile_base))
            head_options = head_lake.is_file() and options_off(head_lake)
        except (OSError, ValueError, tomllib.TOMLDecodeError) as e:
            print("lean_check: unreadable lakefile: %s" % e, file=sys.stderr)
            return 2
        if head_decl != base_decl:
            refusals.append({"rule": "lakefile_roots_changed", "path": "lakefile.toml",
                             "why": "the head's lean_lib declaration differs from the base commit's"})
        if hold_options and not head_options:
            refusals.append({"rule": "lakefile_options_not_off", "path": "lakefile.toml",
                             "why": "the head's lean_lib leanOptions do not state autoImplicit = false and "
                                    "relaxedAutoImplicit = false, each exactly, as the base commit's do"})
    files = []
    pack_proofs = {}
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in SKIP_DIRS and not NEVER.search(d))
        for fn in sorted(filenames):
            if not fn.endswith(".lean") or NEVER.search(fn):
                continue
            p = Path(dirpath) / fn
            rel = p.relative_to(root).as_posix()
            if rel.startswith("packs/"):
                module = pack_proof_module(root, p)
                if module is not None and (proof_dirs is None or {"claims", "profiles"} <= proof_dirs):
                    pack_proofs[rel] = module.relative_to(root).as_posix()
                else:
                    refusals.append({"rule": "lean_outside_roots", "path": rel,
                                     "why": "the pack proof has no byte-identical linked module in the proof roots"})
            elif proof_dirs is None or any(rel == d + ".lean" or rel.startswith(d + "/") for d in proof_dirs):
                files.append(p)
            else:
                refusals.append({"rule": "lean_outside_roots", "path": rel,
                                 "why": "a .lean file outside the lean_lib roots the base commit declares"})
    cache = Path(a.cache) if a.cache else None
    writer = None
    if a.cache_mode == "write":
        if a.event == "push" and a.ref == "refs/heads/main" and a.commit:
            writer = {"run": a.run_id, "commit": a.commit, "event": a.event, "ref": a.ref}
        else:
            print("lean_check: cache-mode write on %s %s: not a push to main, so nothing is written" % (a.event, a.ref or "-"))
    index = {} if a.cache_index else None
    output_index = {} if a.write_cache_index else None
    if a.cache_index:
        raw = cached_bytes(Path(a.cache_index), a.cache_index_sha256)
        if raw is not None:
            index = json.loads(raw)
            if not isinstance(index, dict):
                return 2
    results, untrusted = check_tree(files, root, lean, version_line, cache, a.run_id, claims, binding, premises_allowed,
                                    premises_sha, writer, a.main_ref, timeout_s, index, output_index, jobs)
    for rel in untrusted:
        print("CACHE untrusted entry for %s (not written by a main push with this script, or its commit is not on main): checked again" % rel)
    failed = [r for r in results if r["result"] != "pass"]
    not_finished = sum(1 for r in results if "lean_not_finished" in (r.get("why_codes") or []))
    per_claim = {}
    for r in results:
        for name, ax in (r.get("axioms") or {}).items():
            cid = claim_of(name)
            if cid:
                pc = per_claim.setdefault(cid, {"constants": [], "axioms": set(), "statement_sha256": {}, "failed": False})
                pc["constants"].append(name)
                pc["axioms"] |= set(ax)
                pc["statement_sha256"][name] = (r.get("statements") or {}).get(name)
                pc["failed"] |= r["result"] != "pass"
    if binding == "exact":
        certified = sorted(c for c, v in per_claim.items() if v["constants"] and not v["failed"])
        reason = None
    else:
        certified, reason = [], NO_BINDING
    per_claim = {c: {"constants": sorted(v["constants"]), "axioms": sorted(v["axioms"]), "file_failed": v["failed"],
                     "statement_sha256": v["statement_sha256"]} for c, v in sorted(per_claim.items())}
    report = {"schema": "rebuild.lean-check/v2", "lean": lean, "lean_version": version_line, "lean_args": list(LEAN_ARGS),
              "files": len(results), "passed": len(results) - len(failed), "failed": len(failed),
              "not_finished": not_finished, "lean_timeout_s": timeout_s,
              "cached_hits": sum(1 for r in results if "cached" in r), "results": results, "per_claim": per_claim,
              "claims_certified": len(certified), "claims_certified_ids": certified, "claims_certified_reason": reason,
              "claims_total": len(claims) if claims is not None else None, "statement_binding": binding,
              "claims_file_sha256": hashlib.sha256(Path(a.claims).read_bytes()).hexdigest() if a.claims else None,
              "premises_manifest_sha256": premises_sha, "premises_admitted": sorted(premises_allowed),
              "premises_problems": premises_problems, "cache_mode": a.cache_mode, "cache_untrusted": untrusted,
              "script_sha256": SELF_SHA, "refusals": refusals,
              "proof_roots": sorted(proof_dirs) if proof_dirs is not None else None}
    if pack_proofs:
        report["pack_proof_modules"] = pack_proofs
    Path(a.out).write_text(json.dumps(report, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    for p in premises_problems:
        print("PREMISES " + p)
    for cid, v in per_claim.items():
        print("CLAIM %s: %d constant(s), axioms [%s]%s" % (cid, len(v["constants"]), ", ".join(v["axioms"]),
                                                         " (a file failed)" if v["file_failed"] else ""))
    for r in results:
        print("%-5s %s%s" % (r["result"].upper(), r["file"], (" (" + r["cached"] + ")") if "cached" in r else
                             (" - " + r["why"]) if "why" in r else ""))
    print("lean_check: %d files, %d passed, %d failed%s, %d cached hits; claims certified %d/%s%s (Lean %s%s)" % (
        report["files"], report["passed"], report["failed"],
        " (%d not finished within the bound)" % not_finished if not_finished else "", report["cached_hits"],
        report["claims_certified"], report["claims_total"] if report["claims_total"] is not None else "-",
        " - " + reason if reason else "", LEAN_VERSION,
        "; bound %d s, not %d s" % (timeout_s, LEAN_TIMEOUT_S) if timeout_s != LEAN_TIMEOUT_S else ""))
    for r in refusals:
        print("REFUSED %s %s (%s)" % (r["rule"], r["path"], r["why"]))
    if writer is not None and a.write_cache_index and not failed and not refusals:
        publish(Path(a.write_cache_index), json.dumps(output_index, sort_keys=True).encode())
    return 1 if failed or refusals else 0


if __name__ == "__main__":
    sys.exit(main())
