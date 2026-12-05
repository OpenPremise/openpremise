"""The open cut: one commit with no parent whose tree is a named commit's tree less a written list of whole paths.

    python3.14 -I -B ci/tools/open_cut.py --repo DIR --commit ID --list FILE --list-sha256 HEX
                                          --writer FILE --date SECONDS --message FILE --report FILE

What it does. It reads the tree of the commit ID in the git repository DIR and takes out every listed file and every
path under a listed folder. Where no rule refuses, it writes the trees that are left as git tree objects, writes one
commit object over them with no parent, and prints that commit's id on standard output; in either case it writes a
JSON report at FILE. Each kept path holds the same mode and object id as in the named commit; a folder left with no
entry is not in the new tree.

The list is zero or more entries, each ended by one line feed, in ascending order of their bytes, none twice. An entry
is valid UTF-8 with no zero byte and no carriage return, and is a path from the tree's root: parts joined by single
slashes, no part empty, `.` or `..`; a last slash makes it a folder, else it names a file. An entry is a name, never a
pattern. The list's sha256 must be the one given.
The writer file is one UTF-8 line `NAME <ADDRESS>` and its line feed: NAME holds no `<`, `>`, zero byte or line feed
and no blank or tab at either end; ADDRESS holds none of those and no blank or tab at all. Author and committer are
both that line, both dates SECONDS since the epoch in +0000, and the message is the message file's bytes exactly.

What it does not do. It reads no file's bytes from the tree (it reads tree and commit objects; git mktree looks up
each kept object's type, not its bytes), writes no working file and no index, makes or moves no ref, tag or branch,
and scans no content: what is on the list, and whether anything private stayed, are not this program's to decide.
The program sends nothing, and in a clone that holds all its objects it fetches nothing. It runs only `git ls-tree`,
`git cat-file`, `git mktree` and `git hash-object`, with the system and user configuration shut out, and imports only
the interpreter's own library.

Exits. 0: the commit was written and the report names it. 1: a rule refused, no object was written, and the report
lists every refusal found, ordered by rule (in the order of RULES) and then by the path's bytes. 2: the command line
is not of its form, an input cannot be read, git fails, the release commit's tree names one path twice, the report
cannot be written, or an error arises that is none of those (one line that names its kind and none of its text); no
report is written then, but where such an error arises after the report was written, which then stands (objects git
wrote before a late fault stay in the store, named by nothing).
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import unicodedata

RULES = ("list-digest", "list-form", "list-names-nothing", "list-entry-under-entry", "kept-mode", "kept-case-twice",
         "kept-empty", "commit-absent", "path-not-utf8")
OPTIONS = ("--repo", "--commit", "--list", "--list-sha256", "--writer", "--date", "--message", "--report")
FORMS = {
    "--commit": re.compile(r"[0-9a-f]{40}"),
    "--list-sha256": re.compile(r"[0-9a-f]{64}"),
    "--date": re.compile(r"0|[1-9][0-9]{0,10}"),
}
WRITER = re.compile(r"[^<>\n\x00 \t](?:[^<>\n\x00]*[^<>\n\x00 \t])? <[^<> \t\n\x00]+>\n")
KEPT_MODES = (b"100644", b"100755")


class Stop(Exception):
    """A fault of the command line, of reading an input or of git, or a release tree that names one path twice: exit 2,
    one line on standard error, no report."""


def show(text, limit=64) -> str:
    """Text or bytes on one line: each byte outside printable ASCII, and the backslash, as \\xNN; cut at `limit`
    characters where a limit is given."""
    data = text.encode("utf-8", "surrogateescape") if isinstance(text, str) else text
    out = "".join(chr(b) if 0x20 <= b < 0x7f and b != 0x5c else "\\x%02x" % b for b in data)
    return out if limit is None or len(out) <= limit else out[:limit - 3] + "..."


def as_text(path: bytes) -> str:
    """A path for the report: its text where it is UTF-8, else its code form (it is then refused as path-not-utf8)."""
    try:
        return path.decode("utf-8")
    except UnicodeDecodeError:
        return show(path, None)


def parse_args(argv: list) -> dict:
    """Each option of OPTIONS exactly once, each followed by its value; nothing else."""
    opts = {}
    i = 0
    while i < len(argv):
        name = argv[i]
        if name not in OPTIONS:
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
    for name in OPTIONS:
        if name not in opts:
            raise Stop("%s is missing" % name)
    return opts


def read_file(name: str, path: str) -> bytes:
    try:
        with open(path, "rb") as f:
            return f.read()
    except OSError:
        raise Stop("%s cannot be read" % name)


def writer_line(data: bytes) -> bytes:
    """The writer file's one line without its line feed, or Stop."""
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise Stop("--writer is not of its form")
    if not WRITER.fullmatch(text):
        raise Stop("--writer is not of its form")
    return data[:-1]


