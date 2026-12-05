"""Pack contributions on every profile: the profile-wide claims policy a pack may never set, the one spelling of a rule
row's profile column, a new stack's pack of collected makers, and the compiler's fail-fast checks (the kernel's own
profile list and the profile lay, run inside `oppack check`)."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import types
import unittest

from tools import oppack
from tools.tests import test_oppack as fixture

ROOT = fixture.ROOT
COLLECTED = Path(__file__).resolve().parent / "collected/go-nethttp/route-guard.oppack"
CASE = ROOT / "kernel/cases/check-collected"
PROFILE = "go/nethttp"
SLASHED = 6   # python/* and javascript/*: the profiles a pack could not reach while the column took the profile word


def data(p):
    return json.loads(p.read_bytes())


def write(p, obj):
    fixture.write(p, obj)


def refused(test, *args, repo):
    result = fixture.cmd(sys.executable, "-I", "-B", fixture.TOOL, *args, "--repo", repo)
    test.assertNotEqual(result.returncode, 0, result.stdout)
    test.assertIn("oppack refused:", result.stderr)
    return result.stderr


def passed(test, *args, repo):
    result = fixture.cmd(sys.executable, "-I", "-B", fixture.TOOL, *args, "--repo", repo)
    test.assertEqual(result.returncode, 0, result.stdout + result.stderr)
    return result.stdout


def render_proof(pack, work):
    """Write the pack's Proof.lean: the native rule term of its own group, over its own words."""
    manifest = data(pack / "OPPACK.json")
    kinds, claims = data(pack / "KINDS.json"), data(pack / "CLAIMS.json")
    group = work / "terms" / "kernel/profiles" / manifest["profile"] / manifest["group"]
    write(group / "KINDS.maker.json", kinds["makers"])
    write(group / "KINDS.answers.json", kinds["answers"])
    write(group / "RULES.json", claims["rules"])
    write(group.parent / "WORDS.json", data(pack / "WORDS.json"))
    sub = fixture.cmd(sys.executable, "-I", "-B", ROOT / "tools/profile_rules_lean.py", group)
    if sub.returncode != 0:
        raise AssertionError(sub.stderr)
    (pack / "Proof.lean").write_text(sub.stdout)
    shutil.rmtree(work / "terms")


def new_stack_tree(repo, work):
    """A tree of one pack, on a profile the kernel makes no facts for: its one maker kind is collected."""
    pack = repo / "packs/go-nethttp/route-guard.oppack"
    shutil.copytree(COLLECTED, pack)
    render_proof(pack, work)
    write(repo / "premises/PREMISES.json", {"premises": [], "schema": "assure-core.premise/v1"})
    write(repo / "kernel/profiles/TERMS.json", {"schema": "profile.terms/v1", "groups": [], "vocabulary": []})
    table = repo / "kernel/src/trunk/BUILT-MAKERS.json"
    table.parent.mkdir(parents=True)
    shutil.copyfile(ROOT / "kernel/src/trunk/BUILT-MAKERS.json", table)
    return pack


def lay_case(repo, out):
    """The pinned folder the kernel's check reads for the collected profile, laid by the compiler's own lay."""
    with tempfile.TemporaryDirectory(prefix="collected-lay-") as td:
        oppack.collect(repo, Path(td))
        oppack.lay_profiles(repo, Path(td), [PROFILE], out=out)
    return out / PROFILE


