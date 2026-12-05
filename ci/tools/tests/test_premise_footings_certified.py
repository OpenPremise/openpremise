"""premise_footings print --tree-report: a proved row reads proved only where tree_check's report certifies it.

    python3.14 -I -B ci/tools/tests/test_premise_footings_certified.py

Standard library only. Each case builds a three-row ledger in a temporary directory (one proved row the report
certifies, one proved row whose binding the report reads unchecked, one proved row a refusal names), writes a
tree_check report of the form tree_check writes (statement_binding, refused), and runs ci/tools/premise_footings.py
as a program. With no floor file the rows below proved read no-floor, so an uncertified proved row shows as no-floor.
"""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

TOOL = Path(__file__).resolve().parents[1] / "premise_footings.py"
CERT, UNBOUND, REFUSED = (hashlib.sha256(x).hexdigest() for x in (b"certified", b"unbound", b"refused"))


def row(pid, theorem):
    return {"artefact": {"kind": "external", "path": None, "sha": "0" * 64}, "id": pid, "scope": "a-small-tree",
            "source": "a small tree", "statement": "a small tree's premise " + theorem, "status": "proved",
            "proof": {"file": "a/P.lean", "theorem": theorem, "statement_sha256": "1" * 64}}


class Certified(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.base = Path(scratch.name)
        self.tree = self.base / "tree"
        (self.tree / "premises").mkdir(parents=True)
        (self.tree / "premises/PREMISES.json").write_text(json.dumps(
            {"schema": "assure-core.premise/v1",
             "premises": [row(CERT, "T.cert"), row(UNBOUND, "T.unbound"), row(REFUSED, "T.refused")]},
            indent=1, sort_keys=True) + "\n")
        (self.base / "ids.json").write_text(json.dumps([CERT, UNBOUND, REFUSED]))

    def report(self, obj):
        p = self.base / "tree-check.json"
        p.write_text(json.dumps(obj))
        return str(p)

    def run_print(self, *more):
        out = self.base / "print.json"
        if out.exists():
            out.unlink()
        p = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "print", "--repo", str(self.tree),
                            "--ids", str(self.base / "ids.json"), "--out", str(out), *more],
                           capture_output=True, text=True)
        words = None
        if p.returncode == 0:
            words = {e["id"]: (e["why"], e["meets_floor"], e["status"]) for e in json.loads(out.read_text())["premises"]}
        return p.returncode, words, p.stdout + p.stderr

    def test_without_a_report_every_proved_row_reads_proved(self):
        rc, words, said = self.run_print()
        self.assertEqual(rc, 0, said)
        self.assertEqual(set(words.values()), {("proved", True, "proved")})

    def test_with_a_report_only_a_certified_row_reads_proved(self):
        rep = self.report({"statement_binding": {CERT: "checked", UNBOUND: "unchecked", REFUSED: "checked"},
                           "refused": [{"rule": "statement-unbound", "claim": REFUSED, "why": "w"}]})
        rc, words, said = self.run_print("--tree-report", rep)
        self.assertEqual(rc, 0, said)
        self.assertEqual(words[CERT], ("proved", True, "proved"))
        self.assertEqual(words[UNBOUND], ("no-floor", False, "proved"))
        self.assertEqual(words[REFUSED], ("no-floor", False, "proved"))
        self.assertIn("proved 1, meets 0, not-in-ledger 0, no-floor 2", said)

    def test_a_row_the_report_does_not_name_never_reads_proved(self):
        rc, words, said = self.run_print("--tree-report", self.report({"statement_binding": {}, "refused": []}))
        self.assertEqual(rc, 0, said)
        self.assertEqual({w for w, _, _ in words.values()}, {"no-floor"})

    def test_a_report_without_statement_binding_is_a_setup_stop(self):
        rc, words, said = self.run_print("--tree-report", self.report({"refused": []}))
        self.assertEqual(rc, 2)
        self.assertIsNone(words)
        self.assertIn("no statement_binding map", said)
        self.assertFalse((self.base / "print.json").exists())

    def test_a_report_above_the_bound_is_a_setup_stop(self):
        p = self.base / "tree-check.json"
        p.write_text(json.dumps({"statement_binding": {CERT: "checked"}, "refused": [], "pad": "x" * (1 << 20)}))
        rc, words, said = self.run_print("--tree-report", str(p))
        self.assertEqual(rc, 2)
        self.assertIsNone(words)
        self.assertIn("is above 1048576 bytes", said)
        self.assertFalse((self.base / "print.json").exists())

    def test_a_report_reached_through_a_link_is_a_setup_stop(self):
        real = Path(self.report({"statement_binding": {CERT: "checked"}, "refused": []}))
        link = self.base / "link.json"
        link.symlink_to(real)
        rc, words, said = self.run_print("--tree-report", str(link))
        self.assertEqual(rc, 2)
        self.assertIsNone(words)
        self.assertIn("cannot be opened", said)


