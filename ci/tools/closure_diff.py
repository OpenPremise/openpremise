#!/usr/bin/env python3
"""The closure comparison: the files the compiler read to build a crate are the files the closure gate read.

    python3 -I -B ci/tools/closure_diff.py --repo TREE --build-root DIR --dep-info FILE [FILE ...] [--dep-info FILE ...]
                                          --out REPORT.json [--closures CLOSURES.json] [--reads BUILD-READS.json]

The closure gate (premise_closure.py) is a lexer: it refuses only the written forms it knows. The compiler writes, for
every crate it builds, a dependency file (.d) naming every file it read and every environment name the source read.
This tool sets the two readers side by side, so a way of making the compiler read a file the lexer never saw is refused
whatever its written form. It does not replace the closure gate: the gate judges reach (what the code directory leans
on); this tool judges only that the two readers saw the same files. It never reads Rust source itself.

The gate side. The set of files the closure gate read on TREE: this tool imports the gate copy's premise_closure.py
from beside it, records every path that goes through Closure.read (the module's one file read) while its check() runs
with the CLOSURES list (--closures, default the gate copy's own ci/closure/CLOSURES.json), and records the crate roots
Closure.crate_roots gives. Both methods are wrapped at run time; no line of premise_closure.py changes. check() also
reads outside Closure.read, through tree_check: every requirements.json manifest of the tree (read_tree; it checks a
requirements.md beside each, without reading it), premises/PREMISES.json (read_premises), and the gate copy's own
ci/boundary/BOUNDARY.json (the excluded roots). Those are the ledger the gate judges reach against, not text of the
crate, so they are not in the gate's set: a compiler read of one is a file that is not .rs, judged by the data list
alone, so leaving them out can only refuse more, never pass more. Likewise the gate's non-.rs reads (Cargo.toml,
rust-toolchain.toml) excuse no compiler read: only a .rs file is judged against the gate's set. If the gate's check()
refuses anything on TREE, the exit is 2 with the count named: nothing is judged on a tree the gate refuses.

The compiler side. Each --dep-info file is read strictly, line by line, in the known forms only:
  a target line     TARGET: PATH PATH ...     the target is recorded, never judged as a tree path
  the empty rule    PATH:                     for a PATH a target line of the same file names; for any other path
                                              it is an unknown line
  an env line       # env-dep:NAME            or # env-dep:NAME=VALUE; only NAME is judged and reported, the value is
                                              never written to the report
  a blank line
A line's words are split at a space; a backslash before a space is part of one word (that space in the path). Any
other line (another `#` line, a tab or carriage return, a line ending in a lone backslash, a first word that does not
end in a colon) is setup, exit 2, naming the file and the line number.

Paths. A relative path is taken against --build-root (made real). Its `.` and `..` parts are then resolved as text; a
written path whose `..` follows a symbolic link (where the text and the file system part ways: past a link, `..` climbs
from the link's target) is refused as outside TREE. The path must lie under the real TREE, and tree_check's
real_path_under (which refuses an absolute path, a `..` segment and a symbolic link at any segment) must then take its
TREE-relative form: after the text resolution only its symbolic link fault can occur, and that fault is a refusal
here, never setup. A compiler-read path need not exist in TREE: membership in the gate's set and in the data list
decides.

Refusals, each a [rule, path] pair:
  diff-unseen-source  [rule, path]  the compiler read a .rs file the gate did not read
  diff-unlisted-read  [rule, path]  the compiler read a file that is not .rs and is not on the data list
  diff-outside-tree   [rule, path]  the compiler read a path outside TREE or one whose `..` follows a symbolic link
                                    (the path as the dependency file writes it), or one with a symbolic link on the way
                                    (its path relative to TREE)
  diff-env            [rule, name]  the source read an environment name not on the env list
  diff-data-shape     [rule, path]  a file on the data list that TREE holds is not one JSON value (its path relative to
                                    TREE)
Not a refusal: a .rs file the gate read and the compiler did not. It is listed as gate_only and counted.

The data shape. A dependency file names a file the same way whether the source brought it in as bytes or as code, so a
listed data file may be read by the compiler as code as well as data; the data-shape check holds it to a JSON value.
Every file on the data list that TREE holds is judged, whether or not a dependency file names it; a listed file absent
from TREE is not judged (a compiler-read path need not exist). It is read only through tree_check's real_path_under,
as every other tree path is, and must parse as one JSON value. Each of these fails closed, as diff-data-shape:
  not UTF-8           refused: the compiler reads source as UTF-8, and a reader that took another encoding could pass
                      text the compiler reads otherwise
  a byte-order mark   refused: JSON text carries none, and the parser here would otherwise be the one to decide it
  text after a value  refused: one value, then only JSON's own white space (space, tab, line feed, carriage return)
  NaN, Infinity       refused (and -Infinity): the parser admits them as constants, and read as code each is a name
  null                refused unless it lies inside an object with a member: read as code an object with a member
                      fails at its first colon, but a null elsewhere (alone, or in a list outside every such object)
                      is a path the compiler resolves
  a number            refused unless its digits are ASCII
  a symbolic link     refused, the listed path itself or a link on the way: real_path_under refuses it, and the file
                      the link names is not the tree's own
  not a regular file  refused (a directory, for one): it has no text to judge
A JSON value read as code can be no more than a literal (a list of literals, or an empty object's empty block), so a
listed file can carry no call and no path. A fault in reading a listed file (a read error, a value nested past the
parser's depth) is a refusal of that file, never a pass, never a skip and never setup: the file is the tree's, not an
input of this tool, and exit 2 would say that nothing was judged when the fault is in what is judged.

The data. ci/closure/BUILD-READS.json, read from the gate copy, never from the tree under check (--reads names another
file, for rows): {schema, note, data, env}, data the closed list of files that are not .rs the compiler may read, env
the closed list of environment names the source may read. Any other shape, a repeat included, is setup.

Absent input is setup, never a pass: no --dep-info; a dependency file that is missing, unreadable, not UTF-8 or empty;
one with no target line; a crate root the gate read (Closure.crate_roots) that no dependency file names. Each is exit 2
with nothing judged and no report.

The limits. The comparison covers only the configurations the build made: the dev and release profiles, default
features and the hosted target; a cfg, a feature or a target the build did not make can read files no dependency file
here names. The compiler lists only what its own reading of source read. A build script or a dependency (a proc macro
included) reads files by itself, and no dependency file lists those reads: the closure gate's cargo rule, which refuses
a build script and any dependency, is a premise of this tool, not something it checks.
Not established: that no member source makes the assembler read a file from outside its member; the compiler's
dependency file does not name such a file. Work that would establish it: the assembler word rule, in the host
build's rule and in the closure gate.
Not established: that no member source makes the linker read a native library from outside the tree; a link attribute
on an extern block names one, no dependency file names it, and the closure gate refuses extern crate but not an extern
block or a link attribute; on the pinned release the crate roots' forbid(unsafe_code) refuses such a block only because
edition 2024 makes every extern block an unsafe one (under edition 2021 a plain extern block with a link attribute
builds beside the same forbid), and no gate holds that attribute or that edition in place. Work that would establish
it: a rule on the link attribute and the extern block in the closure gate.

Report (schema assure-core.closure-diff/v1): compiler_files (each in-tree file once, however many dependency files name
it, relative to TREE; a path outside TREE as written), env (the names), gate_files, gate_only, refused ({rule, path}),
dep_info (per dependency file, in the order given: the file as given, its sha256 and its targets). One stdout line:
  closure_diff: N compiler file(s), M gate file(s), K gate-only, E env name(s), R refused
Exit 0: no refusal. 1: a refusal. 2: setup, with nothing judged and no report. Exit 2 never stands in for exit 1."""
import argparse
import hashlib
import json
import os
import stat
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))   # -I drops the script's own directory; the gate is beside it
import premise_closure as pc   # the gate copy's closure gate, whose own walk gives the gate's set
tc = pc.tc                     # and its tree_check, whose real_path_under holds a path to the tree

