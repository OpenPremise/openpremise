#!/usr/bin/env python3
"""Run the verdict reader's own rows (ROWS.json beside this file) against a reader.

    python3 -I -B tools/read_verdict_rows/run_rows.py [--reader PATH] [--python PATH]

For each row: a fresh folder holding the row's claims document as claims.json, its answer document (default {"facts": []})
as answer.json and its facts list (default []) as facts.json; the reader (default tools/read_verdict.py beside this folder) run as `PYTHON -I -B READER --out FOLDER`
with an empty environment but PATH; its exit, stdout and stderr, the folder's path written DIR in both, held to the
row's expect byte for byte. One ROW-OK or ROW-DIFFERS line a row (a differing row prints what it got), then
`READER-ROWS <n>, ok <k>, differs <d>`. Exit 0 only when every row is ok. Standard library only.
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ap = argparse.ArgumentParser()
ap.add_argument("--reader", default=str(HERE.parent / "read_verdict.py"))
ap.add_argument("--python", default=sys.executable)
a = ap.parse_args()
rows = json.loads((HERE / "ROWS.json").read_text(encoding="utf-8"))["rows"]
ok = bad = 0
for r in rows:
    d = Path(tempfile.mkdtemp(prefix="rv-"))
    try:
        (d / "claims.json").write_text(json.dumps(r["claims"], ensure_ascii=False), encoding="utf-8")
        ans = r.get("answer", {"facts": []})
        fcts = r.get("facts", [])
        (d / "answer.json").write_text(json.dumps(ans, ensure_ascii=False), encoding="utf-8")
        (d / "facts.json").write_text(json.dumps(fcts, ensure_ascii=False), encoding="utf-8")
        extra = r.get("args") or []
        p = subprocess.run([a.python, "-I", "-B", a.reader, "--out", str(d), *extra], capture_output=True, text=True,
                           env={"PATH": os.environ.get("PATH", "/usr/bin:/bin")}, timeout=60)
        got = {"exit": p.returncode, "stdout": p.stdout.replace(str(d), "DIR"), "stderr": p.stderr.replace(str(d), "DIR")}
    finally:
        shutil.rmtree(d, ignore_errors=True)
    if got == r["expect"]:
        ok += 1
        print("ROW-OK %s" % r["id"], flush=True)
    else:
        bad += 1
        print("ROW-DIFFERS %s | got exit %s, stdout %d bytes, stderr %r" % (r["id"], got["exit"], len(got["stdout"]),
                                                                           got["stderr"][:200]), flush=True)
print("READER-ROWS %d, ok %d, differs %d" % (len(rows), ok, bad))
sys.exit(0 if bad == 0 else 1)
