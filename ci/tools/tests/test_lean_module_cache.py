import hashlib
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile

from ci.tools import lean_cache_anchor as anchor
from ci.tools import lean_check as lc


def digest(data):
    return hashlib.sha256(data).hexdigest()


class ModuleCacheTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.cache = Path(self.temp.name)
        self.file = self.cache / "Module.lean"
        self.file.write_bytes(b"def n := 3\n")
        self.key = lc.cache_key(["pinned compiler", "lakefile"], self.file, self.cache, [])
        self.binary = self.cache / (self.key + ".olean")
        self.binary.write_bytes(b"fixture compilation")
        self.certificate = self.cache / (self.key + ".json")
        self.record = {"file": "Module.lean", "key": self.key, "olean_sha256": digest(self.binary.read_bytes()),
                       "axioms": {"three": []}, "statements": {"three": "statement digest"},
                       "statement_constants": {"three": []}}
        self.certificate.write_bytes(json.dumps(self.record).encode())
        self.index = {self.key: digest(self.certificate.read_bytes())}

    def load(self, trusted=True):
        with patch.object(lc, "entry_trusted", return_value=trusted):
            return lc.load_module(self.cache, self.index, self.key, "Module.lean", self.cache, "main",
                                  [self.file], {}, None, None, set(lc.ALLOWED_AXIOMS))

    def test_verified_anchor_and_provenance_required(self):
        self.assertIsNotNone(self.load())
        self.assertIsNone(self.load(trusted=False))
        self.index.clear()
        self.assertIsNone(self.load())

    def test_incomplete_statement_index_refused_even_when_the_digest_matches(self):
        for constants in (None, {}, {"other": []}):
            with self.subTest(constants=constants):
                record = dict(self.record)
                if constants is None:
                    del record["statement_constants"]
                else:
                    record["statement_constants"] = constants
                raw = json.dumps(record).encode()
                self.certificate.write_bytes(raw)
                self.index[self.key] = digest(raw)
                self.assertIsNone(self.load())

    def test_single_byte_olean_edit_refused(self):
        raw = self.binary.read_bytes()
        self.binary.write_bytes(raw[:-1] + bytes([raw[-1] ^ 1]))
        self.assertIsNone(self.load())

    def test_certificate_whitespace_edit_refused(self):
        self.certificate.write_bytes(self.certificate.read_bytes() + b" ")
        self.assertIsNone(self.load())

    def test_coupled_binary_and_certificate_rewrite_refused(self):
        self.binary.write_bytes(b"changed")
        self.record["olean_sha256"] = digest(self.binary.read_bytes())
        self.certificate.write_bytes(json.dumps(self.record).encode())
        self.assertIsNone(self.load())

    def test_import_changes_transitive_key(self):
        dep = self.cache / "Imported.lean"
        dep.write_bytes(b"def n := 3\n")
        before = lc.cache_key(["pin", "lake"], self.file, self.cache, [dep])
        dep.write_bytes(b"def n := 4\n")
        self.assertNotEqual(before, lc.cache_key(["pin", "lake"], self.file, self.cache, [dep]))
        self.assertNotEqual(before, lc.cache_key(["new pin", "lake"], self.file, self.cache, [dep]))


class AnchorTests(unittest.TestCase):
    def setUp(self):
        self.repo = "test/repo"
        self.run = {"id": 23, "path": ".github/workflows/lean.yml", "event": "push", "head_branch": "main",
                    "conclusion": "success", "status": "completed", "repository": {"full_name": self.repo},
                    "head_repository": {"full_name": self.repo}}
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w") as archive:
            archive.writestr("module-index.json", "{}")
        self.zip = buf.getvalue()
        self.artifact = {"name": "lean-module-index", "expired": False, "size_in_bytes": len(self.zip), "id": 41,
                         "digest": "sha256:" + digest(self.zip)}

    def read(self, url):
        if "/workflows/lean.yml/runs?" in url:
            return json.dumps({"workflow_runs": [self.run]}).encode()
        if "/runs/23/artifacts?" in url:
            return json.dumps({"artifacts": [self.artifact]}).encode()
        self.assertTrue(url.endswith("/artifacts/41/zip"))
        return self.zip

    def test_main_push_artifact(self):
        self.assertEqual(anchor.index_from_main(self.repo, self.read), b"{}")

    def test_archive_digest_mismatch(self):
        self.zip += b" "
        with self.assertRaises(ValueError):
            anchor.index_from_main(self.repo, self.read)

    def test_wrong_issuer_ref_event_or_workflow_refused(self):
        for field, value in [("head_branch", "feature"), ("event", "pull_request"), ("status", "in_progress"),
                             ("conclusion", "failure"), ("head_repository", {"full_name": "other/repo"}),
                             ("path", ".github/workflows/other.yml")]:
            with self.subTest(field=field), patch.dict(self.run, {field: value}):
                self.assertIsNone(anchor.index_from_main(self.repo, self.read))


if __name__ == "__main__":
    unittest.main()
