#!/usr/bin/env python3
"""P-TOOLCHAIN, the dependency closure: the Cargo workspace declares no dependency from outside the tree.

    python3 -I -B ci/tools/cargo_closure.py --root TREE [--out R.json]
    python3 -I -B ci/tools/cargo_closure.py --root GATE --meta ci/spec/cargo_closure/META.json

Reads, with tomllib and nothing else: TREE/Cargo.toml (the workspace manifest), the Cargo.toml of every workspace member
it names (workspace.members, a `*` segment expanded inside the tree, a `*` that is not a whole segment by itself
refused; the root manifest's own [package], if any, is a member too) and TREE/Cargo.lock, and walks the directories
under TREE for cargo configs. No cargo runs and nothing is fetched. Every path the tool takes from a manifest or reads
(each member line, each expansion of a member pattern, each manifest, the lock, each dependency `path` target) is folded
as text first, as cargo folds it, without the file system: the path text split on `/` alone (how cargo reads a path on
the Linux hosts the gate runs on), `.` segments dropped, each `..` folded against the segment before it. Every prefix of
a relative path as written must fold inside TREE, or to TREE itself. A prefix that folds above TREE makes the path
outside: the entry is refused as leaving the tree. An absolute path as written is outside. That rule is judged first, by
text alone, before any segment is tested: when one path has both a link at a prefix under TREE and a later prefix above
TREE, the prefix above TREE decides, the entry is refused as leaving the tree (exit 1) and the link is not tested. No
segment under TREE of the path as written (each prefix, every one of which folds inside TREE or to TREE by the rule
above) or of the folded path may be a symlink, each prefix tested without following; so the folded text path is the one
the tool reads, and the text reading and the file system's resolved reading are the same path. `..` between members
stays allowed by text when no segment is a symlink (from `a/Cargo.toml`, a path `../b` has the prefix `..`, which folds
to TREE itself), and a segment that does not exist before a `..` is not a symlink and folds by text. TREE itself is
resolved once; what lies above it is not judged. The closure holds, and the exit is 0, only when:

  - every dependency table of every manifest read is empty or names a workspace member by path inside the tree:
    dependencies, dev-dependencies, build-dependencies (and the dev_dependencies / build_dependencies spellings),
    the same three under every target.<cfg>, workspace.dependencies, every patch.<source> table and replace. An entry
    names a member when it is a table whose `path`, read as text (above), is a member's directory and whose other
    keys are only path, version, package, features, default-features, default_features, optional and public;
    `{workspace = true}` (with features / optional / default-features / public beside it) is allowed only when
    workspace.dependencies holds that name. A string entry is a registry dependency. A git, registry, registry-index,
    branch, tag or rev key, or any other key, is an offending entry.
  - Cargo.lock's top-level keys are only `version` and `package`; its packages are exactly the workspace members, by
    name and version, each once, with no `source` and no `checksum`, and every name in a package's `dependencies` is a
    member.
  - the top Cargo.toml's [workspace] table has no `exclude` key, whatever its value (an empty list, a list naming no
    member and a value that is not a list all read exit 1, the entry naming Cargo.toml and workspace.exclude). cargo
    keeps a directory that workspace.members names even when exclude names it too, so the member set is computed as if
    the key were absent: no directory leaves the member set through it.
  - no .cargo/config or .cargo/config.toml sits in any directory under TREE (cargo reads them from the directory a
    build starts in and from every directory above it; a [source] replacement, [patch] or `paths` there changes what
    resolves, out of the manifests' sight). The walk lists every directory under TREE without following a symlink and
    skips only the top-level `.git` (an exact comparison). Names are compared by one function: an entry name is
    decomposed with NFKD (the compatibility decomposition, so a full-width letter folds to its ASCII letter), upper-
    then lower-cased, and every character that is not an ASCII letter or digit is dropped. A directory or link whose
    compared name is `cargo` is a cargo config directory; inside such a directory, an entry whose compared name is
    `config` or `configtoml` is refused, whatever it is (file, directory or symlink); a link whose compared name is
    `cargo` is refused. A directory whose compared name is `cargo` is not refused by itself. So `.Cargo/config.toml`,
    `.cargo./config.toml`, `.cargo/config.toml ` (a trailing space), a zero-width character inside `config`, the dotless
    i in `config` and full-width letters in `.cargo` are all refused: a file system that folds case, drops a trailing
    dot or space or ignores a zero-width character opens them as cargo's config, and the gate judges names, never what
    the host's file system would open, so it gives the same answer on every host. The fail-closed side: a plain
    directory named `cargo` (no dot) that holds a file named `config` is refused too, though cargo never reads it.
    Not established: that no file-system alias the name does not show (a short 8.3 name, or an NTFS stream form such
    as `.cargo::$INDEX_ALLOCATION`) opens a cargo config. Work that would establish it: a host reading.

Not read: no target `path` ([lib], [[bin]], [[example]], [[test]], [[bench]]), no build script (package.build or a
build.rs), no `links` key and no package.workspace (for the kernel crate the closure gate's cargo arm refuses each,
ci/tools/premise_closure.py, cargo_check; for a second member no gate reads them), and no source file: a member's source
directory or file that is a symlink is not seen here. For the kernel crate the closure gate refuses a symlink on a path
it reads and the build tool refuses any symlink among a member's files; for a second member only the build tool does.

Exit 1 names every offending entry (the report's `offending`: [file, where, why], sorted). The report's `members` holds
each member as [name, directory under TREE], sorted, so a later pin of the member list has something to compare; no gate
compares it yet. Exit 2 on a setup error, nothing judged: a missing, unreadable, non-UTF-8 or malformed TOML input, a
manifest with no [workspace] table, a member directory with no Cargo.toml, a member name read twice, a member [package]
with no string name and version, a member pattern with a `?`, `[`, `]`, `{` or `}`, or with a `*` that is not a whole
segment by itself (`**`, `a*b`), a symlink at any segment under TREE of a path the tool reads (of a member line, a
member pattern's prefix or expansion, a dependency `path`, as written or folded; a manifest; the lock), or a directory
the config walk cannot read. Input channels: argv (--root, --out, --meta); the files named above; the config walk (the
entry names of every directory under TREE but the top-level .git, and whether each is a directory or a symlink, never a
file's contents); no environment variable is read and the working directory is not consulted (--root defaults to `.`).

--meta runs the tool over committed cases that prove it can fail: each case a small tree of its own under the gate root
whose files carry a `.txt` suffix (Cargo.toml.txt, kernel/Cargo.toml.txt, Cargo.lock.txt: data, never a manifest cargo
or the boundary guard reads; a parent step is written `{{up}}`, so no committed literal leaves the repository, and the
scratch tree's own absolute path is written `{{tree}}`), copied into a scratch directory with the suffix dropped,
`{{up}}` read as `..` and `{{tree}}` read as the absolute path of scratch/tree (resolved, as the tool resolves TREE),
both at case setup, so the committed text, and so the hash, does not change with the host; with the exit the tool must
give over it, what that exit must carry (an exit-1 row's `expect_offending`: the [file, where] pairs the report's
`offending` must hold, exactly, no more and no fewer, a pair listed as often as it occurs; an exit-2 row's
`expect_error`: a phrase its error must hold; a row of either exit without its field is a setup error) and the sha256 of
its files (sorted `sha256  path` lines, as vocab_agree pins its cases); a case whose files differ from its sha is a
setup error (exit 2). A git checkout holds no symlink a case can rely on, so a case row declares its links: `links`, a
list of [name, target] pairs, each made with os.symlink in the scratch tree after the files are written (a parent step
in a target written `{{up}}`, read as `..`, as in the files). A link name must be a plain path inside the tree and its
target, read as text from the link's directory, must fold inside the tree; a name or target that leaves it is a setup
error, unless the pair carries a third member "outside", when the target must fold inside the case's `beside` directory:
a row's `beside` names one top-level directory of the case whose files are written beside the tree (scratch/<beside>, a
sibling of scratch/tree) instead of inside it, so a case can name a directory outside the tree that still lies in its
scratch directory. A pair marked "outside" whose name's first segment is the row's `beside` directory names a link in
that directory (scratch/<name>), not in the tree; its target, read from the link's directory, must fold inside the
beside directory too. A name a checkout on some host cannot hold (a trailing dot) is declared the same way: a row's
`names` holds [case file, name made] pairs, the case file written at the declared tree path in place of its own. The
sha256 covers what a row declares: after the file lines come `beside DIR`, `link NAME -> TARGET` and `name FILE -> MADE`
lines, so a link target cannot change under an unchanged hash; a row that declares nothing hashes as its files alone.
The meta run exits 0 only when every case gives exactly its stated exit and what that exit must carry, 1 when any does
not. Stdlib only."""
import argparse
import hashlib
import json
import os
import shutil
import sys
import tempfile
import tomllib
import unicodedata
from pathlib import Path

