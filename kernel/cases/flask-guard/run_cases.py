"""The kernel's words over every case of this folder, held to EXPECTED.txt line by line.

    python3.14 -I -B kernel/cases/flask-guard/run_cases.py --kernel BIN --work DIR [CASE ...]
    python3.14 -I -B kernel/cases/flask-guard/run_cases.py --kernel BIN --work DIR --table

BIN is a built `assure-kernel` of the tree this file stands in; DIR is a folder this program makes and writes its
scratch in (it must not exist). The cases named run, in the order of EXPECTED.txt; with none named, every case runs.

THE PINNED FOLDER is laid once from this tree by the tree's folder tool (`tools/profile_folder.py lay --profile
python/flask --served yes`). EACH CASE is laid from its own folder: the files of `apps/<case>/SOURCES.json` (each path
with its lines, the text its lines joined by line feeds) under DIR, each held to the sha256 the SOURCES.json's own
`SHA256SUMS` lines give it, and so is `apps/<case>/declaration.json`; every file of those lines must be there and no
other. The laid files are made a snapshot by the tree's snapshot tool (`tools/py_ast_snapshot.py`) and handed to the
check word with the declaration, the pinned folder and the folder's `FOOTINGS.json`:

    BIN check --profile python/flask --pinned PIN --snapshot SNAP --declaration DECL --footings FOOTINGS.json --out OUT/claims.json

The program runs BIN and the two tools, each by an argument list, never a command string, BIN with an empty
environment; it reads this folder, the two tools and BIN, and no other file and no network. No source is imported or
run. It decides nothing: every word it prints is the check word's.

THE LINES of EXPECTED.txt, `CASE KIND ...`, each held where the text made from the run is that line exactly:

- `CASE claim ID WORD`: the `word` of each claim of `claims.json` whose `obligation_id` is ID, joined by commas in the
  document's order (`absent` where there is none).
- `CASE answer ID WORD`: the same, of each such claim's `answer_word`, written `null` where the claim has none.
- `CASE gap CONSTRUCT`: `facts.json` holds at least one `syn.gap` fact of that construct.
- `CASE factory_condition STATE`: each known declaration-scoped factory condition in the fact document, or `absent`.
- `CASE no_gap CONSTRUCT`: no such gap is present in the completed fact document.
- `CASE gaps C=N,...`: every `syn.gap` construct of `facts.json` with its count, in name order (`none` where there is
  no gap).
- `CASE stop RC LINE`: the check word ends RC, LINE the first line of its standard error.
- `# ...`: a note; it names what the lines below it stand for and holds nothing.

Every line but `stop` needs an answer: a run that stops fails each of them. A case's lines are written before the case
is first run, and a line is never changed to meet a run.

THE TABLE (`--table`, every case run, none named): after the lines, one line `TABLE` for each refusal of the
profile: each answer word of `kernel/profiles/python/flask/WORDS.json` whose reading is `not_established`, and each
`flask.*` gap construct the reader writes (each `Word::<name> => "flask.<construct>"` arm of
`kernel/src/flask/mod.rs`, read as text). Beside it, the first case by name that reads it (its claim not established,
and its answer word that word, or a gap of that construct among its facts) whose twin decides (`<case>-twin`, its claim
holds or disproven), with the twin's claim and answer words; or `no pair` and why: no case reads it, or no case that
reads it has a twin that decides. Last, `table refusals N paired P unpaired U`. The table is printed, never held: the
lines alone decide the exit.

It prints one line a line held (`SAME`) or not (`DIFFER`, with what the run gave), one line a case (`CASE <case> SAME`
or `CASE <case> DIFFER`), and last `cases N same S differ D`. It exits 0 where every case is SAME, 1 where one
DIFFERs, 2 on a fault of its own inputs (a file not found, a sum that differs, a line of no known kind, a case with no
folder or a folder with no line, a tool that does not end 0).
"""

import hashlib
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PROFILE = "python/flask"
KINDS = ("claim", "answer", "gap", "no_gap", "gaps", "factory_condition", "stop")
BOUND = 900


def fault(text):
    print("run_cases: " + text, file=sys.stderr)
    sys.exit(2)


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


def read_expected():
    path = os.path.join(HERE, "EXPECTED.txt")
    order = []
    lines = {}
    with open(path, encoding="utf-8") as f:
        for n, raw in enumerate(f.read().split("\n"), 1):
            if not raw or raw.startswith("#"):
                continue
            parts = raw.split(" ")
            if len(parts) < 3 or parts[1] not in KINDS:
                fault("EXPECTED.txt line %d is of no known kind: %s" % (n, raw))
            case = parts[0]
            if case not in lines:
                order.append(case)
                lines[case] = []
            lines[case].append(raw)
    return order, lines


def safe_path(p):
    return p and not p.startswith("/") and "\\" not in p and all(s not in ("", ".", "..") for s in p.split("/"))


