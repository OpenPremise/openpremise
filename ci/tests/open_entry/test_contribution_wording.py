"""The official landing inventory sees public text nested in every accepted data filename."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

TOOLS = Path(__file__).resolve().parents[2] / "tools"


class ContributionWording(unittest.TestCase):
    def test_public_tree_diff_includes_every_file_and_refuses_retired_terms(self):
        with tempfile.TemporaryDirectory() as tmp:
            repo = Path(tmp)
            def git(*args):
                return subprocess.check_output(["git", "-c", "user.name=Test", "-c",
                                               "user.email=test@example.invalid", "-c", "core.hooksPath=/dev/null",
                                               "-C", str(repo), *args]).decode().strip()
            def diff(parent):
                return subprocess.check_output([sys.executable, "-I", "-B", str(TOOLS / "public_wording.py"),
                                                "diff", "--repo", str(repo), "--base", parent, "--head", git("rev-parse", "HEAD")])
            def wording(parent):
                return subprocess.run([sys.executable, "-I", "-B", str(TOOLS / "open_entry_transport.py"),
                                       "wording-gate", "--repo", str(repo), "--base", parent,
                                       "--head", git("rev-parse", "HEAD")], capture_output=True, text=True)
            git("init", "-q")
            git("commit", "--allow-empty", "-qm", "Public root")
            base = git("rev-parse", "HEAD")
            prepared = subprocess.check_output([sys.executable, "-I", "-B", str(TOOLS / "open_entry_decider.py"),
                                                "prepare", "--root", str(repo), "--unit", "route-access",
                                                "--outputs", "true,true,false,true"])
            files = json.loads(prepared)["paths"]
            git("add", "contributed")
            git("commit", "-qm", "Add evidence")
            inventory = diff(base)
            paths = {line.split(b"\t")[2].decode() for line in inventory.splitlines() if line.startswith(b"ADDED\t")}
            self.assertEqual(paths, set(files))
            accepted = wording(base)
            self.assertEqual(accepted.returncode, 0, accepted.stderr)
            # Start from the same public root so this remains a pure-addition diff.
            row, = [repo / name for name in files if Path(name).name == "ROW.json"]
            doc = json.loads(row.read_bytes())
            doc["statement"] = "Available on the secure tier."
            row.write_text(json.dumps(doc))
            git("add", "contributed")
            git("commit", "-qm", "Change wording")
            refused = wording(base)
            self.assertNotEqual(refused.returncode, 0)
            self.assertIn("retired tier", refused.stderr)


if __name__ == "__main__":
    unittest.main()