DEP_TABLES = ("dependencies", "dev-dependencies", "dev_dependencies", "build-dependencies", "build_dependencies")
MEMBER_KEYS = {"path", "version", "package", "features", "default-features", "default_features", "optional", "public"}
INHERIT_KEYS = {"workspace", "features", "default-features", "default_features", "optional", "public"}
LOCK_KEYS = {"version", "package"}


class SetupError(Exception):
    pass


def read_toml(root: Path, p: Path) -> dict:
    name = p.relative_to(root).as_posix() if inside(root, p) else str(p)
    if p.is_symlink():
        raise SetupError(f"{name}: a symlink, not read")
    try:
        return tomllib.loads(p.read_bytes().decode("utf-8"))
    except FileNotFoundError:
        raise SetupError(f"{name}: missing")
    except (OSError, UnicodeDecodeError, tomllib.TOMLDecodeError) as e:
        raise SetupError(f"{name}: unreadable ({e})")


def inside(root: Path, p: Path) -> bool:
    try:
        p.relative_to(root)
        return True
    except ValueError:
        return False


def text_path_under(root: Path, written: str, base: list, what: str):
    """The path cargo reads for `written` (a path from a manifest, relative to the tree directory whose segments under
    root are `base`, or absolute): its segments folded as text (fold), never through the file system; None, outside,
    when the path is absolute as written or any prefix of it, from base down, folds above root (judged first, by text,
    before any prefix is tested). A symlink at any segment under the tree is then a SetupError: each prefix of the
    path as written, from base down, folds inside root or to root, and each one inside root is tested without following
    (os.path.islink). The folded path's own prefixes are among those (each is the fold of the written prefix that last
    appended its segment), so no segment of the normalised path is a symlink either; the path returned is that
    folded text, so the text reading and the resolved reading are one path. A segment that does not exist is not a
    symlink and folds by text, as cargo folds it. The segment walk follows tree_check's real_path_under."""
    if written.startswith("/"):
        return None
    top = list(root.parts[1:])
    full = top + base + written.split("/")
    prefixes = [fold("/".join(full[:i])) for i in range(len(top) + len(base) + 1, len(full) + 1)]
    if any(f is None or f[:len(top)] != top for f in prefixes):
        return None
    for f in prefixes:
        if len(f) > len(top) and os.path.islink("/" + "/".join(f)):
            raise SetupError(f"{what}: {'/'.join(f[len(top):])} is a symlink, not read")
    f = fold("/".join(full))
    return Path("/" + "/".join(f))


