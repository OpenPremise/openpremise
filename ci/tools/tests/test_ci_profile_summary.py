import hashlib
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile

from ci.tools import ci_profile_summary as summary


class Profile(unittest.TestCase):
    def test_ten_line_report_and_threshold(self):
        job = {"name": "spec-rows", "id": 17, "started_at": "2026-01-01T01:00:00Z",
               "completed_at": "2026-01-01T01:05:00Z", "steps": [], "conclusion": "success"}
        for finish, slow in [("00", False), ("01", True)]:
            job["completed_at"] = "2026-01-01T01:05:" + finish + "Z"
            data = summary.report(job, 2, {"example": 0.1})
            self.assertEqual(slow, data["over_five_minutes"])
            with tempfile.TemporaryDirectory() as tmp:
                path = Path(tmp) / "ci-timing.json"
                summary.write_report(path, data)
                self.assertEqual(10, len(path.read_text().splitlines()))
                self.assertEqual(data, json.loads(path.read_bytes()))

    def test_group_archive(self):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, "w") as z:
            z.writestr("spec-group-timings.json", '{"a": 3}')
        data = buf.getvalue()
        item = {"id": 1, "size_in_bytes": len(data), "digest": "sha256:" + hashlib.sha256(data).hexdigest(),
                "expired": False}
        with patch.object(summary, "request", return_value=data):
            self.assertEqual({"a": 3}, summary.group_seconds(item))
            item["digest"] = "sha256:" + "0" * 64
            with self.assertRaises(ValueError):
                summary.group_seconds(item)

    def test_completed_attempt_flags_slow_job_and_keeps_reports(self):
        common = {"started_at": "2026-01-01T00:00:00Z", "completed_at": "2026-01-01T00:05:01Z",
                  "conclusion": "success", "steps": [{"name": "build", "conclusion": "success",
                  "started_at": "2026-01-01T00:01:00Z", "completed_at": "2026-01-01T00:05:00Z"}]}
        jobs = [dict(common, id=10, name="cargo"), dict(common, id=11, name="spec-rows")]
        def listing(path, field):
            if path == "runs/41/attempts/2/jobs" and field == "jobs":
                return jobs
            self.assertEqual(("runs/41/artifacts", "artifacts"), (path, field))
            return [{"name": "spec-group-timings-spec-rows-1"}]
        with tempfile.TemporaryDirectory() as tmp, patch.object(summary, "pages", side_effect=listing), \
             patch.object(summary.sys, "argv", ["summary", "--run", "41", "--attempt", "2", "--out", tmp]):
            self.assertEqual(1, summary.main())
            reports = sorted(Path(tmp).glob("*/ci-timing.json"))
            self.assertEqual(2, len(reports))
            for path in reports:
                row = json.loads(path.read_text())
                self.assertIsNone(row["group_seconds"])
                self.assertEqual(240, row["steps"][0]["seconds"])
                self.assertEqual(301, row["wall_seconds"])
