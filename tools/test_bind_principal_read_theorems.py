"""Check the receipt reader and patch against the shipped release tables without running Lean."""
import copy
import json
from pathlib import Path
import unittest

import bind_principal_read_theorems as subject


ROOT = Path(__file__).resolve().parents[1]


def report_fixture():
    results = [{"file": path, "result": "pass"} for path in subject.SOURCES]
    proof = next(row for row in results if row["file"] == subject.PROOF)
    proof["statements"] = {name: "1" * 64 for name in subject.NAMES.values()}
    proof["axioms"] = {name: ["Quot.sound"] for name in subject.NAMES.values()}
    return {"schema": "rebuild.lean-check/v2", "script_sha256": "fixture", "lean_version": "version 4.35.0,",
            "files": len(results), "passed": len(results), "cached_hits": 0, "failed": 0, "not_finished": 0,
            "refusals": [], "premises_problems": [], "premises_admitted": [], "results": results}


class BindingTests(unittest.TestCase):
    def test_reviewed_sources(self):
        blobs = {path: (ROOT / path).read_bytes() for path in subject.SOURCES}
        self.assertEqual(subject.source_seal(blobs), subject.SOURCE_SEAL)
        blobs[subject.PROOF] += b"\n"
        self.assertNotEqual(subject.source_seal(blobs), subject.SOURCE_SEAL)

    def test_incomplete_and_duplicate_results(self):
        for field, value in (("failed", 1), ("not_finished", 1), ("cached_hits", 1), ("refusals", ["x"]),
                             ("premises_admitted", ["x"]), ("script_sha256", "different")):
            with self.subTest(field=field), self.assertRaises(ValueError):
                subject.statement_bindings(dict(report_fixture(), **{field: value}), "fixture")
        report = report_fixture()
        report["results"][0] = report["results"][1]
        with self.assertRaises(ValueError):
            subject.statement_bindings(report, "fixture")

    def test_missing_statement_and_dependencies(self):
        name = subject.NAMES["flask"]
        for field, value in (("statements", ""), ("axioms", None), ("axioms", ["Custom.trust"])):
            report = report_fixture()
            row = next(r for r in report["results"] if r["file"] == subject.PROOF)
            row[field][name] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                subject.statement_bindings(report, "fixture")

    def test_changes_only_designated_rules_and_manifest_digest(self):
        bindings = subject.statement_bindings(report_fixture(), "fixture")
        for fw, binding in bindings.items():
            directory = ROOT / "kernel" / "profiles" / "python" / fw
            table = (directory / "CLAIMS-TABLE.json").read_bytes()
            manifest = (directory / "PROFILE.json").read_bytes()
            updated, paired = subject.update_table(fw, table, manifest, binding)
            rows = json.loads(updated)
            original = json.loads(table)
            expected = copy.deepcopy(original)
            matching = [r for r in expected["lines"] if r["answer_rule"] == f"{fw}_principal_read"]
            for row in matching:
                row["theorem"] = binding
            self.assertEqual(len(matching), {"flask": 1, "django": 20}[fw])
            self.assertEqual(rows, expected)
            expected_manifest = json.loads(manifest)
            [part] = [p for p in expected_manifest["parts"] if p["part"] == "claims_table"]
            part.update(bytes=len(updated), sha256=subject.sha(updated))
            self.assertEqual(json.loads(paired), expected_manifest)
            with self.assertRaises(ValueError):
                subject.update_table(fw, updated, paired, binding)


if __name__ == "__main__":
    unittest.main()
