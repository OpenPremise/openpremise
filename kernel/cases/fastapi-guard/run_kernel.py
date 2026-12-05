"""The kernel's own words over every case of this folder, held to the reference reader's words (`make_cases.py`).

    python3.14 -I -B kernel/cases/fastapi-guard/run_kernel.py --kernel BIN --work DIR

BIN is a built `assure-kernel` of the tree this file stands in; DIR is a folder this program makes and writes its
scratch in (it must not exist). The program reads this folder, the tree's vocabulary, tables and tools, and BIN; it
runs BIN and the tree's own tools (`tools/py_ast_snapshot.py`, `tools/cut_makers_table.py`), each by an argument
list, never a command string; it reads no network and no other file. It runs no model.

TWO RUNS A CASE, each printed on its own line, `EQUAL` or `DIFFERS` and the differing words after it:

1. `eval`: the kernel's eval word (`assure-kernel eval`) over the case's document (`documents/<case>.json`, the
   facts written first by the reference reader), with the files `INPUTS.json` names for it. Its answers are printed
   in the printer's form `make_cases.py --eval` writes `EXPECTED.txt` in, and held to that file's lines for the
   case, line for line. This is where the five lookups of a handler's scope are filled: by the evaluator's own
   membership (kernel/src/eval/lookup.rs), over the document's gaps by its own rule.
2. `makers`: the kernel's facts word (`assure-kernel facts --profile python/fastapi`) over the case's source: its
   files laid from `SOURCES.json` in DIR, made a snapshot by the tree's snapshot tool, handed beside the case's
   `declaration.json`, the profile's group files, its words file, the tree's vocabulary, the cut of the tree's
   table of built makers to those vocabularies (made by the tree's cut tool), the caps files and the pinned
   tables the profile's `HEAD.json` names. Every fact of a FastAPI kind the makers write is held, operand by
   operand, to the fact of the same kind at the same place in the case's `EXPECTED-FACTS.json` (a fact the reader
   names by kind and place is named by the fact of that kind at that place); each FastAPI gap the makers write is
   held to the expected gaps by construct, withheld kind, extent and field. Then the eval word over the makers'
   document: each route's word, by its method and path, is held to the word the eval word gives over the case's
   document, and the requirement's word to that word too, but where `apps/EXPECTED-ANSWERS.json` gives the case a
   reading from source.
   A CASE OF HANDED FACTS (`HANDED.json`) is not run so: its facts are the base's as the Python half writes them
   with changes no source makes, and no word of the kernel takes a facts document in place of the half's steps.
   Its line says `NOT RUN` and why; its eval run above stands. A DOCUMENT WRITTEN BY HAND (`documents/by-hand-…`)
   has no source: its line says `NOT RUN` and why, in a bucket of its own.
3. A CASE THAT EXPECTS THE STOP (its entry in `apps/EXPECTED-ANSWERS.json` says `stop`: the code stage refuses a
   file of it): it has no document, so its eval run says `NOT RUN` and why; and the facts word over its source must
   end other than 0 with the Python line's stop for a file its first stage refused, one fixed line
   (kernel/src/trunk/facts.rs, FIRST_STAGE_REFUSED): `STOP EXPECTED` where it does, `DIFFERS` and the words where
   it does not.

The program prints one line a run and a last line of counts. The cases are the documents `INPUTS.json` names and
the cases that expect the stop; the eval word's counts sum to them, and so do the makers' counts, each case in
exactly one bucket of each, and the program stops (exit 2) where a sum does not hold. It exits 0 where every run
that ran is EQUAL or the stop as expected, 1 where one DIFFERS, 2 on a fault of its own inputs (a file not found, a word of BIN that does not end 0 where it
must). It decides nothing: the words it holds against each other are the kernel's and the reader's.
"""

import hashlib
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PROFILE = os.path.join(TREE, "kernel", "profiles", "python", "fastapi")
PLACE = ("line", "col", "end_line", "end_col")
# the Python line's stop for a file its first stage refused (kernel/src/trunk/facts.rs, FIRST_STAGE_REFUSED)
FIRST_STAGE_REFUSED = "facts: snapshot: the first stage refused a file, and this line draws no outcome for it"


def stop(text):
    print("run_kernel: " + text, file=sys.stderr)
    sys.exit(2)


