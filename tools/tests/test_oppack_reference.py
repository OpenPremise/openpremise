"""Compatibility and differential controls for the HTTP nosniff reference pack. Standard library only."""
import copy
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from ci.tools import public_wording, spec_run


ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / "packs/http-observed/nosniff.oppack"
OBLIGATION = "HTTP-NOSNIFF-PRESENT"


def load(path):
    return json.loads(path.read_bytes())


def native_bytes(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=1) + "\n").encode()


def first_match(rule, values):
    """Evaluate literal, membership and integer equality cells in decision-table rank order."""
    for row in sorted(rule["parameters"]["table"]["rows"], key=lambda row: row["rank"]):
        for cell in row["when"]:
            actual = values[cell["field"]["name"]]
            if cell["kind"] == "literal":
                matches = actual == cell["value"]
            elif cell["kind"] == "member":
                matches = actual in cell["set"]
            elif cell["kind"] == "cmp" and cell["op"] == "eq":
                matches = type(actual) is int and actual == int(cell["value"])
            else:
                raise AssertionError(f"unexpected reference case cell {cell['kind']}")
            if not matches:
                break
        else:
            return row["reason_ref"]
    raise AssertionError("reference decision table has no matching row")


class ReferencePack(unittest.TestCase):
    def test_link_projects_the_reference_into_native_consumers(self):
        meta = load(PACK / "OPPACK.json")
        kinds = load(PACK / "KINDS.json")
        claims = load(PACK / "CLAIMS.json")
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "linked"
            cmd = [sys.executable, "-I", "-B", str(ROOT / "tools/oppack.py"), "link",
                   "--repo", str(ROOT), "--out", str(out)]
            for flags in ([], ["--check"]):
                run = subprocess.run(cmd + flags, capture_output=True, text=True)
                self.assertEqual(run.returncode, 0, run.stderr)

            def product(rel):
                data = (out / rel).read_bytes()
                self.assertEqual(hashlib.sha256(data).hexdigest(), seal[rel])
                return data

            seal = load(out / "OPPACK-LINK.json")["files"]
            prefix = "kernel/profiles/http-observed"
            makers = json.loads(product("kernel/src/trunk/BUILT-MAKERS.json"))["lines"]
            self.assertEqual([m for m in makers if m["kind"] in meta["inputs"]], kinds["built_makers"])
            groups = json.loads(product("kernel/profiles/TERMS.json"))["groups"]
            self.assertIn({"folder": prefix + "/nosniff", "term": meta["term"]}, groups)
            lines = json.loads(product(prefix + "/CLAIMS-TABLE.json"))["lines"]
            self.assertEqual([r for r in lines if r["obligation_id"] == OBLIGATION], [claims["line"]])
            self.assertEqual(json.loads(product(prefix + "/nosniff/RULES.json")), claims["rules"])
            self.assertIn("import " + meta["proof_module"], product("profiles/OppackModules.lean").decode().splitlines())
            source = "claims/OppackSources/HttpObservedNosniffRules.lean"
            self.assertEqual(product(source), (PACK / "Proof.lean").read_bytes())
            shard = "ci/spec/shards/http-observed/nosniff/"
            self.assertEqual(json.loads(product(shard + "ROWS.json")),
                             [load(PACK / "cases" / (label + ".json")) for label in ("positive", "negative")])
            self.assertEqual(json.loads(product(shard + "REPLACED.json")), [])
            (out / shard / "ROWS.json").write_bytes(b"[]\n")
            stale = subprocess.run(cmd + ["--check"], capture_output=True, text=True)
            self.assertNotEqual(stale.returncode, 0)

    def test_reconstructs_the_native_term_from_pack_bytes(self):
        metadata = load(PACK / "OPPACK.json")
        claims = load(PACK / "CLAIMS.json")
        kinds = load(PACK / "KINDS.json")
        with tempfile.TemporaryDirectory() as tmp:
            group = Path(tmp) / "kernel/profiles/http-observed/nosniff"
            group.mkdir(parents=True)
            (group / "RULES.json").write_bytes(native_bytes(claims["rules"]))
            (group / "KINDS.maker.json").write_bytes(native_bytes(kinds["makers"]))
            (group / "KINDS.answers.json").write_bytes(native_bytes(kinds["answers"]))
            (group.parent / "WORDS.json").write_bytes((PACK / "WORDS.json").read_bytes())
            cmd = [sys.executable, "-I", "-B", str(ROOT / "tools/profile_rules_lean.py"),
                   str(group), "--check", str(PACK / "Proof.lean")]
            passed = subprocess.run(cmd, capture_output=True, text=True)
            self.assertEqual(passed.returncode, 0, passed.stderr)
            # Retain a well-formed table but change its positive decision. The committed term must cease to match.
            row = next(r for r in claims["rules"] if r["rule_id"] == "nosniff")
            next(r for r in row["parameters"]["table"]["rows"] if r["reason_ref"] == "holds")["reason_ref"] = "deviates"
            (group / "RULES.json").write_bytes(native_bytes(claims["rules"]))
            changed = subprocess.run(cmd, capture_output=True, text=True)
            self.assertEqual(changed.returncode, 1, changed.stderr)
        self.assertEqual((ROOT / metadata["term"]).read_bytes(), (PACK / "Proof.lean").read_bytes())

    def test_footing_and_maker_bindings_are_the_native_bindings(self):
        meta = load(PACK / "OPPACK.json")
        claims = load(PACK / "CLAIMS.json")
        profile = ROOT / "kernel/profiles/http-observed"
        source = load(profile / "CLAIMS-TABLE.json")
        self.assertEqual([r for r in source.pop("lines") if r["obligation_id"] == OBLIGATION], [claims["line"]])
        self.assertEqual(source, claims["profile"])
        self.assertEqual(meta["premises"], sorted(set(claims["line"]["premise_ids"] + claims["line"]["disproven_premise_ids"])))
        native = load(ROOT / "kernel/src/trunk/BUILT-MAKERS.json")
        self.assertEqual([r for r in native["lines"] if r["kind"] in meta["inputs"]], load(PACK / "KINDS.json")["built_makers"])

    def test_pack_cases_execute_the_live_held_and_contradicting_http_inputs(self):
        fixture = ROOT / "kernel/cases/check-http-observed"
        expectation = (fixture / "EXPECTED.txt").read_text().splitlines()
        table = load(ROOT / "ci/spec/TOOLS.json")["tools"]
        props = load(PACK / "CLAIMS.json")
        rule = next(r for r in props["rules"] if r["rule_id"] == "nosniff")
        twin = []
        for sign, grade in (("positive", "holds"), ("negative", "disproven")):
            row = load(PACK / "cases" / (sign + ".json"))
            spec_run.check_row(row)
            spec_run.kernel_row_check(row, table[row["tool"]], {}, True, ROOT, laid_given=True)
            self.assertEqual(row["plant"], row["id"])
            self.assertEqual(row["expect"]["claim_words"], {OBLIGATION: grade})
            self.assertIn(f"{grade} claim {OBLIGATION} {grade}", expectation)
            files = row["fixture"]["overlay"]
            self.assertEqual(set(files), {"INTAKE.json", "COLLECTION-SIDECAR.json", "HTTP-FACTS.json"})
            lines = []
            for name, content in files.items():
                self.assertEqual((fixture / grade / name).read_bytes(), content.encode())
                lines.append(f"tree 100644 {hashlib.sha256(content.encode()).hexdigest()} {name}")
            digest = hashlib.sha256(("\n".join(sorted(lines)) + "\n").encode()).hexdigest()
            self.assertEqual(row["fixture_sha256"], digest)
            twin.append(row)
            endpoint, = json.loads(files["HTTP-FACTS.json"])["endpoints"]
            ns = endpoint["facts"]["nosniff"]
            for header, entry in zip(endpoint["fields"], ns, strict=True):
                self.assertEqual((header["identity_status"], header["occurrence_id"]),
                                 ("allowlisted:x-content-type-options", entry["source"]["occurrence_id"]))
                self.assertEqual((entry["status"], entry["value"]), ("observed", "nosniff"))
            self.assertEqual(endpoint["facts"]["status_code"], 200)
            self.assertIs(endpoint["metadata"]["complete_head"], True)
            values = {"records_read": "complete", "record": "present", "capture": endpoint["capture_status"],
                      "head_word": "complete", "header_coverage": endpoint["facts"]["header_coverage"],
                      "status_code": "other", "policy_status": endpoint["policy_status"], "withheld_read": "complete",
                      "any_unknown": "none_unknown", "entries_read": "listed" if ns else "empty",
                      "name_fields": "each_listed" if ns else "none_named", "ns_rep": "none_found",
                      "ns_obs": "found" if ns else "none_found", "ns_held": "none_withheld"}
            word = first_match(rule, values)
            self.assertEqual(props["profile"]["word_readings"][word], grade)
            for name, unread in (("records_read", "id_twice"), ("header_coverage", "unknown"),
                                 ("head_word", "not_complete"), ("status_code", "405")):
                with self.subTest(sign=sign, unread=unread):
                    self.assertEqual(first_match(rule, dict(values, **{name: unread})), "not_observed")
        self.assertEqual(twin[0]["args"], twin[1]["args"])
        left, right = [r["fixture"]["overlay"] for r in twin]
        self.assertEqual([name for name in left if left[name] != right[name]], ["HTTP-FACTS.json"])


