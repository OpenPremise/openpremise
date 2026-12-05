#!/usr/bin/env python3
"""Check production Django's URL census and middleware components with intact raw evidence."""

import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[3]
SESSION = "django.contrib.sessions.middleware.SessionMiddleware"
SIGNIN = "django.contrib.auth.middleware.AuthenticationMiddleware"
SETTINGS = f'''SECRET_KEY = "fixture-placeholder"
ROOT_URLCONF = "siteapp.urls"
MIDDLEWARE = [
    "{SESSION}",
    "{SIGNIN}",
]
INSTALLED_APPS = [
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
]
'''
URLS = '''from django.http import HttpResponse
from django.urls import path

def page(request):
    return HttpResponse("page")

urlpatterns = [path("page/", page)]
'''
DECLARATION = {
    "schema": "assure.identity.declaration/v1",
    "id": "django-runtime-directory-scope",
    "stack": "python/django",
    "app_roots": ["surface"],
    "import_roots": ["surface"],
    "credentials": "none",
    "libraries": [{"name": "django", "version": "5.2.17", "lock_locator": "requirements.txt:1"}],
    "interpreter_release": "3.14.8",
    "config_surfaces": [{
        "kind": "env",
        "locator": "DJANGO_SETTINGS_MODULE",
        "assertion": "DJANGO_SETTINGS_MODULE=siteapp.settings",
    }],
    "public_routes": [],
    "excluded_dispatchers": [],
}
BASE = {
    "requirements.txt": "django==5.2.17\n",
    "surface/siteapp/__init__.py": "",
    "surface/siteapp/settings.py": SETTINGS,
    "surface/siteapp/urls.py": URLS,
}
BAD = "surface/tests/helper.py"
WITH_ERROR = {
    **BASE,
    "surface/tests/__init__.py": "",
    BAD: "def incomplete(:\n",
}


def rows(facts, kind):
    return [f for f in facts if f["kind"] == kind]


def known_values(facts, kind):
    found, = rows(facts, kind)
    assert found["status"] == "known", f"{kind} was not known"
    return found["values"]


def read_case(work, kernel, pinned, files, links=()):
    source = work / "source"
    output = work / "output"
    output.mkdir(parents=True)
    for name, content in files.items():
        path = source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
    for name, target in links:
        (source / name).symlink_to(target)
    declaration = work / "declaration.json"
    declaration.write_text(json.dumps(DECLARATION), encoding="utf-8")
    snapshot = work / "snapshot.json"
    subprocess.run([
        sys.executable, "-I", "-B", ROOT / "tools/py_ast_snapshot.py",
        "--input", source, "--out", snapshot,
    ], check=True, timeout=120)
    subprocess.run([
        kernel, "check", "--profile", "python/django", "--pinned", pinned,
        "--snapshot", snapshot, "--declaration", declaration, "--out", output / "claims.json",
    ], check=True, timeout=120)
    return json.loads((output / "facts.json").read_text(encoding="utf-8"))


def closed_census(facts):
    listing = known_values(facts, "django.listing_state")
    assert listing["routes_read"] == "complete" and listing["entries"] == 1, listing
    assert listing["files_not_read"] == 0 and listing["imports_not_modelled"] == 0, listing
    entry = known_values(facts, "django.url_entry")
    assert entry["route_value"] == "page/" and entry["target"] == "view", entry
    view = known_values(facts, "django.view_ref")
    assert view["qualified"] == "siteapp.urls.page", view
    components = sorted(rows(facts, "django.path_component"), key=lambda f: f["values"]["position"])
    assert all(f["status"] == "known" and f["values"]["view"] for f in components), components
    fields = ("layer", "position", "qualified", "origin", "path")
    component_places = [tuple(f["values"][field] for field in fields) for f in components]
    assert component_places == [
        ("middleware", 0, SESSION, "library", "surface/siteapp/settings.py"),
        ("middleware", 1, SIGNIN, "library", "surface/siteapp/settings.py"),
    ], component_places
    return listing, entry, view, component_places


def assert_raw_error(facts):
    assert any(f["values"]["path"] == BAD and f["values"]["outcome"] == "syntax_error"
               for f in rows(facts, "syn.file_outcome")), f"the raw syntax refusal for {BAD} disappeared"


