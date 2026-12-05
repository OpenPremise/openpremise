import hashlib
import io
import json
from os.path import relpath
from pathlib import Path
import stat
import tempfile
import unittest
import zipfile

from ci.tools import lake_module_cache as cache


class LakeCacheTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.mod = "grammar/Layout"
        self.index = {self.mod: "a" * 64}

    def bundle(self, extra=None, missing=None):
        file = io.BytesIO()
        with zipfile.ZipFile(file, "w") as arc:
            arc.writestr("index.json", json.dumps(self.index))
            for rel in cache.facets(self.mod):
                if rel != missing:
                    arc.writestr(rel, b"facet")
            if extra is not None:
                arc.writestr(extra, b"unexpected")
        return file, "sha256:" + hashlib.sha256(file.getvalue()).hexdigest()

    def test_valid_and_changed_sources(self):
        f, sha = self.bundle()
        self.assertEqual(cache.restore(self.root, {self.mod: "b" * 64}, f, sha), 0)
        self.assertFalse((self.root / ".lake").exists())
        self.assertEqual(cache.restore(self.root, self.index, f, sha), 1)
        self.assertEqual((self.root / ".lake/build/lib/lean/grammar/Layout.olean").read_bytes(), b"facet")

    def test_corrupt_bytes_leave_no_partial_install(self):
        f, sha = self.bundle()
        v = bytearray(f.getvalue())
        v[len(v) // 2] ^= 1
        with self.assertRaisesRegex(ValueError, "service digest"):
            cache.restore(self.root, self.index, io.BytesIO(v), sha)
        self.assertFalse((self.root / ".lake").exists())

    def test_missing_facet_is_refused(self):
        f, sha = self.bundle(missing="lib/lean/grammar/Layout.olean")
        with self.assertRaisesRegex(ValueError, "incomplete"):
            cache.restore(self.root, self.index, f, sha)
        self.assertFalse((self.root / ".lake").exists())

    def test_unsafe_archive_entries_refused(self):
        link = zipfile.ZipInfo("link")
        link.create_system = 3
        link.external_attr = (stat.S_IFLNK | 0o777) << 16
        outside = relpath(self.root.parent / "outside", self.root)
        for member in ("unexpected.bin", outside, link):
            with self.subTest(member=member):
                f, sha = self.bundle(extra=member)
                with self.assertRaises(ValueError):
                    cache.restore(self.root, self.index, f, sha)
                self.assertFalse((self.root / ".lake").exists())


if __name__ == "__main__":
    unittest.main()
