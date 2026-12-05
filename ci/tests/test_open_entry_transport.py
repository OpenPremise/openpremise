"""Run the public transport contract against the protected tool installation."""
from pathlib import Path
import subprocess
import sys
import unittest


def run_transport(arguments=()):
    return subprocess.run(
        [sys.executable, '-E', '-s', '-S', '-B', '-m', 'ci.tools.open_entry_tests.transport', *arguments],
        cwd=Path(__file__).resolve().parents[2],
    ).returncode


class TransportContract(unittest.TestCase):
    def test_contract(self):
        self.assertEqual(run_transport(), 0)


if __name__ == '__main__':
    raise SystemExit(run_transport(sys.argv[1:]))
