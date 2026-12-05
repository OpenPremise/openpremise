#!/usr/bin/env python3
"""The gate's wrapper of the JavaScript and TypeScript snapshot program: it holds the pinned runtime, the pinned
compiler file and the program to their sums, starts the program once over one stream, and writes one report.

    python3.14 -I -B ci/tools/js_snapshot_run.py --input FILE --document FILE --out FILE

Each flag is given once, as a pair (the flag, then its value); any other form of the command line is usage, exit 2,
before a file is read or written.

What it reads, all from its own copy (the folder two above this file's folder, never the tree a row hands it):
  ci/js/SNAPSHOT-PIN.json     the pin: one object of exactly three members. `runtime` {release, asset, url, sha256,
                              binary, binary_sha256} and `compiler` {release, asset, url, sha256, file, file_sha256},
                              each value a text, each sha256 64 lower-case hex, each url https; `seconds`, a whole
                              number above zero (a truth value is no number). A member given twice, a member more or
                              one fewer, or a value off that form is the refusal `pin`.
  tools/js_snapshot.mjs       the program.
  ci/boundary/BOUNDARY.json   the manifest: its `js_programs` gives the program's digest by the path
                              tools/js_snapshot.mjs; a manifest that gives none (or cannot be read) is `program`.

THE PLACE. The runtime's binary is /opt/js-gate/<binary_sha256>/node and the compiler's file is
/opt/js-gate/<file_sha256>/compiler.js, both computed from the pin; no path of either is taken from an argument or the
environment. Each must be a regular file, with no symbolic link on the way from / to it, owned by root and not
writable by group or others, as must the two folders above it (/opt/js-gate and its digest folder); else the refusal
`runtime` or `compiler`, as it is when the file's bytes are not the pin's sha256.

THE HOLDS, BEFORE ANYTHING IS STARTED, in this order, the first that fails being the run's one refusal: the pin; the
runtime's binary to binary_sha256; the compiler's file to file_sha256; the program's bytes to the manifest's digest;
--input a regular file (no link); --document not standing (a link that stands, dangling or not, stands). The program
the runtime is handed is a copy of the bytes held, written to a private folder of this run, so the bytes started are
the bytes held; the runtime and the compiler file are started and handed by their placed paths.

THE START:  <node> <the program's held copy> <the compiler file's path>
with the --input file as standard input, standard output to the --document file (made new, never replaced), standard
error kept to its first 65536 bytes (the rest read and dropped) and printed after the run on this tool's standard
error, an EMPTY environment, an empty new folder as the working directory, a session of its own, and the pin's
`seconds` as its bound: at the bound the whole session is sent SIGKILL. Once the program has ended the session is sent
SIGKILL too, so that nothing it started outlives the run. The tool refuses no document for its size and holds no
bound on one: the memory a run may take is its caller's to bound.

THE REPORT (--out), one JSON object. `refused`: a list, empty where the program ran to its end and its document was
read; else one item {rule, what}. Where the program ended by an exit of its own, `exit`. Where it ran to its end, an
exit of 0 to 9, and its document was read: `document_sha256` and `document_bytes` (the whole file, trailer included);
`head`: schema, runtime, compiler, compiler_sha256, members, content_bytes, computed_tree as the head line
gives them (null for one it does not give), and kinds_sha256, node_flags_sha256, goals_sha256,
dropped_members_sha256, each the sha256 of that member's canonical JSON (keys sorted, no whitespace, UTF-8; null where
the head gives no such member); `names_sha256` the same sum of the names line's whole object (the line directly before
the trailer that holds the member `names`, else null); `stop` the stop line's object (a line holding the member `stop`)
or null; `input_bytes`; `entries`, one item each other line in document order: path, type, size, blob, mark,
threw_class (each as the line gives it, null where it gives none), records (each record {goal}, or {goal, same_as,
format} where the record holds same_as), and members_unread (one item each record in order: that record's own
members_unread, or null where it holds none, as a cut record).
The document is read as lines: every line ends in a line feed, each is one JSON object (no NaN or Infinity, no member
given twice), the head the first line, at most one names line and one stop line, no entry after the names line, no
lone surrogate in a value the report carries, and the last line exactly {"sha256": <hex>} with <hex> the sha256 of
every byte before that line. A document that is not so is the refusal `document_form`, since the report's sums would then be of nothing.
The tool judges nothing else of the document: its content is the reader's to judge.

EXITS. The program's own exit, 0 to 9, is this tool's exit where the program ran to its end and its document was
read. Every refusal is exit 70, with one line on standard error beginning `js_snapshot_run: refused, ` (then the
rule, a colon and what failed) and its one item in the report:
  pin             the pin file absent, unreadable, or off its form
  runtime         the runtime's binary absent, off the form of THE PLACE, or of other bytes than binary_sha256
  compiler        the compiler's file the same, against file_sha256
  program         the program absent, its sha256 not the manifest's digest, or the manifest gives none
  input           --input absent or no regular file
  document_exists --document stands already
  timed_out       the program still ran at the bound
  signalled       the program ended by a signal
  exit_outside    the program's exit above 9
  document_form   the document is not of the form above
Usage is exit 2 (no report). A report that cannot be written is exit 70 with its line, and no report.

WHAT IT DOES NOT HOLD. What the program does once started: the boundary guard's written form of the program
(ci/tools/boundary.py, J4 to J8) and the two readers' read of its bytes hold that, not this tool. That the runtime
opens no connection: NOT ESTABLISHED (the empty environment and the empty folder close no socket, and the hosted job
that runs the rows has a network). That the files at the place stay the bytes held between the hold and the start:
the place is root-owned and not writable by the runner user, which this tool holds, and no more. That every process
the program starts stays in its session: a process may leave it by a session of its own, and is then not ended here.
"""
import hashlib
import json
import os
import signal
import stat
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