def expand(root: Path, m: str):
    """The written member paths a member line names: the line itself, or, for a line with a `*` segment, one path per
    entry of the directory the prefix before it names (every entry name), that prefix read as text (text_path_under);
    a prefix that leaves the tree yields the line itself, judged outside. A `*` that is not a whole segment by itself
    (`**`, `a*b`) is a SetupError."""
    paths = [[]]
    for seg in m.split("/"):
        if "*" in seg and seg != "*":
            raise SetupError(f"Cargo.toml: member pattern {m!r} has a `*` that is not a whole segment")
        if seg != "*":
            paths = [p + [seg] for p in paths]
            continue
        nxt = []
        for p in paths:
            d = text_path_under(root, "/".join(p) or ".", [], f"member pattern {m!r}")
            if d is None:
                return [m]
            try:
                names = sorted(e.name for e in os.scandir(d))
            except (FileNotFoundError, NotADirectoryError):
                names = []
            except OSError as e:
                raise SetupError(f"member pattern {m!r}: a directory the expansion cannot read ({e})")
            nxt += [p + [n] for n in names]
        paths = nxt
    return ["/".join(p) for p in paths]


def members_of(root: Path, ws: dict, top: dict):
    """{folded member dir: (rel, manifest dict)}: workspace.members (a `*` segment expanded inside the tree), plus the
    root package if the root manifest has one; every member path read as text (text_path_under)."""
    pats = ws.get("members", [])
    if not isinstance(pats, list) or not all(isinstance(m, str) for m in pats):
        raise SetupError("Cargo.toml: workspace.members is a list of strings")
    lines, out, outside = [], {}, []
    for m in pats:
        if any(c in m for c in "?[]{}"):
            raise SetupError(f"Cargo.toml: member pattern {m!r} uses a glob form this gate does not read")
        lines += expand(root, m) if "*" in m else [m]
    if isinstance(top.get("package"), dict):
        lines.insert(0, ".")
    for w in lines:
        d = text_path_under(root, w, [], f"member {w}")
        if d is None:
            outside.append(w)
            continue
        rel = d.relative_to(root).as_posix()
        man = top if d == root else read_toml(root, d / "Cargo.toml")
        out[d] = (rel, man)
    return out, outside


