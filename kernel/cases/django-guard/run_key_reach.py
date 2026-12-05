"""Check the signing-key witness at the Django kernel's actual fact output."""
import argparse
import ast
import json
from pathlib import Path
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SETTINGS = "webapp/settings.py"
URLS = "webapp/urls.py"
VIEWS = "webapp/views.py"
TOKENS = "webapp/tokens.py"


def fixture(case):
    folder = HERE / "apps" / case
    sources = json.loads((folder / "SOURCES.json").read_text())
    return {path: "\n".join(lines) for path, lines in sources.items()}, (folder / "declaration.json").read_bytes()


def cases():
    stem = "k8-r3-safe-options-literal-key"
    stock, declaration = fixture("k8-f-startproject")
    yield "stock-settings-complete", stock, declaration, SETTINGS
    yield "stock-settings-abort", stock | {SETTINGS: stock[SETTINGS] + "raise RuntimeError('startup stopped')\n"}, declaration, None
    fallback_decl = json.loads(declaration)
    fallback_decl["config_surfaces"] = []
    call = 'os.environ.setdefault("DJANGO_SETTINGS_MODULE", "webapp.settings")'
    for label, body, expected in (("entered", call, SETTINGS),
                                  ("dormant", "def choose():\n    " + call, None),
                                  ("after-stop", "raise RuntimeError('stopped')\n" + call, None)):
        files = stock | {"webapp/wsgi.py": "import os\n" + body + "\n"}
        yield "launcher-default-" + label, files, json.dumps(fallback_decl).encode(), expected
    duplicate = '    "django.contrib.auth",'
    for label, extra in (("duplicate-app", duplicate), ("missing-app", '    "unavailable_application",')):
        settings = stock[SETTINGS].replace(duplicate, duplicate + "\n" + extra)
        assert settings != stock[SETTINGS]
        yield "stock-" + label, stock | {SETTINGS: settings}, declaration, None

    separated, decl = fixture(stem)
    active, active_decl = fixture(stem + "-imported")
    assert separated[TOKENS] == active[TOKENS]
    assert separated | {VIEWS: "import webapp.tokens\n" + separated[VIEWS]} == active
    yield "unimported", separated, decl, None
    yield "imported", active, active_decl, TOKENS
    yield "import-after-raise", active | {VIEWS: "1 // 0\n" + active[VIEWS]}, active_decl, None
    yield "dormant-launcher", separated | {"webapp/wsgi.py": "import webapp.tokens\n"}, decl, None
    yield "overwritten-urlconf", active | {
        SETTINGS: active[SETTINGS] + 'ROOT_URLCONF = "webapp.spare"\n',
        "webapp/spare.py": "urlpatterns = []\n",
    }, active_decl, None
    for label, key in (("empty", ""), ("equals", "invalid=name"), ("nul", "impossible\x00name")):
        settings = active[SETTINGS].replace('"SIGNING_CONFIGURATION"', repr(key))
        assert settings != active[SETTINGS]
        yield "environment-" + label, active | {SETTINGS: settings}, active_decl, None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-check", action="store_true")
    parser.add_argument("--kernel", type=Path)
    parser.add_argument("--pinned", type=Path)
    args = parser.parse_args()
    if not args.self_check and not (args.kernel and args.pinned):
        parser.error("--kernel and --pinned are required for host checks")
    with tempfile.TemporaryDirectory() as tmp:
        for label, files, declaration, expected in cases():
            for path, source in files.items():
                if path.endswith(".py"):
                    ast.parse(source, filename=path)
            if args.self_check:
                print(label, "source checked")
                continue
            work = Path(tmp) / label
            for path, source in files.items():
                target = work / "source" / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(source, encoding="utf-8")
            decl = work / "declaration.json"
            decl.write_bytes(declaration)
            snap = work / "snapshot.json"
            subprocess.run([sys.executable, "-I", "-B", ROOT / "tools/py_ast_snapshot.py",
                            "--input", work / "source", "--out", snap], check=True, timeout=120)
            subprocess.run([args.kernel.resolve(), "check", "--profile", "python/django",
                            "--pinned", args.pinned.resolve(), "--snapshot", snap,
                            "--declaration", decl, "--out", work / "claims.json"], check=True, timeout=120)
            facts = json.loads((work / "facts.json").read_text())
            summary, = (row["values"] for row in facts if row["kind"] == "django.key_form")
            assert (summary["key_form"] == "literal") == (expected is not None), (label, summary)
            assert summary["path"] == expected, (label, summary)
            print(label, summary["key_issuer"], summary["key_form"])


if __name__ == "__main__":
    main()
