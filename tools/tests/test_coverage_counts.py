"""tools/coverage_counts.py over a small tree made in a temporary directory: each count it prints is the count of the
files it names, and a tree without the profile word list, or an obligation id with no table line, is a setup
stop (exit 2).

    python3.14 -I -B tools/tests/test_coverage_counts.py

Standard library only; it runs the program as a program and writes only inside its temporary directory.
"""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

TOOL = Path(__file__).resolve().parents[1] / "coverage_counts.py"
A, B, C = "a" * 64, "b" * 64, "c" * 64


def put(root: Path, rel: str, obj) -> None:
    p = root / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(obj) if not isinstance(obj, str) else obj)


def small_tree(root: Path) -> None:
    put(root, "kernel/lists/PROFILE-WORDS.json", {"words": [{"word": "x/one", "state": "built"},
                                                            {"word": "x/later", "state": "reserved"}]})
    line = lambda oid, rule, ps, dps=(): {"obligation_id": oid, "answer_rule": rule, "premise_ids": list(ps),
                                          "disproven_premise_ids": list(dps), "theorem": None}
    put(root, "kernel/profiles/x/one/CLAIMS-TABLE.json", {
        "lines": [line("O-1", "r1", [A, B]), line("O-1", None, [A], [C]), line("O-2", None, [])],
        "assumed_shapes": {"kind": "x.shape", "classes": [{"class": "p"}, {"class": "q"}]}})
    put(root, "kernel/profiles/x/one/HEAD.json", {"tables": [{"name": "t"}], "interpreter": {"tables": [{}]}})
    put(root, "kernel/profiles/x/one/part/RULES.json", {"rules": []})
    put(root, "premises/PREMISES.json", {"premises": [{"status": "premised", "proof": None},
                                                      {"status": "premised", "proof": None},
                                                      {"status": "proved", "proof": {"file": "f.lean"}}]})
    put(root, f"premises/footings/{A}.json", {"kind": "read", "grade": "genesis"})
    put(root, f"premises/footings/{B}.json", {"kind": "run"})
    put(root, f"premises/footings/{A}/READ.txt", "not a record\n")
    put(root, "packs/x/p.oppack", "{}")
    (root / "kernel/samples/x/one").mkdir(parents=True)


def run(*args):
    p = subprocess.run([sys.executable, "-I", "-B", str(TOOL), *args], capture_output=True, text=True)
    return p.returncode, p.stdout, p.stderr


class Counts(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.TemporaryDirectory()
        self.addCleanup(self.scratch.cleanup)
        self.root = Path(self.scratch.name)

    def test_each_count_is_the_files_count(self):
        small_tree(self.root)
        rc, out, err = run("--repo", str(self.root), "--obligation", "x/one:O-1", "--json")
        self.assertEqual((rc, err), (0, ""))
        c = json.loads(out)
        self.assertEqual(c["profiles_built"], 1)
        self.assertEqual(c["profiles"]["x/one"], {"obligations": 2, "ruled": 1, "unruled": 1, "lines": 3,
                                                  "theorem": 0, "premises": 3, "footed": 2, "tables": 1,
                                                  "shapes": 2, "samples": True})
        self.assertEqual(c["obligations"]["x/one:O-1"], {"lines": 2, "per_line": [2, 1], "distinct": 2})
        self.assertEqual(c["ledger"], {"rows": 3, "status": {"premised": 2, "proved": 1}, "with_proof": 1})
        self.assertEqual(c["footings"], {"records": 2, "kind": {"read": 1, "run": 1},
                                         "grade": {"genesis": 1, "none": 1}})
        self.assertEqual(c["packs"], {"files": 1, "profiles": ["x"]})
        self.assertEqual(c["rule_files"], 1)

    def test_claims_document_counts(self):
        small_tree(self.root)
        put(self.root, "claims.json", {"counts": {"holds": 1, "not_established": 2}, "claims": [
            {"claim_id": "O-1:0", "obligation_id": "O-1", "word": "holds", "premise_ids": [A, B]},
            {"claim_id": "O-2:0", "obligation_id": "O-2", "word": "not_established", "reason": "unit_not_built"},
            {"claim_id": "O-3:0", "obligation_id": "O-3", "word": "not_established", "reason": "gap"}]})
        rc, out, _ = run("--repo", str(self.root), "--obligation", "x/one:O-1",
                         "--claims", str(self.root / "claims.json"))
        self.assertEqual(rc, 0)
        self.assertIn("run not established by reason: gap 1, unit_not_built 1\n", out)
        self.assertIn("run claim O-1:0: holds, premises 2\n", out)
        self.assertIn("profile x/one: obligations 2, ruled 1, unruled 1, lines 3, theorem 0, premises 3, footed 2, "
                      "tables 1, shapes 2, samples yes\n", out)

    def test_an_obligation_with_no_table_line_is_a_setup_stop(self):
        small_tree(self.root)
        rc, out, err = run("--repo", str(self.root), "--obligation", "x/one:O-9")
        self.assertEqual((rc, out), (2, ""))
        self.assertIn("--obligation x/one:O-9: x/one's claims table has no line of O-9", err)

    def test_no_word_list_is_a_setup_stop(self):
        rc, out, err = run("--repo", str(self.root))
        self.assertEqual((rc, out), (2, ""))
        self.assertIn("coverage_counts: setup:", err)


if __name__ == "__main__":
    unittest.main()
