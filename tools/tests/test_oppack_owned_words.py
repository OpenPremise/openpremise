"""Pack-local terms: each pack's rule term prints its own words and stamps, and a pack added to a profile moves no other
term (tools/profile_rules_lean.py, OWNED WORDS; tools/oppack.py, OWNED).

The house tree's four packs on their two committed profiles are linked as a stager links them; then a fifth pack is
added to pg-declared beside them, written from the tls-min-version-12 pack as a stranger would write it."""
import hashlib
import json
import re
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

from tools import oppack
from tools.tests import test_oppack as fixture
from tools.tests.test_oppack_extensibility import copy_house_tree, data, refused, render_proof, write

ROOT = fixture.ROOT
PRINTER = ROOT / "tools/profile_rules_lean.py"
PACK_PROFILES = ("http-observed", "pg-declared")


def link(repo):
    with tempfile.TemporaryDirectory(prefix="owned-words-") as td:
        return oppack.collect(repo, Path(td))


def lean_products(products):
    return {rel: raw for rel, raw in products.items() if rel.endswith(".lean")}


def sibling_pack(repo, work, old="tls-min-version-12", new="tls-min-version-13"):
    """A pack beside the house tls-min-version-12 on pg-declared: its own obligation, answer kinds, rule ids, group,
    term and witnesses, the same built makers and premises."""
    ob_old, ob_new = "PG-TLS-MINIMUM-VERSION", "PG-TLS-MINIMUM-VERSION-" + new.rsplit("-", 1)[1]
    tag_old, tag_new = old.rsplit("-", 1)[1], new.rsplit("-", 1)[1]

    def rename(value):
        if isinstance(value, dict):
            return {rename(k): rename(v) for k, v in value.items()}
        if isinstance(value, list):
            return [rename(v) for v in value]
        if isinstance(value, str):
            if value == ob_old:
                return ob_new
            return (value.replace("tls_min" + tag_old, "tls_min" + tag_new)
                    .replace("TlsMinVersion" + tag_old, "TlsMinVersion" + tag_new).replace(old, new))
        return value

    src, dst = repo / "packs/pg-declared" / (old + ".oppack"), repo / "packs/pg-declared" / (new + ".oppack")
    (dst / "cases").mkdir(parents=True)
    manifest = data(src / "OPPACK.json")
    write(dst / "OPPACK.json", {k: (v if k == "head" else rename(v)) for k, v in manifest.items()})
    kinds = data(src / "KINDS.json")
    makers = kinds["makers"]
    kinds = rename(kinds)
    kinds["makers"] = makers          # the built maker kinds keep their ids
    write(dst / "KINDS.json", kinds)
    claims = data(src / "CLAIMS.json")
    write(dst / "CLAIMS.json", {"profile": claims["profile"], "line": rename(claims["line"]),
                                "rules": rename(claims["rules"])})
    write(dst / "WORDS.json", rename(data(src / "WORDS.json")))
    for side in ("positive", "negative"):
        row = rename(data(src / "cases" / (side + ".json")))
        overlay = row["fixture"]["overlay"]
        records = ["tree 100644 %s %s" % (hashlib.sha256(v.encode()).hexdigest(), k) for k, v in overlay.items()]
        row["fixture_sha256"] = hashlib.sha256(("\n".join(sorted(records)) + "\n").encode()).hexdigest()
        write(dst / "cases" / (side + ".json"), row)
    render_proof(dst, work)
    return dst


def term_of(raw):
    return re.search(rb"^namespace Assure\.(\w+Rules)$", raw, re.M).group(1).decode() + ".lean"


def stamps_of(raw):
    block = raw.decode().split("def answerStamps", 1)[1]
    return sorted(set(re.findall(r'\("(\w+\.\w+)", \[', block)))


