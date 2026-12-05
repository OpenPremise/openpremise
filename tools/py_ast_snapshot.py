"""The kernel's one input frontend: a serialised CPython `ast` snapshot of every Python file of one input, in the node
form kernel/schema/PY-AST-SNAPSHOT.json describes (the same form the K1 projection compares, so the kernel passes
trees through unchanged).

    python3.14 -I -B tools/py_ast_snapshot.py --input DIR --out SNAPSHOT.json [--caps CAPS.json] [--scope-declaration DECL.json]
    python3.14 -I -B tools/py_ast_snapshot.py --schema kernel/schema/PY-AST-SNAPSHOT.json   (write the schema)

The input is a directory; every regular file under it except anything under __pycache__/ is listed, in the sorted
order of its paths, with its bytes (base64), size and sha256, so the kernel's ingest checks, its digests and its span
hashes read the same bytes. Every file ending .py gets `outcome`, its ONE OUTCOME: the word of the first of six
stages that refused it, or the passing word, as {"word", "line", "col", "warnings"}: `line` and `col` the refusing
exception's lineno and offset (null where it gives none, and null for every code-stage word), `warnings` the count of
warnings the interpreter raised over the parse and symbol-table stages run (counted under a filter the tool sets
itself, never printed). The code stage's warnings are neither counted nor kept: its child runs under -W ignore
and prints none, so the count is of the parse and symbol-table stages alone, never of all four. The words,
the stages and their order are read from kernel/vocab/SYNTAX-DATA.json, found from this file's own place; the tool
holds the six stage names in its run order and spells each word at its own line, and the data file is what it checks
them against (it stops if one is not there). The stages, in order:
  entry         the entry as the listing gives it, nothing read: a cap's word (below)
  decode        a leading byte order mark, an encoding other than UTF-8 declared in the first two lines (line ends
                made line feeds for that read), or bytes that are not strict UTF-8
  parse         ast.parse(text, filename=path) over the strict UTF-8 decode of the entry's bytes
  symbol_table  symtable.symtable(text, path, "exec") over the same text
  code          the interpreter's own py_compile module compiles A COPY OF THE BYTES THE TOOL READ in a child
                process, one child a file: the bytes the earlier stages judged are written to the one file
                <scratch>/c.py (written again for each file, gone with the folder), and argv is [sys.executable,
                "-I", "-W", "ignore", "-X", "pycache_prefix=<scratch>", "-m", "py_compile", "<scratch>/c.py"],
                never a command string (-W ignore: the child prints no warning, so a warning line can never stand
                before its error, and none is counted or kept); the source's own path is no argument of the child;
                an environment built whole (empty);
                standard input the null device; each of its two streams taken up to a bound and the rest read and
                dropped; its cache written only under a scratch folder made for the run and removed after. Exit 0
                is the stage passed. Exit 1 is told apart by the FORM of the first line of the child's error
                stream, before a word is written (no number or text is read out of it). The code stage writes
                four words. Every form by which py_compile reports that the COMPILE raised is code_refused: its
                form for a syntax error (`  File "<scratch>/c.py", line N`, or `SyntaxError: ...` where it gives
                no line), and its form for any other exception of the compile, `Sorry: <class name>: ...`, for
                every class but the two that are limits; `Sorry: RecursionError: ...` is code_recursion_limit and
                `Sorry: MemoryError: ...` is code_memory_limit (limits of the stage, which depend on the host as
                well as the bytes); code_time_limit is the bound's (below). Only a first line that is none of the
                module's forms for a compile that raised (the operating system's error of the child's read or
                cache write, an empty stream, any other line) stops the tool (exit 1), as a signal or any other
                exit does: no outcome is written for a kind that cannot be told. Line and col are null for every
                code word. The file is never imported and nothing of it runs.
                Where the caps file gives code_seconds, a child not done in that many seconds is killed (SIGKILL to
                its own pid) and reaped, and the file's outcome is code_time_limit, line and col null: a limit of
                ours, which depends on the host as well as the bytes; the tool goes on to the next file. With no
                code_seconds entry the child has no time bound
  node_form     the Module node in node form (below), written as the document's writer will write it
By the stage of the word: a parse word's entry also gets `error`; a symbol-table or code word's entry, and the passing
word's, get `tree`; an entry or decode word's, and a node-form word's, get neither:
  tree   the Module node in node form (below)
  error  {"kind": "SyntaxError", "msg": e.msg, "lineno": e.lineno}  for a SyntaxError (a null byte is one in 3.14,
         with lineno null), or
         {"kind": "ValueError" | "RecursionError" | "MemoryError", "msg": str(e)[:120], "lineno": null}  for a
         too-deep tree or the C parser's stack limit; the old core's parse turns ValueError/RecursionError into its
         refusal text and gap line (and raises on MemoryError), so the kernel can too
An entry that gets `tree` also gets `logical_line_starts`: where each LOGICAL line of the file begins, as the list
of [line, column] of the first token of every logical line, in order (line from 1, column from 0 in characters), by
the interpreter's own tokenize module (tokenize.generate_tokens) over the same decoded text the parser read;
indent, dedent, comment and blank-line tokens begin no logical line. Nothing of the file is run: tokenize reads text.
A statement is first on its logical line exactly where its start, as the tree gives it, is in the list. The tree
counts a column in bytes of the line's text and tokenize in characters; before the first token of a logical line
only indentation stands, one byte and one character each, so the list's entries are the tree's starts directly;
a start that is not first on its line is compared only after its byte column is turned into a character column
over that line's own text. The member is null for the whole file, and never a guess, where tokenize raises one of
its own errors while the file's tokens are read (tokenize.TokenError, or SyntaxError with its subclasses
IndentationError and TabError; anything else raised there is the tool's stop as it is today), or where the two
disagree by any of three tests:
  T1  every statement's start (the byte column turned into a character column) is the start of some written
      token (not an indent, a dedent, a comment or a line end);
  T2  every entry of the list is a statement's start, the `@` that begins a decorator of a definition (the last
      `@` token before the token the decorator's expression starts at), or the keyword of a clause the tree gives
      no statement start: `else`, `except` (at the start of a handler), `finally`, `case` (the pinned tree starts
      an `elif`'s If at its keyword, so an `elif` is a statement's start);
  T3  the entries that are statement starts are as many as the statements whose start is in the list; the `@`
      entries are as many as the tree's decorators; the `else` entries as many as the If, For, AsyncFor, While,
      Try and TryStar statements with an else body (an If's orelse that is an `elif` is none), the `except`
      entries as many as the handlers, the `finally` entries as many as the Try and TryStar statements with a
      final body, and the `case` entries as many as the match statements' cases.
The member is one pair of small integers a logical line: it is inside the tool's bounds as every other member is,
and a snapshot past a bound with it ends as a snapshot past that bound ends (below), with no new word.
A symbol-table or code word's file whose tree the node form cannot carry still stops the whole input, exit 2, as
before. A file whose relative path is not UTF-8 is never read and has no entry in `files`: it stands in the
top-level list `files_path_form` (present on every snapshot, empty where no name fails), in the listing's order, as
{"path_byte_count", "path_sha256", "outcome"} over the path's bytes joined by "/", with the entry stage's word.
What the walk passes over is said, and nothing of it but four counts: the top-level member `walk_left_out`
(present on every snapshot, after `files_path_form`, four zeros where nothing was passed over) is one object of
exactly these four names in this order, each a non-negative integer, counted in the same loop as the listing (no
second walk):
  symlinks                     every entry the walk meets that is a symbolic link, whatever it points at and
                               wherever it stands (under a __pycache__ folder too). The walk follows no link, so
                               nothing beneath a linked folder is met or counted.
  under_pycache                every regular file (no link) with a part named __pycache__ in its path.
  not_regular                  every entry that is no symbolic link, no folder and no regular file (a pipe, a
                               socket, a device), wherever it stands.
  folders_with_no_listed_file  every folder (no link) that is not named __pycache__, has no part named
                               __pycache__ in its path, is not the input folder itself, and has NO LISTED FILE at
                               any depth beneath it. A LISTED FILE is an entry the walk gives a line: an entry of
                               `files` (a cap's word among them) or of `files_path_form`.
One entry is counted in one count: the tests in the order above, the first that holds. No name, no path and no
content of anything passed over is written.

Caps: --caps names a caps file (schema assure.py-ast-snapshot.caps/v1; a head of schema, rule, scope_note and caps,
each cap an id, a reader naming this tool, and exactly one of value and value_text). Of its ids, file_bytes is
tested by lstat before a file is opened and by a read of at most the cap plus one byte: a file over it carries
over_size_cap; input_bytes is met once the bytes read so far, in the listing's order, reach it, and each file not read
after it is met carries not_read_input_cap. Both reach every file listed, whatever its suffix. code_seconds is the
code stage's bound in seconds a file (above). A capped entry holds
only `outcome`: no bytes, sha256 or content_b64.

The facts reader also bounds a serialized snapshot at 24 MiB. Under a typed Flask or Django declaration,
the tool can apply a 64 KiB per-file cap to off-root PNG, JPEG, GIF and web-font files when the normal
document would exceed that bound and the budgeted document fits. With "." as an app root only tests,
examples and docs directories are candidates across both profiles. Django also accepts static, staticfiles
and vendor directories with a repository-wide root. All Python sources, refusals, paths and walk counters stay
in the input. A retained path with the cap word has an unread payload. The optional top-level app_root_scope
records the original declaration SHA-256, roots, both bounds, the full serialized length and the observed
size of each such file. A remaining oversized Django document can pack complete AST positions into
@pos arrays if it fits the wire bound and its lossless expansion fits 64 MiB. Both extensions are
described in kernel/schema/PY-AST-SNAPSHOT-SCOPE.md.
An existing aggregate input budget retains its ordinary walk. For a separately
supplied declaration use --scope-declaration with the exact file given to the kernel.

Node form: {"_type": class name, then every name in the class's _fields in that order, then lineno, col_offset,
end_lineno, end_col_offset when the node has them}. A field holding a node is a node; a list is a list; a Constant's
value is bare when it is a str, a bool, None or an int in (-2^53, 2^53), and otherwise tagged: {"_int": decimal},
{"_float": repr}, {"_complex": repr}, {"_bytes": hex}, {"_ellipsis": true}. Any other value is an error, never a guess.

The interpreter is pinned: the tool refuses to run unless it is CPython 3.14.8 exactly
(the release kernel/src/k1/mod.rs python_pinned accepts).
Stdlib only; it never imports or runs the input's code.

Exit 2: refused; two of its endings are a write of the snapshot that fails with the system's error for a file too
large, and a memory error outside the parse of one file while the snapshot is made or dumped (exit 1 where the refusal
itself cannot be raised). Exit 3: the input folder is missing, is not a folder, or it or a name in it cannot be looked
at. Exit 4: an entry under the input cannot be read. Exit 5: every other failure to open or write an output. Exit 1:
any other failure, among them the code stage's child ended by a signal or by an exit other than 0 or 1 (never by
its bound) or by exit 1 with a first error line that is none of py_compile's forms for a compile that raised, a
vocabulary data file that is
absent or not of its form, and a caps file that cannot be read or is not of its form (each a closed line naming no
path and no text of the file; nothing is written
and nothing goes to standard output). This text does not state what stands at the output path, or what is printed, when a write fails."""
from __future__ import annotations

