#!/usr/bin/env python3
"""REBUILD-001 P0-3: the ORACLE-COMP-1 comparator for a separate tree (a port of the old repository's
tools/ci/readings_compare.py compare half). It compares two reading sets, the old core's and the new tree's, read
from the same sealed inputs, and prints counts and opaque diff ids; nothing else leaves the host.

    python3 -I -B oracle/compare.py --manifest SET-MANIFEST.json --old OLD_DIR --new NEW_DIR [--rerun NEW2_DIR]
                                    [--provenance oracle/PROVENANCE-FIELDS.json] [--truth TRUTH.json]
                                    [--out REPORT.json] [--detail HOST_ONLY.json]

Inputs
  SET-MANIFEST.json  R1's pack for one set: {"set": id, "class": "pinned"|"gated", "held_out": bool,
                     "inputs": [{"id": ..., "sha256": ...}, ...]}; its own sha256 is in every report.
  OLD_DIR, NEW_DIR   one envelope per input: <dir>/<input id>.json, written by the old core at main's pinned sha and by
                     the new tree at its pinned commit (the runners' contract, in the spec); an input with no file on
                     one side is a difference ("absent").
  --rerun NEW2_DIR   the new tree's second run over the same inputs (R4: each set runs twice); any difference between
                     NEW_DIR and NEW2_DIR is counted as nondeterminism and fails the run.
  PROVENANCE-FIELDS  the pinned list (nine dotted fields and one pinned file). Each is reported old -> new and never
                     compared.
  TRUTH.json         planted ground truth for C1's named exception: {"<input id>": {"<row id>": "<true status>"}}.

Comparison
  1. Per-run values are dropped: every check_id at any depth, and each build record's timing.wall_s / timing.cpu_s.
  2. Provenance: the listed fields are removed from both sides; a field whose value moved is reported old -> new.
  3. Certificates: every `certificate` and `certificate_status` key at any depth is projected out of the compare and
     counted for C3 (certified rows / decided rows; certified claims / total claims, the claim id being the theorem
     name's `Claims.<id>.` segment when present).
  4. The rest is compact JSON in its own key order (no whitespace, UTF-8; keys are NOT sorted (S-6), since sorted keys
     would hide an order difference in the served bytes) and must be byte-identical (C1).
     A difference is one diff id per differing leaf, and one per object whose keys are the same but in another order:
     sha256 over (set, input id, path, sha256(old), sha256(new)), the path an RFC 6901 JSON Pointer (
     route-path keys such as "/users/{id}" are escaped, never re-parsed); no path or value leaves the host.
  5. C1's named exception: a row whose only change is undecided -> a decided status that equals TRUTH and whose
     certificate is VERIFIED (below) passes C1 and is named (its id), not diffed.
  6. A set marked for private evaluation reports counts only, including the count of withheld diff IDs.

C3 is Lean-verified, not self-reported. --verified names the oracle seat's own
re-check of the new readings' certificates (run_oracle.py emits each certificate's Lean and runs ci/tools/lean_check.py
on it): {theorem name: statement sha256} for every theorem that passed. A row's certificate counts as verified only when
its `theorem` is in that map and, when it carries `statement_sha256`, the hashes agree. The envelope's own figure is
reported as `claimed`; C3 and the named exception use only verified certificates.

The four faking tactics of TARGET v1.2 §8 each fail:
  T1 hard-coding the old hash: --computed gives the harness's own extraction-closure digest per input (sha256 over the
     sorted "<path> <sha256>" lines of every new-tree file the producer opened, observed by strace in run_oracle.py); a
     new envelope whose `extractor.closure_sha256` differs from it is a difference, whatever value it claims.
  T2 keeping a dead file only to hash it: closure_gate() holds the observed reach per profile to the declared closure
     (ORACLE-PIN.json `closures`): a declared file no input reached (`unreached -<path>`) or a reached file not declared
     (`undeclared +<path>`) fails the run.
  T3 leaving identity out of READINGS: a provenance field the old envelope carries must be present in the new one; a
     missing one is a difference (`<identity left out>`).
  T4 whitelisting digests silently: the provenance file must have the pinned sha256 (--provenance-sha, from
     ORACLE-PIN.json); any other list is refused (exit 2), so no field can be added to the never-compared list quietly.

A set is never passed over nothing. The manifest may name `expected_inputs`, the number of inputs the set must have (an
int >= 1); the report records it (null when the manifest has none). A set with 0 inputs always fails, with or without
expected_inputs, and a set with fewer inputs than its expected_inputs fails; the C1 line then names the set and both
counts. A manifest without expected_inputs is otherwise judged as before. expected_inputs is read only from the
--manifest file (on the host, the gate copy's pinned set manifest, never the checkout's); no other file, argument or
environment variable sets it.

Before the form test the manifest's bytes are read whole and given to read_manifest(), the one reading of a
manifest's bytes in this command and in oracle/public_compare.py: they are decoded as strict UTF-8, with no byte order
mark (a leading U+FEFF is refused by the parse), and the text is parsed by json.loads; bytes that are not UTF-8, and a
text the parser refuses with a ValueError or, at any depth, a RecursionError, are the refusal "the manifest is not one
JSON object whose inputs is a list of objects", the form's first refusal below. No other error is caught there.
The manifest's form, a closed set, is held here by manifest_form() and nowhere else; this command and
oracle/public_compare.py call it, compare() does not. The manifest is one JSON object, its `inputs` a list, each item
an object. Its `set` is a text of 1 to 64 characters, the first an ASCII lowercase letter or a digit, the rest ASCII
lowercase letters, digits, underscores or hyphens. Each item's `id` is a text of 1 to 64 characters, the first an ASCII
letter or a digit, the rest ASCII letters, digits, full stops, underscores or hyphens, and no two items' ids are equal
once their ASCII letters are lowered. They are tested in that order, the items in list order, and the first failure
is the refusal. main() tests the form after the manifest is parsed and before expected_inputs, the provenance file or
any reading is read; a manifest that read_manifest() refuses, or of another form, is a bad manifest, exit 2, with no
report written, and its line names which part failed and, for an item, its place in the list counted from 0, never its
id's text.
Not established: that an item's `sha256` and `old_sha256` are held to a form (this command does not read them;
oracle/public_compare.py compares them as texts with digests it computes, and neither reaches a path). Work that
would establish it: a unit that holds them to a form.
Not established: that the sealed comparison driver (oracle/run_oracle.py) holds the same form. Work that would
establish it: the same form test, called by that driver before it reads a set.

The named classes (claim-form documents only). A document whose `schema` is CLAIM_FORM states fact rows in named
groups under `facts` (each row an object with a string `key`, unique in its group, and a string `file`; a field is one
top-level member of a row), gap rows in the list `gaps` (each {"kind", "scope"}, the scope exactly one of {"file"},
{"group", "key"} or {"group", "key", "field"}), and served rows in `rows` as above, an undecided one naming the gap rows
it rests on in `rests_on` (a list of gaps). Where both documents of an input are of that form, rows are matched by
group and key (fact rows), by scope (gap rows) and by id (served rows), never by place in a list, and every differing
row gets one label: a class of CLASS_TABLE or `outside`. Fact rows are labelled first, from the gaps alone; gap rows
next, from the labels of the fact rows each TOUCHES (a row it covers, or a row one of whose fields it covers); served
rows last; so no label depends on the order rows are read. A place is gapped on both sides where a gap of each side
covers it; a gap whose place lies inside another's does not cover that place. Every labelled row is then taken out of
both documents, the rows of each keyed group put in key order, and what is left of the two written as canon() writes
a document: where the two differ, the input counts one row `outside` more. Only then, and only for such an input, are
the kinds of NO_ROW_KINDS found, by undoing: each named kind has one rewriting, applied in NO_ROW_KINDS's order, and a
kind is found where its rewriting changes a remainder; `other bytes` where the two still differ after every one. The
kinds report and decide nothing: the count outside is set before they are looked for, by code that does not call them. A
document is not of that form where its schema is another; `facts` is absent or not an object, or a group in it not a
list; `gaps` is absent or not a list; `rows` is present and not a list (absent, null and [] are alike); a fact row has
no string `key` or `file`, or a key is twice in one group; a gap is of another shape (not exactly {"kind", "scope"},
a scope not one of the three), or two gaps share one place, whatever their kinds; a served row is not an object or has
no `id`, or an id is twice; or a `rests_on` is not a list of gaps. Where either document is not of the form, no class
applies: each diff id is one row `outside`, and a differing input counts at least one; an input absent on a side is one.
The report gives, on every report, the inputs compared under the form (`claim_form_inputs`), the rows `outside` and the
inputs with one, each class figure's rows and inputs, the counts by gap kind of the first two classes, the sha256 of
CLASS_TABLE's compact JSON, and for each kind of NO_ROW_KINDS the inputs in which it was found. Of the inputs in which
both documents are of the form, the rows, each a group and a key, that no fact row of either document states and over
which a row gap or a field gap stands, in either document, are counted once each, with the inputs that hold one. An
input with a document on each side, exactly one of them of the form, is counted under `claim_form_old_only_inputs` or
`claim_form_new_only_inputs` and by no class. An input in which neither document is of the form is in none of the three
counts; with `absent`, the inputs absent on a side, it is the inputs compared less the three. None of this changes the
pass, the count of identical inputs, the line printed or any other report key.

Exit 0 when the set has at least one input and at least its expected_inputs, C1 holds for every input and the rerun is
identical; 1 otherwise; 2 on a bad manifest or provenance file. A bad manifest is one that cannot be read, one whose
bytes did not parse (read_manifest() refused them) as well as one that parsed and is not of the form above, and one
whose expected_inputs is present but not an int >= 1.
Stdlib only."""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

