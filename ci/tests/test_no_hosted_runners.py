#!/usr/bin/env python3
"""Require literal ubuntu-latest for every workflow job, using a strict YAML subset.

The public gate refuses unsupported syntax, expressions, runner groups, runner lists
and reusable workflow calls. It accepts shared step anchors because they cannot set
a job's runner. The parser rejects duplicate keys and unrecognized structure.
"""
import argparse
import re
import sys
from pathlib import Path

KEY = re.compile(r"[A-Za-z0-9_-]+")
ANCHOR = re.compile(r"[A-Za-z0-9_-]+")
BLOCK = re.compile(r"[|>][+-]?")
PLAIN_START_REFUSED = set("[]{}&*!|>'\"%@`?,:#")


class Unread(Exception):
    """The file holds a form this reader does not read whole: a refusal of the file."""


def strip_comment(v):
    """The value with a comment taken off (a # at the start or after a blank, outside quotes)."""
    q = None
    i = 0
    while i < len(v):
        c = v[i]
        if q == '"':
            if c == "\\":
                i += 2
                continue
            if c == '"':
                q = None
        elif q == "'":
            if c == "'":
                if v[i + 1:i + 2] == "'":
                    i += 2
                    continue
                q = None
        elif c in "'\"" and (i == 0 or v[i - 1] in " [,"):
            q = c
        elif c == "#" and (i == 0 or v[i - 1] == " "):
            return v[:i].rstrip()
        i += 1
    return v.rstrip()


def quoted(v):
    """A quoted scalar closed on its line, as its text; anything after the closing quote refuses."""
    q = v[0]
    i, out = 1, []
    while i < len(v):
        c = v[i]
        if q == '"' and c == "\\":
            # an escape is decoded by YAML (\x75 is u, \u007b is {), so a label read raw would not be the label the
            # forge reads: no escape is read here, every one refused
            raise Unread("a double-quoted scalar holding a backslash escape")
        if c == q:
            if q == "'" and v[i + 1:i + 2] == "'":
                out.append("'")
                i += 2
                continue
            if v[i + 1:].strip():
                raise Unread("text after a closing quote")
            return "".join(out)
        out.append(c)
        i += 1
    raise Unread("a quoted scalar not closed on its line (a multi-line scalar)")


def scalar(v, where):
    """A single-line scalar value: quoted, or plain of a form that cannot read as anything else."""
    if v[0] in "'\"":
        return quoted(v)
    if v[0] in PLAIN_START_REFUSED or v.startswith("- ") or v == "-":
        raise Unread("%s starts with %r, a form this reader does not read" % (where, v[0]))
    if ": " in v or v.endswith(":"):
        raise Unread("%s would read as a mapping" % where)
    return v


def flow_list(v):
    """A flow list closed on its line, its items scalars."""
    if not v.endswith("]"):
        raise Unread("a flow list not closed on its line")
    body, items, cur, q, i = v[1:-1], [], [], None, 0
    while i < len(body):
        c = body[i]
        if q:
            if q == '"' and c == "\\":
                raise Unread("a double-quoted item holding a backslash escape in a flow list")
            cur.append(c)
            if q == "'" and c == "'" and body[i + 1:i + 2] == "'":
                cur.append("'")
                i += 2
                continue
            if c == q:
                q = None
        elif c in "'\"":
            if "".join(cur).strip():
                raise Unread("a quote inside an unquoted item of a flow list")
            q = c
            cur.append(c)
        elif c in "[]{}":
            raise Unread("a flow list that holds a list or a mapping")
        elif c == ",":
            items.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    if q:
        raise Unread("a quoted item not closed in a flow list")
    last = "".join(cur).strip()
    if last or items:
        items.append(last)
    if any(not x for x in items):
        raise Unread("an empty item in a flow list")
    return [scalar(x, "an item of a flow list") for x in items]


