"""Regression controls for the declared PostgreSQL row-security switch obligation."""
import copy
import hashlib
import itertools
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]
PROFILE = ROOT / "kernel/profiles/pg-declared"
PACK = ROOT / "packs/pg-declared/force-row-security.oppack"
OBLIGATION = "PG-FORCE-ROW-SECURITY"


def load(path):
    return json.loads(path.read_bytes())


def selected(rule, values):
    """Read the literal and integer-equality decision cells used by this pack."""
    for row in sorted(rule["parameters"]["table"]["rows"], key=lambda item: item["rank"]):
        for predicate in row["when"]:
            value = values.get(predicate["field"]["name"])
            if predicate["kind"] == "literal":
                text = str(value).lower() if type(value) is bool else value
                matches = text == predicate["value"]
            elif predicate["kind"] == "cmp" and predicate["op"] == "eq":
                matches = type(value) is int and value == int(predicate["value"])
            else:
                raise AssertionError(f"unexpected cell in PostgreSQL switch rule: {predicate}")
            if not matches:
                break
        else:
            return row["reason_ref"]
    raise AssertionError("decision has no matching row")


class PgForcePack(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.claims = load(PACK / "CLAIMS.json")
        cls.rules = {rule["rule_id"]: rule for rule in cls.claims["rules"]}
        cls.line = cls.claims["line"]
        cls.release = dict(major="18", release_state="held", release_int=180007, release_pair="same",
                           snap_release_state="held", side_major_state="held", side_major=18)
        cls.scope = dict(rlsp_prot_shape="list", rlsp_prot_count=1, rlsp_t_rows="once")

    def judgment(self, scope, switches, release):
        answer = self.rules[self.line["answer_rule"]]
        facts = {"pd.rlsp_doc": scope, "pd.rls_doc": switches, "pd.server_release": release}
        parts = []
        for expected in answer["parameters"]["expects"]:
            rule = self.rules[expected["rule_id"]]
            self.assertEqual(rule["emit"], answer["input_kind"][0])
            self.assertEqual(expected["stamp"], rule["parameters"]["stamp"])
            parts.append(selected(rule, facts[rule["input_kind"][0]]))
        order = [row["reason_ref"] for row in answer["parameters"]["table"]["rows"]]
        self.assertEqual(order, load(PROFILE / "WORDS.json")["order"])
        return self.claims["profile"]["word_readings"][next(word for word in order if word in parts)]

    def test_witnesses_differ_only_in_the_catalog_force_switch(self):
        inputs = []
        for side, expected in (("positive", "holds"), ("negative", "disproven")):
            case = load(PACK / "cases" / (side + ".json"))
            self.assertEqual(case["expect"]["claim_words"], {OBLIGATION: expected})
            overlay = case["fixture"]["overlay"]
            lines = sorted(f"tree 100644 {hashlib.sha256(raw.encode()).hexdigest()} {name}"
                           for name, raw in overlay.items())
            self.assertEqual(case["fixture_sha256"], hashlib.sha256(("\n".join(lines) + "\n").encode()).hexdigest())
            inputs.append({name: json.loads(raw) for name, raw in overlay.items()})
            documents = inputs[-1]
            names = documents["declaration.json"]["protected_tables"]
            self.assertEqual(len(names), 1)
            rows = [r for r in documents["snapshot.json"]["objects"] if r["relname"] == names[0]]
            self.assertEqual(len(rows), 1)
            self.assertEqual(rows[0]["relkind"], "r")
            side_version = documents["sidecar.json"]["server"]["server_version_num"]
            self.assertEqual(side_version, documents["snapshot.json"]["collection"]["server_version_num"])
            self.assertEqual(side_version, self.release["release_int"])
            flags = dict(protected=True, enabled=rows[0]["relrowsecurity"], force=rows[0]["relforcerowsecurity"])
            self.assertEqual(self.judgment(self.scope, flags, self.release), expected)
        positive = copy.deepcopy(inputs[0])
        table = next(row for row in positive["snapshot.json"]["objects"] if row["relname"] == "orders")
        self.assertIs(table["relforcerowsecurity"], True)
        table["relforcerowsecurity"] = False
        self.assertEqual(positive, inputs[1])

    def test_scope_and_nullable_switches(self):
        scopes = (self.scope, dict(self.scope, rlsp_t_rows="many_rows"), dict(self.scope, rlsp_t_rows="unread"),
                  dict(self.scope, rlsp_t_rows="no_row"), dict(self.scope, rlsp_prot_count=2),
                  dict(rlsp_prot_shape="none_named", rlsp_prot_count=None, rlsp_t_rows="no_name"))
        for scope, protected, enabled, force in itertools.product(scopes, [True, False], [True, False, None],
                                                                 [True, False, None]):
            with self.subTest(scope=scope, protected=protected, enabled=enabled, force=force):
                expected = "not_established"
                if scope == self.scope and protected and enabled is not None and force is not None:
                    expected = "holds" if enabled and force else "disproven"
                flags = dict(protected=protected, enabled=enabled, force=force)
                self.assertEqual(self.judgment(scope, flags, self.release), expected)

    def test_conflicting_or_uncovered_release_withholds_both_polarities(self):
        for change in ({"release_pair": "differ"}, {"major": "17"}, {"side_major": 17},
                       {"release_int": 180006}, {"snap_release_state": "unreadable"},
                       {"release_state": "absent"}, {"side_major_state": "unreadable"}):
            for force in (False, True):
                self.assertEqual(self.judgment(self.scope, dict(protected=True, enabled=True, force=force),
                                               dict(self.release, **change)), "not_established")

    def test_both_words_carry_the_catalog_footing_at_the_witness_release(self):
        base = load(PROFILE / "CLAIMS-TABLE.json")
        self.assertEqual(self.claims["profile"], {k: v for k, v in base.items() if k != "lines"})
        self.assertEqual(base["release"], {"kind": "pd.server_release", "operand": "release_int", "where": None})
        self.assertEqual(base.get("authority_words", []), [])
        ids = self.line["premise_ids"]
        self.assertEqual(ids, self.line["disproven_premise_ids"])
        self.assertEqual(ids, load(PACK / "OPPACK.json")["premises"])
        self.assertEqual(len(ids), 1)
        with tempfile.TemporaryDirectory() as tmp:
            request, out = (Path(tmp) / name for name in ("ids.json", "print.json"))
            request.write_text(json.dumps(ids), encoding="utf-8")
            result = subprocess.run([sys.executable, "-I", "-B", str(ROOT / "ci/tools/premise_footings.py"),
                                     "print", "--repo", str(ROOT), "--ids", str(request), "--out", str(out)],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            entry, = load(out)["premises"]
            self.assertEqual(entry["id"], ids[0])
            self.assertTrue(entry["meets_floor"])
            self.assertEqual(entry["why"], "meets-genesis")
            self.assertIn(str(self.release["release_int"]), entry["footing"]["releases"])


if __name__ == "__main__":
    unittest.main()