JS_GATE = "/opt/js-gate"
PLACE_OWNER = 0
PIN_REL = "ci/js/SNAPSHOT-PIN.json"
PROGRAM_REL = "tools/js_snapshot.mjs"
MANIFEST_REL = "ci/boundary/BOUNDARY.json"
STDERR_KEEP = 65536
EXIT_REFUSED = 70
EXIT_USAGE = 2
FLAGS = ("--input", "--document", "--out")
RUNTIME_KEYS = ("release", "asset", "url", "sha256", "binary", "binary_sha256")
COMPILER_KEYS = ("release", "asset", "url", "sha256", "file", "file_sha256")
HEAD_PLAIN = ("schema", "runtime", "compiler", "compiler_sha256", "members", "content_bytes", "computed_tree")
HEAD_SUMMED = ("kinds", "node_flags", "goals", "dropped_members")
ENTRY_PLAIN = ("path", "type", "size", "blob", "mark", "threw_class")
HEX = set("0123456789abcdef")
USAGE = "usage: python3.14 -I -B ci/tools/js_snapshot_run.py --input FILE --document FILE --out FILE"


class Refused(Exception):
    def __init__(self, rule: str, what: str):
        super().__init__(rule)
        self.rule, self.what = rule, what


class FormFault(Exception):
    pass


def own_root() -> Path:
    return Path(os.path.abspath(__file__)).parent.parent.parent


def hex64(v) -> bool:
    return isinstance(v, str) and len(v) == 64 and set(v) <= HEX


def no_twice(pairs):
    obj = {}
    for k, v in pairs:
        if k in obj:
            raise FormFault(f"a member given twice ({k!r})")
        obj[k] = v
    return obj


def no_constant(word):
    raise FormFault(f"a number that is no number ({word})")


def strict_json(data: bytes):
    """One JSON value from UTF-8 bytes: no member given twice, no NaN or Infinity; FormFault otherwise."""
    try:
        text = data.decode("utf-8")
        return json.loads(text, object_pairs_hook=no_twice, parse_constant=no_constant)
    except (UnicodeDecodeError, ValueError) as e:
        raise FormFault(str(e).splitlines()[0] if str(e) else type(e).__name__)


def canon(obj) -> bytes:
    """Canonical JSON (keys sorted, no whitespace, UTF-8); a lone surrogate is a FormFault."""
    try:
        return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    except UnicodeEncodeError:
        raise FormFault("a text holds a lone surrogate")


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


# -- the command line

def parse_args(argv: list):
    if len(argv) != 2 * len(FLAGS):
        return None
    got = {}
    for i in range(0, len(argv), 2):
        flag, val = argv[i], argv[i + 1]
        if flag not in FLAGS or flag in got or val == "" or val.startswith("-"):
            return None
        got[flag] = val
    return got if set(got) == set(FLAGS) else None


