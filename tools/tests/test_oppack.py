"""Standalone checks for discovery, namespace ownership, native formats and deterministic composition."""
import hashlib
import json
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
TOOL = ROOT / "tools/oppack.py"
PACK = "packs/http-observed/nosniff.oppack"


def data(p):
    return json.loads(p.read_bytes())


def write(p, obj):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(obj, indent=1) + "\n")


def cmd(*argv, cwd=None):
    return subprocess.run(list(map(str, argv)), cwd=cwd, capture_output=True, text=True)


class PackContract(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name).resolve()
        self.repo = self.tmp / "repo"
        self.pack = self.repo / PACK
        shutil.copytree(ROOT / PACK, self.pack)
        self.out = self.tmp / "linked"
        # Native producers and carried premise IDs for this reference. The empty profile
        # registry also exercises creation of a new profile entirely from pack resources.
        manifest = data(self.pack / "OPPACK.json")
        manifest["proof_module"] = "profiles.HttpObservedNosniffRules"
        write(self.pack / "OPPACK.json", manifest)
        # This fixture starts a new profile with one group. Its word declarations
        # must resolve there as well as in the original multi-group HTTP profile.
        group = self.tmp / "single" / "kernel/profiles/http-observed/nosniff"
        kinds = data(self.pack / "KINDS.json")
        words = data(self.pack / "WORDS.json")
        owned = {k["id"] for k in kinds["answers"]["kinds"]}
        words["answer_kinds"] = [row for row in words["answer_kinds"] if row["kind"] in owned]
        write(self.pack / "WORDS.json", words)
        write(group.parent / "WORDS.json", words)
        write(group / "KINDS.answers.json", kinds["answers"])
        write(group / "KINDS.maker.json", kinds["makers"])
        write(group / "RULES.json", data(self.pack / "CLAIMS.json")["rules"])
        rendered = cmd(sys.executable, "-I", "-B", ROOT / "tools/profile_rules_lean.py", group)
        self.assertEqual(rendered.returncode, 0, rendered.stderr)
        (self.pack / "Proof.lean").write_text(rendered.stdout)
        # The ledger's own rows for the pack's premises: `check` lays the profile, and the lay reads the ledger.
        ledger = data(ROOT / "premises/PREMISES.json")
        rows = [r for r in ledger["premises"] if r["id"] in manifest["premises"]]
        write(self.repo / "premises/PREMISES.json", {"premises": rows, "schema": ledger["schema"]})
        write(self.repo / "kernel/profiles/TERMS.json", {"schema": "profile.terms/v1", "groups": [], "vocabulary": []})
        for row in data(self.pack / "KINDS.json")["built_makers"]:
            f = self.repo / "kernel/src" / row["maker"]["module"]
            f.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / f.relative_to(self.repo), f)
        for entry in manifest["head"]["tree_vocabulary"]:
            f = self.repo / entry["path"]
            f.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / entry["path"], f)
        target = self.repo / "kernel/src/trunk/BUILT-MAKERS.json"
        target.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / target.relative_to(self.repo), target)

    def run_tool(self, *args, ok=True):
        result = cmd(sys.executable, "-I", "-B", TOOL, *args, "--repo", self.repo)
        self.assertEqual(result.returncode == 0, ok, result.stdout + result.stderr)
        if not ok:
            self.assertIn("oppack refused:", result.stderr)
        return result

    def mutate(self, file, edit):
        p = self.pack / file
        doc = data(p)
        edit(doc)
        write(p, doc)

    def test_real_fresh_profile_produces_native_manifest_terms_and_rows(self):
        self.run_tool("link", "--out", self.out)
        self.run_tool("link", "--out", self.out, "--check")
        terms = self.out / "kernel/profiles/TERMS.json"
        self.assertEqual(
            terms.read_bytes(),
            (
                '{\n  "schema": "profile.terms/v1",\n  "groups": [\n'
                '    {"folder": "kernel/profiles/http-observed/nosniff", "term": "profiles/HttpObservedNosniffRules.lean"}\n'
                '  ],\n  "vocabulary": [\n'
                '    {"file": "kernel/vocab/SYN-KINDS.json", "term": null},\n'
                '    {"file": "kernel/vocab/TRUNK-KINDS.json", "term": null}\n  ]\n}\n'
            ).encode(),
        )
        profile = self.out / "kernel/profiles/http-observed"
        manifest = data(profile / "PROFILE.json")
        for row in manifest["files"]:
            f = profile / row["group"] / row["file"]
            self.assertEqual(hashlib.sha256(f.read_bytes()).hexdigest(), row["sha256"])
        self.assertEqual(
            (self.out / "profiles/HttpObservedNosniffRules.lean").read_bytes(), (self.pack / "Proof.lean").read_bytes()
        )
        shard = self.out / "ci/spec/shards/http-observed/nosniff"
        self.assertEqual(data(shard / "REPLACED.json"), [])
        self.assertEqual([r["id"].split("/")[-1] for r in data(shard / "ROWS.json")], ["positive", "negative"])
        rows = data(self.out / "kernel/src/trunk/BUILT-MAKERS.json")["lines"]
        self.assertEqual([r["kind"] for r in rows], sorted(set(r["kind"] for r in rows)))

    def test_new_vocabulary_preserves_independent_legacy_terms(self):
        terms = self.repo / "kernel/profiles/TERMS.json"
        source = data(terms)
        row = {"file": "kernel/vocab/SYN-KINDS.json", "term": "profiles/VocabularySynKind.lean"}
        source["vocabulary"] = [row]
        write(terms, source)
        term = self.repo / row["term"]
        term.parent.mkdir(parents=True)
        term.write_text("unrelated")
        self.run_tool("check", ok=False)
        shutil.copyfile(ROOT / row["term"], term)
        self.run_tool("link", "--out", self.out)
        registered = data(self.out / terms.relative_to(self.repo))["vocabulary"]
        self.assertEqual(registered, [row, {"file": "kernel/vocab/TRUNK-KINDS.json", "term": None}])
        write(self.repo / "kernel/vocab/TRUNK-KINDS.json", {"schema": "unknown", "kinds": []})
        self.run_tool("check", ok=False)

    def test_independently_registered_native_maker_and_unbuilt_cases(self):
        declared = data(self.pack / "KINDS.json")["built_makers"]
        kind = declared[0]["kind"]
        master = self.repo / "kernel/src/trunk/BUILT-MAKERS.json"
        table = data(master)
        table["lines"] = [row for row in table["lines"] if row["kind"] != kind]
        write(master, table)
        self.run_tool("check", ok=False)
        relative = Path("kernel/cases/http-observed-entry/BUILT-MAKERS.json")
        (self.repo / relative).parent.mkdir(parents=True)
        shutil.copyfile(ROOT / relative, self.repo / relative)
        self.run_tool("link", "--out", self.out)
        rows = data(self.out / master.relative_to(self.repo))["lines"]
        self.assertEqual(next(row for row in rows if row["kind"] == kind), declared[0])
        # New rows retain the line-oriented native cut format.
        kind_file = self.out / "kernel/profiles/http-observed/nosniff/KINDS.maker.json"
        cut = cmd(
            sys.executable,
            "-I",
            "-B",
            ROOT / "tools/cut_makers_table.py",
            "--table",
            self.out / master.relative_to(self.repo),
            "--kinds",
            kind_file,
            "--out",
            self.tmp / "cut.json",
            "--report",
            self.tmp / "report.json",
        )
        self.assertEqual(cut.returncode, 0, cut.stderr)
        self.assertEqual(next(r for r in data(self.tmp / "cut.json")["lines"] if r["kind"] == kind), declared[0])
        self.mutate("KINDS.json", lambda doc: doc["built_makers"][0].update(maker=declared[1]["maker"]))
        self.run_tool("check", ok=False)
        self.mutate("KINDS.json", lambda doc: doc["built_makers"].__setitem__(0, {"kind": kind, "state": "not_built"}))
        self.run_tool("check")

    def test_immutable_output_refuses_stale_missing_and_extra_files(self):
        self.run_tool("link", "--out", self.out)
        marker = self.out / "profiles/OppackModules.lean"
        original = marker.read_bytes()
        marker.write_bytes(b"")
        for extra in ((), ("--check",)):
            self.run_tool("link", "--out", self.out, *extra, ok=False)
            self.assertEqual(marker.read_bytes(), b"")
        marker.write_bytes(original)
        (self.out / "extra").write_text("user data")
        self.run_tool("link", "--out", self.out, "--check", ok=False)

    def test_invalid_schemas_vocabulary_and_footings(self):
        def long_word(doc):
            doc["makers"]["kinds"][0]["operands"][0]["words"] = ["x" * 65]

        edits = [
            ("OPPACK.json", lambda v: v.update(schema="other")),
            ("OPPACK.json", lambda v: v.update(profile="python/../escape")),
            ("OPPACK.json", lambda v: v.update(proof_module="profiles.Unrelated")),
            ("OPPACK.json", lambda v: v["premises"].append("f" * 64)),
            ("OPPACK.json", lambda v: v["inputs"].reverse()),
            ("KINDS.json", long_word),
            ("KINDS.json", lambda v: v["built_makers"].reverse()),
            ("KINDS.json", lambda v: v["built_makers"].append(v["built_makers"][-1])),
            ("WORDS.json", lambda v: v["words"].append("a:b")),
            ("CLAIMS.json", lambda v: v["profile"]["word_readings"].update(fails="holds")),
            ("CLAIMS.json", lambda v: v["line"].update(unknown=True)),
            ("CLAIMS.json", lambda v: v["line"].update(unproved=[])),
            ("CLAIMS.json", lambda v: v["line"].update(answer_rule="other")),
            ("CLAIMS.json", lambda v: v["rules"].append(v["rules"][0])),
        ]
        for name, edit in edits:
            with self.subTest(file=name), self.restore(name):
                self.mutate(name, edit)
                self.run_tool("check", ok=False)

    def restore(self, filename):
        from contextlib import contextmanager

        @contextmanager
        def restoring():
            f = self.pack / filename
            raw = f.read_bytes()
            try:
                yield
            finally:
                f.write_bytes(raw)

        return restoring()

    def test_closed_world_and_exact_proof(self):
        proof = self.pack / "Proof.lean"
        proof.write_text("theorem unrelated : True := True.intro\n")
        self.run_tool("check", ok=False)
        shutil.copyfile(ROOT / PACK / "Proof.lean", proof)
        raw = proof.read_bytes()
        proof.unlink()
        other = self.tmp / "alias.lean"
        other.write_bytes(raw)
        proof.symlink_to(other)
        self.run_tool("check", ok=False)
        proof.unlink()
        proof.write_bytes(raw)
        (self.pack / "extra").write_text("ignored?")
        self.run_tool("check", ok=False)

    def test_exact_ownership_and_input_witnesses(self):
        name = "cases/negative.json"
        positive = data(self.pack / "cases/positive.json")
        edits = [
            lambda d: d.update(id="elsewhere/negative"),
            lambda d: d.update(tool="kernel"),
            lambda d: d["args"].__setitem__(d["args"].index("--intake"), "--fiction"),
            lambda d: d["expect"].update(claim_words={"HTTP-NOSNIFF-PRESENT": "holds"}),
            lambda d: d["expect"].update(exit=True),
            lambda d: d["expect"].update(claim_words={"OTHER": "disproven"}),
            lambda d: d.update(fixture=positive["fixture"], fixture_sha256=positive["fixture_sha256"]),
            lambda d: d["fixture"]["overlay"].update({"extra": "unread file"}),
            lambda d: d.update(fixture_sha256="f" * 64),
        ]
        for edit in edits:
            with self.subTest(edit=edit), self.restore(name):
                self.mutate(name, edit)
                self.run_tool("check", ok=False)
        (self.pack / name).unlink()
        self.run_tool("check", ok=False)

    def test_cross_pack_and_shared_edits_at_commit_index_and_worktree(self):
        def git(*args):
            result = cmd(
                "git",
                "-c",
                "user.name=fixture",
                "-c",
                "user.email=fixture@example.invalid",
                "-c",
                "core.hooksPath=/dev/null",
                *args,
                cwd=self.repo
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout.strip()

        git("init", "-q")
        git("add", "-A")
        git("commit", "--quiet", "--no-gpg-sign", "-m", "fixture")
        base = git("rev-parse", "HEAD")
        selected = ("check", "--base", base, "--pack", "http-observed/nosniff")
        self.run_tool(*selected)
        doc = self.repo / "README.md"
        doc.write_text("outside")
        self.run_tool(*selected, ok=False)
        git("add", "README.md")
        doc.unlink()
        self.run_tool(*selected, ok=False)
        git("commit", "--quiet", "--no-gpg-sign", "-m", "staged outside")
        self.run_tool(*selected, ok=False)

    def second_pack(self):
        # A second, independent group supplies its own rules, answer kinds and obligations.
        dest = self.pack.parent / "sibling.oppack"
        shutil.copytree(self.pack, dest)
        manifest = data(dest / "OPPACK.json")
        manifest.update(
            pack_id="sibling",
            group="sibling",
            obligation="HTTP-SIBLING",
            term="profiles/HttpObservedSiblingRules.lean",
            proof_module="profiles.HttpObservedSiblingRules",
        )
        write(dest / "OPPACK.json", manifest)
        kinds = data(dest / "KINDS.json")
        claims = data(dest / "CLAIMS.json")
        words = data(dest / "WORDS.json")
        replacement = {r["id"]: r["id"] + "_sibling" for r in kinds["answers"]["kinds"]}
        replacement.update({r["rule_id"]: "sibling." + r["rule_id"] for r in claims["rules"]})
        replacement["HTTP-NOSNIFF-PRESENT"] = "HTTP-SIBLING"

        def mapped(obj):
            if isinstance(obj, list):
                return [mapped(i) for i in obj]
            if isinstance(obj, dict):
                return {k: mapped(v) for k, v in obj.items()}
            return replacement.get(obj, obj) if isinstance(obj, str) else obj

        kinds["answers"] = mapped(kinds["answers"])
        # Lean names must also be fresh in the vocabulary table.
        for r in kinds["answers"]["kinds"]:
            r["lean"] += "Sibling"
        claims["rules"] = mapped(claims["rules"])
        claims["line"] = mapped(claims["line"])
        words["answer_kinds"] = [mapped(r) for r in words["answer_kinds"] if r["kind"] in replacement]
        for name, doc in [("KINDS", kinds), ("CLAIMS", claims), ("WORDS", words)]:
            write(dest / (name + ".json"), doc)
        for grade in ("positive", "negative"):
            f = dest / "cases" / (grade + ".json")
            row = data(f)
            row["id"] = row["plant"] = "oppack/http-observed/sibling/" + grade
            row["expect"]["claim_words"] = {"HTTP-SIBLING": row["expect"]["claim_words"]["HTTP-NOSNIFF-PRESENT"]}
            write(f, row)
        native = self.tmp / "finish" / "kernel/profiles/http-observed/sibling"
        for name, doc in [
            ("KINDS.maker", kinds["makers"]),
            ("KINDS.answers", kinds["answers"]),
            ("RULES", claims["rules"]),
        ]:
            write(native / (name + ".json"), doc)
        write(native.parent / "WORDS.json", words)
        sub = cmd(sys.executable, "-I", "-B", ROOT / "tools/profile_rules_lean.py", native)
        self.assertEqual(sub.returncode, 0, sub.stderr)
        (dest / "Proof.lean").write_text(sub.stdout)
        return dest

    def test_two_pack_composition_is_deterministic_and_additive(self):
        self.run_tool("link", "--out", self.out)
        before = data(self.out / "OPPACK-LINK.json")["files"]
        sibling = self.second_pack()
        other = self.tmp / "other"
        self.run_tool("link", "--out", other)
        both = data(other / "OPPACK-LINK.json")["files"]
        for path in before:
            if path.startswith("ci/spec/shards/") or path == "claims/OppackSources/HttpObservedNosniffRules.lean":
                self.assertEqual(before[path], both[path])
        ids = [r["obligation_id"] for r in data(other / "kernel/profiles/http-observed/CLAIMS-TABLE.json")["lines"]]
        self.assertEqual(ids, ["HTTP-NOSNIFF-PRESENT", "HTTP-SIBLING"])
        self.assertIn(
            "hoa.obligation_sibling",
            [r["kind"] for r in data(other / "kernel/profiles/http-observed/WORDS.json")["answer_kinds"]],
        )
        for path in (self.pack / "Proof.lean", sibling / "Proof.lean"):
            self.assertTrue(path.exists())
        # Permute physical enumeration order by recreating the two directories in reverse.
        moved = self.tmp / "first"
        self.pack.rename(moved)
        shutil.copytree(moved, self.pack)
        self.run_tool("link", "--out", other, "--check")
        f = sibling / "CLAIMS.json"
        claims = data(f)
        claims["profile"]["word_readings"]["fails"] = "holds"
        write(f, claims)
        self.run_tool("check", ok=False)

    def test_invalid_ids_and_words_over_bounded_random_alphabets(self):
        randomizer = random.Random(735)
        for _ in range(12):
            with self.restore("KINDS.json"):
                char = randomizer.choice([" ", ":", "/", "é", "\t", "!"])
                value = "a" * randomizer.randint(0, 12) + char + "b" * randomizer.randint(0, 12)
                self.mutate("KINDS.json", lambda v: v["makers"]["kinds"][0]["operands"][0]["words"].append(value))
                self.run_tool("check", ok=False)


if __name__ == "__main__":
    unittest.main()