def read(text):
    """{job: [(form, value), ...]} for the jobs under the top-level jobs: key; Unread where any line is outside the
    reader's forms. A job's list holds one entry per runs-on key it names."""
    for n, c in enumerate(text):
        if c == "\ufeff":
            raise Unread("a byte-order mark")
    lines = text.split("\n")
    # stack of open nodes: (indent, kind, keys seen) with kind "map" or "seq"
    stack = [(0, "map", set())]
    pending = None          # the indent where a nested node must start, after `key:` with no value; None if none
    block = None            # (key indent, text indent or None) while inside a block scalar
    no_deeper = None        # after `key: value` or `- value`: a deeper line would continue that scalar
    path = []               # (indent, key) of the keys above the current line
    steps_anchors = set()
    jobs = {}
    top_jobs = 0
    for ln, raw in enumerate(lines, 1):
        where = "line %d" % ln
        if block is not None:
            ki, ti = block
            stripped = raw.strip(" ")
            if stripped == "":
                continue
            ind = len(raw) - len(raw.lstrip(" "))
            if ti is None and ind > ki:
                if ind != ki + 2:
                    raise Unread("%s: a block scalar's text at indent %d, not %d" % (where, ind, ki + 2))
                block = (ki, ind)
                ti = ind
            if ti is not None and ind >= ti:
                if any(c in raw for c in "\r\t\x85\u2028\u2029") or any(ord(c) < 32 or ord(c) == 127 for c in raw):
                    raise Unread("%s: a tab, a carriage return, a control byte or a YAML line break in a block scalar" % where)
                continue
            if ind > ki:
                raise Unread("%s: a line inside a block scalar less indented than its text" % where)
            block = None
        if any(ord(c) < 32 or ord(c) == 127 or c in "\x85\u2028\u2029" for c in raw):
            raise Unread("%s: a tab, a carriage return, a control byte or a YAML line break" % where)
        body = raw.lstrip(" ")
        if body == "" or body.startswith("#"):
            continue
        if any(ord(c) > 126 for c in strip_comment(body)):
            raise Unread("%s: a byte outside printable ASCII" % where)
        ind = len(raw) - len(body)
        if ind == 0 and (body.startswith("---") or body.startswith("...") or body.startswith("%")):
            raise Unread("%s: a document marker or a directive" % where)
        if no_deeper is not None and ind > no_deeper:
            raise Unread("%s: a scalar continued on a further line (a multi-line scalar)" % where)
        no_deeper = None
        dash = body.startswith("- ") or body == "-"
        if pending is not None:
            if ind > pending - 2 and ind != pending:
                raise Unread("%s: an indent of %d, where its node starts at %d" % (where, ind, pending))
            if ind == pending:
                stack.append((ind, "seq" if dash else "map", set()))
            pending = None
        while stack and stack[-1][0] > ind:
            stack.pop()
        while path and path[-1][0] >= ind:
            path.pop()
        if not stack or stack[-1][0] != ind:
            raise Unread("%s: an indent of %d that opens no node and closes to none" % (where, ind))
        top_ind, kind, seen = stack[-1]
        if dash:
            if kind != "seq":
                raise Unread("%s: a list item where a mapping's key stands" % where)
            rest = body[2:] if body != "-" else ""
            if rest == "":
                raise Unread("%s: a list item with nothing on its line" % where)
            if rest.startswith(" "):
                raise Unread("%s: a list item with more than one space after its dash" % where)
            under_runs_on = len(path) == 3 and path[0][1] == "jobs" and path[2][1] == "runs-on" and path[2][0] == 4
            m = re.match(r"([A-Za-z0-9_-]+):( |$)", rest)
            if m and under_runs_on:
                raise Unread("%s: a mapping as an item of a runs-on list" % where)
            if m:
                stack.append((ind + 2, "map", set()))
                ind += 2
                body = rest
                seen = stack[-1][2]
                kind = "map"
            else:
                v = strip_comment(rest)
                if not v:
                    raise Unread("%s: a list item whose value is empty (a comment alone)" % where)
                if v[0] == "[":
                    flow_list(v)
                else:
                    scalar(v, "%s: a list item" % where)
                no_deeper = ind
                if under_runs_on:
                    jobs[path[1][1]][-1][1].append(scalar(v, where) if v[0] != "[" else v)
                continue
        if kind != "map":
            raise Unread("%s: a mapping's key where a list item stands" % where)
        if body[0] in "'\"?{[&*!<":
            raise Unread("%s: a key that is quoted, complex, a flow form, a tag, an anchor or a merge (%r)" % (where, body[0]))
        m = re.match(r"([A-Za-z0-9_-]+):(.*)$", body)
        if not m or (m.group(2) and not m.group(2).startswith(" ")):
            raise Unread("%s: no plain key of letters, digits, _ and - followed by `:`" % where)
        key, v = m.group(1), strip_comment(m.group(2).strip(" "))
        if key in seen:
            raise Unread("%s: the key %s twice in one mapping" % (where, key))
        seen.add(key)
        depth = [k for _, k in path]
        path.append((ind, key))
        in_jobs = len(depth) >= 1 and depth[0] == "jobs"
        if ind == 0 and key == "jobs":
            top_jobs += 1
            if v:
                raise Unread("%s: the top-level jobs: key with a value on its line" % where)
        if in_jobs and len(depth) == 1:
            if ind != 2:
                raise Unread("%s: a job at indent %d, not 2" % (where, ind))
            if v:
                raise Unread("%s: the job %s with a value on its line, not a mapping two spaces in" % (where, key))
            jobs[key] = []
        if in_jobs and len(depth) == 2 and key == "runs-on":
            if ind != 4:
                raise Unread("%s: runs-on at indent %d, not 4" % (where, ind))
            jobs[depth[1]].append(["block", []] if v == "" else ["value", v])
        steps_key = in_jobs and len(depth) == 2 and key == "steps" and ind == 4
        if v.startswith("&") or v.startswith("*"):
            name = v[1:]
            if not steps_key or not ANCHOR.fullmatch(name):
                raise Unread("%s: an anchor or an alias (%s) outside a job's steps: key" % (where, v))
            if v[0] == "&":
                steps_anchors.add(name)
                v = ""
            else:
                if name not in steps_anchors:
                    raise Unread("%s: the alias *%s names no anchor of a job's steps" % (where, name))
                no_deeper = ind
                continue
        if v == "":
            pending = ind + 2
            continue
        if BLOCK.fullmatch(v):
            block = (ind, None)
            continue
        if v[0] == "[":
            flow_list(v)
        else:
            scalar(v, "%s: the value of %s" % (where, key))
        no_deeper = ind
    if top_jobs != 1:
        raise Unread("%s top-level jobs: keys, not one" % top_jobs)
    return jobs


