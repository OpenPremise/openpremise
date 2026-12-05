#!/usr/bin/env python3
"""Publish the open tree carrying admitted public contributions, hold before push, and carry them back.

    python3.14 -I -B ci/tools/publish_carry.py publish --repo DIR --private-commit SHA40 --public-tip SHA40
        --list FILE --list-sha256 HEX64 --writer FILE --date SECONDS --report FILE
    python3.14 -I -B ci/tools/publish_carry.py hold --repo DIR --publish-commit SHA40 --public-tip SHA40
        --private-commit SHA40 --list FILE --list-sha256 HEX64 --writer FILE --report FILE
    python3.14 -I -B ci/tools/publish_carry.py carry --repo DIR --private-commit SHA40 --public-tip SHA40
        --writer FILE --date SECONDS --report FILE

Fixed first line of every publish commit message:
    Publish open tree

What it does.
  publish  Walks --public-tip along its first-parent line back to the root commit (the cut) every time, keeping no
           state between runs, and holds every commit to one of three kinds: THE CUT (no parent); A PUBLISH (one
           parent, message equal byte for byte to the program's fixed form beginning with the fixed first line above
           and naming the exact count of folders under `contributed/`, author and committer equal to the writer line
           with +0000 dates, no commit header beyond tree, parent, author and committer, and tree under `contributed/`
           equal to its parent's by object id or absent in both); or A LANDING (one parent, not bearing the fixed first
           line, and every top-level entry outside `contributed/` equal byte for byte to its parent's, with any
           `contributed/` entry a valid non-empty tree of folder trees whose entries at every depth are regular files
           or non-empty folders, refusing symlinks and gitlinks). Any merge commit (two or more parents), commit of
           none of the three kinds, or commit bearing the fixed first line that fails another publish test is refused
           by its id, first met first named on the tip-to-root walk, and nothing is written. The last publish is the
           nearest cut or publish on that line; an end-tree equality comparison outside `contributed/` against the last
           publish runs as a second line.
           Once the walk finds the public line's root commit, `publish` refuses (`histories-not-disjoint`, writing
           nothing) where that root is an ancestor of, or is, --private-commit, by one local read-only `git merge-base
           --is-ancestor` call (any other outcome than yes or no exits 2).
           Where the walk and disjoint-history rule hold, `publish` builds the publish tree as --private-commit's tree
           less the cut list (in open_cut.py's list form and sha256) with `contributed/` taken whole from --public-tip
           by its exact tree object id. It refuses where the private tree less the list holds any entry under
           `contributed/` that --public-tip does not hold as the same object; after an undoing landing on the public
           line, a private tree that still holds the removed folder is refused in both the JSON report and standard
           error naming both the folder id and the undoing landing commit (removing that folder from the private tree
           is a separate private-side change outside this program). Its single parent is --public-tip; its author and
           committer are the writer line; its date is --date in +0000 (never the clock); its message is the fixed first
           line, a blank line, and `Carried contribution folders: <N>`, with no id, path or name from the private
           history. Its raw commit object begins with the `tree` line followed by the `parent` line, holds exactly two
           40-hex runs (its tree and its parent), holds no byte of --private-commit anywhere in the raw commit object
           (refusing where --private-commit equals the tree or parent id), and holds no byte of --list-sha256 or the
           clone's absolute path. The JSON report is a private-side file that may name --private-commit and is never
           published; it holds `refused`, `cut_commit` and `cut_tree` in open_cut.py's shape so
           ci/tools/open_cut_scan.py reads it unchanged, together with the walk counts, last publish and carried ids.
           open_cut_scan.py reads the whole publish tree, carried entries included (reporting without refusal for
           carried entries is not built here; a find inside a carried entry stops that publish for review by the
           owner).

  hold     Reads --publish-commit and --public-tip as they stand now and exits 0 only where --publish-commit's sole
           parent is --public-tip and every publish rule (the walk back to the root, the disjoint-history rule, the
           re-derived publish tree, the fixed message and writer, canonical tree-then-parent header order, and the
           two-id whole-object rule) holds again. It writes no git object, prints `HOLD <publish_commit> <public_tip>`
           on success, and writes its JSON report; otherwise it refuses (exit 1) and states that the publish commit
           must be made again from the new tip. Nothing is ever forced; this program has no option that could force a
           ref or push.

  carry    Walks --public-tip and enforces the disjoint-history rule as `publish` does, then writes one commit on
           --private-commit that adds each `contributed/<id>/` folder --public-tip holds and --private-commit lacks,
           by its exact public tree object id, leaving every other entry of --private-commit untouched. It refuses
           where --private-commit holds a contribution id with other bytes, or where there is nothing new to carry.
           Its message is a fixed form naming for each carried id the public landing commit that introduced the current
           folder onto the public line (where a folder was undone and later added again with the same bytes, the later
           re-adding landing commit).

What it does not do.
  The program fetches nothing, pushes nothing, and makes or moves no ref, tag or branch; it reads objects of one clone
  that already holds them, writes commit and tree objects there for `publish` and `carry` (writing no git object for
  `hold`), prints the new commit's id (or `HOLD <publish_commit> <public_tip>` for `hold`) and writes a JSON report.
  The push to the public main is the owner's own hand and is no part of this program; so is every forge setting.
  It runs git with system and user configuration shut out, no replace objects and every transport protocol barred, and
  imports only the Python standard library.

Exits.
  0: the command succeeded and wrote its report (and commit object for `publish` or `carry`).
  1: a rule refused; no git object was written; the report lists every refusal found.
  2: the command line is not of its form, an input or clone cannot be read (including shallow, partial or alternate
     object stores), git fails, the report cannot be written, or another fault arises; no report is written unless the
     fault occurs after writing the report.

Not established by this program:
  - That the forge ruleset lets only the publisher and the merging identity reach the public main, with no force: the
    ruleset is the owner's, and the walk's three kinds rest on it.
  - That any run was made against the real public repository or a staging copy of it: all rows run on scratch
    repositories created locally with no network, no staging copy and no key.
  - That public contribution entry is open: the three entry workflows stand closed under ci/workflows-closed/, and a
    landing commit in a row is a scratch commit of the closed form made by the row.
  - How a carry commit lands on the private main: that belongs to the owner's landing tool and is no part of this
    program.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import unicodedata
from pathlib import Path

SCHEMA = "assure-core.publish-carry/v1"
PUBLISH_FIRST_LINE = "Publish open tree"
PUBLISH_FIRST_LINE_BYTES = PUBLISH_FIRST_LINE.encode("ascii")
CARRY_FIRST_LINE = "Carry admitted contributions from public main"
EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"

COMMANDS = {
    "publish": ("--repo", "--private-commit", "--public-tip", "--list", "--list-sha256",
                "--writer", "--date", "--report"),
    "hold": ("--repo", "--publish-commit", "--public-tip", "--private-commit", "--list",
             "--list-sha256", "--writer", "--report"),
    "carry": ("--repo", "--private-commit", "--public-tip", "--writer", "--date", "--report"),
}

HEX40 = re.compile(r"[0-9a-f]{40}")
HEX64 = re.compile(r"[0-9a-f]{64}")
DATE_FORM = re.compile(r"0|[1-9][0-9]{0,10}")
FORMS = {
    "--private-commit": HEX40,
    "--public-tip": HEX40,
    "--publish-commit": HEX40,
    "--list-sha256": HEX64,
    "--date": DATE_FORM,
}
WRITER = re.compile(r"[^<>\n\x00 \t](?:[^<>\n\x00]*[^<>\n\x00 \t])? <[^<> \t\n\x00]+>\n")
KEPT_MODES = (b"100644", b"100755")
RAW_TREE_MODES = frozenset((b"40000", b"100644", b"100755", b"120000", b"160000"))
IDENT_LINE = re.compile(rb"^(.+) (-?[0-9]+) ([+-][0-9]{4})$")
BOUNDED_HEX40 = re.compile(rb"(?<![0-9A-Fa-f])[0-9A-Fa-f]{40}(?![0-9A-Fa-f])")
BOUNDED_HEX64 = re.compile(rb"(?<![0-9A-Fa-f])[0-9A-Fa-f]{64}(?![0-9A-Fa-f])")

LIST_RULES_ORDER = (
    "list-digest",
    "list-form",
    "list-names-nothing",
    "list-entry-under-entry",
    "kept-mode",
    "kept-case-twice",
    "kept-empty",
    "commit-absent",
    "path-not-utf8",
)


class Stop(Exception):
    """Exit 2: argument, input, clone or git fault; no report written."""


def show(text, limit=64) -> str:
    data = text.encode("utf-8", "surrogateescape") if isinstance(text, str) else text
    out = "".join(chr(b) if 0x20 <= b < 0x7f and b != 0x5c else "\\x%02x" % b for b in data)
    return out if limit is None or len(out) <= limit else out[:limit - 3] + "..."


def as_text(path: bytes) -> str:
    try:
        return path.decode("utf-8")
    except UnicodeDecodeError:
        return show(path, None)


def parse_args(argv: list) -> tuple:
    if not argv or argv[0] not in COMMANDS:
        raise Stop("first argument must be publish, hold or carry")
    cmd = argv[0]
    expected = COMMANDS[cmd]
    opts = {}
    i = 1
    while i < len(argv):
        name = argv[i]
        if name not in expected:
            raise Stop("unknown argument %s" % show(name))
        if name in opts:
            raise Stop("%s is given twice" % name)
        if i + 1 >= len(argv):
            raise Stop("%s has no value" % name)
        value = argv[i + 1]
        form = FORMS.get(name)
        if (form is not None and not form.fullmatch(value)) or value == "":
            raise Stop("%s is not of its form" % name)
        opts[name] = value
        i += 2
    for name in expected:
        if name not in opts:
            raise Stop("%s is missing" % name)
    return cmd, opts


def read_file(name: str, path: str) -> bytes:
    try:
        with open(path, "rb") as f:
            return f.read()
    except OSError:
        raise Stop("%s cannot be read" % name)


def writer_line(data: bytes) -> bytes:
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise Stop("--writer is not of its form")
    if not WRITER.fullmatch(text):
        raise Stop("--writer is not of its form")
    return data[:-1]


class Git:
    """git run on one clone with system/user config shut out, no replace objects and every transport barred."""

    def __init__(self, repo: str, home: str):
        self.repo = repo
        self.env = {
            "PATH": os.environ.get("PATH", "/usr/bin:/bin"),
            "HOME": home,
            "XDG_CONFIG_HOME": home,
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_ATTR_NOSYSTEM": "1",
            "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_TERMINAL_PROMPT": "0",
            "GIT_NO_LAZY_FETCH": "1",
            "GIT_PROTOCOL_FROM_USER": "0",
            "GIT_ALLOW_PROTOCOL": "",
            "LC_ALL": "C",
            "GIT_CEILING_DIRECTORIES": os.path.dirname(os.path.realpath(repo)),
        }

    def run(self, args: list, data: bytes = b"", check: bool = True) -> subprocess.CompletedProcess:
        cmd = ["git", "-c", "protocol.allow=never", "-c", "core.fsmonitor=false", "-C", self.repo, *args]
        try:
            p = subprocess.run(cmd, input=data, capture_output=True, env=self.env)
        except OSError:
            raise Stop("git cannot be started")
        if check and p.returncode != 0:
            raise Stop("git %s failed (exit %d)" % (args[0], p.returncode))
        return p


def hold_clone(git: Git):
    p = git.run(["rev-parse", "--absolute-git-dir"], check=False)
    if p.returncode != 0:
        raise Stop("--repo is not a git clone")
    gitdir = Path(os.fsdecode(p.stdout.rstrip(b"\n")))
    pc = git.run(["rev-parse", "--path-format=absolute", "--git-common-dir"], check=False)
    out = pc.stdout.rstrip(b"\n")
    if pc.returncode == 0 and out and b"\n" not in out:
        common = Path(os.fsdecode(out))
    elif (gitdir / "commondir").exists():
        raise Stop("--repo is a linked work tree whose common folder cannot be told")
    else:
        common = gitdir
    for d in dict.fromkeys((gitdir, common)):
        alt = d / "objects" / "info" / "alternates"
        if alt.exists() and alt.read_bytes().strip():
            raise Stop("--repo has an alternate object store")
    shallow = git.run(["rev-parse", "--is-shallow-repository"]).stdout.strip()
    if shallow != b"false" or (gitdir / "shallow").exists() or (common / "shallow").exists():
        raise Stop("--repo is a shallow clone")
    keys = git.run(
        ["config", "--get-regexp", r"^(extensions\.partialclone|remote\..*\.(promisor|partialclonefilter))$"],
        check=False,
    ).stdout
    filtered = False
    for line in keys.split(b"\n"):
        key, sp, value = line.partition(b" ")
        if key and (
            not key.endswith(b".promisor")
            or not (sp and value.strip().lower() in (b"", b"false", b"no", b"off", b"0"))
        ):
            filtered = True
    pack = common / "objects" / "pack"
    if filtered or (pack.is_dir() and any(n.endswith(".promisor") for n in os.listdir(pack))):
        raise Stop("--repo is a partial clone")


def object_type(git: Git, oid: str) -> str:
    p = git.run(["cat-file", "-t", oid], check=False)
    return p.stdout.strip().decode("ascii", "replace") if p.returncode == 0 else ""


def is_commit(git: Git, oid: str) -> bool:
    return object_type(git, oid) == "commit"


def read_object(git: Git, oid: str, expect_type: str) -> bytes:
    if object_type(git, oid) != expect_type:
        raise Stop("object %s is not of type %s" % (oid, expect_type))
    return git.run(["cat-file", expect_type, oid]).stdout


def parse_commit_raw(raw: bytes) -> dict | None:
    """Strictly parse raw git commit bytes into tree, parents, author, committer, extra_headers, message."""
    sep = raw.find(b"\n\n")
    if sep == -1:
        return None
    header_bytes = raw[:sep]
    message = raw[sep + 2:]
    lines = header_bytes.split(b"\n")
    trees = []
    parents = []
    authors = []
    committers = []
    extra = []
    cur_key = None
    for line in lines:
        if line.startswith(b" "):
            if cur_key in (None, b"tree", b"parent", b"author", b"committer"):
                return None
            continue
        key, sp, val = line.partition(b" ")
        if not sp or not key:
            return None
        cur_key = key
        if key == b"tree":
            if not re.fullmatch(rb"[0-9a-f]{40}", val):
                return None
            trees.append(val.decode("ascii"))
        elif key == b"parent":
            if not re.fullmatch(rb"[0-9a-f]{40}", val):
                return None
            parents.append(val.decode("ascii"))
        elif key == b"author":
            m = IDENT_LINE.fullmatch(val)
            if not m:
                return None
            authors.append((m.group(1), m.group(2), m.group(3)))
        elif key == b"committer":
            m = IDENT_LINE.fullmatch(val)
            if not m:
                return None
            committers.append((m.group(1), m.group(2), m.group(3)))
        else:
            extra.append(key)
    if len(trees) != 1 or len(authors) != 1 or len(committers) != 1:
        return None
    return {
        "tree": trees[0],
        "parents": parents,
        "author": authors[0],
        "committer": committers[0],
        "extra_headers": extra,
        "message": message,
        "first_line": message.split(b"\n", 1)[0],
        "raw": raw,
    }


def git_tree_sort_key(mode: bytes, name: bytes) -> bytes:
    return name + b"/" if mode == b"40000" else name


def parse_raw_tree(git: Git, tree_oid: str) -> list | None:
    """Parse raw git tree bytes strictly: returns [(mode, name, oid_hex), ...] or None if malformed."""
    if object_type(git, tree_oid) != "tree":
        return None
    raw = git.run(["cat-file", "tree", tree_oid]).stdout
    entries = []
    seen_names = set()
    prev_key = None
    pos = 0
    n = len(raw)
    while pos < n:
        sp = raw.find(b" ", pos)
        if sp == -1:
            return None
        mode = raw[pos:sp]
        if mode not in RAW_TREE_MODES:
            return None
        nul = raw.find(b"\x00", sp + 1)
        if nul == -1 or nul + 21 > n:
            return None
        name = raw[sp + 1:nul]
        if not name or name in (b".", b"..") or b"/" in name or b"\x00" in name or name.lower() == b".git":
            return None
        if name in seen_names:
            return None
        seen_names.add(name)
        key = git_tree_sort_key(mode, name)
        if prev_key is not None and key <= prev_key:
            return None
        prev_key = key
        oid_hex = raw[nul + 1:nul + 21].hex()
        entries.append((mode, name, oid_hex))
        pos = nul + 21
    return entries


def compute_tree_sha1(entries: list) -> str:
    """Compute a git tree object id in memory without writing to the store.
    entries: [(mode_bytes, name_bytes, oid_hex), ...]
    """
    norm = []
    for mode, name, oid_hex in entries:
        m = mode.lstrip(b"0") or b"0"
        norm.append((git_tree_sort_key(m, name), m, name, bytes.fromhex(oid_hex)))
    norm.sort(key=lambda x: x[0])
    body = b"".join(m + b" " + name + b"\x00" + raw_oid for _, m, name, raw_oid in norm)
    header = b"tree " + str(len(body)).encode("ascii") + b"\x00"
    return hashlib.sha1(header + body).hexdigest()


def compute_nested_tree_sha1(leaves: list, extra_top: list = ()) -> str:
    """Compute root tree SHA-1 for leaves [(mode, kind, oid_hex, path_bytes)] plus extra_top [(mode, name, oid_hex)]."""
    root = {}
    for mode, _kind, oid_hex, path in leaves:
        node = root
        parts = path.split(b"/")
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        node[parts[-1]] = (mode, oid_hex)

    def hash_node(node: dict, top: bool = False) -> str:
        ents = []
        for name, val in node.items():
            if isinstance(val, dict):
                ents.append((b"40000", name, hash_node(val, False)))
            else:
                mode, oid_hex = val
                ents.append((mode, name, oid_hex))
        if top:
            for mode, name, oid_hex in extra_top:
                ents.append((mode, name, oid_hex))
        return compute_tree_sha1(ents)

    return hash_node(root, True)


def write_trees(git: Git, leaves: list, extra_top: list = ()) -> str:
    """Write trees bottom up via git mktree -z, plugging in extra_top [(mode, kind, oid_hex, name)] at the root."""
    root = {}
    for mode, kind, oid, path in leaves:
        node = root
        parts = path.split(b"/")
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        node[parts[-1]] = (mode, kind, oid)

    def write(node: dict, top: bool = False) -> str:
        lines = []
        for name, val in node.items():
            if isinstance(val, dict):
                lines.append(b"040000 tree " + write(val, False).encode("ascii") + b"\t" + name)
            else:
                mode, kind, oid = val
                lines.append(mode + b" " + kind.encode("ascii") + b" " + oid.encode("ascii") + b"\t" + name)
        if top:
            for mode, kind, oid, name in extra_top:
                lines.append(mode + b" " + kind.encode("ascii") + b" " + oid.encode("ascii") + b"\t" + name)
        return git.run(["mktree", "-z"], b"".join(x + b"\0" for x in lines)).stdout.decode("ascii").strip()

    return write(root, True)


def read_tree_recursive(git: Git, tree_oid: str) -> list:
    """Every entry of tree_oid, folders among them: (mode, kind, oid, path)."""
    out = git.run(["ls-tree", "-r", "-t", "-z", "--full-tree", tree_oid]).stdout
    entries = []
    seen = set()
    for rec in out.split(b"\0"):
        if rec:
            meta, path = rec.split(b"\t", 1)
            mode, kind, oid = meta.split(b" ")
            if path in seen:
                raise Stop("the commit tree names one path twice")
            seen.add(path)
            entries.append((mode, kind.decode("ascii"), oid.decode("ascii"), path))
    return entries


def entry_form(line: bytes) -> bool:
    if b"\0" in line or b"\r" in line:
        return False
    try:
        line.decode("utf-8")
    except UnicodeDecodeError:
        return False
    body = line[:-1] if line.endswith(b"/") else line
    return all(part not in (b"", b".", b"..") for part in body.split(b"/"))


def read_list(data: bytes, refuse) -> tuple:
    lines = data.split(b"\n")
    last = lines.pop()
    if last:
        lines.append(last)
        refuse("list-form", str(len(lines)))
    entries, prev = [], None
    for n, line in enumerate(lines, 1):
        if not entry_form(line):
            refuse("list-form", str(n))
            continue
        if prev is not None and line <= prev:
            refuse("list-form", str(n))
        prev = line
        entries.append(line)
    return entries, len(lines)


def fold(path: bytes) -> str:
    return unicodedata.normalize("NFC", unicodedata.normalize("NFC", path.decode("utf-8")).casefold())


def validate_subdir_regular_only(git: Git, tree_oid: str, memo: dict) -> bool:
    """PC13: recursively validate every entry inside contributed/<id>/ is a regular file or non-empty folder."""
    if tree_oid in memo:
        return memo[tree_oid]
    if tree_oid == EMPTY_TREE:
        memo[tree_oid] = False
        return False
    ents = parse_raw_tree(git, tree_oid)
    if not ents:
        memo[tree_oid] = False
        return False
    for mode, _name, oid in ents:
        if mode == b"40000":
            if not validate_subdir_regular_only(git, oid, memo):
                memo[tree_oid] = False
                return False
        elif mode in KEPT_MODES:
            if object_type(git, oid) != "blob":
                memo[tree_oid] = False
                return False
        else:
            memo[tree_oid] = False
            return False
    memo[tree_oid] = True
    return True


def validate_contributed_tree(git: Git, contrib_oid: str, sub_memo: dict | None = None) -> dict | None:
    """Validate contributed/ raw tree and every entry beneath each <id>/ folder. Returns {name_bytes: oid_hex} or None."""
    if contrib_oid == EMPTY_TREE:
        return None
    ents = parse_raw_tree(git, contrib_oid)
    if not ents:
        return None
    memo = sub_memo if sub_memo is not None else {}
    out = {}
    for mode, name, oid in ents:
        if mode != b"40000" or not validate_subdir_regular_only(git, oid, memo):
            return None
        out[name] = oid
    return out


def split_top_entries(entries: list) -> tuple:
    """Return (outside_entries, contrib_entry_or_none)."""
    outside = []
    contrib = None
    for ent in entries:
        if ent[1] == b"contributed":
            contrib = ent
        else:
            outside.append(ent)
    return outside, contrib


def walk_public(git: Git, public_tip: str, writer: bytes) -> dict:
    """PC3 walk along public_tip's first-parent line back to the root commit (the cut).

    Refusals are recorded in walk order (first met first named, walking tip to root).
    """
    refusals = []
    chain = []  # list of dicts: {id, kind, tree, contrib_entry, contrib_map, outside}
    visited = set()
    counts = {"cut": 0, "publish": 0, "landing": 0}
    last_publish = None
    last_publish_outside = None
    root_commit = None

    if not is_commit(git, public_tip):
        return {
            "refusals": [{"rule": "public-tip-absent", "path": public_tip}],
            "counts": counts,
            "commits": 0,
            "root_commit": None,
            "last_publish": None,
            "tip_tree": None,
            "tip_contrib_entry": None,
            "tip_contrib_map": {},
            "undo_map": {},
            "intro_map": {},
        }

    # Cache parsed commits and top-level trees during the walk.
    commit_cache = {}
    top_cache = {}
    contrib_cache = {}
    sub_memo = {}

    def get_commit(cid: str):
        if cid not in commit_cache:
            if not is_commit(git, cid):
                commit_cache[cid] = None
            else:
                commit_cache[cid] = parse_commit_raw(read_object(git, cid, "commit"))
        return commit_cache[cid]

    def get_top(tree_oid: str):
        if tree_oid not in top_cache:
            top_cache[tree_oid] = parse_raw_tree(git, tree_oid)
        return top_cache[tree_oid]

    def get_contrib_map(contrib_entry):
        if contrib_entry is None:
            return {}
        mode, _name, oid = contrib_entry
        if mode != b"40000":
            return None
        if oid not in contrib_cache:
            contrib_cache[oid] = validate_contributed_tree(git, oid, sub_memo)
        return contrib_cache[oid]

    cur = public_tip
    tip_tree = None
    tip_contrib_entry = None
    tip_contrib_map = {}

    while cur is not None:
        if cur in visited:
            raise Stop("public commit graph has a cycle at %s" % cur)
        visited.add(cur)
        cobj = get_commit(cur)
        if cobj is None:
            refusals.append({"rule": "walk-bad-commit", "path": cur})
            break
        top = get_top(cobj["tree"])
        if top is None:
            refusals.append({"rule": "walk-bad-tree", "path": cur})
            break
        outside, contrib_entry = split_top_entries(top)
        cmap = get_contrib_map(contrib_entry)
        if cur == public_tip:
            tip_tree = cobj["tree"]
            tip_contrib_entry = contrib_entry
            tip_contrib_map = cmap if cmap is not None else {}

        if contrib_entry is not None and cmap is None:
            refusals.append({"rule": "walk-bad-contributed", "path": cur})
            if len(cobj["parents"]) != 1:
                break
            cur = cobj["parents"][0]
            continue

        parents = cobj["parents"]
        if len(parents) == 0:
            counts["cut"] += 1
            root_commit = cur
            if last_publish is None:
                last_publish = cur
                last_publish_outside = outside
            chain.append({
                "id": cur,
                "kind": "cut",
                "tree": cobj["tree"],
                "contrib_entry": contrib_entry,
                "contrib_map": cmap if cmap is not None else {},
                "outside": outside,
            })
            break

        if len(parents) > 1:
            refusals.append({"rule": "walk-merge-commit", "path": cur})
            break

        parent_id = parents[0]
        pobj = get_commit(parent_id)
        if pobj is None:
            refusals.append({"rule": "walk-bad-commit", "path": parent_id})
            break
        ptop = get_top(pobj["tree"])
        if ptop is None:
            refusals.append({"rule": "walk-bad-tree", "path": parent_id})
            break
        p_outside, p_contrib_entry = split_top_entries(ptop)

        bears_fixed = cobj["first_line"] == PUBLISH_FIRST_LINE_BYTES
        if bears_fixed:
            writer_ok = cobj["author"][0] == writer and cobj["committer"][0] == writer
            contrib_ok = contrib_entry == p_contrib_entry
            expected_msg = make_publish_message(len(cmap) if cmap is not None else 0)
            msg_ok = cobj["message"] == expected_msg
            tz_ok = cobj["author"][2] == b"+0000" and cobj["committer"][2] == b"+0000"
            hdr_ok = not cobj["extra_headers"]
            if not writer_ok:
                refusals.append({"rule": "walk-publish-wrong-writer", "path": cur})
            if not contrib_ok:
                refusals.append({"rule": "walk-publish-changed-contributed", "path": cur})
            if not msg_ok:
                refusals.append({"rule": "walk-publish-bad-message", "path": cur})
            if not tz_ok:
                refusals.append({"rule": "walk-publish-bad-timezone", "path": cur})
            if not hdr_ok:
                refusals.append({"rule": "walk-publish-extra-header", "path": cur})
            if writer_ok and contrib_ok and msg_ok and tz_ok and hdr_ok:
                counts["publish"] += 1
                if last_publish is None:
                    last_publish = cur
                    last_publish_outside = outside
                chain.append({
                    "id": cur,
                    "kind": "publish",
                    "tree": cobj["tree"],
                    "contrib_entry": contrib_entry,
                    "contrib_map": cmap if cmap is not None else {},
                    "outside": outside,
                })
        else:
            if outside != p_outside:
                refusals.append({"rule": "walk-outside-contributed", "path": cur})
            else:
                counts["landing"] += 1
                chain.append({
                    "id": cur,
                    "kind": "landing",
                    "tree": cobj["tree"],
                    "contrib_entry": contrib_entry,
                    "contrib_map": cmap if cmap is not None else {},
                    "outside": outside,
                })

        cur = parent_id

    # T1 second line: end-tree equality outside contributed/ against last_publish.
    if not refusals and chain and last_publish_outside is not None:
        if chain[0]["outside"] != last_publish_outside:
            refusals.append({"rule": "walk-end-tree-mismatch", "path": public_tip})

    # Compute undo_map (most recent landing removing a folder) and intro_map (landing that introduced each tip folder).
    undo_map = {}
    intro_map = {}
    if not refusals and chain:
        for idx in range(len(chain) - 1):
            child = chain[idx]
            parent = chain[idx + 1]
            if child["kind"] == "landing":
                for name_b in parent["contrib_map"]:
                    if name_b not in child["contrib_map"]:
                        undo_map.setdefault(name_b, child["id"])

        for name_b, tip_oid in sorted(tip_contrib_map.items()):
            intro_id = chain[0]["id"]
            intro_kind = chain[0]["kind"]
            for idx in range(len(chain)):
                if chain[idx]["contrib_map"].get(name_b) == tip_oid:
                    intro_id = chain[idx]["id"]
                    intro_kind = chain[idx]["kind"]
                else:
                    break
            intro_map[name_b] = (intro_id, intro_kind)

    return {
        "refusals": refusals,
        "counts": counts,
        "commits": len(chain),
        "root_commit": root_commit,
        "last_publish": last_publish,
        "tip_tree": tip_tree,
        "tip_contrib_entry": tip_contrib_entry,
        "tip_contrib_map": tip_contrib_map,
        "undo_map": undo_map,
        "intro_map": intro_map,
    }


def check_disjoint_histories(git: Git, root_commit: str | None, private_commit: str) -> list:
    """PC12: refuse (histories-not-disjoint) where the public line's root is an ancestor of, or is, private_commit."""
    if root_commit is None or not is_commit(git, private_commit):
        return []
    p = git.run(["merge-base", "--is-ancestor", root_commit, private_commit], check=False)
    if p.returncode == 0:
        return [{"rule": "histories-not-disjoint", "path": root_commit}]
    if p.returncode == 1:
        return []
    raise Stop("git merge-base failed (exit %d)" % p.returncode)


