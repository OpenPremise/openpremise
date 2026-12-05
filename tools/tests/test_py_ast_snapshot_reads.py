"""Checks that tools/PY-AST-SNAPSHOT-READS.json declares every runtime tree read of tools/py_ast_snapshot.py."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from tools import py_ast_snapshot

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "tools/PY-AST-SNAPSHOT-READS.json"


class PyAstSnapshotReadsTest(unittest.TestCase):
    def test_manifest_shape_and_files(self):
        doc = json.loads(MANIFEST.read_text(encoding="utf-8"))
        self.assertEqual(set(doc), {"schema", "tool", "reads"})
        self.assertEqual(doc["schema"], "openpremise.tool-runtime-reads/v1")
        self.assertEqual(doc["tool"], "tools/py_ast_snapshot.py")
        self.assertIsInstance(doc["reads"], list)
        self.assertGreaterEqual(len(doc["reads"]), 1)
        for rel in doc["reads"]:
            self.assertIsInstance(rel, str)
            self.assertFalse(rel.startswith("/") or ".." in Path(rel).parts)
            target = ROOT / rel
            self.assertTrue(target.is_file() and not target.is_symlink(), rel)
        self.assertIn(py_ast_snapshot.VOCAB.relative_to(ROOT).as_posix(), doc["reads"])

    def test_staged_tool_runs_with_declared_reads_only(self):
        doc = json.loads(MANIFEST.read_text(encoding="utf-8"))
        with tempfile.TemporaryDirectory(prefix="py-ast-reads-") as td:
            base = Path(td).resolve()
            stage = base / "stage"
            for rel in [doc["tool"], *doc["reads"]]:
                dst = stage / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / rel, dst)
            app = base / "app"
            app.mkdir()
            (app / "sample.py").write_text("x = 1\n", encoding="utf-8")
            out = base / "snap.json"
            staged_tool = stage / doc["tool"]
            if (sys.implementation.name, sys.version_info[:3]) == ("cpython", py_ast_snapshot.PINNED):
                res = subprocess.run(
                    [sys.executable, "-I", "-B", str(staged_tool), "--input", str(app), "--out", str(out)],
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(res.returncode, 0, res.stderr)
                snap = json.loads(out.read_text(encoding="utf-8"))
                self.assertEqual(snap["schema"], py_ast_snapshot.SCHEMA)
                self.assertIn("sample.py", snap["files"])
                # Removing the declared companion file fails cleanly with VOCAB_LINE.
                (stage / doc["reads"][0]).unlink()
                bad = subprocess.run(
                    [sys.executable, "-I", "-B", str(staged_tool), "--input", str(app), "--out", str(base / "bad.json")],
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(bad.returncode, 1)
                self.assertEqual(bad.stderr.strip(), py_ast_snapshot.VOCAB_LINE)
            else:
                words = py_ast_snapshot.Words(stage / doc["reads"][0])
                scratch = base / "scratch"
                scratch.mkdir()
                snap = py_ast_snapshot.snapshot(app, words, {}, str(scratch), None)
                self.assertEqual(snap["schema"], py_ast_snapshot.SCHEMA)
                self.assertIn("sample.py", snap["files"])

    def test_unexpected_line_names_exception_and_redacts_cli_paths(self):
        args = argparse.Namespace(
            input="/var/empty/sample-input-tree",
            out="/var/empty/sample-out.json",
            caps=None,
            scope_declaration=None,
            schema=None,
        )
        err = OSError("cannot open /var/empty/sample-input-tree/app.py\nnext line")
        line = py_ast_snapshot._unexpected_line(err, args)
        self.assertTrue(line.startswith(py_ast_snapshot.UNEXPECTED_LINE + " (OSError: "))
        self.assertNotIn("\n", line)
        self.assertNotIn("sample-input-tree", line)
        self.assertIn("<path>/app.py", line)
        bare = py_ast_snapshot._unexpected_line(RuntimeError())
        self.assertEqual(bare, py_ast_snapshot.UNEXPECTED_LINE + " (RuntimeError)")


if __name__ == "__main__":
    unittest.main()
