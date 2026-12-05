"""Run the DW R11 contract with a supplied kernel and laid Django profile."""

import argparse
import ast
import json
import logging
from pathlib import Path
import subprocess
import sys
import tempfile
from types import SimpleNamespace


TREE = Path(__file__).resolve().parents[3]
VERDICT = "IDENT-1"
RELEASE = "5.2.7"
STOCK = """MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]
INSTALLED_APPS = [
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
]
"""

URLS = """from django.urls import path
from webapp import views
urlpatterns = [path("inside/", views.inside)]
"""

DECORATED = """from django.contrib.auth.decorators import login_required
from django.http import HttpResponse

@login_required
def inside(request):
    return HttpResponse("summary")
"""

RAISING = """from django.core.exceptions import PermissionDenied
from django.http import HttpResponse

def inside(request):
    if not request.user.is_authenticated:
        raise PermissionDenied
    return HttpResponse("summary")
"""

LOGGING = """import logging
from django.http import HttpResponse
from django.shortcuts import redirect

logger = logging.getLogger(__name__)

def inside(request):
    if not request.user.is_authenticated:
        logger.warning("Sign-in required")
        return redirect("/login/")
    return HttpResponse("summary")
"""

BASE = {
    "requirements.txt": f"django=={RELEASE}\n",
    "webapp/__init__.py": "",
    "webapp/settings.py": 'SECRET_KEY = "synthetic fixture value"\nROOT_URLCONF = "webapp.urls"\n' + STOCK,
    "webapp/urls.py": URLS,
    "webapp/views.py": DECORATED,
}


def handler(expression, constructor="JsonResponse"):
    module = "django.shortcuts" if constructor == "render" else "django.http"
    urls = f"from {module} import {constructor}\n" + URLS
    urls += f"\ndef handler403(request, exception=None):\n    return {expression}\n"
    return {"webapp/views.py": RAISING, "webapp/urls.py": urls}


ENV_ALIAS = {"webapp/helper.py": "import os\n\nchange_environment = os.putenv\n"}
ENV_LITERAL = {"webapp/helper.py": 'import os\n\nos.putenv("DJANGO_SETTINGS_MODULE", "webapp.settings")\n'}
ENV_PARAMETER = {
    "webapp/helper.py": 'import os\n\ndef configure(key):\n    os.putenv(key, "webapp.settings")\n',
}
COLLISION = {
    "webapp/views.py": LOGGING,
    "webapp/logging.cpython-314-darwin.so": "a listed filename with a foreign ABI suffix\n",
}

def view_with_prefix(statement):
    return {"webapp/views.py": LOGGING.replace('        logger.warning("Sign-in required")\n',
                                               f"        {statement}\n" if statement else "")}


CUSTOM_MIDDLEWARE = {
    "webapp/settings.py": BASE["webapp/settings.py"].replace(
        '    "django.middleware.clickjacking.XFrameOptionsMiddleware",',
        '    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n    "webapp.extra_mw.CustomMiddleware",',
    ),
    "webapp/extra_mw.py": """class CustomMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        return self.get_response(request)
""",
}
MIDDLEWARE_PLACE = ("middleware_custom", "webapp/settings.py", 11)
ENV_PLACE = ("env-mutation", "webapp/helper.py", 3)

LOG_PLACE = ("logging-call-returns", "webapp/views.py", 9)