# -- the holds

def read_pin(root: Path) -> dict:
    p = root / PIN_REL
    try:
        raw = p.read_bytes()
    except FileNotFoundError:
        raise Refused("pin", f"the pin file {PIN_REL} is absent")
    except OSError as e:
        raise Refused("pin", f"the pin file {PIN_REL} cannot be read ({e.strerror})")
    try:
        pin = strict_json(raw)
    except FormFault as e:
        raise Refused("pin", f"the pin file is not one JSON object: {e}")
    if not isinstance(pin, dict) or set(pin) != {"runtime", "compiler", "seconds"}:
        raise Refused("pin", "the pin is not one object of exactly runtime, compiler and seconds")
    for part, keys, sums in (("runtime", RUNTIME_KEYS, ("sha256", "binary_sha256")),
                             ("compiler", COMPILER_KEYS, ("sha256", "file_sha256"))):
        v = pin[part]
        if not isinstance(v, dict) or set(v) != set(keys):
            raise Refused("pin", f"the pin's {part} is not an object of exactly {', '.join(keys)}")
        for k in keys:
            if not isinstance(v[k], str) or not v[k]:
                raise Refused("pin", f"the pin's {part}.{k} is not a text")
        for k in sums:
            if not hex64(v[k]):
                raise Refused("pin", f"the pin's {part}.{k} is not 64 lower-case hex")
        if not v["url"].startswith("https://"):
            raise Refused("pin", f"the pin's {part}.url is not https")
    s = pin["seconds"]
    if type(s) is not int or s < 1:
        raise Refused("pin", "the pin's seconds is not a whole number above zero")
    return pin


def hold_placed(rule: str, path: str, digest: str):
    """THE PLACE: a regular file, no link from / on the way, it and its two folders root-owned and not writable by
    group or others, its bytes of `digest`."""
    parts = Path(path).parts
    cur = Path(parts[0])
    for i, part in enumerate(parts[1:], 1):
        cur = cur / part
        try:
            st = os.lstat(cur)
        except FileNotFoundError:
            raise Refused(rule, f"{path} is absent")
        except OSError as e:
            raise Refused(rule, f"{path} cannot be read ({e.strerror})")
        if stat.S_ISLNK(st.st_mode):
            raise Refused(rule, f"{cur} on the way to {path} is a symbolic link")
        last = i == len(parts) - 1
        if last and not stat.S_ISREG(st.st_mode):
            raise Refused(rule, f"{path} is no regular file")
        if i >= len(parts) - 3:   # the place's folder, its digest folder, the file
            if st.st_uid != PLACE_OWNER:
                raise Refused(rule, f"{cur} is not owned by root")
            if st.st_mode & (stat.S_IWGRP | stat.S_IWOTH):
                raise Refused(rule, f"{cur} is writable by group or others")
    try:
        with open(path, "rb", opener=lambda p, f: os.open(p, f | os.O_NOFOLLOW)) as f:
            h = hashlib.sha256()
            for chunk in iter(lambda: f.read(1 << 20), b""):
                h.update(chunk)
    except OSError as e:
        raise Refused(rule, f"{path} cannot be read ({e.strerror})")
    if h.hexdigest() != digest:
        raise Refused(rule, f"{path} is of other bytes than its pinned sha256")


def hold_program(root: Path) -> bytes:
    try:
        raw = (root / MANIFEST_REL).read_bytes()
        m = strict_json(raw)
    except (OSError, FormFault):
        raise Refused("program", f"the manifest {MANIFEST_REL} cannot be read as JSON")
    jp = m.get("js_programs") if isinstance(m, dict) else None
    want = jp.get(PROGRAM_REL) if isinstance(jp, dict) else None
    if not hex64(want):
        raise Refused("program", f"the manifest's js_programs gives no digest for {PROGRAM_REL}")
    p = root / PROGRAM_REL
    try:
        if not stat.S_ISREG(os.lstat(p).st_mode):
            raise Refused("program", f"{PROGRAM_REL} is no regular file")
        with open(p, "rb", opener=lambda q, f: os.open(q, f | os.O_NOFOLLOW)) as f:
            data = f.read()
    except FileNotFoundError:
        raise Refused("program", f"{PROGRAM_REL} is absent")
    except OSError as e:
        raise Refused("program", f"{PROGRAM_REL} cannot be read ({e.strerror})")
    if sha(data) != want:
        raise Refused("program", f"{PROGRAM_REL}'s sha256 is not the digest the manifest gives")
    return data


