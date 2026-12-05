"""The build_kernel adversary shims (ci/spec rows only, never a host): oracle/build_kernel.py runs unchanged, and one fixed
shim performs another local user's act at one named point of the build, so a row can see build_kernel's own check
refuse it. Run as a module from the gate root (`-E -s -B -m ci.tools.build_kernel_shims`), as closure_gate is:

    --shim none|squat|junk|planted [--without listing|owner] --scratch-root DIR
        --pin PIN --tree TREE --cache-root CACHE [--env-out FILE] --report FILE   (passed to build_kernel unchanged)

  none     no act (the shim's own plant: the same build reads built)
  squat    as `daemon`, makes <w>/target (mode 0777) while the harness holds w sticky 1777: the producer's target/ is then
           not its own (run as the non-root harness user, whose CI-only sudoers line allows only this act and junk's)
  junk     as `daemon`, leaves an entry <w>/config beside target/ and home/ in the same window
  planted  just before the copy out of target/release, gives target/release/kernel to `daemon` (run as root)

Each act wraps exactly one call in build_kernel's namespace: os.chmod (squat, junk; acting only on the call whose mode is
0o1777 and whose path is the build's w, once) or copy_regular_only (planted; acting only on the copy out of the build's
target/release, once). The real function is then called with the same arguments, and its result or exception passes
through unchanged: no check's code, argument or result is touched, only the filesystem the check reads. Every act stays
under --scratch-root, which must hold the pin's build_scratch and the cache root (else exit 2).

--without names one check removed from a scratch copy of build_kernel.py (listing: the {home, target} alone-in-w test;
owner: copy_regular_only's owner/mode test), so a row can show that, with the shim acting, the build then reads built:
the refusal is the check's, not the shim's. The removed text must occur exactly once (else exit 2). The copy is made from
this gate's own bytes in a scratch gate under --scratch-root (the gate's top-level oracle/ files, build_kernel.py
edited, and this file), and the same shim runs there in a child process (`-E -s -B -m` from that scratch gate),
so nothing here loads code by any dynamic form."""
import argparse
import json
import shutil
import os
import pwd
import subprocess
import sys
from pathlib import Path

ADVERSARY = "daemon"
WITHOUT = {   # check -> (the exact text of the check in oracle/build_kernel.py, its removal)
    "listing": ('                if got != ["home", "target"] or st is None or not stat.S_ISDIR(st.st_mode) or st.st_uid != pw.pw_uid \\\n'
                '                        or st.st_mode & 0o7777 != 0o755:\n',
                '                if False:\n'),
    "owner": ("        if owner_uid is not None and (st.st_uid != owner_uid or st.st_mode & 0o022):\n",
              "        if False:\n"),
}


def under(p, root: Path) -> bool:
    p = Path(p).resolve()
    return p == root or root in p.parents


def scratch_gate(without, scratch_root: Path) -> Path:
    """A scratch copy of the gate's files this shim runs with, its build_kernel.py with one check removed."""
    gate = Path(__file__).resolve().parents[2]
    text, removal = WITHOUT[without]
    src = (gate / "oracle/build_kernel.py").read_text(encoding="utf-8")
    if src.count(text) != 1:
        raise SystemExit("build_kernel_shims: the %s check is not exactly once in build_kernel.py" % without)
    g = scratch_root / ("gate-without-" + without)
    (g / "oracle").mkdir(parents=True)
    (g / "ci/tools").mkdir(parents=True)
    for f in sorted((gate / "oracle").iterdir()):   # the gate's top-level oracle files (build_kernel's imports among them)
        if f.is_file() and not f.is_symlink():
            shutil.copyfile(f, g / "oracle" / f.name)
    shutil.copyfile(gate / "ci/tools/build_kernel_shims.py", g / "ci/tools/build_kernel_shims.py")
    (g / "oracle/build_kernel.py").write_text(src.replace(text, removal), encoding="utf-8")
    return g


def as_adversary(*argv):
    """The adversary's act, as `daemon` (sudo -n: the CI-only line allows mkdir and touch as daemon, nothing else)."""
    subprocess.run(["/usr/bin/sudo", "-n", "-u", ADVERSARY, *argv], check=True, capture_output=True, timeout=60)


