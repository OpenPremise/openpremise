"""File pins alone cannot tell whether a premise belongs to the cited claim."""
import hashlib
import json
from pathlib import Path
import unittest
from unittest.mock import patch

from ci.tools import citation_check as gate


class CitationTests(unittest.TestCase):
    def check(self, symbol, report=False):
        rows = json.loads((Path(__file__).parents[2] / "spec/citation/ROWS.json").read_bytes())
        overlay = next(r for r in rows if r["id"] == "citation/ok")["fixture"]["overlay"]
        files = {k: v.encode() for k, v in overlay.items()}
        registry = "premises/PREMISES.json"
        rows = [{"id": n * 64, "alias": "P-" + n, "history": "0" * 64} for n in "12"]
        data = files[registry] = json.dumps({"premises": rows}, indent=2).replace("\n", "\r\n").encode()
        sidecar = "a/requirements.citations.json"
        doc = json.loads(files[sidecar])
        ref = doc["citations"][0]["references"][0]
        ref.update(file=registry, symbol=symbol, line=5, end_line=5, sha256=hashlib.sha256(data).hexdigest(),
                   git_blob=hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest())
        doc["cited_artefacts"][0].update(path=registry, source_sha256=ref["sha256"], git_blob=ref["git_blob"],
                                         lines=data.count(b"\n") + 1)
        files[sidecar] = json.dumps(doc).encode()
        with patch.object(gate, "Head") as head:
            head.return_value.entries = files
            head.return_value.read.side_effect = files.get
            result = gate.check(".", report)
        expected = hashlib.sha256(b'      "alias": "P-1",\r\n').hexdigest()
        self.assertEqual(result["ranges"][0]["head_range_sha256"], expected)
        return result

    def test_active_id_or_alias(self):
        for sym in ("1" * 64, "P-1"):
            self.assertEqual(self.check(sym)["stale_count"], 0)

    def test_historical_or_different_claim(self):
        for sym in ("0" * 64, "2" * 64, "P-2"):
            for report in (False, True):
                with self.subTest(symbol=sym, report=report):
                    result = self.check(sym, report)
                    self.assertEqual(result["count"], int(not report))
                    self.assertEqual([item["reasons"] for item in result["stale"]], [["premise-id"]])
