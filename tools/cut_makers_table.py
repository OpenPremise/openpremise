"""The cut of the tree's one table of built makers (kernel/src/trunk/BUILT-MAKERS.json) to the kind files it is handed:
exactly the table's lines whose kind a handed kind file declares, each line the table's bytes, in the table's order,
the table's other members as the table has them, with a JSON report of what was kept and left out.

    python3.14 -I -B tools/cut_makers_table.py --table T --kinds K [--kinds K ...] --out O --report R

Flags come as pairs, each value a path: --table once, --kinds once for each kind file (one or more), --out once and
--report once, in any order; O and R must not exist. Any other argument list is the usage refusal.

The table is read AS TEXT, never parsed and written again: its head (every line up to and including the one line that
opens `lines`), one text line a kind (an object whose `kind` is a text, then a comma on every line but the last), and
its tail (the line that closes `lines` and every line after it). The text must parse as a JSON object of exactly the
members schema, note and lines, no key twice, and its lines must be, in order, the objects of `lines`. Each kind file
is read as JSON for the ids of its `kinds` and nothing else. The cut is the head, then each kept line (the table's
bytes but for its last comma, set so that every kept line but the last ends with one), then the tail: every byte
outside the kept lines' commas is the table's.

Before the cut is written the tool checks it: every line of it is a line of the table, byte for byte but for the
comma, and its head and tail are the table's (self_check_line); no line of the table whose kind a handed file declares
is missing (self_check_missing); its lines stand in the table's order and in strictly increasing kind ID byte
order, as required by the kernel (self_check_order); it parses as JSON and its
schema and note equal the table's (self_check_line). A cut that fails one is not written.

The report at R is one JSON object, keys sorted, one line feed last: schema, table_sha256, kinds_sha256 (in the order
handed; null where a file was not read), and on success cut_sha256, cut_bytes, lines, kept (in the cut's order),
left_out (the table's kinds not kept, in the table's order) and declared_on_no_line (kinds a handed file declares that
stand on no line of the table, in the order handed); on a refusal, refusal (the code) and none of the success members.

A refusal is one line on standard error, its code and then words, and exit 2; nothing is written at O, and R is
written where it can be, holding the code. The codes, in the order they are tested: usage (R is not written);
report_exists (R is not written); out_unwritable where R cannot be created (R is not written); out_exists;
table_unreadable (T cannot be read, is not UTF-8 or is not JSON with no key twice); table_shape (a member besides the
three or one missing, a text not of head, one line a kind and tail, a line that is not one kind's, a kind on two
lines); kinds_unreadable (a K cannot be read, is not UTF-8 or is not JSON with no key twice); kinds_shape (not an
object, no list `kinds`, an item with no id, an id that is not a text, an id twice in one file); kind_in_two_files;
cut_empty (no line kept); self_check_line; self_check_missing; self_check_order; out_unwritable (O cannot be written,
or R cannot be written after it, when O is removed again). On success it prints one line and exits 0.

What it does not do: it names no profile and takes a kind's name from nowhere but a handed kind file; it imports and
runs nothing of the kernel and checks nothing the kernel's own load of a kind file checks but the ids; it opens no
file but T and each K, and writes nowhere but O and R. Stdlib only."""
from __future__ import annotations

import hashlib
import json
import os
import re
import sys

SCHEMA = "assure-core.tools.cut-makers-table/v1"
MEMBERS = ("schema", "note", "lines")
FLAGS = ("--table", "--kinds", "--out", "--report")
OPEN_LINES = re.compile(r'\s*"lines"\s*:\s*\[')
CLOSE_LINES = re.compile(r"\s*\](,?)")
KIND_LINE = re.compile(r"(\s*)(\{.*\})(,?)")


class Refused(Exception):
    """A refusal of the tool's own: its code and its words."""

    def __init__(self, code, words):
        super().__init__(code, words)
        self.code, self.words = code, words


def no_repeats(pairs):
    out = {}
    for k, v in pairs:
        if k in out:
            raise ValueError("the key %r stands twice" % k)
        out[k] = v
    return out


def parse_args(argv):
    """The four flags as pairs; None for any other argument list."""
    if not argv or len(argv) % 2:
        return None
    got = {"--table": [], "--kinds": [], "--out": [], "--report": []}
    for i in range(0, len(argv), 2):
        flag, value = argv[i], argv[i + 1]
        if flag not in got or not value or value in FLAGS:
            return None
        got[flag].append(value)
    if [len(got[f]) for f in ("--table", "--out", "--report")] != [1, 1, 1] or not got["--kinds"]:
        return None
    return got["--table"][0], got["--kinds"], got["--out"][0], got["--report"][0]


