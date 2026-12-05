"""The two settings of git's background upkeep, as a git call of the row sees them in the row's tree.

    python3 -I -B read_upkeep.py --tree TREE --report REPORT.json

It runs `git config --get gc.auto` and `git config --get maintenance.auto` in TREE, in the environment it was given
(the row's: the one the fixture's own git calls were made in), and writes each to REPORT.json as the text git printed,
or null where git printed none (the key unset). It writes nothing else and refuses nothing; its exit is 0.
"""
import argparse
import json
import subprocess

ap = argparse.ArgumentParser()
ap.add_argument("--tree", required=True)
ap.add_argument("--report", required=True)
a = ap.parse_args()


def get(key: str):
    p = subprocess.run(["git", "-C", a.tree, "config", "--get", key], capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else None


with open(a.report, "w", encoding="utf-8") as f:
    json.dump({"refused": [], "gc_auto": get("gc.auto"), "maintenance_auto": get("maintenance.auto")}, f)
