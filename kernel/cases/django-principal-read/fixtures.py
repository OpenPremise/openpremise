"""Synthetic Django IDENT-6 views and single-change source twins."""

import json
import sys
from dataclasses import asdict, dataclass
from textwrap import indent


RELEASE = "5.2.17"
VIEWS = """from django.contrib.auth.decorators import login_required, permission_required, user_passes_test
from django.http import HttpResponse, HttpResponseForbidden

def log_absence():
    pass

def display(value):
    return HttpResponse(value)
"""
SETTINGS = """
ROOT_URLCONF = "sample.urls"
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
LOGIN_MIDDLEWARE = SETTINGS.replace(
    '"django.contrib.auth.middleware.AuthenticationMiddleware",',
    '"django.contrib.auth.middleware.AuthenticationMiddleware",\n'
    '    "django.contrib.auth.middleware.LoginRequiredMiddleware",',
)
READ = "return HttpResponse(request.user.email)"
DENIAL = "if not request.user.is_authenticated:\n    return HttpResponseForbidden()"
LOGGING = "if not request.user.is_authenticated:\n    log_absence()"
ACTION = "display(request.user)"
ALIASED_DENIAL = "if principal.is_anonymous:\n    return HttpResponse(status=403)"


@dataclass(frozen=True)
class Case:
    name: str
    sources: dict[str, str]
    declaration: dict
    word: str
    count: int
    anchor: tuple[str, int] | None
    gap: str = ""
    general_word: str | None = None
    shape_anchor: str | None = None


def fixture(name, word, body, *, decorator="", header="", extra=None,
            settings=SETTINGS, anchor=None, count=1, gap="", libraries=(),
            general_word=None, shape_anchor=None):
    views = VIEWS + header + "\n" + decorator + "def home(request):\n" + indent(body, "    ") + "\n"
    sources = {
        "requirements.txt": f"django=={RELEASE}\n",
        "sample/__init__.py": "",
        "sample/settings.py": settings,
        "sample/urls.py": (
            "from django.urls import path\n"
            "from sample.views import home\n\n"
            'urlpatterns = [path("home/", home)]\n'
        ),
        "sample/views.py": views,
        **(extra or {}),
    }
    declaration = {
        "schema": "assure.identity.declaration/v1",
        "id": "django-principal-read",
        "stack": "python/django",
        "app_roots": ["sample"],
        "import_roots": ["."],
        "interpreter_release": "3.14.8",
        "libraries": [{"name": "django", "version": RELEASE, "lock_locator": "requirements.txt:1"}, *libraries],
        "credentials": "none",
        "config_surfaces": [{"kind": "env", "locator": "DJANGO_SETTINGS_MODULE",
                             "assertion": "DJANGO_SETTINGS_MODULE=sample.settings"}],
        "public_routes": [],
        "excluded_dispatchers": [],
    }
    location = None
    if anchor:
        path, line = anchor if isinstance(anchor, tuple) else ("sample/views.py", anchor)
        anchors = [n for n, source in enumerate(sources[path].splitlines(), 1) if source.strip() == line]
        if len(anchors) != 1:
            raise ValueError(f"{name} expected exactly one anchor for {line!r}, received {anchors}")
        location = path, anchors[0]
    return Case(name, sources, declaration, word, count, location, gap, general_word, shape_anchor)


CASES = (
    fixture("login-decorator", "holds", READ, decorator="@login_required\n", anchor=READ),
    fixture("missing-login-decorator", "disproven", READ, anchor=READ),
    fixture("absent-principal-denied", "holds", DENIAL + "\n" + READ, anchor=READ),
    fixture("absent-principal-logged", "disproven", LOGGING + "\n" + READ, anchor=READ),
    fixture("principal-action-after-denial", "holds", DENIAL + "\n" + ACTION + '\nreturn HttpResponse("ok")',
            anchor=ACTION),
    fixture("principal-action-before-denial", "disproven", ACTION + "\n" + DENIAL + '\nreturn HttpResponse("ok")',
            anchor=ACTION),
    fixture("status-denial-through-alias", "holds", "principal = request.user\n" + ALIASED_DENIAL
            + "\nreturn HttpResponse(principal.email)", anchor="return HttpResponse(principal.email)"),
    fixture("one-branch-fallthrough", "disproven",
            "if request.user.is_authenticated:\n    log_absence()\n" + READ, anchor=READ),
    fixture("composite-principal-test", "not_established",
            "if request.user.is_authenticated and request.method == 'GET':\n    "
            + READ + '\nreturn HttpResponseForbidden()', gap="control path"),
    fixture("conditional-principal-expression", "not_established",
            'return HttpResponse(request.user.email if request.user.is_authenticated else "anonymous")',
            gap="control path"),
    fixture("no-principal-use", "no_case", 'return HttpResponse("hello")', count=0),
    fixture("read-local-helper", "holds", DENIAL + "\nreturn principal_email(request)", header="""
