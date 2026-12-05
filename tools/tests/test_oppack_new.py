"""Offline CLI checks against published native profile inputs."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from ci.tools import public_wording
from tools import oppack_new


ROOT = Path(__file__).resolve().parents[2]
STACK = "http-observed"
REF = Path("packs/http-observed/nosniff.oppack")


class NewPackTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.scratch = Path(tmp.name).resolve()
        self.repo = self.scratch / "repo"
        native = Path("kernel/profiles") / STACK
        for folder in (native, REF):
            shutil.copytree(ROOT / folder, self.repo / folder)
        for rel in ("kernel/src/trunk/BUILT-MAKERS.json", "kernel/cases/http-observed-entry/BUILT-MAKERS.json"):
            target = self.repo / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / rel, target)

    def invoke(self, *args, repo=None):
        return subprocess.run([sys.executable, "-I", "-B", ROOT / "tools/oppack_new.py",
                               "--repo", repo or self.repo, "--profile", STACK, *args],
                              text=True, capture_output=True)

    def test_inventory_uses_profile_declarations_and_actual_built_makers(self):
        result = self.invoke("--list")
        self.assertEqual(result.returncode, 0, result.stderr)
        inventory = json.loads(result.stdout)
        self.assertEqual(inventory["ho.nosniff_entry"], {"module": "ho/nosniff_entry.rs"})
        self.assertEqual(list(inventory), sorted(inventory))
        self.assertTrue(all(k.startswith("ho.") for k in inventory))
        master = self.repo / "kernel/src/trunk/BUILT-MAKERS.json"
        table = json.loads(master.read_bytes())
        for row in table["lines"]:
            if row["kind"] == "ho.nosniff_entry":
                row.update(state="not_built")
                row.pop("maker")
        master.write_text(json.dumps(table))
        self.assertNotIn("ho.nosniff_entry", json.loads(self.invoke("--list").stdout))
        native = self.repo / "kernel/profiles/http-observed/nosniff/KINDS.maker.json"
        with native.open("ab") as stream:
            stream.write(b" ")
        self.assertIn("differ", self.invoke("--list").stderr)

    def test_create_seven_files_and_fail_closed_until_predicate_and_twins_exist(self):
        flags = ("--id", "HTTP-EXAMPLE", "--slug", "example")
        result = self.invoke(*flags)
        dest = self.repo / "packs/http-observed/example.oppack"
        self.assertTrue(dest.is_dir(), result.stderr)
        files = {p.relative_to(dest).as_posix(): p.read_bytes() for p in dest.rglob("*") if p.is_file()}
        self.assertEqual(set(files), {"OPPACK.json", "KINDS.json", "CLAIMS.json", "WORDS.json", "Proof.lean",
                                      "cases/negative.json", "cases/positive.json"})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Created packs/", result.stdout)
        self.assertIn("def rules : List EachRule", files["Proof.lean"].decode())
        self.assertEqual(json.loads(files["CLAIMS.json"])["rules"], [])
        # the pack's words carry the served vocabulary and no sibling's stamps: its term prints them
        words, served = json.loads(files["WORDS.json"]), json.loads((self.repo / "kernel/profiles/http-observed/WORDS.json").read_bytes())
        self.assertEqual(words["answer_kinds"], [])
        self.assertEqual({k: v for k, v in words.items() if k != "answer_kinds"},
                         {k: v for k, v in served.items() if k != "answer_kinds"})
        self.assertNotIn("def answerStamps : List (String × List (String × List String)) :=\n  [\n", files["Proof.lean"].decode())
        self.assertEqual(json.loads(files["OPPACK.json"])["inputs"], [])
        first, second = [json.loads(files[f"cases/{s}.json"]) for s in ("positive", "negative")]
        self.assertEqual(first["fixture"], second["fixture"])
        self.assertEqual(first["expect"]["claim_words"], {"HTTP-EXAMPLE": "holds"})
        self.assertEqual(second["expect"]["claim_words"], {"HTTP-EXAMPLE": "disproven"})
        self.assertIn("pack exists", self.invoke(*flags).stderr)
        self.assertEqual(files, {name: (dest / name).read_bytes() for name in files})

    def test_conflicts_and_path_refusals_leave_existing_files_alone(self):
        outside = self.scratch / "outside"
        outside.mkdir()
        link = self.repo / "packs/http-observed/linked.oppack"
        link.symlink_to(outside, target_is_directory=True)
        for slug, obligation in (("linked", "X"), ("nosniff", "X"), ("new", "HTTP-NOSNIFF-PRESENT"),
                                 ("sibling/pack", "X"), ("x" * 64, "X"), ("x", "é")):
            with self.subTest(slug=slug, obligation=obligation):
                self.assertNotEqual(self.invoke("--slug", slug, "--id", obligation).returncode, 0)
        self.assertEqual(list(outside.iterdir()), [])

    def test_native_starter_arguments_and_submission_bytes(self):
        common = ["--snapshot", "{{tree}}/SNAPSHOT.json", "--declaration", "{{tree}}/DECLARATION.json"]
        for profile in ("pg-declared", "pg-observed"):
            args, data = oppack_new.starter_inputs(ROOT, profile)
            self.assertEqual(args, common)
            self.assertEqual(set(data), {"SNAPSHOT.json", "DECLARATION.json"})
        args, data = oppack_new.starter_inputs(ROOT, "http-observed")
        flags = iter(args)
        opts = dict(zip(flags, flags, strict=True))
        self.assertEqual(list(opts), ["--facts-file", "--sidecar", "--intake"])
        self.assertEqual({p.removeprefix("{{tree}}/") for p in opts.values()}, set(data))
        args, data = oppack_new.starter_inputs(ROOT, "mysql-declared")
        flags = iter(args)
        opts = dict(zip(flags, flags, strict=True))
        self.assertEqual(opts["--filter-submission-sha256"], hashlib.sha256(data["submission.json"].encode()).hexdigest())
        native = ROOT / "kernel/cases/check-mysql-declared/not-established"
        self.assertEqual(data["submission.json"].encode(), (native / "submission.json").read_bytes())
        self.assertEqual(args[2:-1], (native / "FLAGS.txt").read_text().splitlines()[:-1])

    def test_standard_customer_wording_and_excluded_contexts(self):
        for text in ("the OPEN tier", "secure-tier", "a verified profile", "the run has been checked",
                     "a proven production run", "they verified this pg-declared profile", "run: proven",
                     "This profile is independently verified.", "Profile verified."):
            self.assertRegex(text, oppack_new.PUBLIC_RAIL)
        for text in ("A checked signature appears in the response.", "The profile reads a verified signature.",
                     "This run verified the certificate.", "Its evidence was checked.", "The disproven property."):
            self.assertNotRegex(text, oppack_new.PUBLIC_RAIL)
        claims = self.repo / REF / "CLAIMS.json"
        doc = json.loads(claims.read_bytes())
        doc["line"]["work"] = "The run has been verified."
        claims.write_text(json.dumps(doc))
        result = self.invoke("--check", "--slug", "nosniff", "--id", "HTTP-NOSNIFF-PRESENT")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("barred wording at CLAIMS.json/line/work", result.stderr)

    def test_working_wording_matches_canonical_records_and_applies_external_policy(self):
        src = ROOT / REF / "CLAIMS.json"
        records, err = public_wording.extract_served_json("PACK_CLAIMS", src.read_bytes())
        self.assertIsNone(err)
        cmd = [sys.executable, "-I", "-B", ROOT / "ci/tools/public_wording.py", "pack", "CLAIMS.json"]
        items = json.loads(subprocess.check_output(cmd, input=src.read_bytes()))
        self.assertEqual(items, [{"place": ptr, "text": text} for _, ptr, text in records])
        self.assertNotEqual(subprocess.run(cmd, input=b"[]", capture_output=True).returncode, 0)
        policy = self.scratch / "words"
        policy.write_text("word THEOREM\n")
        cli = self.invoke("--check", "--slug", "nosniff", "--id", "HTTP-NOSNIFF-PRESENT", "--barred-words", policy)
        self.assertNotEqual(cli.returncode, 0)
        self.assertIn("barred wording at CLAIMS.json/line", cli.stderr)
        policy.write_text("# no usable policy\n")
        self.assertIn("no rules", self.invoke("--check", "--slug", "nosniff", "--id", "HTTP-NOSNIFF-PRESENT",
                                              "--barred-words", policy).stderr)


if __name__ == "__main__":
    unittest.main()