class InTreeGenesisTests(unittest.TestCase):
    """Red-first unit tests for in-tree (pinned) genesis footings in ci/tools/premise_footings.py."""

    def setUp(self):
        import hashlib
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name)
        self.src_rel = "src/pinned.txt"
        self.src_text = "pinned file\n"
        (self.repo / "src").mkdir(parents=True)
        (self.repo / self.src_rel).write_text(self.src_text, encoding="utf-8")
        self.src_sha = hashlib.sha256(self.src_text.encode()).hexdigest()
        self.pid = "1" * 64
        self.case_text = "case\n"
        self.res_text = "result\n"
        self.read_text = "read\n"
        self.case_sha = hashlib.sha256(self.case_text.encode()).hexdigest()
        self.res_sha = hashlib.sha256(self.res_text.encode()).hexdigest()
        self.read_sha = hashlib.sha256(self.read_text.encode()).hexdigest()
        (self.repo / "premises" / "footings" / self.pid).mkdir(parents=True)
        self._write_ledger("file", self.src_rel, self.src_sha)

    def _w(self, rel, obj):
        p = self.repo / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(obj, sort_keys=True, indent=1) + "\n", encoding="utf-8")

    def _write_ledger(self, kind, path, sha):
        self._w("premises/PREMISES.json", {
            "schema": "assure-core.premise/v1",
            "premises": [{
                "id": self.pid, "statement": "pinned statement", "scope": "test",
                "source": "test", "status": "premised", "proof": None,
                "artefact": {"kind": kind, "path": path, "sha": sha},
            }],
        })

    def _run_check(self):
        rep = self.repo / "check.json"
        if rep.exists():
            rep.unlink()
        p = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "check", "--repo", str(self.repo), "--report", str(rep)],
                           capture_output=True, text=True)
        return p.returncode, json.loads(rep.read_text(encoding="utf-8"))

    def _run_print(self, genesis):
        self._w("premises/FLOOR.json", {
            "cases": "author", "genesis": genesis, "house": "refused", "kind": "read",
            "least_return_agreements": 10, "meaning_read": "required", "most_outside_share": [1, 2],
            "read_second_hand": "another-model-or-a-person",
        })
        ids = self.repo / "ids.json"
        out = self.repo / "print.json"
        ids.write_text(json.dumps([self.pid]), encoding="utf-8")
        if out.exists():
            out.unlink()
        p = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "print", "--repo", str(self.repo),
                            "--ids", str(ids), "--out", str(out)], capture_output=True, text=True)
        self.assertEqual(p.returncode, 0, p.stderr + p.stdout)
        return json.loads(out.read_text(encoding="utf-8"))["premises"][0]

    def _make_run(self, **overrides):
        (self.repo / "premises/footings" / self.pid / "CASE.txt").write_text(self.case_text, encoding="utf-8")
        (self.repo / "premises/footings" / self.pid / "RESULT.txt").write_text(self.res_text, encoding="utf-8")
        rec = {
            "schema": "assure-core.premise-footing/v1", "premise": self.pid, "kind": "run", "grade": "genesis",
            "pinned": {"path": self.src_rel, "sha256": self.src_sha}, "expected": 2, "as_expected": 2,
            "case": {"path": f"premises/footings/{self.pid}/CASE.txt", "sha256": self.case_sha},
            "result": {"path": f"premises/footings/{self.pid}/RESULT.txt", "sha256": self.res_sha},
            "not_established": [{"what": "A second reading of its case, at the sum the record pins.",
                                 "work": "a second reading"}],
        }
        rec.update(overrides)
        self._w(f"premises/footings/{self.pid}.json", rec)

    def _make_read(self, **overrides):
        (self.repo / "premises/footings" / self.pid / "READ.txt").write_text(self.read_text, encoding="utf-8")
        rec = {
            "schema": "assure-core.premise-footing/v1", "premise": self.pid, "kind": "read", "grade": "genesis",
            "pinned": {"path": self.src_rel, "sha256": self.src_sha}, "clauses": 2,
            "read": {"path": f"premises/footings/{self.pid}/READ.txt", "sha256": self.read_sha},
            "not_established": [{"what": "A read of it by a second hand, at the sum the record pins.",
                                 "work": "a second read"}],
        }
        rec.update(overrides)
        self._w(f"premises/footings/{self.pid}.json", rec)

    def test_in_tree_genesis_run_check_and_print(self):
        self._make_run()
        rc, rep = self._run_check()
        self.assertEqual((rc, rep["count"]), (0, 0), rep)
        e_open = self._run_print("open")
        self.assertEqual((e_open["why"], e_open["meets_floor"]), ("meets-genesis", True))
        self.assertEqual(e_open["footing"]["grade"], "genesis")
        self.assertIsNone(e_open["footing"]["releases"])
        e_ref = self._run_print("refused")
        self.assertEqual((e_ref["why"], e_ref["meets_floor"]), ("genesis-refused", False))

    def test_in_tree_genesis_read_and_extra_second(self):
        self._make_read()
        rc, rep = self._run_check()
        self.assertEqual((rc, rep["count"]), (0, 0), rep)
        (self.repo / "premises/footings" / self.pid / "SECOND.txt").write_text("extra\n", encoding="utf-8")
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertEqual([f["rule"] for f in rep["refused"]], ["footing-extra"])

    def test_in_tree_genesis_negative_boundaries(self):
        # second_read on genesis run -> record-keys
        self._make_run(second_read="another-model-or-a-person")
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertEqual([f["rule"] for f in rep["refused"]], ["record-keys"])
        # wrong debt -> record-genesis-debt
        self._make_run(not_established=[{"what": "A second reading of its case, at each release the record lists.", "work": "w"}])
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertEqual([f["rule"] for f in rep["refused"]], ["record-genesis-debt"])
        # invalid grade -> record-grade (NOT record-in-tree)
        self._make_run(grade="gold", second_read="another-model-or-a-person")
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertEqual([f["rule"] for f in rep["refused"]], ["record-grade"])
        # footed on in-tree genesis -> record-keys
        self._make_run(footed={"premise": "2" * 64, "release": "1.0", "record_sha256": "3" * 64})
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertEqual([f["rule"] for f in rep["refused"]], ["record-keys"])
        # mismatched pinned.sha256 -> record-in-tree
        self._make_run(pinned={"path": self.src_rel, "sha256": "a" * 64})
        rc, rep = self._run_check()
        self.assertEqual(rc, 1)
        self.assertTrue(all(f["rule"] == "record-in-tree" for f in rep["refused"]))


if __name__ == "__main__":
    unittest.main()