SCHEMA = "rebuild.oracle-compare/v1"
HOLDING = ("holds", "met", "proven")
FAILING = ("fails", "violated", "disproven")
DECIDED = HOLDING + FAILING
UNDECIDED = ("unknown", "not_evaluated", "missing_premise", "missing_method", "representation", "undecided")
CERT_KEYS = ("certificate", "certificate_status")
CLAIM_FORM = "rebuild.claim-form-projection/v1"
# The named classes, one literal: each class's name and its sentence, and the gap kinds a new-side gap may be of.
# Nothing in it is computed; the report gives the sha256 of its compact JSON, so a run names the list it ran under.
CLASS_TABLE = {
    "classes": [
        {"name": "new-side-gap",
         "sentence": "The new reader says, by a typed gap, that it did not read something the old reader read."},
        {"name": "new-word-undecided",
         "sentence": "The new reader gives no verdict, for a stated gap, where the old reader gave one."},
        {"name": "new-word-decided",
         "sentence": "The new reader decides a requirement the old reader left undecided; the comparison does not say "
                     "the decision is right."},
        {"name": "new-side-reads",
         "sentence": "The new reader states a fact where the old reader refused to read; the comparison does not say "
                     "the fact is right."},
    ],
    "admitted_gap_kinds": ["past-stated-cap"],
}


def sha(b):
    return hashlib.sha256(b if isinstance(b, bytes) else b.encode("utf-8")).hexdigest()


def canon(node):
    """Compact JSON in the document's own key order (S-6: order is part of the served bytes)."""
    return json.dumps(node, sort_keys=False, separators=(",", ":"), ensure_ascii=False)


def ptr(path, key):
    """RFC 6901 JSON Pointer step: `~` -> `~0`, `/` -> `~1`, so a route-path key such as
    "/users/{id}" is one unambiguous step and never collides with nested objects."""
    return "%s/%s" % (path, str(key).replace("~", "~0").replace("/", "~1"))


