"""Exercise the serial and row-parallel spec runners through their normal CLI."""
import hashlib
import json
import os
import shutil
import stat
import subprocess
import sys
import tempfile
import threading
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from unittest.mock import patch

from ci.tools import spec_run as runner


ROOT = Path(__file__).resolve().parents[3]
RUNNER = ROOT / "ci/tools/spec_run.py"


class GroupRunnerTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.work = Path(temp.name).resolve()
        self.gate = self.work / "gate"
        self.spec = self.work / "spec"
        (self.gate / "ci/spec").mkdir(parents=True)
        self.spec.mkdir()
        self.table = self.gate / "ci/spec/TOOLS.json"
        self.table.write_text(json.dumps({"tools": {"view": {"script": "probe.py", "args": []}}}))
        (self.gate / "probe.py").write_text("raise SystemExit(0)\n")
        for n in range(6):
            group = self.spec / ("g%d" % n)
            group.mkdir()
            row = {"id": "r%d" % n, "plant": "p", "tool": "view", "fixture": {"kind": "git-tree"},
                   "fixture_sha256": hashlib.sha256(b"\n").hexdigest(), "expect": {"exit": 0}, "formal": "none yet"}
            (group / "ROWS.json").write_text(json.dumps([row]))
        (self.spec / "PLANTS.json").write_text(json.dumps({"files": {"p.py": {"plants": ["p"], "status": "covered"}}}))

    def invoke(self, *args):
        return subprocess.run([sys.executable, "-I", "-B", str(RUNNER), "--gate", str(self.gate), *map(str, args)],
                              capture_output=True, env=dict(os.environ, TMPDIR=str(self.work)))

    def compare_runs(self, expected):
        runs = []
        for n in [1, 4]:
            out = self.work / ("out%d" % n)
            timings = self.work / ("timings%d.json" % n)
            p = self.invoke("--spec", self.spec, "--base-spec", self.spec, "--root", self.work, "--out", out,
                            "--jobs", n, "--group-timings", timings)
            self.assertEqual(p.returncode, expected, (p.stdout, p.stderr))
            files = {f.name: f.read_bytes() for f in out.iterdir()}
            if expected < 2:
                self.assertEqual(set(files), {"DEFERRED.json", "spec-report.json"})
                self.assertEqual(json.loads(files["spec-report.json"])["lines"], p.stdout.decode().splitlines())
                self.assertEqual(set(json.loads(timings.read_bytes())), {"g%d" % i for i in range(6)})
            runs.append((p.stdout, p.stderr, files))
        self.assertEqual(runs[0], runs[1])
        return runs[0][0]

    def change_row(self, group, key, value):
        path = self.spec / group / "ROWS.json"
        rows = json.loads(path.read_bytes())
        rows[0][key] = value
        path.write_text(json.dumps(rows))

    def test_identical_success_reports(self):
        owner = self.spec / "groups/owner.json"
        owner.parent.mkdir()
        added = json.loads((self.spec / "g0/ROWS.json").read_bytes())[0]
        added["id"] = "dropin"
        owner.write_text(json.dumps({"group": "g0", "rows": [added]}))
        self.assertIn(b"ROW-OK r0\nROW-OK dropin\n", self.compare_runs(0))

    def test_identical_failure_order(self):
        for group in ["g2", "g4"]:
            self.change_row(group, "expect", {"exit": 1})
        output = self.compare_runs(1)
        self.assertLess(output.index(b"ROW-DIFFERS r2"), output.index(b"ROW-DIFFERS r4"))

    def test_first_setup_error_stays_in_original_place(self):
        for group in ["g2", "g3"]:
            self.change_row(group, "fixture_sha256", "0" * 64)
        output = self.compare_runs(2)
        self.assertIn(b"ROW-OK r1\n", output)
        self.assertIn(b"setup error: row r2", output)
        self.assertNotIn(b"ROW-OK r4", output)

    def test_rows_of_one_group_overlap_and_keep_order(self):
        group = Path("one-group")
        live = [(group, {"id": i}) for i in range(4)]
        # With whole-group scheduling only one worker can reach this barrier.
        barrier = threading.Barrier(len(live), timeout=5)
        later_finished = threading.Event()

        def judge(_gate, _group, row, *_args):
            barrier.wait()
            if row["id"] == 0:
                self.assertTrue(later_finished.wait(5))
            elif row["id"] == 3:
                later_finished.set()
            return row["id"]

        seconds = {}
        with patch.object(runner, "judge_row", judge):
            verdicts = list(runner.row_verdicts(None, live, {}, {}, None, None, 4, seconds))
        self.assertEqual(verdicts, [(row, row["id"]) for _, row in live])
        self.assertEqual(set(seconds), {group.name})

    def test_setup_failure_limits_work_ahead(self):
        jobs = 4
        submitted, started = [], []

        def rows():
            for i in range(1000):
                submitted.append(i)
                yield Path("single-group"), {"id": i}

        def judge(_gate, _group, row, *_args):
            started.append(row["id"])
            if row["id"] == 0:
                raise runner.SetupError("first row")
            return row["id"]

        with patch.object(runner, "judge_row", judge), self.assertRaisesRegex(runner.SetupError, "first row"):
            list(runner.row_verdicts(None, rows(), {}, {}, None, None, jobs, {}))
        self.assertLessEqual(len(submitted), 2 * jobs)
        self.assertLessEqual(len(started), len(submitted))

    def test_port_probe_excludes_another_group_bind(self):
        bus = self.work / "bus.json"
        bus.write_text('{"records": []}')
        first_state, next_state = self.work / "first", self.work / "next"
        first_state.mkdir()
        next_state.mkdir()
        probing, starting, bound = threading.Event(), threading.Event(), threading.Event()

        class Server:
            server_address = ("127.0.0.1", 9000)

            def __init__(self, *args):
                if probing.is_set():
                    bound.set()

            def serve_forever(self):
                pass

            def shutdown(self):
                pass

            def server_close(self):
                pass

        def probe(*args, **kwargs):
            probing.set()
            self.assertTrue(starting.wait(2))
            self.assertFalse(bound.wait(0.2), "a competing stub bound during the close probe")
            raise ConnectionRefusedError()

        with patch.object(runner, "ThreadingHTTPServer", Server), patch.object(runner.socket, "create_connection", probe):
            first = runner.BusStub(bus, first_state, "first")

            def next_stub():
                self.assertTrue(probing.wait(2))
                starting.set()
                return runner.BusStub(bus, next_state, "next")

            with ThreadPoolExecutor(max_workers=1) as pool:
                next_result = pool.submit(next_stub)
                self.assertTrue(first.close())
                self.assertIsInstance(next_result.result(), runner.BusStub)
            self.assertTrue(bound.is_set())

    def test_read_only_gate_can_pad_scratch_copy(self):
        path = "ci/spec/meta/replaced-over-bound"
        shutil.copytree(ROOT / path, self.gate / path)
        case = next(c for c in json.loads((ROOT / "ci/spec/META.json").read_bytes())["cases"] if c["dir"] == path)
        meta = self.gate / "meta.json"
        meta.write_text(json.dumps({"cases": [case]}))
        for f in self.gate.rglob("*"):
            if f.is_file():
                f.chmod(stat.S_IMODE(f.stat().st_mode) & ~0o222)
        replaced = self.gate / path / "spec/g/REPLACED.json"
        before = replaced.read_bytes()
        p = self.invoke("--meta", meta)
        self.assertEqual(p.returncode, 0, (p.stdout, p.stderr))
        self.assertIn(b"META-OK replaced-over-bound: exit 2", p.stdout)
        self.assertEqual(replaced.read_bytes(), before)
        self.assertEqual(replaced.stat().st_mode & 0o222, 0)


if __name__ == "__main__":
    unittest.main()