def check_public_commit_bytes(
    commit_bytes: bytes,
    pub_tree: str,
    public_tip: str,
    private_commit: str,
    list_sha256: str,
    repo: str,
) -> list:
    """PC5 (rev 3): canonical tree-then-parent header order, exactly two 40-hex runs, no private id/sum/abs path."""
    faults = []
    parsed = parse_commit_raw(commit_bytes)
    if parsed is None:
        return [{"rule": "public-object-form", "path": "commit"}]
    header_lines = commit_bytes.split(b"\n\n", 1)[0].split(b"\n")
    if len(header_lines) < 2 or not header_lines[0].startswith(b"tree ") or not header_lines[1].startswith(b"parent "):
        faults.append({"rule": "public-object-header-order", "path": "commit"})
    if parsed["extra_headers"]:
        faults.append({"rule": "public-object-extra-header", "path": "commit"})
    if parsed["author"][2] != b"+0000" or parsed["committer"][2] != b"+0000":
        faults.append({"rule": "public-object-timezone", "path": "commit"})
    if private_commit in (pub_tree, public_tip):
        faults.append({"rule": "public-object-private-leak", "path": "private-commit"})
    runs40 = [m.group(0).lower().decode("ascii") for m in BOUNDED_HEX40.finditer(commit_bytes)]
    if runs40 != [pub_tree, public_tip]:
        faults.append({"rule": "public-object-private-leak", "path": "40-hex-runs"})
    if BOUNDED_HEX64.search(commit_bytes):
        faults.append({"rule": "public-object-private-leak", "path": "64-hex-run"})
    whole_low = commit_bytes.lower()
    text_body_low = (parsed["author"][0] + b"\n" + parsed["committer"][0] + b"\n" + parsed["message"]).lower()
    if private_commit.encode("ascii") in whole_low or private_commit[:7].encode("ascii") in text_body_low:
        faults.append({"rule": "public-object-private-leak", "path": "private-commit"})
    if list_sha256.encode("ascii") in whole_low or list_sha256[:7].encode("ascii") in text_body_low:
        faults.append({"rule": "public-object-private-leak", "path": "list-sha256"})
    abs_repo = os.path.realpath(repo).encode("utf-8", "surrogateescape")
    if abs_repo and abs_repo in commit_bytes:
        faults.append({"rule": "public-object-private-leak", "path": "repo-path"})
    dedup = []
    for f in faults:
        if f not in dedup:
            dedup.append(f)
    return dedup


