"""The open cut's scan: one tree, every path and every file's bytes, read against rule files that are never in a tree.

    python3.14 -I -B ci/tools/open_cut_scan.py --repo CLONE --commit SHA --cut-report FILE --index FILE
        --index-sha256 HEX64 --private-clone DIR --product-clone DIR --out FILE

Each option is given once, as the option and then its value in the next argument; no option names a rule folder. Any
other argument, a missing one, or one given twice is exit 2. --commit is 40 lower-case hex characters and must name a
commit of --repo.

The cut's report is the report ci/tools/open_cut.py writes, a JSON object. Three of its keys are read: `refused`,
which where present must be an empty list (a cut that was refused wrote no commit, and a report of it is no report
of the commit scanned); `cut_commit`, 40 lower-case hex characters, which must equal --commit; and `cut_tree`, 40
lower-case hex characters, which must equal the commit's tree id. No other key is read. Any other shape, another
commit or another id, or a refused cut, is exit 2 with one line that says which.

The index: its bytes' sha256 must equal --index-sha256; each line is 64 lower-case hex characters, two blanks and a
rule name, the form `sha256sum` writes, ended by a line feed; no name twice. The rule files stand in the index file's
own folder and no other place is read for one. Every other file of that folder must be named in the index, and every
name must be one of the rule names below; each is exit 2 otherwise. A rule file whose bytes' sha256 is not the
index's is exit 2, the line naming the rule, never a byte of the file. A rule file absent from the folder and the
index is exit 2, never a rule with no finds.

Rule files: one for each of words, writer, names, earlier, private-history, area, list-for-a-reader, address and
size, each named so, with no extension; workflow is a fixed form. Each is UTF-8. In each, empty lines, lines of only
blanks (space or tab) and lines beginning `#` are skipped; any other line not of the file's form is exit 2. A <T>
below is one or more characters, none a control character, neither first nor last a blank. Forms:
  words              `text <T>` (a fixed text, matched as bytes, ASCII letters folded) or `word <T>` (the same, with
                     no ASCII letter, digit or underscore directly before or after it)
  writer             one line, the public writer pair, `NAME <LOCAL@DOMAIN>`
  names              lines of 64 lower-case hex
  earlier            `name <T>`, `path <P>` (P one or more characters, none a blank or a control character),
                     `id <40 lower-case hex>`
  private-history    `address <A>` (A a host and a path of ASCII letters, digits, `.`, `_` and `-` joined by `/`, with
                     no scheme, no leading `www.`, no `.git` ending and no trailing slash), `repo <owner>/<name>`,
                     `id <7 to 40 lower-case hex>`
  area               `form <T>`, matched as `word`
  list-for-a-reader  `word <T>`
  address            `home <host>` (a public home) and `host <host>` (a host name the rule file lists); a host is
                     ASCII letters, digits and `-` in parts joined by `.`, stored with ASCII letters folded
  size               one line, a decimal number of bytes (`0` or a digit 1 to 9 followed by digits)

What it reads: `git ls-tree -r -z --full-tree` of the commit and `git cat-file --batch` for the bytes. Every path is
read as its bytes, by every rule, with line number 0. Lines are split at a line feed only, numbered from 1; a line's
sha256 is over its bytes without the line feed. A link is read as its target text; a submodule entry is exit 2. Every
rule but names reads raw bytes; a file that is not valid UTF-8 is listed under `binary` and read by those rules all
the same; names (and the address rule's literal test) decode it with the `surrogateescape` error handler, and names
hashes no word holding a lone surrogate. The folder `premises/roots/` is taken out by the cut's list and is never in a
tree the scan is given.

The rules, as closed forms:
  words              each listed entry, as its form says.
  writer             a run `NAME <LOCAL@DOMAIN>` on one line, NAME one or more characters other than `<`, `>` and a
                     line feed, taken as long as it runs, the address as the history gate reads an e-mail address; a
                     find unless the whole run equals the rule file's line, byte for byte.
  names              a word is a maximal run of characters `str.isalnum()` admits (a lone surrogate held as one),
                     with `'` and `-` inside a word; each word and each run of two and three words of a line, after
                     NFC normalisation and `str.casefold()`, joined by one blank, is hashed as UTF-8 by sha256 and
                     compared with the rule file's lines. A find is reported by path, line and the line's sha256.
  earlier            a listed name (as `word`); a listed path, alone or followed by `:` and digits, with no ASCII
                     letter, digit, `_`, `-`, `/` or `.` directly before it, and none of the first five, nor a `.`
                     with one of them after it, directly after it;
                     a hex run, bounded by no hex character either side, of 7 or more characters, either case, where
                     the run is a prefix of a listed id or a listed id is a prefix of the run.
  private-history    a listed address, with or without a scheme, `www.`, a `.git` ending, a trailing slash or a slash
                     and any further path, ASCII letters folded, bounded before as a listed path of `earlier` is and
                     after only by a further character of its last name (an ASCII letter, digit, `_` or `-`, or a `.`
                     with one of them after it); the same address in its colon form, the host, a colon and the path,
                     with or without `www.`, bounded so too; the address followed by
                     `/pull/`, `/issues/` or `/actions/runs/` and one or more ASCII digits; a listed repo's
                     `<owner>/<name>` wherever it stands, ASCII letters folded, with or without a `.git` ending and with
                     or without `.wiki` before that ending or alone, bounded before only by a further character of a
                     name (an ASCII letter, digit, `_`, `-` or `.`), so that a slash, a colon or a host before it does
                     not end the match, and after as a listed address is; a bounded hex run of 7 or more characters
                     where the run is a prefix of a listed id or a listed id is a prefix of the run; and every bounded
                     run of exactly 40 hex characters that the asking below finds a commit of either clone. A number
                     sign with digits and no repository before it is no find of this rule; its line is listed for a
                     reader.
  area               a listed form, as `word`. No quotation exception is built.
  workflow           every file under `.github/workflows/` is listed with each value its jobs run on (a `runs-on:`
                     line's value, a flow list `[a, b]` or the `- item` lines below it), each stored value it names
                     by the forge's expression form (`secrets.` or `vars.` inside `${{ }}`), and each line where it
                     chooses a base (a `ref:` key, `git fetch`, `fetch-depth:`, `merge-base`). A find: a run-on value
                     that is not one of the hosted labels in HOSTED_LABELS, or any stored value.
  address            a literal is a find exactly where `iplit.refusals(text)` returns a pair for the line, given as
                     names decodes it, one line at a time, and by no other test; and an address of a service in two
                     closed forms: (1) a scheme (an ASCII letter, then ASCII letters, digits, `+`, `-` or `.`), the
                     three characters `://` and a host (the run after `://` and after any part ending in `@`, up to
                     the first `/`, `:`, `?`, `#`, blank or line end, one character or more), whose host, ASCII
                     letters folded, is not a `home` line of the rule file; (2) a host name a `host` line of the rule
                     file lists, matched as `word` with ASCII letters folded. A bare name with a dot in neither form
                     is no find.
  list-for-a-reader  every line holding a listed word (as `word`) is listed with its path, line, line sha256 and the
                     word; never a find. Listed too, under the word `number-sign`, every line that holds a number
                     sign directly followed by three or more ASCII digits; never a find.
  size               every file of more bytes than the rule file's number is listed with its size; never a find.

The asking: each distinct bounded 40-hex run, lowered, is asked of each clone by `git cat-file -t`; type `commit` in
either is a find; the report gives `asked`, `commit_of_either` and `object_of_neither`. Git runs only on the three
clones named, with no global or system configuration, no replace objects, every transport protocol barred (so no
fetch and no remote helper). A clone that has an alternate object store, read in the clone's common folder (for a
linked work tree, the main repository's folder), is exit 2; a linked work tree whose common folder cannot be told is
exit 2; a shallow clone, whose history is cut, and a partial clone, whose objects are filtered, are exit 2.

The report: one JSON object with exactly the keys schema (`assure-core.open-cut-scan/v1`), commit, tree,
program_sha256 (the running file's bytes), index_sha256, rule_files (rule name to sha256), files_read, bytes_read,
finds_by_rule (each rule that can find, to its count), finds (each {rule, path, line, line_sha256}, sorted), binary
(paths), listed (list-for-a-reader, workflow, size), ids (the three counts of the asking). Paths are tree paths; no
path of the machine stands in it, and no line of a file. It is written whole or not at all: a new file beside --out,
then one rename. Every text printed that came from a file or an argument stands on one line, with control characters
in a code form; no line of a file read is printed.

Exit 0: every rule that can find has no find and every file was read. Exit 1: there is a find. Exit 2: it could not
read what it was given (one line names the cause, and no report is written); any other fault while reading is exit 2
too, the line naming the fault's kind only.

Not established: that the rule files hold every private thing. Work that would establish it: none by this program;
the rule files are the list's owner's and the owner's hand's, and this program finds what it is told to look for.
Not established: that a private fact written in plain words with none of the listed names is found. Work that would
establish it: the read of the public text by someone who wrote none of it.
Not established: that a reference to the private repository written as a bare number is found. Work that would
establish it: a reader's pass over the lines listed under `number-sign`.
Not established: that a service's host written as a bare name, with no scheme and not on the rule file's list, is
found. Work that would establish it: a reader's pass, or the host added to the rule file's list.
Not established: that the hashing of names matches the hash lines' maker in every folding of letters. Work that would
establish it: one row made with the maker's own program when the owner's hand has run it.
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

sys.path.insert(0, str(Path(__file__).resolve().parent))
import iplit  # noqa: E402  the tree's one rule for an address literal

SCHEMA = "assure-core.open-cut-scan/v1"
OPTIONS = ("--repo", "--commit", "--cut-report", "--index", "--index-sha256", "--private-clone", "--product-clone",
           "--out")
FILE_RULES = ("words", "writer", "names", "earlier", "private-history", "area", "list-for-a-reader", "address", "size")
FINDING_RULES = ("words", "writer", "names", "earlier", "private-history", "area", "workflow", "address")
HOSTED_LABELS = frozenset((
    "ubuntu-latest", "ubuntu-24.04", "ubuntu-22.04", "ubuntu-24.04-arm", "ubuntu-22.04-arm",
    "windows-latest", "windows-2025", "windows-2022", "macos-latest", "macos-15", "macos-14", "macos-13"))
WORKFLOW_DIR = b".github/workflows/"

HEX40 = re.compile(r"[0-9a-f]{40}")
HEX64 = re.compile(r"[0-9a-f]{64}")
T_FORM = r"(?![ \t])[^\x00-\x1f\x7f]+(?<![ \t])"
HOST_FORM = r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*"
EMAIL_BODY = rb"[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[A-Za-z][A-Za-z0-9\-]*[A-Za-z]"
WRITER_RUN = re.compile(rb"(?:^|(?<=[<>]))([^<>\n]+) <(" + EMAIL_BODY + rb")>")   # a run starts where NAME can
LINE_FORMS = {
    "words": re.compile(r"(text|word) (" + T_FORM + r")"),
    "writer": re.compile(r"[^<>\n]+ <[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[A-Za-z][A-Za-z0-9\-]*"
                         r"[A-Za-z]>"),
    "names": re.compile(r"[0-9a-f]{64}"),
    "earlier": re.compile(r"(name) (" + T_FORM + r")|(path) ([^\x00-\x20\x7f]+)|(id) ([0-9a-f]{40})"),
    "private-history": re.compile(r"(address) ((?!www\.)" + HOST_FORM + r"(?:/[A-Za-z0-9._-]+)*(?<!\.git))"
                                  r"|(repo) ([A-Za-z0-9-]+/[A-Za-z0-9._-]+)|(id) ([0-9a-f]{7,40})"),
    "area": re.compile(r"(form) (" + T_FORM + r")"),
    "list-for-a-reader": re.compile(r"(word) (" + T_FORM + r")"),
    "address": re.compile(r"(home|host) (" + HOST_FORM + r")"),
    "size": re.compile(r"0|[1-9][0-9]*"),
}
SKIP_LINE = re.compile(r"[ \t]*|#.*")
HEX_RUN = re.compile(rb"(?<![0-9A-Fa-f])[0-9A-Fa-f]{7,}(?![0-9A-Fa-f])")
NUMBER_SIGN = re.compile(rb"#[0-9]{3}")
SCHEME_HOST = re.compile(rb"(?<![A-Za-z0-9+.\-])[A-Za-z][A-Za-z0-9+.\-]*://([^/?#\n \t]*)")
PATH_CHAR_BEFORE = rb"(?<![A-Za-z0-9_/.\-])"
PATH_CHAR_AFTER = rb"(?![A-Za-z0-9_/\-]|\.[A-Za-z0-9_/\-])"
NAME_CHAR_AFTER = rb"(?![A-Za-z0-9_\-]|\.[A-Za-z0-9_\-])"   # an address ends with its last name
NAME_CHAR_BEFORE = rb"(?<![A-Za-z0-9_.\-])"   # a listed repo's owner begins a name; a slash, colon or host may precede
RUNS_ON = re.compile(rb"^([ \t]*)(?:-[ \t]+)?runs-on:[ \t]*(.*)$")
STORED = re.compile(rb"\$\{\{[^}\n]*?\b(?:secrets|vars)\.([A-Za-z_][A-Za-z0-9_]*)")
BASE_CHOICE = re.compile(rb"(?:^|[ \t\-])ref:[ \t]|\bgit[ \t]+fetch\b|\bfetch-depth:|\bmerge-base\b")


class Refused(Exception):
    """Exit 2: what it was given could not be read."""


def code_form(text) -> str:
    """One line: every control character (and a lone surrogate) in a code form."""
    if isinstance(text, bytes):
        text = text.decode("utf-8", "surrogateescape")
    out = []
    for ch in str(text):
        o = ord(ch)
        if o < 0x20 or o == 0x7f or 0x80 <= o <= 0x9f or 0xd800 <= o <= 0xdfff:
            out.append("\\x%02x" % (o - 0xdc00) if 0xdc80 <= o <= 0xdcff else "\\u%04x" % o)
        else:
            out.append(ch)
    return "".join(out)


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def parse_args(argv):
    got = {}
    i = 0
    while i < len(argv):
        a = argv[i]
        if a not in OPTIONS:
            raise Refused("argument not of this program's command line: %s" % code_form(a))
        if a in got:
            raise Refused("option given twice: %s" % a)
        if i + 1 >= len(argv):
            raise Refused("option with no value: %s" % a)
        got[a] = argv[i + 1]
        i += 2
    missing = [o for o in OPTIONS if o not in got]
    if missing:
        raise Refused("missing option: %s" % " ".join(missing))
    if not HEX40.fullmatch(got["--commit"]):
        raise Refused("--commit is not 40 lower-case hex characters")
    if not HEX64.fullmatch(got["--index-sha256"]):
        raise Refused("--index-sha256 is not 64 lower-case hex characters")
    return got


def git_env() -> dict:
    env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "GIT_CONFIG_NOSYSTEM": "1",
           "GIT_CONFIG_GLOBAL": os.devnull, "GIT_NO_REPLACE_OBJECTS": "1", "GIT_TERMINAL_PROMPT": "0",
           "GIT_NO_LAZY_FETCH": "1", "GIT_PROTOCOL_FROM_USER": "0", "GIT_ALLOW_PROTOCOL": "", "LC_ALL": "C"}
    if os.environ.get("HOME"):
        env["HOME"] = os.environ["HOME"]
    return env


GIT_ENV = git_env()


def git(repo: str, *args, data: bytes | None = None, check=True) -> subprocess.CompletedProcess:
    cmd = ["git", "-c", "protocol.allow=never", "-c", "core.fsmonitor=false", "-C", repo, *args]
    env = dict(GIT_ENV, GIT_CEILING_DIRECTORIES=os.path.dirname(os.path.realpath(repo)))
    p = subprocess.run(cmd, input=data, capture_output=True, env=env)
    if check and p.returncode != 0:
        raise Refused("git %s failed in a clone given (exit %d)" % (args[0], p.returncode))
    return p


def common_dir(repo: str, gitdir: Path):
    """The clone's common folder, where its objects stand (for a linked work tree, the main repository's); None where
    it cannot be told."""
    p = git(repo, "rev-parse", "--path-format=absolute", "--git-common-dir", check=False)
    out = p.stdout.rstrip(b"\n")
    if p.returncode != 0 or not out or b"\n" in out:
        return None
    d = Path(os.fsdecode(out))
    return d if d.is_absolute() and d.is_dir() else None


def check_clone(repo: str, what: str):
    p = git(repo, "rev-parse", "--absolute-git-dir", check=False)
    if p.returncode != 0:
        raise Refused("%s is not a git clone" % what)
    gitdir = Path(os.fsdecode(p.stdout.rstrip(b"\n")))
    common = common_dir(repo, gitdir)
    if common is None:
        if (gitdir / "commondir").exists():
            raise Refused("%s is a linked work tree whose common folder cannot be told, which this program does not "
                          "read" % what)
        common = gitdir
    for d in dict.fromkeys((gitdir, common)):
        alt = d / "objects" / "info" / "alternates"
        if alt.exists() and alt.read_bytes().strip():
            raise Refused("%s has an alternate object store, which this program does not read" % what)
    shallow = git(repo, "rev-parse", "--is-shallow-repository").stdout.strip()
    if shallow != b"false" or (gitdir / "shallow").exists() or (common / "shallow").exists():
        raise Refused("%s is a shallow clone, whose history is cut, which this program does not read" % what)
    filtered = False
    keys = git(repo, "config", "--get-regexp",
               r"^(extensions\.partialclone|remote\..*\.(promisor|partialclonefilter))$", check=False).stdout
    for line in keys.split(b"\n"):
        key, sp, value = line.partition(b" ")   # a key with no value has no blank; git reads it as true
        if key and (not key.endswith(b".promisor")
                    or not (sp and value.strip().lower() in (b"", b"false", b"no", b"off", b"0"))):
            filtered = True
    pack = common / "objects" / "pack"
    if filtered or (pack.is_dir() and any(n.endswith(".promisor") for n in os.listdir(pack))):
        raise Refused("%s is a partial clone, whose objects are filtered, which this program does not read" % what)


def read_file(path: str, what: str) -> bytes:
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    except OSError:
        raise Refused("%s cannot be read" % what)
    with os.fdopen(fd, "rb") as f:
        return f.read()


def load_rules(index_path: str, index_sha: str):
    data = read_file(index_path, "the index")
    if sha(data) != index_sha:
        raise Refused("index sha256 differs from --index-sha256")
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        raise Refused("the index is not UTF-8")
    if text and not text.endswith("\n"):
        raise Refused("the index's last line has no line feed")
    named = {}
    for n, line in enumerate(text.split("\n")[:-1] if text else [], 1):
        m = re.fullmatch(r"([0-9a-f]{64})  (.+)", line)
        if not m:
            raise Refused("index line %d is not `<64 hex>  <rule name>`" % n)
        if m.group(2) in named:
            raise Refused("index names a rule twice: %s" % code_form(m.group(2)))
        if m.group(2) not in FILE_RULES:
            raise Refused("index name is no rule's: %s" % code_form(m.group(2)))
        named[m.group(2)] = m.group(1)
    folder = os.path.dirname(os.path.abspath(index_path))
    own = os.path.basename(index_path)
    for entry in sorted(os.listdir(folder)):
        if entry != own and entry not in named:
            raise Refused("a file of the index's folder that the index does not name: %s" % code_form(entry))
    for rule in FILE_RULES:
        if rule not in named:
            raise Refused("rule file absent: %s (not in the index)" % rule)
    rules, shas = {}, {}
    for rule in FILE_RULES:
        raw = read_file(os.path.join(folder, rule), "rule file %s" % rule)
        if sha(raw) != named[rule]:
            raise Refused("rule file sha256 differs from the index: %s" % rule)
        shas[rule] = named[rule]
        try:
            body = raw.decode("utf-8")
        except UnicodeDecodeError:
            raise Refused("rule file %s is not UTF-8" % rule)
        entries = []
        for n, line in enumerate(body.split("\n"), 1):
            if SKIP_LINE.fullmatch(line):
                continue
            m = LINE_FORMS[rule].fullmatch(line)
            if not m:
                raise Refused("rule file %s line %d is not of its form" % (rule, n))
            g = [x for x in m.groups() if x is not None]
            entries.append(tuple(g) if g else (line,))
        if rule in ("writer", "size") and len(entries) != 1:
            raise Refused("rule file %s holds %d lines; it holds one" % (rule, len(entries)))
        rules[rule] = entries
    return data, rules, shas


def word_rx(text: bytes) -> re.Pattern:
    return re.compile(rb"(?<![A-Za-z0-9_])" + re.escape(text.lower()) + rb"(?![A-Za-z0-9_])")


class Matchers:
    def __init__(self, rules):
        enc = lambda s: s.encode("utf-8")
        self.words = []
        for kind, t in rules["words"]:
            self.words.append(word_rx(enc(t)) if kind == "word" else re.compile(re.escape(enc(t).lower())))
        self.writer = enc(rules["writer"][0][0])
        self.names = {e[0] for e in rules["names"]}
        self.earlier_names = [word_rx(enc(t)) for k, t in rules["earlier"] if k == "name"]
        self.earlier_paths = [re.compile(PATH_CHAR_BEFORE + re.escape(enc(t)) + rb"(?::[0-9]+)?" + PATH_CHAR_AFTER)
                              for k, t in rules["earlier"] if k == "path"]
        self.earlier_ids = [t for k, t in rules["earlier"] if k == "id"]
        self.ph_addr, self.ph_num = [], []
        for k, t in rules["private-history"]:
            if k == "address":
                a = re.escape(enc(t).lower())
                head = PATH_CHAR_BEFORE + rb"(?:[a-z][a-z0-9+.\-]*://)?(?:www\.)?" + a
                self.ph_addr.append(re.compile(head + rb"(?:\.git)?" + NAME_CHAR_AFTER))
                host, slash, path = a.partition(b"/")
                if slash:   # the colon form: the host, a colon and the path
                    self.ph_addr.append(re.compile(PATH_CHAR_BEFORE + rb"(?:www\.)?" + host + rb":" + path
                                                   + rb"(?:\.git)?" + NAME_CHAR_AFTER))
                self.ph_num.append(re.compile(head + rb"/(?:pull|issues|actions/runs)/[0-9]+"))
            elif k == "repo":
                self.ph_addr.append(re.compile(NAME_CHAR_BEFORE + re.escape(enc(t).lower())
                                               + rb"(?:\.wiki)?(?:\.git)?" + NAME_CHAR_AFTER))
        self.ph_ids = [t for k, t in rules["private-history"] if k == "id"]
        self.area = [word_rx(enc(t)) for _k, t in rules["area"]]
        self.reader_words = [(t, word_rx(enc(t))) for _k, t in rules["list-for-a-reader"]]
        self.homes = {t.lower().encode("ascii") for k, t in rules["address"] if k == "home"}
        self.hosts = [word_rx(t.encode("ascii")) for k, t in rules["address"] if k == "host"]
        self.size = int(rules["size"][0][0])


def name_hashes(text: str):
    """sha256 of each word and each run of two and three words; a word holding a lone surrogate is never hashed."""
    text = unicodedata.normalize("NFC", text)
    words, cur = [], []
    def is_char(c):
        return c.isalnum() or 0xdc80 <= ord(c) <= 0xdcff
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if is_char(c):
            cur.append(c)
        elif c in "'-" and cur and i + 1 < n and is_char(text[i + 1]):
            cur.append(c)
        elif cur:
            words.append("".join(cur))
            cur = []
        i += 1
    if cur:
        words.append("".join(cur))
    for size in (1, 2, 3):
        for j in range(len(words) - size + 1):
            run = words[j:j + size]
            if any(0xdc80 <= ord(c) <= 0xdcff for w in run for c in w):
                continue
            yield sha(" ".join(w.casefold() for w in run).encode("utf-8"))


def hex_runs(line: bytes):
    """Every bounded hex run of 7 or more characters, lowered."""
    for m in HEX_RUN.finditer(line):
        yield m.group(0).decode("ascii").lower()


def scan_line(line: bytes, mt: Matchers, run40: set):
    """The rules that find in one line (a path is a line too), and the reader's words it holds."""
    hit = set()
    low = line.lower()
    if any(rx.search(low) for rx in mt.words):
        hit.add("words")
    for m in WRITER_RUN.finditer(line):
        if m.group(0) != mt.writer:
            hit.add("writer")
    text = line.decode("utf-8", "surrogateescape")
    if mt.names and any(h in mt.names for h in name_hashes(text)):
        hit.add("names")
    runs = list(hex_runs(line))
    if any(rx.search(low) for rx in mt.earlier_names) or any(rx.search(line) for rx in mt.earlier_paths) \
            or any(i.startswith(r) or r.startswith(i) for r in runs for i in mt.earlier_ids):
        hit.add("earlier")
    if any(rx.search(low) for rx in mt.ph_addr) or any(rx.search(low) for rx in mt.ph_num) \
            or any(i.startswith(r) or r.startswith(i) for r in runs for i in mt.ph_ids):
        hit.add("private-history")
    for r in runs:
        if len(r) == 40:
            run40.add(r)
    if any(rx.search(low) for rx in mt.area):
        hit.add("area")
    if iplit.refusals(text):
        hit.add("address")
    for m in SCHEME_HOST.finditer(line):
        host = m.group(1).rsplit(b"@", 1)[-1].split(b":", 1)[0]
        if host and host.lower() not in mt.homes:
            hit.add("address")
    if any(rx.search(low) for rx in mt.hosts):
        hit.add("address")
    reader = [w for w, rx in mt.reader_words if rx.search(low)]
    if NUMBER_SIGN.search(line):
        reader.append("number-sign")
    return hit, reader, [r for r in runs if len(r) == 40]


