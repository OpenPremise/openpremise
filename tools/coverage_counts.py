#!/usr/bin/env python3
"""Every count the public pages state about what is built, read from the tree itself.

    python3.14 -I -B tools/coverage_counts.py --repo "$PWD" [--obligation PROFILE:ID]... [--claims CLAIMS.json] [--json]

README.md ("What is served today") and .github/LIMITS.md state counts that were typed by hand. This program prints
each of them from the files they are about, so a page can quote the line and a reader can run it again:

  profiles      kernel/lists/PROFILE-WORDS.json: the words whose state is built
  per profile   kernel/profiles/<word>/CLAIMS-TABLE.json and HEAD.json:
                  obligations   distinct obligation_id over the table's lines
                  ruled         obligations with at least one line whose answer_rule is not null
                  unruled       obligations minus ruled
                  lines         the table's lines (alternative_lines not counted)
                  theorem       lines whose theorem is not null
                  premises      distinct ids over every line's premise_ids and disproven_premise_ids
                  footed        those premises with a record premises/footings/<id>.json
                  tables        HEAD.json's tables (the interpreter's own tables not counted)
                  shapes        classes over the table's assumed_shapes (one entry or a list; 0 where it has none)
                  samples       whether kernel/samples/<word>/ stands
  ledger        premises/PREMISES.json: rows, rows per status, rows with a proof
  footings      premises/footings/*.json: record files, per kind, per grade (genesis or none)
  packs         packs/**/*.oppack: files, and the profiles that hold one
  rule files    kernel/profiles/**/RULES.json: files
  obligation    with --obligation PROFILE:ID: that obligation's table lines and the premise ids each names
  run           with --claims: a check's claims document, its counts, its not-established claims per reason,
                and the named obligations' claims

A footing record file is counted here; whether it passes is ci/tools/premise_footings.py check's to say. Standard
library only. It reads the tree and writes nothing. Exit 0 with the counts; exit 2 when a file it needs is absent or
not of its form, or when an --obligation names an id its profile's claims table has no line of.
"""
import argparse
import json
import os
import sys
from pathlib import Path
from typing import Iterator


class Setup(Exception):
    pass


def load(path: Path):
    try:
        return json.loads(path.read_bytes())
    except (OSError, ValueError) as e:
        raise Setup(f"{path}: {e}")


def profile_counts(repo: Path, word: str) -> dict:
    folder = repo / "kernel" / "profiles" / word
    table = load(folder / "CLAIMS-TABLE.json")
    lines = table.get("lines") if isinstance(table, dict) else None
    if not isinstance(lines, list):
        raise Setup(f"{folder / 'CLAIMS-TABLE.json'}: no lines list")
    obligations, ruled, premises = [], set(), set()
    for line in lines:
        oid = line["obligation_id"]
        if oid not in obligations:
            obligations.append(oid)
        if line.get("answer_rule") is not None:
            ruled.add(oid)
        premises.update(line.get("premise_ids") or [])
        premises.update(line.get("disproven_premise_ids") or [])
    footings = repo / "premises" / "footings"
    footed = sum(1 for p in premises if (footings / f"{p}.json").is_file())
    head_path = folder / "HEAD.json"
    head = load(head_path) if head_path.is_file() else {}
    shaped = table.get("assumed_shapes") or []   # one entry (an object) or a list of entries, each with its classes
    shapes = sum(len(e.get("classes") or []) for e in ([shaped] if isinstance(shaped, dict) else shaped))
    return {"obligations": len(obligations), "ruled": len(ruled), "unruled": len(obligations) - len(ruled),
            "lines": len(lines), "theorem": sum(1 for x in lines if x.get("theorem") is not None),
            "premises": len(premises), "footed": footed, "tables": len(head.get("tables") or []),
            "shapes": shapes, "samples": (repo / "kernel" / "samples" / word).is_dir(),
            "_lines": lines}


def obligation_premises(lines: list, oid: str) -> dict:
    """The table's lines of one obligation: how many premise ids each names, in table order, and the distinct ids over
    them all. Which line a claim is read by is a run's fact: claims.json says it (--claims). An id with no line in the
    table is a setup stop (counts), so a mistyped id never prints as an obligation with no premises."""
    per = [len(x.get("premise_ids") or []) for x in lines if x["obligation_id"] == oid]
    got = {p for x in lines if x["obligation_id"] == oid for p in (x.get("premise_ids") or [])}
    return {"lines": len(per), "per_line": per, "distinct": len(got)}


def claims_counts(path: Path, wanted: list) -> dict:
    """A claims document a check wrote: its counts member, and for each named obligation its claims' words and the
    premise ids each names."""
    doc = load(path)
    if not isinstance(doc, dict) or not isinstance(doc.get("claims"), list):
        raise Setup(f"{path}: no claims list")
    named = {spec.rpartition(":")[2] for spec in wanted}
    reasons = {}
    for c in doc["claims"]:
        if c.get("word") == "not_established":
            reasons[c.get("reason")] = reasons.get(c.get("reason"), 0) + 1
    return {"counts": doc.get("counts"), "not_established_reasons": dict(sorted(reasons.items())),
            "claims": [{"claim": c["claim_id"], "word": c["word"], "premises": len(c.get("premise_ids") or [])}
                       for c in doc["claims"] if c.get("obligation_id") in named]}


