"""Run with python3 -I -B ci/tools/discover_dropins_test.py."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent


def put(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value), encoding="utf-8")


def row(name):
    return {"id": name, "tool": "view", "plant": "new", "fixture": {"kind": "git-tree"},
            "fixture_sha256": "0" * 64, "formal": "none yet", "expect": {"exit": 0}}


class Dropins(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name).resolve()
        self.spec = self.root / "ci/spec"
        self.spec.mkdir(parents=True)
        put(self.spec / "TOOLS.json", {"tools": {"view": {"needs": ["lean"]}}})

    def run_tool(self, name, *args, exit_code=0):
        result = subprocess.run([sys.executable, "-I", "-B", TOOLS / name, *args], cwd=self.root,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        self.assertEqual(exit_code, result.returncode, result.stdout.decode())
        return result.stdout

    def index(self, *args, **kwargs):
        return self.run_tool("discover_dropins.py", "--root", self.root, *args, **kwargs)

    def add_rows(self, owner, group, *ids):
        put(self.spec / "groups" / (owner + ".json"), {"group": group, "rows": [row(i) for i in ids]})

    def native(self, *args, **kwargs):
        return self.run_tool("spec_run.py", "--gate", self.root, "--spec", self.spec, "--root",
                             self.root, "--out", self.root / "out", *args, **kwargs)

    def test_sorted_index_and_stale_check(self):
        self.add_rows("zeta", "common", "last")
        self.add_rows("alpha", "common", "first")
        put(self.root / "packs/zeta/pack.json", {"id": "zeta"})
        put(self.root / "packs/native/alpha.oppack/OPPACK.json",
            {"schema": "assure-core.oppack/v1", "pack_id": "alpha", "profile": "native"})
        snapshot = self.root / "snapshot"
        snapshot.write_bytes(self.index())
        idx = json.loads(snapshot.read_bytes())
        self.assertEqual(["native/alpha", "zeta"], [pack["id"] for pack in idx["packs"]])
        self.assertEqual([["first"], ["last"]], [group["rows"] for group in idx["groups"]])
        self.index("--check", snapshot)
        put(self.root / "packs/zeta/pack.json", {"id": "zeta", "revision": 2})
        self.assertIn(b"stale index", self.index("--check", snapshot, exit_code=1))

    def test_index_refuses_mismatched_ownership_and_duplicate_json(self):
        pack = self.root / "packs/example/pack.json"
        put(pack, {"id": "elsewhere"})
        self.assertIn(b"match its folder", self.index(exit_code=1))
        pack.write_text('{"id":"elsewhere","id":"example"}')
        self.assertIn(b"repeated JSON field", self.index(exit_code=1))

    def test_symlinks_and_nonregular_inputs(self):
        outside = self.root / "outside"
        outside.mkdir()
        (self.root / "packs").symlink_to(outside)
        self.index(exit_code=1)
        (self.root / "packs").unlink()
        group = self.spec / "groups/a.json"
        group.parent.mkdir()
        group.symlink_to(outside / "missing")
        self.index(exit_code=1)

    def test_two_owners_and_legacy_rows_reach_native_planner(self):
        self.add_rows("one", "common", "one")
        self.add_rows("two", "common", "two")
        self.add_rows("third", "standalone", "three")
        put(self.spec / "common/ROWS.json", [row("old")])
        self.native("--plan-only")
        listed = json.loads((self.root / "out/DEFERRED.json").read_bytes())
        self.assertEqual(["old", "one", "three", "two"], [item["id"] for item in listed["rows"]])

    def test_existing_rows_and_other_row_kinds_remain_protected(self):
        self.add_rows("one", "common", "ONE/example")
        self.add_rows("two", "common", "one--example")
        self.assertIn(b"repeated row id", self.index(exit_code=1))
        (self.spec / "groups/two.json").unlink()
        put(self.spec / "common/ROWS.json", [row("one--example")])
        self.assertIn(b"their ids", self.native("--plan-only", exit_code=2))
        (self.spec / "common/ROWS.json").unlink()
        put(self.spec / "TOOLS.json", {"tools": {}, "other_row_kinds": {"common": {}}})
        self.assertIn(b"another row kind", self.native("--plan-only", exit_code=2))

    def test_removed_base_fragment_is_a_native_failure(self):
        base = self.root / "base-spec"
        put(base / "groups/gone.json", {"group": "common", "rows": [row("delisted")]})
        self.assertIn(b"BASE-ROW-CHANGED delisted", self.native("--base-spec", base, exit_code=1))


if __name__ == "__main__":
    unittest.main(verbosity=2)