def plan_publish_tree(
    git: Git,
    private_commit: str,
    list_data: bytes,
    list_sha256_arg: str,
    walk: dict,
) -> dict:
    """Evaluate open_cut list rules and PC4 private-vs-public contributed/ rules without writing any git object."""
    refused = []

    def refuse(rule: str, path: str, extra: dict | None = None):
        item = {"rule": rule, "path": path}
        if extra:
            item.update(extra)
        if item not in refused:
            refused.append(item)

    list_sha256 = hashlib.sha256(list_data).hexdigest()
    if list_sha256 != list_sha256_arg:
        refuse("list-digest", "")
    entries, list_count = read_list(list_data, refuse)

    priv_present = is_commit(git, private_commit)
    private_tree = None
    kept_outside = []
    left = []
    expected_tree_oid = None

    if not priv_present:
        refuse("commit-absent", private_commit)
    else:
        pobj = parse_commit_raw(read_object(git, private_commit, "commit"))
        if pobj is None:
            raise Stop("--private-commit object is malformed")
        private_tree = pobj["tree"]
        tree = read_tree_recursive(git, private_tree)
        kinds = {path: kind for _mode, kind, _oid, path in tree}
        files = [e for e in entries if not e.endswith(b"/")]
        folders = [e for e in entries if e.endswith(b"/")]
        for e in entries:
            if kinds.get(e.rstrip(b"/")) != ("tree" if e.endswith(b"/") else "blob"):
                refuse("list-names-nothing", e.decode("utf-8"))
            if any(e != f and e.startswith(f) for f in folders):
                refuse("list-entry-under-entry", e.decode("utf-8"))
        listed = set(files)
        kept_all = []
        for mode, kind, oid, path in tree:
            try:
                path.decode("utf-8")
            except UnicodeDecodeError:
                refuse("path-not-utf8", show(path, None))
            if kind == "tree":
                continue
            is_out = path in listed or any(path.startswith(f) for f in folders)
            (left if is_out else kept_all).append((mode, kind, oid, path))

        kept_contrib_leaves = []
        for item in kept_all:
            mode, kind, oid, path = item
            if mode not in KEPT_MODES:
                refuse("kept-mode", as_text(path))
            if path == b"contributed" or path.startswith(b"contributed/"):
                kept_contrib_leaves.append(item)
            else:
                kept_outside.append(item)

        # PC4: compare private's kept contributed/ entries against public tip's contributed/ entries.
        if not walk["refusals"]:
            pub_cmap = walk["tip_contrib_map"]
            undo_map = walk["undo_map"]
            by_cid = {}
            for mode, kind, oid, path in kept_contrib_leaves:
                if path == b"contributed":
                    refuse("contributed-private-only", "contributed", {"undoing_commit": None})
                    continue
                rel = path[len(b"contributed/"):]
                parts = rel.split(b"/")
                if len(parts) < 2:
                    refuse("contributed-private-only", as_text(path), {"undoing_commit": None})
                    continue
                cid = parts[0]
                by_cid.setdefault(cid, []).append((mode, kind, oid, b"/".join(parts[1:])))

            for cid in sorted(by_cid):
                cid_text = as_text(cid)
                priv_cid_oid = compute_nested_tree_sha1(by_cid[cid])
                if cid not in pub_cmap:
                    undo_id = undo_map.get(cid)
                    refuse(
                        "contributed-private-only",
                        "contributed/" + cid_text,
                        {"id": cid_text, "undoing_commit": undo_id},
                    )
                elif pub_cmap[cid] != priv_cid_oid:
                    refuse(
                        "contributed-differs",
                        "contributed/" + cid_text,
                        {"id": cid_text},
                    )

        # Case-collision and UTF-8 across the final combined publish tree (kept_outside + public contributed/).
        pub_contrib_entry = walk["tip_contrib_entry"]
        kept_paths = set()
        for _mode, _kind, _oid, path in kept_outside:
            parts = path.split(b"/")
            kept_paths.update(b"/".join(parts[:i]) for i in range(1, len(parts) + 1))
        if not walk["refusals"] and pub_contrib_entry is not None:
            kept_paths.add(b"contributed")
            for _mode, _kind, _oid, rel in read_tree_recursive(git, pub_contrib_entry[2]):
                full = b"contributed/" + rel
                try:
                    full.decode("utf-8")
                except UnicodeDecodeError:
                    refuse("path-not-utf8", show(full, None))
                parts = full.split(b"/")
                kept_paths.update(b"/".join(parts[:i]) for i in range(1, len(parts) + 1))

        seen_fold = {}
        for path in sorted(kept_paths):
            try:
                key = fold(path)
            except UnicodeDecodeError:
                continue
            if key in seen_fold:
                refuse("kept-case-twice", path.decode("utf-8"))
            seen_fold.setdefault(key, path)

        if not kept_outside and pub_contrib_entry is None:
            refuse("kept-empty", "")

        if not refused and not walk["refusals"]:
            extra_top = [(b"40000", b"contributed", pub_contrib_entry[2])] if pub_contrib_entry is not None else ()
            expected_tree_oid = compute_nested_tree_sha1(kept_outside, extra_top)

    return {
        "refused": refused,
        "list_sha256": list_sha256,
        "list_entries": list_count,
        "private_tree": private_tree,
        "kept_outside": kept_outside,
        "left": left,
        "expected_tree_oid": expected_tree_oid,
    }


