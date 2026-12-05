#!/usr/bin/env python3
"""The K1 module closure gate: a premise ledger covers the code a claim rests on, with no whole-tree pin.

    python3 -I -B ci/tools/premise_closure.py --repo TREE --out REPORT.json [--closures CLOSURES.json]

For each row of CLOSURES.json (a row is {"claim", "code", "crate_root", "crate_dir"}), the claim's premises must pin
exactly the code directory, must not pin a strict ancestor of it, and the Rust under the code directory may reach only
modules, files and includes a reachable premise pins. The point: after a K1 premise is narrowed to kernel/src/k1, this
row refuses a k1 that starts to lean on unpinned code (kernel/src/eval, the crate root, an unpinned include) even
though tree_check stays green, and it refuses a premise widened back to a whole-tree pin.

Reads. The head tree's premises/PREMISES.json and every requirements.json manifest, with tree_check.py's own readers
(load, no_repeats, real_path_under and the excluded roots), so both tools read the ledger the same way. The CLOSURES
list defaults to the gate's own ci/closure/CLOSURES.json, never the head's.

For each row the pinned set is the in-repo artefact paths of every premise in the transitive union through children
from the row's claim -- the same `eff` closure tree_check takes for debt and status. A git-tree premise pins a
directory, a file premise pins a file; commit and external premises add nothing. The crate roots are the row's crate
root and its sibling main.rs/lib.rs, those present (Cargo builds both as crates of one package). A crate module X is
pinned when X is the code directory's own module, or every root that declares the code module (the row's own root
when none does) declares X with a depth-0 plain `mod X;` line, and the sibling <X>.rs is a pinned file that declares
no `mod`. The tool reads every crate root, scans every .rs file under the code directory and, transitively, every
pinned file a scanned path reaches, with a lexer that drops line and nested block comments, string, byte, C-string,
raw-string and char literals and lifetimes, and reads a raw identifier r#name as name. A char literal is one character
or exactly one backslash sequence, then its closing quote; any other quote is setup, so no literal Rust reads as closed
can carry the scrubber past code.

Refusals, each a [rule, path] pair (a line and a target also go in the report for people):
  closure-root-missing   [rule, claim]      a CLOSURES claim is in no head manifest
  closure-code-unpinned  [rule, code dir]   no reachable git-tree premise pins exactly the code directory
  closure-wide-pin       [rule, premise id] a reachable git-tree premise pins a strict ancestor of the code directory
  closure-crate-path     [rule, file]       a path whose walk reaches an unpinned X at the crate root (crate::X, a super
                                            chain to the root, self::super::.., a group item such as super::{super::X},
                                            crate::*, crate::{self ..}, crate as ..), or one the walk cannot classify:
                                            a path head is crate, super, self ::, $crate or a leading `::`, and every
                                            occurrence must be a walked path or a visibility (pub(crate), pub(super),
                                            pub(in ..)); a segment after `::` that is not a name, self, super, a group,
                                            * or generic arguments (a `$` fragment) refuses; extern crate (in a scanned
                                            file or a crate root); the package's own lib crate name (from
                                            <crate_dir>/Cargo.toml); a macro invocation whose name is a `$` fragment, or
                                            is neither defined by a macro_rules! under the code directory nor in
                                            STD_MACROS; and, in every file the scan or the outside walk reads, a path
                                            group (a `{` after `::`) outside a use item, or one in a use item where
                                            anything but `as` and one name, or `as _`, follows an item's first path
                                            before its `,` or the group's `}` (a group inside a group is held the
                                            same way), or a use tree nested more than USE_DEPTH (64) groups deep, by
                                            a count the tool keeps. A use item begins only at a `use` where an item
                                            may begin (the file's start, or directly after a `;`, a brace, an
                                            attribute's closing `]` or a visibility), and not at a `use` followed by
                                            `<`. Under the code directory and outside every refused group, a `use` that
                                            is no raw identifier, is not followed by `<` and stands where no item may
                                            begin is refused (`use (where no item may begin)`): a macro fragment is no
                                            visibility, so a `use` directly after one, and a fragment whose own name is
                                            `use`, is refused, strict on purpose. Under the code directory and outside
                                            every refused group, a use item whose tree the tool cannot read whole as a
                                            use tree is refused (`use (a tree the tool cannot read whole)`), unless a
                                            group of that same item is refused: then that group's own record stands, and
                                            no second one is added. Under the code directory a `use` that is no raw
                                            identifier, is directly followed by `<` and stands inside the brackets of a
                                            macro invocation (an identifier that is no keyword, or a raw one, then `!`,
                                            then an opening bracket of any of the three kinds; every item to its
                                            matching close, nested brackets included), wherever that invocation stands,
                                            a macro_rules! body among the places, is refused (`use (before < inside an
                                            invocation's brackets)`), inside a refused group as outside one; read in a
                                            pass of its own over the file's items, it begins no use item, as before.
                                            Every other `use` before `<` is left as it was: at a macro_rules! body's own
                                            level, in plain code, and in every file outside the code directory.
                                            A refused group gives one refusal under this rule (two refused groups
                                            on one line of one file are one record of the report, and one pair); what
                                            stands inside it is then read as the base tool read it, and what that
                                            reading refuses is refused under its own rule name; but a group
                                            nested more than USE_DEPTH (64) groups deep in a walked path is not walked,
                                            whatever the group around it is refused for: a path head inside it gives no
                                            record of its own and no file is scanned through it. It lies inside a
                                            refused group, and that group's refusal stands for the run. A refusal the
                                            base's tool gives at a file only such a path reaches is then not given; the
                                            run is refused either way
  closure-mod            [rule, file]       a `mod` declaration resolving outside the pinned set; in a scanned file or a
                                            crate root, an attribute naming `path` anywhere inside it (#[path],
                                            cfg_attr(.., path = ..)), an attribute a macro builds (`$` inside it), or a
                                            cfg_attr on a `mod`; at a crate root, the code module declared any way but
                                            a depth-0 plain `mod k1;`
  closure-include        [rule, file]       in a scanned file, outside every refused path group and every macro_rules!
                                            body, every include! (code taken from another file); and an
                                            include_str!/include_bytes! other than: one string literal (a byte literal
                                            is none) in round brackets whose written text holds no NUL, no other
                                            character below U+0020 and no U+007F (a control character, tested before any
                                            path is joined), does not begin or end with a slash, holds, cut at its
                                            slashes, no empty part and no part that is one full stop (a part of two full
                                            stops is kept and steps to the folder above; the test is on the written
                                            text, before any path is joined), and whose text joined to the writing
                                            file's folder is a file under the code directory that the tree holds (each
                                            step of the path, its parts as written, by lstat, no link, a regular file at
                                            the end); or include_str! of an INCLUDE_ALLOW target in the
                                            CARGO_MANIFEST_DIR form, its literal exactly one slash and then the target's
                                            path below the crate folder, while a premise pins it and that the tree holds
                                            the same way. An include macro inside a macro_rules! body refuses. A use
                                            item that names one of the five names of FORM_NAMES (include, include_str,
                                            include_bytes, concat, env) as a path's last name (renamed or not) or in a
                                            group, or gives one of them as a new name after `as`, refuses; strict on
                                            purpose, a last name or a new name that is a module of such a name refuses
                                            with it (this rule tests no name on the way to the last name; an item there
                                            that is include, include_str or include_bytes is read by the scan's pass
                                            below, under its exemptions, as every other item is). In a scanned
                                            file, outside every refused path group, a macro_rules! definition whose name
                                            is one of the five, or whose name is not written as a name (one identifier
                                            item of the lexer directly after `macro_rules!`), refuses. In a scanned
                                            file, read over every item of the lexer's list in a pass of its own, an item
                                            that is include, include_str or include_bytes (r#name reads as name) and is
                                            not the name of an invocation (the name, then `!`, then an opening bracket)
                                            refuses (`NAME (an include macro's name where no invocation is written)`,
                                            the name as the scan reads it), inside a macro_rules! body and an
                                            invocation's brackets as outside them, and after a fragment's `$`. No such
                                            record is given by the scan's pass for: the item a use-item refusal above is
                                            recorded at, a last name or a new name (for a group member `self`, the path's
                                            last name before the group, the name that refusal names); the name of a
                                            macro_rules! definition refused above for being one of the five (where the
                                            outside walk also reads the file and the name is include, the walk's name
                                            record stands beside the scan's refusal at that line);
                                            an item inside a refused
                                            path group; and each item of a `use` refused above, under closure-crate-path,
                                            for where it stands or as
                                            a tree the tool cannot read whole, from that `use` to its end by use_items'
                                            end rule. A `use` refused for a `<` after it inside an invocation's brackets
                                            opens no such silence. Any include! at a crate root (`include` then `!`);
                                            there, outside every refused group, the item include anywhere else refuses
                                            with the reason above.
                                            A string literal whose written text holds a backslash (normal or
                                            raw, in either form) is refused where the literal is read, before any path
                                            is resolved from it: the gate reads a literal's written text and the
                                            compiler its decoded value, so the gate refuses and never decodes
  closure-root-macro     [rule, crate root] a crate root holds macro_rules! or an attribute naming macro_use (textual
                                            macros reach k1)
  closure-impl           [rule, file]       in a crate file outside the code directory (walked from every crate root's
                                            mod tree, pinned files included), and in a macro_rules! body or a macro
                                            invocation's brackets under it (they expand where the macro is invoked;
                                            impl_in_type says which `impl` is a type there), an impl header whose
                                            self type is not a
                                            bare name (generic arguments allowed) that the same file defines with
                                            struct, enum or union in the same brace scope, as an item in plain code
                                            (outside every macro invocation's brackets and macro_rules! body, after
                                            the start of a scope, a `;` or a `}`, with no outer attribute before it
                                            naming cfg or cfg_attr: defined_here); an impl header whose self type is
                                            a bare name that a use item of the same file brings in (a path's last
                                            name or a rename), whatever the file defines; an impl header holding `$`
                                            (but the one TYPE_MACROS arm shape); a TYPE_MACROS macro whose bytes are
                                            not its pin. Any module of a crate can hold an impl for any type of it, so
                                            a method or trait impl on a k1 type written elsewhere would reach code k1
                                            never names.
  closure-cargo          [rule, file]       the package builds from more than its own .rs files: a non-empty dependency
                                            table (any spelling, or under [target]), a build/links/metabuild/workspace
                                            key in [package], a target `path`, [workspace]/[patch]/[replace] in the
                                            crate manifest, `workspace = true` anywhere in it, <crate_dir>/build.rs,
                                            [patch]/[replace]/dependencies in the repo root's Cargo.toml, a
                                            .cargo/config(.toml) at the repo root or the crate directory, a
                                            rust-toolchain file or a rust-toolchain.toml other than channel =
                                            RUST_CHANNEL with profile/components, a Cargo-discovered target
                                            directory (src/bin, tests, examples, benches) or an auto* key in
                                            [package] (cargo_check).
                                            A dependency's proc macro or a build script could emit an impl on a k1
                                            type that no file of the tree holds. No <crate_dir>/Cargo.toml: nothing
                                            is judged here (Cargo cannot build the crate).

The outside walk (closure-impl's files) also refuses, fail-closed: a `mod` it cannot resolve to exactly one file, a
`mod` named by a `$` fragment (closure-mod), an attribute naming `path`, or a cfg_attr or `$`-built attribute on a
`mod` (closure-mod), and any include! (closure-include). include_str!/include_bytes! there are data reads, not code, and
are not judged here. Outside every refused group it also refuses the item include wherever no invocation is written
(closure-include, with the scan's reason). The use-item rule runs in the scan alone: here and at a crate root, the
name include in a use item that names it (its last name or new name, or the path's last name before a group member
`self`) gives the record above unless the scan reads the same file and refuses a use item of it naming include; then
that refusal stands and no second one. A file both the scan and this walk read, and a crate root, give one record
per name per line for a name standing where no invocation is written: the same rule and reason, joined by the
report's own dedup. But at a crate root, where the name include is followed by its `!` and no opening bracket,
outside every refused group, the root reader's own record (`include! at a crate root`) and this walk's name record
both stand, at one line: each reader keeps its own test.

Exit 0: no refusal. 1: a refusal. 2: setup, and no report written (malformed JSON or TOML, a repeated key, an unknown
key in a row of CLOSURES, a symlink on a read path, a .rs file that is not UTF-8, an unterminated literal or comment, a
quote that opens neither a char literal nor a lifetime, a manifest or toolchain file nested too deep for the tool's TOML
reader, an --out that is a link, a folder, or in a folder that does not stand or that this process cannot write, any
read fault, or a write fault: a fault while the report is written, which comes after every file was judged). The claims
manifest is read through the tree gate's own reader and is not parsed here: nested too deep for that reader it ends the
run with exit 2 and that reader's line. A setup line is one line: each control character in it is written as a code. The
report is written whole or not at all: to a new file beside the --out path, then one rename onto it. The report schema
is assure-core.premise-closure/v1."""
import argparse
import hashlib
import json
import os
import stat
import sys
import tempfile
import tomllib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))   # -I drops the script's own directory; tree_check is beside it
import tree_check as tc   # the gate copy's readers: load, no_repeats, real_path_under, the excluded roots, the ledger

