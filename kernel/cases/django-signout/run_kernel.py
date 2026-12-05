"""Run synthetic sign-out cases through the pinned Python frontend and kernel."""

import argparse
from dataclasses import dataclass
import json
from pathlib import Path
import subprocess
import sys
from textwrap import indent
from tempfile import TemporaryDirectory


TREE = Path(__file__).resolve().parents[3]
CLAIM_WORDS = {"holds_on_assumed_code", "holds", "disproven", "not_established", "no_case"}


@dataclass(frozen=True)
class Case:
    name: str
    sources: dict[str, str]
    declaration: dict
    word: str
    state: str
    places: tuple[str, ...] = ()
    detail_terms: tuple[str, ...] = ()
    entry_found: str | None = None


DJANGO_RELEASE = "5.2.17"
SETTINGS = """from os import environ

SECRET_KEY = environ["DEMO_SITE_KEY"]
ROOT_URLCONF = "webapp.urls"
MIDDLEWARE = [
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
]
INSTALLED_APPS = [
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
]
"""
HEADER = """from django.contrib.auth import authenticate, login, logout
from django.contrib.auth import logout as end_session
from django.contrib.auth.decorators import login_required, permission_required
from django.http import HttpResponse
from django.shortcuts import redirect
"""
SIGN_IN = """
def sign_in(request):
    user = authenticate(request, username=request.POST["username"], password=request.POST["password"])
    if user is not None:
        login(request, user)
    return redirect("/")
"""
GUARDED = """
@login_required
def home(request):
    return HttpResponse("member")
"""
PUBLIC = """
def home(request):
    return HttpResponse("public")
"""
CLEAR = "logout(request)"
FLUSH = "request.session.flush()"
REDIRECT = 'return redirect("/")'
STOCK = "LogoutView.as_view()"


def place(sources, path, line):
    anchors = [n for n, text in enumerate(sources[path].splitlines(), 1) if text.strip() == line]
    if len(anchors) != 1:
        raise ValueError(f"expected a single source anchor, found {len(anchors)}")
    return f"{path}:{anchors[0]}"


