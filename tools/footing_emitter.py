#!/usr/bin/env python3
"""Writes one small application folder from one shape, by one grammar.

    python3 -I -B tools/footing_emitter.py --shape SHAPE.json --grammar GRAMMAR.json --out DIR [--shared-requests]

The shape is one JSON object in the grammar's closed form; the grammar is one JSON file (the tree's own is
tools/footing/<framework>.grammar.json). The emitter imports nothing but the interpreter's own library, starts no
process, opens no network connection, reads no clock and no environment, and writes nowhere but at DIR and under it, by the path as given (each part of it held to be a real directory once, at setup).

Exit 0: the folder is written: the declaration and the manifest at its top, the manifest's key registrations listing
each way a route is reached from a top, with its route, method, top and joined path, one source file per module in the
grammar's subfolder, and nothing else; stderr holds no line.
Exit 2: a setup error: one line on stderr naming the place; nothing is written. DIR must be absent (its parent a real
directory) or a real directory that lists no entry, with no link at it or at any part of its path as given; an
existing DIR is listed, never removed or made again, so its mode is kept.
Exit 1 is the self-check's: one line that names the file and what is wrong, with the count where a count differs, and nothing left in DIR that the run made.
A failed write ends with exit 1 as well. The line is of one of two forms. "self-check: FILE: WHAT". "write: FILE: errno N": a folder made, a create, a write, a sync, a close, a rename or a
read-back the system refused, N the error's number; FILE is the path as the manifest names it, the subfolder's name
for the subfolder, and DIR as given for DIR itself.
On exit 1 every path the run created is removed, the newest first, so DIR holds what it held before the run. Only
where a removal itself fails is anything left: the line then ends "; left: PATH", naming, by the name the manifest gives it, the first path not removed (for a .NAME.part file, its NAME),
and what stays is each created path whose removal failed, under the name it then has (a .NAME.part file, a file under
its own name, the subfolder, or DIR where the run made it), and the folders that hold them.

A grammar holds the constructs application and route; each of the other six the emitter reads (router, the two
includes, the two guards, import_from) is held or not. Of a construct it holds the emitter asks the fields it reads,
as for a grammar of all eight; of one it lacks it asks nothing, and a shape that holds an object of it is refused as
an object of any construct the grammar does not know. A grammar without application or route is a setup error.

Every text it prints that came from a file or an argument stands on one line, every character outside printable
ASCII, and the backslash, in a backslash code form. Each file is made by an exclusive create of .NAME.part beside its
place, never through a link at .NAME.part itself, its bytes written whole and synced, then one rename onto NAME; so no file stands under its
own name part-written. Each path is recorded as created the moment its create or rename returns.

The switch --shared-requests, an argument with no value, changes two things. The test of routes refuses nothing: two
registrations under one method that could answer one request by its relation (one number of segments, and at each
place a name in braces on either side or equal text) are no setup error; every other test of setup runs as without the
switch, in the same order, with the same lines. And the manifest gains shared_requests, its last key, a list: one entry
for each pair of registrations under one top that the relation finds, every pair (three registrations on one request
give three), in the order the test meets them: the routes in the shape's order, each route's joined paths in the order
full_paths gives them, and for each, the registrations already met, in the order met. An entry is
{"registrations": [I, J], "method": M, "paths": [P, Q]}: I and J the two places in the manifest's registrations,
counted from 0, the one met first standing first, and P and Q their joined paths in the same order. A pair under two
tops is not listed, though without the switch the test still refuses it. A shape with no such pair gives the empty
list. With the switch only, after the module files' self-check, the manifest is read back and its member held against
the registrations read back: each entry's two places stand there with its method and its paths and under one top; the
two meet the relation; no pair is listed twice; and the number of pairs the relation finds there under one top is the
member's length. A failure is the self-check's exit 1 and line, with the undo. The order of the registrations, in the
manifest and in the source, is the shape's, as without the switch; the switch adds no sort, no choice and no merging
of two registrations, and each route's function keeps its own ANSWERS["<name>"]. Without the switch the emitter runs as before: the same exits, the same lines
and the same bytes, but the manifest's emitter_sha256, which is this file's own digest. The line for an argument it
does not take names the three flags that take a value, not the switch.

A grammar may give one field of the class name on the construct guard_dependency its own renders (the tree's grammar
gives none). An object of that construct may then give that field, a name: one more parameter of its function,
written first in each hole the field's renders name (each a hole the construct's field of the class params renders):
its item, then, where the params field's text there is not empty, the field's own sep and that text. It counts as one
parameter against the bound of params, and a parameter of the params field of the same name is a setup error, as two
parameters of one name are. Under a grammar that gives no such field the key is unknown in the shape, as is any key
the grammar does not give.
Not established: that the release binds a parameter so written to the call's request object. Work that would
establish it: a premise that states it and a footing that shows it.
Not established: that the form reaches a guard whose request parameter is annotated in another way an application may
write it. Work that would establish it: a form and rows for each such way, and a footing that shows each.
Not established: that the release gives the request class under the name a grammar's item writes from the module its
import line names. Work that would establish it: the first run of an application so written.
Not established: that the self-check reads the order of a guard's parameters or of its answer's arguments (it counts
defs, decorators, calls and answers only). Work that would establish it: a self-check that reads each def line's
parameters and each answer's arguments against the shape; until then the rows state the module file's bytes.
Not established: that any framework's release answers such a request by the first registration. Work that would
establish it: a premise that states it and a footing that shows it.
Not established: that each pair shared_requests lists is reached by one request (the relation is the test's, wider than
a request: a name in braces meets any one segment, an empty one included; and a top that is a router no application
includes may be reached by no request). Work that would establish it: each listed pair held
against the framework's own matching of a request, by a premise that states that matching and a footing that shows it.
Not established: that a case's answer says which function ran where two routes of one name in two modules form a pair
(both write ANSWERS["<name>"], each in its own module's answers). Work that would establish it: an answer that names its
module as well, or a footing that tells the two apart.
Not established: that the application under the footing registers in the manifest's order where a router's include
stands after a route the shape writes later. Work that would establish it: a footing that reads the order of
registration from the framework's own lists for such a shape.
"""
import ast
import hashlib
import json
import keyword
import os
import stat
import sys


class Setup(Exception):
    pass


ABSENT = object()   # a key the shape does not give, told apart from a key given as null


class SelfCheck(Exception):
    pass


def code_form(s) -> str:
    """Printable ASCII but the backslash as itself; the backslash and 0x00 to 0x1f and 0x7f as \\xHH; any other
    character as \\uHHHH or \\UHHHHHHHH. So two different texts never print alike."""
    out = []
    for ch in str(s):
        o = ord(ch)
        if o < 0x20 or o == 0x7f or o == 0x5c:
            out.append("\\x%02x" % o)
        elif o > 0x7e:
            out.append("\\u%04x" % o if o <= 0xffff else "\\U%08x" % o)
        else:
            out.append(ch)
    return "".join(out)


def one_line(s) -> str:
    """The last pass over a line before it is printed: every character outside printable ASCII in its code form; a
    backslash already standing in the line is left as it is, since each text from a file or an argument was put in
    its code form where the line took it in."""
    return "".join(ch if 0x20 <= ord(ch) <= 0x7e else code_form(ch) for ch in str(s))


# -- reading JSON: UTF-8, no byte order mark, no repeated key, no NaN or Infinity

def read_bytes(path: str) -> bytes:
    """A regular file's bytes; a setup error naming the errno where it cannot be read."""
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    except OSError as e:
        raise Setup(f"{code_form(path)}: cannot be read (errno {e.errno})")
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise Setup(f"{code_form(path)}: not a regular file")
        chunks = []
        while True:
            b = os.read(fd, 1 << 16)
            if not b:
                break
            chunks.append(b)
        return b"".join(chunks)
    except OSError as e:
        raise Setup(f"{code_form(path)}: cannot be read (errno {e.errno})")
    finally:
        os.close(fd)


class Obj2(dict):
    """A parsed JSON object, with the first key it was given twice, if any."""
    twice = None


def no_dup(pairs):
    obj = Obj2()
    for k, v in pairs:
        if k in obj and obj.twice is None:
            obj.twice = k
        obj[k] = v
    return obj


def first_twice(doc, what: str):
    """The first object, walked from the top in order, that was given a key twice: a setup error naming its place
    (key and index by key, each key in the code form, and index from the top; for the shape, "shape" alone for its
    top and "shape." before ways_out; for the grammar, "grammar" alone for its top) and the key. A walk over a stack,
    not a recursion."""
    stack = [(doc, "")]
    while stack:
        v, place = stack.pop()
        if isinstance(v, Obj2):
            if v.twice is not None:
                if place == "":
                    shown = what
                elif what == "shape":
                    shown = "shape." + place if place.startswith("ways_out") else place
                else:
                    shown = what + ": " + place
                raise Setup(f"{shown}: key {code_form(v.twice)} given twice")
            stack += [(x, (place + "." + code_form(k)) if place else code_form(k)) for k, x in reversed(list(v.items()))]
        elif isinstance(v, list):
            stack += [(x, f"{place}[{i}]") for i, x in reversed(list(enumerate(v)))]


def no_constant(name):
    raise Setup(f"{name} is not admitted")


def load_json(raw: bytes, what: str):
    if raw.startswith(b"\xef\xbb\xbf"):
        raise Setup(f"{what}: a byte order mark is not admitted")
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        raise Setup(f"{what}: not UTF-8")
    try:
        doc = json.loads(text, object_pairs_hook=no_dup, parse_constant=no_constant)
    except Setup as e:
        raise Setup(f"{what}: {e}")
    except json.JSONDecodeError as e:
        raise Setup(f"{what}: not JSON (line {e.lineno}, column {e.colno})")
    except ValueError:
        raise Setup(f"{what}: not JSON")
    except RecursionError:
        raise Setup(f"{what}: nested deeper than the parser reads")
    if what == "grammar":
        first_twice(doc, "grammar")
    else:
        first_twice(doc, "shape")
    return doc


# -- the grammar

def holes(text: str) -> list:
    out, i = [], 0
    while True:
        a = text.find("<<", i)
        if a < 0:
            return out
        b = text.find(">>", a)
        if b < 0:
            return out
        out.append(text[a + 2:b])
        i = b + 2


def field_holes(fields: dict) -> set:
    out = set()
    for fname, spec in fields.items():
        out |= set(spec.get("renders") or {fname: None})
    return out


