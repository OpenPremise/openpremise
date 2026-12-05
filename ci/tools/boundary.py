#!/usr/bin/env python3
"""Boundary guard for the open package. This
guard fails when a closed path is reachable from it. The manifest (ci/boundary/BOUNDARY.json, a protected gate manifest) maps every
tracked path to open or closed and names the closed things outside the repository: modules, host path prefixes, URLs,
hosts and networks. Each open file is read, and these edges are refused:

  unclassified          a tracked file that matches no manifest entry
  absent_present        a tracked file the manifest says must never be in the tree
  import_closed         a Python import resolving to a closed file or module, or a package module importing a tool
                        module (tool roots run by path from the pinned gate copy; the package never imports them);
                        and, while the manifest's dynamic_import_admitted stands, an import in any Python file read
                        as code of a module of the admitted file's name (a dotted name with a segment equal to the
                        file's stem, in an import, an import-from, from a package that holds it, or relative), wherever
                        the name would resolve; and, while it stands, a star import from the admitted file's package
                        in any such file: an import-from whose one name is the star and whose module, resolved as the
                        module of any import-from (a relative form against the file's own folder), names under a root
                        the guard walks for that file the folder that holds the admitted file, whether or not that
                        folder holds __init__.py
  import_unlisted       a Python import of a module that is not in the repository, the standard library or the open list
  import_dynamic        a form the guard cannot follow: an import of importlib, runpy, imp, zipimport, pkgutil or ctypes;
                        a call of __import__, exec, eval or compile by its bare name, or the attribute builtins.<that
                        name>; or the attribute path, meta_path, path_hooks or modules read on the name sys --
                        except, under a tool root only, exactly `sys.path.insert(0, str(Path(__file__).resolve().parent))`,
                        and, in the admitted file below only, the one read of modules said there.
                        Not established: that a call of one of the four functions the guard names is refused however
                        it is written: it refuses a call by the bare name and by an attribute of the name
                        `builtins`, and no other. Work that would establish it: none planned; each file's read.
                        The one admission: the manifest's dynamic_import_admitted names one tracked regular file under
                        a tool root, and in that file only the one statement `import importlib`, at module level, of
                        one name with no alias, is let through, and only where that name resolves to no file of the
                        tree; there the name `importlib` may stand only as the callee of a call
                        `importlib.import_module(N)` with N one bare name, no second argument and no keyword (every
                        other occurrence of the name, in any identifier of the syntax tree, is refused). In that file
                        the names globals, vars and locals are refused wherever they stand, and the tool-root path form
                        above is not let through. In that file every import of the module sys but one statement
                        `import sys`, at module level, of one name with no alias, standing once, is refused where it
                        stands (under another name, a name imported from it, a statement not at module level or of more
                        than one name, a second statement), whether or not the entry holds `reads`. Where the entry
                        holds a fourth member, `reads`, of exactly the text `import sys; list(sys.modules.items())`, the
                        attribute modules read on sys is let through in that file in one closed form only, the
                        expression `list(sys.modules.items())` (a call of the bare name list, with no keyword, whose one
                        argument, not starred, is a call with no argument and no keyword of the attribute items read on
                        sys.modules), compared as syntax and any number of times; and only where that one statement
                        stands, sys resolves to no file of the tree, the name sys stands in no identifier field but that
                        statement's and the value of an attribute read (in any context), and the name list in none but a
                        name that is read. Those two conditions rest on the walk's table of identifier fields, read by
                        the letter and a dotted one segment by segment, so sys or list as an attribute's own name on
                        another value, or as a segment of a dotted import, fails them though it binds nothing; the table
                        was read against Python 3.14.8, and that it holds every identifier field of another release is
                        not established. Where one of these fails, every sys.modules in the file is refused. Every other
                        read of sys.modules there (a subscript, another method, items not called, the call not inside
                        list, another argument, a keyword, a starred argument, an assignment's value or target, a del, a
                        loop's or a comprehension's iterable, an argument of another call) is refused, and so are
                        sys.path, sys.meta_path and sys.path_hooks wherever they stand; a read let through is still
                        counted as an edge
  lean_import_closed    a Lean import resolving to a closed file
  lean_import_unlisted  a Lean import that is not in the repository, Lean's core or a listed package. Under a
                        manifest lean_fixture_roots directory (under ci/: a gate's own plant trees, which import their
                        fixture-local modules by design) it is waived only for a module a tracked .lean file under the
                        same root defines (the path under the root, or under a directory below it, is the module's
                        path, of two segments or more), and each waived import is listed in the report; every other
                        rule still reads them
  lean_fixture_imported a Lean file outside every fixture root importing a module defined under one (by its short
                        name or its full path): the fixtures stay unreachable from the proof tree
  public_data_imported  a Python or Lean import, from outside a manifest oracle_public_roots directory, that resolves to
                        a file under one: the public comparator sets are data, never code anything imports
  public_data_executed  a literal path under a public data root started as a program: the program a Python process
                        call runs (subprocess, os.system/popen/exec*/spawn*/posix_spawn*, asyncio subprocesses; for an
                        argv list its element 0, for a command string each segment's command word) or, when that program
                        is an interpreter word (python, sh, bash, node, perl, ruby, source, .), its first non-option
                        operand, or for python the module after -m (dots read as /: <p>.py or <p>/ under the root),
                        or for node a preload option's value (-r/--require/--import/--loader);
                        the same on a workflow command line, after sudo/env/exec/nice/timeout prefixes; and a Rust
                        std::process::Command literal, or the interpreter operand its literals name. A public path
                        passed as a plain argument (a checksum, a copy) is not executing it, and a computed path is
                        residue
  lake_require          a lakefile `require` of a package the manifest does not list as open
  cargo_dependency      a Cargo.toml dependency that is neither a path inside the repository nor a listed open crate
  submodule             a git submodule (code the guard cannot read)
  symlink               a tracked entry of mode 120000, on any path: refused as a symbolic link wherever it sits (a
                        closed, absent or unclassified path too); a link whose target, read as one word, another rule
                        refuses keeps that finding alone. The reason never prints the target
  path_closed           a literal naming a closed path in the repository, a closed host path, or a path that escapes
                        the repository root (data loads, build includes such as `uses: ./x`, symlink targets)
  url_closed            a literal naming a closed host or repository: a URL, `host:port`, `user@host` or bare host
  ip_literal            an IP address literal the shared rule refuses (ci/tools/iplit.py, the one rule both guards
                        apply, its sets fixed in code): every address outside the documentation ranges; loopback and
                        unspecified only as rule text, never in a connectable form; `localhost` with a port; and any
                        non-canonical spelling in a connectable position. Open code has no reason to name a raw
                        address, so every private host is closed and none is published. Named reasons, if wanted,
                        come from a host file (--closed-hosts), never from the tree.
                        The manifest's ip_literal_exempt names single files under a tool root (the self-test's
                        plants, arbitrary addresses) that this one rule skips
  yardstick_owner       a protected gate path listed in yardstick_paths with no owner line in .github/CODEOWNERS
  manifest_changed      under --pinned-manifest (the gate's copy, which supplies the rules), a tree whose manifest is
                        not byte-identical to it: a boundary change updates a protected manifest and is re-pinned by the gate
  unreadable            an open file the guard cannot decode as UTF-8 or parse
  js_unlisted           a tracked open file with a suffix of the language (the closed list .js .mjs .cjs .jsx .ts
                        .mts .cts .tsx, each suffix compared with its ASCII letters lowered and no other character
                        changed), not under a public data root, that is not admitted as a program: it is admitted
                        only when its suffix is exactly .mjs, it is under a tool root and its path is a key of the
                        manifest's js_programs; the reason names each condition that fails, in that order. A file
                        whose suffix is .mjs only with its ASCII letters lowered is refused by a reason of its own,
                        listed or not
  js_changed            an admitted program whose bytes' sha256 is not the digest js_programs gives for its path
  js_form               an admitted program of the listed digest whose bytes stand outside the written form below;
                        the reason names the item (J4 to J8), the condition or the word, and the line number, never
                        the line's text

Only entries of mode 100644 and 100755 pass the mode test: a tracked entry of mode 120000 or 160000 is refused before
the side test, so on every path.

Files under a manifest oracle_public_roots directory (under oracle/; the public comparator sets: synthetic inputs and
their projections) are read as data: the Python and Lean import, dynamic-import and parse rules do not run there and
bytes that are not UTF-8 are allowed; the text rules (closed paths, URLs, IP literals) still read whatever decodes, and
every such file is listed in the report (public_data).

Programs of the language. The guard holds no lexer for the language and does not try to show what a program does.
It holds each program's bytes by a digest in the manifest, and holds each program to a narrow written form that a
search over lines and bytes judges, so that a form outside it fails closed. js_programs maps a path to the sha256 of
the file's bytes, 64 lowercase hex; a key that names no tracked file, a value in another form or a key given twice
inside that object makes the manifest one the guard refuses (a setup error, exit 2), so a changed program is a changed
manifest. A key given twice in the manifest's top object, any key of it, is a setup error too, judged directly after
the parse and before any value of the object is read, and the line names the key and none of its values; every object
below the top but js_programs is read as before (a key given twice keeps its last value). An absent
js_programs reads as an empty object and an absent js_runtime_modules as an empty list. A file with a suffix of the
language under a public data root is data, as above, and is listed in public_data. The decode stands first: a file
that is not UTF-8 is refused as unreadable and no rule of the language is asked of it. The text rules read every file
with a suffix of the language, as any other text file. The form rules J4 to J8 are asked only of a file that
js_unlisted and js_changed admit. A line is the bytes between two line feeds (0x0A alone), or before the first, or
after the last when the file does not end in one, numbered from 1.
  J4  every byte is the line feed or 0x20 to 0x7E.
  J5  a static import is a line that is exactly `import NAME from "node:MODULE";`, `import * as NAME from
      "node:MODULE";` or `import { NAME, NAME } from "node:MODULE";` (one or more names joined by `, `, each
      optionally followed by ` as NAME`), where a NAME is an ASCII letter or underscore and then up to 31 letters,
      digits or underscores, and `node:MODULE` is on the manifest's js_runtime_modules. That list holds each module
      by its `node:` name: `node:` and then one or more lowercase letters, underscores or slashes, no module twice;
      any other form is a setup error. Which modules are fit to be on it is the readers' read of the manifest change
      that adds one; the guard does not judge it. Every static import stands above the first line that is none of a
      static import, an empty line or a line of spaces only, and a line whose first two bytes are `//`.
  J6  at most one line that, with its leading spaces removed, is exactly `const NAME = await import(NAME);`, anywhere
      in the file. It is one line, not one load: how many times that line runs is the program's own, and the guard
      does not show which file that line loads.
  J7  a whole word is an occurrence of a byte string whose byte before, where there is one, and whose byte after,
      where there is one, is none of the ASCII letters, the digits, the underscore and the dollar sign. The whole word
      `import` occurs once on each static import line and on the line of J6 and nowhere else; the whole word `from`,
      where the byte directly before it is not a full stop, occurs once on each static import line and nowhere else;
      comments and strings counted.
  J8  none of these occurs as a whole word anywhere, comments and strings counted: require, eval, Function,
      constructor, globalThis, getBuiltinModule, binding, dlopen, mainModule, env, fetch, WebAssembly, Worker,
      WebSocket, EventSource (a list fixed in code); a backslash followed by the letter u occurs nowhere; and `node:`
      occurs on no line that is not a static import. WebSocket and EventSource were added
      from knowledge of the runtime's recent releases, as globals that each open a
      connection; no documentation was read for them.
The report's js_programs lists each program that no rule of the guard refuses, the text rules among them, sorted by
path: its path, its sha256, its count of static imports (static_imports) and whether it holds the line of J6
(loads_module). The guard prints `boundary: js program <path> sha256 <hex> static imports <n> loads a module
<yes|no>` for each of those and for no other file, the path in the code form of one_line: a backslash in it prints
as two backslashes.
Not established: what the line of J6 loads, that is, that it loads the bytes the tree pins. Work that would establish
it: the program's own check of the file's digest before the line, read by both readers; and a row of the program's
own unit that plants a file of another digest.
Not established: that a program reaches no module-importing or code-from-text function. Work that would establish it:
each program's read by two readers at every change, which the digest in js_programs makes a gate; and a run of each
program inside a job that has no network and no way to start a process.
Not established: that the list holds every global of the runtime that loads a module, runs code from text, opens a
connection or starts a process. Work that would establish it: the list read against the documentation of the release
the tree pins, in the unit that first pins one by digest; a reviewer counts that list against the tool's then.
Not established: that a file of the language under another suffix, or none, is held to the form: it gets the text
rules alone, and a runtime runs whatever file it is handed. Work that would establish it: a rule on what the tree
hands to a runtime, in the unit that first names one in a workflow.

Literals are read where a load can name them: Python string constants (docstrings excluded), Lean strings (comments
excluded), and every token of any other text file. Closed files are not read: an edge from closed to open is allowed.

The residue: a load through a path computed at run time is not followed statically. The guard
counts the calls that open or build a path from a non-literal (`runtime_paths` in the report) and refuses none of them:
the kernel opens customer files by computed paths. The run-time boundary is owned by the sandboxed producer (no
network, an unprivileged user, read access to the inputs and the tree only) and by F-1's egress-logged run on a
stranger's host, which shows no Symbolia host is contacted.

Not established: which module the admitted call imports at run time: the name is data, and this gate reads text.
Work that would establish it: the checks of the program that runs the admitted file: its import roots, its check after
the call of every loaded module's file, and its test that the module a description names resolves to a file under an
import root.
The list of the admitted read hands that file every loaded module, so what the file does with one is that program's
to show and not this gate's. A read of the table of loaded modules through a name given as a text is seen by no rule
of this gate, in any file.
Not established: that the admitted file reaches a module only by the admitted call or the admitted read: the walk reads
identifiers, so a value reached without writing the name is not seen. The admitted call already takes its module from
data. Work that would establish it: the read of every change of that file by two readers, which its place under a tool
root already asks.
A limit of the admission: a change that removes the admitted file removes the key with it, and that change is ruled
when it is made.

    python3 -I -B ci/tools/boundary.py [--repo DIR] [--manifest PATH] [--pinned-manifest PATH]
                                       [--closed-hosts PATH] [--out boundary.json]
    python3 -I -B ci/tools/boundary.py --check-inputs SPEC.json [--manifest PATH | --pinned-manifest PATH]

--check-inputs reads a spec's `inputs` (or a JSON list of paths) and refuses any input path that is not
under the manifest's `assure_inputs_open` globs (input_unlisted), and any that matches a refused pattern (sealed or
excluded, key files, coordination records, operator material) even when a glob lists it (input_refused). It is run
on declared inputs before use.

A finding prints `REFUSED <rule> <path>:<line> -> <target>` (under --check-inputs, `REFUSED <rule> <path> -> <target>`),
on one line: in a printed refusal or setup error each character below U+0020, and U+007F, is written as repr writes it
inside a string. The report (--out) is written whole or not at all: a new file beside the path (the path with .partial
after it), made by exclusive creation, then one rename onto it. Where anything stands at that side path, a file, a link
(to a file, to a folder or to nothing) or a folder, the report is not written: a setup error, and what stood there is
left as it was; the guard never writes through a link there and never removes a file it did not make. Where it made
the side file and the write or the rename fails, it removes the file it made, a setup error.
Exit 0 when nothing is refused, 1 when anything is, 2 on a setup
error, including a manifest the guard refuses or a count that shows the guard did not read every open file.
Not established: that no file a runner or a host creates after checkout is a link a later step reads through.
Work that would establish it: each job's own check of its inputs.
Not established: that the modes judged are the commit's own, since the mode test reads the index of the checkout it is
given (git ls-files -s), so a job that checks out with a different mode setting, or changes the index after checkout,
is not judged here. Work that would establish it: the gate reading modes from the commit's tree (git ls-tree -r) and
not from the index.

Stdlib only."""
from __future__ import annotations

