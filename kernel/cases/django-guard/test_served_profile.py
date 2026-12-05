"""Production Django profile contracts that can be checked without executing the kernel."""

import json
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[3]
PIN = ROOT / "ci/spec/kernel_pysyn/BASES/django-identity-pinned-head/pinned"


def read(name):
    return json.loads((PIN / name).read_bytes())


class ServedDjango(unittest.TestCase):
    def test_maker_order(self):
        for table in (ROOT / "kernel/src/trunk/BUILT-MAKERS.json", PIN / "BUILT-MAKERS.json"):
            with self.subTest(table=table.name, directory=table.parent.name):
                ids = [line["kind"].encode("utf-8") for line in json.loads(table.read_bytes())["lines"]]
                self.assertEqual(ids, sorted(set(ids)))

    def test_signing_condition_vocabulary(self):
        kind_id = "django.key_form_assumption"
        kind, = (k for k in read("KINDS.maker.json")["kinds"] if k["id"] == kind_id)
        for operand in kind["operands"]:
            for word in operand.get("words", []):
                self.assertRegex(word, r"\A[A-Za-z0-9][A-Za-z0-9_.-]{0,63}\Z")
        shape, = (op for op in kind["operands"] if op["name"] == "shape")
        group, = (g for g in read("CLAIMS-TABLE.json")["assumed_shapes"] if g["kind"] == kind_id)
        self.assertEqual(set(shape["words"]), {s for c in group["classes"] for s in c["shapes"]})

    def test_assumed_shapes_reference_typed_fact_kinds(self):
        kinds = {kind["id"]: kind for kind in read("KINDS.maker.json")["kinds"]}
        for group in read("CLAIMS-TABLE.json")["assumed_shapes"]:
            with self.subTest(kind=group["kind"]):
                operands = {op["name"]: op for op in kinds[group["kind"]]["operands"]}
                ref = operands["on"]
                self.assertEqual(ref["type"], "reference")
                target = operands[ref["kind_operand"]]
                self.assertEqual(target["type"], "kind")
                self.assertNotIn("words", target)

    def test_general_positive_footings(self):
        table = read("CLAIMS-TABLE.json")["lines"]
        footings = {row["id"]: row["meets_floor"] for row in read("FOOTINGS.json")["premises"]}
        groups = []
        for obligation, expected in (("IDENT-1", 240), ("IDENT-8", 20)):
            lines = [line for line in table if line["obligation_id"] == obligation]
            self.assertEqual(len(lines), 20)
            ids = {pid for line in lines for pid in line["premise_ids"]}
            self.assertEqual(len(ids), expected)
            self.assertEqual({pid for pid in ids if footings.get(pid) is True}, ids)
            groups.append(ids)
        self.assertTrue(groups[0].isdisjoint(groups[1]))
        self.assertEqual({row["obligation_id"] for row in table if row["answer_kind"]},
                         {f"IDENT-{n}" for n in range(1, 12)})
        positive = {pid for row in table for pid in row["premise_ids"]}
        self.assertGreaterEqual(len(positive), 260)
        self.assertEqual({pid for pid in positive if footings.get(pid) is True}, positive)


if __name__ == "__main__":
    unittest.main()