# The admitted form of a grammar, made by program from the gate's grammar: for each place (an entry of a map as *,
# an item of a list as []), the JSON types admitted there, an object's keys and the keys it must hold, and for a
# map the class of its keys. A place this table does not hold is not admitted. The three bounds BOUNDS_LATER names
# are admitted here and required by a test.
GRAMMAR_FORM = {
    '': (('object',), ('bodies', 'bounds', 'constructs', 'declaration', 'file_ways_out', 'framework', 'imports_from', 'manifest', 'methods', 'module_head', 'note', 'parts', 'releases', 'schema', 'self_paths', 'shape_schema', 'subfolder', 'template_names', 'ways_out'), ('bodies', 'bounds', 'constructs', 'declaration', 'file_ways_out', 'framework', 'imports_from', 'manifest', 'methods', 'module_head', 'note', 'parts', 'releases', 'schema', 'self_paths', 'shape_schema', 'subfolder', 'template_names', 'ways_out'), None),
    'bodies': (('object',), None, None, 'name'),
    'bodies.*': (('object',), ('counts', 'lines'), ('counts', 'lines'), None),
    'bodies.*.counts': (('object',), ('answers', 'calls', 'decorators', 'defs'), (), None),
    'bodies.*.counts.answers': (('int',), None, None, None),
    'bodies.*.counts.calls': (('object',), None, None, 'text'),
    'bodies.*.counts.calls.*': (('int',), None, None, None),
    'bodies.*.counts.decorators': (('int',), None, None, None),
    'bodies.*.counts.defs': (('int',), None, None, None),
    'bodies.*.lines': (('list',), None, None, None),
    'bodies.*.lines[]': (('text',), None, None, None),
    'bounds': (('object',), ('guard_depth', 'guards', 'includes', 'modules', 'name_length', 'params', 'path_segments', 'prefix_segments', 'routers', 'routes', 'segment_length', 'ways_out'), ('guard_depth', 'guards', 'modules', 'name_length', 'path_segments', 'prefix_segments', 'routes', 'segment_length', 'ways_out'), None),
    'bounds.guard_depth': (('int',), None, None, None),
    'bounds.guards': (('int',), None, None, None),
    'bounds.includes': (('int',), None, None, None),
    'bounds.modules': (('int',), None, None, None),
    'bounds.name_length': (('int',), None, None, None),
    'bounds.params': (('int',), None, None, None),
    'bounds.path_segments': (('int',), None, None, None),
    'bounds.prefix_segments': (('int',), None, None, None),
    'bounds.routers': (('int',), None, None, None),
    'bounds.routes': (('int',), None, None, None),
    'bounds.segment_length': (('int',), None, None, None),
    'bounds.ways_out': (('int',), None, None, None),
    'constructs': (('object',), None, None, 'name'),
    'constructs.*': (('object',), ('body', 'counts', 'fields', 'template'), ('counts', 'fields', 'template'), None),
    'constructs.*.body': (('text',), None, None, None),
    'constructs.*.counts': (('object',), ('calls', 'decorators', 'defs'), (), None),
    'constructs.*.counts.calls': (('object',), None, None, 'text'),
    'constructs.*.counts.calls.*': (('int',), None, None, None),
    'constructs.*.counts.decorators': (('int',), None, None, None),
    'constructs.*.counts.defs': (('int',), None, None, None),
    'constructs.*.fields': (('object',), None, None, 'text'),
    'constructs.*.fields.*': (('object',), ('block', 'class', 'item', 'item_counts', 'optional', 'present', 'refs', 'renders', 'sep'), ('class',), None),
    'constructs.*.fields.*.block': (('bool',), None, None, None),
    'constructs.*.fields.*.class': (('text',), None, None, None),
    'constructs.*.fields.*.item': (('text',), None, None, None),
    'constructs.*.fields.*.item_counts': (('object',), ('calls', 'decorators'), (), None),
    'constructs.*.fields.*.item_counts.calls': (('object',), None, None, 'text'),
    'constructs.*.fields.*.item_counts.calls.*': (('int',), None, None, None),
    'constructs.*.fields.*.item_counts.decorators': (('int',), None, None, None),
    'constructs.*.fields.*.optional': (('bool',), None, None, None),
    'constructs.*.fields.*.present': (('text',), None, None, None),
    'constructs.*.fields.*.refs': (('list',), None, None, None),
    'constructs.*.fields.*.refs[]': (('text',), None, None, None),
    'constructs.*.fields.*.renders': (('object',), None, None, 'text'),
    'constructs.*.fields.*.renders.*': (('object',), ('item', 'item_counts', 'sep'), ('item', 'item_counts', 'sep'), None),
    'constructs.*.fields.*.renders.*.item': (('text',), None, None, None),
    'constructs.*.fields.*.renders.*.item_counts': (('object',), ('calls',), (), None),
    'constructs.*.fields.*.renders.*.item_counts.calls': (('object',), None, None, 'text'),
    'constructs.*.fields.*.renders.*.item_counts.calls.*': (('int',), None, None, None),
    'constructs.*.fields.*.renders.*.sep': (('text',), None, None, None),
    'constructs.*.fields.*.sep': (('text',), None, None, None),
    'constructs.*.template': (('list',), None, None, None),
    'constructs.*.template[]': (('text',), None, None, None),
    'declaration': (('object',), ('empty_lists', 'file', 'fixed', 'guard_forms', 'guards_key', 'objects_key', 'roots_key'), ('empty_lists', 'file', 'fixed', 'guard_forms', 'guards_key', 'objects_key', 'roots_key'), None),
    'declaration.empty_lists': (('list',), None, None, None),
    'declaration.empty_lists[]': (('text',), None, None, None),
    'declaration.file': (('text',), None, None, None),
    'declaration.fixed': (('object',), None, None, 'text'),
    'declaration.fixed.*': (('text',), None, None, None),
    'declaration.guard_forms': (('object',), None, None, 'text'),
    'declaration.guard_forms.*': (('text',), None, None, None),
    'declaration.guards_key': (('text',), None, None, None),
    'declaration.objects_key': (('text',), None, None, None),
    'declaration.roots_key': (('text',), None, None, None),
    'file_ways_out': (('object',), None, None, 'name'),
    'framework': (('text',), None, None, None),
    'imports_from': (('list',), None, None, None),
    'imports_from[]': (('text',), None, None, None),
    'manifest': (('object',), ('file', 'schema'), ('file', 'schema'), None),
    'manifest.file': (('text',), None, None, None),
    'manifest.schema': (('text',), None, None, None),
    'methods': (('object',), None, None, 'name'),
    'methods.*': (('text',), None, None, None),
    'module_head': (('object',), ('counts', 'lines'), ('counts', 'lines'), None),
    'module_head.counts': (('object',), (), (), None),
    'module_head.lines': (('list',), None, None, None),
    'module_head.lines[]': (('text',), None, None, None),
    'note': (('text',), None, None, None),
    'parts': (('object',), None, None, 'name'),
    'parts.*': (('text',), None, None, None),
    'releases': (('list',), None, None, None),
    'releases[]': (('object',), ('archive', 'sha256'), ('archive', 'sha256'), None),
    'releases[].archive': (('text',), None, None, None),
    'releases[].sha256': (('text',), None, None, None),
    'schema': (('text',), None, None, None),
    'self_paths': (('list',), None, None, None),
    'self_paths[]': (('text',), None, None, None),
    'shape_schema': (('text',), None, None, None),
    'subfolder': (('text',), None, None, None),
    'template_names': (('list',), None, None, None),
    'template_names[]': (('text',), None, None, None),
    'ways_out': (('object',), None, None, 'name'),
    'ways_out.*': (('object',), ('below_counts', 'below_first', 'counts', 'excludes', 'fields', 'guards_present', 'on', 'on_kind', 'param_counts', 'param_item', 'prelude', 'prelude_counts', 'prelude_lines', 'requires', 'scope', 'template', 'wrap'), ('fields', 'on', 'on_kind', 'scope'), None),
    'ways_out.*.below_counts': (('object',), ('decorators',), ('decorators',), None),
    'ways_out.*.below_counts.decorators': (('int',), None, None, None),
    'ways_out.*.below_first': (('text',), None, None, None),
    'ways_out.*.counts': (('object',), ('calls', 'defs'), (), None),
    'ways_out.*.counts.calls': (('object',), None, None, 'text'),
    'ways_out.*.counts.calls.*': (('int',), None, None, None),
    'ways_out.*.counts.defs': (('int',), None, None, None),
    'ways_out.*.excludes': (('list',), None, None, None),
    'ways_out.*.excludes[]': (('text',), None, None, None),
    'ways_out.*.fields': (('object',), None, None, 'text'),
    'ways_out.*.fields.*': (('object',), ('class', 'item', 'refs', 'sep'), ('class',), None),
    'ways_out.*.fields.*.class': (('text',), None, None, None),
    'ways_out.*.fields.*.item': (('text',), None, None, None),
    'ways_out.*.fields.*.refs': (('list',), None, None, None),
    'ways_out.*.fields.*.refs[]': (('text',), None, None, None),
    'ways_out.*.fields.*.sep': (('text',), None, None, None),
    'ways_out.*.guards_present': (('object',), None, None, 'text'),
    'ways_out.*.guards_present.*': (('text',), None, None, None),
    'ways_out.*.on': (('list',), None, None, None),
    'ways_out.*.on[]': (('text',), None, None, None),
    'ways_out.*.on_kind': (('text',), None, None, None),
    'ways_out.*.param_counts': (('object',), ('calls',), ('calls',), None),
    'ways_out.*.param_counts.calls': (('object',), None, None, 'text'),
    'ways_out.*.param_counts.calls.*': (('int',), None, None, None),
    'ways_out.*.param_item': (('text',), None, None, None),
    'ways_out.*.prelude': (('text',), None, None, None),
    'ways_out.*.prelude_counts': (('object',), ('defs',), ('defs',), None),
    'ways_out.*.prelude_counts.defs': (('int',), None, None, None),
    'ways_out.*.prelude_lines': (('list',), None, None, None),
    'ways_out.*.prelude_lines[]': (('text',), None, None, None),
    'ways_out.*.requires': (('list',), None, None, None),
    'ways_out.*.requires[]': (('text',), None, None, None),
    'ways_out.*.scope': (('object', 'text'), None, None, 'text'),
    'ways_out.*.scope.*': (('text',), None, None, None),
    'ways_out.*.template': (('list',), None, None, None),
    'ways_out.*.template[]': (('text',), None, None, None),
    'ways_out.*.wrap': (('list',), None, None, None),
    'ways_out.*.wrap[]': (('text',), None, None, None),
}

