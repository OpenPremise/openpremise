"""A proved premise's proof held to its statement: tree_check refuses a proof whose statement mentions nothing of the
tree (statement-vacuous) or is not the row's pinned lean_statement (statement-unbound), and labels a proved premise
whose statement no row pins as unchecked; lean_check's record form carries the statement's tree constants.

    python3.14 -B -m unittest ci.tools.tests.test_premise_statement_binding

Standard library only; no Lean runs. Each case builds a one-claim tree in a temporary directory and a lean_check
report of the form the gate writes, then runs ci/tools/tree_check.py as a program.
"""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from ci.tools import lean_check

ROOT = Path(__file__).resolve().parents[3]
TREE_CHECK = ROOT / "ci/tools/tree_check.py"
KEY = lean_check.STATEMENT_KEY


def sha(data):
    return hashlib.sha256(data).hexdigest()


def statement_sha(text):
    return sha((KEY + text).encode("utf-8"))


def content_key(pin, statement):
    doc = {"pin": pin, "statement": statement}
    return sha(json.dumps(doc, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8"))


TRUE_PROOF = "namespace PremiseProbe\n\ntheorem discharged : True := trivial\n\nend PremiseProbe\n"
ONE_PROOF = "namespace T\n\ntheorem two : (1 : Nat) = 1 := rfl\n\nend T\n"
BOUND_PROOF = "import ProbeModel\nnamespace Probe\n\ntheorem atLeast : ProbeModel.limit ≥ 12 := by decide\n\nend Probe\n"
# the elaborated statements, as lean_check's check file prints them (Expr.dbgToString), and the tree constants of each
TRUE_STATEMENT = ("PremiseProbe.discharged", "True", [])
ONE_STATEMENT = ("T.two", "Eq.{1} Nat (OfNat.ofNat.{0} Nat 1 (instOfNatNat 1)) (OfNat.ofNat.{0} Nat 1 (instOfNatNat 1))",
                 [])
BOUND_STATEMENT = ("Probe.atLeast", "GE.ge.{0} Nat instLENat ProbeModel.limit (OfNat.ofNat.{0} Nat 12 (instOfNatNat 12))",
                   ["ProbeModel.limit"])


class StatementBinding(unittest.TestCase):
    def tree(self, proof_text, statement, lean_statement=None, old_report=False, base_lean_statement="NO_GIT"):
        """Run tree_check over a one-claim tree whose one premise is proved by `proof_text`; (exit, stdout, report)."""
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        base = Path(scratch.name)
        tree = base / "tree"
        (tree / "a").mkdir(parents=True)
        (tree / "premises").mkdir()
        data = b"the premise's artefact\n"
        (tree / "a/data.txt").write_bytes(data)
        proof_bytes = proof_text.encode("utf-8")
        (tree / "a/Cert.lean").write_bytes(proof_bytes)
        name, text, consts = statement
        premise_statement = "the fixture's one premise"
        pid = content_key(sha(data), premise_statement)
        entry = {
            "alias": "P-X",
            "artefact": {"kind": "file", "path": "a/data.txt", "sha": sha(data)},
            "id": pid,
            "proof": {
                "file": "a/Cert.lean",
                "pin": sha(proof_bytes),
                "signer": "Fixture <fixture@example.com>",
                "statement_sha256": statement_sha(text),
                "theorem": name,
                "toolchain": {"lake_manifest_sha256": "2" * 64, "lean": "4.35.0", "lean_check": "1" * 64},
            },
            "scope": "a",
            "source": "the test",
            "statement": premise_statement,
            "status": "proved",
        }
        if lean_statement is not None:
            entry["lean_statement"] = lean_statement
        (tree / "premises/PREMISES.json").write_text(
            json.dumps({"premises": [entry], "schema": "assure-core.premise/v1"}, indent=1) + "\n")
        md = b"- The tree's top claim rests on one premise.\n"
        (tree / "a/requirements.md").write_bytes(md)
        manifest = {"claims": [{"children": [], "id": "a/top", "premises": [pid], "root": True,
                                "text": "The tree's top claim rests on one premise."}],
                    "schema": "assure-core.req.manifest/v1", "source_sha256": sha(md)}
        (tree / "a/requirements.json").write_text(json.dumps(manifest, indent=1) + "\n")
        result = {"axioms": {name: []}, "file": "a/Cert.lean", "result": "pass",
                  "statements": {name: statement_sha(text)}}
        if not old_report:   # consts None: the map stands and carries no entry for the theorem
            result["statement_constants"] = {} if consts is None else {name: consts}
        (base / "lean-report.json").write_text(json.dumps({"results": [result]}) + "\n")
        (base / "axioms.json").write_text('["propext"]\n')
        cmd = [sys.executable, "-I", "-B", str(TREE_CHECK), "--repo", str(tree), "--lean-report",
               str(base / "lean-report.json"), "--axioms", str(base / "axioms.json"), "--out", str(base / "out.json")]
        if base_lean_statement != "NO_GIT":
            env = {"PATH": "/usr/bin:/bin", "GIT_AUTHOR_NAME": "T", "GIT_AUTHOR_EMAIL": "t@e",
                   "GIT_COMMITTER_NAME": "T", "GIT_COMMITTER_EMAIL": "t@e"}
            (tree / ".github/workflows").mkdir(parents=True, exist_ok=True)
            (tree / ".github/workflows/lean.yml").write_text("name: lean\n", encoding="utf-8")
            base_entry = {k: v for k, v in entry.items() if k not in ("proof", "lean_statement")}
            base_entry["status"] = "premised"
            base_entry["proof"] = None
            if base_lean_statement is not None:
                base_entry["lean_statement"] = base_lean_statement
            head_premises = (tree / "premises/PREMISES.json").read_bytes()
            (tree / "premises/PREMISES.json").write_text(
                json.dumps({"premises": [base_entry], "schema": "assure-core.premise/v1"}, indent=1) + "\n")
            subprocess.check_call(["git", "init", "-q"], cwd=tree, env=env)
            subprocess.check_call(["git", "add", "."], cwd=tree, env=env)
            subprocess.check_call(["git", "commit", "-q", "-m", "base"], cwd=tree, env=env)
            base_sha = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=tree, text=True, env=env).strip()
            (tree / "premises/PREMISES.json").write_bytes(head_premises)
            subprocess.check_call(["git", "add", "premises/PREMISES.json"], cwd=tree, env=env)
            subprocess.check_call(["git", "commit", "-q", "-m", "head"], cwd=tree, env=env)
            cmd.extend(["--base", base_sha])
        out = base / "out.json"
        run = subprocess.run(cmd, capture_output=True, text=True)
        self.assertIn(run.returncode, (0, 1), run.stdout + run.stderr)
        self.pid = pid
        return run.returncode, run.stdout, json.loads(out.read_text())

    def refused(self, report):
        return [(r["rule"], r["claim"]) for r in report["refused"]]

    def test_true_is_refused_statement_vacuous(self):
        code, stdout, report = self.tree(TRUE_PROOF, TRUE_STATEMENT)
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-vacuous", self.pid)])
        self.assertEqual(report["node_status"][self.pid], "refused")
        # uncertified, as an unresolved proof is: the claim reads premised, never proved
        self.assertEqual(report["claim_status"], {"a/top": "premised"})
        self.assertEqual(report["statement_binding"], {})

    def test_one_equals_one_is_refused_statement_vacuous(self):
        code, _, report = self.tree(ONE_PROOF, ONE_STATEMENT)
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-vacuous", self.pid)])
        self.assertEqual(report["claim_status"], {"a/top": "premised"})

    def test_no_entry_for_the_theorem_is_refused_statement_vacuous(self):
        code, _, report = self.tree(BOUND_PROOF, (BOUND_STATEMENT[0], BOUND_STATEMENT[1], None))
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-vacuous", self.pid)])
        self.assertIn("lists no statement constants", report["refused"][0]["why"])

    def test_tree_statement_without_pin_reads_unchecked(self):
        code, stdout, report = self.tree(BOUND_PROOF, BOUND_STATEMENT)
        self.assertEqual(code, 0, report["refused"])
        self.assertEqual(report["refused"], [])
        self.assertEqual(report["node_status"][self.pid], "proved (statement binding unchecked)")
        self.assertEqual(report["statement_binding"], {self.pid: "unchecked"})
        self.assertEqual(report["debt"]["total"], 0)
        self.assertIn("tree_check: proved premises 1, statement binding unchecked 1", stdout)

    def test_pin_of_another_statement_is_refused_statement_unbound(self):
        pinned = {"name": BOUND_STATEMENT[0], "statement_sha256": statement_sha("GE.ge.{0} Nat instLENat Probe.limit "
                                                                                "(OfNat.ofNat.{0} Nat 13 (instOfNatNat 13))")}
        code, _, report = self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement=pinned)
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-unbound", self.pid)])
        self.assertEqual(report["node_status"][self.pid], "refused")
        self.assertEqual(report["claim_status"], {"a/top": "premised"})

    def test_pin_of_another_theorem_is_refused_statement_unbound(self):
        pinned = {"name": "Probe.limitStated", "statement_sha256": statement_sha(BOUND_STATEMENT[1])}
        code, _, report = self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement=pinned)
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-unbound", self.pid)])

    def test_self_added_pin_without_base_stays_unchecked(self):
        pinned = {"name": BOUND_STATEMENT[0], "statement_sha256": statement_sha(BOUND_STATEMENT[1])}
        code, stdout, report = self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement=pinned)
        self.assertEqual(code, 0, report["refused"])
        self.assertEqual(report["node_status"][self.pid], "proved (statement binding unchecked)")
        self.assertEqual(report["statement_binding"], {self.pid: "unchecked"})
        self.assertIn("tree_check: proved premises 1, statement binding unchecked 1", stdout)

    def test_self_added_pin_not_in_base_stays_unchecked(self):
        pinned = {"name": BOUND_STATEMENT[0], "statement_sha256": statement_sha(BOUND_STATEMENT[1])}
        code, stdout, report = self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement=pinned, base_lean_statement=None)
        self.assertEqual(code, 0, report["refused"])
        self.assertEqual(report["node_status"][self.pid], "proved (statement binding unchecked)")
        self.assertEqual(report["statement_binding"], {self.pid: "unchecked"})
        self.assertIn("tree_check: proved premises 1, statement binding unchecked 1", stdout)

    def test_base_pinned_matching_statement_reads_proved_and_checked(self):
        pinned = {"name": BOUND_STATEMENT[0], "statement_sha256": statement_sha(BOUND_STATEMENT[1])}
        code, stdout, report = self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement=pinned, base_lean_statement=pinned)
        self.assertEqual(code, 0, report["refused"])
        self.assertEqual(report["node_status"][self.pid], "proved")
        self.assertEqual(report["statement_binding"], {self.pid: "checked"})
        self.assertEqual(report["claim_status"], {"a/top": "proved"})
        self.assertIn("tree_check: proved premises 1, statement binding unchecked 0", stdout)

    def test_pinned_true_is_still_refused_statement_vacuous(self):
        pinned = {"name": TRUE_STATEMENT[0], "statement_sha256": statement_sha(TRUE_STATEMENT[1])}
        code, _, report = self.tree(TRUE_PROOF, TRUE_STATEMENT, lean_statement=pinned)
        self.assertEqual(code, 1)
        self.assertEqual(self.refused(report), [("statement-vacuous", self.pid)])

    def test_old_report_refuses_nothing_new_and_reads_unchecked(self):
        code, stdout, report = self.tree(TRUE_PROOF, TRUE_STATEMENT, old_report=True)
        self.assertEqual(code, 0, report["refused"])
        self.assertEqual(report["refused"], [])
        self.assertEqual(report["node_status"][self.pid], "proved (statement binding unchecked)")
        self.assertEqual(report["statement_binding"], {self.pid: "unchecked"})

    def test_lean_statement_shape_is_setup(self):
        with self.assertRaises(AssertionError) as raised:
            self.tree(BOUND_PROOF, BOUND_STATEMENT, lean_statement={"name": "Probe.atLeast"})
        self.assertIn("lean_statement", str(raised.exception))