def sha(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def run(argv):
    """One child, by its argument list, with an empty environment but for the search path of the tools it runs."""
    p = subprocess.run(argv, capture_output=True, text=True, env={"PATH": "/usr/bin:/bin:/usr/local/bin"})
    return p.returncode, (p.stdout + p.stderr).strip().splitlines()


def cell(v):
    return "null" if v is None else str(v)


def answer_operands():
    """Each answer kind's operands in its order (KINDS.answers.json), as the printer writes an answer's values."""
    out = {}
    for k in load(os.path.join(HERE, "KINDS.answers.json"))["kinds"]:
        out[k["id"]] = [o["name"] for o in k["operands"]]
    return out


def printed(name, doc, order):
    """The printer's lines for one eval word's document: the answers of every reading in its order, one line an
    answer, then each reading that gave none with its gaps."""
    lines, rest = [], []
    for r in doc["readings"]:
        out = r.get("output")
        if out is None:
            rest.append("case %s: reading %s %s %s gaps [%s] empty [%s]" % (
                name, r["rule_id"], r["status"], cell(r.get("reason")), ",".join(r.get("gaps", [])),
                ",".join(r.get("empty", []))))
            continue
        for f in out["facts"]:
            values = ",".join("%s=%s" % (n, cell(f["values"].get(n))) for n in order[f["kind"]])
            lines.append("case %s: %s %s %s %s [%s] {%s}" % (
                name, f["id"], f["kind"], f["status"], cell(f["reason"]), ",".join(e["id"] for e in f["evidence"]),
                values))
    return ["case %s: exit 0: answers %d" % (name, len(lines))] + lines + rest


def eval_word(kernel, rules, facts, kinds, words, out):
    argv = [kernel, "eval", "--served", "true", "--rules", rules, "--facts", facts, "--out", out]
    for k in kinds:
        argv += ["--kinds", "%s=%s" % (sha(k), k)]
    for w in words:
        argv += ["--words", "%s=%s" % (sha(w), w)]
    code, said = run(argv)
    if code != 0:
        return None, said
    return load(out), said


# the answer kinds the rule set writes a route's word and the requirement's word in (KINDS.answers.json)
GUARD1 = "fastapia.guard1"
OBLIGATION = "fastapia.obligation"


def route_words(doc, facts):
    """Each route's word by its method and path, and the requirement's word, from an eval word's document over a
    facts document, read from the answers of the two kinds the rule set writes them in."""
    keys = {f["id"]: "%s %s" % (f["values"].get("method"), f["values"].get("path_template"))
            for f in facts if f["kind"] == "fastapi.route"}
    words, top = {}, None
    for r in doc["readings"]:
        for f in (r.get("output") or {}).get("facts", []):
            if f["kind"] == GUARD1:
                key = keys.get(f["evidence"][0]["id"] if f["evidence"] else None, "?")
                words.setdefault(key, set()).add(f["values"].get("word") if f["status"] == "known" else None)
            if f["kind"] == OBLIGATION:
                top = f["values"].get("word") if f["status"] == "known" else None
    return {k: sorted(map(cell, v)) for k, v in words.items()}, cell(top)


def made_facts(kernel, case, folder, work):
    """The facts word over the case's source: the made document, or None and what stopped it."""
    os.makedirs(os.path.join(work, "in"))
    for path, lines in load(os.path.join(folder, "SOURCES.json")).items():
        p = os.path.join(work, "in", path)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(lines))
    snap = os.path.join(work, "snapshot.json")
    code, said = run([sys.executable, "-I", "-B", os.path.join(TREE, "tools", "py_ast_snapshot.py"),
                      "--input", os.path.join(work, "in"), "--out", snap])
    if code != 0:
        return None, ["snapshot tool exit %d" % code] + said
    decl = os.path.join(folder, "declaration.json")
    argv = [kernel, "facts", "--profile", "python/fastapi", "--snapshot", snap, "--snapshot-sha256", sha(snap),
            "--declaration", decl, "--declaration-sha256", sha(decl)]
    for v in VOCABULARY:
        argv += ["--vocabulary", v, "--vocabulary-sha256", sha(v)]
    argv += ["--table", TABLE, "--table-sha256", sha(TABLE), "--served", "no",
             "--out", os.path.join(work, "facts.json"), "--names-out", os.path.join(work, "names.json"),
             "--rules", RULES, "--rules-sha256", sha(RULES), "--words", WORDS, "--words-sha256", sha(WORDS)]
    for c in CAPS:
        argv += ["--caps", c, "--caps-sha256", sha(c)]
    for name, path in PINNED:
        argv += ["--pinned-table", name, "--pinned-table-file", path, "--pinned-table-sha256", sha(path)]
    code, said = run(argv)
    if code != 0:
        return None, ["facts word exit %d" % code] + said
    return load(os.path.join(work, "facts.json")), said


def place_of(f):
    """A fact's place as the reader writes it: the declaration's pointer for a fact of the declaration, else the
    path and the four numbers."""
    v = f["values"]
    if v.get("pointer") is not None:
        return [v["pointer"]]
    return [v.get("path")] + [v.get(n) for n in PLACE]


