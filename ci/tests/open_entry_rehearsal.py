"""Run the public admission, refusal and republication rehearsal."""
from pathlib import Path
import subprocess
import sys


if __name__ == "__main__":
    script = Path(__file__).with_name("open_entry_publication.py")
    raise SystemExit(subprocess.run([sys.executable, "-I", "-B", str(script), *sys.argv[1:]]).returncode)