def workflow_entry(path: str, data: bytes):
    """A workflow file's runs-on values, stored values and base choices; the finds among them by line."""
    lines = data.split(b"\n")
    runs, stored, bases, finds = [], [], [], set()
    for n, line in enumerate(lines, 1):
        m = RUNS_ON.match(line)
        if m:
            indent, value = len(m.group(1)), m.group(2).split(b" #", 1)[0].strip()
            items = []
            if value.startswith(b"[") and value.endswith(b"]"):
                items = [(n, x.strip().strip(b"'\"")) for x in value[1:-1].split(b",")]
            elif value:
                items = [(n, value.strip(b"'\""))]
            else:
                for k in range(n, len(lines)):
                    mm = re.match(rb"^([ \t]*)-[ \t]+(.*)$", lines[k])
                    if not mm or len(mm.group(1)) <= indent:
                        break
                    items.append((k + 1, mm.group(2).split(b" #", 1)[0].strip().strip(b"'\"")))
            for ln, label in items:
                ok = label.decode("utf-8", "replace") in HOSTED_LABELS
                runs.append({"line": ln, "line_sha256": sha(lines[ln - 1]), "hosted": ok,
                             **({"label": label.decode("ascii")} if ok else {})})
                if not ok:
                    finds.add(ln)
        for s in STORED.finditer(line):
            stored.append({"line": n, "name_sha256": sha(s.group(1))})
            finds.add(n)
        if BASE_CHOICE.search(line):
            bases.append(n)
    return {"path": path, "runs_on": runs, "stored": stored, "base_lines": bases}, \
        [(n, sha(lines[n - 1])) for n in sorted(finds)]


