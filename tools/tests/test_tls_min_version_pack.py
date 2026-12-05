"""Decision-table controls for the PostgreSQL minimum TLS protocol obligation."""
import json
from pathlib import Path
import unittest

from tools.tests.test_oppack_reference import first_match


PACK = Path(__file__).resolve().parents[2] / "packs/pg-declared/tls-min-version-12.oppack"
ID = "PG-TLS-MINIMUM-VERSION"


class TlsMinimum(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        claims = json.loads((PACK / "CLAIMS.json").read_bytes())
        rules = {r["rule_id"]: r for r in claims["rules"]}
        cls.fold = rules[claims["line"]["answer_rule"]]
        cls.protocol = rules["tls_min12_protocol"]
        cls.release = rules["tls_min12_release"]
        cls.readings = claims["profile"]["word_readings"]

    def judgment(self, proto, *, release_change=None, **settings):
        server = dict(settings_read="complete", ssl="on", ssl_in_effect="agree",
                      minp_in_effect="agree", min_protocol=proto)
        current = dict(major="18", release_state="held", release_int=180007, release_pair="same",
                       snap_release_state="held", side_major_state="held", side_major=18)
        required = {r["rule_id"] for r in self.fold["parameters"]["expects"]}
        self.assertEqual(required, {self.protocol["rule_id"], self.release["rule_id"]})
        decisions = {first_match(self.protocol, server | settings),
                     first_match(self.release, current | (release_change or {}))}
        rows = sorted(self.fold["parameters"]["table"]["rows"], key=lambda r: r["rank"])
        word = next(r["reason_ref"] for r in rows if r["when"][0]["value"] in decisions)
        return self.readings[word]

    def test_positive_negative_witnesses_differ_only_in_agreed_version(self):
        for side, version, expected in (("positive","TLSv1.2","holds"), ("negative","TLSv1.1","disproven")):
            case = json.loads((PACK / "cases" / (side + ".json")).read_bytes())
            overlay = case["fixture"]["overlay"]
            self.assertIn("ssl_min_protocol_version = '" + version + "'", overlay["postgresql.conf"])
            settings = json.loads(overlay["snapshot.json"])["pg_settings"]
            self.assertEqual([s["setting"] for s in settings if s["name"] == "ssl_min_protocol_version"],
                             [version])
            self.assertEqual(case["expect"]["claim_words"], {ID:expected})
            self.assertEqual(self.judgment(version), expected)
            normalized = {name: text.replace(version,"PROTOCOL") for name,text in overlay.items()}
            if side == "positive":
                first = normalized
            else:
                self.assertEqual(normalized,first)

    def test_boundary_and_unknown_versions(self):
        for version, expected in (("TLSv1","disproven"), ("TLSv1.3","holds"), ("other","not_established"),
                                  ("unset","not_established"), (None,"not_established")):
            with self.subTest(version=version):
                self.assertEqual(self.judgment(version), expected)

    def test_missing_conflicting_or_unsupported_observations(self):
        for version in ("TLSv1.1", "TLSv1.2"):
            for change in ({"settings_read":"unread"}, {"ssl_in_effect":"differ"}, {"minp_in_effect":"differ"},
                           {"minp_in_effect":"not_sent"}, {"ssl":"unset"}):
                with self.subTest(version=version, change=change):
                    self.assertEqual(self.judgment(version, **change), "not_established")
            for change in ({"release_pair":"differ"}, {"release_int":180006}, {"major":"17"}):
                with self.subTest(version=version, change=change):
                    self.assertEqual(self.judgment(version, release_change=change), "not_established")

    def test_confirmed_disabled_tls_fails_enabled_protocol_claim(self):
        self.assertEqual(self.judgment("TLSv1.3", ssl="off"), "disproven")


if __name__ == "__main__":
    unittest.main()