BOUNDS_LATER = ("params", "routers", "includes")
# The fields the code reads on an object of a construct with no test that the object gives them, each with the class
# the code reads it in. The grammar's closed form requires each of a construct it holds, given and not optional, by a
# test, and asks nothing of a construct it lacks; and, where a way out that stands in a list's place may be written on a construct,
# that construct's guards field of the class list with its sep (optional, since the way out requires it), and the
# guards field among what the way out requires.
# The names the declaration is written with (its three keys, each fixed key, each form's word and each empty list's
# name) are all different, compared exactly, by a test after these.
FIELDS_READ = (
    ("application", "name", "name"), ("router", "name", "name"), ("route", "name", "name"),
    ("guard_dependency", "name", "name"), ("guard_decorator", "name", "name"), ("import_from", "name", "name"),
    ("import_from", "module", "name"),
    ("include_after", "parent", "ref"), ("include_after", "router", "ref"),
    ("include_before", "parent", "ref"), ("include_before", "router", "ref"),
    ("route", "on", "ref"), ("route", "method", "method"), ("route", "path", "path"),
)
HELD_ALWAYS = ("application", "route")   # every grammar holds these two; each other construct is held or not
TOP_OPTIONAL = ("methods_unregistered", "self_path_methods")   # admitted absent or present
FIELD_CLASSES = ("name", "prefix", "path", "method", "ref", "list", "params")


def json_type(v) -> str:
    return "object" if isinstance(v, dict) else {bool: "bool", int: "int", str: "text", list: "list"}.get(type(v), "null")


def printable(t: str) -> bool:
    return all(0x20 <= ord(ch) <= 0x7e for ch in t)


def name_chars(v, length=32) -> bool:
    """The characters and length of the class of a name: 1 to LENGTH, an ASCII letter first, then ASCII letters,
    digits or underscores."""
    return (type(v) is str and 1 <= len(v) <= length and v[0] in ALNUM
            and all(ch in ALNUM or ch in DIGITS or ch == "_" for ch in v))


def gplace(gp: str, k: str) -> str:
    return gp + "." + k if gp else k


def form_walk(v, gp: str, shown: str):
    """V at the generic place GP (shown as SHOWN) against the admitted form."""
    spec = GRAMMAR_FORM.get(gp)
    if spec is None:
        raise Setup(f"grammar: {shown}: not admitted at that place")
    types, keys, req, mp = spec
    if json_type(v) not in types:
        raise Setup(f"grammar: {shown}: not of the type {' or '.join(types)}")
    if isinstance(v, dict):
        for k, x in v.items():
            if mp is not None:
                ok = name_chars(k) if mp == "name" else (1 <= len(k) <= 64 and printable(k) and "\\" not in k)
                if not ok:
                    raise Setup(f"grammar: {shown}: the key {code_form(k)} is not of the class of a {mp}")
                form_walk(x, gplace(gp, "*"), gplace(shown, k) if shown != "grammar" else k)
            else:
                if k not in keys:
                    raise Setup(f"grammar: {shown}: unknown key {code_form(k)}")
                form_walk(x, gplace(gp, k), gplace(shown, k) if shown != "grammar" else k)
        if mp is None:
            for k in req:
                if k not in v:
                    raise Setup(f"grammar: {shown}: the key {k} is missing")
    elif isinstance(v, list):
        for i, x in enumerate(v):
            form_walk(x, gp + "[]", f"{shown}[{i}]")


def text_holes(t: str, shown: str, filled: set):
    """T printable ASCII, every << closed by its >>, and every hole one that FILLED holds."""
    if not printable(t):
        raise Setup(f"grammar: {shown}: not printable ASCII ({code_form(t)})")
    i = 0
    while True:
        a = t.find("<<", i)
        if a < 0:
            return
        b = t.find(">>", a + 2)
        if b < 0 or "<<" in t[a + 2:b]:
            raise Setup(f"grammar: {shown}: a hole is opened and not closed")
        h = t[a + 2:b]
        if h not in filled:
            raise Setup(f"grammar: {shown}: the hole <<{code_form(h)}>> is filled by nothing at that place")
        i = b + 2


def check_field_spec(spec: dict, shown: str, cons: dict, own=None):
    """A field's spec at SHOWN; OWN is (construct, field key, the construct's fields) for a construct's field, None
    for a way out's. A field of the class params renders. So may one field of the class name on the construct
    guard_dependency, and no other field: its renders name one or more holes, each a hole that a field of the class
    params of that construct renders, each with an item whose one hole is <<pname>> and a sep; and it gives nothing
    but its class, optional and renders. Its key is the grammar's; this code names none."""
    kind = spec["class"]
    if kind not in FIELD_CLASSES:
        raise Setup(f"grammar: {shown}.class: names no class of a field ({code_form(kind)})")
    if kind in ("ref", "list", "params"):
        if not spec.get("refs"):
            raise Setup(f"grammar: {shown}: a field of the class {kind} names no construct it refers to")
        for i, r in enumerate(spec["refs"]):
            if r not in cons:
                raise Setup(f"grammar: {shown}.refs[{i}]: names no construct of the grammar ({code_form(r)})")
    if kind == "list":
        if "item" not in spec or ("sep" not in spec and not spec.get("block")):
            raise Setup(f"grammar: {shown}: a field of the class list needs its item and its sep or block")
        text_holes(spec["item"], shown + ".item", {"value"})
    elif "item" in spec:
        text_holes(spec["item"], shown + ".item", set())
    if "present" in spec:
        text_holes(spec["present"], shown + ".present", {"items"} if kind == "list" else {"value"})
    if "sep" in spec:
        text_holes(spec["sep"], shown + ".sep", set())
    if kind == "params":
        if not spec.get("renders"):
            raise Setup(f"grammar: {shown}: a field of the class params needs its renders")
        for h, r in spec["renders"].items():
            if "item" not in r or "item_counts" not in r:
                raise Setup(f"grammar: {shown}.renders.{code_form(h)}: needs its item and its item_counts")
            text_holes(r["item"], f"{shown}.renders.{h}.item", {"pname", "ref", "second"})
            if "sep" in r:
                text_holes(r["sep"], f"{shown}.renders.{h}.sep", set())
    elif "renders" in spec:
        if kind != "name" or own is None or own[0] != "guard_dependency":
            raise Setup(f"grammar: {shown}.renders: only a field of the class params renders")
        _, fname, fields = own
        lead = [f for f, s in fields.items() if s["class"] == "name" and "renders" in s]
        if lead[0] != fname:
            raise Setup(f"grammar: {shown}.renders: a second field of the class name that renders on its construct")
        for k in spec:
            if k not in ("class", "optional", "renders"):
                raise Setup(f"grammar: {shown}: a field of the class name that renders takes no {k}")
        if not spec["renders"]:
            raise Setup(f"grammar: {shown}.renders: renders no hole")
        filled = set()
        for s in fields.values():
            if s["class"] == "params":
                filled |= set(s.get("renders") or {})
        for h, r in spec["renders"].items():
            if h not in filled:
                raise Setup(f"grammar: {shown}.renders.{code_form(h)}: a hole no field of the class params of its construct renders")
            text_holes(r["item"], f"{shown}.renders.{h}.item", {"pname"})
            if holes(r["item"]) != ["pname"]:
                raise Setup(f"grammar: {shown}.renders.{h}.item: not the one hole <<pname>>")
            text_holes(r["sep"], f"{shown}.renders.{h}.sep", set())


def method_list(v, shown: str):
    if type(v) is not list:
        raise Setup(f"grammar: {shown}: not a list of methods")
    for i, m in enumerate(v):
        if not (type(m) is str and 1 <= len(m) <= 16 and all(ch in ALNUM[:26] for ch in m)):
            raise Setup(f"grammar: {shown}[{i}]: a method is 1 to 16 upper-case ASCII letters")
        if m in v[:i]:
            raise Setup(f"grammar: {shown}[{i}]: the method {m} is given twice")


def check_optional(g):
    """The two keys the emitter admits and does not read, each held to its form where it is present."""
    if "methods_unregistered" in g:
        method_list(g["methods_unregistered"], "methods_unregistered")
    if "self_path_methods" in g:
        v = g["self_path_methods"]
        if not isinstance(v, dict) or sorted(v) != sorted(g["self_paths"]):
            raise Setup("grammar: self_path_methods: not an object whose keys are exactly the entries of self_paths")
        for k, x in v.items():
            method_list(x, f"self_path_methods.{code_form(k)}")