GATE = Path(__file__).resolve().parents[2]
REPORT_SCHEMA = "assure-core.premise-closure/v1"
CLOSURE_KEYS = {"claim", "code", "crate_root", "crate_dir"}
RULES = ("closure-root-missing", "closure-code-unpinned", "closure-wide-pin", "closure-crate-path", "closure-mod",
         "closure-include", "closure-root-macro", "closure-impl", "closure-cargo")
# Cargo's dependency tables, each spelling it reads (the underscore forms are its older aliases).
CARGO_DEP_TABLES = ("dependencies", "dev-dependencies", "dev_dependencies", "build-dependencies", "build_dependencies")
# Cargo's target tables: a `path` in one moves a crate root away from src/main.rs and src/lib.rs.
CARGO_TARGET_TABLES = ("lib", "bin", "example", "test", "bench")
# The target directories Cargo discovers without a manifest entry, and the [package] keys that steer that discovery.
CARGO_AUTO_DIRS = ("src/bin", "tests", "examples", "benches")
CARGO_AUTO_KEYS = ("autobins", "autolib", "autotests", "autoexamples", "autobenches")
# The pinned Rust release (rust-toolchain.toml's channel; the suite hosts carry exactly this one). Change by ruling only.
RUST_CHANNEL = "1.99.1"
INCLUDE_MACROS = ("include", "include_str", "include_bytes")
# The five names an include's forms use: a macro_rules! definition that takes one, and a use item that names one or
# gives one as a new name, are refused.
FORM_NAMES = ("include", "include_str", "include_bytes", "concat", "env")
# The target text of a refused path group's record.
GROUP_TARGET = "a path group outside a use item, or a use item's group that holds more than a path and a rename"
# The type-defining macros an outside file may use, by (repo file, macro name, sha256 of the macro's text). The text is
# the file's bytes from the `macro_rules` of `macro_rules! NAME` to the bracket that closes the macro's outer bracket,
# inclusive (UTF-8, as read). While the bytes match: inside that macro the one impl header allowed is exactly
# `impl $N {`, where the same arm's matcher binds `$N:ident` and its body declares enum/struct/union `$N`; and in that
# file only, the first name after `NAME! {` (past #[...] attributes) counts as a type the file defines at the
# invocation's scope. Bytes that differ refuse until re-ruled. Extend by name only.
TYPE_MACROS = frozenset({("kernel/src/eval/types.rs", "spelled",
                          "cfb9f7e5b69a23e6040a8c363dae5fe46f87cc0e7ffed5b69368be37a4aff985")})
# The std macros a scanned file may invoke by name: those the real kernel/src/k1 files invoke (format, matches, panic,
# vec), plus write and the assert family. Any other macro not defined by a macro_rules! under the code directory is
# refused, since its body can expand to a path the walk never sees. Extend by name only.
STD_MACROS = frozenset({"format", "matches", "panic", "vec", "write", "assert", "assert_eq", "assert_ne",
                        "debug_assert", "debug_assert_eq", "debug_assert_ne"})
# The includes outside the code directory a scanned file may make, by (macro, repo path), each only in the
# concat!(env!("CARGO_MANIFEST_DIR"), "...") form and only while a premise pins the target: the K1 refusal table and
# the data file of the file outcome's lists.
INCLUDE_ALLOW = frozenset({("include_str", "kernel/vocab/K1-REFUSALS.json"),
                           ("include_str", "kernel/vocab/SYNTAX-DATA.json")})
# Rust's keywords: a `::` after one of these (other than the path segments self, Self, super, crate) starts a path at
# the extern prelude (`use ::x`, `as ::x`, `in ::x`), never continues one.
KEYWORDS = frozenset("as async await break const continue crate dyn else enum extern false fn for gen if impl in let "
                     "loop match mod move mut pub ref return self Self static struct super trait true type unsafe use "
                     "where while abstract become box do final macro override priv try typeof unsized virtual "
                     "yield".split())
PATH_KEYWORDS = frozenset({"self", "Self", "super", "crate"})
EXTERN_NAMES = frozenset({"std", "core", "alloc"})


class SetupError(Exception):
    pass


# -- the Rust lexer: a scrubbed copy of a .rs file, one character per character (newlines kept, so an offset maps to a
#    line), with comments, string/byte/C-string/raw-string/char literals and lifetimes blanked to spaces, and a raw
#    identifier's r# blanked so r#name reads as name

def scrub(text: str, where: str) -> str:
    out, i, n = [], 0, len(text)

    def blank(s):
        out.append("".join("\n" if c == "\n" else " " for c in s))

    while i < n:
        c = text[i]
        if c == "/" and i + 1 < n and text[i + 1] == "/":   # line comment
            j = text.find("\n", i)
            j = n if j < 0 else j
            blank(text[i:j])
            i = j
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":   # block comment (nested)
            depth, j = 1, i + 2
            while j < n and depth:
                if text[j] == "/" and j + 1 < n and text[j + 1] == "*":
                    depth += 1
                    j += 2
                elif text[j] == "*" and j + 1 < n and text[j + 1] == "/":
                    depth -= 1
                    j += 2
                else:
                    j += 1
            if depth:
                raise SetupError(f"{where}: an unterminated block comment")
            blank(text[i:j])
            i = j
            continue
        if c.isdigit():   # a number with its suffix (1r#"..."# is the number 1r, then #, a string and #)
            j = i
            while j < n and (text[j].isalnum() or text[j] == "_"):
                j += 1
            out.append(text[i:j])
            i = j
            continue
        if c.isalpha() or c == "_":   # an identifier, a raw identifier, or a raw/byte/C string or byte char prefix
            j = i
            while j < n and (text[j].isalnum() or text[j] == "_"):
                j += 1
            tok = text[i:j]
            if tok == "r" and j + 1 < n and text[j] == "#" and ident_start(text[j + 1]):   # r#name reads as name
                k = j + 1
                while k < n and (text[k].isalnum() or text[k] == "_"):
                    k += 1
                out.append("  " + text[j + 1:k])
                i = k
                continue
            if tok in ("r", "br", "rb", "cr") and j < n and text[j] in '"#':
                k = raw_string_end(text, j, where)
                blank(text[i:k])
                i = k
                continue
            if tok in ("b", "c") and j < n and text[j] == '"':
                k = string_end(text, j, where)
                blank(text[i:k])
                i = k
                continue
            if tok == "b" and j < n and text[j] == "'":
                k = char_or_life_end(text, j, where)
                blank(text[i:k])
                i = k
                continue
            out.append(tok)
            i = j
            continue
        if c == '"':
            k = string_end(text, i, where)
            blank(text[i:k])
            i = k
            continue
        if c == "'":
            k = char_or_life_end(text, i, where)
            blank(text[i:k])
            i = k
            continue
        out.append(c)
        i += 1
    return "".join(out)


def string_end(text: str, i: int, where: str) -> int:
    n, j = len(text), i + 1   # text[i] == '"'
    while j < n:
        if text[j] == "\\":
            j += 2
            continue
        if text[j] == '"':
            return j + 1
        j += 1
    raise SetupError(f"{where}: an unterminated string literal")


def raw_string_end(text: str, i: int, where: str) -> int:
    n = len(text)   # text[i] is the first '#' or the '"' of a raw string
    h = 0
    while i < n and text[i] == "#":
        h += 1
        i += 1
    if i >= n or text[i] != '"':
        raise SetupError(f"{where}: a malformed raw string")
    close = '"' + "#" * h
    j = text.find(close, i + 1)
    if j < 0:
        raise SetupError(f"{where}: an unterminated raw string literal")
    return j + len(close)


def ident_start(c: str) -> bool:
    return c.isalpha() or c == "_"


HEX = frozenset("0123456789abcdefABCDEF")
ONE_CHAR_SEQ = frozenset("nrt\\0'\"")   # the one-character backslash sequences: \n \r \t \\ \0 \' \"


def backslash_seq_end(text: str, j: int, where: str) -> int:
    """text[j] == "\\" inside a char or byte literal: the index just after exactly one backslash sequence (\\n \\r \\t
    \\\\ \\0 \\' \\", \\xHH or \\u{...}); anything else is setup."""
    n = len(text)
    c = text[j + 1] if j + 1 < n else ""
    if c in ONE_CHAR_SEQ:
        return j + 2
    if c == "x" and j + 3 < n and text[j + 2] in HEX and text[j + 3] in HEX:
        return j + 4
    if c == "u" and j + 2 < n and text[j + 2] == "{":
        k = j + 3
        while k < n and (text[k] in HEX or text[k] == "_"):
            k += 1
        if k > j + 3 and k < n and text[k] == "}":
            return k + 1
    raise SetupError(f"{where}: a char literal whose backslash sequence is not one Rust reads")


def char_or_life_end(text: str, i: int, where: str) -> int:
    """text[i] == "'": a char literal 'c' / '\\n' or a lifetime 'a (or 'r#a). Both are blanked; the end differs. A
    backslash char literal is exactly one backslash sequence then the closing quote; a quote that opens neither is
    setup, so the scrubber can never run on past a literal Rust reads as closed."""
    n = len(text)
    if i + 1 >= n:
        raise SetupError(f"{where}: an unterminated char literal")
    c = text[i + 1]
    if c == "\\":   # a backslash char literal: one sequence, then the closing quote
        k = backslash_seq_end(text, i + 1, where)
        if k < n and text[k] == "'":
            return k + 1
        raise SetupError(f"{where}: a char literal is one backslash sequence and its closing quote")
    if i + 2 < n and text[i + 2] == "'" and c not in "'\n\r\t":   # a one-character char literal 'c'
        return i + 3
    j = i + 1   # a lifetime or a label: ' then an identifier ('r#name for a raw one)
    if text.startswith("r#", j) and j + 2 < n and ident_start(text[j + 2]):
        j += 2
    if j < n and ident_start(text[j]):
        while j < n and (text[j].isalnum() or text[j] == "_"):
            j += 1
        if j < n and text[j] == "'":
            raise SetupError(f"{where}: a char literal of more than one character")
        return j
    raise SetupError(f"{where}: a quote that opens neither a char literal nor a lifetime")


# -- lexical items over the scrubbed text (identifiers, ::, and the punctuation the parser needs), each with its offset

def lex_items(scrubbed: str):
    toks, i, n = [], 0, len(scrubbed)
    while i < n:
        c = scrubbed[i]
        if c.isspace():
            i += 1
            continue
        if c.isalpha() or c == "_":
            j = i
            while j < n and (scrubbed[j].isalnum() or scrubbed[j] == "_"):
                j += 1
            toks.append((scrubbed[i:j], i))
            i = j
            continue
        if c == ":" and i + 1 < n and scrubbed[i + 1] == ":":
            toks.append(("::", i))
            i += 2
            continue
        toks.append((c, i))
        i += 1
    return toks


def line_of(text: str, off: int) -> int:
    return text.count("\n", 0, off) + 1


OPEN, CLOSE = frozenset("([{"), frozenset(")]}")


def attr_span(toks, i: int):
    """At a `#`: (the index of the first item inside the brackets, the index just after the closing `]`) for an outer
    `#[...]` or inner `#![...]` attribute, else None."""
    nt, j = len(toks), i + 1
    if j < nt and toks[j][0] == "!":
        j += 1
    if j >= nt or toks[j][0] != "[":
        return None
    depth, k = 0, j
    while k < nt:
        t = toks[k][0]
        if t in OPEN:
            depth += 1
        elif t in CLOSE:
            depth -= 1
            if depth == 0:
                return j + 1, k + 1
        k += 1
    return j + 1, nt


