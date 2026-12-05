"""Pure data checks for discovery, retention, local plant ownership and deterministic migrations."""
import json
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile
import unittest

from ci.tools import holds_premise, public_wording, spec_run
from tools import spec_shard_pack as migrator


def put(path, doc):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc) + "\n", encoding="utf-8")


def row(rid, plant="plant", padding=""):
    return {"id": rid, "plant": plant, "tool": "kernel", "formal": "none yet",
            "fixture": {"kind": "git-tree", "overlay": {"file": padding}}, "fixture_sha256": "1" * 64,
            "expect": {"exit": 0}}


def twins(stack, pack):
    names = [f"oppack/{stack}/{pack}/{k}" for k in ("positive", "negative")]
    return [row(n, n) for n in names]


class SpecShards(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.repo = Path(self.temp.name)
        self.spec = self.repo / "ci" / "spec"
        self.spec.mkdir(parents=True)

    def read(self, path=None):
        path = path or self.spec
        spec_run.refuse_links(path)
        return spec_run.read_ledgers(path, spec_run.groups(path, {"vocab"}))

    def shard(self, stack="go", pack="guard", rows=None):
        dst = self.spec / "shards" / stack / pack
        put(dst / "ROWS.json", twins(stack, pack) if rows is None else rows)
        put(dst / "REPLACED.json", [])
        return dst

    def test_discovery_order_preserves_root_kind_and_excludes_nested_fixtures(self):
        put(self.spec / "g" / "ROWS.json", [row("old")])
        put(self.spec / "g/BASES/k/ci/spec/other/ROWS.json", [row("hidden")])
        put(self.spec / "vocab/ROWS.json", {"another": "contract"})
        self.shard("go", "guard")
        self.shard("django", "guard")
        live, _, _, _, plants = self.read()
        self.assertEqual([r["id"] for _, r in live], ["old"] +
                         [r["id"] for s in ("django", "go") for r in twins(s, "guard")])
        self.assertEqual(len(plants), 4)
        self.assertEqual(live[-1][0], self.spec / "shards/go/guard")

    def test_legacy_fixture_root_and_base_retention_before_and_after_split(self):
        group = "kernel_plant"
        top = self.spec / group
        r = row(group + "/now")
        r["fixture"]["base"] = "fixture"
        old = row(group + "/before")
        put(top / "ROWS.json", [r])
        put(top / "REPLACED.json", [{"row": old, "by": r["id"], "why": "The tool changed."}])
        put(top / "BASES/fixture/a.json", {"a": 1})
        original = self.repo / "before"
        shutil.copytree(self.spec, original)
        self.assertTrue(migrator.migrate(self.repo, group, True)["pending"])
        self.assertGreaterEqual(migrator.migrate(self.repo, group, limit=350)["segments"], 2)
        self.assertFalse(migrator.migrate(self.repo, group, True, limit=350)["pending"])
        for base, head in [(original, self.spec), (self.spec, original)]:
            live, entries, _, replaced, _ = self.read(head)
            self.assertEqual(live, [(head / group, r)])
            self.assertEqual(json.loads((live[0][0] / "BASES/fixture/a.json").read_bytes()), {"a": 1})
            failed = []
            changes = spec_run.compare_base(head, base, set(), live, entries, replaced, failed, lambda *args: None)
            self.assertEqual(changes, [])
            if head == self.spec:
                self.assertEqual(failed, [])
            else:
                # Reading either layout agrees; rolling back a published file no longer passes the add-only gate.
                self.assertTrue(any("a base entry stands where it stood" in why for why in failed))
        setups = []
        self.assertEqual(holds_premise.RowsFiles(str(self.repo), setups).row(r["id"]), (r, None))
        self.assertEqual(setups, [])
        put(top / "ROWS.json", [r])
        errors = []
        self.assertEqual(holds_premise.RowsFiles(str(self.repo), errors).row(r["id"]), (None, None))
        self.assertTrue(errors)

    def test_seat_plan_binds_pack_rows_to_the_same_laid_profile(self):
        source = Path(__file__).resolve().parents[2]
        table = json.loads((source / "ci/spec/TOOLS.json").read_bytes())
        put(self.spec / "TOOLS.json", table)
        cases = twins("http", "check")
        for case in cases:
            case["tool"] = "kernel_oppack"
            case["args"] = ["check", "--profile", "http", "--pinned", "{{laid}}/http",
                            "--out", "{{state}}/claims.json", "--facts-file", "{{tree}}/facts.json"]
            case["expect"] = {"exit": 0, "claim_words": {"OBLIGATION": "holds"}}
        plan = [sys.executable, "-I", "-B", str(source / "ci/tools/holds_premise_kernel.py"), "take", "--plan",
                "--gate", str(self.repo), "--root", str(self.repo), "--spec", str(self.spec),
                "--deferred", str(self.repo / "DEFERRED.json")]
        def run():
            self.shard("http", "check", cases)
            put(self.repo / "DEFERRED.json", {"schema": "assure-core.spec.deferred/v1", "rows": [
                {"id": c["id"], "needs": "kernel", "sha256": spec_run.row_sha(c)} for c in cases]})
            return subprocess.run(plan, capture_output=True, text=True)
        accepted = run()
        self.assertEqual(accepted.returncode, 0, accepted.stdout + accepted.stderr)
        self.assertIn(cases[0]["id"], accepted.stdout)
        cases[0]["args"][4] = "{{laid}}/different"
        refused = run()
        self.assertEqual(refused.returncode, 2, refused.stdout + refused.stderr)
        self.assertIn("its --pinned is not the text", refused.stdout)

    def test_migrated_root_cannot_regrow_past_combined_cap(self):
        group = "kernel_plant"
        root = self.spec / group
        put(root / "ROWS.json", [row("before")])
        with (root / "ROWS.json").open("ab") as out:
            out.write(b" " * spec_run.SHARD_BYTES)
        self.assertEqual(len(self.read()[0]), 1)  # unconverted groups keep their original bound
        migrator.migrate(self.repo, group)
        put(root / "ROWS.json", [row("after")])
        (root / "REPLACED.json").write_bytes(b"[]" + b" " * (spec_run.SHARD_BYTES - 2))
        with self.assertRaisesRegex(spec_run.SetupError, "kernel_plant: spec ledgers exceed"):
            self.read()
        migrator.migrate(self.repo, group)
        self.assertEqual([r["id"] for _, r in self.read()[0]], ["before", "after"])

    def test_new_replacement_must_match_base_row_in_logical_group(self):
        top = self.spec / "kernel_plant"
        a, b = row("old"), row("new")
        put(top / "ROWS.json", [a])
        original = self.repo / "before"
        shutil.copytree(self.spec, original)
        put(top / "ROWS.json", [b])
        put(top / "REPLACED.json", [{"row": a, "by": b["id"], "why": "Changed."}])
        migrator.migrate(self.repo, "kernel_plant")
        live, sup, _, rep, _ = self.read()
        faults = []
        self.assertEqual(spec_run.compare_base(self.spec, original, set(), live, sup, rep, faults,
                                               lambda *args: None), rep)
        self.assertEqual(faults, [])
        (original / "kernel_plant").rename(original / "unrelated")
        spec_run.compare_base(self.spec, original, set(), live, sup, rep, faults, lambda *args: None)
        self.assertTrue(faults)

    def test_strict_global_duplicate_and_historical_alias(self):
        self.shard()
        for a in ("oppack/go/guard/positive", "Else"):
            with self.subTest(a=a):
                put(self.spec / "other/ROWS.json", [row(a)])
                put(self.spec / "else/ROWS.json", [row("target")])
                put(self.spec / "else/REPLACED.json", [{"row": row("else"), "by": "target", "why": "A change."}])
                with self.assertRaises(spec_run.SetupError):
                    self.read()

    def test_physical_leaf_name_never_conflates_two_stacks(self):
        go = self.shard("go")
        self.shard("django")
        put(go / "REPLACED.json", [{"row": row("old"), "by": "oppack/django/guard/positive", "why": "Changed."}])
        with self.assertRaisesRegex(spec_run.SetupError, "another group"):
            self.read()

    def test_caps_apply_to_combined_bytes_including_whitespace(self):
        g = self.shard()
        f = g / "ROWS.json"
        room = spec_run.SHARD_BYTES - (g / "REPLACED.json").stat().st_size
        f.write_bytes(f.read_bytes().ljust(room - 1, b" "))
        self.assertEqual(len(self.read()[0]), 2)
        with f.open("ab") as stream:
            stream.write(b" ")
        with self.assertRaisesRegex(spec_run.SetupError, "exceed"):
            self.read()

    def test_pack_plant_ownership_and_required_live_twins(self):
        g = self.shard()
        live, _, all_rows, _, local = self.read()
        faults = []
        spec_run.coverage(self.spec, None, self.repo, all_rows, faults, lambda *args: None, local)
        self.assertEqual(faults, [])
        put(self.spec / "legacy/ROWS.json", [row("rogue", live[0][1]["plant"])])
        with self.assertRaisesRegex(spec_run.SetupError, "own shard"):
            self.read()
        (self.spec / "legacy/ROWS.json").unlink()
        put(g / "ROWS.json", [live[0][1]])
        with self.assertRaisesRegex(spec_run.SetupError, "missing"):
            self.read()

    def test_refuses_orphan_ledger_and_symlink(self):
        g = self.shard()
        (g / "REPLACED.json").unlink()
        with self.assertRaisesRegex(spec_run.SetupError, "regular ledger"):
            self.read()
        (g / "REPLACED.json").symlink_to(g / "ROWS.json")
        with self.assertRaisesRegex(spec_run.SetupError, "symlink"):
            self.read()

    def test_partition_roundtrip_order_and_budget_over_random_unicode_records(self):
        rng = random.Random(20261126)
        for n in range(1, 35):
            live = [row(f"g/r{i}", padding=rng.choice(["é", "a", "λ"]) * rng.randrange(80)) for i in range(n)]
            entries = [{"row": row(f"g/old{i}"), "by": r["id"], "why": "A change."} for i, r in enumerate(live)]
            records = {"ROWS.json": live, "REPLACED.json": entries}
            seg = list(migrator.partition(records, 750))
            self.assertEqual(list(migrator.partition(records, 750)), seg)
            self.assertTrue(all(sum(map(len, s.values())) < 750 for s in seg))
            for name in records:
                self.assertEqual([r for s in seg for r in json.loads(s[name])], records[name])

    def test_incremental_migration_preserves_observed_sequence(self):
        top = self.spec / "sample"
        for label in ("first", "next"):
            put(top / "ROWS.json", [row(label)])
            put(top / "REPLACED.json", [{"row": row(label + "-old"), "by": label, "why": "Updated."}])
            before = self.read()
            migrator.migrate(self.repo, "sample")
            self.assertEqual(before, self.read())
        self.assertEqual([r["id"] for _, r in before[0]], ["first", "next"])

    def test_segment_writer_rejects_exact_limit_and_repartitions(self):
        data = {"ROWS.json": [row("a"), row("b")]}
        whole, = migrator.partition(data, migrator.LIMIT)
        exact_size = sum(map(len, whole.values()))
        segments = list(migrator.partition(data, exact_size))
        self.assertEqual(len(segments), 2)
        self.assertTrue(all(sum(map(len, segment.values())) < exact_size for segment in segments))
        one = {"ROWS.json": [row("a")]}
        part, = migrator.partition(one, migrator.LIMIT)
        with self.assertRaisesRegex(ValueError, "cannot fit"):
            list(migrator.partition(one, sum(map(len, part.values()))))

    def test_split_replacements_retain_each_file_and_entry_position(self):
        top = self.spec / "sample"
        put(top / "ROWS.json", [row("current")])
        first, second = [{"row": row(rid), "by": "current", "why": "Updated."} for rid in ("one", "two")]
        put(top / "REPLACED.json", [first])
        put(top / "REPLACED-2.json", [second])
        base = self.repo / "base"
        shutil.copytree(self.spec, base)
        with self.assertRaisesRegex(ValueError, "split replacement"):
            migrator.migrate(self.repo, "sample")
        put(top / "REPLACED.json", [second])
        put(top / "REPLACED-2.json", [first])
        live, sup, _, rep, _ = self.read()
        faults = []
        spec_run.compare_base(self.spec, base, set(), live, sup, rep, faults, lambda *args: None)
        self.assertEqual(sum("a base entry stands where it stood" in why for why in faults), 2)

    def test_reordered_root_replacements_cannot_pass_as_migration(self):
        top = self.spec / "sample"
        put(top / "ROWS.json", [row("current")])
        entries = [{"row": row(rid), "by": "current", "why": "Updated."} for rid in ("one", "two")]
        put(top / "REPLACED.json", entries)
        base = self.repo / "base"
        shutil.copytree(self.spec, base)
        put(top / "REPLACED.json", list(reversed(entries)))
        migrator.migrate(self.repo, "sample")
        live, sup, _, rep, _ = self.read()
        faults = []
        spec_run.compare_base(self.spec, base, set(), live, sup, rep, faults, lambda *args: None)
        self.assertEqual(sum("a base entry stands where it stood" in why for why in faults), 2)

    def test_migration_refuses_preexisting_segment_at_exact_limit(self):
        put(self.spec / "sample/ROWS.json", [row("a")])
        migrator.migrate(self.repo, "sample")
        segment = self.spec / "shards/legacy/sample--0001"
        exact_size = sum((segment / name).stat().st_size for name in ("ROWS.json", "REPLACED.json"))
        with self.assertRaisesRegex(ValueError, "bytes"):
            migrator.migrate(self.repo, "sample", check=True, limit=exact_size)

    def test_retry_after_partial_publication_and_idempotence(self):
        g = "kernel_plant"
        live = [row(f"g/{i}", padding="X" * 16) for i in range(9)]
        target = self.spec / g / "ROWS.json"
        put(target, live)
        # The first segment has already been published, while the input has not yet been emptied.
        part = next(migrator.partition({"ROWS.json": live}, 650))
        folder = self.spec / "shards/legacy" / (g + "--0001")
        folder.mkdir(parents=True)
        for name, data in part.items():
            (folder / name).write_bytes(data)
        migrator.migrate(self.repo, g, limit=650)
        old = {p: p.read_bytes() for p in (self.spec / "shards").rglob("*.json")}
        self.assertEqual([r for _, r in self.read()[0]], live)
        migrator.migrate(self.repo, g, limit=650)
        self.assertEqual({p: p.read_bytes() for p in (self.spec / "shards").rglob("*.json")}, old)
        put(target, [row("g/next")])
        migrator.migrate(self.repo, g, limit=650)
        self.assertEqual([r for _, r in self.read()[0]], [*live, row("g/next")])
        self.assertEqual({p: p.read_bytes() for p in old}, old)

    def test_size_and_duplicate_source_fail_without_writes(self):
        target = self.spec / "g/ROWS.json"
        for rows, error in (([row("a", padding="Z"*1500)], "cannot fit"), ([row("a"), row("A")], "duplicate")):
            put(target, rows)
            before = target.read_bytes()
            with self.assertRaisesRegex(ValueError, error):
                migrator.migrate(self.repo, "g", limit=900)
            self.assertEqual(target.read_bytes(), before)
            self.assertFalse((self.spec / "shards").exists())

    def test_wording_gate_checks_shards_without_checking_planted_history(self):
        self.assertTrue(public_wording.is_spec_suite_replaced_path("ci/spec/shards/js/read/REPLACED.json"))
        self.assertFalse(public_wording.is_spec_suite_replaced_path("ci/spec/meta/a/spec/g/REPLACED.json"))
        self.assertFalse(public_wording.is_spec_suite_replaced_path("ci/spec/shards/js/read/BASES/g/REPLACED.json"))
