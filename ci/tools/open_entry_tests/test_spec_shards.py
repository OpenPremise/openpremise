"""Compatibility and integrity checks for immutable expectation leaves."""
import copy
import hashlib
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from ci.tools import open_entry_decider, open_entry_views, spec_shards as api

ROOT = Path(__file__).resolve().parents[3]
Error = api.ShardError
canonical = api.canonical_bytes
SUBJECT = "7f57ef642d369649115c01edacb8667f68012a3dcf0b9d54c2287a964ac101ea"


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def leaf(unit, role):
    models = [[True, True, False, True]] if role == "positive" else [[True, True, True, True], [True, True, False, False]]
    input_text = canonical({"models": models, "subject": SUBJECT}).decode("utf-8")
    tree = f"tree 100644 {digest(input_text.encode())} witness.json\n".encode()
    row = {"id": f"open_entry/{unit}-{role}", "plant": "open_entry_decider.py#route-access-twins",
           "tool": "open_entry_witness", "formal": "none yet", "fixture_sha256": digest(tree),
           "fixture": {"kind": "git-tree", "overlay": {"witness.json": input_text}},
           "expect": {"exit": 0 if role == "positive" else 1}}
    return {"schema": api.SCHEMA, "unit": unit, "group": "open_entry", "subject": SUBJECT, "role": role, "row": row}


