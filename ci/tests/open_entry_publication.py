"""Run the public-contribution rehearsal from the installed repository."""
import os
from pathlib import Path
import sys

if __name__ == "__main__":
    os.chdir(Path(__file__).resolve().parents[2])
    os.execv(sys.executable, [sys.executable, "-E", "-s", "-S", "-B", "-m",
                             "ci.tools.open_entry_tests.publication", *sys.argv[1:]])