class HouseOverlay(unittest.TestCase):
    """The house tree as a pull request's stager links it."""

    @classmethod
    def setUpClass(cls):
        cls.tmpdir = tempfile.TemporaryDirectory()
        cls.repo = Path(cls.tmpdir.name).resolve() / "repo"
        copy_house_tree(cls.repo)
        cls.products = link(cls.repo)
        cls.packs = sorted(cls.repo.glob("packs/*/*.oppack"))

    @classmethod
    def tearDownClass(cls):
        cls.tmpdir.cleanup()

    def test_each_pack_term_is_its_proof(self):
        for pack in self.packs:
            with self.subTest(pack=pack.name):
                term = data(pack / "OPPACK.json")["term"]
                proof = (pack / "Proof.lean").read_bytes()
                self.assertEqual(self.products[term], proof)
                self.assertEqual(self.products["claims/OppackSources/" + Path(term).name], proof)

    def test_no_house_term_is_linked_again(self):
        pack_terms = {data(p / "OPPACK.json")["term"] for p in self.packs}
        linked = {rel for rel in self.products if re.fullmatch(r"profiles/\w+Rules\.lean", rel)}
        self.assertEqual(linked, pack_terms)

    def test_the_list_names_each_group_of_a_pack_profile_with_its_owner(self):
        listed = json.loads(self.products[oppack.OWNED])
        self.assertEqual(listed["schema"], "rule-terms-words/v1")
        owners = {g["folder"]: g["words"] for g in listed["groups"]}
        self.assertEqual(list(owners), sorted(owners))
        packs = {"kernel/profiles/" + data(p / "OPPACK.json")["profile"] + "/" + p.name.removesuffix(".oppack"):
                 p.relative_to(self.repo).as_posix() + "/WORDS.json" for p in self.packs}
        for profile in PACK_PROFILES:
            base = oppack.OWNED_BASE + profile + "/WORDS.json"
            self.assertEqual(self.products[base], (self.repo / "kernel/profiles" / profile / "WORDS.json").read_bytes())
            folders = {"kernel/profiles/%s/%s" % (profile, g.name) for g in (self.repo / "kernel/profiles" / profile).iterdir()
                       if g.is_dir()} | {f for f in packs if f.startswith("kernel/profiles/" + profile + "/")}
            for folder in folders:
                self.assertEqual(owners.pop(folder), packs.get(folder, base), folder)
        self.assertEqual(owners, {})

    def test_the_printer_holds_every_term_of_the_staged_tree(self):
        """The tree's job over a staged checkout: each group folder of a pack profile printed and held to its term."""
        with tempfile.TemporaryDirectory() as td:
            staged = Path(td) / "staged"
            shutil.copytree(self.repo, staged, symlinks=True)
            for rel, raw in self.products.items():
                (staged / rel).parent.mkdir(parents=True, exist_ok=True)
                (staged / rel).write_bytes(raw)
            held = 0
            for profile in PACK_PROFILES:
                for group in sorted((staged / "kernel/profiles" / profile).iterdir()):
                    if not group.is_dir():
                        continue
                    rel = group.relative_to(staged).as_posix()
                    printed = fixture.cmd(sys.executable, "-I", "-B", PRINTER, rel, cwd=staged)
                    self.assertEqual(printed.returncode, 0, printed.stderr)
                    term = staged / "profiles" / term_of(printed.stdout.encode())
                    self.assertEqual(term.read_bytes(), printed.stdout.encode(), rel)
                    held += 1
            # pg-declared: nine house groups and two packs; http-observed: three house groups and two packs
            self.assertEqual(held, 16)