class CheckRecordForm(unittest.TestCase):
    MARK = "LCHK 0123456789abcdef0123456789abcdef "

    def lines(self, *records, count=None):
        out = [self.MARK + json.dumps(r) for r in records]
        out.append(self.MARK + json.dumps({"end": True, "count": len(records) if count is None else count}))
        return "\n".join(["noise"] + out) + "\n"

    def test_record_with_consts_is_complete(self):
        out = self.lines({"constant": "Probe.atLeast", "axioms": [], "statement": BOUND_STATEMENT[1],
                          "consts": ["Probe.limit", "Probe.limit"]},
                         {"constant": "PremiseProbe.discharged", "axioms": [], "statement": "True", "consts": []})
        axioms, stmts, complete, consts = lean_check.parse_check(out, self.MARK)
        self.assertTrue(complete)
        self.assertEqual(consts, {"Probe.atLeast": ["Probe.limit"], "PremiseProbe.discharged": []})
        self.assertEqual(stmts["PremiseProbe.discharged"], statement_sha("True"))

    def test_record_without_consts_is_incomplete(self):
        out = self.lines({"constant": "PremiseProbe.discharged", "axioms": [], "statement": "True"})
        self.assertFalse(lean_check.parse_check(out, self.MARK)[2])

    def test_consts_not_a_list_of_names_is_incomplete(self):
        for bad in ("Probe.limit", [1], [""], None):
            out = self.lines({"constant": "Probe.atLeast", "axioms": [], "statement": "x", "consts": bad})
            self.assertFalse(lean_check.parse_check(out, self.MARK)[2], bad)


if __name__ == "__main__":
    unittest.main()
