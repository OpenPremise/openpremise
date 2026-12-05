"""Make each write readings case's facts: the kernel's facts word (`assure-kernel facts --profile python/fastapi`) over
the case's source, laid from CASE/SOURCES.json, made a snapshot by the tree's snapshot tool and handed beside
CASE/declaration.json, with the files the FastAPI guard folder's own runner hands it (its run_kernel.py,
`made_facts`). Of the made document's facts list, the facts the write readings read are written as OUT/CASE/FACTS.json
in the list's order: those of the kinds KEEP whose values name a path, and of syn.enclosure those at distance 1;
no indent, keys sorted, a newline at the end.

    python3.14 -I -B make_facts.py --kernel BIN --work DIR --out OUT CASE...

BIN is a built `assure-kernel` of this tree; DIR and OUT are folders this program makes (they must not exist).
It runs BIN and the tree's own tools by an argument list, never a command string; it reads no network. It prints
one line a case: the case, the sha256 of the FACTS.json it wrote and, where CASE/FACTS.json stands, SAME or
DIFFERS against it.
"""
import hashlib, json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PROFILE = os.path.join(TREE, "kernel", "profiles", "python", "fastapi")


# the kinds the write readings read (kernel/src/pysyn/writes.rs, WHAT THEY READ)
KEEP = ("pysyn.module_name", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.enclosure",
        "syn.reference", "syn.scope")


def kept(f):
    v = f.get("values") or {}
    if f.get("kind") not in KEEP or v.get("path") is None:
        return False
    return f["kind"] != "syn.enclosure" or v.get("distance") == 1


def stop(text):
    print("make_facts: " + text, file=sys.stderr)
    sys.exit(2)


def sha(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def run(argv):
    p = subprocess.run(argv, capture_output=True, text=True, env={"PATH": "/usr/bin:/bin:/usr/local/bin"})
    return p.returncode, (p.stdout + p.stderr).strip().splitlines()


def main(argv):
    if len(argv) < 7 or argv[0] != "--kernel" or argv[2] != "--work" or argv[4] != "--out":
        stop("usage: make_facts.py --kernel BIN --work DIR --out OUT CASE...")
    kernel, work, out = (os.path.abspath(a) for a in (argv[1], argv[3], argv[5]))
    if not os.path.isfile(kernel):
        stop("--kernel names no file")
    if os.path.exists(work) or os.path.exists(out):
        stop("--work or --out names a path that exists")
    os.makedirs(work)
    os.makedirs(out)
    head = load(os.path.join(PROFILE, "HEAD.json"))
    vocabulary = [os.path.join(TREE, v["path"]) for v in head["tree_vocabulary"]] + [
        os.path.join(PROFILE, "identity", n) for n in ("KINDS.maker.json", "KINDS.answers.json")]
    rules = os.path.join(PROFILE, "identity", "RULES.json")
    words = os.path.join(PROFILE, "WORDS.json")
    caps = [os.path.join(TREE, c) for c in head["caps"]]
    pinned = [(t["name"], os.path.join(TREE, t["path"]))
              for t in (head["interpreter"] or {}).get("tables", []) + head["tables"]]
    table = os.path.join(work, "table.json")
    cut = [sys.executable, "-I", "-B", os.path.join(TREE, "tools", "cut_makers_table.py"),
           "--table", os.path.join(TREE, "kernel", "src", "trunk", "BUILT-MAKERS.json")]
    for v in vocabulary:
        cut += ["--kinds", v]
    code, said = run(cut + ["--out", table, "--report", os.path.join(work, "table-report.json")])
    if code != 0:
        stop("the cut tool: exit %d: %s" % (code, " ".join(said)))
    bad = 0
    for n, name in enumerate(argv[6:]):
        folder = os.path.join(HERE, name)
        w = os.path.join(work, "case-%d" % n)
        os.makedirs(os.path.join(w, "in"))
        for path, lines in load(os.path.join(folder, "SOURCES.json")).items():
            p = os.path.join(w, "in", path)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lines))
        snap = os.path.join(w, "snapshot.json")
        code, said = run([sys.executable, "-I", "-B", os.path.join(TREE, "tools", "py_ast_snapshot.py"),
                          "--input", os.path.join(w, "in"), "--out", snap])
        if code != 0:
            stop("case %s: snapshot tool exit %d: %s" % (name, code, " ".join(said)))
        decl = os.path.join(folder, "declaration.json")
        a = [kernel, "facts", "--profile", "python/fastapi", "--snapshot", snap, "--snapshot-sha256", sha(snap),
             "--declaration", decl, "--declaration-sha256", sha(decl)]
        for v in vocabulary:
            a += ["--vocabulary", v, "--vocabulary-sha256", sha(v)]
        a += ["--table", table, "--table-sha256", sha(table), "--served", "no",
              "--out", os.path.join(w, "facts.json"), "--names-out", os.path.join(w, "names.json"),
              "--rules", rules, "--rules-sha256", sha(rules), "--words", words, "--words-sha256", sha(words)]
        for c in caps:
            a += ["--caps", c, "--caps-sha256", sha(c)]
        for tname, path in pinned:
            a += ["--pinned-table", tname, "--pinned-table-file", path, "--pinned-table-sha256", sha(path)]
        code, said = run(a)
        if code != 0:
            stop("case %s: facts word exit %d: %s" % (name, code, " ".join(said)))
        doc = load(os.path.join(w, "facts.json"))
        facts = [f for f in (doc["facts"] if isinstance(doc, dict) else doc) if kept(f)]
        os.makedirs(os.path.join(out, name))
        made = os.path.join(out, name, "FACTS.json")
        with open(made, "w", encoding="utf-8", newline="\n") as f:
            json.dump(facts, f, indent=0, sort_keys=True)
            f.write("\n")
        here = os.path.join(folder, "FACTS.json")
        word = ""
        if os.path.isfile(here):
            same = sha(here) == sha(made)
            bad += not same
            word = " SAME" if same else " DIFFERS"
        print("case %s: FACTS.json %s%s" % (name, sha(made), word))
    print("cases %d, differs %d" % (len(argv) - 6, bad))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