def order_diffs(a, b, path=""):
    """(pointer#key-order, old key list, new key list) for every object whose key sets agree but whose key order
    differs (S-6). The nodes travel with the path, so nothing is ever re-navigated by parsing a path."""
    out = []
    if isinstance(a, dict) and isinstance(b, dict):
        if set(a) == set(b) and list(a) != list(b):
            out.append(((path or "") + "#key-order", list(a), list(b)))
        for k in a:
            if k in b:
                out += order_diffs(a[k], b[k], ptr(path, k))
    elif isinstance(a, list) and isinstance(b, list):
        for i, (x, y) in enumerate(zip(a, b)):
            out += order_diffs(x, y, ptr(path, i))
    return out


def _walk_drop(node, path, keys, taken):
    """Remove every value whose key path ends with one of `keys`, recording it in `taken`. An object the removal itself
    empties (non-empty before, empty after) is removed too: a provenance field one side nests in an object the other
    side lacks (the new tree's extractor.closure_sha256) must not leave an empty object behind as a difference."""
    if isinstance(node, dict):
        for k in list(node):
            here = path + (str(k),)
            if any(here[-len(key):] == key for key in keys):
                taken["/".join(here)] = node.pop(k)
            else:
                was = isinstance(node[k], dict) and bool(node[k])
                _walk_drop(node[k], here, keys, taken)
                if was and node[k] == {}:
                    node.pop(k)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            _walk_drop(v, path + ("[%d]" % i,), keys, taken)


def split(doc, provenance):
    """(content, provenance values, certificate values) of one envelope."""
    doc = json.loads(json.dumps(doc))
    _walk_drop(doc, (), [("check_id",)], {})
    records = (doc.get("build") or {}).get("records") if isinstance(doc, dict) else None
    if isinstance(records, dict):
        for rec in records.values():
            timing = rec.get("timing") if isinstance(rec, dict) else None
            if isinstance(timing, dict):
                timing.pop("wall_s", None)
                timing.pop("cpu_s", None)
    prov, cert = {}, {}
    _walk_drop(doc, (), [tuple(k.split(".")) for k in provenance], prov)
    _walk_drop(doc, (), [(k,) for k in CERT_KEYS], cert)
    return doc, prov, cert


def leaves(node, path=""):
    """(JSON Pointer, value) for every leaf, empty containers included; "" is the whole document."""
    if isinstance(node, dict):
        if not node:
            yield path, {}
        for k in node:
            yield from leaves(node[k], ptr(path, k))
    elif isinstance(node, list):
        if not node:
            yield path, []
        for i, v in enumerate(node):
            yield from leaves(v, ptr(path, i))
    else:
        yield path, node


def rows_of(doc):
    """{row id: (status, row)} for the envelope's rows (top-level `rows` list of objects with `id` and `status`)."""
    out = {}
    for r in (doc.get("rows") or []) if isinstance(doc, dict) else []:
        if isinstance(r, dict) and r.get("id") is not None:
            out[str(r["id"])] = (r.get("status"), r)
    return out


def claim_of(name):
    parts = str(name or "").split(".")
    return parts[parts.index("Claims") + 1] if "Claims" in parts[:-1] else None


def is_verified(cert, verified):
    if not isinstance(cert, dict) or verified is None:
        return False
    name = cert.get("theorem")
    if name not in verified:
        return False
    want = cert.get("statement_sha256")
    return want is None or want == verified[name]


def certificates(cert_values, verified):
    """(claimed certified rows, verified certified rows, rows asked, verified claim ids) from one side's projected
    certificate values; a row's status and certificate share their parent path."""
    claimed, ver, asked, claims = 0, 0, 0, set()
    for path, v in cert_values.items():
        if path.endswith("certificate_status"):
            asked += 1
            claimed += v == "certified"
            cert = cert_values.get(path[: -len("certificate_status")] + "certificate")
            if v == "certified" and is_verified(cert, verified):
                ver += 1
                if claim_of(cert.get("theorem")):
                    claims.add(claim_of(cert.get("theorem")))
    return claimed, ver, asked, claims


def closure_gate(declared, observed):
    """TARGET §8 T2: per profile, the observed reach must equal the declared closure."""
    problems = []
    for profile in sorted(set(declared) | set(observed)):
        d, o = set(declared.get(profile, [])), set(observed.get(profile, []))
        problems += ["CLOSURE %s unreached -%s" % (profile, p) for p in sorted(d - o)]
        problems += ["CLOSURE %s undeclared +%s" % (profile, p) for p in sorted(o - d)]
    return problems


def named_exception(set_id, input_id, old_doc, new_doc, new_cert, truth, verified):
    """Row ids whose only difference is undecided -> TRUTH-correct decided with certificate_status certified;
    returns (named ids, new_doc with those rows set back to their old form for the byte compare) or (set(), new_doc)."""
    t = (truth or {}).get(input_id) or {}
    if not t:
        return set(), new_doc
    old_rows, new_rows = rows_of(old_doc), rows_of(new_doc)
    named = set()
    doc = json.loads(json.dumps(new_doc))
    index = {str(r.get("id")): i for i, r in enumerate(new_doc.get("rows") or []) if isinstance(r, dict)}
    for rid, (new_status, _row) in new_rows.items():
        old_status = old_rows.get(rid, (None, None))[0]
        if old_status in UNDECIDED and new_status in DECIDED and t.get(rid) == new_status:
            if new_cert.get("rows/[%d]/certificate_status" % index[rid]) == "certified" and \
                    is_verified(new_cert.get("rows/[%d]/certificate" % index[rid]), verified):
                named.add(rid)
                for r in doc.get("rows", []):
                    if isinstance(r, dict) and str(r.get("id")) == rid:
                        r.clear()
                        r.update(json.loads(json.dumps(old_rows[rid][1])))
    return named, doc