import argparse
import ast
import base64
import codecs
import errno
import hashlib
import io
import json
import os
import platform
import re
import selectors
import shutil
import subprocess
import symtable
import sys
import tempfile
import time
import tokenize
import warnings
from pathlib import Path
from tokenize import detect_encoding

SCHEMA = "assure.py-ast-snapshot/v2"
WALK_LEFT_OUT = ("symlinks", "under_pycache", "not_regular", "folders_with_no_listed_file")   # in this order
CAPS_SCHEMA = "assure.py-ast-snapshot.caps/v1"
PINNED = (3, 14, 8)
POSITIONS = ("lineno", "col_offset", "end_lineno", "end_col_offset")
INT_EXACT = 2 ** 53
VOCAB = Path(__file__).resolve().parent.parent / "kernel" / "vocab" / "SYNTAX-DATA.json"
STAGES = ("entry", "decode", "parse", "symbol_table", "code", "node_form")   # the order the tool runs them in
STREAM_BOUND = 65536   # bytes of each of the code stage's child's two streams kept; the rest is read and dropped
COPY_NAME = "c.py"   # the one file in the run's scratch folder the code stage's child compiles: the bytes the tool read

ARGS_LINE = "py_ast_snapshot: refused, the arguments are not --input DIR --out FILE or --schema FILE"
INPUT_LINE = "py_ast_snapshot: refused, the input folder is missing, is not a folder or cannot be listed"
OUTPUT_LINE = "py_ast_snapshot: failed, the output file cannot be written"
UNEXPECTED_LINE = "py_ast_snapshot: failed, an unexpected error; nothing is written"
SNAPSHOT_DEEP_LINE = "py_ast_snapshot: refused, the snapshot is deeper than the node form carries (outside the snapshot's subset)"
SIZE_LINE = "py_ast_snapshot: refused, the input's snapshot is larger than the file-size limit"
MEMORY_LINE = "py_ast_snapshot: refused, the input's snapshot is larger than the memory the tool has"
VOCAB_LINE = "py_ast_snapshot: failed, the vocabulary data file is absent or not of its form; nothing is written"
CAPS_LINE = "py_ast_snapshot: failed, the caps file cannot be read or is not of its form; nothing is written"