def principal_email(http):
    return HttpResponse(http.user.email)

""", anchor="return HttpResponse(http.user.email)"),
    fixture("read-imported-helper", "holds", DENIAL + "\nreturn principal_email(request)",
            header="from sample.helpers import principal_email\n",
            extra={"sample/helpers.py": "def principal_email(http):\n    return http.user.email\n"},
            anchor=("sample/helpers.py", "return http.user.email")),
    fixture("unread-dynamic-helper", "not_established", DENIAL + "\nreturn principal_email(request)",
            header="principal_email = None\n", count=0, gap="helper"),
    fixture("authenticated-predicate", "holds", READ,
            decorator="@user_passes_test(lambda user: user.is_authenticated)\n", anchor=READ),
    fixture("permission-decorator", "holds", READ,
            decorator='@permission_required("sample.view_report")\n', anchor=READ),
    fixture("global-login-middleware", "holds", READ, settings=LOGIN_MIDDLEWARE, anchor=READ),
    fixture("unread-custom-decorator", "not_established", READ, header="""
def custom(fn):
    return fn

""", decorator="@custom\n", gap="guard"),
    fixture("principal-replaced-after-login-guard", "not_established",
            "request.user = None\n" + READ, decorator="@login_required\n", gap="changed"),
    fixture("logout-after-login-guard", "not_established",
            "close_session(request)\n" + READ, decorator="@login_required\n",
            header="from django.contrib.auth import logout as close_session\n", gap="changed"),
    fixture("logout-without-principal-read", "no_case", 'close_session(request)\nreturn HttpResponse("ok")',
            decorator="@login_required\n", header="from django.contrib.auth import logout as close_session\n", count=0),
    fixture("helper-mutation-after-login-guard", "not_established",
            "replace_principal(request)\n" + READ, decorator="@login_required\n", header="""
def replace_principal(http):
    http.user = None

""", gap="changed"),
    fixture("unknown-middleware-with-login-guard", "not_established", READ, decorator="@login_required\n",
            settings=SETTINGS.replace("MIDDLEWARE = [", 'MIDDLEWARE = [\n    "sample.hooks.ChangePrincipal",'),
            gap="guard"),
    fixture("unread-url-listing", "not_established", READ,
            settings=SETTINGS.replace('"sample.urls"', "choose_settings()"), count=0, gap="listing"),
)


def nested_pair(label, expression, control):
    return (
        fixture(f"nested-{label}-principal-unread", "not_established", expression, count=0, gap="nested principal"),
        fixture(f"nested-{label}-ordinary", "no_case", control, count=0),
    )


def guard_pair(label, settings):
    return (
        fixture(f"login-{label}-unread", "not_established", READ, decorator="@login_required\n",
                settings=settings, gap="guard"),
        fixture(f"login-{label}-stock", "holds", READ, decorator="@login_required\n", anchor=READ),
    )


REQUIRE_MEMBER = """
from django.core.exceptions import PermissionDenied

def require_member(http):
    if not http.user.is_authenticated:
        raise PermissionDenied()

"""
PREPARE_CONTEXT = """
def prepare_context():
    context = {}
    context.update({"section": "summary"})