import argparse
import ast
import fnmatch
import hashlib
import ipaddress
import json
import posixpath
import re
import subprocess
import sys
import tomllib
from pathlib import Path
from urllib.parse import urlsplit

sys.path.insert(0, str(Path(__file__).resolve().parent))
import iplit  # noqa: E402  (the shared IP-literal rule, from this gate copy)

MANIFEST = "ci/boundary/BOUNDARY.json"
SCHEMA = "assure-core.boundary/v1"
DYNAMIC_MODULES = frozenset({"importlib", "runpy", "imp", "zipimport", "pkgutil", "ctypes"})
DYNAMIC_CALLS = frozenset({"__import__", "exec", "eval", "compile"})
SYS_IMPORT_STATE = frozenset({"path", "meta_path", "path_hooks", "modules"})
TOOL_PATH_SHAPE = ast.dump(ast.parse("sys.path.insert(0, str(Path(__file__).resolve().parent))", mode="eval").body)
PATH_CALLS = frozenset({"open", "Path", "PurePath", "PosixPath"})
PATH_METHODS = frozenset({"read_text", "read_bytes", "write_text", "write_bytes", "joinpath"})
HOME, UP = "~" + "/", ".." + "/"   # built so this file's own literals name no home path and no escape
TOKEN_SPLIT = re.compile(r"[\s'\"`<>(){}\[\],;|]+")
PROC_CALLS = frozenset({"subprocess.run", "subprocess.call", "subprocess.check_call", "subprocess.check_output",
                        "subprocess.Popen", "subprocess.getoutput", "subprocess.getstatusoutput", "os.system", "os.popen",
                        "asyncio.create_subprocess_exec", "asyncio.create_subprocess_shell"})
PROC_PREFIXES = ("os.exec", "os.spawn", "os.posix_spawn")
INTERPRETER = re.compile(r"^(python(3(\.\d+)?)?|sh|bash|node|perl|ruby|source|\.)$")
PY_LONG_VALUE = ("--check-hash-based-pycs",)   # python long options whose value is the next word
NODE_PRELOAD = ("-r", "--require", "--import", "--loader", "--experimental-loader")   # node loads the value first
NODE_CODE = ("-e", "--eval", "-p", "--print")   # node runs the value as code; no script runs
NODE_VALUE = ("-C", "--conditions", "--input-type", "--title", "--env-file")   # a value that is not code
RUST_COMMAND = re.compile(r"Command::new\s*\(")
RUST_STRING = re.compile(r'"((?:[^"\\]|\\.)*)"')
BARE_HOST = re.compile(r"^([A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)+)(?::\d{1,5})?(?:/|$)")
LEAN_STRING = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
LAKE_REQUIRE_LEAN = re.compile(r'^\s*require\s+(?:«([^»]+)»|"([^"]+)"|([A-Za-z0-9_\-]+))', re.M)
LAKE_REQUIRE_TOML = re.compile(r'^\s*\[\[require\]\]\s*$(?:\n(?!\s*\[)[^\n]*)*?\n\s*name\s*=\s*"([^"]+)"', re.M)
CARGO_DEP_TABLES = ("dependencies", "dev-dependencies", "build-dependencies")
LINK_REASON = "a symbolic link (mode 120000): only regular files are tracked"
JS_SUFFIXES = (".js", ".mjs", ".cjs", ".jsx", ".ts", ".mts", ".cts", ".tsx")   # the language's suffixes, a closed list
ASCII_LOWER = str.maketrans("ABCDEFGHIJKLMNOPQRSTUVWXYZ", "abcdefghijklmnopqrstuvwxyz")   # the suffixes' fold: ASCII only
JS_NAME = r"[A-Za-z_][A-Za-z0-9_]{0,31}"
JS_STATIC_IMPORT = tuple(re.compile(f) for f in (   # the three forms, each matched whole; group 1 is the module
    r'import ' + JS_NAME + r' from "node:([^"]*)";',
    r'import \* as ' + JS_NAME + r' from "node:([^"]*)";',
    r'import \{ ' + JS_NAME + r'(?: as ' + JS_NAME + r')?(?:, ' + JS_NAME + r'(?: as ' + JS_NAME + r')?)* \} from "node:([^"]*)";'))
