"""Assemble an in-tree record from two production runs and an independent review."""
import subprocess
import sys
from pathlib import Path


if __name__ == "__main__":
    tool = Path(__file__).resolve().with_name("verify.py")
    raise SystemExit(subprocess.call([sys.executable, "-I", "-B", str(tool), "record", *sys.argv[1:]]))
