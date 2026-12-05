"""Exercise the publication policy through its installed test module."""
from pathlib import Path
import subprocess
import sys
import unittest


class PublicInputs(unittest.TestCase):
    def test_publication_policy(self):
        subprocess.run([sys.executable, "-E", "-s", "-S", "-B", "-m", "unittest",
                        "ci.tools.open_entry_tests.public_input_policy"], check=True,
                       cwd=Path(__file__).resolve().parents[2])


if __name__ == "__main__":
    unittest.main()
