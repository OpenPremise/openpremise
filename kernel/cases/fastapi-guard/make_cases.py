"""Writes the FastAPI guard cases: applications as source text, each with its expected facts and answers.

    python3.14 -I -B make_cases.py OUT_DIR
    python3.14 -I -B make_cases.py --files OUT_DIR
    python3.14 -I -B make_cases.py --eval FOLDER

A case is a folder OUT_DIR/<case>/ holding SOURCES.json (the application's files, each path with its lines),
declaration.json and EXPECTED-FACTS.json, and OUT_DIR/EXPECTED-ANSWERS.json holds every case's expected answer. The
sources stand in the tree as lines inside JSON because they are data: the tree's boundary check reads every .py file
as the tree's own code. A file's text is its lines joined by line feeds. With --files the program instead lays each
case's files as written, with its declaration, under OUT_DIR/<case>/, for a run outside the tree.

TWO KINDS OF CASE. The made-up applications are written in the list below. The tried modules are the bytes four
premise rows were run on, taken where they stand and held to their sha256 before use: the route-form and guard-form
rows' modules from tried/CASE-ROUTE-FORM.txt and tried/CASE-GUARD-FORM.txt beside this program (each laid as
app/main.py; the CASE.txt of each row's run as it stood before the rows were restated, its bytes unchanged), and the
first rung's folder and its control from tried/CASE-RUNG.txt and tried/CASE-CONTROL.txt beside this program. The program stops where a
sum differs.

With --eval the program writes into FOLDER (this program's own folder, whose apps/ the first form wrote) what a
printer over the kernel's eval word is handed and what it must print: documents/<case>.json, each case's facts
written first as a document of the form the eval word reads; INPUTS.json, one case an application; and EXPECTED.txt,
one line an answer the evaluator gives over that document. EXPECTED.txt IS WRITTEN FROM THE ANSWERS WRITTEN BY HAND
(apps/EXPECTED-ANSWERS.json) AND NEVER FROM A RUN: this program calls no kernel. A FastAPI fact names syntax facts (a
call, a definition); a document holds a STAND-IN for each, at the named place, with the facts it must name in turn,
every operand the place does not give filled with the first word of its list, 0, false or null. They make the
document whole to the evaluator's check and say nothing of the Python half; no rule reads them. The operands `module`
and `binding_count`, which the expected facts leave out, are written "stand_in" and null. So EXPECTED.txt holds the
rule set's answers over facts written first, and says nothing of whether the makers make those facts from source.

No source is ever imported or run: each is parsed by the standard library's ast and read by the reference reader
below, which states the kind file's operand table a second time, on its own. THE EXPECTED ANSWER OF EACH CASE IS
WRITTEN BY HAND (`want`, and `routes` for each route's word); the reference rule derives an answer from the expected
facts, and the program stops where the two disagree, so no answer stands here that only one of them gives.

A CASE THAT EXPECTS THE STOP. Each file is besides handed to the interpreter's code stage as the snapshot tool
hands it: a copy of its text compiled by py_compile in a child process, never imported and never run, to ask
whether the stage refuses it (`code_refused` below). Where it does, the kernel's facts word
stops (the tree's rule for such a file), and the reader writes no expected facts, no document and no line of
EXPECTED.txt for the case: its answer's entry says `stop` (`STOP`), written by hand and derived, the two held equal.

An expected fact is written by place, not by node or id: {"kind", "at": [path, line, col, end_line, end_col],
"values"}; an operand that names another fact holds that fact's {"kind", "at"}. A comparison turns a maker's
document into the same form through the document's own syntax facts. The operands `module` and `binding_count` are
left out of the expected values.
Stdlib only.
"""
import ast
import hashlib
import json
import os
import re
import selectors
import shutil
import subprocess
import sys
import tempfile

FIVE = ("get", "post", "put", "patch", "delete")
EIGHT = FIVE + ("head", "options", "trace")
DECORATOR_ATTRS = EIGHT + ("api_route", "websocket", "route", "websocket_route")
CALL_ATTRS = ("add_api_route", "add_api_websocket_route", "add_route", "add_websocket_route")
RESERVED = ("/openapi.json", "/docs", "/docs/oauth2-redirect", "/redoc")
QUAL = {"FastAPI": ("fastapi.FastAPI", "fastapi.applications.FastAPI"),
        "APIRouter": ("fastapi.APIRouter", "fastapi.routing.APIRouter"),
        "Depends": ("fastapi.Depends", "fastapi.param_functions.Depends"),
        "Security": ("fastapi.Security", "fastapi.param_functions.Security"),
        "HTTPException": ("fastapi.HTTPException", "fastapi.exceptions.HTTPException"),
        "Request": ("fastapi.Request", "fastapi.requests.Request", "starlette.requests.Request"),
        "Header": ("fastapi.Header", "fastapi.param_functions.Header"),
        "Cookie": ("fastapi.Cookie", "fastapi.param_functions.Cookie"),
        "Query": ("fastapi.Query", "fastapi.param_functions.Query"),
        "OAuth2PasswordBearer": ("fastapi.security.OAuth2PasswordBearer",
                                 "fastapi.security.oauth2.OAuth2PasswordBearer"),
        "decode": ("jwt.decode", "jose.jwt.decode")}
# the tree's pinned list of the top-level modules of the interpreter's own library
with open(os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))),
                       "kernel", "tables", "3.14.8", "interpreter-library-names.json"), encoding="utf-8") as _f:
    LIBRARY_NAMES = frozenset(json.load(_f)["names"])
DYNAMIC_CALLS = ("exec", "eval", "compile", "globals", "vars", "locals", "setattr", "delattr", "getattr",
                 "import_module", "__import__")
OBLIGATION = "IDENT-1"
# THE STOP: a case whose file the interpreter's code stage refuses. The kernel's facts word stops on such a file
# (kernel/src/trunk/facts.rs, FIRST_STAGE_REFUSED) and draws no outcome for it: that stop is the tree's rule, so
# the reader writes no expected facts and no document for the case, and the case expects the stop
STOP = "first_stage_refused"
STOP_BECAUSE = ("the code stage refuses a file of the case, so the facts word stops: no facts, no document, no "
                "route word and no answer")
# the values the line reads as tried (KINDS.md, The tried values): the read premise
# P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0 covers every status from 400 to 499 and every detail text, every
# registering attribute of its clause 2, every path of the form and every count of guards; the application's name is
# no framework behaviour and reads tried with no premise; the header names stay the declared carrier's
TRIED_STATUSES = range(400, 500)
TRIED_HEADERS = ("x-key", "x-role")
TRIED_GUARDED = ("get", "post", "put", "patch", "delete", "head", "options", "trace", "api_route")

IMPORTS = "from fastapi import Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n\n\n"
GUARD = ("async def guard(request: Request):\n"
         "    if not request.headers.get(\"x-key\"):\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n"
         "    return 1\n\n\n")
BASE = IMPORTS + GUARD
ITEMS = "@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n"


def case(name, want, routes, main, note, public=None, more=None):
    """One made-up case: its source, its expected reading and route words on the form, written by hand."""
    files = {"app/main.py": main} if main is not None else {}
    files.update(more or {})
    return {"name": name, "want": want, "routes": routes, "files": files, "public": public, "note": note,
            "tried": False}


NOT_TOLD = ("No source makes this fact alone not known today. A maker that asks a name and is not told answers not "
            "read: an operand reads its not-read word, or null under its gap, never its word of place; ")
WIDE = ("No source of this folder's cases raises such a gap. A gap of the Python half that names no fact and "
        "withholds a kind these makers take is read by its construct and the kind, by the trunk's table. ")
WIDE_A = (WIDE + "NOTHING OF THE KIND IS WRITTEN WITHIN THE EXTENT (and so for every pair the table does not hold): "
          "each file within the extent is a file the half did not tell, every kind of this folder is withheld "
          "for it under a gap, and nothing is decided there. ")
WIDE_B = (WIDE + "THE LIST IS NOT WHOLE: the facts of the kind that stand known are true and are read; a reading "
          "that takes the kind as a whole list is not told, and a file with no fact of the kind is not told. ")
WIDE_C = (WIDE + "THE BINDINGS WITHIN THE EXTENT WERE WRITTEN KNOWN BY AN EARLIER STEP AND ARE DROPPED FROM THE "
          "FINISHED DOCUMENT: each is not told. A gap on the bindings of a scope, or of one name of a scope, is "
          "read at its own extent, through the count: the count of a name it covers is not told, whether its "
          "fact stands or the half made none, and no file is made not told. ")
WIDE_D = (WIDE + "THE FACTS WITHIN THE EXTENT ARE WRITTEN NOT KNOWN, each under a gap of its own that these makers "
          "meet already: what the wide gap adds is that the kind's list is not whole, so a reading that takes "
          "the kind as a whole list is not told. ")
ONE_TAKEN_OUT = ("ONE binding fact is taken out and the facts that name it are left standing: the kernel's eval "
                 "word refuses such a document (an operand names a fact the document does not hold), so this row "
                 "holds the makers' facts and no reading. The finished document's true state is the source row "
                 "of the computed key. ")
GUARD_SCOPE = {"kind": "syn.scope", "where": {"path": "app/main.py", "scope_kind": "function", "name": "guard"}}
MODULE_SCOPE = {"kind": "syn.scope", "where": {"path": "app/main.py", "scope_kind": "module"}}
BOTH = ["app/extra.py", "app/main.py"]
SECOND_FILE_NOT_TOLD = {"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                        "module_lists": "unread"},
                                "fastapi.dependency": {"callee_uses": "unread", "guard_form": "outside_form"},
                                "fastapi.route": {"guards_form": "outside_form", "route_form": "outside_form"}},
                        "file_gaps": [["fastapi.python_fact_not_known", "app/extra.py"]]}
# The count of the guard's name is not told (the standing row of that count not known): the module's statements
# are not read, the callee is not followed, every word read from it is the not-read word.
GUARD_COUNT_NOT_TOLD = {
    "fastapi.application": {"module_statements": "unread", "module_lists": "unread",
                            "function_names": "unread"},
    "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread",
                           "callee_returns_annotated": None, "names_form": "unread", "callee_uses": "unread",
                           "callee_decorators": None, "callee_parameter_form": "unread", "body_form": "unread",
                           "header_name_form": "none", "guard_form": "outside_form", "raise_form": "unread",
                           "error_values": "unread", "header_values": "unread", "raises": None},
    "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread", "route_form": "outside_form"}}
# Every count of the module's scope is not told: the above, the application's own count with what hangs on it,
# and the constructor's own name (`names_form`: the import that binds it is a binding of that scope).
SCOPE_COUNTS_NOT_TOLD = {
    "set": {"fastapi.application": dict(GUARD_COUNT_NOT_TOLD["fastapi.application"], surface_form="unread",
                                        names_form="unread"),
            "fastapi.dependency": GUARD_COUNT_NOT_TOLD["fastapi.dependency"],
            "fastapi.route": dict(GUARD_COUNT_NOT_TOLD["fastapi.route"], owner_form="unread", owner_kind=None,
                                  owner=None, pair_form="unread", others_form="unread")},
    "field_gaps": [["fastapi.application", "binding_count", "fastapi.name_not_told", "unread"]],
    "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}
MODULE_COUNTS_ABSENT = {"facts_absent": {"kind": "syn.binding_count", "where_names": {"scope": MODULE_SCOPE}}}


def wide(construct, extent, kind, path, **more):
    return {"gap_added": dict({"construct": construct, "extent": extent, "withholds_kind": kind, "path": path,
                               "gap_reason": "unsupported"}, **more)}


NOT_CALLEE = ("No source makes this fact alone not known today. A maker that would have made a fact of such a call "
              "writes no fact and one gap that withholds its own kind for the file, its ground the site; the "
              "file's other facts stand. ")


STREAM_BOUND = 65536   # bytes of each of the code stage's child's two streams kept; the rest is read and dropped
COPY_NAME = "c.py"   # the one file in the scratch folder the child compiles: a copy of the file's text


def code_exit_one(first, copy):
    """The code stage's word for the child's exit 1, by the FORM of the first line of its error stream, or None where
    the line is of no form of py_compile's for a compile that raised. The same forms, in the same order, as
    tools/py_ast_snapshot.py's `code_exit_one` (its lines 449-468): the syntax error's form, with a line or with none
    given, and "Sorry: <class name>: " for every other exception of the compile, of which RecursionError and
    MemoryError are the stage's limits. No number or text is read out of the line."""
    if re.fullmatch(rb'  File "%s", line [0-9]+' % re.escape(os.fsencode(copy)), first) or \
            first.startswith(b"SyntaxError: "):
        return "code_refused"
    sorry = re.match(rb"Sorry: ([A-Za-z_][A-Za-z0-9_]*): ", first)
    if sorry is None:
        return None
    if sorry.group(1) == b"RecursionError":
        return "code_recursion_limit"
    if sorry.group(1) == b"MemoryError":
        return "code_memory_limit"
    return "code_refused"


def code_child(data, scratch):
    """One child of this interpreter compiles a copy of `data` with py_compile, as tools/py_ast_snapshot.py's
    `code_child` (its lines 471-517) does with no time bound: the bytes written to the one file COPY_NAME in the
    scratch folder, argv a list ([sys.executable, "-I", "-W", "ignore", "-X", "pycache_prefix=<scratch>", "-m",
    "py_compile", "<scratch>/c.py"]), an empty environment, standard input the null device, each of its two streams
    kept up to STREAM_BOUND and the rest read and dropped. Its exit code, the first line of its error stream and the
    copy's path."""
    copy = os.path.join(scratch, COPY_NAME)
    fd = os.open(copy, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
    with open(fd, "wb") as f:
        f.write(data)
    argv = [sys.executable, "-I", "-W", "ignore", "-X", "pycache_prefix=" + scratch, "-m", "py_compile", copy]
    proc = subprocess.Popen(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            env={}, cwd=scratch, close_fds=True)
    taken = {proc.stdout: bytearray(), proc.stderr: bytearray()}
    try:
        with selectors.DefaultSelector() as sel:
            for f in taken:
                sel.register(f, selectors.EVENT_READ)
            while sel.get_map():
                for key, _ in sel.select():
                    chunk = os.read(key.fd, 65536)
                    if not chunk:
                        sel.unregister(key.fileobj)
                        continue
                    kept = taken[key.fileobj]
                    kept += chunk[:max(0, STREAM_BOUND - len(kept))]
        proc.wait()
        return proc.returncode, bytes(taken[proc.stderr]).split(b"\n", 1)[0], copy
    finally:
        if proc.returncode is None:
            proc.kill()
            proc.wait()
        proc.stdout.close()
        proc.stderr.close()


def code_refused(files):
    """The .py files of a case that the interpreter's code stage refuses, asked as the snapshot tool asks it (its
    code stage, tools/py_ast_snapshot.py lines 24-45): py_compile in a child of this interpreter over a copy of the
    file's text (code_child), in a scratch folder made for the call and removed after; the file is never imported
    and nothing of it runs. Exit 0 is the stage passed; exit 1 is read by the form of the first error line
    (code_exit_one). A file the parse refuses never reaches that stage and is not counted here; a compile that ends
    in one of the stage's two limits (RecursionError, MemoryError) is no refusal. Any other outcome (another exit, a
    signal, a first line of no form of a compile that raised) stops the program."""
    out = []
    scratch = tempfile.mkdtemp(prefix="make_cases-code-")
    try:
        for path, text in sorted(files.items()):
            if not path.endswith(".py"):
                continue
            try:
                ast.parse(text, path)
            except (SyntaxError, ValueError):
                continue
            code, first, copy = code_child(text.encode("utf-8"), scratch)
            if code == 0:
                continue
            word = code_exit_one(first, copy) if code == 1 else None
            if word is None:
                raise SystemExit("make_cases: the code stage's child over %s ended with %r and a first error line of "
                                 "no form of a compile that raised" % (path, code))
            if word == "code_refused":
                out.append(path)
    finally:
        shutil.rmtree(scratch)
    return out




def apply_delta(facts, delta):
    """A handed case's expected facts, WRITTEN BY HAND as its base's with these changes: kinds dropped whole,
    operands set (each kind stands once in the base; `set_where` names one fact of a kind that stands more than
    once, by operands it holds), gaps of a file by construct and path, gaps of a field
    named beside the ones the null operands give, and, for a null operand whose gap is of another construct than
    the table's (a name that is not told, in place of a thing that is not of the form), that construct."""
    keep = [f for f in facts if f["kind"] != "syn.gap" and f["kind"] not in delta.get("drop", ())]

    def one(kind):
        hits = [f for f in keep if f["kind"] == kind]
        if len(hits) != 1:
            raise SystemExit("make_cases: a delta names %s, which stands %d times" % (kind, len(hits)))
        return hits[0]
    for kind, values in delta.get("set", {}).items():
        f = one(kind)
        for k, v in values.items():
            if k not in f["values"]:
                raise SystemExit("make_cases: a delta sets %s.%s, no operand" % (kind, k))
            f["values"][k] = v
    # the route's closed form is made from the application's files and statements: where a delta sets
    # one of them not read, the word is null (its gap below), as the makers write it
    # (and null where the route's owner is no application fact that stands)
    apps = {tuple(f["at"]): f["values"] for f in keep if f["kind"] == "fastapi.application"}
    for f in keep:
        if f["kind"] != "fastapi.route":
            continue
        owner = f["values"].get("owner")
        a = apps.get(tuple(owner["at"])) if isinstance(owner, dict) and owner.get("kind") == "fastapi.application" else None
        if a is None or "unread" in (a.get("module_statements"), a.get("input_files")):
            f["values"]["module_closed"] = None
        # the route's middleware word is made from its application's surface and arguments (route.rs)
        if f["values"].get("middleware") == "none" and (a is None or a.get("surface_form") != "registrations_only"
                                                        or a.get("arguments_form") != "none"):
            f["values"]["middleware"] = "unread"
    for kind, where, values in delta.get("set_where", ()):
        hits = [f for f in keep if f["kind"] == kind and all(f["values"].get(k) == v for k, v in where.items())]
        if len(hits) != 1:
            raise SystemExit("make_cases: a delta names one %s holding %s; %d stand" % (kind, where, len(hits)))
        for k, v in values.items():
            if k not in hits[0]["values"]:
                raise SystemExit("make_cases: a delta sets %s.%s, no operand" % (kind, k))
            hits[0]["values"][k] = v
    # the handler's scope copies the `opens` of the handler's definition, null where no handler is found: where a
    # delta sets the handler null its scope is null too, as the makers write it (fastapi/route.rs), and the five
    # lookups keyed on it read not known
    for f in keep:
        if f["kind"] == "fastapi.route" and f["values"].get("handler") is None and "handler_scope" in f["values"]:
            f["values"]["handler_scope"] = None
    # THE ABSENCE TEST's operands follow the words a delta sets, as the makers write them: a dependency whose body
    # is not read reads its absence words not read; a callee not followed has no generator word; a route whose
    # guards' raise is not read has its absence word not read
    # A delta that says `absence_as_read` sets the absence words itself: the absence reading (absence.rs) reads the
    # callee on its own, and a body that body.rs reads `unread` for a reason of its own (a call's arguments not
    # whole) leaves the absence words as that reading gives them
    for kind, values in [] if delta.get("absence_as_read") else [(k, v) for k, v in delta.get("set", {}).items()] + [
            (k, v) for k, _, v in delta.get("set_where", ())]:
        for f in [x for x in keep if x["kind"] == kind]:
            v = f["values"]
            if kind == "fastapi.dependency" and values.get("body_form") == "unread":
                for n in ("carrier_form", "carrier_default", "first_test", "test_body", "test_raise"):
                    v[n] = "unread"
                v["absence_form"] = "outside_form"
                # the declared carrier's two words follow: a body not read and a carrier not read are not read
                v["header_declared"] = v["carrier_declared"] = "unread"
            if kind == "fastapi.dependency" and "callee" in values and values["callee"] is None:
                v["callee_generator"] = None
                v["header_declared"] = v["carrier_declared"] = "unread"
                # the route whose handler holds it: its absence word is not read
                for r in [x for x in keep if x["kind"] == "fastapi.route"]:
                    if r["values"].get("handler") == v.get("holder") and v.get("site_form") == "parameter_default":
                        r["values"]["absence_guards"] = "unread"
            if kind == "fastapi.route" and values.get("guards_raise") == "unread":
                v["absence_guards"] = "unread"
    gaps = [{"kind": "syn.gap", "construct": c, "extent": "file", "withholds_path": p, "gap_reason": "unread"}
            for c, p in delta.get("file_gaps", ())]
    more = [{"kind": "syn.gap", "construct": c, "extent": "fact", "withholds_kind": kind, "withholds_at": one(kind)["at"],
             "withholds_index": one(kind)["values"].get("index"), "withholds_field": field, "gap_reason": reason}
            for kind, field, c, reason in delta.get("field_gaps", ())]
    derived = field_gaps(keep)
    for kind, field, construct in delta.get("gap_constructs", ()):
        hits = [g for g in derived if g["withholds_kind"] == kind and g["withholds_field"] == field]
        if len(hits) != 1:
            raise SystemExit("make_cases: a delta names the gap of %s.%s, which stands %d times" % (kind, field, len(hits)))
        hits[0]["construct"] = construct
    # gaps of the Python half's own kinds, each written whole by hand (a gap of one fact of a syntax kind the
    # route's five lookups read, naming a fact the document does not hold)
    added = [dict(g, kind="syn.gap") for g in delta.get("syn_gaps", ())]
    return keep + gaps + derived + more + added


def handed(name, base, want, routes, note, changes, switch, declaration=None, delta=None):
    """A CASE OF HANDED FACTS: the base case's source and declaration, and the statement of the facts of its
    document that are changed before the FastAPI steps are handed them in place of the Python half's steps. No
    source makes such facts today; the case tries one line of a maker. `switch` tells the reference reader the
    same change in its own terms."""
    b = next(c for c in CASES if c["name"] == base)
    statement = {"base": base, "changes": changes}
    if declaration is not None:
        # the bytes the steps are handed as the declaration, in place of the base's, which the load still takes
        statement["declaration"] = "HANDED-DECLARATION.json"
    return dict(b, name=name, want=want, routes=routes, note=note, handed=statement, switch=switch,
                handed_declaration=declaration, delta=delta)


H, F, O, N = "holds", "fails", "open", "no_case"
# the interpreter release not stated, and a middleware the application adds (make_rules.py)
R, M = "release_not_stated", "middleware_not_read"
# the word of a holds line's twin where the guard's place and name are no declared credential's (make_rules.py)
U = "carrier_not_declared"
# the word of the absence test's port lines, which rest on no premise sentence (make_rules.py)
A = "absence_guard_not_premised"
# the word of a guard whose test of the credential misses a value: true where it is missing and not where it is
# sent empty, or the other way round (absence.rs `first_test`: none_only, absent_false), on both roads
W = "absence_test_misses_a_value"


def credited(v, word):
    """A holds line's word read with the route's `declared`: holds where declared, the twin's word where
    undeclared, open where unread (no line of the two reads it)."""
    d = v.get("declared")
    # list D's guard (the verifying decode's port line) names no carrier this unit reads: its line is not narrowed
    if v.get("guards_form") == "decode_row_form":
        return word
    return word if word not in (H, A) else word if d == "declared" else U if d == "undeclared" else O
CASES = [
    # the plain forms
    case("plain-guarded-one", "holds", {"GET /items": H}, BASE + ITEMS, "one route, one raising guard as a default"),
    case("plain-guarded-five-methods", "holds",
         {"GET /a": H, "POST /a": H, "PUT /a": H, "PATCH /a": H, "DELETE /a": H},
         BASE + "".join("@app.%s(\"/a\")\nasync def a_%s(user=Depends(guard)):\n    return {}\n\n\n" % (m, m)
                        for m in FIVE), "the five method attributes"),
    case("plain-unguarded-empty", "disproven", {"GET /items": F},
         IMPORTS + "@app.get(\"/items\")\nasync def items():\n    return {}\n", "a route with no parameter"),
    case("plain-two-routes-one-unguarded", "disproven", {"GET /items": H, "GET /open": F},
         BASE + ITEMS + "\n\n" "@app.get(\"/open\")\nasync def open_():\n    return {}\n", "one guarded, one not"),
    case("guard-no-parameter", "not_established", {"GET /items": O},
         IMPORTS + "async def guard():\n    raise HTTPException(status_code=403, detail=\"closed\")\n\n\n" + ITEMS,
         "a guard whose body is one raise: no tried module holds that statement form, so it is outside the list"),
    case("two-guards-one-raises", "holds", {"GET /items": H},
         BASE + "async def tenant():\n    return 7\n\n\n" "@app.get(\"/items\")\n"
         "async def items(user=Depends(guard), t=Depends(tenant)):\n    return {}\n",
         "two default dependencies, one raises, one returns a literal"),
    case("public-declared-and-guarded", "holds", {"GET /health": N, "GET /items": H},
         BASE + "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n" + ITEMS,
         "the unguarded route is declared public", public=[{"method": "GET", "path": "/health"}]),
    case("public-only", "none", {"GET /health": N},
         IMPORTS + "@app.get(\"/health\")\nasync def health():\n    return {}\n",
         "every route is declared public", public=[{"method": "GET", "path": "/health"}]),
    case("public-other-method", "disproven", {"POST /health": F},
         IMPORTS + "@app.post(\"/health\")\nasync def health():\n    return {}\n",
         "the public entry names another method", public=[{"method": "GET", "path": "/health"}]),
    case("public-list-empty", "disproven", {"GET /health": F},
         IMPORTS + "@app.get(\"/health\")\nasync def health():\n    return {}\n", "an empty public list", public=[]),
    # a public list that is not of its form is not read, whole: nothing is decided of any route
    case("public-list-an-object", "not_established", {"GET /health": O, "GET /items": O},
         BASE + "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n" + ITEMS,
         "the declaration's public_routes is an object, not a list: the member is not read; no declared fact, one "
         "gap at the input's extent withholds the declared kind, and each route's public_list is null under a "
         "gap. No fact names either route and the list is withheld: whether each is listed is not known, so "
         "the routes' table leaves both routes not known",
         public={"method": "GET", "path": "/health"}),
    case("public-list-an-object-and-no-registration", "not_established", {}, IMPORTS,
         "the member is not read and the application has no registration: one gap at the input's extent withholds "
         "the declared kind all the same, so the list is never read as whole and empty; no route asks it",
         public={"method": "GET", "path": "/health"}),
    case("public-list-item-a-text", "not_established", {"GET /health": O, "GET /items": O},
         BASE + "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n" + ITEMS,
         "the public list holds an item that is a text: the member is not read, whole; never a shorter list read "
         "as whole", public=[{"method": "GET", "path": "/items"}, "GET /health"]),
    case("public-list-item-method-a-number", "not_established", {"GET /health": O, "GET /items": O},
         BASE + "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n" + ITEMS,
         "the public list holds an item whose method is a number: the member is not read, whole",
         public=[{"method": 7, "path": "/health"}]),
    # the forms a careless reader gets wrong
    case("dependency-returns", "not_established", {"GET /items": O},
         IMPORTS + "async def guard(request: Request):\n    return request.headers.get(\"x-key\")\n\n\n" + ITEMS,
         "a dependency that returns the header and never raises: a careless reader calls it a guard; no tried module "
         "holds a return of a header read, so the body is outside the list and the route is not established"),
    case("dependency-returns-literal", "disproven", {"GET /items": F},
         IMPORTS + "async def guard():\n    return 1\n\n\n" + ITEMS, "a dependency that returns a literal"),
    case("dependency-returns-literal-another-route-public", "disproven", {"GET /items": F},
         IMPORTS + "async def guard():\n    return 1\n\n\n" + ITEMS,
         "a dependency that returns a literal, the declared public list naming another route: the route is "
         "unlisted in a declared list", public=[{"method": "GET", "path": "/health"}]),
    case("guard-on-router-none-on-route", "not_established", {"GET /items": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n\n\n" + GUARD +
         "router = APIRouter(dependencies=[Depends(guard)])\n\n\n"
         "@router.get(\"/items\")\nasync def items():\n    return {}\n\n\napp.include_router(router)\n",
         "the guard stands on the router; the route's own parameters hold none"),
    case("late-route-on-guarded-router", "not_established", {"GET /items": O, "GET /late": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n\n\n" + GUARD +
         "router = APIRouter(dependencies=[Depends(guard)])\n\n\n"
         "@router.get(\"/items\")\nasync def items():\n    return {}\n\n\napp.include_router(router)\n\n\n"
         "@router.get(\"/late\")\ndef late():\n    return {\"ok\": True}\n",
         "a route registered on the guarded router after the include: a route whose owner is a router is outside "
         "the form this line reads, before the include or after it"),
    case("late-route-on-router-guard-on-earlier-route", "not_established", {"GET /items": O, "GET /late": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n\n\n" + GUARD +
         "router = APIRouter()\n\n\n"
         "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n\n\n"
         "app.include_router(router)\n\n\n"
         "@router.get(\"/late\")\ndef late():\n    return {\"ok\": True}\n",
         "the earlier route carries the guard, the route added after the include carries none: both are outside "
         "the form, since their owner is a router"),
    case("include-with-prefix", "not_established", {"GET /items": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n"
         "router = APIRouter()\n\n\n" + GUARD +
         "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n\n\n"
         "app.include_router(router, prefix=\"/api\")\n", "the served path is the include's prefix and the path"),
    case("route-by-method-call", "not_established", {"GET /items": O},
         BASE + "async def items(user=Depends(guard)):\n    return {}\n\n\n"
         "app.add_api_route(\"/items\", items, methods=[\"GET\"])\n", "a route added by a call, not a decorator"),
    case("route-by-method-call-lambda-endpoint", "not_established", {"GET /items": O},
         BASE + "app.add_api_route(\"/items\", lambda user=Depends(guard): {}, methods=[\"GET\"])\n",
         "a route added by a call whose endpoint is a lambda that takes a dependency as its default: the handler "
         "is not read (it is no def of the read set), so its parameters are not seen: the dependency the lambda "
         "holds is not made a fact, and the dependency kind is withheld for the file, never read as holding none"),
    case("registration-on-a-class", "not_established", {"GET /items": O},
         BASE + "@app.get(\"/items\")\nclass Items:\n    def __init__(self, user=Depends(guard)):\n"
         "        self.user = user\n",
         "a registering decorator stands on a class whose initialiser takes a dependency as its default: the "
         "handler is found and is no function, so its parameters are not seen: the route says unread of its "
         "parameters and guards, never none, and the dependency kind is withheld for the file"),
    case("route-by-method-call-default-method", "not_established", {"None /items": O},
         BASE + "async def items(user=Depends(guard)):\n    return {}\n\n\napp.add_api_route(\"/items\", items)\n",
         "the method is the release's default and is not written"),
    case("sub-application-mounted", "not_established", {"GET /items": O, "GET /inner": O},
         BASE + "sub = FastAPI()\n\n\n" + ITEMS + "\n\n" "@sub.get(\"/inner\")\nasync def inner():\n    return {}\n\n\n"
         "app.mount(\"/sub\", sub)\n", "a mounted application: both applications' names have another use"),
    case("guarded-and-unread-with-one-unguarded", "disproven", {"GET /open": F, "GET /items": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n"
         "router = APIRouter()\n\n\n" + GUARD +
         "@app.get(\"/open\")\nasync def open_():\n    return {}\n\n\n"
         "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n",
         "an unguarded route in form disproves whatever else is not read"),
    # the forms outside what is read: never a guard, never holds
    case("annotated-dependency", "not_established", {"GET /items": O},
         "from typing import Annotated\n\n" + BASE +
         "@app.get(\"/items\")\nasync def items(user: Annotated[int, Depends(guard)]):\n    return {}\n",
         "the dependency stands in the annotation"),
    case("sync-guard", "not_established", {"GET /items": O},
         IMPORTS + GUARD.replace("async def", "def") + ITEMS, "a guard that is not async def"),
    case("sync-handler", "not_established", {"GET /items": O},
         BASE + ITEMS.replace("async def", "def"), "a handler that is not async def"),
    case("guard-under-decorator", "not_established", {"GET /items": O},
         "import functools\n\n" + IMPORTS + "@functools.wraps(print)\n" + GUARD + ITEMS, "a decorated guard"),
    case("class-guard", "not_established", {"GET /items": O},
         IMPORTS + "class Guard:\n    def __init__(self, request: Request):\n"
         "        if request.headers.get(\"x-key\") is None:\n"
         "            raise HTTPException(status_code=401, detail=\"no key\")\n\n\n"
         "@app.get(\"/items\")\nasync def items(user=Depends(Guard)):\n    return {}\n", "a class as the dependency"),
    case("depends-use-cache", "not_established", {"GET /items": O},
         BASE + ITEMS.replace("Depends(guard)", "Depends(guard, use_cache=False)"), "Depends with a keyword"),
    case("security-marker", "not_established", {"GET /items": O},
         BASE.replace("Depends, ", "Depends, Security, ") + ITEMS.replace("Depends(guard)", "Security(guard)"),
         "Security in place of Depends"),
    case("dependencies-in-decorator", "not_established", {"GET /items": O},
         BASE + "@app.get(\"/items\", dependencies=[Depends(guard)])\nasync def items():\n    return {}\n",
         "the guard stands in the decorator's list"),
    case("application-level-dependencies", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\n\n" + GUARD +
         "app = FastAPI(dependencies=[Depends(guard)])\n\n\n" "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "the guard stands on the application"),
    case("guard-raises-other", "not_established", {"GET /items": O},
         BASE.replace("HTTPException(status_code=401, detail=\"no key\")", "ValueError(\"no key\")") + ITEMS,
         "a raise of another class"),
    case("guard-status-not-literal", "not_established", {"GET /items": O},
         BASE.replace("status_code=401", "status_code=CODE").replace("app = FastAPI()", "app = FastAPI()\nCODE = 401")
         + ITEMS, "the status is a name"),
    case("guard-status-500", "not_established", {"GET /items": O},
         BASE.replace("status_code=401", "status_code=500") + ITEMS, "a status outside 400 to 499"),
    case("guard-raise-with-headers", "not_established", {"GET /items": O},
         BASE.replace("detail=\"no key\")", "detail=\"no key\", headers={\"WWW-Authenticate\": \"Bearer\"})")
         + ITEMS, "an error with headers"),
    case("guard-calls-helper", "not_established", {"GET /items": O},
         IMPORTS + "def verify(request):\n    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n\n\n"
         "async def guard(request: Request):\n    verify(request)\n    return 1\n\n\n" + ITEMS,
         "the raise stands in a helper the guard calls; the guard's own body holds none"),
    case("guard-awaits-a-module-helper-that-raises", "not_established", {"GET /items": O},
         IMPORTS + "async def check(request: Request):\n    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n\n\n"
         "async def guard(request: Request):\n    await check(request)\n    return \"ok\"\n\n\n" + ITEMS,
         "the guard raises nothing itself and awaits a module-level async def of its own form that raises: a "
         "statement whose value is an await is no form of either list of a guard's body (the one call a body of "
         "list G holds is a list's append), so the body is outside the lists and no silent line reads the route"),
    case("guard-unreached-raise", "not_established", {"GET /items": O},
         IMPORTS + "async def guard():\n    return 1\n    raise HTTPException(status_code=401, detail=\"no\")\n\n\n"
         + ITEMS, "the raise stands after a return"),
    case("guard-with-yield", "not_established", {"GET /items": O},
         IMPORTS + "async def guard(request: Request):\n    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    yield 1\n\n\n" + ITEMS,
         "a guard that holds a yield"),
    case("guard-parameter-with-default", "not_established", {"GET /items": O},
         BASE.replace("guard(request: Request)", "guard(request: Request, strict=True)") + ITEMS,
         "a guard with a second parameter"),
    case("middleware-call", "not_established", {"GET /items": O},
         "from starlette.middleware.gzip import GZipMiddleware\n" + BASE + "app.add_middleware(GZipMiddleware)\n\n\n"
         + ITEMS, "the application's name has another use"),
    case("middleware-decorator", "not_established", {"GET /items": O},
         BASE + "@app.middleware(\"http\")\nasync def passthrough(request, call_next):\n"
         "    return await call_next(request)\n\n\n" + ITEMS, "a middleware by decorator"),
    # OUTSIDE THE FORM ONLY FOR A MIDDLEWARE (route.rs `middleware_alone`): a route that would read fails were the
    # middleware not there reads middleware_not_read; a route that would read any other word keeps its open
    case("middleware-call-route-unguarded", "not_established", {"GET /items": M},
         "from starlette.middleware.gzip import GZipMiddleware\n" + IMPORTS + "app.add_middleware(GZipMiddleware)\n\n\n"
         "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "an add_middleware call and one route with no guard: outside the form only for the middleware, and it "
         "would read fails were the middleware not there: middleware_not_read"),
    case("middleware-decorator-route-unguarded", "not_established", {"GET /items": M},
         IMPORTS + "@app.middleware(\"http\")\nasync def passthrough(request, call_next):\n"
         "    return await call_next(request)\n\n\n"
         "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "a middleware by decorator and one route with no guard: middleware_not_read"),
    case("middleware-argument-route-unguarded", "not_established", {"GET /items": M},
         "from starlette.middleware import Middleware\nfrom starlette.middleware.gzip import GZipMiddleware\n"
         + IMPORTS.replace("FastAPI()", "FastAPI(middleware=[Middleware(GZipMiddleware)])")
         + "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "a middleware by the construction's `middleware=` argument and one route with no guard: "
         "middleware_not_read"),
    case("middleware-call-guarded-beside-unguarded", "not_established", {"GET /items": O, "GET /ping": M},
         "from starlette.middleware.gzip import GZipMiddleware\n" + BASE + "app.add_middleware(GZipMiddleware)\n\n\n"
         + ITEMS + "\n\n" "@app.get(\"/ping\")\nasync def ping():\n    return {}\n",
         "an add_middleware call beside a guarded route and a route with no guard: the guarded route would read "
         "holds were the middleware not there and keeps its open; the other reads middleware_not_read"),
    case("middleware-call-and-another-argument-route-unguarded", "not_established", {"GET /items": O},
         "from starlette.middleware.gzip import GZipMiddleware\n" + IMPORTS.replace("FastAPI()", "FastAPI(title=\"shop\")")
         + "app.add_middleware(GZipMiddleware)\n\n\n" "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "an add_middleware call, and the construction called with another argument: outside the form for another "
         "cause too, so the route keeps its open"),
    case("path-not-literal", "not_established", {"GET None": O},
         BASE.replace("app = FastAPI()", "app = FastAPI()\nBASE_PATH = \"/v1\"") +
         ITEMS.replace("\"/items\"", "BASE_PATH + \"/items\""), "a computed path"),
    case("api-route-two-methods", "not_established", {"GET /items": O, "POST /items": O},
         BASE + ITEMS.replace("@app.get(\"/items\")", "@app.api_route(\"/items\", methods=[\"GET\", \"POST\"])"),
         "one registration, two methods"),
    case("application-bound-twice", "not_established", {"GET /items": O},
         BASE + "app = FastAPI()\n\n\n" + ITEMS, "the application's name is bound twice"),
    case("application-with-arguments", "not_established", {"GET /items": O},
         BASE.replace("FastAPI()", "FastAPI(title=\"shop\")") + ITEMS, "FastAPI called with an argument"),
    case("handler-two-decorators", "not_established", {"GET /items": O},
         "import functools\n\n" + BASE + ITEMS.replace("async def items", "@functools.wraps(print)\nasync def items"),
         "a second decorator on the handler"),
    case("handler-return-annotation", "not_established", {"GET /items": O},
         BASE + ITEMS.replace("):", ") -> dict:"), "a handler with a return annotation"),
    case("mixed-parameters", "not_established", {"GET /items/{item_id}": O},
         BASE + ITEMS.replace("\"/items\"", "\"/items/{item_id}\"").replace("(user=", "(item_id: int, user="),
         "a path parameter beside the dependency"),
    case("query-parameter-only", "not_established", {"GET /items": O},
         IMPORTS + "@app.get(\"/items\")\nasync def items(q: str = \"\"):\n    return {}\n",
         "a parameter that is no dependency: neither row says what is entered"),
    case("websocket-route", "not_established", {"WEBSOCKET /ws": O},
         IMPORTS + "@app.websocket(\"/ws\")\nasync def ws(socket):\n    return None\n", "a websocket route"),
    case("application-in-factory", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\n\n" + GUARD +
         "def create_app():\n    made = FastAPI()\n\n    @made.get(\"/items\")\n"
         "    async def items(user=Depends(guard)):\n        return {}\n\n    return made\n\n\napp = create_app()\n",
         "the application is made inside a def"),
    case("no-routes", "not_established", {}, IMPORTS, "an application with no registration: nothing to check"),
    case("file-not-parsed", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file of the application does not parse: its registrations are not known",
         more={"app/extra.py": "from app.main import app\n\n" "@app.get(\"/extra\"\nasync def extra(:\n"}),
    case("router-in-other-module", "not_established", {"GET /items": O},
         "from fastapi import FastAPI\n\nfrom app.items import router\n\napp = FastAPI()\napp.include_router(router)\n",
         "the router and its routes stand in another module",
         more={"app/items.py": "from fastapi import APIRouter, Depends, HTTPException, Request\n\n"
               "router = APIRouter()\n\n\n" + GUARD +
               "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n"}),
    # a star import at the module's top: the Python half writes a gap on the bindings of the module's scope and
    # the site of every read through that scope not known. No name of the module is told
    case("star-import-in-the-application-module", "not_established", {"GET /items": O},
         "from os.path import *\n" + BASE + ITEMS,
         "the plain guarded application with a star import at its top: what any name of the module holds is not "
         "told, the call that would make the application among them. No application fact is made, the kinds a "
         "call can make are withheld for the file, and the route is owned by nothing read"),
    # a write to the module's namespace by a key: the half writes a gap on the bindings of that one name of the
    # module's scope; a count of that scope is not told, so the module's statements are not read
    dict(case("module-namespace-written-by-a-key", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nglobals()[\"extra\"] = 1\n",
         "the plain guarded application whose module writes one name into its own namespace by a key. The gap "
         "covers that one name of the module's scope: the guard's own count is told and the guard is followed; "
         "the module's statements are not read and the module's closed form is not written. The call of "
         "`globals` is a dynamic site in the file, so each import of the file whose name is neither the "
         "interpreter's nor a declared library (`fastapi`) is written not known (its gap "
         "pysyn.import_of_module_of_input_not_in_folder): no name resolves to the framework's and no application "
         "fact is made"),
         delta={"set": {"fastapi.route": {"module_closed": None}},
                "file_gaps": [["fastapi.callee_not_told", "app/main.py"]]}),
    # the same write by a COMPUTED key: the half writes the gap on the bindings of the module's WHOLE scope, drops
    # them from the finished document and writes the site of every read through that scope not known
    case("module-namespace-written-by-a-computed-key", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nKEY = \"extra\"\nglobals()[KEY] = 1\n",
         "the plain guarded application whose module writes its own namespace by a key that is a name. What any "
         "name of the module holds is not told, the call that would make the application among them: no "
         "application fact is made, the kinds a call can make are withheld for the file, and the route is owned "
         "by nothing read. THE FINISHED DOCUMENT's TRUE STATE for a gap on the bindings of a whole scope: it holds "
         "no binding of the module's scope, and the sites that named them are not known"),
    # the same, laid out as a package with an initialiser: the half raises a gap on the bindings of the
    # submodule's name in the initialiser's scope (a submodule bound from outside), which no reading here asks
    case("router-in-a-package-with-an-initialiser", "not_established", {"GET /items": O},
         "from fastapi import FastAPI\n\nfrom app.items import router\n\napp = FastAPI()\napp.include_router(router)\n",
         "the router stands in a submodule of a package that has an initialiser, imported by its full name: an "
         "ordinary layout. The Python half writes a gap on the bindings of the submodule's name in the "
         "initialiser's scope; that gap is read at its own extent, no count these makers ask is of that name, "
         "and the facts are those of the case without the initialiser, with one file more",
         more={"app/__init__.py": "",
               "app/items.py": "from fastapi import APIRouter, Depends, HTTPException, Request\n\n"
               "router = APIRouter()\n\n\n" + GUARD +
               "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n"}),
    # ITS TWIN, where the name the gap covers is one a maker follows: the guard is named as its own submodule,
    # the initialiser takes it by a from-import, and another file imports the submodule by its full name. Which
    # object the name holds in the initialiser's scope then turns on the order of the imports
    dict(case("guard-named-as-its-submodule-bound-from-outside", "not_established", {"GET /entries": O}, None,
              "the first rung's layout with the guard's function named as its own submodule (`guard` in "
              "`app/guard.py`), and a third file that imports that submodule by its full name. The Python half "
              "writes a gap on the bindings of the name `guard` in the initialiser's scope, makes no count for "
              "it, and writes the site of the name in the marker not known. The name's reading is not told: the "
              "callee is not followed, the route is not decided on it, and the module's statements are not read",
              more={"app/__init__.py": "from fastapi import Depends, FastAPI\n\nfrom .guard import guard\n\n"
                                       "api = FastAPI()\n\n\n"
                                       "@api.get(\"/entries\")\n"
                                       "def entries(caller: dict = Depends(guard)):\n"
                                       "    return {\"entries\": []}\n",
                    "app/guard.py": "import os\n\nfrom fastapi import HTTPException, Request\n\n"
                                    "CALLER_HEADER = os.environ.get(\"SVC_CALLER_HEADER\")\n\n\n"
                                    "def guard(request: Request):\n    if CALLER_HEADER is None:\n"
                                    "        raise HTTPException(status_code=401)\n"
                                    "    who = request.headers.get(CALLER_HEADER)\n    return {\"sub\": who}\n",
                    "app/other.py": "import app.guard\n"}),
         delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                "module_lists": "unread"},
                        "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread",
                                               "callee_returns_annotated": None, "names_form": "unread",
                                               "callee_uses": "unread", "callee_decorators": None,
                                               "callee_parameter_form": "unread", "body_form": "unread",
                                               "header_name_form": "none", "raise_form": "unread", "raises": None},
                        "fastapi.route": {"module_closed": None}},
                "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    # a guard's body outside the closed lists, and a path or a pair outside the rows' form: each open
    case("guard-subscript-headers", "not_established", {"GET /items": O},
         BASE.replace("not request.headers.get(\"x-key\")", "not request.headers[\"x-key\"]") + ITEMS,
         "the header is read by a subscript, outside the closed list"),
    case("guard-operator", "not_established", {"GET /items": O},
         BASE.replace("    return 1\n", "    return 1 + 1\n") + ITEMS, "an operator in the guard's return"),
    case("guard-attribute-read", "not_established", {"GET /items": O},
         BASE.replace("    return 1\n", "    return request.method\n") + ITEMS, "an attribute read in the guard"),
    case("guard-assert", "not_established", {"GET /items": O},
         BASE.replace("    if not request.headers.get", "    assert request is not None\n    if not request.headers.get")
         + ITEMS, "an assert in the guard"),
    case("path-with-brace", "not_established", {"GET /items/{item_id}": O},
         BASE + ITEMS.replace("\"/items\"", "\"/items/{item_id}\""), "a path with a brace, outside the rows' path form"),
    case("path-reserved", "not_established", {"GET /docs": O},
         BASE + ITEMS.replace("\"/items\"", "\"/docs\""), "one of the four reserved paths"),
    case("pair-registered-twice", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\n" + ITEMS.replace("def items", "def items_again"),
         "one method and path registered twice"),
    case("variable-path-before-guarded-literal", "not_established",
         {"GET /items/{name}": O, "GET /items/special": O},
         BASE + ITEMS.replace("\"/items\"", "\"/items/{name}\"").replace("items(user=Depends(guard))", "item(name: str)")
         + "\n\n" + ITEMS.replace("\"/items\"", "\"/items/special\"").replace("def items", "def special"),
         "an unguarded route with a variable part, registered first, takes the guarded literal path's requests: the "
         "variable route is outside the form, the literal route's own word is withheld (others_form reads "
         "some_outside), and the obligation is not established"),
    case("path-not-literal-with-public-list", "not_established", {"GET None": O},
         BASE.replace("app = FastAPI()", "app = FastAPI()\nBASE_PATH = \"/v1\"") +
         ITEMS.replace("\"/items\"", "BASE_PATH + \"/items\""),
         "a computed path under a declared public list: the membership's key is null and no line reaches it",
         public=[{"method": "GET", "path": "/v1/items"}]),
    # the application reached some other way than by its own name in its own module
    case("registered-through-module-import", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file imports the application's module and registers a route through the module's name: these "
         "makers make no route fact of it, so the surface reads other and the guarded route's word is open",
         more={"app/extra.py": "import app.main\n\n\n"
                               "@app.main.app.get(\"/open\")\nasync def open_():\n    return {}\n"}),
    case("registered-through-module-from-import", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file takes the application's module as a name from its package and registers through it",
         more={"app/__init__.py": "",
               "app/extra.py": "from app import main\n\n\n"
                               "@main.app.get(\"/open\")\nasync def open_():\n    return {}\n"}),
    case("module-attribute-stored-from-another-file", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file takes the application's module as a name from its package and stores on it, binding the "
         "application's name anew from outside. At this tree the Python half writes the stored name's link known "
         "and no gap: nothing of the half's tells the store. The surface reads other all the same, by this "
         "folder's own line: a from-import that takes the application's module",
         more={"app/__init__.py": "", "app/extra.py": "from app import main\n\nmain.app = None\n"}),
    case("application-name-read-in-a-function", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef current():\n    return app\n",
         "a function of the module reads the application's name: a use these makers do not follow. The Python "
         "half finds the name at the module's scope and writes its one link there; the surface reads other by "
         "the read's own binding site, which is no decorator's receiver"),
    case("application-name-bound-again-in-a-function", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef reset():\n    global app\n    app = FastAPI()\n",
         "a function of the module binds the declared application's name again by a global statement: inside the "
         "files read the rule decides, and the application's name bound again reads open"),
    case("registration-call-inside-a-function", "not_established", {"GET /items": O, "None /late": O},
         BASE + ITEMS + "\n\ndef add_late():\n    app.add_api_route(\"/late\", items)\n",
         "a function of the module adds a route by a call of a registration form the line reads, made inside the "
         "function, where the rows' form reads no registration: the route is not read and the application's name "
         "read in a function reads open"),
    case("override-through-name-import", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file imports the application's name and sets an override of the guard on it",
         more={"app/extra.py": "from app.main import app, guard\n\n\nasync def allow():\n    return 1\n\n\n"
                               "app.dependency_overrides[guard] = allow\n"}),
    case("sibling-module-plain-import", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file imports, by a plain import, a module beside the application's and never touches the "
         "application: the surface reads other all the same (the over-careful side: a plain import binds a "
         "package of the input, and these makers do not follow what is reached through it)",
         more={"app/other.py": "VALUE = 1\n", "app/extra.py": "import app.other\n\nLIMIT = app.other.VALUE\n"}),
    case("from-import-of-another-name", "holds", {"GET /items": H}, BASE + ITEMS + "\n\nLIMIT = 10\n",
         "a second file takes another name, neither the application's nor a guard's, from the application's "
         "module: nothing reaches the application or a guard and the route holds",
         more={"app/extra.py": "from app.main import LIMIT\n\nLIMITS = [LIMIT]\n"}),
    case("guard-taken-by-another-file", "not_established", {"GET /items": O}, BASE + ITEMS,
         "a second file takes the guard's name from the application's module and hands it on: the guard's "
         "function may be changed by code these makers do not follow",
         more={"app/extra.py": "from app.main import guard\n\nGUARDS = [guard]\n"}),
    # the Python half tells no name of the module's own scope: nothing is decided
    case("module-with-its-own-lookup-hook", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef __getattr__(name):\n    raise AttributeError(name)\n",
         "the application's module holds its own lookup hook: the Python half writes every link of the module's "
         "scope not known (its gap pysyn.module_getattr), so no name resolves to the framework's: no application "
         "fact, no dependency fact, and the route's owner is not read"),
    case("module-with-a-computed-export-list", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\n__all__ = [n for n in (\"app\",)]\n",
         "the application's module computes its export list: the Python half writes every link of the module's "
         "scope not known (its gap pysyn.dunder_all_computed), as under the lookup hook"),
    # outside the values the cited rows' modules were run at, and inside what the read premise
    # P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0 covers (or, the name, no framework behaviour): each holds
    case("application-named-otherwise", "holds", {"GET /items": H},
         BASE.replace("app = FastAPI()", "service = FastAPI()") + ITEMS.replace("@app.", "@service."),
         "the application is bound to a name other than app, the name both rows' modules use: a name is no "
         "framework behaviour, lifted with no premise"),
    case("path-three-segments", "holds", {"GET /a/b/c": H},
         BASE + ITEMS.replace("\"/items\"", "\"/a/b/c\""),
         "a path of three segments, which the route-form row's module does not hold: the read premise's clause 3 "
         "covers every path of the form"),
    case("guard-status-untried", "holds", {"GET /items": H},
         BASE.replace("status_code=401", "status_code=404") + ITEMS,
         "a status the guard-form row's module does not raise (it raises 401 and 403): the read premise's clause 1 "
         "covers every status from 400 to 499"),
    case("guard-detail-untried", "holds", {"GET /items": H},
         BASE.replace("detail=\"no key\"", "detail=\"missing\"") + ITEMS,
         "a detail text the guard-form row's module does not raise: the read premise's clause 1 covers every text"),
    case("guard-header-untried", "not_established", {"GET /items": O},
         BASE.replace("\"x-key\"", "\"x-token\"") + ITEMS,
         "a header name the guard-form row's module does not read (it reads x-key and x-role)"),
    # outside the written form the cited rows' statements give, in one detail each
    case("guard-returns-annotated", "not_established", {"GET /items": O},
         BASE.replace("async def guard(request: Request):", "async def guard(request: Request) -> int:") + ITEMS,
         "the guard is written with an annotation of what it returns: the rows' form gives a guard none"),
    case("depends-alias", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("import Depends, FastAPI", "import Depends as D, FastAPI").replace("Depends(guard)", "D(guard)"),
         "Depends is imported under another name: the rows' form gives one call of the name Depends"),
    case("depends-dotted", "not_established", {"GET /items": O},
         "import fastapi\n" + (BASE + ITEMS).replace("Depends(guard)", "fastapi.Depends(guard)"),
         "Depends is written through a plain import of the package"),
    case("request-from-starlette", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("from fastapi import Depends, FastAPI, HTTPException, Request\n",
                                "from fastapi import Depends, FastAPI, HTTPException\nfrom starlette.requests import Request\n"),
         "Request is imported from the router library: the rows' form imports the four names from the package fastapi"),
    case("error-from-submodule", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("from fastapi import Depends, FastAPI, HTTPException, Request\n",
                                "from fastapi import Depends, FastAPI, Request\nfrom fastapi.exceptions import HTTPException\n"),
         "HTTPException is imported from a submodule of the package"),
    case("application-alias", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("import Depends, FastAPI, ", "import Depends, FastAPI as Api, ").replace("app = FastAPI()", "app = Api()"),
         "FastAPI is imported under another name"),
    case("registration-under-if", "not_established", {"GET /items": O},
         BASE + "if True:\n    @app.get(\"/items\")\n    async def items(user=Depends(guard)):\n        return {}\n",
         "the registration's def stands under an if of the module: the rows' form makes it at the module's top level"),
    case("guard-under-if", "not_established", {"GET /items": O},
         IMPORTS + "if True:\n" + "".join("    " + x + "\n" for x in GUARD.rstrip("\n").split("\n")) + "\n\n" + ITEMS,
         "the guard's def stands under an if of the module"),
    case("guard-header-other-case", "not_established", {"GET /items": O},
         BASE.replace("\"x-key\"", "\"X-Key\"") + ITEMS,
         "the tried header's name in another spelling of case: compared letter for letter, it reads untried"),
    case("path-slash-added", "not_established", {"GET /items/": O},
         BASE + ITEMS.replace("\"/items\"", "\"/items/\""),
         "a path with a slash added: an empty last segment is not of the path form"),
    case("two-handlers-one-name", "not_established", {"GET /items": O, "GET /other": O},
         BASE + ITEMS + "\n\n" "@app.get(\"/other\")\nasync def items(user=Depends(guard)):\n    return {}\n",
         "two handlers of one name: the read of the release holds only where no function shares a name"),
    case("function-defined-twice", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef helper():\n    return 1\n\n\ndef helper():\n    return 2\n",
         "a function nothing uses is defined twice: a name a def binds is bound again"),
    case("function-takes-imported-name", "not_established", {"GET /items": O},
         "import json\n" + BASE + ITEMS + "\n\ndef json():\n    return 1\n",
         "a function takes the name of an import of the module"),
    case("guard-attribute-set-by-handler", "not_established", {"GET /items": O},
         BASE + ITEMS.replace("    return {}\n", "    guard.__defaults__ = ()\n    return {}\n"),
         "a handler sets an attribute of the guard's function: the guard's name is used otherwise than in Depends"),
    case("guard-attribute-set-in-module", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nguard.checked = True\n", "the module sets an attribute of the guard's function"),
    case("guard-aliased", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nalias = guard\n", "the guard's function is bound to another name"),
    case("error-name-assigned", "not_established", {"GET /items": O},
         BASE.replace("app = FastAPI()", "HTTPException = ValueError\n\napp = FastAPI()") + ITEMS,
         "the module binds the error's imported name again: the guard's raise is no error of the list"),
    case("handler-rebinds-error-name", "not_established", {"GET /items": O},
         BASE + ITEMS.replace("    return {}\n", "    global HTTPException\n    HTTPException = ValueError\n    return {}\n"),
         "a handler's body rebinds the error's name by a global statement: what a guard raises at a later call "
         "is no longer what its text says"),
    case("override-in-module", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nasync def allow():\n    return \"x\"\n\n\napp.dependency_overrides[guard] = allow\n",
         "the module writes the application's table of overrides: a use of its name that is no registration"),
    case("error-handler-on-application", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\n" "@app.exception_handler(HTTPException)\nasync def on_error(request, exc):\n"
         "    return None\n", "a handler of errors is set on the application: what a raise sends is no longer the row's"),
    case("import-under-if", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("from fastapi import Depends, FastAPI, HTTPException, Request\n",
                                "from fastapi import Depends, FastAPI, Request\n\nif True:\n    from fastapi import HTTPException\n"),
         "the import of HTTPException stands under an if of the module: the rows' form imports the four names, and "
         "an import under a test may import nothing"),
    case("import-under-try", "not_established", {"GET /items": O},
         (BASE + ITEMS).replace("from fastapi import Depends, FastAPI, HTTPException, Request\n",
                                "from fastapi import Depends, FastAPI, Request\n\ntry:\n    from fastapi import HTTPException\n"
                                "except ImportError:\n    pass\n"),
         "the import of HTTPException stands under a try of the module"),
    case("name-deleted-at-foot", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndel HTTPException\n",
         "the module deletes the error's name at its foot: a del is one more binding of the name, which then "
         "resolves to nothing of the framework's when a guard's body runs"),
    case("four-guards", "holds", {"GET /items": H},
         BASE + ITEMS.replace("items(user=Depends(guard))",
                              "items(a=Depends(guard), b=Depends(guard), c=Depends(guard), d=Depends(guard))"),
         "four parameters, each a guard, more than the guard-form row's module holds: the read premise's clause 4 "
         "covers every count"),
    # THREE APPLICATIONS THAT ARE NO TRIED APPLICATION: each differs from every tried module at once in its
    # application's name, its path, its method, its guard's status and its count of guards
    case("untried-application-holds", "holds", {"PATCH /reports/daily/summary": H},
         BASE.replace("app = FastAPI()", "service = FastAPI()").replace("status_code=401", "status_code=429")
         .replace("detail=\"no key\"", "detail=\"slow down\"")
         + "@service.patch(\"/reports/daily/summary\")\n"
           "async def summary(a=Depends(guard), b=Depends(guard), c=Depends(guard), d=Depends(guard)):\n"
           "    return {}\n",
         "no tried application: another name, a path of three segments, patch, status 429 and its own detail, "
         "four guards; every value inside what the read premise covers: holds"),
    case("untried-application-fails", "disproven", {"DELETE /accounts/close/now/today": F},
         IMPORTS.replace("app = FastAPI()", "api = FastAPI()")
         + "@api.delete(\"/accounts/close/now/today\")\nasync def close():\n    return {}\n",
         "no tried application: another name, a path of four segments, delete, and no guard: disproven"),
    case("untried-application-open", "not_established", {"PUT /x/y/z/w/v": O},
         BASE.replace("app = FastAPI()", "gateway = FastAPI()").replace("status_code=401", "status_code=500")
         + "@gateway.put(\"/x/y/z/w/v\")\nasync def put_v(a=Depends(guard), b=Depends(guard)):\n    return {}\n",
         "no tried application: another name, a path of five segments, put, two guards, and a status of 500, "
         "outside what the read premise covers: the guard's values read untried and the route reads open"),
    case("guard-second-tried-values", "holds", {"GET /items": H},
         BASE.replace("status_code=401", "status_code=403").replace("\"no key\"", "\"no role\"").replace(
             "\"x-key\"", "\"x-role\"") + ITEMS,
         "the other tried status, detail text and header name: inside the tried values"),
    # a guard that hands its request to a module-level list: the list bound at the module's top level, and not
    case("guard-list-written-only", "holds", {"GET /items": H},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(request)\n"
         "    if not request.headers.get(\"x-key\"):\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n" + ITEMS,
         "the guard appends its request to a list the module's top level bound empty, and nothing reads the list"),
    case("guard-list-written-only-function-reads-its-parameter", "holds", {"GET /items": H},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(request)\n"
         "    if not request.headers.get(\"x-key\"):\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n"
         "@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {\"user\": user}\n",
         "the same, and the registration's function reads its own parameter in its body: a name no maker "
         "follows. The facts are those of the case above"),
    case("guard-list-bound-under-if", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nif True:\n    SEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(request)\n"
         "    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n" + ITEMS,
         "the list the guard appends to is assigned under an if of the module: the rows' form has it bound at the "
         "module's top level"),
    case("handler-reads-a-list-of-texts", "holds", {"GET /items": H},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(\"guard\")\n"
         "    if not request.headers.get(\"x-key\"):\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n"
         "@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n    count = len(SEEN)\n"
         "    return {\"count\": count}\n",
         "the guard appends a text to a top-level list and the handler reads the list: only a list a guard hands "
         "its REQUEST to is asked to be read by nothing; no line of the releases reaches a list of texts"),
    case("guard-list-annotated-assignment", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN: list = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(\"guard\")\n"
         "    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n" + ITEMS,
         "the list the guard appends to is bound by an annotated assignment: the form asks a plain assignment of "
         "an empty list display"),
    case("guard-list-dunder-name", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\n__seen__ = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    __seen__.append(\"guard\")\n"
         "    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n" + ITEMS,
         "the list the guard appends to has a name that begins and ends with two underscores: such a name is "
         "the module's own or the interpreter's, and the rows' form admits no list under one"),
    case("guard-returns-its-list", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(\"guard\")\n"
         "    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return SEEN\n\n\n" + ITEMS,
         "the guard returns the list it appends to: a guard of the form returns a literal, so the list is "
         "handed to nothing"),
    # a guard that hands its request to a module-level list, and a handler that reads the list back
    case("guard-list-read-back", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException, Request\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "async def guard(request: Request):\n    SEEN.append(request)\n"
         "    if request.headers.get(\"x-key\") is None:\n"
         "        raise HTTPException(status_code=401, detail=\"no key\")\n    return 1\n\n\n"
         "@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n    last = SEEN[-1]\n"
         "    return {\"path\": last.url.path}\n",
         "the guard appends its request to a module-level list and the handler reads the list back, so the handler "
         "holds a request: the list is not written only, the guard's body is outside list G, and the route is open"),
    # a nested definition: what the interpreter evaluates in the ENCLOSING scope (a nested def's or lambda's default
    # values, a class's keywords) is counted there: a yield makes the enclosing function a generator, an assignment
    # expression binds a name of the enclosing scope
    case("guard-nested-def-default-yield", STOP, {},
         BASE.replace("    return 1\n", "    def inner(x=(yield)):\n        return x\n    return 1\n", 1) + ITEMS,
         "a def nested in the guard whose default holds a yield: the async guard is a generator function, and "
         "its return of a value is refused by the code stage, so the facts word stops and no document is written"),
    case("guard-nested-def-default-binds", "not_established", {"GET /items": O},
         BASE.replace("    return 1\n", "    def inner(x=(seen := 1)):\n        return x\n    return 1\n", 1) + ITEMS,
         "a def nested in the guard whose default binds a name by an assignment expression: a nested def is no "
         "statement of list G"),
    case("handler-nested-def-default-yield", STOP, {},
         BASE + ITEMS.replace("    return {}\n", "    def inner(x=(yield)):\n        return x\n    return {}\n"),
         "a def nested in the registration's function whose default holds a yield: the yield stands in the "
         "function's own scope, so the async function is a generator function, and its return of a value is "
         "refused by the code stage, so the facts word stops and no document is written"),
    case("handler-nested-def-default-binds", "holds", {"GET /items": H},
         BASE + ITEMS.replace("    return {}\n", "    def inner(x=(user := None)):\n        return x\n    return {}\n"),
         "a def nested in the registration's function whose default binds the function's own parameter again by "
         "an assignment expression: a local of the function; the form reads nothing of a registration's body but "
         "that it is no generator, so the route's word stands"),
    case("module-def-default-binds-application", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef helper(x=(app := FastAPI())):\n    return x\n",
         "a top-level def's default binds the application's name again by an assignment expression: the "
         "binding stands at the module's scope, so the application's name is bound twice"),
    case("module-def-default-binds-guard", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\ndef helper(x=(guard := None)):\n    return x\n",
         "a top-level def's default binds the guard's name again by an assignment expression: the binding "
         "stands at the module's scope, so the guard's name is bound twice"),
    case("module-lambda-default-binds-guard", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nhelper = lambda x=(guard := None): x\n",
         "a top-level lambda's default binds the guard's name again by an assignment expression: the binding "
         "stands at the module's scope"),
    case("module-class-keyword-binds-guard", "not_established", {"GET /items": O},
         BASE + ITEMS + "\n\nclass Thing(metaclass=(guard := type)):\n    pass\n",
         "a top-level class's keyword binds the guard's name again by an assignment expression: the binding "
         "stands at the module's scope"),
    # THE WIDTH's FORM: the rows' statements say what the application MAY hold and nothing else: one module, and in
    # its top level the from-import of the four names, the application's binding, an empty list bound to a name,
    # a guard's def and a registration's def. Two operands of the application tell it; NO LINE OF THE RULE SET
    # ASKS THEM while the test of the tree stands, so each row below reads on its routes what it read before, and
    # is marked outside the form
    case("module-holds-another-def", "holds", {"GET /items": H},
         BASE + ITEMS + "\n\ndef helper():\n    return 1\n",
         "a top-level def that is neither a guard nor a registration: outside the module's closed form"),
    case("module-holds-a-spare-async-def", "holds", {"GET /items": H},
         BASE + ITEMS + "\n\nasync def spare():\n    return 1\n",
         "a top-level async def with no decorator that no Depends takes: no guard and no registration: outside "
         "the module's closed form"),
    case("module-holds-a-class", "holds", {"GET /items": H},
         BASE + ITEMS + "\n\nclass Thing:\n    pass\n",
         "a top-level class: outside the module's closed form"),
    case("module-holds-another-assignment", "holds", {"GET /items": H},
         BASE + ITEMS + "\n\nLIMIT = 10\n",
         "a top-level assignment that binds neither the application nor an empty list: outside the module's "
         "closed form"),
    case("module-holds-a-main-block", "holds", {"GET /items": H},
         BASE + ITEMS + "\n\nif __name__ == \"__main__\":\n    pass\n",
         "a top-level if on the module's name: outside the module's closed form"),
    case("module-holds-a-docstring", "holds", {"GET /items": H},
         "\"\"\"A made-up application.\"\"\"\n" + BASE + ITEMS,
         "a top-level expression statement, a text: outside the module's closed form"),
    case("module-imports-another-package", "holds", {"GET /items": H},
         "import json\n" + BASE + ITEMS,
         "a top-level import of a package that is not the framework's: outside the module's closed form"),
    case("module-imports-a-fifth-name", "holds", {"GET /items": H},
         BASE.replace("import Depends, FastAPI, HTTPException, Request",
                      "import Depends, FastAPI, HTTPException, Request, status") + ITEMS,
         "the from-import takes a fifth name of the framework's: outside the module's closed form"),
    # every name a listed statement binds is bound once in the module's scope, and an import binds each name under
    # the name imported; the control of the two is plain-unguarded-empty, the same module with neither change
    case("module-imports-a-name-under-another", "disproven", {"GET /items": F},
         IMPORTS.replace("HTTPException, Request", "HTTPException, Request as Req")
         + "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "one of the four names imported under another name, nothing else changed: the import binds a name that "
         "is not the name imported: outside the module's closed form"),
    case("module-binds-a-list-to-an-imported-name", "disproven", {"GET /items": F},
         IMPORTS.replace("app = FastAPI()", "Request = []\n\napp = FastAPI()")
         + "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "an empty list bound to a name the import binds: the name is bound twice in the module's scope: outside "
         "the module's closed form"),
    # THE WIDTH WORD IS THE READ ROWS' LETTER. Their form: the module imports the name FastAPI and, where it holds
    # a guard, the names Depends, HTTPException and Request; and the form of the row that says a registration decides
    # alone names no list at the module's top level. So `inside` asks besides: exactly FastAPI imported where the
    # module holds no guard and exactly the four where it holds one (`other_import` else), and no empty list at
    # the top level (`top_level_list` else).
    case("plain-unguarded-fastapi-alone", "disproven", {"GET /items": F},
         "from fastapi import FastAPI\n\napp = FastAPI()\n\n\n"
         "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "an unguarded registration in a module that imports FastAPI alone and holds nothing else: of the "
         "module's closed form"),
    case("two-registrations-one-with-a-query-parameter", "disproven", {"GET /a": F, "GET /b": O},
         "from fastapi import FastAPI\n\napp = FastAPI()\n\n\n"
         "@app.get(\"/a\")\nasync def a():\n    return {}\n\n\n"
         "@app.get(\"/b\")\nasync def b(q: str = \"x\"):\n    return {}\n",
         "a module with no guard that imports FastAPI alone and holds two registrations, one with no parameter "
         "and one with a parameter that is no guard: the first reads fails and the second open; the module "
         "is of the closed form, so a port line answers the first, and no line decides the second"),
    case("two-unguarded-registrations", "disproven", {"GET /a": F, "GET /b": F},
         "from fastapi import FastAPI\n\napp = FastAPI()\n\n\n"
         "@app.get(\"/a\")\nasync def a():\n    return {}\n\n\n"
         "@app.get(\"/b\")\nasync def b():\n    return {}\n",
         "the control of the row above: two registrations, both of the rows' registration form, in a module of "
         "the closed form"),
    case("registration-depends-on-no-function", "not_established", {"GET /items": H, "GET /b": O},
         BASE + ITEMS + "\n\n" "@app.get(\"/b\")\nasync def b(user=Depends(len)):\n    return {}\n",
         "a second registration whose parameter's default is a call of Depends on a name no function of the "
         "input bears: that registration's form is not read: its route reads outside the rows' form, and as the "
         "evaluator stands the routes' row of the case is not run"),
    case("application-of-the-form-with-no-registration", "not_established", {},
         "from fastapi import FastAPI\n\napp = FastAPI()\n",
         "an application written as the rows' in a module of the form that holds no registration: the rows' "
         "form has registrations, one or more: the application's own fact reads other_registration"),
    case("guard-module-imports-three-names", "not_established", {"GET /items": O},
         "from fastapi import Depends, FastAPI, HTTPException\n\napp = FastAPI()\n\n\n"
         "async def guard():\n    raise HTTPException(status_code=403, detail=\"closed\")\n\n\n" + ITEMS,
         "a module that holds a guard and imports three of the four names: the rows' form has the four where a "
         "guard is held: of the closed form by its statements, each name of its import one the names table admits; and the guard's body is one raise, outside the "
         "list"),
    case("module-holds-a-list-and-no-guard", "disproven", {"GET /items": F},
         "from fastapi import FastAPI\n\nSEEN = []\n\napp = FastAPI()\n\n\n"
         "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "an unguarded registration in a module that binds an empty list at its top level: the row that says a "
         "registration decides alone names no list in its form, and the closed form admits the list"),
    case("input-holds-a-second-file", "holds", {"GET /items": H}, BASE + ITEMS,
         "a second Python file that takes nothing of the application and that nothing imports: the input's "
         "Python files number two: outside the module's closed form (more_files)",
         more={"app/other.py": "VALUE = 1\n"}),
    # a guard of the rung's list that refuses only where the process's own setting is unset
    case("guard-raises-on-setting-only", "not_established", {"GET /entries": O}, None,
         "the rung's written form, but the guard's one raise tests a module-level name bound to the "
         "environment's read and no raise tests what the request carries: raise_form reads raises_setting_only "
         "and the route's word is open",
         more={"app/__init__.py": "from fastapi import Depends, FastAPI\n\nfrom .guards import caller_of\n\n"
                                  "api = FastAPI()\n\n\n"
                                  "@api.get(\"/entries\")\n"
                                  "def entries(caller: dict = Depends(caller_of)):\n"
                                  "    return {\"entries\": []}\n",
               "app/guards.py": "import os\n\nfrom fastapi import HTTPException, Request\n\n"
                                "CALLER_HEADER = os.environ.get(\"SVC_CALLER_HEADER\")\n\n\n"
                                "def caller_of(request: Request):\n    if CALLER_HEADER is None:\n"
                                "        raise HTTPException(status_code=401)\n"
                                "    who = request.headers.get(CALLER_HEADER)\n    return {\"sub\": who}\n"}),
]

CASES += [
    handed("handed-application-link-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the plain guarded case's own facts with one changed: the link of the application's name at its "
           "module's scope is not known, and every binding site is left known. The Python half's resolver writes "
           "a binding site not known where it meets a link not known, so no source makes these facts today: the "
           "case is of handed facts. It tries the surface word's own line: the surface reads unread, never "
           "registrations_only beside a link it was not told; the route's form is then outside the rows' and the "
           "route is open",
           changes=[{"not_known": {"kind": "pysyn.import_link", "where": {"name": "app"},
                                   "where_names": {"scope": {"kind": "syn.scope", "where": {
                                       "path": "app/main.py", "scope_kind": "module"}}},
                                   "reason": "unsupported"}}],
           switch={"link_not_known": ["app/main.py", "app"]}),
    handed("handed-application-link-named-by-a-gap", "plain-guarded-one", "not_established", {"GET /items": O},
           "the plain guarded case's own facts with one changed: the link of the application's name at its "
           "module's scope stays known, one text of it is withheld, and a gap of a field names it. No source "
           "makes these facts today (a name bound by an assignment has no such text). It tries the second half "
           "of the surface word's line: a link a gap names is not read as told, and the surface reads unread",
           changes=[{"field_withheld": {"kind": "pysyn.import_link", "where": {"name": "app"},
                                        "where_names": {"scope": {"kind": "syn.scope", "where": {
                                            "path": "app/main.py", "scope_kind": "module"}}},
                                        "field": "qualified", "construct": "pysyn.value_over_bound",
                                        "gap_reason": "unsupported", "cap": "value.string_bytes"}}],
           switch={"link_not_known": ["app/main.py", "app"]}),
    handed("handed-import-binding-not-known", "plain-guarded-one", "not_established", {},
           "the plain guarded case's own facts with one changed: the binding of one name of the module's from-import is not known. As the makers stood they counted the statement's other names and read the module's statements as the closed list. "
           "No source makes this fact alone not known today. A maker that gathers a node's children must not "
           "pass one over and read the short list as whole: the file is read as a file the Python half did not "
           "tell, every kind of this folder is withheld for it under a gap, and nothing is decided",
           changes=[{"not_known": {"kind": "syn.binding", "where": {"path": "app/main.py", "name": "Request"},
                                   "reason": "unsupported"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-statement-of-an-if-not-known", "plain-guarded-one", "not_established", {},
           "the plain guarded case's own facts with one changed: the one statement of the guard's `if` is not known. As the makers stood they read the body outside the list, a word where nothing was told. "
           "No source makes this fact alone not known today. A maker that gathers a node's children must not "
           "pass one over and read the short list as whole: the file is read as a file the Python half did not "
           "tell, every kind of this folder is withheld for it under a gap, and nothing is decided",
           changes=[{"not_known": {"kind": "syn.statement", "where": {"path": "app/main.py", "statement_class": "Raise"},
                                   "reason": "unsupported"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-assignment-target-not-known", "plain-guarded-one", "not_established", {},
           "the plain guarded case's own facts with one changed: the node under the application's assignment at the role of its targets is not known. As the makers stood they read the application as bound to no one name and its module's statements as other. "
           "No source makes this fact alone not known today. A maker that gathers a node's children must not "
           "pass one over and read the short list as whole: the file is read as a file the Python half did not "
           "tell, every kind of this folder is withheld for it under a gap, and nothing is decided",
           changes=[{"not_known": {"kind": "syn.enclosure", "where": {"path": "app/main.py", "role": "targets"},
                                   "reason": "unsupported"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-call-argument-not-known", "plain-guarded-one", "not_established", {},
           "the plain guarded case's own facts with one changed: the one argument of the registration's call of Depends is not known. As the makers stood they read the call as taking no guard and the module's statements as other. "
           "No source makes this fact alone not known today. A maker that gathers a node's children must not "
           "pass one over and read the short list as whole: the file is read as a file the Python half did not "
           "tell, every kind of this folder is withheld for it under a gap, and nothing is decided",
           changes=[{"not_known": {"kind": "syn.call_argument", "where": {},
                                   "where_names": {"call": {"kind": "syn.call", "where": {
                                       "path": "app/main.py", "line": 13}}},
                                   "reason": "unsupported"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-import-statement-not-known", "plain-guarded-one", "not_established", {},
           "the plain guarded case's own facts with one changed: the Python half's fact of the module's "
           "from-import of one name is not known. No source makes this fact alone not known today. An import "
           "statement's own fact is of the file's structure: the file is read as a file not told, every kind of "
           "this folder is withheld for it under a gap, and nothing is decided. As the makers stood they read "
           "the module's statements and imports as other and the width as other_statement",
           changes=[{"not_known": {"kind": "syn.import", "where": {"path": "app/main.py", "imported": "Request"},
                                   "reason": "unsupported"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-raised-name-site-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the binding site of the name the guard's body raises is not known. " + NOT_TOLD +
           "the guard's body is not read (body_form, raise_form and names_form read unread, one gap at the "
           "dependency's fact names body_form). And the name is the callee of a call: what that call makes is not "
           "told, so the kinds a call can make are withheld for the file. As the makers stood the body read "
           "outside_list and its raise raises_outside_form",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "HTTPException"}, "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread", "module_lists": "unread"}, "fastapi.dependency": {"callee_uses": "unread", "body_form": "unread", "raise_form": "unread", "header_name_form": "none", "names_form": "unread", "guard_form": "outside_form", "error_values": "unread", "header_values": "unread"}, "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread", "route_form": "outside_form"}},
                  "file_gaps": [["fastapi.callee_not_told", "app/main.py"]],
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-annotation-site-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the binding site of the name that annotates the guard's parameter is not known. " + NOT_TOLD +
           "whether the parameter is the request is not told, so callee_parameter_form reads unread and the "
           "body, which is read through that parameter, is not read. As the makers stood the parameter's form "
           "read other and the body outside_list",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "Request"}, "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread", "module_lists": "unread"}, "fastapi.dependency": {"callee_parameter_form": "unread", "callee_uses": "unread", "body_form": "unread", "raise_form": "unread", "header_name_form": "none", "names_form": "unread", "guard_form": "outside_form", "error_values": "unread", "header_values": "unread"}, "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread", "route_form": "outside_form"}},
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-guard-name-site-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the binding site of the guard's name, where the registration's default hands it to the marker, is "
           "not known. " + NOT_TOLD + "the callee is null under its gap and every word read from it is the "
           "not-read word; the gap says a name is not told. As the makers stood the operands were these and the "
           "gap said the callee is not one def or class",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "guard"}, "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread", "module_lists": "unread"}, "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread", "callee_returns_annotated": None, "names_form": "unread", "callee_uses": "unread", "callee_decorators": None, "callee_parameter_form": "unread", "body_form": "unread", "header_name_form": "none", "guard_form": "outside_form", "raise_form": "unread", "error_values": "unread", "header_values": "unread", "raises": None}, "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread", "route_form": "outside_form"}},
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-guard-name-count-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the count of the bindings of the guard's name in the module's scope is not known. " + NOT_TOLD +
           "whether a name is bound once is not told, so the module's statements are not read and the "
           "module's closed form is not written. As the makers stood a count not known read as not once: the module's "
           "statements and imports read other and the width other_statement. The callee is not followed, and "
           "its gap says a name is not told; as the makers stood it said the callee is not one def or class",
           changes=[{"not_known": {"kind": "syn.binding_count", "where": {"name": "guard"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread", "function_names": "unread"},
                          "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread", "callee_returns_annotated": None, "names_form": "unread", "callee_uses": "unread", "callee_decorators": None, "callee_parameter_form": "unread", "body_form": "unread", "header_name_form": "none", "guard_form": "outside_form", "raise_form": "unread", "error_values": "unread", "header_values": "unread", "raises": None}, "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread", "route_form": "outside_form"}},
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-application-callee-site-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the binding site of the name the application's assignment calls is not known: whether that call "
           "makes an application is not told. " + NOT_CALLEE + "As the makers stood the application's fact and "
           "its width fact were gone with no gap: an application the input holds, absent in silence",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "FastAPI"}, "reason": "unsupported"}}],
           switch=None,
           delta={"drop": ["fastapi.application"],
                  "set": {"fastapi.dependency": {"callee_uses": "unread", "guard_form": "outside_form"},
                          "fastapi.route": {"owner_form": "unread", "owner_kind": None, "owner": None,
                                            "pair_form": "unread", "others_form": "unread",
                                            "tried_values": "unread", "guards_form": "outside_form", "route_form": "outside_form"}},
                  "file_gaps": [["fastapi.callee_not_told", "app/main.py"]]}),
    handed("handed-marker-callee-site-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the binding site of the name a registration's default calls is not known: whether that call is the "
           "marker is not told. " + NOT_CALLEE + "The registration's own words on its parameters and guards read "
           "unread. As the makers stood the dependency's fact was gone with no gap and the route said its "
           "parameters were other and that it named no guard",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "Depends"}, "reason": "unsupported"}}],
           switch=None,
           delta={"drop": ["fastapi.dependency"],
                  "set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread", "module_lists": "unread"},
                          "fastapi.route": {"guard_values": "unread", "tried_values": "unread",
                                            "method_values": "unread", "parameter_form": "unread", "guards_form": "unread",
                                            "guards_raise": "unread", "route_form": "outside_form"}},
                  "file_gaps": [["fastapi.callee_not_told", "app/main.py"]]}),
    handed("handed-router-callee-site-not-known", "guard-on-router-none-on-route", "not_established",
           {"GET /items": O},
           "the binding site of the name a router's assignment calls is not known: whether that call makes a "
           "router is not told. " + NOT_CALLEE + "The dependency the router's own list holds is not seen "
           "either. As the makers stood the router's fact and that dependency's were gone with no gap",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "APIRouter"}, "reason": "unsupported"}}],
           switch=None,
           delta={"drop": ["fastapi.router", "fastapi.dependency"],
                  "set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread", "module_lists": "unread"},
                          "fastapi.route": {"owner_form": "unread", "owner_kind": None, "owner": None,
                                            "pair_form": "unread", "others_form": "unread"},
                          "fastapi.include": {"child_form": "unread", "child": None}},
                  "file_gaps": [["fastapi.callee_not_told", "app/main.py"]]}),
    handed("handed-second-file-not-told", "from-import-of-another-name", "not_established", {"GET /items": O},
           "a second file takes another name from the application's module; one statement of that second file "
           "is not known, so the second file is a file not told and its imports and uses are out of view. No "
           "source makes this fact alone not known today. A reading over the whole input (which names a file "
           "takes from the application's module; where a guard's name is used) answers not told while any file "
           "is not told: the guard's callee_uses reads unread, never depends_only. As the makers stood it read "
           "depends_only",
           changes=[{"not_known": {"kind": "syn.statement",
                                   "where": {"path": "app/extra.py", "statement_class": "Assign"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta=SECOND_FILE_NOT_TOLD),
    handed("handed-followed-name-count-not-known", "guard-raises-on-setting-only", "not_established",
           {"GET /entries": O},
           "the guard's body reads a header by a name of the module's top level; the count of that name's "
           "bindings is not known. " + NOT_TOLD + "the body's reading follows the name outside the guard's own "
           "lines and is not told whether it is bound once: the body is not read, and the statements after it "
           "are not called outside the list on its account. As the makers stood the body read outside_list",
           changes=[{"not_known": {"kind": "syn.binding_count", "where": {"name": "CALLER_HEADER"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.dependency": {"names_form": "unread", "body_form": "unread", "header_name_form": "none", "raise_form": "unread"}},
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-followed-name-callee-not-known", "guard-raises-on-setting-only", "not_established",
           {"GET /entries": O},
           "the guard's body reads a header by a name of the module's top level, assigned the value of a call; "
           "the binding site of that call's callee is not known. " + NOT_TOLD + "what the name holds is not "
           "told, so the body is not read; and the call is one whose callee is not told, so the kinds a call can "
           "make are withheld for its file. As the makers stood the body read outside_list",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/guards.py", "name": "os"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread"},
                          "fastapi.dependency": {"callee_uses": "unread", "names_form": "unread", "body_form": "unread", "header_name_form": "none", "raise_form": "unread"},
                          "fastapi.route": {"route_form": "outside_form"}},
                  "file_gaps": [["fastapi.callee_not_told", "app/guards.py"]],
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-endpoint-name-site-not-known", "route-by-method-call", "not_established", {"GET /items": O},
           "a route added by a call names its endpoint by a name; that name's binding site is not known. "
           + NOT_TOLD + "the route's handler is null under its gap, which says a name is not told, and its "
           "words read unread; and the handler's parameters are not seen, so the dependency kind is withheld for "
           "the file. As the makers stood the handler's gap said the endpoint names no one def, and before that "
           "the dependency's fact was gone with no gap",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "items"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"drop": ["fastapi.dependency"],
                  "set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                  "module_lists": "unread"},
                          "fastapi.route": {"count_values": "unread", "guard_values": "unread", "handler_form": "unread", "handler": None, "handler_decorators": None, "handler_returns_annotated": None, "handler_generator": None, "handler_return": "unread", "parameters": None, "parameter_form": "unread", "guards_form": "unread", "guards_raise": "unread"}},
                  "file_gaps": [["fastapi.dependencies_unseen", "app/main.py"]],
                  "gap_constructs": [["fastapi.route", "handler", "fastapi.name_not_told"]]}),
    handed("handed-endpoint-name-count-not-known", "route-by-method-call", "not_established", {"GET /items": O},
           "a route added by a call names its endpoint by a name; the count of that name's bindings is not "
           "known. " + NOT_TOLD + "as in the row of the name's site: the handler is not read and the dependency "
           "kind is withheld for the file. The handler's gap says a name is not told; as the makers stood it "
           "said the endpoint names no one def",
           changes=[{"not_known": {"kind": "syn.binding_count", "where": {"name": "items"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"drop": ["fastapi.dependency"],
                  "set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread", "function_names": "unread"},
                          "fastapi.route": {"count_values": "unread", "guard_values": "unread", "handler_form": "unread", "handler": None, "handler_decorators": None, "handler_returns_annotated": None, "handler_generator": None, "handler_return": "unread", "parameters": None, "parameter_form": "unread", "guards_form": "unread", "guards_raise": "unread"}},
                  "file_gaps": [["fastapi.dependencies_unseen", "app/main.py"]],
                  "gap_constructs": [["fastapi.route", "handler", "fastapi.name_not_told"]]}),
    handed("handed-imported-guard-count-not-known", "guard-raises-on-setting-only", "not_established",
           {"GET /entries": O},
           "the guard is a def of another module of the input, taken by a from-import; the count of its name's "
           "bindings in THAT module's scope is not known. " + NOT_TOLD + "whether the name is bound once there "
           "is not told, so the callee is not followed: it is null under the gap of a name not told and every "
           "word read from it is the not-read word. As the makers stood the gap said the callee is not one def "
           "or class",
           changes=[{"not_known": {"kind": "syn.binding_count", "where": {"name": "caller_of"},
                                   "where_names": {"scope": {"kind": "syn.scope",
                                                             "where": {"path": "app/guards.py",
                                                                       "scope_kind": "module"}}},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread",
                                                 "callee_returns_annotated": None, "names_form": "unread",
                                                 "callee_uses": "unread", "callee_decorators": None,
                                                 "callee_parameter_form": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "raise_form": "unread",
                                                 "raises": None}},
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-guard-name-count-named-by-a-gap", "plain-guarded-one", "not_established", {"GET /items": O},
           "the count of the bindings of the guard's name is known and reads 1, and a gap of the Python half "
           "names that count's fact (one of its operands is withheld). " + NOT_TOLD + "a count a gap names is "
           "not told, whatever it reads: the row is the row of that count not known, operand for operand. As "
           "the makers stood they read the count, followed the name and wrote words of place",
           changes=[{"field_withheld": {"kind": "syn.binding_count", "where": {"name": "guard"},
                                        "field": "in_conditional", "construct": "pysyn.file_path_form",
                                        "gap_reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread", "function_names": "unread"},
                          "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread",
                                                 "callee_returns_annotated": None, "names_form": "unread",
                                                 "callee_uses": "unread", "callee_decorators": None,
                                                 "callee_parameter_form": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "guard_form": "outside_form",
                                                 "raise_form": "unread", "error_values": "unread",
                                                 "header_values": "unread", "raises": None},
                          "fastapi.route": {"guard_values": "unread", "tried_values": "unread",
                                            "guards_form": "outside_form",
                                            "guards_raise": "unread", "route_form": "outside_form"}},
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-application-name-count-not-known", "plain-guarded-one", "not_established", {"GET /items": O},
           "the count of the bindings of the application's own name in the module's scope is not known. "
           + NOT_TOLD + "the application's count is null under the gap of a name not told; no route finds an "
           "application bound once, so the route's owner is null under its own gap and the module's closed form "
           "is not written. As the makers stood the count's gap said the Python half gives no count",
           changes=[{"not_known": {"kind": "syn.binding_count", "where": {"name": "app"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                  "module_lists": "unread"},
                          "fastapi.route": {"owner_form": "unread", "owner_kind": None, "owner": None,
                                            "pair_form": "unread", "others_form": "unread",
                                            "tried_values": "unread", "route_form": "outside_form"}},
                  "field_gaps": [["fastapi.application", "binding_count", "fastapi.name_not_told", "unread"]]}),
    handed("handed-wide-gap-nothing-of-the-kind-in-the-input", "plain-guarded-one", "not_established", {},
           "class A at the extent of the INPUT: the construct of a file's path form withholds the binding "
           "sites, and the document holds none. " + WIDE_A + "The gap is read, not the facts: as the makers "
           "stood a name with no site read as a name bound nowhere",
           changes=[wide("pysyn.file_path_form", "input", "syn.binding_site", "app/main.py"),
                    {"kind_absent": {"kind": "syn.binding_site"}}],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-wide-gap-module-names-not-whole", "plain-guarded-one", "holds", {"GET /items": H},
           "class B at the extent of the INPUT: a root that reads no file withholds the module names, and the "
           "application's own file has its name, known. " + WIDE_B + "These makers take a module's name one "
           "file at a time and read no list of names: every fact of the base stands and the answer is the "
           "base's. THE ROW HOLDS THAT LINE: a known name beside a list that is not whole is read",
           changes=[wide("pysyn.root_reads_no_file", "input", "pysyn.module_name", None)],
           switch=None),
    handed("handed-wide-gap-module-names-not-whole-one-absent", "from-import-of-another-name", "not_established",
           {"GET /items": O},
           "class B at the extent of the INPUT, and the second file has NO name fact. " + WIDE_B + "The second "
           "file's name is not told, so that file is not told; the application's file has its name and its "
           "facts stand, its readings over the whole input not told. As the makers stood a file with no name "
           "was passed over in silence",
           changes=[wide("pysyn.root_reads_no_file", "input", "pysyn.module_name", None),
                    {"fact_absent": {"kind": "pysyn.module_name", "where": {"path": "app/extra.py"}}}],
           switch=None, delta=SECOND_FILE_NOT_TOLD),
    handed("handed-wide-gap-of-a-pair-the-table-does-not-hold", "plain-guarded-one", "not_established", {},
           "A ROW OF THE DEFAULT: the gap on module names (class B) beside a wide gap of the same construct on "
           "the import targets, a pair the table does not hold. The half writes no such wide gap today: beneath "
           "that construct a gap on an import target is of one fact and names it. " + WIDE_A + "If one is ever "
           "handed, the file is not told",
           changes=[wide("pysyn.root_reads_no_file", "input", "pysyn.module_name", None),
                    wide("pysyn.root_reads_no_file", "input", "syn.import_target", None)],
           switch={"child_not_known": "app/main.py"}),
    handed("handed-wide-gap-star-import-counts-absent", "plain-guarded-one", "not_established", {"GET /items": O},
           "class B at the extent of a SCOPE: a star import withholds the bindings of the MODULE's scope (the one "
           "scope a star import of an accepted file has), and the document holds NO count of a name of that "
           "scope, as the half leaves it. " + WIDE_B + "A count is a reading of a scope's bindings as a whole "
           "list: every count of the module's scope is not told, the application's own and the guard's among "
           "them. As the makers stood a missing count read as no count made",
           changes=[wide("pysyn.star_import", "scope", "syn.binding", "app/main.py", withholds_scope=MODULE_SCOPE),
                    MODULE_COUNTS_ABSENT],
           switch=None, delta=SCOPE_COUNTS_NOT_TOLD),
    handed("handed-wide-gap-star-import-counts-kept", "plain-guarded-one", "not_established", {"GET /items": O},
           "the same gap, and the counts of the module's scope LEFT KNOWN beside it, each reading 1. " + WIDE_B +
           "The gap is read, not the facts: a count that stands beneath a gap on the bindings it counts is not "
           "told. As the makers stood they read the counts and wrote the guard row's words",
           changes=[wide("pysyn.star_import", "scope", "syn.binding", "app/main.py", withholds_scope=MODULE_SCOPE)],
           switch=None, delta=SCOPE_COUNTS_NOT_TOLD),
    handed("handed-wide-gap-bindings-dropped-at-a-name", "plain-guarded-one", "not_established", {"GET /items": O},
           "class C at the extent of a NAME in a scope: a submodule bound from outside withholds the bindings of "
           "ONE name of the module's scope, the guard's, and the counts stand known. " + WIDE_C + "That name's "
           "count is not told and no other: the row is the row of the guard's count not known, operand for "
           "operand; the application's own count is read. As the makers stood they read the count",
           changes=[wide("pysyn.submodule_bound_from_outside", "name_in_scope", "syn.binding", "app/main.py",
                         withholds_scope=MODULE_SCOPE, withholds_name="guard")],
           switch=None,
           delta={"set": GUARD_COUNT_NOT_TOLD,
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-wide-gap-bindings-dropped-in-a-scope", "plain-guarded-one", "not_established", {"GET /items": O},
           "class C at the extent of a SCOPE: a write to a namespace by a computed name withholds the bindings of "
           "the module's scope, the counts left known. " + WIDE_C + "Every count of that scope is not told",
           changes=[wide("pysyn.namespace_write_dynamic", "scope", "syn.binding", "app/main.py",
                         withholds_scope=MODULE_SCOPE)],
           switch=None, delta=SCOPE_COUNTS_NOT_TOLD),
    handed("handed-wide-gap-bindings-dropped-in-a-function-scope", "guard-raises-on-setting-only",
           "not_established", {"GET /entries": O},
           "class C at the extent of a SCOPE, the scope of the guard's own FUNCTION: the guard's body binds a "
           "local by an assignment, taken by that statement's own place. " + WIDE_C + "The local's count is not "
           "told, so the body is not read: the row of a name the body follows whose count is not known, operand "
           "for operand. As the makers stood they took the local's binding and asked nothing of it",
           changes=[wide("pysyn.namespace_write_dynamic", "scope", "syn.binding", "app/guards.py",
                         withholds_scope={"kind": "syn.scope", "where": {"path": "app/guards.py",
                                                                         "scope_kind": "function",
                                                                         "name": "caller_of"}})],
           switch=None,
           delta={"set": {"fastapi.dependency": {"names_form": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "raise_form": "unread"}},
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-wide-gap-bindings-dropped-the-application-s-binding-absent", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "class C at the extent of a SCOPE: the gap on the bindings of the module's scope, and NO binding "
           "fact for the application's own name. " + ONE_TAKEN_OUT + WIDE_C + "A construction "
           "whose binding is absent beneath such a gap is bound to a name whose count is not told; it is not "
           "called a construction bound to no name. As the makers stood it read bound to no name",
           changes=[wide("pysyn.namespace_write_dynamic", "scope", "syn.binding", "app/main.py",
                         withholds_scope=MODULE_SCOPE),
                    {"fact_absent": {"kind": "syn.binding", "where": {"path": "app/main.py", "name": "app"}}}],
           switch=None, delta=SCOPE_COUNTS_NOT_TOLD),
    handed("handed-wide-gap-bindings-dropped-the-local-s-binding-absent", "guard-raises-on-setting-only",
           "not_established", {"GET /entries": O},
           "class C at the extent of the guard's own function scope: the gap, and NO binding fact for the "
           "local the body assigns. " + ONE_TAKEN_OUT + WIDE_C + "The body is not read, whether the "
           "local's binding stands or was dropped. As the makers stood the body read outside the list",
           changes=[wide("pysyn.namespace_write_dynamic", "scope", "syn.binding", "app/guards.py",
                         withholds_scope={"kind": "syn.scope", "where": {"path": "app/guards.py",
                                                                         "scope_kind": "function",
                                                                         "name": "caller_of"}}),
                    {"fact_absent": {"kind": "syn.binding", "where": {"path": "app/guards.py", "name": "who"}}}],
           switch=None,
           delta={"set": {"fastapi.dependency": {"names_form": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "raise_form": "unread"}},
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-wide-gap-the-guard-s-own-scope-in-one-module", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "class C at the extent of the guard's own FUNCTION scope, in an application of ONE module whose top "
           "level is the closed list: the parameter the body reads is a binding of that scope. " + WIDE_C +
           "The callee is followed and its body is not read; the registration then holds a dependency with a "
           "word that is not read, so the registration is not read and its route reads outside the rows' form. As the "
           "makers stood the registration read as of another form and the width read other_registration: a "
           "word, where a body was not told",
           changes=[wide("pysyn.namespace_write_dynamic", "scope", "syn.binding", "app/main.py",
                         withholds_scope=GUARD_SCOPE)],
           switch=None,
           delta={"set": {"fastapi.dependency": {"names_form": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "raise_form": "unread",
                                                 "guard_form": "outside_form", "error_values": "unread",
                                                 "header_values": "unread"},
                          "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread"}},
                  "field_gaps": [["fastapi.dependency", "body_form", "fastapi.name_not_told", "unread"]]}),
    handed("handed-wide-gap-on-another-name-the-guard-s-binding-absent", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "class C at the extent of a NAME no maker asks (`helpers`, a name the module does not bind), and NO "
           "binding fact for the guard's name, whose count stands known. " + ONE_TAKEN_OUT + WIDE_C +
           "A binding that a site "
           "names and the document does not hold, in an input where a gap of this list stands, is NOT TOLD: an "
           "absent binding is read wider than the gap's own words, since the gap says bindings were dropped and "
           "a dropped binding cannot say which gap dropped it. The callee is not followed, and the module's "
           "statements are not read: the def's own statement binds a name whose binding is not told. The count "
           "of the name stands known and is read (`function_names`). As the makers stood "
           "the absent binding read as no binding and the callee as not one def",
           changes=[wide("pysyn.submodule_side_unread", "name_in_scope", "syn.binding", "app/main.py",
                         withholds_scope=MODULE_SCOPE, withholds_name="helpers"),
                    {"fact_absent": {"kind": "syn.binding", "where": {"path": "app/main.py", "name": "guard"}}}],
           switch=None,
           delta={"set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread"},
                          "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread", "callee_returns_annotated": None, "names_form": "unread", "callee_uses": "unread", "callee_decorators": None, "callee_parameter_form": "unread", "body_form": "unread", "header_name_form": "none", "guard_form": "outside_form", "raise_form": "unread", "error_values": "unread", "header_values": "unread", "raises": None},
                          "fastapi.route": {"guard_values": "unread", "tried_values": "unread", "guards_form": "outside_form", "guards_raise": "unread"}},
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-guard-name-count-known-with-no-number", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "the count of the guard's name stands KNOWN and its three numbers are null, with no gap: the form the "
           "Python half's count maker writes for every name of a scope that holds a binding it does not know. "
           "A count with no number is NOT TOLD: the row is the row of that count not known, operand for "
           "operand. As the makers stood a known count with no number read as not once",
           changes=[{"fields_null": {"kind": "syn.binding_count", "where": {"name": "guard"},
                                     "fields": ["count", "constructs", "in_conditional"]}}],
           switch=None,
           delta={"set": GUARD_COUNT_NOT_TOLD,
                  "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
    handed("handed-a-site-no-maker-follows-named-by-a-gap", "guard-list-written-only-function-reads-its-parameter",
           "not_established", {"GET /items": O},
           "the site of the name the registration's function reads in its own body (`user`), which no maker "
           "follows, stands KNOWN, every operand it held standing but one that was null already, and a gap of "
           "the Python half names it. No source makes this today: the half writes a site a gap names not known. "
           "A site a gap names is NOT TOLD, whatever it holds, so every reading over the binding sites of the "
           "whole input is not told: the application's surface, whether the guard's name is taken as a guard "
           "(the module's statements), the uses of the guard's name, and whether the list is written only (the "
           "guard's body, which reads `unread` with no name of its own not told: the names the guard's "
           "definition holds are told, and `names_form` stands). As the makers stood the surface alone read not "
           "told; the other three read the site's status, found it known and wrote words of place",
           changes=[{"field_withheld": {"kind": "syn.binding_site",
                                        "where": {"path": "app/main.py", "name": "user", "line": 17},
                                        "field": "implicit_form", "construct": "pysyn.namespace_write_dynamic",
                                        "gap_reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                  "module_lists": "unread"},
                          "fastapi.dependency": {"callee_uses": "unread", "body_form": "unread",
                                                 "header_name_form": "none", "raise_form": "unread",
                                                 "guard_form": "outside_form", "error_values": "unread",
                                                 "header_values": "unread"},
                          "fastapi.route": {"guard_values": "unread", "tried_values": "unread",
                                            "guards_form": "outside_form",
                                            "guards_raise": "unread", "route_form": "outside_form"}}}),
    handed("handed-module-statement-list-short-by-a-gap", "module-holds-a-list-and-no-guard", "disproven",
           {"GET /items": F},
           "THE MODULE's STATEMENTS ARE READ AS A WHOLE LIST. The base's document with the statement of its third "
           "line (the top-level list) absent and a gap of the half, at the extent of one fact, that withholds that "
           "statement: the list of the module's statements is short by the gap. A reader that walks the "
           "statements that stand would read the module's own body of the closed list and its imports as they "
           "stand; read as a whole list, it is not told: the application's statements are not read and the "
           "route's closed form is null under its gap, so no port line answers it and it reads open",
           changes=[{"fact_absent": {"kind": "syn.statement", "where": {"path": "app/main.py", "line": 3}}},
                    wide("pysyn.file_code_refused", "fact", "syn.statement", "app/main.py", line=3)],
           switch=None,
           delta={"set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread"},
                          "fastapi.route": {"handler_return": "unread"}}}),
    handed("handed-handler-statement-list-short-by-a-gap", "plain-unguarded-empty", "disproven",
           {"GET /items": F},
           "THE HANDLER's STATEMENTS ARE READ AS A WHOLE LIST. The base's document with a gap of the half, at the "
           "extent of one fact, that withholds a second statement of the handler's own body (line 9, which no "
           "fact holds): the handler's list is short by the gap. Read by `listed` alone, which passes over a gap "
           "of one fact, the handler's own body reads one return of constants; read as a whole list, by the "
           "module's own test, it is not told: the handler's return is unread. The same gap refuses the module's "
           "statements at the file, so the route's closed form is null under its gap as well, and no port line "
           "answers it",
           changes=[wide("pysyn.file_code_refused", "fact", "syn.statement", "app/main.py", line=9)],
           switch=None,
           delta={"set": {"fastapi.application": {"module_statements": "unread", "module_lists": "unread"},
                          "fastapi.route": {"handler_return": "unread"}}}),
    handed("handed-handler-scope-call-withheld-by-a-gap-of-one-fact", "plain-unguarded-empty", "disproven",
           {"GET /items": F},
           "THE HANDLER's SCOPE OVER A GAP OF ONE FACT, BY THE KERNEL's LOOKUP. The base's document with a gap of "
           "the half, at the extent of one fact, that withholds a call of the handler's own body, the call's fact "
           "standing missing. The gap names a fact the document does not hold, so by the evaluator's rule it is "
           "kind-wide (kernel/src/eval/lookup.rs, `named_fact`) and the lookup of the handler's calls reads null, "
           "never its none word: the route is not known. A reading that passes over every gap of one fact would "
           "read no call, and the route would fail",
           changes=[wide("pysyn.file_code_refused", "fact", "syn.call", "app/main.py", line=8),
                    {"fact_absent": {"kind": "syn.call", "where": {"path": "app/main.py", "line": 8}}}],
           switch=None,
           delta={"syn_gaps": [{"construct": "pysyn.file_code_refused", "extent": "fact", "withholds_kind": "syn.call",
                                "withholds_at": ["app/main.py", 8, 11, 8, 13], "gap_reason": "unsupported"}]}),
    handed("handed-wide-gap-sites-not-whole", "plain-guarded-one", "not_established", {"GET /items": O},
           "class D at the extent of the INPUT: a dynamic import withholds the binding sites, the gap alone, the "
           "sites known. " + WIDE_D + "Every use of the application's name, every use of the guard's name and "
           "whether a name of the module is taken as a guard are read over every binding site of the input: "
           "each is not told. What one site tells of one name stands",
           changes=[wide("pysyn.import_dynamic", "input", "syn.binding_site", "app/main.py")],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                  "module_lists": "unread"},
                          "fastapi.dependency": {"callee_uses": "unread", "guard_form": "outside_form"},
                          "fastapi.route": {"guards_form": "outside_form", "route_form": "outside_form"}}}),
    handed("handed-wide-gap-links-not-whole", "plain-guarded-one", "not_established", {"GET /items": O},
           "class D at the extent of the INPUT: a dynamic import withholds the import links, the gap alone. "
           + WIDE_D + "The surface reads over the links of every other scope: it is not told, and with it the "
           "route's form is outside the rows'. Nothing else reads the links as a list",
           changes=[wide("pysyn.import_dynamic", "input", "pysyn.import_link", "app/main.py")],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread"},
                          "fastapi.route": {"route_form": "outside_form"}}}),
    handed("handed-wide-gap-of-every-input", "from-import-of-another-name", "not_established", {},
           "at the extent GLOBAL: a write to the names every module reads withholds the binding sites; its own "
           "place is the second file. The trunk's table gives it a class of its own (the half writes the sites "
           "known beneath it today) and it is read as A. " + WIDE_A + "The extent is every "
           "file whatever file raised the gap: both files are not told. As the makers stood they read no such "
           "gap and wrote the guard row's words",
           changes=[wide("pysyn.builtins_write", "global", "syn.binding_site", "app/extra.py")],
           switch={"child_not_known": BOTH}),
    handed("handed-wide-gap-of-a-pair-in-no-line", "from-import-of-another-name", "not_established", {},
           "a construct in no line of the table, at the extent of the INPUT: a change to the import system "
           "withholds the binding sites; its own place is the second file. " + WIDE_A + "Both files are not "
           "told. As the makers stood they read no such gap",
           changes=[wide("pysyn.import_system_changed", "input", "syn.binding_site", "app/extra.py")],
           switch={"child_not_known": BOTH}),
    handed("handed-declaration-not-one-object", "public-declared-and-guarded", "not_established",
           {"GET /health": O, "GET /items": O},
           "the steps are handed, as the declaration, bytes that are a JSON list and no object. The entry refuses "
           "such bytes before any step, so no run through it reaches this: the case is of handed bytes. A maker "
           "does not lean on that refusal: no member is read, no declared fact is written, one gap at the input's "
           "extent withholds the declared kind, and each route's public_list is null under a gap",
           changes=[], switch={"declaration_not_one_object": True}, declaration="[]\n"),
    handed("handed-declaration-with-a-key-twice", "public-declared-and-guarded", "not_established",
           {"GET /health": O, "GET /items": O},
           "the steps are handed a declaration that is one object holding the key public_routes twice: bytes that "
           "read two ways. As above: no member is read",
           changes=[], switch={"declaration_not_one_object": True},
           declaration="{\"public_routes\": [{\"method\": \"GET\", \"path\": \"/health\"}], "
                       "\"public_routes\": []}\n"),
]

BY_PLACE = ("the site stands KNOWN, every operand it held standing but one that was null already, and a gap of the "
            "Python half names it. No source makes this today: the half writes a site a gap names not known. A "
            "site a gap names is NOT TOLD, whatever it holds, to the reader of a site by its place as to every "
            "other: ")


def named_twin(sibling, name, said):
    """THE TWIN of a standing row of a site NOT KNOWN: the same base, the same site left KNOWN and named by a gap,
    and the sibling's expected facts, operand for operand."""
    c = next(x for x in CASES if x["name"] == sibling)
    (change,) = c["handed"]["changes"]
    site = change["not_known"]
    named = {"field_withheld": {"kind": site["kind"], "where": site["where"], "field": "implicit_form",
                                "construct": "pysyn.namespace_write_dynamic", "gap_reason": "unsupported"}}
    return dict(c, name=name, handed={"base": c["handed"]["base"], "changes": [named]},
                note=said + BY_PLACE + "the row is the row `%s`, operand for operand" % sibling)


CASES += [
    named_twin("handed-application-callee-site-not-known", "handed-application-callee-site-named-by-a-gap",
               "the binding site of the name the application's assignment calls: "),
    named_twin("handed-marker-callee-site-not-known", "handed-marker-callee-site-named-by-a-gap",
               "the binding site of the marker's own name in a registration's default: "),
    named_twin("handed-router-callee-site-not-known", "handed-router-callee-site-named-by-a-gap",
               "the binding site of the name a router's assignment calls: "),
    handed("handed-middleware-class-site-named-by-a-gap", "middleware-call", "not_established", {"GET /items": O},
           "the binding site of the class a middleware is added by, the one argument of the call: " + BY_PLACE +
           "the class's qualified name is not read, null under the gap of the middleware's class, and every "
           "reading over the binding sites of the whole input is not told. As the makers stood the qualified name "
           "was written from that site with no gap",
           changes=[{"field_withheld": {"kind": "syn.binding_site",
                                        "where": {"path": "app/main.py", "name": "GZipMiddleware", "line": 13},
                                        "field": "implicit_form", "construct": "pysyn.namespace_write_dynamic",
                                        "gap_reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.application": {"surface_form": "unread", "module_statements": "unread",
                                                  "module_lists": "unread"},
                          "fastapi.middleware": {"class_qualified": None},
                          "fastapi.dependency": {"callee_uses": "unread", "guard_form": "outside_form"},
                          "fastapi.route": {"guards_form": "outside_form", "route_form": "outside_form"}}}),
]

# THE PORT's TWO HOLDS, EACH TRIED BY A NAMED CHANGE OF A CASE OF THIS LIST: the case's own text, one line or more
# of it replaced, under a name of its own. The base is `plain-unguarded-fastapi-alone` (or, for an import that
# stands beside the module's own body, `two-unguarded-registrations`): a module of the closed form whose one
# route has no parameter and returns the empty dict display. On the form each such route reads fails, as its base
# does; under the test of the tree a port line answers it fails only where the handler's returned value is held to
# constants at every depth (`handler_return` constants), its own scope holds no call and opens no scope, and the
# module's imports are admitted by the names table (`module_closed`), and open else, by the last line.
def changed(base, name, old, new, note, routes=None):
    src = next(c for c in CASES if c["name"] == base)
    text = src["files"]["app/main.py"]
    if text.count(old) != 1:
        raise SystemExit("make_cases: the change of %s does not name one place of %s" % (name, base))
    return case(name, src["want"], routes or dict(src["routes"]), text.replace(old, new, 1),
                "THE CASE %s, ITS TEXT %r REPLACED BY %r: %s" % (base, old, new, note))


# THE ABSENCE TEST's CASES. Each is made from the case plain-guarded-one (BASE + ITEMS) by one named change: its guard
# is replaced by a guard whose one parameter is a value the framework fills from the request, and its import takes
# that marker's name; then, where named, one further change. The word written by hand is the reading on the form;
# no case is a tried application, so each reads under the test by the port line alone (route_under_the_test).
ABSENCE_IMPORTS = "from fastapi import Depends, FastAPI, HTTPException, Header\n\napp = FastAPI()\n\n\n"
ABSENCE_RAISE = "raise HTTPException(status_code=401, detail=\"no key\")"


def absence_guard(param="x_key=Header(None)", test="not x_key", body=ABSENCE_RAISE, first=None, head="async def",
                  rest="    return 1\n"):
    return (head + " guard(" + param + "):\n" + ("    " + first + "\n" if first else "") + "    if " + test + ":\n"
            "        " + body + "\n" + rest + "\n\n")


def absence(name, want, routes, change, guard=None, imports=ABSENCE_IMPORTS, items=ITEMS, public=None, more=None,
            main=None):
    base = BASE + ITEMS
    if main is None:
        main = base.replace(IMPORTS, imports, 1).replace(GUARD, guard if guard is not None else absence_guard(), 1)
        main = main.replace(ITEMS, items, 1)
    return case(name, want, routes, main, "made from plain-guarded-one: its guard replaced by a guard of the "
                "absence test (one parameter `x_key=Header(None)`, first statement `if not x_key: raise`), its "
                "import taking Header; then " + change, public=public, more=more)


CASES += [
    absence("absence-header-none-default", "not_established", {"GET /items": A}, "no further change: the port line reads the absence guard's word"),
    absence("absence-header-required", "not_established", {"GET /items": A}, "the default `Header()`, no argument: a "
            "required header, which the framework refuses where it is absent (a premise row of its own)",
            guard=absence_guard(param="x_key=Header()")),
    absence("absence-header-empty-default", "not_established", {"GET /items": A}, "the default `Header(\"\")`: the empty "
            "text literal", guard=absence_guard(param="x_key=Header(\"\")")),
    absence("absence-header-default-keyword", "not_established", {"GET /items": A}, "the default `Header(default=None)`",
            guard=absence_guard(param="x_key=Header(default=None)")),
    absence("absence-header-annotated-str", "not_established", {"GET /items": A}, "the parameter annotated with the builtin "
            "name `str`", guard=absence_guard(param="x_key: str = Header(None)")),
    absence("absence-cookie", "not_established", {"GET /items": A}, "the marker Cookie in place of Header",
            guard=absence_guard(param="x_key=Cookie(None)"),
            imports=ABSENCE_IMPORTS.replace("Header", "Cookie")),
    absence("absence-query", "not_established", {"GET /items": A}, "the marker Query in place of Header",
            guard=absence_guard(param="x_key=Query(None)"),
            imports=ABSENCE_IMPORTS.replace("Header", "Query")),
    absence("absence-test-or-compared", "not_established", {"GET /items": A}, "the test `not x_key or x_key != \"k1\"`: "
            "its first part an absence form, so the absent value raises whatever the other side is",
            guard=absence_guard(test="not x_key or x_key != \"k1\"")),
    absence("absence-test-compared-to-a-literal", "not_established", {"GET /items": A}, "the test `x_key != \"k1\"`: a "
            "comparison with a non-empty text literal, true for None and for the empty text",
            guard=absence_guard(test="x_key != \"k1\"")),
    absence("absence-test-is-none-only", "not_established", {"GET /items": O}, "the test `x_key is None`: true for "
            "None and not for the empty text a caller may send: not credited",
            guard=absence_guard(test="x_key is None")),
    absence("absence-test-turned-round", "not_established", {"GET /items": O}, "the test `x_key`: its sense turned "
            "round, of no form of the closed list", guard=absence_guard(test="x_key")),
    absence("absence-test-other-and", "not_established", {"GET /items": O}, "the test `not x_key and x_key == "
            "\"k1\"`: false for both absent values", guard=absence_guard(test="not x_key and x_key == \"k1\"")),
    absence("absence-test-through-a-helper", "not_established", {"GET /items": O}, "the test `not len(x_key)`: the "
            "carrier read through a call, outside the closed list", guard=absence_guard(test="not len(x_key)")),
    absence("absence-default-another-text", "not_established", {"GET /items": O}, "the default `Header(\"anon\")`: "
            "a default that is no absent value", guard=absence_guard(param="x_key=Header(\"anon\")")),
    absence("absence-default-ellipsis", "not_established", {"GET /items": O}, "the default `Header(...)`: a value "
            "the reading does not take as absent", guard=absence_guard(param="x_key=Header(...)")),
    absence("absence-default-alias-keyword", "not_established", {"GET /items": O}, "the default `Header(None, "
            "alias=\"X-Key\")`: a keyword outside the reading's list",
            guard=absence_guard(param="x_key=Header(None, alias=\"X-Key\")")),
    absence("absence-first-statement-not-the-test", "not_established", {"GET /items": O}, "an assignment "
            "`seen = 1` before the test: the guard's first statement is not the test",
            guard=absence_guard(first="seen = 1")),
    absence("absence-test-body-returns", "not_established", {"GET /items": O}, "the test's body `return None` in "
            "place of the raise", guard=absence_guard(body="return None")),
    absence("absence-guard-generator", "not_established", {"GET /items": O}, "the guard's last statement `yield 1` "
            "in place of `return 1`: a generator", guard=absence_guard(rest="    yield 1\n")),
    absence("absence-guard-plain-def", "not_established", {"GET /items": O}, "the guard a plain def: outside the "
            "width's closed list of module statements, so the width's port reads other_statement",
            guard=absence_guard(head="def")),
    absence("absence-two-parameters", "not_established", {"GET /items": O}, "a second parameter `y=Header(None)`: "
            "the guard's carrier is not one parameter", guard=absence_guard(param="x_key=Header(None), y=Header(None)")),
    absence("absence-public-listed", "none", {"GET /items": N}, "the declared public list names the route",
            public=[{"method": "GET", "path": "/items"}]),
    absence("absence-public-list-names-another", "not_established", {"GET /items": A}, "the declared public "
            "list names one other route, `GET /health`, which the application does not register: the guarded "
            "route reads unlisted under a declared list, and the port line reads the absence guard's word",
            public=[{"method": "GET", "path": "/health"}]),
    absence("absence-second-route-unguarded", "disproven", {"GET /items": A, "GET /open": F}, "a second "
            "route `/open` with no guard: on the form it reads fails; under the test no port line answers fails, "
            "and the route reads open",
            items=ITEMS + "\n\n" + "@app.get(\"/open\")\nasync def opened():\n    return {}\n"),
    absence("absence-middleware-added", "not_established", {"GET /items": O}, "a statement "
            "`app.add_middleware(M)` after the construction: a use of the application's name that is no "
            "registration, so its surface reads other and the route's form outside",
            imports=ABSENCE_IMPORTS + "class M:\n    pass\n\n\napp.add_middleware(M)\n\n\n"),
    absence("absence-reflection-in-module", "not_established", {"GET /items": O}, "a statement "
            "`getattr(app, \"router\")` after the construction: reflection in a read module",
            imports=ABSENCE_IMPORTS + "getattr(app, \"router\")\n\n\n"),
    absence("absence-second-file-not-parsed", "not_established", {"GET /items": O}, "a second file "
            "`app/broken.py` that does not parse: a gap of that file's extent, and the input's files are more "
            "than one", more={"app/broken.py": "def (\n"}),
]

# THE ABSENCE TEST's RAISE, read by the one refusing-raise reading (body.rs `refusing_raise`): each made from the
# absence test's base by one named change of the raise.
CASES += [
    absence("absence-raise-status-200", "not_established", {"GET /items": O}, "the raise "
            "`HTTPException(status_code=200, detail=\"no key\")`: a status that refuses nothing, so the raise is "
            "no refusing raise and the guard is not credited", guard=absence_guard(
                body="raise HTTPException(status_code=200, detail=\"no key\")")),
    absence("absence-raise-status-401", "not_established", {"GET /items": A}, "the raise `HTTPException(401)`: the status "
            "the first positional, an integer literal of the closed list: a refusing raise",
            guard=absence_guard(body="raise HTTPException(401)")),
    absence("absence-raise-other-exception", "not_established", {"GET /items": O}, "the raise "
            "`ValueError(\"no key\")`: no exception of the framework's, so the raise is no refusing raise",
            guard=absence_guard(body="raise ValueError(\"no key\")")),
    absence("absence-test-with-another-branch", "not_established", {"GET /items": O}, "the test given an `else:` "
            "branch `seen = 1`: a statement of the guard the reading does not hold",
            guard=absence_guard(rest="    else:\n        seen = 1\n    return 1\n")),
]

# BOTH SIDES OF EACH WORD THE PORT's ABSENCE LINE CREDITS (every_credited, absent_true; one_raise and refusing
# have theirs above: absence-header-none-default beside absence-test-with-another-branch, absence-raise-status-401
# beside absence-raise-status-200): one case where the word is given and one where the same form just misses it
TWO_GUARDS = ("@app.get(\"/items\")\nasync def items(user=Depends(guard), other=Depends(guard2)):\n"
              "    return {}\n")
CASES += [
    absence("absence-two-guards-both-credited", "not_established", {"GET /items": A}, "a second guard `guard2` of the same "
            "form on its own parameter `y_key=Header(None)`, the handler taking both: every guard credited "
            "(every_credited given)", guard=absence_guard() + absence_guard(
                param="y_key=Header(None)", test="not y_key").replace("def guard(", "def guard2(", 1),
            items=TWO_GUARDS),
    absence("absence-two-guards-one-not-credited", "not_established", {"GET /items": O}, "the same two guards, "
            "the second's test `y_key is None`: one guard not credited, so the route's absence word is other "
            "(every_credited just missed)", guard=absence_guard() + absence_guard(
                param="y_key=Header(None)", test="y_key is None").replace("def guard(", "def guard2(", 1),
            items=TWO_GUARDS),
    absence("absence-test-equal-to-a-literal", "not_established", {"GET /items": O}, "the test `x_key == \"k1\"`: "
            "beside absence-test-compared-to-a-literal (`!=`, all_but_one_literal given), the same comparison "
            "turned: false for None and for the empty text (absent_false)",
            guard=absence_guard(test="x_key == \"k1\"")),
]

# THE TWO GUARDS TOLD APART (absence.rs `first_test`): the guard that refuses the absent values alone reads
# `absent_true` (absence-header-none-default, `not x_key`); the guard that refuses every text but one written
# literal reads `all_but_one_literal` (absence-test-compared-to-a-literal, `x_key != "k1"`). Beside each, a case
# that just misses it: true for the absent values and for one literal (not the absent values alone), and true for
# the absent values and every text but two literals (not but one)
CASES += [
    absence("absence-test-absent-or-equal-to-a-literal", "not_established", {"GET /items": O}, "the test `not x_key "
            "or x_key == \"k1\"`: true for None, the empty text and the text \"k1\", false for every other text: "
            "not true for the absent values alone (absent_true just missed), nor for every text but one literal; "
            "outside_list, not credited, and the route reads open",
            guard=absence_guard(test="not x_key or x_key == \"k1\"")),
    absence("absence-test-other-than-two-literals", "not_established", {"GET /items": O}, "the test `x_key != "
            "\"k1\" and x_key != \"k2\"`: true for the absent values and for every text but TWO written literals "
            "(all_but_one_literal just missed); outside_list, not credited, and the route reads open",
            guard=absence_guard(test="x_key != \"k1\" and x_key != \"k2\"")),
]

# FORM 2's TEST READ BY THE ABSENCE READING's CLOSED LIST (absence.rs `first_test`, the header read as v): credited
# where the test's word is absent_true; none_only and absent_false read the word of a test that misses a value
FORM2_TWO = ("@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n\n\n"
             "@app.post(\"/items\")\nasync def items_post(user=Depends(guard)):\n    return {}\n")


def form2(test):
    return GUARD.replace("not request.headers.get(\"x-key\")", test, 1)


IS_NONE = form2("request.headers.get(\"x-key\") is None")


CASES += [
    case("header-test-is-none", "not_established", {"GET /items": W},
         IMPORTS + IS_NONE + ITEMS, "the plain guard's test written `is None` of the header read: true for a "
         "missing header and not for one sent empty (none_only), not credited"),
    case("header-test-is-none-public-declared", "not_established", {"GET /health": N, "GET /items": W},
         IMPORTS + IS_NONE + "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n" + ITEMS,
         "the plain guard's test written `is None` of the header read (none_only), not credited, under a declared public list that names `GET /health` and not the "
         "guarded route", public=[{"method": "GET", "path": "/health"}]),
    case("header-test-is-none-two-routes", "not_established", {"GET /items": W, "POST /items": W},
         IMPORTS + IS_NONE + FORM2_TWO, "two routes, each guarded by the plain guard, whose test `is None` is "
         "true for a missing header and not for one sent empty (none_only)"),
    case("header-test-not", "holds", {"GET /items": H},
         IMPORTS + form2("not request.headers.get(\"x-key\")") + ITEMS,
         "the plain guard's test written `not` of the header read: true for both absent values alone "
         "(absent_true), credited"),
    case("header-test-is-none-or-empty", "holds", {"GET /items": H},
         IMPORTS + form2("request.headers.get(\"x-key\") is None or request.headers.get(\"x-key\") == \"\"")
         + ITEMS, "the plain guard's test `is None or == \"\"` of the one header read: true for both absent "
         "values alone (absent_true), credited"),
    case("header-test-equal-to-empty", "not_established", {"GET /items": W},
         IMPORTS + form2("request.headers.get(\"x-key\") == \"\"") + ITEMS,
         "the plain guard's test `== \"\"`: true for a header sent empty and not for one missing "
         "(absent_false, the mirror case)"),
]

# THE CLOSED LIST's TWO FORMS OF THE EMPTY TEXT, ON EACH ROAD (absence.rs `q_absent`): `v == ""` is false for None
# and true for the empty text (absent_false: it misses None); `v != ""`, in the place where it guards the pass, is
# true for None and false for the empty text (none_only: it misses the empty text). Each reads the word of a test
# that misses a value, on the absence test's road and on form 2's (header-test-equal-to-empty above is form 2's
# `== ""`)
CASES += [
    absence("absence-test-equal-to-empty", "not_established", {"GET /items": W}, "the test `x_key == \"\"`: false "
            "for None and true for the empty text (absent_false): it misses None, not credited",
            guard=absence_guard(test="x_key == \"\"")),
    absence("absence-test-not-equal-to-empty", "not_established", {"GET /items": W}, "the test `x_key != \"\"`: "
            "true for None and false for the empty text (none_only): it misses the empty text, not credited",
            guard=absence_guard(test="x_key != \"\"")),
    case("header-test-not-equal-to-empty", "not_established", {"GET /items": W},
         IMPORTS + form2("request.headers.get(\"x-key\") != \"\"") + ITEMS,
         "the plain guard's test `!= \"\"`: true for a header missing and not for one sent empty (none_only, "
         "the mirror of header-test-equal-to-empty)"),
]
# RANK 21's OWN HOLDS CASE: the guard row's holds line where a public list is DECLARED (guard1 rank 21; rank 25 is
# the same line with no public list, which header-test-not reads). The module is header-test-not's with one route
# more, `GET /health`, declared public: the list is declared and does not list `GET /items`. Its twin, the same
# form whose guard's test misses a value, stands as public-declared-and-guarded (its guard's `is None`, none_only)
HEALTH = "@app.get(\"/health\")\nasync def health():\n    return {}\n\n\n"
NOT_TEST = form2("not request.headers.get(\"x-key\")")
CASES += [
    case("header-test-not-public-declared", "holds", {"GET /health": N, "GET /items": H},
         IMPORTS + NOT_TEST + HEALTH + ITEMS,
         "the plain guard's test written `not` of the header read (absent_true), credited, under a declared public "
         "list that names `GET /health` and not the guarded route: the guard row's holds line of a declared list",
         public=[{"method": "GET", "path": "/health"}]),
]

# WHAT THE BINDING COUNT AND THE DYNAMIC WRITES HOLD, each header-test-not's module with ONE change to the name
# `Depends` of the module's scope; each expected not to credit the guard (header-test-not, unchanged, reads holds).
# The count: a second binding at the module's level, one under `global` in a function, a `del` and a second import,
# and a star import of a module of the case (whose gap withholds every binding of the module's scope). The dynamic
# writes: a write to the module's namespace by the key "Depends", a setattr on the module's own entry of
# sys.modules, and a text handed to the interpreter's run-a-text call inside a function that declares the name global
def depends_changed(name, extra, note, head=IMPORTS, more=None, routes=None):
    return case(name, "not_established", {"GET /items": O} if routes is None else routes,
                head + extra + NOT_TEST + ITEMS,
                "made from header-test-not: " + note, more=more)


CASES += [
    depends_changed("depends-bound-again-at-module", "Depends = Depends\n\n\n",
                    "`Depends` bound again at the module's level after its import: its count is 2, so the "
                    "default is not the bare name and the guard is not credited"),
    depends_changed("depends-bound-again-under-global", "def rebind():\n    global Depends\n    Depends = Depends"
                    "\n\n\n", "`Depends` bound again inside a function under `global`: a binding of the module's "
                    "scope, its count is 2, the guard not credited"),
    depends_changed("depends-deleted-and-imported-again", "del Depends\nfrom fastapi import Depends\n\n\n",
                    "`del Depends` and the import again: a del is a binding, its count is 3, the guard not "
                    "credited. As the makers stood the surface reads unread and the route outside the guard form, "
                    "because the name's bindings in the module are more than one: the second import binds that "
                    "name alone, no load reads it as that statement's one binding, so the import is read as for its "
                    "effect only, its target not known and the name it binds not told"),
    depends_changed("depends-beside-a-star-import", "", "a star import of a module of the case standing after "
                    "the framework's import: the bindings of the module's scope are withheld, no count is written "
                    "and the guard not credited",
                    head=IMPORTS.replace("Request\n", "Request\nfrom app.extra import *\n", 1),
                    more={"app/extra.py": "VALUE = 1\n"}),
    depends_changed("depends-written-by-a-namespace-key", "globals()[\"Depends\"] = Depends\n\n\n",
                    "`Depends` written into the module's namespace by its key: the bindings of that name of the "
                    "module's scope are withheld, the guard not credited"),
    depends_changed("depends-written-by-setattr-on-the-module", "setattr(sys.modules[__name__], \"Depends\", "
                    "Depends)\n\n\n", "`Depends` written by setattr on the module's own entry of sys.modules: "
                    "the link of the module's name is not known, the guard not credited. As the makers stood a "
                    "write to the module by setattr leaves the file's Python facts not known, so no route fact is "
                    "written and no route is read",
                    head="import sys\n" + IMPORTS, routes={}),
    depends_changed("depends-written-by-a-run-text", "def rebind():\n    exec(\"global Depends\\nDepends = "
                    "Depends\")\n\n\n", "a text binding `Depends` under `global`, handed to the interpreter's "
                    "run-a-text call inside a function: expected not credited"),
]


# THE CASES WHOSE WORDS MOVE BY THE TEST THAT MISSES A VALUE, each by name, written by hand: its reading and its
# routes' words as the list above writes them (the words at the base), then its reading and its routes' words now.
# Each case's input stands as it was: a moved case's declaration carries the release facts by its words at the base
# (`moved`, and the release test in `main`).
MOVED = {
    "absence-test-is-none-only": ("not_established", {"GET /items": O}, "not_established", {"GET /items": W}),
    # the absence test's cases whose first test reads none_only or absent_false, and the tried guard-form module,
    # whose guard is a form 2 test `is None` of the header read: a route of one reads the word, and nothing else
    # moves (the plain guard, GUARD, is written with the credited test `not`, so the cases made on it read their
    # words at the base; the `is None` shape stands as its own named cases, `header-test-is-none` and its twins)
    "absence-test-other-and": ("not_established", {"GET /items": O},
        "not_established", {"GET /items": W}),
    "absence-two-guards-one-not-credited": ("not_established", {"GET /items": O},
        "not_established", {"GET /items": W}),
    "absence-test-equal-to-a-literal": ("not_established", {"GET /items": O},
        "not_established", {"GET /items": W}),
    "tried-guard-form-module": ("disproven",
        {"GET /one": H, "POST /two": H, "GET /twice": H, "GET /open": F, "PUT /mixed": H},
        "disproven", {"GET /one": W, "POST /two": W, "GET /twice": W, "GET /open": F, "PUT /mixed": W}),
}


def moved(cases):
    """Each case MOVED names, its words at the base held to the list's and then set to its words now; stops where a
    name is no case's or the list's words are not the table's words at the base."""
    names = {c["name"] for c in cases}
    if set(MOVED) - names:
        raise SystemExit("make_cases: MOVED names no case: %s" % sorted(set(MOVED) - names))
    out = []
    for c in cases:
        m = MOVED.get(c["name"])
        if m is not None:
            if (c["want"], c["routes"]) != (m[0], m[1]):
                raise SystemExit("make_cases: %s: its words at the base are not MOVED's" % c["name"])
            c = dict(c, want=m[2], routes=dict(m[3]), release_want=m[0], release_routes=dict(m[1]))
        out.append(c)
    return out


# LIST D, THE VERIFYING DECODE, AS CASES. Each is made from DECODE_BASE by one named change: a module of the closed
# form whose one route's one guard takes the bearer value from the framework's scheme and returns what a
# verifying decode of it gives. No case is a tried application: each reads under the test by the port line alone.
DECODE_IMPORTS = ("import jwt\nfrom fastapi import Depends, FastAPI\nfrom fastapi.security import "
                  "OAuth2PasswordBearer\n\napp = FastAPI()\n")
DECODE_SCHEME = "oauth2_scheme = OAuth2PasswordBearer(\"token\")\n"
DECODE_KEY = "SECRET = \"k1\"\n\n\n"
DECODE_GUARD = ("async def guard(token=Depends(oauth2_scheme)):\n"
                "    claims = jwt.decode(token, SECRET, algorithms=[\"HS256\"])\n"
                "    return claims\n\n\n")
DECODE_BASE = DECODE_IMPORTS + DECODE_SCHEME + DECODE_KEY + DECODE_GUARD + ITEMS


def decode(name, want, routes, change, old=None, new=None, more=None, old2=None, new2=None):
    main = DECODE_BASE
    for o, n in ((old, new), (old2, new2)):
        if o is None:
            continue
        if main.count(o) != 1:
            raise SystemExit("make_cases: the change of %s does not name one place of the decode base" % name)
        main = main.replace(o, n, 1)
    return case(name, want, routes, main, "made from the decode base (`import jwt`, the scheme "
                "`OAuth2PasswordBearer(\"token\")`, the key a module text, a guard of list D); then " + change,
                more=more)


CASES += [
    decode("decode-pyjwt-hmac", "not_established", {"GET /items": O}, "no further change: list D's decode form, "
           "which no line of the rule set decides since the decode lines left it (no premise the claims line cites "
           "states the bearer scheme's conduct or the library's refusal): the last line's open"),
    decode("decode-jose-hmac", "not_established", {"GET /items": O}, "the library python-jose's, by "
           "`from jose import jwt`: list D's decode form, of no line: open",
           old="import jwt\n", new="from jose import jwt\n"),
    decode("decode-mixed-families", "not_established", {"GET /items": O}, "the algorithms `[\"HS256\", "
           "\"RS256\"]`: two families, so the decode is no list D decode",
           old="algorithms=[\"HS256\"]", new="algorithms=[\"HS256\", \"RS256\"]"),
    decode("decode-key-declared-global", "not_established", {"GET /items": O}, "a `global SECRET` statement in the "
           "handler: the key's name is bound from a function, so it is not bound once over the module",
           old="async def items(user=Depends(guard)):\n    return {}\n",
           new="async def items(user=Depends(guard)):\n    global SECRET\n    return {}\n"),
    decode("decode-auto-error-false", "not_established", {"GET /items": O}, "the scheme "
           "`OAuth2PasswordBearer(\"token\", auto_error=False)`: it hands the guard None for a caller with no "
           "bearer value", old=DECODE_SCHEME,
           new="oauth2_scheme = OAuth2PasswordBearer(\"token\", auto_error=False)\n"),
    # THE SCHEME's CONSTRUCTION, READ WHOLE (body.rs `scheme_construction`)
    decode("scheme-url-not-literal", "not_established", {"GET /items": O}, "the scheme's URL a name bound to a "
           "text, `OAuth2PasswordBearer(TOKEN_URL)`: a URL of another form than a str literal, so the scheme's "
           "statement is other and the guard's parameter is other",
           old=DECODE_SCHEME, new="TOKEN_URL = \"token\"\noauth2_scheme = OAuth2PasswordBearer(TOKEN_URL)\n"),
    decode("scheme-url-literal", "not_established", {"GET /items": O}, "the scheme's URL by its keyword, "
           "`OAuth2PasswordBearer(tokenUrl=\"token\")`: a str literal, as before; list D's decode form, of no "
           "line: open",
           old=DECODE_SCHEME, new="oauth2_scheme = OAuth2PasswordBearer(tokenUrl=\"token\")\n"),
    decode("scheme-other-keyword", "not_established", {"GET /items": O}, "the scheme "
           "`OAuth2PasswordBearer(\"token\", scheme_name=\"s\")`: an argument the reading does not read",
           old=DECODE_SCHEME, new="oauth2_scheme = OAuth2PasswordBearer(\"token\", scheme_name=\"s\")\n"),
    # THREE MORE, each expected to read open or unread
    decode("decode-library-shadowed-by-module-hook", "not_established", {"GET /items": O}, "a module-level "
           "lookup hook `def __getattr__(name)` after the key: the module's names are not told, and the hook is no "
           "statement of the closed list", old=DECODE_KEY,
           new=DECODE_KEY + "def __getattr__(name):\n    return None\n\n\n"),
    decode("decode-library-shadowed-in-modules-table", "not_established", {}, "a write to the interpreter's "
           "modules table, `sys.modules[\"jwt\"] = None`, after the key: the import system is changed, the Python "
           "half tells no fact of the file, and no route is read", old=DECODE_KEY,
           new=DECODE_KEY.rstrip("\n") + "\nimport sys\nsys.modules[\"jwt\"] = None\n\n\n"),
    decode("decode-library-file-beside-application", "not_established", {"GET /items": O}, "a file `app/jwt.py` "
           "beside the application: a second Python file, and an import name the input itself may answer",
           more={"app/jwt.py": "def decode(token, key, algorithms=None):\n    return {}\n"}),
    decode("decode-security-marker-on-guard-parameter", "not_established", {"GET /items": O}, "the guard's "
           "parameter `token=Security(oauth2_scheme)`, Security imported: the marker is no Depends of list D's",
           old="from fastapi import Depends, FastAPI\n", new="from fastapi import Depends, FastAPI, Security\n",
           old2="token=Depends(oauth2_scheme)", new2="token=Security(oauth2_scheme)"),
]

# TWO CASES BEFORE THE READER MOVES TO THE MAKERS on the shadow file: (a) the same shadow beside a route with no
# guard at all, where the port line that answers fails (port_bare) must not read holds; (b) a file, and a folder,
# of the input named as the framework's own top-level name, where no line may read holds or fails, for then
# nothing shows the routes are the framework's
SHADOW = {"app/jwt.py": "def decode(token, key, algorithms=None):\n    return {}\n"}
CASES += [
    decode("shadow-beside-an-unguarded-route", "not_established", {"GET /items": O}, "the route given no guard, "
           "`async def items():`, and the file `app/jwt.py` of decode-library-file-beside-application beside the "
           "application: the guard stands in the module and no route takes it",
           old="async def items(user=Depends(guard)):\n", new="async def items():\n", more=dict(SHADOW)),
    case("framework-named-file-beside-an-unguarded-route", "not_established", {"GET /items": O},
         "from fastapi import FastAPI\n\napp = FastAPI()\n\n\n"
         "@app.get(\"/items\")\nasync def items():\n    return {}\n",
         "the module of plain-unguarded-fastapi-alone, and a file `app/fastapi.py` beside it, named as the "
         "framework's own top-level name: which module `from fastapi import FastAPI` reaches turns on the "
         "import path, which the files do not say", more={"app/fastapi.py": "class FastAPI:\n    pass\n"}),
    absence("framework-named-folder-beside-a-guarded-route", "not_established", {"GET /items": O}, "a folder "
            "`app/fastapi/` beside the module, its one file `__init__.py`, named as the framework's own top-level "
            "name: which package `from fastapi import ...` reaches turns on the import path, which the files do "
            "not say", more={"app/fastapi/__init__.py": "def Header(default=None):\n    return default\n"}),
]


ALONE = "plain-unguarded-fastapi-alone"
RETURN = "    return {}\n"
CASES += [
    changed(ALONE, "return-nested-constants", RETURN,
            "    return {\"a\": [1, (2.5, None)], \"b\": {\"c\": True}, 3: -1, \"d\": {b\"x\", ...}}\n",
            "a display of constants and displays at every depth, a signed number among them: constants"),
    changed(ALONE, "return-tuple-key", RETURN, "    return {(1, \"a\"): [2]}\n",
            "a dict whose key is a tuple display of constants: constants"),
    changed(ALONE, "return-name-in-a-list", RETURN, "    return [items]\n",
            "a list display holding a name: other"),
    changed(ALONE, "return-formatted-text-in-a-dict", RETURN, "    return {\"a\": f\"{1}\"}\n",
            "a dict display whose value is a formatted text: other"),
    changed(ALONE, "return-starred-item", RETURN, "    return [*(1, 2)]\n",
            "a list display holding a starred item: other"),
    changed(ALONE, "return-dict-key-a-name", RETURN, "    return {items: 1}\n",
            "a dict display whose key is a name: other"),
    changed(ALONE, "return-comprehension-in-a-list", RETURN, "    return [[i for i in ()]]\n",
            "a list display holding a comprehension: other"),
    changed(ALONE, "return-conditional-in-a-tuple", RETURN, "    return (1 if True else 2,)\n",
            "a tuple display holding a conditional expression: other"),
    changed(ALONE, "return-subscript-in-a-dict", RETURN, "    return {\"a\": (1,)[0]}\n",
            "a dict display whose value is a subscript: other"),
    changed("two-unguarded-registrations", "import-in-a-registration-s-body", "async def a():\n    return {}\n",
            "async def a():\n    import os\n    return {}\n",
            "an import statement in the body of the first registration's function, beside the module's own body: "
            "module_closed other_import, so no port line answers either route"),
]

# ---------------------------------------------------------------- the tried modules, byte for byte

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
ROUTE_ROW = "3a9a2c4f1c469098fdacdc858629c083c90bdfde370f22590c38ccfb20f4edb7"
GUARD_ROW = "752095106db20e6d4ee5667b3c42baaf9507c38c3cbebddcdff9c2d6d91fa14f"
SUMS = {
    "route-row CASE.txt": "e728ca6274b2130e184be9dc9a1c2d16543b4fd953d72688468d256a8dec6983",
    "guard-row CASE.txt": "2b0295a5359f545546f177a5c868d2ac28e1df778989ef665e691675d7e6c45f",
    "CASE-RUNG.txt": "2a335990a1366b365468f418b72284242fcac469aa77a064418b7eeb5cf15196",
    "CASE-CONTROL.txt": "45da090d1f76e3b2934163f8db5f9f0132608a853a79d3a857c12485801f7571",
    "declaration.json": "9af888880c3aedb3d6ec8fac21191fe89b4c970bbef07fd7e31d001c6efdf12d",
    "ledger/__init__.py": "974ddfb86dfb8a4586394c5189e4ae24c300a81b8dab3b628e411973b995f879",
    "control ledger/__init__.py": "cf1a2de4e0f25e698422f45872136520fb16ec009c91beac446b9492788b6813",
    "ledger/guards.py": "b1bdf97c3a9d13f48297f638144bc5e6326cbf242b4fe2d3056aba7a7d61f9c5",
    "requirements.md": "9f52679cda5606f1f87b1347cd0364ddcb8b1fa4662e046a3d49fd44310b041c",
    "requirements.txt": "b5a87541b5129ea18e1bf341da171847c244ec061260e52ebc59db94d2d9b7ca",
}


def held(label, data):
    got = hashlib.sha256(data).hexdigest()
    if got != SUMS[label]:
        raise SystemExit("make_cases: %s is not the bytes that were tried: sha256 %s" % (label, got))
    return data


def road_module(name, label):
    """The module a row's case holds, between its two marker lines."""
    text = held(label, open(os.path.join(HERE, "tried", name), "rb").read()).decode("ascii")
    a, b = "== the module, whole, as the run imports it ==\n", "== end of the module ==\n"
    return text[text.index(a) + len(a):text.index(b)]


def folder_of(name, control):
    """The files of a case file of the block form: `== file PATH ==` opens one, `== end of file ==` closes it."""
    text = held(name, open(os.path.join(HERE, "tried", name), "rb").read()).decode("ascii")
    files, path, lines = {}, None, None
    for line in text.split("\n"):
        if line.startswith("== file ") and line.endswith(" =="):
            path, lines = line[len("== file "):-len(" ==")], []
        elif line == "== end of file ==" and lines is not None:
            files[path] = "".join(x + "\n" for x in lines)
            held("control " + path if control and "control " + path in SUMS else path, files[path].encode("ascii"))
            lines = None
        elif lines is not None:
            lines.append(line)
    return files


def tried_cases():
    out = [
        case("tried-route-form-module", "disproven",
             {"GET /items": F, "POST /items": F, "PUT /items/a-1": F, "PATCH /a/b/c/d/e/f": F, "DELETE /x_y": F,
              "GET /": F, "GET /Items": F}, road_module("CASE-ROUTE-FORM.txt", "route-row CASE.txt"),
             "the route-form row's tried module, laid as app/main.py: seven registrations, none with a parameter"),
        case("tried-guard-form-module", "disproven",
             {"GET /one": H, "POST /two": H, "GET /twice": H, "GET /open": F, "PUT /mixed": H},
             road_module("CASE-GUARD-FORM.txt", "guard-row CASE.txt"),
             "the guard-form row's tried module, laid as app/main.py: /open's one guard returns and never raises"),
    ]
    for name, file, control, want, routes, note in (
            ("tried-first-rung", "CASE-RUNG.txt", False, "not_established", {"GET /ping": N, "GET /ledger/entries": O},
             "the first rung's folder: a declared public route and a route guarded by a default that raises; its "
             "route's form is the first rung's, which no line of the rule set decides since the rung's lines left "
             "it (no premise the claims line cites speaks of that form): open"),
            ("tried-first-rung-control", "CASE-CONTROL.txt", True, "not_established",
             {"GET /ping": N, "GET /ledger/entries": O},
             "the rung's control: the dependency taken off the route, the declaration unchanged; its route's form "
             "is the first rung's, of no line since the rung's lines left the rule set, so it reads the last "
             "line's open (no fails, and no twin of the release before one)")):
        files = folder_of(file, control)
        # a row's own case: THE FOLDER AS IT WAS RUN, which is every file block of the case and no other, and the
        # declaration handed beside it: a tried application. The run of each of these two laid its declaration in
        # the folder, at declaration.json: so the folder holds it as a file, and the same bytes are handed beside.
        out.append({"name": name, "want": want, "routes": routes, "note": note, "public": None,
                    "declaration_text": files["declaration.json"], "files": files, "tried": True,
                    "case_file": file})
    return out


SITE_NAMED = ("A binding site of the tried application's document stands KNOWN, every operand it held standing "
              "but one that was null already, and a gap of the Python half names it. No source makes this today: "
              "the half writes a site a gap names not known. A site a gap names is NOT TOLD, whatever it holds. ")


PUBLIC_BOTH = [{"method": "GET", "path": "/ping"}, {"method": "GET", "path": "/ledger/entries"}]


# A CALL's ARGUMENTS READ WHOLE (mod.rs `arguments_whole`): every reading of the makers that reads a call's
# arguments goes through one helper, which asks that the call's fact is known and that the argument facts are as
# many as the call's positional count plus its keyword count, and answers `unread` (or the reading's own word for a
# thing not told) where they are not. Each case below is a case of handed facts: its base's document with ONE
# ARGUMENT FACT ABSENT and a gap of the half, at the extent of one fact, that withholds it (no source makes this
# today), beside its base, where the list is whole. And the absence reading's own statement list: the callee's
# statements fewer than its definition's count, by a gap.
def short_argument(at):
    """The two changes of a case whose one argument fact a gap of one fact withholds, at its place."""
    path, line, col = at[0], at[1], at[2]
    return [{"fact_absent": {"kind": "syn.call_argument", "where": {"path": path, "line": line, "col": col}}},
            wide("pysyn.file_code_refused", "fact", "syn.call_argument", path, line=line, col=col)]


GUARD_BODY_UNREAD = {"body_form": "unread", "raise_form": "unread", "header_name_form": "none",
                     "error_values": "unread", "header_values": "unread", "guard_form": "outside_form"}
ROUTE_GUARD_UNREAD = {"guards_form": "outside_form", "guards_raise": "unread", "guard_values": "unread",
                      "tried_values": "unread"}
WHOLE = ("Beside it its base, where the list is whole. ")
CASES += [
    absence("absence-module-imports-request", "not_established", {"GET /items": O}, "the module imports Request "
            "beside the absence test's names, and reads it nowhere: the names table no longer admits Request for "
            "the port's absence line, so the line does not answer and the route reads open",
            imports=ABSENCE_IMPORTS.replace("Header\n", "Header, Request\n", 1)),
    handed("handed-absence-default-argument-withheld-by-a-gap", "absence-header-none-default", "not_established",
           {"GET /items": O},
           "THE ABSENCE READING's CARRIER DEFAULT READS THE CALL's ARGUMENTS WHOLE (absence.rs `default_word`). "
           "The base's document with the one argument of `Header(None)` absent and a gap of one fact that "
           "withholds it: the call says one positional argument and no argument fact stands. Read through the one "
           "helper the default is `unread`, the dependency is not credited and the route's absence word is not "
           "read: the port's absence line does not answer and the route reads open. A reading that walked the "
           "facts that stand would read `Header()`, a required header, and credit it. " + WHOLE,
           changes=short_argument(("app/main.py", 6, 29)), switch=None,
           delta={"set": {"fastapi.dependency": {"carrier_default": "unread", "absence_form": "outside_form"},
                          "fastapi.route": {"absence_guards": "unread"}},
                  "absence_as_read": True}),
    handed("handed-absence-raise-argument-withheld-by-a-gap", "absence-header-none-default", "not_established",
           {"GET /items": O},
           "THE REFUSING RAISE READS THE CALL's ARGUMENTS WHOLE (body.rs `refusing_raise`). The base's document "
           "with the keyword argument `status_code=401` of the raise's HTTPException absent and a gap of one fact "
           "that withholds it: the raise's word is `unread`, every other absence word known, the dependency is "
           "not credited, and the route's absence word is `unread`, a thing not read reading its not-told word "
           "(it read `other` before the route's loop read the raise's word): the route reads open. A reading "
           "that walked the facts that stand would read `HTTPException(detail=...)`. HANDED, NO SOURCE GIVES IT "
           "with the dependency's fact standing: an exception whose binding site is not told withholds the "
           "dependency kind for the file, and a callee of another file is not followed; the maker's answer here "
           "rests on reading the makers' code. " + WHOLE,
           changes=short_argument(("app/main.py", 8, 28)), switch=None,
           delta={"set": {"fastapi.dependency": {"test_raise": "unread", "absence_form": "outside_form"},
                          "fastapi.route": {"absence_guards": "unread"}},
                  "absence_as_read": True}),
    handed("handed-absence-carrier-annotation-site-not-known", "absence-header-annotated-str", "not_established",
           {"GET /items": O},
           "THE CARRIER NOT READ MAKES THE FIRST TEST NOT READ (absence.rs `read`). The base's document with the "
           "binding site of the carrier's annotation `str` not known: whether the annotation is the builtin name "
           "is not told, so carrier_form and carrier_default read `unread`, and the first test, which asks the "
           "carrier's name, reads `unread` too (it read `no_carrier` before, a definite word for a carrier not "
           "read); the test's body and raise stand as read. The dependency is not credited and the route's "
           "absence word is `unread` by carrier_form, as before: the route reads open. HANDED, NO SOURCE GIVES "
           "IT: a carrier's call whose callee is not told withholds the dependency kind for the file, and a fact "
           "of the file not known makes every absence word `unread`; the maker's answer here rests on reading "
           "the makers' code. Beside it its base, where the site is known and the route holds. ",
           changes=[{"not_known": {"kind": "syn.binding_site", "where": {"path": "app/main.py", "name": "str"},
                                   "reason": "unsupported"}}],
           switch=None,
           delta={"set": {"fastapi.dependency": {"carrier_form": "unread", "carrier_default": "unread",
                                                 "first_test": "unread", "absence_form": "outside_form"},
                          "fastapi.route": {"absence_guards": "unread"}},
                  "absence_as_read": True}),
    handed("handed-absence-callee-statement-list-short-by-a-gap", "absence-header-none-default", "not_established",
           {"GET /items": O},
           "THE ABSENCE READING HOLDS THE CALLEE's OWN STATEMENT LIST WHOLE BY ITSELF (absence.rs `read`), as "
           "body.rs does at its two places. The base's document with the guard's last statement (`return 1`, line "
           "9) absent and a gap of one fact that withholds it: the definition counts two statements of its own "
           "body and one stands. The absence reading's first test, test body and raise are `unread`, the "
           "dependency is not credited and the route's absence word is not read, of the reading itself and not "
           "only beside the module's closed form (which the same gap leaves null: the file's statement list is "
           "not whole, so the application's statements and the handler's return are not read). A reading that "
           "walked the statements that stand would read the test's body as followed by nothing. " + WHOLE,
           changes=[{"fact_absent": {"kind": "syn.statement", "where": {"path": "app/main.py", "line": 9}}},
                    wide("pysyn.file_code_refused", "fact", "syn.statement", "app/main.py", line=9)],
           switch=None,
           delta={"set": {"fastapi.dependency": {"first_test": "unread", "test_body": "unread", "test_raise": "unread",
                                                 "absence_form": "outside_form"},
                          "fastapi.application": {"module_statements": "unread", "module_lists": "unread"},
                          "fastapi.route": {"absence_guards": "unread", "handler_return": "unread"}},
                  "absence_as_read": True}),
    handed("handed-guard-error-argument-withheld-by-a-gap", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "LIST G's ERROR READS THE CALL's ARGUMENTS WHOLE (body.rs `error`). The base's document with the keyword "
           "argument `status_code=401` of the guard's HTTPException absent and a gap of one fact that withholds "
           "it: the statement reads `unread`, so the guard's body is not read and the guard is of no row's form; "
           "the absence reading's raise, over the same call, is `unread` too. The route reads open. " + WHOLE,
           changes=short_argument(("app/main.py", 8, 28)), switch=None,
           delta={"set": {"fastapi.dependency": dict(GUARD_BODY_UNREAD, test_raise="unread"),
                          "fastapi.route": ROUTE_GUARD_UNREAD},
                  "absence_as_read": True}),
    handed("handed-guard-header-read-argument-withheld-by-a-gap", "plain-guarded-one", "not_established",
           {"GET /items": O},
           "LIST G's HEADER READ READS THE CALL's ARGUMENTS WHOLE (body.rs `header`). The base's document with the "
           "one argument `\"x-key\"` of `request.headers.get` absent and a gap of one fact that withholds it: the "
           "statement reads `unread`, the guard's body is not read and the route reads open. " + WHOLE,
           changes=short_argument(("app/main.py", 7, 27)), switch=None,
           delta={"set": {"fastapi.dependency": GUARD_BODY_UNREAD, "fastapi.route": ROUTE_GUARD_UNREAD},
                  "absence_as_read": True}),
    handed("handed-guard-environment-read-argument-withheld-by-a-gap", "guard-raises-on-setting-only",
           "not_established", {"GET /entries": O},
           "LIST R's ENVIRONMENT READ READS THE CALL's ARGUMENTS WHOLE (body.rs `module_name_shape`). The base's "
           "document with the one argument of `os.environ.get` absent and a gap of one fact that withholds it: the "
           "two statements that read the module's name are `unread`, the guard's body is not read and the route "
           "reads open, as in its base. " + WHOLE,
           changes=short_argument(("app/guards.py", 5, 31)), switch=None,
           delta={"set": {"fastapi.dependency": GUARD_BODY_UNREAD, "fastapi.route": ROUTE_GUARD_UNREAD},
                  "absence_as_read": True}),
    handed("handed-marker-argument-withheld-by-a-gap", "plain-guarded-one", "not_established", {"GET /items": O},
           "THE MARKER READS THE CALL's ARGUMENTS WHOLE (dependency.rs `marker`, `depends_arguments`, `callee_of`). "
           "The base's document with the one argument `guard` of `Depends(guard)` absent and a gap of one fact "
           "that withholds it: the call of Depends is not read as one name, and reads as any other call of "
           "Depends (as depends-use-cache does): no callee is followed, the guard's name is used where no "
           "marker's one argument is read, and the route reads open. " + WHOLE,
           changes=short_argument(("app/main.py", 13, 29)), switch=None,
           delta={"set": {"fastapi.dependency": {
                              "marker_form": "depends_other", "callee": None, "callee_decorators": None,
                              "callee_form": "unread", "callee_generator": None, "callee_parameter_form": "unread",
                              "callee_reach": "unread", "callee_returns_annotated": None, "callee_uses": "unread",
                              "names_form": "unread", "body_form": "unread", "raise_form": "unread", "raises": None,
                              "header_name_form": "none", "error_values": "unread", "header_values": "unread",
                              "guard_form": "outside_form", "carrier_form": "unread", "carrier_default": "unread",
                              "first_test": "unread", "test_body": "unread", "test_raise": "unread"},
                          "fastapi.application": {"module_statements": "other"},
                          "fastapi.route": {"absence_guards": "unread", "guard_values": "unread",
                                            "guards_form": "outside_form", "guards_raise": "unread",
                                            "parameter_form": "other", "tried_values": "unread",
                                            "module_closed": "other_statement"}},
                  "absence_as_read": True}),
    handed("handed-guard-list-append-argument-withheld-by-a-gap", "guard-list-written-only", "not_established",
           {"GET /items": O},
           "LIST G's APPEND READS THE CALL's ARGUMENTS WHOLE (body.rs `statement`, form 1). The base's document "
           "with the one argument `request` of `SEEN.append` absent and a gap of one fact that withholds it: the "
           "statement reads `unread`, the guard's body is not read and the route reads open, as in its base. " + WHOLE,
           changes=short_argument(("app/main.py", 9, 16)), switch=None,
           delta={"set": {"fastapi.dependency": GUARD_BODY_UNREAD, "fastapi.route": ROUTE_GUARD_UNREAD},
                  "absence_as_read": True}),
    handed("handed-decode-argument-withheld-by-a-gap", "decode-pyjwt-hmac", "not_established", {"GET /items": O},
           "LIST D's VERIFYING DECODE READS THE CALL's ARGUMENTS WHOLE (body.rs `verifying_decode`). The base's "
           "document with the keyword argument `algorithms=[\"HS256\"]` of `jwt.decode` absent and a gap of one "
           "fact that withholds it: the decode is not told, the guard's body reads `unread`, the guard is of no "
           "row's form, and the port's decode line, which holds of the base under the test, does not answer: the "
           "route reads open. A reading that walked the facts that stand would read a decode that names no "
           "family. " + WHOLE,
           changes=short_argument(("app/main.py", 11, 39)), switch=None,
           delta={"set": {"fastapi.dependency": {"body_form": "unread", "raise_form": "unread",
                                                 "guard_form": "outside_form"},
                          "fastapi.route": {"guards_form": "outside_form", "guards_raise": "unread"}},
                  "absence_as_read": True}),
    handed("handed-mount-argument-withheld-by-a-gap", "sub-application-mounted", "not_established",
           {"GET /items": O, "GET /inner": O},
           "THE MOUNT READS THE CALL's ARGUMENTS WHOLE (mount.rs). The base's document with the path argument "
           "`\"/sub\"` of `app.mount` absent and a gap of one fact that withholds it: no argument is read, the path "
           "is of another form (null, under its gap) and the target is not read (null, under its gap), never a "
           "mount at no path of the second argument. The routes read open, as in its base. " + WHOLE,
           changes=short_argument(("app/main.py", 25, 10)), switch=None,
           delta={"set": {"fastapi.mount": {"path_form": "other", "mount_path": None, "target_form": "unread",
                                            "target": None}},
                  "absence_as_read": True}),
    handed("handed-middleware-argument-withheld-by-a-gap", "middleware-call", "not_established",
           {"GET /items": O},
           "THE MIDDLEWARE READS THE CALL's ARGUMENTS WHOLE (middleware.rs). The base's document with the one "
           "argument `GZipMiddleware` of `app.add_middleware` absent and a gap of one fact that withholds it: the "
           "class is of another form and its names are null under their gaps, never `absent`. The route reads "
           "open, as in its base. " + WHOLE,
           changes=short_argument(("app/main.py", 13, 19)), switch=None,
           delta={"set": {"fastapi.middleware": {"class_form": "other", "class_dotted": None,
                                                 "class_qualified": None}},
                  "absence_as_read": True}),
    handed("handed-registration-path-argument-withheld-by-a-gap", "plain-guarded-one", "not_established",
           {"GET None": O},
           "THE REGISTRATION READS THE CALL's ARGUMENTS WHOLE (route.rs `registration`). The base's document with "
           "the one argument `\"/items\"` of `app.get` absent and a gap of one fact that withholds it: no argument "
           "is read, the path is of another form (null, under its gap, as path-not-literal reads it) and the "
           "list of dependencies is of another form (null, under its gap), never `absent`; the route reads open. A "
           "reading that walked the facts that stand would read a registration with no path. " + WHOLE,
           changes=short_argument(("app/main.py", 12, 9)), switch=None,
           delta={"set": {"fastapi.route": {"pair_form": "unread", "path_form": "other", "path_template": None,
                                            "path_text_form": "unread", "path_values": "unread",
                                            "route_form": "outside_form", "tried_values": "unread",
                                            "dependencies_form": "other", "dependencies": None}},
                  "absence_as_read": True}),
]

# A CALL's ARGUMENTS NOT WHOLE AT FIVE MORE PLACES (mod.rs `arguments_whole`), FROM SOURCE WHERE A SOURCE GIVES IT:
# the Python half writes an argument fact for a star argument (`*x`, `**x`) and counts neither among the call's
# positional and keyword counts, so a call written with one has more argument facts than its two counts and its
# list is read as not whole. Where a place reads the call's star flags first (the marker of the bearer parameter,
# the scheme's construction) a star argument is refused there as `other` before the list is read, and no source
# gives a list not whole: each of those two is a case of handed facts, its base's document with one argument fact
# absent under a gap of one fact, AND THE MAKER's ANSWER THERE RESTS ON READING (the makers' code), on no source.
CASES += [
    case("list-sites-registration-star-argument", "not_established", {"GET None": O},
         BASE + "@app.get(\"/items\", dependencies=[Depends(guard)], **{})\nasync def items():\n    return {}\n",
         "FROM SOURCE, LIST SITES (dependency.rs `list_sites`) READ A LIST NOT WHOLE: dependencies-in-decorator "
         "with an empty `**{}` written beside the registration's list. The star argument's fact stands beyond the "
         "call's two counts, so the list is not whole: no item of the decorator's list is a dependency site, the "
         "route's list reads other (null, under its gap) and its path other (null, under its gap); the route "
         "reads open, as in its base, where the list is whole"),
    case("handler-told-registration-star-argument", "not_established", {"None None": O},
         BASE + "async def items(user=Depends(guard)):\n    return {}\n\n\n"
         "app.add_api_route(\"/items\", items, methods=[\"GET\"], **{})\n",
         "FROM SOURCE, HANDLER TOLD (mod.rs `handler_told`) READS A LIST NOT WHOLE: route-by-method-call with an "
         "empty `**{}` written after its arguments. The list is not whole: no endpoint is read and there is no "
         "handler (null), the handler's parameters are not seen and the dependency kind is withheld for the file; "
         "the path and the methods are not read either. The route reads open, as in its base, where the list is "
         "whole"),
    case("router-construction-star-argument", "not_established", {"GET /items": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n\n\n" + GUARD +
         "router = APIRouter(dependencies=[Depends(guard)], **{})\n\n\n"
         "@router.get(\"/items\")\nasync def items():\n    return {}\n\n\napp.include_router(router)\n",
         "FROM SOURCE, THE ROUTER's MAKER (router.rs) READS A LIST NOT WHOLE: guard-on-router-none-on-route with an "
         "empty `**{}` written after the router's list. The list is not whole: the prefix and the list read other "
         "(null, under their gaps), one argument more is counted among the others, and no item of the router's "
         "list is a dependency site. The route reads open, as in its base, where the list is whole"),
    case("include-star-argument", "not_established", {"GET /items": O},
         "from fastapi import APIRouter, Depends, FastAPI, HTTPException, Request\n\napp = FastAPI()\n"
         "router = APIRouter()\n\n\n" + GUARD +
         "@router.get(\"/items\")\nasync def items(user=Depends(guard)):\n    return {}\n\n\n"
         "app.include_router(router, prefix=\"/api\", **{})\n",
         "FROM SOURCE, THE INCLUDE's MAKER (include_router.rs) READS A LIST NOT WHOLE: include-with-prefix with an "
         "empty `**{}` written after its arguments. The list is not whole: the child reads unread (null, under its "
         "gap), the prefix and the list other (null, under their gaps), and one argument more is counted among "
         "the others. The route reads open, as in its base, where the list is whole"),
]

CASES += [
    handed("handed-bearer-marker-argument-withheld-by-a-gap", "decode-pyjwt-hmac", "not_established",
           {"GET /items": O},
           "THE BEARER PARAMETER READS THE MARKER's ARGUMENTS WHOLE (body.rs `bearer_parameter`). The base's "
           "document with the one argument `oauth2_scheme` of the guard parameter's `Depends(oauth2_scheme)` "
           "absent and a gap of one fact that withholds it: the call says one positional argument and no argument "
           "fact stands. The parameter reads `unread`, the guard is of no row's form, and the port's decode line, "
           "which holds of the base under the test, does not answer: the route reads open. HANDED, NO SOURCE GIVES "
           "IT: this place reads the marker's star flags before its list, so a star argument written there reads "
           "`other` and never a list not whole; the maker's answer here rests on reading the makers' code, and no "
           "source tries it. " + WHOLE,
           changes=short_argument(("app/main.py", 10, 30)), switch=None,
           delta={"set": {"fastapi.dependency": {"callee_parameter_form": "unread", "body_form": "unread",
                                                 "raise_form": "unread", "guard_form": "outside_form"},
                          "fastapi.route": {"guards_form": "outside_form", "guards_raise": "unread"}},
                  "absence_as_read": True}),
    handed("handed-scheme-argument-withheld-by-a-gap", "decode-pyjwt-hmac", "not_established", {"GET /items": O},
           "THE SCHEME's CONSTRUCTION READS THE CALL's ARGUMENTS WHOLE (body.rs `scheme_construction`). The base's "
           "document with the one argument `\"token\"` of `OAuth2PasswordBearer(\"token\")` absent and a gap of "
           "one fact that withholds it: the construction reads `unread`, so the guard's parameter reads `unread` "
           "and the module's statement holding it is not read as one of the closed list; the guard is of no row's "
           "form and the port's decode line does not answer: the route reads open. HANDED, NO SOURCE GIVES IT: "
           "this place reads the call's star flags before its list, so a star argument written there reads "
           "`other` and never a list not whole; the maker's answer here rests on reading the makers' code, and no "
           "source tries it. " + WHOLE,
           changes=short_argument(("app/main.py", 6, 37)), switch=None,
           delta={"set": {"fastapi.dependency": {"callee_parameter_form": "unread", "body_form": "unread",
                                                 "raise_form": "unread", "guard_form": "outside_form"},
                          "fastapi.application": {"module_statements": "unread"},
                          "fastapi.route": {"guards_form": "outside_form", "guards_raise": "unread"}},
                  "absence_as_read": True}),
]


def handed_on_tried():
    """CASES OF HANDED FACTS ON A TRIED APPLICATION's DOCUMENT: the first rung's folder as it was run, a tried
    application, and facts of its document changed before the FastAPI steps are handed them. On this folder a
    route's holds reads holds, so a row here shows what a thing not told must not become."""
    rung = next(c for c in tried_cases() if c["name"] == "tried-first-rung")

    def on(name, routes, note, changes, delta):
        return dict(rung, name=name, want="not_established", routes=routes, note=note,
                    handed={"base": rung["name"], "changes": changes}, switch=None, handed_declaration=None,
                    delta=delta)

    def named(name, line):
        return [{"field_withheld": {"kind": "syn.binding_site",
                                    "where": {"path": "ledger/__init__.py", "name": name, "line": line},
                                    "field": "implicit_form", "construct": "pysyn.namespace_write_dynamic",
                                    "gap_reason": "unsupported"}}]
    return [
        dict(rung, name="handed-on-the-first-rung-every-route-declared-public",
             want="none", routes={"GET /ping": N, "GET /ledger/entries": N},
             note="THE ONE CASE THAT READS no_case: the first rung's folder, a tried application, its steps handed a "
                  "declaration whose public_routes names both its routes (the load still takes the rung's own "
                  "bytes, so the pair stays the tried literal). Every route is declared public: the routes' word "
                  "is no_case for each, the tree's word is the tried one, and the fold writes no_case: this "
                  "requirement binds no route of the application",
             handed={"base": rung["name"], "changes": [], "declaration": "HANDED-DECLARATION.json"},
             switch={"public_routes": PUBLIC_BOTH},
             handed_declaration=json.dumps(dict(json.loads(rung["declaration_text"]), public_routes=PUBLIC_BOTH),
                                           indent=1) + "\n",
             delta=None),
        on("handed-on-the-first-rung-a-site-no-maker-follows-named-by-a-gap",
           {"GET /ping": O, "GET /ledger/entries": O},
           "the site of the name the registration's function reads in its own body (`caller`), which no maker "
           "follows. " + SITE_NAMED + "Every reading over the binding sites of the whole input is not told: the "
           "application's surface, so neither route's form is the rung row's; and the uses of the guard's name. "
           "The guard's own form stands: the rung row's form does not ask the uses of the guard's name, by its "
           "kind's sentence. As the makers stood the uses of the guard's name read `depends_only` beside a site "
           "a gap names, and the surface's loop alone asked whether a gap names a site",
           named("caller", 15),
           {"set": {"fastapi.application": {"surface_form": "unread"},
                    "fastapi.dependency": {"callee_uses": "unread"}},
            "set_where": [["fastapi.route", {"path_template": "/ping"}, {"route_form": "outside_form"}],
                          ["fastapi.route", {"path_template": "/ledger/entries"},
                           {"route_form": "outside_form"}]]}),
        on("handed-on-the-first-rung-the-guard-s-site-named-by-a-gap",
           {"GET /ping": O, "GET /ledger/entries": O},
           "the site of the guard's name where the registration's default hands it to the marker. " + SITE_NAMED +
           "The callee is not followed: it is null under the gap of a name not told and every word read from it "
           "is the not-read word; the surface is not read and neither route's form is the rung row's. The makers "
           "stood so already: the row holds the line on a tried application",
           named("gateway_caller", 14),
           {"set": {"fastapi.application": {"surface_form": "unread"},
                    "fastapi.dependency": {"callee_form": "unread", "callee": None, "callee_reach": "unread",
                                           "callee_returns_annotated": None, "names_form": "unread",
                                           "callee_uses": "unread", "callee_decorators": None,
                                           "callee_parameter_form": "unread", "body_form": "unread",
                                           "header_name_form": "none", "guard_form": "outside_form",
                                           "raise_form": "unread", "error_values": "unread",
                                           "header_values": "unread", "raises": None}},
            "set_where": [["fastapi.route", {"path_template": "/ping"}, {"route_form": "outside_form"}],
                          ["fastapi.route", {"path_template": "/ledger/entries"},
                           {"guards_form": "outside_form", "guards_raise": "unread",
                            "route_form": "outside_form"}]],
            "gap_constructs": [["fastapi.dependency", "callee", "fastapi.name_not_told"]]}),
        on("handed-on-the-first-rung-the-application-s-callee-site-named-by-a-gap",
           {"GET /ping": O, "GET /ledger/entries": O},
           "the site of the name the application's assignment calls. " + SITE_NAMED + "Whether that call makes an "
           "application is not told: no fact of the call is written, the kinds a call can make are withheld for "
           "the file, and each route is owned by nothing read. As the makers stood the application's fact was "
           "written beside the gap that withholds its kind",
           named("FastAPI", 5),
           {"drop": ["fastapi.application"],
            "set": {"fastapi.dependency": {"callee_uses": "unread"}},
            "set_where": [["fastapi.route", {"path_template": p},
                           {"owner_form": "unread", "owner_kind": None, "owner": None, "pair_form": "unread",
                            "others_form": "unread", "tried_values": "unread", "route_form": "outside_form"}] for p in ("/ping", "/ledger/entries")],
            "file_gaps": [["fastapi.callee_not_told", "ledger/__init__.py"]]}),
    ]


# ---------------------------------------------------------------- the reference reader

def at(path, n):
    return [path, n.lineno, n.col_offset, n.end_lineno, n.end_col_offset]


def modname(path):
    name = path[:-3]
    if name.endswith("/__init__"):
        name = name[:-len("/__init__")]
    return name.replace("/", ".")


def own_scope(stmts):
    """The nodes the interpreter evaluates in the scope the statements stand in. The body of a nested def, class or
    lambda is another scope and is left out; what stands in THIS scope of one is kept: a def's and a lambda's
    default values, a def's and a class's decorators, a class's bases and keywords."""
    out, todo = [], list(stmts)
    while todo:
        n = todo.pop()
        out.append(n)
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
            todo += n.decorator_list + n.args.defaults + [d for d in n.args.kw_defaults if d is not None]
        elif isinstance(n, ast.Lambda):
            todo += n.args.defaults + [d for d in n.args.kw_defaults if d is not None]
        elif isinstance(n, ast.ClassDef):
            todo += n.decorator_list + n.bases + [k.value for k in n.keywords]
        else:
            todo += list(ast.iter_child_nodes(n))
    return out


def own_nodes(fn):
    """The nodes of a def's own scope below its header: its body's, by `own_scope`."""
    return own_scope(fn.body)


def handler_return(d, is_def):
    """The route's `handler_return`: `constants` where the handler is a function whose own body is one `return` of
    a value held to constants at every depth (`constants`); `unread` where no handler is found; `other` else.
    Whether the handler's scope holds a call is not this word's (`in_scope`, read by the five lookups)."""
    if d is None:
        return "unread"
    if not is_def or len(d.body) != 1 or not isinstance(d.body[0], ast.Return):
        return "other"
    val = d.body[0].value
    if not isinstance(val, (ast.Constant, ast.Dict, ast.List, ast.Tuple, ast.Set)) and not signed(val):
        return "other"
    return "constants" if constants(val) else "other"


COMPREHENSIONS = (ast.ListComp, ast.SetComp, ast.DictComp)


def in_scope(path, fn):
    """What the scope a def opens holds that the route's five lookups read, as expected facts of the syntax kinds
    (laid in the document by `document`, each naming the def's scope): a syn.call for each call evaluated in that
    scope; a syn.definition for each def, class or lambda written in it; a syn.scope for each comprehension,
    generator expression and type alias whose parent it is. The scope's own nodes: its body's, and of a nested
    def, class or lambda its decorators, defaults, bases and keywords, never its body; of a comprehension or a
    generator expression its first iterable alone (the rest is the nested scope's)."""
    me = {"kind": "syn.scope", "at": at(path, fn)}
    out, todo = [], list(fn.body)
    while todo:
        n = todo.pop()
        if isinstance(n, ast.Call):
            out.append({"kind": "syn.call", "at": at(path, n), "values": {"scope": me}})
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)):
            out.append({"kind": "syn.definition", "at": at(path, n), "values": {"written_in": me}})
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
            todo += n.decorator_list + n.args.defaults + [x for x in n.args.kw_defaults if x is not None]
        elif isinstance(n, ast.Lambda):
            todo += n.args.defaults + [x for x in n.args.kw_defaults if x is not None]
        elif isinstance(n, ast.ClassDef):
            todo += n.decorator_list + n.bases + [k.value for k in n.keywords]
        elif isinstance(n, COMPREHENSIONS + (ast.GeneratorExp,)):
            kind = "generator_expression" if isinstance(n, ast.GeneratorExp) else "comprehension"
            out.append({"kind": "syn.scope", "at": at(path, n), "values": {"parent": me, "scope_kind": kind}})
            todo.append(n.generators[0].iter)
        elif isinstance(n, getattr(ast, "TypeAlias", ())):
            out.append({"kind": "syn.scope", "at": at(path, n), "values": {"parent": me, "scope_kind": "type_alias"}})
        else:
            todo += list(ast.iter_child_nodes(n))
    return sorted(out, key=lambda f: (f["kind"], f["at"]))


def signed(n):
    """A number under a minus or plus sign, or a number added to or taken from an imaginary one: one literal of
    the syntax half's (its `is_literal`), as a Constant is."""
    number = lambda x: (isinstance(x, ast.Constant) and not isinstance(x.value, (bool, str, bytes))
                        and isinstance(x.value, (int, float, complex)))
    if isinstance(n, ast.UnaryOp) and isinstance(n.op, (ast.USub, ast.UAdd)):
        return number(n.operand)
    if isinstance(n, ast.BinOp) and isinstance(n.op, (ast.Add, ast.Sub)):
        return ((number(n.left) or signed(n.left) and isinstance(n.left, ast.UnaryOp))
                and isinstance(n.right, ast.Constant) and isinstance(n.right.value, complex))
    return False


def constants(n):
    """Whether a returned value is held to constants at every depth: a constant (or a signed number), or a list,
    tuple, set or dict display whose every element, key and value is one in turn; no starred item and no `**`."""
    if isinstance(n, ast.Constant) or signed(n):
        return True
    if isinstance(n, (ast.List, ast.Tuple, ast.Set)):
        return all(not isinstance(e, ast.Starred) and constants(e) for e in n.elts)
    if isinstance(n, ast.Dict):
        return all(k is not None and constants(k) for k in n.keys) and all(constants(v) for v in n.values)
    return False


def path_text_form(text):
    if text is None:
        return "unread"
    if text in RESERVED:
        return "reserved"
    return "row_form" if re.fullmatch(r"/|(/[A-Za-z0-9_-]+){1,6}", text) else "other_form"


class Module:
    def __init__(self, path, tree):
        self.path, self.tree, self.name = path, tree, modname(path)
        self.is_init = path.endswith("/__init__.py")
        self.count, self.imports, self.rel, self.defs, self.assigned = {}, {}, {}, {}, {}
        self.taken = set()          # the names a from-import of the input takes from this module (set by `read`)
        self.untold = set()         # the names an import binds whose target the input itself may answer (`read`)
        self.unread_import = set()  # the names an import binds that no load reads as its one binding (`read`)
        # the Python half tells no name of a module's own scope where the module holds its own lookup hook (a
        # top-level def named __getattr__: its gap pysyn.module_getattr) or binds __all__ to anything but a
        # display of str literals (pysyn.dunder_all_computed): every link of that scope is written not known
        self.names_untold = any(
            (isinstance(s, ast.ImportFrom) and any(a.name == "*" for a in s.names))
            or (isinstance(s, ast.FunctionDef) and s.name == "__getattr__")
            # (and where the module writes its own namespace by a key that is no str literal:
            # pysyn.namespace_write_dynamic at the scope's extent)
            or (isinstance(s, ast.Assign) and any(
                isinstance(t, ast.Subscript) and isinstance(t.value, ast.Call)
                and isinstance(t.value.func, ast.Name) and t.value.func.id == "globals"
                and not (isinstance(t.slice, ast.Constant) and isinstance(t.slice.value, str)) for t in s.targets))
            or (isinstance(s, ast.Assign) and any(isinstance(t, ast.Name) and t.id == "__all__" for t in s.targets)
                and not (isinstance(s.value, (ast.List, ast.Tuple))
                         and all(isinstance(e, ast.Constant) and isinstance(e.value, str) for e in s.value.elts)))
            for s in tree.body)
        # every import of the file, wherever it stands: (plain, module, None), (star, module, None) or
        # (from, module, the imported name), the module's name resolved against the file's own package
        self.every_import, package = [], self.name if self.is_init else self.name.rpartition(".")[0]
        for s in ast.walk(tree):
            if isinstance(s, ast.Import):
                self.every_import += [("plain", a.name, None) for a in s.names]
            elif isinstance(s, ast.ImportFrom):
                base = package
                for _ in range(s.level - 1):
                    base = base.rpartition(".")[0]
                mod = (s.module or "") if s.level == 0 else ".".join(x for x in (base, s.module) if x)
                self.every_import += [("star", mod, None) if a.name == "*" else ("from", mod, a.name) for a in s.names]
        # a dynamic site, of the forms these cases could write: a call spelled by one of the eleven listed names or
        # through any receiver by import_module, a read of sys.modules, a __dict__
        self.dynamic = any(
            (isinstance(n, ast.Call) and ((isinstance(n.func, ast.Name) and n.func.id in DYNAMIC_CALLS)
                                          or (isinstance(n.func, ast.Attribute) and n.func.attr == "import_module")))
            or (isinstance(n, ast.Attribute) and (n.attr == "__dict__" or (
                n.attr == "modules" and isinstance(n.value, ast.Name) and n.value.id == "sys")))
            for n in ast.walk(tree))
        for s in self.flat(tree.body):
            for name in self.bound_by(s):
                self.count[name] = self.count.get(name, 0) + 1
        # an assignment expression binds its name in the scope it is evaluated in: one in the module's own scope,
        # a top-level def's or lambda's default value and a top-level class's keyword among them, is one more
        # binding of the module's name
        for n in own_scope(tree.body):
            if isinstance(n, ast.NamedExpr):
                self.count[n.target.id] = self.count.get(n.target.id, 0) + 1
        for s in tree.body:
            if isinstance(s, ast.ImportFrom) and s.level == 0:
                for a in s.names:
                    self.imports[a.asname or a.name] = (s.module or "") + "." + a.name
            elif isinstance(s, ast.ImportFrom) and s.level == 1 and s.module and "." not in s.module:
                for a in s.names:
                    if a.asname is None:
                        self.rel[a.name] = (os.path.dirname(path) + "/" + s.module + ".py", a.name)
            elif isinstance(s, ast.Import):
                for a in s.names:
                    if a.asname or "." not in a.name:
                        self.imports[a.asname or a.name] = a.name
            elif isinstance(s, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                self.defs[s.name] = s
            elif isinstance(s, ast.Assign) and len(s.targets) == 1 and isinstance(s.targets[0], ast.Name):
                self.assigned[s.targets[0].id] = s
        # an import under an if, a try or a with of the module binds its name in the module's scope too: the name
        # resolves, and it is not written as the cited rows' statements give it (`bare`)
        self.nested_imports = set()
        for s in self.flat(tree.body):
            if any(s is x for x in tree.body):
                continue
            if isinstance(s, ast.ImportFrom) and s.level == 0:
                for a in s.names:
                    self.imports.setdefault(a.asname or a.name, (s.module or "") + "." + a.name)
                    self.nested_imports.add(a.asname or a.name)
            elif isinstance(s, ast.Import):
                for a in s.names:
                    if a.asname or "." not in a.name:
                        self.imports.setdefault(a.asname or a.name, a.name)
                        self.nested_imports.add(a.asname or a.name)
        # a name a function's body declares global and binds is one more binding of the module's name
        for fn in ast.walk(tree):
            if isinstance(fn, (ast.FunctionDef, ast.AsyncFunctionDef)):
                declared = {n for s in ast.walk(fn) if isinstance(s, ast.Global) for n in s.names}
                for n in ast.walk(fn):
                    if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Store) and n.id in declared:
                        self.count[n.id] = self.count.get(n.id, 0) + 1
        # the names the top-level defs bind: each must be bound once in the module for the guard form
        self.def_names = [s.name for s in self.flat(tree.body) if isinstance(s, (ast.FunctionDef, ast.AsyncFunctionDef))]

    def flat(self, stmts):
        for s in stmts:
            yield s
            if isinstance(s, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                continue
            for field in ("body", "orelse", "finalbody"):
                yield from self.flat(getattr(s, field, []) or [])
            for h in getattr(s, "handlers", []):
                yield from self.flat(h.body)

    @staticmethod
    def bound_by(s):
        if isinstance(s, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            return [s.name]
        if isinstance(s, (ast.Import, ast.ImportFrom)):
            return [(a.asname or a.name).split(".")[0] for a in s.names]
        if isinstance(s, ast.Delete):
            # a del of a name is one more binding of it, as the Python half counts it
            return [n.id for t in s.targets for n in ast.walk(t) if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Del)]
        targets = s.targets if isinstance(s, ast.Assign) else [s.target] if isinstance(
            s, (ast.AnnAssign, ast.AugAssign, ast.For)) else []
        # a name is bound where it is stored: the names read inside a subscript or an attribute target are uses
        return [n.id for t in targets for n in ast.walk(t) if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Store)]

    def bare(self, node, name):
        """Whether an expression is the bare name `name`, bound once in the module by `from fastapi import name`,
        that import a statement of the module's own body."""
        return (isinstance(node, ast.Name) and node.id == name and self.count.get(name) == 1
                and self.imports.get(name) == "fastapi." + name and name not in self.nested_imports
                and name not in self.untold)

    def is_(self, node, what):
        """Whether an expression is a name, or module.name, that the imports resolve to one of what's names."""
        if self.names_untold or self.root_untold(node):
            return False
        if isinstance(node, ast.Name) and self.count.get(node.id) == 1:
            return self.imports.get(node.id) in QUAL[what]
        if isinstance(node, ast.Attribute) and isinstance(node.value, ast.Name) and self.count.get(node.value.id) == 1:
            return self.imports.get(node.value.id, "?") + "." + node.attr in QUAL[what]
        return False

    def root_untold(self, node):
        """Whether an expression is a name, or a chain of attributes on a name, that an import binds whose target
        the input itself may answer (`untold`)."""
        while isinstance(node, ast.Attribute):
            node = node.value
        return isinstance(node, ast.Name) and node.id in self.untold

    def empty_list(self, name):
        s = self.assigned.get(name)
        # a name that begins and ends with two underscores is the module's own or the interpreter's, never the list
        if name.startswith("__") and name.endswith("__"):
            return False
        return s is not None and self.count.get(name) == 1 and isinstance(s.value, ast.List) and not s.value.elts

    def written_only(self, name):
        """Whether a module-level list is written and never read: every use of its name in the file is the receiver
        of an append call that is a statement of its own, and no file of the input takes the name from this module."""
        receivers = {id(s.value.func.value) for s in ast.walk(self.tree)
                     if isinstance(s, ast.Expr) and isinstance(s.value, ast.Call)
                     and isinstance(s.value.func, ast.Attribute) and s.value.func.attr == "append"
                     and isinstance(s.value.func.value, ast.Name)}
        uses = [n for n in ast.walk(self.tree) if isinstance(n, ast.Name) and n.id == name
                and not isinstance(n.ctx, ast.Store)]
        return all(id(n) in receivers for n in uses) and name not in self.taken

    def environ_name(self, name):
        s = self.assigned.get(name)
        if s is None or self.count.get(name) != 1 or not isinstance(s.value, ast.Call):
            return False
        c, f = s.value, s.value.func
        return (isinstance(f, ast.Attribute) and f.attr == "get" and isinstance(f.value, ast.Attribute)
                and f.value.attr == "environ" and isinstance(f.value.value, ast.Name) and f.value.value.id == "os"
                and self.imports.get("os") == "os" and self.count.get("os") == 1 and len(c.args) == 1
                and not c.keywords and isinstance(c.args[0], ast.Constant) and isinstance(c.args[0].value, str))


def status_only(m, e, detail):
    """HTTPException(status_code=I) alone, or with detail=S where detail is asked."""
    if not (isinstance(e, ast.Call) and m.is_(e.func, "HTTPException") and not e.args):
        return False
    ks = {k.arg: k.value for k in e.keywords}
    s, t = ks.get("status_code"), ks.get("detail")
    ok = isinstance(s, ast.Constant) and type(s.value) is int and 400 <= s.value <= 499
    if detail:
        return ok and len(e.keywords) == 2 and set(ks) == {"status_code", "detail"} and isinstance(
            t, ast.Constant) and isinstance(t.value, str)
    return ok and len(e.keywords) == 1 and set(ks) == {"status_code"}


def body_of(m, fn, param):
    """The body's list word, its raise word, how its header reads name the header, its count of raises, and the
    errors raised (status, detail text) and the header names read by the statements of list G."""
    local, kinds, names, errors, keys = set(), [], set(), [], []

    def header(x):
        f = x.func if isinstance(x, ast.Call) else None
        if not (param and isinstance(f, ast.Attribute) and f.attr == "get" and isinstance(f.value, ast.Attribute)
                and f.value.attr == "headers" and isinstance(f.value.value, ast.Name) and f.value.value.id == param
                and len(x.args) == 1 and not x.keywords):
            return None
        k = x.args[0]
        if isinstance(k, ast.Constant) and isinstance(k.value, str):
            return "str_literal"
        return "environ_name" if isinstance(k, ast.Name) and m.environ_name(k.id) else None

    def none_test(t):
        ok = (isinstance(t, ast.Compare) and len(t.ops) == 1 and isinstance(t.ops[0], ast.Is)
              and isinstance(t.comparators[0], ast.Constant) and t.comparators[0].value is None)
        return t.left if ok else None

    def lead_call(t):
        # body.rs `lead_call`: the call Q-ABSENT reaches first
        while True:
            if isinstance(t, ast.Call):
                return t
            if isinstance(t, ast.UnaryOp) and isinstance(t.op, ast.Not):
                return t.operand if isinstance(t.operand, ast.Call) else None
            if isinstance(t, ast.Compare):
                return t.left if isinstance(t.left, ast.Call) else None
            if isinstance(t, ast.BoolOp):
                t = t.values[0]
                continue
            return None

    def one_raise(s, detail):
        return (isinstance(s, ast.If) and not s.orelse and len(s.body) == 1 and isinstance(s.body[0], ast.Raise)
                and s.body[0].cause is None and status_only(m, s.body[0].exc, detail))

    def form(s, last):
        if isinstance(s, ast.Expr) and isinstance(s.value, ast.Call):
            c, f = s.value, s.value.func
            if (isinstance(f, ast.Attribute) and f.attr == "append" and isinstance(f.value, ast.Name)
                    and m.empty_list(f.value.id) and len(c.args) == 1 and not c.keywords):
                x = c.args[0]
                if isinstance(x, ast.Constant) and isinstance(x.value, str):
                    return "G"
                if isinstance(x, ast.Name) and x.id == param:
                    # the request handed to a list: of the list only where nothing reads the list back
                    return "G" if m.written_only(f.value.id) else None
            return None
        if isinstance(s, ast.If):
            # form 2: the header read with a str literal leads the test, read by the absence reading's closed
            # list with the read as v (absence.rs `first_test`): credited where absent_true, of the list and
            # credited for nothing where none_only or absent_false, outside else
            read = lead_call(s.test)
            if read is not None and one_raise(s, True) and header(read) == "str_literal":
                key = read.args[0].value
                word = first_test(s.test, lambda x: (isinstance(x, ast.Call) and header(x) == "str_literal"
                                                     and x.args[0].value == key))
                if word not in ("absent_true", "none_only", "absent_false"):
                    return None
                names.add("str_literal")
                given = {k.arg: k.value.value for k in s.body[0].exc.keywords}
                errors.append((given["status_code"], given["detail"]))
                keys.append(key)
                return "G!" if word == "absent_true" else "G~"
            if read is not None:
                return None
            left = none_test(s.test)
            if left is None:
                return None
            if one_raise(s, False) and isinstance(left, ast.Name) and left.id in local:
                return "R!"
            if one_raise(s, False) and isinstance(left, ast.Name) and m.environ_name(left.id):
                return "R?"                        # it tests the process's own setting, nothing of the request
            return None
        if isinstance(s, ast.Assign):
            t = s.targets[0] if len(s.targets) == 1 else None
            if (isinstance(t, ast.Name) and t.id != param and t.id not in local
                    and header(s.value) == "environ_name"):
                local.add(t.id)
                names.add("environ_name")
                return "R"
            return None
        if isinstance(s, ast.Return) and last:
            v = s.value
            if isinstance(v, ast.Constant) and type(v.value) in (str, int):
                return "G"
            if (isinstance(v, ast.Dict) and v.keys and all(
                    isinstance(k, ast.Constant) and isinstance(k.value, str) for k in v.keys) and all(
                    isinstance(x, ast.Name) and x.id in local for x in v.values)):
                return "R"
        return None

    for i, s in enumerate(fn.body):
        kinds.append(form(s, i == len(fn.body) - 1))
    raises = sum(isinstance(x, ast.Raise) for x in own_nodes(fn))
    lists = {k[0] for k in kinds if k}
    if None in kinds or len(lists) != 1:
        return "outside_list", "raises_outside_form" if raises else "unread", "none", raises, None, None, []
    word = "guard_row_list" if lists == {"G"} else "rung_row_list"
    raised = any(k.endswith(("!", "~")) for k in kinds)
    raise_word = (("raises_test_misses_a_value" if any(k == "G~" for k in kinds) else
                   "raises_guard_row_form" if word == "guard_row_list" else "raises_rung_row_form") if raised else
                  "raises_setting_only" if any(k.endswith("?") for k in kinds) else "no_raise")
    tried = lambda seen, ok: "none" if not seen else "tried" if all(ok(x) for x in seen) else "untried"
    in_g = word == "guard_row_list"
    return (word, raise_word, (names.pop() if len(names) == 1 else "other" if names else "none"), raises,
            ("none" if not errors else "untried" if any(e[0] not in TRIED_STATUSES for e in errors) else
             "unread" if any(e[1] is None for e in errors) else "tried") if in_g else None,
            tried(keys, lambda k: k in TRIED_HEADERS) if in_g else None, list(keys) if in_g else [])


def carrier_default(call):
    """The absence test's word of a Header, Cookie or Query call's arguments (absence.rs `default_word`)."""
    if any(isinstance(x, ast.Starred) for x in call.args) or any(k.arg is None for k in call.keywords):
        return "other"
    if not call.args and not call.keywords:
        return "required"
    if len(call.args) == 1 and not call.keywords:
        one = call.args[0]
    elif not call.args and len(call.keywords) == 1 and call.keywords[0].arg == "default":
        one = call.keywords[0].value
    else:
        return "other"
    if not isinstance(one, ast.Constant):
        return "other"
    if one.value is None:
        return "none_literal"
    return "empty_text" if isinstance(one.value, str) and one.value == "" else "other"


OTHER_TEXT = object()


def q_absent(t, v, at, seen=None):
    """Q-ABSENT over the closed list (absence.rs `q_absent`), for v at a value: None, the empty text "", a
    non-empty text, or OTHER_TEXT (a non-empty text equal to no literal the test writes): True or False, or None
    where an operand reached is outside the list. Each non-empty str literal a comparison reached is added to
    `seen`."""
    seen = [] if seen is None else seen
    # v: the carrier's name, or a test of a node (form 2's header read, absence.rs `V::Read`)
    is_v = v if callable(v) else lambda x: isinstance(x, ast.Name) and isinstance(x.ctx, ast.Load) and x.id == v
    if isinstance(t, ast.UnaryOp) and isinstance(t.op, ast.Not):
        return (at is None or at == "") if is_v(t.operand) else None
    if isinstance(t, ast.Compare):
        if len(t.ops) != 1 or not is_v(t.left) or not isinstance(t.comparators[0], ast.Constant):
            return None
        r, op = t.comparators[0].value, t.ops[0]
        if r is None:
            return (at is None) if isinstance(op, (ast.Is, ast.Eq)) else (at is not None) if isinstance(op, (ast.IsNot, ast.NotEq)) else None
        if r == "" and isinstance(op, (ast.Eq, ast.NotEq)):
            # the empty text literal: the empty text alone equals it, None does not
            return (at == "") if isinstance(op, ast.Eq) else (at != "")
        if isinstance(r, str) and r != "" and isinstance(op, (ast.Eq, ast.NotEq)):
            if r not in seen:
                seen.append(r)
            equal = isinstance(at, str) and at == r
            return equal if isinstance(op, ast.Eq) else not equal
        return None
    if isinstance(t, ast.BoolOp):
        o = isinstance(t.op, ast.Or)
        for x in t.values:
            b = q_absent(x, v, at, seen)
            if b is None:
                return None
            if b == o:
                return o
        return not o
    return None


def first_test(t, v):
    """The first test's word (absence.rs `first_test`): taken at None and at the empty text and, where both are
    true, at any other text and at each written literal reached: `absent_true` (the absent values alone),
    `all_but_one_literal` (the absent values and every text but one written literal), `outside_list`,
    `none_only`, `absent_false`."""
    seen = []
    taken = [q_absent(t, v, None, seen), q_absent(t, v, "", seen)]
    other, on_literals = None, []
    if taken[0] is True and taken[1] is True:
        other = q_absent(t, v, OTHER_TEXT, seen)
        taken.append(other)
        i = 0
        while i < len(seen):
            b = q_absent(t, v, seen[i], seen)
            taken.append(b)
            if b is not None:
                on_literals.append(b)
            i += 1
    if any(b is None for b in taken):
        return "outside_list"
    if taken[0] and taken[1]:
        if other is False and not any(on_literals):
            return "absent_true"
        if other is True and len(seen) == 1 and on_literals == [False]:
            return "all_but_one_literal"
        return "outside_list"
    return "none_only" if taken[0] else "absent_false"


def absence_of(m, fn):
    """The absence test's words of a callee that is a def or async def (absence.rs `read`)."""
    gen = any(isinstance(n, (ast.Yield, ast.YieldFrom)) for n in own_nodes(fn))
    a = fn.args
    params = a.posonlyargs + a.args + a.kwonlyargs + ([a.vararg] if a.vararg else []) + ([a.kwarg] if a.kwarg else [])
    cf, cd, v = "other", "no_carrier", None
    if len(params) == 1:
        p = params[0]
        default = (a.defaults[-1] if p in a.args and a.defaults else
                   a.kw_defaults[0] if p in a.kwonlyargs else None)
        ann = p.annotation is None or (isinstance(p.annotation, ast.Name) and p.annotation.id == "str"
                                       and "str" not in m.count)
        if (p in a.args or p in a.kwonlyargs) and ann and isinstance(default, ast.Call):
            for word, name in (("header", "Header"), ("cookie", "Cookie"), ("query", "Query")):
                if m.is_(default.func, name):
                    cf, cd, v = word, carrier_default(default), p.arg
                    break
    s0 = fn.body[0]
    if not isinstance(s0, ast.If):
        return cf, cd, "no_if", "no_if", "no_raise", gen
    one = (len(s0.body) == 1 and isinstance(s0.body[0], ast.Raise) and s0.body[0].exc is not None
           and s0.body[0].cause is None and not s0.orelse)
    tb = "one_raise" if one and rest_of_body(fn) else "other"
    tr = refusing_raise(m, s0.body[0]) if one else "no_raise"
    if v is None:
        # a carrier not read reads its test not read; `no_carrier` is for a carrier read as no carrier
        return cf, cd, "unread" if cf == "unread" else "no_carrier", tb, tr, gen
    return cf, cd, first_test(s0.test, v), tb, tr, gen


# LIST D, THE VERIFYING DECODE, read a second time from the source (body.rs `bearer_parameter`, `scheme_construction`,
# `read_decode`, `verifying_decode`, `library_once`, `module_text`, `declared_global`, `one_family`).
HMAC_NAMES = ("HS256", "HS384", "HS512")
ASYMMETRIC_NAMES = ("RS256", "RS384", "RS512", "PS256", "PS384", "PS512", "ES256", "ES384", "ES512", "EdDSA")


def one_family(names):
    return bool(names) and (all(n in HMAC_NAMES for n in names) or all(n in ASYMMETRIC_NAMES for n in names))


def scheme_construction(m, call):
    """The scheme's construction read whole (body.rs `scheme_construction`): `form` where the call is the
    framework's bearer scheme by its import, has no star argument, its URL is ONE str literal (the one positional
    or the keyword tokenUrl) and its only other argument, if any, is auto_error; `auto_error_not_true` where all of
    that holds and auto_error is the literal False; `other` else (an auto_error that is no bool literal among
    them)."""
    if not (isinstance(call, ast.Call) and m.is_(call.func, "OAuth2PasswordBearer")):
        return "other"
    if any(isinstance(a, ast.Starred) for a in call.args) or any(k.arg is None for k in call.keywords):
        return "other"
    if len(call.args) > 1 or any(k.arg not in ("tokenUrl", "auto_error") for k in call.keywords):
        return "other"
    urls = list(call.args) + [k.value for k in call.keywords if k.arg == "tokenUrl"]
    if len(urls) != 1 or not (isinstance(urls[0], ast.Constant) and isinstance(urls[0].value, str)):
        return "other"
    for k in call.keywords:
        if k.arg == "auto_error" and not (isinstance(k.value, ast.Constant) and isinstance(k.value.value, bool)):
            return "other"
    if any(k.arg == "auto_error" and k.value.value is False for k in call.keywords):
        return "auto_error_false"
    return "form"


def declared_global(m, name):
    return any(isinstance(s, ast.Global) and name in s.names for s in ast.walk(m.tree))


def depends_args(m):
    return {id(x.args[0]) for x in ast.walk(m.tree) if isinstance(x, ast.Call) and m.is_(x.func, "Depends")
            and len(x.args) == 1 and not x.keywords and isinstance(x.args[0], ast.Name)}


def bearer_parameter(m, p, default):
    """What a guard's one parameter is handed (body.rs `bearer_parameter`): its default `Depends(S)` with one
    positional name S and nothing else, S bound once by an assignment of the module's own body with one target to a
    scheme construction of the form, every use of S's name the argument of such a Depends call."""
    if not (isinstance(default, ast.Call) and m.is_(default.func, "Depends") and len(default.args) == 1
            and not default.keywords and isinstance(default.args[0], ast.Name)):
        return "other"
    s = default.args[0].id
    a = m.assigned.get(s)
    if a is None or m.count.get(s) != 1 or s in m.taken or not any(a is x for x in m.tree.body):
        return "other"
    args = depends_args(m)
    if not all(id(x) in args for x in ast.walk(m.tree) if isinstance(x, ast.Name) and x.id == s
               and isinstance(x.ctx, ast.Load)):
        return "other"
    word = scheme_construction(m, a.value)
    return ("proof_from_bearer_scheme" if word == "form" else
            "bearer_auto_error_not_true" if word == "auto_error_false" else "other")


def module_text(m, name):
    a = m.assigned.get(name)
    return (a is not None and any(a is x for x in m.tree.body) and m.count.get(name) == 1
            and not declared_global(m, name) and isinstance(a.value, ast.Constant)
            and isinstance(a.value.value, str) and a.value.value != "")


def library_once(m, func):
    """The decode's callee `L.decode`: L bound once, by an import of the module's own body, declared global in no
    function, and read nowhere but at this callee."""
    if not (isinstance(func, ast.Attribute) and isinstance(func.value, ast.Name)):
        return False
    lib = func.value.id
    own = any(isinstance(s, (ast.Import, ast.ImportFrom)) and any((a.asname or a.name) == lib for a in s.names)
              for s in m.tree.body)
    uses = [x for x in ast.walk(m.tree) if isinstance(x, ast.Name) and x.id == lib]
    return (own and m.count.get(lib) == 1 and not declared_global(m, lib) and lib not in m.taken
            and len(uses) == 1 and uses[0] is func.value)


def verifying_decode(m, call, param, fn):
    if not (isinstance(call, ast.Call) and m.is_(call.func, "decode")):
        return False
    if len(call.args) != 2 or len(call.keywords) != 1 or call.keywords[0].arg != "algorithms":
        return False
    if any(isinstance(a, ast.Starred) for a in call.args) or not library_once(m, call.func):
        return False
    proof, key = call.args
    stores = [n for n in ast.walk(fn) if isinstance(n, ast.Name) and n.id == param and isinstance(n.ctx, ast.Store)]
    if not (isinstance(proof, ast.Name) and proof.id == param) or stores:
        return False
    if isinstance(key, ast.Constant):
        if not (isinstance(key.value, str) and key.value != ""):
            return False
    elif not (isinstance(key, ast.Name) and module_text(m, key.id)):
        return False
    algs = call.keywords[0].value
    if not isinstance(algs, ast.List) or not algs.elts:
        return False
    names = [e.value for e in algs.elts if isinstance(e, ast.Constant) and isinstance(e.value, str)
             and e.value.lower() != "none"]
    return len(names) == len(algs.elts) and one_family(names)


def read_decode(m, fn, param):
    """The body word and raise word of list D (body.rs `read_decode`): two statements, `N = DECODE(...)` then
    `return N`; `decode_row_list` and `returns_after_decode` where so; `outside_list` else."""
    raises = sum(isinstance(x, ast.Raise) for x in own_nodes(fn))
    outside = ("outside_list", "raises_outside_form" if raises else "unread", raises)
    if any(isinstance(x, (ast.Yield, ast.YieldFrom)) for x in own_nodes(fn)) or len(fn.body) != 2:
        return outside
    d1, d2 = fn.body
    if not (isinstance(d1, ast.Assign) and len(d1.targets) == 1 and isinstance(d1.targets[0], ast.Name)):
        return outside
    local = d1.targets[0].id
    stores = [n for n in ast.walk(fn) if isinstance(n, ast.Name) and n.id == local and isinstance(n.ctx, ast.Store)]
    if local == param or len(stores) != 1 or not verifying_decode(m, d1.value, param, fn):
        return outside
    if not (isinstance(d2, ast.Return) and isinstance(d2.value, ast.Name) and d2.value.id == local) or raises:
        return outside
    return ("decode_row_list", "returns_after_decode", 0)


REFUSING = (401, 403, 404)


def refusing_raise(m, r):
    """THE REFUSING RAISE (body.rs `refusing_raise`): `refusing` where the raise's exception is a call of the
    framework's HTTPException by its import, no star argument, status_code written once (the first positional or by
    keyword) as an int literal of no written sign in REFUSING, its only other arguments the keywords detail (a str
    literal or None) and headers (None, or a dict display of literals); `other` else."""
    c = r.exc
    if not (isinstance(c, ast.Call) and m.is_(c.func, "HTTPException")) or len(c.args) > 1:
        return "other"
    if any(isinstance(a, ast.Starred) for a in c.args) or any(k.arg is None for k in c.keywords):
        return "other"
    lit = lambda x: isinstance(x, ast.Constant)
    status = list(c.args) + [k.value for k in c.keywords if k.arg == "status_code"]
    if len(status) != 1 or not (lit(status[0]) and type(status[0].value) is int and status[0].value in REFUSING):
        return "other"
    for k in c.keywords:
        if k.arg == "status_code":
            continue
        if k.arg == "detail" and lit(k.value) and (k.value.value is None or isinstance(k.value.value, str)):
            continue
        if k.arg == "headers" and ((lit(k.value) and k.value.value is None) or (
                isinstance(k.value, ast.Dict) and None not in k.value.keys
                and all(lit(x) for x in list(k.value.keys) + list(k.value.values)))):
            continue
        return "other"
    return "refusing"


def rest_of_body(fn):
    """Whether what follows a callee's first statement is nothing, or one `return` of a literal (absence.rs
    `rest_of_body`)."""
    rest = fn.body[1:]
    return not rest or (len(rest) == 1 and isinstance(rest[0], ast.Return) and isinstance(rest[0].value, ast.Constant))


def keyword(call, name):
    return next((k.value for k in call.keywords if k.arg == name), None)


def literal_form(node, words):
    if node is None:
        return words[0], ""
    if isinstance(node, ast.Constant) and isinstance(node.value, str):
        return words[1], node.value
    return words[2], None


def not_whole(call):
    """Whether a call's argument list is read as not whole (mod.rs `arguments_whole`): from source, where a star
    argument is written, whose fact stands beyond the call's positional and keyword counts."""
    return any(isinstance(a, ast.Starred) for a in call.args) or any(k.arg is None for k in call.keywords)


def dep_list(call):
    node = keyword(call, "dependencies")
    if node is None:
        return "absent", 0, []
    if isinstance(node, ast.List) and not any(isinstance(e, ast.Starred) for e in node.elts):
        return "list_literal", len(node.elts), node.elts
    return "other", None, []


CARRIERS = ("cookie", "header", "query", "body", "path", "basic_password")


def casefold(t):
    """stdhttp's and fastapi's fold (declared_carrier.rs `casefold`)."""
    return "".join("ss" if c in "\u00df\u1e9e" else "s" if c == "\u017f" else c.lower() for c in t)


def carrier_name(carrier, name):
    """A header's name case-folded; any other carrier's as written."""
    return casefold(name) if carrier == "header" else name


def credentials_of(declaration):
    """The declaration's credentials as fastapi.declared_carrier reads them (declared_carrier.rs `read`): a list of
    (id, carrier, name), the text `none` read as none; `not_read` where present and not read whole, or the
    declaration no object; `not_given` where absent."""
    if not isinstance(declaration, dict):
        return "not_read"
    if "credentials" not in declaration:
        return "not_given"
    m = declaration["credentials"]
    if m == "none":
        return []
    if not isinstance(m, list):
        return "not_read"
    # read ENTRY BY ENTRY: an entry not of the form is passed over (None in its place), its gap written by `read`
    out = []
    for e in m:
        if not (isinstance(e, dict) and all(isinstance(e.get(k), str) for k in ("id", "carrier", "carrier_name"))
                and e["carrier"] in CARRIERS):
            out.append(None)
            continue
        out.append((e["id"], e["carrier"], carrier_name(e["carrier"], e["carrier_name"])))
    return out


def declared_word(creds, carrier, name):
    """declared_carrier.rs `word`."""
    if not isinstance(creds, list):
        return "unread"
    if any(c == carrier and n == carrier_name(carrier, name) for _, c, n in [x for x in creds if x is not None]):
        return "declared"
    # a place that matches no read entry reads unread wherever an entry was passed over
    return "unread" if None in creds else "undeclared"


def declared_fold(words):
    """declared_carrier.rs `fold`."""
    return ("none" if not words else "unread" if "unread" in words else "undeclared" if "undeclared" in words
            else "declared")


# the places and names the guards of the forms test in the last source read (`read`), in the order read
TESTED = []



def credential_for(carrier, name, i):
    """The one credential a guard-form case's declaration gains for a place and name its guard tests: the product's
    closed key set (records.py lines 193-195), its id, kind, carrier and carrier_name the case's own."""
    return {"id": "key-%d" % (i + 1), "kind": "api_key", "carrier": carrier, "carrier_name": name,
            "scheme_prefix": None, "keys": [], "identity_key": None, "state_keys": [], "elevation_keys": [],
            "second_factor_keys": [], "issuer": None, "verifier": None, "revocation": "none", "expiry": "unknown",
            "expiry_source": None, "read_site": None, "library": None, "key_source": None}


def carrier_case(name, want, routes, carrier, credentials, note):
    """A case of the declared carrier: an absence test's guard of one Header or Cookie parameter `x_key`, and the
    declaration's credentials as written here (None: the member absent)."""
    c = case(name, want, routes, (
        "from fastapi import Depends, FastAPI, HTTPException, %s\n\napp = FastAPI()\n\n\n"
        "async def guard(x_key=%s(None)):\n    if not x_key:\n        raise HTTPException(status_code=401, "
        "detail=\"no key\")\n    return 1\n\n\n" "@app.get(\"/items\")\nasync def items(user=Depends(guard)):\n"
        "    return {}\n" % (carrier, carrier)), note)
    c["credentials"] = credentials
    return c


CASES += [
    carrier_case("declared-header-not-declared", "not_established", {"GET /items": U}, "Header",
                 [credential_for("header", "x-api-token", 0)],
                 "the guard tests the header x-key; the declaration names the header x-api-token: carrier_not_declared"),
    carrier_case("declared-header-in-another-case", "not_established", {"GET /items": A}, "Header",
                 [credential_for("header", "X-Key", 0)],
                 "the declaration writes the header X-Key; the guard tests x-key: equal case-folded, it holds on the form"),
    carrier_case("declared-cookie-read-as-header", "not_established", {"GET /items": U}, "Header",
                 [credential_for("cookie", "x-key", 0)],
                 "the declaration names a cookie x-key; the guard tests the header x-key: carrier_not_declared"),
    carrier_case("declared-credentials-not-whole", "not_established", {"GET /items": O}, "Header",
                 [{"id": "key-1", "carrier": "header"}],
                 "an entry of credentials has no carrier_name: that entry is passed over with its gap and every other "
                 "entry read; the guard's place matches no read entry and an entry was passed over, so it reads "
                 "unread, never undeclared: the route open"),
    # one entry passed over beside one read entry that matches the guard's place, and beside one that
    # does not
    carrier_case("declared-entry-passed-over-beside-one-that-matches", "not_established", {"GET /items": A}, "Header",
                 [{"id": "key-0", "carrier": "header"}, credential_for("header", "x-key", 1)],
                 "two entries of credentials: the first has no carrier_name and is passed over with its gap; the "
                 "second, the header x-key, is read and matches the guard's place: declared, it holds on the form"),
    carrier_case("declared-entry-passed-over-beside-one-that-does-not", "not_established", {"GET /items": O},
                 "Header", [{"id": "key-0", "carrier": "header"}, credential_for("header", "x-api-token", 1)],
                 "two entries of credentials: the first has no carrier_name and is passed over with its gap; the "
                 "second, the header x-api-token, is read and does not match the guard's place x-key; an entry was "
                 "passed over, so the place reads unread, never undeclared: the route open"),
    carrier_case("declared-credentials-none", "not_established", {"GET /items": U}, "Header", "none",
                 "credentials the text none with a guard: no credential is declared, carrier_not_declared"),
    carrier_case("declared-cookie-as-written", "not_established", {"GET /items": A}, "Cookie",
                 [credential_for("cookie", "x_key", 0)],
                 "a declared cookie x_key, compared as written to the guard's cookie x_key: it holds on the form"),
    carrier_case("declared-cookie-in-another-case", "not_established", {"GET /items": U}, "Cookie",
                 [credential_for("cookie", "X_Key", 0)],
                 "a declared cookie X_Key: a cookie's name is not folded, carrier_not_declared"),
    carrier_case("declared-credentials-absent", "not_established", {"GET /items": O}, "Header", None,
                 "no member credentials: its gap, the route open"),
    dict(case("guard-returns-the-exception", "not_established", {"GET /items": O},
              "from fastapi import Depends, FastAPI, HTTPException, Request\n"
              "\n"
              "app = FastAPI()\n"
              "\n"
              "\n"
              "async def guard(request: Request):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        return HTTPException(status_code=401, detail=\"no key\")\n"
              "    return 1\n"
              "\n"
              "\n"
              "async def tenant():\n"
              "    return 7\n"
              "\n"
              "\n"
              "@app.get(\"/items\")\n"
              "async def items(user=Depends(guard), t=Depends(tenant)):\n"
              "    return {}\n",
              "the guard returns the HTTPException where the control raises it: a refusal that does not stop "
              "the request is no guard, so the route reads open and nothing is established",
              more={"requirements.txt": "fastapi==0.162.0\n"
                                       "starlette==1.10.0\n"}),
         declaration_text="{\n"
                          " \"schema\": \"assure.identity.declaration/v1\",\n"
                          " \"id\": \"case-guard-returns-the-exception\",\n"
                          " \"stack\": \"python/fastapi\",\n"
                          " \"app_roots\": [\n"
                          "  \"app\"\n"
                          " ],\n"
                          " \"credentials\": [\n"
                          "  {\n"
                          "   \"id\": \"key-1\",\n"
                          "   \"kind\": \"api_key\",\n"
                          "   \"carrier\": \"header\",\n"
                          "   \"carrier_name\": \"x-key\",\n"
                          "   \"scheme_prefix\": null,\n"
                          "   \"keys\": [],\n"
                          "   \"identity_key\": null,\n"
                          "   \"state_keys\": [],\n"
                          "   \"elevation_keys\": [],\n"
                          "   \"second_factor_keys\": [],\n"
                          "   \"issuer\": null,\n"
                          "   \"verifier\": null,\n"
                          "   \"revocation\": \"none\",\n"
                          "   \"expiry\": \"unknown\",\n"
                          "   \"expiry_source\": null,\n"
                          "   \"read_site\": null,\n"
                          "   \"library\": null,\n"
                          "   \"key_source\": null\n"
                          "  }\n"
                          " ],\n"
                          " \"requirements_file\": \"requirements.md\",\n"
                          " \"interpreter_release\": \"3.14.8\",\n"
                          " \"libraries\": [\n"
                          "  {\n"
                          "   \"name\": \"fastapi\",\n"
                          "   \"version\": \"0.162.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:1\"\n"
                          "  },\n"
                          "  {\n"
                          "   \"name\": \"starlette\",\n"
                          "   \"version\": \"1.10.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:2\"\n"
                          "  }\n"
                          " ]\n"
                          "}\n"),
    dict(case("guard-returns-a-401-response", "not_established", {"GET /items": O},
              "from fastapi import Depends, FastAPI, HTTPException, Request\n"
              "from fastapi.responses import JSONResponse\n"
              "\n"
              "app = FastAPI()\n"
              "\n"
              "\n"
              "async def guard(request: Request):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        return JSONResponse(status_code=401, content={})\n"
              "    return 1\n"
              "\n"
              "\n"
              "async def tenant():\n"
              "    return 7\n"
              "\n"
              "\n"
              "@app.get(\"/items\")\n"
              "async def items(user=Depends(guard), t=Depends(tenant)):\n"
              "    return {}\n",
              "the guard returns a JSONResponse with status 401 where the control raises: a response returned "
              "from a dependency does not stop the request, so the route reads open and nothing is established",
              more={"requirements.txt": "fastapi==0.162.0\n"
                                       "starlette==1.10.0\n"}),
         declaration_text="{\n"
                          " \"schema\": \"assure.identity.declaration/v1\",\n"
                          " \"id\": \"case-guard-returns-a-401-response\",\n"
                          " \"stack\": \"python/fastapi\",\n"
                          " \"app_roots\": [\n"
                          "  \"app\"\n"
                          " ],\n"
                          " \"credentials\": [\n"
                          "  {\n"
                          "   \"id\": \"key-1\",\n"
                          "   \"kind\": \"api_key\",\n"
                          "   \"carrier\": \"header\",\n"
                          "   \"carrier_name\": \"x-key\",\n"
                          "   \"scheme_prefix\": null,\n"
                          "   \"keys\": [],\n"
                          "   \"identity_key\": null,\n"
                          "   \"state_keys\": [],\n"
                          "   \"elevation_keys\": [],\n"
                          "   \"second_factor_keys\": [],\n"
                          "   \"issuer\": null,\n"
                          "   \"verifier\": null,\n"
                          "   \"revocation\": \"none\",\n"
                          "   \"expiry\": \"unknown\",\n"
                          "   \"expiry_source\": null,\n"
                          "   \"read_site\": null,\n"
                          "   \"library\": null,\n"
                          "   \"key_source\": null\n"
                          "  }\n"
                          " ],\n"
                          " \"requirements_file\": \"requirements.md\",\n"
                          " \"interpreter_release\": \"3.14.8\",\n"
                          " \"libraries\": [\n"
                          "  {\n"
                          "   \"name\": \"fastapi\",\n"
                          "   \"version\": \"0.162.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:1\"\n"
                          "  },\n"
                          "  {\n"
                          "   \"name\": \"starlette\",\n"
                          "   \"version\": \"1.10.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:2\"\n"
                          "  }\n"
                          " ]\n"
                          "}\n"),
    dict(case("decorator-logs-and-calls-through", "not_established", {"GET /items": O},
              "import functools\n"
              "import logging\n"
              "\n"
              "from fastapi import Depends, FastAPI, HTTPException, Request\n"
              "\n"
              "app = FastAPI()\n"
              "\n"
              "\n"
              "async def guard(request: Request):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        raise HTTPException(status_code=401, detail=\"no key\")\n"
              "    return 1\n"
              "\n"
              "\n"
              "def logs_refusal(handler):\n"
              "    @functools.wraps(handler)\n"
              "    async def wrapper(request: Request, *args, **kwargs):\n"
              "        if request.headers.get(\"x-key\") is None:\n"
              "            logging.getLogger(__name__).warning(\"refused: no key\")\n"
              "        return await handler(request, *args, **kwargs)\n"
              "    return wrapper\n"
              "\n"
              "\n"
              "async def tenant():\n"
              "    return 7\n"
              "\n"
              "\n"
              "@app.get(\"/items\")\n"
              "@logs_refusal\n"
              "async def items(request: Request, t=Depends(tenant)):\n"
              "    return {}\n",
              "the route's guard is taken away; a decorator of the project's own logs a refusal where the "
              "header is missing and calls the handler all the same: no guard is credited, the route reads open",
              more={"requirements.txt": "fastapi==0.162.0\n"
                                       "starlette==1.10.0\n"}),
         declaration_text="{\n"
                          " \"schema\": \"assure.identity.declaration/v1\",\n"
                          " \"id\": \"case-decorator-logs-and-calls-through\",\n"
                          " \"stack\": \"python/fastapi\",\n"
                          " \"app_roots\": [\n"
                          "  \"app\"\n"
                          " ],\n"
                          " \"credentials\": [\n"
                          "  {\n"
                          "   \"id\": \"key-1\",\n"
                          "   \"kind\": \"api_key\",\n"
                          "   \"carrier\": \"header\",\n"
                          "   \"carrier_name\": \"x-key\",\n"
                          "   \"scheme_prefix\": null,\n"
                          "   \"keys\": [],\n"
                          "   \"identity_key\": null,\n"
                          "   \"state_keys\": [],\n"
                          "   \"elevation_keys\": [],\n"
                          "   \"second_factor_keys\": [],\n"
                          "   \"issuer\": null,\n"
                          "   \"verifier\": null,\n"
                          "   \"revocation\": \"none\",\n"
                          "   \"expiry\": \"unknown\",\n"
                          "   \"expiry_source\": null,\n"
                          "   \"read_site\": null,\n"
                          "   \"library\": null,\n"
                          "   \"key_source\": null\n"
                          "  }\n"
                          " ],\n"
                          " \"requirements_file\": \"requirements.md\",\n"
                          " \"interpreter_release\": \"3.14.8\",\n"
                          " \"libraries\": [\n"
                          "  {\n"
                          "   \"name\": \"fastapi\",\n"
                          "   \"version\": \"0.162.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:1\"\n"
                          "  },\n"
                          "  {\n"
                          "   \"name\": \"starlette\",\n"
                          "   \"version\": \"1.10.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:2\"\n"
                          "  }\n"
                          " ]\n"
                          "}\n"),
    dict(case("middleware-under-a-flag", "not_established", {"GET /items": M},
              "import os\n"
              "\n"
              "from fastapi import Depends, FastAPI, HTTPException, Request\n"
              "from fastapi.responses import JSONResponse\n"
              "\n"
              "app = FastAPI()\n"
              "\n"
              "\n"
              "if os.environ.get(\"REQUIRE_KEY\"):\n"
              "    @app.middleware(\"http\")\n"
              "    async def require_key(request: Request, call_next):\n"
              "        if request.headers.get(\"x-key\") is None:\n"
              "            return JSONResponse(status_code=401, content={})\n"
              "        return await call_next(request)\n"
              "\n"
              "\n"
              "async def guard(request: Request):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        raise HTTPException(status_code=401, detail=\"no key\")\n"
              "    return 1\n"
              "\n"
              "\n"
              "async def tenant():\n"
              "    return 7\n"
              "\n"
              "\n"
              "@app.get(\"/items\")\n"
              "async def items(t=Depends(tenant)):\n"
              "    return {}\n",
              "the route's guard is taken away; a middleware that refuses a request without the header is added "
              "only under an if on an environment variable: no middleware is credited, the route reads "
              "middleware_not_read",
              more={"requirements.txt": "fastapi==0.162.0\n"
                                       "starlette==1.10.0\n"}),
         declaration_text="{\n"
                          " \"schema\": \"assure.identity.declaration/v1\",\n"
                          " \"id\": \"case-middleware-under-a-flag\",\n"
                          " \"stack\": \"python/fastapi\",\n"
                          " \"app_roots\": [\n"
                          "  \"app\"\n"
                          " ],\n"
                          " \"credentials\": [\n"
                          "  {\n"
                          "   \"id\": \"key-1\",\n"
                          "   \"kind\": \"api_key\",\n"
                          "   \"carrier\": \"header\",\n"
                          "   \"carrier_name\": \"x-key\",\n"
                          "   \"scheme_prefix\": null,\n"
                          "   \"keys\": [],\n"
                          "   \"identity_key\": null,\n"
                          "   \"state_keys\": [],\n"
                          "   \"elevation_keys\": [],\n"
                          "   \"second_factor_keys\": [],\n"
                          "   \"issuer\": null,\n"
                          "   \"verifier\": null,\n"
                          "   \"revocation\": \"none\",\n"
                          "   \"expiry\": \"unknown\",\n"
                          "   \"expiry_source\": null,\n"
                          "   \"read_site\": null,\n"
                          "   \"library\": null,\n"
                          "   \"key_source\": null\n"
                          "  }\n"
                          " ],\n"
                          " \"requirements_file\": \"requirements.md\",\n"
                          " \"interpreter_release\": \"3.14.8\",\n"
                          " \"libraries\": [\n"
                          "  {\n"
                          "   \"name\": \"fastapi\",\n"
                          "   \"version\": \"0.162.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:1\"\n"
                          "  },\n"
                          "  {\n"
                          "   \"name\": \"starlette\",\n"
                          "   \"version\": \"1.10.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:2\"\n"
                          "  }\n"
                          " ]\n"
                          "}\n"),
    dict(case("middleware-without-a-flag", "not_established", {"GET /items": M},
              "import os\n"
              "\n"
              "from fastapi import Depends, FastAPI, HTTPException, Request\n"
              "from fastapi.responses import JSONResponse\n"
              "\n"
              "app = FastAPI()\n"
              "\n"
              "\n"
              "@app.middleware(\"http\")\n"
              "async def require_key(request: Request, call_next):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        return JSONResponse(status_code=401, content={})\n"
              "    return await call_next(request)\n"
              "\n"
              "\n"
              "async def guard(request: Request):\n"
              "    if request.headers.get(\"x-key\") is None:\n"
              "        raise HTTPException(status_code=401, detail=\"no key\")\n"
              "    return 1\n"
              "\n"
              "\n"
              "async def tenant():\n"
              "    return 7\n"
              "\n"
              "\n"
              "@app.get(\"/items\")\n"
              "async def items(t=Depends(tenant)):\n"
              "    return {}\n",
              "the twin of middleware-under-a-flag: the same middleware added with no if. The line credits no "
              "middleware added this way, so it reads middleware_not_read as its flagged twin does; a later "
              "change that credits one turns this case and must show the flagged one still not holding",
              more={"requirements.txt": "fastapi==0.162.0\n"
                                       "starlette==1.10.0\n"}),
         declaration_text="{\n"
                          " \"schema\": \"assure.identity.declaration/v1\",\n"
                          " \"id\": \"case-middleware-without-a-flag\",\n"
                          " \"stack\": \"python/fastapi\",\n"
                          " \"app_roots\": [\n"
                          "  \"app\"\n"
                          " ],\n"
                          " \"credentials\": [\n"
                          "  {\n"
                          "   \"id\": \"key-1\",\n"
                          "   \"kind\": \"api_key\",\n"
                          "   \"carrier\": \"header\",\n"
                          "   \"carrier_name\": \"x-key\",\n"
                          "   \"scheme_prefix\": null,\n"
                          "   \"keys\": [],\n"
                          "   \"identity_key\": null,\n"
                          "   \"state_keys\": [],\n"
                          "   \"elevation_keys\": [],\n"
                          "   \"second_factor_keys\": [],\n"
                          "   \"issuer\": null,\n"
                          "   \"verifier\": null,\n"
                          "   \"revocation\": \"none\",\n"
                          "   \"expiry\": \"unknown\",\n"
                          "   \"expiry_source\": null,\n"
                          "   \"read_site\": null,\n"
                          "   \"library\": null,\n"
                          "   \"key_source\": null\n"
                          "  }\n"
                          " ],\n"
                          " \"requirements_file\": \"requirements.md\",\n"
                          " \"interpreter_release\": \"3.14.8\",\n"
                          " \"libraries\": [\n"
                          "  {\n"
                          "   \"name\": \"fastapi\",\n"
                          "   \"version\": \"0.162.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:1\"\n"
                          "  },\n"
                          "  {\n"
                          "   \"name\": \"starlette\",\n"
                          "   \"version\": \"1.10.0\",\n"
                          "   \"lock_locator\": \"requirements.txt:2\"\n"
                          "  }\n"
                          " ]\n"
                          "}\n"),
]


def middleware_word(ov, v, facts):
    """route.rs `middleware`: none where the application's surface is registrations_only and its arguments none;
    added where a middleware fact (an add_middleware call, a middleware decorator) has that application as its
    owner; unread else, and where the route's owner is no application."""
    if ov is None:
        return "unread"
    if ov["surface_form"] == "registrations_only" and ov["arguments_form"] == "none":
        return "none"
    if any(f["kind"] == "fastapi.middleware" and f["values"].get("owner_kind") == "fastapi.application"
           and f["values"].get("owner") == v["owner"] for f in facts):
        return "added"
    return "unread"


def middleware_alone_word(own, f, facts):
    """route.rs `middleware_alone`: guard_row_form where the route's form is outside the rows' only because its
    application adds a middleware (an add_middleware call, a middleware decorator, a `middleware=` argument) and
    with it set aside the form is the guard-form row's; no else; unread where the owner is no application or the
    surface so read is not told."""
    v = f["values"]
    if own is None:
        return "unread"
    if v["route_form"] != "outside_form":
        return "no"
    call = own["_call"]
    keyword = any(k.arg == "middleware" for k in call.keywords)
    none_beside = not call.args and all(k.arg == "middleware" for k in call.keywords)
    if not keyword and middleware_word(own["values"], v, facts) != "added":
        return "no"
    if own["_surface_beside"] != "registrations_only":
        return "no" if own["_surface_beside"] == "other" else "unread"
    if not none_beside:
        return "no"
    return "guard_row_form" if f["_form_beside"] == "guard_row_form" else "no"


def release_word(declaration):
    """route.rs `release_word`: the declaration's top-level `interpreter_release`."""
    if not isinstance(declaration, dict):
        return "unread"
    if "interpreter_release" not in declaration:
        return "not_stated"
    r = declaration["interpreter_release"]
    return "stated" if isinstance(r, str) and re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", r, flags=re.ASCII) else "unread"


def read(files, declaration, switch=None):
    creds = credentials_of(declaration)
    del TESTED[:]
    mods, facts, gaps, in_body = [], [], [], []
    for path in sorted(files):
        if not path.endswith(".py"):
            continue
        not_told = (switch or {}).get("child_not_known")
        if path == not_told or (isinstance(not_told, list) and path in not_told):
            # a case of handed facts: a fact of a kind the makers gather children from is not known in this file,
            # or a gap of the half makes it a file not told (a list: each of these files)
            gaps.append({"kind": "syn.gap", "construct": "fastapi.python_fact_not_known", "extent": "file",
                         "withholds_path": path, "gap_reason": "unread"})
            continue
        try:
            tree = ast.parse(files[path])
            # a write to the interpreter's modules table (`sys.modules[K] = V`, of the forms these cases write), or a
            # write to a module through its entry there (`setattr(sys.modules[K], N, V)`, likewise `delattr`): the
            # import system is changed, and the Python half tells no fact of the file
            def entry(t):
                return (isinstance(t, ast.Subscript) and isinstance(t.value, ast.Attribute)
                        and t.value.attr == "modules" and isinstance(t.value.value, ast.Name)
                        and t.value.value.id == "sys")
            if any((isinstance(n, (ast.Assign, ast.AugAssign)) and any(
                    entry(t) for t in (n.targets if isinstance(n, ast.Assign) else [n.target])))
                   or (isinstance(n, ast.Call) and isinstance(n.func, ast.Name)
                       and n.func.id in ("setattr", "delattr") and n.args and entry(n.args[0]))
                   for n in ast.walk(tree)):
                gaps.append({"kind": "syn.gap", "construct": "fastapi.python_fact_not_known", "extent": "file",
                             "withholds_path": path, "gap_reason": "unread"})
                continue
            mods.append(Module(path, tree))
        except SyntaxError:
            gaps.append({"kind": "syn.gap", "construct": "fastapi.registration_unread", "extent": "file",
                         "withholds_path": path})
    bypath = {m.path: m for m in mods}
    byname = {m.name: m for m in mods}
    # AN IMPORT NAME THE INPUT ITSELF MAY ANSWER (the import target's maker, pysyn/imports.rs, its rule of a
    # name below the top, `module_below_top`): an absolute import of a module M that meets no read file from the
    # top, where some folder below the top that leads a file of the input, taken as if names started there, makes
    # M meet a read file as a module or as a package's initialiser, or makes M's leading parts meet a read file as
    # a module, or names a folder on the way that holds a read file: the target is written not known, and so is
    # each name that import binds. Which module the name reaches turns on the import path, which the files do not
    # say. Only the names that import binds are not told; every other name of the module is read as before
    read_paths = set(bypath)
    starts = sorted({"/".join(p.split("/")[:i]) for p in read_paths for i in range(1, p.count("/") + 1)})

    def meets(folder, mod):
        parts, pre = mod.split("."), (folder + "/" if folder else "")
        for i in range(1, len(parts) + 1):
            stem = pre + "/".join(parts[:i])
            if stem + ".py" in read_paths or stem + "/__init__.py" in read_paths:
                return True
            if i == len(parts) and any(p.startswith(stem + "/") for p in read_paths):
                return True
        return False

    for m in mods:
        for st in ast.walk(m.tree):
            mods_named = ([(a.name, [(a.asname or a.name).split(".")[0]]) for a in st.names]
                          if isinstance(st, ast.Import) else
                          [(st.module, [a.asname or a.name for a in st.names])]
                          if isinstance(st, ast.ImportFrom) and st.level == 0 and st.module else [])
            for mod, bound in mods_named:
                if not meets("", mod) and any(meets(f, mod) for f in starts):
                    m.untold.update(bound)
    # A TOP-LEVEL NAME NOBODY CAN NAME AS A LIBRARY, IMPORTED ONLY FOR ITS EFFECT (the import target's maker,
    # pysyn/imports.rs, its rule of that name): an absolute import of a module that meets no read file, whose first
    # part is neither a module of the interpreter's library by the tree's pinned list nor a package the declaration
    # names as a library, is written not known where its statement is effect-only: a star import, a dynamic site in
    # the file (`dynamic`, the forms these cases write), or no name the statement binds read in the file (a load of
    # that name, of the forms these cases write); each name that import binds is then not told
    libs = {re.sub(r"[-_.]+", "-", it["name"].lower()) for it in (declaration.get("libraries") or [])
            if isinstance(declaration, dict) and isinstance(it, dict) and isinstance(it.get("name"), str)} \
        if isinstance(declaration, dict) and isinstance(declaration.get("libraries"), list) else set()
    for m in mods:
        loads = {n.id for n in ast.walk(m.tree) if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load)}
        for st in ast.walk(m.tree):
            if isinstance(st, ast.Import):
                stmt = [(a.name, (a.asname or a.name).split(".")[0]) for a in st.names]
            elif isinstance(st, ast.ImportFrom) and st.level == 0 and st.module:
                stmt = [(st.module, a.asname or a.name) for a in st.names]
            else:
                continue
            star = any(b == "*" for _, b in stmt)
            used = any(b in loads for _, b in stmt)
            # a load reads the statement's binding only where the scope that binds the name binds it exactly once:
            # a statement of the module's own scope whose every name the module binds more than once (a `del` and
            # the import again) is read by no load as that statement's, so it shows no use. Its target is then
            # not known too; and since no load reads the name it binds, no call is a call of it (`unread_import`)
            own = any(st is x for x in m.flat(m.tree.body))
            read_once = any(b in loads and (not own or m.count.get(b) == 1) for _, b in stmt)
            for mod, b in stmt:
                top = mod.split(".")[0]
                if (not meets("", mod) and top not in LIBRARY_NAMES
                        and re.sub(r"[-_.]+", "-", top.lower()) not in libs):
                    if star or m.dynamic or not used:
                        m.untold.add(b)
                    elif not read_once:
                        m.unread_import.add(b)
    for o in mods:
        for form, mod, imported in o.every_import:
            if form == "from" and mod in byname:
                byname[mod].taken.add(imported)
    made, seen = {}, set()                                   # (path, name) -> a construction; defs already read
    # the declared public list: read only where the declaration is one object and the member is absent or a list
    # whose every item is an object with a text method and a text path; else the member is not read, whole
    one_object = isinstance(declaration, dict) and not (switch or {}).get("declaration_not_one_object")
    # a case of handed facts whose steps are handed another declaration names its public list in `switch`
    public = ((switch or {}).get("public_routes", declaration.get("public_routes")) if one_object else None)
    of_form = isinstance(public, list) and all(
        isinstance(e, dict) and isinstance(e.get("method"), str) and isinstance(e.get("path"), str) for e in public)
    public_gap = ("fastapi.declaration_not_one_object" if not one_object else
                  None if "public_routes" not in declaration or of_form else "fastapi.public_list_not_of_type")
    public_list = None if public_gap else "declared" if of_form else "absent"
    # THE DECLARED KIND's OWN GAP, at the input's extent, where the member is not read: the list is then withheld
    # and no reader takes it as whole and empty, whether the input holds a route or none. It is kept apart from
    # the gaps of files, which make the surface unread: this gap is of the declaration. Each route says it too, its
    # `public_list` null under the same construct (`field_gaps`)
    declared_gaps = [{"kind": "syn.gap", "construct": public_gap, "extent": "input",
                      "withholds_kind": "fastapi.declared_public_route", "gap_reason": "unread"}] if public_gap else []

    def construction(m, call, kind):
        stmt = next((s for s in m.tree.body if isinstance(s, ast.Assign) and s.value is call and len(s.targets) == 1
                     and isinstance(s.targets[0], ast.Name)), None)
        name = stmt.targets[0].id if stmt else None
        v = {"call": {"kind": "syn.call", "at": at(m.path, call)},
             "bound_form": "module_name" if stmt else "other", "name": name}
        if kind == "fastapi.application":
            v["module_form"] = "package_init" if m.is_init else "module"
            v["names_form"] = "row_form" if m.bare(call.func, "FastAPI") else "other"
        f = {"kind": kind, "at": at(m.path, call), "values": v, "_m": m, "_name": name, "_call": call,
             "_once": name is not None and m.count.get(name) == 1}
        if f["_once"]:
            made[(m.path, name)] = f
        return f

    def owner_of(m, node):
        f = made.get((m.path, node.id)) if isinstance(node, ast.Name) else None
        if f is None:
            return {"owner_form": "unread", "owner_kind": None, "owner": None}, None
        return {"owner_form": f["kind"].split(".")[1], "owner_kind": f["kind"],
                "owner": {"kind": f["kind"], "at": f["at"]}}, f

    def marker(m, node):
        if isinstance(node, ast.Call) and m.is_(node.func, "Security"):
            return "security"
        if isinstance(node, ast.Call) and m.is_(node.func, "Depends"):
            one = len(node.args) == 1 and not node.keywords and isinstance(node.args[0], ast.Name)
            return "depends_one_name" if one else "depends_other"
        return "other"

    def callee_of(m, name):
        """The module that holds the callee, its def or class, and how the name reaches it."""
        if name is None or m.count.get(name) != 1:
            return None, None, "unread"
        if name in m.defs:
            return m, m.defs[name], "same_module"
        if name in m.rel:
            sm = bypath.get(m.rel[name][0])
            orig = m.rel[name][1]
            if sm is not None and sm.count.get(orig) == 1 and orig in sm.defs:
                return sm, sm.defs[orig], "relative_import"
        return None, None, "unread"

    def dependency(m, node, site, holder_kind, holder, parameter, index, annotation):
        mf = marker(m, node)
        cm, c, reach = callee_of(m, node.args[0].id if mf == "depends_one_name" else None)
        v = {"site_form": site, "holder_kind": holder_kind, "holder": holder, "parameter": parameter, "index": index,
             "annotation_form": annotation, "marker_form": mf,
             "callee_form": ("unread" if c is None else "class" if isinstance(c, ast.ClassDef) else
                             "top_level_async_def" if isinstance(c, ast.AsyncFunctionDef) else "top_level_def"),
             "callee": {"kind": "syn.definition", "at": at(cm.path, c)} if c is not None else None,
             "callee_reach": reach,
             "callee_decorators": len(c.decorator_list) if c is not None else None}
        fn = c if isinstance(c, (ast.FunctionDef, ast.AsyncFunctionDef)) else None
        if fn is None:
            v["callee_parameter_form"] = "unread" if c is None else "other"
            v["body_form"], v["header_name_form"], v["raise_form"] = "unread", "none", "unread"
            v["raises"] = None if c is None else 0
            v["error_values"] = v["header_values"] = "unread"
        else:
            a = fn.args
            n = len(a.posonlyargs) + len(a.args) + len(a.kwonlyargs) + bool(a.vararg) + bool(a.kwarg)
            request = (n == 1 and len(a.args) == 1 and a.args[0].arg == "request" and not a.defaults
                       and a.args[0].annotation is not None and cm.is_(a.args[0].annotation, "Request"))
            v["callee_parameter_form"] = "none" if n == 0 else "request_annotated" if request else "other"
            # one parameter with a default, not `request`: what the bearer scheme hands it (list D's guard)
            if n == 1 and not request and (a.args or a.kwonlyargs) and (
                    a.args[0].arg if a.args else a.kwonlyargs[0].arg) != "request" and (
                    a.defaults or (a.kwonlyargs and a.kw_defaults[0] is not None)):
                v["callee_parameter_form"] = (bearer_parameter(cm, a.args[0], a.defaults[0]) if a.args
                                              else "other")
            header_names = []
            if v["callee_parameter_form"] == "proof_from_bearer_scheme":
                v["body_form"], v["raise_form"], v["raises"] = read_decode(cm, fn, a.args[0].arg)
                v["header_name_form"], v["error_values"], v["header_values"] = "none", "unread", "unread"
            else:
                (v["body_form"], v["raise_form"], v["header_name_form"], v["raises"], errors,
                 keys, header_names) = body_of(cm, fn, "request" if request else None)
                v["error_values"], v["header_values"] = errors or "unread", keys or "unread"
        # every use of the callee's name in the site's module is the one argument of a Depends call, and no
        # from-import of the input takes the name from that module
        name = node.args[0].id if mf == "depends_one_name" else None
        args = {id(x.args[0]) for x in ast.walk(m.tree) if isinstance(x, ast.Call) and marker(m, x) == "depends_one_name"}
        v["callee_uses"] = ("unread" if c is None else "depends_only" if name not in m.taken and all(
            id(x) in args for x in ast.walk(m.tree) if isinstance(x, ast.Name) and x.id == name
            and isinstance(x.ctx, ast.Load)) else "other")
        v["callee_returns_annotated"] = None if c is None else fn is not None and fn.returns is not None
        if fn is None:
            v["names_form"] = "unread"
        else:
            notes = [p.annotation for p in fn.args.posonlyargs + fn.args.args + fn.args.kwonlyargs
                     if p.annotation is not None and cm.is_(p.annotation, "Request")]
            errors = [x.exc.func for x in own_nodes(fn) if isinstance(x, ast.Raise) and isinstance(x.exc, ast.Call)
                      and cm.is_(x.exc.func, "HTTPException")]
            v["names_form"] = ("row_form" if isinstance(node, ast.Call) and m.bare(node.func, "Depends")
                               and all(cm.bare(x, "Request") for x in notes)
                               and all(cm.bare(x, "HTTPException") for x in errors) else "other")
        # a callee whose own lines read a name an import binds whose target the input itself may answer: its body
        # is not read, under one gap of the dependency's fact naming body_form (dependency.rs, `name_not_told`)
        untold_body = fn is not None and any(isinstance(x, ast.Name) and x.id in cm.untold for x in ast.walk(fn))
        if untold_body:
            v["body_form"], v["raise_form"], v["header_name_form"], v["names_form"] = "unread", "unread", "none", "unread"
        common = (site == "parameter_default" and mf == "depends_one_name" and v["callee_decorators"] == 0
                  and v["callee_returns_annotated"] is False and v["names_form"] == "row_form")
        if (common and annotation == "none" and v["callee_form"] == "top_level_async_def" and reach == "same_module"
                and v["callee_uses"] == "depends_only"
                and v["callee_parameter_form"] in ("none", "request_annotated") and v["body_form"] == "guard_row_list"
                and v["raise_form"] in ("raises_guard_row_form", "raises_test_misses_a_value", "no_raise")):
            v["guard_form"] = "guard_row_form"
        elif (common and annotation == "none" and v["callee_form"] in ("top_level_async_def", "top_level_def")
              and reach == "same_module" and v["callee_uses"] == "depends_only"
              and v["callee_parameter_form"] == "proof_from_bearer_scheme" and v["body_form"] == "decode_row_list"
              and v["raise_form"] == "returns_after_decode"):
            v["guard_form"] = "decode_row_form"
        elif (common and annotation == "one_name" and v["callee_form"] == "top_level_def"
              and reach == "relative_import" and v["callee_parameter_form"] == "request_annotated"
              and v["body_form"] == "rung_row_list" and v["raise_form"] == "raises_rung_row_form"):
            v["guard_form"] = "rung_row_form"
        else:
            v["guard_form"] = "outside_form"
        # the absence test's words (absence.rs), and its word of the dependency
        if c is None:
            ab = ("unread", "unread", "unread", "unread", "unread", None)
        elif fn is None:
            ab = ("other", "no_carrier", "unread", "unread", "unread", False)
        else:
            ab = absence_of(cm, fn)
        if untold_body:
            ab = ("unread", "unread", "unread", "unread", "unread", ab[5])
        (v["carrier_form"], v["carrier_default"], v["first_test"], v["test_body"], v["test_raise"],
         v["callee_generator"]) = ab
        shaped = (site == "parameter_default" and mf == "depends_one_name"
                  and annotation == "none" and v["callee_decorators"] == 0
                  and v["callee_form"] in ("top_level_async_def", "top_level_def")
                  and reach == "same_module" and v["callee_uses"] == "depends_only"
                  and v["callee_generator"] is False and v["carrier_form"] in ("header", "cookie", "query")
                  and v["carrier_default"] in ("required", "none_literal", "empty_text")
                  and v["test_body"] == "one_raise"
                  and v["test_raise"] == "refusing")
        # dependency.rs: a guard credited but that its first test misses a value reads a word of its own
        v["absence_form"] = ("credited" if shaped and v["first_test"] in ("absent_true", "all_but_one_literal") else
                             "test_misses_a_value" if shaped and v["first_test"] in ("none_only", "absent_false") else
                             "outside_form")
        # THE DECLARED CARRIER at the two places that read a carrier's name (declared_carrier.rs, dependency.rs)
        if c is None or untold_body:
            v["header_declared"] = v["carrier_declared"] = "unread"
        elif fn is None:
            v["header_declared"] = v["carrier_declared"] = "none"
        else:
            v["header_declared"] = ("unread" if v["body_form"] == "unread" else
                                    declared_fold([declared_word(creds, "header", k) for k in header_names]))
            one = (fn.args.args + fn.args.kwonlyargs)[:1]
            v["carrier_declared"] = (
                "unread" if v["carrier_form"] == "unread" else
                "none" if v["carrier_form"] not in ("header", "cookie", "query") else
                declared_word(creds, "header", one[0].arg.replace("_", "-")) if v["carrier_form"] == "header" else
                declared_word(creds, v["carrier_form"], one[0].arg))
            # what a guard of the forms tests, for the declaration a case is handed (`credential_for`)
            if v.get("guard_form") == "guard_row_form":
                TESTED.extend(("header", casefold(k)) for k in header_names)
            if v["absence_form"] == "credited":
                TESTED.append(("header", casefold(one[0].arg.replace("_", "-"))) if v["carrier_form"] == "header"
                              else (v["carrier_form"], one[0].arg))
        order = ("site_form", "holder_kind", "holder", "parameter", "index", "annotation_form", "marker_form",
                 "callee_form", "callee", "callee_reach", "callee_uses", "callee_returns_annotated", "names_form",
                 "callee_decorators", "callee_parameter_form", "body_form",
                 "header_name_form", "guard_form", "raise_form", "error_values", "header_values", "raises",
                 "carrier_form", "carrier_default", "first_test", "test_body", "test_raise", "callee_generator",
                 "absence_form", "header_declared", "carrier_declared")
        return {"kind": "fastapi.dependency", "at": at(m.path, node), "values": {k: v[k] for k in order},
                "_untold_body": untold_body}

    def annotation_of(p):
        return "none" if p.annotation is None else "one_name" if isinstance(p.annotation, ast.Name) else "other"

    def param_deps(m, d):
        out, a = [], d.args
        positional = a.posonlyargs + a.args
        pairs = list(zip(positional[len(positional) - len(a.defaults):], a.defaults)) + [
            (p, dv) for p, dv in zip(a.kwonlyargs, a.kw_defaults) if dv is not None]
        every = positional + ([a.vararg] if a.vararg else []) + a.kwonlyargs + ([a.kwarg] if a.kwarg else [])
        holder = {"kind": "syn.definition", "at": at(m.path, d)}
        for p, dv in pairs:
            if marker(m, dv) != "other":
                out.append(dependency(m, dv, "parameter_default", "syn.definition", holder, p.arg, every.index(p),
                                      annotation_of(p)))
        for p in every:
            for n in ast.walk(p.annotation) if p.annotation is not None else []:
                if marker(m, n) != "other":
                    out.append(dependency(m, n, "parameter_annotation", "syn.definition", holder, p.arg,
                                          every.index(p), annotation_of(p)))
        return out

    def list_deps(m, call, items, site):
        holder = {"kind": "syn.call", "at": at(m.path, call)}
        return [dependency(m, e, site, "syn.call", holder, None, i, "not_a_parameter") for i, e in enumerate(items)]

    def routes(m, call, form, d):
        attr = call.func.attr
        o, own = owner_of(m, call.func.value)
        whole = not not_whole(call)
        if form == "method_call":
            e = (call.args[1] if len(call.args) > 1 else keyword(call, "endpoint")) if whole else None
            d = m.defs.get(e.id) if isinstance(e, ast.Name) and m.count.get(e.id) == 1 else None
            d = d if isinstance(d, (ast.FunctionDef, ast.AsyncFunctionDef)) else None
        path_form, text = (literal_form(call.args[0] if call.args else keyword(call, "path"),
                                        ("absent", "str_literal", "other")) if whole else ("other", None))
        text = text if path_form == "str_literal" else None
        v = dict(o, registration_form=form, attribute=attr, path_form=path_form, path_template=text,
                 path_text_form=path_text_form(text),
                 arguments_form="path_only" if form == "decorator" and len(call.args) == 1 and not call.keywords
                 and not isinstance(call.args[0], ast.Starred) else "other", public_list=public_list)
        v["dependencies_form"], v["dependencies"], items = dep_list(call) if whole else ("other", None, [])
        top = d is not None and d in m.tree.body
        is_def = isinstance(d, (ast.FunctionDef, ast.AsyncFunctionDef))
        if not is_def and not any(g.get("construct") == "fastapi.dependencies_unseen"
                                  and g["withholds_path"] == m.path for g in gaps):
            # the handler is not read, or is no function (a class under a registering decorator): its parameters,
            # and any dependency they hold, are not seen
            gaps.append({"kind": "syn.gap", "construct": "fastapi.dependencies_unseen", "extent": "file",
                         "withholds_path": m.path, "gap_reason": "unread"})
        v["handler_form"] = ("unread" if d is None else "top_level_async_def" if top and isinstance(d, ast.AsyncFunctionDef)
                             else "top_level_def" if top and isinstance(d, ast.FunctionDef) else "other_def")
        v["handler"] = {"kind": "syn.definition", "at": at(m.path, d)} if d is not None else None
        v["handler_decorators"] = len(d.decorator_list) if d is not None else None
        v["handler_returns_annotated"] = (d.returns is not None) if is_def else (False if d is not None else None)
        v["handler_generator"] = (any(isinstance(n, (ast.Yield, ast.YieldFrom)) for n in own_nodes(d))
                                  if is_def else (False if d is not None else None))
        v["handler_return"] = handler_return(d, is_def)
        # the scope the handler's definition opens, and what that scope holds that the five lookups read: each
        # call in it, each definition written in it, each comprehension, generator expression and type alias
        # whose parent it is (laid as facts of the document by `document`)
        v["handler_scope"] = {"kind": "syn.scope", "at": at(m.path, d)} if d is not None else None
        if is_def:
            in_body.extend(x for x in in_scope(m.path, d) if x not in in_body)
        ds = param_deps(m, d) if is_def else []
        a = d.args if is_def else None
        params = (a.posonlyargs + a.args + a.kwonlyargs + ([a.vararg] if a.vararg else []) +
                  ([a.kwarg] if a.kwarg else [])) if a else []
        v["parameters"] = len(params) if is_def else None
        defaults = [x for x in ds if x["values"]["site_form"] == "parameter_default"]
        every = (a is not None and len(params) == len(a.args) == len(a.defaults) == len(defaults)
                 and all(x["values"]["marker_form"] == "depends_one_name" for x in defaults))
        notes = {x["values"]["annotation_form"] for x in defaults}
        v["parameter_form"] = ("unread" if not is_def else "none" if not params else
                               "plain_default_depends" if every and notes == {"none"} else
                               "annotated_default_depends" if every and notes == {"one_name"} else "other")
        gf = {x["values"]["guard_form"] for x in defaults}
        rf = [x["values"]["raise_form"] for x in defaults]
        v["guards_form"] = ("unread" if not is_def else "none" if not gf else
                            gf.pop() if len(gf) == 1 else "outside_form")
        # a default that is a call, in a module whose names the Python half does not tell: its callee is not told
        untold_default = (a is not None and any(
            isinstance(x, ast.Call) and (m.names_untold or m.root_untold(x.func))
            for x in list(a.defaults) + [k for k in a.kw_defaults if k]))
        if untold_default:
            v["parameter_form"] = v["guards_form"] = "unread"
        ab = [x["values"] for x in defaults]
        # a dependency of the handler whose one-name callee is not followed (its binding not told): not read
        callee_untold = any(x["values"]["callee"] is None and x["values"]["marker_form"] == "depends_one_name"
                            for x in ds)
        v["absence_guards"] = ("unread" if not is_def or untold_default or callee_untold else "none" if not ab else
                               "every_credited" if all(x["absence_form"] == "credited" for x in ab) else
                               "unread" if any("unread" in (x["carrier_form"], x["carrier_default"], x["first_test"],
                                                            x["test_body"], x["test_raise"])
                                               or x["callee_generator"] is None
                                               for x in ab) else
                               "misses_a_value" if all(x["absence_form"] in ("credited", "test_misses_a_value")
                                                       for x in ab) else "other")
        v["guards_raise"] = ("unread" if not is_def or untold_default else
                             "verified_return" if rf and all(r == "returns_after_decode" for r in rf) else
                             "unread" if any(r in ("raises_outside_form", "raises_setting_only", "returns_after_decode",
                                                   "unread") for r in rf) else
                             "misses_a_value" if "raises_test_misses_a_value" in rf else
                             "one_or_more" if any(r.startswith("raises_") for r in rf) else "none")
        v["path_values"] = "unread" if v["path_text_form"] != "row_form" else "tried"
        v["method_values"] = "unread" if attr not in TRIED_GUARDED or v["parameter_form"] == "unread" else "tried"
        v["count_values"] = "unread" if v["parameters"] is None else "tried"
        # route.rs: a guard-form guard's header reads, an absence test's carrier, the first rung's guard unread
        at_places = [x["header_declared"] if x["guard_form"] == "guard_row_form" else x["carrier_declared"]
                     if x["absence_form"] == "credited" else "unread"
                     for x in ab if x["guard_form"] in ("guard_row_form", "rung_row_form")
                     or x["absence_form"] == "credited"]
        v["declared"] = ("unread" if not is_def or untold_default else
                         declared_fold([w for w in at_places if w != "none"]))
        told = [x["values"][k] for x in defaults for k in ("error_values", "header_values")]
        v["guard_values"] = ("unread" if not is_def or untold_default else "none" if not defaults else
                             "untried" if "untried" in told else "unread" if "unread" in told else "tried")
        methods = [attr.upper()] if attr in EIGHT else ["WEBSOCKET"] if "websocket" in attr else None
        if methods is None:
            ms = keyword(call, "methods") if whole else None
            ok = isinstance(ms, ast.List) and ms.elts and all(
                isinstance(e, ast.Constant) and isinstance(e.value, str) for e in ms.elts)
            methods = [e.value.upper() for e in ms.elts] if ok else [None]
        out = [{"kind": "fastapi.route", "at": at(m.path, call), "values": dict(v, index=i, method=meth),
                "_own": own, "_m": m, "_form": form, "_attr": attr} for i, meth in enumerate(methods)]
        new = ds if is_def and id(d) not in seen else []
        if is_def:
            seen.add(id(d))
        return out + new + list_deps(m, call, items, "route_list")

    for m in mods:
        for call in [n for n in ast.walk(m.tree) if isinstance(n, ast.Call)]:
            if m.is_(call.func, "FastAPI"):
                f = construction(m, call, "fastapi.application")
                f["values"]["arguments_form"] = "none" if not call.args and not call.keywords else "some"
                facts.append(f)
                facts += list_deps(m, call, dep_list(call)[2], "application_list")
            elif m.is_(call.func, "APIRouter"):
                f = construction(m, call, "fastapi.router")
                v = f["values"]
                v["prefix_form"], v["prefix"] = literal_form(keyword(call, "prefix"), ("absent", "str_literal", "other"))
                v["dependencies_form"], v["dependencies"], items = dep_list(call)
                v["other_arguments"] = len(call.args) + sum(k.arg not in ("prefix", "dependencies") for k in call.keywords)
                if not_whole(call):
                    # not whole: no argument is read, and one argument more is counted among the others
                    v["prefix_form"], v["prefix"], v["dependencies_form"], v["dependencies"] = "other", None, "other", None
                    v["other_arguments"], items = 1, []
                facts.append(f)
                facts += list_deps(m, call, items, "router_list")

    # the uses of each application's name, for surface_form
    for f in [x for x in facts if x["kind"] == "fastapi.application"]:
        m, name = f["_m"], f["_name"]
        if not f["_once"]:
            f["values"]["surface_form"] = "unread"
            continue
        # a case of handed facts: the link of the application's name at its module's scope is not known
        if switch and switch.get("link_not_known") == [m.path, name]:
            f["values"]["surface_form"] = "unread"
            continue
        ok, beside = set(), set()
        for d in ast.walk(m.tree):
            for dec in getattr(d, "decorator_list", []):
                if (isinstance(dec, ast.Call) and isinstance(dec.func, ast.Attribute) and dec.func.attr in FIVE
                        and isinstance(dec.func.value, ast.Name)):
                    ok.add(id(dec.func.value))
                # application.rs `middleware_receivers`: a middleware decorator's receiver
                if (isinstance(dec, ast.Call) and isinstance(dec.func, ast.Attribute) and dec.func.attr == "middleware"
                        and isinstance(dec.func.value, ast.Name)):
                    beside.add(id(dec.func.value))
            # and the receiver of an add_middleware call that is a statement of its own
            if (isinstance(d, ast.Expr) and isinstance(d.value, ast.Call) and isinstance(d.value.func, ast.Attribute)
                    and d.value.func.attr == "add_middleware" and isinstance(d.value.func.value, ast.Name)):
                beside.add(id(d.value.func.value))
        uses = [n for n in ast.walk(m.tree) if isinstance(n, ast.Name) and n.id == name
                and not isinstance(n.ctx, ast.Store)]
        # what reaches the application but its own name in its own module: a plain or star import of a module of
        # the input, a from-import of its name, or of its module or a package above it, and a dynamic site
        modules = {o.name for o in mods}
        # an import of the input whose target is not known, for the one binding it makes is read by no load
        # (`unread_import`): what reaches the application is not told
        elsewhere, not_told = any(o.dynamic for o in mods), any(o.unread_import for o in mods)
        for o in mods:
            for form, mod, imported in o.every_import:
                if mod not in modules:
                    # a folder of the input with no module of its own: the Python half tells no target for it
                    not_told = not_told or any(x.startswith(mod + ".") for x in modules)
                elif form == "star":
                    not_told = True
                elif form == "plain":
                    elsewhere = True
                else:
                    taken = mod + "." + imported
                    elsewhere = elsewhere or taken == m.name + "." + name or (m.name + ".").startswith(taken + ".")
        f["values"]["surface_form"] = ("unread" if gaps or not_told else
                                       "registrations_only" if all(id(n) in ok for n in uses) and not elsewhere
                                       else "other")
        # application.rs `surface_beside_middleware`: the same test, a middleware's receiver taken as a registration's
        f["_surface_beside"] = ("unread" if gaps or not_told else
                                "registrations_only" if all(id(n) in ok | beside for n in uses) and not elsewhere
                                else "other")
    for f in [x for x in facts if x["kind"] == "fastapi.application"]:
        f["values"]["name_values"] = "unread" if f["_name"] is None else "tried"
        f["values"]["function_names"] = ("once" if all(f["_m"].count.get(n) == 1 for n in f["_m"].def_names)
                                         else "more")
        # the closed form: the module's top-level statements each one of the closed list; the input's Python
        # files number one
        m, name = f["_m"], f["_name"]
        taken = {n.args[0].id for n in ast.walk(m.tree) if marker(m, n) == "depends_one_name"}

        def listed(s):
            # every name a listed statement binds is bound once in the module's scope
            once = lambda n: m.count.get(n) == 1
            if isinstance(s, ast.ImportFrom):
                # an import binds each name under the name imported: no `as`. OF THE LIST BY ITS FORM ALONE:
                # which module and which names it takes is read against the names table by the rule lines
                return s.level == 0 and s.module is not None and bool(s.names) and all(
                    a.name != "*" and a.asname is None and once(a.name) for a in s.names)
            if isinstance(s, ast.Import):
                # one module name, not dotted, under no `as`: which module is the names table's
                return (len(s.names) == 1 and s.names[0].asname is None and "." not in s.names[0].name
                        and once(s.names[0].name))
            if isinstance(s, ast.Assign):
                one = len(s.targets) == 1 and isinstance(s.targets[0], ast.Name)
                dunder = one and s.targets[0].id.startswith("__") and s.targets[0].id.endswith("__")
                empty = isinstance(s.value, ast.List) and not s.value.elts
                text = isinstance(s.value, ast.Constant) and isinstance(s.value.value, str) and s.value.value != ""
                # the bearer scheme's construction READ WHOLE (body.rs `scheme_construction`)
                scheme = (s.value is not f["_call"] and isinstance(s.value, ast.Call)
                          and scheme_construction(m, s.value) in ("form", "auto_error_false"))
                return one and once(s.targets[0].id) and (
                    s.value is f["_call"] or ((empty or text or scheme) and not dunder))
            if isinstance(s, ast.AsyncFunctionDef) and not s.decorator_list:
                return s.name in taken and once(s.name)
            if isinstance(s, ast.AsyncFunctionDef) and len(s.decorator_list) == 1:
                d = s.decorator_list[0]
                return (f["_once"] and once(s.name) and isinstance(d, ast.Call) and isinstance(d.func, ast.Attribute)
                        and d.func.attr in FIVE and isinstance(d.func.value, ast.Name) and d.func.value.id == name)
            return False
        # no fact tells an assignment's value where it is none of the forms the Python half writes a node fact of
        # (a name, an attribute or a subscript, a call, a constant, a display, a comparison, a boolean operation;
        # of the forms these cases write): the word is then unread, whatever the other statements are
        told = (ast.Name, ast.Attribute, ast.Subscript, ast.Call, ast.Constant, ast.List, ast.Tuple, ast.Set,
                ast.Dict, ast.Compare, ast.BoolOp)
        untold = any(isinstance(s, ast.Assign) and not isinstance(s.value, told) for s in m.tree.body)
        f["values"]["module_statements"] = ("unread" if untold else
                                            "closed_list" if all(listed(s) for s in m.tree.body) else "other")
        f["values"]["input_files"] = "one" if sum(p.endswith(".py") for p in files) == 1 else "more"
        # whether an empty list display is assigned at the module's top level, saying what it counts
        ms = f["values"]["module_statements"]
        a_list = any(isinstance(s, ast.Assign) and isinstance(s.value, ast.List) and not s.value.elts
                     for s in m.tree.body)
        f["values"]["module_lists"] = "unread" if ms == "unread" else "some" if a_list else "none"

    for m in mods:
        for d in [n for n in ast.walk(m.tree) if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef))]:
            for dec in d.decorator_list:
                if not (isinstance(dec, ast.Call) and isinstance(dec.func, ast.Attribute)
                        and isinstance(dec.func.value, ast.Name)):
                    continue
                if dec.func.attr in DECORATOR_ATTRS:
                    facts += routes(m, dec, "decorator", d)
                elif dec.func.attr == "middleware":
                    o, _ = owner_of(m, dec.func.value)
                    facts.append({"kind": "fastapi.middleware", "at": at(m.path, dec), "values": dict(
                        o, form="middleware_decorator", class_form="absent", class_dotted=None, class_qualified=None,
                        handler={"kind": "syn.definition", "at": at(m.path, d)}, keywords=len(dec.keywords))})
        for s in [n for n in ast.walk(m.tree) if isinstance(n, ast.Expr) and isinstance(n.value, ast.Call)]:
            call = s.value
            if not (isinstance(call.func, ast.Attribute) and isinstance(call.func.value, ast.Name)):
                continue
            attr = call.func.attr
            o, _ = owner_of(m, call.func.value)
            if attr in CALL_ATTRS:
                facts += routes(m, call, "method_call", None)
            elif attr == "include_router":
                child = (call.args[0] if call.args else keyword(call, "router")) if not not_whole(call) else None
                c = made.get((m.path, child.id)) if isinstance(child, ast.Name) else None
                c = c if c and c["kind"] == "fastapi.router" else None
                v = dict(o, child_form="router" if c else "unread", child={"kind": c["kind"], "at": c["at"]} if c else None)
                v["prefix_form"], v["prefix"] = literal_form(keyword(call, "prefix"), ("absent", "str_literal", "other"))
                v["dependencies_form"], v["dependencies"], items = dep_list(call)
                v["other_arguments"] = max(len(call.args) - 1, 0) + sum(
                    k.arg not in ("router", "prefix", "dependencies") for k in call.keywords)
                if not_whole(call):
                    # not whole: no argument is read, and one argument more is counted among the others
                    v["prefix_form"], v["prefix"], v["dependencies_form"], v["dependencies"] = "other", None, "other", None
                    v["other_arguments"], items = 1, []
                facts.append({"kind": "fastapi.include", "at": at(m.path, call), "values": v})
                facts += list_deps(m, call, items, "include_list")
            elif attr == "mount":
                p = call.args[0] if call.args else keyword(call, "path")
                t = call.args[1] if len(call.args) > 1 else keyword(call, "app")
                tf = made.get((m.path, t.id)) if isinstance(t, ast.Name) else None
                tf = tf if tf and tf["kind"] == "fastapi.application" else None
                form, text = literal_form(p, ("absent", "str_literal", "other"))
                facts.append({"kind": "fastapi.mount", "at": at(m.path, call), "values": dict(
                    o, path_form=form, mount_path=text if form == "str_literal" else None,
                    target_form="application" if tf else "other" if isinstance(t, ast.Call) else "unread",
                    target={"kind": tf["kind"], "at": tf["at"]} if tf else None)})
            elif attr == "add_middleware":
                c = call.args[0] if call.args else None
                form = ("absent" if c is None else "name" if isinstance(c, ast.Name) else
                        "attribute_chain" if isinstance(c, ast.Attribute) else "other")
                facts.append({"kind": "fastapi.middleware", "at": at(m.path, call), "values": dict(
                    o, form="add_middleware_call", class_form=form,
                    class_dotted=ast.unparse(c) if form in ("name", "attribute_chain") else None,
                    class_qualified=m.imports.get(c.id) if form == "name" and m.count.get(c.id) == 1 else None,
                    handler=None, keywords=len(call.keywords))})

    # the pair's count and the route's form, once every registration is read
    pairs = {}
    for f in [x for x in facts if x["kind"] == "fastapi.route"]:
        v = f["values"]
        f["_pair"] = None if None in (v["owner"], v["method"], v["path_template"]) else (
            tuple(v["owner"]["at"]), v["method"], v["path_template"])
        pairs[f["_pair"]] = pairs.get(f["_pair"], 0) + 1
    for f in [x for x in facts if x["kind"] == "fastapi.route"]:
        v, own = f["values"], f["_own"]
        v["pair_form"] = "unread" if f["_pair"] is None else "once" if pairs[f["_pair"]] == 1 else "twice_or_more"
        others = [g["values"] for g in facts if g["kind"] == "fastapi.route" and g is not f
                  and g["values"]["owner"] == v["owner"] and g["values"]["method"] in (v["method"], None)]
        v["others_form"] = ("unread" if v["owner"] is None or v["method"] is None else
                            "all_row_form" if all(g["path_text_form"] == "row_form" for g in others) else
                            "some_outside")
        ov = own["values"] if own and own["kind"] == "fastapi.application" else None
        common = (f["_form"] == "decorator" and f["_attr"] in FIVE and ov is not None and ov["arguments_form"] == "none"
                  and ov["bound_form"] == "module_name" and own["_once"] and ov["surface_form"] == "registrations_only"
                  and v["path_form"] == "str_literal" and v["path_text_form"] == "row_form" and v["pair_form"] == "once"
                  and v["arguments_form"] == "path_only" and own["_m"] is f["_m"] and v["handler_decorators"] == 1
                  and v["handler_returns_annotated"] is False and v["handler_generator"] is False)
        v["route_form"] = ("guard_row_form" if common and v["handler_form"] == "top_level_async_def"
                           and ov["module_form"] == "module" and ov["names_form"] == "row_form"
                           and ov["function_names"] == "once" else
                           "rung_row_form" if common and v["handler_form"] == "top_level_def"
                           and ov["module_form"] == "package_init" else "outside_form")
        # route.rs `route_form` with `beside`: the application's arguments and surface not asked
        common_beside = (f["_form"] == "decorator" and f["_attr"] in FIVE and ov is not None
                         and ov["bound_form"] == "module_name" and own["_once"]
                         and v["path_form"] == "str_literal" and v["path_text_form"] == "row_form"
                         and v["pair_form"] == "once" and v["arguments_form"] == "path_only" and own["_m"] is f["_m"]
                         and v["handler_decorators"] == 1 and v["handler_returns_annotated"] is False
                         and v["handler_generator"] is False)
        f["_form_beside"] = ("guard_row_form" if common_beside and v["handler_form"] == "top_level_async_def"
                             and ov["module_form"] == "module" and ov["names_form"] == "row_form"
                             and ov["function_names"] == "once" else "other")
        told = [ov["name_values"] if ov else "unread", v["path_values"], v["method_values"], v["count_values"],
                v["guard_values"]]
        v["tried_values"] = ("unread" if ov is None else "outside" if "untried" in told else
                             "unread" if "unread" in told else "inside")
        # the module's closed form, written below; null where the owner is no application
        v["module_closed"] = None
        # route.rs `release_word`; `middleware` is written once every application word is (below)
        v["middleware"] = None
        v["release"] = release_word(declaration)

    # THE MODULE's CLOSED FORM, one word an application, carried by each of its routes: what the module is,
    # observed. The tests in their order: a second Python file; a statement of the module's own body outside the
    # closed list; an import statement anywhere but in the module's own body; else the names its from-imports
    # take, as they stand (`imports:` and the pairs module.name, sorted, joined by a comma). Which names are
    # admitted is the names table's, read by the rule lines; null where the files or the statements are not read.
    for f in [x for x in facts if x["kind"] == "fastapi.application"]:
        a = f["values"]
        mine = [r for r in facts if r["kind"] == "fastapi.route" and r["_own"] is f]
        nested = any(isinstance(n, (ast.Import, ast.ImportFrom)) for s in f["_m"].tree.body
                     if not isinstance(s, (ast.Import, ast.ImportFrom)) for n in ast.walk(s))
        taken_names = sorted(["%s.%s" % (s.module, n.name) for s in f["_m"].tree.body
                              if isinstance(s, ast.ImportFrom) for n in s.names]
                             + [n.name for s in f["_m"].tree.body if isinstance(s, ast.Import) for n in s.names])
        closed = (None if "unread" in (a["module_statements"], a["input_files"]) else
                  "more_files" if a["input_files"] == "more" else
                  "other_statement" if a["module_statements"] == "other" else
                  "other_import" if nested else "imports:" + ",".join(taken_names))
        for r in mine:
            r["values"]["module_closed"] = closed
    facts += in_body

    for i, e in enumerate(creds if isinstance(creds, list) else []):
        if e is None:
            declared_gaps.append({"kind": "syn.gap", "construct": "fastapi.declaration_entry_not_read",
                                  "extent": "input", "withholds_kind": "fastapi.declared_carrier",
                                  "withholds_field": "/credentials/%d" % i, "gap_reason": "unread"})
            continue
        facts.append({"kind": "fastapi.declared_carrier", "at": ["/credentials/%d" % i],
                      "values": {"credential": e[0], "carrier": e[1], "carrier_name": e[2]}})
    if not isinstance(creds, list):
        declared_gaps.append({"kind": "syn.gap", "construct": "fastapi.declaration_member_" + (
            "not_read" if creds == "not_read" else "not_given"), "extent": "input",
            "withholds_kind": "fastapi.declared_carrier",
            "gap_reason": "unread" if creds == "not_read" else "missing_input"})
    for i, e in enumerate(public if of_form else []):
        if True:
            facts.append({"kind": "fastapi.declared_public_route", "at": ["/public_routes/%d" % i],
                          "values": {"method": e["method"].upper(), "path_template": e["path"]}})
    # A FILE THAT HOLDS A CALL WHOSE CALLEE IS NOT TOLD, by an import whose target the input itself may answer
    # (mod.rs `callees_not_told`, `callee_gaps`): what such a call makes is not told, so the makers read no word
    # of the file that a call of it could change: the application's surface, statements and lists are not read,
    # the route's closed-module word is null (its gap width_unread) and its form outside, and a guard's uses and
    # a parameter it is handed through a call are not read
    for m in mods:
        if not (m.untold and not m.names_untold and any(isinstance(n, ast.Call) for n in ast.walk(m.tree))):
            continue
        for f in [x for x in facts if x["at"][0] == m.path]:
            v = f["values"]
            if f["kind"] == "fastapi.application":
                v["surface_form"] = v["module_statements"] = v["module_lists"] = "unread"
                f["_surface_beside"] = "unread"
            elif f["kind"] == "fastapi.route":
                v["module_closed"], v["route_form"] = None, "outside_form"
            elif f["kind"] == "fastapi.dependency":
                v["callee_uses"] = "unread"
                if v["callee_parameter_form"] not in ("none", "request_annotated"):
                    v["callee_parameter_form"] = "unread"
    for f in facts:
        if f.get("_untold_body"):
            gaps.append({"kind": "syn.gap", "construct": "fastapi.name_not_told", "extent": "fact",
                         "withholds_kind": f["kind"], "withholds_at": f["at"], "withholds_index": f["values"].get("index"),
                         "withholds_field": "body_form", "gap_reason": "unread"})
    # route.rs `middleware`, read from the route's application as its words finally stand
    for f in [x for x in facts if x["kind"] == "fastapi.route"]:
        own = f["_own"]
        ov = own["values"] if own and own["kind"] == "fastapi.application" else None
        f["values"]["middleware"] = middleware_word(ov, f["values"], facts)
        f["values"]["middleware_alone"] = middleware_alone_word(own if ov is not None else None, f, facts)
    for f in facts:
        for k in [k for k in f if k.startswith("_")]:
            del f[k]
    # a file whose module's names are not told and that holds a call: the kinds a call can make are withheld there
    for m in mods:
        if (m.names_untold or m.untold) and any(isinstance(n, ast.Call) for n in ast.walk(m.tree)):
            gaps.append({"kind": "syn.gap", "construct": "fastapi.callee_not_told", "extent": "file",
                         "withholds_path": m.path, "gap_reason": "unread"})
    return facts + gaps + declared_gaps + field_gaps(facts, public_gap)


# THE GAPS OF A FIELD, stated here a second time: where a maker writes null in one of these operands it writes
# beside the fact one gap of the construct, at the extent that names one fact, naming the fact and the field. A
# middleware written as a decorator has no class and no gap for it. (The count of a name's bindings is no operand
# of the expected facts and its gap is not stated here; no case has one.)
FIELD_GAPS = {
    "fastapi.application": (("name", "fastapi.construction_not_named", "unsupported"),),
    "fastapi.router": (("name", "fastapi.construction_not_named", "unsupported"),
                       ("prefix", "fastapi.prefix_not_literal", "unsupported"),
                       ("dependencies", "fastapi.dependencies_not_listed", "unsupported")),
    "fastapi.route": (("owner", "fastapi.owner_unread", "unread"),
                      ("module_closed", "fastapi.width_unread", "unread"),
                      ("path_template", "fastapi.path_not_literal", "unsupported"),
                      ("method", "fastapi.method_not_written", "unsupported"),
                      ("dependencies", "fastapi.dependencies_not_listed", "unsupported"),
                      ("handler", "fastapi.handler_unread", "unread")),
    "fastapi.dependency": (("callee", "fastapi.callee_unread", "unread"),),
    "fastapi.include": (("owner", "fastapi.owner_unread", "unread"),
                        ("child", "fastapi.child_router_unread", "unread"),
                        ("prefix", "fastapi.prefix_not_literal", "unsupported"),
                        ("dependencies", "fastapi.dependencies_not_listed", "unsupported")),
    "fastapi.mount": (("owner", "fastapi.owner_unread", "unread"),
                      ("mount_path", "fastapi.path_not_literal", "unsupported"),
                      ("target", "fastapi.mount_target_unread", "unread")),
    "fastapi.middleware": (("owner", "fastapi.owner_unread", "unread"),
                           ("class_dotted", "fastapi.middleware_class_unread", "unread"),
                           ("class_qualified", "fastapi.middleware_class_unread", "unread")),
}


def field_gaps(facts, public_gap=None):
    """One expected gap for each null operand of the table: the construct, the fact it withholds by kind and place
    (and a route's index, since one call can register several), the field, the reason. A route's `public_list`
    is null under the construct that says why the declared list is not read."""
    out = []
    for f in facts:
        if f["kind"] == "fastapi.route" and f["values"]["public_list"] is None:
            out.append({"kind": "syn.gap", "construct": public_gap, "extent": "fact", "withholds_kind": f["kind"],
                        "withholds_at": f["at"], "withholds_index": f["values"].get("index"),
                        "withholds_field": "public_list", "gap_reason": "unread"})
        # a route's count of parameters is null beside a handler that is found (a handler that is no function):
        # a gap of its own names it. Where the handler itself is null its own gap stands and no second is written
        if (f["kind"] == "fastapi.route" and f["values"]["parameters"] is None
                and f["values"]["handler"] is not None):
            out.append({"kind": "syn.gap", "construct": "fastapi.parameters_unread", "extent": "fact",
                        "withholds_kind": f["kind"], "withholds_at": f["at"],
                        "withholds_index": f["values"].get("index"), "withholds_field": "parameters",
                        "gap_reason": "unread"})
        for field, construct, reason in FIELD_GAPS.get(f["kind"], ()):
            if field.startswith("class_") and f["values"].get("form") == "middleware_decorator":
                continue
            if f["values"][field] is None:
                out.append({"kind": "syn.gap", "construct": construct, "extent": "fact", "withholds_kind": f["kind"],
                            "withholds_at": f["at"], "withholds_index": f["values"].get("index"),
                            "withholds_field": field, "gap_reason": reason})
    return out


# ---------------------------------------------------------------- the reference rule

def withholds_route(gap):
    """Whether an expected gap withholds the route kind: a gap of a field by the kind it names; a gap of a file by
    its construct, every construct of a file listing the route kind but the one of a callee not told and the
    one of dependencies not seen."""
    apart = ("fastapi.callee_not_told", "fastapi.dependencies_unseen")
    return gap.get("withholds_kind", None if gap["construct"] in apart else "fastapi.route") == "fastapi.route"


def answer(facts):
    """Each route's word and the obligation's reading, from the expected facts."""
    listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
              if f["kind"] == "fastapi.declared_public_route"}
    words = {}
    for f in [x for x in facts if x["kind"] == "fastapi.route"]:
        v = f["values"]
        both = (v["route_form"], v["guards_form"])
        # THE TEST THAT MISSES A VALUE (make_rules.py `misses_lines`): a route of a form outside the rows', or one
        # not public, whose guard of form 2 misses a value reads it ahead of the first line's open; the absence
        # test's twin ahead of the last line
        # `public` is the evaluator's membership, not an operand of the fact: unlisted where the declared list does
        # not name the route
        unlisted = v["public_list"] == "absent" or (
            v["public_list"] == "declared" and (v["method"], v["path_template"]) not in listed)
        if v["guards_raise"] == "misses_a_value" and (v["route_form"] == "outside_form" or unlisted):
            w = W
        elif v["route_form"] == "outside_form" and v.get("middleware_alone") == "guard_row_form" and v["public_list"] is not None:
            # outside the form only for a middleware: middleware_not_read where the route would read fails were
            # the middleware not there and its release is stated, else the first line's open
            w2 = answer_word(dict(v, route_form="guard_row_form", middleware="none"), listed, facts)
            w = M if w2 == F and v["release"] == "stated" else O
        elif v["route_form"] == "outside_form" or v["public_list"] is None:
            w = O
        elif v["public_list"] == "declared" and (v["method"], v["path_template"]) in listed:
            w = N
        elif port_holds(v, facts):
            # a port holds line (the absence test's, list D's): no line of the tried ones holds of the same fact
            # (its guards' form is not the guard-form row's: such a guard reads no header of the request); it
            # answers the absence guard's word, not holds: no premise sentence carries it
            w = credited(v, A)
        elif v["route_form"] == "guard_row_form" and v["tried_values"] != "inside":
            w = O
        else:
            w = answer_word(v, listed, facts)
            # every line that decides a word has its twin before it: the declaration states no interpreter release
            if w in (H, F, U, M, A) and v["release"] != "stated":
                w = R if v["release"] == "not_stated" else O
        # no line before the last decides the route, and its every absence-test guard is credited but one or more
        # whose test misses a value
        if w == O and v["route_form"] != "outside_form" and v["absence_guards"] == "misses_a_value" and unlisted:
            w = W
        words["%s %s" % (v["method"], v["path_template"])] = w
    ws = list(words.values())
    # a gap of a file withholds every kind of the file: the routes' row is not run. A gap of ONE FIELD withholds
    # that field alone: its fact stands known and the row runs, the route's word above read with the field null
    withheld = any(f["kind"] == "syn.gap" and f["extent"] != "fact" and withholds_route(f) for f in facts)
    # the one order of every fold, among the routes' words: a fails first (one route shown unguarded decides,
    # whatever else is unread), then an open, a holds, and the no-case word where every route carries it
    reading = ("disproven" if F in ws else "not_established" if O in ws or W in ws or U in ws or R in ws or M in ws
               or A in ws
               or withheld
               or not ws else
               "holds" if H in ws else "none")
    return words, reading


def answer_word(v, listed, facts):
    """One route's word over a decided form, before the release's twin: the rung's lines and list D's decode lines
    are of no line (the last line's open)."""
    both = (v["route_form"], v["guards_form"])
    if v["public_list"] == "declared" and (v["method"], v["path_template"]) in listed:
        return N
    if port_holds(v, facts):
        # a port line (the absence test's, its word the absence guard's): no line of the tried ones holds of the
        # same fact
        w = credited(v, A)
    elif v["route_form"] != "guard_row_form" or v["tried_values"] != "inside":
        w = O
    elif v["parameter_form"] == "none":
        w = F
    elif v["parameter_form"] == "plain_default_depends" and both == ("guard_row_form", "guard_row_form"):
        w = (credited(v, H) if v["guards_raise"] == "one_or_more" and v["others_form"] == "all_row_form" else
             F if v["guards_raise"] == "none" else O)
    else:
        w = O
    # every line that answers fails has its twin before it: beside a middleware the application adds, not read
    if w == F and v["middleware"] != "none":
        w = M if v["middleware"] == "added" else O
    return w


def held_body(v, facts):
    """Whether the handler's own body is held as every port line asks it: one return of constants, its own scope
    holding no call and opening no scope (the five lookups at their none words)."""
    return v.get("handler_return") == "constants" and all(
        w in ("no_call", "no_nest") for w in in_body_words(facts, v, kinds()).values())


def closed_admits(v, label):
    """Whether the route's module's closed form names imports every one of which the names table admits for the
    port line `label`."""
    closed = v.get("module_closed") or ""
    names = set(closed[len("imports:"):].split(",")) - {""} if closed.startswith("imports:") else None
    return names is not None and names <= admitted(label)


def port_holds(v, facts):
    """Whether a route's fact meets the port holds line (make_rules.py `PORT`, the absence test's;
    list D's decode lines are of no line), the public list's tail read by the caller."""
    absence = (v["route_form"] == "guard_row_form" and v["parameter_form"] == "plain_default_depends"
               and v["absence_guards"] == "every_credited" and v["others_form"] == "all_row_form"
               and closed_admits(v, "port_absence"))
    return absence and held_body(v, facts)


def port_keys(facts):
    """The routes of a case whose word is a port line's (the absence guard's word), or its twin's
    carrier_not_declared, by method and path, each with that word (`credited`); a route whose `declared` reads
    unread is none of them."""
    listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
              if f["kind"] == "fastapi.declared_public_route"}
    return {"%s %s" % (v["method"], v["path_template"]): credited(v, A) for v in
            [f["values"] for f in facts if f["kind"] == "fastapi.route"]
            if v["route_form"] != "outside_form" and v["public_list"] is not None
            and not (v["public_list"] == "declared" and (v["method"], v["path_template"]) in listed)
            and port_holds(v, facts) and credited(v, A) != O}


def list_withheld(facts):
    """Whether a gap wider than one fact withholds the declared kind: the declared public list is then not whole.
    A route that a fact of the list names still reads listed; of a route no fact names, whether it is listed is
    not known. (A gap of ONE fact that withholds the declared kind is read by the evaluator by the fact it names;
    this program reads none and stops where one comes, in `document`.)"""
    return any(f["kind"] == "syn.gap" and f["extent"] != "fact"
               and f.get("withholds_kind") == "fastapi.declared_public_route" for f in facts)


def not_known(facts, kinds_of):
    """The routes the routes' table leaves NOT KNOWN, from the expected facts: off a tried application, a route
    whose module's closed form is null (under its gap) and whose every other test of a port line is told and
    agrees (`closed_unknown`); and where the declared list is withheld
    and the routes' row runs, every route but one whose own form is outside the rows' and one that a fact of the
    list names beside a list read as declared. The table's first line answers a form outside the rows' open
    before any line asks the list; its second line asks whether the route is listed, which is not known of a
    route no fact names in a withheld list, and a line that is not known lets no later line answer. Where a gap
    wider than one fact withholds the route kind the row is not run: no route is asked, and none is counted."""
    if not list_withheld(facts):
        return closed_unknown(facts, kinds_of)
    if any(f["kind"] == "syn.gap" and f["extent"] != "fact" and withholds_route(f) for f in facts):
        return []
    listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
              if f["kind"] == "fastapi.declared_public_route"}
    return sorted("%s %s" % (f["values"]["method"], f["values"]["path_template"]) for f in facts
                  if f["kind"] == "fastapi.route" and f["values"]["route_form"] != "outside_form"
                  and not ((f["values"]["method"], f["values"]["path_template"]) in listed
                           and f["values"]["public_list"] == "declared"))


def closed_unknown(facts, kinds_of):
    """The routes a port line leaves NOT KNOWN: the route's `module_closed` is null, or one of the five lookups of
    its handler's scope is null, and every other test of a port line (`port_reads`) is told and agrees, so the
    line is not known and no later line answers. Where a gap wider than one fact withholds the route kind the row
    is not run and none is counted."""
    if any(f["kind"] == "syn.gap" and f["extent"] != "fact" and withholds_route(f) for f in facts):
        return []
    listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
              if f["kind"] == "fastapi.declared_public_route"}
    out = set()
    for f in facts:
        v = f["values"] if f["kind"] == "fastapi.route" else None
        if v is None or v.get("route_form") != "guard_row_form" or v.get("handler_return") != "constants":
            continue
        # a lookup at its some word answers the line no; one that is null (a gap kind-wide by the kernel's rule
        # withholds its kind) leaves it not known
        body = list(in_body_words(facts, v, kinds_of).values())
        if any(w not in ("no_call", "no_nest", None) for w in body):
            continue
        bare = v.get("parameter_form") == "none"
        silent = (v.get("parameter_form") == "plain_default_depends" and v.get("guards_form") == "guard_row_form"
                  and v.get("guards_raise") == "none")
        public = (v.get("public_list") == "absent"
                  or (v.get("public_list") == "declared" and (v.get("method"), v.get("path_template")) not in listed))
        if not ((bare or silent) and public):
            continue
        closed = v.get("module_closed")
        if closed is not None:
            names = set(closed[len("imports:"):].split(",")) - {""} if closed.startswith("imports:") else None
            if names is None or not names <= admitted("port_bare" if bare else "port_silent"):
                continue
        if closed is None or None in body:
            out.add("%s %s" % (v["method"], v["path_template"]))
    return sorted(out)


# THE ROUTES THE TABLE LEAVES NOT KNOWN, written by hand, a case at a time: the program derives them from the
# expected facts (`not_known`) and stops where the two differ. A route's word on the form stays the word written in
# its case (open: nothing is decided of it); under the test of the tree it is no word.
NOT_KNOWN_BY_HAND = {
    "public-list-an-object": ["GET /health", "GET /items"],
    "public-list-item-a-text": ["GET /health", "GET /items"],
    "public-list-item-method-a-number": ["GET /health", "GET /items"],
    "handed-declaration-not-one-object": ["GET /health", "GET /items"],
    "handed-declaration-with-a-key-twice": ["GET /health", "GET /items"],
}


# ---------------------------------------------------------------- the test of the tree

FOLDER = "folder_not_a_tried_application"
# WHY A TRIED APPLICATION READS NOT ESTABLISHED FROM SOURCE at a head whose trunk writes the input's pair only for
# a snapshot whose walk is told: the rule set gives a decided word only of a tried application's tree, known by
# that pair; no pair, no decided word. The holds and the disproven are then shown over handed facts alone.
NO_WALK = "no pair is written for a snapshot that tells no walk, and the tree's own snapshot tool tells none"


def sha_text(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def pair_of(files, declaration_text):
    """The one text a test of the tree reads (the kind trunk.input_pair): the sha256 of the listing's sum, a line
    feed, the sha256 of the declaration as handed, a line feed. The listing's sum is the sha256 of the canonical
    list the kind trunk.input_listing states: one line an entry of the folder (the path, a tab, the entry's sha256,
    a tab, its byte count, a line feed), the entries in the order of their paths' bytes. The declaration is handed
    beside the folder and is no entry of it."""
    entries = sorted((p.encode("utf-8"), sha_text(t), len(t.encode("utf-8"))) for p, t in files.items())
    listing = hashlib.sha256(b"".join(p + b"\t" + s.encode("ascii") + b"\t" + str(n).encode("ascii") + b"\n"
                                      for p, s, n in entries)).hexdigest()
    return sha_text(listing + "\n" + sha_text(declaration_text) + "\n")


def case_blocks(name):
    """The paths of the file blocks of a case file of the block form, in the file's order: the folder its run laid."""
    with open(os.path.join(HERE, "tried", name), "rb") as f:
        text = f.read().decode("ascii")
    return [line[len("== file "):-len(" ==")] for line in text.split("\n")
            if line.startswith("== file ") and line.endswith(" ==")]


def tried_pairs():
    """The literals of the rule set's row over the trunk's pair: one a tried application, each made here from the
    bytes of a row's own case (its folder as it was run and the declaration handed beside it), which this program
    holds to their sha256 before use. A module's text that a row's case gives with no folder is no tried
    application, and no literal is made of it."""
    out = []
    for c in tried_cases():
        if not c["tried"]:
            continue
        # the folder this program lays for a tried application is the folder its case's run laid: the same paths,
        # no more and no fewer (each file's bytes are held to their sum where the case is read)
        if sorted(c["files"]) != sorted(case_blocks(c["case_file"])):
            raise SystemExit("make_cases: %s: the laid folder is not the case's file blocks" % c["name"])
        out.append((c["name"], pair_of(c["files"], c["declaration_text"])))
    return out


def under_the_test(routes_reading, tried, port_fails=False):
    """The requirement's reading: the routes' reading where the folder is a tried application; for any other
    folder disproven where a port line answers fails for a route (a fails stands first in the fold), else not
    established, whatever its routes read on the form (no tried line that answers holds or fails fires off a
    tried application's tree; a port line that answers holds, the absence test's, moves no requirement's answer:
    the tree's row answers the folder's word off a tried application)."""
    # the tried pairs no longer bind (the tree's rows are cut): every folder reads its routes' reading
    return routes_reading


def route_under_the_test(word, tried, port=None):
    """A route's word: its word on the form where the folder is a tried application. Of any other folder a route
    whose word on the form is holds or fails reads open: each line that answers holds or fails asks besides that
    the trunk's pair is a tried application's, and the table's last line answers open; BUT where a port line
    answers it (`port_reads`: a fails of the one set, or the absence test's holds), the port line's word."""
    # the tried pairs no longer bind: a route reads its word on the form, of every folder
    return word


def construct_kinds():
    """Each gap construct of the vocabulary and of this folder's kinds, with the kinds it withholds."""
    out = {}
    for path in [os.path.join(REPO, v) for v in VOCAB] + [os.path.join(HERE, "KINDS.maker.json")]:
        with open(path, encoding="utf-8") as f:
            out.update({c["id"]: c["kinds"] for c in json.load(f).get("gap_constructs", [])})
    return out


IN_BODY = (("handler_calls", "syn.call", "scope", None, "calls", "no_call"),
           ("handler_nests", "syn.definition", "written_in", None, "nests", "no_nest"),
           ("handler_comprehensions", "syn.scope", "parent", "comprehension", "nests", "no_nest"),
           ("handler_generator_expressions", "syn.scope", "parent", "generator_expression", "nests", "no_nest"),
           ("handler_type_aliases", "syn.scope", "parent", "type_alias", "nests", "no_nest"))


def in_body_words(facts, v, kinds_of):
    """The five lookups of a route fact's `handler_scope`, read from the expected facts as the evaluator reads the
    document's: the some word where a fact of the kind names the scope (and, for a scope, is of the kind
    asked), the none word where none does, and null where the route's scope is null or a gap that is kind-wide by
    the kernel's rule withholds the kind looked in: a gap wider than one fact, or a gap of one fact that names no
    fact standing among the facts (kernel/src/eval/lookup.rs, `named_fact`)."""
    withheld = set()
    for g in facts:
        if g["kind"] == "syn.gap" and g["extent"] != "fact":
            withheld |= {g["withholds_kind"]} if "withholds_kind" in g else set(kinds_of.get(g["construct"], ()))
        # A GAP OF ONE FACT IS KIND-WIDE WHERE THE FACT IT NAMES DOES NOT STAND (kernel/src/eval/lookup.rs,
        # `named_fact` (b)): the fact may stand missing, and the lookup that passed over the gap would read the
        # none word of a list short by it. A gap of one field names a fact that stands, null on that field, and
        # takes no part
        elif g["kind"] == "syn.gap" and not any(
                f["kind"] == g["withholds_kind"] and f.get("at") == g.get("withholds_at") for f in facts):
            withheld.add(g["withholds_kind"])
    scope = v.get("handler_scope")
    out = {}
    for name, kind, field, scope_kind, some, none in IN_BODY:
        if scope is None or kind in withheld:
            out[name] = None
            continue
        hit = any(f["kind"] == kind and f.get("values", {}).get(field) == scope
                  and (scope_kind is None or f["values"].get("scope_kind") == scope_kind) for f in facts)
        out[name] = some if hit else none
    return out


def admitted(label):
    """The pairs module.name the names table (ADMITTED-NAMES.tsv) admits for a port line, read as make_rules.py
    reads it (a row whose name is `-`: the plain import of its module, by the module's name alone)."""
    with open(os.path.join(HERE, "ADMITTED-NAMES.tsv"), encoding="ascii") as f:
        rows = [line.rstrip("\n").split("\t") for line in f][1:]
    return {r[0] if r[1] == "-" else "%s.%s" % (r[0], r[1]) for r in rows if label in r[2].split(",")}


KINDS_OF = []


def kinds():
    """The gap constructs' kinds (`construct_kinds`), read once."""
    if not KINDS_OF:
        KINDS_OF.append(construct_kinds())
    return KINDS_OF[0]


def port_reads(facts, key, kinds_of):
    """The word the port's lines give a route off a tried application's tree, stated here a second time from the
    expected facts (make_rules.py, `port_lines`): fails where the route is of the guard-form row's form with no
    parameter (`port_bare`), or with every guard of the guard-form row's form raising nothing (`port_silent`),
    the handler's own scope holds no call and opens no scope (the five lookups at their none words), its body is
    one return of constants (`handler_return` constants), the module's closed form names imports every one of
    which the names table admits for that line, and the route is unlisted in a declared list or no list is
    declared; None where no port line answers it. Every route fact of the key must be so."""
    listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
              if f["kind"] == "fastapi.declared_public_route"}
    vs = [f["values"] for f in facts if f["kind"] == "fastapi.route"
          and "%s %s" % (f["values"].get("method"), f["values"].get("path_template")) == key]

    def one(v):
        if v.get("handler_return") != "constants" or v.get("route_form") != "guard_row_form":
            return False
        # the release line and a fails line's middleware twin stand before the port lines' fails
        if v.get("release") != "stated" or v.get("middleware") != "none":
            return False
        if any(w not in ("no_call", "no_nest") for w in in_body_words(facts, v, kinds_of).values()):
            return False
        bare = v.get("parameter_form") == "none"
        silent = (v.get("parameter_form") == "plain_default_depends"
                  and v.get("guards_form") == "guard_row_form" and v.get("guards_raise") == "none")
        closed = v.get("module_closed") or ""
        names = set(closed[len("imports:"):].split(",")) - {""} if closed.startswith("imports:") else None
        label = "port_bare" if bare else "port_silent" if silent else None
        if label is None or names is None or not names <= admitted(label):
            return False
        public = (v.get("public_list") == "absent"
                  or (v.get("public_list") == "declared" and (v.get("method"), v.get("path_template")) not in listed))
        return public
    return "fails" if vs and all(one(v) for v in vs) else None


# ---------------------------------------------------------------- the documents and the lines a printer prints

# the rule set's one order: the first of these that stands
FOLD = ("fails", R, "open", W, M, U, A, "holds", "no_case")
VOCAB = ("kernel/vocab/TRUNK-KINDS.json", "kernel/vocab/SYN-KINDS.json", "kernel/vocab/PYSYN-KINDS.json")
OWN_KINDS = ("KINDS.maker.json", "KINDS.answers.json")
FACT_ORDER = ("fastapi.application", "fastapi.router", "fastapi.declared_public_route", "fastapi.dependency",
              "fastapi.route", "fastapi.include", "fastapi.mount", "fastapi.middleware")
# the facts of the syntax kinds the route's five lookups read, laid after the route facts (`in_scope`)
IN_BODY_KINDS = ("syn.call", "syn.definition", "syn.scope")
PLACE = ("line", "col", "end_line", "end_col")


def fact_id(kind, identity):
    """The tree's id of a fact: its kind, a colon, the sha256 of its identity values as a JSON list."""
    text = json.dumps(identity, separators=(",", ":"), ensure_ascii=False)
    return kind + ":" + hashlib.sha256(text.encode("utf-8")).hexdigest()


class Document:
    """One case's facts written first, as a document the eval word reads."""

    def __init__(self, decls):
        self.decls, self.out, self.seen, self.nodes, self.ids, self.laid = decls, [], {}, {}, {}, {}

    def node(self, at):
        return self.nodes.setdefault(tuple(at), len(self.nodes) + 1)

    def emit(self, kind, values):
        ordered = {o["name"]: values[o["name"]] for o in self.decls[kind]["operands"]}
        i = fact_id(kind, [ordered[o["name"]] for o in self.decls[kind]["operands"] if o["sort"] == "identity"])
        if i not in self.seen:
            self.seen[i] = True
            self.out.append({"id": i, "kind": kind, "status": "known", "reason": None, "certificate": None,
                             "evidence": [], "producer": "reference_maker", "values": ordered})
        return i

    def stand_in(self, kind, at, over=None):
        """A stand-in syntax fact of the kind at the place, with the facts it must name; `over`, where given, the
        values of some of its operands (a fact named by kind and place takes that fact's id)."""
        key = (kind, tuple(at))
        if key in self.seen:
            return self.seen[key]
        self.seen[key] = None                                 # a kind that names itself is given null
        values = {}
        for o in self.decls[kind]["operands"]:
            n, ty = o["name"], o["type"]
            if over and n in over:
                v = over[n]
                if isinstance(v, dict):
                    v = self.stand_in(v["kind"], v["at"])
            elif n == "path":
                v = at[0]
            elif n == "node":
                v = self.node(at)
            elif n in PLACE and len(at) == 5:
                v = at[1 + PLACE.index(n)]
            elif n == "language":
                v = "python"
            elif o["nullable"] and o["sort"] != "identity":
                v = None
            elif "names" in o:
                v = self.stand_in(o["names"], [at[0], 0, 0, 0, 0] if o["names"] == "syn.scope" else at)
            elif "words" in o:
                v = o["words"][0]
            elif ty == "string":
                v = "stand_in"
            elif ty == "integer":
                v = 0
            elif ty == "boolean":
                v = False
            else:
                raise SystemExit("make_cases: no stand-in for %s.%s" % (kind, n))
            values[n] = v
        self.seen[key] = self.emit(kind, values)
        return self.seen[key]

    def gap_of_field(self, g, n):
        """A gap of a field as a fact of the document, as a maker writes it: at the place of the fact it withholds,
        naming that fact and the field."""
        key = (g["withholds_kind"], tuple(g["withholds_at"]), g["withholds_index"])
        laid = self.laid[key]
        values = {o["name"]: None for o in self.decls["syn.gap"]["operands"]}
        values.update({k: laid["values"][k] for k in ("path", "node") + PLACE})
        values.update(construct=g["construct"], withholds_kind=g["withholds_kind"], extent="fact",
                      withholds_path=laid["values"]["path"], withholds_fact=laid["id"],
                      withholds_field=g["withholds_field"], gap_reason=g["gap_reason"], index=n, language="python")
        return self.emit("syn.gap", values), laid["id"]

    def lay(self, f):
        """An expected fact as a fact of the document; a naming operand takes the id of the fact it names."""
        kind, at, values = f["kind"], f["at"], {}
        for o in self.decls[kind]["operands"]:
            n = o["name"]
            if n in ("pointer", "path"):
                v = at[0]
            elif n == "node":
                v = self.node(at)
            elif n in PLACE:
                v = at[1 + PLACE.index(n)]
            elif n == "module":
                v = "stand_in"
            elif n == "binding_count":
                v = None
            else:
                v = f["values"][n]
                if isinstance(v, dict):
                    # the scope a handler's definition opens is a function's scope
                    over = {"scope_kind": "function"} if n == "handler_scope" else None
                    v = (self.stand_in(v["kind"], v["at"], over) if v["kind"].startswith("syn.")
                         else self.ids[(v["kind"], tuple(v["at"]))])
            values[n] = v
        self.ids[(kind, tuple(at))] = self.emit(kind, values)
        self.laid[(kind, tuple(at), values.get("index"))] = {"id": self.ids[(kind, tuple(at))], "values": values}
        return self.ids[(kind, tuple(at))], values


# THE RELEASE FACTS a customer's document holds: the pins the lock locator reads for fastapi and starlette and the
# interpreter release the declaration states. A made-up case whose routes' form can read holds or fails carries them
# in its declaration (RELEASE_DECLARED) and in its folder (the file RELEASE_LOCK, RELEASE_LOCK_TEXT); a tried case
# carries what its own folder already pins. The reference reading of them (`release_facts`) is the makers' first
# reading (kernel/src/pysyn/pinned_package.rs, declared_release.rs) for the exact pin line form alone.
RELEASE_LOCK = "requirements.txt"
RELEASE_LOCK_TEXT = "fastapi==0.162.0\nstarlette==1.10.0\n"
RELEASE_DECLARED = {"interpreter_release": "3.14.8",
                    "libraries": [{"name": "fastapi", "version": "0.162.0", "lock_locator": "requirements.txt:1"},
                                  {"name": "starlette", "version": "1.10.0", "lock_locator": "requirements.txt:2"}]}


def normal_name(n):
    return re.sub(r"[-_.]+", "-", n).lower()


def release_facts(decl, files):
    """The facts of pysyn.pinned_package and pysyn.declared_interpreter_release the makers write for a declaration
    and a folder, for the exact pin line form alone: an item of exactly name, version and lock_locator; the line at
    the locator, a comment and the blanks at both ends taken off, NAME==VERSION with no other requirement of the
    package in the file; the release the line's version. The interpreter release where the member is a text of three
    parts of digits."""
    out = []
    items = decl.get("libraries") if isinstance(decl.get("libraries"), list) else []
    pins = {}
    for it in items:
        if not (isinstance(it, dict) and set(it) == {"name", "version", "lock_locator"}
                and all(isinstance(v, str) for v in it.values())):
            continue
        path, _, line = it["lock_locator"].rpartition(":")
        if path not in files or not line.isdigit() or line.startswith("0"):
            continue
        lines = files[path].split("\n")
        trimmed = [re.sub(r"(^|\s)#.*$", "", x).strip() for x in lines]
        if int(line) > len(lines):
            continue
        m = re.fullmatch(r"([A-Za-z0-9][A-Za-z0-9._-]*)\s*==\s*([A-Za-z0-9][A-Za-z0-9.+!_-]*)", trimmed[int(line) - 1])
        name = normal_name(it["name"])
        if not m or normal_name(m.group(1)) != name:
            continue
        others = [i for i, x in enumerate(trimmed) if i != int(line) - 1
                  and re.match(r"([A-Za-z0-9][A-Za-z0-9._-]*)(\s|[=<>!~\[;@]|$)", x)
                  and normal_name(re.match(r"([A-Za-z0-9][A-Za-z0-9._-]*)", x).group(1)) == name]
        if others:
            continue
        pins.setdefault(name, []).append((m.group(2), it["lock_locator"]))
    for name in sorted(pins):
        if len(pins[name]) == 1:
            out.append(("pysyn.pinned_package", {"package": name, "release": pins[name][0][0],
                                                 "locator": pins[name][0][1]}))
    r = decl.get("interpreter_release")
    if isinstance(r, str) and re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", r):
        out.append(("pysyn.declared_interpreter_release", {"doc": "declaration", "release": r}))
    return out


def document(decls, constructs, expected, pair, release=()):
    """A case's expected facts as a document: the document; its route facts in the document's order, each with its
    id, its place and its "METHOD path"; the gaps that withhold the route kind, each with its construct and, for a
    gap of a field, the id of the one route fact it withholds (none for a gap of a file); and the id of the trunk's
    pair fact, which stands first as the trunk's step makes it first."""
    d = Document(decls)
    pair_id = d.emit("trunk.input_pair", {"pair_sha256": pair})
    for kind, values in release:
        d.emit(kind, values)
    for at in sorted({tuple(f["at"]) for f in expected if "at" in f and len(f["at"]) == 5}):
        d.node(at)
    routes, withheld = [], []
    for kind in FACT_ORDER:
        for f in [x for x in expected if x["kind"] == kind]:
            i, v = d.lay(f)
            if kind == "fastapi.route":
                routes.append({"id": i, "path": v["path"], "node": v["node"], "index": v["index"],
                               "key": "%s %s" % (v["method"], v["path_template"])})
    # what the scope of a handler's definition holds that the route's five lookups read
    for f in [x for x in expected if x["kind"] in IN_BODY_KINDS]:
        d.stand_in(f["kind"], f["at"], f["values"])
    count = 0
    for g in [x for x in expected if x["kind"] == "syn.gap"]:
        if g["extent"] == "fact" and g["withholds_kind"] in IN_BODY_KINDS:
            # a gap of the Python half of one fact of a kind the route's five lookups read, at the place of that
            # fact, naming it: the stand-in laid there, or, where none is (the fact stands missing), the id the
            # fact would hold, which no fact of the document holds
            at = tuple(g["withholds_at"])
            named = d.seen.get((g["withholds_kind"], at)) or fact_id(g["withholds_kind"], ["not_laid"] + list(at))
            values = {o["name"]: None for o in decls["syn.gap"]["operands"]}
            values.update({k: at[1 + PLACE.index(k)] for k in PLACE})
            values.update(path=at[0], node=d.node(at), construct=g["construct"], withholds_kind=g["withholds_kind"],
                          extent="fact", withholds_path=at[0], withholds_fact=named, gap_reason=g["gap_reason"],
                          index=count, language="python")
            count += 1
            d.emit("syn.gap", values)
            continue
        if g["extent"] == "fact":
            # a gap of a field: one fact of one kind
            if g["withholds_kind"] == "fastapi.declared_public_route":
                raise SystemExit("make_cases: a gap of one fact that withholds the declared kind: the evaluator "
                                 "reads it by the fact it names, and this reading does not read it")
            i, fact = d.gap_of_field(g, count)
            count += 1
            if g["withholds_kind"] == "fastapi.route":
                withheld.append((i, g["construct"], fact))
            continue
        if g["extent"] == "input":
            # a gap of the declaration: the one kind it names, over the whole input. It withholds the declared
            # kind and never the route kind: the routes' row runs
            if g["withholds_kind"] not in ("fastapi.declared_public_route", "fastapi.declared_carrier"):
                raise SystemExit("make_cases: a gap of the input's extent that withholds %s" % g["withholds_kind"])
            values = {o["name"]: None for o in decls["syn.gap"]["operands"]}
            values.update(construct=g["construct"], withholds_kind=g["withholds_kind"], extent="input",
                          gap_reason=g["gap_reason"], index=count, language="python")
            count += 1
            d.emit("syn.gap", values)
            continue
        # a gap of a file withholds every kind of its construct
        for k in next(c["kinds"] for c in constructs if c["id"] == g["construct"]):
            values = {o["name"]: None for o in decls["syn.gap"]["operands"]}
            values.update(construct=g["construct"], withholds_kind=k, extent=g["extent"],
                          withholds_path=g["withholds_path"], gap_reason=g.get("gap_reason", "parse_failed"),
                          index=count, language="python")
            count += 1
            i = d.emit("syn.gap", values)
            if k == "fastapi.route":
                withheld.append((i, g["construct"], None))
    return d.out, routes, withheld, pair_id


def folded(members):
    """A fold's word over its members' words, none standing for a member that is not known: the first word of the
    order that a known member carries; but beside a member that is not known only the order's FIRST word decides
    (a later row may not fire while an earlier one may), so the fold is then that word or not known."""
    if None in members:
        return FOLD[0] if FOLD[0] in members else None
    return next(w for w in FOLD if w in members)


def kind_wide(facts):
    """The kinds a gap of the document withholds at its widest, by the kernel's rule (kernel/src/eval/lookup.rs,
    `named_fact`, `kind_wide`): every gap but one of extent `fact` whose `withholds_fact` is the id of exactly one
    fact of the document, of the gap's withheld kind, that is not known or holds null on an operand. Such a gap
    takes no part in a lookup; every other gap withholds its kind from every lookup into it."""
    by_id = {}
    for f in facts:
        by_id.setdefault(f["id"], []).append(f)
    out = set()
    for g in facts:
        if g["kind"] != "syn.gap":
            continue
        v = g["values"]
        named = by_id.get(v.get("withholds_fact"), []) if v.get("extent") == "fact" else []
        safe = (len(named) == 1 and named[0]["kind"] == v.get("withholds_kind")
                and (named[0]["status"] != "known" or any(x is None for x in named[0]["values"].values())))
        if not safe:
            out.add(v.get("withholds_kind"))
    return out


def walk(rows, values):
    """THE EVALUATOR's READING OF ONE FACT BY A TABLE, three-valued: a test over an operand that is null is UNKNOWN;
    a row is NO where a test is no, YES where every test is yes, UNKNOWN else; the first row that is not NO is the
    firing row; the answer is the firing row's word where it is YES, and NOT KNOWN (none) else. So a field a gap
    withholds decides nothing: an answer is known only where the firing row and every row before it read operands
    that are told."""
    for row in rows:
        state = "yes"
        for test in row["when"]:
            literal = set(test) == {"kind", "field", "value"} and test["kind"] == "literal"
            member = set(test) == {"kind", "field", "set"} and test["kind"] == "member"
            if not (literal or member) or set(test["field"]) != {"name"}:
                raise SystemExit("make_cases: line %s of the routes' table holds a test that is not one field "
                                 "against one literal or a set of them: this reading does not read it" % row.get("rank"))
            v = values.get(test["field"]["name"])
            if v is not None and (v != test["value"] if literal else v not in test["set"]):
                state = "no"
            elif v is None and state == "yes":
                state = "unknown"
        if state == "yes":
            return row["reason_ref"]
        if state == "unknown":
            return None
    raise SystemExit("make_cases: no line of the routes' table fires")


def case_release(folder, name):
    """The release facts of one case of apps/, from its declaration and its folder's files as SOURCES.json holds
    them."""
    with open(os.path.join(folder, "apps", name, "declaration.json"), encoding="utf-8") as f:
        decl = json.load(f)
    with open(os.path.join(folder, "apps", name, "SOURCES.json"), encoding="utf-8") as f:
        files = {p: "\n".join(t) for p, t in json.load(f).items()}
    return release_facts(decl, files)


def lines_of(name, routes, withheld, walked, pair_id, tried):
    """What a printer over the eval word prints for one case: one line an answer. An answer's id is its rule's id,
    `:m:` and the id of the first fact it rests on; its evidence lists every fact it rests on; its values stand in
    the order of its kind's operands. Returns the lines and the requirement's folded word (none where no word is
    folded).

    `walked` gives each route fact's word as the routes' table reads it (`walk`), none for a route that is not
    known. A gap WIDER than one fact that withholds the route kind leaves the routes' row not run. A gap of ONE
    FIELD leaves its fact known, and the row runs. Each fold reads the first word of the order that stands, and
    where no known member carries a fails a member that is not known may, so the fold is then not known. The lines
    of a member that is not known are written to the evaluator's form for one (status uncertain, the row's own
    word for not known, a null word)."""
    def cell(v):
        return "null" if v is None else str(v)

    def line(i, kind, status, reason, evidence, values):
        return "case %s: %s %s %s %s [%s] {%s}" % (name, i, kind, status, cell(reason), ",".join(evidence),
                                                  ",".join("%s=%s" % (k, cell(v)) for k, v in values))
    if any(fact is None for _, _, fact in withheld):
        # a gap wider than one fact withholds the route kind: the routes' rows give no answer and each reading
        # names the gap; the tree's two rows answer all the same
        gaps = ",".join(i for i, _, _ in withheld)
        return ["case %s: exit 0: answers 0" % name] + [
            "case %s: reading %s uncertain %s gaps [%s] empty []" % (name, rule, withheld[0][1], gaps)
            for rule in ("guard1", "guard1_part", "guard1_obligation")], None
    if not routes:
        # no route fact: the part has no answer to fold, and the obligation reads a part that is not known
        return ["case %s: exit 0: answers 2" % name,
                line("guard1_part:e", "fastapia.fold_part", "uncertain", "missing_input", [],
                     [("for", OBLIGATION), ("part", "routes"), ("word", None), ("missing", "guard1")])] + [
                # a fails stands first in the fold, and the routes' part that is not known may carry one: the
                # requirement is not known, of a tried application and of any other folder alike
                line("guard1_obligation:m:guard1_part:e", "fastapia.obligation", "uncertain", "unread",
                     ["guard1_part:e"],
                     [("obligation", OBLIGATION), ("word", None), ("missing", None)])], None
    out, answers, words = [], [], []
    for r in routes:
        word = walked[r["id"]]
        answers.append("guard1:m:" + r["id"])
        words.append(word)
        out.append(line(answers[-1], "fastapia.guard1", "known" if word else "uncertain", None if word else "unread",
                        [r["id"]], [("path", r["path"]), ("node", r["node"]), ("index", r["index"]),
                                    ("area", "guard"), ("word", word), ("missing", None)]))
    fold = folded(words)
    part = "guard1_part:m:" + answers[0]
    out.append(line(part, "fastapia.fold_part", "known" if fold else "uncertain", None if fold else "unread", answers,
                    [("for", OBLIGATION), ("part", "routes"), ("word", fold), ("missing", None)]))
    top = folded([fold])
    out.append(line("guard1_obligation:m:" + part, "fastapia.obligation", "known" if top else "uncertain",
                    None if top else "unread", [part],
                    [("obligation", OBLIGATION), ("word", top), ("missing", None)]))
    return ["case %s: exit 0: answers %d" % (name, len(out))] + out, top


# DOCUMENTS WRITTEN BY HAND. No source of this folder makes them and no maker is run on them: a tried application's
# pair is the sum of its bytes, so a tried application with one route more can be no folder of `apps/`. Each is the
# first rung's control's expected facts with ONE FURTHER ROUTE FACT, the control's second with another place and
# path and a return annotation on its function (so its form is outside the rows'), under the control's own pair or
# under a pair that is no tried application's (the sha256 of the text NOT_TRIED_TEXT); and, in two of them, a gap
# that withholds that one route fact. The words are written here by hand, as the cases' are.
NOT_TRIED_TEXT = "a pair that is no tried application's\n"
BY_HAND_BASE = "tried-first-rung-control"
BY_HAND_ROUTE = "GET /ledger/unread"
BY_HAND = [
    # THE BREACH IS OF THE FIRST RUNG's FORM: since the rung's lines left the rule set its route reads the last line's
    # open, so none of these documents reads fails or middleware_not_read any longer; they are kept, with their
    # words written again, as the record of what the table answers over a rung-form breach beside each other route
    {"name": "by-hand-tried-breach-beside-an-unread-route", "tried": True, "gap": False, "reading": "not_established",
     "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "a tried application's pair; the rung's control's route with no guard beside one route outside the "
             "form: the first rung's form is of no line, so the breach reads open and no fails decides"},
    {"name": "by-hand-other-folder-breach-beside-an-unread-route", "tried": False, "gap": False,
     "reading": "not_established", "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "the same facts under a pair that is no tried application's: the tried pairs no longer bind, and the "
             "rung-form breach reads open as under the tried pair"},
    {"name": "by-hand-tried-breach-beside-a-route-withheld", "tried": True, "gap": True, "reading": "not_established",
     "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "a tried application's pair; the rung-form breach beside one route whose owner and closed form gaps "
             "of a field withhold. A gap of one field withholds that field alone: that route's fact stands known "
             "and reads open by its own form, which the first line of the table answers before any line reads a "
             "withheld field; the breach reads open too, of no line"},
    {"name": "by-hand-breach-beside-an-added-middleware", "tried": False, "gap": False,
     "reading": "not_established", "middleware": "added",
     "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "the breach's facts with the application's middleware word added: the twin that answered "
             "middleware_not_read stood before a line of the first rung's form, which left the rule set, so the "
             "route reads the last line's open. No source makes these facts: a middleware makes the surface other "
             "and the route's form outside the rows' (the case middleware-call-route-unguarded and its two siblings try that from source)"},
    {"name": "by-hand-breach-beside-a-middleware-not-read", "tried": False, "gap": False,
     "reading": "not_established", "middleware": "unread",
     "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "the breach's facts with the application's middleware word unread: the route reads the last line's "
             "open"},
    {"name": "by-hand-other-folder-breach-beside-a-route-withheld", "tried": False, "gap": True,
     "reading": "not_established",
     "routes": {"GET /ping": N, "GET /ledger/entries": O, BY_HAND_ROUTE: O},
     "note": "the same under a pair that is no tried application's: the rung-form breach reads open, and the "
             "withheld fields decide nothing"},
]


def page_says(folder, page, texts):
    """Stops where a page of the folder does not say what this program counts: a count written on a page is held
    to the program's own, so that a page cannot go stale in silence. A page's line breaks are read as spaces. A
    folder that holds no such page (cases laid elsewhere) is not asked."""
    path = os.path.join(folder, page)
    if not os.path.exists(path):
        return
    with open(path, encoding="utf-8") as f:
        said = " ".join(f.read().split())
    for t in texts:
        if " ".join(t.split()) not in said:
            raise SystemExit("make_cases: %s does not say: %s" % (page, t))


def by_hand_expected(spec, base):
    """The expected facts of a hand-written document: the base case's, one further route fact, and where the spec
    says so one gap that withholds the route kind at that fact."""
    facts = json.loads(json.dumps(base))
    # THE RELEASE STATED, by hand: every route of the control reads `release` stated, as a declaration that states
    # `interpreter_release` gives it (the control's own states none); and where the spec names one, the
    # application's middleware word on every route (`middleware`)
    for f in facts:
        if f["kind"] == "fastapi.route":
            f["values"]["release"] = "stated"
            if spec.get("middleware"):
                f["values"]["middleware"] = spec["middleware"]
    route = json.loads(json.dumps([f for f in facts if f["kind"] == "fastapi.route"][-1]))
    path = route["at"][0]
    last = max(f["at"][3] for f in base if len(f.get("at", ())) == 5)
    route["at"] = [path, last + 6, 1, last + 6, 26]
    route["values"]["handler"]["at"] = [path, last + 7, 0, last + 8, 26]
    if route["values"].get("handler_scope") is not None:
        route["values"]["handler_scope"] = {"kind": "syn.scope", "at": [path, last + 7, 0, last + 8, 26]}
    route["values"].update(path_template=BY_HAND_ROUTE.split(" ")[1], handler_returns_annotated=True,
                           route_form="outside_form")
    if spec["gap"]:
        # the route's owner is not read, and so its closed form is not written: the two gaps the table gives
        route["values"].update(owner_form="unread", owner_kind=None, owner=None, module_closed=None)
    facts.append(route)
    return facts + field_gaps([route])


def write_eval(folder):
    """FOLDER/documents/<case>.json, FOLDER/INPUTS.json and FOLDER/EXPECTED.txt, from FOLDER/apps as the first form
    wrote it. It reads no source and calls no kernel."""
    decls, constructs = {}, []
    for path in [os.path.join(REPO, v) for v in VOCAB] + [os.path.join(HERE, k) for k in OWN_KINDS]:
        with open(path, encoding="utf-8") as f:
            kinds = json.load(f)
        decls.update({k["id"]: k for k in kinds["kinds"]})
        constructs += kinds.get("gap_constructs", [])
    with open(os.path.join(folder, "apps", "EXPECTED-ANSWERS.json"), encoding="utf-8") as f:
        answers = json.load(f)
    # THE FOLDS REST ON ONE THING OF THE RULE SET, held here: beside a member that is not known, a fold is
    # known only where a known member carries the word of its table's FIRST line. `folded` takes that word to be the
    # order's first; so each fold table of the rule set must open with the line that tests it.
    with open(os.path.join(folder, "RULES.json"), encoding="utf-8") as f:
        rule_set = json.load(f)
    fold_tables = [r for r in rule_set if r["input_kind"][0].startswith("fastapia.")]
    for r in fold_tables:
        first = r["parameters"]["table"]["rows"][0]
        if [(p["field"]["name"], p["value"]) for p in first["when"]] != [("word", FOLD[0])] or first["reason_ref"] != FOLD[0]:
            raise SystemExit("make_cases: the fold table of %s does not open with the line that tests %s" % (
                r["rule_id"], FOLD[0]))
    readings = {"fails": "disproven", "open": "not_established", W: "not_established", U: "not_established",
                R: "not_established",
                M: "not_established", A: "not_established", "holds": "holds", "no_case": "none"}
    # the routes' table, read from the rule set as written, and the tried applications' literals: what the walk
    # needs beside a route's own fact
    table = next(r for r in rule_set if r["rule_id"] == "guard1")["parameters"]["table"]["rows"]
    literals = [pair for _, pair in tried_pairs()]

    def walked_of(name, facts, routes, words):
        """Each route fact's word by the walk, with the two memberships the table reads and the fact does not
        hold: `public` (listed where a declared public route's fact names the route's method and path) and
        `tree_N` (tried where the document's pair is the N-th literal). Where a gap wider than one fact withholds
        the declared kind the list is not whole: a route a fact names is listed all the same, and of a route no
        fact names `public` is NOT KNOWN, as the evaluator's membership reads it. STOPS where a route's walked word
        is not the word written by hand; a route the walk leaves not known is one written not known by hand (no
        word)."""
        by_id = {f["id"]: f for f in facts}
        listed = {(f["values"]["method"], f["values"]["path_template"]) for f in facts
                  if f["kind"] == "fastapi.declared_public_route"}
        pair = next(f["values"]["pair_sha256"] for f in facts if f["kind"] == "trunk.input_pair")
        # the document's own gap that withholds the declared kind wider than one fact
        withheld_list = any(f["kind"] == "syn.gap" and f["values"]["extent"] != "fact"
                            and f["values"]["withholds_kind"] == "fastapi.declared_public_route" for f in facts)
        withheld_kinds = kind_wide(facts)
        out = {}
        for r in routes:
            values = dict(by_id[r["id"]]["values"])
            values["public"] = ("listed" if (values["method"], values["path_template"]) in listed else
                                None if withheld_list else "unlisted")
            for n, literal in enumerate(literals, 1):
                values["tree_%d" % n] = "tried" if pair == literal else "none"
            # the five lookups of the handler's scope, as the evaluator fills them from the document: null where the
            # scope is null or a gap that is kind-wide by the kernel's rule withholds the kind looked in (`kind_wide`)
            for lk, kind, field, scope_kind, some, none in IN_BODY:
                scope = values.get("handler_scope")
                if scope is None or kind in withheld_kinds:
                    values[lk] = None
                    continue
                values[lk] = some if any(
                    f["kind"] == kind and f["values"].get(field) == scope
                    and (scope_kind is None or f["values"].get("scope_kind") == scope_kind) for f in facts) else none
            out[r["id"]] = walk(table, values)
            if out[r["id"]] != words[r["key"]]:
                raise SystemExit("make_cases: %s: %s reads %s by the routes' table, %s is written by hand" % (
                    name, r["key"], out[r["id"]] or "not known", words[r["key"]] or "not known"))
        return out

    os.makedirs(os.path.join(folder, "documents"), exist_ok=True)
    inputs, lines, tally = [], [], {"answers": 0, "withheld": 0, "no route": 0}
    under_a_gap = {}                                     # the word of each route that has a field under a gap
    for name, want in answers.items():
        if want.get("stop"):
            # a case that expects the stop: no document (STOP), and one a former run wrote is taken away
            if os.path.exists(os.path.join(folder, "documents", name + ".json")):
                os.remove(os.path.join(folder, "documents", name + ".json"))
            continue
        with open(os.path.join(folder, "apps", name, "EXPECTED-FACTS.json"), encoding="utf-8") as f:
            expected = json.load(f)
        facts, routes, withheld, pair_id = document(decls, constructs, expected, want["pair_sha256"],
                                                    case_release(folder, name))
        wide = any(fact is None for _, _, fact in withheld)
        walked = {} if wide else walked_of(name, facts, routes, want["routes_under_the_test"])
        for fact in {fact for _, _, fact in withheld if not wide}:
            under_a_gap[(name, fact)] = walked[fact]
        mine, fold = lines_of(name, routes, withheld, walked, pair_id, want["tried_application"])
        # the word folded from the routes' words is the reading written by hand
        if (readings[fold] if fold else "not_established") != want["reading"]:
            raise SystemExit("make_cases: %s: the route words fold to %s, the reading written is %s" % (
                name, fold, want["reading"]))
        tally["withheld" if wide else "no route" if not routes else "answers"] += 1

        with open(os.path.join(folder, "documents", name + ".json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(facts, indent=1) + "\n")
        inputs.append({"case": name, "rules": "RULES.json", "kinds": list(VOCAB + OWN_KINDS), "words": "WORDS.json",
                       "facts": "documents/%s.json" % name, "served": True})
        lines += mine
    with open(os.path.join(folder, "apps", BY_HAND_BASE, "EXPECTED-FACTS.json"), encoding="utf-8") as f:
        base = json.load(f)
    by_hand = {}
    for spec in BY_HAND:
        name = spec["name"]
        pair = answers[BY_HAND_BASE]["pair_sha256"] if spec["tried"] else sha_text(NOT_TRIED_TEXT)
        facts, routes, withheld, pair_id = document(decls, constructs, by_hand_expected(spec, base), pair,
                                                    case_release(folder, BY_HAND_BASE))
        if bool(withheld) != spec["gap"] or (spec["routes"] is not None and
                                             [r["key"] for r in routes] != list(spec["routes"])):
            raise SystemExit("make_cases: %s: the document is not the one its words were written for" % name)
        wide = any(fact is None for _, _, fact in withheld)
        walked = {} if wide else walked_of(name, facts, routes, spec["routes"])
        for fact in {fact for _, _, fact in withheld if not wide}:
            under_a_gap[(name, fact)] = walked[fact]
        mine, fold = lines_of(name, routes, withheld, walked, pair_id, spec["tried"])
        if (readings[fold] if fold else "not_established") != spec["reading"]:
            raise SystemExit("make_cases: %s: the route words fold to %s, the reading written is %s" % (
                name, fold, spec["reading"]))
        with open(os.path.join(folder, "documents", name + ".json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(facts, indent=1) + "\n")
        inputs.append({"case": name, "rules": "RULES.json", "kinds": list(VOCAB + OWN_KINDS), "words": "WORDS.json",
                       "facts": "documents/%s.json" % name, "served": True})
        lines += mine
        by_hand[name] = {"obligation": OBLIGATION, "reading": spec["reading"],
                         "tried_application": spec["tried"],
                         "pair_sha256": pair, "routes_under_the_test": spec["routes"], "note": spec["note"]}
    with open(os.path.join(folder, "documents", "BY-HAND.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(by_hand, indent=1) + "\n")
    with open(os.path.join(folder, "INPUTS.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"cases": inputs}, indent=1) + "\n")
    with open(os.path.join(folder, "EXPECTED.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    said = ["documents %d (written by hand %d); EXPECTED.txt lines %d; cases with answers %d, with the route kind "
            "withheld wider than one fact %d, with no route %d" % (
                len(inputs), len(BY_HAND), len(lines), tally["answers"], tally["withheld"], tally["no route"]),
            "routes with a field under a gap: %d; by the word the routes' table gives each: %s" % (
                len(under_a_gap), ", ".join("%s %d" % (w, [x or "not known" for x in under_a_gap.values()].count(w))
                                            for w in sorted({x or "not known" for x in under_a_gap.values()})))]
    for line in said:
        print(line)
    page_says(folder, "NOTES.md", said + ["`INPUTS.json` names %d documents, %d of them a case's and %d written by hand" % (
        len(inputs), len(inputs) - len(BY_HAND), len(BY_HAND))])
    print("fold tables of the rule set %d (%s); the first line of each tests the word %s" % (
        len(fold_tables), ", ".join(r["rule_id"] for r in fold_tables), FOLD[0]))
    return 0


def main(argv):
    if len(argv) == 2 and argv[0] == "--eval":
        return write_eval(argv[1])
    laid = len(argv) == 2 and argv[0] == "--files"
    if len(argv) != 1 and not laid:
        sys.stderr.write("usage: make_cases.py [--files] OUT_DIR | make_cases.py --eval FOLDER\n")
        return 2
    out, answers, tally, differ, closed_words, rows_not_run = argv[-1], {}, {}, [], {}, 0
    kinds_of = construct_kinds()
    routes_not_known = cases_not_known = 0
    on_tried = handed_on_tried()
    cases = moved(CASES + tried_cases() + on_tried)
    literals = {p for _, p in tried_pairs()}
    names = [c["name"] for c in cases]
    assert len(names) == len(set(names))
    for c in cases:
        if "declaration_text" in c:
            decl_text = c["declaration_text"]
            decl = json.loads(decl_text)
        else:
            decl = {"schema": "assure.identity.declaration/v1", "id": "case-" + c["name"], "stack": "python/fastapi",
                    "app_roots": ["app"], "credentials": "none", "requirements_file": "requirements.md"}
            if c["public"] is not None:
                decl["public_routes"] = c["public"]
            if c.get("release_want", c["want"]) in ("holds", "disproven") or any(
                    w in (H, F, U, M, A, W) for w in c.get("release_routes", c["routes"]).values()):
                # a case whose form can read holds or fails, or a route the declared carrier's word, the
                # middleware's, the absence test's port word or the word of a test that misses a value, carries
                # the release facts a customer's does: the lines that decide a word ask the release stated
                decl.update(RELEASE_DECLARED)
                c["files"] = dict(c["files"], **{RELEASE_LOCK: RELEASE_LOCK_TEXT})
            if "credentials" in c:
                # a case of the declared carrier: its declaration's credentials as the case writes them
                if c["credentials"] is None:
                    del decl["credentials"]
                else:
                    decl["credentials"] = c["credentials"]
            elif not code_refused(c["files"]) and c["want"] != STOP:
                # A GUARD-FORM CASE's declaration gains the one credential each place and name its guards test,
                # so that a case reads as it read before the declared carrier was asked
                read(c["files"], decl, c.get("switch"))
                tested = list(dict.fromkeys(TESTED))
                if tested:
                    decl["credentials"] = [credential_for(k, n, i) for i, (k, n) in enumerate(tested)]
            decl_text = json.dumps(decl, indent=1) + "\n"
        refused = code_refused(c["files"])
        if refused or c["want"] == STOP:
            # THE STOP, written by hand (`want`) and derived (the code stage's refusal): the two must agree. No
            # expected facts are written, and a file a former run wrote is taken away
            if not (refused and c["want"] == STOP and not c["routes"] and not c.get("handed")):
                differ.append((c["name"], c["want"], "refused " + str(refused), c["routes"], {}))
            folder = os.path.join(out, c["name"])
            os.makedirs(folder, exist_ok=True)
            if os.path.exists(os.path.join(folder, "EXPECTED-FACTS.json")):
                os.remove(os.path.join(folder, "EXPECTED-FACTS.json"))
            parts = [("declaration.json", decl_text)]
            if not laid:
                parts.append(("SOURCES.json", json.dumps({p: t.split("\n") for p, t in c["files"].items()},
                                                         indent=1) + "\n"))
            for path, text in c["files"].items() if laid else ():
                os.makedirs(os.path.dirname(os.path.join(folder, path)), exist_ok=True)
                with open(os.path.join(folder, path), "w", encoding="utf-8", newline="\n") as f:
                    f.write(text)
            for name, text in parts:
                with open(os.path.join(folder, name), "w", encoding="utf-8", newline="\n") as f:
                    f.write(text)
            answers[c["name"]] = {"obligation": OBLIGATION, "reading": None, "stop": STOP,
                                  "stop_because": STOP_BECAUSE, "refused_files": refused,
                                  "tried_application": c["tried"], "pair_sha256": pair_of(c["files"], decl_text),
                                  "routes": {}, "routes_under_the_test": {},
                                  "declaration_is_an_entry_of_the_folder": "declaration.json" in c["files"],
                                  "of_handed_facts": False, "note": c["note"]}
            tally[STOP] = tally.get(STOP, 0) + 1
            continue
        facts = read(c["files"], decl, c.get("switch"))
        if c.get("delta"):
            facts = apply_delta(facts, c["delta"])
        words, reading = answer(facts)
        pair = pair_of(c["files"], decl_text)
        if reading != c["want"] or words != c["routes"]:
            differ.append((c["name"], c["want"], reading, c["routes"], words))
        folder = os.path.join(out, c["name"])
        os.makedirs(folder, exist_ok=True)
        for path, text in c["files"].items() if laid else ():
            os.makedirs(os.path.dirname(os.path.join(folder, path)), exist_ok=True)
            with open(os.path.join(folder, path), "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
        # the declaration is written in the case's folder for the run programs to hand beside the application;
        # where the application's own folder holds it as a file (a tried application whose run laid it there) the
        # bytes are the same and the answers' file says it is an entry too
        if c["files"].get("declaration.json", decl_text) != decl_text:
            raise SystemExit("make_cases: %s: the folder's declaration is not the one handed" % c["name"])
        parts = [("declaration.json", decl_text)]
        if not laid:
            parts += [("SOURCES.json", json.dumps({p: t.split("\n") for p, t in c["files"].items()}, indent=1) + "\n"),
                      ("EXPECTED-FACTS.json", json.dumps(facts, indent=1) + "\n")]
        # a case of handed facts carries the statement of what is changed, for the run programs
        if c.get("handed") and not laid:
            parts.append(("HANDED.json", json.dumps(c["handed"], indent=1) + "\n"))
            if c.get("handed_declaration") is not None:
                parts.append(("HANDED-DECLARATION.json", c["handed_declaration"]))
        for name, text in parts:
            with open(os.path.join(folder, name), "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
        # by hand: the routes' reading and whether the case is a tried application; derived: the reading of the
        # routes' words and whether the case's pair is a literal made from a row's own case
        if (pair in literals) != c["tried"]:
            differ.append((c["name"], "tried " + str(c["tried"]), "pair a literal " + str(pair in literals), {}, {}))
        # the module's closed form on the routes, by word: an import set counts as `imports`
        for w in sorted({"imports" if str(f["values"]["module_closed"]).startswith("imports:") else
                         str(f["values"]["module_closed"]) for f in facts if f["kind"] == "fastapi.route"}):
            closed_words[w] = closed_words.get(w, 0) + 1
        # a gap wider than one fact that withholds the route kind leaves the routes' row not run and the
        # requirement not established; a gap of one field leaves its route's fact known and the row runs
        route_gaps = [g for g in facts if g["kind"] == "syn.gap" and withholds_route(g)]
        wide = [g for g in route_gaps if g["extent"] != "fact"]
        port_fails = not c["tried"] and any(port_reads(facts, k, kinds_of) == "fails" for k in c["routes"])
        final = "not_established" if wide else under_the_test(c["want"], c["tried"], port_fails)
        ports = port_keys(facts)
        # by hand: the routes the table leaves not known; derived: the same from the expected facts
        # the tried pairs no longer bind: every folder is read as a tried application's was, the tried lines first
        unknown = not_known(facts, {}) if list_withheld(facts) else []
        if unknown != sorted(NOT_KNOWN_BY_HAND.get(c["name"], [])):
            differ.append((c["name"], "routes not known " + str(sorted(NOT_KNOWN_BY_HAND.get(c["name"], []))),
                           "derived " + str(unknown), {}, {}))
        routes_not_known += len(unknown)
        cases_not_known += bool(unknown)
        under = {k: None if k in unknown else route_under_the_test(
                     w, c["tried"], port_reads(facts, k, kinds_of) or ports.get(k))
                 for k, w in c["routes"].items()}
        rows_not_run += bool(wide)
        answers[c["name"]] = {"obligation": OBLIGATION, "reading": final, "routes_reading": c["want"],
                              "tried_application": c["tried"], "pair_sha256": pair, "routes": c["routes"],
                              "routes_under_the_test": under,
                              "declaration_is_an_entry_of_the_folder": "declaration.json" in c["files"],
                              "routes_row_not_run": bool(wide),
                              "of_handed_facts": bool(c.get("handed")),
                              "note": c["note"]}
        tally[final] = tally.get(final, 0) + 1
    if not laid:
        with open(os.path.join(out, "EXPECTED-ANSWERS.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(answers, indent=1) + "\n")
    for d in differ:
        print("DIFFERS %s: written %s, derived %s; routes written %s, derived %s" % d)
    handed_cases = [c for c in cases if c.get("handed")]
    assert set(NOT_KNOWN_BY_HAND) <= set(names)
    said = [
        "cases %d (made up %d, tried %d, of handed facts on a tried application's document %d); hand-written and "
        "derived answers agree on %d; %s" % (
            len(cases), len(CASES), len(cases) - len(CASES) - len(on_tried), len(on_tried),
            len(cases) - len({d[0] for d in differ}),
            ", ".join("%s %d" % kv for kv in sorted(tally.items()))),
        "cases of handed facts (a base case's source, and facts of its document changed before the FastAPI "
        "steps are handed them): %d" % len(handed_cases),
        "module_closed on the routes, cases by word (a case of two words counts twice; `imports` for a set of "
        "names): %s" % ", ".join("%s %d" % kv for kv in sorted(closed_words.items())),
        "cases whose routes' row is not run (the route kind withheld wider than one fact): %d" % rows_not_run,
        "routes the routes' table leaves not known (the declared list withheld, the route's form of the rows'; or "
        "the module's closed form null where a port line asks it): %d, "
        "in %d cases, each written by hand" % (routes_not_known, cases_not_known),
    ]
    for line in said:
        print(line)
    if not laid and not differ:
        # the folder's two pages state these counts: held here
        folder = os.path.dirname(os.path.abspath(out))
        page_says(folder, "README.md", [
            "%d applications with their expected facts and answers" % len(cases),
            "%d of the applications are made up; %d are the modules that premise rows were run on" % (
                len(CASES), len(cases) - len(CASES) - len(on_tried)),
            "%d more are the first rung's own folder with facts of its document changed" % len(on_tried)])
        page_says(folder, "NOTES.md", said + [
            "Of the %d cases, the first rung's folder reads not established" % len(cases),
            "CASES OF HANDED FACTS. %d cases are of facts" % len(handed_cases),
            "for %d of the %d." % (sum(bool(c.get("delta")) for c in handed_cases), len(handed_cases))])
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