def fixture(name, word, state, *, transition=CLEAR, register=True, stock=False, signin=True,
            guard="", header="", settings=SETTINGS, credential=None, anchors=(), detail=(),
            route_path="logout/", view_name="sign_out", entry_found=None, params="request",
            use_regex=False, include_prefix=None, home=PUBLIC, api=None, api_route="feed/", second_api=None,
            stock_expr=None, url_header="", extra_files=None, guards=None):
    views = HEADER + header + (SIGN_IN + GUARDED if signin else home)
    if not stock and transition is not None:
        decorator = guard + "\n" if guard else ""
        views += "\n" + decorator + f"def {view_name}({params}):\n"
        views += indent(transition + "\n" + REDIRECT, "    ") + "\n"
    if api is not None:
        views += api
    if second_api is not None:
        views += second_api
    names = ["home"]
    routes = [('home/', 'home')]
    if api is not None:
        names.append("feed")
        routes.append((api_route, "feed"))
    if second_api is not None:
        names.append("updates")
        routes.append(("updates/", "updates"))
    if signin:
        names.append("sign_in")
        routes.append(('login/', 'sign_in'))
    if register:
        target = (stock_expr or STOCK) if stock else view_name
        if not stock:
            names.append(view_name)
        if include_prefix is None:
            routes.append((route_path, target))
    urls = "from django.urls import path\n"
    if use_regex:
        urls += "from django.urls import re_path\n"
    if include_prefix is not None:
        urls += "from django.urls import include\n"
    if stock:
        urls += "from django.contrib.auth.views import LogoutView\n"
    if url_header:
        urls += url_header
    urls += "from webapp.views import " + ", ".join(names) + "\n\n"
    entries = []
    if include_prefix is not None:
        entries.append('    path("account/end/", home),')
        entries.append(f'    path("{include_prefix}", include("webapp.account_urls")),')
    for path, view in routes:
        if use_regex and view == view_name:
            entries.append(f'    re_path(r"{path}", {view}),')
        else:
            entries.append(f'    path("{path}", {view}),')
    urls += "urlpatterns = [\n" + "\n".join(entries) + "\n]\n"
    sources = {
        "requirements.txt": f"django=={DJANGO_RELEASE}\n",
        "webapp/__init__.py": "",
        "webapp/settings.py": settings,
        "webapp/urls.py": urls,
        "webapp/views.py": views,
    }
    if include_prefix is not None:
        sources["webapp/account_urls.py"] = (
            "from django.urls import path\nfrom webapp.views import sign_out\n"
            'urlpatterns = [path("end/", sign_out)]\n'
        )
    if extra_files:
        sources.update(extra_files)
    declaration = {
        "schema": "assure.identity.declaration/v1",
        "id": name,
        "stack": "python/django",
        "app_roots": ["webapp"],
        "import_roots": ["."],
        "interpreter_release": "3.14.8",
        "libraries": [{"name": "django", "version": DJANGO_RELEASE, "lock_locator": "requirements.txt:1"}],
        "credentials": "none" if credential is None else [credential],
        "config_surfaces": [{"kind": "env", "locator": "DJANGO_SETTINGS_MODULE",
                             "assertion": "DJANGO_SETTINGS_MODULE=webapp.settings"}],
        "public_routes": [],
        "excluded_dispatchers": [],
    }
    if guards is not None:
        declaration["guards"] = guards
    if api is not None:
        sources["requirements.txt"] += "djangorestframework==3.16.1\n"
        declaration["libraries"].append({"name": "djangorestframework", "version": "3.16.1",
                                         "lock_locator": "requirements.txt:2"})
    if "from deployment_hooks import" in header:
        sources["requirements.txt"] += "deployment_hooks==1.0.0\n"
        line = len(sources["requirements.txt"].splitlines())
        declaration["libraries"].append({"name": "deployment_hooks", "version": "1.0.0",
                                          "lock_locator": f"requirements.txt:{line}"})
    return Case(name, sources, declaration, word, state,
                tuple(place(sources, path, line) for path, line in anchors), detail, entry_found)


def view(line):
    return (("webapp/views.py", line),)


def url(line):
    return (("webapp/urls.py", line),)


def jwt(revocation):
    return {"id": "fixture-token", "kind": "jwt", "revocation": revocation, "lifetime": "15 minutes"}


METHODS = "from django.views.decorators.http import require_http_methods\n"
RESPONSES = "from django.http import HttpResponseNotAllowed, HttpResponseForbidden\n"
METHOD_TEST = 'if request.method != "POST":\n    '
SESSION_MIDDLEWARE = '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
AUTHENTICATION = '    "django.contrib.auth.middleware.AuthenticationMiddleware",\n'
PRIVATE_VIEW = """
def home(request):
    if {condition}:
        return HttpResponse("member")
    return HttpResponse("public")
"""


JWT_BACKEND = "rest_framework_simplejwt.authentication.JWTAuthentication"
SESSION_BACKEND = "rest_framework.authentication.SessionAuthentication"


API_FEED = '\nfrom rest_framework.decorators import api_view\n\n@api_view(["GET"])\ndef feed(request):\n    return HttpResponse("feed")\n'
WRAPPED_FEED = API_FEED.replace('@api_view(["GET"])', '@outside_policy\n@api_view(["GET"])')
TOKEN_DEFAULT = SETTINGS + f'REST_FRAMEWORK = {{"DEFAULT_AUTHENTICATION_CLASSES": ["{JWT_BACKEND}"]}}\n'
DYNAMIC_DEFAULT = SETTINGS + f'classes = ["{JWT_BACKEND}"]\nREST_FRAMEWORK = {{"DEFAULT_AUTHENTICATION_CLASSES": classes}}\n'