def read_bytes(path):
    with open(path, "rb") as f:
        return f.read()


def read_table(raw):
    """(head lines, [(kind, text of the line without its comma)], tail lines) of the table's text."""
    try:
        text = raw.decode("utf-8")
        doc = json.loads(text, object_pairs_hook=no_repeats)
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("table_unreadable", "the table is not UTF-8 JSON with no key twice (%s)" % str(e)[:80])
    if not isinstance(doc, dict) or set(doc) != set(MEMBERS):
        raise Refused("table_shape", "the table is not an object of exactly the members schema, note and lines")
    if not isinstance(doc["lines"], list):
        raise Refused("table_shape", "the table's lines is not a list")
    ls = text.split("\n")
    opens = [i for i, t in enumerate(ls) if OPEN_LINES.fullmatch(t)]
    if len(opens) != 1:
        raise Refused("table_shape", "the table's text has not one line that opens lines")
    a = opens[0]
    closes = [i for i in range(a + 1, len(ls)) if CLOSE_LINES.fullmatch(ls[i])]
    if not closes:
        raise Refused("table_shape", "the table's text has no line that closes lines")
    z = closes[0]
    body = ls[a + 1:z]
    if len(body) != len(doc["lines"]):
        raise Refused("table_shape", "a line that is not one kind's: the table's lines are not one text line a kind")
    rows, seen = [], {}
    for i, line in enumerate(body):
        m = KIND_LINE.fullmatch(line)
        where = "line %d of the table" % (a + 2 + i)
        if not m or (m.group(3) == ",") != (i < len(body) - 1):
            raise Refused("table_shape", "a line that is not one kind's: %s" % where)
        try:
            obj = json.loads(m.group(2), object_pairs_hook=no_repeats)
        except (ValueError, RecursionError):
            raise Refused("table_shape", "a line that is not one kind's: %s" % where)
        if not isinstance(obj, dict) or not isinstance(obj.get("kind"), str) or obj != doc["lines"][i]:
            raise Refused("table_shape", "a line that is not one kind's: %s" % where)
        kind = obj["kind"]
        if kind in seen:
            raise Refused("table_shape", "a kind on two lines: lines %d and %d of the table" % (seen[kind], a + 2 + i))
        seen[kind] = a + 2 + i
        rows.append((kind, line[:-1] if m.group(3) else line))
    return doc, ls[:a + 1], rows, ls[z:]


def read_kinds(raw, n):
    """The ids of one kind file's `kinds`, in its order."""
    try:
        doc = json.loads(raw.decode("utf-8"), object_pairs_hook=no_repeats)
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("kinds_unreadable", "kind file %d is not UTF-8 JSON with no key twice (%s)" % (n, str(e)[:80]))
    if not isinstance(doc, dict) or not isinstance(doc.get("kinds"), list):
        raise Refused("kinds_shape", "kind file %d has no list kinds" % n)
    ids = []
    for j, k in enumerate(doc["kinds"]):
        if not isinstance(k, dict) or "id" not in k:
            raise Refused("kinds_shape", "kind file %d: item %d of kinds has no id" % (n, j))
        if not isinstance(k["id"], str):
            raise Refused("kinds_shape", "kind file %d: item %d of kinds has an id that is not a text" % (n, j))
        if k["id"] in ids:
            raise Refused("kinds_shape", "kind file %d declares %s twice" % (n, json.dumps(k["id"])))
        ids.append(k["id"])
    return ids


def make_cut(head, rows, tail, declared):
    kept = [(i, kind, t) for i, (kind, t) in enumerate(rows) if kind in declared]
    if not kept:
        raise Refused("cut_empty", "no line of the table has a kind a handed file declares")
    body = [t + ("," if n < len(kept) - 1 else "") for n, (_, _, t) in enumerate(kept)]
    return "\n".join(head + body + tail).encode("utf-8"), kept


