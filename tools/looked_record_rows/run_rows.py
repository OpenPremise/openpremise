#!/usr/bin/env python3
"""Acceptance suite for tools/looked_record.py (looked-at record construction and true-or-silent invariants).

    python3 -I -B tools/looked_record_rows/run_rows.py [--tool PATH] [--python PATH] [--kernel PATH --repo PATH]

Runs standalone tool rows (place/kind/container matching, true-or-silent invariants against symlinks,
unreadable dirs/files, __pycache__, non-regular entries, mixed sent/unsent containers, snapshot cross-check,
and reserved/traversal refusals) plus 4 end-to-end kernel rows when --kernel and --repo are handed (clean
assumed holds + strict unchanged, file-root and symlink uncertainty, and the three interpreter-absent
rows old beside new). Standard library only.
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
PLACE_KINDS = [
    ".python-version",
    "runtime.txt",
    ".tool-versions",
    "Pipfile",
    "pyproject.toml",
    "setup.cfg",
    "setup.py",
]
CONTAINER_KINDS = ["Dockerfile", "Dockerfile.*", "Containerfile"]


def write_file(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def run_tool(py: str, tool: str, repo: Path, decl: Path, out: Path, snap: Path | None = None) -> subprocess.CompletedProcess:
    cmd = [py, "-I", "-B", tool, "--repo", str(repo), "--declaration", str(decl), "--out", str(out)]
    if snap is not None:
        cmd += ["--snapshot", str(snap)]
    return subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        env={"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "LC_ALL": "C.UTF-8"},
        timeout=60,
    )


def expect_place(rec: dict, place: str, overrides: dict[str, str] | None = None, default: str = "absent") -> None:
    matches = [p for p in rec["places"] if p["place"] == place]
    assert len(matches) == 1, f"expected place {place!r} once, got {len(matches)}"
    kinds = CONTAINER_KINDS if place == "**" else PLACE_KINDS
    want = {k: default for k in kinds}
    if overrides:
        want.update(overrides)
    got = matches[0]["kinds"]
    assert list(got.keys()) == kinds, f"place {place!r}: key order {list(got.keys())} != {kinds}"
    assert got == want, f"place {place!r}: got {got} != want {want}"


def run_standalone_cases(py: str, tool: str) -> tuple[int, int]:
    ok = bad = 0
    is_root = hasattr(os, "geteuid") and os.geteuid() == 0

    def case(cid: str, fn) -> None:
        nonlocal ok, bad
        td = Path(tempfile.mkdtemp(prefix=f"lr-{cid}-"))
        chmod_restore: list[tuple[Path, int]] = []
        try:
            fn(td, chmod_restore)
            ok += 1
            print(f"ROW-OK {cid}", flush=True)
        except Exception as e:
            bad += 1
            print(f"ROW-DIFFERS {cid} | {e}", flush=True)
        finally:
            for p, mode in reversed(chmod_restore):
                try:
                    os.chmod(p, mode)
                except OSError:
                    pass
            shutil.rmtree(td, ignore_errors=True)

    # 1. Clean empty checkout with one app root
    def c01(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "webapp/views.py", "x = 1\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["webapp"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, f"rc={p.returncode} err={p.stderr!r}"
        rec = json.loads(out.read_text(encoding="utf-8"))
        assert rec["schema"] == "assure-core.looked/v1"
        assert [x["place"] for x in rec["places"]] == [".", "webapp", "**"]
        expect_place(rec, ".")
        expect_place(rec, "webapp")
        expect_place(rec, "**")
    case("lr-clean-empty", c01)

    # 2. Root and app_root files sent; deeper non-container file ignored
    def c02(td: Path, _r):
        repo = td / "repo"
        write_file(repo / ".python-version", "3.14.8\n")
        write_file(repo / "webapp/pyproject.toml", '[project]\nrequires-python = ">=3.14"\n')
        write_file(repo / "webapp/sub/.python-version", "3.12.0\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["webapp"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".", {".python-version": "sent"})
        expect_place(rec, "webapp", {"pyproject.toml": "sent"})
        expect_place(rec, "**")
    case("lr-root-and-app-root-sent", c02)

    # 3. app_roots naming a regular file (e.g. Flask ["app.py"])
    def c03(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "app.py", "app = None\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["app.py"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        assert [x["place"] for x in rec["places"]] == [".", "app.py", "**"]
        expect_place(rec, ".")
        expect_place(rec, "app.py", default="not_looked_for")
        expect_place(rec, "**")
    case("lr-app-root-file-path", c03)

    # 4. app_roots slash trimming & deduplication matching claims.rs
    def c04(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "webapp/a.py", "x = 1\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["/webapp/", "", ".", "/", "webapp"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        assert [x["place"] for x in rec["places"]] == [".", "webapp", "**"]
    case("lr-app-roots-trim-dedup", c04)

    # 5. All container forms including <x>.Dockerfile and Dockerfile.<x>, plus strict length > prefix/suffix
    def c05(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "deploy/Dockerfile", "FROM python:3.14.8\n")
        write_file(repo / "ci/app.Dockerfile", "FROM python:3.14.8\n")
        write_file(repo / "ops/Containerfile", "FROM python:3.14.8\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", {"Dockerfile": "sent", "Dockerfile.*": "sent", "Containerfile": "sent"})
    case("lr-containers-suffix-form", c05)

    def c06(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "Dockerfile.", "FROM python:3.14.8\n")
        write_file(repo / ".Dockerfile", "FROM python:3.14.8\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", {"Dockerfile": "absent", "Dockerfile.*": "absent", "Containerfile": "absent"})
    case("lr-containers-bare-dot-not-matched", c06)

    # 7. LR2 adversarial: symlinked place file -> not_looked_for (never absent, never sent)
    def c07(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "real_pv.txt", "3.10.0\n")
        os.symlink(repo / "real_pv.txt", repo / ".python-version")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".", {".python-version": "not_looked_for"})
        expect_place(rec, "**")
    case("lr-symlink-place-file", c07)

    # 8. LR2 adversarial: symlinked container file -> not_looked_for
    def c08(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "real_df.txt", "FROM python:3.10\n")
        (repo / "deploy").mkdir(parents=True)
        os.symlink(repo / "real_df.txt", repo / "deploy/Dockerfile")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", {"Dockerfile": "not_looked_for"})
    case("lr-symlink-container-file", c08)

    # 9. LR2 adversarial: symlinked directory hiding container files -> all 3 container kinds not_looked_for
    def c09(td: Path, _r):
        outside = td / "outside"
        write_file(outside / "Dockerfile", "FROM python:3.10\n")
        repo = td / "repo"
        repo.mkdir()
        os.symlink(outside, repo / "linked")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", default="not_looked_for")
    case("lr-symlink-dir-hides-container", c09)

    # 10. LR2 adversarial: symlinked app_root directory -> all 7 place kinds + all 3 container kinds not_looked_for
    def c10(td: Path, _r):
        outside = td / "outside"
        write_file(outside / ".python-version", "3.10.0\n")
        repo = td / "repo"
        repo.mkdir()
        os.symlink(outside, repo / "webapp")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["webapp"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "webapp", default="not_looked_for")
        expect_place(rec, "**", default="not_looked_for")
    case("lr-symlink-app-root-dir", c10)

    # 11. LR2 adversarial: unreadable directory -> all 3 container kinds not_looked_for (and app_root inside it)
    def c11(td: Path, restore):
        if is_root:
            return
        repo = td / "repo"
        sub = repo / "hidden"
        write_file(sub / "Dockerfile", "FROM python:3.10\n")
        os.chmod(sub, 0o000)
        restore.append((sub, 0o700))
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["hidden"]}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "hidden", default="not_looked_for")
        expect_place(rec, "**", default="not_looked_for")
    case("lr-unreadable-dir", c11)

    # 12. LR2 adversarial: unreadable place file -> not_looked_for
    def c12(td: Path, restore):
        if is_root:
            return
        repo = td / "repo"
        f = repo / "pyproject.toml"
        write_file(f, '[project]\nrequires-python = ">=3.10"\n')
        os.chmod(f, 0o000)
        restore.append((f, 0o600))
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".", {"pyproject.toml": "not_looked_for"})
    case("lr-unreadable-place-file", c12)

    # 13. LR2 adversarial: container file inside __pycache__ (skipped by py_ast_snapshot) -> not_looked_for
    def c13(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "__pycache__/Dockerfile", "FROM python:3.10\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", {"Dockerfile": "not_looked_for"})
    case("lr-pycache-container", c13)

    # 14. LR2 adversarial: directory named like a place kind -> not_looked_for
    def c14(td: Path, _r):
        repo = td / "repo"
        (repo / "setup.py").mkdir(parents=True)
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".", {"setup.py": "not_looked_for"})
    case("lr-dir-named-like-place-kind", c14)

    # 15. LR2 adversarial: one sent Dockerfile AND one symlinked Dockerfile -> not_looked_for
    def c15(td: Path, _r):
        repo = td / "repo"
        write_file(repo / "Dockerfile", "FROM python:3.14.8\n")
        write_file(repo / "other.txt", "FROM python:3.10\n")
        (repo / "sub").mkdir()
        os.symlink(repo / "other.txt", repo / "sub/Dockerfile")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, "**", {"Dockerfile": "not_looked_for"})
    case("lr-mixed-sent-and-unsent-container", c15)

    # 16. LR2 adversarial: --snapshot omits or caps a present interpreter file -> not_looked_for
    def c16(td: Path, _r):
        repo = td / "repo"
        write_file(repo / ".python-version", "3.14.8\n")
        write_file(repo / "runtime.txt", "python-3.14.8\n")
        write_file(repo / "deploy/Dockerfile", "FROM python:3.14.8\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        snap = td / "snap.json"
        write_file(
            snap,
            json.dumps({
                "files": {
                    "runtime.txt": {"bytes": 14, "content_b64": "cHl0aG9uLTMuMTQuOAo="},
                    "deploy/Dockerfile": {"outcome": {"word": "over_size_cap"}},
                }
            }),
        )
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out, snap=snap)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".", {".python-version": "not_looked_for", "runtime.txt": "sent"})
        expect_place(rec, "**", {"Dockerfile": "not_looked_for"})
    case("lr-snapshot-cross-check", c16)

    # 17. Reserved app_roots refused exit 2, nothing written
    def c17(td: Path, _r):
        repo = td / "repo"
        repo.mkdir()
        parent_seg = "." * 2
        for bad_root in ("**", "app roots, not handed", f"{parent_seg}/outside", f"sub/{parent_seg}"):
            decl = td / "decl.json"
            write_file(decl, json.dumps({"app_roots": [bad_root]}))
            out = td / "looked.json"
            if out.exists():
                out.unlink()
            p = run_tool(py, tool, repo, decl, out)
            assert p.returncode == 2, f"{bad_root!r}: expected rc=2, got {p.returncode}"
            assert not out.exists(), f"{bad_root!r}: output file written on refusal"
            assert "refused" in p.stderr, f"{bad_root!r}: stderr={p.stderr!r}"
    case("lr-reserved-and-traversal-refused", c17)

    # 18. Top-level .git metadata skipped cleanly (normal git checkout does not taint "**")
    def c18(td: Path, _r):
        repo = td / "repo"
        write_file(repo / ".git/HEAD", "ref: refs/heads/main\n")
        write_file(repo / "app.py", "x = 1\n")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": []}))
        out = td / "looked.json"
        p = run_tool(py, tool, repo, decl, out)
        assert p.returncode == 0, p.stderr
        rec = json.loads(out.read_text(encoding="utf-8"))
        expect_place(rec, ".")
        expect_place(rec, "**")
    case("lr-git-dir-ignored", c18)

    def conflicting_views(td: Path, _restore):
        repo = td / "repo"
        write_file(repo / "exists/Dockerfile.dev", "FROM scratch")
        write_file(repo / "file_root", "not a directory")
        decl = td / "decl.json"
        write_file(decl, json.dumps({"app_roots": ["file_root", "missing_root"]}))
        snap = td / "snap.json"
        write_file(snap, json.dumps({"files": {
            "runtime.txt": {"content_b64": "YQ=="},
            "setup.py": {"outcome": {"word": "over_size_cap"}},
            "exists/Dockerfile.dev": {"content_b64": "YQ=="},
            "missing/Dockerfile.dev": {"content_b64": "YQ=="},
            "missing/Containerfile": {"outcome": {"word": "over_size_cap"}},
        }}))
        out = td / "looked.json"
        result = run_tool(py, tool, repo, decl, out, snap)
        assert result.returncode == 0, result.stderr
        rec = json.loads(out.read_text())
        expect_place(rec, ".", {"runtime.txt": "not_looked_for", "setup.py": "not_looked_for"})
        for root in ("file_root", "missing_root"):
            expect_place(rec, root, default="not_looked_for")
        expect_place(rec, "**", {"Dockerfile.*": "not_looked_for", "Containerfile": "not_looked_for"})

        for inaccessible in (repo / "file_root", repo / "missing_root"):
            result = run_tool(py, tool, inaccessible, decl, out, snap)
            assert result.returncode == 0, result.stderr
            record = json.loads(out.read_text())
            for place in (".", "file_root", "missing_root", "**"):
                expect_place(record, place, default="not_looked_for")

    case("lr-snapshot-only-entries", conflicting_views)

    def undecodable_wildcard(td: Path, _restore):
        repo = td / "repo"
        repo.mkdir()
        decl, out, snap = (td / name for name in ("decl.json", "looked.json", "snap.json"))
        write_file(decl, "{}")
        for raw_name in (b"Dockerfile.\xff", b"Dockerfile\xff", b"\xff.Dockerfile"):
            # The prior observation survives the later, empty directory scan.
            write_file(snap, json.dumps({"files": {os.fsdecode(raw_name): {"content_b64": "YQ=="}}}))
            result = run_tool(py, tool, repo, decl, out, snap)
            assert result.returncode == 0, result.stderr
            expect_place(json.loads(out.read_bytes()), "**", {"Dockerfile.*": "not_looked_for"})
            if sys.platform == "linux":
                raw_path = os.fsencode(repo) + b"/" + raw_name
                with open(raw_path, "wb") as f:
                    f.write(b"FROM scratch")
                try:
                    result = run_tool(py, tool, repo, decl, out)
                    assert result.returncode == 0, result.stderr
                    expect_place(json.loads(out.read_bytes()), "**", {"Dockerfile.*": "not_looked_for"})
                finally:
                    os.unlink(raw_path)
        if sys.platform != "linux":
            # APFS cannot store the raw name. Exercise the same selected tool bytes
            # through an ordinary module import rooted at unittest's isolated suite.
            suite = td / "raw-walk-suite"
            suite.mkdir()
            shutil.copyfile(tool, suite / "looked_record.py")
            shutil.copyfile(HERE.parent / "test_looked_record_names.py", suite / "test_raw_walk.py")
            result = subprocess.run([py, "-I", "-B", "-m", "unittest", "discover", "-s", str(suite),
                                     "-p", "test_raw_walk.py"], capture_output=True, text=True, timeout=60)
            assert result.returncode == 0 and "Ran 1 test" in result.stderr, result.stderr

    case("lr-undecodable-wildcard", undecodable_wildcard)

    def anonymous_after_removal(td: Path, _restore):
        import hashlib
        repo = td / "app"
        repo.mkdir()
        write_file(repo / "Dockerfile.ok", "FROM scratch")
        decl, snap, out = (td / name for name in ("decl.json", "snap.json", "out.json"))
        write_file(decl, "{}")
        def states(raw):
            rows = [] if raw is None else [{"path_byte_count": len(raw),
                    "path_sha256": hashlib.sha256(raw).hexdigest(), "outcome": {"word": "path_form"}}]
            write_file(snap, json.dumps({"files": {"Dockerfile.ok": {"content_b64": "YQ=="}},
                                         "files_path_form": rows}))
            result = run_tool(py, tool, repo, decl, out, snap)
            assert result.returncode == 0, result.stderr
            return next(p["kinds"] for p in json.loads(out.read_bytes())["places"] if p["place"] == "**")
        assert states(None)["Dockerfile.*"] == "sent"
        assert states(b"Dockerfile." + bytes([255]))["Dockerfile.*"] == "not_looked_for"
        assert states(bytes([255]) + b"/Containerfile") == dict.fromkeys(CONTAINER_KINDS, "not_looked_for")
        assert states(bytes([255])) == states(None)

    case("lr-removed-anonymous-observation", anonymous_after_removal)

    return ok, bad


def write_flask_mover(sub: Path, overlay: dict, package: bool) -> Path:
    snapshot = json.loads(overlay["snapshot.json"])
    declaration = json.loads(overlay["declaration.json"])
    declaration["import_roots"] = ["."]
    if package:
        # A directory root can be inspected for interpreter files. Both layouts
        # expose the module named app and use precisely the same Python bytes.
        assert declaration["app_roots"] == ["app.py"]
        snapshot["files"]["app/__init__.py"] = snapshot["files"].pop("app.py")
        declaration["app_roots"] = ["app"]
    checkout = sub / "checkout"
    for rel, meta in snapshot["files"].items():
        file = checkout / rel
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(base64.b64decode(meta["content_b64"], validate=True))
    write_file(sub / "declaration.json", json.dumps(declaration))
    write_file(sub / "snapshot.json", json.dumps(snapshot))
    write_file(sub / "footings.json", overlay["footings.json"])
    return checkout


def run_kernel_cases(py: str, tool: str, kernel: str, repo_root: Path) -> tuple[int, int]:
    ok = bad = 0
    td = Path(tempfile.mkdtemp(prefix="lr-kernel-"))
    try:
        rows_kp = json.loads((repo_root / "ci/spec/kernel_pysyn/ROWS.json").read_text(encoding="utf-8"))
        fl_mover, = (r for r in rows_kp if r["id"] == "kernel_pysyn/flask-auth1-interp-not-stated-looked-general")
        pinned_fl = repo_root / "ci/spec/kernel_pysyn/BASES" / fl_mover["fixture"]["base"] / "pinned"
        dj_mover = [r for r in rows_kp if r["id"].startswith("kernel_pysyn/django-ident1-release-absent")][0]
        rows_kc = json.loads((repo_root / "ci/spec/kernel_claims/ROWS.json").read_text(encoding="utf-8"))
        cl_mover = [r for r in rows_kc if r["id"] == "kernel_claims/interp-absent-no-floor"][0]

        def run_check_case(cid: str, fn) -> None:
            nonlocal ok, bad
            sub = td / cid
            sub.mkdir(parents=True, exist_ok=True)
            try:
                fn(sub)
                ok += 1
                print(f"ROW-OK {cid}", flush=True)
            except Exception as e:
                bad += 1
                print(f"ROW-DIFFERS {cid} | {e}", flush=True)

        def scan_flask(sub: Path, checkout: Path) -> dict:
            looked = sub / "looked.json"
            pt = run_tool(py, tool, checkout, sub / "declaration.json", looked, snap=sub / "snapshot.json")
            assert pt.returncode == 0, pt.stderr
            return json.loads(looked.read_bytes())

        def flask_claim(sub: Path, floor: str, with_record: bool) -> dict:
            out = sub / f"claims-{floor}-{with_record}.json"
            args = [kernel, "check", "--profile", "python/flask", "--pinned", str(pinned_fl),
                    "--snapshot", str(sub / "snapshot.json"), "--declaration", str(sub / "declaration.json"),
                    "--footings", str(sub / "footings.json"), "--premise-floor", floor, "--out", str(out)]
            if with_record:
                args.extend(["--looked", str(sub / "looked.json")])
            result = subprocess.run(args, capture_output=True, text=True, timeout=120)
            assert result.returncode == 0, f"{floor} looked={with_record}: {result.stderr}"
            claim, = (c for c in json.loads(out.read_bytes())["claims"] if c["obligation_id"] == "AUTH-1")
            return claim

        def k1(sub: Path):
            checkout = write_flask_mover(sub, fl_mover["fixture"]["overlay"], package=True)
            record = scan_flask(sub, checkout)
            expect_place(record, ".")
            expect_place(record, "app")
            expect_place(record, "**")
            no_record = flask_claim(sub, "general", False)
            assert no_record["word"] == "not_established" and no_record["reason"] == "interpreter_files_not_looked_at", no_record
            general = flask_claim(sub, "general", True)
            assert general["word"] == "holds_on_assumed_interpreter" and general["assumed"]["not_looked_at"] == [], general
            strict = flask_claim(sub, "strict", True)
            assert strict["word"] == "not_established", strict
        run_check_case("lr-kernel-flask-mover-general-and-strict", k1)

        def file_root(sub: Path):
            checkout = write_flask_mover(sub, fl_mover["fixture"]["overlay"], package=False)
            record = scan_flask(sub, checkout)
            expect_place(record, "app.py", default="not_looked_for")
            claim = flask_claim(sub, "general", True)
            assert claim["word"] == "not_established" and claim["reason"] == "interpreter_files_not_looked_at", claim
            expected = {(kind, "app.py") for kind in PLACE_KINDS}
            assert {(r["kind"], r["place"]) for r in claim["assumed"]["not_looked_at"]} == expected, claim
        run_check_case("lr-kernel-file-root-blocks-assumed", file_root)

        def k2(sub: Path):
            checkout = write_flask_mover(sub, fl_mover["fixture"]["overlay"], package=True)
            write_file(sub / "outside_pv", "3.10.0\n")
            os.symlink(sub / "outside_pv", checkout / ".python-version")
            record = scan_flask(sub, checkout)
            expect_place(record, ".", overrides={".python-version": "not_looked_for"})
            expect_place(record, "app")
            claim = flask_claim(sub, "general", True)
            assert claim["word"] == "not_established" and claim["reason"] == "interpreter_files_not_looked_at", claim
            assert claim["assumed"]["not_looked_at"] == [{"kind": ".python-version", "place": "."}], claim
        run_check_case("lr-kernel-adversarial-symlink-blocks-assumed", k2)

        # K3: Django & claims movers end-to-end with looked_record.py
        def k3(sub: Path):
            import base64
            # Django mover
            ov_d = dj_mover["fixture"]["overlay"]
            pinned_dj = repo_root / "ci/spec/kernel_pysyn/BASES/django-identity-pinned-head/pinned"
            dj_dir = sub / "dj"
            for rel, meta in json.loads(ov_d["snapshot.json"])["files"].items():
                p = dj_dir / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_bytes(base64.b64decode(meta["content_b64"]))
            d_decl = sub / "dj-decl.json"
            d_decl.write_text(ov_d["declaration.json"], encoding="utf-8")
            d_snap = sub / "dj-snap.json"
            d_snap.write_text(ov_d["snapshot.json"], encoding="utf-8")
            d_looked = sub / "dj-looked.json"
            pt = run_tool(py, tool, dj_dir, d_decl, d_looked, snap=d_snap)
            assert pt.returncode == 0, pt.stderr
            for tag, extra, want_word in (
                ("gen-no", ["--premise-floor", "general"], "not_established"),
                ("gen-lk", ["--premise-floor", "general", "--looked", str(d_looked)], "holds_on_assumed_interpreter"),
                ("str-lk", ["--premise-floor", "strict", "--looked", str(d_looked)], "not_established"),
            ):
                out = sub / f"dj-{tag}.json"
                r = subprocess.run(
                    [
                        kernel, "check", "--profile", "python/django",
                        "--pinned", str(pinned_dj),
                        "--snapshot", str(d_snap),
                        "--declaration", str(d_decl),
                        "--out", str(out),
                        *extra,
                    ],
                    capture_output=True, text=True, timeout=120,
                )
                assert r.returncode == 0, f"dj {tag}: {r.stderr}"
                c = [x for x in json.loads(out.read_text(encoding="utf-8"))["claims"] if x["obligation_id"] == "IDENT-1"][0]
                assert c["word"] == want_word, f"dj {tag}: got {c['word']} want {want_word}"

            # Claims mover
            ov_c = cl_mover["fixture"]["overlay"]
            c_dir = sub / "cl-repo"
            c_dir.mkdir()
            c_decl = sub / "cl-decl.json"
            write_file(c_decl, json.dumps({"app_roots": []}))
            c_looked = sub / "cl-looked.json"
            pt2 = run_tool(py, tool, c_dir, c_decl, c_looked)
            assert pt2.returncode == 0, pt2.stderr
            c_ans = sub / "answer.json"
            c_tbl = sub / "table.json"
            c_ft = sub / "footings.json"
            c_ans.write_text(ov_c["answer.json"], encoding="utf-8")
            c_tbl.write_text(ov_c["table.json"], encoding="utf-8")
            c_ft.write_text(ov_c["footings.json"], encoding="utf-8")
            for tag, extra, want_word in (
                ("gen-no", ["--premise-floor", "general"], "not_established"),
                ("gen-lk", ["--premise-floor", "general", "--looked", str(c_looked)], "holds_on_assumed_interpreter"),
                ("str-lk", ["--premise-floor", "strict", "--looked", str(c_looked)], "not_established"),
            ):
                out = sub / f"cl-{tag}.json"
                r = subprocess.run(
                    [
                        kernel, "claims",
                        "--answer", str(c_ans),
                        "--table", str(c_tbl),
                        "--footings", str(c_ft),
                        "--out", str(out),
                        *extra,
                    ],
                    capture_output=True, text=True, timeout=120,
                )
                assert r.returncode == 0, f"cl {tag}: {r.stderr}"
                c = [x for x in json.loads(out.read_text(encoding="utf-8"))["claims"] if x["obligation_id"] == "OB-1"][0]
                assert c["word"] == want_word, f"cl {tag}: got {c['word']} want {want_word}"
        run_check_case("lr-kernel-django-and-claims-movers", k3)
    finally:
        shutil.rmtree(td, ignore_errors=True)
    return ok, bad


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tool", default=str(HERE.parent / "looked_record.py"))
    ap.add_argument("--python", default=sys.executable)
    ap.add_argument("--kernel", default=None)
    ap.add_argument("--repo", default=str(HERE.parent.parent))
    args = ap.parse_args()

    if not Path(args.tool).is_file():
        print(f"ROW-DIFFERS missing-tool | {args.tool} not found", flush=True)
        print("LOOKED-ROWS 1, ok 0, differs 1")
        return 1

    ok, bad = run_standalone_cases(args.python, args.tool)
    if args.kernel:
        k_ok, k_bad = run_kernel_cases(args.python, args.tool, args.kernel, Path(args.repo))
        ok += k_ok
        bad += k_bad
    print(f"LOOKED-ROWS {ok + bad}, ok {ok}, differs {bad}")
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