CASES = (
    # The stock and explicit straight-line cases in the honest set.
    fixture("django-stock-logout-view", "holds", "holds", stock=True,
            anchors=url('path("logout/", LogoutView.as_view()),')),
    fixture("django-unconditional-logout", "holds", "holds", anchors=view(CLEAR)),
    fixture("django-logout-alias", "holds", "holds", transition="end_session(request)",
            anchors=view("end_session(request)")),
    fixture("django-post-only-clear", "disproven", "uncleared",
            transition='if request.method == "POST":\n    ' + CLEAR,
            anchors=view('if request.method == "POST":')),
    fixture("django-early-redirect", "disproven", "uncleared",
            transition='if request.GET.get("skip"):\n    return redirect("/status/")\n' + CLEAR,
            anchors=view('return redirect("/status/")')),
    fixture("django-side-effect-before-clear", "disproven", "uncleared",
            transition='request.session["stage"] = "started"\n' + CLEAR,
            anchors=view('request.session["stage"] = "started"')),
    fixture("django-signed-in-guard", "holds", "holds", guard="@login_required", anchors=view(CLEAR)),
    fixture("django-permission-guard", "disproven", "role_guarded",
            guard='@permission_required("app.can_admin")',
            anchors=view('@permission_required("app.can_admin")')),
    fixture("django-session-flush", "holds", "holds", transition=FLUSH, anchors=view(FLUSH)),
    fixture("django-session-local-alias", "holds", "holds",
            transition="session = request.session\nsession.flush()", anchors=view("session.flush()")),
    fixture("django-session-local-alias-reassigned", "not_established", "form_unread",
            transition="session = request.session\nsession = request.user\nsession.flush()"),
    fixture("django-session-local-alias-conditional", "disproven", "uncleared",
            transition='if request.method == "POST":\n    session = request.session\n    session.flush()'),
    fixture("django-session-local-alias-custom-engine", "not_established", "backend_unread",
            transition="session = request.session\nsession.flush()",
            settings=SETTINGS + 'SESSION_ENGINE = "tenant.sessions"\n'),
    fixture("django-session-pop", "disproven", "uncleared",
            transition='request.session.pop("other_key", None)',
            anchors=view('request.session.pop("other_key", None)')),
    fixture("django-no-registered-sign-out", "disproven", "missing", register=False,
            anchors=url('path("login/", sign_in),')),
    fixture("django-revocable-token", "not_established", "revocation_unread", credential=jwt("server"),
            detail=("independent credential", "On Enterprise:")),
    fixture("django-unregistered-jwt-description", "holds", "holds",
            header=f'BACKEND_DESCRIPTION = "{JWT_BACKEND}"\n', anchors=view(CLEAR)),
    fixture("django-unrelated-drf-setting", "holds", "holds",
            settings=SETTINGS + f'REST_FRAMEWORK = {{"LABEL": ["{JWT_BACKEND}"]}}\n'),
    fixture("django-configured-jwt-list", "holds", "holds", settings=TOKEN_DEFAULT, anchors=view(CLEAR)),
    fixture("django-configured-jwt-tuple", "holds", "holds",
            settings=SETTINGS + f'REST_FRAMEWORK = {{"DEFAULT_AUTHENTICATION_CLASSES": ("{JWT_BACKEND}",)}}\n'),
    fixture("django-configured-jwt-consumer", "not_established", "revocation_unread", api=API_FEED,
            settings=TOKEN_DEFAULT, detail=("independent credential",)),
    fixture("django-configured-jwt-shadowed-consumer", "holds", "holds", api=API_FEED,
            api_route="home/", settings=TOKEN_DEFAULT, anchors=view(CLEAR)),
    fixture("django-configured-jwt-class-consumer", "not_established", "revocation_unread",
            api="\nfrom rest_framework.views import APIView\nclass Feed(APIView):\n"
                "    def get(self, request):\n        return HttpResponse('feed')\nfeed = Feed.as_view()\n",
            settings=TOKEN_DEFAULT, detail=("independent credential",)),
    fixture("django-configured-jwt-ordinary-view", "holds", "holds",
            api=API_FEED.replace('@api_view(["GET"])\n', ""), settings=TOKEN_DEFAULT, anchors=view(CLEAR)),
    fixture("django-configured-jwt-unread-consumer", "not_established", "consumer_condition",
            api=WRAPPED_FEED,
            header="from deployment_hooks import outside_policy\n", settings=TOKEN_DEFAULT,
            detail=("registered callable",)),
    fixture("django-configured-jwt-two-unread-consumers", "not_established", "withheld",
            api=WRAPPED_FEED,
            second_api='\n@another_policy\n@api_view(["GET"])\ndef updates(request):\n    return HttpResponse("updates")\n',
            header="from deployment_hooks import outside_policy, another_policy\n",
            settings=TOKEN_DEFAULT, detail=("use of the REST_FRAMEWORK",)),
    fixture("django-replaced-jwt-class", "holds", "holds",
            settings=SETTINGS + f'REST_FRAMEWORK = {{"DEFAULT_AUTHENTICATION_CLASSES": ["{JWT_BACKEND}"], '
                                f'"DEFAULT_AUTHENTICATION_CLASSES": ["{SESSION_BACKEND}"]}}\n'),
    fixture("django-dynamic-verifier-no-consumer", "holds", "holds", settings=DYNAMIC_DEFAULT),
    fixture("django-dynamic-verifier", "not_established", "withheld",
            api=API_FEED, settings=DYNAMIC_DEFAULT, detail=("selected REST_FRAMEWORK",)),
    fixture("django-server-revocation-call", "not_established", "token_condition",
            credential={**jwt("server"), "revocation_source": {"locator": "deployment_hooks.revoke_token"}},
            header="from deployment_hooks import revoke_token\n",
            transition=CLEAR + "\nrevoke_token(request)", anchors=view("revoke_token(request)")),
    fixture("django-server-revocation-uninvoked", "not_established", "revocation_unread",
            credential={**jwt("server"), "revocation_source": {"locator": "deployment_hooks.revoke_token"}},
            header="from deployment_hooks import revoke_token\n", transition=CLEAR),
    fixture("django-nonrevocable-token", "not_established", "revocation_unread", credential=jwt("none"),
            detail=("15 minutes",)),
    fixture("django-dynamic-helper", "not_established", "form_unread", transition="clear_session(request)",
            header="from deployment_hooks import clear_session\n", anchors=view("clear_session(request)")),
    fixture("django-listing-unread", "not_established", "withheld",
            settings=SETTINGS.replace('"webapp.urls"', 'select_urlconf()'), detail=("routing",)),
    fixture("django-middleware-missing", "not_established", "withheld",
            settings=SETTINGS.replace(SESSION_MIDDLEWARE, "")),
    fixture("django-middleware-out-of-order", "not_established", "withheld",
            settings=SETTINGS.replace(SESSION_MIDDLEWARE + AUTHENTICATION, AUTHENTICATION + SESSION_MIDDLEWARE)),
    fixture("django-custom-middleware", "not_established", "backend_unread",
            settings=SETTINGS.replace(AUTHENTICATION, AUTHENTICATION + '    "tenant.middleware.SessionPolicy",\n')),
    fixture("django-custom-session-engine", "not_established", "backend_unread",
            settings=SETTINGS + 'SESSION_ENGINE = "tenant.store"\n'),
    fixture("django-custom-authentication-backend", "not_established", "backend_unread",
            settings=SETTINGS + 'AUTHENTICATION_BACKENDS = ["tenant.backends.MemberBackend"]\n'),
    fixture("django-dynamic-settings-write", "not_established", "withheld",
            settings=SETTINGS + 'globals()["MIDDLEWARE"] = []\n'),
    fixture("django-session-revocation-not-applicable", "holds", "holds",
            credential={"id": "session", "kind": "session", "revocation": "none", "lifetime": "15 minutes"}),
    fixture("django-blacklist-installed-only", "not_established", "revocation_unread",
            settings=SETTINGS.replace('    "django.contrib.auth",',
                                      '    "django.contrib.auth",\n    "rest_framework_simplejwt.token_blacklist",')),
    fixture("django-assigned-logout", "holds", "holds", transition="result = " + CLEAR),
    fixture("django-annotated-logout", "holds", "holds", transition="result: object = " + CLEAR),
    fixture("django-assigned-session-write", "disproven", "uncleared",
            transition=CLEAR + '\nrequest.session["_auth_user_id"] = "member"'),
    fixture("django-annotated-session-write", "disproven", "uncleared",
            transition=CLEAR + '\nrequest.session["_auth_user_id"]: str = "member"'),
    fixture("django-bare-raise", "disproven", "uncleared", transition="raise\n" + CLEAR),
    fixture("django-declared-post", "holds", "holds", header=METHODS, guard='@require_http_methods(["POST"])',
            transition='if request.method == "POST":\n    ' + CLEAR),
    fixture("django-declared-get-and-post", "disproven", "uncleared", header=METHODS,
            guard='@require_http_methods(["GET", "POST"])', transition='if request.method == "POST":\n    ' + CLEAR),
    fixture("django-declared-no-methods", "disproven", "uncleared", header=METHODS, guard="@require_http_methods([])"),
    fixture("django-include-disjoint", "holds", "holds", include_prefix="member/"),
    fixture("django-include-overlaps", "not_established", "withheld", include_prefix="account/"),
    fixture("django-converted-logout", "holds", "holds", params="request, pk", route_path="account/<int:pk>/logout/"),
    fixture("django-unbound-capture", "not_established", "withheld", route_path="account/<int:pk>/logout/"),
    fixture("django-regex-logout", "holds", "holds", use_regex=True, route_path=r"^account/(?P<pk>[0-9]+)/logout/$",
            params="request, pk"),
    fixture("django-inbody-session-identity", "disproven", "missing", register=False, transition=None, signin=False,
            home=PRIVATE_VIEW.format(condition='"_auth_user_id" in request.session')),
    fixture("django-inbody-user-identity", "disproven", "missing", register=False, transition=None, signin=False,
            home=PRIVATE_VIEW.format(condition="request.user.is_authenticated")),
    fixture("django-login-name-only", "no_case", "no_case", signin=False, route_path="login/",
            view_name="information", transition='return HttpResponse("public")'),
    fixture("django-issuer-principal-mismatch", "no_case", "no_case", signin=False,
            register=False, transition=None,
            home=SIGN_IN.replace("sign_in", "home").replace("if user is not None", "if request is not None")),
    fixture("django-issuer-unreachable-login", "no_case", "no_case", signin=False,
            register=False, transition=None,
            home=SIGN_IN.replace("sign_in", "home").replace("if user is not None", "if False")),
    fixture("django-issuer-shadowed-login", "no_case", "no_case", signin=False,
            register=False, transition=None,
            home="\ndef login(request, user):\n    return None\n" + SIGN_IN.replace("sign_in", "home")),
    fixture("django-login-name-only-view", "no_case", "no_case", signin=False, route_path="help/",
            view_name="sign_in", transition='return HttpResponse("help")'),
    fixture("django-login-required-only", "no_case", "no_case", register=False, transition=None,
            signin=False, home='@login_required\n' + PUBLIC),
    fixture("django-permission-required-only", "no_case", "no_case", register=False, transition=None,
            signin=False, home='@permission_required("sample.view_report")\n' + PUBLIC),
    fixture("django-dead-principal-test", "no_case", "no_case", register=False, transition=None, signin=False,
            home=PUBLIC + '    if request.user.is_authenticated:\n        return HttpResponse("member")\n'),
    fixture("django-dead-login", "no_case", "no_case", register=False, transition=None, signin=False,
            home=PUBLIC + '    login(request, None)\n'),
    fixture("django-method-not-allowed", "holds", "holds", header=RESPONSES,
            transition=METHOD_TEST + 'return HttpResponseNotAllowed(["POST"])\n' + CLEAR),
    fixture("django-method-405-response", "holds", "holds",
            transition=METHOD_TEST + 'return HttpResponse(status=405)\n' + CLEAR),
    fixture("django-forbidden", "disproven", "role_guarded", header=RESPONSES,
            transition='if request.user.is_staff:\n    return HttpResponseForbidden()\n' + CLEAR),
    fixture("django-permission-denied", "disproven", "role_guarded",
            header="from django.core.exceptions import PermissionDenied\n",
            transition='if request.user.is_staff:\n    raise PermissionDenied\n' + CLEAR),
    fixture("django-public-only", "no_case", "no_case", signin=False, register=False, transition=None),
    fixture("django-public-with-clearing-route", "no_case", "no_case", signin=False, transition=FLUSH,
            route_path="housekeeping/", view_name="housekeeping", entry_found="yes"),
    # Regression cases: unread LogoutView mounts, foreign views, and in-repo/guarded middleware never credit holds.
    fixture("django-logoutview-get-only-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='LogoutView.as_view(http_method_names=["get"])'),
    fixture("django-logoutview-dispatch-kw-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='LogoutView.as_view(dispatch=home)'),
    fixture("django-logoutview-kw-unpack-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='LogoutView.as_view(**{"http_method_names": ["get"]})'),
    fixture("django-logoutview-wrapped-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='login_required(LogoutView.as_view())',
            url_header='from django.contrib.auth.decorators import login_required\n'),
    fixture("django-logoutview-never-cache-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='never_cache(LogoutView.as_view())',
            url_header='from django.views.decorators.cache import never_cache\n'),
    fixture("django-loginview-declared-signout-not-credited", "not_established", "form_unread",
            stock=True, stock_expr='LoginView.as_view()',
            url_header='from django.contrib.auth.views import LoginView\n'),
    fixture("django-jwt-function-declared-signout-not-credited", "not_established", "revocation_unread",
            stock=True, stock_expr='token_obtain_pair', entry_found="yes",
            url_header='from rest_framework_simplejwt.views import token_obtain_pair\n'),
    fixture("django-logoutview-guarded-middleware-not-credited", "not_established", "withheld",
            stock=True,
            settings=SETTINGS.replace(AUTHENTICATION, AUTHENTICATION + '    "webapp.middleware.Gate",\n'),
            extra_files={"webapp/middleware.py": "class Gate:\n    def __init__(self, get_response):\n        self.get_response = get_response\n    def __call__(self, request):\n        return self.get_response(request)\n"},
            guards=[{"id": "gate", "kind": "middleware", "definition": "webapp.middleware.Gate"}]),
    fixture("django-logoutview-monkey-patched-in-apps-not-credited", "not_established", "withheld",
            stock=True,
            extra_files={
                "webapp/apps.py": (
                    "from django.apps import AppConfig\n"
                    "from django.contrib.auth.views import LogoutView\n"
                    "from django.http import HttpResponse\n"
                    "def _noop(self, request, *args, **kwargs):\n"
                    "    return HttpResponse('ok')\n"
                    "class WebappConfig(AppConfig):\n"
                    "    name = 'webapp'\n"
                    "    def ready(self):\n"
                    "        LogoutView.post = _noop\n"
                ),
            }),
    fixture("django-session-middleware-monkey-patched-not-credited", "not_established", "withheld",
            stock=True,
            extra_files={
                "webapp/apps.py": (
                    "from django.apps import AppConfig\n"
                    "from django.contrib.sessions.middleware import SessionMiddleware\n"
                    "def _noop(self, request, response):\n"
                    "    return response\n"
                    "class WebappConfig(AppConfig):\n"
                    "    name = 'webapp'\n"
                    "    def ready(self):\n"
                    "        SessionMiddleware.process_response = _noop\n"
                ),
            }),
    fixture("django-auth-middleware-monkey-patched-not-credited", "not_established", "withheld",
            stock=True,
            extra_files={
                "webapp/apps.py": (
                    "from django.apps import AppConfig\n"
                    "from django.contrib.auth.middleware import AuthenticationMiddleware\n"
                    "def _noop(self, request):\n"
                    "    return None\n"
                    "class WebappConfig(AppConfig):\n"
                    "    name = 'webapp'\n"
                    "    def ready(self):\n"
                    "        AuthenticationMiddleware.process_request = _noop\n"
                ),
            }),
    fixture("django-generic-view-dispatch-monkey-patched-not-credited", "not_established", "withheld",
            stock=True,
            extra_files={
                "webapp/apps.py": (
                    "from django.apps import AppConfig\n"
                    "from django.views.generic import View\n"
                    "from django.http import HttpResponse\n"
                    "def _noop(self, request, *args, **kwargs):\n"
                    "    return HttpResponse('ok')\n"
                    "class WebappConfig(AppConfig):\n"
                    "    name = 'webapp'\n"
                    "    def ready(self):\n"
                    "        View.dispatch = _noop\n"
                ),
            }),
)


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def run(command, work):
    subprocess.run(
        command, cwd=work, env={"PATH": "/usr/bin:/bin", "TMPDIR": str(work)},
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        timeout=120, check=True,
    )


def source_places(fact, sources):
    """Read line anchors while requiring legal UTF-8 offsets in submitted files."""
    places = json.loads(fact["values"]["places"])
    if not isinstance(places, list):
        return None
    found = set()
    for place in places:
        if not isinstance(place, str):
            return None
        parts = place.rsplit(":", 2)
        if len(parts) != 3:
            return None
        path, line, col = parts
        if path not in sources or not line.isdecimal() or not col.isdecimal():
            return None
        lines = sources[path].splitlines()
        number = int(line)
        if not 1 <= number <= len(lines):
            return None
        if int(col) > len(lines[number - 1].encode("utf-8")):
            return None
        found.add(f"{path}:{number}")
    return found


def inspect(case, output, requirement, fact_kind, floor):
    claims = [claim for claim in read(output / "claims.json")["claims"]
              if claim["obligation_id"] == requirement]
    if len(claims) != 1:
        return f"expected one {requirement} claim, found {len(claims)}"
    claim = claims[0]
    failures = []
    word = claim["word"]
    if "no_case" in (word, claim.get("reason"), claim.get("answer_word")):
        if (word, claim.get("reason"), claim.get("answer_word")) == (
            "not_established", "no_case", "no_case",
        ):
            word = "no_case"
        else:
            failures.append("invalid native no_case envelope")
    premised = case.state in {"consumer_condition", "token_condition", "listing_unread", "backend_unread", "writer_unread", "hook_unread"}
    expected = "holds_on_assumed_code" if premised and floor == "general" else case.word
    if premised:
        assumed = claim.get("assumed_code", [])
        subject = {"consumer_condition": "signout_consumer", "token_condition": "signout_token_revocation",
                   "backend_unread": "signout_backend", "listing_unread": "signout_listing"}[case.state]
        actual = [x for x in assumed if x.get("class") == subject]
        if floor == "general" and not any(
            x.get("places") and x.get("closer", "").startswith("On Enterprise: ") for x in actual
        ):
            failures.append(f"missing source-bound {subject} assumption or Enterprise action")
        if floor != "general" and claim.get("reason") not in {"assumed_code_not_read", "premise_unfooted"}:
            failures.append("missing strict source/footing reason")
    if word != expected:
        shown = word if word in CLAIM_WORDS else "unrecognized"
        failures.append(f"expected {expected}, received {shown}")
    facts = [fact for fact in read(output / "facts.json") if fact["kind"] == fact_kind]
    if len(facts) != 1:
        failures.append(f"expected one sign-out fact, found {len(facts)}")
        return ", ".join(failures)

    fact = facts[0]
    if fact["status"] != "known" or fact["values"]["state"] != "signout_" + ("holds" if premised else case.state):
        failures.append(f"expected sign-out state {case.state}")
    if case.entry_found is not None and fact["values"].get("entry_found") != case.entry_found:
        failures.append(f"expected entry_found {case.entry_found}")
    places = source_places(fact, case.sources)
    if places is None or not set(case.places) <= places:
        failures.append("required source location missing")
    detail = fact["values"].get("detail")
    for term in case.detail_terms:
        if not isinstance(detail, str) or term.casefold() not in detail.casefold():
            failures.append(f"missing detail {term}")
    if case.word == "disproven":
        counterexample = (claim.get("counterexample") or {}).get("facts", [])
        if not any(item["id"] == fact["id"] for item in counterexample):
            failures.append("counterexample omits the sign-out fact")
    return ", ".join(failures)


def check(case, work, kernel, pinned, profile, requirement, fact_kind):
    source = work / "source"
    for name, content in case.sources.items():
        path = source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
    declaration = work / "declaration.json"
    declaration.write_text(json.dumps(case.declaration), encoding="utf-8")
    snapshot = work / "snapshot.json"
    run([sys.executable, "-I", "-B", TREE / "tools/py_ast_snapshot.py",
         "--input", source, "--out", snapshot], work)
    floors = (None, "general")
    if case.word == "not_established":
        floors += ("strict",)
    failures = []
    for floor in floors:
        output = work / (floor or "default")
        output.mkdir()
        command = [kernel, "check", "--profile", profile, "--pinned", pinned, "--snapshot", snapshot,
                   "--declaration", declaration, "--out", output / "claims.json"]
        if floor:
            command += ["--premise-floor", floor]
        run(command, work)
        difference = inspect(case, output, requirement, fact_kind, floor or "general")
        if difference:
            failures.append(f"{floor or 'default'}: {difference}")
    if (work / "default/claims.json").read_bytes() != (work / "general/claims.json").read_bytes():
        failures.append("omitted and explicit general claims differ")
    return "; ".join(failures)


def main(cases, profile, requirement, fact_kind):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True, help="built assure-kernel")
    parser.add_argument("--pinned", type=Path, required=True, help="laid folder for this kernel profile")
    parser.add_argument("--work", type=Path, required=True, help="existing directory for temporary fixture files")
    parser.add_argument("--case", action="append", choices=[case.name for case in cases],
                        help="run only the named case, repeatable")
    opts = parser.parse_args()

    cases = [case for case in cases if not opts.case or case.name in opts.case]
    kernel, pinned = opts.kernel.resolve(), opts.pinned.resolve()
    failed, errors = 0, 0
    with TemporaryDirectory(prefix="sign-out-", dir=opts.work.resolve()) as scratch:
        for case in cases:
            work = Path(scratch) / case.name
            work.mkdir()
            try:
                difference = check(case, work, kernel, pinned, profile, requirement, fact_kind)
            except subprocess.CalledProcessError as error:
                stage = "kernel check" if error.cmd[1] == "check" else "Python snapshot"
                print(f"ERROR {case.name}: {stage} exited {error.returncode}")
                errors += 1
                continue
            except (OSError, subprocess.TimeoutExpired, ValueError, KeyError, TypeError) as error:
                print(f"ERROR {case.name}: {type(error).__name__}")
                errors += 1
                continue
            if difference:
                print(f"DIFFERS {case.name}: {difference}")
                failed += 1
            else:
                print(f"EQUAL {case.name}: {case.word}")
    print(f"{len(cases) - failed - errors} equal, {failed} differ, {errors} errors")
    return 2 if errors else int(failed > 0)


if __name__ == "__main__":
    sys.exit(main(CASES, "python/django", "IDENT-4", "django.signout"))