def compare_facts(expected, made):
    """The words that differ between the expected facts of the FastAPI kinds and the makers' facts, by kind and
    place, operand by operand; and between the FastAPI gaps of each."""
    by_id = {f["id"]: f for f in made}

    def named(v):
        # a reference the makers write is an id; the reader writes the kind and place of the fact it names
        if isinstance(v, str) and v in by_id:
            return {"kind": by_id[v]["kind"], "at": place_of(by_id[v])}
        return v
    differ = []
    mine = {}
    for f in made:
        if f["kind"].startswith("fastapi."):
            mine.setdefault((f["kind"], tuple(place_of(f)), f["values"].get("index")), []).append(f)
    seen = set()
    for e in expected:
        if not e["kind"].startswith("fastapi."):
            continue
        key = (e["kind"], tuple(e["at"]), e["values"].get("index"))
        hits = mine.get(key, [])
        if len(hits) != 1:
            hits = [h for k, hs in mine.items() if k[:2] == key[:2] for h in hs]
        if len(hits) != 1:
            differ.append("%s at %s: makers write %d such facts" % (e["kind"], list(e["at"]), len(hits)))
            continue
        seen.add(hits[0]["id"])
        for n, want in sorted(e["values"].items()):
            got = named(hits[0]["values"].get(n, "<no operand>"))
            if got != want:
                differ.append("%s at %s: %s reader %s, makers %s" % (
                    e["kind"], list(e["at"]), n, json.dumps(want), json.dumps(got)))
    for f in made:
        if f["kind"].startswith("fastapi.") and f["id"] not in seen:
            differ.append("%s at %s: written by the makers, not by the reader" % (f["kind"], place_of(f)))

    def gaps_of(facts, values_of):
        # a gap of a file is held by its construct and extent alone (the reader writes it once, for every kind of
        # its construct; the makers once a kind withheld), a gap of one fact by its kind and field besides
        out = set()
        for g in facts:
            if g["kind"] != "syn.gap":
                continue
            v = values_of(g)
            if str(v.get("construct", "")).startswith("fastapi."):
                one = v.get("extent") == "fact"
                out.add((v.get("construct"), v.get("withholds_kind") if one else "*", v.get("extent"),
                         v.get("withholds_field") if one else "*"))
        return sorted(out, key=lambda t: tuple(map(cell, t)))
    want_gaps = gaps_of(expected, lambda g: g)
    got_gaps = gaps_of(made, lambda g: g["values"])
    if want_gaps != got_gaps:
        differ.append("FastAPI gaps: reader %s, makers %s" % (want_gaps, got_gaps))
    return differ


