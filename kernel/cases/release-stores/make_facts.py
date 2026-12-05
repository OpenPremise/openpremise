"""Make each case's facts as the half writes them, as the facts of kernel/cases/write-readings and
kernel/cases/reach-stores were made: the case's files laid from its SOURCES.json in a scratch folder, made a snapshot
by the tree's snapshot tool, and the kernel's facts word (`assure-kernel facts --profile python/fastapi`) run over it
beside the case's declaration.json with the inputs kernel/cases/fastapi-guard/run_kernel.py hands it (the profile's
HEAD.json vocabulary, caps and pinned tables; the cut of the built makers' table; RULES.json; WORDS.json). The
facts document is written to CASE/FACTS.json as a JSON list, keys sorted, indent 1, a line feed at the end, as
reach-stores' are. With --keep, as write-readings' are: only the facts of the kinds the write readings read, of a
file, and of the enclosures those at distance 1, in the document's order, written with indent 0.

    python3.14 -I -B make_facts.py --kernel BIN --work DIR [--keep] [--check] CASE_DIR...

With --check nothing is written: each case's made document is held to its FACTS.json byte for byte and one line
`SAME` or `DIFFERS` printed for it, with a last line of counts. It runs BIN and the tree's own tools, each by an
argument list with an empty environment but for the search path; it imports nothing of the cases.
"""
import hashlib, json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PROFILE = os.path.join(TREE, "kernel", "profiles", "python", "fastapi")
# the kinds the write readings read (kernel/src/pysyn/writes.rs, its doc comment), kept in their cases' facts
KEEP = ["pysyn.module_name", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.enclosure",
        "syn.reference", "syn.scope"]


def kept(f):
    """A fact the write readings' cases keep: of one of their kinds, of a file (its `path` written), and for an
    enclosure at distance 1 alone (the readings read no other)."""
    v = f.get("values") or {}
    if f["kind"] not in KEEP or v.get("path") is None:
        return False
    return f["kind"] != "syn.enclosure" or v.get("distance") == 1


def sha(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def run(argv):
    p = subprocess.run(argv, capture_output=True, text=True, env={"PATH": "/usr/bin:/bin:/usr/local/bin"})
    return p.returncode, (p.stdout + p.stderr).strip().splitlines()


def inputs(work):
    head = load(os.path.join(PROFILE, "HEAD.json"))
    vocab = [os.path.join(TREE, v["path"]) for v in head["tree_vocabulary"]] + [
        os.path.join(PROFILE, "identity", n) for n in ("KINDS.maker.json", "KINDS.answers.json")]
    caps = [os.path.join(TREE, c) for c in head["caps"]]
    pinned = [(t["name"], os.path.join(TREE, t["path"]))
              for t in (head["interpreter"] or {}).get("tables", []) + head["tables"]]
    table = os.path.join(work, "table.json")
    cut = [sys.executable, "-I", "-B", os.path.join(TREE, "tools", "cut_makers_table.py"),
           "--table", os.path.join(TREE, "kernel", "src", "trunk", "BUILT-MAKERS.json")]
    for v in vocab:
        cut += ["--kinds", v]
    code, said = run(cut + ["--out", table, "--report", os.path.join(work, "table-report.json")])
    if code != 0:
        sys.exit("make_facts: the cut tool: exit %d: %s" % (code, " ".join(said)))
    return vocab, caps, pinned, table


def made(kernel, folder, work, vocab, caps, pinned, table):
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
        sys.exit("make_facts: snapshot tool exit %d: %s" % (code, " ".join(said)))
    decl = os.path.join(folder, "declaration.json")
    rules = os.path.join(PROFILE, "identity", "RULES.json")
    words = os.path.join(PROFILE, "WORDS.json")
    argv = [kernel, "facts", "--profile", "python/fastapi", "--snapshot", snap, "--snapshot-sha256", sha(snap),
            "--declaration", decl, "--declaration-sha256", sha(decl)]
    for v in vocab:
        argv += ["--vocabulary", v, "--vocabulary-sha256", sha(v)]
    argv += ["--table", table, "--table-sha256", sha(table), "--served", "no",
             "--out", os.path.join(work, "facts.json"), "--names-out", os.path.join(work, "names.json"),
             "--rules", rules, "--rules-sha256", sha(rules), "--words", words, "--words-sha256", sha(words)]
    for c in caps:
        argv += ["--caps", c, "--caps-sha256", sha(c)]
    for name, path in pinned:
        argv += ["--pinned-table", name, "--pinned-table-file", path, "--pinned-table-sha256", sha(path)]
    code, said = run(argv)
    if code != 0:
        sys.exit("make_facts: facts word exit %d: %s" % (code, " ".join(said)))
    doc = load(os.path.join(work, "facts.json"))
    return doc["facts"] if isinstance(doc, dict) else doc


def main(argv):
    if len(argv) < 5 or argv[0] != "--kernel" or argv[2] != "--work":
        sys.exit("usage: make_facts.py --kernel BIN --work DIR [--keep] [--check] CASE_DIR...")
    kernel, work = os.path.abspath(argv[1]), os.path.abspath(argv[3])
    rest = argv[4:]
    keep = "--keep" in rest
    check = "--check" in rest
    cases = [c for c in rest if c not in ("--keep", "--check")]
    if os.path.exists(work):
        sys.exit("make_facts: --work names a path that exists")
    os.makedirs(work)
    vocab, caps, pinned, table = inputs(work)
    same = differs = 0
    for n, c in enumerate(cases):
        facts = made(kernel, c, os.path.join(work, "case-%d" % n), vocab, caps, pinned, table)
        if keep:
            facts = [f for f in facts if kept(f)]
        text = json.dumps(facts, indent=0 if keep else 1, sort_keys=True, ensure_ascii=False) + "\n"
        out = os.path.join(c, "FACTS.json")
        if check:
            with open(out, "rb") as f:
                had = f.read()
            ok = had == text.encode("utf-8")
            same += ok
            differs += not ok
            print("%s %s made %s landed %s" % ("SAME" if ok else "DIFFERS", os.path.relpath(c, TREE),
                                              hashlib.sha256(text.encode("utf-8")).hexdigest(),
                                              hashlib.sha256(had).hexdigest()))
        else:
            with open(out, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
            print("WROTE %s facts %d sha256 %s" % (os.path.relpath(out, TREE), len(facts), sha(out)))
    if check:
        print("cases %d same %d differs %d" % (same + differs, same, differs))
        sys.exit(1 if differs else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
