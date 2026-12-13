"""Run all bounded source controls against the pinned programs, including abstentions."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


class EnterpriseHarvest(unittest.TestCase):
    def test_cases(self):
        fixtures = sorted((ROOT / "tools/tests/harvest").glob("*.json"))
        self.assertTrue(fixtures)
        with tempfile.TemporaryDirectory() as temp:
            for fixture in fixtures:
                slug = fixture.stem
                road = json.loads((ROOT / "kernel/roads" / ("lh-" + slug + ".json")).read_bytes())
                collector = road["collector"]
                program = ROOT / collector["program"]
                self.assertEqual(hashlib.sha256(program.read_bytes()).hexdigest(), collector["sha256"])
                cases = json.loads(fixture.read_bytes())["cases"]
                self.assertGreaterEqual(sum(c["expected"] != "holds" for c in cases), 20)
                self.assertEqual(len(cases), len({"".join(c["lines"]) for c in cases}))
                self.assertEqual({c["expected"] for c in cases}, {"holds", "disproven", "not_established"})
                for i, case in enumerate(cases):
                    with self.subTest(stack=road["stack"], case=case["name"]):
                        target = Path(temp) / (slug + str(i) + ".json")
                        args = {"program": str(program), "kind": slug, "out": str(target)}
                        argv = [word.format_map(args) for word in collector["argv"]]
                        self.assertEqual(argv, ["python3", "-I", "-B", str(program), "--kind", slug,
                                                "--out", str(target)])
                        self.assertEqual(program, ROOT / "tools/collectors" / ("lh_" + slug.replace("-", "_") + ".py"))
                        subprocess.run(argv, input="".join(case["lines"]).encode(), check=True, timeout=15)
                        rows = json.loads(target.read_bytes())
                        self.assertEqual(len(rows), 1)
                        self.assertEqual([rows[0]["kind"]], road["fact_kinds"])
                        self.assertEqual(rows[0]["values"]["decision"],
                                         {"holds": "satisfies", "disproven": "violates",
                                          "not_established": "unknown"}[case["expected"]])


if __name__ == "__main__":
    unittest.main()
