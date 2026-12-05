"""Offline checks of the HSTS decision table using the published collector fixtures."""
import copy
import json
from pathlib import Path
import unittest

from tools.tests.test_oppack_reference import first_match


ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / "packs/http-observed/strict-transport-security.oppack"
NATIVE_CASES = ROOT / "kernel/cases/check-http-observed"


def read_json(path):
    return json.loads(path.read_bytes())


def count(items):
    return ("none", "one", "several")[min(len(items), 2)]


def fixture_fields(facts, sidecar):
    """Project the fixture subset of ho.sts_syntax and its two ho.withheld lookups."""
    record, = facts["endpoints"]
    endpoint = record["endpoint_id"]
    assert list(facts["selected_scope"]["endpoint_tokens"]) == [endpoint]
    headers = record["facts"]
    entries = headers["hsts"]
    named = {f["occurrence_id"] for f in record["fields"]
             if f["identity_status"] == "allowlisted:strict-transport-security"}
    listed = {e["source"]["occurrence_id"] for e in entries}
    observed = [e for e in entries if e["status"] == "observed"]
    held = [r for r in sidecar["redaction_withheld"] if r["file"] == f"raw/response-heads/{endpoint}.txt"]

    def some(found):
        return "some" if found else "none"

    status = headers["status_code"]
    return {
        "records_read": "complete", "record": "present", "capture": record["capture_status"],
        "head_word": "complete" if record["metadata"]["complete_head"] else "not_complete",
        "scheme": record["scheme"], "header_coverage": headers["header_coverage"],
        "field_identity": record["metadata"]["field_identity_coverage"],
        "policy_status": record["policy_status"], "withheld_read": "complete",
        "status_class": str(status) if status in (405, 501) else "error" if 400 <= status <= 599 else "other",
        "sts_read": "listed", "count": count(entries), "observed_count": count(observed),
        "sts_fields": "none_named" if not named else "each_listed" if named <= listed else "one_unlisted",
        "representation": some(any(e["status"] == "representation" for e in entries)),
        "not_observed": some(any(e["status"] == "not_observed" for e in entries)),
        "invalid": some(any(e.get("syntax") == "invalid" for e in entries)),
        "unknown": some(any(e.get("syntax") == "unknown" for e in entries)),
        "syntax_unread": some(any(e.get("syntax") not in ("valid", "invalid", "unknown") for e in entries)),
        "observed_invalid": some(any(e.get("syntax") == "invalid" for e in observed)),
        "sts_held": "withheld" if any(r["identity_status"] == "allowlisted:strict-transport-security"
                                      and r["reason"] != "HEADER-SENSITIVE" for r in held) else "none_withheld",
        "any_unknown": "found_unknown" if any(r["identity_status"] == "unknown" for r in held) else "none_unknown",
        "collector_generation": str(facts.get("collector_generation", 1)),
    }


class HstsEvidenceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        claims = read_json(PACK / "CLAIMS.json")
        cls.rules = {r["rule_id"]: r for r in claims["rules"]}
        cls.readings = claims["profile"]["word_readings"]
        cls.endpoint = cls.rules["hsts-presence"]
        cls.final = cls.rules[claims["line"]["answer_rule"]]

    def case(self, name):
        path = NATIVE_CASES / name
        return read_json(path / "HTTP-FACTS.json"), read_json(path / "COLLECTION-SIDECAR.json")

    def grade(self, facts, sidecar):
        return self.readings[first_match(self.endpoint, fixture_fields(facts, sidecar))]

    def test_witnesses_project_from_existing_native_cases(self):
        for side, original in (("positive", "sts-one-valid"), ("negative", "sts-no-line")):
            with self.subTest(side=side):
                row = read_json(PACK / "cases" / (side + ".json"))
                fixture = row["fixture"]["overlay"]
                for name, value in fixture.items():
                    self.assertEqual(value.encode(), (NATIVE_CASES / original / name).read_bytes())
                self.assertEqual(self.grade(*self.case(original)), row["expect"]["claim_words"]["HTTP-HSTS-PRESENT"])

    def test_incomplete_or_conflicting_evidence_is_unread(self):
        for case in ("sts-one-valid", "sts-no-line", "sts-generation-2"):
            for change in ("incomplete_head", "unknown_coverage", "unread_identity"):
                with self.subTest(case=case, change=change):
                    facts, sidecar = self.case(case)
                    record = facts["endpoints"][0]
                    if change == "incomplete_head":
                        record["metadata"]["complete_head"] = False
                    elif change == "unknown_coverage":
                        record["facts"]["header_coverage"] = "unknown"
                    else:
                        record["metadata"]["field_identity_coverage"] = "unknown"
                    self.assertEqual(self.grade(facts, sidecar), "not_established")
        for case in ("sts-withheld", "sts-one-unknown", "sts-valid-then-unread"):
            with self.subTest(case=case):
                self.assertEqual(self.grade(*self.case(case)), "not_established")

    def test_generation_controls_observed_malformed_header(self):
        for generation in (1, 2, 3):
            self.assertEqual(self.grade(*self.case(f"sts-generation-{generation}")), "not_established")
        self.assertEqual(self.grade(*self.case("sts-http")), "holds")
        self.assertEqual(self.grade(*self.case("sts-two-valid")), "holds")

    def test_only_the_footed_collector_generation_can_decide(self):
        for case, expected in (("sts-one-valid", "holds"), ("sts-no-line", "disproven")):
            facts, sidecar = self.case(case)
            for generation in (1, 2, 3):
                with self.subTest(case=case, generation=generation):
                    facts["collector_generation"] = generation
                    self.assertEqual(self.grade(facts, sidecar), expected if generation == 1 else "not_established")

    def test_fold_consumes_all_endpoints_and_requires_document_and_admission(self):
        # O14 selects the earliest ranked row matched by any group member.
        def fold(rule, words):
            rows = sorted(rule["parameters"]["table"]["rows"], key=lambda row: row["rank"])
            return next(row["reason_ref"] for row in rows if row["when"][0]["value"] in words)

        line_fold = self.rules["fold.http-hsts-present.line"]
        self.assertEqual(line_fold["parameters"]["expects"][0]["rule_id"], self.endpoint["rule_id"])
        self.assertEqual({e["rule_id"] for e in self.final["parameters"]["expects"]},
                         {f"fold.http-hsts-present.{part}" for part in ("admission", "doc", "line")})
        positive, sidecar = self.case("sts-one-valid")
        missing, _ = self.case("sts-no-line")
        incomplete = copy.deepcopy(positive)
        incomplete["endpoints"][0]["metadata"]["complete_head"] = False
        for records, expected in (((positive, positive), "holds"), ((positive, incomplete), "not_established"),
                                  ((positive, missing), "disproven"), ((incomplete, missing), "disproven")):
            for endpoints in (records, records[::-1]):
                words = [first_match(self.endpoint, fixture_fields(r, sidecar)) for r in endpoints]
                result = fold(self.final, ["no_case", "no_case", fold(line_fold, words)])
                self.assertEqual(self.readings[result], expected)


if __name__ == "__main__":
    unittest.main()