GAP, UNDECIDED_WORD, DECIDED_WORD, READS = (c["name"] for c in CLASS_TABLE["classes"])
ADMITTED = tuple(CLASS_TABLE["admitted_gap_kinds"])
# A field gap on a row the old side holds, in a field that row does not state, touches that row and is counted in
# new-side-gap's main figure (covered), which there errs against the new side: it is no loss of reading.
FIGURES = {GAP: ("covered", "over_nothing"), UNDECIDED_WORD: ("held", "failed"), DECIDED_WORD: ("holding", "failing"),
           READS: ("stated",)}
OUTSIDE = "outside"
LEFT_OUT = object()
SCOPES = ({"file"}, {"group", "key"}, {"group", "key", "field"})


def place(gap):
    """A gap's place, ("file", file), ("row", group, key) or ("field", group, key, field); None for any other form."""
    if not isinstance(gap, dict) or set(gap) != {"kind", "scope"} or not isinstance(gap["kind"], str):
        return None
    sc = gap["scope"]
    if not isinstance(sc, dict) or set(sc) not in SCOPES or not all(isinstance(v, str) for v in sc.values()):
        return None
    if set(sc) == {"file"}:
        return ("file", sc["file"])
    return ("field", sc["group"], sc["key"], sc["field"]) if "field" in sc else ("row", sc["group"], sc["key"])


def claim_form(doc):
    """({(group, key): fact row}, {place: kind}, {served id: served row}) of a claim-form document, or None where the
    document is not of the form: another schema; `facts` absent or not an object, or a group not a list; `gaps` absent
    or not a list; `rows` present and neither null nor a list; a fact row without a string key and file, or a key twice
    in one group; a gap of another shape, or two over one place whatever their kinds; a served row that is not an object
    or has no id, or an id twice; or a `rests_on` that is not a list of gaps."""
    if not isinstance(doc, dict) or doc.get("schema") != CLAIM_FORM:
        return None
    facts, gaps, served = doc.get("facts"), doc.get("gaps"), [] if doc.get("rows") is None else doc["rows"]
    if not isinstance(facts, dict) or not isinstance(gaps, list) or not isinstance(served, list):
        return None
    f, g, s = {}, {}, {}
    for group, items in facts.items():
        if not isinstance(items, list):
            return None
        for r in items:
            if not isinstance(r, dict) or not isinstance(r.get("key"), str) or not isinstance(r.get("file"), str) \
                    or (group, r["key"]) in f:
                return None
            f[(group, r["key"])] = r
    for x in gaps:
        p = place(x)
        if p is None or p in g:
            return None
        g[p] = x["kind"]
    for r in served:
        if not isinstance(r, dict) or r.get("id") is None or str(r["id"]) in s:
            return None
        if "rests_on" in r and (not isinstance(r["rests_on"], list) or any(place(x) is None for x in r["rests_on"])):
            return None
        s[str(r["id"])] = r
    return f, g, s


def covers(p, key, row, field=None):
    """Whether the gap at place p covers the fact row `key` (group, key), placed in row["file"]; with `field`, whether
    it covers that field of it (a gap over the file, the row or that field). A field gap covers no whole row."""
    if p[0] == "file":
        return p[1] == row["file"]
    if p[0] == "row":
        return p[1:] == key
    return field is not None and p[1:3] == key and p[3] == field


def touches(p, key, row):
    """Whether the gap at place p TOUCHES the fact row `key`: covers that row, or covers one field of it. The gap rows'
    rules are read against the rows a gap touches; a gap that touches no old fact row is over nothing."""
    return covers(p, key, row) or (p[0] == "field" and p[1:3] == key)


def less(a, b):
    """Whether the value a is less than the value b, exactly: for a list of plain values, the same members with some
    left out and the rest in the same order; for any other field, the field left out (LEFT_OUT)."""
    if isinstance(b, list) and all(not isinstance(x, (dict, list)) for x in b):
        if not isinstance(a, list) or len(a) >= len(b):
            return False
        it = iter(b)
        return all(any(canon(x) == canon(y) for y in it) for x in a)
    return a is LEFT_OUT and b is not LEFT_OUT


def covers_place(q, p, files):
    """Whether the gap at place q covers the place p: the same place; a file gap over a row, or a field of a row, placed
    in that file (files: {(group, key): the files the row is placed in}); a row gap over a field of that row. A gap
    whose place lies inside p's does not cover it: a gap on a row or on a field never covers the file."""
    if q == p:
        return True
    if q[0] == "file":
        return p[0] != "file" and q[1] in files.get(p[1:3], ())
    return q[0] == "row" and p[0] == "field" and q[1:3] == p[1:3]


def fact_label(key, o, n, og, ng):
    """The label of a fact row on the old side only (n None), the new side only (o None) or on both and differing."""
    if n is None:
        ok = any(ng[p] in ADMITTED and covers(p, key, o) for p in ng) and not any(covers(p, key, o) for p in og)
        return GAP if ok else OUTSIDE
    if o is None:
        ok = any(covers(p, key, n) for p in og) and not any(covers(p, key, n) for p in ng)
        return READS if ok else OUTSIDE
    fields = [f for f in list(o) + [f for f in n if f not in o]
              if f not in o or f not in n or canon(o[f]) != canon(n[f])]
    if not fields:
        return OUTSIDE
    val = lambda r, f: r.get(f, LEFT_OUT)   # noqa: E731
    if all(less(val(n, f), val(o, f)) and any(ng[p] in ADMITTED and covers(p, key, o, f) for p in ng)
           and not any(covers(p, key, o, f) for p in og) for f in fields):
        return GAP
    if all(less(val(o, f), val(n, f)) and any(covers(p, key, n, f) for p in og)
           and not any(covers(p, key, n, f) for p in ng) for f in fields):
        return READS
    return OUTSIDE