def check_grammar(g):
    if not isinstance(g, dict) or not isinstance(g.get("constructs"), dict):
        raise Setup("grammar: no constructs")
    for cname, c in g["constructs"].items():   # every hole of a construct's template is one a field fills
        if not isinstance(c, dict):
            raise Setup(f"grammar: constructs.{code_form(cname)}: not an object")
        fs = c.get("fields") or {}
        if not isinstance(fs, dict) or not all(isinstance(x, dict) and isinstance(x.get("renders") or {}, dict)
                                               for x in fs.values()):
            raise Setup(f"grammar: constructs.{code_form(cname)}.fields: not an object of objects")
        tl = c.get("template") or []
        if type(tl) is not list or not all(type(x) is str for x in tl):
            raise Setup(f"grammar: constructs.{code_form(cname)}.template: not a list of texts")
        filled = field_holes(fs)
        for line in tl:
            for h in holes(line):
                if h not in filled:
                    raise Setup(f"grammar: constructs.{code_form(cname)}: the template's hole <<{code_form(h)}>> is filled by no field")
    # the top-level keys, then every value against the admitted form
    top = GRAMMAR_FORM[""]
    for k in g:
        if k not in top[1] and k not in TOP_OPTIONAL:
            raise Setup(f"grammar: unknown key {code_form(k)}")
    for k in top[2]:
        if k not in g:
            raise Setup(f"grammar: no {k}")
    form_walk({k: v for k, v in g.items() if k not in TOP_OPTIONAL}, "", "grammar")
    check_optional(g)
    cons, bodies, wos = g["constructs"], g["bodies"], g["ways_out"]
    # every text the emitter fills or writes, and the holes each place fills
    for i, t in enumerate(g["module_head"]["lines"]):
        text_holes(t, f"module_head.lines[{i}]", set())
    for cname, c in cons.items():
        for f, spec in c["fields"].items():
            check_field_spec(spec, f"constructs.{cname}.fields.{f}", cons, (cname, f, c["fields"]))
        for i, t in enumerate(c["template"]):
            text_holes(t, f"constructs.{cname}.template[{i}]", field_holes(c["fields"]))
        if "body" in c and c["body"] not in bodies:
            raise Setup(f"grammar: constructs.{cname}.body: names no body of the grammar ({code_form(c['body'])})")
    users = {b: [] for b in bodies}
    for cname, c in cons.items():
        if c.get("body") in users:
            users[c["body"]].append(field_holes(c["fields"]))
    for wname, w in wos.items():
        if not w["on"]:
            raise Setup(f"grammar: ways_out.{wname}.on: names no construct")
        for i, on in enumerate(w["on"]):
            if on not in cons:
                raise Setup(f"grammar: ways_out.{wname}.on[{i}]: names no construct of the grammar ({code_form(on)})")
        for f, spec in w["fields"].items():
            check_field_spec(spec, f"ways_out.{wname}.fields.{f}", cons)
        vals = set.intersection(*[field_holes(cons[on]["fields"]) | field_holes(w["fields"]) for on in w["on"]])
        if "prelude" in w:
            if w["prelude"] not in bodies:
                raise Setup(f"grammar: ways_out.{wname}.prelude: names no body of the grammar ({code_form(w['prelude'])})")
            users[w["prelude"]].append(vals)
        for key, extra in (("template", set()), ("wrap", {"route"}), ("prelude_lines", {"items"})):
            for i, t in enumerate(w.get(key) or []):
                text_holes(t, f"ways_out.{wname}.{key}[{i}]", vals | extra)
        if "param_item" in w:
            text_holes(w["param_item"], f"ways_out.{wname}.param_item", {"pname", "ref", "second"})
        if "below_first" in w:
            text_holes(w["below_first"], f"ways_out.{wname}.below_first", vals)
        for k, t in (w.get("guards_present") or {}).items():
            text_holes(t, f"ways_out.{wname}.guards_present.{k}", vals)
        need = [("template", "counts"), ("wrap", "counts"), ("below_first", "below_counts"),
                ("prelude_lines", "prelude_counts"), ("prelude_lines", "guards_present"), ("param_item", "param_counts")]
        for have, k in need:
            if have in w and k not in w:
                raise Setup(f"grammar: ways_out.{wname}: {have} is given and {k} is not")
        if "prelude_lines" in w:
            if "*" not in w["guards_present"] or "guards" not in (w.get("requires") or []):
                raise Setup(f"grammar: ways_out.{wname}: prelude_lines needs guards_present.* and requires guards")
            for on in w["on"]:
                if cons[on]["fields"].get("guards", {}).get("class") != "list":
                    raise Setup(f"grammar: ways_out.{wname}: the construct {on} has no field guards of the class list")
        wf = w["fields"]
        wired = {"double_dependency": [("param", "name")], "include_in_loop": [("routers", "list")],
                 "application_prefix": [("prefix", "prefix")]}.get(wname, [])
        if "head" in wf:
            wired = wired + [("tail", "prefix")]
        if wname == "double_dependency" and "param_item" not in w:
            raise Setup(f"grammar: ways_out.{wname}: the key param_item is missing")
        for f, kind in wired:
            if wf.get(f, {}).get("class") != kind:
                raise Setup(f"grammar: ways_out.{wname}.fields: no field {f} of the class {kind}")
    for b, body in bodies.items():
        filled = set.intersection(*users[b]) if users[b] else set()
        for i, t in enumerate(body["lines"]):
            text_holes(t, f"bodies.{b}.lines[{i}]", filled)
    # the other values, each in its closed form
    for k, v in g["methods"].items():
        if not (1 <= len(k) <= 16 and all(ch in ALNUM[:26] for ch in k)):
            raise Setup(f"grammar: methods.{code_form(k)}: a method is 1 to 16 upper-case ASCII letters")
        if not (1 <= len(v) <= 16 and all(ch in ALNUM[26:] for ch in v)):
            raise Setup(f"grammar: methods.{k}: not 1 to 16 lower-case ASCII letters ({code_form(v)})")
    for k, v in g["bounds"].items():
        if not 1 <= v <= 1000:
            raise Setup(f"grammar: bounds.{k}: not an integer from 1 to 1000 ({v})")
    for i, t in enumerate(g["template_names"]):
        if not name_chars(t):
            raise Setup(f"grammar: template_names[{i}]: not of the class of a name ({code_form(t)})")
    for i, t in enumerate(g["imports_from"]):
        if not all(name_chars(x) for x in t.split(".")):
            raise Setup(f"grammar: imports_from[{i}]: not a module name of names joined by full stops ({code_form(t)})")
    for i, t in enumerate(g["self_paths"]):
        if not (t.startswith("/") and printable(t)):
            raise Setup(f"grammar: self_paths[{i}]: not a printable ASCII path with a leading slash ({code_form(t)})")
    d = g["declaration"]
    for k in d["guard_forms"]:
        if k not in cons or "name" not in cons[k]["fields"]:
            raise Setup(f"grammar: declaration.guard_forms.{code_form(k)}: names no construct with a name")
    sub = g["subfolder"]
    if not name_chars(sub):
        raise Setup(f"grammar: subfolder: not of the class of a name ({code_form(sub)})")
    if sub in keyword.kwlist or sub in keyword.softkwlist:
        raise Setup(f"grammar: subfolder: {sub} is a word the language reserves")
    if sub not in g["template_names"]:
        raise Setup(f"grammar: subfolder: {sub} is not in the grammar's list of the names the templates write")
    for place, fname in (("declaration.file", d["file"]), ("manifest.file", g["manifest"]["file"])):
        stem = fname[:-5] if fname.endswith(".json") else ""
        if not (1 <= len(stem) <= 32 and stem[0] in ALNUM and all(ch in ALNUM or ch in DIGITS or ch in "_-" for ch in stem)):
            raise Setup(f"grammar: {place}: not of the class of a file name ({code_form(fname)})")
    if d["file"].lower() == g["manifest"]["file"].lower():
        raise Setup("grammar: manifest.file: the same file name as declaration.file, letter case aside")
    for k in BOUNDS_LATER:
        if k not in g["bounds"]:
            raise Setup(f"grammar: bounds: no {k}")
    for c in HELD_ALWAYS:
        if c not in g["constructs"]:
            raise Setup(f"grammar: constructs: no {c}, a construct every grammar holds")
    reads = [r for r in FIELDS_READ if r[0] in g["constructs"]]   # a construct the grammar lacks: nothing asked
    for w, ws in g["ways_out"].items():
        if "prelude_lines" in ws:
            reads += [(c, "guards", "list") for c in ws["on"]]
            if "guards" not in (ws.get("requires") or []):
                raise Setup(f"grammar: ways_out.{code_form(w)}.requires: the emitter reads the field guards and the way out does not require it")
    for c, f, cls in reads:
        s = g["constructs"][c]["fields"].get(f) if c in g["constructs"] else None
        if s is None or s["class"] != cls or (s.get("optional") if f != "guards" else "sep" not in s):
            raise Setup(f"grammar: constructs.{code_form(c)}.fields.{f}: the emitter reads this field and the grammar does not give it as a {cls}")
    d = g["declaration"]
    seen = set()
    for n in [d["roots_key"], d["objects_key"], d["guards_key"]] + list(d["fixed"]) + list(d["guard_forms"].values()) + d["empty_lists"]:
        if n in seen:
            raise Setup(f"grammar: declaration: the name {code_form(n)} is given twice among the names the declaration is written with")
        seen.add(n)


# -- the classes: each a test of membership in the admitted set

ALNUM = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
DIGITS = "0123456789"


class Classes:
    def __init__(self, g):
        self.g = g
        b = g["bounds"]
        self.name_len, self.seg_len = b["name_length"], b["segment_length"]
        self.prefix_segs, self.path_segs = b["prefix_segments"], b["path_segments"]
        self.reserved = set(keyword.kwlist) | set(keyword.softkwlist)
        self.written = set(g["template_names"])

    def name(self, v, place):
        if type(v) is not str:
            raise Setup(f"{place}: not of the class of a name")
        ok = 1 <= len(v) <= self.name_len and v[0] in ALNUM and all(ch in ALNUM or ch in DIGITS or ch == "_" for ch in v)
        if not ok:
            raise Setup(f"{place}: not of the class of a name ({code_form(v)})")
        if v in self.reserved:
            raise Setup(f"{place}: {v} is a word the language reserves")
        if v in self.written:
            raise Setup(f"{place}: {v} is a name the grammar's templates write")
        return v

    def run(self, s):
        return 1 <= len(s) <= self.seg_len and all(ch in ALNUM or ch in DIGITS or ch in "-_" for ch in s)

    def prefix(self, v, place):
        if type(v) is not str or not v.startswith("/"):
            raise Setup(f"{place}: not of the class of a prefix ({code_form(v)})")
        segs = v[1:].split("/")
        if not (1 <= len(segs) <= self.prefix_segs) or not all(self.run(s) for s in segs):
            raise Setup(f"{place}: not of the class of a prefix ({code_form(v)})")
        return v

    def path(self, v, place):
        if type(v) is not str or not v.startswith("/"):
            raise Setup(f"{place}: not of the class of a path ({code_form(v)})")
        if v != "/":
            segs = v[1:].split("/")
            seen = set()
            if not (1 <= len(segs) <= self.path_segs):
                raise Setup(f"{place}: not of the class of a path ({code_form(v)})")
            for s in segs:
                if len(s) >= 3 and s[0] == "{" and s[-1] == "}":
                    inner = s[1:-1]
                    self.name(inner, place + " (a name in braces)")
                    if inner in seen:
                        raise Setup(f"{place}: the name {inner} stands in braces twice")
                    seen.add(inner)
                elif not self.run(s):
                    raise Setup(f"{place}: not of the class of a path ({code_form(v)})")
        for own in self.g["self_paths"]:
            if v == own:
                raise Setup(f"{place}: {v} is a path the release registers for itself")
            if matches(v, own):
                raise Setup(f"{place}: {v} matches {code_form(own)}, a path the release registers for itself")
        return v

    def method(self, v, place):
        if type(v) is not str or v not in self.g["methods"]:
            raise Setup(f"{place}: not of the class of a method ({code_form(v)})")
        return v