"""
STATUS_HELPER = """
def has_member(http):
    return http.user.is_authenticated

"""
READ_ALIAS = "return HttpResponse(http.user.email)"
SESSION = '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
AUTHENTICATION = '    "django.contrib.auth.middleware.AuthenticationMiddleware",\n'


# Each contrast changes the relevant fact while using inert synthetic view source.
REGRESSION_CASES = (
    # 1. The reader must account for a captured alias in each nested scope.
    *nested_pair("lambda",
                 "label = lambda: request.user.username\nreturn HttpResponse(label())",
                 'label = lambda: "summary"\nreturn HttpResponse(label())'),
    *nested_pair("generator",
                 'return HttpResponse("".join(request.user.username for item in (1,)))',
                 'return HttpResponse("".join("summary" for item in (1,)))'),
    *nested_pair("comprehension",
                 'return HttpResponse("".join([request.user.username for item in (1,)]))',
                 'return HttpResponse("".join(["summary" for item in (1,)]))'),
    *nested_pair("class",
                 "class Label:\n    value = request.user.username\nreturn HttpResponse(Label.value)",
                 'class Label:\n    value = "summary"\nreturn HttpResponse(Label.value)'),
    # 2. Request values outside the directly read assignment/argument forms.
    fixture("helper-request-return-unread", "not_established", DENIAL + "\nhttp = choose(request)\n" + READ_ALIAS,
            header="\ndef choose(http):\n    return http\n", count=0, gap="request value escapes"),
    fixture("helper-request-return-direct-alias", "holds", DENIAL + "\nhttp = request\n" + READ_ALIAS,
            header="\ndef choose(http):\n    return http\n", anchor=READ_ALIAS),
    fixture("request-in-container-argument-unread", "not_established", 'return display({"label": request})',
            count=0, gap="request value escapes"),
    fixture("ordinary-container-argument", "no_case", 'return display({"label": "summary"})', count=0),
    fixture("request-in-container-assignment-unread", "not_established",
            'context = {"label": request}\nreturn display(context)', count=0, gap="request value escapes"),
    fixture("ordinary-container-assignment", "no_case",
            'context = {"label": "summary"}\nreturn display(context)', count=0),
    fixture("request-in-conditional-assignment-unread", "not_established",
            DENIAL + '\nhttp = request if request.method == "GET" else None\n' + READ_ALIAS,
            count=0, gap="request value escapes"),
    fixture("request-in-direct-assignment", "holds", DENIAL + "\nhttp = request\n" + READ_ALIAS, anchor=READ_ALIAS),
    # 3. Decorator credit requires the stock authentication/session machinery.
    *guard_pair("missing-authentication-middleware", SETTINGS.replace(AUTHENTICATION, "")),
    *guard_pair("missing-session-middleware", SETTINGS.replace(SESSION, "")),
    *guard_pair("middleware-out-of-order", SETTINGS.replace(SESSION + AUTHENTICATION, AUTHENTICATION + SESSION)),
    *guard_pair("custom-backend", SETTINGS + '\nAUTHENTICATION_BACKENDS = ["sample.backends.Custom"]\n'),
    *guard_pair("custom-session-engine", SETTINGS + '\nSESSION_ENGINE = "sample.session_store"\n'),
    fixture("middleware-without-authentication-unread", "not_established", READ,
            settings=LOGIN_MIDDLEWARE.replace(AUTHENTICATION, ""), gap="guard"),
    fixture("middleware-with-stock-dependencies", "holds", READ, settings=LOGIN_MIDDLEWARE, anchor=READ),
    # 4. A local method name alone cannot establish an external side effect.
    fixture("unread-helper-effect-before-denial", "not_established",
            "prepare_context()\n" + DENIAL + "\n" + READ, header=PREPARE_CONTEXT, gap="effect of call"),
    fixture("same-helper-after-denial", "holds", DENIAL + "\nprepare_context()\n" + READ,
            header=PREPARE_CONTEXT, anchor=READ),
    fixture("unread-local-update-before-denial", "not_established",
            'context = {}\ncontext.update({"section": "summary"})\n' + DENIAL + "\n" + READ,
            gap="effect of call"),
    fixture("same-local-update-after-denial", "holds",
            DENIAL + '\ncontext = {}\ncontext.update({"section": "summary"})\n' + READ, anchor=READ),
    fixture("unread-effect-on-absent-branch", "not_established",
            DENIAL.replace("    return", "    prepare_context()\n    return") + "\n" + READ,
            header=PREPARE_CONTEXT, gap="effect of call"),
    fixture("no-unread-effect-on-absent-branch", "holds", DENIAL + "\n" + READ, header=PREPARE_CONTEXT, anchor=READ),
    # 5. Helper raises end the caller's path, but a helper return does not.
    fixture("helper-raises-on-absence", "holds", "require_member(request)\n" + READ,
            header=REQUIRE_MEMBER, anchor=READ),
    fixture("helper-returns-on-absence", "disproven", "require_member(request)\n" + READ,
            header=REQUIRE_MEMBER.replace("raise PermissionDenied()", "return HttpResponseForbidden()"), anchor=READ),
    fixture("boolean-principal-binding-unread", "not_established",
            "is_member = request.user.is_authenticated\n" + DENIAL.replace("request.user.is_authenticated", "is_member")
            + "\n" + READ, gap="principal status"),
    fixture("boolean-principal-binding-direct-test", "holds", DENIAL + "\n" + READ, anchor=READ),
    fixture("boolean-principal-helper-unread", "not_established",
            DENIAL.replace("request.user.is_authenticated", "has_member(request)") + "\n" + READ,
            header=STATUS_HELPER, gap="principal status"),
    fixture("boolean-principal-helper-direct-test", "holds", DENIAL + "\n" + READ, header=STATUS_HELPER, anchor=READ),
    # Further admitted and exempted entry forms from the review.
    fixture("staff-member-decorator", "holds", READ, decorator="@staff_member_required\n",
            header="from django.contrib.admin.views.decorators import staff_member_required\n", anchor=READ),
    fixture("staff-member-guard-missing", "disproven", READ,
            header="from django.contrib.admin.views.decorators import staff_member_required\n", anchor=READ),
    fixture("global-middleware-exemption", "disproven", READ, decorator="@login_not_required\n",
            header="from django.contrib.auth.decorators import login_not_required\n", settings=LOGIN_MIDDLEWARE, anchor=READ),
    fixture("global-middleware-no-exemption", "holds", READ,
            header="from django.contrib.auth.decorators import login_not_required\n", settings=LOGIN_MIDDLEWARE, anchor=READ),
    fixture("stock-verifier-without-principal-read", "no_case",
            'account = authenticate(request)\nif account is not None:\n    login(request, account)\nreturn HttpResponse("summary")',
            header="from django.contrib.auth import authenticate, login\n", count=0),
)

PUBLIC_VALUES = """
from types import SimpleNamespace