def compared(name: str) -> str:
    """An entry name as the config walk compares it: decomposed with NFKD (the compatibility decomposition, so a
    full-width letter folds to its ASCII letter), upper- then lower-cased (so U+0131, the dotless i, reads as i), and
    every character that is not an ASCII letter or digit dropped (a dot, a trailing dot or space, a zero-width
    character)."""
    s = unicodedata.normalize("NFKD", name).upper().lower()
    return "".join(c for c in s if c.isascii() and c.isalnum())


def config_walk(root: Path):
    """(cargo configs, directories visited) under root: every directory but the top-level .git, no symlink followed;
    the config names are compared by compared()."""
    found, todo, seen = [], [root], 0
    while todo:
        d = todo.pop()
        seen += 1
        try:
            entries = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError as e:
            raise SetupError(f"{d.relative_to(root).as_posix()}: a directory the config walk cannot read ({e})")
        for e in entries:
            rel = Path(e.path).relative_to(root).as_posix()
            if d == root and e.name == ".git":
                continue
            if compared(e.name) == "cargo" and e.is_symlink():
                found.append([rel, "config", "a symlink whose compared name is cargo"])
            elif d != root and compared(d.name) == "cargo" and compared(e.name) in ("config", "configtoml"):
                found.append([rel, "config", "a cargo config inside the tree"])
            if e.is_dir(follow_symlinks=False):
                todo.append(Path(e.path))
    return found, seen