def counts(repo: Path, wanted: list, claims=None) -> dict:
    words = load(repo / "kernel" / "lists" / "PROFILE-WORDS.json").get("words")
    if not isinstance(words, list):
        raise Setup("kernel/lists/PROFILE-WORDS.json: no words list")
    built = [w["word"] for w in words if w.get("state") == "built"]
    profiles = {w: profile_counts(repo, w) for w in built}
    out = {"profiles_built": len(built), "profiles": {}}
    for w, c in profiles.items():
        out["profiles"][w] = {k: v for k, v in c.items() if not k.startswith("_")}
    out["claim_lines"] = sum(c["lines"] for c in profiles.values())
    out["claim_lines_with_theorem"] = sum(c["theorem"] for c in profiles.values())
    out["obligations"] = {}
    for spec in wanted:
        word, _, oid = spec.rpartition(":")
        if word not in profiles:
            raise Setup(f"--obligation {spec}: {word} is no built profile")
        out["obligations"][spec] = obligation_premises(profiles[word]["_lines"], oid)
        if not out["obligations"][spec]["lines"]:
            raise Setup(f"--obligation {spec}: {word}'s claims table has no line of {oid}")
    ledger = load(repo / "premises" / "PREMISES.json").get("premises")
    if not isinstance(ledger, list):
        raise Setup("premises/PREMISES.json: no premises list")
    status = {}
    for row in ledger:
        status[row["status"]] = status.get(row["status"], 0) + 1
    out["ledger"] = {"rows": len(ledger), "status": dict(sorted(status.items())),
                     "with_proof": sum(1 for r in ledger if r.get("proof") is not None)}
    kinds, grades, n = {}, {}, 0
    folder = repo / "premises" / "footings"
    for name in sorted(os.listdir(folder)):
        if not name.endswith(".json") or not (folder / name).is_file():
            continue
        rec = load(folder / name)
        n += 1
        kinds[rec.get("kind")] = kinds.get(rec.get("kind"), 0) + 1
        g = rec.get("grade") or "none"
        grades[g] = grades.get(g, 0) + 1
    out["footings"] = {"records": n, "kind": dict(sorted(kinds.items())), "grade": dict(sorted(grades.items()))}
    packs = sorted(p.relative_to(repo / "packs").as_posix() for p in (repo / "packs").rglob("*.oppack"))
    out["packs"] = {"files": len(packs), "profiles": sorted({p.split("/")[0] for p in packs})}
    out["rule_files"] = sum(1 for _ in (repo / "kernel" / "profiles").rglob("RULES.json"))
    if claims is not None:
        out["run"] = claims_counts(Path(claims), wanted)
    return out


def lines_of(c: dict) -> Iterator[str]:
    yield f"profiles built: {c['profiles_built']}"
    for w, p in c["profiles"].items():
        yield (f"profile {w}: obligations {p['obligations']}, ruled {p['ruled']}, unruled {p['unruled']}, "
               f"lines {p['lines']}, theorem {p['theorem']}, premises {p['premises']}, footed {p['footed']}, "
               f"tables {p['tables']}, shapes {p['shapes']}, samples {'yes' if p['samples'] else 'no'}")
    yield f"claim lines: {c['claim_lines']}, with a theorem: {c['claim_lines_with_theorem']}"
    for spec, o in c["obligations"].items():
        yield (f"obligation {spec}: table lines {o['lines']}, premises per line "
               f"{','.join(str(n) for n in o['per_line']) or '-'}, distinct {o['distinct']}")
    led = c["ledger"]
    yield (f"ledger rows: {led['rows']}; " + ", ".join(f"{k} {v}" for k, v in led["status"].items())
           + f"; with a proof {led['with_proof']}")
    f = c["footings"]
    yield (f"footing records: {f['records']}; " + ", ".join(f"{k} {v}" for k, v in f["kind"].items()) + "; "
           + ", ".join(f"grade {k} {v}" for k, v in f["grade"].items()))
    yield f"packs: {c['packs']['files']} files, profiles {', '.join(c['packs']['profiles']) or 'none'}"
    yield f"rule files: {c['rule_files']}"
    if "run" in c:
        yield "run counts: " + json.dumps(c["run"]["counts"], sort_keys=True)
        yield "run not established by reason: " + ", ".join(f"{k} {v}" for k, v in
                                                            c["run"]["not_established_reasons"].items())
        for x in c["run"]["claims"]:
            yield f"run claim {x['claim']}: {x['word']}, premises {x['premises']}"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="coverage_counts.py", allow_abbrev=False)
    ap.add_argument("--repo", required=True)
    ap.add_argument("--obligation", action="append", default=[], metavar="PROFILE:ID")
    ap.add_argument("--claims", metavar="CLAIMS.json", help="a claims document a check wrote: its counts, and the "
                                                             "words and premises of the --obligation claims")
    ap.add_argument("--json", action="store_true")
    try:
        a = ap.parse_args(argv)
    except SystemExit as e:
        return 2 if e.code else 0
    try:
        c = counts(Path(a.repo), a.obligation, a.claims)
    except (Setup, KeyError, TypeError, AttributeError, OSError) as e:
        print(f"coverage_counts: setup: {type(e).__name__}: {e}", file=sys.stderr)
        return 2
    if a.json:
        print(json.dumps(c, indent=1, sort_keys=True))
    else:
        for line in lines_of(c):
            print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