def segments(p: str) -> list:
    return [""] if p == "/" else p[1:].split("/")


def is_brace(s: str) -> bool:
    return len(s) >= 3 and s[0] == "{" and s[-1] == "}"


def one_request(m1: str, p1: str, m2: str, p2: str) -> bool:
    """The test of routes' relation between two registrations, each a method and a joined path: one method, one
    number of segments (the empty path read as one empty segment), and at each place a name in braces on either side
    or equal text."""
    s1 = segments(p1) if p1 != "" else [""]
    s2 = segments(p2) if p2 != "" else [""]
    return m1 == m2 and len(s1) == len(s2) and all(is_brace(a) or is_brace(b) or a == b for a, b in zip(s1, s2))


def matches(pattern: str, concrete: str) -> bool:
    """A path, a name in braces read as any run of characters that holds no slash, against a concrete path."""
    a, b = segments(pattern), segments(concrete)
    return len(a) == len(b) and all(is_brace(x) or x == y for x, y in zip(a, b))


# -- the shape

class Obj:
    def __init__(self, construct, module, index, data, place, order):
        self.construct, self.module, self.index, self.data, self.place, self.order = construct, module, index, data, place, order
        self.way_out = None


def check_keys(d, allowed: set, required: set, place: str):
    if not isinstance(d, dict):
        raise Setup(f"{place}: not an object")
    for k in d:
        if k not in allowed:
            raise Setup(f"{place}: unknown key {code_form(k)}")
    for k in sorted(required):
        if k not in d:
            raise Setup(f"{place}: the field {k} is missing")


def check_field(cls: Classes, spec: dict, v, place: str):
    kind = spec["class"]
    if kind in ("name", "prefix", "path", "method"):
        return class_test(cls, kind)(v, place)
    if kind == "ref":
        return cls.name(v, place)
    if kind == "list":
        if type(v) is not list or not v:
            raise Setup(f"{place}: not a list of one or more references")
        for i, x in enumerate(v):
            cls.name(x, f"{place}[{i}]")
        return v
    if kind == "params":
        if type(v) is not list or not v:
            raise Setup(f"{place}: not a list of one or more parameters")
        seen = set()
        for i, p in enumerate(v):
            pl = f"{place}[{i}]"
            check_keys(p, {"name", "depends"}, {"name"}, pl)
            cls.name(p["name"], pl + ".name")
            if p["name"] in seen:
                raise Setup(f"{pl}.name: the parameter {p['name']} is given twice in its function")
            seen.add(p["name"])
            if "depends" not in p:
                raise Setup(f"{pl}: the parameter {p['name']} has no default that is a dependency")
            cls.name(p["depends"], pl + ".depends")
        return v
    raise Setup(f"{place}: the grammar names an unknown class {code_form(kind)}")


def class_test(cls, kind):
    return {"name": cls.name, "prefix": cls.prefix, "path": cls.path, "method": cls.method}[kind]


