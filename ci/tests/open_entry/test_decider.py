"""Run the protected PortableDecision test suite from its installed repository."""
from pathlib import Path
import subprocess
import sys
import unittest


ROOT = Path(__file__).resolve().parents[3]
SUITE = "ci.tools.open_entry_tests.test_decider"


def run_suite(*args):
    return subprocess.call([sys.executable, "-E", "-s", "-S", "-B", "-m", SUITE, *args], cwd=ROOT)


class PortableDecision(unittest.TestCase):
    def test_protected_suite(self):
        self.assertEqual(run_suite(), 0)


if __name__ == "__main__":
    raise SystemExit(run_suite(*sys.argv[1:]))