def check_entry(root, members, file, where, name, spec, ws_deps, bad):
    if isinstance(spec, str):
        bad.append([file, where, f"{name}: a registry dependency ({spec!r})"])
        return
    if not isinstance(spec, dict):
        bad.append([file, where, f"{name}: an entry that is not a table"])
        return
    if spec.get("workspace") is True:
        extra = sorted(set(spec) - INHERIT_KEYS)
        if extra:
            bad.append([file, where, f"{name}: keys outside a member entry: {extra}"])
        if name not in ws_deps:
            bad.append([file, where, f"{name}: inherits from workspace.dependencies, which does not hold it"])
        return
    extra = sorted(set(spec) - MEMBER_KEYS)
    if extra:
        bad.append([file, where, f"{name}: keys outside a member entry: {extra}"])
    p = spec.get("path")
    if not isinstance(p, str):
        bad.append([file, where, f"{name}: no path (a registry dependency)"])
        return
    base = fold(file)[:-1]
    target = text_path_under(root, p, base, f"{file} {where}.{name}.path")
    if target is None:
        bad.append([file, where, f"{name}: path {p!r} leaves the tree"])
    elif target not in members:
        bad.append([file, where, f"{name}: path {p!r} is not a workspace member"])


def dep_tables(man: dict):
    """(where, table) for every dependency table of a manifest; a non-table where a table must be is yielded too."""
    for t in DEP_TABLES:
        if t in man:
            yield t, man[t]
    tgt = man.get("target", {})
    if isinstance(tgt, dict):
        for cfg, sub in tgt.items():
            for t in DEP_TABLES:
                if isinstance(sub, dict) and t in sub:
                    yield f"target.{cfg}.{t}", sub[t]
    else:
        yield "target", tgt
    ws = man.get("workspace")
    if isinstance(ws, dict) and "dependencies" in ws:
        yield "workspace.dependencies", ws["dependencies"]
    if "patch" in man:
        patch = man["patch"]
        if isinstance(patch, dict):
            for src, sub in patch.items():
                yield f"patch.{src}", sub
        else:
            yield "patch", patch
    if "replace" in man:
        yield "replace", man["replace"]


def run_tree(root: Path):
    """(exit, report) over one tree; any fault reading a malformed input is a setup error, never a verdict."""
    try:
        return judge_tree(root)
    except SetupError as e:
        return 2, {"error": str(e)}
    except (OSError, ValueError, TypeError, AttributeError, RecursionError) as e:
        return 2, {"error": f"{type(e).__name__}: {e}"}