GATE = Path(__file__).resolve().parents[2]
REPORT_SCHEMA = "assure-core.closure-diff/v1"
READS_SCHEMA = "assure-core.closure-diff.build-reads/v1"
READS_KEYS = {"schema", "note", "data", "env"}
RULES = ("diff-unseen-source", "diff-unlisted-read", "diff-outside-tree", "diff-env", "diff-data-shape")
ENV_LINE = "# env-dep:"
BOM = b"\xef\xbb\xbf"


class SetupError(Exception):
    pass


# -- the data list (the gate copy's own)

def read_reads(path: Path):
    """(data files, env names) from BUILD-READS.json: exactly {schema, note, data, env}, each list distinct."""
    try:
        doc = tc.load(path, "the BUILD-READS list")
    except tc.SetupError as e:
        raise SetupError(str(e))
    if not isinstance(doc, dict) or set(doc) != READS_KEYS or doc["schema"] != READS_SCHEMA \
            or not isinstance(doc["note"], str) or not doc["note"]:
        raise SetupError(f"BUILD-READS.json is {{schema: {READS_SCHEMA}, note, data: [...], env: [...]}}")
    for key in ("data", "env"):
        v = doc[key]
        if not isinstance(v, list) or not all(isinstance(x, str) and x for x in v) or len(set(v)) != len(v):
            raise SetupError(f"BUILD-READS.json: {key} is a list of distinct names")
    for p in doc["data"]:
        if p.startswith("/") or any(s in ("", ".", "..") for s in p.split("/")) or p.endswith(".rs"):
            raise SetupError(f"BUILD-READS.json: data {p!r} is not a repo path of a file that is not .rs")
    for n in doc["env"]:
        if "=" in n or " " in n:
            raise SetupError(f"BUILD-READS.json: env {n!r} is not a name")
    return set(doc["data"]), set(doc["env"])


