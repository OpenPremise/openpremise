"""Check the word operand of every decision rule in the served Flask vocabulary."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class FlaskDecisionWords(unittest.TestCase):
    def test_served_emitter_words(self):
        with tempfile.TemporaryDirectory() as tmp:
            pin = Path(tmp) / "flask"
            subprocess.run(
                [sys.executable, "-I", "-B", ROOT / "tools/profile_folder.py", "lay",
                 "--repo", ROOT, "--profile", "python/flask", "--served", "yes", "--out", pin],
                check=True, stdout=subprocess.DEVNULL,
            )
            rules = json.loads((pin / "RULES.json").read_bytes())
            answers = json.loads((pin / "KINDS.answers.json").read_bytes())
            word_table = json.loads((pin / "WORDS.json").read_bytes())
            words = word_table["words"]
            fold_order = [w for w in word_table["order"] if w != "no_case"] + ["no_case"]

        kinds = {k["id"]: k for k in answers["kinds"]}
        decisions = [rule for rule in rules if rule["operation"] == "O14"]
        self.assertTrue(decisions)
        for rule in decisions:
            with self.subTest(rule=rule["rule_id"], emit=rule["emit"]):
                operands = kinds[rule["emit"]]["operands"]
                word, = (op for op in operands if op["name"] == "word")
                self.assertEqual("string", word["type"])
                self.assertEqual("value", word["sort"])
                self.assertIs(word["nullable"], True)
                self.assertEqual(words, word["words"])
                if rule["parameters"]["expects"]:
                    rows = rule["parameters"]["table"]["rows"]
                    self.assertEqual([
                        ([{"kind": "literal", "field": {"name": "word"}, "value": w}], "selection", w)
                        for w in fold_order
                    ], [(r["when"], r["outcome"], r["reason_ref"]) for r in rows])

    def test_signing_key_generator_and_forwarding(self):
        subprocess.run(
            [sys.executable, "-I", "-B", ROOT / "kernel/cases/flask-ident8/make_profile.py",
             ROOT, "--check"], check=True,
        )
        folder = ROOT / "kernel/profiles/python/flask/signing-key"
        rules = {r["rule_id"]: r for r in json.loads((folder / "RULES.json").read_bytes())}
        decisions = rules["flask_ident8_key"]["parameters"]["table"]["rows"]
        outcomes = {row["reason_ref"] for row in decisions}
        self.assertEqual({"holds", "fails"}, outcomes)
        forwarding = rules["flask_ident8_obligation"]["parameters"]["table"]["rows"]
        forwarded = {
            row["when"][0]["value"]: row["reason_ref"] for row in forwarding
            if len(row["when"]) == 1 and row["when"][0]["field"]["name"] == "word"
        }
        for word in outcomes:
            self.assertEqual(word, forwarded[word])


if __name__ == "__main__":
    unittest.main()
