"""Red-first tests for tools/oppack.py kit-build and lay-kit (K-D and K-A)."""
import hashlib
import json
import os
from pathlib import Path
import shutil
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


def clone_private_pack(dest_parent: Path, slug: str = "acme-tls-extra") -> Path:
    """Clone a real pg-declared pack into a non-colliding external private pack directory."""
    pack_dir = dest_parent / f"{slug}.oppack"
    shutil.copytree(SAMPLE_PACK, pack_dir)
    slug_u = slug.replace("-", "_")
    group = f"pack-{slug}"
    obligation = f"PACK.{slug}.tls-extra"
    ak_map = {
        "pda.tls_min12_part": f"pda.pack_{slug_u}_part",
        "pda.tls_min12_answer": f"pda.pack_{slug_u}_answer",
    }
    rule_map = {
        "tls_min12_protocol": f"pack.{slug}.protocol",
        "tls_min12_release": f"pack.{slug}.release",
        "tls_min12_answer": f"pack.{slug}.answer",
    }
    stem = "PgDeclared" + "".join(p[:1].upper() + p[1:] for p in slug.split("-")) + "Rules"

    m = json.loads((pack_dir / "OPPACK.json").read_text(encoding="utf-8"))
    m["pack_id"] = slug
    m["group"] = group
    m["obligation"] = obligation
    m["term"] = f"profiles/{stem}.lean"
    m["proof_module"] = f"profiles.{stem}"
    (pack_dir / "OPPACK.json").write_text(json.dumps(m, indent=1) + "\n", encoding="utf-8")

    kinds = json.loads((pack_dir / "KINDS.json").read_text(encoding="utf-8"))
    for k in kinds["answers"]["kinds"]:
        if k["id"] in ak_map:
            k["id"] = ak_map[k["id"]]
    kinds["answers"]["name"] = f"pda_{slug_u}_answers"
    kinds["answers"]["lean"] = f"Pda{''.join(p[:1].upper() + p[1:] for p in slug.split('-'))}Answers"
    raw_kinds = json.dumps(kinds, indent=1) + "\n"
    raw_kinds = raw_kinds.replace("PG-TLS-MINIMUM-VERSION", obligation)
    (pack_dir / "KINDS.json").write_text(raw_kinds, encoding="utf-8")

    claims = json.loads((pack_dir / "CLAIMS.json").read_text(encoding="utf-8"))
    claims["line"]["obligation_id"] = obligation
    claims["line"]["answer_kind"] = ak_map[claims["line"]["answer_kind"]]
    claims["line"]["answer_rule"] = rule_map[claims["line"]["answer_rule"]]
    claims["line"]["theorem"] = None
    if not claims["line"].get("unproved"):
        claims["line"]["unproved"] = [
            {
                "what": "Private pack rule has no semantic equivalence theorem.",
                "work": "Prove equivalence of this private rule to runtime behaviour.",
            }
        ]
    claims["line"].pop("authority", None)
    for r in claims["rules"]:
        if r["rule_id"] in rule_map:
            r["rule_id"] = rule_map[r["rule_id"]]
        if r["emit"] in ak_map:
            r["emit"] = ak_map[r["emit"]]
        r["input_kind"] = [ak_map.get(k, k) for k in r["input_kind"]]
    raw_claims = json.dumps(claims, indent=1) + "\n"
    raw_claims = raw_claims.replace("PG-TLS-MINIMUM-VERSION", obligation)
    for old_ak, new_ak in ak_map.items():
        raw_claims = raw_claims.replace(old_ak, new_ak)
    for old_r, new_r in rule_map.items():
        raw_claims = raw_claims.replace(old_r, new_r)
    (pack_dir / "CLAIMS.json").write_text(raw_claims, encoding="utf-8")

    words_doc = json.loads((pack_dir / "WORDS.json").read_text(encoding="utf-8"))
    for entry in words_doc.get("answer_kinds", []):
        if entry["kind"] in ak_map:
            entry["kind"] = ak_map[entry["kind"]]
    raw_words = json.dumps(words_doc, indent=1) + "\n"
    raw_words = raw_words.replace("PG-TLS-MINIMUM-VERSION", obligation)
    (pack_dir / "WORDS.json").write_text(raw_words, encoding="utf-8")
    return pack_dir


class OppackKitTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls._td = tempfile.TemporaryDirectory(prefix="test-oppack-kit-")
        cls.tmp = Path(cls._td.name).resolve()
        cls.kit = cls.tmp / "release-kit"
        r = run_oppack("kit-build", "--repo", ROOT, "--out", cls.kit)
        cls.build_result = r

    @classmethod
    def tearDownClass(cls):
        cls._td.cleanup()

    def test_01_kit_build_produces_sealed_kit_and_profiles_json(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        rk = json.loads((self.kit / "RELEASE-KIT.json").read_text(encoding="utf-8"))
        self.assertEqual(rk["schema"], "assure-core.release-kit/v1")
        self.assertEqual(rk["profile_count"], 10)
        self.assertIn("PROFILES.json", rk["files"])
        self.assertIn("BUILT-MAKERS.json", rk["files"])
        expected_profiles = run_oppack("profiles", "--repo", ROOT)
        self.assertEqual(expected_profiles.returncode, 0, expected_profiles.stderr)
        self.assertEqual(
            (self.kit / "PROFILES.json").read_bytes(),
            expected_profiles.stdout.encode("ascii"),
        )
        for rel, meta in rk["files"].items():
            data = (self.kit / rel).read_bytes()
            self.assertEqual(len(data), meta["bytes"])
            self.assertEqual(hashlib.sha256(data).hexdigest(), meta["sha256"])

    def test_02_lay_kit_zero_packs_and_private_pack_deterministic(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-ok-") as td:
            base = Path(td).resolve()
            # Zero packs laid with cwd outside repo
            out_empty = base / "pinned-empty"
            seal_empty = base / "empty-seal.json"
            r0 = run_oppack(
                "lay-kit",
                "--kit", self.kit,
                "--profile", "pg-declared",
                "--served", "yes",
                "--out", out_empty,
                "--seal", seal_empty,
                cwd=base,
            )
            self.assertEqual(r0.returncode, 0, r0.stderr)
            m0 = json.loads((out_empty / "MANIFEST.json").read_text(encoding="utf-8"))
            self.assertEqual(m0["schema"], "assure-core.check.pinned/v2")
            self.assertEqual(len(m0), 19)
            self.assertTrue(m0["served"])
            s0 = json.loads(seal_empty.read_text(encoding="utf-8"))
            self.assertEqual(s0["schema"], "assure-core.oppack-lay/v1")
            self.assertEqual(s0["packs"], [])

            # Private pack via --packs-dir and repeatable --pack-dir give byte-identical output
            packs_dir = base / "packs"
            packs_dir.mkdir()
            pack_a = clone_private_pack(packs_dir, "acme-tls-extra")
            out_a = base / "pinned-a"
            seal_a = base / "seal-a.json"
            ra = run_oppack(
                "lay-kit",
                "--kit", self.kit,
                "--profile", "pg-declared",
                "--served", "yes",
                "--packs-dir", packs_dir,
                "--out", out_a,
                "--seal", seal_a,
                cwd=base,
            )
            self.assertEqual(ra.returncode, 0, ra.stderr)
            out_b = base / "pinned-b"
            seal_b = base / "seal-b.json"
            rb = run_oppack(
                "lay-kit",
                "--kit", self.kit,
                "--profile", "pg-declared",
                "--served", "yes",
                "--pack-dir", pack_a,
                "--out", out_b,
                "--seal", seal_b,
                cwd=base,
            )
            self.assertEqual(rb.returncode, 0, rb.stderr)
            self.assertEqual(
                (out_a / "MANIFEST.json").read_bytes(),
                (out_b / "MANIFEST.json").read_bytes(),
            )
            self.assertEqual(seal_a.read_bytes(), seal_b.read_bytes())
            # --served no also works
            out_no = base / "pinned-no"
            rno = run_oppack(
                "lay-kit",
                "--kit", self.kit,
                "--profile", "pg-declared",
                "--served", "no",
                "--pack-dir", pack_a,
                "--out", out_no,
                cwd=base,
            )
            self.assertEqual(rno.returncode, 0, rno.stderr)
            self.assertFalse(json.loads((out_no / "MANIFEST.json").read_text(encoding="utf-8"))["served"])
            # Non-overlapping sibling name (<kit>-sibling) must be accepted (no naive prefix bug)
            sib = self.tmp / "release-kit-sibling-out"
            try:
                rsib = run_oppack(
                    "lay-kit",
                    "--kit", self.kit,
                    "--profile", "pg-declared",
                    "--served", "yes",
                    "--out", sib,
                    cwd=base,
                )
                self.assertEqual(rsib.returncode, 0, rsib.stderr)
            finally:
                if sib.exists():
                    shutil.rmtree(sib)

    def test_03_refuses_tampered_kit_and_unlisted_extra_file(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-tamper-") as td:
            base = Path(td).resolve()
            bad_kit = base / "kit-copy"
            shutil.copytree(self.kit, bad_kit)
            # 1. Tamper 1 byte in PROFILES.json
            pf = bad_kit / "PROFILES.json"
            pf.write_bytes(pf.read_bytes() + b" ")
            out1 = base / "out1"
            r1 = run_oppack("lay-kit", "--kit", bad_kit, "--profile", "pg-declared", "--served", "yes", "--out", out1)
            self.assertNotEqual(r1.returncode, 0)
            self.assertFalse(out1.exists())

            # 2. Restore PROFILES.json and add unlisted extra nested file
            shutil.copy2(self.kit / "PROFILES.json", pf)
            extra = bad_kit / "nested" / "evil.json"
            extra.parent.mkdir()
            extra.write_text("{}\n", encoding="utf-8")
            out2 = base / "out2"
            r2 = run_oppack("lay-kit", "--kit", bad_kit, "--profile", "pg-declared", "--served", "yes", "--out", out2)
            self.assertNotEqual(r2.returncode, 0)
            self.assertFalse(out2.exists())

    def test_04_refuses_symlinks_overlaps_bounds_and_wrong_stack(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-sec-") as td:
            base = Path(td).resolve()
            # Overlap with kit
            r_ov = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--out", self.kit / "sub"
            )
            self.assertNotEqual(r_ov.returncode, 0)

            # Invalid --max-packs (0 and 65)
            for bad_max in ("0", "-1", "65"):
                out_m = base / f"out-m-{bad_max}"
                rm = run_oppack(
                    "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                    "--max-packs", bad_max, "--out", out_m,
                )
                self.assertNotEqual(rm.returncode, 0)
                self.assertFalse(out_m.exists())

            # Exceeding --max-packs
            pdir = base / "packs"
            pdir.mkdir()
            clone_private_pack(pdir, "acme-one")
            clone_private_pack(pdir, "acme-two")
            out_cap = base / "out-cap"
            rcap = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                "--packs-dir", pdir, "--max-packs", "1", "--out", out_cap,
            )
            self.assertNotEqual(rcap.returncode, 0)
            self.assertFalse(out_cap.exists())

            # Symlink inside pack
            spack = clone_private_pack(base / "sympacks", "acme-sym")
            (spack / "WORDS.json").unlink()
            os.symlink(SAMPLE_PACK / "WORDS.json", spack / "WORDS.json")
            out_sym = base / "out-sym"
            rsym = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                "--pack-dir", spack, "--out", out_sym,
            )
            self.assertNotEqual(rsym.returncode, 0)
            self.assertFalse(out_sym.exists())

            # Wrong stack (pg-declared pack laid under python/django)
            wpack = clone_private_pack(base / "wrong", "acme-wrong")
            out_w = base / "out-w"
            rw = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "python/django", "--served", "yes",
                "--pack-dir", wpack, "--out", out_w,
            )
            self.assertNotEqual(rw.returncode, 0)
            self.assertFalse(out_w.exists())

            # Over-1MiB file inside pack
            bpack = clone_private_pack(base / "big", "acme-big")
            (bpack / "Proof.lean").write_bytes(b" " * (1024 * 1024 + 5))
            out_b = base / "out-b"
            rb = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                "--pack-dir", bpack, "--out", out_b,
            )
            self.assertNotEqual(rb.returncode, 0)
            self.assertFalse(out_b.exists())

    def test_05_refuses_shadowing_theorem_authority_unfooted_and_policy_drift(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-guard-") as td:
            base = Path(td).resolve()

            # 1. Native obligation collision (SU-1)
            p1 = clone_private_pack(base / "c1", "acme-c1")
            m1 = json.loads((p1 / "OPPACK.json").read_text(encoding="utf-8"))
            c1 = json.loads((p1 / "CLAIMS.json").read_text(encoding="utf-8"))
            m1["obligation"] = "SU-1"
            c1["line"]["obligation_id"] = "SU-1"
            (p1 / "OPPACK.json").write_text(json.dumps(m1, indent=1) + "\n", encoding="utf-8")
            (p1 / "CLAIMS.json").write_text(json.dumps(c1, indent=1) + "\n", encoding="utf-8")
            r1 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p1, "--out", base / "o1")
            self.assertNotEqual(r1.returncode, 0)
            self.assertFalse((base / "o1").exists())

            # 2. theorem != null refused
            p2 = clone_private_pack(base / "c2", "acme-c2")
            c2 = json.loads((p2 / "CLAIMS.json").read_text(encoding="utf-8"))
            c2["line"]["theorem"] = {"file": "profiles/Fake.lean", "name": "Fake.thm", "statement_sha256": "0" * 64}
            (p2 / "CLAIMS.json").write_text(json.dumps(c2, indent=1) + "\n", encoding="utf-8")
            r2 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p2, "--out", base / "o2")
            self.assertNotEqual(r2.returncode, 0)
            self.assertFalse((base / "o2").exists())

            # 3. empty unproved refused
            p3 = clone_private_pack(base / "c3", "acme-c3")
            c3 = json.loads((p3 / "CLAIMS.json").read_text(encoding="utf-8"))
            c3["line"]["unproved"] = []
            (p3 / "CLAIMS.json").write_text(json.dumps(c3, indent=1) + "\n", encoding="utf-8")
            r3 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p3, "--out", base / "o3")
            self.assertNotEqual(r3.returncode, 0)
            self.assertFalse((base / "o3").exists())

            # 4. authority != null refused
            p4 = clone_private_pack(base / "c4", "acme-c4")
            c4 = json.loads((p4 / "CLAIMS.json").read_text(encoding="utf-8"))
            c4["line"]["authority"] = {"source": "vendor"}
            (p4 / "CLAIMS.json").write_text(json.dumps(c4, indent=1) + "\n", encoding="utf-8")
            r4 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p4, "--out", base / "o4")
            self.assertNotEqual(r4.returncode, 0)
            self.assertFalse((base / "o4").exists())

            # 5. Policy mutation refused
            p5 = clone_private_pack(base / "c5", "acme-c5")
            c5 = json.loads((p5 / "CLAIMS.json").read_text(encoding="utf-8"))
            c5["profile"]["answer_words_carried"] = True
            (p5 / "CLAIMS.json").write_text(json.dumps(c5, indent=1) + "\n", encoding="utf-8")
            r5 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p5, "--out", base / "o5")
            self.assertNotEqual(r5.returncode, 0)
            self.assertFalse((base / "o5").exists())

            # 6. Duplicate JSON key refused
            p6 = clone_private_pack(base / "c6", "acme-c6")
            raw = (p6 / "OPPACK.json").read_text(encoding="utf-8")
            (p6 / "OPPACK.json").write_text(raw.replace('"schema":', '"schema": "x", "schema":', 1), encoding="utf-8")
            r6 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p6, "--out", base / "o6")
            self.assertNotEqual(r6.returncode, 0)
            self.assertFalse((base / "o6").exists())

            # 7. Private premise outside kit footings refused
            p7 = clone_private_pack(base / "c7", "acme-c7")
            m7 = json.loads((p7 / "OPPACK.json").read_text(encoding="utf-8"))
            c7 = json.loads((p7 / "CLAIMS.json").read_text(encoding="utf-8"))
            fake_pid = "f" * 64
            m7["premises"] = sorted(set(m7["premises"] + [fake_pid]))
            c7["line"]["premise_ids"] = sorted(set(c7["line"]["premise_ids"] + [fake_pid]))
            (p7 / "OPPACK.json").write_text(json.dumps(m7, indent=1) + "\n", encoding="utf-8")
            (p7 / "CLAIMS.json").write_text(json.dumps(c7, indent=1) + "\n", encoding="utf-8")
            r7 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p7, "--out", base / "o7")
            self.assertNotEqual(r7.returncode, 0)
            self.assertFalse((base / "o7").exists())

            # 8. Peer pack collision (two private packs claiming same obligation) refused
            p8a = clone_private_pack(base / "c8", "acme-peer-a")
            p8b = clone_private_pack(base / "c8", "acme-peer-b")
            m8b = json.loads((p8b / "OPPACK.json").read_text(encoding="utf-8"))
            c8b = json.loads((p8b / "CLAIMS.json").read_text(encoding="utf-8"))
            m8b["obligation"] = "PACK.acme-peer-a.tls-extra"
            c8b["line"]["obligation_id"] = "PACK.acme-peer-a.tls-extra"
            (p8b / "OPPACK.json").write_text(json.dumps(m8b, indent=1) + "\n", encoding="utf-8")
            (p8b / "CLAIMS.json").write_text(json.dumps(c8b, indent=1) + "\n", encoding="utf-8")
            r8 = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                "--pack-dir", p8a, "--pack-dir", p8b, "--out", base / "o8",
            )
            self.assertNotEqual(r8.returncode, 0)
            self.assertFalse((base / "o8").exists())

            # 9. Native WORDS.json drift refused
            p9 = clone_private_pack(base / "c9", "acme-c9")
            w9 = json.loads((p9 / "WORDS.json").read_text(encoding="utf-8"))
            w9["words"] = list(w9["words"]) + ["custom_extra_word"]
            w9["readings"] = list(w9["readings"]) + [{"word": "custom_extra_word", "reading": "holds"}]
            (p9 / "WORDS.json").write_text(json.dumps(w9, indent=1) + "\n", encoding="utf-8")
            r9 = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p9, "--out", base / "o9")
            self.assertNotEqual(r9.returncode, 0)
            self.assertFalse((base / "o9").exists())

    def test_06_lay_kit_stamps_pack_provenance_and_enforces_namespaces(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-prov-") as td:
            base = Path(td).resolve()
            pack_ok = clone_private_pack(base / "ok", "acme-prov")
            out_ok = base / "pinned-ok"
            seal_ok = base / "seal-ok.json"
            rok = run_oppack(
                "lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes",
                "--pack-dir", pack_ok, "--out", out_ok, "--seal", seal_ok,
            )
            self.assertEqual(rok.returncode, 0, rok.stderr)
            seal = json.loads(seal_ok.read_text(encoding="utf-8"))
            self.assertEqual(len(seal["packs"]), 1)
            expected_pack = {
                "origin": "private_pack",
                "pack_id": "acme-prov",
                "pack_sha256": seal["packs"][0]["pack_sha256"],
            }
            manifest = json.loads((out_ok / "MANIFEST.json").read_text(encoding="utf-8"))
            answer_table = json.loads((out_ok / manifest["answer_table"]["file"]).read_text(encoding="utf-8"))
            native_lines = [ln for ln in answer_table["lines"] if ln["obligation_id"] != "PACK.acme-prov.tls-extra"]
            priv_lines = [ln for ln in answer_table["lines"] if ln["obligation_id"] == "PACK.acme-prov.tls-extra"]
            self.assertEqual(len(priv_lines), 1)
            self.assertGreater(len(native_lines), 0)
            self.assertEqual(priv_lines[0].get("pack"), expected_pack)
            for nln in native_lines:
                self.assertNotIn("pack", nln)

            # 1. Group without pack- prefix refused
            p_grp = clone_private_pack(base / "bad-grp", "acme-grp")
            m = json.loads((p_grp / "OPPACK.json").read_text(encoding="utf-8"))
            m["group"] = "acme-grp"
            (p_grp / "OPPACK.json").write_text(json.dumps(m, indent=1) + "\n", encoding="utf-8")
            r = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p_grp, "--out", base / "o-grp")
            self.assertNotEqual(r.returncode, 0)
            self.assertFalse((base / "o-grp").exists())

            # 2. Obligation outside PACK.<slug>.* refused
            p_ob = clone_private_pack(base / "bad-ob", "acme-ob")
            for fn in ("OPPACK.json", "KINDS.json", "CLAIMS.json", "WORDS.json"):
                fp = p_ob / fn
                fp.write_text(fp.read_text(encoding="utf-8").replace("PACK.acme-ob.tls-extra", "custom.ob"), encoding="utf-8")
            r = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p_ob, "--out", base / "o-ob")
            self.assertNotEqual(r.returncode, 0)
            self.assertFalse((base / "o-ob").exists())

            # 3. Rule id outside pack.<slug>.* refused
            p_rule = clone_private_pack(base / "bad-rule", "acme-rule")
            cf = p_rule / "CLAIMS.json"
            cf.write_text(cf.read_text(encoding="utf-8").replace("pack.acme-rule.answer", "custom_rule_answer"), encoding="utf-8")
            r = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p_rule, "--out", base / "o-rule")
            self.assertNotEqual(r.returncode, 0)
            self.assertFalse((base / "o-rule").exists())

            # 4. Answer kind outside <prefix>.pack_<slug_u>_* refused
            p_ak = clone_private_pack(base / "bad-ak", "acme-ak")
            for fn in ("KINDS.json", "CLAIMS.json", "WORDS.json"):
                fp = p_ak / fn
                fp.write_text(fp.read_text(encoding="utf-8").replace("pda.pack_acme_ak_answer", "pda.custom_answer"), encoding="utf-8")
            r = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p_ak, "--out", base / "o-ak")
            self.assertNotEqual(r.returncode, 0)
            self.assertFalse((base / "o-ak").exists())

            # 5. Pre-forged "pack" key in private CLAIMS.json refused
            p_forge = clone_private_pack(base / "bad-forge", "acme-forge")
            cd = json.loads((p_forge / "CLAIMS.json").read_text(encoding="utf-8"))
            cd["line"]["pack"] = {
                "origin": "private_pack",
                "pack_id": "acme-forge",
                "pack_sha256": "0" * 64,
            }
            (p_forge / "CLAIMS.json").write_text(json.dumps(cd, indent=1) + "\n", encoding="utf-8")
            r = run_oppack("lay-kit", "--kit", self.kit, "--profile", "pg-declared", "--served", "yes", "--pack-dir", p_forge, "--out", base / "o-forge")
            self.assertNotEqual(r.returncode, 0)
            self.assertFalse((base / "o-forge").exists())

    def test_07_native_profile_reserved_namespace_guard(self):
        self.assertEqual(self.build_result.returncode, 0, self.build_result.stderr)
        with tempfile.TemporaryDirectory(prefix="lay-res-") as td:
            base = Path(td).resolve()

            def reseal_kit(kdir: Path):
                rk = json.loads((kdir / "RELEASE-KIT.json").read_text(encoding="utf-8"))
                files = {}
                for fp in sorted(kdir.rglob("*")):
                    if fp.is_file() and fp.name != "RELEASE-KIT.json":
                        rel = fp.relative_to(kdir).as_posix()
                        data = fp.read_bytes()
                        files[rel] = {"sha256": hashlib.sha256(data).hexdigest(), "bytes": len(data)}
                rk["files"] = files
                (kdir / "RELEASE-KIT.json").write_text(json.dumps(rk, sort_keys=True, indent=1) + "\n", encoding="utf-8")

            # Native CLAIMS-TABLE using reserved PACK. obligation prefix must be refused by lay-kit
            k1 = base / "kit-bad-ob"
            shutil.copytree(self.kit, k1)
            ct_path = k1 / "kernel/profiles/pg-declared/CLAIMS-TABLE.json"
            ct = json.loads(ct_path.read_text(encoding="utf-8"))
            ct["lines"][0]["obligation_id"] = "PACK.spoof.ob1"
            ct_path.write_text(json.dumps(ct, indent=1) + "\n", encoding="utf-8")
            reseal_kit(k1)
            r1 = run_oppack("lay-kit", "--kit", k1, "--profile", "pg-declared", "--served", "yes", "--out", base / "o-res-1")
            self.assertNotEqual(r1.returncode, 0)
            self.assertIn("reserved", r1.stderr)
            self.assertFalse((base / "o-res-1").exists())

            # Native group folder using reserved pack- prefix must be refused by lay-kit
            k2 = base / "kit-bad-grp"
            shutil.copytree(self.kit, k2)
            pdir = k2 / "kernel/profiles/pg-declared"
            src_grp = next(d for d in sorted(pdir.iterdir()) if d.is_dir())
            shutil.copytree(src_grp, pdir / "pack-spoof")
            reseal_kit(k2)
            r2 = run_oppack("lay-kit", "--kit", k2, "--profile", "pg-declared", "--served", "yes", "--out", base / "o-res-2")
            self.assertNotEqual(r2.returncode, 0)
            self.assertIn("reserved", r2.stderr)
            self.assertFalse((base / "o-res-2").exists())


if __name__ == "__main__":
    unittest.main()