def no_constant(name):
    raise ValueError(f"{name} is not a JSON value")


def ascii_number(convert):
    def read(text):
        if not all(c in "0123456789+-.eE" for c in text):
            raise ValueError(f"{text!r} is not a JSON number")
        return convert(text)
    return read


def null_as_code(v, in_member_object=False):
    """Whether v holds a null outside every object with a member (read as code, such a null is a path)."""
    if v is None:
        return not in_member_object
    if isinstance(v, dict):
        return any(null_as_code(x, True) for x in v.values())
    if isinstance(v, list):
        return any(null_as_code(x, in_member_object) for x in v)
    return False


def data_shape(tree: Path, data):
    """The files on the data list that TREE holds and that are not one JSON value (see "The data shape")."""
    out = set()
    for rel in sorted(data):
        try:
            p = tc.real_path_under(tree, rel)
        except tc.SetupError:   # a symbolic link at the path or on the way
            out.add(rel)
            continue
        try:
            st = os.lstat(p)
        except (FileNotFoundError, NotADirectoryError):   # absent from TREE: not judged
            continue
        except OSError:
            out.add(rel)
            continue
        try:
            if not stat.S_ISREG(st.st_mode):
                raise ValueError("not a regular file")
            raw = p.read_bytes()
            if raw.startswith(BOM):
                raise ValueError("a byte-order mark")
            v = json.loads(raw.decode("utf-8"), parse_constant=no_constant,
                           parse_int=ascii_number(int), parse_float=ascii_number(float))
            if null_as_code(v):
                raise ValueError("a null outside every object with a member")
        except (OSError, ValueError, RecursionError):
            out.add(rel)
    return out


# -- the gate side: the closure gate's own walk