class Shape:
    def __init__(self, g, doc, shared=False):
        self.g, self.cls = g, Classes(g)
        cons, b = g["constructs"], g["bounds"]
        check_keys(doc, {"schema", "framework", "modules", "ways_out"}, {"schema", "framework", "modules"}, "shape")
        if doc["schema"] != g["shape_schema"]:
            raise Setup(f"shape.schema: not {code_form(g['shape_schema'])}")
        if doc["framework"] != g["framework"]:
            raise Setup(f"shape.framework: not {code_form(g['framework'])}")
        mods = doc["modules"]
        if type(mods) is not list or not mods:
            raise Setup("shape.modules: not a list of one or more modules")
        if len(mods) > b["modules"]:
            raise Setup(f"shape.modules: {len(mods)} modules, past the bound of {b['modules']}")
        self.modules, self.objects, seen_mod = [], [], {}
        order = 0
        for mi, m in enumerate(mods):
            pl = f"modules[{mi}]"
            check_keys(m, {"name", "objects"}, {"name", "objects"}, pl)
            self.cls.name(m["name"], pl + ".name")
            low = m["name"].lower()
            if low in seen_mod:
                raise Setup(f"{pl}.name: the module name {m['name']} is given twice (letter case aside)")
            seen_mod[low] = mi
            if type(m["objects"]) is not list or not m["objects"]:
                raise Setup(f"{pl}.objects: not a list of one or more objects")
            objs = []
            for oi, o in enumerate(m["objects"]):
                opl = f"{pl}.objects[{oi}]"
                if not isinstance(o, dict):
                    raise Setup(f"{opl}: not an object")
                c = o.get("construct")
                if type(c) is not str or c not in cons:
                    raise Setup(f"{opl}.construct: names no construct of the grammar")
                fields = cons[c]["fields"]
                check_keys(o, set(fields) | {"construct"},
                           {f for f, s in fields.items() if not s.get("optional")} | {"construct"}, opl)
                for f, s in fields.items():
                    if f in o:
                        check_field(self.cls, s, o[f], f"{opl}.{f}")
                for f, s in fields.items():   # a field of the class name that renders is one more parameter
                    if s["class"] == "name" and "renders" in s and f in o:
                        for pf, ps in fields.items():
                            if ps["class"] == "params" and pf in o:
                                for j, p in enumerate(o[pf]):
                                    if p["name"] == o[f]:
                                        raise Setup(f"{opl}.{pf}[{j}].name: the parameter {p['name']} is given twice in its function")
                obj = Obj(c, m["name"], oi, o, opl, order)
                order += 1
                objs.append(obj)
                self.objects.append(obj)
            self.modules.append((m["name"], objs))
        self.check_bounds()
        self.check_ways_out(doc["ways_out"] if "ways_out" in doc else ABSENT)
        self.check_names()
        self.resolve()
        self.check_depth()
        self.check_rings()
        self.check_registrations()
        self.check_include_order()
        self.check_routes(shared)

    def of(self, c):
        return [o for o in self.objects if o.construct == c]

    def check_bounds(self):
        b = self.g["bounds"]
        n = len(self.of("route"))
        if n > b["routes"]:
            raise Setup(f"shape: {n} routes, past the bound of {b['routes']}")
        n = len(self.of("guard_dependency")) + len(self.of("guard_decorator"))
        if n > b["guards"]:
            raise Setup(f"shape: {n} guards, past the bound of {b['guards']}")
        n = len(self.of("router"))
        if n > b["routers"]:
            raise Setup(f"shape: {n} routers, past the bound of {b['routers']}")
        n = len(self.of("include_after")) + len(self.of("include_before"))
        if n > b["includes"]:
            raise Setup(f"shape: {n} includes, past the bound of {b['includes']}")
        for o in self.objects:
            fs = self.g["constructs"][o.construct]["fields"]
            n = len(o.data.get("params") or []) if fs.get("params", {}).get("class") == "params" else 0
            n += sum(1 for f, s in fs.items() if s["class"] == "name" and "renders" in s and f in o.data)
            if n > b["params"]:
                raise Setup(f"{o.place}: {n} parameters, past the bound of {b['params']}")

    def check_ways_out(self, wo):
        """Absent, or a list of exactly one way out; its module of the class of a name and a module of the shape."""
        self.way_out = None
        if wo is ABSENT:
            return
        if type(wo) is not list or not wo:
            raise Setup("shape.ways_out: not a list of one way out")
        if len(wo) > 1:
            raise Setup("shape.ways_out[1]: a second way out")
        w = wo[0]
        pl = "shape.ways_out[0]"
        if not isinstance(w, dict) or type(w.get("kind")) is not str or w["kind"] not in self.g["ways_out"]:
            raise Setup(f"{pl}.kind: names no way out of the grammar")
        spec = self.g["ways_out"][w["kind"]]
        check_keys(w, set(spec["fields"]) | {"kind", "module", "object"}, set(spec["fields"]) | {"kind", "module", "object"}, pl)
        self.cls.name(w["module"], pl + ".module")
        if w["module"] not in [m for m, _ in self.modules]:
            raise Setup(f"{pl}.module: names no module of the shape ({code_form(w['module'])})")
        for f, s in spec["fields"].items():
            check_field(self.cls, s, w[f], f"{pl}.{f}")
        ref = w["object"]
        if type(ref) is int:   # an object with no name of its own (an include) is named by its place in its module
            host = [o for o in self.objects if o.module == w["module"] and o.index == ref]
        elif type(ref) is str:
            host = [o for o in self.objects if o.module == w["module"] and o.construct != "import_from"
                    and o.data.get("name") == ref]
        else:
            host = []
        if len(host) != 1:
            raise Setup(f"{pl}.object: a reference to no object")
        h = host[0]
        if h.construct not in spec["on"]:
            raise Setup(f"{pl}.object: the way out {w['kind']} is not written on a {h.construct}")
        for f in spec.get("excludes") or []:
            if f in h.data:
                raise Setup(f"{pl}: the way out stands in place of the field {code_form(f)}, which {h.place} also gives")
        for f in spec.get("requires") or []:
            if f not in h.data:
                raise Setup(f"{pl}: the way out needs the field {code_form(f)} on {h.place}")
        if w["kind"] == "double_dependency" and w["param"] not in [p["name"] for p in h.data.get("params") or []]:
            raise Setup(f"{pl}.param: names no parameter of {h.place}")
        if w["kind"] == "include_in_loop" and h.data["router"] not in w["routers"]:
            raise Setup(f"{pl}.routers: does not hold the include's router")
        h.way_out = w
        self.way_out = (w, h)

    def check_names(self):
        guards = {}
        for mname, objs in self.modules:
            given = {}
            for o in objs:
                own = []
                if o.construct in ("application", "router", "guard_dependency", "guard_decorator", "route", "import_from"):
                    own.append((o.data["name"], o.place + ".name"))
                w = o.way_out
                if w is not None:
                    for f in ("function", "list"):
                        if f in w:
                            own.append((w[f], f"shape.ways_out[0].{f}"))
                for n, pl in own:
                    if n in given:
                        raise Setup(f"{pl}: the name {n} is given twice in module {mname}")
                    given[n] = pl
                if o.construct in ("guard_dependency", "guard_decorator"):
                    if o.data["name"] in guards:
                        raise Setup(f"{o.place}.name: the guard name {o.data['name']} is given twice in the shape")
                    guards[o.data["name"]] = o
        self.guards = guards
        # no object of any module binds a guard's name but that guard and an import of that guard; nor a way out
        for o in self.objects:
            n = o.data.get("name") if o.construct in ("application", "router", "guard_dependency", "guard_decorator",
                                                      "route", "import_from") else None
            g = guards.get(n)
            if g is None or g is o or (o.construct == "import_from" and o.data["module"] == g.module):
                continue
            raise Setup(f"{o.place}.name: the guard name {n} is given twice in the shape")
        if self.way_out is not None:
            w = self.way_out[0]
            for f in ("function", "list"):
                if f in w and w[f] in guards:
                    raise Setup(f"shape.ways_out[0].{f}: the guard name {w[f]} is given twice in the shape")

    def lookup(self, user: Obj, name: str, kinds: list, place: str):
        """A name used by an object: bound above it in its own module, by an object or an import of the module."""
        for o in self.modules_by_name()[user.module]:
            if o.order >= user.order:
                break
            if o.construct == "import_from" and o.data["name"] == name:
                tgt = self.imported(o)
                if tgt is not None and tgt.construct in kinds:
                    return tgt
                raise Setup(f"{place}: a reference to no object of kind {'/'.join(kinds)} ({name})")
            if o.construct != "import_from" and o.data.get("name") == name and o.construct in kinds:
                return o
        later = [o for o in self.modules_by_name()[user.module] if o.order > user.order and o.data.get("name") == name]
        if later:
            raise Setup(f"{place}: the name {name} is used above the object that binds it")
        raise Setup(f"{place}: a reference to no object ({name})")

    def modules_by_name(self):
        return {m: objs for m, objs in self.modules}

    def imported(self, imp: Obj):
        mod = imp.data["module"]
        objs = self.modules_by_name().get(mod)
        if objs is None or mod == imp.module:
            raise Setup(f"{imp.place}.module: a reference to no other module of the shape ({mod})")
        hit = [o for o in objs if o.construct not in ("import_from", "include_after", "include_before")
               and o.data.get("name") == imp.data["name"]]
        if not hit:
            raise Setup(f"{imp.place}.name: a reference to no object of module {mod} ({imp.data['name']})")
        return hit[0]

    def resolve(self):
        cons = self.g["constructs"]
        self.refs = {}
        for o in self.objects:
            if o.construct == "import_from":
                self.imported(o)
                continue
            r = {}
            for f, s in cons[o.construct]["fields"].items():
                if f not in o.data:
                    continue
                if s["class"] == "ref":
                    r[f] = self.lookup(o, o.data[f], s["refs"], f"{o.place}.{f}")
                elif s["class"] == "list":
                    r[f] = [self.lookup(o, x, s["refs"], f"{o.place}.{f}[{i}]") for i, x in enumerate(o.data[f])]
                elif s["class"] == "params":
                    r[f] = [self.lookup(o, p["depends"], s["refs"], f"{o.place}.{f}[{i}].depends")
                            for i, p in enumerate(o.data[f])]
            self.refs[o.order] = r
            if o.construct == "route" and "params" in o.data:
                braces = {s[1:-1] for s in segments(o.data["path"]) if is_brace(s)}
                for i, p in enumerate(o.data["params"]):
                    if p["name"] in braces:
                        raise Setup(f"{o.place}.params[{i}].name: {p['name']} is a name in braces of the route's path")
        if self.way_out is not None:
            w, h = self.way_out
            spec = self.g["ways_out"][w["kind"]]
            wr = {}
            for f, s in spec["fields"].items():
                if s["class"] == "ref":
                    wr[f] = self.lookup(h, w[f], s["refs"], f"shape.ways_out[0].{f}")
                elif s["class"] == "list":
                    wr[f] = [self.lookup(h, x, s["refs"], f"shape.ways_out[0].{f}[{i}]") for i, x in enumerate(w[f])]
            self.wrefs = wr

    def check_depth(self):
        """Each guard's depth, by a walk over a stack of its own that keeps the depth found for each guard and marks a
        guard while it is on the walk, so each guard is visited once; a guard met again while it is on the walk closes
        a ring."""
        edges = {}
        for o in self.of("guard_dependency"):
            edges[id(o)] = self.refs[o.order].get("params") or []
        found, on_walk = {}, set()

        def depth(o0):
            on_walk.add(id(o0))
            stack = [[o0, iter(edges.get(id(o0), [])), 0]]
            while stack:
                top = stack[-1]
                k = next(top[1], None)
                if k is None:
                    found[id(top[0])] = top[2]
                    on_walk.discard(id(top[0]))
                    stack.pop()
                    if stack:
                        stack[-1][2] = max(stack[-1][2], 1 + top[2])
                    continue
                if id(k) in on_walk:
                    raise Setup(f"{k.place}: a reference that closes a ring of guards")
                if id(k) in found:
                    top[2] = max(top[2], 1 + found[id(k)])
                    continue
                on_walk.add(id(k))
                stack.append([k, iter(edges.get(id(k), [])), 0])
            return found[id(o0)]
        for o in self.of("guard_dependency"):
            d = found[id(o)] if id(o) in found else depth(o)
            if d > self.g["bounds"]["guard_depth"]:
                raise Setup(f"{o.place}: a guard depth of {d}, past the bound of {self.g['bounds']['guard_depth']}")

    def includes(self):
        """(include object, parent, router) for every include, the loop's routers each as one."""
        out = []
        for o in self.of("include_after") + self.of("include_before"):
            r = self.refs[o.order]
            routers = [r["router"]]
            if o.way_out is not None and o.way_out["kind"] == "include_in_loop":
                routers = self.wrefs["routers"]
            for rt in routers:
                out.append((o, r["parent"], rt))
        return sorted(out, key=lambda x: x[0].order)

    def check_rings(self):
        """A depth-first walk over a stack of its own with three marks (not seen, on the stack, done), from each
        include's parent in the order the includes are written: each router and each include is visited once."""
        kids = {}
        for o, p, rt in self.includes():
            kids.setdefault(id(p), []).append((o, rt))
        mark = {}   # absent: not seen; 1: on the stack; 2: done
        for o0, p0, rt0 in self.includes():
            if mark.get(id(p0)) == 2:
                continue
            mark[id(p0)] = 1
            stack = [(p0, iter(kids.get(id(p0), [])))]
            while stack:
                node, it = stack[-1]
                step = next(it, None)
                if step is None:
                    mark[id(node)] = 2
                    stack.pop()
                    continue
                o, rt = step
                m = mark.get(id(rt))
                if m == 1:
                    raise Setup(f"{o.place}: an include that closes a ring of routers")
                if m is None:
                    mark[id(rt)] = 1
                    stack.append((rt, iter(kids.get(id(rt), []))))

    def check_registrations(self):
        """The count of routes as registered: a route counts once for each way down to its object from a top, an
        object of any construct that no include names as its router. Each object's number of ways down is the sum,
        over the includes that name it as their router, of the parent's number, whatever construct the parent is, the
        includes taken in an order where a parent comes before its router (one visit an include), the sum stopping
        once it is past the bound. No chain of includes is listed here."""
        bound = self.g["bounds"]["routes"]
        incs = self.includes()
        into = {}
        for o, p, rt in incs:
            into.setdefault(id(rt), []).append(id(p))
        ways = {id(n): 1 for n in self.objects if id(n) not in into}
        waiting = {k: len(v) for k, v in into.items()}
        out = {}
        for o, p, rt in incs:
            out.setdefault(id(p), []).append(id(rt))
        ready = [k for k in ways]
        while ready:
            k = ready.pop()
            for r in out.get(k, []):
                if r in waiting:
                    ways[r] = min(ways.get(r, 0) + ways[k], bound + 1)
                    waiting[r] -= 1
                    if waiting[r] == 0:
                        del waiting[r]
                        ready.append(r)
        total = 0
        for r in self.of("route"):
            total = min(total + ways.get(id(self.refs[r.order]["on"]), 0), bound + 1)
        if total > bound:
            raise Setup(f"shape: more than {bound} routes as registered through includes, past the bound of {bound}")
        self.registered = total

    def check_include_order(self):
        for o, p, rt in self.includes():
            routes = [x for x in self.of("route") if self.refs[x.order]["on"] is rt]
            after = [x for x in routes if x.order > o.order]
            if o.construct == "include_after" and after:
                raise Setup(f"{o.place}: an include written after every route stands before {after[0].place}")
            if o.construct == "include_before" and not after:
                raise Setup(f"{o.place}: an include written before a route stands after every route of its router")

    def prefix_of(self, o) -> str:
        if o.way_out is not None and "head" in o.way_out:
            return o.way_out["head"] + o.way_out["tail"]
        if o.way_out is not None and o.way_out["kind"] == "application_prefix":
            return o.way_out["prefix"]
        return o.data.get("prefix", "")

    def full_paths(self, route, parents) -> list:
        """Each joined path of a route, one a chain of includes from a top, by a walk over a stack of its own: the
        path, the top and the chain's includes from the top down. The one joining of the emitter: the test of two
        routes that could answer one request and the manifest's registrations both take their paths from it. It runs
        only after the count of registrations has passed, so it lists at most the bound's number of chains."""
        on = self.refs[route.order]["on"]
        out, stack = [], [(on, route.data["path"], [])]
        while stack:
            node, tail, way = stack.pop()
            above = parents.get(id(node), [])
            if not above:
                out.append((self.prefix_of(node) + tail, node, way))
                continue
            for inc, p in reversed(above):
                stack.append((p, self.prefix_of(inc) + self.prefix_of(node) + tail, [inc] + way))
        return out

    def parents(self) -> dict:
        """For each router an include names, (include, parent) for each such include, in the includes' order."""
        parents = {}
        for o, p, rt in self.includes():
            parents.setdefault(id(rt), []).append((o, p))
        return parents

    def check_routes(self, shared=False):
        """The test of two registrations that could answer one request: the routes in the shape's order, each route's
        joined paths in full_paths's order, each held against every registration already met, in the order met, by
        one_request. Without the switch the first match is a setup error. With it nothing is refused, and each match
        whose two registrations stand under one top is kept in self.pairs, in the order met: (the met-first
        registration's place in the manifest's registrations, the other's, the method, the met-first path, the other
        path). A place is the one registrations gives: the routes in the shape's order, one route's ways ordered by
        their includes from the top down."""
        parents = self.parents()
        seen, self.pairs, n = [], [], 0
        for r in self.of("route"):
            ways = self.full_paths(r, parents)
            ranked = sorted(range(len(ways)), key=lambda k: [inc.order for inc in ways[k][2]])
            at = {k: n + j for j, k in enumerate(ranked)}
            n += len(ways)
            for k, (fp, top, _) in enumerate(ways):
                for (m2, fp2, r2, at2, top2) in seen:
                    if one_request(m2, fp2, r.data["method"], fp):
                        if not shared:
                            raise Setup(f"{r.place}: it and {r2.place} could answer one request ({r.data['method']} {fp})")
                        if top2 is top:
                            self.pairs.append((at2, at[k], r.data["method"], fp2, fp))
                seen.append((r.data["method"], fp, r, at[k], top))

    def registrations(self) -> list:
        """The manifest's listing, made only after the count and its bound have passed: one entry for each way a route
        is reached from a top, its path the one full_paths joins. The routes in their place in the shape; one route's
        ways ordered by their includes from the top down, each include by its place in the shape."""
        parents, out = self.parents(), []
        for r in self.of("route"):
            for fp, top, _ in sorted(self.full_paths(r, parents), key=lambda w: [inc.order for inc in w[2]]):
                out.append({"route": {"module": r.module, "name": r.data["name"]}, "method": r.data["method"],
                            "top": {"module": top.module, "name": top.data["name"], "kind": top.construct},
                            "path": fp})
        return out