def labels(old_cf, new_cf):
    """[(label, figure, kinds)] for every differing row of an input whose two documents are of the claim form: fact
    rows first, from the gaps alone; gap rows next, from the labels of the fact rows each touches; served rows last."""
    (of, og, os_), (nf, ng, ns) = old_cf, new_cf
    out, fact = [], {}
    files = {}
    for k, r in list(of.items()) + list(nf.items()):
        files.setdefault(k, set()).add(r["file"])
    for k in list(of) + [k for k in nf if k not in of]:
        o, n = of.get(k), nf.get(k)
        if o is not None and n is not None and canon(o) == canon(n):
            fact[k] = None
            continue
        fact[k] = fact_label(k, o, n, og, ng)
        kinds = sorted({ng[p] for p in ng if ng[p] in ADMITTED and touches(p, k, o)}) if fact[k] == GAP else []
        out.append((fact[k], "covered" if fact[k] == GAP else "stated" if fact[k] == READS else None, kinds))
    for p in list(og) + [p for p in ng if p not in og]:
        if p in og and p in ng:
            if og[p] != ng[p]:
                out += [(OUTSIDE, None, []), (OUTSIDE, None, [])]
            continue
        mine, other, facts, cls = (ng, og, of, GAP) if p in ng else (og, ng, nf, READS)
        if (cls == GAP and mine[p] not in ADMITTED) or any(covers_place(q, p, files) for q in other):
            out.append((OUTSIDE, None, []))
            continue
        touched = [k for k, r in facts.items() if touches(p, k, r)]
        if any(fact[k] not in (None, cls) for k in touched):
            out.append((OUTSIDE, None, []))
        elif cls == GAP:
            out.append((GAP, "covered" if touched else "over_nothing", [mine[p]]))
        else:
            out.append((READS, "stated", []))
    for rid in list(os_) + [i for i in ns if i not in os_]:
        o, n = os_.get(rid), ns.get(rid)
        if o is not None and n is not None and canon(o) == canon(n):
            continue
        out.append(served_label(o, n, ng))
    return out


def served_label(o, n, ng):
    """The label of a differing served row; a contradiction (two decided words that differ) is judged first."""
    if o is None or n is None:
        return (OUTSIDE, None, [])
    a, b = o.get("status"), n.get("status")
    if a in DECIDED and b in DECIDED:
        return (OUTSIDE, None, [])
    rest = lambda r: canon({k: v for k, v in r.items() if k not in ("status", "rests_on")})   # noqa: E731
    if rest(o) != rest(n):
        return (OUTSIDE, None, [])
    if a in DECIDED and b in UNDECIDED:
        named = n.get("rests_on") or []
        if named and all(ng.get(place(x)) == x["kind"] and x["kind"] in ADMITTED for x in named):
            return (UNDECIDED_WORD, "held" if a in HOLDING else "failed", sorted({x["kind"] for x in named}))
        return (OUTSIDE, None, [])
    if a in UNDECIDED and b in DECIDED:
        return (DECIDED_WORD, "holding" if b in HOLDING else "failing", [])
    return (OUTSIDE, None, [])


def left(doc, cf, other_doc, other_cf):
    """What is left of a claim-form document once every labelled row is taken out (a fact row, gap row or served row
    that differs from the other side's), the rows of each keyed group (a facts group by key, `gaps` by place, `rows`
    by id) put in key order."""
    (f, g, s), (f2, g2, s2) = cf, other_cf
    out = json.loads(json.dumps(doc))
    facts = {}
    for grp, items in out["facts"].items():
        kept = sorted((r for r in items if (grp, r["key"]) in f2 and canon(r) == canon(f2[(grp, r["key"])])),
                      key=lambda r: r["key"])
        # A group that was not empty in its document and that the taking out of its labelled rows leaves empty is
        # taken out of that document's remainder, where the other document has no such group; a group that its
        # document wrote as an empty list stays an empty list. So the kind "group empty against absent" is counted
        # only where a document itself wrote the empty list. In this form a group is a list of rows and nothing else
        # (a group that is not a list is not of the form), so no member of a group is left behind when it goes.
        if items and not kept and grp not in other_doc["facts"]:
            continue
        facts[grp] = kept
    out["facts"] = facts
    out["gaps"] = sorted((x for x in out["gaps"] if g2.get(place(x)) == x["kind"]), key=lambda x: canon(place(x)))
    if isinstance(out.get("rows"), list):
        kept = sorted((r for r in out["rows"] if str(r["id"]) in s2 and canon(r) == canon(s2[str(r["id"])])),
                      key=lambda r: str(r["id"]))
        # A `rows` list that held rows and that the taking out of its labelled rows leaves empty is taken out of that
        # document's remainder, where the other document has no `rows` member; a `rows` list that its document wrote
        # as an empty list, or one emptied where the other document has the member, stays an empty list.
        if out["rows"] and not kept and "rows" not in other_doc:
            del out["rows"]
        else:
            out["rows"] = kept
    return out


def in_order_of(x, y):
    """x, a copy, with the members it shares with y put in y's order, in the places x's shared members hold; every
    other member stays where x has it."""
    shared = iter([k for k in y if k in x])
    return {k: x[k] for k in [next(shared) if k in y else k for k in x]}


# The rewritings that find the kinds of a difference in no row, BY UNDOING. Each takes the two remainders (old, new)
# and returns them with exactly one kind of difference removed; they are applied in this order, each to what the one
# before returned, and a kind is found where its rewriting changes a remainder.
def _gap_key_order(a, b):          # each new gap's members put in the order of the old gap at its place
    by = {place(x): x for x in a["gaps"]}
    return a, dict(b, gaps=[in_order_of(x, by[place(x)]) if place(x) in by else x for x in b["gaps"]])


def _gap_scope_key_order(a, b):    # each new gap's scope's members put in the order of the old gap's scope
    by = {place(x): x for x in a["gaps"]}
    return a, dict(b, gaps=[dict(x, scope=in_order_of(x["scope"], by[place(x)]["scope"])) if place(x) in by else x
                            for x in b["gaps"]])


def _document_key_order(a, b):     # the new document's shared members put in the old one's order
    return a, in_order_of(b, a)