def judge_tree(root: Path):
    try:
        root = root.resolve(strict=True)
        top = read_toml(root, root / "Cargo.toml")
        ws = top.get("workspace")
        if not isinstance(ws, dict):
            raise SetupError("Cargo.toml: no [workspace] table")
        members, outside = members_of(root, ws, top)
        names, dirs = {}, {}
        for d, (rel, man) in members.items():
            pkg = man.get("package")
            if not isinstance(pkg, dict) or not isinstance(pkg.get("name"), str) \
                    or not isinstance(pkg.get("version"), str):
                raise SetupError(f"{rel}/Cargo.toml: [package] has no string name and version")
            if pkg["name"] in names:
                raise SetupError(f"member name {pkg['name']!r} read twice")
            names[pkg["name"]] = pkg["version"]
            dirs[pkg["name"]] = rel
        lock = read_toml(root, root / "Cargo.lock")
        configs, walked = config_walk(root)
    except (SetupError, OSError) as e:
        return 2, {"error": str(e)}
    bad = [["Cargo.toml", "workspace.members", f"member {m!r} leaves the tree"] for m in outside]
    if "exclude" in ws:
        bad.append(["Cargo.toml", "workspace.exclude", f"an exclude key ({ws['exclude']!r}): cargo keeps a member that "
                    "workspace.members names, so the gate refuses the key whatever its value"])
    bad += configs
    ws_deps = ws.get("dependencies", {}) if isinstance(ws.get("dependencies", {}), dict) else {}
    for d, (rel, man) in sorted(members.items(), key=lambda kv: kv[1][0]):
        file = "Cargo.toml" if d == root else f"{rel}/Cargo.toml"
        for where, table in dep_tables(man):
            if not isinstance(table, dict):
                bad.append([file, where, "not a table"])
                continue
            for name, spec in table.items():
                check_entry(root, members, file, where, name, spec, ws_deps, bad)
    if root not in members:
        for where, table in dep_tables(top):
            if not isinstance(table, dict):
                bad.append(["Cargo.toml", where, "not a table"])
                continue
            for name, spec in table.items():
                check_entry(root, members, "Cargo.toml", where, name, spec, ws_deps, bad)
    for key in sorted(set(lock) - LOCK_KEYS):
        bad.append(["Cargo.lock", key, "a top-level key outside version and package"])
    pkgs = lock.get("package", [])
    if not isinstance(pkgs, list) or not all(isinstance(p, dict) for p in pkgs):
        bad.append(["Cargo.lock", "package", "not a list of tables"])
        pkgs = []
    seen = {}
    for p in pkgs:
        n, v = p.get("name"), p.get("version")
        where = f"package {n}"
        if n not in names:
            bad.append(["Cargo.lock", where, "not a workspace member"])
        elif v != names[n]:
            bad.append(["Cargo.lock", where, f"version {v!r} is not the member's {names[n]!r}"])
        seen[n] = seen.get(n, 0) + 1
        for k in ("source", "checksum"):
            if k in p:
                bad.append(["Cargo.lock", where, f"has a {k} ({p[k]!r})"])
        deps = p.get("dependencies", [])
        for dep in deps if isinstance(deps, list) else [deps]:
            dn = dep.split(" ")[0] if isinstance(dep, str) else dep
            if dn not in names:
                bad.append(["Cargo.lock", where, f"depends on {dep!r}, not a workspace member"])
    for n, c in seen.items():
        if c > 1 and n in names:
            bad.append(["Cargo.lock", f"package {n}", f"listed {c} times"])
    for n in sorted(set(names) - set(seen)):
        bad.append(["Cargo.lock", f"package {n}", "a workspace member the lock does not list"])
    bad = sorted({json.dumps(b): b for b in bad}.values(), key=json.dumps)
    report = {"members": [[n, dirs[n]] for n in sorted(names)], "lock_packages": sorted(seen), "walked_dirs": walked,
              "offending": bad}
    return (1 if bad else 0), report


def fold(rel: str):
    """A relative path's segments folded as text, the file system never consulted: empty and `.` segments dropped,
    each `..` folded against the segment before it; None when a `..` rises above the start."""
    out = []
    for part in rel.split("/"):
        if part in ("", "."):
            continue
        if part == "..":
            if not out:
                return None
            out.pop()
        else:
            out.append(part)
    return out


def plain(rel) -> bool:
    """A relative path with no empty, `.` or `..` segment."""
    return isinstance(rel, str) and not rel.startswith("/") and fold(rel) == rel.split("/")


def case_decls(c: dict):
    """The declared parts of a case row, as hash lines: `beside DIR`, `link NAME -> TARGET` (` outside` appended
    when the row says the target is outside the tree on purpose) and `name FILE -> MADE`. A row with none yields
    none."""
    lines = []
    names = c.get("names", [])
    if not isinstance(names, list) or not all(isinstance(n, list) and len(n) == 2 and plain(n[0]) and plain(n[1])
                                               and n[0].endswith(".txt") for n in names):
        raise SetupError(f"case {c.get('id')!r}: names is a list of [case file, name made] pairs of plain paths")
    lines += [f"name {n[0]} -> {n[1]}" for n in names]
    if "beside" in c:
        b = c["beside"]
        if not isinstance(b, str) or fold(b) != [b]:
            raise SetupError(f"case {c.get('id')!r}: beside is one plain directory name")
        lines.append(f"beside {b}")
    links = c.get("links", [])
    if not isinstance(links, list):
        raise SetupError(f"case {c.get('id')!r}: links is a list")
    for ln in links:
        if not (isinstance(ln, list) and len(ln) in (2, 3) and all(isinstance(x, str) for x in ln)
                and (len(ln) == 2 or ln[2] == "outside")):
            raise SetupError(f"case {c.get('id')!r}: a link is [name, target] or [name, target, \"outside\"]")
        lines.append(f"link {ln[0]} -> {ln[1]}" + (" outside" if len(ln) == 3 else ""))
    return sorted(lines)


