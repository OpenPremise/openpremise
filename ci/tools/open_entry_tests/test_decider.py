"""Public four-file decisions agree for accepted, refused, and mixed submissions."""
import hashlib
import itertools
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from ci.tools import contributed_admit as public
from ci.tools import open_entry_decider as gate


ROOT = Path(__file__).resolve().parents[3]
TOOLS = ROOT / "ci" / "tools"


def write_files(directory, files):
    for path, raw in files.items():
        target = directory / path
        target.parent.mkdir(exist_ok=True, parents=True)
        target.write_bytes(raw)


def ordinary_files():
    """One ordinary public row, including the optional second reader."""
    pin = hashlib.sha256(b"example distribution").hexdigest()
    statement = "The sample distribution exports the named function."
    fid = public.content_key(pin, statement)
    scope = "library/pypi/sample"
    read = b"The release names the function.\n"
    second = b"The second read agrees with the clause.\n"
    values = {"ROW.json": {"id": fid, "artefact": {"kind": "external", "path": None, "sha": pin},
                           "statement": statement, "scope": scope, "source": "Fixture source",
                           "status": "premised", "proof": None},
              "CITES.json": {"schema": public.CITES_SCHEMA, "premise": fid, "scope": scope,
                             "archive": {"name": "sample-1.0.tgz", "sha256": pin},
                             "cites": [{"clause": "C1", "member": "sample.py", "lines": [1, 2], "sha256": pin}]},
              "RECORD.json": {"schema": public.RECORD_SCHEMA, "premise": fid, "release": "1.0", "clauses": 1,
                              "read": {"path": "READ.txt", "sha256": hashlib.sha256(read).hexdigest()},
                              "second": {"path": "SECOND.txt", "sha256": hashlib.sha256(second).hexdigest()},
                              "not_established": [{"what": "Application behavior", "work": "Read the application."}]},
              "READ.txt": read, "SECOND.txt": second}
    return {f"contributed/{fid}/{name}": raw if isinstance(raw, bytes) else public.canonical(raw)
            for name, raw in values.items()}