def _facts_key_order(a, b):        # the new `facts` member's shared groups put in the old one's order
    return a, dict(b, facts=in_order_of(b["facts"], a["facts"]))


def _group_empty_against_absent(a, b):   # an empty group taken as absent, where the other side has no such group
    drop = lambda x, y: dict(x, facts={g: v for g, v in x["facts"].items() if v != [] or g in y["facts"]})   # noqa: E731
    return drop(a, b), drop(b, a)


def _rows_empty_against_absent(a, b):    # an empty `rows` taken as absent, where the other side has no `rows`
    drop = lambda x, y: {k: v for k, v in x.items() if k != "rows" or v != [] or k in y}   # noqa: E731
    return drop(a, b), drop(b, a)


REWRITINGS = (("gap key order", _gap_key_order), ("gap scope key order", _gap_scope_key_order),
              ("document key order", _document_key_order), ("facts key order", _facts_key_order),
              ("group empty against absent", _group_empty_against_absent),
              ("rows empty against absent", _rows_empty_against_absent))
# The kinds of a difference in no row, in the order their rewritings are applied; the last, `other bytes`, is found
# exactly where the two remainders still differ after every rewriting, so the list is closed by construction. AN INPUT
# MAY BE COUNTED UNDER MORE THAN ONE KIND: the kinds' counts do not sum to the inputs counted outside for this.
NO_ROW_KINDS = tuple(k for k, _ in REWRITINGS) + ("other bytes",)


def no_row_kinds(a, b):
    """The kinds, of NO_ROW_KINDS, of the difference between two remainders (left()) that are not the same bytes. It
    reports and decides nothing: compare() has counted the input outside before it calls this."""
    found = []
    for kind, rewrite in REWRITINGS:
        a2, b2 = rewrite(a, b)
        if canon(a2) != canon(a) or canon(b2) != canon(b):
            found.append(kind)
        a, b = a2, b2
    if canon(a) != canon(b):
        found.append("other bytes")
    return tuple(found)


def row_gaps_unstated(old_cf, new_cf):
    """The number of rows, each a group and a key, that no fact row of either document states and over which a row gap
    or a field gap stands, in either document, each counted once. It reports and decides nothing: it reads the two
    claim-form readings alone and changes no label or count."""
    (of, og, _os), (nf, ng, _ns) = old_cf, new_cf
    return len({p[1:3] for p in list(og) + list(ng)
                if p[0] in ("row", "field") and p[1:3] not in of and p[1:3] not in nf})


def class_counts():
    """The report's class figures, every one at 0: {class: {figure: {rows, inputs}}}, by_kind for the first two."""
    out = {}
    for c in CLASS_TABLE["classes"]:
        out[c["name"]] = {f: {"rows": 0, "inputs": 0} for f in FIGURES[c["name"]]}
        if c["name"] in (GAP, UNDECIDED_WORD):
            out[c["name"]]["by_kind"] = {k: {"rows": 0, "inputs": 0} for k in ADMITTED}
    return out


def tally(res, rows):
    """Add one input's labelled rows [(label, figure, kinds)] to the report's counts."""
    seen = set()
    for label, figure, kinds in rows:
        if label == OUTSIDE:
            res["outside_rows"] += 1
            seen.add((OUTSIDE,))
            continue
        cell = res["classes"][label][figure]
        cell["rows"] += 1
        if (label, figure) not in seen:
            cell["inputs"] += 1
            seen.add((label, figure))
        for k in kinds:
            kc = res["classes"][label]["by_kind"][k]
            kc["rows"] += 1
            if (label, "by_kind", k) not in seen:
                kc["inputs"] += 1
                seen.add((label, "by_kind", k))
    res["outside_inputs"] += (OUTSIDE,) in seen