def make_publish_message(carried_count: int) -> bytes:
    return (
        PUBLISH_FIRST_LINE_BYTES
        + b"\n\nCarried contribution folders: "
        + str(carried_count).encode("ascii")
        + b"\n"
    )


def build_publish_commit_bytes(root_tree: str, public_tip: str, writer: bytes, date: str, carried_count: int) -> bytes:
    msg = make_publish_message(carried_count)
    return (
        b"tree " + root_tree.encode("ascii") + b"\n"
        b"parent " + public_tip.encode("ascii") + b"\n"
        b"author " + writer + b" " + date.encode("ascii") + b" +0000\n"
        b"committer " + writer + b" " + date.encode("ascii") + b" +0000\n"
        b"\n" + msg
    )


def walk_summary(walk: dict) -> dict:
    return {
        "commits": walk["commits"],
        "cut": walk["counts"]["cut"],
        "publish": walk["counts"]["publish"],
        "landing": walk["counts"]["landing"],
        "root_commit": walk["root_commit"],
        "last_publish": walk["last_publish"],
    }


def do_publish(opts: dict, program_sha256: str) -> tuple:
    list_data = read_file("--list", opts["--list"])
    writer = writer_line(read_file("--writer", opts["--writer"]))
    if not os.path.isdir(opts["--repo"]):
        raise Stop("--repo is not a directory")
    if not os.path.isdir(os.path.dirname(os.path.abspath(opts["--report"]))):
        raise Stop("--report's folder does not exist")

    with tempfile.TemporaryDirectory(prefix="publish-carry-home-") as home:
        git = Git(opts["--repo"], home)
        hold_clone(git)
        walk = walk_public(git, opts["--public-tip"], writer)
        disjoint_refusals = check_disjoint_histories(git, walk["root_commit"], opts["--private-commit"])
        plan = plan_publish_tree(git, opts["--private-commit"], list_data, opts["--list-sha256"], walk)
        carried_ids = sorted(as_text(k) for k in walk["tip_contrib_map"]) if not walk["refusals"] else []

        refused = list(walk["refusals"]) + list(disjoint_refusals) + list(plan["refused"])

        # Pre-write PC5 check on the exact commit object bytes before writing any git object.
        if plan["expected_tree_oid"] is not None:
            preview_bytes = build_publish_commit_bytes(
                plan["expected_tree_oid"], opts["--public-tip"], writer, opts["--date"], len(carried_ids)
            )
            for item in check_public_commit_bytes(
                preview_bytes,
                plan["expected_tree_oid"],
                opts["--public-tip"],
                opts["--private-commit"],
                plan["list_sha256"],
                opts["--repo"],
            ):
                if item not in refused:
                    refused.append(item)

        report = {
            "schema": SCHEMA,
            "command": "publish",
            "program_sha256": program_sha256,
            "private_commit": opts["--private-commit"],
            "private_tree": plan["private_tree"],
            "public_tip": opts["--public-tip"],
            "public_tip_tree": walk["tip_tree"],
            "list_sha256": plan["list_sha256"],
            "list_entries": plan["list_entries"],
            "walk": walk_summary(walk),
            "carried_ids": carried_ids,
            "carried_count": len(carried_ids),
            "kept": len(plan["kept_outside"]) if plan["private_tree"] is not None else None,
            "left_out": len(plan["left"]) if plan["private_tree"] is not None else None,
            "left_out_paths": (
                [[as_text(p), oid] for _m, _k, oid, p in sorted(plan["left"], key=lambda x: x[3])]
                if plan["private_tree"] is not None
                else None
            ),
            "cut_tree": None,
            "cut_commit": None,
            "refused": refused,
        }

        if refused:
            return 1, report, None

        pub_contrib_entry = walk["tip_contrib_entry"]
        extra_top = [(b"040000", "tree", pub_contrib_entry[2], b"contributed")] if pub_contrib_entry is not None else ()
        root_tree = write_trees(git, plan["kept_outside"], extra_top)
        if root_tree != plan["expected_tree_oid"]:
            raise Stop("written publish tree id differs from computed id")
        commit_bytes = build_publish_commit_bytes(
            root_tree, opts["--public-tip"], writer, opts["--date"], len(carried_ids)
        )
        pc5_faults = check_public_commit_bytes(
            commit_bytes, root_tree, opts["--public-tip"], opts["--private-commit"], plan["list_sha256"], opts["--repo"]
        )
        if pc5_faults:
            report["refused"] = pc5_faults
            return 1, report, None
        commit_id = git.run(["hash-object", "-t", "commit", "-w", "--stdin"], commit_bytes).stdout.decode("ascii").strip()
        if read_object(git, commit_id, "commit") != commit_bytes:
            raise Stop("written publish commit bytes did not read back equal")
        report["cut_tree"] = root_tree
        report["cut_commit"] = commit_id
        report["refused"] = []
        return 0, report, commit_id