# -- rendering: holes filled by the fields' own text; counts summed from the grammar's own counts

class Counts:
    def __init__(self):
        self.c = {"defs": 0, "decorators": 0, "answers": 0, "calls": {}}

    def add(self, d: dict, method_attr=None):
        for k in ("defs", "decorators", "answers"):
            self.c[k] += d.get(k, 0)
        for n, k in (d.get("calls") or {}).items():
            n = method_attr if n == "<<method>>" else n
            self.c["calls"][n] = self.c["calls"].get(n, 0) + k


def fill(text: str, vals: dict) -> str:
    out, i = [], 0
    while True:
        a = text.find("<<", i)
        if a < 0:
            out.append(text[i:])
            return "".join(out)
        b = text.find(">>", a)
        out.append(text[i:a])
        out.append(vals[text[a + 2:b]])
        i = b + 2


def fill_lines(lines: list, vals: dict, blocks: dict) -> list:
    out = []
    for line in lines:
        stripped = line.lstrip(" ")
        lead = line[:len(line) - len(stripped)]
        if stripped.startswith("<<") and stripped.endswith(">>") and stripped[2:-2] in blocks:
            out += [lead + x for x in blocks[stripped[2:-2]]]
        else:
            out.append(fill(line, vals))
    return out


class Emit:
    def __init__(self, g, shape: Shape):
        self.g, self.s = g, shape
        self.counts = {}

    def module(self, mname, objs) -> list:
        cnt = Counts()
        lines = list(self.g["module_head"]["lines"])
        cnt.add(self.g["module_head"]["counts"])
        for o in objs:
            lines += self.object(o, cnt)
        self.counts[mname] = cnt.c
        return lines

    def field_vals(self, o, spec_fields, cnt, data, wo=None):
        """The text of each hole, and each block's lines, from the object's fields. A field of the class name that
        renders writes its item first in each hole it names, joined to the params field's text there, where that
        text is not empty, by its own sep; where the object does not give it, the holes are the params field's alone."""
        vals, blocks, lead = {}, {}, {}
        for f, s in spec_fields.items():
            kind = s["class"]
            if kind == "name" and "renders" in s:
                if f in data:
                    for hole, r in s["renders"].items():
                        lead[hole] = (fill(r["item"], {"pname": data[f]}), r["sep"])
                        cnt.add(r["item_counts"])
                continue
            if kind == "params":
                for hole, r in s["renders"].items():
                    items = []
                    for p in data.get(f) or []:
                        item = r["item"]
                        ic = r["item_counts"]
                        if hole == "params" and wo is not None and wo["kind"] == "double_dependency" and wo["param"] == p["name"]:
                            item = self.g["ways_out"]["double_dependency"]["param_item"]
                            ic = self.g["ways_out"]["double_dependency"]["param_counts"]
                        items.append(fill(item, {"pname": p["name"], "ref": p["depends"],
                                                 "second": wo.get("second", "") if wo else ""}))
                        cnt.add(ic)
                    vals[hole] = r["sep"].join(items) if "sep" in r else ""
                continue
            if f not in data:
                if kind == "list" and s.get("block"):
                    blocks[f] = []
                vals[f] = ""
                continue
            v = data[f]
            if kind == "list":
                items = [fill(s["item"], {"value": x}) for x in v]
                for _ in v:
                    cnt.add(s.get("item_counts") or {})
                if s.get("block"):
                    blocks[f] = items
                    vals[f] = ""
                elif "present" in s:
                    vals[f] = fill(s["present"], {"items": s["sep"].join(items)})
                else:
                    vals[f] = s["sep"].join(items)
            elif kind == "method":
                vals[f] = self.g["methods"][v]
            elif "present" in s:
                vals[f] = fill(s["present"], {"value": v})
            else:
                vals[f] = v
        for hole, (item, sep) in lead.items():
            vals[hole] = item + sep + vals[hole] if vals[hole] else item
        return vals, blocks

    def object(self, o, cnt) -> list:
        c = self.g["constructs"][o.construct]
        wo = o.way_out
        ws = self.g["ways_out"][wo["kind"]] if wo else None
        vals, blocks = self.field_vals(o, c["fields"], cnt, o.data, wo)
        pre = []
        method_attr = self.g["methods"].get(o.data.get("method"))
        if wo is not None:
            wvals, _ = self.field_vals(o, ws["fields"], Counts(), wo)
            vals.update(wvals)
            if ws.get("prelude"):
                body = self.g["bodies"][ws["prelude"]]
                pre += fill_lines(body["lines"], vals, {})
                cnt.add(body["counts"])
            if ws.get("prelude_lines"):
                gs = c["fields"]["guards"]
                items = gs["sep"].join(fill(gs["item"], {"value": x}) for x in o.data["guards"])
                pre += fill_lines(ws["prelude_lines"], dict(vals, items=items), {})
                cnt.add(ws["prelude_counts"])
                present = ws["guards_present"].get(o.construct, ws["guards_present"]["*"])
                vals["guards"] = fill(present, vals)
            if ws.get("below_first"):
                blocks["below"] = [fill(ws["below_first"], vals)] + blocks.get("below", [])
                cnt.add(ws["below_counts"])
        template = ws["template"] if ws is not None and "template" in ws else c["template"]
        tcounts = ws["counts"] if ws is not None and "template" in ws else c["counts"]
        lines = fill_lines(template, vals, blocks)
        cnt.add(tcounts, method_attr)
        if c.get("body"):
            body = self.g["bodies"][c["body"]]
            lines += fill_lines(body["lines"], vals, {})
            cnt.add(body["counts"])
        if ws is not None and ws.get("wrap"):
            lines = fill_lines(ws["wrap"], dict(vals, route=""), {"route": lines})   # a route hole inside a line is filled with nothing
            cnt.add(ws["counts"])
        return pre + lines


# -- the self-check: the counts in each written file's syntax tree against the counts the shape gives

def tree_counts(tree, names: set) -> dict:
    got = {"defs": 0, "decorators": 0, "answers": 0, "calls": {}, "outside": 0}

    def visit(node, in_async):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            got["defs"] += 1
            got["decorators"] += len(node.decorator_list)
            for d in node.decorator_list:
                visit(d, in_async)
            for a in ast.iter_child_nodes(node.args):
                visit(a, in_async)
            for x in node.body:
                visit(x, isinstance(node, ast.AsyncFunctionDef))
            return
        if isinstance(node, ast.Call):
            f = node.func
            n = f.id if isinstance(f, ast.Name) else f.attr if isinstance(f, ast.Attribute) else None
            if n in names:
                got["calls"][n] = got["calls"].get(n, 0) + 1
            if isinstance(f, ast.Subscript) and isinstance(f.value, ast.Name) and f.value.id == "ANSWERS":
                got["answers"] += 1
                if not in_async:
                    got["outside"] += 1
        for ch in ast.iter_child_nodes(node):
            visit(ch, in_async)
    visit(tree, False)
    return got


def self_check(path_shown: str, data: bytes, want: dict, names: set):
    try:
        tree = ast.parse(data.decode("ascii"), filename=path_shown)
    except (SyntaxError, UnicodeDecodeError, ValueError):
        raise SelfCheck(f"{path_shown}: does not parse")
    first = tree.body[0] if tree.body else None
    if not (isinstance(first, ast.Assign) and len(first.targets) == 1 and isinstance(first.targets[0], ast.Name)
            and first.targets[0].id == "ANSWERS" and isinstance(first.value, ast.Dict) and not first.value.keys):
        raise SelfCheck(f"{path_shown}: its first statement is not the empty ANSWERS")
    got = tree_counts(tree, names)
    for k in ("defs", "decorators", "answers"):
        if got[k] != want[k]:
            raise SelfCheck(f"{path_shown}: {k} {got[k]}, the shape gives {want[k]}")
    if got["outside"] != 0:
        raise SelfCheck(f"{path_shown}: ANSWERS called outside an async def body {got['outside']}, the shape gives 0")
    for n in sorted(set(got["calls"]) | set(want["calls"])):
        if got["calls"].get(n, 0) != want["calls"].get(n, 0):
            raise SelfCheck(f"{path_shown}: calls of {n} {got['calls'].get(n, 0)}, the shape gives {want['calls'].get(n, 0)}")


