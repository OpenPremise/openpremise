"""Comparator-only regression tests. Constructed data here never supplies a maker footing."""
import copy
import hashlib
import unittest
import tempfile
from pathlib import Path

if __name__ == "__main__":
    test_file = Path(__file__).resolve()
    unittest.defaultTestLoader.discover(str(test_file.parent), pattern=test_file.name)
    unittest.main(module=test_file.stem)

import verify

here = Path(__file__).resolve().parent


def test_document(case):
    records = []
    ids = {}
    for at, values in case["routes"].items():
        fid = "flask.route:" + hashlib.sha256(verify.canonical([at]).encode()).hexdigest()
        ids[at] = fid
        records.append({"id":fid, "kind":"flask.route", "status":"known", "values":dict(values)})
    for i, (at, field, construct) in enumerate(case["route_gaps"]):
        records.append({"id":f"syn.gap:fact:{i}", "kind":"syn.gap", "status":"known",
                        "values":{"withholds_kind":"flask.route", "extent":"fact", "withholds_fact":ids[at],
                                  "withholds_field":field, "construct":construct}})
    for key, kind in verify.RELATIONS.items():
        for i, values in enumerate(case[key]):
            records.append({"id":f"{kind}:{i}", "kind":kind, "status":"known", "values":dict(values)})
    return records


class ComparisonTest(unittest.TestCase):
    def test_docs_cover_current_rule_and_exact_sources(self):
        for name in verify.EXPECTED:
            case, _, _ = verify.inputs(here / name)
            verify.checked_fields(verify.load(verify.ROOT / "kernel/profiles/python/flask/identity/RULES.json"), case)
            verify.compare(case, test_document(case))

    def test_joined_vocabulary_preserves_every_identity_member(self):
        row = verify.premise()
        with tempfile.TemporaryDirectory() as directory:
            pin = Path(directory) / "pin"
            verify.run([verify.sys.executable, "-I", "-B", verify.ROOT / "tools/profile_folder.py",
                        "lay", "--repo", verify.ROOT, "--profile", "python/flask", "--served", "yes", "--out", pin])
            self.assertEqual(verify.check_identity_vocabulary(pin, row), row["artefact"]["sha"])
            vocab_path = pin / "KINDS.maker.json"
            original = verify.load(vocab_path)
            for member in ("kinds", "gap_constructs"):
                with self.subTest(member=member):
                    vocab = copy.deepcopy(original)
                    source = verify.load(verify.ROOT / row["artefact"]["path"])
                    identity = source[member][0]["id"]
                    item = next(x for x in vocab[member] if x["id"] == identity)
                    item["lean"] = "changedForTest"
                    verify.write(vocab_path, vocab)
                    manifest = verify.load(pin / "MANIFEST.json")
                    entry = next(x for x in manifest["vocabulary"] if x["file"] == vocab_path.name)
                    entry["sha256"] = verify.sha(vocab_path)
                    verify.write(pin / "MANIFEST.json", manifest)
                    with self.assertRaisesRegex(ValueError, "joined .* differs"):
                        verify.check_identity_vocabulary(pin, row)

    def test_rejects_disagreements(self):
        case = verify.load(here / "dead-refusal.json")
        base = test_document(case)
        mutations = []
        missing = list(base)
        missing.pop(0)
        mutations.append(missing)
        duplicate = copy.deepcopy(base)
        duplicate.append(duplicate[0])
        mutations.append(duplicate)
        extra = copy.deepcopy(base)
        alternate = copy.deepcopy(extra[0])
        alternate["values"]["at"] = "POST /account"
        alternate["id"] = "new-fact"
        extra.append(alternate)
        mutations.append(extra)
        wrong = copy.deepcopy(base)
        wrong[0]["values"]["decorator_guard"] = True
        mutations.append(wrong)
        wrong_type = copy.deepcopy(base)
        wrong_type[0]["values"]["session_interface_stored"] = 0
        mutations.append(wrong_type)
        wrong_gap = copy.deepcopy(base)
        next(row for row in wrong_gap if row["kind"] == "syn.gap")["values"]["withholds_field"] = "in_scope"
        mutations.append(wrong_gap)
        missing_gap = [row for row in base if row["kind"] != "syn.gap"]
        mutations.append(missing_gap)
        for i, candidate in enumerate(mutations):
            with self.subTest(mutation=i), self.assertRaises((ValueError, KeyError)):
                verify.compare(case, candidate)