def do_hold(opts: dict, program_sha256: str) -> tuple:
    list_data = read_file("--list", opts["--list"])
    writer = writer_line(read_file("--writer", opts["--writer"]))
    if not os.path.isdir(opts["--repo"]):
        raise Stop("--repo is not a directory")
    if not os.path.isdir(os.path.dirname(os.path.abspath(opts["--report"]))):
        raise Stop("--report's folder does not exist")

    with tempfile.TemporaryDirectory(prefix="publish-carry-home-") as home:
        git = Git(opts["--repo"], home)
        hold_clone(git)

        refused = []
        pub_commit = opts["--publish-commit"]
        pub_tip = opts["--public-tip"]
        pub_tree = None
        pub_obj = None

        if not is_commit(git, pub_commit):
            refused.append({"rule": "publish-commit-absent", "path": pub_commit})
        else:
            pub_raw = read_object(git, pub_commit, "commit")
            pub_obj = parse_commit_raw(pub_raw)
            if pub_obj is None:
                refused.append({"rule": "publish-commit-malformed", "path": pub_commit})
            else:
                pub_tree = pub_obj["tree"]
                if pub_obj["parents"] != [pub_tip]:
                    refused.append({"rule": "hold-tip-moved", "path": pub_tip})

        walk = walk_public(git, pub_tip, writer)
        disjoint_refusals = check_disjoint_histories(git, walk["root_commit"], opts["--private-commit"])
        plan = plan_publish_tree(git, opts["--private-commit"], list_data, opts["--list-sha256"], walk)
        carried_ids = sorted(as_text(k) for k in walk["tip_contrib_map"]) if not walk["refusals"] else []

        refused.extend(walk["refusals"])
        refused.extend(disjoint_refusals)
        refused.extend(plan["refused"])

        if pub_obj is not None:
            if pub_obj["first_line"] != PUBLISH_FIRST_LINE_BYTES:
                refused.append({"rule": "hold-message-mismatch", "path": pub_commit})
            elif not walk["refusals"] and pub_obj["message"] != make_publish_message(len(carried_ids)):
                refused.append({"rule": "hold-message-mismatch", "path": pub_commit})
            if pub_obj["author"][0] != writer or pub_obj["committer"][0] != writer:
                refused.append({"rule": "hold-writer-mismatch", "path": pub_commit})
            if not walk["refusals"]:
                pub_top = parse_raw_tree(git, pub_tree)
                if pub_top is None:
                    refused.append({"rule": "walk-bad-tree", "path": pub_commit})
                else:
                    _, pub_contrib = split_top_entries(pub_top)
                    if pub_contrib != walk["tip_contrib_entry"]:
                        refused.append({"rule": "walk-publish-changed-contributed", "path": pub_commit})
            if plan["expected_tree_oid"] is not None and pub_tree != plan["expected_tree_oid"]:
                refused.append({"rule": "hold-tree-mismatch", "path": pub_commit})
            if pub_obj["parents"] == [pub_tip]:
                refused.extend(
                    check_public_commit_bytes(
                        pub_obj["raw"],
                        pub_tree,
                        pub_tip,
                        opts["--private-commit"],
                        plan["list_sha256"],
                        opts["--repo"],
                    )
                )

        # Deduplicate while preserving first-met order.
        dedup = []
        for item in refused:
            if item not in dedup:
                dedup.append(item)
        refused = dedup

        held = len(refused) == 0
        report = {
            "schema": SCHEMA,
            "command": "hold",
            "program_sha256": program_sha256,
            "publish_commit": pub_commit,
            "publish_tree": pub_tree,
            "public_tip": pub_tip,
            "private_commit": opts["--private-commit"],
            "list_sha256": plan["list_sha256"],
            "walk": walk_summary(walk),
            "carried_ids": carried_ids,
            "carried_count": len(carried_ids),
            "held": held,
            "remake_from_new_tip": not held,
            "refused": refused,
        }
        return (0 if held else 1), report, (pub_commit if held else None)