def open_input(path: str) -> int:
    try:
        st = os.lstat(path)
    except FileNotFoundError:
        raise Refused("input", "--input is absent")
    except OSError as e:
        raise Refused("input", f"--input cannot be read ({e.strerror})")
    if not stat.S_ISREG(st.st_mode):
        raise Refused("input", "--input is no regular file")
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    except OSError as e:
        raise Refused("input", f"--input cannot be opened ({e.strerror})")
    if not stat.S_ISREG(os.fstat(fd).st_mode):
        os.close(fd)
        raise Refused("input", "--input is no regular file")
    return fd


def open_document(path: str) -> int:
    try:
        os.lstat(path)
        raise Refused("document_exists", "--document stands already")
    except FileNotFoundError:
        pass
    try:
        return os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o644)
    except FileExistsError:
        raise Refused("document_exists", "--document stands already")
    except OSError as e:
        raise Refused("document_exists", f"--document cannot be made new ({e.strerror})")


# -- the run

def end_session(pgid: int):
    try:
        os.killpg(pgid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass


def run_program(node: str, program: bytes, compiler: str, in_fd: int, doc_fd: int, seconds: int):
    """Returns (returncode or None at the bound, the kept standard error)."""
    with tempfile.TemporaryDirectory(prefix="js-snapshot-run-") as top:
        os.chmod(top, 0o700)
        held = os.path.join(top, "program")
        os.mkdir(held, 0o700)
        work = os.path.join(top, "work")
        os.mkdir(work, 0o700)
        prog = os.path.join(held, "js_snapshot.mjs")
        with open(prog, "xb") as f:
            f.write(program)
        os.chmod(prog, 0o400)
        proc = subprocess.Popen([node, prog, compiler], stdin=in_fd, stdout=doc_fd, stderr=subprocess.PIPE,
                                env={}, cwd=work, start_new_session=True, close_fds=True)
        kept = bytearray()

        def drain():
            while True:
                b = proc.stderr.read(65536)
                if not b:
                    return
                room = STDERR_KEEP - len(kept)
                if room > 0:
                    kept.extend(b[:room])

        t = threading.Thread(target=drain, daemon=True)
        t.start()
        try:
            rc = proc.wait(timeout=seconds)
        except subprocess.TimeoutExpired:
            end_session(proc.pid)
            proc.wait()
            rc = None
        end_session(proc.pid)
        t.join(timeout=5)
        proc.stderr.close()
    return rc, bytes(kept)


# -- the document, read as lines

def read_document(path: str) -> dict:
    whole, before = hashlib.sha256(), hashlib.sha256()
    got = {"head": None, "names": None, "stop": None, "entries": []}
    prev = None
    nbytes = n = 0
    with open(path, "rb") as f:
        for line in f:
            n += 1
            nbytes += len(line)
            whole.update(line)
            if not line.endswith(b"\n"):
                raise FormFault(f"line {n} does not end in a line feed")
            if prev is not None:
                before.update(prev[0])
                take(prev[1], n - 1, got)
            try:
                obj = strict_json(line[:-1])
            except FormFault as e:
                raise FormFault(f"line {n} is not JSON: {e}")
            if not isinstance(obj, dict):
                raise FormFault(f"line {n} is not a JSON object")
            prev = (line, obj)
    if prev is None:
        raise FormFault("the document is empty")
    if n < 2:
        raise FormFault("the document is one line: no head before its trailer")
    trailer = prev[1]
    if set(trailer) != {"sha256"} or not hex64(trailer["sha256"]):
        raise FormFault("the last line is not exactly {\"sha256\": <64 hex>}")
    if trailer["sha256"] != before.hexdigest():
        raise FormFault("the trailer's sha256 is not the sha256 of the bytes before it")
    stop = got["stop"]
    if stop is not None:
        canon(stop)
    return {"document_sha256": whole.hexdigest(), "document_bytes": nbytes, "head": head_report(got["head"]),
            "names_sha256": sha(canon(got["names"])) if got["names"] is not None else None, "stop": stop,
            "entries": got["entries"]}


def take(obj: dict, n: int, got: dict):
    """A line that is not the last: line 1 the head; a line holding `names` the names line; one holding `stop` the
    stop line; any other an entry (none after the names line)."""
    if n == 1:
        got["head"] = obj
    elif "names" in obj:
        if got["names"] is not None:
            raise FormFault(f"line {n} is a second names line")
        got["names"] = obj
    elif "stop" in obj:
        if got["stop"] is not None:
            raise FormFault(f"line {n} is a second stop line")
        got["stop"] = obj
    else:
        if got["names"] is not None:
            raise FormFault(f"line {n} stands after the names line")
        got["entries"].append(entry_report(obj, n))


def head_report(h: dict) -> dict:
    out = {k: h.get(k) for k in HEAD_PLAIN}
    for k in HEAD_SUMMED:
        out[k + "_sha256"] = sha(canon(h[k])) if k in h else None
    canon(out)
    return out


def entry_report(e: dict, n: int) -> dict:
    out = {k: e.get(k) for k in ENTRY_PLAIN}
    recs = e.get("records")
    if recs is not None and not isinstance(recs, list):
        raise FormFault(f"line {n}: records is not a list")
    out["records"], out["members_unread"] = [], []
    for r in recs or []:
        if not isinstance(r, dict):
            raise FormFault(f"line {n}: a record is not an object")
        if "same_as" in r:
            out["records"].append({"goal": r.get("goal"), "same_as": r.get("same_as"), "format": r.get("format")})
        else:
            out["records"].append({"goal": r.get("goal")})
        out["members_unread"].append(r.get("members_unread"))
    canon(out)
    return out


# -- main

def write_report(path: str, report: dict) -> bool:
    try:
        with open(path, "w", encoding="utf-8") as f:
            f.write(json.dumps(report, indent=1, sort_keys=True, ensure_ascii=False) + "\n")
        return True
    except OSError as e:
        print(f"js_snapshot_run: refused, out: the report cannot be written ({e.strerror})", file=sys.stderr)
        return False


def refuse(out: str, report: dict, rule: str, what: str) -> int:
    report["refused"] = [{"rule": rule, "what": what}]
    print(f"js_snapshot_run: refused, {rule}: {what}", file=sys.stderr)
    write_report(out, report)
    return EXIT_REFUSED


def main(argv: list) -> int:
    a = parse_args(argv)
    if a is None:
        print(USAGE, file=sys.stderr)
        return EXIT_USAGE
    out = a["--out"]
    report = {"refused": []}
    root = own_root()
    in_fd = doc_fd = None
    try:
        pin = read_pin(root)
        node = f"{JS_GATE}/{pin['runtime']['binary_sha256']}/node"
        compiler = f"{JS_GATE}/{pin['compiler']['file_sha256']}/compiler.js"
        hold_placed("runtime", node, pin["runtime"]["binary_sha256"])
        hold_placed("compiler", compiler, pin["compiler"]["file_sha256"])
        program = hold_program(root)
        in_fd = open_input(a["--input"])
        input_bytes = os.fstat(in_fd).st_size
        doc_fd = open_document(a["--document"])
    except Refused as r:
        for fd in (in_fd, doc_fd):
            if fd is not None:
                os.close(fd)
        return refuse(out, report, r.rule, r.what)
    try:
        rc, err = run_program(node, program, compiler, in_fd, doc_fd, pin["seconds"])
    finally:
        os.close(in_fd)
        os.close(doc_fd)
    if err:
        sys.stderr.write(err.decode("utf-8", errors="replace"))
        if not err.endswith(b"\n"):
            sys.stderr.write("\n")
    if rc is None:
        return refuse(out, report, "timed_out", f"the program still ran at the bound of {pin['seconds']} seconds")
    if rc < 0:
        return refuse(out, report, "signalled", f"the program ended by signal {-rc}")
    report["exit"] = rc
    if rc > 9:
        return refuse(out, report, "exit_outside", f"the program's exit {rc} is above 9")
    try:
        doc = read_document(a["--document"])
    except FormFault as e:
        return refuse(out, report, "document_form", str(e))
    except OSError as e:
        return refuse(out, report, "document_form", f"the document cannot be read ({e.strerror})")
    report.update(doc)
    report["input_bytes"] = input_bytes
    if not write_report(out, report):
        return EXIT_REFUSED
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