def gate_walk(tree: Path, closures):
    """(the files the gate read, the crate roots it gave), from premise_closure.check() over TREE."""
    seen, roots = set(), set()
    own_read, own_roots = pc.Closure.read, pc.Closure.crate_roots

    def read(self, rel):
        text = own_read(self, rel)
        seen.add(rel)
        return text

    def crate_roots(self):
        out = own_roots(self)
        roots.update(out)
        return out

    pc.Closure.read, pc.Closure.crate_roots = read, crate_roots
    try:
        report = pc.check(tree, closures)
    except (pc.SetupError, tc.SetupError) as e:
        raise SetupError(f"the closure gate's walk: {e}")
    finally:
        pc.Closure.read, pc.Closure.crate_roots = own_read, own_roots
    if report["refused"]:
        raise SetupError(f"the closure gate refuses {len(report['refused'])} on this tree; nothing is judged")
    return seen, roots & seen


# -- the compiler side: a strict reader of dependency files

def words_of(line: str):
    """The line's words: a space ends a word; a backslash before a space is that space, inside the word."""
    out, cur, i = [], [], 0
    while i < len(line):
        c = line[i]
        if c == "\\" and i + 1 < len(line) and line[i + 1] == " ":
            cur.append(" ")
            i += 2
            continue
        if c == " ":
            if cur:
                out.append("".join(cur))
            cur = []
        else:
            cur.append(c)
        i += 1
    if cur:
        out.append("".join(cur))
    return out


def read_dep_info(name: str):
    """{file, sha256, targets, paths, env} for one dependency file, or SetupError naming the file and line."""
    try:
        data = Path(name).read_bytes()
    except OSError as e:
        raise SetupError(f"{name}: the dependency file cannot be read ({e.strerror or e})")
    if not data:
        raise SetupError(f"{name}: the dependency file is empty")
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise SetupError(f"{name}: the dependency file is not UTF-8")
    targets, paths, env, empty = [], [], [], []
    for n, line in enumerate(text.split("\n"), 1):
        unknown = SetupError(f"{name}: line {n}: not a dependency-file line this reader knows")
        if line == "":
            continue
        if "\t" in line or "\r" in line:
            raise unknown
        if line.startswith(ENV_LINE):
            var = line[len(ENV_LINE):].split("=", 1)[0]
            if not var or " " in var:
                raise unknown
            env.append(var)
            continue
        if line.startswith("#") or line.endswith("\\"):   # another # line; a lone backslash continues a line
            raise unknown
        words = words_of(line)
        if not words or not words[0].endswith(":") or len(words[0]) < 2:
            raise unknown
        head = words[0][:-1]
        if len(words) == 1:
            empty.append((n, head))
        else:
            targets.append(head)
            paths += words[1:]
    if not targets:
        raise SetupError(f"{name}: the dependency file has no target line")
    named = set(paths)
    for n, p in empty:
        if p not in named:
            raise SetupError(f"{name}: line {n}: an empty rule for a path no target line of the file names")
    return {"file": name, "sha256": hashlib.sha256(data).hexdigest(), "targets": targets, "paths": paths, "env": env}


# -- paths

def resolve_text(path: str, build_root: str):
    """(the absolute path, a relative one taken against the build root, with `.` and `..` parts resolved as text;
    whether a `..` follows a symbolic link on the written path). Past a link, `..` climbs from the link's target, not
    from its directory, so the text resolution no longer names the file the compiler read."""
    full = path if path.startswith("/") else build_root + "/" + path
    parts, linked, crossed = [], [], False   # linked[i]: a symbolic link at or above parts[i]
    for seg in full.split("/"):
        if seg in ("", "."):
            continue
        if seg == "..":
            if parts:
                crossed = crossed or linked[-1]
                parts.pop()
                linked.pop()
            continue
        parts.append(seg)
        linked.append(bool(linked and linked[-1]) or os.path.islink("/" + "/".join(parts)))
    return "/" + "/".join(parts), crossed