def item_after(toks, k: int):
    """The first item after any further attributes and a visibility (pub, pub(...)): what an attribute applies to."""
    nt = len(toks)
    while k < nt:
        t = toks[k][0]
        if t == "#" and attr_span(toks, k):
            k = attr_span(toks, k)[1]
            continue
        if t == "pub":
            k += 1
            if k < nt and toks[k][0] == "(":
                while k < nt and toks[k][0] != ")":
                    k += 1
                k += 1
            continue
        return t
    return None


def bracket_end(toks, i: int) -> int:
    """toks[i] opens a bracket: the index just after its matching close (or the end)."""
    depth, k = 0, i
    while k < len(toks):
        t = toks[k][0]
        if t in OPEN:
            depth += 1
        elif t in CLOSE:
            depth -= 1
            if depth == 0:
                return k + 1
        k += 1
    return k


def is_visibility(toks, i: int) -> bool:
    """toks[i] (crate or super) is a whole visibility: pub(crate), pub(super), pub(in crate), pub(in super)."""
    at = lambda k: toks[k][0] if 0 <= k < len(toks) else None
    if at(i + 1) != ")":
        return False
    return (at(i - 1) == "(" and at(i - 2) == "pub") or (at(i - 1) == "in" and at(i - 2) == "(" and at(i - 3) == "pub")


def leading_colons(prev, nxt) -> bool:
    """A `::` that starts a path at the extern prelude: at the start of a file, after punctuation, or after a keyword
    other than a path segment (`use ::x`, `as ::x`); after `>` or `)` only when a crate name follows (impl<T> ::std)."""
    if prev is None:
        return True
    if prev in (">", ")"):
        return nxt in EXTERN_NAMES
    if ident_start(prev[0]):
        return prev in KEYWORDS and prev not in PATH_KEYWORDS
    return True


def angle_end(toks, j: int) -> int:
    """toks[j] == "<": the index just after its matching `>` (a `>` right after `-` is an arrow, not a close)."""
    depth, k = 0, j
    while k < len(toks):
        t = toks[k][0]
        if t == "<":
            depth += 1
        elif t == ">" and not (k > 0 and toks[k - 1][0] == "-"):
            depth -= 1
            if depth == 0:
                return k + 1
        k += 1
    return k


def macro_span(toks, name: str):
    """Each `macro_rules! NAME {..}` (any bracket) in a file: (index of macro_rules, index after the closing bracket)."""
    out = []
    for k in range(len(toks) - 3):
        if toks[k][0] == "macro_rules" and toks[k + 1][0] == "!" and toks[k + 2][0] == name \
                and toks[k + 3][0] in OPEN:
            out.append((k, bracket_end(toks, k + 3)))
    return out


def macro_text_sha(text: str, toks, span) -> str:
    """The sha256 of a macro's text: from its `macro_rules` to its closing bracket, inclusive (TYPE_MACROS's rule)."""
    k, end = span
    return hashlib.sha256(text[toks[k][1]:toks[end - 1][1] + 1].encode("utf-8")).hexdigest()


def macro_arms(toks, span):
    """A macro_rules!'s arms as (matcher open, matcher end, body open, body end) item indices; [] when its body is not
    a plain list of `(matcher) => {body}` arms (then no impl in it is allowed)."""
    mk, mend = span
    pos, arms = mk + 4, []
    while pos < mend - 1:
        if toks[pos][0] not in OPEN:
            return []
        mclose = bracket_end(toks, pos)
        if not (mclose + 2 < mend and toks[mclose][0] == "=" and toks[mclose + 1][0] == ">"
                and toks[mclose + 2][0] in OPEN):
            return []
        bclose = bracket_end(toks, mclose + 2)
        arms.append((pos, mclose, mclose + 2, bclose))
        pos = bclose
        if pos < mend - 1 and toks[pos][0] == ";":
            pos += 1
    return arms


def type_macro_arm_ok(toks, arms, k: int, name: str) -> bool:
    """`impl $name` at toks[k] lies in an arm whose matcher binds `$name:ident` and whose body declares
    enum/struct/union `$name`."""
    for mopen, mclose, bopen, bclose in arms:
        if not bopen < k < bclose:
            continue
        binds = any(toks[i][0] == "$" and toks[i + 1][0] == name and toks[i + 2][0] == ":" and toks[i + 3][0] == "ident"
                    for i in range(mopen, mclose - 3))
        declares = any(toks[j][0] in ("enum", "struct", "union") and toks[j + 1][0] == "$" and toks[j + 2][0] == name
                       for j in range(bopen, bclose - 2))
        return binds and declares
    return False


def macro_contexts(text: str, toks):
    """Each item's macro context: "args" inside a macro invocation's brackets (another macro can rearrange those
    items into any shape), else "macro" inside a macro_rules! definition (its body is items that expand elsewhere),
    else "plain"."""
    ctx = ["plain"] * len(toks)
    for k in range(len(toks) - 3):
        if toks[k][0] == "macro_rules" and toks[k + 1][0] == "!" and toks[k + 3][0] in OPEN:
            for x in range(k + 3, bracket_end(toks, k + 3)):
                ctx[x] = "macro"
    for k in range(len(toks) - 2):
        t, off = toks[k]
        raw = off >= 2 and text[off - 2:off] == "r#"
        if t != "macro_rules" and ident_start(t[0]) and (raw or t not in KEYWORDS) and toks[k + 1][0] == "!" \
                and toks[k + 2][0] in OPEN:
            for x in range(k + 2, bracket_end(toks, k + 2)):
                ctx[x] = "args"
    return ctx


def impl_in_type(toks, k: int, ctx: str = "plain") -> bool:
    """`impl` at toks[k] is `impl Trait` in a type position, not an impl block. In plain code an item can never
    follow `:`, `->`, `<`, `&`, `&mut`, `dyn` or `=`, so `impl` there is a type. In a macro_rules! body only `:` and
    `->` count: a repetition (`)+`, `)*`, `)?`) or another item can stand right before an impl block there. Inside a
    macro invocation's brackets nothing counts: the invoked macro may drop the item before `impl`. `+` never counts:
    `+ impl` begins no type."""
    if ctx == "args":
        return False
    prev = toks[k - 1][0] if k else None
    arrow = prev == ">" and k >= 2 and toks[k - 2][0] == "-"
    if ctx == "macro":
        return prev == ":" or arrow
    return prev in (":", "<", "&", "dyn", "mut", "=") or arrow


def macro_bodies(toks):
    """The item indices inside a macro_rules! definition's outer bracket, whatever bracket of an invocation also holds
    them (macro_contexts gives such an item "args")."""
    inside = set()
    for k in range(len(toks) - 3):
        if toks[k][0] == "macro_rules" and toks[k + 1][0] == "!" and toks[k + 3][0] in OPEN:
            inside.update(range(k + 3, bracket_end(toks, k + 3)))
    return inside


def is_name(t: str) -> bool:
    """One identifier item that is not a keyword."""
    return ident_start(t[0]) and t not in KEYWORDS


USE_DEPTH = 64   # the deepest a use tree's groups may nest; a deeper tree is refused by this count


def item_start(text: str, toks, k: int) -> bool:
    """toks[k] stands where an item may begin: at the file's start, or directly after a `;`, an opening or closing
    brace, an attribute's closing `]`, or a visibility (`pub`, or the `)` that closes `pub(...)`)."""
    if k == 0:
        return True
    p = toks[k - 1][0]
    if p in (";", "{", "}", "pub"):
        return True
    if p == "]":   # an attribute's closing bracket: its `[` follows `#` or `#!`
        d, q = 0, k - 1
        while q >= 0:
            if toks[q][0] in CLOSE:
                d += 1
            elif toks[q][0] in OPEN:
                d -= 1
                if d == 0:
                    break
            q -= 1
        return q >= 1 and toks[q][0] == "[" and (toks[q - 1][0] == "#" or (toks[q - 1][0] == "!" and q >= 2
                                                                            and toks[q - 2][0] == "#"))
    if p == ")":   # pub(crate), pub(super), pub(self), pub(in path)
        d, q = 0, k - 1
        while q >= 0:
            if toks[q][0] in CLOSE:
                d += 1
            elif toks[q][0] in OPEN:
                d -= 1
                if d == 0:
                    break
            q -= 1
        return q >= 1 and toks[q][0] == "(" and toks[q - 1][0] == "pub"
    return False


def use_items(text: str, toks, unread=None):
    """Every use item of a file: its span, the path groups it holds that are refused, and the names it brings in. A use
    item begins only at a `use` (not `r#use`) where an item may begin (item_start), and not at a `use` directly
    followed by `<`; it runs to the next `;` at bracket depth 0 or the first unmatched closing bracket. After `use`
    the tool admits: a path of names, self, super, crate or $crate joined by `::`, which may end in `::*` or
    `::{group}`, or a bare group or `*`; in a group each item is such a tree, and after an item's first path only `as`
    and one name (an identifier of this lexer that is no keyword), or `as _`, may stand before the item's `,` or the
    group's `}`. A group whose items do not read so is refused, and so is a group nested more than USE_DEPTH groups
    deep (by a count kept here); no leaf or rename inside a refused group is returned. Returns (spans [(use index, end
    index)], refused group openers [index], leaves [(last name, index)], renames [(name, index)]). With a list as
    unread, each use item whose head did not read whole as a use tree is appended to it as (use index, end index)."""
    nt = len(toks)
    at = lambda k: toks[k][0] if k < nt else None
    spans, bad, leaves, renames = [], [], [], []
    FAIL = -1

    def tree(i, close, outer, depth):
        if at(i) == "::":
            i += 1
        if at(i) == "{":
            return group(i, outer, depth + 1)
        if at(i) == "*":
            return i + 1
        prev = outer
        while True:
            t = at(i)
            if t == "$" and at(i + 1) == "crate":
                seg, i = "crate", i + 2
            elif t is not None and ident_start(t[0]) and (t not in KEYWORDS or t in PATH_KEYWORDS):
                seg, i = t, i + 1
            else:
                return FAIL
            if at(i) == "::":
                if at(i + 1) == "{":
                    return group(i + 1, seg, depth + 1)
                if at(i + 1) == "*":
                    return i + 2
                prev = seg
                i += 1
                continue
            leaves.append((prev if seg == "self" and prev else seg, i - 1))   # `a::{self}` brings in a
            if at(i) == "as":
                if at(i + 1) == "_" or (at(i + 1) is not None and is_name(at(i + 1))):
                    if at(i + 1) != "_":
                        renames.append((at(i + 1), i + 1))
                    return i + 2
                return FAIL
            return i

    def group(o, outer, depth):
        close = bracket_end(toks, o) - 1
        if depth > USE_DEPTH:   # deeper than the count allows: refused here, nothing inside read
            bad.append(o)
            return close + 1
        j, ok = o + 1, True
        while j < close:
            j = tree(j, close, outer, depth)
            if j == FAIL or j > close:
                ok = False
                break
            if j == close:
                break
            if at(j) != ",":
                ok = False
                break
            j += 1
        if not ok:
            bad.append(o)
        return close + 1

    for k in range(nt):
        raw = toks[k][1] >= 2 and text[toks[k][1] - 2:toks[k][1]] == "r#"
        if toks[k][0] != "use" or raw or at(k + 1) == "<" or not item_start(text, toks, k):
            continue
        depth, e = 0, k + 1
        while e < nt:
            t = toks[e][0]
            if t in OPEN:
                depth += 1
            elif t in CLOSE:
                if depth == 0:
                    break
                depth -= 1
            elif t == ";" and depth == 0:
                break
            e += 1
        spans.append((k, e))
        r = tree(k + 1, e, None, 0)
        if r == FAIL or r != e:   # the head did not read as a use tree: each outermost group in it is still judged
            if unread is not None:
                unread.append((k, e))
            j = k + 1
            while j < e:
                if toks[j][0] == "{" and toks[j - 1][0] in ("::", "use"):
                    if j not in bad:
                        group(j, None, 1)
                    j = bracket_end(toks, j)   # what stands inside it was judged by group(), or it is refused
                    continue
                j += 1
    inside = set()
    for o in bad:
        inside.update(range(o, bracket_end(toks, o)))
    leaves = [(n, x) for n, x in leaves if x not in inside]
    renames = [(n, x) for n, x in renames if x not in inside]
    return spans, bad, leaves, renames


