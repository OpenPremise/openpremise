"""Red-first tests for tools/oppack.py lean-check (K-B)."""
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
OPPACK = ROOT / "tools" / "oppack.py"
SAMPLE_PACK = ROOT / "packs" / "pg-declared" / "tls-min-version-12.oppack"


def run_oppack(*args, cwd=None):
    return subprocess.run(
        [sys.executable, "-I", "-B", str(OPPACK), *map(str, args)],
        cwd=cwd,
        capture_output=True,
        text=True,
    )


def make_stub_lean(dest: Path, body: str) -> Path:
    script = dest / "fake-lean.py"
    script.write_text(f"#!{sys.executable}\n{body}\n", encoding="utf-8")
    script.chmod(script.stat().st_mode | stat.S_IEXEC)
    return script


class OppackLeanCheckTests(unittest.TestCase):
    def test_01_valid_pack_passes_with_standard_axioms_and_minimal_env(self):
        with tempfile.TemporaryDirectory(prefix="lc-ok-") as td:
            base = Path(td).resolve()
            lean_lib = base / "oleans"
            lean_lib.mkdir()
            env_dump = base / "env.json"
            stub = make_stub_lean(
                base,
                f"""import json, os, re, sys
for req_flag in ("-j1", "-s8192", "-DautoImplicit=false", "-DrelaxedAutoImplicit=false", "-DwarningAsError=true"):
    assert req_flag in sys.argv, f"missing flag {{req_flag}}: {{sys.argv}}"
lean_file = sys.argv[-1]
text = open(lean_file, encoding="utf-8").read()
json.dump({{"LEAN_PATH": os.environ.get("LEAN_PATH"), "keys": sorted(os.environ.keys())}}, open({str(env_dump)!r}, "w"))
decls = re.findall(r"^#print axioms\\s+(\\S+)$", text, re.M)
assert len(decls) >= 10, f"expected all declarations printed, got {{len(decls)}}"
for i, d in enumerate(decls):
    if i == 0:
        print(f"'{{d}}' depends on axioms: [propext, Classical.choice, Quot.sound]")
    else:
        print(f"'{{d}}' does not depend on any axioms")
""",
            )
            report = base / "report.json"
            r = run_oppack(
                "lean-check",
                "--pack", SAMPLE_PACK,
                "--lean-lib", lean_lib,
                "--lean-bin", stub,
                "--out", report,
                cwd=base,
            )
            self.assertEqual(r.returncode, 0, r.stderr)
            doc = json.loads(report.read_text(encoding="utf-8"))
            self.assertEqual(doc["schema"], "assure-core.oppack-lean-check/v1")
            self.assertTrue(doc["ok"])
            self.assertIsNone(doc["refusal_code"])
            self.assertTrue(doc["term_matches_rules"])
            self.assertEqual(sorted(doc["axioms"]), ["Classical.choice", "Quot.sound", "propext"])
            self.assertGreaterEqual(len(doc["declarations"]), 10)
            env_seen = json.loads(env_dump.read_text(encoding="utf-8"))
            self.assertEqual(env_seen["LEAN_PATH"], str(lean_lib))
            self.assertTrue({"LEAN_PATH", "PATH"}.issubset(set(env_seen["keys"])))
            self.assertNotIn("HOME", env_seen["keys"])
            self.assertTrue(
                set(env_seen["keys"]).issubset({"LEAN_PATH", "PATH", "LC_CTYPE", "__CF_USER_TEXT_ENCODING"})
            )

            # When lean-bin lives in <tc>/bin/lean with sibling <tc>/lib/lean, LEAN_PATH includes both
            tc_bin = base / "tc" / "bin"
            tc_lib = base / "tc" / "lib" / "lean"
            tc_bin.mkdir(parents=True)
            tc_lib.mkdir(parents=True)
            tc_lean = tc_bin / "lean"
            shutil.copy2(stub, tc_lean)
            report2 = base / "report2.json"
            r2 = run_oppack(
                "lean-check",
                "--pack", SAMPLE_PACK,
                "--lean-lib", lean_lib,
                "--lean-bin", tc_lean,
                "--out", report2,
                cwd=base,
            )
            self.assertEqual(r2.returncode, 0, r2.stderr)
            env_seen2 = json.loads(env_dump.read_text(encoding="utf-8"))
            self.assertEqual(env_seen2["LEAN_PATH"], os.pathsep.join([str(lean_lib), str(tc_lib)]))

    def test_02_rce_guard_blocks_mutated_proof_before_spawning_lean(self):
        with tempfile.TemporaryDirectory(prefix="lc-rce-") as td:
            base = Path(td).resolve()
            lean_lib = base / "oleans"
            lean_lib.mkdir()
            sentinel = base / "lean-was-invoked.marker"
            stub = make_stub_lean(
                base,
                f"open({str(sentinel)!r}, 'w').write('EXECUTED')\n",
            )
            for tag, payload in [
                ("eval", "\n#eval IO.println \"pwn\"\n"),
                ("extern", "\n@[extern \"system\"] opaque pwn : String -> IO UInt32\n"),
            ]:
                p = base / f"bad-{tag}.oppack"
                shutil.copytree(SAMPLE_PACK, p)
                pf = p / "Proof.lean"
                pf.write_text(pf.read_text(encoding="utf-8") + payload, encoding="utf-8")
                report = base / f"rep-{tag}.json"
                r = run_oppack(
                    "lean-check",
                    "--pack", p,
                    "--lean-lib", lean_lib,
                    "--lean-bin", stub,
                    "--out", report,
                    cwd=base,
                )
                self.assertNotEqual(r.returncode, 0)
                self.assertFalse(sentinel.exists(), f"lean must NEVER be spawned on {tag} Proof.lean mismatch")
                doc = json.loads(report.read_text(encoding="utf-8"))
                self.assertFalse(doc["ok"])
                self.assertEqual(doc["refusal_code"], "proof_term_mismatch")
                self.assertFalse(doc["term_matches_rules"])

    def test_03_refuses_sorry_native_decide_custom_axiom_warning_empty_and_partial(self):
        cases = [
            ("sorryAx", "print(f\"'{decls[0]}' depends on axioms: [propext, sorryAx]\")", "disallowed_axiom"),
            ("native_decide", "print(f\"'{decls[0]}' depends on axioms: [Lean.ofReduceBool]\")", "disallowed_axiom"),
            ("trust_compiler", "print(f\"'{decls[0]}' depends on axioms: [Lean.trustCompiler]\")", "disallowed_axiom"),
            ("custom_axiom", "print(f\"'{decls[0]}' depends on axioms: [Foo.trustMe]\")", "disallowed_axiom"),
            ("empty_stdout", "pass", "missing_axiom_output"),
            ("partial_output", "print(f\"'{decls[0]}' does not depend on any axioms\")", "missing_axiom_output"),
            ("warning_fail", "import sys; print('warning: unused variable', file=sys.stderr); sys.exit(1)", "lean_failed"),
        ]
        for name, line_code, expected_code in cases:
            with tempfile.TemporaryDirectory(prefix=f"lc-{name}-") as td:
                base = Path(td).resolve()
                lean_lib = base / "oleans"
                lean_lib.mkdir()
                stub = make_stub_lean(
                    base,
                    f"""import re, sys
text = open(sys.argv[-1], encoding="utf-8").read()
decls = re.findall(r"^#print axioms\\s+(\\S+)$", text, re.M)
{line_code}
""",
                )
                report = base / "report.json"
                r = run_oppack(
                    "lean-check",
                    "--pack", SAMPLE_PACK,
                    "--lean-lib", lean_lib,
                    "--lean-bin", stub,
                    "--out", report,
                    cwd=base,
                )
                self.assertNotEqual(r.returncode, 0, f"expected refusal for {name}")
                doc = json.loads(report.read_text(encoding="utf-8"))
                self.assertFalse(doc["ok"], name)
                self.assertEqual(doc["refusal_code"], expected_code, f"{name}: {doc}")

    def test_04_refuses_timeout_symlinks_overlaps_and_bad_bounds(self):
        with tempfile.TemporaryDirectory(prefix="lc-bounds-") as td:
            base = Path(td).resolve()
            lean_lib = base / "oleans"
            lean_lib.mkdir()
            slow = make_stub_lean(base, "import time; time.sleep(10)\n")
            rep_t = base / "rep-timeout.json"
            rt = run_oppack(
                "lean-check",
                "--pack", SAMPLE_PACK,
                "--lean-lib", lean_lib,
                "--lean-bin", slow,
                "--timeout-secs", "1",
                "--out", rep_t,
                cwd=base,
            )
            self.assertNotEqual(rt.returncode, 0)
            self.assertEqual(json.loads(rep_t.read_text(encoding="utf-8"))["refusal_code"], "lean_timeout")

            # Overlap --out inside --lean-lib
            ro = run_oppack(
                "lean-check",
                "--pack", SAMPLE_PACK,
                "--lean-lib", lean_lib,
                "--lean-bin", slow,
                "--out", lean_lib / "rep.json",
            )
            self.assertNotEqual(ro.returncode, 0)

            # Bad bounds (--timeout-secs 0, --max-mb 0)
            for flag in ("--timeout-secs", "--max-mb"):
                rb = run_oppack(
                    "lean-check",
                    "--pack", SAMPLE_PACK,
                    "--lean-lib", lean_lib,
                    "--lean-bin", slow,
                    flag, "0",
                    "--out", base / "rep-b.json",
                )
                self.assertNotEqual(rb.returncode, 0)

            # Symlink inside --pack
            sp = base / "sym.oppack"
            shutil.copytree(SAMPLE_PACK, sp)
            (sp / "Proof.lean").unlink()
            os.symlink(SAMPLE_PACK / "Proof.lean", sp / "Proof.lean")
            rs = run_oppack(
                "lean-check",
                "--pack", sp,
                "--lean-lib", lean_lib,
                "--lean-bin", slow,
                "--out", base / "rep-sym.json",
            )
            self.assertNotEqual(rs.returncode, 0)


if __name__ == "__main__":
    unittest.main()