class Refused(Exception):
    """An ending of the tool's own: its exit and its one fixed line."""

    def __init__(self, code, line):
        super().__init__(code, line)
        self.code, self.line = code, line


def entry_line(n, what):
    return "py_ast_snapshot: refused, entry %d of the listing %s" % (n, what)


class NotCarried(Exception):
    """A constant the node form cannot carry as UTF-8 JSON."""


def const(v):
    if v is None or isinstance(v, bool):
        return v
    if isinstance(v, str):
        try:
            v.encode("utf-8")
        except UnicodeEncodeError:
            raise NotCarried() from None
        return v
    if isinstance(v, int):
        if -INT_EXACT < v < INT_EXACT:
            return v
        try:
            return {"_int": str(v)}
        except ValueError:   # too long for the interpreter to write in decimal
            raise NotCarried() from None
    if isinstance(v, float):
        return {"_float": repr(v)}
    if isinstance(v, complex):
        return {"_complex": repr(v)}
    if isinstance(v, bytes):
        return {"_bytes": v.hex()}
    if v is Ellipsis:
        return {"_ellipsis": True}
    raise TypeError("a constant of kind %s has no node form" % type(v).__name__)


def node(n):
    if isinstance(n, ast.AST):
        out = {"_type": type(n).__name__}
        for f in n._fields:
            v = getattr(n, f, None)
            out[f] = const(v) if (isinstance(n, ast.Constant) and f == "value") else node(v)
        for p in POSITIONS:
            if hasattr(n, p):
                out[p] = getattr(n, p)
        return out
    if isinstance(n, list):
        return [node(x) for x in n]
    return n if (n is None or isinstance(n, (str, int, bool))) else const(n)


CLAUSE_KEYWORDS = ("else", "except", "finally", "case")   # the clauses the pinned tree gives no statement start
NOT_STARTING = (tokenize.INDENT, tokenize.DEDENT, tokenize.COMMENT, tokenize.NL, tokenize.NEWLINE,
                tokenize.ENCODING, tokenize.ENDMARKER)   # tokens that begin no logical line


def char_col(lines, lineno, col):
    """The tree's byte column `col` on line `lineno` as a character column over that line's own text, or None where
    it is no character boundary of a line there is."""
    if not (isinstance(lineno, int) and isinstance(col, int) and 1 <= lineno <= len(lines) and col >= 0):
        return None
    raw = lines[lineno - 1].encode("utf-8")
    if col > len(raw):
        return None
    try:
        return len(raw[:col].decode("utf-8"))
    except UnicodeDecodeError:
        return None


def logical_line_starts(text: str, tree):
    """The file's `logical_line_starts`: the [line, column] of the first token of every logical line, by tokenize
    over `text`, the decoded text the parser read; or None where tokenize raises one of its own errors or where the
    list and the tree disagree by T1, T2 or T3 (the module's text above). Anything else raised is not caught."""
    toks = []
    try:
        with warnings.catch_warnings():   # nothing tokenize warns of is printed or counted
            warnings.simplefilter("ignore")
            toks = list(tokenize.generate_tokens(io.StringIO(text).readline))
    except (tokenize.TokenError, SyntaxError):   # IndentationError and TabError are SyntaxError's subclasses
        return None
    starts, at_start, firsts = [], True, {}
    for i, t in enumerate(toks):
        if t.type == tokenize.NEWLINE:
            at_start = True
        if t.type in NOT_STARTING:
            continue
        if at_start:
            starts.append(t.start)
            firsts[t.start] = i
            at_start = False
    token_at = {}   # the written token that starts at each place (an indent, a dedent or a line end is none)
    for i, t in enumerate(toks):
        if t.type not in NOT_STARTING:
            token_at.setdefault(t.start, i)
    lines = re.split(r"\r\n|\r|\n", text)
    pos = lambda n: (n.lineno, char_col(lines, n.lineno, n.col_offset))
    stmts = [n for n in ast.walk(tree) if isinstance(n, ast.stmt)]
    stmt_starts = [pos(n) for n in stmts]
    if any(p[1] is None or p not in token_at for p in stmt_starts):   # T1
        return None
    entries = set(starts)
    deco_at = set()   # the `@` of each decorator: the last `@` before the token its expression starts at
    n_deco = 0
    want = {"else": 0, "except": 0, "finally": 0, "case": 0}
    handlers = set()
    for n in ast.walk(tree):
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            for d in n.decorator_list:
                i = token_at.get(pos(d))
                while i is not None and i > 0 and not (toks[i].type == tokenize.OP and toks[i].string == "@"):
                    i -= 1
                if i is None or not (toks[i].type == tokenize.OP and toks[i].string == "@"):
                    return None
                deco_at.add(toks[i].start)
                n_deco += 1
        if isinstance(n, ast.If) and n.orelse:
            o = n.orelse[0]
            is_elif = (len(n.orelse) == 1 and isinstance(o, ast.If)
                       and toks[token_at[pos(o)]].type == tokenize.NAME and toks[token_at[pos(o)]].string == "elif")
            want["else"] += 0 if is_elif else 1
        if isinstance(n, (ast.For, ast.AsyncFor, ast.While, ast.Try, ast.TryStar)) and n.orelse:
            want["else"] += 1
        if isinstance(n, (ast.Try, ast.TryStar)):
            want["except"] += len(n.handlers)
            want["finally"] += 1 if n.finalbody else 0
            for h in n.handlers:
                p = pos(h)
                if p[1] is None:
                    return None
                handlers.add(p)
        if isinstance(n, ast.Match):
            want["case"] += len(n.cases)
    stmt_set = set(stmt_starts)
    got = {"stmt": 0, "@": 0, "else": 0, "except": 0, "finally": 0, "case": 0}
    for p in starts:   # T2: each entry is one of the three
        t = toks[firsts[p]]
        if p in stmt_set:
            got["stmt"] += 1
        elif t.type == tokenize.OP and t.string == "@" and p in deco_at:
            got["@"] += 1
        elif t.type == tokenize.NAME and t.string in CLAUSE_KEYWORDS \
                and (t.string != "except" or p in handlers):
            got[t.string] += 1
        else:
            return None
    if got["stmt"] != sum(1 for p in stmt_starts if p in entries) or got["@"] != n_deco or len(deco_at) != n_deco \
            or any(got[k] != want[k] for k in want):   # T3
        return None
    return [[line, col] for line, col in starts]


