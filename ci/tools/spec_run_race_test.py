#!/usr/bin/env python3
"""The spec runner's two hand-over walks, over an entry gone between the walk's listing and its lchown.

    python3 -I -B ci/tools/spec_run_race_test.py

spec_run gives a row's work directory to another user by a walk: `verdict` for a view with run_as, `kernel_run` for a
kernel view. Git's background upkeep, where a row's git leaves it on, takes objects/maintenance.lock in the row's
repository and drops it after the git call that started it has returned, so the walk can list the lock and find it
gone at its lchown. This file plants that race where it can be planted, in this process: os.walk is wrapped so that
it removes the lock after the folder that holds it is listed and before the walk yields that listing. Each walk runs on
a work directory of known entries, given to this process's own user and group (no superuser needed); what follows the
walk in each function (the tool's run; the kernel user's process count) is replaced by a stop, so the walk alone runs.
Each expectation is a literal: the walk ends, every entry still present is handed, and the gone entry, offered to
lchown once, is passed over.
Not established: the race as git itself makes it, which falls when it falls; here the wrapper removes the lock at the
one point where the race can fall.
"""
import os
import pwd
import shutil
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import spec_run  # noqa: E402

GONE = "tree/.git/objects/maintenance.lock"
PRESENT = [".", "aux", "state", "tree", "tree/.git", "tree/.git/HEAD", "tree/.git/objects", "tree/a.txt"]


class Stop(Exception):
    """The point after the hand-over: reached only where the walk ended."""


def plant(work: Path):
    """The work directory as a row's stands when it is handed: tree (with its .git and the upkeep's lock) and aux;
    state is made by spec_run's Ctx, as for a row."""
    (work / "tree/.git/objects").mkdir(parents=True)
    (work / "aux").mkdir()
    (work / "tree/a.txt").write_text("a\n", encoding="utf-8")
    (work / "tree/.git/HEAD").write_text("ref: refs/heads/main\n", encoding="utf-8")
    (work / GONE).write_text("", encoding="utf-8")


def listing(work: Path) -> list:
    """Every entry under work, and work itself, as a path relative to it, once each."""
    out = {"."}
    for d, dirs, files in os.walk(work):
        out |= {os.path.relpath(os.path.join(d, x), work) for x in dirs + files}
    return sorted(out)


def hand_over(call, work: Path) -> dict:
    """Run `call` (one of spec_run's two walks, then a Stop) under the planted race; what the walk did."""
    real_walk, real_lchown = os.walk, os.lchown
    gone, handed = [], set()
    lock = work / GONE

    def walk(top, *a, **k):
        for d, dirs, files in real_walk(top, *a, **k):
            if Path(d) == lock.parent and lock.name in files:
                os.unlink(lock)   # listed, then gone before its lchown: the race, planted
            yield d, dirs, files

    def lchown(p, uid, gid):
        try:
            real_lchown(p, uid, gid)
        except FileNotFoundError:
            gone.append(os.path.relpath(p, work))
            raise
        handed.add(os.path.normpath(os.path.relpath(p, work)))

    error, stopped = None, False
    with mock.patch.object(os, "walk", walk), mock.patch.object(os, "lchown", lchown):
        try:
            call()
        except Stop:
            stopped = True
        except FileNotFoundError as e:
            error = "FileNotFoundError " + os.path.relpath(e.filename, work)
        except spec_run.SetupError as e:
            error = "SetupError " + str(e)
    return {"error": error, "gone_at_lchown": sorted(gone), "handed": sorted(handed), "stopped": stopped}


class HandOver(unittest.TestCase):
    def setUp(self):
        self.work = Path(tempfile.mkdtemp(prefix="spec-race-")).resolve()
        self.addCleanup(shutil.rmtree, self.work, ignore_errors=True)
        plant(self.work)
        self.user = pwd.getpwuid(os.getuid()).pw_name

    def test_run_as_hand_over_passes_over_a_vanished_entry(self):
        work = self.work
        row = {"id": "race/run-as", "tool": "race", "fixture": {"kind": "git-tree"}, "args": [], "expect": {"exit": 0}}
        tools = {"race": {"script": "ci/tools/none.py", "needs": ["root"], "run_as": self.user}}

        def stop(*a, **k):
            raise Stop()

        def call():
            with mock.patch.object(spec_run, "verdict_runs", stop):
                spec_run.verdict(row, tools, work, work / "tree", {}, work, {}, {})
        got = hand_over(call, work)
        self.assertEqual(got, {"error": None, "gone_at_lchown": ["tree/.git/objects/maintenance.lock"],
                               "handed": [".", "aux", "state", "tree", "tree/.git", "tree/.git/HEAD",
                                          "tree/.git/objects", "tree/a.txt"], "stopped": True})
        self.assertEqual(listing(work), PRESENT)

    def test_kernel_hand_over_passes_over_a_vanished_entry(self):
        work = self.work
        row = {"id": "race/kernel", "tool": "race-kernel", "fixture": {"kind": "git-tree"}, "args": ["check"],
               "expect": {"exit": 0}}
        t = {"kernel": True, "needs": ["kernel"], "run_as": self.user, "kernel_flags": {}, "kernel_seconds": 1}
        kern = spec_run.Kern()
        kern.uid, kern.gid = os.getuid(), os.getgid()

        def stop(*a, **k):
            raise Stop()

        def call():
            ctx = spec_run.Ctx(row, t, work, work / "tree", {}, work, {}, None)
            with mock.patch.object(spec_run, "user_procs", stop):
                spec_run.kernel_run(row, t, ctx, work, {}, kern)
        got = hand_over(call, work)
        self.assertEqual(got, {"error": None, "gone_at_lchown": ["tree/.git/objects/maintenance.lock"],
                               "handed": [".", "aux", "state", "tree", "tree/.git", "tree/.git/HEAD",
                                          "tree/.git/objects", "tree/a.txt"], "stopped": True})
        self.assertEqual(listing(work), PRESENT)


if __name__ == "__main__":
    unittest.main(verbosity=2)
