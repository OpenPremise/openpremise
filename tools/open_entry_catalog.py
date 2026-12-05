"""Read the finite-model catalog with the verifier in this installation."""
import json
from pathlib import Path
import subprocess
import sys


def entries(root, profile=None):
    verifier = Path(__file__).resolve().parents[1] / "ci/tools/open_entry_views.py"
    result = subprocess.run([sys.executable, "-I", "-B", str(verifier), "catalog", "--root", str(root)],
                            capture_output=True)
    if result.returncode:
        raise ValueError(result.stderr.decode("utf-8", errors="replace").strip())
    return [row for row in json.loads(result.stdout) if profile is None or row["profile"] == profile]