def self_check(cut, doc, head, rows, tail, declared):
    """C5 over the cut's own bytes, before it is written."""
    ls = cut.decode("utf-8").split("\n")
    nh, nt = len(head), len(tail)
    if len(ls) < nh + nt or ls[:nh] != head or ls[len(ls) - nt:] != tail:
        raise Refused("self_check_line", "the cut's head or tail is not the table's")
    body = ls[nh:len(ls) - nt]
    table_lines = [t for _, t in rows]
    at = []
    for n, line in enumerate(body):
        bare = line[:-1] if line.endswith(",") else line
        if bare not in table_lines or line.endswith(",") != (n < len(body) - 1):
            raise Refused("self_check_line", "line %d of the cut is not a line of the table" % (nh + 1 + n))
        at.append(table_lines.index(bare))
    for i, (kind, _) in enumerate(rows):
        if kind in declared and i not in at:
            raise Refused("self_check_missing", "the table's line of kind %s is not in the cut" % json.dumps(kind))
    if any(at[n] >= at[n + 1] for n in range(len(at) - 1)):
        raise Refused("self_check_order", "the cut's lines do not stand in the table's order")
    kinds = [rows[index][0].encode("utf-8") for index in at]
    if any(left >= right for left, right in zip(kinds, kinds[1:])):
        raise Refused("self_check_order", "the cut's kind ids are out of byte order")
    try:
        c = json.loads(cut.decode("utf-8"), object_pairs_hook=no_repeats)
    except ValueError:
        raise Refused("self_check_line", "the cut does not parse as JSON")
    if not isinstance(c, dict) or any(c.get(m) != doc[m] for m in ("schema", "note")):
        raise Refused("self_check_line", "the cut's schema or note is not the table's")


def dump(report):
    return (json.dumps(report, sort_keys=True, indent=1, ensure_ascii=False) + "\n").encode("utf-8")


def main(argv):
    args = parse_args(argv)
    if args is None:
        print("usage: cut_makers_table refused, the arguments are not --table T, --kinds K (one or more), --out O and "
              "--report R as pairs", file=sys.stderr)
        return 2
    tp, kps, op, rp = args
    try:
        rf = open(rp, "xb")
    except FileExistsError:
        print("report_exists: cut_makers_table refused, the report path exists", file=sys.stderr)
        return 2
    except OSError as e:
        print("out_unwritable: cut_makers_table refused, the report cannot be created (%s)" % e.strerror,
              file=sys.stderr)
        return 2
    report = {"schema": SCHEMA, "table_sha256": None, "kinds_sha256": [None] * len(kps)}
    written = False
    try:
        try:
            traw = read_bytes(tp)
            report["table_sha256"] = hashlib.sha256(traw).hexdigest()
        except OSError:
            traw = None
        kraws = []
        for n, kp in enumerate(kps):
            try:
                kraws.append(read_bytes(kp))
                report["kinds_sha256"][n] = hashlib.sha256(kraws[-1]).hexdigest()
            except OSError:
                kraws.append(None)
        if os.path.lexists(op):
            raise Refused("out_exists", "the out path exists")
        if traw is None:
            raise Refused("table_unreadable", "the table cannot be read")
        doc, head, rows, tail = read_table(traw)
        declared, owner = [], {}
        for n, kraw in enumerate(kraws, 1):
            if kraw is None:
                raise Refused("kinds_unreadable", "kind file %d cannot be read" % n)
            for kid in read_kinds(kraw, n):
                if kid in owner:
                    raise Refused("kind_in_two_files", "%s is declared by kind files %d and %d"
                                  % (json.dumps(kid), owner[kid], n))
                owner[kid] = n
                declared.append(kid)
        cut, kept = make_cut(head, rows, tail, set(declared))
        self_check(cut, doc, head, rows, tail, set(declared))
        try:
            with open(op, "xb") as f:
                written = True
                f.write(cut)
        except FileExistsError:
            written = False
            raise Refused("out_exists", "the out path exists")
        except OSError as e:
            raise Refused("out_unwritable", "the cut cannot be written (%s)" % e.strerror)
        on_lines = {kind for kind, _ in rows}
        report.update({
            "cut_sha256": hashlib.sha256(cut).hexdigest(), "cut_bytes": len(cut), "lines": len(kept),
            "kept": [kind for _, kind, _ in kept],
            "left_out": [kind for kind, _ in rows if kind not in owner],
            "declared_on_no_line": [kid for kid in declared if kid not in on_lines],
        })
        try:
            rf.write(dump(report))
            rf.close()
        except (OSError, UnicodeError) as e:
            raise Refused("out_unwritable", "the report cannot be written (%s); the cut is removed"
                          % (getattr(e, "strerror", None) or type(e).__name__))
    except Refused as r:
        if written:
            try:
                os.remove(op)
            except OSError:
                pass
        print("%s: cut_makers_table refused, %s" % (r.code, r.words), file=sys.stderr)
        for k in ("cut_sha256", "cut_bytes", "lines", "kept", "left_out", "declared_on_no_line"):
            report.pop(k, None)
        report["refusal"] = r.code
        try:
            rf.seek(0)
            rf.truncate()
            rf.write(dump(report))
            rf.close()
        except (OSError, ValueError):
            pass
        return 2
    print("cut_makers_table: cut written, %d of %d lines kept, sha256 %s" % (len(kept), len(rows), report["cut_sha256"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