# Each row gives source changes, added import roots, general word, base word,
# and the expected assumption location or locations for a conditional decision.
CASES = {
    "json-default-dictionary": (handler('JsonResponse({"message": "denied"}, status=403)'), (), "holds", "holds", None),
    "json-default-scalar": (handler('JsonResponse("denied", status=403)'), (), "not_established", "holds", None),
    "json-explicit-safe-scalar": (handler('JsonResponse("denied", status=403, safe=True)'), (), "not_established", "holds", None),
    "json-explicit-unsafe-scalar": (handler('JsonResponse("denied", status=403, safe=False)'), (), "holds", "holds", None),
    "json-nonserializable-item": (handler('JsonResponse({"message": b"denied"}, status=403)'), (), "not_established", "holds", None),
    "json-metadata-type": (handler('JsonResponse({"message": "denied"}, status=403, headers=1)'), (), "not_established", "holds", None),
    "json-default-media-type-conflict": (
        handler('JsonResponse({}, status=403, headers={"content-TYPE": "application/json"})'),
        (), "not_established", "holds", None,
    ),
    "json-explicit-none-media-type-header": (
        handler('JsonResponse({}, status=403, content_type=None, headers={"content-TYPE": "application/json"})'),
        (), "holds", "holds", None,
    ),
    "json-media-type-codec-unread": (
        handler('JsonResponse({}, status=403, content_type="application/json; charset=fixture-unknown")'),
        (), "not_established", "holds", None,
    ),
    "json-media-type-codec-utf8": (
        handler('JsonResponse({}, status=403, content_type=\'application/json; Charset="UTF-8"\')'),
        (), "holds", "holds", None,
    ),
    "json-default-codec-unread": (
        {**handler('JsonResponse({}, status=403)'),
         "webapp/settings.py": BASE["webapp/settings.py"] + 'DEFAULT_CHARSET = "fixture-unknown"\n'},
        (), "not_established", "holds", None,
    ),
    "http-media-type-conflict": (
        handler('HttpResponse("denied", status=403, content_type="text/plain", headers={"Content-Type": "text/plain"})',
                "HttpResponse"),
        (), "not_established", "holds", None,
    ),
    "unread-template": (handler('render(request, "403.html", status=403)', "render"), (), "not_established", "holds", None),
    "middleware-alone": (CUSTOM_MIDDLEWARE, (), "holds_on_assumed_code", "not_established", MIDDLEWARE_PLACE),
    "middleware-and-env-alias": (
        CUSTOM_MIDDLEWARE | ENV_ALIAS, (), "holds_on_assumed_code", "not_established", (MIDDLEWARE_PLACE, ENV_PLACE),
    ),
    "middleware-and-logging": (
        CUSTOM_MIDDLEWARE | {"webapp/views.py": LOGGING}, (), "holds_on_assumed_code", "not_established",
        (MIDDLEWARE_PLACE, LOG_PLACE),
    ),
    "middleware-and-logging-without-message": (
        CUSTOM_MIDDLEWARE | view_with_prefix("logger.warning()"), (), "not_established", "not_established", None,
    ),
    "middleware-logging-and-env-alias": (
        CUSTOM_MIDDLEWARE | {"webapp/views.py": LOGGING} | ENV_ALIAS, (), "holds_on_assumed_code", "not_established",
        (MIDDLEWARE_PLACE, LOG_PLACE, ENV_PLACE),
    ),
    "middleware-logging-and-env-write": (
        CUSTOM_MIDDLEWARE | {"webapp/views.py": LOGGING} | ENV_LITERAL, (), "not_established", "not_established", None,
    ),
    "middleware-and-env-write": (CUSTOM_MIDDLEWARE | ENV_LITERAL, (), "not_established", "not_established", None),
    "env-disconnected-mutator": (ENV_ALIAS, (), "holds_on_assumed_code", "not_established", ("env-mutation", "webapp/helper.py", 3)),
    "two-uninvoked-env-aliases": (
        {"webapp/helper.py": ENV_ALIAS["webapp/helper.py"] + "clear_environment = os.unsetenv\n"},
        (), "holds_on_assumed_code", "not_established", (ENV_PLACE, ("env-mutation", "webapp/helper.py", 4)),
    ),
    "env-alias-and-effective-write": (
        {"webapp/helper.py": ENV_ALIAS["webapp/helper.py"] + 'os.unsetenv("DJANGO_SETTINGS_MODULE")\n'},
        (), "not_established", "not_established", None,
    ),
    "env-parameter-key": (ENV_PARAMETER, (), "holds_on_assumed_code", "not_established", ("env-mutation", "webapp/helper.py", 4)),
    "env-effective-write": (ENV_LITERAL, (), "not_established", "not_established", None),
    "env-and-unread-setting": (
        {**ENV_ALIAS, "webapp/settings.py": BASE["webapp/settings.py"] + "SESSION_ENGINE = choose_engine()\n"},
        (), "not_established", "not_established", None,
    ),
    "logging-ambiguous-candidate": (COLLISION, (), "holds_on_assumed_code", "not_established", LOG_PLACE),
    "logging-confirmed-local": (
        {"webapp/views.py": LOGGING, "webapp/logging.py": "def getLogger(name):\n    return None\n"},
        ("webapp",), "not_established", "not_established", None,
    ),
    "logging-no-candidate": ({"webapp/views.py": LOGGING}, (), "holds_on_assumed_code", "holds", LOG_PLACE),
    "direct-redirect": (view_with_prefix(""), (), "holds", "holds", None),
    "logging-missing-message": (view_with_prefix("logger.warning()"), (), "not_established", "holds", None),
    "logging-ambiguous-missing-message": (
        {**COLLISION, **view_with_prefix("logger.warning()")}, (), "not_established", "not_established", None,
    ),
    "logging-format-arguments": (
        view_with_prefix('logger.warning("%d", "text")'), (), "not_established", "holds", None,
    ),
    "logging-attribute": (view_with_prefix("logger.warning(request.unavailable)"), (), "not_established", "not_established", None),
    "logging-subscript": (view_with_prefix('logger.warning({}["missing"])'), (), "not_established", "not_established", None),
    "logging-format-expression": (
        view_with_prefix('logger.warning("{}".format())'), (), "not_established", "not_established", None,
    ),
    "helper-before-redirect": (
        view_with_prefix('int("not a number")'), (), "not_established", "not_established", None,
    ),
    "logging-method-replaced": (
        {"webapp/views.py": LOGGING.replace("def inside(request):", "logger.warning = None\n\ndef inside(request):")},
        (), "not_established", "holds", None,
    ),
    "logging-import-after-factory": (
        {"webapp/views.py": LOGGING.removeprefix("import logging\n").replace(
            "logger = logging.getLogger(__name__)", "logger = logging.getLogger(__name__)\nimport logging")},
        (), "not_established", "holds", None,
    ),
    "logging-mixed-prefix": (
        view_with_prefix('logger.warning("first")\n        logger.warning()'), (), "not_established", "holds", None,
    ),
    "logging-bare-import-ambiguous-candidate": (
        {
            "webapp/views.py": "import logging\n" + DECORATED,
            "webapp/logging.cpython-314-darwin.so": "a listed filename with a foreign ABI suffix\n",
        },
        (), "holds_on_assumed_code", "not_established", ("auxiliary_file_unread", "webapp/views.py", 1),
    ),
    "logging-non-getlogger-ambiguous-candidate": (
        {
            "webapp/views.py": "import logging\n" + DECORATED.replace(
                'return HttpResponse("summary")',
                'logging.info("summary")\n    return HttpResponse("summary")',
            ),
            "webapp/logging.cpython-314-darwin.so": "a listed filename with a foreign ABI suffix\n",
        },
        (), "not_established", "not_established", None,
    ),
}