class NewStack(unittest.TestCase):
    """A Go net/http route guard as data alone: its facts are collected outside the kernel and handed to check."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name).resolve()
        self.repo = self.tmp / "repo"
        self.pack = new_stack_tree(self.repo, self.tmp)

    def mutate(self, name, edit):
        doc = data(self.pack / name)
        edit(doc)
        write(self.pack / name, doc)

    def test_a_pack_of_collected_makers_on_a_new_stack_checks_and_lays(self):
        self.assertIn("oppack check:", passed(self, "check", repo=self.repo))
        out = self.tmp / "linked"
        passed(self, "link", "--out", out, repo=self.repo)
        lines = data(out / "kernel/src/trunk/BUILT-MAKERS.json")["lines"]
        row = next(r for r in lines if r["kind"] == "gn.route")
        self.assertEqual(row, data(self.pack / "KINDS.json")["built_makers"][0])
        self.assertEqual(row["state"], "collected")
        shard = data(out / "ci/spec/shards/go-nethttp/route-guard/ROWS.json")
        self.assertEqual([r["args"][-2] for r in shard], ["--facts-file", "--facts-file"])

    def test_the_laid_folder_is_the_kernel_case_byte_for_byte(self):
        laid = lay_case(self.repo, self.tmp / "laid")
        pinned = CASE / "pinned"
        self.assertEqual(sorted(p.name for p in laid.iterdir()), sorted(p.name for p in pinned.iterdir()))
        for f in sorted(laid.iterdir()):
            self.assertEqual(f.read_bytes(), (pinned / f.name).read_bytes(), f.name)
        table = data(pinned / "BUILT-MAKERS.json")
        self.assertTrue(table["lines"] and all(r["state"] == "collected" for r in table["lines"]))

    def test_the_kernel_case_facts_are_the_pack_witnesses(self):
        for side, name in (("positive", "holds.json"), ("negative", "disproven.json")):
            case = data(self.pack / "cases" / (side + ".json"))
            self.assertEqual((CASE / "facts" / name).read_text(), case["fixture"]["overlay"]["ROUTES-FACTS.json"])

    def test_a_new_stack_pack_whose_makers_are_not_collected_fails_fast(self):
        self.mutate("KINDS.json", lambda k: k["built_makers"].__setitem__(0, {"kind": "gn.route", "state": "not_built"}))
        why = refused(self, "check", repo=self.repo)
        self.assertIn("the kernel's check runs no profile go/nethttp (kernel/lists/PROFILE-WORDS.json)", why)

    def test_the_profile_word_with_its_slash_is_a_foreign_rule_profile(self):
        self.mutate("CLAIMS.json", lambda c: [r.update(profile=PROFILE) for r in c["rules"]])
        why = refused(self, "check", repo=self.repo)
        self.assertIn("foreign rule profile: every rule row of go/nethttp spells its profile column go-nethttp", why)

    def test_a_collected_case_hands_the_facts_file_alone(self):
        def edit(case):
            case["args"] += ["--snapshot", "{{tree}}/ROUTES-FACTS.json"]
        self.mutate("cases/positive.json", edit)
        self.assertIn("a collected profile's case hands --facts-file alone", refused(self, "check", repo=self.repo))

    def test_a_collector_is_named_and_pinned_by_its_bytes(self):
        for collector in ({"name": "go-nethttp-routes", "sha256": "abc"}, {"name": "Go Routes", "sha256": "0" * 64},
                          {"name": "go-nethttp-routes"}):
            with self.subTest(collector=collector):
                def edit(k, c=collector):
                    k["built_makers"][0]["maker"] = {"collector": c}
                self.mutate("KINDS.json", edit)
                refused(self, "check", repo=self.repo)


class KernelProfile(unittest.TestCase):
    setUp = fixture.PackContract.setUp
    mutate = fixture.PackContract.mutate

    def test_a_collected_maker_on_a_profile_the_kernel_makes_facts_for_is_refused(self):
        def edit(k):
            row = k["built_makers"][0]
            k["built_makers"][0] = {"kind": row["kind"], "state": "collected",
                                    "maker": {"collector": {"name": "outside", "sha256": "0" * 64}}}
        self.mutate("KINDS.json", edit)
        why = refused(self, "check", repo=self.repo)
        self.assertIn("declares a collected maker on http-observed, a profile whose facts the kernel's own makers make",
                      why)


class RuleWord(unittest.TestCase):
    """The column a rule row names its profile by is the evaluator's word, so all ten profiles take packs."""

    def test_every_kernel_profile_has_one_rule_word_of_the_evaluators_form(self):
        words = sorted(oppack.kernel_profile_words())
        self.assertEqual(len(words), 10)
        self.assertEqual(sum("/" in w for w in words), SLASHED)
        for word in words:
            with self.subTest(profile=word):
                spelled = set()
                for rules in sorted((ROOT / "kernel/profiles" / word).glob("*/RULES.json")):
                    spelled.update(r["profile"] for r in data(rules))
                got = oppack.rule_word(ROOT, word, word.replace("/", "-"))
                self.assertEqual(spelled, {got})
                self.assertRegex(got, r"^[a-z0-9][a-z0-9-]{0,63}$")
                self.assertNotIn("/", got)

    def test_the_enumerated_profile_list_is_the_tree_as_it_stands(self):
        """.github/skills/build-a-pack/PROFILES.json is the print of `oppack.py profiles`: regenerate it when it moves."""
        listing = ROOT / ".github/skills/build-a-pack/PROFILES.json"
        self.assertEqual(listing.read_bytes(), oppack.native(oppack.enumerate_profiles(ROOT)))
        doc = data(listing)
        self.assertEqual([p["profile"] for p in doc["profiles"]], sorted(oppack.kernel_profile_words(),
                                                                          key=[p["profile"] for p in doc["profiles"]].index))
        self.assertEqual(len(doc["profiles"]), 10)
        for p in doc["profiles"]:
            self.assertEqual(p["rule_word"], oppack.rule_word(ROOT, p["profile"], p["profile"].replace("/", "-")))
            self.assertTrue(all(m["line"] for m in p["maker_kinds"]), p["profile"])

    def test_a_profile_with_no_rows_reads_its_stack_word(self):
        with tempfile.TemporaryDirectory() as td:
            self.assertEqual(oppack.rule_word(Path(td).resolve(), "go/nethttp", "go-nethttp"), "go-nethttp")