def path_groups(text: str, toks, unread=None):
    """The path groups of a whole file: (the refused groups as (opener index, index after its close), outermost only;
    the use items' leaves and renames, none from inside a refused group). A group is a `{` after `::`; one outside
    every use item is refused, and so is a group of a use item that use_items refuses. A group inside a refused group
    gives no refusal of its own. With a list as unread, use_items appends to it each use item that did not read
    whole."""
    spans, bad, leaves, renames = use_items(text, toks, unread)
    in_use = [False] * len(toks)
    for u, e in spans:
        for x in range(u, min(e + 1, len(toks))):
            in_use[x] = True
    opens = set(bad)
    for k in range(1, len(toks)):
        if toks[k][0] == "{" and toks[k - 1][0] == "::" and not in_use[k]:
            opens.add(k)
    out, covered = [], -1
    for k in sorted(opens):
        if k < covered:
            continue   # inside a refused group: no second refusal under the group's rule
        covered = bracket_end(toks, k)
        out.append((k, covered))
    return out, leaves, renames


def defined_here(toks, k: int, ctx) -> bool:
    """struct/enum/union at toks[k] stands as an item in plain code: its context is plain (outside every macro
    invocation's brackets and every macro_rules! body), what stands before it (past a visibility and outer attributes)
    is the start of the file or of a brace scope, a `;` or a `}`, and no outer attribute before it names cfg or
    cfg_attr."""
    if ctx[k] != "plain":
        return False
    p = k - 1
    if p >= 0 and toks[p][0] == ")":   # pub(...)
        d, q = 0, p
        while q >= 0:
            if toks[q][0] == ")":
                d += 1
            elif toks[q][0] == "(":
                d -= 1
                if d == 0:
                    break
            q -= 1
        if q >= 1 and toks[q - 1][0] == "pub":
            p = q - 2
    elif p >= 0 and toks[p][0] == "pub":
        p -= 1
    while p >= 0 and toks[p][0] == "]":   # outer attributes, nearest first
        d, q = 0, p
        while q >= 0:
            if toks[q][0] == "]":
                d += 1
            elif toks[q][0] == "[":
                d -= 1
                if d == 0:
                    break
            q -= 1
        inner = q >= 2 and toks[q - 1][0] == "!" and toks[q - 2][0] == "#"
        if not inner and (q < 1 or toks[q - 1][0] != "#"):
            return False
        inside = {t for t, _ in toks[q + 1:p]}
        if "cfg" in inside or "cfg_attr" in inside:
            return False
        if inner:   # an inner attribute #![..] of the file or module opens the items after it
            return True
        p = q - 2
    return p < 0 or toks[p][0] in ("{", ";", "}")


def module_path(rel: str, crate_root_dir: str):
    """The crate module path of a .rs file, as a list of segments below the crate root (mod.rs/main.rs/lib.rs name
    the directory module, every other file its own stem): kernel/src/k1/ingest.rs -> [k1, ingest]; .../k1/mod.rs ->
    [k1]; kernel/src/json.rs -> [json]; kernel/src/main.rs -> []."""
    r = rel[len(crate_root_dir) + 1:] if (crate_root_dir and rel.startswith(crate_root_dir + "/")) else rel
    parts = [p for p in r.split("/") if p]
    fname = parts[-1]
    mods = parts[:-1]
    if fname not in ("mod.rs", "main.rs", "lib.rs"):
        mods = mods + [fname[:-3] if fname.endswith(".rs") else fname]
    return mods


