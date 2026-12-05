"""Public model views reconstruct the submitted bytes from the registered slot only."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[3]
SLOT = Path("ci/open-entry/slots/route-access.json")
SOURCE = Path("profiles/OpenRouteAccess.lean")


class FiniteViews(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name).resolve()
        for path in (SLOT, SOURCE):
            (self.root / path).parent.mkdir(parents=True, exist_ok=True)
            (self.root / path).write_bytes((ROOT / path).read_bytes())

    def invoke(self, script, *args, succeeds=True):
        result = subprocess.run([sys.executable, "-I", "-B", ROOT / "ci/tools" / script, *args],
                                capture_output=True, text=True)
        if succeeds:
            self.assertEqual(result.returncode, 0, result.stderr)
            return json.loads(result.stdout)
        self.assertNotEqual(result.returncode, 0)
        return result.stderr

    def view(self, view, *, succeeds=True):
        return self.invoke("open_entry_views.py", view, "--root", self.root, succeeds=succeeds)

    def prepare(self):
        files = self.invoke("open_entry_decider.py", "prepare", "--root", self.root,
                            "--unit", "route-access", "--outputs", "true,true,false,true")["paths"]
        return self.root / Path(files[0]).parent

    def test_published_bytes_define_proof_and_both_witnesses(self):
        self.assertEqual(self.view("catalog")[0]["status"], "open")
        self.assertEqual(self.view("shards"), [])
        folder = self.prepare()
        proof = json.loads((folder / "RECORD.json").read_text())["certificate"].encode()
        row = self.view("catalog")[0]
        self.assertEqual(row["status"], "discharged")
        self.assertEqual(row["proof_sha256"], hashlib.sha256(proof).hexdigest())
        leaves = self.view("shards")
        self.assertEqual({leaf["role"] for leaf in leaves}, {"positive", "contradiction"})
        addresses = {hashlib.sha256((json.dumps(leaf, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
                                     + "\n").encode()).hexdigest() for leaf in leaves}
        self.assertEqual({Path(path).stem for path in row["shards"]}, addresses)

    def test_tautology_and_extra_files_refuse(self):
        folder = self.prepare()
        extra = folder / "extension.json"
        extra.write_bytes(b"{}\n")
        self.assertIn("file set", self.view("catalog", succeeds=False))
        extra.unlink()
        record = folder / "RECORD.json"
        data = json.loads(record.read_bytes())
        data["outputs"] = [True] * 4
        record.write_bytes((json.dumps(data, ensure_ascii=True, sort_keys=True, indent=1) + "\n").encode())
        self.assertIn("finite_model_counterexample", self.view("shards", succeeds=False))

    def test_pinned_slot_and_source(self):
        (self.root / SOURCE).write_bytes(b"changed model\n")
        self.assertIn("reference", self.view("catalog", succeeds=False))
        (self.root / SLOT).write_bytes(b"{}")
        self.assertIn("slot", self.view("catalog", succeeds=False))

    def test_link_and_unrelated_regular_contributions(self):
        generic = self.root / "contributed" / ("0" * 64)
        generic.mkdir(parents=True)
        (generic / "ROW.json").write_bytes(b"unrelated\n")
        self.assertEqual(self.view("shards"), [])
        folder = self.prepare()
        read = folder / "READ.txt"
        read.unlink()
        read.symlink_to(generic / "ROW.json")
        self.assertIn("linked", self.view("shards", succeeds=False))


if __name__ == "__main__":
    unittest.main()
