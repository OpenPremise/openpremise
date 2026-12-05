#!/usr/bin/env python3
"""REBUILD-001 P0-3b: the public comparator. It reads every public set under oracle/public/ of the GATE copy (the
base commit's, never the head's) and compares the head kernel's K1 readings with the old core's pinned projections.

    cd GATE && python3.14 -E -s -B -m oracle.public_compare --gate GATE --kernel KERNEL \
        --head-kernel HEAD/kernel --base-kernel BASE/kernel --out-dir OUT

**Each set** is oracle/public/<set>/ with SET-MANIFEST.json, inputs/<id>/ and old/<id>.json. The manifest has:
- `set`, `class`: "public", and `held_out`: false;
- `projection` (rebuild.k1-projection/v1);
- `python`: the exact CPython version the old projections and their snapshots were made with;
- `old_sha`;
- `inputs[]`: {id, sha256 (sha256 of the sorted `sha256  path` listing of inputs/<id>/), old_sha256}.

Before the form test a manifest's bytes are read whole and given to oracle/compare.py's read_manifest(), the one
reading of a manifest's bytes in both tools: decoded as strict UTF-8, with no byte order mark (a leading U+FEFF is
refused by the parse), and parsed by json.loads; bytes that are not UTF-8, and a text the parser refuses with a
ValueError or, at any depth, a RecursionError, are the setup error "manifest form: the manifest is not one JSON object
whose inputs is a list of objects". A manifest that cannot be read as UTF-8 JSON, or whose form is not the one
oracle/compare.py's manifest_form() holds (one object, `inputs` a list of objects; `set` a text of 1 to 64 ASCII
lowercase letters, digits, underscores or hyphens, the first a letter or a digit; each `id` a text of 1 to 64 ASCII
letters, digits, full stops, underscores or hyphens, the first a letter or a digit, no two equal once ASCII letters are
lowered), is a setup error: an id and a set's name of another form are a setup error, and no path is made from them.

**For every set:**
- **Setup checks**, in this order. The set's folder, by lstat, must be a directory, else the setup error "the set's
  folder, its inputs/ or its old/ is not a folder". Its SET-MANIFEST.json is opened without following a link and
  without waiting (O_NOFOLLOW, O_NONBLOCK) and must be, by fstat of what was opened, a regular file, else (an OSError
  at the open, the fstat or the read included) the setup error "the manifest is not a regular file"; its bytes are
  read from that open file. Then the manifest's read and its form (above). A set that fails any of these four has that
  one setup error and no other check of it runs. Then the running interpreter must be CPython at the manifest's
  `python` exactly. Then the set's inputs/ and old/, where they exist, by lstat must be directories, else the setup
  error "the set's folder, its inputs/ or its old/ is not a folder" and no item of the set is checked. Then each item
  in list order: its input's own path, where it exists, by lstat must be a directory (else "input N is not a folder"),
  and every entry beneath it, walked without following a link, a directory or a regular file (a link, a FIFO, a socket
  or a device is a setup error naming the input's place N in the list, counted from 0, never its id), since the
  listing's hash passes over anything but a regular file; an entry the walk cannot list, or whose kind it cannot read,
  is the setup error "input <id> cannot be listed" (the id has passed the id form; no path and no OS message is
  printed); the input listing must match its
  manifest sha; and its old projection must match its manifest sha, an old projection that cannot be read being "old
  reading N cannot be read". Anything else is a setup error, exit 2, and nothing is compared. The setup checks run
  before the K1 entry is read, before any kernel is started and before anything is made under OUT (OUT itself is made
  first).
- **Per input**, the new side follows K1-CLI.md:
  - tools/py_ast_snapshot.py over inputs/<id>/;
  - `KERNEL k1 --snapshot S --declaration inputs/<id>/declaration.json --out A`, twice, for the rerun;
  - oracle/projections/k1.py projection of each artifact.

  A kernel run that exits nonzero, or an artifact k1.py refuses, leaves that reading absent.
- **The kernel runs sandboxed**, as `nobody` in a new network namespace (`unshare -n`, then `setpriv`; through
  `sudo -n` when the comparator is not root). The only place it can write is its own per-run output directory. GATE
  is meant to be root-owned and read-only, which the hosted job ensures and re-checks after the run, so neither the
  kernel nor the build that made it can rewrite the yardstick: the inputs, the old projections, SET-MANIFEST.json
  and this code. The snapshot and the projection are the gate's own code and run as the comparator's user.
- **The comparison** is oracle/compare.py over the set: the old side is old/, the new side is the first run and the
  rerun is the second. The report goes to OUT/compare-<set>.json.

**Whether the kernel's K1 entry is declared** is read from --head-kernel and --base-kernel (each a kernel/ copy, as
data). It is declared when Cargo would build a binary named assure-kernel there: a `[[bin]]` of that name, or, with
autobins on, src/main.rs in the package assure-kernel, or src/bin/assure-kernel.rs, or src/bin/assure-kernel/main.rs.
- **Declared at neither:** the setup checks run, then "kernel K1 entry absent at head: comparator not run" is printed
  and the exit is 0. That is main until K1-SK, so a push to main stays green.
- **Declared at the base but not at the head:** refused (exit 1). A head cannot drop the entry to skip the compare.
- **Declared, and no binary at --kernel:** refused (exit 1). Otherwise every set is compared.

Exit 0 only when every set reads C1 N/N with nothing nondeterministic. Stdlib only.

Not established: that a set's manifest is the one two readers read. Work that would establish it: none here (the
comparator takes it from the base's copy, and a landing changes it); the readers of the change.
Not established: that an item's `sha256` and `old_sha256` are held to a form. Work that would establish it: a unit
that holds them to a form (they are compared as texts with digests computed here, and reach no path).
Not established: that a producer follows a link inside an input. Work that would establish it: a unit that shows
whether one would (an input holding a link is refused before that could matter).
Not established: that the sealed comparison driver (oracle/run_oracle.py) holds the same form. Work that would
establish it: the same form test, called by that driver before it reads a set.
Not established: that an input folder or file of mode 000 is a setup error when the comparator runs as the superuser.
A superuser run would list the folder and not meet this. Work that would establish it: none here (a superuser reads
what mode 000 holds); the hosted job's own user, which runs this comparator without sudo.
Not established: that a folder above the set's own (oracle/public itself, or the gate copy) that is a link is refused.
Work that would establish it: a unit that holds the gate copy's path from its root by lstat.
Not established: that an old projection old/<id>.json that is a link or a FIFO is refused. Work that would establish
it: a unit that applies the kind test to the old projections and opens each without following a link or waiting."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import pwd
import stat
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

KERNEL_USER = "nobody"


def sha_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def listing_sha(d: Path) -> str:
    """sha256 of the sorted `sha256  path` lines of every regular file under d."""
    rows = sorted("%s  %s\n" % (sha_bytes(p.read_bytes()), p.relative_to(d).as_posix())
                  for p in d.rglob("*") if p.is_file() and not p.is_symlink())
    return sha_bytes("".join(rows).encode("utf-8"))


def plain_tree(d: Path) -> bool:
    """Whether d, by lstat, is a directory and every entry beneath it, walked without following a link, is a
    directory or a regular file. An entry it cannot list or whose kind it cannot read raises the OSError to its
    caller, which setup_errors() makes the setup error that the input cannot be listed."""
    if not stat.S_ISDIR(os.lstat(d).st_mode):
        return False
    todo = [d]
    while todo:
        with os.scandir(todo.pop()) as entries:
            for e in entries:
                if e.is_dir(follow_symlinks=False):
                    todo.append(e.path)
                elif not e.is_file(follow_symlinks=False):
                    return False
    return True


FOLDERS_NOT_FOLDERS = "the set's folder, its inputs/ or its old/ is not a folder"
MANIFEST_NOT_REGULAR = "the manifest is not a regular file"


def _lstat_dir(p: Path) -> bool:
    """Whether p, by lstat (a link is not followed), is a directory; False when lstat raises."""
    try:
        return stat.S_ISDIR(os.lstat(p).st_mode)
    except OSError:
        return False


def setup_errors(sdir: Path) -> tuple:
    """(the set's setup errors, its parsed manifest or None), in the module docstring's order. A set whose folder,
    manifest kind, manifest read or manifest form fails has that one error and no other check of it runs."""
    from oracle import compare  # the gate copy's comparator holds the manifest's one reading and one form
    if not _lstat_dir(sdir):
        return [FOLDERS_NOT_FOLDERS], None
    try:  # without following a link and without waiting on a FIFO; then the kind of what was opened
        fd = os.open(sdir / "SET-MANIFEST.json", os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    except OSError:
        return [MANIFEST_NOT_REGULAR], None
    try:
        with os.fdopen(fd, "rb") as f:
            if not stat.S_ISREG(os.fstat(f.fileno()).st_mode):
                return [MANIFEST_NOT_REGULAR], None
            data = f.read()
    except OSError:
        return [MANIFEST_NOT_REGULAR], None
    try:
        m = compare.read_manifest(data)
    except compare.ManifestUnread as e:
        return ["manifest form: " + str(e)], None
    why = compare.manifest_form(m)
    if why is not None:
        return ["manifest form: " + why], None
    errs = []
    if (platform.python_implementation(), platform.python_version()) != ("CPython", m.get("python")):
        errs.append("interpreter %s %s is not the set's CPython %s" % (platform.python_implementation(),
                                                                      platform.python_version(), m.get("python")))
    if any(os.path.lexists(p) and not _lstat_dir(p) for p in (sdir / "inputs", sdir / "old")):
        return errs + [FOLDERS_NOT_FOLDERS], m
    for n, it in enumerate(m.get("inputs") or []):
        iid = str(it.get("id"))
        d, o = sdir / "inputs" / iid, sdir / "old" / (iid + ".json")
        if os.path.lexists(d) and not _lstat_dir(d):
            errs.append("input %d is not a folder" % n)
        else:
            try:
                plain = not os.path.lexists(d) or plain_tree(d)
            except OSError:
                plain = None
                errs.append("input %s cannot be listed" % iid)  # iid has passed the id form; no path, no OS text
            if plain is False:
                errs.append("input %d holds an entry that is not a regular file or a folder" % n)
            elif plain:
                try:
                    same = d.is_dir() and listing_sha(d) == it.get("sha256")
                except OSError:
                    same = None
                    errs.append("input %d cannot be read" % n)
                if same is False:
                    errs.append("input %s does not match its manifest sha" % iid)
        try:
            same = o.is_file() and sha_bytes(o.read_bytes()) == it.get("old_sha256")
        except OSError:
            same = None
            errs.append("old reading %d cannot be read" % n)
        if same is False:
            errs.append("old projection %s does not match its manifest sha" % iid)
    return errs, m


def declares_k1(kdir: Path) -> bool:
    """Whether the kernel/ copy at kdir declares a binary target named assure-kernel, as Cargo would build it. A
    Cargo.toml that does not parse, or whose `bin` is not a list, raises ValueError (a setup error)."""
    c = kdir / "Cargo.toml"
    if not c.is_file():
        return False
    d = tomllib.loads(c.read_text(encoding="utf-8"))
    bins = d.get("bin", [])
    if not isinstance(bins, list):
        raise ValueError("kernel/Cargo.toml: `bin` is not a list")
    if any(isinstance(b, dict) and b.get("name") == "assure-kernel" for b in bins):
        return True
    pkg = d.get("package") if isinstance(d.get("package"), dict) else {}
    if pkg.get("autobins", True) is False:
        return False
    return (pkg.get("name") == "assure-kernel" and (kdir / "src/main.rs").is_file()) or \
        (kdir / "src/bin/assure-kernel.rs").is_file() or (kdir / "src/bin/assure-kernel/main.rs").is_file()


def sandbox_prefix() -> list:
    """As run_oracle runs a producer: `unshare -n`, then `setpriv` to KERNEL_USER with no new privileges and no capabilities,
    through `sudo -n` when not root; KERNEL_USER at uid or gid 0, a missing tool or a refused sudo: the reading is absent."""
    pw = pwd.getpwnam(KERNEL_USER)
    if pw.pw_uid == 0 or pw.pw_gid == 0: raise RuntimeError("KERNEL_USER %r resolves to uid/gid 0" % KERNEL_USER)
    return ([] if os.geteuid() == 0 else ["sudo", "-n"]) + ["unshare", "-n", "--", "setpriv", "--no-new-privs", "--inh-caps=-all",
        "--bounding-set=-all", "--reuid=%d" % pw.pw_uid, "--regid=%d" % pw.pw_gid, "--clear-groups", "--"]


def reading(gate: Path, kernel: Path, d: Path, out: Path, work: Path) -> bool:
    """One new-side K1 reading of input d, projected to out; False when any step fails (the reading is absent). The
    snapshot goes to a fresh directory only this user can write; the kernel, sandboxed, writes only to a fresh
    sticky world-writable directory of its own (its --out's)."""
    n = len(list(work.iterdir()))
    sdir, kdir = work / ("s%d" % n), work / ("k%d" % n)
    sdir.mkdir(mode=0o755)
    kdir.mkdir()
    kdir.chmod(0o1777)
    snap, art = sdir / "snapshot.json", kdir / "artifact.json"
    py = [sys.executable, "-I", "-B"]
    if subprocess.run(py + [str(gate / "tools/py_ast_snapshot.py"), "--input", str(d), "--out", str(snap)],
                      capture_output=True).returncode != 0:
        return False
    snap.chmod(0o644)
    try:
        r = subprocess.run(sandbox_prefix() + [str(kernel), "k1", "--snapshot", str(snap), "--declaration",
                                               str(d / "declaration.json"), "--out", str(art)],
                           capture_output=True, timeout=600)
    except (OSError, KeyError, RuntimeError, subprocess.TimeoutExpired):
        return False
    if r.returncode != 0:
        return False
    try:  # the kernel's output, copied once without following a link, is what gets projected
        fd = os.open(art, os.O_RDONLY | os.O_NOFOLLOW)
        with os.fdopen(fd, "rb") as f:
            (sdir / "artifact.json").write_bytes(f.read())
    except OSError:
        return False
    p = subprocess.run([sys.executable, "-E", "-s", "-B", "-m", "oracle.projections.k1", "--fixture", str(d),
                        "--artifact", str(sdir / "artifact.json"), "--out", str(out)], cwd=gate, capture_output=True)
    return p.returncode == 0 and out.is_file()


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="REBUILD-001 P0-3b: the public comparator over oracle/public/")
    ap.add_argument("--gate", required=True, help="the base commit's gate copy (ci/, oracle/, tools/)")
    ap.add_argument("--kernel", required=True, help="the head's built kernel binary (K1-CLI.md), if any")
    ap.add_argument("--head-kernel", required=True, help="the head's kernel/ (read as data: is K1 declared?)")
    ap.add_argument("--base-kernel", required=True, help="the base commit's kernel/ (read as data)")
    ap.add_argument("--out-dir", required=True)
    a = ap.parse_args(argv)
    gate, kernel, out = Path(a.gate).resolve(), Path(a.kernel), Path(a.out_dir)
    out.mkdir(parents=True, exist_ok=True)
    from oracle import compare  # the gate copy's comparator: run with -m from the gate root, as run_oracle is
    sets = sorted(p.parent for p in (gate / "oracle/public").glob("*/SET-MANIFEST.json"))
    if not sets:
        print("public_compare: no public set at base: refused")
        return 1
    manifests = {}
    for sdir in sets:
        errs, m = setup_errors(sdir)
        if errs:
            for e in errs:
                print("SETUP-ERROR %s: %s" % (sdir.name, e))
            return 2
        manifests[sdir] = m
    try:
        at_head, at_base = declares_k1(Path(a.head_kernel)), declares_k1(Path(a.base_kernel))
    except (ValueError, OSError) as e:
        print("SETUP-ERROR kernel/Cargo.toml: %s" % e)
        return 2
    if at_base and not at_head:
        print("public_compare: the base declares the kernel K1 entry and the head does not: refused")
        return 1
    if not at_head:
        print("public_compare: kernel K1 entry absent at head: comparator not run")
        return 0
    if not kernel.is_file():
        for sdir, m in manifests.items():
            print("C1 %s REFUSED: kernel K1 entry declared but no binary at head: refused" % m["set"])
        return 1
    prov = json.loads((gate / "oracle/PROVENANCE-FIELDS.json").read_text(encoding="utf-8"))["fields"]
    ok = True
    for sdir, m in manifests.items():
        new, rerun = out / ("new-" + m["set"]), out / ("rerun-" + m["set"])
        new.mkdir(exist_ok=True)
        rerun.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(prefix="public-compare-", ignore_cleanup_errors=True) as w:
            Path(w).chmod(0o711)  # the sandboxed kernel may pass through, never list or create
            for it in m["inputs"]:
                d = sdir / "inputs" / str(it["id"])
                reading(gate, kernel, d, new / (str(it["id"]) + ".json"), Path(w))
                reading(gate, kernel, d, rerun / (str(it["id"]) + ".json"), Path(w))
        res, _detail = compare.compare(m, sdir / "old", new, prov, None, rerun)
        res.update({"schema": compare.SCHEMA, "manifest_sha256": sha_bytes((sdir / "SET-MANIFEST.json").read_bytes())})
        (out / ("compare-%s.json" % m["set"])).write_text(json.dumps(res, indent=1, sort_keys=True) + "\n")
        why = compare.refusal(res)   # 0 inputs, or fewer than expected_inputs: never PASS, as the P5 gate reads it
        good = res["identical"] == res["inputs"] and not res["nondeterministic"] and not why
        ok = ok and good
        if why:
            print("REFUSED: " + why)
        print("C1 %s %s: %s; differing %d (%d diff ids); absent %d; nondeterministic %d" % (
            m["set"], "PASS" if good else "FAIL", res["c1"], res["differing_inputs"], len(res["diff_ids"]),
            res["absent"], res["nondeterministic"]))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