class Shards(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.spec = self.root / "ci" / "spec"
        self.group = self.spec / "open_entry"
        self.group.mkdir(parents=True)
        (self.group / "ROWS.json").write_bytes(b"[]\n")

    def write(self, item):
        blob = canonical(item)
        path = self.spec / "shards" / item["unit"] / (digest(blob) + ".json")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(blob)
        return path

    def view(self, rows=(), sup=(), rep=()):
        return api.compatibility("open_entry", rows, sup, rep, api.load_shards(self.spec))

    def test_additions_commute_and_preserve_existing_order(self):
        base = [{"id": "open_entry/z"}, {"id": "open_entry/a"}]
        leaves = [leaf(u, r) for u in ("first", "second") for r in ("positive", "contradiction")]
        for item in reversed(leaves):
            self.write(item)
        result = self.view(base)
        self.assertEqual(result[:2], base)
        self.assertEqual([r["id"] for r in result[2:]], sorted(s["row"]["id"] for s in leaves))
        self.assertEqual(result, api.compatibility("open_entry", base, [], [], leaves))
        api.export(self.spec, "open_entry", self.root / "export")
        self.assertEqual(json.loads((self.root / "export/ROWS.json").read_bytes()), result[2:])
        self.assertEqual((self.group / "ROWS.json").read_bytes(), b"[]\n")

    def test_all_legacy_names_are_reserved(self):
        pos = leaf("route-access", "positive")
        self.write(pos)
        self.write(leaf("route-access", "contradiction"))
        old = {"id": pos["row"]["id"].upper()}
        for rows, sup, rep in (([old], [], []), ([], [{"row": old}], []), ([], [], [{"row": old}])):
            with self.assertRaisesRegex(Error, "existing_expectation_id"):
                self.view(rows, sup, rep)

    def test_missing_and_vacuous_twins(self):
        pos = leaf("scope", "positive")
        neg = leaf("scope", "contradiction")
        self.write(pos)
        with self.assertRaisesRegex(Error, "missing_witness_twin"):
            self.view()
        for field in ("fixture", "expect", "fixture_sha256"):
            changed = copy.deepcopy(neg)
            changed["row"][field] = pos["row"][field]
            with self.assertRaisesRegex(Error, "indistinguishable_witness_twins"):
                api.compatibility("open_entry", [], [], [], [pos, changed])

    def test_hash_canonical_bytes_and_symlinks(self):
        path = self.write(leaf("scope", "positive"))
        raw = path.read_bytes()
        rel = path.relative_to(self.root).as_posix()
        self.assertEqual(api.parse_shard(rel, raw), leaf("scope", "positive"))
        with self.assertRaisesRegex(Error, "shard_digest"):
            api.parse_shard(rel, raw + b" ")
        for malformed, code in ((b'{"unit":1,"unit":2}\n', "duplicate_json_key"),
                                (json.dumps(json.loads(raw), indent=2).encode(), "noncanonical_shard")):
            bad = "/".join(rel.split("/")[:-1] + [digest(malformed) + ".json"])
            with self.assertRaisesRegex(Error, code):
                api.parse_shard(bad, malformed)
        path.unlink()
        path.symlink_to(self.group / "ROWS.json")
        with self.assertRaisesRegex(Error, "nonregular_shard"):
            api.load_shards(self.spec)

    def test_public_data_projects_without_candidate_code(self):
        for name in (open_entry_views.SLOT, open_entry_views.SOURCE):
            target = self.root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes((ROOT / name).read_bytes())
        for name, data in open_entry_decider.public_files().items():
            target = self.root / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
        (self.spec / "spec_shards.py").write_text("raise RuntimeError('candidate module was loaded')")
        source = list((self.root / "contributed").rglob("*"))
        result = self.view()
        self.assertEqual({row["id"] for row in result},
                         {"open_entry/route-access-positive", "open_entry/route-access-contradiction"})
        self.assertEqual(sorted(source), sorted((self.root / "contributed").rglob("*")))
        self.assertFalse((self.spec / "shards").exists())
        # The base-owned portable pack exporter consumes exactly those same two virtual leaves.
        manifest = self.root / "out" / "manifest.oppack"
        api.write_pack(self.spec, "route-access", manifest)
        self.assertEqual(len(json.loads(manifest.read_bytes())["shards"]), 2)

    def test_legacy_flask_slice_retains_row_and_replacement(self):
        history, = (ROOT / "ci/spec/shards/flask-signin-compat").glob("*.json")
        blob = history.read_bytes()
        item = api.parse_shard(history.relative_to(ROOT).as_posix(), blob)
        entry = item["entry"]
        old = json.loads(subprocess.check_output(["git", "-C", str(ROOT), "show",
            "a34fafec8c1324dd94797e8e11b1e0d1d06bdce4:ci/spec/kernel_pysyn/REPLACED.json"]))
        match, = [e for e in old if e["row"]["id"] == entry["row"]["id"]]
        self.assertEqual(canonical(entry), canonical(match))
        group = self.spec / "kernel_pysyn"
        group.mkdir()
        (group / "ROWS.json").write_bytes(b"[ ]\n")
        historical = (json.dumps([match], indent=3) + "\n").encode()
        (group / "REPLACED.json").write_bytes(historical)
        self.write(item)
        api.export(self.spec, "kernel_pysyn", self.root / "whole")
        self.assertEqual((self.root / "whole/ROWS.json").read_bytes(), b"[ ]\n")
        self.assertEqual((self.root / "whole/REPLACED.json").read_bytes(), historical)
        api.export(self.spec, "kernel_pysyn", self.root / "slice", "flask-signin-compat")
        self.assertEqual(json.loads((self.root / "slice/REPLACED.json").read_bytes()), [match])
        changed = copy.deepcopy(match)
        changed["row"]["expect"] = {"exit": 2}
        with self.assertRaisesRegex(Error, "baseline_history_mismatch"):
            api.compatibility("kernel_pysyn", [], [], [changed], [item])

    def test_portable_pack_namespaces_bind_all_and_compose_in_either_order(self):
        manifests = []
        for unit in ("first", "second"):
            for role in ("positive", "contradiction"):
                self.write(leaf(unit, role))
            manifest = self.root / unit / "manifest.oppack"
            api.write_pack(self.spec, unit, manifest)
            manifests.append(manifest)
        for out, order in (("forward", manifests), ("backward", reversed(manifests))):
            api.export(self.spec, "open_entry", self.root / out, packs=list(order))
        forward = (self.root / "forward/ROWS.json").read_bytes()
        self.assertEqual(len(json.loads(forward)), 4)
        self.assertEqual(forward, (self.root / "backward/ROWS.json").read_bytes())
        shards = api.load_shards(self.spec)
        raw = manifests[0].read_bytes()
        with self.assertRaisesRegex(Error, "duplicate_pack_unit"):
            api.select_packs(shards, [raw, raw])
        original = json.loads(raw)
        for wrong in (original["shards"][:-1], original["shards"] + ["0" * 64],
                      list(reversed(original["shards"])), ["0" * 64, "1" * 64]):
            with self.assertRaisesRegex(Error, "pack_content_mismatch"):
                api.select_packs(shards, [canonical(dict(original, shards=wrong))])

    def test_interpreter_reads_finite_access_for_qualified_subjects(self):
        for value in (SUBJECT, "b" * 64):
            self.assertTrue(api.witness_result({"models": [[True, True, False, True]], "subject": value}))
        for bad in (["b" * 64], "b" * 63, "B" * 64):
            with self.assertRaisesRegex(Error, "unknown_witness_subject"):
                api.witness_result({"models": [[True, True, False, True]], "subject": bad})

    def test_standing_witness_view_runs_both_contradictions(self):
        rows = json.loads((ROOT / "ci/spec/open_entry/ROWS.json").read_bytes())
        table = json.loads((ROOT / "ci/spec/TOOLS.json").read_bytes())
        for row in rows:
            view = table["tools"][row["tool"]]
            raw = row["fixture"]["overlay"]["witness.json"].encode()
            path = self.root / "witness.json"
            path.write_bytes(raw)
            self.assertEqual(digest(f"tree 100644 {digest(raw)} witness.json\n".encode()), row["fixture_sha256"])
            args = [arg.replace("{{tree}}", str(self.root)) for arg in view["args"]]
            rc = subprocess.run([sys.executable, "-I", "-B", str(ROOT / view["script"]), *args],
                                capture_output=True).returncode
            self.assertEqual(rc, row["expect"]["exit"])


if __name__ == "__main__":
    unittest.main()
