"""Exercise pinned and sources record validation for one narrow reading in a disposable tree."""
import argparse
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ARTEFACT = "kernel/src/trunk/step.rs"
STATEMENT = ("For a declared kind and correctly typed identity values, when fact_id returns normally with Ok, "
             "its string consists of the kind ID, a colon and the hexadecimal SHA-256 of the ordered JSON "
             "array of the supplied identity values.")
READ = ("One-hand reading of fact_id in the stated step.rs. The function looks up the kind declaration and "
        "rejects incompatible identity values. Its Ok expression formats decl.id, a colon and the result of "
        "sha256::hex on json::ordered of that array. This describes the expression and its arguments. "
        "It establishes no application execution, correctness of other called functions, or whole-maker census.\n")


def write(path, value):
    path.write_text(json.dumps(value, sort_keys=True, indent=1) + "\n", encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scratch", required=True, type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(dir=args.scratch) as td:
        root = Path(td)
        artefact = root / ARTEFACT
        artefact.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / ARTEFACT, artefact)
        digest = hashlib.sha256(artefact.read_bytes()).hexdigest()
        sha = lambda b: hashlib.sha256(b).hexdigest()
        pid = sha(json.dumps({"pin": digest, "statement": STATEMENT}, sort_keys=True, separators=(",", ":")).encode())
        folder = root / "premises" / "footings" / pid
        folder.mkdir(parents=True)
        read = folder / "READ.txt"
        read.write_text(READ, encoding="utf-8")
        evidence = {"path": read.relative_to(root).as_posix(), "sha256": sha(read.read_bytes())}
        write(root/"premises/PREMISES.json", {"schema":"assure-core.premise/v1", "premises":[
            {"id": pid, "artefact":{"kind":"file", "path":ARTEFACT, "sha":digest}, "statement":STATEMENT,
             "scope":"kernel/trunk", "source":"One read of the fact_id final expression.", "status":"premised", "proof":None}
        ]})
        shutil.copyfile(ROOT/"premises/FLOOR.json", root/"premises/FLOOR.json")
        rec = {"schema":"assure-core.premise-footing/v1", "premise":pid, "kind":"read", "grade":"genesis",
               "read":evidence, "pinned":{"path":ARTEFACT,"sha256":digest}, "clauses":1, "not_established":[
                   {"what":"A read of it by a second hand, at each source the record lists.",
                    "work":"An independent reading of the source pass."}]}
        record = folder.with_suffix(".json")
        write(record, rec)
        cmd = [sys.executable, "-I", "-B", ROOT/"ci/tools/premise_footings.py"]
        report = root/"check.json"
        def check():
            p = subprocess.run([*cmd, "check", "--repo", root, "--report", report], capture_output=True, text=True)
            if not report.is_file():
                raise SystemExit(p.stderr + p.stdout)
            return p.returncode, json.loads(report.read_text())
        rc, result = check()
        negative = [(f["rule"], f["why"]) for f in result["refused"]]
        if rc != 1 or not any(r == "record-genesis-debt" for r, _ in negative):
            raise SystemExit(f"pinned wrong-debt control differed {result}")
        rec["not_established"][0]["what"] = "A read of it by a second hand, at the sum the record pins."
        write(record, rec)
        report.unlink()
        rc, result = check()
        if rc or result["count"] or result["records"] != 1:
            raise SystemExit(f"pinned genesis control differed {result}")
        rec["grade"] = "gold"
        write(record, rec)
        report.unlink()
        rc, result = check()
        bad_grade = [(f["rule"], f["why"]) for f in result["refused"]]
        if rc != 1 or not any(r == "record-grade" for r, _ in bad_grade):
            raise SystemExit(f"pinned invalid-grade control differed {result}")
        rec["grade"] = "genesis"
        rec["not_established"][0]["what"] = "A read of it by a second hand, at each source the record lists."
        for field in ("clauses", "pinned"):
            del rec[field]
        rec.update(under=[{"subject":"kernel.fact_id", "texts":[digest]}], sources=[{"name":"step.rs", "sha256":digest, "clauses":1}])
        write(record, rec)
        report.unlink()
        rc, result = check()
        if rc or result["count"] or result["records"] != 1:
            raise SystemExit(f"source control differed {result}")
        ids, printed = root/"ids.json", root/"print.json"
        write(ids, [pid])
        subprocess.run([*cmd, "print", "--repo", root, "--ids", ids, "--out", printed],
                       capture_output=True, text=True, check=True)
        document = json.loads(printed.read_text())
        entry, = document["premises"]
        if entry["why"] != "meets-genesis" or entry["meets_floor"] is not True:
            raise SystemExit(f"source print differed {entry}")
        floor_path = root / "premises/FLOOR.json"
        floor = json.loads(floor_path.read_bytes())
        floor["genesis"] = "refused"
        write(floor_path, floor)
        printed.unlink()
        subprocess.run([*cmd, "print", "--repo", root, "--ids", ids, "--out", printed],
                       capture_output=True, text=True, check=True)
        strict, = json.loads(printed.read_bytes())["premises"]
        if strict["meets_floor"] is not False or strict["why"] != "genesis-refused":
            raise SystemExit(f"genesis-refused policy differed {strict}")
        print(json.dumps({"pinned_one_hand":negative,"source_one_hand":entry["why"],"genesis_refused_control":strict["why"],
                          "file_sha256":digest,"statement":STATEMENT,"premise":pid}, sort_keys=True))


if __name__ == "__main__":
    main()
