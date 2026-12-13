"""Both citation schemas are valid. Mixing their fields must stop the repair."""
import json
from pathlib import Path
import unittest

from ci.tools import citation_repin as repin


class CitationFormatTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        rows = Path(__file__).parents[2] / "spec/citation_repin/ROWS.json"
        cls.samples = [r["fixture"]["overlay"]["demo/requirements.citations.json"]
                       for r in json.loads(rows.read_bytes())
                       if r["id"] in {"citation_repin/range-moved", "citation_repin/evidence-moved"}]

    def test_each_schema_requires_its_own_fields(self):
        self.assertEqual(len(self.samples), 2)
        for sample in self.samples:
            doc = json.loads(sample)
            repin.shape(doc, "v1")
            entry = doc["citations"][0]
            ref, = entry["references"] + entry["discharge_evidence"]
            file, = doc["cited_artefacts"]
            fields = [(file, "base"), (ref, "base"), (ref, "url")]
            for obj, key in fields:
                value = obj.pop(key)
                with self.assertRaises(repin.SetupError):
                    repin.shape(doc, "incomplete v1")
                obj[key] = value
            doc["schema"] = "assure-core.requirements-citations/v2"
            saved = [obj.pop(key) for obj, key in fields]
            repin.shape(doc, "v2")
            for (obj, key), value in zip(fields, saved, strict=True):
                obj[key] = value
                with self.assertRaises(repin.SetupError):
                    repin.shape(doc, "mixed v2")
                del obj[key]
            doc["schema"] = "unknown"
            with self.assertRaises(repin.SetupError):
                repin.shape(doc, "unknown")