class Git:
    """git run with -C on the repository, the system and user configuration shut out, an empty home of its own."""

    def __init__(self, repo: str, home: str):
        self.repo = repo
        self.env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": home, "XDG_CONFIG_HOME": home,
                    "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull, "GIT_ATTR_NOSYSTEM": "1",
                    "GIT_NO_REPLACE_OBJECTS": "1", "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C",
                    "GIT_CEILING_DIRECTORIES": os.path.dirname(os.path.realpath(repo))}

    def run(self, args: list, data: bytes = b"") -> bytes:
        try:
            p = subprocess.run(["git", "-C", self.repo, *args], input=data, capture_output=True, env=self.env)
        except OSError:
            raise Stop("git cannot be started")
        if p.returncode != 0:
            raise Stop("git %s failed (exit %d)" % (args[0], p.returncode))
        return p.stdout


def is_commit(git: Git, commit: str) -> bool:
    out = git.run(["cat-file", "--batch-check=%(objecttype)"], (commit + "\n").encode("ascii"))
    return out == b"commit\n"


def commit_tree(git: Git, commit: str) -> str:
    head = git.run(["cat-file", "commit", commit]).split(b"\n", 1)[0]
    if not re.fullmatch(rb"tree [0-9a-f]{40}", head):
        raise Stop("--commit's object has no tree line")
    return head[5:].decode("ascii")


def read_tree(git: Git, tree: str) -> list:
    """Every entry of the tree, folders among them: (mode, type, object id, path), the mode and path as bytes."""
    out = git.run(["ls-tree", "-r", "-t", "-z", "--full-tree", tree])
    entries = []
    for rec in out.split(b"\0"):
        if rec:
            meta, path = rec.split(b"\t", 1)
            mode, kind, oid = meta.split(b" ")
            entries.append((mode, kind.decode("ascii"), oid.decode("ascii"), path))
    return entries


def hold_distinct(tree: list) -> list:
    seen = set()
    for mode, kind, oid, path in tree:
        if path in seen:
            raise Stop("the release commit's tree names one path twice")
        seen.add(path)
    return tree


def entry_form(line: bytes) -> bool:
    """One list entry: valid UTF-8, no zero byte or carriage return, parts joined by single slashes, at most one
    slash more at the end; no part empty, `.` or `..`."""
    if b"\0" in line or b"\r" in line:
        return False
    try:
        line.decode("utf-8")
    except UnicodeDecodeError:
        return False
    body = line[:-1] if line.endswith(b"/") else line
    return all(part not in (b"", b".", b"..") for part in body.split(b"/"))


def read_list(data: bytes, refuse) -> tuple:
    """(the entries that are of the form, each as bytes; the count of lines): each fault of form is refused as
    list-form by its line number, from 1."""
    lines = data.split(b"\n")
    last = lines.pop()   # the bytes after the final line feed: none in a list of the form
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
    """A path brought to Unicode's composed form and case-folded, as a file system that folds case would see it."""
    return unicodedata.normalize("NFC", unicodedata.normalize("NFC", path.decode("utf-8")).casefold())


def write_trees(git: Git, kept: list) -> str:
    """Write the kept leaves' trees bottom up and return the root tree's id; a folder with no kept leaf is never
    written."""
    root = {}
    for mode, kind, oid, path in kept:
        node = root
        parts = path.split(b"/")
        for part in parts[:-1]:
            node = node.setdefault(part, {})
        node[parts[-1]] = (mode, kind, oid)

    def write(node: dict) -> str:
        lines = []
        for name, val in node.items():
            if isinstance(val, dict):
                lines.append(b"040000 tree " + write(val).encode("ascii") + b"\t" + name)
            else:
                mode, kind, oid = val
                lines.append(mode + b" " + kind.encode("ascii") + b" " + oid.encode("ascii") + b"\t" + name)
        return git.run(["mktree", "-z"], b"".join(x + b"\0" for x in lines)).decode("ascii").strip()

    return write(root)