def listable(folder) -> bool:
    """The folder opens for listing and each name in it can be looked at, without following links."""
    try:
        with os.scandir(folder) as it:
            for e in it:
                os.lstat(e.path)
    except OSError:
        return False
    return True


def declared(d: bytes):
    """The standard library's reading of a source's declared encoding, over d (line ends made line feeds):
    None (UTF-8, the file goes on), "bom" or "encoding"."""
    try:
        name = detect_encoding(io.BytesIO(d).readline)[0]
    except SyntaxError as e:
        if d.startswith(b"\xef\xbb\xbf"):
            return "bom"
        if isinstance(e.__context__, LookupError):
            return "encoding"
        if isinstance(e.__context__, UnicodeDecodeError):
            try:
                d.decode("utf-8")
            except UnicodeDecodeError:
                return declared(bytes(b if b < 128 else 0x3F for b in d))
            return "encoding"
        return None
    except Exception:
        return "encoding"
    try:
        name = codecs.lookup(name).name
    except Exception:
        return "encoding"
    if name == "utf-8":
        return None
    return "bom" if name == "utf-8-sig" else "encoding"


class Words:
    """The stages and their outcome words as the vocabulary data file gives them: one spelling, read, never held here.
    word(stage, w) is w where the file lists w under that stage, and the file is refused otherwise (exit 1)."""

    def __init__(self, path: Path):
        try:
            doc = json.loads(path.read_bytes().decode("utf-8"))
            rows = list(doc["stages"]) + list(doc["unplaced_stages"])
            ordered = sorted((r for r in rows if r.get("order") is not None), key=lambda r: r["order"])
            if [r.get("order") for r in ordered] != list(range(1, len(ordered) + 1)) or len(ordered) != len(rows):
                raise ValueError
            self.by_stage = {}
            for r in ordered:
                if not (isinstance(r["stage"], str) and isinstance(r["outcomes"], list) and r["outcomes"]
                        and all(isinstance(w, str) for w in r["outcomes"]) and r["stage"] not in self.by_stage):
                    raise ValueError
                self.by_stage[r["stage"]] = list(r["outcomes"])
            if tuple(self.by_stage) != STAGES:   # the file's order is the order the tool runs, in every run
                raise ValueError
            words = [w for ws in self.by_stage.values() for w in ws]
            self.passing = doc["passing"]
            if not isinstance(self.passing, str) or len(set(words)) != len(words) or self.passing in words:
                raise ValueError
        except Exception:
            raise Refused(1, VOCAB_LINE) from None

    def word(self, stage: str, w: str) -> str:
        if w not in self.by_stage[stage]:
            raise Refused(1, VOCAB_LINE)
        return w


def read_caps(path) -> dict:
    """The caps file: {cap id: figure}; only the three ids of this tool's reader, each at most once."""
    try:
        with open(path, "rb") as f:
            doc = json.loads(f.read().decode("utf-8"))
        if set(doc) != {"schema", "rule", "scope_note", "caps"} or doc["schema"] != CAPS_SCHEMA:
            raise ValueError
        if not (isinstance(doc["rule"], str) and isinstance(doc["scope_note"], str) and isinstance(doc["caps"], list)):
            raise ValueError
        caps = {}
        for c in doc["caps"]:
            if not (isinstance(c, dict) and {"id", "reader"} <= set(c) and set(c) <= {"id", "reader", "value", "value_text"}):
                raise ValueError
            if c["id"] not in ("file_bytes", "input_bytes", "code_seconds") or c["id"] in caps \
                    or c["reader"] != "tools/py_ast_snapshot.py":
                raise ValueError
            v, vt = c.get("value"), c.get("value_text")
            if (v is None) == (vt is None):
                raise ValueError
            if v is not None:
                if not (type(v) is int and v >= 0):
                    raise ValueError
                caps[c["id"]] = v
            else:
                if not (isinstance(vt, str) and vt.isascii() and vt.isdigit() and (vt == "0" or not vt.startswith("0"))):
                    raise ValueError
                caps[c["id"]] = int(vt)
        return caps
    except Exception:
        raise Refused(1, CAPS_LINE) from None


def outcome(word, line=None, col=None, warned=0) -> dict:
    return {"word": word, "line": line, "col": col, "warnings": warned}


class ChildFault(Exception):
    """The code stage's child ended other than by exit 0 or 1, and not by its bound, or by exit 1 with a first error
    line that is none of py_compile's forms for a compile that raised: no word, the tool stops (exit 1)."""


def code_exit_one(first: bytes, copy: str):
    """The code stage's word for the child's exit 1, by the FORM of the first line of its error stream (`first`, the
    bytes before the first line feed), or None where the line is of no form below: then no word can be told and the
    tool stops. Read from py_compile's own text at the pinned interpreter: PyCompileError's message is
    traceback.format_exception_only of the error where its class is SyntaxError itself, and "Sorry: <class name>:
    <value>" for every other exception of the compile; main() writes it with exit 1, and writes str() of an OSError
    (the source not read, the cache not made) with exit 1 as well. Every form of a compile that raised is the code's
    refusal but the two classes that are limits; str() of an OSError is no form of a compile that raised, and stays
    the tool's fault. No number or text is read out of the line; only the class name's form is matched."""
    if re.fullmatch(rb'  File "%s", line [0-9]+' % re.escape(os.fsencode(copy)), first) or \
            first.startswith(b"SyntaxError: "):   # the syntax error's form, with a line, or with none given
        return "code_refused"
    sorry = re.match(rb"Sorry: ([A-Za-z_][A-Za-z0-9_]*): ", first)   # every other exception of the compile
    if sorry is None:
        return None
    if sorry.group(1) == b"RecursionError":
        return "code_recursion_limit"
    if sorry.group(1) == b"MemoryError":
        return "code_memory_limit"
    return "code_refused"