class Closure:
    def __init__(self, tree: Path, code: str, crate_root: str, crate_dir: str, pinned_trees, pinned_files):
        self.tree = tree
        self.code = code
        self.crate_root = crate_root
        self.crate_root_dir = crate_root.rsplit("/", 1)[0] if "/" in crate_root else ""
        self.crate_dir = crate_dir.rstrip("/")
        self.code_module = code.split("/")[-1]
        self.pinned_trees = pinned_trees
        self.pinned_files = pinned_files
        self.crate_mods = {}        # module name -> its <X>.rs repo path, for a plain `mod X;` in every root holding k1
        self.refused = []           # {rule, path, line, target}
        self.uses = []              # the crate/super references found, for the report
        self._declares_mod = {}     # rel -> whether the file declares a `mod`
        self.lib_name = None        # the package's lib crate name, which a bin reaches its lib by
        self.code_macros = set()    # the names a macro_rules! under the code directory defines
        self._gdepth = 0            # how many path groups group() is inside, held to USE_DEPTH

    # -- the pinned set

    def in_pinned_set(self, rel: str) -> bool:
        if rel in self.pinned_files:
            return True
        return any(rel == t or rel.startswith(t + "/") for t in self.pinned_trees)

    def declares_mod(self, rel: str) -> bool:
        if rel not in self._declares_mod:
            toks = lex_items(scrub(self.read(rel), rel))   # a fault here is setup, never "declares no mod"
            self._declares_mod[rel] = any(t == "mod" and k + 1 < len(toks) and toks[k + 1][0] not in ("{",)
                                          for k, (t, _) in enumerate(toks))
        return self._declares_mod[rel]

    def pinned_module(self, x: str):
        """(is x a pinned crate module, the <x>.rs repo path to scan next or None)."""
        if x == self.code_module:
            return True, None
        rs = self.crate_mods.get(x)
        if rs and rs in self.pinned_files and not self.declares_mod(rs):
            return True, rs
        return False, None

    # -- reading a file of the tree (no symlink on the path; UTF-8 only)

    def read(self, rel: str) -> str:
        p = tc.real_path_under(self.tree, rel)
        try:
            data = p.read_bytes()
        except OSError as e:
            raise SetupError(f"{rel}: {e}")
        try:
            return data.decode("utf-8")
        except UnicodeDecodeError:
            raise SetupError(f"{rel}: not UTF-8")

    def refuse(self, rule, path, line, target):
        self.refused.append({"rule": rule, "path": path, "line": line, "target": target})

    # -- an attribute, in a scanned file or a crate root

    def attribute(self, rel: str, toks, i: int, ln: int, root: bool):
        """At a `#`: refuse an attribute that can move a module to another file -- one naming `path` anywhere inside
        it (#[path], cfg_attr(.., path = ..)), one a macro builds (`$` inside it), any cfg_attr on a `mod` -- and, at
        a crate root, one naming macro_use (textual macros reach k1)."""
        span = attr_span(toks, i)
        if not span:
            return
        first, end = span
        inside = [t for t, _ in toks[first:end - 1]]
        cfg = "cfg_attr" in inside
        if "path" in inside:
            self.refuse("closure-mod", rel, ln, "cfg_attr(path)" if cfg else "#[path]")
        if "$" in inside:
            self.refuse("closure-mod", rel, ln, "#[$..] (an attribute a macro builds)")
        if cfg and item_after(toks, end) == "mod":
            self.refuse("closure-mod", rel, ln, "cfg_attr on a mod")
        if root and "macro_use" in inside:
            self.refuse("closure-root-macro", rel, ln, "macro_use")

    # -- the crate roots: each one's depth-0 plain `mod X;` set, and what a root may not hold

    def crate_roots(self):
        """The row's crate root and its sibling main.rs/lib.rs, those present: Cargo builds src/main.rs and src/lib.rs
        as two crates of one package, and either may compile k1."""
        d = (self.crate_root_dir + "/") if self.crate_root_dir else ""
        out = []
        for r in [self.crate_root] + [d + "main.rs", d + "lib.rs"]:
            if r not in out and tc.real_path_under(self.tree, r).exists():
                out.append(r)
        return out

    def read_crate_root(self, root: str):
        """(the depth-0 plain `mod X;` names, whether the root declares the code module). Refused at a root: any
        attribute attribute() refuses, macro_rules!, an attribute naming macro_use, include!, extern crate, and a code
        module declared any way but a depth-0 plain `mod k1;`. The item include (r#include too) that the include! test
        here (include, then `!`) does not refuse is refused too, outside every refused path group, with the scan's
        reason for an include macro's name where no invocation is written; where it is the name a use item of the root
        names (its last name or new name, or the path's last name before a group member `self`), that record is noted
        and analyze() drops it if the scan reads the root and refuses that use item for naming include."""
        text = self.read(root)
        toks = lex_items(scrub(text, root))
        nt, plain, holds_code, depth = len(toks), set(), False, 0
        groups, leaves, renames = path_groups(text, toks)
        in_group = set()   # the items inside a refused path group
        for o, end in groups:
            in_group.update(range(o, end))

        def named_item(name, x):
            """The item a use item's leaf or rename at x names: x itself, or for a `self` leaf (a group member that
            brings in the path before the group) that path's last name, which is the name the leaf carries."""
            if toks[x][0] != "self":
                return x
            if x >= 2 and toks[x - 1][0] == "::" and ident_start(toks[x - 2][0][0]):   # `a::self`
                q = x - 2
            else:   # `a::{self}`: out to the enclosing `{` that has `::` before it, past any bare group
                q, d = x - 1, 0
                while q >= 0:
                    if toks[q][0] in CLOSE:
                        d += 1
                    elif toks[q][0] in OPEN:
                        if d:
                            d -= 1
                        elif q >= 2 and toks[q - 1][0] == "::":
                            q -= 2
                            break
                    q -= 1
            return q if q >= 0 and toks[q][0] == name else x
        use_named = {named_item(n, x) for n, x in leaves + renames if n == "include"}
        for k, (t, off) in enumerate(toks):
            nxt = toks[k + 1][0] if k + 1 < nt else None
            if t == "{":
                depth += 1
            elif t == "}":
                depth -= 1
            elif t == "#":
                self.attribute(root, toks, k, line_of(text, off), root=True)
            elif t == "macro_rules":
                self.refuse("closure-root-macro", root, line_of(text, off), "macro_rules!")
            elif t == "include" and nxt == "!":
                self.refuse("closure-include", root, line_of(text, off), "include! at a crate root")
            elif t == "include" and k not in in_group:   # the name where no invocation is written
                self.refuse("closure-include", root, line_of(text, off),
                            "include (an include macro's name where no invocation is written)")
                if k in use_named:   # dropped by analyze() where the scan refuses this file's use item naming it
                    self.__dict__.setdefault("_use_named", []).append((root, "include", self.refused[-1]))
            elif t == "extern" and nxt == "crate":
                self.refuse("closure-crate-path", root, line_of(text, off), "extern crate at a crate root")
            elif t == "mod" and nxt is not None:
                is_plain = depth == 0 and k + 2 < nt and toks[k + 2][0] == ";"
                if is_plain:
                    plain.add(nxt)
                if nxt == self.code_module:
                    if is_plain:
                        holds_code = True
                    else:
                        self.refuse("closure-mod", root, line_of(text, off),
                                    f"mod {nxt} (not a plain `mod {nxt};` at the root)")
        return plain, holds_code

    def read_crate_roots(self):
        """A crate module X is pinned (pinned_module) only when every root that declares the code module declares X
        with a depth-0 plain `mod X;` (the row's own root when none does)."""
        roots = self.crate_roots()
        seen = {r: self.read_crate_root(r) for r in roots}
        holding = [r for r in roots if seen[r][1]] or [r for r in roots if r == self.crate_root]
        if holding:
            names = set.intersection(*(seen[r][0] for r in holding))
            d = (self.crate_root_dir + "/") if self.crate_root_dir else ""
            self.crate_mods = {x: d + x + ".rs" for x in names}

    def read_lib_name(self):
        """The package's lib crate name ([lib] name, else [package] name with - as _) from <crate_dir>/Cargo.toml: the
        name a bin of the package reaches its lib by. No Cargo.toml: none."""
        rel = (self.crate_dir + "/" if self.crate_dir else "") + "Cargo.toml"
        if not tc.real_path_under(self.tree, rel).exists():
            return
        doc = self.read_toml(rel)
        lib, pkg = doc.get("lib"), doc.get("package")
        if isinstance(lib, dict) and isinstance(lib.get("name"), str):
            self.lib_name = lib["name"]
        elif isinstance(pkg, dict) and isinstance(pkg.get("name"), str):
            self.lib_name = pkg["name"].replace("-", "_")

    # -- the package's build: no code but the crate's own .rs files

    def read_toml(self, rel: str):
        """A manifest or toolchain file, parsed. Not TOML is a setup line naming the file; so is a file nested too deep
        for the tool's TOML reader, in the tool's own words (the RecursionError branch), never the interpreter's."""
        try:
            return tomllib.loads(self.read(rel))
        except tomllib.TOMLDecodeError as e:
            raise SetupError(f"{rel}: not TOML ({e})")
        except RecursionError:
            raise SetupError(f"{rel}: nested too deep for the tool's TOML reader")

    def cargo_check(self):
        """closure-cargo: the crate builds from its own .rs files alone. In <crate_dir>/Cargo.toml (when present):
        a dependency table of any spelling that is not empty, top level or under [target.*]; any [target] entry; a
        build, links, metabuild or workspace key in [package]; a `path` in [lib] or any [[bin]]/[[example]]/
        [[test]]/[[bench]] (it moves a crate root); a [workspace], [patch] or [replace] table; and workspace
        inheritance (`workspace = true`) anywhere. <crate_dir>/build.rs (Cargo builds it unasked). In the repo root's
        Cargo.toml (the workspace root): [patch], [replace], a non-empty [workspace.dependencies], and the dependency
        tables above. A .cargo/config or .cargo/config.toml at the repo root or the crate directory. A
        rust-toolchain file, or a rust-toolchain.toml that is anything but channel = RUST_CHANNEL with profile and
        components (toolchain_check). The target directories Cargo discovers (src/bin, tests, examples, benches under
        the crate directory) and any auto* key in [package]. A dependency, a proc macro, a build script or another
        target could emit an impl on a k1 type the walk never reads; Cargo configuration outside the tree is the
        host's. Other workspace members are outside this boundary: no dependency reaches them, and Rust's orphan
        rules forbid them an impl on a k1 type. A documented limit: any [target] key refuses, even an empty table
        that adds nothing; that over-refusal is fail-closed and stays until a real crate needs one."""
        d = (self.crate_dir + "/") if self.crate_dir else ""
        exists = lambda rel: tc.real_path_under(self.tree, rel).exists()
        man = d + "Cargo.toml"
        if exists(man):
            doc = self.read_toml(man)
            self.cargo_deps(man, doc)
            for key in ("target", "workspace", "patch", "replace"):
                if key in doc:
                    self.refuse("closure-cargo", man, 0, f"[{key}]")
            pkg = doc.get("package")
            if isinstance(pkg, dict):
                for key in ("build", "links", "metabuild", "workspace"):
                    if key in pkg:
                        self.refuse("closure-cargo", man, 0, f"package.{key}")
            for key in CARGO_TARGET_TABLES:
                tabs = doc.get(key)
                for t in (tabs if isinstance(tabs, list) else [tabs] if isinstance(tabs, dict) else []):
                    if isinstance(t, dict) and "path" in t:
                        self.refuse("closure-cargo", man, 0, f"{key}.path")
            try:
                inherits = workspace_inherits(doc, "")
            except RecursionError:
                raise SetupError(f"{man}: nested too deep for the tool's TOML reader")
            for where in inherits:
                self.refuse("closure-cargo", man, 0, f"{where}.workspace = true")
        if exists(d + "build.rs"):
            self.refuse("closure-cargo", d + "build.rs", 0, "a build script")
        if d and exists("Cargo.toml"):
            doc = self.read_toml("Cargo.toml")
            self.cargo_deps("Cargo.toml", doc)
            for key in ("patch", "replace"):
                if key in doc:
                    self.refuse("closure-cargo", "Cargo.toml", 0, f"[{key}]")
            ws = doc.get("workspace")
            if isinstance(ws, dict) and ws.get("dependencies"):
                self.refuse("closure-cargo", "Cargo.toml", 0, "workspace.dependencies")
        for base in sorted({"", d}):
            for name in (".cargo/config", ".cargo/config.toml"):
                if exists(base + name):
                    self.refuse("closure-cargo", base + name, 0, "Cargo configuration in the tree")
            if exists(base + "rust-toolchain"):
                self.refuse("closure-cargo", base + "rust-toolchain", 0, "a toolchain file without the .toml form")
            if exists(base + "rust-toolchain.toml"):
                self.toolchain_check(base + "rust-toolchain.toml")
        # targets Cargo discovers unasked: each is its own crate root the walk never reads
        for sub in CARGO_AUTO_DIRS:
            if exists(d + sub):
                self.refuse("closure-cargo", d + sub, 0, "a target directory Cargo discovers")
        if exists(man):
            pkg = self.read_toml(man).get("package")
            if isinstance(pkg, dict):
                for key in CARGO_AUTO_KEYS:
                    if key in pkg:
                        self.refuse("closure-cargo", man, 0, f"package.{key}")

    def toolchain_check(self, rel: str):
        """rust-toolchain.toml: only [toolchain] with channel = RUST_CHANNEL and, optionally, profile and components.
        Any other key (path, targets, an override) or another channel would swap the compiler under rustup."""
        doc = self.read_toml(rel)
        tc_tab = doc.get("toolchain")
        if set(doc) != {"toolchain"} or not isinstance(tc_tab, dict):
            self.refuse("closure-cargo", rel, 0, "a toolchain file that is not one [toolchain] table")
            return
        for key in sorted(set(tc_tab) - {"channel", "profile", "components"}):
            self.refuse("closure-cargo", rel, 0, f"toolchain.{key}")
        if tc_tab.get("channel") != RUST_CHANNEL:
            self.refuse("closure-cargo", rel, 0, f"toolchain.channel is not {RUST_CHANNEL}")

    def cargo_deps(self, rel: str, doc):
        for key in CARGO_DEP_TABLES:
            if key in doc and doc[key] != {}:
                self.refuse("closure-cargo", rel, 0, f"[{key}] not empty")

    # -- scanning the code directory and the pinned files it reaches

    def rs_under(self, rel_dir: str):
        base = tc.real_path_under(self.tree, rel_dir)
        out = []
        for d, dirs, files in os.walk(base, followlinks=False):
            for f in files:
                if f.endswith(".rs"):
                    out.append(os.path.relpath(os.path.join(d, f), self.tree).replace(os.sep, "/"))
        return sorted(out)

    # -- the outside walk: every crate file outside the code directory, for impls on any type

    def outside_scan(self):
        """Walk each crate root's mod tree through every file outside the code directory (pinned files included) and
        judge each with outside_file(). A file under the code directory ends that branch: the scan above reads it."""
        seen, work = set(), list(self.crate_roots())
        while work:
            rel = work.pop()
            if rel in seen or rel == self.code or rel.startswith(self.code + "/"):
                continue
            seen.add(rel)
            text = self.read(rel)
            work += self.outside_file(rel, text, lex_items(scrub(text, rel)))

    def file_scopes(self, rel: str, text: str, toks):
        """A file's brace scopes, its file-defined type names (struct/enum/union as defined_here reads them, and a
        pinned TYPE_MACROS macro's invocations), the TYPE_MACROS spans whose bytes match their pin, each item's macro
        context, the names its use items bring in, the type names as the base counted them (every struct/enum/union
        pair, for what stands inside a refused path group), its refused path groups and the items inside them."""
        nt = len(toks)
        scope_at, inline_at, stack = [], [], []   # per item: the open `{` indices; the inline `mod NAME {` names
        for k, (t, _) in enumerate(toks):
            scope_at.append(tuple(x for x, _ in stack))
            inline_at.append([n for _, n in stack if n])
            if t == "{":
                named = k >= 2 and toks[k - 2][0] == "mod" and ident_start(toks[k - 1][0][0])
                stack.append((k, toks[k - 1][0] if named else None))
            elif t == "}" and stack:
                stack.pop()
        ctx = macro_contexts(text, toks)
        defs, base_defs = {}, {}   # name -> the scopes that define it; base_defs counts every pair, as the base did
        for k in range(nt - 1):
            t, nxt = toks[k][0], toks[k + 1][0]
            if t in ("struct", "enum", "union") and ident_start(nxt[0]) and nxt not in KEYWORDS \
                    and (t != "union" or (k + 2 < nt and toks[k + 2][0] in ("{", "<"))):
                base_defs.setdefault(nxt, set()).add(scope_at[k])
                if defined_here(toks, k, ctx):
                    defs.setdefault(nxt, set()).add(scope_at[k])
        allowed_spans = []   # (macro span, arms) of each TYPE_MACROS macro whose bytes match its pin
        for f, name, pin in sorted(TYPE_MACROS):
            if f != rel:
                continue
            spans = macro_span(toks, name)
            if not spans:
                continue
            if len(spans) != 1 or macro_text_sha(text, toks, spans[0]) != pin:
                self.refuse("closure-impl", rel, line_of(text, toks[spans[0][0]][1]),
                            f"macro_rules! {name} (its bytes are not its TYPE_MACROS pin)")
                continue
            allowed_spans.append((spans[0], macro_arms(toks, spans[0])))
            for k in range(nt - 2):   # its invocations in this file define the first name they carry
                if toks[k][0] == name and toks[k + 1][0] == "!" and toks[k + 2][0] in OPEN \
                        and not spans[0][0] <= k < spans[0][1]:
                    j = k + 3
                    while j < nt and toks[j][0] == "#" and attr_span(toks, j):
                        j = attr_span(toks, j)[1]
                    if j < nt and ident_start(toks[j][0][0]) and toks[j][0] not in KEYWORDS:
                        defs.setdefault(toks[j][0], set()).add(scope_at[k])
                        base_defs.setdefault(toks[j][0], set()).add(scope_at[k])
        groups, leaves, renames = path_groups(text, toks)
        used = {n for n, _ in leaves} | {n for n, _ in renames}   # the names this file's use items bring in
        inside = set()   # the items inside a refused path group
        for o, end in groups:
            inside.update(range(o, end))
        return scope_at, inline_at, defs, allowed_spans, ctx, used, base_defs, groups, inside

    def outside_file(self, rel: str, text: str, toks):
        """One outside file: its impl headers, its mod declarations (returned as the files they resolve to), and what
        the walk refuses there (a refused path group, an unresolved mod, a path attribute, include!, and outside every
        refused path group the item include, r#include too, where it is not the name of an invocation: include, `!`,
        an opening bracket, with the scan's reason). Inside a refused path group each impl header is judged as the
        base judged it (base_defs, no use-item rule). Where the item include is the name a use item of the file names
        (its last name or new name, or the path's last name before a group member `self`), its record is noted, and
        analyze() drops it if the scan reads the same file and refuses that use item for naming include: the use-item
        rule runs in the scan alone."""
        nt = len(toks)
        scope_at, inline_at, defs, allowed_spans, ctx, used, base_defs, groups, inside = \
            self.file_scopes(rel, text, toks)
        in_group = inside   # the items inside a refused path group (the name `inside` is bound again below)
        _groups, leaves, renames = path_groups(text, toks)

        def named_item(name, x):
            """The item a use item's leaf or rename at x names: x itself, or for a `self` leaf (a group member that
            brings in the path before the group) that path's last name, which is the name the leaf carries."""
            if toks[x][0] != "self":
                return x
            if x >= 2 and toks[x - 1][0] == "::" and ident_start(toks[x - 2][0][0]):   # `a::self`
                q = x - 2
            else:   # `a::{self}`: out to the enclosing `{` that has `::` before it, past any bare group
                q, d = x - 1, 0
                while q >= 0:
                    if toks[q][0] in CLOSE:
                        d += 1
                    elif toks[q][0] in OPEN:
                        if d:
                            d -= 1
                        elif q >= 2 and toks[q - 1][0] == "::":
                            q -= 2
                            break
                    q -= 1
            return q if q >= 0 and toks[q][0] == name else x
        use_named = {named_item(n, x) for n, x in leaves + renames if n == "include"}
        children = []
        for o, _end in groups:   # one refusal per refused group
            self.refuse("closure-crate-path", rel, line_of(text, toks[o][1]), GROUP_TARGET)
        for k, (t, off) in enumerate(toks):
            ln = line_of(text, off)
            prev = toks[k - 1][0] if k else None
            if t == "impl" and not impl_in_type(toks, k, ctx[k]):
                if k in inside:
                    self.impl_header(rel, toks, k, ln, scope_at[k], base_defs, allowed_spans)
                else:
                    self.impl_header(rel, toks, k, ln, scope_at[k], defs, allowed_spans, used)
            elif t == "#":
                span = attr_span(toks, k)
                if span:
                    inside = [x for x, _ in toks[span[0]:span[1] - 1]]
                    on_mod = item_after(toks, span[1]) == "mod"
                    if "path" in inside or (on_mod and ("cfg_attr" in inside or "$" in inside)):
                        self.refuse("closure-mod", rel, ln, "an attribute that can move a mod, outside the code directory")
            elif t == "include" and k + 2 < nt and toks[k + 1][0] == "!" and toks[k + 2][0] in OPEN:
                self.refuse("closure-include", rel, ln, "include! outside the code directory")
            elif t == "include" and k not in in_group:   # the name where no invocation is written
                self.refuse("closure-include", rel, ln,
                            "include (an include macro's name where no invocation is written)")
                if k in use_named:   # dropped by analyze() where the scan refuses this file's use item naming it
                    self.__dict__.setdefault("_use_named", []).append((rel, "include", self.refused[-1]))
            elif t == "mod" and prev != "macro_rules":
                nxt = toks[k + 1][0] if k + 1 < nt else ""
                after = toks[k + 2][0] if k + 2 < nt else ""
                if ident_start(nxt[:1] or " ") and nxt not in KEYWORDS and after == "{":
                    continue   # an inline module: its items are this file's
                if not (ident_start(nxt[:1] or " ") and nxt not in KEYWORDS and after == ";"):
                    self.refuse("closure-mod", rel, ln, f"mod {nxt} (a declaration the walk cannot read)")
                    continue
                fname = rel.rsplit("/", 1)[-1]
                d = rel.rsplit("/", 1)[0] if "/" in rel else ""
                base = d if fname in ("mod.rs", "main.rs", "lib.rs") else (d + "/" if d else "") + fname[:-3]
                stem = "/".join([p for p in [base] + inline_at[k] + [nxt] if p])
                found = [c for c in (stem + ".rs", stem + "/mod.rs") if tc.real_path_under(self.tree, c).is_file()]
                if len(found) != 1:
                    self.refuse("closure-mod", rel, ln, f"mod {nxt} (resolves to {len(found)} files, not one)")
                else:
                    children.append(found[0])
        return children

    def impl_header(self, rel, toks, k, ln, scope, defs, allowed_spans, used=frozenset()):
        """An impl header at toks[k]: refused when its self type (after the last top-level `for`, if any) is a bare
        name that is in `used` (a name a use item of this file brings in); else refused unless that self type is a
        bare name, with generic arguments at most, that `defs` gives for the same brace scope; a `$` in it refuses
        unless it is exactly a TYPE_MACROS arm's `impl $N {`."""
        nt = len(toks)
        g = angle_end(toks, k + 1) if k + 1 < nt and toks[k + 1][0] == "<" else k + 1
        e, depth, fors = g, 0, []
        while e < nt:
            t = toks[e][0]
            if t == "<":
                depth += 1
            elif t == ">" and toks[e - 1][0] != "-":
                depth -= 1
            elif t in ("(", "["):
                depth += 1
            elif t in (")", "]"):
                depth -= 1
            elif depth <= 0 and t in ("{", ";", "where", ","):
                break
            elif depth == 0 and t == "for" and not (e + 1 < nt and toks[e + 1][0] == "<"):
                fors.append(e)
            e += 1
        header = [x for x, _ in toks[k:e]]
        if "$" in header:
            for (mk, mend), arms in allowed_spans:
                if mk < k < mend and len(header) == 3 and header[1] == "$" and e < nt and toks[e][0] == "{" \
                        and type_macro_arm_ok(toks, arms, k, header[2]):
                    return
            self.refuse("closure-impl", rel, ln, "an impl header holding $")
            return
        st = toks[(fors[-1] + 1) if fors else g:e]
        name = st[0][0] if st else ""
        bare = bool(st) and ident_start(name[:1] or " ") and name not in KEYWORDS \
            and (len(st) == 1 or (st[1][0] == "<" and angle_end(st, 1) == len(st)))
        if bare and name in used:   # a name a use item of this file brings in, whatever the file defines
            self.refuse("closure-impl", rel, ln, f"impl for {name} (a name a use item of this file brings in)")
            return
        if not (bare and scope in defs.get(name, ())):
            self.refuse("closure-impl", rel, ln, "impl for " + (" ".join(x for x, _ in st) or "nothing")
                        + " (not a type this file defines in the same scope)")

    def scan(self):
        self.read_lib_name()
        self.cargo_check()
        self.read_crate_roots()
        self.outside_scan()
        seen, work = set(), self.rs_under(self.code)
        for rel in work:   # the macros defined under the code directory, which any scanned file may invoke
            toks = lex_items(scrub(self.read(rel), rel))
            for k in range(len(toks) - 2):
                if toks[k][0] == "macro_rules" and toks[k + 1][0] == "!":
                    self.code_macros.add(toks[k + 2][0])
        while work:
            rel = work.pop()
            if rel in seen:
                continue
            seen.add(rel)
            text = self.read(rel)
            scrubbed = scrub(text, rel)
            for reached in self.analyze(rel, text, scrubbed):
                if reached not in seen:
                    work.append(reached)
            if rel.startswith(self.code + "/"):
                self.code_macro_impls(rel, text, lex_items(scrubbed))

    def code_macro_impls(self, rel: str, text: str, toks):
        """An impl inside a macro_rules! body (or a macro invocation's brackets) under the code directory expands where
        the macro is invoked, which can be a file outside it, with fragments that file supplies: each one is judged as
        an outside impl header is."""
        scope_at, _inline, defs, allowed_spans, ctx, used, base_defs, _groups, inside = \
            self.file_scopes(rel, text, toks)
        for k, (t, off) in enumerate(toks):
            if t == "impl" and ctx[k] != "plain" and not impl_in_type(toks, k, ctx[k]):
                if k in inside:   # inside a refused path group: judged as the base judged it
                    self.impl_header(rel, toks, k, line_of(text, off), scope_at[k], base_defs, allowed_spans)
                else:
                    self.impl_header(rel, toks, k, line_of(text, off), scope_at[k], defs, allowed_spans, used)

    def analyze(self, rel: str, text: str, scrubbed: str):
        """Walk a scanned file. Each refused path group gives one refusal. A use item naming one of FORM_NAMES (a
        last name, in a group, or a new name after `as`), and an include macro in a macro_rules! body, are refused.
        Outside every refused path group, a macro_rules! definition whose name is one of FORM_NAMES or is not written
        as a name is refused, and every include! is refused before its argument is read. In a file under the code
        directory and outside every refused path group, a `use` (no raw identifier, no `<` after it) where item_start
        says no item may begin is refused, and so is a use item use_items did not read whole, unless a group of that
        same item is refused. In a file under the code directory, inside a refused path group as outside one, a `use`
        (no raw identifier) directly followed by `<` that stands inside the
        brackets of a macro invocation (a name, or a raw one, then `!`, then an opening bracket; every item to its
        matching close), wherever the invocation stands, is refused, in a pass of its own over the items. Last, in a
        pass of its own over every item of the file, an include macro's name (r#name as name) that is not the name of
        an invocation (the name, `!`, an opening bracket) is refused, but where it is the item a use-item refusal for
        naming it is recorded at (for a group member `self`, the path's last name before the group), the name of a
        macro_rules! the walk refused for being one of FORM_NAMES, an item inside a refused path group, or an item
        of a `use` refused for where it stands or as a tree not read whole, to that use's end by use_items' end rule.
        A record the outside walk or a crate root noted for a name in a use item of this file is dropped here when
        this file's use items are refused for naming it."""
        toks = lex_items(scrubbed)
        mods = module_path(rel, self.crate_root_dir)
        reached, i, nt = [], 0, len(toks)
        unread = []
        groups, leaves, renames = path_groups(text, toks, unread)
        inside = set()
        for o, end in groups:   # one refusal per refused group
            self.refuse("closure-crate-path", rel, line_of(text, toks[o][1]), GROUP_TARGET)
            inside.update(range(o, end))
        for name, k in leaves + renames:   # a use item naming one of the five: a last name, in a group, or a new name
            if name in FORM_NAMES:
                self.refuse("closure-include", rel, line_of(text, toks[k][1]), f"a use item naming {name}")

        def named_item(name, x):
            """The item a use item's leaf or rename at x names: x itself, or for a `self` leaf (a group member that
            brings in the path before the group) that path's last name, which is the name the leaf carries."""
            if toks[x][0] != "self":
                return x
            if x >= 2 and toks[x - 1][0] == "::" and ident_start(toks[x - 2][0][0]):   # `a::self`
                q = x - 2
            else:   # `a::{self}`: out to the enclosing `{` that has `::` before it, past any bare group
                q, d = x - 1, 0
                while q >= 0:
                    if toks[q][0] in CLOSE:
                        d += 1
                    elif toks[q][0] in OPEN:
                        if d:
                            d -= 1
                        elif q >= 2 and toks[q - 1][0] == "::":
                            q -= 2
                            break
                    q -= 1
            return q if q >= 0 and toks[q][0] == name else x
        exempt = {named_item(n, x) for n, x in leaves + renames if n in FORM_NAMES}   # the use rule's own names
        exempt |= inside   # an item inside a refused path group
        named = {n for n, _x in leaves + renames if n in FORM_NAMES}   # the names the use rule refuses in this file
        drop = {id(r) for f, n, r in self.__dict__.get("_use_named", ()) if f == rel and n in named}
        if drop:   # the outside walk's or a crate root's record of a name this file's refused use item names
            self.refused = [r for r in self.refused if id(r) not in drop]
        if rel.startswith(self.code + "/"):   # the two use tests, in files under the code directory only
            for k, (t, off) in enumerate(toks):
                raw = off >= 2 and text[off - 2:off] == "r#"
                if t == "use" and not raw and k not in inside and (k + 1 == nt or toks[k + 1][0] != "<") \
                        and not item_start(text, toks, k):
                    self.refuse("closure-crate-path", rel, line_of(text, off), "use (where no item may begin)")
                    e, depth = k + 1, 0   # silent to that use's end, by use_items' own end rule
                    while e < nt:
                        if toks[e][0] in OPEN:
                            depth += 1
                        elif toks[e][0] in CLOSE:
                            if depth == 0:
                                break
                            depth -= 1
                        elif toks[e][0] == ";" and depth == 0:
                            break
                        e += 1
                    exempt.update(range(k, e + 1))
            for u, e in unread:   # a use item not read whole, unless a group of that same item is refused
                if u not in inside and not any(u < o < e for o, _end in groups):
                    self.refuse("closure-crate-path", rel, line_of(text, toks[u][1]),
                                "use (a tree the tool cannot read whole)")
                    exempt.update(range(u, e + 1))   # silent to that use's end
            spans = set()   # every item inside an invocation's brackets, as the walk's invocation arm reads one
            for k, (t, off) in enumerate(toks):
                raw = off >= 2 and text[off - 2:off] == "r#"
                if ident_start(t[0]) and (raw or t not in KEYWORDS) and k + 2 < nt and toks[k + 1][0] == "!" \
                        and toks[k + 2][0] in OPEN:
                    spans.update(range(k + 2, bracket_end(toks, k + 2)))
            for k, (t, off) in enumerate(toks):   # a `use` directly before `<` inside an invocation's brackets
                raw = off >= 2 and text[off - 2:off] == "r#"
                if t == "use" and not raw and k + 1 < nt and toks[k + 1][0] == "<" and k in spans:
                    self.refuse("closure-crate-path", rel, line_of(text, off),
                                "use (before < inside an invocation's brackets)")
        bodies = macro_bodies(toks)
        while i < nt:
            t, off = toks[i]
            ln = line_of(text, off)
            prev = toks[i - 1][0] if i > 0 else None
            nxt = toks[i + 1][0] if i + 1 < nt else None
            if t == "extern" and nxt == "crate":
                self.refuse("closure-crate-path", rel, ln, "extern crate")
                i += 2
                continue
            if t == "#":
                self.attribute(rel, toks, i, ln, root=False)
                i += 1
                continue
            if self.lib_name and t == self.lib_name:   # the package's lib crate, which a bin reaches by name
                self.refuse("closure-crate-path", rel, ln, t)
                i += 1
                continue
            if t == "mod" and i + 2 < nt and toks[i + 2][0] == ";":   # a plain `mod X;` declaration
                self.mod_decl(rel, toks[i + 1][0], ln)
                i += 3
                continue
            if t == "macro_rules" and nxt == "!":   # a definition under the code directory, or in a pinned file
                name = toks[i + 2][0] if i + 2 < nt else ""
                if i in inside:   # inside a refused path group: stepped over, as the base did
                    pass
                elif not ident_start(name[:1] or " "):   # a fragment, a bracket, a sign or the file's end
                    self.refuse("closure-include", rel, ln, "macro_rules! (a name not written as a name)")
                elif name in FORM_NAMES:
                    self.refuse("closure-include", rel, ln, f"macro_rules! {name} (a name an include's form uses)")
                    exempt.add(i + 2)   # that name gives this refusal alone
                i += 3
                continue
            raw = off >= 2 and text[off - 2:off] == "r#"   # r#name: a name even when it spells a keyword
            if ident_start(t[0]) and (raw or t not in KEYWORDS) and nxt == "!" and i + 2 < nt \
                    and toks[i + 2][0] in OPEN:   # a macro invocation (`return !(x)` is not one)
                end = bracket_end(toks, i + 2)
                if t in INCLUDE_MACROS and i in inside:   # inside a refused path group: the base's rule
                    self.include_base(rel, text, t, toks[i + 2], ln)
                    i = end
                    continue
                if t in INCLUDE_MACROS and i in bodies:   # it would resolve where the macro is invoked
                    self.refuse("closure-include", rel, ln, f"{t}! in a macro's body")
                    i = end
                    continue
                if t == "include":   # code taken from another file: refused before its argument is read
                    self.refuse("closure-include", rel, ln, "include! (code taken from another file)")
                    i = end
                    continue
                if t in INCLUDE_MACROS:
                    self.include(rel, text, t, toks[i + 2], ln)
                    i = end   # an include's argument is judged whole, by include()
                    continue
                if prev == "$":
                    self.refuse("closure-crate-path", rel, ln, f"${t}! (a macro named by a fragment)")
                else:
                    self.macro_name(rel, t, ln)
                i += 2
                continue
            if t == "crate":
                if nxt == "::" and prev != "::":
                    _hit, i = self.crate_path(rel, toks, i, mods, ln)
                    self.macro_after_walk(rel, toks, i, ln)
                    reached += self._reached
                    continue
                if nxt == "as" and prev != "::":
                    self.refuse("closure-crate-path", rel, ln, "crate as")
                elif not is_visibility(toks, i):
                    self.refuse("closure-crate-path", rel, ln, "crate (not a path or a visibility)")
                i += 1
                continue
            if t == "super":
                if nxt == "::" and prev != "::":
                    _hit, i = self.crate_path(rel, toks, i, mods, ln)
                    self.macro_after_walk(rel, toks, i, ln)
                    reached += self._reached
                    continue
                if not is_visibility(toks, i):
                    self.refuse("closure-crate-path", rel, ln, "super (not a path or a visibility)")
                i += 1
                continue
            if t == "self" and nxt == "::":
                if prev == "::":
                    self.refuse("closure-crate-path", rel, ln, "::self:: (not a path head)")
                    i += 1
                    continue
                _hit, i = self.crate_path(rel, toks, i, mods, ln)
                self.macro_after_walk(rel, toks, i, ln)
                reached += self._reached
                continue
            if t == "::":
                if leading_colons(prev, nxt):
                    self.refuse("closure-crate-path", rel, ln, f"::{nxt or ''} (a leading ::)")
                i += 1
                continue
            i += 1
        for k, (t, off) in enumerate(toks):   # every item of the file, in a pass of its own: an include macro's name
            if t in INCLUDE_MACROS and k not in exempt \
                    and not (k + 2 < nt and toks[k + 1][0] == "!" and toks[k + 2][0] in OPEN):
                self.refuse("closure-include", rel, line_of(text, off),
                            f"{t} (an include macro's name where no invocation is written)")
        return reached

    def macro_name(self, rel: str, name: str, ln: int):
        """A macro invocation's name: one a macro_rules! under the code directory defines, or one of STD_MACROS."""
        if name not in STD_MACROS and name not in self.code_macros:
            self.refuse("closure-crate-path", rel, ln, f"{name}! (a macro defined outside the code directory)")

    def macro_after_walk(self, rel: str, toks, i: int, ln: int):
        """A walked path that ends in `!` and a bracket names a macro (crate::json::m!()): its last segment is judged
        as any macro invocation's name."""
        if 0 < i < len(toks) - 1 and toks[i][0] == "!" and toks[i + 1][0] in OPEN \
                and ident_start(toks[i - 1][0][0]):
            self.macro_name(rel, toks[i - 1][0], ln)

    def mod_decl(self, rel: str, name: str, ln: int):
        # the child file of a plain `mod name;`: a sibling for a mod.rs/crate root, else under the file's own stem dir
        fname = rel.rsplit("/", 1)[-1]
        d = rel.rsplit("/", 1)[0] if "/" in rel else ""
        base = d if fname in ("mod.rs", "main.rs", "lib.rs") else (d + "/" if d else "") + fname[:-3]
        cands = [(base + "/" if base else "") + name + ".rs", (base + "/" if base else "") + name + "/mod.rs"]
        if not any(self.in_pinned_set(c) for c in cands):
            self.refuse("closure-mod", rel, ln, name)

    def include(self, rel: str, text: str, mac: str, open_item, ln: int):
        """An include_str! or include_bytes! outside every refused path group and every macro_rules! body (analyze
        refuses every include! there before this judge is called), admitted only as: one string literal (not a byte
        literal) in round brackets, no backslash, no NUL and no slash at the end of its written text, no other
        character below U+0020 and no U+007F in it (refused as a control character before any path is joined), not
        beginning with a slash, whose written text, cut at its slashes, holds no empty part and no part that is one
        full stop (tested on the written text before any path is joined; a part of two full stops is kept), whose
        text joined to the writing file's folder lies under the code directory and is a file the tree holds
        (holds_file); or include_str! in the CARGO_MANIFEST_DIR form whose literal is exactly one slash and then an
        INCLUDE_ALLOW target's path below the crate folder, while a premise pins it and the tree holds it
        (holds_file). Anything else (a concat! of literals, a macro argument, any other literal) is refused."""
        kind, value = parse_include_arg(text, open_item[1], strings_only=True) if open_item[0] == "(" \
            else ("unresolved", None)
        if kind == "backslash":   # refused before any path is resolved from the literal
            self.refuse("closure-include", rel, ln, "a backslash in the literal's written text")
            return
        if kind == "byte":
            self.refuse("closure-include", rel, ln, "a byte literal, not a string literal")
            return
        if kind in ("literal", "manifest") and "\0" in value:
            self.refuse("closure-include", rel, ln, "a NUL character in the literal")
            return
        if kind == "literal" and any(c < " " or c == "\x7f" for c in value):   # before any path is joined
            self.refuse("closure-include", rel, ln, "a control character in the literal")
            return
        if kind == "literal":
            if value.startswith("/"):   # the compiler takes it as it stands, not from this file's folder
                self.refuse("closure-include", rel, ln, f"{value} (a literal that begins with a slash)")
                return
            if value.endswith("/"):
                self.refuse("closure-include", rel, ln, f"{value} (a literal that ends with a slash)")
                return
            if any(part in ("", ".") for part in value.split("/")):   # the written text, before any join
                self.refuse("closure-include", rel, ln,
                            f"{value} (a literal whose written text holds an empty part or a part of one full stop)")
                return
            d = rel.rsplit("/", 1)[0] if "/" in rel else ""
            joined = (d + "/" if d else "") + value
            target = os.path.normpath(joined).replace(os.sep, "/")
            if target.startswith(self.code + "/") and self.holds_file(joined):
                return   # a file under the code directory that the tree holds, read as data
        elif kind == "manifest":
            if not value.startswith("/"):   # concat! joins the folder and the literal with nothing between
                self.refuse("closure-include", rel, ln, f"{value} (the manifest form without its slash)")
                return
            lead = (self.crate_dir + "/") if self.crate_dir else ""
            for m, listed in INCLUDE_ALLOW:   # one slash, then the listed path below the crate folder, as written
                if m == mac and listed.startswith(lead) and value == "/" + listed[len(lead):] \
                        and self.in_pinned_set(listed) and self.holds_file(listed):
                    return
            target = f"{value} (the manifest form, a listed target the tree does not hold as a regular file)" \
                if any(m == mac and listed.startswith(lead) and value == "/" + listed[len(lead):]
                       and self.in_pinned_set(listed) for m, listed in INCLUDE_ALLOW) \
                else f"{value} (the manifest form, not one slash and a listed target)"
        else:
            self.refuse("closure-include", rel, ln, "unresolved")
            return
        self.refuse("closure-include", rel, ln, target)

    def include_base(self, rel: str, text: str, mac: str, open_item, ln: int):
        """An include macro inside a refused path group, judged as the base judged every include: a single literal
        path resolving inside the code directory, or an INCLUDE_ALLOW target in the CARGO_MANIFEST_DIR form that a
        premise pins; anything else (a concat! of literals, a macro argument, a path outside the code directory, a
        literal whose written text holds a backslash) is refused."""
        kind, value = parse_include_arg(text, open_item[1]) if open_item[0] == "(" else ("unresolved", None)
        if kind == "backslash":   # refused before any path is resolved from the literal
            self.refuse("closure-include", rel, ln, "a backslash in the literal's written text")
            return
        if kind == "literal":
            d = rel.rsplit("/", 1)[0] if "/" in rel else ""
            target = os.path.normpath((d + "/" if d else "") + value).replace(os.sep, "/")
            if target.startswith(self.code + "/"):
                return
        elif kind == "manifest":
            target = os.path.normpath((self.crate_dir + "/" if self.crate_dir else "") + value).replace(os.sep, "/")
            if (mac, target) in INCLUDE_ALLOW and self.in_pinned_set(target):
                return
        else:
            self.refuse("closure-include", rel, ln, "unresolved")
            return
        self.refuse("closure-include", rel, ln, target)

    def holds_file(self, joined: str) -> bool:
        """The tree holds `joined` (a repo path, its parts taken as written): a path with an empty part or a part
        that is one full stop holds nothing (`if part in ("", "."): return False`), so no part is dropped before
        lstat; a `..` part is kept and steps to the folder above. Each step, taken in order, stays inside the tree
        (`if rel.split("/")[0] == ".."`) and is no link by lstat (`if stat.S_ISLNK(st.st_mode)`), and the last is a
        regular file (`stat.S_ISREG`). A NUL in it holds nothing."""
        if "\0" in joined:
            return False
        cur = []
        for part in joined.split("/"):
            if part in ("", "."):
                return False
            cur.append(part)
            rel = os.path.normpath("/".join(cur)).replace(os.sep, "/")
            if rel.split("/")[0] == "..":   # the step climbs out of the tree
                return False
            try:
                st = os.lstat(self.tree / "/".join(cur))
            except (OSError, ValueError):
                return False
            if stat.S_ISLNK(st.st_mode):
                return False
        return bool(cur) and stat.S_ISREG(st.st_mode)

    def crate_path(self, rel, toks, i, mods, ln):
        """Walk a path that starts at crate ::, at a super chain, or at self :: (whose chain may go on with super);
        refuse an unpinned reach. Returns (reported, next i); self._reached collects the pinned <X>.rs files to scan
        next."""
        self._reached = []
        t = toks[i][0]
        if t == "crate":
            self.uses.append("crate@%s:%d" % (rel, ln))
            return False, self.segments(rel, toks, i + 2, [], ln)
        if t == "self":   # self :: .. : the prefix is this file's own module, and a super chain may follow
            self.uses.append("self@%s:%d" % (rel, ln))
            return False, self.segments(rel, toks, i + 2, list(mods), ln)
        self.uses.append("super@%s:%d" % (rel, ln))   # a super chain: each super leaves one module of the prefix
        return False, self.segments(rel, toks, i, list(mods), ln)

    def segments(self, rel, toks, i, prefix, ln):
        """Walk a path's segments from toks[i], with `prefix` the module path (below the crate root) the path names
        so far; [] is the crate root. super leaves one module, self keeps the prefix, a name enters a module, a group
        walks each item from the prefix. A name entered at the crate root must be a pinned crate module; every other
        prefix lies in the code module's subtree or in a pinned module already entered. Any other segment (a `$`
        fragment) is refused. Returns the index after the path."""
        nt = len(toks)
        while i < nt:
            t = toks[i][0]
            if t == "super":
                if not prefix:
                    self.refuse("closure-crate-path", rel, ln, "super above the crate root")
                    return i + 1
                prefix = prefix[:-1]
            elif t == "self":
                if not prefix:
                    self.refuse("closure-crate-path", rel, ln, "crate::self")
                    return i + 1
            elif t == "{":
                return self.group(rel, toks, i + 1, prefix, ln)
            elif t == "*":
                if not prefix:
                    self.refuse("closure-crate-path", rel, ln, "crate::*")
                return i + 1
            elif t == "<" and prefix:   # generic arguments (::<T>) on a segment already judged
                return i
            elif ident_start(t[0]):
                if not prefix:
                    ok, rs = self.pinned_module(t)
                    if not ok:
                        self.refuse("closure-crate-path", rel, ln, t)
                        return i + 1
                    if rs:
                        self._reached.append(rs)
                prefix = prefix + [t]
            else:
                self.refuse("closure-crate-path", rel, ln, f"a path segment the walk cannot read ({t})")
                return i + 1
            i += 1
            if i < nt and toks[i][0] == "::":
                i += 1
                continue
            if not prefix and i < nt and toks[i][0] == "as":   # the crate root itself, renamed (super as ..)
                self.refuse("closure-crate-path", rel, ln, "crate as")
            return i
        return i

    def group(self, rel, toks, i, prefix, ln):
        """A `{...}` group: each item is a path walked from the group's prefix, so crate::{self} and
        super::{super::X} read as the paths they name. A group nested more than USE_DEPTH groups deep is not walked
        (`if self._gdepth >= USE_DEPTH: return bracket_end(toks, i - 1)`): nothing inside it is walked or refused
        here, and no file it would have reached is put in _reached, so none is scanned through it. It lies inside a
        group path_groups refuses, and that one refusal stands for the run. Returns the index after the closing
        `}`."""
        nt = len(toks)
        if self._gdepth >= USE_DEPTH:
            return bracket_end(toks, i - 1)
        self._gdepth += 1
        try:
            return self._group(rel, toks, i, prefix, ln)
        finally:
            self._gdepth -= 1

    def _group(self, rel, toks, i, prefix, ln):
        nt = len(toks)
        while i < nt and toks[i][0] != "}":
            if toks[i][0] == ",":
                i += 1
                continue
            j = self.segments(rel, toks, i, list(prefix), ln)
            i = j if j > i else i + 1
            depth = 0
            while i < nt:   # the rest of this item (an `as` rename), up to its `,` or the group's `}`
                t = toks[i][0]
                if t in OPEN:
                    depth += 1
                elif t in CLOSE:
                    if depth == 0:
                        break
                    depth -= 1
                elif t == "," and depth == 0:
                    break
                i += 1
        return i + 1 if i < nt else i