def self_check_shared(path_shown: str, data: bytes):
    """With the switch only: the manifest read back, its shared_requests held against its registrations read back.
    The member is the manifest's last key and a list, each registration an object with a method and a path. Each
    entry is exactly registrations, method and paths; its two places stand in the registrations, under one top,
    with that method and those paths in that order; the two meet one_request; no two places are listed twice, in
    either order; and the number of pairs one_request finds among the registrations under one top equals the
    member's length. The order of the entries is not held here."""
    try:
        man = json.loads(data.decode("ascii"))
    except (UnicodeDecodeError, ValueError):
        raise SelfCheck(f"{path_shown}: does not parse")
    if not isinstance(man, dict) or type(man.get("registrations")) is not list \
            or type(man.get("shared_requests")) is not list or list(man)[-1] != "shared_requests" \
            or not all(isinstance(r, dict) and type(r.get("method")) is str and type(r.get("path")) is str
                       for r in man["registrations"]):
        raise SelfCheck(f"{path_shown}: shared_requests is not its last key, a list, beside the list registrations")
    regs, listed = man["registrations"], set()
    for i, e in enumerate(man["shared_requests"]):
        what = f"{path_shown}: shared_requests[{i}]"
        if not (isinstance(e, dict) and set(e) == {"registrations", "method", "paths"}
                and type(e["registrations"]) is list and len(e["registrations"]) == 2
                and all(type(x) is int and 0 <= x < len(regs) for x in e["registrations"])
                and type(e["paths"]) is list and len(e["paths"]) == 2):
            raise SelfCheck(f"{what} is not two places in registrations, a method and two paths")
        a, b = (regs[x] for x in e["registrations"])
        if a.get("method") != e["method"] or b.get("method") != e["method"] \
                or [a.get("path"), b.get("path")] != e["paths"]:
            raise SelfCheck(f"{what} does not give its registrations' method and paths")
        if a.get("top") != b.get("top"):
            raise SelfCheck(f"{what} names two registrations under two tops")
        if e["registrations"][0] == e["registrations"][1] or not one_request(e["method"], e["paths"][0],
                                                                            e["method"], e["paths"][1]):
            raise SelfCheck(f"{what} names two registrations that could not answer one request")
        key = frozenset(e["registrations"])
        if key in listed:
            raise SelfCheck(f"{what} is listed twice")
        listed.add(key)
    found = sum(1 for i in range(len(regs)) for j in range(i + 1, len(regs))
                if regs[i].get("top") == regs[j].get("top")
                and one_request(regs[i].get("method"), regs[i].get("path"), regs[j].get("method"), regs[j].get("path")))
    if found != len(man["shared_requests"]):
        raise SelfCheck(f"{path_shown}: shared_requests {len(man['shared_requests'])}, the registrations give {found}")


# -- the output folder and the writes

def lstat_part(p):
    """The lstat of one part of the --out path; None where it is absent; a setup error where lstat fails otherwise."""
    try:
        return os.lstat(p)
    except FileNotFoundError:
        return None
    except OSError as e:
        raise Setup(f"--out: {code_form(p)} cannot be read (errno {e.errno})")


def prepare_out(out: str):
    """Every existing part of the path a real directory by lstat; the folder absent (its parent a real directory)
    or a real directory (that it lists no entry is the caller's test, out_is_empty). Returns whether the folder existed. Nothing is written or removed here."""
    if not out:
        raise Setup("--out: empty")
    parts = out.split(os.sep)
    cur = os.sep if out.startswith(os.sep) else ""
    walked = []
    for i, part in enumerate(parts):
        if part == "" and i == 0:
            continue
        if part == "":
            continue
        cur = os.path.join(cur, part) if cur else part
        walked.append(cur)
    for p in walked:
        st = lstat_part(p)
        if st is None:
            if p != walked[-1]:
                raise Setup(f"--out: {code_form(p)} does not exist")
            return False
        if stat.S_ISLNK(st.st_mode):
            raise Setup(f"--out: {code_form(p)} is a link")
        if not stat.S_ISDIR(st.st_mode):
            raise Setup(f"--out: {code_form(p)} is not a directory")
    return True


def out_is_empty(out: str) -> bool:
    """An existing folder is empty when listing it gives no entry; it is never removed. A folder that cannot be
    listed is a setup error."""
    try:
        return not os.listdir(out)
    except OSError as e:
        raise Setup(f"--out: {code_form(out)} cannot be read (errno {e.errno})")


class WriteFail(Exception):
    """A step of the writes the system refused: the path as the line names it, and the error's number."""
    def __init__(self, shown: str, errno: int):
        super().__init__(f"{shown}: errno {errno}")


class Writer:
    """Each path the run creates is recorded, with the name the line gives it, the moment its create or rename
    returns; undo removes every recorded path that stands, the newest first, going on past a removal that fails."""
    def __init__(self):
        self.made = []

    def mkdir(self, path: str, shown: str):
        try:
            os.mkdir(path)
        except OSError as e:
            raise WriteFail(shown, e.errno)
        self.made.append(("dir", path, shown))

    def write_file(self, folder: str, name: str, data: bytes, shown: str):
        """An exclusive create of .NAME.part in FOLDER, never through a link at .NAME.part itself; its bytes written whole and synced;
        then one rename onto NAME."""
        part = os.path.join(folder, "." + name + ".part")
        final = os.path.join(folder, name)
        try:
            fd = os.open(part, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW | os.O_CLOEXEC, 0o644)
        except OSError as e:
            raise WriteFail(shown, e.errno)
        self.made.append(("file", part, shown))
        try:
            try:
                view = memoryview(data)
                while view:
                    n = os.write(fd, view)
                    view = view[n:]
                os.fsync(fd)
            finally:
                os.close(fd)
            os.rename(part, final)
        except OSError as e:
            raise WriteFail(shown, e.errno)
        self.made[-1] = ("file", final, shown)

    def undo(self):
        """Returns the line's name of the first recorded path not removed, or None."""
        left = None
        for kind, p, shown in reversed(self.made):
            try:
                (os.unlink if kind == "file" else os.rmdir)(p)
            except OSError:
                if left is None:
                    left = shown
        self.made = []
        return left


def read_back(path: str) -> bytes:
    """The bytes of a file this run wrote; an OSError goes to the caller."""
    fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    try:
        chunks = []
        while True:
            b = os.read(fd, 1 << 16)
            if not b:
                break
            chunks.append(b)
        return b"".join(chunks)
    finally:
        os.close(fd)


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


SHARED = "--shared-requests"


def parse_args(argv) -> dict:
    """The three flags, each with a value; a flag given again takes its last value, as a row that re-sets its view's
    --out gives it twice. And the switch --shared-requests, no value, admitted only by an argument equal to that text
    standing where a flag is looked for; given twice it is as once. One line in code form, exit 2, on anything else:
    the line names the three flags that take a value, not the switch."""
    want = ("--shape", "--grammar", "--out")
    got, i, shared = {}, 0, False
    while i < len(argv):
        flag = argv[i]
        if flag == SHARED:
            shared = True
            i += 1
            continue
        if flag not in want or i + 1 >= len(argv):
            raise Setup(f"arguments: {code_form(flag)} is not one of --shape, --grammar, --out with a value")
        got[flag] = argv[i + 1]
        i += 2
    for flag in want:
        if flag not in got:
            raise Setup(f"arguments: {flag} is missing")
    return {"shape": got["--shape"], "grammar": got["--grammar"], "out": got["--out"], "shared": shared}


class Args:
    def __init__(self, d):
        self.shape, self.grammar, self.out = d["shape"], d["grammar"], d["out"]
        self.shared = d["shared"]


def main(argv) -> int:
    existed = False
    try:
        a = Args(parse_args(argv))
        graw = read_bytes(a.grammar)
        g = load_json(graw, "grammar")
        check_grammar(g)
        sraw = read_bytes(a.shape)
        shape = Shape(g, load_json(sraw, "shape"), a.shared)
        own = read_bytes(__file__)
        em = Emit(g, shape)
        sub = g["subfolder"]
        files = []
        for mname, objs in shape.modules:
            text = "\n".join(em.module(mname, objs)) + "\n"
            files.append((sub + "/" + mname + ".py", text.encode("ascii"), mname))
        decl = dict(g["declaration"]["fixed"])
        d = g["declaration"]
        decl[d["roots_key"]] = [sub]
        decl[d["objects_key"]] = [{"module": o.module, "name": o.data["name"]}
                                  for o in shape.objects if o.construct in ("application", "router")]
        decl[d["guards_key"]] = [{"id": o.data["name"], "form": d["guard_forms"][o.construct], "name": o.data["name"],
                                  "definition": o.module + "." + o.data["name"]}
                                 for o in shape.objects if o.construct in d["guard_forms"]]
        for k in d["empty_lists"]:
            decl[k] = []
        dbytes = (json.dumps(decl, indent=1, ensure_ascii=True) + "\n").encode("ascii")
        written = [(d["file"], dbytes, None)] + files
        man = {"schema": g["manifest"]["schema"], "shape_sha256": sha(sraw), "grammar_sha256": sha(graw),
               "emitter_sha256": sha(own),
               "files": [{"path": p, "sha256": sha(b)} for p, b, _ in sorted(written, key=lambda x: x[0])],
               "registrations": shape.registrations()}
        if a.shared:   # with the switch only, the last key: each pair the test of routes met, in the order met
            man["shared_requests"] = [{"registrations": [i, j], "method": m, "paths": [p, q]}
                                      for i, j, m, p, q in shape.pairs]
        mbytes = (json.dumps(man, indent=1, ensure_ascii=True) + "\n").encode("ascii")
        existed = prepare_out(a.out)   # last of the setup: an existing folder is listed, never removed
        if existed and not out_is_empty(a.out):
            raise Setup(f"--out: {code_form(a.out)} is not empty")
    except Setup as e:
        sys.stderr.write("footing_emitter: setup: " + one_line(e) + "\n")
        return 2
    w = Writer()
    try:
        if len(man["registrations"]) != shape.registered:   # before anything is made
            raise SelfCheck(f"{code_form(g['manifest']['file'])}: registrations {len(man['registrations'])}, "
                            f"the shape gives {shape.registered}")
        if not existed:   # made here only where the test found it absent; one made meanwhile is a write error
            w.mkdir(a.out, code_form(a.out))
        w.mkdir(os.path.join(a.out, sub), sub)
        for p, b, _ in written + [(g["manifest"]["file"], mbytes, None)]:
            segs = p.split("/")
            w.write_file(os.path.join(a.out, *segs[:-1]), segs[-1], b, p)
        names = set(g["template_names"])
        for p, b, mname in files:
            try:
                back = read_back(os.path.join(a.out, *p.split("/")))
            except OSError as e:
                raise WriteFail(p, e.errno)
            self_check(p, back, em.counts[mname], names)
        if a.shared:   # with the switch only: the manifest read back, its member held against its registrations
            p = g["manifest"]["file"]
            try:
                back = read_back(os.path.join(a.out, *p.split("/")))
            except OSError as e:
                raise WriteFail(p, e.errno)
            self_check_shared(code_form(p), back)
    except (SelfCheck, WriteFail) as e:
        left = w.undo()
        what = "self-check: " if isinstance(e, SelfCheck) else "write: "
        tail = "" if left is None else "; left: " + left
        sys.stderr.write("footing_emitter: " + what + one_line(str(e) + tail) + "\n")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
