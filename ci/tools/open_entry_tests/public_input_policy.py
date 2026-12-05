"""Local public input policy and whole-publication checks."""
from pathlib import Path
import os
import sys
import tempfile
import unittest

from . import publication
permitted = publication.permitted_name


class PublicInputs(unittest.TestCase):
    def test_public_login_source_is_eligible(self):
        self.assertTrue(permitted("src/auth/login.py"))
        self.assertFalse(permitted("src/auth/login.py", ["src/*/login.py"]))
        for name in (".env", ".env.local", "temp/service.pem", "keys/service.key", "temp/id_rsa",
                     "pkg/secrets.json", os.pardir, "/outside", ".git/config"):
            with self.subTest(name=name):
                self.assertFalse(permitted(name))

    def test_excluded_directories_are_pruned_from_committed_inputs(self):
        with tempfile.TemporaryDirectory() as tmp:
            store = self.store(tmp)
            commit = store.commit(None, {"pages/first.md": b"public", "pages/extra/second": b"text"}, "Input tree")
            store.exclude = ["pages/extra"]
            self.assertEqual(store.names(commit, "pages"), ["pages/first.md"])
            with self.assertRaisesRegex(ValueError, "protected projection input"):
                store.file(commit, "pages/extra/second")

    def store(self, root):
        store = publication.Objects(root, publication.child_environment())
        store.git("init", "--bare", "-q", "--template=", "--initial-branch=main")
        return store

    def test_all_public_files_and_names_exclude_caller_private_terms(self):
        inspect = publication.public_terms_report
        private_terms = b"local-team-marker\ninternal/sample\n"
        with tempfile.TemporaryDirectory() as root:
            store = self.store(root)
            commit = store.commit(None, {"pages/readme.md": b"public", "more/copy": b"public"}, "Public files")
            report = inspect(store, commit, private_terms)
            self.assertEqual(report["files"], 2)
            self.assertEqual(report["unique_blobs"], 1)
            self.assertEqual(report["terms"], 2)
            self.assertEqual(report["hits"], 0)
            self.assertEqual(report["tree"], store.git("rev-parse", commit + "^{tree}").decode().strip())
            for name, content in [("local-team-marker/file", b"public"), ("deep/extra.bin", b"\x00Internal/Sample")]:
                changed = store.commit(commit, {name: content}, "Additional file")
                with self.assertRaisesRegex(ValueError, "private term in a published"):
                    inspect(store, changed, private_terms)


if __name__ == "__main__":
    unittest.main()