def read_tree(repo: str, commit: str):
    p = git(repo, "ls-tree", "-r", "-z", "--full-tree", commit)
    entries = []
    for ent in p.stdout.split(b"\0"):
        if not ent:
            continue
        meta, path = ent.split(b"\t", 1)
        mode, kind, obj = meta.split(b" ")
        if kind == b"commit" or mode == b"160000":
            raise Refused("the tree holds a submodule entry: %s" % code_form(path))
        if kind != b"blob":
            raise Refused("the tree holds an entry of type %s" % code_form(kind))
        entries.append((path, obj))
    if not entries:
        return []
    batch = git(repo, "cat-file", "--batch", data=b"".join(o + b"\n" for _p, o in entries)).stdout
    out, pos = [], 0
    for path, obj in entries:
        nl = batch.index(b"\n", pos)
        head = batch[pos:nl].split(b" ")
        if len(head) != 3 or head[0] != obj or head[1] != b"blob":
            raise Refused("git cat-file did not give the blob of %s" % code_form(path))
        size = int(head[2])
        out.append((path, batch[nl + 1:nl + 1 + size]))
        pos = nl + 1 + size + 1
    return out


def ask(clones, runs):
    commits, neither = set(), 0
    for r in sorted(runs):
        kinds = []
        for c in clones:
            p = git(c, "cat-file", "-t", r, check=False)
            kinds.append(p.stdout.strip() if p.returncode == 0 else b"")
        if b"commit" in kinds:
            commits.add(r)
        if not any(kinds):
            neither += 1
    return commits, neither