def compare(manifest, old_dir, new_dir, provenance, truth=None, rerun_dir=None, verified=None, computed=None):
    set_id, held = manifest["set"], bool(manifest.get("held_out"))
    res = {"set": set_id, "class": manifest.get("class"), "held_out": held, "inputs": 0, "identical": 0,
           "expected_inputs": manifest.get("expected_inputs"),
           "differing_inputs": 0, "diff_ids": [], "named_c1_exceptions": [], "absent": 0,
           "provenance_moves": {f: 0 for f in provenance}, "provenance_pairs": {},
           "c3": {"certified_rows": 0, "claimed_certified_rows": 0, "rows_asked": 0, "claims_certified": [],
                  "verified_source": "oracle seat Lean re-check" if verified is not None else "none: C3 is 0"},
           "nondeterministic": 0, "identity_left_out": 0, "closure_claim_mismatch": 0,
           "claim_form_inputs": 0, "outside_rows": 0, "outside_inputs": 0, "classes": class_counts(),
           # inputs with a document on each side, exactly one of the form: the old alone, the new alone
           "claim_form_old_only_inputs": 0, "claim_form_new_only_inputs": 0,
           "class_table_sha256": sha(canon(CLASS_TABLE)),
           "no_row_kinds": {k: 0 for k in NO_ROW_KINDS},   # inputs by kind; one input may count under several kinds
           # of the inputs in which both documents are of the form: the rows, each a group and a key, that no fact row
           # of either document states and over which a row gap or a field gap stands, in either document, each counted
           # once
           "row_gaps_unstated": {"rows": 0, "inputs": 0}}
    detail = []
    claims = set()
    for item in manifest["inputs"]:
        iid = str(item["id"])
        res["inputs"] += 1
        po, pn = Path(old_dir) / (iid + ".json"), Path(new_dir) / (iid + ".json")
        if not po.is_file() or not pn.is_file():
            res["absent"] += 1
            res["differing_inputs"] += 1
            did = sha("|".join((set_id, iid, "<absent>", str(po.is_file()), str(pn.is_file()))))
            res["diff_ids"].append(did)
            detail.append({"input": iid, "diff_id": did, "path": "<absent>", "old": po.is_file(), "new": pn.is_file()})
            tally(res, [(OUTSIDE, None, [])])
            continue
        old_doc, old_prov, _old_cert = split(json.loads(po.read_text(encoding="utf-8")), provenance)
        new_doc, new_prov, new_cert = split(json.loads(pn.read_text(encoding="utf-8")), provenance)
        for path in set(old_prov) | set(new_prov):
            field = next((f for f in provenance if path.endswith(f.replace(".", "/"))), path)
            a, b = old_prov.get(path), new_prov.get(path)
            if a != b:
                res["provenance_moves"][field] = res["provenance_moves"].get(field, 0) + 1
                if not held:
                    res["provenance_pairs"].setdefault(field, set()).add("%s -> %s" % (a, b))
        claimed, ver, asked, cl = certificates(new_cert, verified)
        res["c3"]["claimed_certified_rows"] += claimed
        res["c3"]["certified_rows"] += ver
        res["c3"]["rows_asked"] += asked
        claims |= cl
        extra_diffs = []
        missing = sorted(p for p in old_prov if p not in new_prov)
        if missing:
            res["identity_left_out"] += 1
            extra_diffs += [(p, "<present>", "<identity left out>") for p in missing]
        if computed is not None:
            claimed_digest = next((v for p, v in new_prov.items() if p.endswith("extractor/closure_sha256")), None)
            if claimed_digest != computed.get(iid):
                res["closure_claim_mismatch"] += 1
                extra_diffs.append(("/extractor/closure_sha256", "<computed %s>" % computed.get(iid), "<claimed %s>" % claimed_digest))
        named, new_cmp = named_exception(set_id, iid, old_doc, new_doc, new_cert, truth, verified)
        res["named_c1_exceptions"] += sorted("%s:%s" % (iid, r) for r in named)
        before = len(res["diff_ids"])
        if canon(old_doc) == canon(new_cmp) and not extra_diffs:
            res["identical"] += 1
        else:
            res["differing_inputs"] += 1
            for path, a, b in extra_diffs:
                did = sha("|".join((set_id, iid, path, sha(a), sha(b))))
                res["diff_ids"].append(did)
                detail.append({"input": iid, "diff_id": did, "path": path, "old": a, "new": b})
            for path, keys_a, keys_b in order_diffs(old_doc, new_cmp):
                ka, kb = canon(keys_a), canon(keys_b)
                did = sha("|".join((set_id, iid, path, sha(ka), sha(kb))))
                res["diff_ids"].append(did)
                detail.append({"input": iid, "diff_id": did, "path": path, "old": ka[:300], "new": kb[:300]})
            ol, nl = dict(leaves(old_doc)), dict(leaves(new_cmp))
            for path in sorted(set(ol) | set(nl)):
                a = canon(ol[path]) if path in ol else "<absent>"
                b = canon(nl[path]) if path in nl else "<absent>"
                if a != b:
                    did = sha("|".join((set_id, iid, path, sha(a), sha(b))))
                    res["diff_ids"].append(did)
                    detail.append({"input": iid, "diff_id": did, "path": path, "old": a[:300], "new": b[:300]})
        old_cf, new_cf = claim_form(old_doc), claim_form(new_cmp)
        apart = False
        if old_cf is not None and new_cf is not None:
            res["claim_form_inputs"] += 1
            # the closed rule, from the two remainders' bytes alone: no kind is looked for before the count is set
            rest_old, rest_new = left(old_doc, old_cf, new_cmp, new_cf), left(new_cmp, new_cf, old_doc, old_cf)
            apart = canon(rest_old) != canon(rest_new)
            rows = labels(old_cf, new_cf) + [(OUTSIDE, None, [])] * (len(extra_diffs) + apart)
        else:
            # a differing input always counts a row: a list against an object keyed "0".."n" adds no diff id
            rows = [(OUTSIDE, None, [])] * max(len(res["diff_ids"]) - before, canon(old_doc) != canon(new_cmp))
            # exactly one document of the form is counted under its own name; neither of the form, under none
            res["claim_form_old_only_inputs"] += old_cf is not None
            res["claim_form_new_only_inputs"] += new_cf is not None
        tally(res, rows)
        if old_cf is not None and new_cf is not None:   # after the labels and the counts, which it never moves
            n = row_gaps_unstated(old_cf, new_cf)
            res["row_gaps_unstated"]["rows"] += n
            res["row_gaps_unstated"]["inputs"] += n > 0
        if apart:   # the kinds, after the count: they name the difference and never move outside_rows or outside_inputs
            for k in no_row_kinds(rest_old, rest_new):
                res["no_row_kinds"][k] += 1
        if rerun_dir is not None:
            p2 = Path(rerun_dir) / (iid + ".json")
            if not p2.is_file() or canon(split(json.loads(p2.read_text(encoding="utf-8")), provenance)[0]) != canon(new_doc):
                res["nondeterministic"] += 1
    res["c3"]["claims_certified"] = sorted(claims)
    res["provenance_pairs"] = {f: sorted(v) for f, v in res["provenance_pairs"].items()}
    res["c1"] = "%d/%d" % (res["identical"], res["inputs"])
    if held:
        res["diff_ids_withheld"] = len(res["diff_ids"])
        res["diff_ids"] = []
        res["named_c1_exceptions"] = len(res["named_c1_exceptions"])
    return res, detail


_LOWER, _DIGITS = "abcdefghijklmnopqrstuvwxyz", "0123456789"
ID_FIRST = frozenset(_LOWER + _LOWER.upper() + _DIGITS)
ID_REST = ID_FIRST | frozenset("._-")
SET_FIRST = frozenset(_LOWER + _DIGITS)
SET_REST = SET_FIRST | frozenset("_-")


MANIFEST_NOT_FORM = "the manifest is not one JSON object whose inputs is a list of objects"


class ManifestUnread(ValueError):
    """read_manifest()'s one refusal; its text is MANIFEST_NOT_FORM and holds no text of the manifest."""