JS_LOAD_LINE = re.compile(r"const " + JS_NAME + r" = await import\(" + JS_NAME + r"\);")
JS_REFUSED_WORDS = ("require", "eval", "Function", "constructor", "globalThis", "getBuiltinModule", "binding", "dlopen",
                    "mainModule", "env", "fetch", "WebAssembly", "Worker", "WebSocket", "EventSource")
JS_NAME_BYTES = frozenset(b"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_$")
JS_DIGEST = re.compile(r"[0-9a-f]{64}")
JS_MODULE = re.compile(r"node:[a-z_/]+")


class ManifestObject(dict):
    """A JSON object of the manifest; `twice` holds each key given more than once (the last value is kept, as before;
    load_manifest refuses a key given twice in the top object and in js_programs)."""
    def __init__(self, pairs):
        super().__init__(pairs)
        keys = [k for k, _ in pairs]
        self.twice = sorted({k for k in keys if keys.count(k) > 1})


def js_whole_words(data: bytes, word: bytes):
    """The offsets of each whole word `word` in data: no name byte directly before it or directly after it."""
    out, i = [], data.find(word)
    while i != -1:
        j = i + len(word)
        if (i == 0 or data[i - 1] not in JS_NAME_BYTES) and (j == len(data) or data[j] not in JS_NAME_BYTES):
            out.append(i)
        i = data.find(word, i + 1)
    return out


def one_line(s: str) -> str:
    """A text from a file or an argument, on one line: one code for each character. A character from U+0020 to U+007E
    but the backslash stands as it is; the backslash is two backslashes; every other character is a backslash, x and
    two lower-case hex digits below U+0100, a backslash, u and four up to U+FFFF, and a backslash, capital U and eight
    above. Read from the left, each backslash begins one of those four, so two different texts never print alike."""
    return "".join(c if " " <= c <= "~" and c != "\\" else "\\\\" if c == "\\" else "\\x%02x" % ord(c) if ord(c) < 0x100
                   else "\\u%04x" % ord(c) if ord(c) <= 0xFFFF else "\\U%08x" % ord(c) for c in s)
DYN_ADMIT_FORM = "import importlib; importlib.import_module(NAME) with NAME one bare name"   # the key's one form
DYN_ADMIT_READS = "import sys; list(sys.modules.items())"   # the entry's `reads`, where it stands: its one text
READS_IMPORT = ast.dump(ast.parse(DYN_ADMIT_READS).body[0])   # its statement, as syntax: one name, no alias
READS_SHAPE = ast.dump(ast.parse(DYN_ADMIT_READS).body[1].value)   # its expression, as syntax: the one closed form
SYS_OTHER = "sys (imported another way in the admitted file)"   # the reason for every other import of the module
IDENT_FIELDS = (("Name", "id"), ("Attribute", "attr"), ("FunctionDef", "name"), ("AsyncFunctionDef", "name"),
                ("ClassDef", "name"), ("ExceptHandler", "name"), ("Global", "names"), ("Nonlocal", "names"),
                ("ImportFrom", "module"), ("MatchAs", "name"), ("MatchStar", "name"), ("MatchClass", "kwd_attrs"),
                ("MatchMapping", "rest"), ("ParamSpec", "name"), ("TypeVar", "name"), ("TypeVarTuple", "name"),
                ("alias", "name"), ("alias", "asname"), ("arg", "arg"), ("keyword", "arg"))   # every identifier field
SCOPE_NAMES = frozenset({"globals", "vars", "locals"})   # refused wherever they stand in the admitted file


class SetupError(Exception):
    pass


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, check=True).stdout


def load_manifest(src: Path, rel: str) -> dict:
    try:
        m = json.loads(src.read_text(encoding="utf-8"), object_pairs_hook=ManifestObject)
    except (OSError, ValueError) as e:
        raise SetupError(f"manifest {rel}: {e}") from None
    if getattr(m, "twice", None):   # before any value of the top object is read: the line names the key alone
        raise SetupError(f"manifest {rel}: its top object gives a key twice: {m.twice[0]!r}")
    if m.get("schema") != SCHEMA:
        raise SetupError(f"manifest {rel}: schema is not {SCHEMA}")
    seen = set()
    for e in m.get("entries") or []:
        p = e.get("path")
        if not isinstance(p, str) or not p or p.startswith("/") or ".." in p.split("/") or e.get("side") not in ("open", "closed"):
            raise SetupError(f"manifest {rel}: bad entry {e!r}")
        if e.get("absent") and e["side"] != "closed":
            raise SetupError(f"manifest {rel}: only a closed entry can be absent: {p}")
        if p in seen:
            raise SetupError(f"manifest {rel}: duplicate entry {p}")
        seen.add(p)
    if not seen:
        raise SetupError(f"manifest {rel}: no entries")
    if m.get("scan_exempt") != [rel]:
        raise SetupError(f"manifest {rel}: scan_exempt must be exactly [{rel!r}]")
    for c in m.get("closed_path_prefixes") or []:
        if not str(c.get("prefix", "")).startswith(("/", HOME)):
            raise SetupError(f"manifest {rel}: a closed path prefix is absolute or starts at a home: {c!r}")
    for c in m.get("closed_urls") or []:
        if not (c.get("host") or c.get("host_suffix")):
            raise SetupError(f"manifest {rel}: a closed URL names a host or host_suffix: {c!r}")
    if m.get("closed_hosts") or m.get("closed_host_ports"):
        raise SetupError(f"manifest {rel}: named hosts belong in the host file (--closed-hosts), never in the tree")
    if "ip_literal_allowed" in m:
        raise SetupError(f"manifest {rel}: ip_literal_allowed is gone; the allowed ranges are fixed in ci/tools/iplit.py")
    ai = m.get("assure_inputs_open")
    if ai is not None:
        try:
            m["_input_refused"] = [re.compile(r["pattern"]) for r in ai["refused_patterns"]]
        except (KeyError, TypeError, re.error) as e:
            raise SetupError(f"manifest {rel}: assure_inputs_open refused_patterns: {e}") from None
        for g in ai.get("globs") or []:
            if not isinstance(g, str) or g.startswith("/") or ".." in g.split("/"):
                raise SetupError(f"manifest {rel}: assure_inputs_open: bad glob {g!r}")
            if any(p.search(g.replace("**", "x")) for p in m["_input_refused"]):
                raise SetupError(f"manifest {rel}: assure_inputs_open lists a refused path: {g}")
    for t in m.get("tool_roots") or []:
        if not t.endswith("/") or t not in seen:
            raise SetupError(f"manifest {rel}: a tool root is an entry ending in '/': {t}")
    for f in m.get("ip_literal_exempt") or []:   # a self-test's planted addresses; never package code
        if not isinstance(f, str) or not f.startswith(tuple(m.get("tool_roots") or ())) or f.endswith("/"):
            raise SetupError(f"manifest {rel}: an ip_literal exemption is one file under a tool root: {f!r}")
    if "dynamic_import_admitted" in m:   # the one admission of a dynamic import: one entry, one file, one form
        import keyword   # the interpreter's own hard keyword list
        da = m["dynamic_import_admitted"]
        bad = f"manifest {rel}: dynamic_import_admitted"
        if not isinstance(da, list) or len(da) != 1:
            raise SetupError(f"{bad} is a list of exactly one entry: {da!r}")
        e = da[0]
        if not isinstance(e, dict) or set(e) not in ({"path", "form", "why"}, {"path", "form", "why", "reads"}):
            raise SetupError(f"{bad}: the entry is an object of exactly the keys path, form, why, or those and reads: "
                             f"{e!r}")
        f = e["path"]
        if not isinstance(f, str) or not f.startswith(tuple(m.get("tool_roots") or ())) or f.endswith("/"):
            raise SetupError(f"{bad}: the path is one file under a tool root: {f!r}")
        if ".." in f.split("/") or "//" in f:
            raise SetupError(f"{bad}: the path has no '..' segment and no '//': {f!r}")
        stem = f.rsplit("/", 1)[-1][:-len(".py")]
        if not f.endswith(".py") or not stem.isidentifier() or keyword.iskeyword(stem):
            raise SetupError(f"{bad}: the path ends in .py and its stem is an identifier and no keyword: {f!r}")
        if e["form"] != DYN_ADMIT_FORM:
            raise SetupError(f"{bad}: the form is exactly {DYN_ADMIT_FORM!r}: {e['form']!r}")
        if "reads" in e and e["reads"] != DYN_ADMIT_READS:
            raise SetupError(f"{bad}: reads, where it stands, is exactly {DYN_ADMIT_READS!r}: {e['reads']!r}")
        if not isinstance(e["why"], str) or not e["why"] or any(c < " " for c in e["why"]):
            raise SetupError(f"{bad}: why is a non-empty string with no character below U+0020: {e['why']!r}")
    for d in m.get("oracle_public_roots") or []:   # the public comparator sets: data, never code
        if (not isinstance(d, str) or not d.startswith("oracle/") or not d.endswith("/") or d == "oracle/"
                or ".." in d.split("/") or "//" in d or any(c in d for c in "*?[")):
            raise SetupError(f"manifest {rel}: a public data root is a directory under oracle/: {d!r}")
    for d in m.get("lean_fixture_roots") or []:   # a gate's Lean plant trees; never the package's own Lean
        if (not isinstance(d, str) or not d.startswith("ci/") or not d.endswith("/") or d == "ci/"
                or ".." in d.split("/") or "//" in d):
            raise SetupError(f"manifest {rel}: a Lean fixture root is a directory under ci/: {d!r}")
    jp = m.get("js_programs", {})   # path -> sha256 of the program's bytes; absent reads as empty
    if not isinstance(jp, dict):
        raise SetupError(f"manifest {rel}: js_programs is an object of path to sha256")
    if getattr(jp, "twice", None):
        raise SetupError(f"manifest {rel}: js_programs gives a key twice: {jp.twice[0]!r}")
    for k, v in jp.items():
        if not isinstance(v, str) or not JS_DIGEST.fullmatch(v):
            raise SetupError(f"manifest {rel}: js_programs value for {k!r} is not 64 lowercase hex")
    mods = m.get("js_runtime_modules", [])   # the runtime's modules a program may import; absent reads as empty
    if not isinstance(mods, list) or any(not isinstance(x, str) or not JS_MODULE.fullmatch(x) for x in mods):
        raise SetupError(f"manifest {rel}: js_runtime_modules is a list of node: and lowercase letters, underscores or a slash")
    if len(set(mods)) != len(mods):
        raise SetupError(f"manifest {rel}: js_runtime_modules lists a module twice")
    return m