def declaration(name, extra_roots):
    return {
        "schema": "assure.identity.declaration/v1",
        "id": f"dw-r11-{name}",
        "stack": "python/django",
        "app_roots": ["webapp"],
        "import_roots": [".", *extra_roots],
        "interpreter_release": "3.14.8",
        "libraries": [{"name": "django", "version": RELEASE, "lock_locator": "requirements.txt:1"}],
        "credentials": "none",
        "config_surfaces": [{"kind": "env", "locator": "DJANGO_SETTINGS_MODULE",
                             "assertion": "DJANGO_SETTINGS_MODULE=webapp.settings"}],
        "public_routes": [],
        "excluded_dispatchers": [],
    }


def check_logging_behavior():
    # Exercise only the fixture function on local stand-ins. The recorded event
    # identifies a reached denial even when the call before it raises.
    class RaisingHandler(logging.Handler):
        def emit(self, record):
            raise RuntimeError("handler stopped")

    def run(name, expression, call, handler, expected_error=None):
        source = CASES[name][0]["webapp/views.py"]
        view, = [s for s in ast.parse(source).body if isinstance(s, ast.FunctionDef)]
        guard = view.body[0]
        assert isinstance(guard, ast.If)
        *prefix, denial = guard.body
        assert isinstance(denial, ast.Return)
        assert ast.dump(denial.value) == ast.dump(ast.parse('redirect("/login/")', mode="eval").body)
        if expression:
            statement, = prefix
            assert isinstance(statement, ast.Expr)
            assert ast.dump(statement.value) == ast.dump(ast.parse(expression, mode="eval").body)
        else:
            assert not prefix
        logger = logging.Logger("fixture")
        logger.addHandler(handler)
        request = SimpleNamespace(user=SimpleNamespace(is_authenticated=False))
        redirects = []
        try:
            if not request.user.is_authenticated:
                call(logger, request)
                redirects.append("/login/")
        except Exception as error:
            assert type(error) is expected_error, (name, error)
        else:
            assert expected_error is None, name
        assert redirects == (["/login/"] if expected_error is None else []), name

    run("direct-redirect", "", lambda logger, request: None, logging.NullHandler())
    warning = 'logger.warning("Sign-in required")'

    def log_message(logger, request):
        logger.warning("Sign-in required")

    run("logging-no-candidate", warning, log_message, logging.NullHandler())
    run("logging-no-candidate", warning, log_message, RaisingHandler(), RuntimeError)
    run("logging-missing-message", "logger.warning()", lambda logger, request: logger.warning(), logging.NullHandler(), TypeError)
    run("logging-attribute", "logger.warning(request.unavailable)",
        lambda logger, request: logger.warning(request.unavailable), logging.NullHandler(), AttributeError)
    run("logging-subscript", 'logger.warning({}["missing"])',
        lambda logger, request: logger.warning({}["missing"]), logging.NullHandler(), KeyError)
    run("logging-format-expression", 'logger.warning("{}".format())',
        lambda logger, request: logger.warning("{}".format()), logging.NullHandler(), IndexError)
    run("helper-before-redirect", 'int("not a number")',
        lambda logger, request: int("not a number"), logging.NullHandler(), ValueError)