def read_manifest(data):
    """The parsed manifest from its bytes: decoded as strict UTF-8 (a leading U+FEFF is kept, and the parse refuses
    it), then json.loads of the text. A UnicodeDecodeError, any other ValueError and a RecursionError raised there are
    ManifestUnread(MANIFEST_NOT_FORM); no other exception is caught."""
    try:
        return json.loads(data.decode("utf-8"))
    except (UnicodeDecodeError, ValueError, RecursionError):
        raise ManifestUnread(MANIFEST_NOT_FORM) from None


def _of_form(text, first, rest):
    """Whether text is a str of 1 to 64 characters whose first is in first and every other in rest."""
    return isinstance(text, str) and 1 <= len(text) <= 64 and text[0] in first and all(c in rest for c in text[1:])


def manifest_form(manifest):
    """None when a parsed manifest has the form (the module docstring), else the refusal's words, which hold no text
    of the manifest. In order: the object and its inputs; the set's name; then each item's id in list order, its form
    and then whether an earlier id is equal to it once ASCII letters are lowered."""
    inputs = manifest.get("inputs") if isinstance(manifest, dict) else None
    if not isinstance(inputs, list) or not all(isinstance(it, dict) for it in inputs):
        return MANIFEST_NOT_FORM
    if not _of_form(manifest.get("set"), SET_FIRST, SET_REST):
        return "the set's name is not of the set form"
    seen = set()
    for n, it in enumerate(inputs):
        iid = it.get("id")
        if not _of_form(iid, ID_FIRST, ID_REST):
            return "item %d's id is not of the id form" % n
        low = iid.lower()   # the id is ASCII here, so only its ASCII letters are lowered
        if low in seen:
            return "item %d's id is the id of an earlier item" % n
        seen.add(low)
    return None

def check_expected(manifest):
    """expected_inputs, when the manifest names it, must be an int >= 1 (a bool is not): else a bad manifest."""
    if isinstance(manifest, dict) and "expected_inputs" in manifest:
        n = manifest["expected_inputs"]
        if isinstance(n, bool) or not isinstance(n, int) or n < 1:
            raise AssertionError("expected_inputs %s is not an int >= 1" % json.dumps(n))


def refusal(res):
    """Why the set fails however its inputs compare: it has 0 inputs, or fewer than its expected_inputs; else None."""
    n, want = res["inputs"], res.get("expected_inputs")
    if n == 0:
        return "set %s has 0 inputs (expected_inputs %s): a set with no inputs never passes" % (
            res["set"], "none" if want is None else want)
    if want is not None and n < want:
        return "set %s has %d inputs, fewer than its expected_inputs %d" % (res["set"], n, want)
    return None


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="REBUILD-001 P0-3: ORACLE-COMP-1 comparator for a separate tree.")
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--old", required=True)
    ap.add_argument("--new", required=True)
    ap.add_argument("--rerun")
    ap.add_argument("--provenance", default=str(Path(__file__).resolve().parent / "PROVENANCE-FIELDS.json"))
    ap.add_argument("--truth")
    ap.add_argument("--provenance-sha", help="the pinned sha256 of the provenance file (ORACLE-PIN.json); any other refused")
    ap.add_argument("--verified", help="{theorem: statement sha256} from the oracle seat's Lean re-check of certificates")
    ap.add_argument("--computed", help="{input id: extraction-closure digest} the harness computed from observed reach")
    ap.add_argument("--out", default="compare-report.json")
    ap.add_argument("--detail", help="host-local file with leaf paths and values; never copied off the host")
    a = ap.parse_args(argv)
    try:
        mbytes = Path(a.manifest).read_bytes()
        manifest = read_manifest(mbytes)
        why = manifest_form(manifest)
        if why is not None:
            raise AssertionError(why)
        check_expected(manifest)
        pbytes = Path(a.provenance).read_bytes()
        provenance = json.loads(pbytes)["fields"]
        assert isinstance(provenance, list) and all(isinstance(f, str) for f in provenance)
        if a.provenance_sha and sha(pbytes) != a.provenance_sha:
            raise AssertionError("the provenance file %s is not the pinned one (%s)" % (sha(pbytes), a.provenance_sha))
    except (OSError, ValueError, KeyError, AssertionError) as e:
        print("compare: bad manifest or provenance file: %s" % e, file=sys.stderr)
        return 2
    truth = json.loads(Path(a.truth).read_text(encoding="utf-8")) if a.truth else None
    verified = json.loads(Path(a.verified).read_text(encoding="utf-8")) if a.verified else None
    computed = json.loads(Path(a.computed).read_text(encoding="utf-8")) if a.computed else None
    res, detail = compare(manifest, a.old, a.new, provenance, truth, a.rerun, verified, computed)
    res.update({"schema": SCHEMA, "manifest_sha256": sha(mbytes), "provenance_sha256": sha(pbytes),
                "provenance_fields": provenance})
    Path(a.out).write_text(json.dumps(res, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    if a.detail:
        Path(a.detail).write_text(json.dumps(detail, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    refused = refusal(res)
    ok = refused is None and res["identical"] == res["inputs"] and res["nondeterministic"] == 0
    print("C1 %s %s: %s identical, %d differing (%d diff ids%s), %d absent, %d named exceptions, %d nondeterministic; "
          "C3 %d/%d certified rows, %d claims certified; provenance moved: %s%s" % (
              res["set"], "PASS" if ok else "FAIL", res["c1"], res["differing_inputs"],
              len(res["diff_ids"]) if not res["held_out"] else res["diff_ids_withheld"],
              ", withheld (held-out set)" if res["held_out"] else "", res["absent"],
              res["named_c1_exceptions"] if isinstance(res["named_c1_exceptions"], int) else len(res["named_c1_exceptions"]),
              res["nondeterministic"], res["c3"]["certified_rows"], res["c3"]["rows_asked"],
              len(res["c3"]["claims_certified"]), {k: v for k, v in res["provenance_moves"].items() if v},
              "" if refused is None else "; REFUSED: " + refused))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