def place(path: str, tree: Path, build_root: str):
    """("in", TREE-relative path) for a path the compiler read under TREE with no symbolic link on the way; else
    ("out", the path as written) for one outside TREE or one whose `..` follows a link, or ("link", TREE-relative
    path) for one with a link on the way."""
    (full, crossed), top = resolve_text(path, build_root), str(tree).rstrip("/")
    if crossed or not full.startswith(top + "/"):
        return "out", path
    rel = full[len(top) + 1:]
    try:
        tc.real_path_under(tree, rel)   # only its symbolic-link fault is left once the path is resolved under TREE
    except tc.SetupError:
        return "link", rel
    return "in", rel


# -- the comparison

def compare(tree: Path, build_root: str, dep_names, closures, reads):
    data, env_ok = reads
    deps = [read_dep_info(n) for n in dep_names]
    gate_files, gate_roots = gate_walk(tree, closures)
    inside, elsewhere, env = set(), set(), set()
    for d in deps:
        env.update(d["env"])
        for p in d["paths"]:
            kind, at = place(p, tree, build_root)
            (inside if kind == "in" else elsewhere).add(at)
    for r in sorted(gate_roots):
        if r not in inside:
            raise SetupError(f"the crate root {r} the gate read is named by no dependency file")
    refused = set()
    for rel in inside:
        if rel.endswith(".rs"):
            if rel not in gate_files:
                refused.add(("diff-unseen-source", rel))
        elif rel not in data:
            refused.add(("diff-unlisted-read", rel))
    for p in elsewhere:
        refused.add(("diff-outside-tree", p))
    for n in env - env_ok:
        refused.add(("diff-env", n))
    for rel in data_shape(tree, data):
        refused.add(("diff-data-shape", rel))
    return {
        "schema": REPORT_SCHEMA,
        "compiler_files": sorted(inside | elsewhere),
        "env": sorted(env),
        "gate_files": sorted(gate_files),
        "gate_only": sorted(f for f in gate_files if f.endswith(".rs") and f not in inside),
        "refused": [{"rule": r, "path": p} for r, p in sorted(refused, key=lambda x: (RULES.index(x[0]), x[1]))],
        "dep_info": [{"file": d["file"], "sha256": d["sha256"], "targets": d["targets"]} for d in deps],
    }


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="the closure comparison")
    ap.add_argument("--repo", required=True)
    ap.add_argument("--build-root", required=True)
    ap.add_argument("--dep-info", action="extend", nargs="+", default=[])
    ap.add_argument("--out", required=True)
    ap.add_argument("--closures", default=str(GATE / "ci" / "closure" / "CLOSURES.json"))
    ap.add_argument("--reads", default=str(GATE / "ci" / "closure" / "BUILD-READS.json"))
    a = ap.parse_args(argv)
    try:
        if not a.dep_info:
            raise SetupError("no --dep-info given: nothing to compare")
        reads = read_reads(Path(a.reads))
        closures = pc.read_closures(Path(a.closures))
        tree = Path(a.repo).resolve()
        if not tree.is_dir():
            raise SetupError(f"{a.repo}: the repository tree is not a directory")
        out = compare(tree, str(Path(a.build_root).resolve()), a.dep_info, closures, reads)
        Path(a.out).write_text(json.dumps(out, indent=1, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8")
    except (SetupError, pc.SetupError, tc.SetupError) as e:
        print(f"closure_diff: setup error: {e}")
        return 2
    except Exception as e:   # any other read fault is setup, never a refusal (exit 1)
        print(f"closure_diff: setup error: {type(e).__name__}: {e}")
        return 2
    print("closure_diff: %d compiler file(s), %d gate file(s), %d gate-only, %d env name(s), %d refused"
          % (len(out["compiler_files"]), len(out["gate_files"]), len(out["gate_only"]), len(out["env"]),
             len(out["refused"])))
    return 1 if out["refused"] else 0


if __name__ == "__main__":
    sys.exit(main())