def expected_places(place):
    if place is None:
        return ()
    return (place,) if isinstance(place[0], str) else place


def check_sources():
    check_logging_behavior()
    for name, (changes, _, expected, _, place) in CASES.items():
        sources = BASE | changes
        for path, source in sources.items():
            if path.endswith(".py"):
                ast.parse(source, filename=path)
        assert (expected == "holds_on_assumed_code") == (place is not None), name
        for cls, path, line in expected_places(place):
            source_line = sources[path].splitlines()[line - 1]
            assert source_line.strip(), name
            if cls == "middleware_custom":
                assert "webapp.extra_mw.CustomMiddleware" in source_line, name
            if cls == "logging-call-returns":
                assert "logger.warning(" in source_line, name


def write_case(folder, name, changes, roots):
    source = folder / "source"
    for path, contents in (BASE | changes).items():
        file = source / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(contents, encoding="utf-8")
    handoff = folder / "declaration.json"
    handoff.write_text(json.dumps(declaration(name, roots)), encoding="utf-8")
    return source, handoff


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def check_claim(folder, expected, place, floor):
    claim, = (c for c in load(folder / "claims.json")["claims"] if c["obligation_id"] == VERDICT)
    if floor == "strict" and expected == "holds":
        # Standing strict framework footings may be the first unresolved dependency.
        assert claim["word"] == "holds" or (
            claim["word"] == "not_established" and claim["reason"] == "premise_unfooted"
        ), claim
        return
    assert claim["word"] == expected, (claim["word"], claim["reason"], expected)
    if place is None:
        assert not claim.get("assumed_code"), claim
        return
    if floor == "strict" and claim["reason"] == "premise_unfooted":
        assert claim.get("premise_id") or claim.get("turned_by"), claim
        return
    actual = claim["assumed_code"]
    by_class = {}
    for cls, path, line in expected_places(place):
        by_class.setdefault(cls, []).append((path, line))
    assert len(actual) == len(by_class), actual
    for cls, places in by_class.items():
        item, = (i for i in actual if i["class"] == cls)
        assert item["kind"] == "surroundings"
        assert item["bearing"] == "decider"
        assert sorted((p["path"], p["line"]) for p in item["places"]) == sorted(places)
        assert item["closer"].startswith("On Enterprise: ")
    if floor != "general":
        assert claim["reason"] == "assumed_code_not_read"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-check", action="store_true")
    parser.add_argument("--kernel", type=Path)
    parser.add_argument("--pinned", type=Path)
    parser.add_argument("--work", type=Path)
    parser.add_argument("--baseline", action="store_true")
    parser.add_argument("--case", action="append", choices=CASES)
    options = parser.parse_args()
    check_sources()
    if options.self_check:
        print(f"{len(CASES)} source contracts passed syntax and anchor checks; logging reach checks passed")
        return
    if not (options.kernel and options.pinned and options.work):
        parser.error("--kernel, --pinned and --work are required for runtime replay")
    floors = ("general",) if options.baseline else ("general", "strict", None)
    for name in options.case or CASES:
        changes, roots, wanted, red, place = CASES[name]
        with tempfile.TemporaryDirectory(prefix=f"{name}-", dir=options.work) as temp:
            work = Path(temp).resolve()
            source, declaration_path = write_case(work, name, changes, roots)
            snapshot = work / "snapshot.json"
            subprocess.run([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
                            "--input", source, "--out", snapshot], check=True)
            for floor in floors:
                output = work / (floor or "nofloor")
                output.mkdir()
                command = [options.kernel.resolve(), "check", "--profile", "python/django",
                           "--pinned", options.pinned.resolve(), "--snapshot", snapshot,
                           "--declaration", declaration_path, "--out", output / "claims.json"]
                if floor:
                    command.extend(("--premise-floor", floor))
                subprocess.run(command, check=True)
                expected = red if options.baseline else wanted
                expected_place = None if options.baseline else place
                if expected_place and floor == "strict":
                    expected = "not_established"
                check_claim(output, expected, expected_place, floor or "general")
                print(name, floor or "nofloor", expected)


if __name__ == "__main__":
    main()
