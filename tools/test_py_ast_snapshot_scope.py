"""Application-root snapshot transport controls; no application code is executed."""
import base64
import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

if __name__ == "__main__":
    # Discovery makes the sibling producer importable, including under isolated Python.
    # It loads just this module and preserves the ordinary script entry point.
    this_file = Path(__file__).resolve()
    suite = unittest.defaultTestLoader.discover(str(this_file.parent), pattern=this_file.name)
    result = unittest.TextTestRunner().run(suite)
    raise SystemExit(0 if result.wasSuccessful() else 1)

import py_ast_snapshot as snap

TOOL = Path(snap.__file__)


class Words:
    def word(self, stage, value):
        return value


def entry(raw):
    return {"bytes": len(raw), "sha256": hashlib.sha256(raw).hexdigest(),
            "content_b64": base64.b64encode(raw).decode("ascii")}


class ScopeTests(unittest.TestCase):
    def setUp(self):
        self.raw = json.dumps({"schema": "assure.identity.declaration/v1", "stack": "python/flask",
                               "app_roots": ["app"]}).encode()
        self.media = b"p" * (snap.MEDIA_FILE_BYTES + 2)
        self.path = "docs/asset.png"
        self.stamp = (1, 2, 3, len(self.media))
        self.scope = (self.raw, ["app"], set(), False)
        self.source = {"bytes": 0, "sha256": hashlib.sha256(b"").hexdigest(), "content_b64": "",
                       "outcome": snap.outcome("syntax_error")}
        self.doc = {"files": {"app/main.py": self.source, "declaration.json": entry(self.raw),
                              self.path: {"outcome": snap.outcome("over_size_cap")}},
                    "files_path_form": [], "walk_left_out": dict.fromkeys(snap.WALK_LEFT_OUT, 0)}
        self.pending = {self.path: (2, self.stamp)}

    def test_wire_count_matches_full_snapshot_and_no_payload_read(self):
        with patch.object(snap, "media_stat", return_value=self.stamp), patch.object(snap.os, "lstat"), \
                patch("builtins.open", side_effect=AssertionError("unexpected payload read")):
            doc = snap.complete_scope(Path("."), self.doc, self.scope, self.pending, 4096)
        full = dict(self.doc, files=dict(self.doc["files"], **{self.path: entry(self.media)}))
        receipt = doc["app_root_scope"]
        self.assertEqual(receipt["whole_snapshot_bytes"], len(snap.dump(full)))
        self.assertEqual(receipt["unread_media_bytes"], {self.path: len(self.media)})
        self.assertEqual(receipt["declaration_sha256"], hashlib.sha256(self.raw).hexdigest())
        self.assertIs(doc["files"]["app/main.py"], self.source)
        self.assertEqual(set(doc["files"][self.path]), {"outcome"})

    def test_protected_paths_and_candidate_families(self):
        for path in ("examples/conf.py", "docs/setup.cfg", "docs/Dockerfile.logo.png", "app/assets/logo.png",
                     "docs/pin.so", "docs/script.svg", "docs/meta.json"):
            self.assertFalse(snap.media_candidate(path, ["app"], set()), path)
        self.assertTrue(snap.media_candidate("docs/asset.png", ["."], set()))
        self.assertFalse(snap.media_candidate("static/asset.png", ["."], set()))
        self.assertFalse(snap.media_candidate("docs/asset.png", ["."], {"docs/asset.png"}))
        self.assertFalse(snap.media_candidate("other/static/asset.png", ["app"], {"other/static"}))

    def test_changed_file_refuses(self):
        with patch.object(snap, "media_stat", return_value=(1, 2, 4, len(self.media))), patch.object(snap.os, "lstat"):
            with self.assertRaises(snap.Refused):
                snap.complete_scope(Path("."), self.doc, self.scope, self.pending, 4096)

    def test_scope_disabled_by_aggregate_cap(self):
        self.assertIsNone(snap.begin_scope(Path("."), None, {"input_bytes": 10}))

    def test_existing_raw_size_cap_stays_distinct(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "app").mkdir()
            (root / "docs").mkdir()
            (root / self.path).write_bytes(self.media)
            (root / "app/oversize").write_bytes(b"x" * (2 * len(self.media)))
            (root / "declaration.json").write_bytes(self.raw)
            doc = snap.snapshot(root, Words(), {"file_bytes": len(self.media) + 1}, directory, snapshot_bound=4096)
            self.assertNotIn("app_root_scope", doc)
            self.assertEqual(doc["files"]["app/oversize"], {"outcome": snap.outcome("over_size_cap")})
            self.assertEqual(doc["files"][self.path], entry(self.media))

    def test_oversize_declaration_payload_stays_unread(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "declaration.json").write_bytes(self.raw)
            with patch.object(Path, "open", side_effect=AssertionError("capped declaration opened")):
                self.assertIsNone(snap.begin_scope(root, None, {"file_bytes": 1}))

    def test_real_bound_and_separate_declaration(self):
        with tempfile.TemporaryDirectory() as directory:
            scratch = Path(directory)
            root = scratch / "input"
            source = root / "app"
            source.mkdir(parents=True)
            (source / "broken.py").write_bytes(b"if :\n")
            (root / "docs").mkdir()
            with (root / self.path).open("wb") as stream:
                stream.truncate(19 * 1024 * 1024)
            declaration = scratch / "launch.json"
            declaration.write_bytes(self.raw)
            def check(doc):
                self.assertLess(len(snap.dump(doc)), snap.SNAPSHOT_BYTES)
                self.assertGreater(doc["app_root_scope"]["whole_snapshot_bytes"], snap.SNAPSHOT_BYTES)
                self.assertEqual(doc["app_root_scope"]["unread_media_bytes"], {self.path: 19 * 1024 * 1024})
                self.assertEqual(doc["files"]["app/broken.py"]["outcome"]["word"], "syntax_error")
                self.assertEqual(doc["files"][self.path], {"outcome": snap.outcome("over_size_cap")})
            check(snap.snapshot(root, snap.Words(snap.VOCAB), {}, str(scratch), declaration))
            out = scratch / "result.json"
            proc = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "--input", str(root),
                                   "--scope-declaration", str(declaration), "--out", str(out)],
                                  capture_output=True, timeout=30)
            if (sys.implementation.name, sys.version_info[:3]) == ("cpython", snap.PINNED):
                self.assertEqual(proc.returncode, 0, proc.stderr)
                check(json.loads(out.read_bytes()))
            else:
                self.assertEqual(proc.returncode, 2, proc.stderr)
                self.assertIn(b"CPython 3.14.8 is pinned", proc.stderr)
                self.assertFalse(out.exists())

    def test_django_root_static_vendor_at_real_wire_limit(self):
        with tempfile.TemporaryDirectory() as directory:
            scratch = Path(directory)
            root = scratch / "input"
            (root / "site/static/vendor").mkdir(parents=True)
            (root / "site/config.py").write_text('LOGO = "logo.png"\n')
            (root / "site/static/vendor/logo.png").write_bytes(self.media)
            (root / "site/static/vendor/config.json").write_bytes(b"{}")
            (root / "site/static/vendor/plugin.js").write_bytes(b"void 0;")
            (root / "site/static/vendor/broken.py").write_bytes(b"if :\n")
            name = "site/static/vendor/illustration.jpg"
            with (root / name).open("wb") as media:
                media.truncate(26 * 1024 * 1024)
            declaration = scratch / "active.json"
            data = {"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["."]}
            declaration.write_text(json.dumps(data))
            doc = snap.snapshot(root, snap.Words(snap.VOCAB), {}, directory, declaration)
            receipt = doc["app_root_scope"]
            self.assertEqual(receipt["unread_media_bytes"], {name: 26 * 1024 * 1024})
            self.assertGreater(receipt["whole_snapshot_bytes"], 25_165_824)
            self.assertLess(len(snap.dump(doc)), 25_165_824)
            self.assertEqual(doc["files"][name], {"outcome": snap.outcome("over_size_cap")})
            self.assertEqual(doc["files"]["site/static/vendor/logo.png"], entry(self.media))
            self.assertEqual(doc["files"]["site/static/vendor/config.json"], entry(b"{}"))
            self.assertEqual(doc["files"]["site/static/vendor/plugin.js"], entry(b"void 0;"))
            self.assertEqual(doc["files"]["site/static/vendor/broken.py"]["outcome"]["word"], "syntax_error")
            self.assertFalse(snap.media_candidate(name, [".", "site"], set(), True))
            self.assertFalse(snap.media_candidate(name, ["."], {"vendor"}, True))
            self.assertFalse(snap.media_candidate(name, ["."], set(), False))

    def test_django_receipt_and_looked_bind_the_marked_declaration(self):
        mark = b"\xef\xbb\xbf"
        raw = json.dumps({"schema": "assure.identity.declaration/v1",
                          "stack": "python/django", "app_roots": ["."]}).encode()
        with tempfile.TemporaryDirectory() as directory:
            scratch = Path(directory)
            root = scratch / "app"
            (root / "static").mkdir(parents=True)
            with (root / "static/illustration.jpg").open("wb") as media:
                media.truncate(26 * 1024 * 1024)
            declaration = scratch / "active.json"
            snapshot = scratch / "snapshot.json"
            records = []
            for i, original in enumerate((raw, mark + raw, mark + mark + raw)):
                declaration.write_bytes(original)
                looked = scratch / f"looked-{i}.json"
                command = [sys.executable, "-I", "-B", str(TOOL.with_name("looked_record.py")),
                           "--repo", str(root), "--declaration", str(declaration), "--out", str(looked)]
                if i < 2:
                    doc = snap.snapshot(root, snap.Words(snap.VOCAB), {}, directory, declaration)
                    self.assertEqual(doc["app_root_scope"]["declaration_sha256"], hashlib.sha256(original).hexdigest())
                    snapshot.write_bytes(snap.dump(doc))
                    command += ["--snapshot", str(snapshot)]
                else:
                    self.assertIsNone(snap.begin_scope(root, declaration, {}))
                proc = subprocess.run(command, capture_output=True, timeout=15)
                self.assertEqual(proc.returncode, 0 if i < 2 else 2, proc.stderr)
                if i < 2:
                    records.append(json.loads(looked.read_bytes()))
                else:
                    self.assertFalse(looked.exists())
            self.assertEqual(records[0], records[1])

    def test_later_python_reference_preserves_media(self):
        with tempfile.TemporaryDirectory() as directory:
            scratch = Path(directory)
            root = scratch / "input"
            (root / "docs").mkdir(parents=True)
            (root / "zapp").mkdir()
            (root / "zapp/config.py").write_bytes(b'ASSET = "docs/asset.png"\n')
            (root / self.path).write_bytes(self.media)
            (root / "docs/unused.woff").write_bytes(b"w" * (2 * len(self.media)))
            (root / "declaration.json").write_bytes(self.raw.replace(b'"app"', b'"zapp"'))
            doc = snap.snapshot(root, snap.Words(snap.VOCAB), {}, str(scratch), snapshot_bound=150_000)
            self.assertEqual(doc["files"]["zapp/config.py"]["outcome"]["word"], "accepted")
            self.assertEqual(doc["files"][self.path], entry(self.media))
            self.assertEqual(set(doc["app_root_scope"]["unread_media_bytes"]), {"docs/unused.woff"})

    def test_python_file_root_and_missing_root(self):
        with tempfile.TemporaryDirectory() as directory:
            scratch = Path(directory)
            root = scratch / "input"
            (root / "assets").mkdir(parents=True)
            (root / "assets/diagram.png").write_bytes(self.media)
            (root / "app.py").write_bytes(b"if :\n")
            declaration = root / "declaration.json"
            declaration.write_bytes(self.raw.replace(b'"app"', b'"app.py"'))
            doc = snap.snapshot(root, snap.Words(snap.VOCAB), {}, directory, snapshot_bound=4096)
            self.assertEqual(doc["app_root_scope"]["app_roots"], ["app.py"])
            self.assertEqual(doc["files"]["app.py"]["outcome"]["word"], "syntax_error")
            declaration.write_bytes(self.raw.replace(b'"app"', b'"missing.py"'))
            missing = snap.snapshot(root, snap.Words(snap.VOCAB), {}, directory, snapshot_bound=4096)
            self.assertNotIn("app_root_scope", missing)
            self.assertEqual(missing["files"]["assets/diagram.png"], entry(self.media))

    def test_customer_flask_declaration(self):
        with tempfile.TemporaryDirectory() as folder:
            repo = Path(folder)
            declaration = repo / "declaration.json"
            app = {"schema": "assure.python-auth.declaration/v1", "language": "python",
                   "idiom": "flask-session-decorator", "app_roots": ["app"]}
            declaration.write_text(json.dumps(app))
            scope = snap.begin_scope(repo, None, {})
            self.assertIsNotNone(scope)
            self.assertFalse(scope[3])
            declaration.write_text(json.dumps(dict(app, stack="python/django")))
            self.assertFalse(snap.begin_scope(repo, None, {})[3])
            declaration.write_text(json.dumps(dict(app, idiom="unknown")))
            self.assertIsNone(snap.begin_scope(repo, None, {}))

    def test_file_walk_and_conflicts(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "app").mkdir()
            (root / "app/marker").write_bytes(b"ordinary")
            (root / "docs").mkdir()
            (root / self.path).write_bytes(self.media)
            (root / "declaration.json").write_bytes(self.raw)
            full = snap.snapshot(root, Words(), {}, directory)
            small = snap.snapshot(root, Words(), {}, directory, snapshot_bound=4096)
            self.assertEqual(set(small["files"]), set(full["files"]))
            self.assertEqual(small["app_root_scope"]["whole_snapshot_bytes"], len(snap.dump(full)))
            self.assertEqual(small["files"][self.path]["outcome"]["word"], "over_size_cap")
            self.assertEqual(snap.snapshot(root, Words(), {}, directory, snapshot_bound=1), full)
            (root / "stale.json").write_bytes(self.raw + b" ")
            mismatch = snap.snapshot(root, Words(), {}, directory, root / "stale.json", 4096)
            self.assertNotIn("app_root_scope", mismatch)
            self.assertEqual(mismatch["files"][self.path], full["files"][self.path])
            (root / "alias").symlink_to(root / "app")
            gapped = snap.snapshot(root, Words(), {}, directory, snapshot_bound=4096)
            self.assertNotIn("app_root_scope", gapped)
            self.assertEqual(gapped["walk_left_out"]["symlinks"], 1)


class PositionTransportTests(unittest.TestCase):
    def setUp(self):
        self.raw = b'{"schema":"assure.identity.declaration/v1","stack":"python/django","app_roots":["app"]}'
        self.scope = (self.raw, ["app"], set(), True)
        self.position = dict(zip(snap.POSITIONS, [1, 0, None, None]))
        self.tree = {"_type": "Module", "body": [
            {"_type": "Expr", "value": {"_type": "Constant", "value": "sample", **self.position},
             **dict(zip(snap.POSITIONS, [1, 0, 1, 6]))},
            {"_type": "Pass", "lineno": 2}, {"_type": "Load"},
        ]}
        self.doc = {"files": {"app/view.py": dict(entry(b"sample"), tree=self.tree),
                              "declaration.json": entry(self.raw)},
                    "files_path_form": [], "walk_left_out": dict.fromkeys(snap.WALK_LEFT_OUT, 0)}

    def restore(self, wire):
        doc = json.loads(wire)
        self.assertEqual(doc.pop("ast_position_encoding"), "four-positions-v1")
        for file in doc["files"].values():
            stack = [file.get("tree")]
            while stack:
                value = stack.pop()
                if isinstance(value, list):
                    stack.extend(value)
                elif isinstance(value, dict):
                    if "@pos" in value:
                        value.update(zip(snap.POSITIONS, value.pop("@pos")))
                    stack.extend(value.values())
        return snap.dump(doc)

    def test_exact_wire_round_trip_and_incomplete_nodes(self):
        # The same keys outside a tree have no encoding meaning.
        self.doc["files"]["app/view.py"]["metadata"] = {"_type": "Expr", **self.position}
        before = snap.dump(self.doc)
        packed = snap.complete_scope(Path("."), self.doc, self.scope, {}, len(before) - 1)
        wire = snap.dump(packed)
        self.assertLess(len(wire), len(before))
        self.assertEqual(wire.count(b'"@pos"'), 2)
        expr, partial, empty = packed["files"]["app/view.py"]["tree"]["body"]
        self.assertEqual(expr["value"]["@pos"], [1, 0, None, None])
        self.assertEqual(partial, {"_type": "Pass", "lineno": 2})
        self.assertEqual(empty, {"_type": "Load"})
        self.assertEqual(self.restore(wire), before)

    def test_preserves_fitting_ordinary_and_refuses_either_exceeded_bound(self):
        before = snap.dump(self.doc)
        for bound in (len(before) + 1, len(before), 1):
            self.assertIsNone(snap.compact_positions(self.doc, self.scope, bound))
            self.assertEqual(snap.dump(self.doc), before)
        with patch.object(snap, "RESTORED_SNAPSHOT_BYTES", len(before) - 1):
            self.assertIsNone(snap.compact_positions(self.doc, self.scope, len(before) - 1))
            self.assertEqual(snap.dump(self.doc), before)
        with patch.object(snap, "RESTORED_SNAPSHOT_BYTES", len(before)):
            self.assertEqual(self.restore(snap.dump(snap.compact_positions(self.doc, self.scope, len(before) - 1))), before)

    def test_requires_valid_django_scope_and_unambiguous_nodes(self):
        before = snap.dump(self.doc)
        for scope in (None, (self.raw, ["app"], set(), False), (self.raw + b" ", ["app"], set(), True),
                      (self.raw, ["absent.py"], set(), True)):
            self.assertIsNone(snap.compact_positions(self.doc, scope, len(before) - 1))
            self.assertEqual(snap.dump(self.doc), before)
        self.tree["body"].append({"_type": "Constant", "@pos": "reserved"})
        before = snap.dump(self.doc)
        self.assertIsNone(snap.compact_positions(self.doc, self.scope, len(before) - 1))
        self.assertEqual(snap.dump(self.doc), before)

    def test_normal_entry_point_and_scoped_media_combination(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "input"
            (root / "app").mkdir(parents=True)
            (root / "app/view.py").write_text("x = 2 + 3\n" * 160, encoding="utf-8")
            declaration = root / "declaration.json"
            declaration.write_bytes(self.raw)
            words = snap.Words(snap.VOCAB)
            ordinary = snap.snapshot(root, words, {}, directory)
            original = snap.dump(ordinary)
            reduced = snap.snapshot(root, words, {}, directory, snapshot_bound=len(original) - 1)
            self.assertNotIn("app_root_scope", reduced)
            self.assertEqual(self.restore(snap.dump(reduced)), original)
            (root / "docs").mkdir()
            media = "docs/unused.png"
            (root / media).write_bytes(b"m" * (2 * snap.MEDIA_FILE_BYTES))
            # Leave enough room for the receipt and full AST, then lower only
            # the wire limit so the identical scoped AST also needs packing.
            media_only = snap.snapshot(root, words, {}, directory, snapshot_bound=len(original) + 1024)
            self.assertNotIn("ast_position_encoding", media_only)
            self.assertEqual(media_only["app_root_scope"]["unread_media_bytes"], {media: 2 * snap.MEDIA_FILE_BYTES})
            limit = len(original) - 1
            both = snap.snapshot(root, words, {}, directory, snapshot_bound=limit)
            self.assertLessEqual(len(snap.dump(both)), limit)
            media_only["app_root_scope"]["snapshot_bytes_limit"] = limit
            self.assertEqual(self.restore(snap.dump(both)), snap.dump(media_only))


    def test_wire_container_depth_includes_position_array_and_document(self):
        def deep_doc(lists):
            tail = {"_type": "Constant", **self.position}
            for _ in range(lists):
                tail = [tail]
            return {"files": {"app/view.py": {"tree": tail}, "app/other.py": {"tree": {"_type": "Pass", **self.position}},
                              "declaration.json": entry(self.raw)}}

        # Root, files, entry, Const and packed array consume five levels.
        allowed = deep_doc(251)
        original = snap.dump(allowed)
        packed = snap.compact_positions(allowed, self.scope, len(original) - 1)
        self.assertEqual(self.restore(snap.dump(packed)), original)
        excessive = deep_doc(252)
        original = snap.dump(excessive)
        self.assertIsNone(snap.compact_positions(excessive, self.scope, len(original) - 1))
        self.assertEqual(snap.dump(excessive), original)