def lay_case(case, into):
    folder = os.path.join(HERE, "apps", case)
    try:
        with open(os.path.join(folder, "SOURCES.json"), encoding="utf-8") as f:
            sources = json.load(f)
        with open(os.path.join(folder, "declaration.json"), "rb") as f:
            decl = f.read()
    except OSError as e:
        fault("case %s: %s" % (case, e))
    sums = {}
    for line in sources.get("SHA256SUMS", []):
        if not line:
            continue
        digest, sep, name = line.partition("  ")
        if not sep or len(digest) != 64 or not safe_path(name) or name in sums:
            fault("case %s: a SHA256SUMS line not read: %s" % (case, line))
        sums[name] = digest
    laid = {"declaration.json": decl}
    src = os.path.join(into, "src")
    for name, text_lines in sorted(sources.items()):
        if name == "SHA256SUMS":
            continue
        if not safe_path(name) or name == "declaration.json" or not isinstance(text_lines, list):
            fault("case %s: a source path not read: %s" % (case, name))
        data = "\n".join(text_lines).encode("utf-8")
        laid[name] = data
        dest = os.path.join(src, *name.split("/"))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as f:
            f.write(data)
    if sorted(laid) != sorted(sums):
        fault("case %s: the files laid %s are not the files summed %s" % (case, sorted(laid), sorted(sums)))
    for name, data in sorted(laid.items()):
        if sha256_bytes(data) != sums[name]:
            fault("case %s: %s differs from its sum" % (case, name))
    decl_path = os.path.join(into, "declaration.json")
    with open(decl_path, "wb") as f:
        f.write(decl)
    return src, decl_path


def facts_of(node):
    if isinstance(node, dict):
        if isinstance(node.get("kind"), str):
            yield node
        for v in node.values():
            yield from facts_of(v)
    elif isinstance(node, list):
        for v in node:
            yield from facts_of(v)


def table(results):
    with open(os.path.join(TREE, "kernel", "profiles", "python", "flask", "WORDS.json"), encoding="utf-8") as f:
        words = [r["word"] for r in json.load(f)["readings"] if r.get("reading") == "not_established"]
    with open(os.path.join(TREE, "kernel", "src", "flask", "mod.rs"), encoding="utf-8") as f:
        constructs = sorted(set(re.findall(r'Word::[A-Za-z]+ => "(flask\.[a-z_]+)"', f.read())))

    def auth1(got, field):
        vals = [c.get(field) for c in (got["claims"] or []) if c.get("obligation_id") == "AUTH-1"]
        return vals[0] if len(vals) == 1 else None

    paired = 0
    rows = [("answer_word", w) for w in words] + [("gap", c) for c in constructs]
    for kind, refusal in rows:
        readers = []
        for case in sorted(results):
            got = results[case]
            if case.endswith("-twin") or got["rc"] != 0 or auth1(got, "word") != "not_established":
                continue
            if (kind == "answer_word" and auth1(got, "answer_word") == refusal) or (kind == "gap" and got["gaps"].get(refusal)):
                readers.append(case)
        pair = None
        for case in readers:
            twin = results.get(case + "-twin")
            if twin and twin["rc"] == 0 and auth1(twin, "word") in ("holds", "disproven"):
                pair = (case, auth1(twin, "word"), auth1(twin, "answer_word"))
                break
        if pair:
            paired += 1
            print("TABLE %s %s | case %s | twin %s-twin decides %s/%s" % (kind, refusal, pair[0], pair[0], pair[1], pair[2]))
        elif readers:
            print("TABLE %s %s | no pair: read by %s, no twin of which decides" % (kind, refusal, ", ".join(readers)))
        else:
            print("TABLE %s %s | no pair: no case of this folder reads it" % (kind, refusal))
    print("table refusals %d paired %d unpaired %d" % (len(rows), paired, len(rows) - paired))


def run_case(kernel, pin, footings, case, work):
    out = os.path.join(work, "out")
    os.makedirs(out)
    src, decl = lay_case(case, work)
    snap = os.path.join(work, "snapshot.json")
    sp = subprocess.run([sys.executable, "-I", "-B", os.path.join(TREE, "tools", "py_ast_snapshot.py"), "--input", src, "--out", snap],
                        cwd=TREE, capture_output=True, text=True, timeout=BOUND)
    if sp.returncode != 0 or not os.path.isfile(snap):
        fault("case %s: the snapshot tool ended %d: %s" % (case, sp.returncode, sp.stderr.strip()[:200]))
    cp = subprocess.run([kernel, "check", "--profile", PROFILE, "--pinned", pin, "--snapshot", snap, "--declaration", decl,
                         "--footings", footings, "--out", os.path.join(out, "claims.json")],
                        cwd=work, env={}, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=BOUND)
    got = {"rc": cp.returncode, "err": (cp.stderr.split("\n") or [""])[0], "claims": None, "gaps": None}
    if cp.returncode == 0:
        with open(os.path.join(out, "claims.json"), encoding="utf-8") as f:
            got["claims"] = json.load(f).get("claims", [])
        gaps = {}
        factory_conditions = []
        with open(os.path.join(out, "facts.json"), encoding="utf-8") as f:
            for fact in facts_of(json.load(f)):
                vals = fact.get("values") if isinstance(fact.get("values"), dict) else fact.get("operands")
                if fact.get("kind") == "flask.factory_extension_condition":
                    if fact.get("status") == "known" and (vals or {}).get("doc") == "declaration":
                        factory_conditions.append(str(vals.get("condition_state")))
                    else:
                        factory_conditions.append("unread")
                if fact.get("kind") != "syn.gap":
                    continue
                c = str((vals or {}).get("construct"))
                gaps[c] = gaps.get(c, 0) + 1
        got["gaps"] = gaps
        got["factory_conditions"] = factory_conditions
    return got