def do_carry(opts: dict, program_sha256: str) -> tuple:
    writer = writer_line(read_file("--writer", opts["--writer"]))
    if not os.path.isdir(opts["--repo"]):
        raise Stop("--repo is not a directory")
    if not os.path.isdir(os.path.dirname(os.path.abspath(opts["--report"]))):
        raise Stop("--report's folder does not exist")

    with tempfile.TemporaryDirectory(prefix="publish-carry-home-") as home:
        git = Git(opts["--repo"], home)
        hold_clone(git)
        walk = walk_public(git, opts["--public-tip"], writer)
        priv_commit = opts["--private-commit"]
        disjoint_refusals = check_disjoint_histories(git, walk["root_commit"], priv_commit)
        refused = list(walk["refusals"]) + list(disjoint_refusals)
        priv_tree = None
        priv_top = None
        priv_cmap = {}
        to_carry = []

        if not is_commit(git, priv_commit):
            refused.append({"rule": "commit-absent", "path": priv_commit})
        else:
            pobj = parse_commit_raw(read_object(git, priv_commit, "commit"))
            if pobj is None:
                raise Stop("--private-commit object is malformed")
            priv_tree = pobj["tree"]
            priv_top = parse_raw_tree(git, priv_tree)
            if priv_top is None:
                raise Stop("--private-commit tree is malformed")
            _p_out, p_contrib = split_top_entries(priv_top)
            if p_contrib is not None:
                if p_contrib[0] != b"40000":
                    refused.append({"rule": "carry-contributed-not-tree", "path": "contributed"})
                else:
                    sub = parse_raw_tree(git, p_contrib[2])
                    if sub is None:
                        raise Stop("--private-commit contributed/ tree is malformed")
                    for mode, name, oid in sub:
                        priv_cmap[name] = (mode, oid)

        if not refused:
            pub_cmap = walk["tip_contrib_map"]
            intro_map = walk["intro_map"]
            for name_b, pub_oid in sorted(pub_cmap.items()):
                name_text = as_text(name_b)
                if name_b in priv_cmap:
                    p_mode, p_oid = priv_cmap[name_b]
                    if p_mode != b"40000" or p_oid != pub_oid:
                        refused.append({"rule": "contributed-differs", "path": "contributed/" + name_text, "id": name_text})
                else:
                    intro_id, intro_kind = intro_map[name_b]
                    if intro_kind != "landing":
                        refused.append({"rule": "carry-not-from-landing", "path": "contributed/" + name_text, "id": name_text})
                    else:
                        to_carry.append((name_b, name_text, pub_oid, intro_id))
            if not refused and not to_carry:
                refused.append({"rule": "carry-nothing-to-carry", "path": "contributed/"})

        report = {
            "schema": SCHEMA,
            "command": "carry",
            "program_sha256": program_sha256,
            "private_commit": priv_commit,
            "private_tree": priv_tree,
            "public_tip": opts["--public-tip"],
            "walk": walk_summary(walk),
            "carried": [
                {"id": name_text, "tree": oid, "landing_commit": landing_id}
                for _nb, name_text, oid, landing_id in to_carry
            ],
            "carry_tree": None,
            "carry_commit": None,
            "refused": refused,
        }

        if refused:
            return 1, report, None

        # Build updated contributed/ tree keeping every existing entry untouched and adding carried trees by oid.
        contrib_lines = []
        merged_contrib = dict(priv_cmap)
        for name_b, _name_text, oid, _landing_id in to_carry:
            merged_contrib[name_b] = (b"40000", oid)
        for name_b, (mode, oid) in merged_contrib.items():
            if mode == b"40000":
                contrib_lines.append(b"040000 tree " + oid.encode("ascii") + b"\t" + name_b)
            elif mode == b"160000":
                contrib_lines.append(b"160000 commit " + oid.encode("ascii") + b"\t" + name_b)
            else:
                contrib_lines.append(mode + b" blob " + oid.encode("ascii") + b"\t" + name_b)
        new_contrib_tree = git.run(["mktree", "-z"], b"".join(x + b"\0" for x in contrib_lines)).stdout.decode("ascii").strip()

        # Build updated root tree keeping every other top-level entry of --private-commit untouched by exact mode & oid.
        root_lines = []
        for mode, name_b, oid in priv_top:
            if name_b == b"contributed":
                continue
            if mode == b"40000":
                root_lines.append(b"040000 tree " + oid.encode("ascii") + b"\t" + name_b)
            elif mode == b"160000":
                root_lines.append(b"160000 commit " + oid.encode("ascii") + b"\t" + name_b)
            else:
                root_lines.append(mode + b" blob " + oid.encode("ascii") + b"\t" + name_b)
        root_lines.append(b"040000 tree " + new_contrib_tree.encode("ascii") + b"\tcontributed")
        carry_tree = git.run(["mktree", "-z"], b"".join(x + b"\0" for x in root_lines)).stdout.decode("ascii").strip()

        msg_lines = [CARRY_FIRST_LINE, ""]
        for _nb, name_text, _oid, landing_id in to_carry:
            msg_lines.append("contributed/%s/ %s" % (name_text, landing_id))
        message = ("\n".join(msg_lines) + "\n").encode("utf-8")
        date = opts["--date"].encode("ascii")
        body = (
            b"tree " + carry_tree.encode("ascii") + b"\n"
            b"parent " + priv_commit.encode("ascii") + b"\n"
            b"author " + writer + b" " + date + b" +0000\n"
            b"committer " + writer + b" " + date + b" +0000\n"
            b"\n" + message
        )
        carry_commit = git.run(["hash-object", "-t", "commit", "-w", "--stdin"], body).stdout.decode("ascii").strip()
        report["carry_tree"] = carry_tree
        report["carry_commit"] = carry_commit
        report["refused"] = []
        return 0, report, carry_commit