PUBLIC_ACCOUNT = SimpleNamespace(username="summary")
PUBLIC_HTTP = SimpleNamespace(user=PUBLIC_ACCOUNT)
"""
LATE_REQUEST = (
    "label = lambda: http.user.username\n"
    "http = request\n"
    "return HttpResponse(label())"
)
LATE_PRINCIPAL = (
    "label = lambda: account.username\n"
    "account = request.user\n"
    "return HttpResponse(label())"
)
LOGGER = "from logging import warning\n"
LOG_ABSENT_BRANCH = 'if not request.user.is_authenticated:\n    warning("No signed-in account")'
PRESENT_ONLY = "if request.user.is_authenticated:\n    " + READ
REJECT_ABSENT = "\nreturn HttpResponseForbidden()"
OBSERVE_MEMBERSHIP = """
def observe_membership(http):
    if http.user.is_authenticated:
        return None

"""
TARGETED_BINDING = 'globals()["HttpResponseForbidden"] = HttpResponseForbidden\n'


def inbody_guard_pair(label, settings):
    body = DENIAL + "\n" + READ
    return (
        fixture(f"inbody-{label}-unread", "not_established", body, settings=settings, gap="guard"),
        fixture(f"inbody-{label}-stock", "holds", body, anchor=READ),
    )


R3_CASES = (
    fixture("late-request-capture-unread", "not_established", LATE_REQUEST, header=PUBLIC_VALUES,
            count=0, gap="nested principal"),
    fixture("late-request-capture-ordinary", "no_case", LATE_REQUEST.replace("http = request", "http = PUBLIC_HTTP"),
            header=PUBLIC_VALUES, count=0),
    fixture("late-request-capture-shadowed", "no_case", LATE_REQUEST.replace("lambda:", "lambda http=PUBLIC_HTTP:"),
            header=PUBLIC_VALUES, count=0),
    fixture("late-principal-capture-unread", "not_established", LATE_PRINCIPAL, header=PUBLIC_VALUES,
            count=0, gap="nested principal"),
    fixture("late-principal-capture-ordinary", "no_case",
            LATE_PRINCIPAL.replace("account = request.user", "account = PUBLIC_ACCOUNT"), header=PUBLIC_VALUES, count=0),
    fixture("late-principal-capture-shadowed", "no_case",
            LATE_PRINCIPAL.replace("lambda:", "lambda account=PUBLIC_ACCOUNT:"), header=PUBLIC_VALUES, count=0),
    *inbody_guard_pair("missing-authentication-middleware", SETTINGS.replace(AUTHENTICATION, "")),
    *inbody_guard_pair("missing-session-middleware", SETTINGS.replace(SESSION, "")),
    *inbody_guard_pair("middleware-out-of-order", SETTINGS.replace(SESSION + AUTHENTICATION, AUTHENTICATION + SESSION)),
    *inbody_guard_pair("custom-backend", SETTINGS + '\nAUTHENTICATION_BACKENDS = ["sample.backends.Custom"]\n'),
    *inbody_guard_pair("custom-session-engine", SETTINGS + '\nSESSION_ENGINE = "sample.session_store"\n'),
    fixture("unrelated-call-before-unguarded-read", "disproven", "prepare_context()\n" + READ,
            header=PREPARE_CONTEXT, anchor=READ),
    fixture("unrelated-call-before-guarded-read", "holds", "prepare_context()\n" + READ,
            header=PREPARE_CONTEXT, decorator="@login_required\n", anchor=READ),
    fixture("logger-falls-through-to-read", "disproven", LOG_ABSENT_BRANCH + "\n" + READ,
            header=LOGGER, anchor=READ),
    fixture("stock-denial-before-read", "holds", DENIAL + "\n" + READ, header=LOGGER, anchor=READ),
    fixture("logger-effect-before-denial-unread", "not_established",
            LOG_ABSENT_BRANCH + "\n    return HttpResponseForbidden()\n" + READ, header=LOGGER,
            gap="effect of call"),
    fixture("positive-test-implicit-view-return-unread", "not_established", PRESENT_ONLY,
            gap="absent principal response"),
    fixture("positive-test-denies-absence", "holds", PRESENT_ONLY + REJECT_ABSENT, anchor=READ),
    fixture("positive-test-helper-can-fall-through", "holds",
            "observe_membership(request)\n" + PRESENT_ONLY + REJECT_ABSENT,
            header=OBSERVE_MEMBERSHIP, anchor=READ),
    fixture("referenced-denial-binding-withheld", "not_established", DENIAL + "\n" + READ,
            header=TARGETED_BINDING, gap="targeted python binding"),
    fixture("unrelated-module-binding-withheld", "holds", DENIAL + "\n" + READ,
            header=TARGETED_BINDING.replace('["HttpResponseForbidden"]', '["unused_response"]'), anchor=READ),
)


EXTERNAL_WRAPPER = "from report_telemetry.views import observe_view\n"
OUTER_WRAPPER = "@observe_view"
STOCK_WRAPPED = OUTER_WRAPPER + "\n@login_required\n"
EXTERNAL_PACKAGE = {"name": "report-telemetry", "version": "1.0.0", "lock_locator": "requirements.txt:2"}
WRAPPER_FILES = {
    "requirements.txt": f"django=={RELEASE}\nreport-telemetry==1.0.0\n",
    "sample/wrappers.py": "def observe_view(view):\n    return view\n",
}


ASSUMPTION_CASES = (
    fixture("external-wrapper-over-stock-login", "not_established", READ, decorator=STOCK_WRAPPED,
            header=EXTERNAL_WRAPPER, extra=WRAPPER_FILES, libraries=(EXTERNAL_PACKAGE,),
            general_word="holds_on_assumed_code", shape_anchor=OUTER_WRAPPER, anchor=READ),
    fixture("external-wrapper-without-stock-login", "not_established", READ, decorator=OUTER_WRAPPER + "\n",
            header=EXTERNAL_WRAPPER, extra=WRAPPER_FILES, libraries=(EXTERNAL_PACKAGE,), gap="guard"),
    fixture("repository-wrapper-over-stock-login", "not_established", READ, decorator=STOCK_WRAPPED,
            header="from sample.wrappers import observe_view\n", extra=WRAPPER_FILES,
            libraries=(EXTERNAL_PACKAGE,), gap="guard"),
    fixture("external-wrapper-with-no-observed-principal-read", "not_established", 'return HttpResponse("summary")',
            decorator=STOCK_WRAPPED, header=EXTERNAL_WRAPPER, extra=WRAPPER_FILES,
            libraries=(EXTERNAL_PACKAGE,), count=0, gap="guard"),
)


PUBLIC = """
def public(request):
    return HttpResponse("public")