class AddedSibling(unittest.TestCase):
    """A fifth pack on pg-declared, beside its nine house groups and two house packs."""

    @classmethod
    def setUpClass(cls):
        cls.tmpdir = tempfile.TemporaryDirectory()
        work = Path(cls.tmpdir.name).resolve()
        cls.repo = work / "repo"
        copy_house_tree(cls.repo)
        cls.before = link(cls.repo)
        cls.pack = sibling_pack(cls.repo, work)
        cls.after = link(cls.repo)

    @classmethod
    def tearDownClass(cls):
        cls.tmpdir.cleanup()

    def test_a_sibling_moves_no_lean_file_but_the_module_list(self):
        before, after = lean_products(self.before), lean_products(self.after)
        term = data(self.pack / "OPPACK.json")["term"]
        self.assertEqual(sorted(set(after) - set(before)),
                         sorted([term, "claims/OppackSources/" + Path(term).name]))
        self.assertEqual(sorted(rel for rel in before if before[rel] != after[rel]), [oppack.MODULES])

    def test_the_new_term_carries_its_own_stamps_alone(self):
        term = self.after[data(self.pack / "OPPACK.json")["term"]]
        own = sorted(k["id"] for k in data(self.pack / "KINDS.json")["answers"]["kinds"])
        self.assertEqual(stamps_of(term), own)
        sibling = self.after["profiles/PgDeclaredTlsMinVersion12Rules.lean"]
        self.assertNotIn(own[0], sibling.decode())

    def test_the_served_words_still_join_every_pack(self):
        served = json.loads(self.after["kernel/profiles/pg-declared/WORDS.json"])
        kinds = {k["kind"] for k in served["answer_kinds"]}
        for pack in sorted(self.repo.glob("packs/pg-declared/*.oppack")):
            self.assertLessEqual({k["kind"] for k in data(pack / "WORDS.json")["answer_kinds"]}, kinds, pack.name)

    def test_the_owned_list_moves_by_the_new_group_alone(self):
        before = {g["folder"]: g["words"] for g in json.loads(self.before[oppack.OWNED])["groups"]}
        after = {g["folder"]: g["words"] for g in json.loads(self.after[oppack.OWNED])["groups"]}
        added = {f: w for f, w in after.items() if f not in before}
        self.assertEqual(added, {"kernel/profiles/pg-declared/tls-min-version-13":
                                 "packs/pg-declared/tls-min-version-13.oppack/WORDS.json"})
        self.assertEqual({f: after[f] for f in before}, before)


class PackVocabulary(unittest.TestCase):
    def test_a_pack_whose_words_differ_from_the_served_vocabulary_is_refused(self):
        with tempfile.TemporaryDirectory() as td:
            work = Path(td).resolve()
            repo = work / "repo"
            copy_house_tree(repo)
            pack = repo / "packs/pg-declared/tls-min-version-12.oppack"
            words = data(pack / "WORDS.json")
            words["words"] = list(reversed(words["words"]))
            write(pack / "WORDS.json", words)
            render_proof(pack, work)
            why = refused(self, "check", repo=repo)
            self.assertIn("pack pg-declared/tls-min-version-12: its words file's words, readings and order differ "
                          "from the served vocabulary of pg-declared", why)