def main(argv=None):
    ap = argparse.ArgumentParser(description="build_kernel with one fixed adversary shim (ci/spec rows only)", allow_abbrev=False)
    ap.add_argument("--shim", required=True, choices=("none", "squat", "junk", "planted"))
    ap.add_argument("--scratch-root", required=True)
    ap.add_argument("--without", choices=sorted(WITHOUT))
    for f in ("--pin", "--tree", "--cache-root", "--report"):
        ap.add_argument(f, required=True)
    ap.add_argument("--env-out")
    args = sys.argv[1:] if argv is None else list(argv)
    seen = [x.split("=", 1)[0] for x in args if x.startswith("--")]
    if len(seen) != len(set(seen)):   # a flag given twice is refused, never resolved to its last value
        ap.error("an option is given more than once: %s" % sorted({f for f in seen if seen.count(f) > 1}))
    a = ap.parse_args(args)
    rest = ["--pin", a.pin, "--tree", a.tree, "--cache-root", a.cache_root, "--report", a.report]
    if a.env_out:
        rest += ["--env-out", a.env_out]
    root = Path(a.scratch_root).resolve()
    try:
        pin = json.loads(Path(a.pin).read_text(encoding="utf-8"))
        scratch = Path(pin["kernel"]["build_scratch"]).resolve()
        cache = Path(a.cache_root).resolve()
    except (ValueError, KeyError, TypeError, OSError) as e:
        print("build_kernel_shims: setup error: %s" % e)
        return 2
    if not (under(scratch, root) and under(cache, root)):
        print("build_kernel_shims: setup error: the pin's build_scratch and the cache root must be under --scratch-root")
        return 2
    if a.shim in ("squat", "junk") and os.geteuid() == 0:
        print("build_kernel_shims: setup error: squat and junk run as the non-root harness (the w window is its path)")
        return 2
    if a.shim == "planted" and os.geteuid() != 0:
        print("build_kernel_shims: setup error: planted runs as root (it gives a file to another uid)")
        return 2
    if a.without:   # the same shim, in a child process over a scratch gate whose build_kernel lacks that one check
        g = scratch_gate(a.without, root)
        child = [sys.executable, "-E", "-s", "-B", "-m", "ci.tools.build_kernel_shims", "--shim", a.shim,
                 "--scratch-root", str(root), *rest]
        p = subprocess.run(child, cwd=g, capture_output=True, text=True, timeout=3600)
        sys.stdout.write(p.stdout)
        sys.stderr.write(p.stderr)
        print("build_kernel_shims: ran without the %s check (scratch gate %s)" % (a.without, g))
        return p.returncode
    from oracle import build_kernel as B
    acted = []
    if a.shim in ("squat", "junk"):
        real = os.chmod

        def chmod(path, mode, *args, **kw):
            result = real(path, mode, *args, **kw)
            p = Path(path)
            if not acted and mode == 0o1777 and p.name == "w" and p.parent.parent.resolve() == scratch:
                acted.append(str(p))
                if a.shim == "squat":
                    as_adversary("/usr/bin/mkdir", "-m", "0777", "--", str(p / "target"))
                else:
                    as_adversary("/usr/bin/touch", "--", str(p / "config"))
            return result
        B.os.chmod = chmod
    elif a.shim == "planted":
        real_copy = B.copy_regular_only
        other = pwd.getpwnam(ADVERSARY)

        def copy_regular_only(src, dst, owner_uid=None):
            s = Path(src)
            if not acted and s.name == "release" and s.parent.name == "target" and under(s, scratch):
                acted.append(str(s))
                os.lchown(s / "kernel", other.pw_uid, other.pw_gid)
            return real_copy(src, dst, owner_uid=owner_uid)
        B.copy_regular_only = copy_regular_only
    try:
        rc = B.main(rest)
    finally:
        if a.shim in ("squat", "junk"):
            B.os.chmod = real
    print("build_kernel_shims: shim %s %s" % (a.shim, ("acted at " + acted[0]) if acted else "did not act"))
    return rc


if __name__ == "__main__":
    sys.exit(main())