def made_line(line, got):
    case, kind, rest = line.split(" ", 2)
    if kind == "stop":
        return "%s stop %d %s" % (case, got["rc"], got["err"])
    if got["rc"] != 0:
        return "%s stopped: %d %s" % (case, got["rc"], got["err"])
    if kind in ("claim", "answer"):
        ob = rest.split(" ")[0]
        field = "word" if kind == "claim" else "answer_word"
        words = ["null" if c.get(field) is None else str(c.get(field)) for c in got["claims"] if c.get("obligation_id") == ob]
        return "%s %s %s %s" % (case, kind, ob, ",".join(words) if words else "absent")
    if kind == "factory_condition":
        return "%s factory_condition %s" % (case, ",".join(got["factory_conditions"]) or "absent")
    if kind == "gap":
        n = got["gaps"].get(rest, 0)
        return line if n else "%s gap %s absent" % (case, rest)
    if kind == "no_gap":
        n = got["gaps"].get(rest, 0)
        return line if n == 0 else "%s no_gap %s observed %d" % (case, rest, n)
    counts = ",".join("%s=%d" % (c, n) for c, n in sorted(got["gaps"].items()))
    return "%s gaps %s" % (case, counts or "none")


def main(argv):
    args, named, kernel, work, want_table = list(argv), [], None, None, False
    while args:
        a = args.pop(0)
        if a == "--table":
            want_table = True
        elif a in ("--kernel", "--work") and args:
            v = args.pop(0)
            kernel, work = (v, work) if a == "--kernel" else (kernel, v)
        elif a.startswith("--"):
            fault("usage: run_cases.py --kernel BIN --work DIR [CASE ...] | --table")
        else:
            named.append(a)
    if not kernel or not work:
        fault("usage: run_cases.py --kernel BIN --work DIR [CASE ...]")
    kernel, work = os.path.abspath(kernel), os.path.abspath(work)
    if os.path.exists(work):
        fault("the work folder exists: " + work)
    if not os.path.isfile(kernel):
        fault("no kernel at " + kernel)
    footings = os.path.join(HERE, "FOOTINGS.json")
    if not os.path.isfile(footings):
        fault("no FOOTINGS.json")
    order, lines = read_expected()
    folders = sorted(d for d in os.listdir(os.path.join(HERE, "apps")) if os.path.isdir(os.path.join(HERE, "apps", d)))
    if sorted(order) != folders:
        fault("the cases of EXPECTED.txt are not the folders of apps/: %s" % sorted(set(order) ^ set(folders)))
    for n in named:
        if n not in lines:
            fault("no case %s" % n)
    if want_table and named:
        fault("--table runs every case: name none")
    run = [c for c in order if not named or c in named]
    os.makedirs(work)
    pin = os.path.join(work, "pin")
    lp = subprocess.run([sys.executable, "-I", "-B", os.path.join(TREE, "tools", "profile_folder.py"), "lay", "--repo", TREE,
                         "--profile", PROFILE, "--served", "yes", "--out", pin], cwd=TREE, capture_output=True, text=True, timeout=BOUND)
    if lp.returncode != 0:
        fault("the folder tool ended %d: %s" % (lp.returncode, (lp.stderr or lp.stdout).strip()[-200:]))
    print("pinned folder laid: MANIFEST.json sha256 %s" % sha256_bytes(open(os.path.join(pin, "MANIFEST.json"), "rb").read()))
    print("footings: FOOTINGS.json sha256 %s" % sha256_bytes(open(footings, "rb").read()))
    same = differ = 0
    results = {}
    for case in run:
        got = run_case(kernel, pin, footings, case, os.path.join(work, "cases", case))
        results[case] = got
        held = True
        for line in lines[case]:
            made = made_line(line, got)
            if made == line:
                print("SAME " + line)
            else:
                held = False
                print("DIFFER " + line + " | got: " + made)
        print("CASE %s %s" % (case, "SAME" if held else "DIFFER"))
        same, differ = (same + 1, differ) if held else (same, differ + 1)
    print("cases %d same %d differ %d" % (len(run), same, differ))
    if want_table:
        table(results)
    return 0 if differ == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