def parse_include_arg(text: str, paren_off: int, strings_only: bool = False):
    """From the `(` of an include macro: ('literal', s) a single string literal; ('manifest', s) the
    concat!(env!("CARGO_MANIFEST_DIR"), "<s>") form; ('backslash', None) either form whose literal's written text holds
    a backslash; with strings_only, ('byte', None) either form whose literal is a raw byte literal (br"..", br#".."#);
    a plain byte literal (b"..") is read as no literal, so ('unresolved', None); without strings_only a raw byte
    literal is read as its text, as a string literal is; ('unresolved', None) anything else."""
    s = text[paren_off + 1:]
    if strings_only and s.lstrip().startswith("b") and read_string_literal(s.lstrip()) is not None:
        return "byte", None
    lit = read_string_literal(s.lstrip())
    if lit is BACKSLASH:
        return "backslash", None
    if lit is not None:
        rest = s.lstrip()[lit[1]:].lstrip()
        if rest.startswith(")"):
            return "literal", lit[0]
        return "unresolved", None
    body = s.strip()
    if body.startswith("concat"):
        import re
        m = re.match(r'concat\s*!\s*\(\s*env\s*!\s*\(\s*"CARGO_MANIFEST_DIR"\s*\)\s*,\s*', body)
        if m:
            if strings_only and body[m.end():].startswith("b") and read_string_literal(body[m.end():]) is not None:
                return "byte", None
            lit = read_string_literal(body[m.end():])
            if lit is BACKSLASH:
                return "backslash", None
            if lit is not None:
                rest = body[m.end():][lit[1]:].lstrip()
                if rest.startswith(")"):
                    return "manifest", lit[0]
    return "unresolved", None