"""


def urlconf(patterns):
    return {"sample/urls.py": "from django.urls import path, re_path, include\n"
            "from sample.views import home, public\n"
            f"urlpatterns = [{patterns}]\n"}


ORDER_CASES = (
    fixture("earlier-public-shadows-read", "no_case", READ, header=PUBLIC,
            extra=urlconf('path("home/", public), path("home/", home)'), count=0),
    fixture("disjoint-public-leaves-read-reachable", "disproven", READ, header=PUBLIC,
            extra=urlconf('path("public/", public), path("home/", home)'), anchor=READ),
    fixture("earlier-read-still-reachable", "disproven", READ, header=PUBLIC,
            extra=urlconf('path("home/", home), path("home/", public)'), anchor=READ),
    fixture("included-public-shadows-read", "no_case", READ, header=PUBLIC,
            extra={**urlconf('path("", include("sample.child")), path("home/", home)'),
                   "sample/child.py": 'from django.urls import path\nfrom sample.views import public\n'
                                      'urlpatterns = [path("home/", public)]\n'}, count=0),
    fixture("disjoint-included-public-leaves-read-reachable", "disproven", READ, header=PUBLIC,
            extra={**urlconf('path("", include("sample.child")), path("home/", home)'),
                   "sample/child.py": 'from django.urls import path\nfrom sample.views import public\n'
                                      'urlpatterns = [path("elsewhere/", public)]\n'}, anchor=READ),
    fixture("external-wrapper-with-disjoint-public-route", "not_established", READ,
            decorator=STOCK_WRAPPED, header=PUBLIC + EXTERNAL_WRAPPER,
            extra={**WRAPPER_FILES, **urlconf('path("home/", home), path("public/", public, name="health")')},
            libraries=(EXTERNAL_PACKAGE,), general_word="holds_on_assumed_code",
            shape_anchor=OUTER_WRAPPER, anchor=READ),
    fixture("shadowed-external-wrapper-needs-no-premise", "no_case", READ, decorator=STOCK_WRAPPED,
            header=PUBLIC + EXTERNAL_WRAPPER,
            extra={**WRAPPER_FILES, **urlconf('path("home/", public), path("home/", home)')},
            libraries=(EXTERNAL_PACKAGE,), count=0),
)


CASES += REGRESSION_CASES + R3_CASES + ASSUMPTION_CASES + ORDER_CASES


if __name__ == "__main__":
    if sys.argv[1:] == ["--json"]:
        print(json.dumps([asdict(case) for case in CASES]))
    else:
        print(f"{len(CASES)} Django principal-read cases")