def verdict(entries):
    """Return a refusal reason unless the job selects the exact approved runner."""
    if len(entries) != 1:
        return "one literal runs-on is required per job"
    form, value = entries[0]
    if form != "value" or value.startswith("["):
        return "runs-on must be the single label ubuntu-latest"
    label = quoted(value) if value[0] in "'\"" else value
    if label != "ubuntu-latest":
        return "runs-on must be the single label ubuntu-latest"
    return None


def check(root):
    files = sorted(p for p in (Path(root) / ".github" / "workflows").glob("*") if p.suffix in (".yml", ".yaml"))
    njobs = refused = 0
    for f in files:
        try:
            jobs = read(f.read_bytes().decode("utf-8"))
        except (OSError, UnicodeDecodeError, Unread) as e:
            refused += 1
            print("HOSTED %s -: cannot be read whole, so nothing of it passes: %s" % (f.name, e))
            continue
        except Exception as e:   # a fault of the reader itself is a refusal of the file, never a pass or a crash
            refused += 1
            print("HOSTED %s -: the reader failed on it (%s), so nothing of it passes" % (f.name, type(e).__name__))
            continue
        if not jobs:
            refused += 1
            print("HOSTED %s -: no job under its jobs: key" % f.name)
            continue
        for job, entries in jobs.items():
            njobs += 1
            try:
                why = verdict(entries)
            except Unread as e:
                why = "runs-on cannot be read: %s" % e
            except Exception as e:
                why = "the reader failed on runs-on (%s)" % type(e).__name__
            if why:
                refused += 1
                print("HOSTED %s %s: %s" % (f.name, job, why))
    print("public-runner-policy: %d jobs in %d files; refused %d" % (njobs, len(files), refused))
    return 0 if files and njobs and not refused else 1