def scan(args):
    for o in ("--repo", "--private-clone", "--product-clone"):
        check_clone(args[o], o)
    repo, commit = args["--repo"], args["--commit"]
    p = git(repo, "cat-file", "-t", commit, check=False)
    if p.returncode != 0 or p.stdout.strip() != b"commit":
        raise Refused("--commit names no commit of --repo")
    tree = git(repo, "rev-parse", commit + "^{tree}").stdout.strip().decode("ascii")
    try:
        report = json.loads(read_file(args["--cut-report"], "the cut's report").decode("utf-8"))
    except (UnicodeDecodeError, ValueError):
        raise Refused("the cut's report is not JSON")
    if not isinstance(report, dict):
        raise Refused("the cut's report is not a JSON object")
    if "refused" in report and report["refused"] != []:
        raise Refused("the cut's report is of a cut that was refused")
    for key in ("cut_commit", "cut_tree"):
        if not isinstance(report.get(key), str) or not HEX40.fullmatch(report[key]):
            raise Refused("the cut's report: the key %s is not 40 lower-case hex" % key)
    if report["cut_commit"] != commit:
        raise Refused("the cut's report names another commit than --commit")
    if report["cut_tree"] != tree:
        raise Refused("the cut's report gives another tree id than the commit's")
    index_bytes, rules, rule_shas = load_rules(args["--index"], args["--index-sha256"])
    mt = Matchers(rules)
    files = read_tree(repo, commit)
    finds = {}     # (rule, path, line) -> line sha256
    pending = []   # (run, path, line, line sha256): asked once every run is known
    run40 = set()
    binary, reader, wf, big = [], [], [], []
    nbytes = 0
    for path_b, data in files:
        path = path_b.decode("utf-8", "surrogateescape")
        nbytes += len(data)
        try:
            data.decode("utf-8")
        except UnicodeDecodeError:
            binary.append(path)
        if len(data) > mt.size:
            big.append({"path": path, "bytes": len(data)})
        if path_b.startswith(WORKFLOW_DIR):
            entry, wfinds = workflow_entry(path, data)
            wf.append(entry)
            for n, s in wfinds:
                finds[("workflow", path, n)] = s
        pieces = data.split(b"\n") if data else []
        if len(pieces) > 1 and pieces[-1] == b"":
            pieces.pop()   # the empty piece after a last line feed is no line
        for n, line in [(0, path_b)] + list(enumerate(pieces, 1)):
            hit, words, r40 = scan_line(line, mt, run40)
            ls = sha(line)
            for rule in hit:
                finds[(rule, path, n)] = ls
            for w in words:
                reader.append({"path": path, "line": n, "line_sha256": ls, "word": w})
            for r in r40:
                pending.append((r, path, n, ls))
    commits, neither = ask([args["--private-clone"], args["--product-clone"]], run40)
    for r, path, n, ls in pending:
        if r in commits:
            finds[("private-history", path, n)] = ls
    found = sorted(({"rule": k[0], "path": k[1], "line": k[2], "line_sha256": v} for k, v in finds.items()),
                   key=lambda f: (f["rule"], f["path"], f["line"], f["line_sha256"]))
    by_rule = {r: sum(1 for f in found if f["rule"] == r) for r in FINDING_RULES}
    doc = {
        "schema": SCHEMA, "commit": commit, "tree": tree,
        "program_sha256": sha(Path(__file__).read_bytes()),
        "index_sha256": sha(index_bytes), "rule_files": rule_shas,
        "files_read": len(files), "bytes_read": nbytes,
        "finds_by_rule": by_rule, "finds": found, "binary": sorted(binary),
        "listed": {"list-for-a-reader": sorted(reader, key=lambda e: (e["path"], e["line"], e["word"])),
                   "workflow": sorted(wf, key=lambda e: e["path"]),
                   "size": sorted(big, key=lambda e: e["path"])},
        "ids": {"asked": len(run40), "commit_of_either": len(commits), "object_of_neither": neither},
    }
    return doc


def write_whole(out: str, doc: dict):
    target = os.path.abspath(out)
    fd, tmp = tempfile.mkstemp(prefix=".open-cut-scan-", dir=os.path.dirname(target))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(json.dumps(doc, indent=1, sort_keys=True) + "\n")
        os.replace(tmp, target)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


def main(argv=None) -> int:
    try:
        args = parse_args(sys.argv[1:] if argv is None else argv)
        doc = scan(args)
    except Refused as e:
        print("open_cut_scan: refused: " + code_form(str(e)))
        return 2
    except Exception as e:   # any other fault while reading is exit 2, named by its kind, never a find
        print("open_cut_scan: refused: the program could not finish reading (%s)" % type(e).__name__)
        return 2
    try:
        write_whole(args["--out"], doc)
    except OSError:
        print("open_cut_scan: refused: the report cannot be written")
        return 2
    total = len(doc["finds"])
    print("open_cut_scan: %d files, %d bytes, %d finds (%s)" % (
        doc["files_read"], doc["bytes_read"], total,
        ", ".join("%s %d" % (r, doc["finds_by_rule"][r]) for r in FINDING_RULES)))
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