def main(argv):
    global VOCABULARY, TABLE, RULES, WORDS, CAPS, PINNED
    if len(argv) != 4 or argv[0] != "--kernel" or argv[2] != "--work":
        stop("usage: run_kernel.py --kernel BIN --work DIR")
    kernel, work = os.path.abspath(argv[1]), os.path.abspath(argv[3])
    if not os.path.isfile(kernel):
        stop("--kernel names no file")
    if os.path.exists(work):
        stop("--work names a path that exists")
    os.makedirs(work)
    head = load(os.path.join(PROFILE, "HEAD.json"))
    VOCABULARY = [os.path.join(TREE, v["path"]) for v in head["tree_vocabulary"]] + [
        os.path.join(PROFILE, "identity", n) for n in ("KINDS.maker.json", "KINDS.answers.json")]
    RULES = os.path.join(PROFILE, "identity", "RULES.json")
    WORDS = os.path.join(PROFILE, "WORDS.json")
    CAPS = [os.path.join(TREE, c) for c in head["caps"]]
    PINNED = [(t["name"], os.path.join(TREE, t["path"]))
              for t in (head["interpreter"] or {}).get("tables", []) + head["tables"]]
    TABLE = os.path.join(work, "table.json")
    cut = [sys.executable, "-I", "-B", os.path.join(TREE, "tools", "cut_makers_table.py"),
           "--table", os.path.join(TREE, "kernel", "src", "trunk", "BUILT-MAKERS.json")]
    for v in VOCABULARY:
        cut += ["--kinds", v]
    code, said = run(cut + ["--out", TABLE, "--report", os.path.join(work, "table-report.json")])
    if code != 0:
        stop("the cut tool: exit %d: %s" % (code, " ".join(said)))
    order = answer_operands()
    expected_lines = {}
    with open(os.path.join(HERE, "EXPECTED.txt"), encoding="utf-8") as f:
        for line in f.read().splitlines():
            expected_lines.setdefault(line.split(":", 1)[0][len("case "):], []).append(line)
    answers = load(os.path.join(HERE, "apps", "EXPECTED-ANSWERS.json"))
    inputs = load(os.path.join(HERE, "INPUTS.json"))["cases"]
    tally = {"eval EQUAL": 0, "eval DIFFERS": 0, "eval NOT RUN (no document: the stop expected)": 0,
             "makers EQUAL": 0, "makers DIFFERS": 0, "makers STOP EXPECTED": 0,
             "makers NOT RUN (handed facts)": 0, "makers NOT RUN (a document written by hand)": 0}
    named = {c["case"] for c in inputs}
    stops = [name for name, e in answers.items() if e.get("stop")]
    if any(name in named for name in stops):
        stop("a case that expects the stop has a document")
    for n, name in enumerate(stops, len(inputs)):
        tally["eval NOT RUN (no document: the stop expected)"] += 1
        print("case %s: eval NOT RUN: no document; the case expects the stop (%s)" % (name, answers[name]["stop"]))
        made, said = made_facts(kernel, name, os.path.join(HERE, "apps", name), os.path.join(work, "case-%d" % n))
        if made is None and any(FIRST_STAGE_REFUSED in line for line in said):
            tally["makers STOP EXPECTED"] += 1
            print("case %s: makers STOP EXPECTED: %s" % (name, " ".join(said)))
        else:
            tally["makers DIFFERS"] += 1
            print("case %s: makers DIFFERS: the stop expected, the kernel %s" % (
                name, "writes a document" if made is not None else "says: " + " ".join(said)))
    for n, c in enumerate(inputs):
        name = c["case"]
        kinds = [os.path.join(TREE, k) if k.startswith("kernel/") else os.path.join(HERE, k) for k in c["kinds"]]
        words = [os.path.join(HERE, c["words"])]
        doc_path = os.path.join(HERE, c["facts"])
        doc, said = eval_word(kernel, os.path.join(HERE, c["rules"]), doc_path, kinds, words,
                              os.path.join(work, "eval-%d.json" % n))
        if doc is None:
            stop("case %s: the eval word did not end 0: %s" % (name, " ".join(said)))
        mine = printed(name, doc, order)
        want = expected_lines.get(name, [])
        if mine == want:
            tally["eval EQUAL"] += 1
            print("case %s: eval EQUAL" % name)
        else:
            tally["eval DIFFERS"] += 1
            print("case %s: eval DIFFERS: kernel %s; reader %s" % (
                name, [x for x in mine if x not in want], [x for x in want if x not in mine]))
        folder = os.path.join(HERE, "apps", name)
        if not os.path.isdir(folder):
            # a document written by hand: no source makes it, and no maker is run on it
            tally["makers NOT RUN (a document written by hand)"] += 1
            print("case %s: makers NOT RUN: a document written by hand; no source makes it" % name)
            continue
        if os.path.exists(os.path.join(folder, "HANDED.json")):
            tally["makers NOT RUN (handed facts)"] += 1
            print("case %s: makers NOT RUN: a case of handed facts; no word of the kernel takes a facts document "
                  "in place of the Python half's steps" % name)
            continue
        made, said = made_facts(kernel, name, folder, os.path.join(work, "case-%d" % n))
        if made is None:
            # the kernel made no document where the reader wrote facts: a difference, said by the kernel's line
            tally["makers DIFFERS"] += 1
            print("case %s: makers DIFFERS: the kernel writes no facts: %s" % (name, " ".join(said)))
            continue
        differ = compare_facts(load(os.path.join(folder, "EXPECTED-FACTS.json")), made)
        src, said = eval_word(kernel, RULES, os.path.join(work, "case-%d" % n, "facts.json"), VOCABULARY,
                              [WORDS], os.path.join(work, "case-%d" % n, "eval.json"))
        if src is None:
            differ.append("the eval word over the makers' document did not end 0: %s" % " ".join(said))
        else:
            got, got_top = route_words(src, made)
            want_words, want_top = route_words(doc, load(doc_path))
            if got != want_words:
                differ.append("route words: reader %s, makers %s" % (want_words, got))
            entry = answers.get(name, {})
            from_source = entry.get("reading_from_source")
            if from_source is None and got_top != want_top:
                differ.append("requirement's word: reader %s, makers %s" % (want_top, got_top))
        if differ:
            tally["makers DIFFERS"] += 1
            print("case %s: makers DIFFERS: %s" % (name, "; ".join(differ)))
        else:
            tally["makers EQUAL"] += 1
            print("case %s: makers EQUAL" % name)
    cases = len(inputs) + len(stops)
    print("run_kernel: cases %d; %s" % (cases, ", ".join("%s %d" % kv for kv in tally.items())))
    for half in ("eval", "makers"):
        total = sum(v for k, v in tally.items() if k.startswith(half + " "))
        print("run_kernel: %s counts sum to %d of %d cases" % (half, total, cases))
        if total != cases:
            stop("the %s counts do not sum to the cases" % half)
    return 1 if tally["eval DIFFERS"] or tally["makers DIFFERS"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
