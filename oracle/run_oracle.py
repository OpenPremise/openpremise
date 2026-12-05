#!/usr/bin/env python3
"""REBUILD-001 P0-2/P0-3: the comparator job's driver on an oracle seat (a suite host holding R1's sealed inputs).

    cd <pinned gate root> && python3.14 -E -s -B -m oracle.run_oracle --pin PIN.json --tree NEW_TREE_DIR --new-commit SHA
                                       [--sets all | SET_ID ...] [--out-dir DIR]

ORACLE-PIN.json (in the new tree, reviewed like code):
  old_sha          main's pinned commit (the clean-baseline sha; REBUILD-001 rev 2 re-pins it)
  old_producer     argv template run in an Assure checkout at old_sha on the host; {input} {profile} {out} substituted
  new_producer     argv template run in NEW_TREE_DIR; {input} {profile} {out} substituted. null: the new tree has
                   no entry yet, so no new reading is made and every input reads absent (each set FAILs C1 0/N)
                   (in either template an element that is exactly {extra} becomes the input's own `extra` list from
                   the SET-MANIFEST, zero or more arguments in order; the extra is part of both cache keys)
  sets             [{"manifest": host path of R1's SET-MANIFEST.json, "inputs_root": host path of the sealed inputs}]
                   (a set may also name "manifest_sha256": the manifest file's sha256, checked for every set before
                   any producer runs; a mismatch, a missing file or a value that is not 64 lowercase hex is refused)
  unit_roots       {profile: [new-tree paths whose bytes make that profile's (machine, rules, premises)]}
  cache_dir        host path; never copied off the host
  provenance_sha256  the pinned sha256 of oracle/PROVENANCE-FIELDS.json; any other list is refused (TARGET §8 T4)
  trace_reach      true: the new producer runs under `strace -f -e trace=open,openat,openat2` and every new-tree file it
                   opened is its reach. Per input, the computed extraction-closure digest = sha256 over the sorted
                   "<path> <sha256>" lines of that reach (TARGET §8 T1: a claimed extractor.closure_sha256 that differs
                   is a difference); per profile, the union is held to `closures[profile]` (T2: unreached or undeclared
                   paths fail). A cached new reading keeps the reach recorded when it was produced.
  closures         {profile: [new-tree paths]}: the declared extraction closure (T2)
  producer_user    the unprivileged user the new tree's producer and certificate_emit run
                   as, inside a new network namespace (`unshare -n`, then `setpriv --reuid/--regid --clear-groups`;
                   no network); default "nobody". A harness that is not root needs `sandbox_helper` (a root-owned
                   wrapper doing the same; the suite hosts restrict unprivileged user namespaces), else the producer is
                   refused. The producer reads the tree and its input and writes only into a
                   per-run output directory (that user's when the harness is root, else a fresh sticky one), whose one
                   regular file the pinned harness copies without following a link. The old producer (Assure at old_sha)
                   runs the same way.
  certificate_emit argv template run in NEW_TREE_DIR for a new reading {reading} that writes its certificate's Lean
                   files into {dir}; the oracle seat runs ci/tools/lean_check.py on {dir} and every theorem that passes
                   becomes {theorem: statement sha256} in the verified map (C3 is verified, not self-reported)
For each set and input: the old reading is cached by sha256(old_sha, input sha256, profile, extra, old_producer argv,
the gate's projections); the new reading by
sha256(new-tree unit hash for the profile, input sha256, new_producer argv), where the unit hash is sha256 over the
sorted (path, sha256) of every file under unit_roots[profile] (REBUILD-001: comparator results cached by content hash of
(machine, rules, premises), so unchanged units cost nothing). A missing new reading is produced twice (R4: each set
runs twice for determinism); a cached one was checked when it was produced. Then oracle/compare.py compares the set.
Inputs never leave the host and readings stay in cache_dir; only compare-report.json (counts + diff ids) is written to
--out-dir for upload. A private evaluation set's report carries counts only. Stdlib only."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

from oracle import compare  # the pinned gate root is the import root (-m from it; P0-10's python_roots)


def sha_file(p):
    h = hashlib.sha256()
    with open(p, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def unit_hash(tree, roots):
    lines = []
    for root in roots:
        base = Path(tree) / root
        files = [base] if base.is_file() else sorted(p for p in base.rglob("*") if p.is_file()) if base.is_dir() else []
        for f in files:
            lines.append("%s %s" % (f.relative_to(tree).as_posix(), sha_file(f)))
    return hashlib.sha256("\n".join(sorted(lines)).encode()).hexdigest()


SANDBOX_USER = ["nobody"]
SANDBOX_HELPER = [None]


def sandbox_prefix():
    """No network and an unprivileged user for the producer. As root: `unshare -n` (a new
    network namespace with only a down loopback) then `setpriv` to the producer user, with no new privileges and no
    capabilities (`--no-new-privs --inh-caps=-all --bounding-set=-all`: a setuid binary the producer execs gains
    nothing; the pin's sandbox_helper does the same). The suite hosts restrict
    unprivileged user namespaces (kernel.apparmor_restrict_unprivileged_userns = 1), so a harness that is not root uses
    the pin's `sandbox_helper` (a root-owned wrapper doing the same, installed by the host setup); with neither, the producer is
    refused rather than run unsandboxed."""
    if os.geteuid() == 0:
        import pwd
        pw = pwd.getpwnam(SANDBOX_USER[0])
        if pw.pw_uid == 0 or pw.pw_gid == 0:   # the producer is never root, whatever names it
            raise RuntimeError("the producer user %r resolves to uid/gid 0: refused, the producer is not run" % SANDBOX_USER[0])
        return ["unshare", "-n", "--", "setpriv", "--no-new-privs", "--inh-caps=-all", "--bounding-set=-all",
                "--reuid=%d" % pw.pw_uid, "--regid=%d" % pw.pw_gid, "--clear-groups", "--"]
    if SANDBOX_HELPER[0]:
        return list(SANDBOX_HELPER[0])
    raise RuntimeError("no sandbox: the harness is not root and the pin names no sandbox_helper; the producer is not run")


def producer_argv(argv, item, profile, out, extra=()):
    """The producer's argv: `{input}`, `{profile}` and `{out}` are formatted in each element, and an element that is
    exactly `{extra}` is replaced by the input's own extra arguments (zero or more, each one argument, in order).
    `{extra}` anywhere else, or an extra that is not a list of strings, is refused. An extra may not override the
    template, so a row cannot rebind what the producer reads away from the input whose sha keyed the reading. The
    template's flags are its elements that start with `-`, each taken up to any `=` (`--out={out}` is `--out`):
    - against a long flag (`--out`), an extra is refused when its own part before `=` is that flag, or a prefix of it
      of three characters or more (`--ou`, which argparse takes as `--out`);
    - against a short flag (`-o`), an extra that starts with a single `-` is refused when that flag's letter is
      anywhere after the dash (`-o`, `-ox`, `-vo`: attached values and clustered letters alike)."""
    if not isinstance(extra, (list, tuple)) or not all(isinstance(x, str) for x in extra):
        raise ValueError("an input's extra must be a list of strings")
    longs = {a.split("=", 1)[0] for a in argv if a.startswith("--") and len(a) > 2}
    shorts = {a[1] for a in argv if a.startswith("-") and not a.startswith("--") and len(a) > 1}
    for x in extra:
        name = x.split("=", 1)[0]
        if (x.startswith("--") and len(name) > 2 and any(fl == name or fl.startswith(name) for fl in longs)) or \
                (x.startswith("-") and not x.startswith("--") and any(c in shorts for c in x[1:])):
            raise ValueError("an input's extra may not repeat or override the template's own flag")
    cmd = []
    for a in argv:
        if a == "{extra}":
            cmd.extend(extra)
        elif "{extra}" in a:
            raise ValueError("{extra} must be a whole argv element of the producer template")
        else:
            cmd.append(a.format(input=str(item), profile=profile, out=str(out)))
    return cmd


def projections_sha():
    """sha256 over the sorted "<path> <sha256>" lines of the gate's oracle/projections/*.py: the old producer imports its
    projection from the gate copy (k1_capture imports k1), so a changed projection is a changed producer."""
    d = Path(__file__).resolve().parent / "projections"
    return hashlib.sha256("\n".join("%s %s" % (p.name, sha_file(p)) for p in sorted(d.glob("*.py"))).encode()).hexdigest()


def old_key(pin, isha, profile, extra=()):
    """The old reading's cache key: the old sha, the input's bytes, its profile, its extra arguments, the old_producer
    argv and the gate's projections. A changed capture, or a changed projection it imports, never reuses a cached old
    reading."""
    return hashlib.sha256(("old|%s|%s|%s|%s|%s|%s" % (pin["old_sha"], isha, json.dumps(profile), json.dumps(list(extra)),
                                                      json.dumps(pin.get("old_producer")), projections_sha())
                           ).encode()).hexdigest()


def new_key(tree, pin, isha, profile, extra=()):
    """The new reading's cache key: the unit roots' content, the input, the producer argv and the extra arguments."""
    return hashlib.sha256(("new|%s|%s|%s|%s|%s" % (unit_hash(tree, pin["unit_roots"].get(profile, [])), isha,
                                                   json.dumps(profile), json.dumps(pin["new_producer"]),
                                                   json.dumps(list(extra)))).encode()).hexdigest()


def produce(argv, cwd, item, profile, out, trace=False, extra=()):
    """Run a producer in the sandbox into a per-run output directory it can write, then copy its one output to `out`;
    with trace, return the sorted tree-relative paths of regular files it opened (strace from outside the sandbox).
    As root the directory is made the producer user's (0700). A harness that is not root cannot give it away, so the
    directory is a fresh sticky 1777 one under a 0711 parent the harness owns: the producer, another uid, can create its
    output there. Either way the output is copied once without following a link or waiting on a FIFO, and only when it
    is a regular file owned by the producer user with one link: with no mount namespace any local uid can reach /tmp,
    so a file another uid planted first, or a hard link, is refused, and a producer cannot point the harness at a file
    only the harness may read. Invariant: produce() calls never run concurrently on one host (one runner registration,
    one job at a time), since every producer runs as the same user; a second concurrent runner needs distinct producer
    users or a private mount of the output directory."""
    import pwd
    pw = pwd.getpwnam(SANDBOX_USER[0])
    producer_uid = pw.pw_uid
    parent = Path(tempfile.mkdtemp(prefix="produce-"))
    if os.geteuid() == 0:
        outdir = parent
        os.chmod(outdir, 0o700)
        os.chown(outdir, pw.pw_uid, pw.pw_gid)
    else:
        os.chmod(parent, 0o711)
        outdir = parent / "out"
        outdir.mkdir()
        os.chmod(outdir, 0o1777)
    tmp_out = outdir / "reading.json"
    cmd = sandbox_prefix() + producer_argv(argv, item, profile, tmp_out, extra)
    tlog = None
    if trace:
        tlog = str(out) + ".strace"
        cmd = ["strace", "-f", "-qq", "-e", "trace=open,openat,openat2", "-o", tlog, "--"] + cmd
    proc = subprocess.run(cmd, cwd=cwd, capture_output=True, timeout=1800)
    if proc.returncode != 0:
        shutil.rmtree(parent, ignore_errors=True)
        raise RuntimeError("producer failed (exit %d): %s" % (proc.returncode, proc.stderr.decode("utf-8", "replace")[-300:]))
    try:   # no link followed, no FIFO waited on: only a regular file is read
        fd = os.open(tmp_out, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(fd, "rb") as fh:
            st = os.fstat(fh.fileno())
            if not stat.S_ISREG(st.st_mode):
                raise OSError(0, "not a regular file")
            if st.st_uid != producer_uid or st.st_nlink != 1:
                raise OSError(0, "not the producer's own single-link file")
            Path(out).write_bytes(fh.read())
    except OSError as e:
        shutil.rmtree(parent, ignore_errors=True)
        raise RuntimeError("producer output is missing or not a regular file: %s" % e.strerror) from None
    shutil.rmtree(parent, ignore_errors=True)
    if not trace:
        return None
    root, reach = Path(cwd).resolve(), set()
    for line in Path(tlog).read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.search(r'open(?:at2?)?\((?:AT_FDCWD|\d+), "([^"]+)"', line) or re.search(r'open\("([^"]+)"', line)
        if not m or "= -1" in line:
            continue
        f = (Path(cwd) / m.group(1)).resolve() if not m.group(1).startswith("/") else Path(m.group(1)).resolve()
        if f.is_file() and root in f.parents:
            reach.add(f.relative_to(root).as_posix())
    os.remove(tlog)
    return sorted(reach)


def closure_digest(tree, reach):
    return hashlib.sha256("\n".join(sorted("%s %s" % (p, sha_file(Path(tree) / p)) for p in reach)).encode()).hexdigest()


def cached(cache, key, make):
    dest = cache / key[:2] / (key + ".json")
    if dest.is_file():
        return dest, True
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        out = Path(tmp) / "reading.json"
        make(out)
        side = Path(str(out) + ".reach.json")
        if side.is_file():
            os.replace(side, Path(str(dest) + ".reach.json"))
        os.replace(out, dest)
    return dest, False


def main(argv=None):
    ap = argparse.ArgumentParser(description="REBUILD-001: the comparator job's driver on an oracle seat.")
    ap.add_argument("--pin", required=True)
    ap.add_argument("--tree", required=True)
    ap.add_argument("--new-commit", required=True)
    ap.add_argument("--old-tree", required=True, help="an Assure checkout at the pin's old_sha on this host")
    ap.add_argument("--sets", nargs="+", default=["all"])
    ap.add_argument("--out-dir", default="oracle-out")
    a = ap.parse_args(argv)
    pin = json.loads(Path(a.pin).read_text(encoding="utf-8"))
    cache = Path(pin["cache_dir"])
    out_dir = Path(a.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    prov = str(Path(__file__).resolve().parent / "PROVENANCE-FIELDS.json")
    if pin.get("provenance_sha256") and sha_file(prov) != pin["provenance_sha256"]:
        print("run_oracle: %s is not the pinned provenance list (%s): refused" % (prov, pin["provenance_sha256"]))
        return 2
    provenance = json.loads(Path(prov).read_text(encoding="utf-8"))["fields"]
    for s in pin["sets"]:  # a set naming its manifest's sha is checked before any producer runs
        want = s.get("manifest_sha256")
        if want is None:
            continue
        if not (isinstance(want, str) and len(want) == 64 and all(c in "0123456789abcdef" for c in want)):
            print("run_oracle: the set at %s names a manifest_sha256 that is not 64 lowercase hex: refused" % s["manifest"])
            return 2
        try:
            got = sha_file(s["manifest"])
        except OSError:
            got = None
        if got != want:
            print("run_oracle: %s is not the pinned manifest (%s): refused" % (s["manifest"], want))
            return 2
    no_new = pin.get("new_producer") is None
    trace = bool(pin.get("trace_reach"))
    SANDBOX_USER[0] = pin.get("producer_user", "nobody")
    SANDBOX_HELPER[0] = pin.get("sandbox_helper")
    lean_check = Path(__file__).resolve().parent.parent / "ci" / "tools" / "lean_check.py"   # the pinned gate's, never the tree's
    rc = 0
    for s in pin["sets"]:
        manifest = json.loads(Path(s["manifest"]).read_text(encoding="utf-8"))
        if a.sets != ["all"] and manifest["set"] not in a.sets:
            continue
        old_dir, new_dir, re_dir = (Path(tempfile.mkdtemp(prefix=p, dir=cache)) for p in ("old-", "new-", "rerun-"))
        hits = {"old": 0, "new": 0}
        computed, observed, verified = {}, {}, {}
        try:
            for item in manifest["inputs"]:
                iid, isha, profile = str(item["id"]), item["sha256"], item.get("profile", "")
                extra = item.get("extra", [])
                if not isinstance(extra, list) or not all(isinstance(x, str) for x in extra):
                    print("run_oracle: input %s of set %s has an extra that is not a list of strings: refused"
                          % (iid, manifest["set"]))
                    return 2
                src = Path(s["inputs_root"]) / item.get("path", iid)
                okey = old_key(pin, isha, profile, extra)
                p, hit = cached(cache, okey, lambda out: produce(pin["old_producer"], a.old_tree, src, profile, out,
                                                                extra=extra))
                hits["old"] += hit
                shutil.copyfile(p, old_dir / (iid + ".json"))
                if no_new:  # no new entry: the reading is absent, and nothing else is made for it
                    continue
                nkey = new_key(a.tree, pin, isha, profile, extra)
                def make_new(out, src=src, profile=profile, extra=extra):
                    reach = produce(pin["new_producer"], a.tree, src, profile, out, trace, extra=extra)
                    if reach is not None:
                        Path(str(out) + ".reach.json").write_text(json.dumps(reach))
                p, hit = cached(cache, nkey, make_new)
                hits["new"] += hit
                shutil.copyfile(p, new_dir / (iid + ".json"))
                if trace:
                    rpath = Path(str(p) + ".reach.json")
                    reach = json.loads(rpath.read_text()) if rpath.is_file() else []
                    computed[iid] = closure_digest(a.tree, reach)
                    observed.setdefault(profile, set()).update(reach)
                if pin.get("certificate_emit") and lean_check.is_file():
                    with tempfile.TemporaryDirectory(prefix="cert-", dir=cache) as cdir:
                        os.chmod(cdir, 0o777)
                        cmd = sandbox_prefix() + [x.format(reading=str(p), dir=cdir) for x in pin["certificate_emit"]]
                        if subprocess.run(cmd, cwd=a.tree, capture_output=True, timeout=600).returncode == 0:
                            rep = Path(cdir) / "lean-report.json"
                            subprocess.run([sys.executable, "-I", "-B", str(lean_check), "--root", cdir, "--out", str(rep)],
                                           capture_output=True, timeout=1800)
                            if rep.is_file():
                                for r in json.loads(rep.read_text()).get("results", []):
                                    if r.get("result") == "pass":
                                        verified.update({n: h for n, h in (r.get("statements") or {}).items()})
                if hit:
                    shutil.copyfile(p, re_dir / (iid + ".json"))
                else:
                    produce(pin["new_producer"], a.tree, src, profile, re_dir / (iid + ".json"), extra=extra)
            res, _detail = compare.compare(manifest, old_dir, new_dir, provenance, None, re_dir,
                                           verified if pin.get("certificate_emit") else None, computed if trace else None)
            res["closure_gate"] = compare.closure_gate(pin.get("closures", {}), observed) if trace and not no_new else []
        finally:
            for d in (old_dir, new_dir, re_dir):
                shutil.rmtree(d, ignore_errors=True)
        res.update({"schema": compare.SCHEMA, "manifest_sha256": compare.sha(Path(s["manifest"]).read_bytes()),
                    "provenance_sha256": sha_file(prov), "old_sha": pin["old_sha"], "new_commit": a.new_commit,
                    "cache_hits": hits})
        (out_dir / ("compare-%s.json" % manifest["set"])).write_text(json.dumps(res, indent=1, sort_keys=True) + "\n")
        why = compare.refusal(res)   # 0 inputs, or fewer than expected_inputs: never PASS, as the P5 gate reads it
        ok = res["identical"] == res["inputs"] and not res["nondeterministic"] and not res["closure_gate"] and not why
        for line in res["closure_gate"]:
            print(line)
        if why:
            print("REFUSED: " + why)
        rc |= 0 if ok else 1
        print("C1 %s %s: %s; nondeterministic %d; cache hits old %d new %d of %d" % (
            manifest["set"], "PASS" if ok else "FAIL", res["c1"], res["nondeterministic"], hits["old"], hits["new"],
            res["inputs"]))
    return rc


if __name__ == "__main__":
    sys.exit(main())