GOOD = "on: push\njobs:\n  ok:\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo\n"
CASES = [
    ("approved runner", {"x.yml": GOOD}, 0),
    ("approved quoted runner", {"x.yml": GOOD.replace("ubuntu-latest", "'ubuntu-latest'")}, 0),
    ("wrong runner", {"x.yml": GOOD.replace("ubuntu-latest", "ubuntu-24.04")}, 1),
    # (name, {file: text}, expected exit)
    ("hosted single", {"x.yml": "jobs:\n  a:\n    runs-on: ubuntu-24.04\n"}, 1),
    ("hosted in a list", {"x.yml": "jobs:\n  a:\n    runs-on: [self-hosted, ubuntu-latest]\n"}, 1),
    ("windows", {"x.yml": "jobs:\n  a:\n    runs-on: windows-2022\n"}, 1),
    ("macos block list", {"x.yml": "jobs:\n  a:\n    runs-on:\n      - macos-14\n"}, 1),
    ("self-hosted alone as a word", {"x.yml": "jobs:\n  a:\n    runs-on: self-hosted\n"}, 1),
    ("list lacking self-hosted", {"x.yml": "jobs:\n  a:\n    runs-on: [linux, openpremise]\n"}, 1),
    ("expression", {"x.yml": "jobs:\n  a:\n    runs-on: ${{ matrix.os }}\n"}, 1),
    ("mapping", {"x.yml": "jobs:\n  a:\n    runs-on:\n      group: big\n"}, 1),
    ("no runs-on", {"x.yml": "jobs:\n  a:\n    uses: org/repo/.github/workflows/x.yml@v1\n"}, 1),
    ("second job hosted", {"x.yml": "jobs:\n  a:\n    runs-on: [self-hosted, linux]\n  b:\n    runs-on: 'ubuntu-22.04'  # c\n"}, 1),
    ("flow list", {"x.yml": "on: push\njobs:\n  a:\n    runs-on: [self-hosted, linux, openpremise]  # x\n    steps: []\n"}, 1),
    ("block list", {"x.yml": "jobs:\n  a:\n    timeout-minutes: 5\n    runs-on:\n      - self-hosted\n      - linux\n"}, 1),
    ("quoted labels", {"x.yml": "jobs:\n  a:\n    runs-on: [\"self-hosted\", 'linux']\n"}, 1),
    ("a step's runs-on text is not the job's", {"x.yml": "jobs:\n  a:\n    runs-on: [self-hosted]\n    steps:\n      - run: \"echo 'runs-on: ubuntu-24.04'\"\n"}, 1),
    ("no job at all", {"x.yml": "on: push\n"}, 1),
    # the second read of 9926f849, its refutation 1: each a valid workflow whose job runs on ubuntu-24.04
    ("1A four-space indent, beside a good file", {"good.yml": GOOD, "extra.yml":
        "on: push\njobs:\n    hosted:\n        runs-on: ubuntu-24.04\n        steps:\n            - run: echo\n"}, 1),
    ("1B quoted job key", {"good.yml": GOOD, "x.yml":
        "on: push\njobs:\n  'hosted':\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("1C multi-line quoted scalar with a line at column 0, hiding the next job", {"x.yml":
        "on: push\njobs:\n  ok:\n    runs-on: [self-hosted, linux, openpremise]\n    steps:\n      - run: \"echo\nx: y\n        \"\n"
        "  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("1D flow-style jobs mapping", {"good.yml": GOOD, "x.yml":
        "on: push\njobs: { hosted: { runs-on: ubuntu-24.04, steps: [ { run: echo } ] } }\n"}, 1),
    ("1E expression in a flow list", {"x.yml":
        "on: push\njobs:\n  a:\n    strategy:\n      matrix:\n        os: [ubuntu-24.04]\n"
        "    runs-on: [self-hosted, \"${{ matrix.os }}\"]\n    steps:\n      - run: echo\n"}, 1),
    ("1F expression in a block list", {"x.yml":
        "on: push\njobs:\n  a:\n    strategy:\n      matrix:\n        os: [ubuntu-24.04]\n"
        "    runs-on:\n      - self-hosted\n      - ${{ matrix.os }}\n    steps:\n      - run: echo\n"}, 1),
    ("1G expression of a hosted image in a flow list", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, \"${{ 'ubuntu-24.04' }}\"]\n    steps:\n      - run: echo\n"}, 1),
    ("1H anchor on jobs", {"good.yml": GOOD, "x.yml":
        "on: push\njobs: &all\n  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("1I tag on jobs", {"good.yml": GOOD, "x.yml":
        "on: push\njobs: !!map\n  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("1J quoted top-level jobs key", {"good.yml": GOOD, "x.yml":
        "on: push\n\"jobs\":\n  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("1K a step's multi-line quoted scalar holding a runs-on line (one file)", {"x.yml":
        "jobs:\n  a:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: \"echo\n    runs-on: [self-hosted, linux, openpremise]\n        \"\n"}, 1),
    # the re-read of a830de0f: two spaces after a dash, an empty item, a mapping in runs-on, and YAML escapes
    ("a hidden job behind a two-space item and a block scalar (double quotes)", {"x.yml":
        "on: push\njobs:\n  ok:\n    runs-on: [self-hosted, linux, openpremise]\n    strategy:\n      matrix:\n        x:\n"
        "          -  \"hello\ndummy: |\n  world\"\n  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("a hidden job behind a two-space item and a block scalar (single quotes)", {"x.yml":
        "on: push\njobs:\n  ok:\n    runs-on: [self-hosted, linux, openpremise]\n    strategy:\n      matrix:\n        x:\n"
        "          -  'hello\ndummy: |\n  world'\n  hosted:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("a hosted label after a dash and two spaces", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      -  ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("a flow list after a dash and two spaces", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      -  [ubuntu-24.04]\n    steps:\n      - run: echo\n"}, 1),
    ("an anchored label after a dash and two spaces", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      -  &x ubuntu-24.04\n    steps:\n      - run: echo\n"}, 1),
    ("a list item that is a comment alone", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      - # comment\n    steps:\n      - run: echo\n"}, 1),
    ("a mapping as an item of runs-on", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      - foo: bar\n    steps:\n      - run: echo\n"}, 1),
    ("an escaped hosted label in a flow list", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, \"\\x75buntu-24.04\"]\n    steps:\n      - run: echo\n"}, 1),
    ("an escaped hosted label in a block list", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on:\n      - self-hosted\n      - \"\\x75buntu-latest\"\n    steps:\n      - run: echo\n"}, 1),
    ("an escaped expression in a flow list", {"x.yml":
        "on: push\njobs:\n  a:\n    strategy:\n      matrix:\n        os: [ubuntu-24.04]\n"
        "    runs-on: [self-hosted, \"\\x24{{ matrix.os }}\"]\n    steps:\n      - run: echo\n"}, 1),
    ("an escaped expression in a block list", {"x.yml":
        "on: push\njobs:\n  a:\n    strategy:\n      matrix:\n        os: [ubuntu-24.04]\n"
        "    runs-on:\n      - self-hosted\n      - \"$\\u007b{ matrix.os }}\"\n    steps:\n      - run: echo\n"}, 1),
    ("an escaped hyphen in a hosted label", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, \"ubuntu\\x2d24.04\"]\n    steps:\n      - run: echo\n"}, 1),
    ("a double quote inside an unquoted flow-list item hiding a hosted label", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, a \", ubuntu-24.04, b \"]\n    steps:\n      - run: echo\n"}, 1),
    ("a single quote inside an unquoted flow-list item hiding a hosted label", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, a ', ubuntu-24.04, b ']\n    steps:\n      - run: echo\n"}, 1),
    ("a double quote inside an unquoted flow-list item hiding a nested list", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, a \", [ubuntu-24.04], b \"]\n    steps:\n      - run: echo\n"}, 1),
    ("a space-padded hosted label in runs-on", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, \" ubuntu-24.04\"]\n    steps:\n      - run: echo\n"}, 1),
    ("an empty label in runs-on", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, \"\"]\n    steps:\n      - run: echo\n"}, 1),
    # more forms the reader refuses, and the two it reads that model-word.yml and the block scalars need
    ("runs-on named twice", {"x.yml": "jobs:\n  a:\n    runs-on: ubuntu-24.04\n    runs-on: [self-hosted, linux]\n"}, 1),
    ("a job named twice", {"x.yml": "jobs:\n  a:\n    runs-on: [self-hosted]\n  a:\n    runs-on: [self-hosted]\n"}, 1),
    ("a file that gives no job, beside a good file", {"good.yml": GOOD, "x.yml": "on: push\njobs:\n"}, 1),
    ("a file that is not UTF-8, beside a good file", {"good.yml": GOOD, "x.yml": "jobs:\n  a:\n    runs-on: [self-hosted]\n# \udcff\n"}, 1),
    ("a tab", {"x.yml": "jobs:\n  a:\n\truns-on: [self-hosted]\n"}, 1),
    ("a carriage return", {"x.yml": "jobs:\r\n  a:\r\n    runs-on: [self-hosted]\r\n"}, 1),
    ("a document marker", {"x.yml": "---\njobs:\n  a:\n    runs-on: [self-hosted]\n"}, 1),
    ("a multi-line plain scalar", {"x.yml": "jobs:\n  a:\n    runs-on: [self-hosted]\n    name: one\n      two\n"}, 1),
    ("a merge key", {"x.yml": "jobs:\n  a:\n    <<: {runs-on: ubuntu-24.04}\n"}, 1),
    ("an alias outside steps", {"x.yml": "x: &h ubuntu-24.04\njobs:\n  a:\n    runs-on: *h\n"}, 1),
    ("a three-space indent", {"x.yml": "jobs:\n   a:\n     runs-on: [self-hosted]\n"}, 1),
    ("a line between a block scalar's key and its text", {"x.yml":
        "jobs:\n  a:\n    runs-on: [self-hosted]\n    steps:\n      - run: |\n          echo\n         runs-on: ubuntu-24.04\n"}, 1),
    ("a job's steps written once under an anchor and aliased", {"x.yml":
        "on: push\njobs:\n  a:\n    runs-on: [self-hosted, linux]\n    steps: &s\n      - run: |\n          echo one\n\n          echo two\n"
        "  b:\n    runs-on: [self-hosted, linux, b]\n    steps: *s\n"}, 1),
    ("a block scalar at the top, and comments at every indent", {"x.yml":
        "# c\nenv:\n  A: |\n    jobs:\n      x:\n        runs-on: ubuntu-24.04\n  B: >-\n    one\n    two\njobs:\n  # c\n  a:\n    # c\n"
        "    runs-on: [self-hosted, linux]  # c\n    if: github.ref == 'refs/heads/main'\n"}, 1),
]


def selftest():
    import contextlib
    import io
    import tempfile
    bad = 0
    for name, files, want in CASES:
        with tempfile.TemporaryDirectory() as d:
            w = Path(d) / ".github" / "workflows"
            w.mkdir(parents=True)
            for fname, text in files.items():
                (w / fname).write_bytes(text.encode("utf-8", "surrogateescape"))
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                got = check(d)
        ok = got == want
        bad += not ok
        last = buf.getvalue().strip().splitlines()
        print("%s %s: exit %d, expected %d%s" % ("CASE-OK" if ok else "CASE-DIFFERS", name, got, want,
                                                  "" if ok or not last else " (%s)" % " | ".join(last)))
    print("no-hosted-runners selftest: %d cases, differs %d" % (len(CASES), bad))
    return 1 if bad else 0


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args()
    sys.exit(selftest() if a.selftest else check(a.root))
