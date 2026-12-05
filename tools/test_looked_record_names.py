"""A regular APFS file with the undecodable directory entry supplied by POSIX."""
import os
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

import looked_record


class RawDirectoryEntryTest(unittest.TestCase):
    def test_undecodable_wildcard(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            regular = root / "regular"
            regular.write_bytes(b"FROM scratch")
            for raw in (b"Dockerfile.\xff", b"Dockerfile\xff", b"\xff.Dockerfile"):
                with self.subTest(raw=raw):
                    entry = SimpleNamespace(name=os.fsdecode(raw), path=str(regular))
                    with patch.object(os, "scandir", return_value=[entry]):
                        states = looked_record.inspect_containers(root, None)
                    self.assertEqual(states, {"Dockerfile": "absent", "Dockerfile.*": "not_looked_for",
                                              "Containerfile": "absent"})