class PackWording(unittest.TestCase):
    def wording(self, name, doc):
        role = public_wording.classify_file_role((PACK / name).relative_to(ROOT).as_posix())
        return public_wording.extract_served_json(role, native_bytes(doc))

    def test_served_pointers_match_native_readers_and_source_bytes(self):
        kinds = load(PACK / "KINDS.json")
        items, error = self.wording("KINDS.json", kinds)
        self.assertIsNone(error)
        expected = []
        for name in ("makers", "answers"):
            native, error = public_wording.extract_served_json("SERVED_KINDS", native_bytes(kinds[name]))
            self.assertIsNone(error)
            expected += [(cls, "/" + name + ptr, text) for cls, ptr, text in native]
        self.assertCountEqual(items, expected)
        claim = load(PACK / "CLAIMS.json")
        items, error = self.wording("CLAIMS.json", claim)
        self.assertIsNone(error)
        native, error = public_wording.extract_served_json("SERVED_CLAIMS", native_bytes(dict(claim["profile"], lines=[claim["line"]])))
        self.assertIsNone(error)
        expected = [(cls, ptr.replace("/lines/0/", "/line/", 1) if ptr.startswith("/lines/0/") else "/profile" + ptr, txt)
                    for cls, ptr, txt in native]
        self.assertCountEqual(items, expected)
        self.assertIn(("SERVED", "/line/work", claim["line"]["work"]), items)
        self.assertFalse(any(ptr.startswith("/rules/") for _, ptr, _ in items))
        self.assertEqual(public_wording.classify_file_role((PACK / "WORDS.json").relative_to(ROOT).as_posix()), "SERVED_KINDS")
        self.assertIsNone(public_wording.classify_file_role("kernel/profiles/http-observed/nosniff/RULES.json"))
        for stack in ("expected", "inputs", "fixtures"):
            prefix = "packs/" + stack + "/guard.oppack/"
            self.assertFalse(public_wording.is_fixture_input_path(prefix + "CLAIMS.json"))
            self.assertEqual(public_wording.classify_file_role(prefix + "CLAIMS.json"), "PACK_CLAIMS")
            self.assertTrue(public_wording.is_fixture_input_path(prefix + "cases/positive.json"))

    def test_invalid_pack_subdocuments_are_refused_without_partial_inventory(self):
        for section in ("makers", "answers"):
            kinds = load(PACK / "KINDS.json")
            kinds[section]["kinds"] = {}
            items, err = self.wording("KINDS.json", kinds)
            self.assertEqual(items, [])
            self.assertIn("/" + section, err)
        for section in ("profile", "line"):
            claims = load(PACK / "CLAIMS.json")
            if section == "profile":
                claims[section]["schema"] = "invalid"
            else:
                claims[section]["obligation_id"] = []
            items, err = self.wording("CLAIMS.json", claims)
            self.assertEqual(items, [])
            self.assertIn("/" + section, err)


