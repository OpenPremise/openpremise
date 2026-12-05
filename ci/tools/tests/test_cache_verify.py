import hashlib
import io
import json
import tarfile
import tempfile
import unittest
from pathlib import Path

from ci.tools import cache_verify as cache

tool = Path(cache.__file__).resolve()


class PinnedSources(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.base = Path(scratch.name)
        self.store = self.base / "store"
        self.store.mkdir()
        self.out = self.base / "result"
        self.pin = self.base / "pin"

    def put(self, data):
        digest = hashlib.sha256(data).hexdigest()
        src = self.store / digest
        src.write_bytes(data)
        src.chmod(0o444)
        return src

    def lean(self, src):
        self.pin.write_text(json.dumps({"sha256": src.name}))
        cache.prepare("lean", self.pin, self.store, self.out)

    def test_verified_toolchain(self):
        self.lean(self.put(b"pinned archive"))
        self.assertEqual(self.out.read_bytes(), b"pinned archive")

    def test_changed_byte_no_output(self):
        src = self.put(b"original")
        digest = src.name
        src.chmod(0o644)
        src.write_bytes(b"Original")
        src.chmod(0o444)
        with self.assertRaisesRegex(ValueError, "differs"):
            self.lean(self.store / digest)
        self.assertFalse(self.out.exists())

    def test_writable_or_link_or_missing_is_miss(self):
        src = self.put(b"pinned archive")
        src.chmod(0o644)
        with self.assertRaises(ValueError):
            self.lean(src)
        moved = self.base / "moved"
        src.rename(moved)
        moved.chmod(0o444)
        src.symlink_to(moved)
        with self.assertRaises(OSError):
            self.lean(src)
        src.unlink()
        with self.assertRaises(FileNotFoundError):
            self.lean(src)
        self.assertFalse(self.out.exists())

    def crate(self, member="one-1.0/src/lib.rs"):
        buf = io.BytesIO()
        with tarfile.open(fileobj=buf, mode="w:gz") as ar:
            record = tarfile.TarInfo(member)
            record.size = 2
            ar.addfile(record, io.BytesIO(b"ok"))
        return self.put(buf.getvalue())

    def cargo_pin(self, digest):
        self.pin.write_text(
            'version = 4\n[[package]]\nname = "one"\nversion = "1.0"\n'
            'source = "registry+https://github.com/rust-lang/crates.io-index"\n'
            f'checksum = "{digest}"\n')

    def test_verified_source_and_checksums(self):
        src = self.crate()
        self.cargo_pin(src.name)
        cache.prepare("cargo", self.pin, self.store, self.out)
        root = self.out / "one-1.0"
        self.assertEqual((root / "src/lib.rs").read_bytes(), b"ok")
        self.assertEqual(json.loads((root / ".cargo-checksum.json").read_bytes()),
                         {"files": {"src/lib.rs": hashlib.sha256(b"ok").hexdigest()}, "package": src.name})

    def test_second_crate_missing_publishes_nothing(self):
        self.cargo_pin(self.crate().name)
        with self.pin.open("a") as f:
            f.write('[[package]]\nname = "two"\nversion = "2"\n'
                    'source = "registry+https://github.com/rust-lang/crates.io-index"\n'
                    f'checksum = "{"f"*64}"\n')
        with self.assertRaises(FileNotFoundError):
            cache.prepare("cargo", self.pin, self.store, self.out)
        self.assertFalse(self.out.exists())

    def test_corrupt_crate(self):
        src = self.crate()
        self.cargo_pin(src.name)
        src.chmod(0o644)
        with src.open("ab") as f:
            f.write(b"x")
        src.chmod(0o444)
        with self.assertRaisesRegex(ValueError, "differs"):
            cache.prepare("cargo", self.pin, self.store, self.out)
        self.assertFalse(self.out.exists())

    def test_crate_paths_stay_in_package(self):
        self.cargo_pin(self.crate("one-1.0/../elsewhere").name)
        with self.assertRaises(ValueError):
            cache.prepare("cargo", self.pin, self.store, self.out)
        self.assertFalse(self.out.exists())

    def test_pinned_kernel_needs_no_registry(self):
        self.pin.write_text('version = 4\n[[package]]\nname = "kernel"\nversion = "1"\n')
        cache.prepare("cargo", self.pin, self.store, self.out)
        self.assertEqual(list(self.out.iterdir()), [])


class WorkflowPins(unittest.TestCase):
    def test_build_cache_verifier_and_manifest_pins_match(self):
        root = tool.parents[2]
        workflow = (root / ".github/workflows/build.yml").read_text()
        for path, label, uses in [(tool, "VERIFY_SHA256", 2),
                                  (root / "Cargo.lock", "PIN_SHA256", 1),
                                  (root / "ci/lean/TOOLCHAIN.json", "PIN_SHA256", 1)]:
            digest = hashlib.sha256(path.read_bytes()).hexdigest()
            with self.subTest(path=path.name):
                self.assertEqual(workflow.count(f"{label}: {digest}\n"), uses)