def code_child(data: bytes, scratch: str, seconds):
    """The code stage: the bytes the tool read are written to the one file COPY_NAME in the scratch folder, and one
    child of this interpreter compiles that copy with py_compile. Its exit code and the first line of its error
    stream, or None where it did not finish within `seconds` (then it is killed by its own pid and reaped)."""
    copy = os.path.join(scratch, COPY_NAME)
    fd = os.open(copy, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
    with open(fd, "wb") as f:
        f.write(data)
    argv = [sys.executable, "-I", "-W", "ignore", "-X", "pycache_prefix=" + scratch, "-m", "py_compile", copy]
    deadline = None if seconds is None else time.monotonic() + seconds
    proc = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            env={}, cwd=scratch, close_fds=True)
    taken = {proc.stdout: bytearray(), proc.stderr: bytearray()}   # each kept up to STREAM_BOUND; only the error
    # stream's first line is looked at, for its form, and only where the exit is 1
    over = False
    try:
        with selectors.DefaultSelector() as sel:
            for f in taken:
                sel.register(f, selectors.EVENT_READ)
            while sel.get_map() and not over:
                left = None if deadline is None else deadline - time.monotonic()
                if left is not None and left <= 0:
                    over = True
                    break
                for key, _ in sel.select(left):
                    chunk = os.read(key.fd, 65536)
                    if not chunk:
                        sel.unregister(key.fileobj)
                        continue
                    kept = taken[key.fileobj]
                    kept += chunk[:max(0, STREAM_BOUND - len(kept))]
        if not over:
            try:
                proc.wait(timeout=None if deadline is None else max(0.0, deadline - time.monotonic()))
            except subprocess.TimeoutExpired:
                over = True
        if over:
            proc.kill()
            proc.wait()
            return None
        return proc.returncode, bytes(taken[proc.stderr]).split(b"\n", 1)[0], copy
    finally:
        if proc.returncode is None:
            proc.kill()
            proc.wait()
        proc.stdout.close()
        proc.stderr.close()


def stages(words: Words, entry: dict, data: bytes, path: str, scratch: str, seconds):
    """The decode, parse, symbol-table and code stages over one .py file (its bytes; for the code stage a copy of
    them, in a child, by code_child). Where decode or parse refuses, entry
    gets `outcome` (and a parse word `error`) and None is returned; otherwise (tree, refused, warnings), refused the
    symbol-table or code stage's (stage, word, line, col) or None, for the node form, which snapshot() makes."""
    found = declared(data.replace(b"\r\n", b"\n").replace(b"\r", b"\n"))
    if found == "bom":
        entry["outcome"] = outcome(words.word("decode", "byte_order_mark"))
        return
    if found == "encoding":
        entry["outcome"] = outcome(words.word("decode", "encoding_declared"))
        return
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        entry["outcome"] = outcome(words.word("decode", "not_utf8"))
        return
    refused = tree = None
    with warnings.catch_warnings(record=True) as seen:
        warnings.simplefilter("always")
        try:
            tree = ast.parse(text, filename=path)
        except SyntaxError as e:
            entry["error"] = {"kind": "SyntaxError", "msg": e.msg, "lineno": e.lineno}
            refused = ("parse", "syntax_error", e.lineno, e.offset)
        except ValueError as e:   # a null byte is a SyntaxError in 3.14
            entry["error"] = {"kind": "ValueError", "msg": str(e)[:120], "lineno": None}
            refused = ("parse", "value_error", None, None)
        except RecursionError as e:
            entry["error"] = {"kind": "RecursionError", "msg": str(e)[:120], "lineno": None}
            refused = ("parse", "parse_recursion_limit", None, None)
        except MemoryError as e:   # f3: the C parser's stack limit, caught per file so the rest of the input
            entry["error"] = {"kind": "MemoryError", "msg": str(e)[:120], "lineno": None}  # is not lost
            refused = ("parse", "parse_memory_limit", None, None)
        if refused is None:
            try:
                symtable.symtable(text, path, "exec")
            except SyntaxError as e:
                refused = ("symbol_table", "symbol_table_refused", e.lineno, e.offset)
            except RecursionError:
                refused = ("symbol_table", "symbol_table_recursion_limit", None, None)
            except MemoryError:
                refused = ("symbol_table", "symbol_table_memory_limit", None, None)
    warned = len(seen)   # of the parse and symbol-table stages alone
    if refused is None:
        got = code_child(data, scratch, seconds)
        if got is None:   # the bound passed: a limit of ours, the file's outcome, and the tool goes on
            refused = ("code", "code_time_limit", None, None)
        elif got[0] == 1:   # told apart by its first error line's form before a word is written, or the tool stops
            told = code_exit_one(got[1], got[2])
            if told is None:
                raise ChildFault()
            refused = ("code", told, None, None)
        elif got[0] != 0:   # a signal or another exit: the interpreter's fault
            raise ChildFault()
    if refused is not None and refused[0] == "parse":
        entry["outcome"] = outcome(words.word(*refused[:2]), refused[2], refused[3], warned)
        return None
    return tree, refused, warned, text


# Same on-wire bound as trunk::facts::PY_BOUNDS. Ordinary snapshots stay byte-for-byte
# compatible. Only a verified declaration can select the second, budgeted encoding.
SNAPSHOT_BYTES = 24 * 1024 * 1024
RESTORED_SNAPSHOT_BYTES = 64 * 1024 * 1024
POSITION_ENCODING = "four-positions-v1"
COMPACT_MAX_NESTING = 256
MEDIA_FILE_BYTES = 64 * 1024
SCOPE_SCHEMA = "assure.py-ast-snapshot.app-root-scope/v1"
MEDIA_EXTENSIONS = {".png", ".jpg", ".jpeg", ".gif", ".woff", ".woff2"}


