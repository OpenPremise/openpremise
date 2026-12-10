import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from ci.tools import lean_check
from tools import stage_oppacks


class PackStageTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.repo = self.root / "repo"
        self.repo.mkdir()

    def file(self, root, path, content):
        dest = root / path
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(content)
        return dest

    def test_proof_is_bound_to_a_regular_native_module(self):
        rel = "packs/site/demo.oppack/Proof.lean"
        proof = self.file(self.repo, rel, b"def exampleTerm := True\n")
        manifest = self.file(self.repo, str(Path(rel).with_name("OPPACK.json")),
                             b'{"term":"profiles/SiteDemoRules.lean"}')
        target = self.file(self.repo, "claims/OppackSources/SiteDemoRules.lean", proof.read_bytes())
        self.assertEqual(lean_check.pack_proof_module(self.repo, proof), target)
        target.write_bytes(b"def exampleTerm := False\n")
        self.assertIsNone(lean_check.pack_proof_module(self.repo, proof))
        target.unlink()
        target.symlink_to(proof)
        self.assertIsNone(lean_check.pack_proof_module(self.repo, proof))
        target.unlink()
        target.write_bytes(proof.read_bytes())
        manifest.write_bytes(b'{"term":"profiles/../profiles/SiteDemoRules.lean"}')
        self.assertIsNone(lean_check.pack_proof_module(self.repo, proof))
        self.assertIsNone(lean_check.pack_proof_module(self.repo, proof.with_name("Another.lean")))

    def test_stager_scopes_idempotence_and_atomic_preflight(self):
        products = self.root / "overlay"
        self.file(products, "profiles/SiteDemoRules.lean", b"fixture")
        self.file(products, "ci/spec/shards/site/demo/ROWS.json", b"[]\n")
        self.file(products, "kernel/profiles/TERMS.json", b"{}\n")
        self.assertEqual(stage_oppacks.stage(self.repo, products, "all", check_only=True), 3)
        self.assertEqual(list(self.repo.iterdir()), [])
        self.assertEqual(stage_oppacks.stage(self.repo, products, "spec"), 1)
        self.assertFalse((self.repo / "profiles").exists())
        self.assertEqual(stage_oppacks.stage(self.repo, products, "lean"), 1)
        self.assertFalse((self.repo / "kernel").exists())
        self.assertEqual(stage_oppacks.stage(self.repo, products, "all"), 3)
        dest = self.repo / "profiles/SiteDemoRules.lean"
        inode = dest.stat().st_ino
        self.assertEqual(stage_oppacks.stage(self.repo, products, "all"), 3)
        self.assertEqual(inode, dest.stat().st_ino)
        dest.unlink()
        dest.symlink_to(self.root / "outside")
        self.file(products, "ci/spec/shards/site/demo/ROWS.json", b"changed")
        with self.assertRaises(ValueError):
            stage_oppacks.stage(self.repo, products, "all")
        self.assertEqual((self.repo / "ci/spec/shards/site/demo/ROWS.json").read_bytes(), b"[]\n")
        self.assertFalse((self.root / "outside").exists())

    def test_main_push_judges_each_adjacent_pack_contribution(self):
        def git(*args):
            return stage_oppacks.git(self.repo, "-c", "user.name=Local", "-c",
                                    "user.email=local@localhost", *args)

        def commit(path, content):
            self.file(self.repo, path, content)
            git("add", "--", path)
            git("commit", "-qm", path)
            return git("rev-parse", "HEAD")

        git("init", "-q")
        base = commit("README.md", b"fixture")
        first = commit("packs/first/sample", b"first")
        shared = commit("docs/input.md", b"shared")
        second = commit("packs/second/sample", b"second")

        log = self.root / "checks.jsonl"
        compiler = [sys.executable, "-c", (
            "import json, pathlib, subprocess, sys; "
            "pathlib.Path(sys.argv[1]).open('a').write(json.dumps([sys.argv[-1], "
            "subprocess.check_output(['git', '-C', sys.argv[4], 'rev-parse', 'HEAD'], "
            "text=True).strip()]) + chr(10))"
        ), str(log)]
        self.assertEqual(stage_oppacks.main_push_contributions(self.repo, base, compiler), [])
        self.assertEqual([json.loads(line) for line in log.read_text().splitlines()],
                         [[base, first], [shared, second]])
        self.assertEqual(stage_oppacks.main_push_contributions(self.repo, shared, compiler),
                         ["--base", shared])
        tree = git("rev-parse", "HEAD^{tree}")
        merge = git("commit-tree", tree, "-p", second, "-p", base, "-m", "Merge fixture")
        git("update-ref", "HEAD", merge)
        self.assertEqual(stage_oppacks.main_push_contributions(self.repo, base, compiler),
                         ["--base", base])
        self.assertEqual(stage_oppacks.main_push_contributions(self.repo, second, compiler), [])
        self.assertEqual([json.loads(line) for line in log.read_text().splitlines()],
                         [[base, first], [shared, second]])

    def test_add_only_baseline_uses_immutable_committed_evidence(self):
        def git(*args):
            return subprocess.check_output(["git", "-C", str(self.repo), *args])
        git("init", "-q")
        p = "packs/site/demo.oppack/"
        self.file(self.repo, p + "OPPACK.json", b"{}")
        positive = self.file(self.repo, p + "cases/positive.json", b'{"grade":"holds"}')
        self.file(self.repo, p + "cases/negative.json", b'{"grade":"disproven"}')
        git("add", "packs")
        git("-c", "user.name=Local", "-c", "user.email=local@localhost", "commit", "-qm", "Fixture")
        base = git("rev-parse", "HEAD").decode().strip()
        positive.unlink()
        frozen = self.root / "history"
        frozen.mkdir()
        stage_oppacks.base_rows(self.repo, base, frozen)
        rows = frozen / "shards/site/demo/ROWS.json"
        self.assertEqual(json.loads(rows.read_bytes()), [{"grade": "holds"}, {"grade": "disproven"}])
        self.assertEqual(json.loads(rows.with_name("REPLACED.json").read_bytes()), [])
        with self.assertRaises(ValueError):
            stage_oppacks.base_rows(self.repo, base, frozen)
        other = self.root / "other"
        other.mkdir()
        (other / "shards").symlink_to(frozen / "shards")
        with self.assertRaises(ValueError):
            stage_oppacks.base_rows(self.repo, base, other)


if __name__ == "__main__":
    unittest.main()