def write_report(path: str, report: dict):
    folder = os.path.dirname(os.path.abspath(path))
    fd, tmp = tempfile.mkstemp(prefix=".publish-carry-report-", dir=folder)
    try:
        with os.fdopen(fd, "w", encoding="ascii") as f:
            f.write(json.dumps(report, sort_keys=True, ensure_ascii=True, indent=1) + "\n")
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


def run(argv: list) -> int:
    try:
        with open(os.path.abspath(__file__), "rb") as f:
            program_sha256 = hashlib.sha256(f.read()).hexdigest()
        cmd, opts = parse_args(argv)
        if cmd == "publish":
            code, report, out_id = do_publish(opts, program_sha256)
        elif cmd == "hold":
            code, report, out_id = do_hold(opts, program_sha256)
        else:
            code, report, out_id = do_carry(opts, program_sha256)
    except Stop as e:
        print("publish_carry: %s" % e, file=sys.stderr)
        return 2
    try:
        write_report(opts["--report"], report)
    except OSError:
        print("publish_carry: --report cannot be written", file=sys.stderr)
        return 2
    if code == 0:
        if cmd == "hold":
            print("HOLD %s %s" % (opts["--publish-commit"], opts["--public-tip"]))
        else:
            print(out_id)
    else:
        if cmd == "hold":
            print(
                "publish_carry: hold refused (%d): remake the publish commit from the new tip"
                % len(report["refused"]),
                file=sys.stderr,
            )
        else:
            first = report["refused"][0]
            undo_note = (
                " (undoing_commit %s)" % first["undoing_commit"]
                if first.get("undoing_commit")
                else ""
            )
            print(
                "publish_carry: %s refused (%d): %s %s%s"
                % (cmd, len(report["refused"]), first["rule"], first["path"], undo_note),
                file=sys.stderr,
            )
    return code


def main(argv: list) -> int:
    try:
        return run(argv)
    except Exception as e:
        print("publish_carry: an error of kind %s" % type(e).__name__, file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