def cut(opts: dict, program_sha256: str) -> tuple:
    """(exit, report, commit id or None): every rule judged before any object is written. Where the commit is absent,
    its tree and the three counts of what is kept and left out are null."""
    refused = []

    def refuse(rule: str, path: str):
        if {"rule": rule, "path": path} not in refused:
            refused.append({"rule": rule, "path": path})

    data = read_file("--list", opts["--list"])
    writer = writer_line(read_file("--writer", opts["--writer"]))
    message = read_file("--message", opts["--message"])
    if not message or b"\0" in message:
        raise Stop("--message is not of its form")
    if not os.path.isdir(opts["--repo"]):
        raise Stop("--repo is not a directory")
    if not os.path.isdir(os.path.dirname(os.path.abspath(opts["--report"]))):
        raise Stop("--report's folder does not exist")
    with tempfile.TemporaryDirectory(prefix="open-cut-home-") as home:
        git = Git(opts["--repo"], home)
        present = is_commit(git, opts["--commit"])
        if present:
            release_tree = commit_tree(git, opts["--commit"])
            tree = hold_distinct(read_tree(git, release_tree))
        list_sha256 = hashlib.sha256(data).hexdigest()
        if list_sha256 != opts["--list-sha256"]:
            refuse("list-digest", "")
        entries, count = read_list(data, refuse)
        report = {"release_commit": opts["--commit"], "release_tree": None, "list_sha256": list_sha256,
                  "list_entries": count, "kept": None, "left_out": None, "left_out_paths": None, "cut_tree": None,
                  "cut_commit": None, "program_sha256": program_sha256}
        if not present:
            refuse("commit-absent", "")
        else:
            report["release_tree"] = release_tree
            kinds = {path: kind for mode, kind, oid, path in tree}
            files = [e for e in entries if not e.endswith(b"/")]
            folders = [e for e in entries if e.endswith(b"/")]
            for e in entries:
                if kinds.get(e.rstrip(b"/")) != ("tree" if e.endswith(b"/") else "blob"):
                    refuse("list-names-nothing", e.decode("utf-8"))
                if any(e != f and e.startswith(f) for f in folders):
                    refuse("list-entry-under-entry", e.decode("utf-8"))
            listed = set(files)
            kept, left = [], []
            for mode, kind, oid, path in tree:
                try:
                    path.decode("utf-8")
                except UnicodeDecodeError:
                    refuse("path-not-utf8", show(path, None))
                if kind == "tree":
                    continue
                out = path in listed or any(path.startswith(f) for f in folders)
                (left if out else kept).append((mode, kind, oid, path))
            for mode, kind, oid, path in kept:
                if mode not in KEPT_MODES:
                    refuse("kept-mode", as_text(path))
            kept_paths = set()
            for mode, kind, oid, path in kept:
                parts = path.split(b"/")
                kept_paths.update(b"/".join(parts[:i]) for i in range(1, len(parts) + 1))
            seen = {}
            for path in sorted(kept_paths):
                try:
                    key = fold(path)
                except UnicodeDecodeError:
                    continue   # refused above as path-not-utf8
                if key in seen:
                    refuse("kept-case-twice", path.decode("utf-8"))
                seen.setdefault(key, path)
            if not kept:
                refuse("kept-empty", "")
            report["kept"], report["left_out"] = len(kept), len(left)
            report["left_out_paths"] = [[as_text(p), oid]
                                        for mode, kind, oid, p in sorted(left, key=lambda x: x[3])]
        if refused:
            report["refused"] = sorted(refused, key=lambda r: (RULES.index(r["rule"]),
                                                               r["path"].encode("utf-8", "surrogateescape")))
            return 1, report, None
        root = write_trees(git, kept)
        date = opts["--date"]
        body = b"tree %s\nauthor %s %s +0000\ncommitter %s %s +0000\n\n" % (
            root.encode("ascii"), writer, date.encode("ascii"), writer, date.encode("ascii"))
        commit = git.run(["hash-object", "-t", "commit", "-w", "--stdin"], body + message).decode("ascii").strip()
        report.update({"cut_tree": root, "cut_commit": commit, "refused": []})
        return 0, report, commit


def write_report(path: str, report: dict):
    """The report whole or not at all: a new file beside the path, then one rename."""
    folder = os.path.dirname(os.path.abspath(path))
    fd, tmp = tempfile.mkstemp(prefix=".open-cut-report-", dir=folder)
    try:
        with os.fdopen(fd, "w", encoding="ascii") as f:
            f.write(json.dumps(report, sort_keys=True, ensure_ascii=True, indent=1) + "\n")
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


def main(argv: list) -> int:
    try:
        return run(argv)
    except Exception as e:
        print("open_cut: an error of kind %s" % type(e).__name__, file=sys.stderr)
        return 2


def run(argv: list) -> int:
    try:
        with open(os.path.abspath(__file__), "rb") as f:
            program_sha256 = hashlib.sha256(f.read()).hexdigest()
        opts = parse_args(argv)
        code, report, commit = cut(opts, program_sha256)
    except Stop as e:
        print("open_cut: %s" % e, file=sys.stderr)
        return 2
    try:
        write_report(opts["--report"], report)
    except OSError:
        print("open_cut: --report cannot be written", file=sys.stderr)
        return 2
    if commit is not None:
        print(commit)
    else:
        print("open_cut: refused: %d" % len(report["refused"]), file=sys.stderr)
    return code


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