class ClaimOutput(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.path = self.root / "claims.json"
        self.want = {OBLIGATION: "holds"}
        self.valid = {"obligation_id": OBLIGATION, "word": "holds"}

    def read(self):
        return spec_run.kernel_claim_words(self.root, self.want, "pack-case")

    def test_grade_belongs_to_the_claim(self):
        other = dict(self.valid, obligation_id="ANOTHER")
        for word in ("holds", "disproven", "not_established"):
            self.path.write_bytes(native_bytes({"claims": [other, dict(self.valid, word=word)]}))
            self.assertEqual(self.read(), {OBLIGATION: word})
        self.path.write_bytes(native_bytes({"claims": [other]}))
        self.assertNotEqual(self.read(), self.want)

    def test_ambiguous_grades_and_malformed_output_are_refused(self):
        for content in [native_bytes({"claims": [self.valid, self.valid]}),
                        b'{"claims":[],"claims":[]}', b'{"claims":[{"word":1}]}', b'{}', b'not JSON']:
            with self.subTest(content=content):
                self.path.write_bytes(content)
                with self.assertRaises(spec_run.SetupError):
                    self.read()

    def test_paths_do_not_alias_or_exceed_the_bound(self):
        other = self.root / "different.json"
        other.write_bytes(native_bytes({"claims": [self.valid]}))
        for link in (os.link, os.symlink):
            with self.subTest(link=link):
                link(other, self.path)
                with self.assertRaises(spec_run.SetupError):
                    self.read()
                self.path.unlink()
        with self.path.open("wb") as stream:
            stream.truncate(spec_run.CLAIMS_BOUND + 1)
        with self.assertRaises(spec_run.SetupError):
            self.read()

    def test_row_shape_rejects_unbounded_or_vacuous_expectations(self):
        sample = load(PACK / "cases/positive.json")
        tools = load(ROOT / "ci/spec/TOOLS.json")["tools"]
        for words in ({}, {"": "holds"}, {"A" * 65: "holds"}, {OBLIGATION: []},
                      {str(i): "holds" for i in range(65)}, {OBLIGATION: "maybe"}):
            row = copy.deepcopy(sample)
            row["expect"]["claim_words"] = words
            with self.subTest(words=words), self.assertRaises(spec_run.SetupError):
                spec_run.kernel_row_check(row, tools[row["tool"]], {}, True, ROOT, laid_given=True)
        with self.assertRaises(spec_run.SetupError):
            spec_run.kernel_row_check(sample, tools["kernel"], {}, True, ROOT, laid_given=True)


if __name__ == "__main__":
    unittest.main()
