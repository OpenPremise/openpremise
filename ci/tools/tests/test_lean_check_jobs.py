"""The Lean gate's parallel compile: the order it takes files in, its --jobs value, and a report equal to the serial one.

The scheduler cases run no Lean. The report case runs the pinned Lean on a small tree of its own at --jobs 1 and at
--jobs 4 and compares the two reports with each result's `seconds` taken out, and the printed lines whole; it is
skipped where no Lean 4.35.0 is found (REBUILD_LEAN, or the gate's default path)."""
import io
import json
import sys
import os
import tempfile
import threading
import time
import unittest
from contextlib import redirect_stdout
from pathlib import Path

from ci.tools import lean_check as lc


class JobCount(unittest.TestCase):
    def test_auto_is_bounded(self):
        jobs = lc.job_count("auto")
        self.assertTrue(1 <= jobs <= lc.JOBS_AUTO_MOST)

    def test_positive_integers(self):
        self.assertEqual([lc.job_count(t) for t in ("1", "4", "12", "9999")], [1, 4, 12, 9999])

    def test_refused_values(self):
        for text in ("0", "-1", "01", "x", "", "1.5", "10000", " 4"):
            self.assertIsNone(lc.job_count(text), text)

    def test_cli_refuses_a_bad_value_as_a_setup_error(self):
        with tempfile.TemporaryDirectory() as root:
            err = io.StringIO()
            from contextlib import redirect_stderr
            with redirect_stderr(err):
                self.assertEqual(lc.main(["--root", root, "--jobs", "0"]), 2)
            self.assertIn("--jobs takes auto or a positive integer", err.getvalue())


class InOrder(unittest.TestCase):
    # a tree of imports: e and f are leaves, d imports both, c imports d, b imports e, a imports c and b
    DEPS = {"e": [], "f": [], "d": ["e", "f"], "c": ["d", "e", "f"], "b": ["e"], "a": ["b", "c", "d", "e", "f"]}
    ORDER = ["e", "f", "d", "c", "b", "a"]

    def run_jobs(self, jobs, fail=None, pause=0.02):
        lock, events, active, most = threading.Lock(), [], [0], [0]

        def take(f):
            with lock:
                events.append(("start", f))
                active[0] += 1
                most[0] = max(most[0], active[0])
            time.sleep(pause)
            with lock:
                active[0] -= 1
                events.append(("end", f))
            if f == fail:
                raise RuntimeError("take failed on " + f)

        lc.in_order(self.ORDER, self.DEPS, take, jobs)
        return events, most[0]

    def test_serial_is_the_order(self):
        events, most = self.run_jobs(1)
        self.assertEqual([f for kind, f in events if kind == "start"], self.ORDER)
        self.assertEqual(most, 1)

    def test_parallel_takes_each_file_once_after_its_imports(self):
        events, most = self.run_jobs(4)
        starts = [f for kind, f in events if kind == "start"]
        self.assertEqual(sorted(starts), sorted(self.ORDER))
        at = {e: i for i, e in enumerate(events)}
        for f, deps in self.DEPS.items():
            for d in deps:
                self.assertLess(at[("end", d)], at[("start", f)], (d, f))
        self.assertGreater(most, 1)
        self.assertLessEqual(most, 4)

    def test_a_cycle_waits_only_for_the_earlier_file(self):
        taken = []
        deps = {"x": ["x", "y"], "y": ["x", "y"]}
        lc.in_order(["x", "y"], deps, taken.append, 3)
        self.assertEqual(taken, ["x", "y"])

    def test_the_first_fault_is_raised_and_its_importers_are_not_taken(self):
        with self.assertRaisesRegex(RuntimeError, "take failed on d"):
            events, _ = self.run_jobs(3, fail="d")
        taken = []
        try:
            lc.in_order(self.ORDER, self.DEPS, lambda f: (taken.append(f), f == "d" and 1 / 0), 3)
        except ZeroDivisionError:
            pass
        self.assertNotIn("c", taken)
        self.assertNotIn("a", taken)


def find_lean():
    for candidate in (os.environ.get("REBUILD_LEAN"), lc.DEFAULT_LEAN,
                      str(Path.home() / ".elan/toolchains/leanprover--lean4---v4.35.0/bin/lean")):
        if candidate and Path(candidate).exists():
            lean, _ = lc.resolve_lean(candidate)
            if lean:
                return lean
    return None