BACKSLASH = object()   # read_string_literal's answer for a literal whose written text holds a backslash


def read_string_literal(s: str):
    """(text, length consumed) for a leading normal or raw string literal, its text taken as written; BACKSLASH when
    that text holds a backslash; None when there is no such literal. A literal is never decoded: the compiler reads a
    literal's decoded value, and that is the written text only when no backslash is written."""
    if s.startswith('r"') or s.startswith('r#') or s.startswith('br"') or s.startswith('br#'):
        i = 1 if s[0] == "r" else 2
        h = 0
        while i < len(s) and s[i] == "#":
            h += 1
            i += 1
        if i >= len(s) or s[i] != '"':
            return None
        close = '"' + "#" * h
        j = s.find(close, i + 1)
        if j < 0:
            return None
        if "\\" in s[i + 1:j]:
            return BACKSLASH
        return s[i + 1:j], j + len(close)
    if s.startswith('"'):
        i = 1
        while i < len(s):
            if s[i] == "\\":   # a backslash anywhere in a normal literal: refused, never decoded
                return BACKSLASH
            if s[i] == '"':
                return s[1:i], i + 1
            i += 1
    return None


# -- the eff closure (the same transitive union through children tree_check takes)

def workspace_inherits(node, where: str):
    """Every table path in a parsed Cargo.toml that holds `workspace = true` (a field or dependency inherited from the
    workspace root)."""
    out = []
    if isinstance(node, dict):
        if node.get("workspace") is True:
            out.append(where or "(top)")
        for k, v in node.items():
            out += workspace_inherits(v, f"{where}.{k}" if where else k)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            out += workspace_inherits(v, f"{where}[{i}]")
    return out