class Guard:
    def __init__(self, repo: Path, manifest_rel: str, pinned: Path | None = None, closed_hosts: Path | None = None):
        self.repo, self.manifest_rel = repo, manifest_rel
        self.m = load_manifest(pinned or repo / manifest_rel, manifest_rel)
        self.pinned = pinned
        self.host_labels = {}   # address -> reason, from the host file only
        if closed_hosts is not None:
            try:
                for h in json.loads(closed_hosts.read_text(encoding="utf-8")).get("hosts") or []:
                    self.host_labels[str(ipaddress.ip_address(h["ip"]))] = str(h.get("why", "closed host"))
            except (OSError, ValueError, KeyError, TypeError) as e:
                raise SetupError(f"closed-hosts file: {e}") from None
        self.entries = sorted(((e["path"], e["side"]) for e in self.m["entries"]), key=lambda x: -len(x[0]))
        self.absent = {e["path"] for e in self.m["entries"] if e.get("absent")}
        rows = [l.split("\t", 1) for l in git(repo, "ls-files", "-s", "-z").split("\0") if l]
        self.modes = {path: info.split()[0] for info, path in rows}
        self.tracked = set(self.modes)
        da = self.m.get("dynamic_import_admitted")
        self.dyn_admitted = da[0]["path"] if da else None   # load_manifest has judged the entry's form
        if self.dyn_admitted is not None and self.modes.get(self.dyn_admitted) not in ("100644", "100755"):
            raise SetupError(f"manifest {manifest_rel}: dynamic_import_admitted names no tracked regular file: "
                             f"{self.dyn_admitted!r}")
        self.dyn_stem = self.dyn_admitted.rsplit("/", 1)[-1][:-len(".py")] if self.dyn_admitted else None
        self.dyn_reads = bool(da) and "reads" in da[0]   # load_manifest has judged its text
        self.closed_mods = {c["name"] for c in self.m.get("closed_python_modules") or []}
        self.open_mods = set(self.m.get("open_python_modules") or [])
        self.open_crates = set(self.m.get("open_crates") or [])
        self.lean_core = set(self.m.get("lean_core_modules") or [])
        self.lean_pkgs = {p["name"]: tuple(p.get("module_prefixes") or ()) for p in self.m.get("open_lean_packages") or []}
        self.tool_roots = tuple(self.m.get("tool_roots") or ())
        self.ip_exempt = set(self.m.get("ip_literal_exempt") or ())
        self.lean_fixture_roots = tuple(self.m.get("lean_fixture_roots") or ())
        self.lean_fixture_waived = []
        self.public_roots = tuple(self.m.get("oracle_public_roots") or ())
        self.public_data = []   # [{path, utf8}] for every file read as data under a public root
        self.fixture_mods = {r: set() for r in self.lean_fixture_roots}   # root -> modules its .lean files define
        for f in self.tracked:
            for r in self.lean_fixture_roots:
                if f.startswith(r) and f.endswith(".lean"):
                    parts = f[len(r):-len(".lean")].split("/")   # dotted suffixes of two segments or more
                    self.fixture_mods[r].update(".".join(parts[i:]) for i in range(len(parts) - 1))
        self.refused, self.edges, self.read, self.runtime_paths = [], 0, set(), []
        self.js_programs = dict(self.m.get("js_programs") or {})
        self.js_modules = frozenset(self.m.get("js_runtime_modules") or ())
        for k in sorted(self.js_programs):
            if k not in self.tracked:
                raise SetupError(f"manifest {manifest_rel}: js_programs names a file that is not tracked: {k!r}")
        self.js_listed = []   # the programs no rule refuses: {path, sha256, static_imports, loads_module}

    # -- classification
    def side(self, path: str):
        for p, s in self.entries:
            if (p.endswith("/") and (path.startswith(p) or path == p[:-1])) or path == p:
                return s
        return None

    def is_tool(self, path: str) -> bool:
        return path.startswith(self.tool_roots) if self.tool_roots else False

    def refuse(self, rule, path, line, target):
        self.refused.append({"rule": rule, "path": path, "line": line, "target": target})

    # -- hosts
    def host_closed(self, host: str) -> bool:
        """A closed host by name (closed_urls host_suffix entries with no path)."""
        h = (host or "").lower().strip("[]")
        for c in self.m.get("closed_urls") or []:
            suf = c.get("host_suffix")
            if suf and not c.get("path_prefix") and (h == suf or h.endswith("." + suf)):
                return True
        return False

    def check_ip_text(self, text: str, path: str, line: int):
        """The shared IP-literal rule over one line of text (it reads the context around a literal: `://`, `@`, `:port`)."""
        if path in self.ip_exempt:   # the listed self-test only; every other rule still reads it
            return
        for k, ln in enumerate(text.splitlines() or [text]):
            for reason, lit in iplit.refusals(ln):
                self.edges += 1
                try:
                    label = self.host_labels.get(str(ipaddress.ip_address(lit.strip("[]").split("/")[0])))
                except ValueError:
                    label = None
                self.refuse("ip_literal", path, line + k, f"{lit} ({reason})" + (f" ({label})" if label else ""))

    def check_hosts(self, tok: str, path: str, line: int) -> bool:
        """A bare or user@ host that is a closed host by name (IP literals are the shared rule's, per line)."""
        m = BARE_HOST.match(tok.rsplit("@", 1)[-1])   # a bare host, or the host of user@host (ssh or mail alike)
        if m and self.host_closed(m.group(1)):
            self.refuse("url_closed", path, line, tok)
            return True
        return False

    # -- literals
    def check_token(self, tok: str, path: str, line: int):
        tok = tok.strip().rstrip(".:")
        if not tok:
            return
        if "://" in tok or tok.startswith("git@"):
            self.edges += 1
            self.check_url(tok, path, line)
            return
        if any(ch.isdigit() for ch in tok) or ":" in tok or "." in tok:
            self.edges += 1
            if self.check_hosts(tok, path, line):
                return
        if "/" not in tok and not tok.startswith("~"):
            if self.side(tok) == "closed":   # a bare name that is itself a closed entry
                self.edges += 1
                self.refuse("path_closed", path, line, tok)
            return
        self.edges += 1
        for c in self.m.get("closed_path_prefixes") or []:
            pre = c["prefix"]
            if tok.startswith(pre) or (pre.startswith("/") and tok == pre.rstrip("/")):
                self.refuse("path_closed", path, line, tok)
                return
        if tok.startswith(("/", "~")):
            return
        here = posixpath.dirname(path)
        for base in ("", here):
            n = posixpath.normpath(posixpath.join(base, tok))
            if n == ".." or n.startswith(UP):
                self.refuse("path_closed", path, line, tok + " (outside the repository)")
                return
            if self.side(n) == "closed":
                self.refuse("path_closed", path, line, tok)
                return

    def check_url(self, tok: str, path: str, line: int):
        port = None
        if tok.startswith("git@"):
            host, _, rest = tok[4:].partition(":")
            u_host, u_path = host.lower(), "/" + rest.lower()
        else:
            u = urlsplit(tok)
            try:
                port = u.port
            except ValueError:
                port = None
            u_host, u_path = (u.hostname or "").lower(), u.path.lower()
        u_path = re.sub(r"\.git$", "", u_path)
        if self.host_closed(u_host):
            self.refuse("url_closed", path, line, tok)
            return
        for c in self.m.get("closed_urls") or []:
            if c.get("host") and u_host != c["host"]:
                continue
            if c.get("host_suffix") and not (u_host == c["host_suffix"] or u_host.endswith("." + c["host_suffix"])):
                continue
            pre = c.get("path_prefix", "")
            if not u_path.startswith(pre) and u_path + "/" != pre:
                continue
            if any(u_path == x or u_path.startswith(x + "/") for x in c.get("except") or []):
                continue
            self.refuse("url_closed", path, line, tok)
            return

    def check_text_tokens(self, text: str, path: str, first_line: int = 1):
        for i, ln in enumerate(text.splitlines(), first_line):
            self.check_ip_text(ln, path, i)
            for tok in TOKEN_SPLIT.split(ln):
                self.check_token(tok, path, i)

    # -- programs of the language
    def read_js(self, path: str, text: str):
        """J2 and J3, then (only on a file those admit) J4 to J8; the entry of J10 when none of them refuses."""
        data = text.encode("utf-8")
        if not path.endswith(".mjs") and path.translate(ASCII_LOWER).endswith(".mjs"):   # .mjs by another spelling
            self.refuse("js_unlisted", path, 0, "J2: its suffix is .mjs only with its letters lowered, not exactly .mjs")
            return None
        failed = [why for ok, why in ((path.endswith(".mjs"), "its suffix is not .mjs"),
                                      (self.is_tool(path), "it is not under a tool root"),
                                      (path in self.js_programs, "its path is not a key of js_programs")) if not ok]
        if failed:
            self.refuse("js_unlisted", path, 0, "J2: " + "; ".join(failed))
            return None
        digest = hashlib.sha256(data).hexdigest()
        if digest != self.js_programs[path]:
            self.refuse("js_changed", path, 0, "J3: its sha256 is not the digest js_programs gives")
            return None
        before = len(self.refused)
        imports, loads = self.check_js_form(path, data)
        if len(self.refused) != before:
            return None
        return {"path": path, "sha256": digest, "static_imports": imports, "loads_module": loads > 0}

    def check_js_form(self, path: str, data: bytes):
        """J4 to J8 on an admitted program's bytes; each failure is js_form, naming the item and the line, never its text."""
        def form(line, why):
            self.refuse("js_form", path, line, why)
        lines = data.split(b"\n")
        if lines[-1] == b"":   # the bytes after the last line feed are a line only when the file does not end in one
            lines.pop()
        for n, ln in enumerate(lines, 1):
            bad = [b for b in ln if not 0x20 <= b <= 0x7E]
            if bad:
                form(n, "J4: byte 0x%02x is not the line feed or 0x20 to 0x7E" % bad[0])
        static, loadline, head_open = set(), [], True
        for n, ln in enumerate(lines, 1):
            t = ln.decode("utf-8", errors="replace")
            hit = next((m for m in (f.fullmatch(t) for f in JS_STATIC_IMPORT) if m), None)
            if hit is not None and ("node:" + hit.group(1)) not in self.js_modules:
                form(n, "J5: the module is not on js_runtime_modules")
                hit = None
            if hit is not None:
                static.add(n)
                if not head_open:
                    form(n, "J5: a static import below the first line that is not a static import, blank or a comment")
            elif not (ln.strip(b" ") == b"" or ln.startswith(b"//")):
                head_open = False
            if JS_LOAD_LINE.fullmatch(t.lstrip(" ")):
                loadline.append(n)
        for n in loadline[1:]:
            form(n, "J6: a second line that loads a module")
        def line_of(i):
            return data.count(b"\n", 0, i) + 1
        def lines_of(offsets):   # offsets in rising order: one pass, each byte before the last offset counted once
            out, line, at = [], 1, 0
            for i in offsets:
                line, at = line + data.count(b"\n", at, i), i
                out.append(line)
            return out
        for word, allowed, offsets in (
                ("import", static | set(loadline), js_whole_words(data, b"import")),
                ("from", static, [i for i in js_whole_words(data, b"from") if i == 0 or data[i - 1] != 0x2E])):
            per = {}
            for n in lines_of(offsets):
                per[n] = per.get(n, 0) + 1
            bad = sorted(n for n in set(per) | allowed if per.get(n, 0) != (1 if n in allowed else 0))
            if bad:
                form(bad[0], f"J7: the whole word {word} stands outside the lines of the form")
        for word in JS_REFUSED_WORDS:
            for i in js_whole_words(data, word.encode("ascii"))[:1]:
                form(line_of(i), f"J8: the refused word {word}")
        i = data.find(b"\\u")
        if i != -1:
            form(line_of(i), "J8: a backslash followed by the letter u")
        for n, ln in enumerate(lines, 1):
            if b"node:" in ln and n not in static:
                form(n, "J8: node: on a line that is not a static import")
                break
        return len(static), len(loadline)

    # -- Python
    def py_module_files(self, parts, roots):
        """(found, closed, tool) for a dotted module over the roots, longest prefix first."""
        found = tool = False
        for root in roots:
            for k in range(len(parts), 0, -1):
                base = posixpath.join(root, *parts[:k]) if root else "/".join(parts[:k])
                hits = [p for p in (base + ".py", base + "/__init__.py") if p in self.tracked]
                hits += [p for p in self.tracked if p.startswith(base + "/")] if not hits else []
                if hits or self.side(base + ".py") == "closed" or self.side(base + "/") == "closed":
                    found = True
                    tool = tool or any(self.is_tool(h) for h in hits)
                    if any(self.side(h) == "closed" for h in hits) or self.side(base + ".py") == "closed" \
                            or self.side(base + "/") == "closed":
                        return True, True, tool
                    break
        return found, False, tool

    def is_public(self, path: str) -> bool:
        return bool(self.public_roots) and path.startswith(self.public_roots)

    def py_public_target(self, parts, roots) -> bool:
        """Whether the module resolves to a tracked file under a public data root."""
        if not self.public_roots:
            return False
        for root in roots:
            for k in range(len(parts), 0, -1):
                base = posixpath.join(root, *parts[:k]) if root else "/".join(parts[:k])
                hits = [p for p in (base + ".py", base + "/__init__.py") if p in self.tracked]
                hits += [p for p in self.tracked if p.startswith(base + "/")] if not hits else []
                if hits:
                    if any(self.is_public(h) for h in hits):
                        return True
                    break
        return False

    def check_py_module(self, name, path, line, roots, relative=False, admitted=False):
        self.edges += 1
        parts = name.split(".")
        if self.py_public_target(parts, roots) and not self.is_public(path):
            self.refuse("public_data_imported", path, line, name)
            return
        found, closed, tool = self.py_module_files(parts, roots)
        if closed:
            self.refuse("import_closed", path, line, name)
        elif found and tool and not self.is_tool(path):
            self.refuse("import_closed", path, line, name + " (tool side)")
        elif found:
            return
        elif relative:
            self.refuse("import_unlisted", path, line, "relative " + name)
        elif parts[0] in self.closed_mods:
            self.refuse("import_closed", path, line, name)
        elif parts[0] in DYNAMIC_MODULES:
            if not admitted:   # the admitted file's one statement (read_python decides it)
                self.refuse("import_dynamic", path, line, name)
        elif parts[0] in sys.stdlib_module_names or parts[0] in self.open_mods:
            return
        else:
            self.refuse("import_unlisted", path, line, name)

    def public_token(self, tok: str) -> bool:
        tok = tok.strip().strip("'\"")
        if tok.startswith("./"):
            tok = tok[2:]
        return bool(self.public_roots) and tok.startswith(self.public_roots)

    def argv_target(self, argv):
        """In an argv list (literal strings, None for a computed element): the public path it runs, if any."""
        if not argv or argv[0] is None:
            return None
        if self.public_token(argv[0]):
            return argv[0]
        if INTERPRETER.match(posixpath.basename(argv[0])):
            return self.operand_hit(argv[0], argv[1:])
        return None

    def operand_hit(self, cmd, words):
        """For an interpreter word and the words after it (None for a computed one): the public path or module its
        first operand runs, or None. Python's short options are read as clusters: -m names a module (dots map to /,
        tested as <p>.py and <p>/), -c runs code (no path), -W and -X take a value, as do the long options in
        PY_LONG_VALUE when written without '='. For node, a preload option (NODE_PRELOAD, as `-r x` or `--require=x`)
        runs its value, so a public value is a hit and any other is skipped; NODE_CODE runs code (no path); NODE_VALUE
        options take a value. Another value-taking option's value is read as the operand (residue)."""
        py = posixpath.basename(cmd).startswith("python")
        node = posixpath.basename(cmd) == "node"
        i = 0
        while i < len(words):
            t = words[i]
            if t is None:
                return None
            if not t.startswith("-"):
                return t if self.public_token(t) else None
            if py and t in PY_LONG_VALUE:
                i += 2
                continue
            name, eq, val = t.partition("=")
            if node and name in NODE_CODE:
                return None
            if node and (name in NODE_PRELOAD or name in NODE_VALUE):
                if not eq:
                    val = words[i + 1] if i + 1 < len(words) else None
                    i += 1
                if name in NODE_PRELOAD and val is not None and self.public_token(val):
                    return f"{name} {val}"
                i += 1
                continue
            if py and len(t) > 1 and not t.startswith("--"):
                for j, c in enumerate(t[1:], 1):
                    if c in "cmWX":
                        val = t[j + 1:] or (words[i + 1] if i + 1 < len(words) else None)
                        i += 0 if t[j + 1:] else 1
                        if c == "c" or (c == "m" and val is None):
                            return None
                        if c == "m":
                            p = val.replace(".", "/")
                            return f"-m {val}" if self.public_token(p + ".py") or self.public_token(p + "/") else None
                        break
            i += 1
        return None

    @staticmethod
    def literal(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            return node.value
        if isinstance(node, ast.JoinedStr):   # an f-string: its constant parts, a hole for each value
            return "".join(v.value if isinstance(v, ast.Constant) else "\x00" for v in node.values)
        return None

    def run_target(self, node):
        """The public path a process call's program argument runs: an argv list, or a command string."""
        if isinstance(node, (ast.List, ast.Tuple)):
            return self.argv_target([self.literal(e) for e in node.elts])
        text = self.literal(node)
        if text is None:
            return None
        hits = self.command_line_hits(text.replace("\x00", " \x00 "))
        return hits[0] if hits else None

    def check_py_exec(self, path, tree):
        """A process call that runs a literal path under a public data root (argv[0], or an interpreter's operand)."""
        alias = {}
        for n in ast.walk(tree):
            if isinstance(n, ast.Import):
                for a in n.names:
                    alias[a.asname or a.name.split(".")[0]] = a.name if a.asname else a.name.split(".")[0]
            elif isinstance(n, ast.ImportFrom) and n.module and not n.level:
                for a in n.names:
                    alias[a.asname or a.name] = f"{n.module}.{a.name}"
        for n in ast.walk(tree):
            if not isinstance(n, ast.Call):
                continue
            parts, f = [], n.func
            while isinstance(f, ast.Attribute):
                parts.insert(0, f.attr)
                f = f.value
            if not isinstance(f, ast.Name):
                continue
            name = ".".join([alias.get(f.id, f.id), *parts])
            if name not in PROC_CALLS and not name.startswith(PROC_PREFIXES):
                continue
            self.edges += 1
            args = list(n.args)
            kw = {k.arg: k.value for k in n.keywords if k.arg}
            hit = None
            if name.startswith(("os.exec", "os.posix_spawn")) or name == "asyncio.create_subprocess_exec":
                # program, then its arguments (a list for the *v/*ve forms and posix_spawn, or the remaining args)
                prog = self.literal(args[0]) if args else None
                rest = args[1:]
                if rest and isinstance(rest[0], (ast.List, ast.Tuple)) and not name.startswith("asyncio"):
                    argv = [prog] + [self.literal(e) for e in rest[0].elts][1:]
                else:
                    argv = [prog] + [self.literal(e) for e in (rest[1:] if name.startswith("os.exec") else rest)]
                hit = self.argv_target(argv)
            elif name.startswith("os.spawn"):
                if len(args) >= 3:   # mode, path, then argv (a list) or the args
                    prog = self.literal(args[1])
                    tail = args[2:]
                    elts = tail[0].elts if len(tail) == 1 and isinstance(tail[0], (ast.List, ast.Tuple)) else tail
                    hit = self.argv_target([prog] + [self.literal(e) for e in elts][1:])
            else:
                first = args[0] if args else kw.get("args") or kw.get("cmd")
                if first is not None:
                    hit = self.run_target(first)
            if hit:
                self.refuse("public_data_executed", path, n.lineno, f"{name} {hit}")

    @staticmethod
    def command_start(toks):
        """The index of the word a command line runs, past sudo/env/exec/nice/timeout and their own options."""
        k = 0
        while k < len(toks):
            t = toks[k]
            if t == "sudo":
                k += 1
                while k < len(toks) and toks[k].startswith("-"):
                    k += 2 if toks[k] in ("-u", "-g", "-C", "-h", "-p") else 1
            elif t == "env":
                k += 1
                while k < len(toks) and (toks[k].startswith("-") or re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", toks[k])):
                    k += 1
            elif t == "exec":
                k += 1
            elif t == "nice":
                k += 1
                if k < len(toks) and toks[k] == "-n":
                    k += 2
                elif k < len(toks) and toks[k].startswith("-"):
                    k += 1
            elif t == "timeout":
                k += 1
                while k < len(toks) and toks[k].startswith("-"):
                    k += 1
                k += 1   # the duration
            else:
                break
        return k

    def command_line_hits(self, line):
        """The public paths a command line runs: per segment, the command itself or an interpreter's first operand."""
        hits = []
        for seg in re.split(r"&&|\|\||;|\|", line):
            toks = [t.strip("'\"") for t in seg.split()]
            while toks and toks[0] in ("-", "run:"):   # a YAML list item and its run key
                toks = toks[1:]
            k = self.command_start(toks)
            if k >= len(toks):
                continue
            cmd = toks[k]
            if self.public_token(cmd):
                hits.append(cmd)
            elif INTERPRETER.match(posixpath.basename(cmd)):
                hit = self.operand_hit(cmd, toks[k + 1:])
                if hit:
                    hits.append(f"{cmd} {hit}")
        return hits

    def check_workflow_exec(self, path, text):
        """A workflow command line that runs a path under a public data root."""
        for i, ln in enumerate(text.splitlines(), 1):
            self.edges += 1
            for h in self.command_line_hits(ln.split("#", 1)[0]):
                self.refuse("public_data_executed", path, i, h)

    def check_rust_exec(self, path, text):
        """A std::process::Command statement whose string literals name a path under a public data root."""
        for m in RUST_COMMAND.finditer(text):
            end = text.find(";", m.end())
            stmt = text[m.start(): len(text) if end < 0 else end]
            self.edges += 1
            toks = [t for lit in RUST_STRING.findall(stmt) for t in lit.split()]
            hit = next((t for t in toks if self.public_token(t)), None)
            if not hit and toks and INTERPRETER.match(posixpath.basename(toks[0])):
                hit = self.operand_hit(toks[0], toks[1:])
            if hit:
                self.refuse("public_data_executed", path, text.count("\n", 0, m.start()) + 1, hit)

    def read_python(self, path, text):
        try:
            tree = ast.parse(text, filename=path)
        except (SyntaxError, ValueError) as e:
            self.refuse("unreadable", path, getattr(e, "lineno", 0) or 0, "Python parse")
            return
        self.check_py_exec(path, tree)
        docs, allowed = set(), set()
        for n in ast.walk(tree):
            if isinstance(n, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and n.body \
                    and isinstance(n.body[0], ast.Expr) and isinstance(n.body[0].value, ast.Constant) \
                    and isinstance(n.body[0].value.value, str):
                docs.add(id(n.body[0].value))
            if self.is_tool(path) and path != self.dyn_admitted and isinstance(n, ast.Call) \
                    and ast.dump(n) == TOOL_PATH_SHAPE:
                allowed.add(id(n.func.value))   # the one recognised tool-root form (never in the admitted file)
        here = posixpath.dirname(path)
        roots = [here] + [r for r in self.m.get("python_roots") or [""] if r != here]
        admit = None   # the admitted file's one statement, where its name resolves to no file of the tree
        if path == self.dyn_admitted:
            cands = [s for s in tree.body if isinstance(s, ast.Import) and len(s.names) == 1
                     and s.names[0].name == "importlib" and s.names[0].asname is None]
            if len(cands) == 1 and not self.py_public_target(["importlib"], roots) \
                    and not self.py_module_files(["importlib"], roots)[0]:
                admit = cands[0]
            callee = set()   # importlib as the callee value of importlib.import_module(N), N one bare name
            for c in ast.walk(tree):
                if isinstance(c, ast.Call) and isinstance(c.func, ast.Attribute) and c.func.attr == "import_module" \
                        and isinstance(c.func.value, ast.Name) and len(c.args) == 1 \
                        and isinstance(c.args[0], ast.Name) and not c.keywords:
                    callee.add(id(c.func.value))
            for c in ast.walk(tree):   # every identifier occurrence, a dotted one segment by segment
                for cls, field in IDENT_FIELDS:
                    if type(c).__name__ != cls:
                        continue
                    v = getattr(c, field, None)
                    for word in ([v] if isinstance(v, str) else v if isinstance(v, list) else []):
                        for seg in word.split("."):
                            if seg in SCOPE_NAMES or (seg == "importlib" and not (
                                    (admit is not None and c is admit.names[0]) or id(c) in callee)):
                                self.edges += 1
                                self.refuse("import_dynamic", path, getattr(c, "lineno", 0) or 0, seg)
            cands = [s for s in tree.body if isinstance(s, ast.Import) and ast.dump(s) == READS_IMPORT]
            one = cands[0] if len(cands) == 1 else None   # `import sys` at module level, one name, no alias, once
            for c in ast.walk(tree):   # every other import of the module sys, refused where it stands
                if c is not one and ((isinstance(c, ast.Import) and any(a.name.split(".")[0] == "sys" for a in c.names))
                                     or (isinstance(c, ast.ImportFrom) and not c.level
                                         and (c.module or "").split(".")[0] == "sys")):
                    self.edges += 1
                    self.refuse("import_dynamic", path, c.lineno, SYS_OTHER)
            if self.dyn_reads and one is not None and not self.py_public_target(["sys"], roots) \
                    and not self.py_module_files(["sys"], roots)[0]:
                values = {id(c.value) for c in ast.walk(tree) if isinstance(c, ast.Attribute)}
                bound = False   # sys or list in an identifier field the form does not allow, read by the letter
                for c in ast.walk(tree):
                    for cls, field in IDENT_FIELDS:
                        if type(c).__name__ != cls:
                            continue
                        v = getattr(c, field, None)
                        for word in ([v] if isinstance(v, str) else v if isinstance(v, list) else []):
                            for seg in word.split("."):
                                bound = bound or (seg == "sys" and c is not one.names[0]
                                                  and not (isinstance(c, ast.Name) and id(c) in values)) \
                                    or (seg == "list" and not (isinstance(c, ast.Name) and isinstance(c.ctx, ast.Load)))
                if not bound:
                    for c in ast.walk(tree):   # the one closed form: the read of the table it calls `items` on
                        if isinstance(c, ast.Call) and ast.dump(c) == READS_SHAPE:
                            allowed.add(id(c.args[0].func.value))
        for n in ast.walk(tree):
            if isinstance(n, ast.Import):
                for a in n.names:
                    if self.dyn_stem is not None and self.dyn_stem in a.name.split("."):
                        self.edges += 1
                        self.refuse("import_closed", path, n.lineno, a.name + " (the admitted file's name)")
                    self.check_py_module(a.name, path, n.lineno, roots, admitted=n is admit)
            elif isinstance(n, ast.ImportFrom):
                if self.dyn_stem is not None and (self.dyn_stem in (n.module or "").split(".")
                                                  or any(a.name == self.dyn_stem for a in n.names)):
                    self.edges += 1
                    self.refuse("import_closed", path, n.lineno,
                                "." * n.level + (n.module or "") + " (the admitted file's name)")
                if n.level:   # relative: resolved against this file's package, inside the repository only
                    pkg = here.split("/") if here else []
                    up = n.level - 1
                    if up > len(pkg):
                        self.refuse("path_closed", path, n.lineno, "." * n.level + (n.module or "") + " (outside the repository)")
                        continue
                    base = ".".join([*pkg[:len(pkg) - up], *(n.module.split(".") if n.module else [])])
                    rroots = [""]
                else:
                    base, rroots = n.module or "", roots
                if self.dyn_admitted is not None and len(n.names) == 1 and n.names[0].name == "*" \
                        and any(posixpath.join(r, *(base.split(".") if base else [])).rstrip("/")
                                == posixpath.dirname(self.dyn_admitted) for r in rroots):
                    self.edges += 1   # a star import from the folder that holds the admitted file, under a root
                    self.refuse("import_closed", path, n.lineno,
                                "." * n.level + (n.module or "") + " (the admitted file's package)")
                if base:
                    self.check_py_module(base, path, n.lineno, rroots, relative=bool(n.level))
                for a in n.names:   # `from pkg import name`: a name that is itself a module is an import of it
                    if a.name == "*":
                        continue
                    t = f"{base}.{a.name}" if base else a.name
                    if self.py_public_target(t.split("."), rroots) and not self.is_public(path):
                        self.edges += 1
                        self.refuse("public_data_imported", path, n.lineno, t)
                        continue
                    found, closed, tool = self.py_module_files(t.split("."), rroots)
                    if closed or (found and tool and not self.is_tool(path)):
                        self.edges += 1
                        self.refuse("import_closed", path, n.lineno, t + ("" if closed else " (tool side)"))
            elif isinstance(n, ast.Call) and isinstance(n.func, ast.Name) and n.func.id in DYNAMIC_CALLS:
                self.edges += 1
                self.refuse("import_dynamic", path, n.lineno, n.func.id)
            elif isinstance(n, ast.Attribute) and n.attr in DYNAMIC_CALLS and isinstance(n.value, ast.Name) \
                    and n.value.id == "builtins":
                self.edges += 1
                self.refuse("import_dynamic", path, n.lineno, "builtins." + n.attr)
            elif isinstance(n, ast.Attribute) and n.attr in SYS_IMPORT_STATE and isinstance(n.value, ast.Name) \
                    and n.value.id == "sys":
                self.edges += 1
                if id(n) not in allowed:
                    self.refuse("import_dynamic", path, n.lineno, "sys." + n.attr)
            elif isinstance(n, ast.Constant) and isinstance(n.value, (str, bytes)) and id(n) not in docs:
                v = n.value.decode("latin-1") if isinstance(n.value, bytes) else n.value
                for k, ln in enumerate(v.splitlines() or [v]):
                    self.check_ip_text(ln, path, n.lineno + k)
                    for tok in TOKEN_SPLIT.split(ln):
                        self.check_token(tok, path, n.lineno + k)
            if isinstance(n, ast.Call):   # the residue: a path opened or built from a non-literal (counted, not refused)
                f = n.func
                name = f.id if isinstance(f, ast.Name) else f.attr if isinstance(f, ast.Attribute) else None
                if name in PATH_CALLS and n.args and not isinstance(n.args[0], ast.Constant):
                    self.runtime_paths.append(f"{path}:{n.lineno}")
                elif name in PATH_METHODS and isinstance(f, ast.Attribute) and not isinstance(f.value, ast.Constant):
                    self.runtime_paths.append(f"{path}:{n.lineno}")

    # -- Lean
    @staticmethod
    def lean_strip_comments(text):
        out, i, depth, n = [], 0, 0, len(text)
        while i < n:
            if depth == 0 and text[i] == '"':
                m = LEAN_STRING.match(text, i)
                if m:
                    out.append(m.group(0))
                    i = m.end()
                    continue
            if text.startswith("/-", i):
                depth += 1
                out.append("  ")
                i += 2
                continue
            if depth and text.startswith("-/", i):
                depth -= 1
                out.append("  ")
                i += 2
                continue
            if depth == 0 and text.startswith("--", i):
                j = text.find("\n", i)
                j = n if j < 0 else j
                out.append(" " * (j - i))
                i = j
                continue
            out.append(text[i] if (depth == 0 or text[i] == "\n") else " ")
            i += 1
        return "".join(out)

    def read_lean(self, path, text):
        s = self.lean_strip_comments(text)
        for i, ln in enumerate(s.splitlines(), 1):
            m = re.match(r"^\s*import\s+(.+)$", ln)
            if m:
                for mod in m.group(1).split():
                    self.edges += 1
                    self.check_lean_module(mod, path, i)
            for sm in LEAN_STRING.finditer(ln):
                self.check_ip_text(sm.group(1), path, i)
                for tok in TOKEN_SPLIT.split(sm.group(1)):
                    self.check_token(tok, path, i)
        if posixpath.basename(path) == "lakefile.lean":
            for mm in LAKE_REQUIRE_LEAN.finditer(s):
                self.check_require(next(g for g in mm.groups() if g), path, s.count("\n", 0, mm.start()) + 1)

    def check_lean_module(self, mod, path, line):
        parts = mod.split(".")
        mine = next((r for r in self.lean_fixture_roots if path.startswith(r)), None)
        for root in self.m.get("lean_roots") or [""]:
            f = posixpath.join(root, *parts) + ".lean" if root else "/".join(parts) + ".lean"
            if self.side(f) == "closed":
                self.refuse("lean_import_closed", path, line, mod)
                return
            if f in self.tracked:
                if self.is_public(f) and not self.is_public(path):
                    self.refuse("public_data_imported", path, line, mod)
                    return
                into = next((r for r in self.lean_fixture_roots if f.startswith(r)), None)
                if into is not None and into != mine:
                    self.refuse("lean_fixture_imported", path, line, mod)
                return
        if parts[0] in self.lean_core or any(mod == p or mod.startswith(p + ".")
                                             for ps in self.lean_pkgs.values() for p in ps):
            return
        if mine is not None:
            if mod in self.fixture_mods[mine]:
                self.lean_fixture_waived.append({"path": path, "line": line, "target": mod})
                return
        elif any(mod in ms for ms in self.fixture_mods.values()):
            self.refuse("lean_fixture_imported", path, line, mod)
            return
        self.refuse("lean_import_unlisted", path, line, mod)

    def check_require(self, name, path, line):
        self.edges += 1
        if name not in self.lean_pkgs:
            self.refuse("lake_require", path, line, name)

    # -- Cargo
    def read_cargo(self, path, text):
        try:
            doc = tomllib.loads(text)
        except tomllib.TOMLDecodeError as e:
            self.refuse("unreadable", path, 0, f"TOML: {e}")
            return
        tables = [doc.get(t) for t in CARGO_DEP_TABLES] + [(doc.get("workspace") or {}).get("dependencies")]
        for tgt in (doc.get("target") or {}).values():
            tables += [tgt.get(t) for t in CARGO_DEP_TABLES if isinstance(tgt, dict)]
        for table in tables:
            for name, spec in (table or {}).items():
                self.edges += 1
                spec = spec if isinstance(spec, dict) else {}
                if spec.get("workspace") is True:
                    continue   # inherits the workspace's own entry, which is read in the workspace manifest
                if "path" in spec:   # a path dependency: in the repository and open, or path_closed
                    self.check_token(str(spec["path"]), path, 0)
                    continue
                if "git" in spec:
                    self.check_url(str(spec["git"]), path, 0)
                if name not in self.open_crates:
                    self.refuse("cargo_dependency", path, 0, name)
        for member in (doc.get("workspace") or {}).get("members") or []:
            self.check_token(str(member), path, 0)

    # -- owners
    def check_owners(self):
        ys = self.m.get("yardstick_paths") or []
        if not ys:
            return
        co = ".github/CODEOWNERS"
        rules = []
        if co in self.tracked:
            for ln in (self.repo / co).read_text(encoding="utf-8").splitlines():
                parts = ln.split("#", 1)[0].split()
                if len(parts) >= 2 and all(o.startswith("@") or "@" in o for o in parts[1:]):
                    rules.append(parts[0].lstrip("/"))
        for y in ys:
            ydir = y.rstrip("/")
            ok = any(r.rstrip("*").rstrip("/") == ydir or (not y.endswith("/") and r.endswith("/")
                                                            and y.startswith(r))
                     for r in rules)
            if not ok:
                self.refuse("yardstick_owner", co, 0, y)

    # -- the walk
    def run(self, external_house=False):
        exempt = set(self.m["scan_exempt"])
        if external_house:
            if (self.manifest_rel != "ci/boundary/HOUSE.json" or self.pinned is None
                    or self.manifest_rel in self.tracked or (self.repo / self.manifest_rel).exists()
                    or (self.repo / self.manifest_rel).is_symlink()):
                raise SetupError("the external house policy requires an absent house manifest and a protected pin")
        elif self.pinned is not None:   # the rules are the gate's pinned manifest; the tree may not carry another
            mine = self.repo / self.manifest_rel
            if not mine.is_file() or mine.read_bytes() != self.pinned.read_bytes():
                self.refuse("manifest_changed", self.manifest_rel, 0, "differs from the pinned gate's manifest")
        if ".gitmodules" in self.tracked:
            self.refuse("submodule", ".gitmodules", 0, "submodules are not read")
        opened = []
        for path in sorted(self.tracked):
            mode = self.modes[path]   # the mode test stands before the side test: it judges every tracked path
            if mode == "160000":
                self.refuse("submodule", path, 0, "gitlink")
            elif mode == "120000" and (path in self.absent or self.side(path) != "open"):
                self.refuse("symlink", path, 0, LINK_REASON)   # a path not read: its target is not read either
            if path in self.absent:
                self.refuse("absent_present", path, 0, "this path must never be in the tree")
                continue
            s = self.side(path)
            if s is None:
                self.refuse("unclassified", path, 0, "no manifest entry")
                continue
            if s == "closed":
                continue
            opened.append(path)
            if mode == "160000":   # refused above
                self.read.add(path)
                continue
            full = self.repo / path
            if mode == "120000":
                self.read.add(path)
                before = len(self.refused)
                try:
                    self.check_token(str(Path(full).readlink()), path, 0)
                except OSError:
                    self.refuse("unreadable", path, 0, "symlink")
                if len(self.refused) == before:   # a target no other rule refuses: refused as a link
                    self.refuse("symlink", path, 0, LINK_REASON)
                continue
            if self.is_public(path):   # data: the text rules only, over whatever decodes; listed in the report
                self.read.add(path)
                try:
                    raw = full.read_bytes()
                except OSError:
                    self.refuse("unreadable", path, 0, "not readable")
                    continue
                try:
                    text, utf8 = raw.decode("utf-8"), True
                except UnicodeDecodeError:
                    text, utf8 = raw.decode("utf-8", errors="replace"), False
                self.public_data.append({"path": path, "utf8": utf8})
                if path not in exempt:
                    self.check_text_tokens(text, path)
                continue
            try:
                text = full.read_bytes().decode("utf-8")
            except (OSError, UnicodeDecodeError):
                self.read.add(path)
                self.refuse("unreadable", path, 0, "not UTF-8 text")
                continue
            self.read.add(path)
            if path in exempt:
                continue
            if path.endswith(".py"):
                self.read_python(path, text)
            elif path.endswith(".lean"):
                self.read_lean(path, text)
            else:
                before = len(self.refused)
                self.check_text_tokens(text, path)
                if path.translate(ASCII_LOWER).endswith(JS_SUFFIXES):   # a program of the language, its suffix compared
                    # with its ASCII letters lowered (not under a public root: read above)
                    entry = self.read_js(path, text)
                    if entry is not None and len(self.refused) == before:   # no rule refuses it, the text rules among them
                        self.js_listed.append(entry)
                if path.endswith(".rs"):
                    self.check_rust_exec(path, text)
                if path.startswith(".github/workflows/") and path.endswith((".yml", ".yaml")):
                    self.check_workflow_exec(path, text)
                if posixpath.basename(path) == "lakefile.toml":
                    for mm in LAKE_REQUIRE_TOML.finditer(text):
                        self.check_require(mm.group(1), path, text.count("\n", 0, mm.start()) + 1)
                if posixpath.basename(path) == "Cargo.toml":
                    self.read_cargo(path, text)
        self.check_owners()
        if self.read != set(opened):   # the guard asserts its own completeness: every open file was read
            raise SetupError(f"read {len(self.read)} of {len(opened)} open files")
        return opened


def glob_match(g: str, path: str) -> bool:
    """`dir/**` matches everything under dir/; otherwise an exact path or an fnmatch pattern on the whole path."""
    if g.endswith("/**"):
        return path.startswith(g[:-2]) or path == g[:-3]
    return path == g or fnmatch.fnmatchcase(path, g)


def check_inputs(m: dict, spec) -> list:
    """Each Assure-repo input a unit declares (a path, a tree, or a tree's files) against assure_inputs_open."""
    ai = m.get("assure_inputs_open")
    if ai is None:
        raise SetupError("the manifest has no assure_inputs_open section")
    items = spec if isinstance(spec, list) else (spec.get("inputs") or [])
    paths = []
    for i in items:
        if isinstance(i, str):
            paths.append(i)
            continue
        if not isinstance(i, dict):
            continue
        if isinstance(i.get("path"), str):
            paths.append(i["path"])
        for t in (i.get("tree") if isinstance(i.get("tree"), list) else [i.get("tree")]):
            if isinstance(t, str):
                paths.append(t.rstrip("/") + "/")
        for f in i.get("files") or []:
            p = f.get("path") if isinstance(f, dict) else f
            if isinstance(p, str):
                paths.append(p)
    out = []
    for p in paths:
        n = posixpath.normpath(p) + ("/" if p.endswith("/") else "")
        if p.startswith("/") or n.startswith(UP) or n == "..":
            out.append({"rule": "input_refused", "path": p, "line": 0, "target": "not a repository path"})
        elif any(r.search(n) for r in m["_input_refused"]):
            out.append({"rule": "input_refused", "path": p, "line": 0, "target": "a refused pattern (sealed, key, lane or operator material)"})
        elif not any(glob_match(g, n) or (n.endswith("/") and glob_match(g, n + "x")) for g in ai.get("globs") or []):
            out.append({"rule": "input_unlisted", "path": p, "line": 0, "target": "not under assure_inputs_open"})
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description=__doc__.split("\n\n")[0])
    ap.add_argument("--repo", default=".")
    ap.add_argument("--manifest", default=MANIFEST)
    ap.add_argument("--pinned-manifest", help="the gate's pinned manifest: its rules apply, and the tree's must equal it")
    ap.add_argument("--external-house", action="store_true", help="apply a protected house manifest outside a public cut")
    ap.add_argument("--closed-hosts", help="a host file naming closed addresses, for the refusal messages only")
    ap.add_argument("--check-inputs", help="a unit spec (or a JSON list of paths) whose Assure-repo inputs are checked")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    repo = Path(a.repo).resolve()

    def shown(text):   # a printed line stays one line: each character below U+0020 and U+007F as repr writes it
        return "".join(repr(c)[1:-1] if c < " " or c == "\x7f" else c for c in str(text))

    def write_whole(text):   # the report is whole or absent: a new file beside --out, then one rename onto it
        part = Path(a.out + ".partial")
        try:   # exclusive creation: anything standing at the side path (a file, a link, a folder) is left as it was
            f = part.open("x")
        except OSError as e:
            print(shown(f"boundary: setup error: the report cannot be written: {e}"))
            return False
        try:   # the side file is this run's own from here: a failed write or rename removes it
            with f:
                f.write(text)
            part.replace(a.out)
        except OSError as e:
            part.unlink(missing_ok=True)
            print(shown(f"boundary: setup error: the report cannot be written: {e}"))
            return False
        return True
    if a.check_inputs:
        try:
            src = Path(a.pinned_manifest).resolve() if a.pinned_manifest else repo / a.manifest
            found = check_inputs(load_manifest(src, a.manifest), json.loads(Path(a.check_inputs).read_text(encoding="utf-8")))
        except (SetupError, OSError, ValueError) as e:
            print(shown(f"boundary: setup error: {e}"))
            return 2
        for f in found:
            print(shown(f"REFUSED {f['rule']} {f['path']} -> {f['target']}"))
        print(f"boundary inputs: {len(found)} refused")
        if a.out and not write_whole(json.dumps({"schema": "assure-core.boundary-inputs/v1", "refused": found},
                                                indent=1, sort_keys=True) + "\n"):
            return 2
        return 1 if found else 0
    try:
        g = Guard(repo, a.manifest, Path(a.pinned_manifest).resolve() if a.pinned_manifest else None,
                  Path(a.closed_hosts).resolve() if a.closed_hosts else None)
        opened = g.run(a.external_house)
    except (SetupError, subprocess.CalledProcessError) as e:
        print(shown(f"boundary: setup error: {e}"))
        return 2
    report = {"schema": "assure-core.boundary-report/v1",
              "manifest_sha256": hashlib.sha256((g.pinned or repo / a.manifest).read_bytes()).hexdigest(),
              "manifest_source": "external-house" if a.external_house else ("pinned" if g.pinned else "tree"),
              "files": len(g.tracked), "open_files": len(opened), "files_read": len(g.read),
              "closed_files": sum(1 for p in g.tracked if g.side(p) == "closed"), "edges_checked": g.edges,
              "runtime_paths": len(g.runtime_paths), "runtime_path_sites": g.runtime_paths, "refused": g.refused,
              "lean_fixture_waived": g.lean_fixture_waived, "public_data": g.public_data,
              "js_programs": sorted(g.js_listed, key=lambda e: e["path"])}
    for f in g.refused:
        print(shown(f"REFUSED {f['rule']} {one_line(f['path'])}:{f['line']} -> {f['target']}"))
    print(f"boundary: {report['files']} files ({report['open_files']} open, {report['closed_files']} closed), "
          f"{report['files_read']} read, {report['edges_checked']} edges checked, {len(g.refused)} refused, "
          f"{report['runtime_paths']} run-time path sites (residue, not followed); "
          f"manifest {report['manifest_sha256'][:16]}")
    if g.public_data:
        print(f"boundary: {len(g.public_data)} files under oracle_public_roots read as data (listed in the report)")
    for e in report["js_programs"]:
        print(f"boundary: js program {one_line(e['path'])} sha256 {e['sha256']} static imports {e['static_imports']} "
              f"loads a module {'yes' if e['loads_module'] else 'no'}")
    if g.lean_fixture_waived:
        print(f"boundary: {len(g.lean_fixture_waived)} unlisted Lean imports waived under lean_fixture_roots "
              f"(listed in the report)")
    if a.out and not write_whole(json.dumps(report, indent=1, sort_keys=True) + "\n"):
        return 2
    return 1 if g.refused else 0


if __name__ == "__main__":
    sys.exit(main())
