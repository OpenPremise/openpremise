"""Check the signatures of the rules as they will be served after composition."""
import hashlib
import unittest

from tools.tests import test_oppack as fixture


class Composition(unittest.TestCase):
    setUp = fixture.PackContract.setUp
    run_tool = fixture.PackContract.run_tool
    second_pack = fixture.PackContract.second_pack

    def render(self, pack, kinds, claims, words):
        manifest = fixture.data(pack / "OPPACK.json")
        group = self.tmp / "terms" / "kernel/profiles" / manifest["profile"] / manifest["group"]
        for path, obj in (
            (pack / "KINDS.json", kinds), (pack / "CLAIMS.json", claims), (pack / "WORDS.json", words),
            (group / "KINDS.maker.json", kinds["makers"]), (group / "KINDS.answers.json", kinds["answers"]),
            (group / "RULES.json", claims["rules"]), (group.parent / "WORDS.json", words),
        ):
            fixture.write(path, obj)
        sub = fixture.cmd(fixture.sys.executable, "-I", "-B", fixture.ROOT / "tools/profile_rules_lean.py", group)
        self.assertEqual(sub.returncode, 0, sub.stderr)
        (pack / "Proof.lean").write_text(sub.stdout)

    def sibling_sources(self):
        pack = self.second_pack()
        return (pack, *(fixture.data(pack / f) for f in ("KINDS.json", "CLAIMS.json", "WORDS.json")))

    def test_two_individually_coherent_word_sets_cannot_invalidate_a_sibling(self):
        pack, kinds, claims, words = self.sibling_sources()
        new = "additional_observation"
        words["words"].append(new)
        words["readings"].append({"word": new, "reading": "not_established"})
        words["order"].insert(1, new)
        # The lay holds every served word to a claim reading, so the sibling alone stays coherent.
        claims["profile"]["word_readings"][new] = "not_established"
        for kind in kinds["answers"]["kinds"]:
            operand = next(o for o in kind["operands"] if o["name"] == "word")
            operand["words"] = list(words["words"])
        for rule in claims["rules"]:
            params = rule["parameters"]
            if params["expects"]:
                rows = params["table"]["rows"]
                rows.insert(1, {"when": [{"kind": "literal", "field": {"name": "word"}, "value": new}],
                                "outcome": "selection", "reason_ref": new})
                for rank, row in enumerate(rows, 1):
                    row["rank"] = rank
        self.render(pack, kinds, claims, words)
        moved = self.tmp / "first"
        self.pack.rename(moved)
        self.run_tool("check")
        moved.rename(self.pack)
        result = self.run_tool("link", "--out", self.out, ok=False)
        self.assertIn("word operand differs from served vocabulary", result.stderr)
        self.assertFalse(self.out.exists())

    def test_fold_must_test_the_entire_precedence_order_in_order(self):
        pack, kinds, claims, words = self.sibling_sources()
        rows = next(r["parameters"]["table"]["rows"] for r in claims["rules"] if r["parameters"]["expects"])
        first, second = rows[:2]
        first["when"], second["when"] = second["when"], first["when"]
        first["reason_ref"], second["reason_ref"] = second["reason_ref"], first["reason_ref"]
        self.render(pack, kinds, claims, words)
        self.assertIn("fold table differs from served order", self.run_tool("check", ok=False).stderr)

    def test_fold_expected_producer_symbol_must_resolve(self):
        pack, kinds, claims, words = self.sibling_sources()
        expected = next(r["parameters"]["expects"] for r in claims["rules"] if r["parameters"]["expects"])
        expected[0]["rule_id"] = "missing.producer"
        self.render(pack, kinds, claims, words)
        self.assertIn("expected producers", self.run_tool("check", ok=False).stderr)

    def test_vocabulary_must_resolve_every_listed_answer_kind(self):
        pack, kinds, claims, words = self.sibling_sources()
        words["answer_kinds"].append({"kind": "hoa.unknown", "stamp": []})
        self.render(pack, kinds, claims, words)
        self.assertIn("unknown served answer kind", self.run_tool("check", ok=False).stderr)

    def test_same_answer_stamp_cannot_have_two_producers(self):
        pack, kinds, claims, words = self.sibling_sources()
        rule = claims["rules"][0].copy()
        rule["rule_id"] += ".second"
        claims["rules"].append(rule)
        self.render(pack, kinds, claims, words)
        self.assertIn("same answer stamp", self.run_tool("check", ok=False).stderr)

    def test_unresolved_native_stamp_is_refused(self):
        pack, kinds, claims, words = self.sibling_sources()
        claims["rules"][0]["parameters"]["stamp"]["entries"][0]["literal"] = "unlisted_value"
        self.render(pack, kinds, claims, words)
        self.assertIn("stamp differs", self.run_tool("check", ok=False).stderr)

    def test_a_nonreserved_grouping_key_requires_a_copied_output_operand(self):
        pack, kinds, claims, words = self.sibling_sources()
        rule = next(r for r in claims["rules"] if r["parameters"]["keys"])
        key = rule["parameters"]["keys"][0]["field"]["name"]
        operands = next(k["operands"] for k in kinds["answers"]["kinds"] if k["id"] == rule["emit"])
        self.assertEqual(operands.pop(0)["name"], key)
        self.render(pack, kinds, claims, words)
        self.assertIn("emitted operand layout", self.run_tool("check", ok=False).stderr)

    def test_a_stamp_literal_must_be_admitted_by_the_emitted_kind(self):
        pack, kinds, claims, words = self.sibling_sources()
        rule = claims["rules"][0]
        stamp = rule["parameters"]["stamp"]["entries"][0]
        operands = next(k["operands"] for k in kinds["answers"]["kinds"] if k["id"] == rule["emit"])
        item = next(o for o in operands if o["name"] == stamp["out"]["name"])
        item["words"] = ["different_value"]
        self.render(pack, kinds, claims, words)
        self.assertIn("emitted stamp operand", self.run_tool("check", ok=False).stderr)

    def test_exact_combined_witness_size_is_refused(self):
        positive = fixture.data(self.pack / "cases/positive.json")
        negative = fixture.data(self.pack / "cases/negative.json")
        size = lambda: len((fixture.json.dumps([positive, negative], indent=1) + "\n[]\n").encode("ascii"))
        overlay = positive["fixture"]["overlay"]
        filename = next(k for k in overlay if k.endswith(".json"))
        overlay[filename] += " " * (4 * 1024 * 1024 - size())
        def persist():
            hashes = [f"tree 100644 {hashlib.sha256(v.encode()).hexdigest()} {k}" for k, v in overlay.items()]
            positive["fixture_sha256"] = hashlib.sha256(("\n".join(sorted(hashes)) + "\n").encode()).hexdigest()
            fixture.write(self.pack / "cases/positive.json", positive)
        persist()
        self.assertEqual(size(), 4 * 1024 * 1024)
        self.assertIn("shard must be smaller", self.run_tool("check", ok=False).stderr)
        overlay[filename] = overlay[filename][:-1]
        persist()
        self.run_tool("check")

    def test_flat_metadata_can_coexist_with_compiled_packs(self):
        flat = self.repo / "packs/community/pack.json"
        fixture.write(flat, {"id": "community"})
        self.run_tool("link", "--out", self.out)
        fixture.write(flat, {"id": "other"})
        self.run_tool("check", ok=False)


if __name__ == "__main__":
    unittest.main()
