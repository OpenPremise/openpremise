"""Exercise the production Flask census while retaining the complete intake record."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[3]
APP = '''from flask import Flask
app = Flask(__name__)

@app.get("/page")
def page():
    return "page"
'''
DECLARATION = {
    "id": "runtime-directory-scope", "schema": "assure.python-auth.declaration/v1",
    "language": "python", "idiom": "flask-session-decorator",
    "app_roots": ["surface"], "import_roots": ["surface"],
    "app_objects": [{"module": "app", "name": "app"}], "registrations_complete": True,
    "libraries": [], "session_identity_key": "member", "session_state_keys": [],
    "guards": [], "identity_writers": [], "elevation_writers": [], "signout_views": [],
    "public_routes": [], "machinery": "as_sent", "simulation": True,
    "physical_validation": False, "self_approved": False, "release_allowed": False,
    "execution_authorized": False, "hardware_authorized": False, "industrial_release_authorized": False,
}
BROKEN = "def incomplete(:\n"
DIRECTORIES = ("tests", "examples", "docs")


def read_case(work, kernel, pinned, files, declaration):
    src = work / "source"
    out = work / "output"
    out.mkdir(parents=True)
    for name, content in files.items():
        p = src / "surface" / name
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(content)
    (work / "declaration.json").write_text(json.dumps(declaration))
    subprocess.run([sys.executable, "-I", "-B", ROOT / "tools/py_ast_snapshot.py",
                    "--input", src, "--out", work / "snapshot.json"], check=True)
    subprocess.run([kernel, "check", "--profile", "python/flask", "--pinned", pinned,
                    "--snapshot", work / "snapshot.json", "--declaration", work / "declaration.json",
                    "--out", out / "claims.json"], check=True)
    facts = json.loads((out / "facts.json").read_text())
    machinery, = [f["values"] for f in facts if f["kind"] == "flask.machinery"]
    routes = {f["values"]["at"]: f["values"]["listed"] for f in facts if f["kind"] == "flask.route"}
    return facts, machinery, routes


def run(kernel, pinned, work, before):
    _, baseline, baseline_routes = read_case(work / "baseline", kernel, pinned, {"app.py": APP}, DECLARATION)
    assert baseline["census"] == "read" and baseline_routes["GET /page"] is not None
    for folder in DIRECTORIES:
        bad = folder + "/helper.py"
        files = {"app.py": APP, folder + "/__init__.py": "", bad: BROKEN}
        clean, machine, routes = read_case(
            work / (folder + "-local"), kernel, pinned,
            {**files, bad: 'LABEL = "included"\n', "app.py": "import " + folder + ".helper\n" + APP},
            DECLARATION,
        )
        assert any(f["kind"] == "syn.import_target"
                   and f["values"]["site_path"] == "surface/app.py"
                   and f["values"]["path"] == "surface/" + bad
                   and f["values"]["outside_input"] is False for f in clean)
        print(folder, "local", machine["census"])
        trials = [
            ("detached", "", {}, False),
            ("declared", "", {}, True),
            ("opaque-export", "from flask import deferred_feature\n", {}, True),
            ("direct", "import " + folder + ".helper\n", {}, True),
            ("transitive", "import service\n", {"service.py": "from " + folder + " import helper\n"}, True),
            ("computed", "import service\n",
             {"service.py": "from importlib import import_module\nimport_module(next_module())\n"}, True),
        ]
        for label, prefix, extra, retain in trials:
            facts, machine, routes = read_case(work / (folder + "-" + label), kernel, pinned,
                                              {**files, **extra, "app.py": prefix + APP},
                                              {**DECLARATION, "app_roots": ["surface", "surface/" + folder]}
                                              if label == "declared" else DECLARATION)
            assert any(f["kind"] == "syn.file_outcome" and f["values"]["path"] == "surface/" + bad
                       and f["values"]["outcome"] == "syntax_error" for f in facts)
            if retain or before:
                assert machine["census"] == "files_not_read" and "surface/" + bad in machine["files_not_read"]
                assert routes.get("GET /page") is None
            else:
                assert machine["census"] == baseline["census"] and machine["listing"] == baseline["listing"]
                assert machine["files_not_read"] == "" and routes == baseline_routes
            print(folder, label, machine["census"])


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--kernel", required=True, type=Path)
    ap.add_argument("--pinned", required=True, type=Path)
    ap.add_argument("--baseline", action="store_true",
                    help="record that the base also withholds for a detached syntax error")
    args = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        run(args.kernel.resolve(), args.pinned.resolve(), Path(tmp), args.baseline)