def unique_fields(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate declaration field")
        result[key] = value
    return result


def scope_mentions(value, words):
    if isinstance(value, dict):
        for key, item in value.items():
            scope_mentions(key, words)
            scope_mentions(item, words)
    elif isinstance(value, list):
        for item in value:
            scope_mentions(item, words)
    elif isinstance(value, str):
        for token in (value, *re.split(r"[^/\w.-]+", value)):
            if token:
                words.add(Path(token).as_posix())


def media_candidate(path, roots, mentioned, django_assets=False):
    p = Path(path)
    if p.suffix.lower() not in MEDIA_EXTENSIONS:
        return False
    if p.name.startswith(("Dockerfile.", "Containerfile.")):
        return False
    if (path in mentioned or p.name in mentioned or any(part in mentioned for part in p.parts[:-1])
            or any(parent.as_posix() in mentioned for parent in p.parents if parent != Path("."))):
        return False
    if any(r != "." and (path == r or path.startswith(r + "/")) for r in roots):
        return False
    dirs = {"tests", "examples", "docs"}
    if django_assets:
        dirs.update(("static", "staticfiles", "vendor"))
    return "." not in roots or bool(dirs.intersection(p.parts[:-1]))


def begin_scope(root, external, caps):
    # An existing aggregate input budget depends on the number of bytes already
    # read at each original walk position. Preserve that entire reading.
    if "input_bytes" in caps:
        return None
    path = external if external is not None else root / "declaration.json"
    try:
        limit = min(1024 * 1024, caps.get("file_bytes", 1024 * 1024))
        if path.is_symlink() or not path.is_file() or path.stat().st_size > limit:
            return None
        with path.open("rb") as stream:
            raw = stream.read(limit + 1)
        if len(raw) > limit:
            return None
        declared = json.loads(raw, object_pairs_hook=unique_fields)
        if not isinstance(declared, dict):
            return None
        identity = (declared.get("schema") == "assure.identity.declaration/v1"
                    and declared.get("stack") in ("python/flask", "python/django"))
        flask = (declared.get("schema") == "assure.python-auth.declaration/v1"
                 and declared.get("language") == "python" and declared.get("idiom") == "flask-session-decorator")
        if not (identity or flask):
            return None
        roots = declared.get("app_roots")
        if not isinstance(roots, list) or not roots:
            return None
        for r in roots:
            if not isinstance(r, str) or "\\" in r or any(ord(c) < 32 for c in r):
                return None
            if r != "." and any(part in ("", ".", "..") for part in r.split("/")):
                return None
        mentioned = set()
        scope_mentions(declared, mentioned)
    except (OSError, UnicodeError, ValueError, RecursionError):
        return None
    return raw, roots, mentioned, identity and declared.get("stack") == "python/django"


def media_stat(status):
    return (status.st_dev, status.st_ino, status.st_mode, status.st_mtime_ns, status.st_ctime_ns, status.st_size)


def restore_media(root, path, record):
    n, stamp = record
    try:
        if media_stat(os.lstat(root / path)) != stamp:
            raise OSError
        with open(root / path, "rb", opener=lambda p, flags: os.open(p, flags | os.O_NOFOLLOW)) as stream:
            if media_stat(os.fstat(stream.fileno())) != stamp:
                raise OSError
            data = stream.read(stamp[-1] + 1)
            if len(data) != stamp[-1] or media_stat(os.fstat(stream.fileno())) != stamp:
                raise OSError
    except OSError:
        raise Refused(4, entry_line(n, "changed during the listing")) from None
    return {"bytes": len(data), "sha256": hashlib.sha256(data).hexdigest(),
            "content_b64": base64.b64encode(data).decode("ascii")}


def scope_identity_matches(doc, raw, roots):
    embedded = doc["files"].get("declaration.json")
    return ((embedded is None or embedded.get("sha256") == hashlib.sha256(raw).hexdigest())
            and all(root == "." or (root.endswith(".py") and root in doc["files"])
                    or any(path.startswith(root + "/") for path in doc["files"]) for root in roots))


def compact_depth_fits(doc):
    # The strict JSON decoder counts every object and array, including the root
    # and an @pos array, up to 256 enclosing containers.
    stack = [(doc, 1)]
    while stack:
        value, depth = stack.pop()
        if depth > COMPACT_MAX_NESTING:
            return False
        children = value.values() if isinstance(value, dict) else value
        stack.extend((child, depth + 1) for child in children if isinstance(child, (dict, list)))
    return True


def compact_positions(doc, scope, bound, restored_size=None):
    """Select a lossless position encoding only when it crosses the wire bound."""
    if scope is None or not scope[3] or not scope_identity_matches(doc, scope[0], scope[1]):
        return None
    if restored_size is None:
        restored_size = len(dump(doc))
    if not bound < restored_size <= RESTORED_SNAPSHOT_BYTES:
        return None

    # Visit only ASTs. The final four ordinary fields are in schema order. Keeping the
    # traversal iterative also preserves the producer's existing syntax-depth limit.
    stack = [entry["tree"] for entry in doc["files"].values() if "tree" in entry]
    nodes = []
    while stack:
        value = stack.pop()
        if isinstance(value, list):
            stack.extend(value)
        elif isinstance(value, dict):
            if "@pos" in value:
                return None
            stack.extend(v for v in value.values() if isinstance(v, (list, dict)))
            if (isinstance(value.get("_type"), str) and tuple(value)[-4:] == POSITIONS
                    and all(v is None or type(v) is int and 0 <= v < 2**63
                            for v in (value[k] for k in POSITIONS))):
                nodes.append(value)
    if not nodes:
        return None

    # Keep just the references to eligible nodes. A duplicate copy of every AST would
    # cost more memory than the largest admitted restored document. Roll back in original
    # key order when compaction is insufficient.
    for value in nodes:
        value["@pos"] = [value.pop(key) for key in POSITIONS]
    packed = dict(doc, ast_position_encoding=POSITION_ENCODING)
    if len(dump(packed)) <= bound and compact_depth_fits(packed):
        return packed
    for value in nodes:
        value.update(zip(POSITIONS, value.pop("@pos")))
    return None


def complete_scope(root, doc, scope, pending, bound):
    if not pending:
        return compact_positions(doc, scope, bound) or doc
    raw, roots, mentioned, django_assets = scope
    for path in list(pending):
        if not media_candidate(path, roots, mentioned, django_assets):
            doc["files"][path] = restore_media(root, path, pending.pop(path))
    if not pending:
        return compact_positions(doc, scope, bound) or doc
    declaration_hash = hashlib.sha256(raw).hexdigest()
    consistent = (scope_identity_matches(doc, raw, roots)
                  and not doc["files_path_form"]
                  and not any(doc["walk_left_out"][k] for k in ("symlinks", "not_regular"))
                  and not any(p not in pending and entry.get("outcome", {}).get("word") == "over_size_cap"
                              for p, entry in doc["files"].items()))
    if consistent:
        # Base64 characters need no JSON escapes. All SHA-256 digests are 64
        # ASCII characters. The full wire length is exact without reading a
        # deferred file, forging its hash, or materializing its payload.
        whole_bytes = len(dump(doc))
        inventory = {}
        for path, (_, stamp) in pending.items():
            size = stamp[-1]
            shape = {"bytes": size, "sha256": "0" * 64, "content_b64": ""}
            whole_bytes += len(dump(shape)) + 4 * ((size + 2) // 3) - len(dump(doc["files"][path]))
            inventory[path] = size
        if whole_bytes > bound:
            receipt = {"schema": SCOPE_SCHEMA, "declaration_sha256": declaration_hash, "app_roots": roots,
                       "snapshot_bytes_limit": bound, "whole_snapshot_bytes": whole_bytes,
                       "media_file_bytes_limit": MEDIA_FILE_BYTES, "unread_media_bytes": inventory}
            scoped = dict(doc, app_root_scope=receipt)
            scoped_bytes = len(dump(scoped))
            candidate = scoped if scoped_bytes <= bound else compact_positions(scoped, scope, bound, scoped_bytes)
            if candidate is not None:
                for path, (n, stamp) in pending.items():
                    try:
                        if media_stat(os.lstat(root / path)) != stamp:
                            raise OSError
                    except OSError:
                        raise Refused(4, entry_line(n, "changed during the listing")) from None
                return candidate
    for path, record in pending.items():
        doc["files"][path] = restore_media(root, path, record)
    return compact_positions(doc, scope, bound) or doc


def snapshot(root: Path, words: Words, caps: dict, scratch: str, scope_declaration=None,
             snapshot_bound=SNAPSHOT_BYTES) -> dict:
    scope = begin_scope(root, scope_declaration, caps)
    pending = {}
    files, path_form = {}, []
    file_cap, input_cap, read_so_far = caps.get("file_bytes"), caps.get("input_bytes"), 0
    left = dict.fromkeys(WALK_LEFT_OUT, 0)   # what the walk passes over, counted in this loop (module head)
    folders, holding = [], set()   # the folders the fourth count can count; the folders above a listed file
    for n, p in enumerate(sorted(root.rglob("*")), 1):
        rel = p.relative_to(root)
        if not p.is_symlink() and p.is_dir() and "__pycache__" not in rel.parts and not listable(p):
            raise Refused(4, entry_line(n, "cannot be read"))
        if not p.is_file() or p.is_symlink() or "__pycache__" in rel.parts:
            if p.is_symlink():   # the tests in the module head's order, the first that holds
                left["symlinks"] += 1
            elif p.is_file():
                left["under_pycache"] += 1
            elif not p.is_dir():
                left["not_regular"] += 1
            elif "__pycache__" not in rel.parts:
                folders.append(rel)
            continue
        holding.update(rel.parents)   # every entry below is a listed file: files or files_path_form
        path = rel.as_posix()
        try:
            path.encode("utf-8")
        except UnicodeEncodeError:   # never read: no entry in files, no digest of its bytes
            raw = b"/".join(os.fsencode(part) for part in rel.parts)
            path_form.append({"path_byte_count": len(raw), "path_sha256": hashlib.sha256(raw).hexdigest(),
                              "outcome": outcome(words.word("entry", "path_form"))})
            continue
        if input_cap is not None and read_so_far >= input_cap:
            files[path] = {"outcome": outcome(words.word("entry", "not_read_input_cap"))}
            continue
        try:
            if file_cap is not None and os.lstat(p).st_size > file_cap:
                files[path] = {"outcome": outcome(words.word("entry", "over_size_cap"))}
                continue
            with open(p, "rb") as f:
                if scope is not None and media_candidate(path, *scope[1:]):
                    stamp = media_stat(os.fstat(f.fileno()))
                    if stamp[-1] > MEDIA_FILE_BYTES:
                        if file_cap is None or stamp[-1] <= file_cap:
                            pending[path] = (n, stamp)
                        files[path] = {"outcome": outcome(words.word("entry", "over_size_cap"))}
                        continue
                data = f.read() if file_cap is None else f.read(file_cap + 1)
        except OSError:
            raise Refused(4, entry_line(n, "cannot be read")) from None
        read_so_far += len(data)
        if file_cap is not None and len(data) > file_cap:   # grew past the cap after the lstat: no digest of it
            files[path] = {"outcome": outcome(words.word("entry", "over_size_cap"))}
            continue
        entry = {"bytes": len(data), "sha256": hashlib.sha256(data).hexdigest(),
                 "content_b64": base64.b64encode(data).decode("ascii")}
        got = (stages(words, entry, data, path, scratch, caps.get("code_seconds"))
               if path.endswith(".py") else None)
        if got is not None:
            tree, refused, warned, text = got
            if scope is not None:
                for item in ast.walk(tree):
                    if isinstance(item, ast.Constant) and isinstance(item.value, str):
                        name = Path(item.value).name
                        if Path(name).suffix.lower() in MEDIA_EXTENSIONS:
                            scope[2].add(name)
            try:   # the node form, made here as it always was, so its depth bound stands where it stood; then written
                t = node(tree)   # as the document's writer writes it, at its depth there (document, files, entry, tree)
                dump({"files": {"": {"tree": t}}})
            except RecursionError:
                if refused is not None:
                    raise Refused(2, entry_line(n, "has a tree deeper than the node form carries "
                                                   "(outside the snapshot's subset)")) from None
                t, refused = None, ("node_form", "node_form_depth_limit", None, None)
            except NotCarried:
                if refused is not None:
                    raise Refused(2, entry_line(n, "has a constant the node form cannot carry "
                                                   "(outside the snapshot's subset)")) from None
                t, refused = None, ("node_form", "node_form_constant_limit", None, None)
            if t is not None:
                entry["tree"] = t
                entry["logical_line_starts"] = logical_line_starts(text, tree)
            word = words.passing if refused is None else words.word(*refused[:2])
            entry["outcome"] = outcome(word, *(refused[2:] if refused else (None, None)), warned)
        files[path] = entry
    left["folders_with_no_listed_file"] = sum(1 for d in folders if d not in holding)
    doc = {"schema": SCHEMA, "python": platform.python_version(), "python_implementation": platform.python_implementation(),
            "files": files, "files_path_form": path_form, "walk_left_out": left}
    return complete_scope(root, doc, scope, pending, snapshot_bound)


def schema_doc() -> dict:
    """The node form, written out from this interpreter's own ast classes: every concrete node class, its _fields in
    order, and whether it carries positions."""
    every = [getattr(ast, n) for n in dir(ast)]
    every = [c for c in every if isinstance(c, type) and issubclass(c, ast.AST) and c is not ast.AST]
    classes = {}
    for cls in sorted(every, key=lambda c: c.__name__):
        if any(o is not cls and issubclass(o, cls) for o in every):
            continue                                   # an abstract base (stmt, expr, ...): never a node's _type
        classes[cls.__name__] = {"fields": list(cls._fields),
                                 "positions": all(a in getattr(cls, "_attributes", ()) for a in POSITIONS)}
    return {"schema": "assure.py-ast-snapshot.schema/v1", "snapshot_schema": SCHEMA,
            "python": "%d.%d" % PINNED[:2], "positions": list(POSITIONS),
            "constant_tags": {"_int": "decimal string, |value| >= 2^53", "_float": "repr()", "_complex": "repr()",
                              "_bytes": "lowercase hex", "_ellipsis": "true"},
            "error_kinds": ["SyntaxError", "ValueError", "RecursionError", "MemoryError"],
            "file_keys": ["bytes", "sha256", "content_b64 (all three absent where a cap's word is the outcome)",
                          "tree | error (by the stage of the outcome's word: error for a parse word; tree for a "
                          "symbol-table or code word and the passing word; neither for another)",
                          "logical_line_starts (on every entry that carries a tree: [line, column] of the first token "
                          "of every logical line, by tokenize over the text the parser read, line from 1, column from "
                          "0 in characters, in order; null where tokenize raises one of its own errors or the list "
                          "and the tree disagree)",
                          "outcome {word, line, col, warnings} (every .py file, and a file of any suffix a cap's word "
                          "applies to; the words are kernel/vocab/SYNTAX-DATA.json's)"],
            "path_form_keys": ["path_byte_count", "path_sha256", "outcome"],
            "walk_left_out": "a top-level member of every snapshot, after files_path_form: one object of the four "
                             "walk_left_out_keys in their order, each a non-negative integer, the count of the "
                             "entries the walk passed over of that sort, by the tests the tool's own text gives in "
                             "that order, the first that holds (four zeros where none); no name, path or content "
                             "of any of them",
            "walk_left_out_keys": list(WALK_LEFT_OUT),
            "nodes": classes}


def dump(doc) -> bytes:
    return (json.dumps(doc, ensure_ascii=False, separators=(",", ":"), allow_nan=False) + "\n").encode("utf-8")


class Parser(argparse.ArgumentParser):
    def error(self, message):
        raise Refused(2, ARGS_LINE)


def write(out, data: bytes, *, is_snapshot: bool):
    try:
        f = open(out, "wb", buffering=0)
    except Exception:
        raise Refused(5, OUTPUT_LINE) from None
    try:
        view = memoryview(data)
        while view:
            view = view[f.write(view):]
        f.close()
    except Exception as e:
        try:
            os.ftruncate(f.fileno(), 0)
        except Exception:
            pass
        try:
            f.close()
        except Exception:
            pass
        try:
            if os.path.islink(out) or os.path.isfile(out):
                os.remove(out)
        except Exception:
            pass
        if is_snapshot and isinstance(e, OSError) and e.errno == errno.EFBIG:
            raise Refused(2, SIZE_LINE) from None
        raise Refused(5, OUTPUT_LINE) from None


def _unexpected_line(error, args=None):
    kind = type(error).__name__
    msg = " ".join(str(error).split())
    if args is not None and msg:
        raw_paths = []
        for field in ("input", "out", "caps", "scope_declaration", "schema"):
            val = getattr(args, field, None)
            if val:
                s = os.fspath(val)
                raw_paths.append(s)
                raw_paths.append(os.path.abspath(s))
                try:
                    raw_paths.append(str(Path(s).resolve()))
                except OSError:
                    pass
        for p in sorted({p for p in raw_paths if p}, key=len, reverse=True):
            msg = msg.replace(p, "<path>")
    if len(msg) > 200:
        msg = msg[:197] + "..."
    return f"{UNEXPECTED_LINE} ({kind}: {msg})" if msg else f"{UNEXPECTED_LINE} ({kind})"


def main(argv=None):
    if (sys.implementation.name, sys.version_info[:3]) != ("cpython", PINNED):
        if sys.stderr is not None:
            print("py_ast_snapshot: refused, CPython %d.%d.%d is pinned, this is %s %s" % (
                PINNED + (sys.implementation.name, platform.python_version())), file=sys.stderr)
        return 2
    a = None
    try:
        ap = Parser(description="CPython ast snapshot for the kernel")
        g = ap.add_mutually_exclusive_group(required=True)
        g.add_argument("--input")
        g.add_argument("--schema")
        ap.add_argument("--out")
        ap.add_argument("--caps")
        ap.add_argument("--scope-declaration", type=Path, help="The exact declaration supplied to the kernel.")
        a = ap.parse_args(argv)
        if a.schema is not None:
            if not a.schema or a.scope_declaration is not None:
                ap.error("--schema is empty")
            write(a.schema, (json.dumps(schema_doc(), ensure_ascii=False, indent=1) + "\n").encode("utf-8"), is_snapshot=False)
            return 0
        if not a.out:
            ap.error("--out is required with --input")
        if a.caps is not None and not a.caps:
            ap.error("--caps is empty")
        if not a.input or not os.path.isdir(a.input) or not listable(a.input):
            raise Refused(3, INPUT_LINE)
        words = Words(VOCAB)
        caps = read_caps(a.caps) if a.caps is not None else {}
        scratch = tempfile.mkdtemp(prefix="py_ast_snapshot-")   # the code stage's cache folder, made for the run
        try:
            try:
                doc = snapshot(Path(a.input), words, caps, scratch, a.scope_declaration)
                try:
                    data = dump(doc)
                except RecursionError:
                    raise Refused(2, SNAPSHOT_DEEP_LINE) from None
            except MemoryError:
                raise Refused(2, MEMORY_LINE) from None
        finally:
            shutil.rmtree(scratch, ignore_errors=True)   # removed after, whatever the ending
        write(a.out, data, is_snapshot=True)
        return 0
    except Refused as r:
        line, code = r.line, r.code
    except Exception as error:
        line, code = _unexpected_line(error, a), 1
    if sys.stderr is not None:
        print(line, file=sys.stderr)
    return code


if __name__ == "__main__":
    sys.exit(main())
