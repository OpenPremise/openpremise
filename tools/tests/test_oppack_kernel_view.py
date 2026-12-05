"""Check both reviewed kernel flag sets against the existing single-user isolation contract."""
import copy
import json
from pathlib import Path
import unittest

from ci.tools import spec_run


SPEC = Path(__file__).resolve().parents[2] / "ci/spec"


def validate(table, rows=()):
    spec_run.kernel_table_check(table, table["tools"], rows, {})


class KernelViewPair(unittest.TestCase):
    def setUp(self):
        self.table = json.loads((SPEC / "TOOLS.json").read_bytes())

    def test_published_combination_and_original_solo_view(self):
        validate(self.table)
        del self.table["tools"]["kernel_oppack"]
        validate(self.table)

    def test_closed_controls_keep_their_original_diagnostics(self):
        cases = json.loads((SPEC / "META.json").read_bytes())["cases"]
        names = {"kernel-view-extra-key", "kernel-view-no-run-as", "kernel-user-shared-view",
                 "kernel-table-two-kernel-views", "kernel-user-in-pin-set", "kernel-user-in-list-value"}
        for case in cases:
            if case["id"] in names:
                with self.subTest(case=case["id"]), self.assertRaises(spec_run.SetupError) as caught:
                    validate(json.loads((SPEC / "meta" / case["id"] / "table.json").read_bytes()))
                for line in case["expect_lines"]:
                    self.assertIn(line, str(caught.exception))
                names.remove(case["id"])
        self.assertFalse(names)

    def test_pack_view_is_bounded_to_the_same_process_identity(self):
        for key, value in (("run_as", "somebody"), ("kernel_seconds", 1), ("args", [])):
            with self.subTest(key=key):
                table = copy.deepcopy(self.table)
                table["tools"]["kernel_oppack"][key] = value
                with self.assertRaises(spec_run.SetupError):
                    validate(table)
        for flag, kinds in (("--pinned", ["tree"]), ("--unknown", ["tree"]), ("--repository", ["head"]),
                            ("--unlisted", ["state"])):
            with self.subTest(flag=flag):
                table = copy.deepcopy(self.table)
                table["tools"]["kernel_oppack"]["kernel_flags"][flag] = kinds
                with self.assertRaises(spec_run.SetupError):
                    validate(table)
        with self.assertRaises(spec_run.SetupError):
            validate(self.table, [(SPEC, {"id": "host", "fixture": {
                "aux": {"config": {"text": '{"producer_user": "spec-kernel"}'}}}})])
        del self.table["tools"]["kernel"]
        with self.assertRaises(spec_run.SetupError):
            validate(self.table)


if __name__ == "__main__":
    unittest.main()
