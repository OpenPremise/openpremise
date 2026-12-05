"""Run with python3 -IB tools/test_premise_blueprint.py."""
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


TOOL = Path(__file__).absolute().with_name("premise_blueprint.py")
PROFILE = "kernel/profiles/example"
KEY = "a" * 64
SECOND = "b" * 64


class BlueprintTests(unittest.TestCase):
    def write(self, rel, content):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        raw = content.encode() if isinstance(content, str) else json.dumps(content).encode()
        path.write_bytes(raw)
        return sha256(raw).hexdigest()

    def setUp(self):
        self.tmp = TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name).resolve()
        self.table = {
            "profile_id": "example", "under": [{"subject": "release", "premises": [KEY]}],
            "stated": [{"subject": "build", "kind": "tool", "operand": "sum", "where": None}],
            "word_readings": {"holds_on_assumed_input": "not_established", "holds_on_stated_input": "holds"},
            "lines": [
                {"answer_rule": "inspect", "obligation_id": "O1", "release": None,
                 "theorem": {"name": "Proof.one"}, "unproved": [], "premise_ids": [KEY],
                 "disproven_premise_ids": [SECOND]},
                {"answer_rule": "inspect", "obligation_id": "O1", "release": "v2",
                 "theorem": None, "unproved": ["open"], "premise_ids": [], "disproven_premise_ids": [KEY]},
                {"answer_rule": "covered", "obligation_id": "O2", "release": None,
                 "theorem": {"name": "Proof.two"}, "unproved": [], "premise_ids": [], "disproven_premise_ids": []},
            ],
        }
        self.write(PROFILE + "/HEAD.json", {})
        self.pin_table()
        self.write("kernel/profiles/TERMS.json", {"groups": [{"folder": PROFILE + "/group", "term": "Group.lean"}]})
        self.term_pin = self.write("Group.lean", "-- sample rule term")
        self.write("ci/lean/MODEL-WORD.json", {"terms": [{"path": "Group.lean", "sha256": self.term_pin}]})
        self.write(".github/workflows/build.yml", "jobs:\n  sealed-rules:\n")
        self.write(".github/workflows/spec.yml", "jobs:\n  spec-lean-rows:\n  spec-rows:\n      python3 -I -B - fixture kernel=seat:spec-kernel-rows\n")
        self.write("premises/FLOOR.json", {"genesis": "open"})
        rows = [{"id": key, "alias": "P-" + key[0], "statement": "C0. Pinned scope. C1. A read returns a value.",
                 "scope": "test", "status": "premised", "artefact": {"kind": "file", "sha": key}}
                for key in (KEY, SECOND)]
        self.write("premises/PREMISES.json", {"premises": rows})
        self.footing = {"premise": KEY, "grade": "genesis", "kind": "read",
                        "sources": [{"name": "one", "sha256": KEY}], "read": {"sha256": SECOND},
                        "not_established": [{"what": "one reader", "work": "Independently read one."},
                                            {"what": "clause two", "work": "Inspect source again."},
                                            {"what": "clause three", "work": "Inspect source again."}]}
        self.record = "premises/footings/" + KEY + ".json"
        self.pin = self.write(self.record, self.footing)
        self.write("premises/footings/" + SECOND + ".json", {"premise": SECOND, "kind": "run"})

    def pin_table(self):
        pin = self.write(PROFILE + "/CLAIMS-TABLE.json", self.table)
        self.write(PROFILE + "/PROFILE.json", {
            "profile": "example", "files": [{"part": "rules", "group": "group", "sha256": SECOND}],
            "parts": [{"file": "CLAIMS-TABLE.json", "part": "claims_table", "sha256": pin}]})

    def invoke(self, *args, code=0):
        proc = subprocess.run([sys.executable, "-IB", str(TOOL), "--root", str(self.root), *args],
                              capture_output=True, text=True)
        self.assertEqual(proc.returncode, code, proc.stderr)
        return proc.stderr

    def test_profile_proof_and_genesis_are_independent(self):
        self.invoke()
        doc = json.loads((self.root / "premises/blueprint/PREMISE-BLUEPRINT.json").read_bytes())
        profile, = doc["profiles"]
        target, = doc["targets"]
        self.assertEqual(profile["answer_rules"], 2)
        self.assertEqual(profile["genesis_rules"], ["inspect"])
        self.assertEqual(profile["theorem_rules"], ["covered"])
        self.assertTrue(profile["rules"]["inspect"][0]["theorem_eligible"])
        self.assertEqual(profile["conditional_words"], self.table["word_readings"])
        self.assertEqual(profile["stated"], self.table["stated"])
        self.assertEqual(target["sources"], self.footing["sources"])
        self.assertEqual(target["footing_sha256"], self.pin)
        self.assertEqual(target["not_established"], self.footing["not_established"])
        page = (self.root / "premises/blueprint/PREMISE-BLUEPRINT.md").read_text()
        self.assertIn("one reader Independently read one.", page)
        for clause in ("clause two", "clause three"):
            self.assertIn(clause + "\n\n   **Work** — Inspect source again.", page)
        self.assertEqual(target["statement_excerpt"], "A read returns a value.")
        self.assertEqual(len(target["used_by"]), 3)

    def test_source_change_expires_only_the_recorded_term_match(self):
        self.invoke()
        output = self.root / "premises/blueprint/PREMISE-BLUEPRINT.json"
        def group():
            return json.loads(output.read_bytes())["profiles"][0]["groups"]["group"]
        self.assertEqual(group()["model_pin"], self.term_pin)
        changed = self.write("Group.lean", "-- changed rule term")
        self.assertIn("stale", self.invoke("--check", code=1))
        self.invoke()
        self.assertEqual(group()["term_sha256"], changed)
        self.assertEqual(group()["recorded_model_pin"], self.term_pin)
        self.assertIsNone(group()["model_pin"])

    def test_kernel_job_needs_an_active_dispatch(self):
        self.write(".github/workflows/spec.yml", "jobs:\n  spec-lean-rows:\n  # kernel=seat:spec-kernel-rows\n")
        self.assertIn("missing gate spec-kernel-rows", self.invoke(code=1))

    def test_inventory_keeps_unreferenced_genesis_and_omits_closed_footings(self):
        self.footing.update(premise=SECOND)
        self.write("premises/footings/" + SECOND + ".json", self.footing)
        for line in self.table["lines"]:
            line["disproven_premise_ids"] = []
        self.pin_table()
        self.invoke()
        targets = json.loads((self.root / "premises/blueprint/PREMISE-BLUEPRINT.json").read_bytes())["targets"]
        self.assertEqual([t["id"] for t in targets], [KEY, SECOND])
        self.assertEqual(targets[1]["used_by"], [])
        self.footing.pop("grade")
        self.write("premises/footings/" + SECOND + ".json", self.footing)
        self.assertIn("stale", self.invoke("--check", code=1))

    def test_prepared_cut_reports_private_obligations_and_no_run_result(self):
        for workflow in ("build", "spec"):
            (self.root / ".github/workflows" / (workflow + ".yml")).unlink()
        relay = ".github/workflows/contributed-private-results.yml"
        statuses = ["release/build/sealed-rules", "release/spec/spec-lean-rows", "release/spec/spec-kernel-rows"]
        def reporter(names):
            self.write(relay, "          REQUIRED_RESULTS: |\n" + "".join("            " + n + "\n" for n in names))
        reporter(statuses)
        self.invoke()
        doc = json.loads((self.root / "premises/blueprint/PREMISE-BLUEPRINT.json").read_bytes())
        self.assertEqual({x["required_result"] for x in doc["gates"].values()}, set(statuses))
        self.assertTrue(all(x["execution_observed"] is False and x["workflow"] == relay
                            for x in doc["gates"].values()))
        reporter(statuses[:-1])
        self.assertIn("missing release result", self.invoke(code=1))

    def test_check_is_byte_exact_and_read_only_for_both_outputs(self):
        self.invoke("--check", code=1)
        self.assertFalse((self.root / "premises/blueprint").exists())
        self.invoke()
        self.invoke("--check")
        page = (self.root / "premises/blueprint/PREMISE-BLUEPRINT.md").read_text()
        self.assertIn("compares both files byte for byte with the generated outputs", page)
        for name in ("PREMISE-BLUEPRINT.json", "PREMISE-BLUEPRINT.md"):
            path = self.root / "premises/blueprint" / name
            original = path.read_bytes()
            path.write_bytes(original.replace(b"\n", b"\r\n"))
            self.assertIn(name, self.invoke("--check", code=1))
            self.assertNotEqual(path.read_bytes(), original)
            self.invoke()
            self.assertEqual(path.read_bytes(), original)
        self.invoke("--check")

    def test_exclusions_filter_discovery_before_opening_inputs(self):
        self.write("kernel/profiles/unused/HEAD.json", {})
        self.write("kernel/profiles/ignore.pem/HEAD.json", {})
        self.invoke("--exclude-pattern", "kernel/profiles/unused")
        self.assertIn("outside blueprint inputs: ci/lean/MODEL-WORD.json",
                      self.invoke("--exclude-pattern", "unused", "--exclude-pattern", "ci/lean", code=1))

    def test_refuses_misbound_record_and_changed_claims(self):
        self.write(self.record, dict(self.footing, premise=SECOND))
        self.assertIn("footing id differs", self.invoke(code=1))
        self.write(self.record, self.footing)
        self.table["lines"].clear()
        self.write(PROFILE + "/CLAIMS-TABLE.json", self.table)
        self.assertIn("differs from profile manifest", self.invoke(code=1))

    def test_unknown_premise_and_linked_input(self):
        self.table["lines"][0]["premise_ids"] = ["c" * 64]
        self.pin_table()
        self.assertIn("unresolved premise", self.invoke(code=1))
        path = self.root / self.record
        path.unlink()
        path.symlink_to("absent")
        self.assertIn("linked blueprint path", self.invoke(code=1))


    def test_in_tree_pinned_genesis_footing_is_included(self):
        pinned_footing = {
            "premise": KEY,
            "grade": "genesis",
            "kind": "run",
            "pinned": {"path": "src/maker.json", "sha256": KEY},
            "expected": 1,
            "as_expected": 1,
            "case": {"path": f"premises/footings/{KEY}/CASE.txt", "sha256": SECOND},
            "result": {"path": f"premises/footings/{KEY}/RESULT.txt", "sha256": SECOND},
            "not_established": [{"what": "A second reading of its case, at the sum the record pins.",
                                 "work": "Independently read CASE.txt and RESULT.txt."}],
        }
        self.write(self.record, pinned_footing)
        self.invoke()
        self.invoke("--check")
        doc = json.loads((self.root / "premises/blueprint/PREMISE-BLUEPRINT.json").read_bytes())
        target, = doc["targets"]
        self.assertEqual(target["id"], KEY)
        self.assertEqual(target["pinned"], {"path": "src/maker.json", "sha256": KEY})
        self.assertEqual(target["releases"], [])
        self.assertEqual(target["sources"], [])
        page = (self.root / "premises/blueprint/PREMISE-BLUEPRINT.md").read_text()
        self.assertIn("Pinned scope — src/maker.json", page)
        # Without releases, sources, or pinned, genesis footing is still refused
        del pinned_footing["pinned"]
        self.write(self.record, pinned_footing)
        self.assertIn("genesis footing lacks its scope or discharge work", self.invoke(code=1))


if __name__ == "__main__":
    unittest.main()