def withheld_census(facts):
    listing = known_values(facts, "django.listing_state")
    assert listing["routes_read"] == "gap" and listing["files_not_read"] >= 1, listing
    assert not rows(facts, "django.path_component"), "an unread production URL census yielded a component"


def run(work, kernel, pinned, before):
    def check(label, files, links=()):
        return read_case(work / label, kernel, pinned, files, links)

    baseline = closed_census(check("baseline", BASE))
    if not before:
        # All three use the same declared Django entry. Only the module lookup evidence changes.
        competing = {
            **BASE,
            "examples/siteapp/__init__.py": "",
            "examples/siteapp/settings.py": "ROOT_URLCONF = 'other.urls'\n",
            "examples/start.py": "import siteapp.settings\n",
        }
        namespace = dict(BASE)
        del namespace["surface/siteapp/__init__.py"]
        for label, files, links, reason in (
            ("competing-launch", competing, (), "ambiguous"),
            ("namespace-prefix", namespace, (), "ambiguous"),
            ("omitted-link", {**BASE, "surface/target.py": ""}, (("surface/alias.py", "target.py"),), "unread"),
        ):
            facts = check(label, files, links)
            assert facts, label
            gaps = {(row["values"]["construct"], row["values"]["withholds_kind"], row["values"]["gap_reason"])
                    for row in rows(facts, "syn.gap")}
            assert ("django.settings_module_unread", "django.settings_binding", reason) in gaps, (label, gaps)
            assert ("django.root_urlconf_unread", "django.urlconf_list", reason) in gaps, (label, gaps)
            assert not rows(facts, "django.settings_binding"), label
            assert not rows(facts, "django.url_entry"), label
            assert not rows(facts, "django.path_component"), label
            print(label, "withheld")

        # Keep the settings source unique and put the competing name at ROOT_URLCONF itself.
        facts = check("competing-url-module", {
            **BASE,
            "surface/siteapp/settings.py": SETTINGS.replace('"siteapp.urls"', '"entryurls"'),
            "surface/entryurls.py": URLS,
            "examples/entryurls.py": "urlpatterns = []\n",
            "examples/start.py": "import entryurls\n",
        })
        assert any(row["values"]["name"] == "ROOT_URLCONF" and row["values"]["value_str"] == "entryurls"
                   for row in rows(facts, "django.settings_binding"))
        assert any(row["values"]["construct"] == "django.root_urlconf_unread"
                   and row["values"]["withholds_name"] == "entryurls"
                   and row["values"]["gap_reason"] == "ambiguous" for row in rows(facts, "syn.gap"))
        assert not rows(facts, "django.url_entry")
        print("competing-url-module", "withheld")
    detached = check("detached", WITH_ERROR)
    assert_raw_error(detached)
    if before:
        withheld_census(detached)
    else:
        assert closed_census(detached) == baseline, "detached intake changed the production components"
    print("detached", "withheld at base" if before else "components retained")

    direct = {**WITH_ERROR, "surface/siteapp/urls.py": "import tests.helper\n" + URLS}
    imported = {
        **WITH_ERROR,
        "surface/siteapp/urls.py": "import service\n" + URLS,
        "surface/service.py": "from tests import helper\n",
    }
    for label, files in (("direct", direct), ("imported", imported)):
        facts = check(label, files)
        assert_raw_error(facts)
        withheld_census(facts)
        print(label, "withheld")

    note = "surface/tests/startup_note.py"
    facts = check("global-import-gap", {
        **WITH_ERROR,
        note: "import sys\nFINDERS = sys.meta_path\n",
    })
    assert_raw_error(facts)
    assert any(f["values"]["construct"] == "pysyn.import_system_changed"
               and f["values"]["extent"] == "input"
               and f["values"]["withholds_kind"] == "pysyn.module_name"
               and f["values"]["path"] == note
               for f in rows(facts, "syn.gap")), "the input-wide import gap disappeared"
    withheld_census(facts)
    print("global-import-gap", "withheld")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", required=True, type=Path)
    parser.add_argument("--pinned", required=True, type=Path)
    parser.add_argument("--baseline", action="store_true",
                        help="expect the base to withhold for the detached syntax error")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as path:
        run(Path(path), args.kernel.resolve(), args.pinned.resolve(), args.baseline)


if __name__ == "__main__":
    main()