def files_sha(d: Path, c=None) -> str:
    """sha256 of the sorted `sha256  path` lines of a case's files, then its declared lines (case_decls); a case that
    declares nothing hashes as its files alone."""
    lines = sorted("%s  %s" % (hashlib.sha256(p.read_bytes()).hexdigest(), p.relative_to(d).as_posix())
                   for p in d.rglob("*") if p.is_file()) + case_decls(c or {})
    return hashlib.sha256(("\n".join(lines) + "\n").encode()).hexdigest()


def make_links(scratch: Path, c: dict):
    """Each declared link made in the scratch tree after the files are written: its name must fold (as text) to a
    path inside the tree, and its target, read from the link's directory, to a path inside the tree, or, for a link
    marked outside, inside the case's beside directory (scratch/<beside>, made beside scratch/tree). A link marked
    outside whose name's first segment is the beside directory is made there (scratch/<name>), not in the tree."""
    for ln in c.get("links", []):
        name, target = ln[0], ln[1].replace("{{up}}", "..")
        nf = fold(name)
        if name.startswith("/") or not nf or nf != name.split("/"):
            raise SetupError(f"link {name!r}: a name that is not a plain path inside the tree")
        if target.startswith("/"):
            raise SetupError(f"link {name!r}: an absolute target")
        in_beside = len(ln) == 3 and "beside" in c and len(nf) > 1 and nf[0] == c["beside"]
        tf = fold("/".join(([] if in_beside else ["tree"]) + nf[:-1] + [target]))
        inside_tree = tf is not None and tf[:1] == ["tree"] and len(tf) > 1
        beside = tf is not None and len(ln) == 3 and "beside" in c and tf[:1] == [c["beside"]]
        if not (beside if len(ln) == 3 else inside_tree):
            raise SetupError(f"link {name!r}: target {target!r} leaves the "
                             + ("beside directory" if len(ln) == 3 else "scratch tree"))
        dest = scratch.joinpath(*nf) if in_beside else scratch.joinpath("tree", *nf)
        dest.parent.mkdir(parents=True, exist_ok=True)
        os.symlink(target, dest)


def run_case(d: Path, c=None):
    """run_tree over a scratch copy of a case, each `<name>.txt` written as `<name>` with `{{up}}` read as `..` and
    `{{tree}}` as the resolved absolute path of scratch/tree (a case file without the suffix is a setup error) under
    scratch/tree, or under scratch/<beside> for a file in the case's beside directory, or at the name a row's `names`
    pair declares for it (a name a checkout cannot hold); then its declared links are made (make_links)."""
    c = c or {}
    made = {n[0]: n[1] for n in c.get("names", [])}
    scratch = Path(tempfile.mkdtemp(prefix="cargo-closure-case-"))
    try:
        tree = scratch / "tree"
        tree.mkdir()
        abs_tree = str(tree.resolve()).encode()
        for p in sorted(d.rglob("*")):
            if p.is_file():
                rel = p.relative_to(d).as_posix()
                if not rel.endswith(".txt"):
                    return 2, {"error": f"case file {rel} has no .txt suffix"}
                top = rel.split("/")[0]
                dest = scratch / rel[:-4] if "beside" in c and top == c["beside"] else tree / rel[:-4]
                if rel in made:
                    dest = tree / made.pop(rel)
                dest.parent.mkdir(parents=True, exist_ok=True)
                text = p.read_bytes().replace(b"{{up}}", b"..").replace(b"{{tree}}", abs_tree)
                dest.write_bytes(text)
        if made:
            return 2, {"error": f"case setup: a declared name for no case file: {sorted(made)}"}
        try:
            make_links(scratch, c)
        except (SetupError, OSError) as e:
            return 2, {"error": f"case setup: {e}"}
        return run_tree(tree)
    finally:
        shutil.rmtree(scratch, ignore_errors=True)