def copy_house_tree(dest):
    """The tree's packs and everything `oppack check` reads beside them; the footings are linked, never written."""
    for rel in ("packs", "profiles", "claims/OppackSources", "kernel/src", "kernel/vocab", "kernel/lists",
                "kernel/profiles", "kernel/declaration-rows", "kernel/tables"):
        if (ROOT / rel).is_dir():
            shutil.copytree(ROOT / rel, dest / rel)
    for entry in sorted((ROOT / "kernel/cases").glob("*-entry/BUILT-MAKERS.json")):
        rel = entry.relative_to(ROOT)
        (dest / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(entry, dest / rel)
    for rel in oppack.LAY_LEDGER:
        if (ROOT / rel).is_file():
            (dest / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / rel, dest / rel)
    oppack.link_tree(ROOT / "premises/footings", dest / "premises/footings")


class HouseProfiles(unittest.TestCase):
    """The four house packs on their two committed profiles, as a stranger's pull request would meet them."""

    @classmethod
    def setUpClass(cls):
        cls.tmpdir = tempfile.TemporaryDirectory()
        cls.repo = Path(cls.tmpdir.name).resolve() / "repo"
        copy_house_tree(cls.repo)

    @classmethod
    def tearDownClass(cls):
        cls.tmpdir.cleanup()

    def edit(self, pack, name, change):
        path = self.repo / "packs" / (pack + ".oppack") / name
        before = path.read_bytes()
        self.addCleanup(path.write_bytes, before)
        doc = json.loads(before)
        change(doc)
        write(path, doc)

    def test_the_house_tree_checks_and_lays_its_profiles(self):
        # 42: the house groups of the two pack profiles keep the terms the tree holds, so the twelve are not derived
        # again; the words list and the two profiles' carried words files are (tools/oppack.py, OWNED)
        self.assertIn("oppack check: 42 verified derived files", passed(self, "check", repo=self.repo))

    def test_a_poison_profile_policy_key_is_refused(self):
        """A pack folder that adds a profile-wide policy key to its own claims header would take every claim of the
        profile offline (authority_words ["holds"] made every pg-declared check end authority_missing)."""
        premise = data(self.repo / "packs/pg-declared/tls-min-version-12.oppack/OPPACK.json")["premises"][0]
        for key, value in (("authority_words", ["holds"]), ("reading_tool_premise_ids", [premise]),
                           ("answer_words_carried", True), ("answer_items", [])):
            with self.subTest(key=key):
                path = self.repo / "packs/pg-declared/tls-min-version-12.oppack/CLAIMS.json"
                before = path.read_bytes()
                try:
                    doc = json.loads(before)
                    doc["profile"][key] = value
                    write(path, doc)
                    why = refused(self, "check", repo=self.repo)
                    self.assertIn("pack pg-declared/tls-min-version-12 sets the profile-wide claims policy " + key, why)
                finally:
                    path.write_bytes(before)

    def test_a_policy_restated_exactly_stands_and_a_changed_one_is_refused(self):
        table = data(self.repo / "kernel/profiles/http-observed/CLAIMS-TABLE.json")
        header = data(self.repo / "packs/http-observed/nosniff.oppack/CLAIMS.json")["profile"]
        self.assertEqual(header["authority_words"], table["authority_words"])
        for key, value in (("authority_words", table["authority_words"] + ["holds"]), ("answer_words_carried", False)):
            with self.subTest(key=key):
                path = self.repo / "packs/http-observed/nosniff.oppack/CLAIMS.json"
                before = path.read_bytes()
                try:
                    doc = json.loads(before)
                    doc["profile"][key] = value
                    write(path, doc)
                    why = refused(self, "check", repo=self.repo)
                    self.assertIn("pack http-observed/nosniff sets the profile-wide claims policy " + key, why)
                finally:
                    path.write_bytes(before)

    def test_a_vocabulary_drift_names_the_pack_that_moved_the_word(self):
        """A stranger's new pack beside nosniff and strict-transport-security adds one word to its own words file:
        the refusal names that pack, never the sibling whose rule it left behind."""
        new = "additional_observation"
        with tempfile.TemporaryDirectory() as td:
            helper = types.SimpleNamespace(pack=self.repo / "packs/http-observed/nosniff.oppack",
                                           tmp=Path(td), assertEqual=self.assertEqual)
            sibling = fixture.PackContract.second_pack(helper)
            self.addCleanup(shutil.rmtree, sibling)
            self.assertIn("oppack check:", passed(self, "check", repo=self.repo))
            words, kinds, claims = data(sibling / "WORDS.json"), data(sibling / "KINDS.json"), data(sibling / "CLAIMS.json")
            words["words"].append(new)
            words["readings"].append({"word": new, "reading": "not_established"})
            words["order"].insert(1, new)
            claims["profile"]["word_readings"][new] = "not_established"
            for kind in kinds["answers"]["kinds"]:
                operand = next(o for o in kind["operands"] if o["name"] == "word")
                operand["words"] = list(words["words"])
            for rule in claims["rules"]:
                if rule["parameters"]["expects"]:
                    rows = rule["parameters"]["table"]["rows"]
                    rows.insert(1, {"when": [{"kind": "literal", "field": {"name": "word"}, "value": new}],
                                    "outcome": "selection", "reason_ref": new})
                    for rank, row in enumerate(rows, 1):
                        row["rank"] = rank
            for name, doc in (("WORDS.json", words), ("KINDS.json", kinds), ("CLAIMS.json", claims)):
                write(sibling / name, doc)
            render_proof(sibling, Path(td))
            why = refused(self, "check", repo=self.repo)
            self.assertIn("pack http-observed/sibling adds the word " + new + " to the served vocabulary of "
                          "http-observed", why)
            self.assertIn("word operand differs from served vocabulary", why)

    def test_built_profile_words_matches_kernel_list(self):
        doc = data(ROOT / "kernel/lists/PROFILE-WORDS.json")
        listed = frozenset(w["word"] for w in doc["words"] if w.get("state") == "built")
        self.assertEqual(frozenset(oppack.BUILT_PROFILE_WORDS), listed)

    def test_trimmed_gate_stages_full_checkout_and_side_without_profile_words_or_lay_tools(self):
        """Workflows extract only pack_tools into a trimmed gate directory (without PROFILE-WORDS.json or
        LAY_TOOLS), and holds-premise runs stage_oppacks on a side copy holding only packs, kernel, profiles
        and premises/PREMISES.json (no premises/footings/). Both must stage cleanly."""
        import subprocess
        pack_tools = (
            "tools/stage_oppacks.py",
            "tools/oppack.py",
            "tools/profile_folder.py",
            "tools/profile_rules_lean.py",
            "ci/spec/TOOLS.json",
        )
        with tempfile.TemporaryDirectory(prefix="oppack-trimmed-gate-") as td:
            base = Path(td)
            gate = base / "gate"
            for rel in pack_tools:
                dst = gate / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(ROOT / rel, dst)
            self.assertFalse((gate / "kernel/lists/PROFILE-WORDS.json").exists())
            self.assertFalse((gate / "tools/cut_makers_table.py").exists())
            stage = [sys.executable, "-I", "-B", str(gate / "tools/stage_oppacks.py")]

            full_copy = base / "full"
            shutil.copytree(self.repo, full_copy, ignore=shutil.ignore_patterns(".git"))
            r_full = subprocess.run(stage + ["--repo", str(full_copy), "--scope", "all"],
                                    capture_output=True, text=True)
            self.assertEqual(r_full.returncode, 0, r_full.stdout + r_full.stderr)
            self.assertIn("staged", r_full.stdout)

            side = base / "side"
            for d in ("packs", "kernel", "profiles"):
                shutil.copytree(ROOT / d, side / d)
            (side / "premises").mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / "premises/PREMISES.json", side / "premises/PREMISES.json")
            self.assertFalse((side / "premises/footings").exists())
            r_side = subprocess.run(stage + ["--repo", str(side), "--scope", "all"],
                                    capture_output=True, text=True)
            self.assertEqual(r_side.returncode, 0, r_side.stdout + r_side.stderr)
            self.assertIn("staged", r_side.stdout)

    def test_a_poison_sibling_cannot_set_policy_on_new_stack(self):
        """On a new collected stack with no committed claims table, an alphabetically first sibling
        (a-poison) adding authority_words must be refused rather than overriding siblings' policy."""
        with tempfile.TemporaryDirectory(prefix="oppack-newstack-poison-") as td:
            repo = Path(td) / "repo"
            shutil.copytree(self.repo, repo, ignore=shutil.ignore_patterns(".git"))
            src = ROOT / "tools/tests/collected/go-nethttp/route-guard.oppack"
            dst = repo / "packs/go-nethttp/route-guard.oppack"
            shutil.copytree(src, dst)
            render_proof(dst, Path(td))
            self.assertIn("oppack check:", passed(self, "check", repo=repo))

            poison = repo / "packs/go-nethttp/a-poison.oppack"
            shutil.copytree(dst, poison)
            repls = (
                ("GoNethttpRouteGuardRules", "GoNethttpAPoisonRules"),
                ("GO-NETHTTP-ROUTE-GUARD", "GO-NETHTTP-POISON"),
                ("gna.route", "gna.poison_route"),
                ("gna.obligation", "gna.poison_obligation"),
                ("route_each", "poison_route_each"),
                ("route-guard", "a-poison"),
            )
            for rel in ("OPPACK.json", "KINDS.json", "WORDS.json", "CLAIMS.json",
                        "cases/positive.json", "cases/negative.json"):
                p = poison / rel
                txt = p.read_text(encoding="utf-8")
                for a, b in repls:
                    txt = txt.replace(a, b)
                p.write_text(txt, encoding="utf-8")
            render_proof(poison, Path(td))
            # Clean two-pack sibling control passes first.
            self.assertIn("oppack check:", passed(self, "check", repo=repo))
            # Adding profile-wide authority_words on a-poison is now refused.
            claims = data(poison / "CLAIMS.json")
            claims["profile"]["authority_words"] = ["holds"]
            write(poison / "CLAIMS.json", claims)
            why = refused(self, "check", repo=repo)
            self.assertIn("disagree on the profile-wide claims policy authority_words", why)


if __name__ == "__main__":
    unittest.main()
