#!/usr/bin/env python3
"""Run the pinned test rows for ci/tools/publish_carry.py from ROWS.json.

Builds isolated scratch git repositories locally (including two-parent merge commits and two disjoint histories with
no common root), runs publish_carry.py (or an alternate --tool-path for mutation or base-judge runs), and for PC6,
PC8 and PC3b runs the landed ci/tools/open_cut_scan.py, ci/tools/contributed_admit.py and ci/tools/clean_history.py
as they stand in the repository, unchanged. No network, no staging copy, no key. Python standard library only.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent.parent
DEFAULT_TOOL = REPO_ROOT / "ci" / "tools" / "publish_carry.py"
ROWS_PATH = HERE / "ROWS.json"
OPEN_CUT_SCAN = REPO_ROOT / "ci" / "tools" / "open_cut_scan.py"
CONTRIBUTED_ADMIT = REPO_ROOT / "ci" / "tools" / "contributed_admit.py"
CLEAN_HISTORY = REPO_ROOT / "ci" / "tools" / "clean_history.py"
BOUNDARY_MANIFEST = REPO_ROOT / "ci" / "boundary" / "BOUNDARY.json"

PUB_WRITER = "Open Publisher <publisher@example.com>"
OTHER_WRITER = "Contributor Hand <contrib@example.org>"
FIXED_FIRST_LINE = "Publish open tree"
BOUNDED_HEX40 = re.compile(rb"(?<![0-9A-Fa-f])[0-9A-Fa-f]{40}(?![0-9A-Fa-f])")


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def canon_json_bytes(obj: object) -> bytes:
    return (json.dumps(obj, sort_keys=True, indent=1, ensure_ascii=True) + "\n").encode("ascii")


class ScratchStore:
    """Isolated local git store with no user/system config, supporting disjoint histories and merge commits."""

    def __init__(self, root: Path, repo_name: str = "store"):
        self.root = root
        self.home = root / "_home"
        self.home.mkdir(parents=True, exist_ok=True)
        self.repo = root / repo_name
        self.repo.mkdir(parents=True, exist_ok=True)
        self.env = {
            "PATH": os.environ.get("PATH", "/usr/bin:/bin"),
            "HOME": str(self.home),
            "XDG_CONFIG_HOME": str(self.home),
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_ATTR_NOSYSTEM": "1",
            "GIT_NO_REPLACE_OBJECTS": "1",
            "GIT_TERMINAL_PROMPT": "0",
            "LC_ALL": "C",
            "GIT_CEILING_DIRECTORIES": str(root.resolve()),
        }
        self.git(["init", "-q", "-b", "main"])

    def git(self, args: list[str], data: bytes = b"") -> bytes:
        p = subprocess.run(
            ["git", "-c", "protocol.allow=never", "-c", "core.fsmonitor=false", "-C", str(self.repo), *args],
            input=data,
            capture_output=True,
            env=self.env,
        )
        if p.returncode != 0:
            raise RuntimeError("git %s failed: %s" % (args[0], p.stderr.decode("utf-8", "replace")))
        return p.stdout

    def blob(self, content: bytes) -> str:
        return self.git(["hash-object", "-w", "--stdin"], content).decode("ascii").strip()

    def tree(self, files: dict[str, bytes | tuple[str, str, str]]) -> str:
        nested: dict = {}
        for rel, content in files.items():
            parts = rel.split("/")
            node = nested
            for part in parts[:-1]:
                node = node.setdefault(part, {})
            if isinstance(content, tuple):
                node[parts[-1]] = content
            else:
                node[parts[-1]] = ("100644", "blob", self.blob(content))

        def write(node: dict) -> str:
            lines = []
            for name, val in node.items():
                if isinstance(val, dict):
                    lines.append(b"040000 tree " + write(val).encode("ascii") + b"\t" + name.encode("utf-8"))
                else:
                    mode, kind, oid = val
                    lines.append(
                        mode.encode("ascii") + b" " + kind.encode("ascii") + b" "
                        + oid.encode("ascii") + b"\t" + name.encode("utf-8")
                    )
            return self.git(["mktree", "-z"], b"".join(x + b"\0" for x in lines)).decode("ascii").strip()

        return write(nested)

    def commit_raw(self, raw: bytes, literally: bool = False) -> str:
        args = ["hash-object", "-t", "commit", "-w", "--stdin"]
        if literally:
            args.insert(1, "--literally")
        return self.git(args, raw).decode("ascii").strip()

    def commit(
        self,
        tree_oid: str,
        parents: list[str],
        message: str,
        author: str = PUB_WRITER,
        committer: str | None = None,
        date: int = 1700000100,
        tz: str = "+0000",
        extra_headers: list[str] | None = None,
    ) -> str:
        comm = committer if committer is not None else author
        parts = [b"tree " + tree_oid.encode("ascii")]
        for par in parents:
            parts.append(b"parent " + par.encode("ascii"))
        tz_b = tz.encode("ascii")
        parts.append(b"author " + author.encode("utf-8") + b" " + str(date).encode("ascii") + b" " + tz_b)
        parts.append(b"committer " + comm.encode("utf-8") + b" " + str(date).encode("ascii") + b" " + tz_b)
        if extra_headers:
            for hdr in extra_headers:
                parts.append(hdr.encode("utf-8"))
        raw = b"\n".join(parts) + b"\n\n" + message.encode("utf-8")
        return self.commit_raw(raw)

    def commit_files(
        self,
        files: dict[str, bytes | tuple[str, str, str]],
        parents: list[str],
        message: str,
        author: str = PUB_WRITER,
        committer: str | None = None,
        date: int = 1700000100,
        tz: str = "+0000",
        extra_headers: list[str] | None = None,
    ) -> str:
        return self.commit(
            self.tree(files),
            parents,
            message,
            author=author,
            committer=committer,
            date=date,
            tz=tz,
            extra_headers=extra_headers,
        )

    def cat_commit(self, cid: str) -> bytes:
        return self.git(["cat-file", "commit", cid])

    def rev_tree(self, cid: str, sub: str | None = None) -> str:
        spec = cid + "^{tree}" if sub is None else cid + ":" + sub
        return self.git(["rev-parse", spec]).decode("ascii").strip()

    def is_ancestor(self, anc: str, desc: str) -> bool:
        p = subprocess.run(
            ["git", "-C", str(self.repo), "merge-base", "--is-ancestor", anc, desc],
            capture_output=True,
            env=self.env,
        )
        return p.returncode == 0


def make_valid_contribution(pkg: str, release: str, pin_hex_char: str, extra_read_note: str = "") -> tuple[str, dict[str, bytes]]:
    """Build a valid contributed/<ID>/ folder accepted by ci/tools/contributed_admit.py admit."""
    pin = pin_hex_char * 64
    mhex = ("1" if pin_hex_char != "1" else "2") * 64
    stmt = "C1. In %s %s, check_flag(value) returns True only when value is True." % (pkg, release)
    cid = hashlib.sha256(
        json.dumps({"pin": pin, "statement": stmt}, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    ).hexdigest()
    read_text = (
        "FIRST READ. %s %s. Source archive %s-%s.tar.gz, sha256 %s.\n"
        "CLAUSE 1\n"
        "  members and lines:\n"
        "    %s-%s/src/%s/flags.py | %s | 10-18\n"
        % (pkg, release, pkg, release, pin, pkg, release, pkg, mhex)
    )
    if extra_read_note:
        read_text = read_text + extra_read_note + "\n"
    rb = read_text.encode("ascii")
    row_b = canon_json_bytes({
        "id": cid,
        "artefact": {"kind": "external", "path": None, "sha": pin},
        "statement": stmt,
        "scope": "library/pypi/" + pkg,
        "source": "%s-%s.tar.gz src/%s/flags.py lines 10-18" % (pkg, release, pkg),
        "status": "premised",
        "proof": None,
    })
    cites_b = canon_json_bytes({
        "schema": "openpremise.contributed-cites/v1",
        "premise": cid,
        "scope": "library/pypi/" + pkg,
        "archive": {"name": "%s-%s.tar.gz" % (pkg, release), "sha256": pin},
        "cites": [
            {
                "clause": "C1",
                "member": "%s-%s/src/%s/flags.py" % (pkg, release, pkg),
                "sha256": mhex,
                "lines": [10, 18],
            }
        ],
    })
    rec_b = canon_json_bytes({
        "schema": "openpremise.contributed-read/v1",
        "premise": cid,
        "release": release,
        "clauses": 1,
        "read": {"path": "READ.txt", "sha256": sha256_bytes(rb)},
        "second": None,
        "not_established": [{"what": "Runtime behaviour.", "work": "Run on isolated host."}],
    })
    prefix = "contributed/" + cid + "/"
    return cid, {
        prefix + "ROW.json": row_b,
        prefix + "CITES.json": cites_b,
        prefix + "RECORD.json": rec_b,
        prefix + "READ.txt": rb,
    }


def write_aux(root: Path, name: str, data: bytes) -> tuple[Path, str]:
    p = root / name
    p.write_bytes(data)
    return p, sha256_bytes(data)


class Runner:
    def __init__(self, tool_path: Path):
        self.tool_path = tool_path
        self.calls = 0

    def call_tool(self, args: list[str], cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
        self.calls += 1
        return subprocess.run(
            [sys.executable, "-I", "-B", str(self.tool_path), *args],
            capture_output=True,
            text=True,
            cwd=str(cwd) if cwd is not None else None,
        )

    def call_script(self, script: Path, args: list[str], isolated_site: bool = False) -> subprocess.CompletedProcess[str]:
        self.calls += 1
        flags = ["-I", "-S", "-B"] if isolated_site else ["-I", "-B"]
        return subprocess.run(
            [sys.executable, *flags, str(script), *args],
            capture_output=True,
            text=True,
        )


def base_private_files(extra: dict[str, bytes] | None = None) -> dict[str, bytes]:
    files = {
        "README.md": b"# Open Tree\n\nPublic documentation line.\n",
        "premises/PREMISES.json": canon_json_bytes({"schema": "assure-core.premise/v1", "premises": []}),
        "ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt": b"example.com\nexample.org\nexample.net\n",
        "private/internal.txt": b"Internal note kept out of the public tree.\n",
    }
    if extra:
        files.update(extra)
    return files


def base_public_files(extra: dict[str, bytes] | None = None) -> dict[str, bytes]:
    files = {
        "README.md": b"# Open Tree\n\nPublic documentation line.\n",
        "premises/PREMISES.json": canon_json_bytes({"schema": "assure-core.premise/v1", "premises": []}),
        "ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt": b"example.com\nexample.org\nexample.net\n",
    }
    if extra:
        files.update(extra)
    return files


def row_c1(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c1-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        # Disjoint private history and orphan public cut (no common root).
        priv1 = st.commit_files(base_private_files(), [], "Private release one\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        rep1_p = root / "rep1.json"
        p1 = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", pub_cut,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep1_p),
        ])
        if p1.returncode != exp["publish1_exit"]:
            return False, "publish1 exit=%d stderr=%s" % (p1.returncode, p1.stderr.strip())
        pub1 = p1.stdout.strip()

        cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        land_files = base_public_files(cfiles1)
        land1 = st.commit_files(land_files, [pub1], "Land contribution alpha\n", author=OTHER_WRITER, date=1700000200)

        priv2_files = base_private_files({"README.md": b"# Open Tree\n\nUpdated public documentation line.\n"})
        priv2 = st.commit_files(priv2_files, [priv1], "Private release two\n", date=1700000300)

        rep2_p = root / "rep2.json"
        p2 = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv2, "--public-tip", land1,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000400", "--report", str(rep2_p),
        ])
        if p2.returncode != exp["publish2_exit"]:
            return False, "publish2 exit=%d stderr=%s" % (p2.returncode, p2.stderr.strip())
        pub2 = p2.stdout.strip()
        rep2 = json.loads(rep2_p.read_text(encoding="utf-8"))

        hrep_p = root / "hold2.json"
        h2 = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", pub2, "--public-tip", land1,
            "--private-commit", priv2, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(hrep_p),
        ])
        if h2.returncode != exp["hold2_exit"]:
            return False, "hold2 exit=%d stderr=%s" % (h2.returncode, h2.stderr.strip())

        tree_eq = st.rev_tree(pub2, "contributed") == st.rev_tree(land1, "contributed")
        anc_ok = st.is_ancestor(land1, pub2) and st.is_ancestor(pub_cut, pub2) and not st.is_ancestor(priv1, pub2)
        walk = rep2["walk"]
        if rep2["carried_count"] != exp["publish2_carried_count"] or rep2["carried_ids"] != [cid1]:
            return False, "carried mismatch: %r" % (rep2["carried_ids"],)
        for k, v in exp["publish2_walk"].items():
            if walk.get(k) != v:
                return False, "walk.%s got %r want %r" % (k, walk.get(k), v)
        if walk["last_publish"] != pub1 or walk["root_commit"] != pub_cut:
            return False, "last_publish/root mismatch: %r" % (walk,)
        if tree_eq != exp["contributed_tree_equal"] or anc_ok != exp["landing_is_parent"]:
            return False, "tree_eq=%s anc_ok=%s" % (tree_eq, anc_ok)
        return True, "publish2=%s carried=1 walk=%s" % (pub2[:12], walk["commits"])


def row_c2(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c2-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        bad_commit = st.commit_files(
            base_public_files({"README.md": b"Altered outside contributed.\n"}),
            [pub_cut],
            "Edit readme on public main\n",
            author=OTHER_WRITER,
            date=1700000050,
        )

        rep_p = root / "rep.json"
        p = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_commit,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_p),
        ])
        if p.returncode != exp["publish_exit"]:
            return False, "expected exit %d got %d" % (exp["publish_exit"], p.returncode)
        rep = json.loads(rep_p.read_text(encoding="utf-8"))
        refs = rep["refused"]
        if not refs or refs[0]["rule"] != exp["refusal_rule"] or refs[0]["path"] != bad_commit:
            return False, "bad refusal: %r" % (refs,)
        if rep["cut_commit"] is not None or rep["cut_tree"] is not None:
            return False, "commit or tree written on refusal"
        return True, "refused %s at %s" % (refs[0]["rule"], bad_commit[:12])


def row_c3(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c3-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        cid2, cfiles2 = make_valid_contribution("beta", "2.0.0", "b")

        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000010)
        pub_tip = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000020
        )

        # (a) Private holds cid1 with other bytes.
        altered = dict(cfiles1)
        altered["contributed/" + cid1 + "/READ.txt"] = altered["contributed/" + cid1 + "/READ.txt"] + b"Extra line.\n"
        priv_diff = st.commit_files(base_private_files(altered), [], "Private with altered cid1\n", date=1700000030)

        rep_a = root / "rep_a.json"
        pa = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv_diff, "--public-tip", pub_tip,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_a),
        ])
        if pa.returncode != exp["publish_differs_exit"]:
            return False, "publish differs exit=%d" % pa.returncode
        ra = json.loads(rep_a.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["publish_differs_rule"] and x["path"] == "contributed/" + cid1 for x in ra["refused"]):
            return False, "publish differs refusal mismatch: %r" % (ra["refused"],)

        rep_ca = root / "rep_ca.json"
        pca = r.call_tool([
            "carry", "--repo", str(st.repo), "--private-commit", priv_diff, "--public-tip", pub_tip,
            "--writer", str(writer_p), "--date", "1700000110", "--report", str(rep_ca),
        ])
        if pca.returncode != exp["carry_differs_exit"]:
            return False, "carry differs exit=%d" % pca.returncode
        rca = json.loads(rep_ca.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["carry_differs_rule"] and x["path"] == "contributed/" + cid1 for x in rca["refused"]):
            return False, "carry differs refusal mismatch: %r" % (rca["refused"],)

        # (b) Private holds cid2 that public main lacks.
        priv_only = st.commit_files(base_private_files(cfiles2), [], "Private with cid2 only\n", date=1700000040)
        rep_b = root / "rep_b.json"
        pb = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv_only, "--public-tip", pub_tip,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000120", "--report", str(rep_b),
        ])
        if pb.returncode != exp["publish_private_only_exit"]:
            return False, "publish private-only exit=%d" % pb.returncode
        rb = json.loads(rep_b.read_text(encoding="utf-8"))
        hits = [x for x in rb["refused"] if x["rule"] == exp["publish_private_only_rule"] and x["path"] == "contributed/" + cid2]
        if not hits or (exp["private_only_undoing_commit_is_null"] and hits[0].get("undoing_commit") is not None):
            return False, "publish private-only refusal mismatch: %r" % (rb["refused"],)
        return True, "differs(publish+carry) and private-only each refused"


def row_c4(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c4-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        rep_p = root / "pub.json"
        p = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", pub_cut,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_p),
        ])
        if p.returncode != 0:
            return False, "setup publish failed"
        pub1 = p.stdout.strip()

        # Hold against unchanged tip -> exit 0.
        h1_p = root / "hold1.json"
        h1 = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", pub1, "--public-tip", pub_cut,
            "--private-commit", priv1, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(h1_p),
        ])
        if h1.returncode != exp["hold_same_tip_exit"]:
            return False, "hold same tip exit=%d stderr=%s" % (h1.returncode, h1.stderr.strip())

        # Public tip advances with a landing commit.
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        new_tip = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000150
        )
        h2_p = root / "hold2.json"
        h2 = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", pub1, "--public-tip", new_tip,
            "--private-commit", priv1, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(h2_p),
        ])
        if h2.returncode != exp["hold_moved_tip_exit"]:
            return False, "hold moved tip exit=%d" % h2.returncode
        rh2 = json.loads(h2_p.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["refusal_rule"] for x in rh2["refused"]):
            return False, "missing %s in %r" % (exp["refusal_rule"], rh2["refused"])
        if rh2.get("remake_from_new_tip") != exp["remake_from_new_tip"]:
            return False, "remake_from_new_tip=%r" % (rh2.get("remake_from_new_tip"),)
        if exp["stderr_mentions_remake"] and "remake the publish commit from the new tip" not in h2.stderr:
            return False, "stderr did not name remake: %r" % (h2.stderr,)
        return True, "hold same=0 moved=1 (%s)" % exp["refusal_rule"]


def row_c5(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c5-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private base\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        land1 = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000030
        )
        rep_pub = root / "pub.json"
        pp = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land1,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000040", "--report", str(rep_pub),
        ])
        if pp.returncode != 0:
            return False, "setup publish failed: %s" % pp.stderr.strip()
        pub1 = pp.stdout.strip()

        cid2, cfiles2 = make_valid_contribution("beta", "2.0.0", "b")
        both_c = dict(cfiles1)
        both_c.update(cfiles2)
        land2 = st.commit_files(
            base_public_files(both_c), [pub1], "Land beta\n", author=OTHER_WRITER, date=1700000050
        )

        rep_carry = root / "carry.json"
        pc = r.call_tool([
            "carry", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land2,
            "--writer", str(writer_p), "--date", "1700000060", "--report", str(rep_carry),
        ])
        if pc.returncode != exp["carry_exit"]:
            return False, "carry exit=%d stderr=%s" % (pc.returncode, pc.stderr.strip())
        carry_commit = pc.stdout.strip()
        rc = json.loads(rep_carry.read_text(encoding="utf-8"))
        if len(rc["carried"]) != exp["carried_count"]:
            return False, "carried len=%d" % len(rc["carried"])

        raw_msg = st.cat_commit(carry_commit).split(b"\n\n", 1)[1].decode("utf-8")
        want_line_1 = "contributed/%s/ %s" % (cid1, land1)
        want_line_2 = "contributed/%s/ %s" % (cid2, land2)
        if want_line_1 not in raw_msg or want_line_2 not in raw_msg:
            return False, "carry message missing landing lines: %r" % (raw_msg,)

        # Exact tree object ids carried unchanged.
        if st.rev_tree(carry_commit, "contributed/" + cid1) != st.rev_tree(land2, "contributed/" + cid1):
            return False, "cid1 tree oid mismatch"
        if st.rev_tree(carry_commit, "contributed/" + cid2) != st.rev_tree(land2, "contributed/" + cid2):
            return False, "cid2 tree oid mismatch"

        # Run landed ci/tools/contributed_admit.py admit unchanged over priv1..carry_commit.
        admit_rep = root.resolve() / "admit.json"
        pa = r.call_script(
            CONTRIBUTED_ADMIT,
            ["admit", "--repo", str(st.repo.resolve()), "--base", priv1, "--head", carry_commit, "--out", str(admit_rep)],
            isolated_site=True,
        )
        admit_out = pa.stdout.strip()
        if pa.returncode != exp["admit_exit"]:
            return False, "contributed_admit exit=%d out=%r err=%r" % (pa.returncode, admit_out, pa.stderr.strip())
        want_ids = " ".join(sorted([cid1, cid2]))
        if admit_out != exp["admit_prefix"] + want_ids:
            return False, "admit output mismatch: got %r want %r" % (admit_out, exp["admit_prefix"] + want_ids)
        return True, "admit_line=%r" % (admit_out,)


def row_c6(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-c6-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        c_add = st.commit_files(
            base_public_files({"stray.txt": b"temporary stray file\n"}),
            [pub_cut],
            "Add stray file\n",
            author=OTHER_WRITER,
            date=1700000030,
        )
        c_rem = st.commit_files(
            base_public_files(),
            [c_add],
            "Remove stray file\n",
            author=OTHER_WRITER,
            date=1700000040,
        )
        end_eq = st.rev_tree(c_rem) == st.rev_tree(pub_cut)
        if end_eq != exp["end_tree_equal_to_last_publish"]:
            return False, "end tree equality setup mismatch"

        rep_p = root / "rep.json"
        p = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", c_rem,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_p),
        ])
        if p.returncode != exp["publish_exit"]:
            return False, "expected exit %d got %d" % (exp["publish_exit"], p.returncode)
        rep = json.loads(rep_p.read_text(encoding="utf-8"))
        refs = rep["refused"]
        if len(refs) != exp["refusal_count"]:
            return False, "expected %d refusals got %r" % (exp["refusal_count"], refs)
        if refs[0] != {"rule": exp["refusal_rule"], "path": c_rem} or refs[1] != {"rule": exp["refusal_rule"], "path": c_add}:
            return False, "refusal order/ids mismatch: %r" % (refs,)
        return True, "end_tree_equal=True refused=[%s, %s]" % (c_rem[:12], c_add[:12])


def row_m1(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-m1-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        _cid2, cfiles2 = make_valid_contribution("beta", "2.0.0", "b")
        branch_a = st.commit_files(base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000030)
        branch_b = st.commit_files(base_public_files(cfiles2), [pub_cut], "Land beta\n", author=OTHER_WRITER, date=1700000040)
        merged_c = dict(cfiles1)
        merged_c.update(cfiles2)
        merge_commit = st.commit_files(
            base_public_files(merged_c), [branch_a, branch_b], "Merge beta into main\n", author=OTHER_WRITER, date=1700000050
        )

        rep_p = root / "rep.json"
        p = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", merge_commit,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_p),
        ])
        if p.returncode != exp["publish_exit"]:
            return False, "expected exit %d got %d" % (exp["publish_exit"], p.returncode)
        rep = json.loads(rep_p.read_text(encoding="utf-8"))
        refs = rep["refused"]
        if not refs or refs[0]["rule"] != exp["refusal_rule"] or refs[0]["path"] != merge_commit:
            return False, "bad refusal: %r" % (refs,)
        if rep["cut_commit"] is not None:
            return False, "commit written on merge refusal"
        return True, "refused %s at %s" % (refs[0]["rule"], merge_commit[:12])


def row_m2(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-m2-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        pub_msg = FIXED_FIRST_LINE + "\n\nCarried contribution folders: 0\n"

        # (a) Fixed first line with wrong author (even though contributed/ is unchanged).
        bad_auth = st.commit_files(
            base_public_files(), [pub_cut], pub_msg, author=OTHER_WRITER, committer=PUB_WRITER, date=1700000030
        )
        rep_a = root / "rep_a.json"
        pa = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_auth,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_a),
        ])
        if pa.returncode != exp["wrong_author_exit"]:
            return False, "wrong author exit=%d" % pa.returncode
        ra = json.loads(rep_a.read_text(encoding="utf-8"))
        if not ra["refused"] or ra["refused"][0] != {"rule": exp["wrong_author_rule"], "path": bad_auth}:
            return False, "wrong author refusal mismatch: %r" % (ra["refused"],)

        # (b) Fixed first line with wrong committer.
        bad_comm = st.commit_files(
            base_public_files(), [pub_cut], pub_msg, author=PUB_WRITER, committer=OTHER_WRITER, date=1700000040
        )
        rep_b = root / "rep_b.json"
        pb = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_comm,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_b),
        ])
        if pb.returncode != exp["wrong_committer_exit"]:
            return False, "wrong committer exit=%d" % pb.returncode
        rb = json.loads(rep_b.read_text(encoding="utf-8"))
        if not rb["refused"] or rb["refused"][0] != {"rule": exp["wrong_committer_rule"], "path": bad_comm}:
            return False, "wrong committer refusal mismatch: %r" % (rb["refused"],)

        # (c) Fixed first line with right writer that changes contributed/.
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        bad_contrib = st.commit_files(
            base_public_files(cfiles1), [pub_cut], pub_msg, author=PUB_WRITER, committer=PUB_WRITER, date=1700000050
        )
        rep_c = root / "rep_c.json"
        pc = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_contrib,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000120", "--report", str(rep_c),
        ])
        if pc.returncode != exp["changed_contrib_exit"]:
            return False, "changed contrib exit=%d" % pc.returncode
        rc = json.loads(rep_c.read_text(encoding="utf-8"))
        if not rc["refused"] or rc["refused"][0] != {"rule": exp["changed_contrib_rule"], "path": bad_contrib}:
            return False, "changed contrib refusal mismatch: %r" % (rc["refused"],)
        return True, "refused wrong author, wrong committer, and changed contributed/"


def row_m3(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-m3-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        priv_clean = st.commit_files(base_private_files(), [], "Private without cid1\n", date=1700000010)
        priv_stale = st.commit_files(base_private_files(cfiles1), [priv_clean], "Private carrying cid1\n", date=1700000015)

        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        land_add = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000030
        )
        land_undo = st.commit_files(
            base_public_files(), [land_add], "Undo alpha landing\n", author=OTHER_WRITER, date=1700000040
        )

        # (a) Private tree without cid1: walk admits undo landing and publish succeeds with 0 carried folders.
        rep_ok = root / "rep_ok.json"
        p_ok = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv_clean, "--public-tip", land_undo,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_ok),
        ])
        if p_ok.returncode != exp["publish_clean_private_exit"]:
            return False, "clean publish after undo exit=%d stderr=%s" % (p_ok.returncode, p_ok.stderr.strip())
        rok = json.loads(rep_ok.read_text(encoding="utf-8"))
        if rok["carried_count"] != exp["publish_clean_carried_count"]:
            return False, "expected 0 carried got %d" % rok["carried_count"]

        # (b) Private tree still holding cid1: publish refuses naming cid1 and undoing commit land_undo.
        rep_stale = root / "rep_stale.json"
        p_st = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv_stale, "--public-tip", land_undo,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_stale),
        ])
        if p_st.returncode != exp["publish_stale_private_exit"]:
            return False, "stale publish after undo exit=%d" % p_st.returncode
        rst = json.loads(rep_stale.read_text(encoding="utf-8"))
        hits = [
            x for x in rst["refused"]
            if x["rule"] == exp["stale_rule"]
            and x["path"] == "contributed/" + cid1
            and x.get("id") == cid1
            and x.get("undoing_commit") == land_undo
        ]
        if not hits:
            return False, "stale refusal did not name id and undoing commit %s: %r" % (land_undo, rst["refused"])
        if exp.get("stderr_names_undoing_commit") and land_undo not in p_st.stderr:
            return False, "stderr did not name undoing commit %s: %r" % (land_undo, p_st.stderr)
        return True, "undo admitted for clean private; stale private refused naming undo=%s" % land_undo[:12]


def row_m4(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-m4-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        land1 = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000030
        )

        rep_p = root / "rep.json"
        p = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land1,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_p),
        ])
        if p.returncode != exp["publish_exit"]:
            return False, "publish exit=%d stderr=%s" % (p.returncode, p.stderr.strip())
        pub_commit = p.stdout.strip()
        rep = json.loads(rep_p.read_text(encoding="utf-8"))
        raw = st.cat_commit(pub_commit)
        runs40 = [m.group(0).lower().decode("ascii") for m in BOUNDED_HEX40.finditer(raw)]
        if len(runs40) != exp["hex40_count"] or runs40 != [rep["cut_tree"], land1]:
            return False, "40-hex runs mismatch: %r" % (runs40,)
        raw_low = raw.lower()
        if priv1.encode("ascii") in raw_low or list_sha.encode("ascii") in raw_low:
            return False, "private id or list sha appeared in public commit"
        if str(st.repo.resolve()).encode("utf-8") in raw or str(st.repo).encode("utf-8") in raw:
            return False, "clone path appeared in public commit"

        # Negative test 1: writer carrying private commit id refused before writing.
        bad_writer_p, _ = write_aux(root, "bad_writer.txt", ("Pub %s <p@example.com>\n" % priv1).encode("utf-8"))
        rep_bad = root / "rep_bad.json"
        p_bad = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land1,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(bad_writer_p),
            "--date", "1700000110", "--report", str(rep_bad),
        ])
        if p_bad.returncode != exp["leaking_writer_exit"]:
            return False, "leaking writer exit=%d" % p_bad.returncode
        r_bad = json.loads(rep_bad.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["leaking_writer_rule"] for x in r_bad["refused"]):
            return False, "leaking writer rule mismatch: %r" % (r_bad["refused"],)

        # Negative test 2: forged commit carrying a third 40-hex run refused by hold.
        forged_msg = FIXED_FIRST_LINE + "\n\nCarried contribution folders: 1\n" + priv1 + "\n"
        forged = st.commit(rep["cut_tree"], [land1], forged_msg, author=PUB_WRITER, date=1700000120)
        rep_f = root / "rep_f.json"
        pf = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", forged, "--public-tip", land1,
            "--private-commit", priv1, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(rep_f),
        ])
        if pf.returncode != exp["forged_hold_exit"]:
            return False, "forged hold exit=%d" % pf.returncode
        rf = json.loads(rep_f.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["forged_hold_rule"] for x in rf["refused"]):
            return False, "forged hold rule mismatch: %r" % (rf["refused"],)

        # Negative test 3 (PC5 rev 3): reordered commit headers (parent before tree) refused by hold.
        good_msg = FIXED_FIRST_LINE + "\n\nCarried contribution folders: 1\n"
        reordered_raw = (
            b"parent " + land1.encode("ascii") + b"\n"
            b"tree " + rep["cut_tree"].encode("ascii") + b"\n"
            b"author " + PUB_WRITER.encode("utf-8") + b" 1700000130 +0000\n"
            b"committer " + PUB_WRITER.encode("utf-8") + b" 1700000130 +0000\n"
            b"\n" + good_msg.encode("utf-8")
        )
        reordered = st.commit_raw(reordered_raw, literally=True)
        rep_ro = root / "rep_ro.json"
        pro = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", reordered, "--public-tip", land1,
            "--private-commit", priv1, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(rep_ro),
        ])
        if pro.returncode != exp["reordered_hold_exit"]:
            return False, "reordered headers hold exit=%d" % pro.returncode
        rro = json.loads(rep_ro.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["reordered_hold_rule"] for x in rro["refused"]):
            return False, "reordered headers rule mismatch: %r" % (rro["refused"],)
        return True, "hex40=2 (tree then parent); leaking writer, forged 3-id, and reordered headers refused"


def build_scan_rules(rules_dir: Path, forbidden_word: str) -> tuple[Path, str]:
    rules_dir.mkdir(parents=True, exist_ok=True)
    rule_bodies = {
        "words": ("word " + forbidden_word + "\n").encode("utf-8"),
        "writer": (PUB_WRITER + "\n").encode("utf-8"),
        "names": b"# empty hashed names\n",
        "earlier": b"# empty earlier\n",
        "private-history": b"# empty private-history\n",
        "area": b"# empty area\n",
        "list-for-a-reader": b"# empty reader list\n",
        "address": b"home example.com\n",
        "size": b"1000000\n",
    }
    index_lines = []
    for name in sorted(rule_bodies):
        data = rule_bodies[name]
        (rules_dir / name).write_bytes(data)
        index_lines.append("%s  %s" % (sha256_bytes(data), name))
    index_bytes = ("\n".join(index_lines) + "\n").encode("ascii")
    index_p = rules_dir / "INDEX.sha256"
    index_p.write_bytes(index_bytes)
    return index_p, sha256_bytes(index_bytes)


def row_pc6(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc6-") as td:
        root = Path(td)
        st = ScratchStore(root)
        priv_clone = ScratchStore(root / "priv_clone")
        prod_clone = ScratchStore(root / "prod_clone")
        priv_clone.commit_files({"p.txt": b"private\n"}, [], "Private clone root\n", date=1700000001)
        prod_clone.commit_files({"q.txt": b"product\n"}, [], "Product clone root\n", date=1700000002)

        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))
        index_p, index_sha = build_scan_rules(root / "rules", "secretmarkerword")

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        # (a) Clean carried contribution -> open_cut_scan exits 0 with 0 finds.
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        land_clean = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land clean alpha\n", author=OTHER_WRITER, date=1700000030
        )
        rep_clean = root / "pub_clean.json"
        pc = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land_clean,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000040", "--report", str(rep_clean),
        ])
        if pc.returncode != exp["publish_clean_exit"]:
            return False, "clean publish exit=%d stderr=%s" % (pc.returncode, pc.stderr.strip())
        pub_clean = pc.stdout.strip()

        scan_out_clean = root / "scan_clean.json"
        sc = r.call_script(
            OPEN_CUT_SCAN,
            [
                "--repo", str(st.repo), "--commit", pub_clean, "--cut-report", str(rep_clean),
                "--index", str(index_p), "--index-sha256", index_sha,
                "--private-clone", str(priv_clone.repo), "--product-clone", str(prod_clone.repo),
                "--out", str(scan_out_clean),
            ],
        )
        scan_line_clean = sc.stdout.strip()
        if sc.returncode != exp["scan_clean_exit"]:
            return False, "scan clean exit=%d out=%r err=%r" % (sc.returncode, scan_line_clean, sc.stderr.strip())
        sc_doc = json.loads(scan_out_clean.read_text(encoding="utf-8"))
        if len(sc_doc["finds"]) != exp["scan_clean_finds"]:
            return False, "scan clean finds=%d" % len(sc_doc["finds"])

        # (b) Carried contribution containing listed word -> open_cut_scan reads carried entries and exits 1.
        _cid2, cfiles2 = make_valid_contribution("beta", "2.0.0", "b", extra_read_note="Note with secretmarkerword here.")
        land_dirty = st.commit_files(
            base_public_files(cfiles2), [pub_cut], "Land dirty beta\n", author=OTHER_WRITER, date=1700000050
        )
        rep_dirty = root / "pub_dirty.json"
        pd = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land_dirty,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000060", "--report", str(rep_dirty),
        ])
        if pd.returncode != exp["publish_dirty_exit"]:
            return False, "dirty publish exit=%d" % pd.returncode
        pub_dirty = pd.stdout.strip()

        scan_out_dirty = root / "scan_dirty.json"
        sd = r.call_script(
            OPEN_CUT_SCAN,
            [
                "--repo", str(st.repo), "--commit", pub_dirty, "--cut-report", str(rep_dirty),
                "--index", str(index_p), "--index-sha256", index_sha,
                "--private-clone", str(priv_clone.repo), "--product-clone", str(prod_clone.repo),
                "--out", str(scan_out_dirty),
            ],
        )
        scan_line_dirty = sd.stdout.strip()
        if sd.returncode != exp["scan_dirty_exit"]:
            return False, "scan dirty exit=%d out=%r" % (sd.returncode, scan_line_dirty)
        sd_doc = json.loads(scan_out_dirty.read_text(encoding="utf-8"))
        if len(sd_doc["finds"]) != exp["scan_dirty_finds"]:
            return False, "scan dirty finds=%d" % len(sd_doc["finds"])
        return True, "scan_clean=%r scan_dirty=%r" % (scan_line_clean, scan_line_dirty)


def row_pc3b_clean(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc3b-clean-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        # Check fixed first line holds no digits, no email mark and no forbidden words.
        low = FIXED_FIRST_LINE.lower()
        forb_hits = sum(1 for w in ("checked", "verified", "proven", "@") if w in low) + (
            1 if any(ch.isdigit() for ch in low) else 0
        )
        if forb_hits != exp["forbidden_words_in_first_line"]:
            return False, "forbidden words in fixed first line: %d" % forb_hits

        priv1 = st.commit_files(base_private_files(), [], "Private base\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        land1 = st.commit_files(
            base_public_files(cfiles1), [pub_cut], "Land alpha\n", author=OTHER_WRITER, date=1700000030
        )

        rep_pub = root / "pub.json"
        pp = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land1,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000040", "--report", str(rep_pub),
        ])
        if pp.returncode != exp["publish_exit"]:
            return False, "publish exit=%d" % pp.returncode
        pub_commit = pp.stdout.strip()

        rep_carry = root / "carry.json"
        pc = r.call_tool([
            "carry", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land1,
            "--writer", str(writer_p), "--date", "1700000050", "--report", str(rep_carry),
        ])
        if pc.returncode != exp["carry_exit"]:
            return False, "carry exit=%d" % pc.returncode
        carry_commit = pc.stdout.strip()

        # Plant active external lists for clean_history.py.
        lane_p, _ = write_aux(root, "names.sha256", (sha256_bytes(b"synthetic-restricted-name") + "\n").encode("ascii"))
        cust_p, _ = write_aux(root, "cust.sha256", (sha256_bytes(b"synthetic-customer-name") + "\n").encode("ascii"))
        corp_p, _ = write_aux(root, "corp.txt", b"SYNTHETIC-CORPUS-ROW-99\n")

        ch_pub = r.call_script(
            CLEAN_HISTORY,
            [
                "--repo", str(st.repo), "--range", "%s..%s" % (land1, pub_commit),
                "--pinned-manifest", str(BOUNDARY_MANIFEST),
                "--lane-names", str(lane_p), "--customer-tokens", str(cust_p), "--corpus-ids", str(corp_p),
                "--require-lists", "lane-names,customer-tokens,corpus-ids",
            ],
        )
        if ch_pub.returncode != exp["clean_history_pub_exit"]:
            return False, "clean_history on publish exit=%d out=%r err=%r" % (ch_pub.returncode, ch_pub.stdout, ch_pub.stderr)

        ch_carry = r.call_script(
            CLEAN_HISTORY,
            [
                "--repo", str(st.repo), "--range", "%s..%s" % (priv1, carry_commit),
                "--pinned-manifest", str(BOUNDARY_MANIFEST),
                "--lane-names", str(lane_p), "--customer-tokens", str(cust_p), "--corpus-ids", str(corp_p),
                "--require-lists", "lane-names,customer-tokens,corpus-ids",
            ],
        )
        if ch_carry.returncode != exp["clean_history_carry_exit"]:
            return False, "clean_history on carry exit=%d out=%r err=%r" % (ch_carry.returncode, ch_carry.stdout, ch_carry.stderr)
        pub_tail = ch_pub.stdout.strip().splitlines()[-1]
        return True, "clean_history_pub=%r" % (pub_tail,)


def row_pc3b_nearmiss(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc3b-nm-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        # (a) One byte off, touching outside contributed/ -> NOT a publish, refused.
        one_off = FIXED_FIRST_LINE[:-1] + "\n\nCarried contribution folders: 0\n"
        c_off = st.commit_files(
            base_public_files({"README.md": b"Changed outside.\n"}),
            [pub_cut], one_off, author=PUB_WRITER, committer=PUB_WRITER, date=1700000030,
        )
        rep_a = root / "rep_a.json"
        pa = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", c_off,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_a),
        ])
        if pa.returncode != exp["one_byte_off_outside_exit"]:
            return False, "one-byte-off outside exit=%d" % pa.returncode
        ra = json.loads(rep_a.read_text(encoding="utf-8"))
        if not ra["refused"] or ra["refused"][0] != {"rule": exp["one_byte_off_rule"], "path": c_off}:
            return False, "one-byte-off refusal mismatch: %r" % (ra["refused"],)

        # (b) Other text before the fixed first line, touching outside contributed/ -> NOT a publish, refused.
        prefixed = "Note: " + FIXED_FIRST_LINE + "\n\nCarried contribution folders: 0\n"
        c_pre = st.commit_files(
            base_public_files({"README.md": b"Changed outside again.\n"}),
            [pub_cut], prefixed, author=PUB_WRITER, committer=PUB_WRITER, date=1700000040,
        )
        rep_b = root / "rep_b.json"
        pb = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", c_pre,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_b),
        ])
        if pb.returncode != exp["prefix_text_outside_exit"]:
            return False, "prefix text outside exit=%d" % pb.returncode
        rb = json.loads(rep_b.read_text(encoding="utf-8"))
        if not rb["refused"] or rb["refused"][0] != {"rule": exp["prefix_text_rule"], "path": c_pre}:
            return False, "prefix text refusal mismatch: %r" % (rb["refused"],)

        # (c) One byte off, touching only contributed/ -> classified as LANDING, not PUBLISH.
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        c_land = st.commit_files(
            base_public_files(cfiles1),
            [pub_cut], one_off, author=PUB_WRITER, committer=PUB_WRITER, date=1700000050,
        )
        rep_c = root / "rep_c.json"
        pc = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", c_land,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000120", "--report", str(rep_c),
        ])
        if pc.returncode != exp["one_byte_off_contrib_only_exit"]:
            return False, "one-byte-off contrib-only exit=%d stderr=%s" % (pc.returncode, pc.stderr.strip())
        rc = json.loads(rep_c.read_text(encoding="utf-8"))
        if (
            rc["walk"]["publish"] != exp["one_byte_off_contrib_only_publish_count"]
            or rc["walk"]["landing"] != exp["one_byte_off_contrib_only_landing_count"]
            or rc["walk"]["last_publish"] != pub_cut
        ):
            return False, "walk misclassified near-miss: %r" % (rc["walk"],)
        return True, "near-miss (1-byte off and prefixed) refused outside, landing-only inside"


def row_pc12(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc12-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        # Input A: single private root P0 holding listed private/internal.txt, passed as both private-commit and public-tip.
        p0 = st.commit_files(base_private_files(), [], "Private root P0\n", date=1700000010)

        rep_a_pub = root / "rep_a_pub.json"
        pa_pub = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", p0, "--public-tip", p0,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_a_pub),
        ])
        if pa_pub.returncode != exp["input_a_publish_exit"]:
            return False, "Input A publish exit=%d (want %d)" % (pa_pub.returncode, exp["input_a_publish_exit"])
        ra_pub = json.loads(rep_a_pub.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in ra_pub["refused"]):
            return False, "Input A publish missing %s: %r" % (exp["disjoint_rule"], ra_pub["refused"])
        if ra_pub["cut_commit"] is not None:
            return False, "Input A publish wrote commit"

        rep_a_car = root / "rep_a_car.json"
        pa_car = r.call_tool([
            "carry", "--repo", str(st.repo), "--private-commit", p0, "--public-tip", p0,
            "--writer", str(writer_p), "--date", "1700000105", "--report", str(rep_a_car),
        ])
        if pa_car.returncode != exp["input_a_carry_exit"]:
            return False, "Input A carry exit=%d" % pa_car.returncode
        ra_car = json.loads(rep_a_car.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in ra_car["refused"]):
            return False, "Input A carry missing %s: %r" % (exp["disjoint_rule"], ra_car["refused"])

        # Crafted publish commit whose parent is P0, passed to hold with --private-commit P0 --public-tip P0.
        open_tree = st.tree(base_public_files())
        bad_pub_a = st.commit(open_tree, [p0], FIXED_FIRST_LINE + "\n\nCarried contribution folders: 0\n", date=1700000106)
        rep_a_hold = root / "rep_a_hold.json"
        pa_hold = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", bad_pub_a, "--public-tip", p0,
            "--private-commit", p0, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(rep_a_hold),
        ])
        if pa_hold.returncode != exp["input_a_hold_exit"]:
            return False, "Input A hold exit=%d" % pa_hold.returncode
        ra_hold = json.loads(rep_a_hold.read_text(encoding="utf-8"))
        rules_a_hold = {x["rule"] for x in ra_hold["refused"]}
        if exp["disjoint_rule"] not in rules_a_hold or exp["private_leak_rule"] not in rules_a_hold:
            return False, "Input A hold rules missing disjoint/leak: %r" % (ra_hold["refused"],)

        # Input B1: private line P0 -> P1, invoked with --private-commit P1 --public-tip P0.
        p1 = st.commit_files(
            base_private_files({"README.md": b"# Updated private\n"}), [p0], "Private P1\n", date=1700000020
        )
        rep_b1_pub = root / "rep_b1_pub.json"
        pb1_pub = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", p1, "--public-tip", p0,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_b1_pub),
        ])
        if pb1_pub.returncode != exp["input_b1_publish_exit"]:
            return False, "Input B1 publish exit=%d" % pb1_pub.returncode
        rb1_pub = json.loads(rep_b1_pub.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in rb1_pub["refused"]):
            return False, "Input B1 publish missing %s: %r" % (exp["disjoint_rule"], rb1_pub["refused"])

        rep_b1_car = root / "rep_b1_car.json"
        pb1_car = r.call_tool([
            "carry", "--repo", str(st.repo), "--private-commit", p1, "--public-tip", p0,
            "--writer", str(writer_p), "--date", "1700000115", "--report", str(rep_b1_car),
        ])
        if pb1_car.returncode != exp["input_b1_carry_exit"]:
            return False, "Input B1 carry exit=%d" % pb1_car.returncode
        rb1_car = json.loads(rep_b1_car.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in rb1_car["refused"]):
            return False, "Input B1 carry missing %s: %r" % (exp["disjoint_rule"], rb1_car["refused"])

        # Input B2: private line P0 -> P_carry (touches only contributed/) -> P2, invoked with --public-tip P_carry.
        _cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        p_carry = st.commit_files(
            base_private_files(cfiles1), [p0], "Carry alpha into private\n", author=OTHER_WRITER, date=1700000030
        )
        p2 = st.commit_files(
            base_private_files(dict(cfiles1, **{"README.md": b"# Private P2\n"})),
            [p_carry], "Private P2\n", date=1700000040,
        )
        rep_b2_pub = root / "rep_b2_pub.json"
        pb2_pub = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", p2, "--public-tip", p_carry,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000120", "--report", str(rep_b2_pub),
        ])
        if pb2_pub.returncode != exp["input_b2_publish_exit"]:
            return False, "Input B2 publish exit=%d" % pb2_pub.returncode
        rb2_pub = json.loads(rep_b2_pub.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in rb2_pub["refused"]):
            return False, "Input B2 publish missing %s: %r" % (exp["disjoint_rule"], rb2_pub["refused"])

        b2_tree = st.tree(base_public_files(dict(cfiles1, **{"README.md": b"# Private P2\n"})))
        bad_pub_b2 = st.commit(b2_tree, [p_carry], FIXED_FIRST_LINE + "\n\nCarried contribution folders: 1\n", date=1700000125)
        rep_b2_hold = root / "rep_b2_hold.json"
        pb2_hold = r.call_tool([
            "hold", "--repo", str(st.repo), "--publish-commit", bad_pub_b2, "--public-tip", p_carry,
            "--private-commit", p2, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(rep_b2_hold),
        ])
        if pb2_hold.returncode != exp["input_b2_hold_exit"]:
            return False, "Input B2 hold exit=%d" % pb2_hold.returncode
        rb2_hold = json.loads(rep_b2_hold.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["disjoint_rule"] for x in rb2_hold["refused"]):
            return False, "Input B2 hold missing %s: %r" % (exp["disjoint_rule"], rb2_hold["refused"])
        return True, "Input A, Input B1, and Input B2 refused across publish/hold/carry (%s)" % exp["disjoint_rule"]


def row_pc3_r3(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc3-r3-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        # (a) Fixed first line + right writer + unchanged contributed/, but altered body beneath.
        bad_body = st.commit_files(
            base_public_files({"README.md": b"Altered readme.\n"}),
            [pub_cut],
            FIXED_FIRST_LINE + "\n\nUnexpected text beneath the first line.\n",
            author=PUB_WRITER,
            committer=PUB_WRITER,
            date=1700000030,
        )
        rep_a = root / "rep_a.json"
        pa = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_body,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_a),
        ])
        if pa.returncode != exp["bad_body_exit"]:
            return False, "bad body exit=%d" % pa.returncode
        ra = json.loads(rep_a.read_text(encoding="utf-8"))
        if not any(x == {"rule": exp["bad_body_rule"], "path": bad_body} for x in ra["refused"]):
            return False, "bad body refusal mismatch: %r" % (ra["refused"],)

        # (b) Fixed first line + right writer + exact body, but non-+0000 timezone.
        good_msg = FIXED_FIRST_LINE + "\n\nCarried contribution folders: 0\n"
        bad_tz = st.commit_files(
            base_public_files(),
            [pub_cut],
            good_msg,
            author=PUB_WRITER,
            committer=PUB_WRITER,
            date=1700000040,
            tz="+0100",
        )
        rep_b = root / "rep_b.json"
        pb = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_tz,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_b),
        ])
        if pb.returncode != exp["bad_tz_exit"]:
            return False, "bad tz exit=%d" % pb.returncode
        rb = json.loads(rep_b.read_text(encoding="utf-8"))
        if not any(x == {"rule": exp["bad_tz_rule"], "path": bad_tz} for x in rb["refused"]):
            return False, "bad tz refusal mismatch: %r" % (rb["refused"],)

        # (c) Fixed first line + right writer + exact body + +0000, but extra commit header.
        bad_hdr = st.commit_files(
            base_public_files(),
            [pub_cut],
            good_msg,
            author=PUB_WRITER,
            committer=PUB_WRITER,
            date=1700000050,
            extra_headers=["encoding utf-8"],
        )
        rep_c = root / "rep_c.json"
        pc = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", bad_hdr,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000120", "--report", str(rep_c),
        ])
        if pc.returncode != exp["extra_header_exit"]:
            return False, "extra header exit=%d" % pc.returncode
        rc = json.loads(rep_c.read_text(encoding="utf-8"))
        if not any(x == {"rule": exp["extra_header_rule"], "path": bad_hdr} for x in rc["refused"]):
            return False, "extra header refusal mismatch: %r" % (rc["refused"],)
        return True, "refused altered body, non-+0000 timezone, and extra header"


def row_pc13(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc13-") as td:
        root = Path(td)
        st = ScratchStore(root)
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        # (a) Nested symlink (120000) inside contributed/<id1>/sub/link.
        cid1, cfiles1 = make_valid_contribution("alpha", "1.0.0", "a")
        sym_files = base_public_files(cfiles1)
        sym_files["contributed/" + cid1 + "/sub/link"] = ("120000", "blob", st.blob(b"target.txt"))
        land_sym = st.commit_files(sym_files, [pub_cut], "Land symlink inside contributed\n", author=OTHER_WRITER, date=1700000030)

        rep_sym = root / "rep_sym.json"
        ps = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land_sym,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_sym),
        ])
        if ps.returncode != exp["symlink_exit"]:
            return False, "symlink in contributed exit=%d" % ps.returncode
        rs = json.loads(rep_sym.read_text(encoding="utf-8"))
        if not rs["refused"] or rs["refused"][0] != {"rule": exp["symlink_rule"], "path": land_sym}:
            return False, "symlink refusal mismatch: %r" % (rs["refused"],)

        # (b) Nested gitlink (160000) inside contributed/<id2>/sub/mod.
        cid2, cfiles2 = make_valid_contribution("beta", "2.0.0", "b")
        git_files = base_public_files(cfiles2)
        git_files["contributed/" + cid2 + "/sub/mod"] = ("160000", "commit", priv1)
        land_git = st.commit_files(git_files, [pub_cut], "Land gitlink inside contributed\n", author=OTHER_WRITER, date=1700000040)

        rep_git = root / "rep_git.json"
        pg = r.call_tool([
            "publish", "--repo", str(st.repo), "--private-commit", priv1, "--public-tip", land_git,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000110", "--report", str(rep_git),
        ])
        if pg.returncode != exp["gitlink_exit"]:
            return False, "gitlink in contributed exit=%d" % pg.returncode
        rg = json.loads(rep_git.read_text(encoding="utf-8"))
        if not rg["refused"] or rg["refused"][0] != {"rule": exp["gitlink_rule"], "path": land_git}:
            return False, "gitlink refusal mismatch: %r" % (rg["refused"],)
        return True, "refused nested symlink (%s) and gitlink (%s)" % (land_sym[:12], land_git[:12])


def row_pc5_r3_relrepo(r: Runner, exp: dict) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory(prefix="pc-pc5-rel-") as td:
        root = Path(td)
        st = ScratchStore(root, repo_name="open")
        list_p, list_sha = write_aux(root, "list.txt", b"private/\n")
        writer_p, _ = write_aux(root, "writer.txt", (PUB_WRITER + "\n").encode("utf-8"))

        priv1 = st.commit_files(base_private_files(), [], "Private release\n", date=1700000010)
        pub_cut = st.commit_files(base_public_files(), [], "Initial open cut\n", date=1700000020)

        # Relative --repo open (word in fixed message) must succeed for publish and hold.
        rep_pub = root / "rep_pub.json"
        pp = r.call_tool([
            "publish", "--repo", "open", "--private-commit", priv1, "--public-tip", pub_cut,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(writer_p),
            "--date", "1700000100", "--report", str(rep_pub),
        ], cwd=root)
        if pp.returncode != exp["relative_publish_exit"]:
            return False, "relative --repo open publish exit=%d stderr=%s" % (pp.returncode, pp.stderr.strip())
        pub_commit = pp.stdout.strip()

        rep_hold = root / "rep_hold.json"
        ph = r.call_tool([
            "hold", "--repo", "open", "--publish-commit", pub_commit, "--public-tip", pub_cut,
            "--private-commit", priv1, "--list", str(list_p), "--list-sha256", list_sha,
            "--writer", str(writer_p), "--report", str(rep_hold),
        ], cwd=root)
        if ph.returncode != exp["relative_hold_exit"]:
            return False, "relative --repo open hold exit=%d stderr=%s" % (ph.returncode, ph.stderr.strip())

        # Absolute repo path in writer is still refused.
        abs_writer_p, _ = write_aux(
            root, "abs_writer.txt", ("Pub %s <p@example.com>\n" % str(st.repo.resolve())).encode("utf-8")
        )
        rep_abs = root / "rep_abs.json"
        pa = r.call_tool([
            "publish", "--repo", "open", "--private-commit", priv1, "--public-tip", pub_cut,
            "--list", str(list_p), "--list-sha256", list_sha, "--writer", str(abs_writer_p),
            "--date", "1700000110", "--report", str(rep_abs),
        ], cwd=root)
        if pa.returncode != exp["abs_path_in_writer_exit"]:
            return False, "abs path in writer exit=%d" % pa.returncode
        ra = json.loads(rep_abs.read_text(encoding="utf-8"))
        if not any(x["rule"] == exp["abs_path_rule"] for x in ra["refused"]):
            return False, "abs path rule mismatch: %r" % (ra["refused"],)
        return True, "relative --repo open publish=0 hold=0; abs path in writer refused"


HANDLERS = {
    "c1_landing_between_two_publishes": row_c1,
    "c2_commit_outside_root_refused": row_c2,
    "c3_private_contributed_disagrees_and_private_only": row_c3,
    "c4_tip_moved_hold_refuses": row_c4,
    "c5_carry_names_landing_and_admit_exit_0": row_c5,
    "c6_add_then_remove_outside_root_refused": row_c6,
    "m1_merge_commit_two_parents_refused": row_m1,
    "m2_fixed_first_line_wrong_writer_or_changed_contributed": row_m2,
    "m3_undo_landing_admitted_and_private_still_holding_refused": row_m3,
    "m4_pc5_no_private_id_in_public_object": row_m4,
    "pc6_publish_report_feeds_open_cut_scan": row_pc6,
    "pc3b_first_line_clean_history": row_pc3b_clean,
    "pc3b_near_miss_not_taken_for_publish": row_pc3b_nearmiss,
    "pc12_histories_not_disjoint_refused": row_pc12,
    "pc3_r3_publish_strict_message_tz_headers": row_pc3_r3,
    "pc13_contributed_symlink_and_gitlink_refused": row_pc13,
    "pc5_r3_relative_repo_word_not_refused": row_pc5_r3_relrepo,
}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Run publish_carry.py pinned test rows.")
    ap.add_argument("--tool-path", default=str(DEFAULT_TOOL), help="Path to publish_carry.py under test.")
    ap.add_argument("--row", action="append", default=[], help="Run only named row id(s).")
    args = ap.parse_args(argv)

    tool_path = Path(args.tool_path).resolve()
    if not tool_path.is_file():
        sys.stderr.write("run_rows: tool not found: %s\n" % tool_path)
        return 2

    doc = json.loads(ROWS_PATH.read_text(encoding="utf-8"))
    rows = doc.get("rows", [])
    if not rows:
        sys.stderr.write("run_rows: ROWS.json holds no rows\n")
        return 2
    if doc.get("fixed_first_line") != FIXED_FIRST_LINE:
        sys.stderr.write("run_rows: fixed_first_line mismatch in ROWS.json\n")
        return 2

    selected = set(args.row)
    passed = 0
    failed = 0
    ran = 0
    for row in rows:
        rid = row["id"]
        if selected and rid not in selected:
            continue
        ran += 1
        handler = HANDLERS.get(rid)
        if handler is None:
            print("FAIL %s: no handler registered" % rid)
            failed += 1
            continue
        runner = Runner(tool_path)
        try:
            ok, msg = handler(runner, row["expect"])
        except Exception as exc:
            ok, msg = False, "exception %s: %s" % (type(exc).__name__, exc)
        if ok and runner.calls == 0:
            ok, msg = False, "fault: row passed with nothing run"
        if ok:
            print("PASS %s (%s, calls=%d): %s" % (rid, row["requirement"], runner.calls, msg))
            passed += 1
        else:
            print("FAIL %s (%s, calls=%d): %s" % (rid, row["requirement"], runner.calls, msg))
            failed += 1

    if ran == 0:
        sys.stderr.write("run_rows: fault: zero rows ran\n")
        return 2
    print("ROWS: passed=%d failed=%d total=%d" % (passed, failed, passed + failed))
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