def run_meta(root: Path, meta_path: Path):
    try:
        cases = json.loads(meta_path.read_text(encoding="utf-8")).get("cases")
        if not isinstance(cases, list) or not cases:
            raise SetupError("the meta file has no cases")
        for c in cases:
            d = root / c["dir"]
            if Path(c["dir"]).is_absolute() or ".." in Path(c["dir"]).parts or not d.is_dir():
                raise SetupError(f"case {c.get('id')!r}: no directory {c['dir']!r} inside the root")
            if files_sha(d, c) != c["files_sha256"]:
                raise SetupError(f"case {c['id']!r}: its files differ from the pinned sha256")
            if not isinstance(c["expect_exit"], int):
                raise SetupError(f"case {c['id']!r}: expect_exit is an integer")
            pairs, phrase = c.get("expect_offending"), c.get("expect_error")
            if c["expect_exit"] == 1 and not (isinstance(pairs, list) and pairs and all(
                    isinstance(q, list) and len(q) == 2 and all(isinstance(x, str) for x in q) for q in pairs)):
                raise SetupError(f"case {c['id']!r}: an exit-1 case names its [file, where] pairs (expect_offending)")
            if c["expect_exit"] == 2 and not (isinstance(phrase, str) and phrase):
                raise SetupError(f"case {c['id']!r}: an exit-2 case names a phrase its error holds (expect_error)")
            if (c["expect_exit"] != 1 and "expect_offending" in c) or (c["expect_exit"] != 2 and "expect_error" in c):
                raise SetupError(f"case {c['id']!r}: expect_offending belongs to exit 1, expect_error to exit 2")
    except (OSError, ValueError, KeyError, TypeError, AttributeError, SetupError) as e:
        print(f"cargo_closure --meta: setup error: {e}")
        return 2
    wrong = 0
    for c in cases:
        got, rep = run_case(root / c["dir"], c)
        pairs = sorted(b[:2] for b in rep.get("offending", []))
        good = got == c["expect_exit"] and (got != 1 or pairs == sorted(c["expect_offending"])) \
            and (got != 2 or c["expect_error"] in rep.get("error", ""))
        wrong += not good
        why = rep.get("error") or "; ".join(" ".join(b) for b in rep.get("offending", []))
        miss = "" if good or got != c["expect_exit"] else (
            f", pairs {pairs} where {sorted(c['expect_offending'])} were stated" if got == 1
            else f", an error without the phrase {c['expect_error']!r}")
        print(("META-OK " if good else "META-WRONG ") + f"{c['id']}: exit {got}, expected {c['expect_exit']}{miss}"
              + (f" ({why})" if why else ""))
    print(f"cargo_closure --meta: {len(cases)} cases, {len(cases) - wrong} as stated, {wrong} not")
    return 1 if wrong else 0


def main(argv=None):
    ap = argparse.ArgumentParser(description="cargo-closure: the Cargo workspace declares no dependency from outside")
    ap.add_argument("--root", default=".")
    ap.add_argument("--meta")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    if a.meta:
        return run_meta(Path(a.root), Path(a.meta))
    rc, report = run_tree(Path(a.root))
    for b in report.get("offending", []):
        print("OFFENDING " + " | ".join(b))
    if rc == 2:
        print(f"cargo_closure: setup error: {report['error']}")
    else:
        print(f"cargo_closure: {len(report['members'])} members, {len(report['lock_packages'])} lock packages, "
              f"{report['walked_dirs']} directories walked, {len(report['offending'])} offending")
    if a.out:
        Path(a.out).write_text(json.dumps({"exit": rc, **report}, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    return rc


if __name__ == "__main__":
    sys.exit(main())