class PortableDecision(unittest.TestCase):
    def setUp(self):
        space = tempfile.TemporaryDirectory()
        self.addCleanup(space.cleanup)
        self.space = Path(space.name).resolve()
        self.repo = self.space / "repo"
        self.repo.mkdir()
        self.git("init", "-q")
        self.git("config", "user.name", "Contributor")
        self.git("config", "user.email", "contributor@example.invalid")
        self.git("config", "commit.gpgsign", "false")
        self.git("config", "core.hooksPath", os.devnull)
        write_files(self.repo, {p: (ROOT / p).read_bytes() for p in (public.FINITE_SOURCE, public.FINITE_REGISTRATION)})
        write_files(self.repo, {"premises/PREMISES.json": public.canonical({"premises": [public.finite_row()]})})
        self.base = self.commit("Register finite route model")
        self.files = gate.public_files()

    def git(self, *args):
        return subprocess.check_output(["git", "-C", str(self.repo), *args], text=True).strip()

    def commit(self, message):
        self.git("add", "-A")
        self.git("commit", "-qm", message)
        return self.git("rev-parse", "HEAD")

    def assert_parity(self, files, reason=None, base=None):
        write_files(self.repo, files)
        head = self.commit("Submit evidence")
        base = base or self.base
        report = self.space / ("receipt-" + head + ".json")
        argv = ["--repo", str(self.repo), "--base", base, "--head", head]
        result = subprocess.run([sys.executable, "-I", "-S", "-B", str(TOOLS / "contributed_admit.py"),
                                 "admit", *argv, "--out", str(report)], capture_output=True)
        self.assertIn(result.returncode, (0, 1), result.stderr.decode())
        e2 = json.loads(report.read_bytes())
        public_result = subprocess.run([sys.executable, "-I", "-B", str(TOOLS / "open_entry_decider.py"),
                                        "admit", *argv], capture_output=True)
        self.assertEqual(public_result.returncode, result.returncode, public_result.stderr.decode())
        entry = json.loads(public_result.stdout)
        self.assertEqual(e2["admit"], reason is None, e2)
        if reason is None:
            self.assertEqual(entry["decision"], "ADMITTED")
            self.assertEqual(sorted(files), entry["paths"])
        else:
            self.assertEqual(e2["refused"][0]["code"], reason, e2)
            self.assertEqual((entry["reason"], entry["path"]), (reason, e2["refused"][0]["at"]))

    def test_registered_worktree_of_installed_tool(self):
        checkout = self.space / "linked"
        self.git("worktree", "add", "--detach", str(checkout), self.base)
        self.assertEqual(gate.admission_store(checkout, checkout), self.repo / ".git")
        self.assertEqual(gate.admission_store(checkout, self.repo), checkout)
        pointer = (checkout / ".git").read_text().removeprefix("gitdir: ").strip()
        Path(pointer, "gitdir").write_text(str(self.repo / ".git") + "\n")
        with self.assertRaisesRegex(gate.Refused, "invalid_worktree_registration"):
            gate.admission_store(checkout, checkout)

    def test_prepare_and_derived_w3_bytes(self):
        result = gate.prepare(self.repo, "route-access", "true,true,false,true")
        self.assertEqual(result["paths"], sorted(self.files))
        self.assertEqual(self.files, {p: (self.repo / p).read_bytes() for p in result["paths"]})
        digests = {gate.digest(raw) for raw in gate.project(self.files).values()}
        self.assertEqual(digests, {"e1c2509648067f088475ac48082c46ba64ac40d6ebfb0c2f2f479c8337965755",
                                  "2a0c5e2507a4ecd92affa6036397783541ec53c9b32601c7315904302a65cd25",
                                  "f86392fa9a5d9af7827f90d66d43fdf6ae190abb3d5f0004a1ed82538ceac7ab"})
        self.assert_parity(self.files)

    def test_all_sixteen_certificates(self):
        for outputs in itertools.product((False, True), repeat=4):
            files = gate.public_files(list(outputs))
            if list(outputs) == public.finite_outputs():
                self.assertEqual(len(gate.project(files)), 3)
            else:
                with self.assertRaisesRegex(gate.Refused, "finite_model_counterexample"):
                    gate.project(files)

    def test_rejects_constant_model_in_both_deciders(self):
        self.assert_parity(gate.public_files([True] * 4), "finite_model_counterexample")

    def test_universal_statement_required(self):
        path = gate.PREFIX + "RECORD.json"
        record = json.loads(self.files[path])
        record["certificate"] = "theorem proposed : True := True.intro\n"
        self.files[path] = public.canonical(record)
        self.assert_parity(self.files, "theorem_signature_mismatch")

    def test_witness_must_be_a_boolean_model(self):
        path = gate.PREFIX + "CITES.json"
        cites = json.loads(self.files[path])
        cites["contradiction"][0][0] = 1
        self.files[path] = public.canonical(cites)
        self.assert_parity(self.files, "witness_contract_mismatch")

    def test_missing_contradiction(self):
        path = gate.PREFIX + "CITES.json"
        cites = json.loads(self.files[path])
        del cites["contradiction"]
        self.files[path] = public.canonical(cites)
        self.assert_parity(self.files, "missing_contradiction_twin")

    def test_rejects_changed_base_definition(self):
        (self.repo / public.FINITE_SOURCE).write_bytes(b"-- another definition\n")
        self.assert_parity(self.files, "finite_unregistered", self.commit("Change protected definition"))

    def test_rejects_changed_base_ledger_row(self):
        row = public.finite_row()
        row["statement"] += " "
        write_files(self.repo, {"premises/PREMISES.json": public.canonical({"premises": [row]})})
        self.assert_parity(self.files, "finite_unregistered", self.commit("Change registered statement"))

    def test_rejects_changed_registered_policy(self):
        (self.repo / public.FINITE_REGISTRATION).write_bytes(b"{}\n")
        self.assert_parity(self.files, "finite_unregistered", self.commit("Change registered policy"))

    def test_rejects_rogue_sixth_filename(self):
        self.files[gate.PREFIX + "OPEN-ENTRY.json"] = b"{}\n"
        self.assert_parity(self.files, "file_name")

    def test_preserves_ordinary_only(self):
        self.assert_parity(ordinary_files())

    def test_accepts_mixed_library_and_finite_rows(self):
        self.assert_parity({**self.files, **ordinary_files()})

    def test_protected_change_and_modes_refused(self):
        self.files["ci/other.py"] = b"# fixture\n"
        self.assert_parity(self.files, "changed_outside")

    def test_symlink_refused(self):
        name = gate.PREFIX + "READ.txt"
        path = self.repo / name
        path.parent.mkdir(parents=True)
        path.symlink_to("scope.txt")
        del self.files[name]
        self.assert_parity(self.files, "entry_kind")


if __name__ == "__main__":
    unittest.main()