LEAN = find_lean()
TREE = {
    "Base.lean": "theorem base_true : True := trivial\n",
    "Mid.lean": "import Base\ntheorem mid_true : True := base_true\n",
    "Side.lean": "import Base\ntheorem side_eq : (2 : Nat) + 2 = 4 := rfl\n",
    "Top.lean": "import Mid\nimport Side\ntheorem top_true : True := mid_true\n",
    "Bad.lean": "import Base\ntheorem bad_eq : (2 : Nat) + 2 = 5 := rfl\n",
    "AfterBad.lean": "import Bad\ntheorem after_true : True := trivial\n",
    "Word.lean": "theorem word_true : True := by native_decide\n",
    "Leaf.lean": "def leaf : Nat := 3\ntheorem leaf_eq : leaf = 3 := rfl\n",
}


@unittest.skipIf(LEAN is None, "no Lean 4.35.0 at REBUILD_LEAN or the gate's default path")
class SameReport(unittest.TestCase):
    def run_gate(self, root, out, jobs):
        printed = io.StringIO()
        with redirect_stdout(printed):
            rc = lc.main(["--root", str(root), "--lean", LEAN, "--out", str(out), "--run-id", "test", "--jobs", jobs])
        return rc, printed.getvalue(), json.loads(out.read_text(encoding="utf-8"))

    def test_jobs_four_reports_what_jobs_one_reports(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td) / "tree"
            root.mkdir()
            for name, text in TREE.items():
                (root / name).write_text(text, encoding="utf-8")
            serial = self.run_gate(root, Path(td) / "one.json", "1")
            parallel = self.run_gate(root, Path(td) / "four.json", "4")
        self.assertEqual(serial[0], 1)
        self.assertEqual(serial[0], parallel[0])
        self.assertEqual(serial[1], parallel[1])

        def timeless(report):
            for result in report["results"]:
                result.pop("seconds", None)
            return json.dumps(report, indent=1, sort_keys=True)

        self.assertEqual(timeless(serial[2]), timeless(parallel[2]))
        by = {r["file"]: r for r in parallel[2]["results"]}
        self.assertEqual(by["Top.lean"]["result"], "pass")
        self.assertEqual(by["Bad.lean"]["why_code"], "lean_rejected")
        self.assertEqual(by["AfterBad.lean"]["why_code"], "import_failed")
        self.assertEqual(by["Word.lean"]["why_code"], "forbidden_token")


class ScratchDirIsolation(unittest.TestCase):
    def test_compile_and_check_never_write_inside_shared_build_dir(self):
        """Every -o compile writes into its own private scratch dir outside build_dir, and every axiom
        check reads from a separate check dir outside build_dir, so bwrap can mount build_dir --ro-bind
        on all runs concurrently."""
        calls = []
        orig_run = lc.run_lean

        def fake_run(lean, args, cwd, lean_path, timeout_s=lc.LEAN_TIMEOUT_S):
            build_dir = Path(lean_path.split(os.pathsep)[0]).resolve()
            if "-o" in args:
                out_file = Path(args[args.index("-o") + 1])
                out_dir = out_file.parent.resolve()
                calls.append(("compile", build_dir, out_dir))
                self.assertNotEqual(out_dir, build_dir)
                self.assertFalse(out_dir.is_relative_to(build_dir))
                out_file.write_bytes(b"fake-olean")
                return 0, "", 0.01
            chk_file = Path(args[-1])
            chk_dir = chk_file.parent.resolve()
            calls.append(("check", build_dir, chk_dir))
            self.assertNotEqual(chk_dir, build_dir)
            self.assertFalse(chk_dir.is_relative_to(build_dir))
            text = chk_file.read_text(encoding="utf-8")
            marker = text.split('let mark := "', 1)[1].split('"', 1)[0]
            out = (
                marker + json.dumps({"constant": "A.t", "axioms": [], "statement": "True", "consts": ["Ext.c"]}) + "\n"
                + marker + json.dumps({"end": True, "count": 1}) + "\n"
            )
            return 0, out, 0.01

        lc.run_lean = fake_run
        try:
            with tempfile.TemporaryDirectory() as td:
                root = Path(td) / "tree"
                root.mkdir()
                (root / "A.lean").write_text("theorem t : True := trivial\n", encoding="utf-8")
                results, _ = lc.check_tree([root / "A.lean"], root, sys.executable, "Lean 4.35.0",
                                           None, "test", {}, {}, set(), None, None, None, 30, {}, None, 2)
                self.assertEqual(len(results), 1)
                self.assertEqual(results[0]["result"], "pass")
        finally:
            lc.run_lean = orig_run
        self.assertEqual([c[0] for c in calls], ["compile", "check"])
        self.assertNotEqual(calls[0][2], calls[1][2])


if __name__ == "__main__":
    unittest.main()
