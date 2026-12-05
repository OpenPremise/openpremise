import hashlib
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest


import model_gap_cases as cli


class FrameworkCasesTest(unittest.TestCase):
    def setUp(self):
        self.cases = list(cli.framework_cases())
        self.by_name = {case.name: case for case in self.cases}

    def test_all_served_pairs_distinguish_empty_from_malformed(self):
        self.assertEqual(len(self.cases), len(self.by_name))
        self.assertEqual(19, sum(map(len, cli.FRAMEWORK_IDS.values())))
        for profile, requirements in cli.FRAMEWORK_IDS.items():
            for requirement in requirements:
                pair = [c for c in self.cases if (c.profile, c.requirement) == (profile, requirement)]
                self.assertTrue(any(c.facts == b"[]\n" and (c.exit_code, c.word) == (0, "neither") for c in pair))
                self.assertTrue(any(c.facts == b"[!]" and (c.exit_code, c.word) == (1, None) for c in pair))
        for case in self.cases:
            if case.exit_code == 2:
                self.assertNotIn(case.requirement, cli.FRAMEWORK_IDS[case.profile])
                self.assertTrue(any(case.requirement in reqs for reqs in cli.FRAMEWORK_IDS.values()))

    def test_all_new_pairs_have_three_nonempty_outcomes(self):
        new = {"python/django": {"IDENT-2", "IDENT-4", "IDENT-6"},
               "python/flask": {"AUTH-2", "AUTH-3", "AUTH-4", "AUTH-6", "IDENT-6", "IDENT-8"}}
        for profile, requirements in new.items():
            for requirement in requirements:
                words = {c.word for c in self.cases if (c.profile, c.requirement) == (profile, requirement)
                         and c.facts != b"[]\n" and c.exit_code == 0}
                self.assertEqual(words, {"holds", "fails", "neither"}, (profile, requirement))

    def test_principal_mutation_and_types(self):
        for framework in ("flask", "django"):
            prefix = f"{framework}-principal-"
            positive = json.loads(self.by_name[prefix + "positive"].facts)
            negative = json.loads(self.by_name[prefix + "negative"].facts)
            self.assertIs(positive[0]["values"]["absence_reaches_read"], False)
            positive[0]["values"]["absence_reaches_read"] = True
            self.assertEqual(positive, negative)
            self.assertEqual(self.by_name[prefix + "negative-with-gap"].word, "fails")
            self.assertEqual(self.by_name[prefix + "gap"].word, "neither")
            bad = self.by_name[prefix + "wrong-type"]
            self.assertEqual(json.loads(bad.facts)[0]["values"]["absence_reaches_read"], "false")
            self.assertEqual(bad.exit_code, 1)

    def test_materialized_inputs_match_published_oracle(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp)
            cli.materialize(self.cases, path)
            expected = cli.read_json(path / "EXPECTED.json")
            self.assertEqual(set(expected), set(self.by_name))
            for case in self.cases:
                raw = (path / case.name / "facts.json").read_bytes()
                self.assertEqual(expected[case.name], {"exit": case.exit_code, **case.record()})
                self.assertEqual(expected[case.name]["facts_sha256"], hashlib.sha256(raw).hexdigest())
                self.assertEqual(raw, case.facts)


if __name__ == "__main__":
    unittest.main()