def eff_closure(claims):
    eff = {k: set(c.get("premises") or []) for k, (_, c) in claims.items()}
    changed = True
    while changed:
        changed = False
        for k, (_, c) in claims.items():
            for ch in c["children"]:
                if ch in eff and not eff[ch] <= eff[k]:
                    eff[k] |= eff[ch]
                    changed = True
    return eff


def read_closures(path: Path):
    doc = tc.load(path, "the CLOSURES list")
    if not isinstance(doc, dict) or doc.get("schema") != "assure-core.premise-closure.closures/v1" \
            or not isinstance(doc.get("rows"), list):
        raise SetupError("CLOSURES.json is {schema: assure-core.premise-closure.closures/v1, rows: [...]}")
    rows = []
    for r in doc["rows"]:
        if not isinstance(r, dict) or set(r) - CLOSURE_KEYS or not CLOSURE_KEYS <= set(r):
            raise SetupError(f"a CLOSURES row has the keys {sorted(CLOSURE_KEYS)}: {r!r}")
        for k in CLOSURE_KEYS:
            if not (isinstance(r[k], str) and r[k] and not r[k].startswith("/") and ".." not in r[k].split("/")):
                raise SetupError(f"a CLOSURES row's {k} is a repo path: {r!r}")
        rows.append(r)
    return rows


def check(tree: Path, closures):
    if not tree.is_dir():
        raise SetupError(f"{tree}: the repository tree is not a directory")
    manifests, claims, dups, stale = tc.read_tree(tree)
    named = any("premises" in c for _, c in claims.values())
    premises = tc.read_premises(tree, named)
    eff = eff_closure(claims)
    refused, roots = [], {}
    for row in closures:
        claim, code = row["claim"], row["code"].rstrip("/")
        if claim not in claims:
            refused.append({"rule": "closure-root-missing", "path": claim, "line": 0, "target": claim})
            continue
        pinned_trees, pinned_files, git_trees = set(), set(), []
        for pid in eff[claim]:
            e = premises.get(pid)
            if not e:
                continue
            art = e["artefact"]
            if art["kind"] == "git-tree":
                p = art["path"].rstrip("/")
                pinned_trees.add(p)
                git_trees.append((pid, p))
            elif art["kind"] == "file":
                pinned_files.add(art["path"])
        cl = Closure(tree, code, row["crate_root"], row["crate_dir"], pinned_trees, pinned_files)
        if code not in pinned_trees:
            cl.refuse("closure-code-unpinned", code, 0, code)
        for pid, p in sorted(git_trees):
            if p != code and code.startswith(p + "/"):
                cl.refuse("closure-wide-pin", pid, 0, p)
        cl.scan()
        refused += cl.refused
        roots[claim] = {"code": code, "pinned_trees": sorted(pinned_trees), "pinned_files": sorted(pinned_files),
                        "uses": sorted(set(cl.uses))}
    seen, uniq = set(), []
    for r in sorted(refused, key=lambda x: (RULES.index(x["rule"]), x["path"], x["target"], x["line"])):
        key = (r["rule"], r["path"], r["target"], r["line"])
        if key not in seen:
            seen.add(key)
            uniq.append(r)
    return {"schema": REPORT_SCHEMA, "refused": uniq, "roots": roots}


def one_line(msg: str) -> str:
    """A setup line's text on one line: each control character (a line or paragraph separator included) is written
    as a code, \\xNN or \\uNNNN."""
    out = []
    for c in msg:
        o = ord(c)
        if o < 0x20 or 0x7f <= o < 0xa0:
            out.append("\\x%02x" % o)
        elif o in (0x2028, 0x2029):
            out.append("\\u%04x" % o)
        else:
            out.append(c)
    return "".join(out)


def out_target(out: str) -> Path:
    """The --out path, checked before anything is judged: not a link, not a folder, in a folder that stands and
    that this process can write."""
    p = Path(out)
    if p.is_symlink():
        raise SetupError(f"--out {out}: a link, not a file the tool writes; the report was not written")
    if p.is_dir():
        raise SetupError(f"--out {out}: a folder, not a file; the report was not written")
    d = p.parent
    if not d.is_dir() or d.is_symlink():
        raise SetupError(f"--out {out}: its folder does not stand (or is a link); the report was not written")
    if not os.access(d, os.W_OK | os.X_OK):
        raise SetupError(f"--out {out}: its folder is not writable by this process; the report was not written")
    return p


def write_whole(p: Path, data: str):
    """The report written whole or not at all: to a new file beside the path, then one rename onto it."""
    fd, tmp = None, None
    try:
        fd, tmp = tempfile.mkstemp(prefix="." + p.name + ".", suffix=".tmp", dir=str(p.parent))
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            fd = None
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        mask = os.umask(0)
        os.umask(mask)
        os.chmod(tmp, 0o666 & ~mask)   # the mode a plain write would give, not the new file's 0600
        os.replace(tmp, p)
        tmp = None
    except OSError:
        raise SetupError(f"--out {p}: a write fault; the report was not written")
    finally:
        if fd is not None:
            os.close(fd)
        if tmp is not None:
            try:
                os.unlink(tmp)
            except OSError:
                pass


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="the K1 module closure gate")
    ap.add_argument("--repo", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--closures", default=str(GATE / "ci" / "closure" / "CLOSURES.json"))
    a = ap.parse_args(argv)
    try:
        target = out_target(a.out)
        closures = read_closures(Path(a.closures))
        out = check(Path(a.repo).resolve(), closures)
        write_whole(target, json.dumps(out, indent=1, sort_keys=True, ensure_ascii=False) + "\n")
    except (SetupError, tc.SetupError) as e:
        print(f"premise_closure: setup error: {one_line(str(e))}")
        return 2
    except Exception as e:   # any other read or write fault is setup, never a refusal (exit 1)
        print(f"premise_closure: setup error: {one_line(type(e).__name__ + ': ' + str(e))}")
        return 2
    print("premise_closure: %d root(s), %d refused" % (len(out["roots"]), len(out["refused"])))
    return 1 if out["refused"] else 0


if __name__ == "__main__":
    sys.exit(main())