class PrinterList(unittest.TestCase):
    """The printer's OWNED WORDS form over a small tree: one profile, a house group and a pack's group."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        source = ROOT / "packs/pg-declared/tls-min-version-12.oppack"
        kinds, claims = data(source / "KINDS.json"), data(source / "CLAIMS.json")
        self.group = self.root / "kernel/profiles/pg-declared/tls-min-version-12"
        write(self.group / "KINDS.maker.json", kinds["makers"])
        write(self.group / "KINDS.answers.json", kinds["answers"])
        write(self.group / "RULES.json", claims["rules"])
        self.pack_words = self.root / "packs/pg-declared/tls-min-version-12.oppack/WORDS.json"
        self.pack_words.parent.mkdir(parents=True)
        shutil.copyfile(source / "WORDS.json", self.pack_words)
        self.proof = (source / "Proof.lean").read_text()
        # the profile's served words: the house file, whose stamps are every house group's
        shutil.copyfile(ROOT / "kernel/profiles/pg-declared/WORDS.json", self.group.parent / "WORDS.json")
        self.listed = [{"folder": "kernel/profiles/pg-declared/tls-min-version-12",
                        "words": "packs/pg-declared/tls-min-version-12.oppack/WORDS.json"}]

    def put_list(self, groups, schema="rule-terms-words/v1"):
        write(self.root / "profiles/RULE-TERMS-WORDS.json", {"schema": schema, "groups": groups})

    def run_printer(self):
        return fixture.cmd(sys.executable, "-I", "-B", PRINTER, "kernel/profiles/pg-declared/tls-min-version-12",
                           cwd=self.root)

    def test_without_the_list_the_parents_words_are_printed(self):
        printed = self.run_printer()
        self.assertEqual(printed.returncode, 0, printed.stderr)
        self.assertNotEqual(printed.stdout, self.proof)
        self.assertIn(hashlib.sha256((self.group.parent / "WORDS.json").read_bytes()).hexdigest(), printed.stdout)

    def test_a_listed_pack_group_prints_its_own_words_and_is_its_proof(self):
        self.put_list(self.listed)
        printed = self.run_printer()
        self.assertEqual(printed.returncode, 0, printed.stderr)
        self.assertEqual(printed.stdout, self.proof)

    def test_a_list_that_names_another_group_leaves_this_one_as_before(self):
        other = self.root / "kernel/profiles/pg-declared/tls"
        other.mkdir()
        (self.root / "profiles/RULE-TERMS-WORDS/pg-declared").mkdir(parents=True)
        shutil.copyfile(self.group.parent / "WORDS.json", self.root / "profiles/RULE-TERMS-WORDS/pg-declared/WORDS.json")
        self.put_list([{"folder": "kernel/profiles/pg-declared/tls",
                        "words": "profiles/RULE-TERMS-WORDS/pg-declared/WORDS.json"}])
        printed = self.run_printer()
        self.assertEqual(printed.returncode, 0, printed.stderr)
        self.assertNotEqual(printed.stdout, self.proof)

    def refusal(self):
        printed = self.run_printer()
        self.assertEqual(printed.returncode, 2, printed.stdout[:200])
        self.assertEqual(printed.stdout, "")
        return printed.stderr

    def test_a_words_path_of_neither_form_is_refused(self):
        self.put_list([{"folder": self.listed[0]["folder"], "words": "kernel/profiles/pg-declared/WORDS.json"}])
        self.assertIn("shape: profiles/RULE-TERMS-WORDS.json.groups[0].words: neither", self.refusal())

    def test_another_packs_words_are_refused(self):
        self.put_list([{"folder": self.listed[0]["folder"],
                        "words": "packs/pg-declared/force-row-security.oppack/WORDS.json"}])
        self.assertIn("neither packs/pg-declared/tls-min-version-12.oppack/WORDS.json", self.refusal())

    def test_an_unsorted_or_twice_listed_group_is_refused(self):
        self.put_list(self.listed * 2)
        self.assertIn("duplicate group path", self.refusal())
        (self.root / "kernel/profiles/pg-declared/a-group").mkdir()
        self.put_list(self.listed + [{"folder": "kernel/profiles/pg-declared/a-group",
                                      "words": "packs/pg-declared/a-group.oppack/WORDS.json"}])
        self.assertIn("groups are not sorted", self.refusal())

    def test_an_unknown_group_folder_is_refused(self):
        self.put_list([{"folder": "kernel/profiles/pg-declared/absent",
                        "words": "packs/pg-declared/absent.oppack/WORDS.json"}] + self.listed)
        self.assertIn("unknown group folder kernel/profiles/pg-declared/absent", self.refusal())

    def test_an_absent_words_file_is_refused(self):
        self.pack_words.unlink()
        self.put_list(self.listed)
        self.assertIn("unreadable: WORDS.json: absent, or no regular file", self.refusal())

    def test_a_listed_group_holding_its_own_words_file_is_refused(self):
        shutil.copyfile(self.pack_words, self.group / "WORDS.json")
        self.put_list(self.listed)
        self.assertIn("the group is listed in profiles/RULE-TERMS-WORDS.json and its folder holds one too",
                      self.refusal())

    def test_a_wrong_schema_is_refused(self):
        self.put_list(self.listed, schema="rule-terms-words/v0")
        self.assertIn("schema must be rule-terms-words/v1", self.refusal())


if __name__ == "__main__":
    unittest.main()
