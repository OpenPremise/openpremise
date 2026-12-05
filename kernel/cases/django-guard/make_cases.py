"""Cases: the Django profile's first group, small Django applications written as text, and their expected words.

    python3.14 -I -B kernel/cases/django-guard/make_cases.py kernel/cases/django-guard

Writes, under the folder named: `apps/<case>/SOURCES.json` (the application's files as lines), `apps/<case>/
declaration.json`, `documents/<case>.json` (the case's expected words as a document: each entry's word by its route,
the listing's word, each part's word and the requirement's word and its reading), `INPUTS.json` (the cases and the
profile files each is run with) and `EXPECTED.txt` (the expected lines, one a word). Every
word here is written by hand in this program's list; nothing is computed from a run. It reads no file and runs
nothing. It ends 2 where a case names a word the profile's words file does not hold.

THE BASE APPLICATION (case a): one settings module the declaration names, binding SECRET_KEY, ROOT_URLCONF,
INSTALLED_APPS and a MIDDLEWARE of the release's session and sign-in middleware; one URL module of two plain path
entries; two function views, each under the bare sign-in decorator imported from the release, each body one raise.
Every other case is the base with one change, said in its line below. The cases m to r put one of the release's
method decorators (or another decorator) in the chain beside the sign-in decorator: credited only by import identity,
as a row of the method decorators' table at its row's site form.
"""

import json
import os
import sys

STACK = "python/django"
INTERPRETER = "3.14.8"   # the profile head's interpreter release
SIGNIN_IMPORT = "from django.contrib.auth.decorators import login_required"
SESSION = "django.contrib.sessions.middleware.SessionMiddleware"
AUTH = "django.contrib.auth.middleware.AuthenticationMiddleware"
WORDS = ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read",
         "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent",
         "decorators_not_read", "session_engine_not_default", "signin_backends_not_default",
         "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read",
         "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read",
         "view_handed_on", "outside_form",
         "holds", "no_case"]
READING = {"fails": "disproven", "holds": "holds", "no_case": "none"}


STOCK_SEVEN = "[\n" + "".join('    "%s",\n' % c for c in (
    "django.middleware.security.SecurityMiddleware", SESSION, "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware", AUTH, "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware")) + "]"


def settings(middleware='[\n    "%s",\n    "%s",\n]' % (SESSION, AUTH), root='ROOT_URLCONF = "webapp.urls"', extra=""):
    lines = ['SECRET_KEY = "case-secret-not-used"', root]
    if middleware is not None:
        lines.append("MIDDLEWARE = " + middleware)
    lines.append('INSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n'
                 '    "django.contrib.sessions",\n]')
    if extra:
        lines.append(extra)
    return "\n".join(lines) + "\n"


URLS = ('from django.urls import path\n\nfrom webapp.views import home, items\n\n'
        'urlpatterns = [\n    path("home/", home),\n    path("items/", items),\n]\n')
GUARDED = '@login_required\ndef %s(request):\n    raise RuntimeError("guarded")\n'
VIEWS = SIGNIN_IMPORT + "\n\n\n" + GUARDED % "home" + "\n\n" + GUARDED % "items"


def app(settings_text=None, views=VIEWS, urls=URLS, more=None, drop=(), release="5.2.7"):
    files = {
        "requirements.txt": "django==%s\n" % release,
        "webapp/__init__.py": "",
        "webapp/settings.py": settings() if settings_text is None else settings_text,
        "webapp/urls.py": urls,
        "webapp/views.py": views,
    }
    files.update(more or {})
    for d in drop:
        del files[d]
    return files


def declaration(name, surfaces=True, public=True, release="5.2.7", interpreter=None):
    d = {"schema": "assure.identity.declaration/v1", "id": "case-" + name, "stack": STACK, "app_roots": ["webapp"],
         "credentials": "none",
         "libraries": [{"name": "django", "version": release, "lock_locator": "requirements.txt:1"}]}
    # the interpreter release the declaration states (the profile head's): the subject the claims table names every
    # premise under is held only where the declaration states it; absent, the member is not written
    if interpreter is not None:
        d["interpreter_release"] = interpreter
    if surfaces:
        d["config_surfaces"] = [{"kind": "env", "locator": "DJANGO_SETTINGS_MODULE",
                                 "assertion": "DJANGO_SETTINGS_MODULE=webapp.settings"}]
    if public:
        d["public_routes"] = []
        d["excluded_dispatchers"] = []
    return d


def chain(imports, decorators):
    """Both views under the decorators given, top first, with the sign-in import and the imports given."""
    one = "\n".join(decorators) + "\ndef %s(request):\n    raise RuntimeError(\"guarded\")\n"
    return SIGNIN_IMPORT + "\n" + imports + "\n\n\n" + one % "home" + "\n\n" + one % "items"


OPEN_VIEW = 'def items(request):\n    return HttpResponse("open")\n'
LAUNCHER = ('import os\n\nos.environ.setdefault("DJANGO_SETTINGS_MODULE", "webapp.settings")\n')

# each case: name, what it is, its files, its declaration, each entry's word by its route (a word, or None where
# the entry is not answered), the listing's word, whether a file is not read, and the requirement's word (None: the
# requirement's answer is not known, read not established)
CASES = [
    ("a-guarded", "the first form: both views under the bare sign-in decorator; HOLDS",
     app(), declaration("a-guarded", interpreter=INTERPRETER), {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
    ("b-one-unguarded", "the base with the second view under no decorator, its body one return of the release's "
     "response, not declared public: the base's list (the session and sign-in middleware alone) is not the "
     "project template's seven in its order, the list the premise a disproven rests on speaks of: not established",
     app(views=SIGNIN_IMPORT + "\nfrom django.http import HttpResponse\n\n\n" + GUARDED % "home" + "\n\n" + OPEN_VIEW),
     declaration("b-one-unguarded", interpreter=INTERPRETER), {"home/": "holds", "items/": "middleware_not_template"},
     "no_case", False, "middleware_not_template"),
    ("c-project-middleware", "the base with a middleware of the project's own in the list: not established",
     app(settings_text=settings(middleware='[\n    "%s",\n    "%s",\n    "webapp.middleware.Gate",\n]' % (SESSION, AUTH)),
         more={"webapp/middleware.py": "class Gate:\n    pass\n"}),
     declaration("c-project-middleware"), {"home/": "middleware_not_stock", "items/": "middleware_not_stock"},
     "no_case", False, "middleware_not_stock"),
    ("d-root-urlconf-twice", "the base with ROOT_URLCONF bound twice: not established, the walk not read",
     app(settings_text=settings(root='ROOT_URLCONF = "webapp.urls"\nROOT_URLCONF = "webapp.urls"')),
     declaration("d-root-urlconf-twice"), {}, "walk_not_read", False, None),
    ("e-file-not-parsed", "the base with a file under the root that does not parse: not established",
     app(more={"webapp/broken.py": "def broken(:\n    pass\n"}),
     declaration("e-file-not-parsed"), {}, "walk_not_read", True, None),
    ("f-inbody-test", "the base with the second view under no decorator, its body a test of the user that raises: "
     "the project's own in-body test (D-d), its first statement the signed-out side and its branch one raise of "
     "the release's PermissionDenied; HOLDS",
     app(views=SIGNIN_IMPORT + "\nfrom django.core.exceptions import PermissionDenied\n\n\n" + GUARDED % "home" +
         "\n\ndef items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n"
         "    raise RuntimeError(\"open\")\n"),
     declaration("f-inbody-test"), {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
    ("g-launcher-named", "the base with the settings module named by a launcher's default, not by the declaration: "
     "not established",
     app(more={"webapp/manage.py": LAUNCHER}), declaration("g-launcher-named", surfaces=False),
     {"home/": "settings_not_declared", "items/": "settings_not_declared"}, "no_case", False, "settings_not_declared"),
    ("h-middleware-unbound", "the base with no MIDDLEWARE bound: the release's default is not read: not established",
     app(settings_text=settings(middleware=None)), declaration("h-middleware-unbound"),
     {"home/": "middleware_unbound", "items/": "middleware_unbound"}, "no_case", False, "middleware_unbound"),
    ("i-guard-by-name", "the base with the decorator a function of the project's own named login_required: credit "
     "is by import identity only: not established",
     app(views="def login_required(f):\n    return f\n\n\n" + GUARDED % "home" + "\n\n" + GUARDED % "items"),
     declaration("i-guard-by-name"), {"home/": "decorator_not_credited", "items/": "decorator_not_credited"},
     "no_case", False, "decorator_not_credited"),
    ("j-no-signin-middleware", "the base with the sign-in middleware left out of the list: not established",
     app(settings_text=settings(middleware='[\n    "%s",\n]' % SESSION)), declaration("j-no-signin-middleware"),
     {"home/": "signin_middleware_absent", "items/": "signin_middleware_absent"}, "no_case", False,
     "signin_middleware_absent"),
    ("k-middleware-expression", "the base with MIDDLEWARE built by an expression: not established",
     app(settings_text=settings(middleware='["%s"] + ["%s"]' % (SESSION, AUTH))),
     declaration("k-middleware-expression"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("l-middleware-twice", "the base with MIDDLEWARE bound twice: not established",
     app(settings_text=settings(extra='MIDDLEWARE = [\n    "%s",\n    "%s",\n]' % (SESSION, AUTH))),
     declaration("l-middleware-twice"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("m-require-get-above", "the base with the release's require_GET above the sign-in decorator on each view; HOLDS",
     app(views=chain("from django.views.decorators.http import require_GET", ["@require_GET", "@login_required"])),
     declaration("m-require-get-above"), {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
    ("n-require-post-below", "the base with the release's require_POST below the sign-in decorator on each view; HOLDS",
     app(views=chain("from django.views.decorators.http import require_POST", ["@login_required", "@require_POST"])),
     declaration("n-require-post-below"), {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
    ("o-methods-expression", "the base with require_http_methods called with a list built by an expression: not "
     "established, the decorator named",
     app(views=chain("from django.views.decorators.http import require_http_methods",
                     ['@require_http_methods(["GET"] + ["POST"])', "@login_required"])),
     declaration("o-methods-expression"), {"home/": "decorator_not_credited", "items/": "decorator_not_credited"},
     "no_case", False, "decorator_not_credited"),
    ("p-cache-page", "the base with the release's cache_page in the chain: no row of the table: not established, the "
     "decorator named",
     app(views=chain("from django.views.decorators.cache import cache_page", ["@cache_page(60)", "@login_required"])),
     declaration("p-cache-page"), {"home/": "decorator_not_credited", "items/": "decorator_not_credited"},
     "no_case", False, "decorator_not_credited"),
    ("q-method-renamed", "the base with require_GET imported under another name from a module of the project's own "
     "that imports it: credit is by the import's own link only: not established, the decorator named",
     app(views=chain("from webapp.shortcuts import only_get", ["@only_get", "@login_required"]),
         more={"webapp/shortcuts.py": "from django.views.decorators.http import require_GET as only_get\n"}),
     declaration("q-method-renamed"), {"home/": "decorator_not_credited", "items/": "decorator_not_credited"},
     "no_case", False, "decorator_not_credited"),
    ("r-methods-literal", "the base with require_http_methods called with one literal list of method texts above "
     "the sign-in decorator; HOLDS",
     app(views=chain("from django.views.decorators.http import require_http_methods",
                     ['@require_http_methods(["GET", "POST"])', "@login_required"])),
     declaration("r-methods-literal"), {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
    # s to x: a settings name bound once and then changed, or read, by another reference rooted at it in the
    # settings module: the binding is withheld (settings_binding.rs), so every line reading it reads not established
    ("s-middleware-append", "the stock seven bound once, then a class of the project's own appended by a list "
     "method: the binding is withheld: not established",
     app(settings_text=settings(middleware=STOCK_SEVEN, extra='MIDDLEWARE.append("webapp.middleware.Gate")'),
         more={"webapp/middleware.py": "class Gate:\n    pass\n"}),
     declaration("s-middleware-append"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("t-middleware-item-store", "the stock seven bound once, then an item of the list stored to: the binding is "
     "withheld: not established",
     app(settings_text=settings(middleware=STOCK_SEVEN,
                                extra='MIDDLEWARE[0] = "django.middleware.security.SecurityMiddleware"')),
     declaration("t-middleware-item-store"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("u-middleware-insert-signin", "the stock seven bound once, then the release's sign-in-required middleware "
     "inserted by a list method: the binding is withheld: not established",
     app(settings_text=settings(middleware=STOCK_SEVEN, extra='MIDDLEWARE.insert(0, '
                                '"django.contrib.auth.middleware.LoginRequiredMiddleware")')),
     declaration("u-middleware-insert-signin"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("v-root-urlconf-augmented", "the base with ROOT_URLCONF rebound by an augmented assignment: the binding is "
     "withheld: not established, the walk not read",
     app(settings_text=settings(extra='ROOT_URLCONF += ""')),
     declaration("v-root-urlconf-augmented"), {}, "walk_not_read", False, None),
    ("w-middleware-read-later", "the stock seven bound once, then only read by a later expression: a reference "
     "rooted at the name; the strict rule withholds the binding: not established",
     app(settings_text=settings(middleware=STOCK_SEVEN, extra="n = len(MIDDLEWARE)")),
     declaration("w-middleware-read-later"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    ("x-middleware-item-delete", "the stock seven bound once, then an item of the list deleted: the binding is "
     "withheld: not established",
     app(settings_text=settings(middleware=STOCK_SEVEN, extra="del MIDDLEWARE[1]")),
     declaration("x-middleware-item-delete"), {"home/": "middleware_not_read", "items/": "middleware_not_read"},
     "no_case", False, "middleware_not_read"),
    # y and z: the release the application pins, against the releases the two tables state
    ("y-guarded-5-2-1", "the first form at release 5.2.1, the release the served fixtures pin, one of the twenty the "
     "tables state; the rule reads HOLDS; the claim reads holds, each of its twelve premises held at 5.2.1 by the "
     "run, at the genesis grade",
     app(release="5.2.1"), declaration("y-guarded-5-2-1", release="5.2.1", interpreter=INTERPRETER), {"home/": "holds", "items/": "holds"},
     "no_case", False, "holds"),
    ("z-release-not-stated", "the first form at release 5.1.4, a release no table states: the table counts are not "
     "read: not established, the answer not known",
     app(release="5.1.4"), declaration("z-release-not-stated", release="5.1.4"), {}, "no_case", False, None),
]


# D-d (PAGE-D-d.2, section D): the base with the second view under no sign-in decorator, its body the project's own
# in-body test; each case one view `items` said in the page's words, the first view the base's. ESTABLISHED reads
# holds; NOT-ESTABLISHED reads the word of the first row that answers it, never holds.
def dd_views(imports, items):
    return SIGNIN_IMPORT + "\n" + imports + "\n\n\n" + GUARDED % "home" + "\n\n" + items


def dd(name, what, imports, items, word, settings_text=None, more=None, entries=None, listing="no_case", req="",
       release="5.2.7"):
    req = word if req == "" else req
    entries = {"home/": "holds", "items/": word} if entries is None else entries
    return (name, what, app(settings_text=settings_text, views=dd_views(imports, items), more=more, release=release),
            declaration(name, release=release, interpreter=INTERPRETER), entries, listing, False, req)


PD = "from django.core.exceptions import PermissionDenied"
HR = "from django.http import HttpResponse"
RD = "from django.shortcuts import redirect"
OPEN = '    raise RuntimeError("open")\n'
NE = "outside_form"
DD_CASES = [
    dd("dd-ne-1-inverted", "NE-1 inverted polarity: the admitting side returns, a refusal after it", HR + "\nfrom django.http import JsonResponse",
       'def items(request):\n    if request.user.is_authenticated:\n        return JsonResponse({"a": 1})\n'
       '    return HttpResponse(status=401)\n', NE),
    dd("dd-ne-2-logged-only", "NE-2 a refusal only logged: the branch is a logging line and nothing that answers",
       "import logging\n\nlogger = logging.getLogger(__name__)",
       'def items(request):\n    if not request.user.is_authenticated:\n        logger.warning("anonymous")\n' + OPEN, NE),
    dd("dd-ne-3-else", "NE-3 the else form: the admitting side works, the else raises", PD,
       'def items(request):\n    if request.user.is_authenticated:\n        x = 1\n    else:\n        raise PermissionDenied\n'
       + OPEN, NE),
    dd("dd-ne-4-not-first", "NE-4 a statement before the test", PD,
       'def items(request):\n    items = 1\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-5-is-active", "NE-5 a test of is_active", PD,
       'def items(request):\n    if not request.user.is_active:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-6-none-compare", "NE-6 a compare of the user with None", HR,
       'def items(request):\n    if request.user is None:\n        return HttpResponse(status=401)\n' + OPEN, NE),
    dd("dd-ne-7-project-call", "NE-7 the branch returns a call of a project function",
       "from webapp.helpers import deny",
       'def items(request):\n    if not request.user.is_authenticated:\n        return deny(request)\n' + OPEN, NE,
       more={"webapp/helpers.py": "def deny(request):\n    return None\n"}),
    dd("dd-ne-8-elif", "NE-8 the elif form", PD,
       'def items(request):\n    if request.GET:\n        x = 1\n    elif not request.user.is_authenticated:\n'
       '        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-9-helper", "NE-9 a guard in a helper: the first statement calls it", "from webapp.helpers import require_login",
       'def items(request):\n    require_login(request)\n' + OPEN, NE,
       more={"webapp/helpers.py": PD + "\n\n\ndef require_login(request):\n    if not request.user.is_authenticated:\n"
             "        raise PermissionDenied\n"}),
    dd("dd-ne-10-renamed-request", "NE-10 the request parameter renamed req", PD,
       'def items(req):\n    if not req.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-11-drf-exception", "NE-11 PermissionDenied of another package", "from rest_framework.exceptions import PermissionDenied",
       'def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-12a-status-name", "NE-12 a status that is a name", HR,
       'code = 401\n\n\ndef items(request):\n    if not request.user.is_authenticated:\n        return HttpResponse(status=code)\n'
       + OPEN, NE),
    dd("dd-ne-12b-status-200", "NE-12 a status of 200", HR,
       'def items(request):\n    if not request.user.is_authenticated:\n        return HttpResponse(status=200)\n' + OPEN, NE),
    dd("dd-ne-13-async", "NE-13 an async view", PD,
       'async def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-15-compound", "NE-15 a compound test", PD,
       'def items(request):\n    if not request.user.is_authenticated or request.GET.get("x"):\n        raise PermissionDenied\n'
       + OPEN, NE),
    dd("dd-ne-16-not-inert", "NE-16 an argument that is a call", PD + "\nfrom webapp.helpers import audit",
       'def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied(audit(request))\n' + OPEN, NE,
       more={"webapp/helpers.py": "def audit(request):\n    return \"x\"\n"}),
    dd("dd-ne-17-swallow", "NE-17 a project decorator that catches PermissionDenied", PD + "\nfrom webapp.helpers import swallow_denied",
       '@swallow_denied\ndef items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN,
       "decorator_not_credited",
       more={"webapp/helpers.py": PD + "\n\n\ndef swallow_denied(f):\n    def w(request):\n        try:\n"
             "            return f(request)\n        except PermissionDenied:\n            return None\n    return w\n"}),
    dd("dd-ne-18-as-guest", "NE-18 a project decorator that signs a guest in", PD + "\nfrom webapp.helpers import as_guest",
       '@as_guest\ndef items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN,
       "decorator_not_credited", more={"webapp/helpers.py": "def as_guest(f):\n    return f\n"}),
    dd("dd-ne-19-cache-page", "NE-19 the release's cache_page above a correct view", PD + "\nfrom django.views.decorators.cache import cache_page",
       '@cache_page(60)\ndef items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN,
       "decorator_not_credited"),
    dd("dd-ne-20-param-redirect", "NE-20 a parameter named redirect", RD,
       'def items(request, redirect):\n    if not request.user.is_authenticated:\n        return redirect("login")\n' + OPEN, NE),
    dd("dd-ne-21-rebound", "NE-21 redirect bound again at module level after its import", RD,
       'redirect = print\n\n\ndef items(request):\n    if not request.user.is_authenticated:\n        return redirect("login")\n'
       + OPEN, NE),
    dd("dd-ne-22-star-after", "NE-22 a star import after the import (the URL group reads the views file's imports, "
       "so the walk is not read)", RD + "\nfrom webapp.helpers import *",
       'def items(request):\n    if not request.user.is_authenticated:\n        return redirect("login")\n' + OPEN, NE,
       more={"webapp/helpers.py": "X = 1\n"}, entries={}, listing="walk_not_read", req=None),
    dd("dd-ne-23-star-request", "NE-23 the parameter written *request", PD,
       'def items(*request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-24-project-middleware", "NE-24 a middleware of the project's own in the list", PD,
       'def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN,
       "middleware_not_stock", entries={"home/": "middleware_not_stock", "items/": "middleware_not_stock"},
       settings_text=settings(middleware='[\n    "%s",\n    "%s",\n    "webapp.middleware.Gate",\n]' % (SESSION, AUTH)),
       more={"webapp/middleware.py": "class Gate:\n    pass\n"}),
    dd("dd-ne-25-not-not", "a double not over the attribute", PD,
       'def items(request):\n    if not not request.user.is_authenticated:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-26-not-anonymous", "not over is_anonymous", PD,
       'def items(request):\n    if not request.user.is_anonymous:\n        raise PermissionDenied\n' + OPEN, NE),
    dd("dd-ne-27-forbidden-status", "HttpResponseForbidden with a status keyword", "from django.http import HttpResponseForbidden",
       'def items(request):\n    if not request.user.is_authenticated:\n        return HttpResponseForbidden(status=200)\n' + OPEN, NE),
    dd("dd-ne-28-raise-from", "a raise with a cause", PD,
       'def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied from None\n' + OPEN, NE),
    dd("dd-ne-29-nested-if", "a nested if inside the branch", PD,
       'def items(request):\n    if not request.user.is_authenticated:\n        if request.GET:\n            raise PermissionDenied\n'
       + OPEN, NE),
    dd("dd-h-1-redirect", "H-1 the test then a return of redirect; HOLDS", RD,
       'def items(request):\n    if not request.user.is_authenticated:\n        return redirect("login")\n' + OPEN, "holds"),
    dd("dd-h-2-anonymous-raise", "H-2 is_anonymous then a raise of PermissionDenied; HOLDS", PD,
       'def items(request):\n    if request.user.is_anonymous:\n        raise PermissionDenied\n' + OPEN, "holds"),
    dd("dd-h-3-docstring-login", "H-3 a docstring, then the test and redirect_to_login of the full path; HOLDS",
       "from django.contrib.auth.views import redirect_to_login",
       'def items(request):\n    """The items."""\n    if not request.user.is_authenticated:\n'
       '        return redirect_to_login(request.get_full_path())\n' + OPEN, "holds"),
    dd("dd-h-4a-status-401", "H-4 the test then HttpResponse(status=401); HOLDS", HR,
       'def items(request):\n    if not request.user.is_authenticated:\n        return HttpResponse(status=401)\n' + OPEN, "holds"),
    dd("dd-h-4b-http404", "H-4 the test then raise Http404; HOLDS", "from django.http import Http404",
       'def items(request):\n    if not request.user.is_authenticated:\n        raise Http404\n' + OPEN, "holds"),
    dd("dd-h-5-alias", "H-5 HttpResponseForbidden imported as Deny; HOLDS", "from django.http import HttpResponseForbidden as Deny",
       'def items(request):\n    if not request.user.is_authenticated:\n        return Deny()\n' + OPEN, "holds"),
    dd("dd-h-6-logged-require-get", "Under require_GET, the logging call must return before the 401 response.",
       HR + "\nimport logging\nfrom django.views.decorators.http import require_GET\n\nlogger = logging.getLogger(__name__)",
       '@require_GET\ndef items(request):\n    if not request.user.is_authenticated:\n'
       '        logger.warning("anonymous report request")\n        return HttpResponse(status=401)\n' + OPEN, "holds"),
]
# THE LOGGER FORM: the logger premise speaks of a logger whose name is not `django` or a dotted child of it; a
# logging line whose getLogger argument is the text `django` or begins `django.` is no logging line (unlisted)
DJ_LOG = "from django.http import Http404\nimport logging\n\nlogger = logging.getLogger(%s)"
DJ_LOGGED = ('def items(request):\n    if not request.user.is_authenticated:\n'
             '        logger.warning("anonymous request")\n        raise Http404\n' + OPEN)
DD_CASES += [
    dd("dd-ne-logger-django-request", "a logging line on getLogger(\"django.request\"), the library's own logger, "
       "before the answering raise: the line is no logging line, so it counts as unlisted: not established",
       DJ_LOG % '"django.request"', DJ_LOGGED, NE),
    dd("dd-h-logger-djangoapp", "The project logger precedes the denial. Its configured handlers and filters must return.",
       DJ_LOG % '"djangoapp.audit"', DJ_LOGGED, "holds"),
]
# THE RETURN FORMS' ARGUMENTS: a return answers the caller with its argument as the response's content, so the text
# argument of an answering form is read as a str literal alone; a call, a name or an f-string holding an expression
# matches no argument word of the in-body table (not established). And the in-body form at a release the in-body
# table does not state (5.2.1, which the stock and method tables state): the in-body reading is not read.
HF = "from django.http import HttpResponseForbidden"
DD_CASES += [
    dd("dd-ne-30-forbidden-call", "NE-30 HttpResponseForbidden returned with a call of a project function as its "
       "text", HF + "\nfrom webapp.helpers import denial_text",
       'def items(request):\n    if not request.user.is_authenticated:\n'
       '        return HttpResponseForbidden(denial_text(request))\n' + OPEN, NE,
       more={"webapp/helpers.py": "def denial_text(request):\n    return \"denied\"\n"}),
    dd("dd-ne-31-response-name", "NE-31 HttpResponse returned with a module-level name bound to a text as its "
       "text, status 403", HR,
       'DENIED = "denied"\n\n\ndef items(request):\n    if not request.user.is_authenticated:\n'
       '        return HttpResponse(DENIED, status=403)\n' + OPEN, NE),
    dd("dd-ne-32-forbidden-fstring", "NE-32 HttpResponseForbidden returned with an f-string that holds an "
       "expression as its text", HF,
       'def items(request):\n    if not request.user.is_authenticated:\n'
       '        return HttpResponseForbidden(f"denied for {request.path}")\n' + OPEN, NE),
    dd("dd-ne-33-inbody-off-release", "NE-33 is_anonymous then a raise of PermissionDenied, the input pinned to "
       "Django 5.2.1, a release the in-body table does not state: not established", PD,
       'def items(request):\n    if request.user.is_anonymous:\n        raise PermissionDenied\n' + OPEN, NE,
       release="5.2.1"),
]
# THE REFUSALS WITH NO TEXT: each answering form of the in-body table called with no argument at all, the raises
# an empty call of the class and the return HttpResponseForbidden imported under its own name; the table's
# positional word for each admits no argument, so each holds.
DD_CASES += [
    dd("dd-h-7-permission-denied-call", "H-7 the test then raise PermissionDenied(), a call with no argument; HOLDS",
       PD, 'def items(request):\n    if not request.user.is_authenticated:\n        raise PermissionDenied()\n' + OPEN,
       "holds"),
    dd("dd-h-8-http404-call", "H-8 the test then raise Http404(), a call with no argument; HOLDS",
       "from django.http import Http404",
       'def items(request):\n    if not request.user.is_authenticated:\n        raise Http404()\n' + OPEN, "holds"),
    dd("dd-h-9-forbidden-empty", "H-9 the test then return HttpResponseForbidden(), imported under its own name, "
       "with no argument; HOLDS", HF,
       'def items(request):\n    if not request.user.is_authenticated:\n        return HttpResponseForbidden()\n'
       + OPEN, "holds"),
]
# THE LATER PARAMETERS' DEFAULTS: a default is evaluated where the def runs, at import, not at a call. A view the
# in-body rules credit admits a parameter after the first only with no default, a rest form, or a default the
# Python half writes as `literal` (a constant, the Ellipsis among them, a sign over a numeric constant, or a sum or
# difference of two numeric constants as a complex number); any other default reads
# view_parameter_default_not_read. Each case is dd-h-9-forbidden-empty with the one change its line says.
H9_BODY = '    if not request.user.is_authenticated:\n        return HttpResponseForbidden()\n' + OPEN
VD = "view_parameter_default_not_read"


def h9_with(signature, before=""):
    return before + "def items(" + signature + "):\n" + H9_BODY


DD_CASES += [
    dd("dj-4-view-default-by-call", "case dd-h-9 with a later parameter whose default is a call of a project "
       "function, evaluated where the def runs: not established, the default not read", HF,
       h9_with("request, tag=audit()", before='def audit():\n    return "audit"\n\n\n'), VD),
    dd("dj-5-view-star-args-kwargs", "case dd-h-9 with the rest forms *args and **kwargs after the request; HOLDS",
       HF, h9_with("request, *args, **kwargs"), "holds"),
    dd("dj-4l-view-default-str", "case dd-h-9 with a later parameter whose default is a str literal; HOLDS", HF,
       h9_with('request, tag="x"'), "holds"),
    dd("dj-4k-view-keyword-only-none", "case dd-h-9 with a keyword-only later parameter whose default is None; "
       "HOLDS", HF, h9_with("request, *, tag=None"), "holds"),
    dd("dj-4e-view-default-ellipsis", "case dd-h-9 with a later parameter whose default is the Ellipsis; HOLDS", HF,
       h9_with("request, tag=..."), "holds"),
    dd("dj-4s-view-default-signed", "case dd-h-9 with a later parameter whose default is a signed number; HOLDS",
       HF, h9_with("request, tag=-1"), "holds"),
    dd("dj-4c-view-default-complex", "case dd-h-9 with a later parameter whose default is a complex sum of two "
       "numeric constants; HOLDS", HF, h9_with("request, tag=1+2j"), "holds"),
    dd("dj-4n-view-default-name", "case dd-h-9 with a later parameter whose default is a module-level name: not "
       "established, the default not read", HF,
       h9_with("request, tag=SOME_NAME", before='SOME_NAME = "x"\n\n\n'), VD),
]
# PARAMETER 0's DEFAULT: the ground of the list is when a default is evaluated, which does not know which parameter
# the default belongs to; so parameter 0, the request, is asked as every later one is. Each case is dj-4 with its
# signature changed to the one parameter `request` and the default the line says.
DD_CASES += [
    dd("dj-4r-view-request-default-by-call", "case dj-4 with the later parameter dropped and parameter 0, the "
       "request, given the call default: not established, the default not read", HF,
       h9_with("request=audit()", before='def audit():\n    return "audit"\n\n\n'), VD),
    dd("dj-4rl-view-request-default-str", "case dj-4 with the later parameter dropped and parameter 0, the "
       "request, given a str literal default; HOLDS", HF,
       h9_with('request="r"', before='def audit():\n    return "audit"\n\n\n'), "holds"),
]
# A CREDITED VIEW's NAME AFTER ITS DEF: the view is the def bound once at its module's scope, and that is all it is
# only where nothing else in the module uses its name or the sign-in decorator's name. Each case is a holding case
# with one change after the view's def, and nothing else: a use of the name the reader does not read, a load or a
# store, reads view_name_use_not_read; a write of the module's namespace by a computed name reads as it did.
VN, RF = "view_name_use_not_read", "view_store_effect_not_read"
OPEN_DEF = 'def _open(request):\n' + OPEN
H9_ITEMS = 'def items(request):\n' + H9_BODY
CELLS = ('def _open(request, *args, **kwargs):\n' + OPEN + '\n\nfor _cell in items.__closure__:\n'
         '    _cell.cell_contents = _open\n')
DD_CASES += [
    dd("dv-1-view-code-swapped", "case dd-h-9 with the view's code set, after its def, to the code of a def of the "
       "same parameters with no test: not established, the effect of a store in the application on this view not "
       "read", HF, H9_ITEMS + "\n\n" + OPEN_DEF + "\n\nitems.__code__ = _open.__code__\n", RF,
       entries={"home/": RF, "items/": RF}),
    ("dv-2-view-closure-cells-set", "case a with every cell of the second view's closure set, after its def, to a "
     "def with no test (a cell's contents may be set; its code may take only code of as many free variables): not "
     "established, the effect of a store in the application on this view not read",
     app(views=VIEWS + "\n\n" + CELLS), declaration("dv-2-view-closure-cells-set", interpreter=INTERPRETER),
     {"home/": RF, "items/": RF}, "no_case", False, RF),
    ("dv-3-view-globals-store", "case dd-h-9 with the view's name stored through globals() after its def: not "
     "established, the walk not read, as at the base",
     app(views=dd_views(HF, H9_ITEMS + "\n\n" + OPEN_DEF + '\n\nglobals()["items"] = _open\n')),
     declaration("dv-3-view-globals-store", interpreter=INTERPRETER), {"home/": "walk_not_read"},
     "walk_not_read", False, "walk_not_read"),
]
# THE PROJECT's OWN WRAPPERS AND THE REFUSALS NOT RETURNED, as planted earlier: each keeps its reading at the base
STAR_HELPER = ("from django.http import HttpResponseForbidden\n\n\ndef signin_required(view):\n"
               "    def w(request, *args, **kwargs):\n        if not request.user.is_authenticated:\n"
               "            return HttpResponseForbidden()\n        return view(request, *args, **kwargs)\n"
               "    return w\n")
LOGGED_HELPER = ("import logging\n\nfrom django.http import HttpResponseForbidden\n\n\ndef signin_logged(view):\n"
                 "    def wrapper(request):\n        if not request.user.is_authenticated:\n"
                 '            logging.getLogger(__name__).warning("refused: not signed in")\n'
                 "            refusal = HttpResponseForbidden()\n        return view(request)\n    return wrapper\n")


def wrapped(name):
    return "@" + name + "\ndef items(request):\n" + OPEN


DD_CASES += [
    dd("dj-6-project-decorator-star-wrapper", "case dd-h-9 with the test moved into a decorator of the project's "
       "own whose wrapper takes *args and **kwargs: not established, the decorator not credited",
       HF + "\nfrom webapp.helpers import signin_required", wrapped("signin_required"), "decorator_not_credited",
       more={"webapp/helpers.py": STAR_HELPER}),
    dd("dj-1a-made-not-returned-statement", "case dd-h-9 with the refusal made as a statement and not returned: "
       "not established", HF,
       'def items(request):\n    if not request.user.is_authenticated:\n        HttpResponseForbidden()\n' + OPEN,
       NE),
    dd("dj-1b-made-not-returned-bound", "case dd-h-9 with the refusal bound to a name and not returned: not "
       "established", HF,
       'def items(request):\n    if not request.user.is_authenticated:\n        refusal = HttpResponseForbidden()\n'
       + OPEN, NE),
    dd("dj-2-decorator-writes-refusal-calls-through", "case dd-h-9 with the test moved into a decorator of the "
       "project's own that logs, makes the refusal and calls the view through: not established, the decorator not "
       "credited", HF + "\nfrom webapp.helpers import signin_logged", wrapped("signin_logged"),
       "decorator_not_credited", more={"webapp/helpers.py": LOGGED_HELPER}),
]
# NS: a namespace-writing site (a syn.dynamic_site of a form the kinds file's words place as writing a module's
# namespace, or a form not placed) anywhere in the settings file withholds every setting read from it, and in a URL
# file its urlpatterns. With ROOT_URLCONF withheld the walk is not read, as in case d.
NS_CASES = [
    ("ns-exec-settings", "the base with exec of a file after the bindings in settings.py: every setting withheld, "
     "ROOT_URLCONF among them: not established, the walk not read",
     app(settings_text=settings(extra='exec(open("webapp/extra.py").read())'),
         more={"webapp/extra.py": 'MIDDLEWARE = ["webapp.middleware.Gate"]\n'}),
     declaration("ns-exec-settings", interpreter=INTERPRETER), {}, "walk_not_read", False, None),
    ("ns-globals-update", "the base with globals().update(...) in settings.py: every setting withheld: not "
     "established, the walk not read",
     app(settings_text=settings(extra='globals().update({"MIDDLEWARE": []})')),
     declaration("ns-globals-update", interpreter=INTERPRETER), {}, "walk_not_read", False, None),
    ("ns-exec-urls", "the base with exec(...) in the URL file: its urlpatterns withheld: not established, the walk "
     "not read",
     app(urls=URLS + 'exec("urlpatterns = []")\n'),
     declaration("ns-exec-urls", interpreter=INTERPRETER), {}, "walk_not_read", False, None),
]
NS_CASES += [
    ("ns-setattr-settings", "the base with setattr on the settings module's own entry of sys.modules: every setting "
     "withheld: not established, the walk not read",
     app(settings_text=settings(extra='import sys\nsetattr(sys.modules[__name__], "MIDDLEWARE", [])')),
     declaration("ns-setattr-settings", interpreter=INTERPRETER), {}, "walk_not_read", False, None),
    ("ns-modules-dict-settings", "the base with a store through sys.modules[__name__].__dict__ in settings.py: every "
     "setting withheld: not established, the walk not read",
     app(settings_text=settings(extra='import sys\nsys.modules[__name__].__dict__["MIDDLEWARE"] = []')),
     declaration("ns-modules-dict-settings", interpreter=INTERPRETER), {}, "walk_not_read", False, None),
]
# THE SENT-SET ROW: the first group's form (settings, URL list, stock middleware, function views under the bare
# sign-in decorator) whose sent files LEAVE OUT one module under the declared root that a read file imports
# (views.py does `from .helpers import tag`; webapp/helpers.py is not among the files): not established, the
# answer not known
SENT_CASES = [
    ("sent-module-left-out", "the first form whose views file imports a module under the declared root that is not "
     "among the files sent: the module counts as a file not read (the Python half's gap "
     "pysyn.import_of_module_of_input_not_in_folder, read by the listing): not established",
     app(views=SIGNIN_IMPORT + "\nfrom .helpers import tag\n\n\n" + GUARDED % "home" + "\n\n" + GUARDED % "items"),
     declaration("sent-module-left-out", interpreter=INTERPRETER), {"home/": "outside_form", "items/": "outside_form"},
     "file_not_read", True, "file_not_read"),
]
# THE TEMPLATE'S LIST: a disproven only where the middleware list is exactly the project template's seven in its
# order (the stock table's rows in their places, the maker's mw_template); case b's second view, under each list
B_VIEWS = SIGNIN_IMPORT + "\nfrom django.http import HttpResponse\n\n\n" + GUARDED % "home" + "\n\n" + OPEN_VIEW
STOCK_CLASSES = ["django.middleware.security.SecurityMiddleware", SESSION, "django.middleware.common.CommonMiddleware",
                 "django.middleware.csrf.CsrfViewMiddleware", AUTH,
                 "django.contrib.messages.middleware.MessageMiddleware",
                 "django.middleware.clickjacking.XFrameOptionsMiddleware"]


def mw_list(classes):
    return "[\n" + "".join('    "%s",\n' % c for c in classes) + "]"


SIGNIN_FIRST = list(STOCK_CLASSES)
SIGNIN_FIRST.remove(AUTH)
SIGNIN_FIRST.insert(SIGNIN_FIRST.index(SESSION), AUTH)
MT_CASES = [
    ("mt-no-session", "case b with the six stock classes but the session middleware, the sign-in middleware among "
     "them, an undecorated plain view, the public list empty: Django raises on every request there, so the "
     "premise of a disproven does not stand: not established",
     app(settings_text=settings(middleware=mw_list([c for c in STOCK_CLASSES if c != SESSION])), views=B_VIEWS),
     declaration("mt-no-session", interpreter=INTERPRETER), {"home/": "holds", "items/": "middleware_not_template"},
     "no_case", False, "middleware_not_template"),
    ("mt-signin-before-session", "case b with the seven stock classes in another order, the sign-in middleware "
     "before the session middleware: not established",
     app(settings_text=settings(middleware=mw_list(SIGNIN_FIRST)), views=B_VIEWS),
     declaration("mt-signin-before-session", interpreter=INTERPRETER),
     {"home/": "holds", "items/": "middleware_not_template"}, "no_case", False, "middleware_not_template"),
    ("mt-template-seven", "case b with the seven stock classes in the project template's order; FAILS",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES)), views=B_VIEWS),
     declaration("mt-template-seven", interpreter=INTERPRETER), {"home/": "holds", "items/": "fails"}, "no_case",
     False, "fails"),
]
# THE APPLICATION's OWN MODULES THAT NOBODY READ (cases ig-*): the first group's form whose views file imports a
# module of the application through a construct the Python half writes for a module that was not read
# (pysyn.import_of_unread_file_of_input, pysyn.import_of_bare_folder, pysyn.import_by_other_spelling); the listing
# counts each place among the files not read where a file sent mends it (an unread file of the input), else among
# the imports not modelled (a bare folder, another spelling: the files were sent and read): not established
HELPED = SIGNIN_IMPORT + "\n%s\n\n\n" + GUARDED % "home" + "\n\n" + GUARDED % "items"
LEFT = {"home/": "outside_form", "items/": "outside_form"}
IG_CASES = [
    ("ig-compiled-only", "the first form whose views file imports a helper sent only as webapp/helpers.pyc, no "
     "source file of it (the gap pysyn.import_of_unread_file_of_input, reason unsupported): not established",
     app(views=HELPED % "from .helpers import tag", more={"webapp/helpers.pyc": "compiled bytes not read\n"}),
     declaration("ig-compiled-only", interpreter=INTERPRETER), LEFT, "file_not_read", True, "file_not_read"),
    ("ig-unread-initialiser", "the first form whose views file imports through a package lib whose lib/__init__.py "
     "is listed and stands outside the declared roots (the gap pysyn.import_of_unread_file_of_input, reason "
     "unread): not established",
     app(views=HELPED % "from lib.tools import tag",
         more={"lib/__init__.py": "", "lib/tools.py": "def tag(x):\n    return x\n"}),
     declaration("ig-unread-initialiser", interpreter=INTERPRETER), LEFT, "file_not_read", True, "file_not_read"),
    ("ig-bare-folder", "the first form whose views file imports a name from webapp.parts, a folder with no "
     "__init__.py holding a read file (the gap pysyn.import_of_bare_folder): not established",
     app(views=HELPED % "from webapp.parts import tag", more={"webapp/parts/extra.py": "X = 1\n"}),
     declaration("ig-bare-folder", interpreter=INTERPRETER), LEFT, "import_not_modelled", "import_not_modelled",
     "import_not_modelled"),
    ("ig-other-spelling", "the first form with import roots . and webapp stated, whose views file imports helpers, "
     "the read file webapp/helpers.py whose one module name is webapp.helpers (the gap "
     "pysyn.import_by_other_spelling): not established",
     app(views=HELPED % "from helpers import tag", more={"webapp/helpers.py": "def tag(x):\n    return x\n"}),
     dict(declaration("ig-other-spelling", interpreter=INTERPRETER), import_roots=[".", "webapp"]), LEFT,
     "import_not_modelled", "import_not_modelled", "import_not_modelled"),
    ("sent-module-sent", "the twin of sent-module-left-out: the same files with webapp/helpers.py SENT, so the "
     "module the views file imports is read; the line answers a whole upload: HOLDS",
     app(views=SIGNIN_IMPORT + "\nfrom .helpers import tag\n\n\n" + GUARDED % "home" + "\n\n" + GUARDED % "items",
         more={"webapp/helpers.py": "def tag(x):\n    return x\n"}),
     declaration("sent-module-sent", interpreter=INTERPRETER), {"home/": "holds", "items/": "holds"},
     "no_case", False, "holds"),
]
# BOTH STAND (case ig-left-out-and-other-spelling): ig-other-spelling's files and roots, whose views file besides
# imports webapp.absent, a module under the package webapp that is not among the files sent
# (pysyn.import_of_module_of_input_not_in_folder): one place of each count; the listing reads the earlier word of
# the order, file_not_read: not established
BOTH_CASES = [
    ("ig-left-out-and-other-spelling", "the first form with import roots . and webapp stated, whose views file "
     "imports helpers, the read file webapp/helpers.py whose one module name is webapp.helpers (the gap "
     "pysyn.import_by_other_spelling), and webapp.absent, a module not among the files sent (the gap "
     "pysyn.import_of_module_of_input_not_in_folder): not established",
     app(views=HELPED % "from helpers import tag\nfrom webapp.absent import mark",
         more={"webapp/helpers.py": "def tag(x):\n    return x\n"}),
     dict(declaration("ig-left-out-and-other-spelling", interpreter=INTERPRETER), import_roots=[".", "webapp"]),
     LEFT, "file_not_read", True, "file_not_read"),
]
# ONE NAME, TWO CANDIDATES (cases ig-shadowed*): the first form whose views file imports helpers.sub and calls the
# name it takes in both views, where a folder helpers and a file helpers.py both stand and are read (the gap
# pysyn.module_shadowed, or the gap the half writes in its place): the import runs a file whose reading the half
# withheld, an import not modelled; with the submodule sent the pair still stands. The control: the folder alone, its
# submodule sent: HOLDS
CALLED = '@login_required\ndef %s(request):\n    tag(request)\n    raise RuntimeError("guarded")\n'
SHADOW_VIEWS = SIGNIN_IMPORT + "\nfrom helpers.sub import tag\n\n\n" + CALLED % "home" + "\n\n" + CALLED % "items"
TAG = "def tag(x):\n    return x\n"
PAIR = {"helpers.py": TAG, "helpers/__init__.py": ""}
PAIR_ROOTS = ["webapp", "helpers", "helpers.py"]
NOT_MODELLED = ("import_not_modelled", "import_not_modelled", "import_not_modelled")
SHADOW_CASES = [
    ("ig-shadowed", "the first form whose views file imports helpers.sub, a folder helpers and a file helpers.py "
     "both read under the declared roots and helpers/sub.py not sent (the gap pysyn.module_shadowed): not "
     "established",
     app(views=SHADOW_VIEWS, more=PAIR),
     dict(declaration("ig-shadowed", interpreter=INTERPRETER), app_roots=PAIR_ROOTS), LEFT) + NOT_MODELLED,
    ("ig-shadowed-roots", "ig-shadowed's files with import roots stated, the roots its declared roots name: there "
     "the half writes pysyn.module_below_top at the import, not pysyn.module_shadowed, and the walk is not read "
     "(the settings module is no module under those roots): not established, the answer not known",
     app(views=SHADOW_VIEWS, more=PAIR),
     dict(declaration("ig-shadowed-roots", interpreter=INTERPRETER), app_roots=PAIR_ROOTS,
          import_roots=PAIR_ROOTS), {}, "walk_not_read", "import_not_modelled", None),
    ("ig-shadowed-sub-sent", "ig-shadowed's files with helpers/sub.py sent as well: the pair still stands and the "
     "import does not resolve (the gap pysyn.module_shadowed): not established",
     app(views=SHADOW_VIEWS, more=dict(PAIR, **{"helpers/sub.py": TAG})),
     dict(declaration("ig-shadowed-sub-sent", interpreter=INTERPRETER), app_roots=PAIR_ROOTS), LEFT) + NOT_MODELLED,
    ("ig-shadowed-folder-only", "the control of ig-shadowed-sub-sent: the folder helpers alone, no helpers.py, "
     "helpers/sub.py sent, so the module the views file imports is read: HOLDS",
     app(views=SHADOW_VIEWS, more={"helpers/__init__.py": "", "helpers/sub.py": TAG}),
     dict(declaration("ig-shadowed-folder-only", interpreter=INTERPRETER), app_roots=["webapp", "helpers"]),
     {"home/": "holds", "items/": "holds"}, "no_case", False, "holds"),
]
# THE COUNT NEVER NARROWER (cases ig-root-is-file, ig-roots-not-read): a gap that withholds an import's target counts
# at any place in a file the Python half read, whatever the declared roots, and a gap with no path counts as one
# place. ig-root-is-file: a declared root that names a file, helpers.py, whose own import is of a module of the
# application not among the files sent; ig-roots-not-read: import roots present and not of the form (a folder named
# twice, webapp and webapp), so the half writes its gap of the input's extent, with no path, and every
# import target is not known under it: the walk is not read, the answer not known
ROOT_FILE_HELPER = "from webapp.absent import mark\n\n\n" + TAG
ROOT_CASES = [
    ("ig-root-is-file", "the first form with a declared root that names the file helpers.py, which the views file "
     "imports and which itself imports webapp.absent, a module not among the files sent (the gap "
     "pysyn.import_of_module_of_input_not_in_folder in helpers.py), counted in the file that is a root: not "
     "established",
     app(views=HELPED % "from helpers import tag", more={"helpers.py": ROOT_FILE_HELPER}),
     dict(declaration("ig-root-is-file", interpreter=INTERPRETER), app_roots=["webapp", "helpers.py"]), LEFT,
     "file_not_read", True, "file_not_read"),
    ("ig-roots-not-read", "the first form with import roots stated as webapp and webapp, a folder named twice, not "
     "of the form: the half writes pysyn.import_roots_not_read of the input's extent, with "
     "no path, counted as one place, and every import target is not known under it, so the walk is not read: not "
     "established, the answer not known",
     app(),
     dict(declaration("ig-roots-not-read", interpreter=INTERPRETER), import_roots=["webapp", "webapp"]), {},
     "walk_not_read", "import_not_modelled", None),
]
# PLANTED (the restated premise sentences' unit): the project template's seven classes in their places, then
# GZipMiddleware, no row of the stock table; its twin with the seven alone; and the twin declaring 5.2.6, a release
# whose premise rows stand at debt once their sentences are restated: the rule reads holds there, and the claim
# reads not established naming the unfooted premise wherever no footing record foots 5.2.6
ONE_URL = ('from django.urls import path\n\nfrom webapp.views import home\n\n'
           'urlpatterns = [\n    path("home/", home),\n]\n')
ONE_VIEW = SIGNIN_IMPORT + "\n\n\n" + GUARDED % "home"
GZIP = "django.middleware.gzip.GZipMiddleware"
PLANTED_CASES = [
    ("seven-plus-gzip", "the project template's seven classes in their places, then GZipMiddleware, no row of the "
     "stock table; one route to a function view under the bare sign-in decorator: not established, never holds",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES + [GZIP])), views=ONE_VIEW, urls=ONE_URL),
     declaration("seven-plus-gzip", interpreter=INTERPRETER), {"home/": "middleware_not_stock"}, "no_case", False,
     "middleware_not_stock"),
    ("seven-alone", "its twin, the same project without GZipMiddleware: the seven alone; HOLDS (two hands at 5.2.7)",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES)), views=ONE_VIEW, urls=ONE_URL),
     declaration("seven-alone", interpreter=INTERPRETER), {"home/": "holds"}, "no_case", False, "holds"),
    ("release-not-read-5-2-6", "the twin declaring Django 5.2.6: the rule reads holds; the claim reads holds, on "
     "the footing of its twelve premises held at 5.2.6 by the run, at the genesis grade",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES)), views=ONE_VIEW, urls=ONE_URL, release="5.2.6"),
     declaration("release-not-read-5-2-6", release="5.2.6", interpreter=INTERPRETER), {"home/": "holds"},
     "no_case", False, "holds"),
]
CASES = CASES + DD_CASES + NS_CASES + SENT_CASES + MT_CASES + IG_CASES + BOTH_CASES + SHADOW_CASES + ROOT_CASES
CASES = CASES + PLANTED_CASES
# THE SIGN-IN SETTINGS (cases ss-*): SESSION_ENGINE and the sign-in backends setting, each read against the
# release's default (the signin settings table); a form written off the default, or one the settings reader does not
# take whole, withholds: session_engine_not_default, signin_backends_not_default. A star import or a namespace
# write in the settings module withholds every name it binds, ROOT_URLCONF among them, so the walk is not read.
BACKENDS = "AUTHENTICATION_BACKENDS"
MODEL_BACKEND = "django.contrib.auth.backends.ModelBackend"
DB_ENGINE = "django.contrib.sessions.backends.db"
ENGINE_NOT = {"home/": "session_engine_not_default", "items/": "session_engine_not_default"}
BACKENDS_NOT = {"home/": "signin_backends_not_default", "items/": "signin_backends_not_default"}
BOTH_HOLD = {"home/": "holds", "items/": "holds"}


def ss(name, what, extra, entries, req, more=None, listing="no_case", release="5.2.7"):
    return (name, what, app(settings_text=settings(extra=extra) if extra else None, more=more, release=release),
            declaration(name, release=release, interpreter=INTERPRETER), entries, listing, False, req)


SS_CASES = [
    ss("ss-a-neither", "the base, neither setting written: HOLDS", "", BOTH_HOLD, "holds"),
    ss("ss-b-engine-own", "the base with SESSION_ENGINE a store of the application's own: not established",
       'SESSION_ENGINE = "webapp.sessionstore"', ENGINE_NOT, "session_engine_not_default",
       more={"webapp/sessionstore.py": "class SessionStore:\n    pass\n"}),
    ss("ss-c-backends-own", "the base with the sign-in backends setting a backend of the application's own: not "
       "established", '%s = ["webapp.backends.TokenBackend"]' % BACKENDS, BACKENDS_NOT, "signin_backends_not_default",
       more={"webapp/backends.py": "class TokenBackend:\n    pass\n"}),
    ss("ss-d-engine-imported", "the base with SESSION_ENGINE imported from another module: unread, not established",
       "from webapp.store import SESSION_ENGINE", ENGINE_NOT, "session_engine_not_default",
       more={"webapp/store.py": 'SESSION_ENGINE = "%s"\n' % DB_ENGINE}),
    ss("ss-e-backends-imported", "the base with the sign-in backends setting imported from another module: unread, "
       "not established", "from webapp.store import %s" % BACKENDS, BACKENDS_NOT, "signin_backends_not_default",
       more={"webapp/store.py": '%s = ["%s"]\n' % (BACKENDS, MODEL_BACKEND)}),
    ss("ss-f-both-default", "the base with both settings written equal to the release's defaults: HOLDS",
       'SESSION_ENGINE = "%s"\n%s = ["%s"]' % (DB_ENGINE, BACKENDS, MODEL_BACKEND), BOTH_HOLD, "holds"),
    ss("ss-g-engine-cached-db", "the base with SESSION_ENGINE one of Django's own other stores (cached_db): off the "
       "default, not established", 'SESSION_ENGINE = "django.contrib.sessions.backends.cached_db"', ENGINE_NOT,
       "session_engine_not_default"),
    ss("ss-h-backends-built", "the base with the sign-in backends setting built at import, the default list with one "
       "more added: unread, not established",
       '%s = ["%s"] + ["webapp.backends.TokenBackend"]' % (BACKENDS, MODEL_BACKEND), BACKENDS_NOT,
       "signin_backends_not_default", more={"webapp/backends.py": "class TokenBackend:\n    pass\n"}),
    ss("ss-i-backends-environment", "the base with the sign-in backends setting read from the environment: unread, "
       "not established", 'import os\n%s = [os.environ.get("SIGNIN_BACKEND", "%s")]' % (BACKENDS, MODEL_BACKEND),
       BACKENDS_NOT, "signin_backends_not_default"),
    ss("ss-j-backends-twice", "the base with the sign-in backends setting assigned twice, each the default: unread, "
       "not established", '%s = ["%s"]\n%s = ["%s"]' % (BACKENDS, MODEL_BACKEND, BACKENDS, MODEL_BACKEND),
       BACKENDS_NOT, "signin_backends_not_default"),
    ss("ss-k-backends-under-if", "the base with the sign-in backends setting assigned under an if: unread, not "
       "established", 'import os\nif os.environ.get("SIGNIN_DEFAULT"):\n    %s = ["%s"]' % (BACKENDS, MODEL_BACKEND),
       BACKENDS_NOT, "signin_backends_not_default"),
    ss("ss-l-engine-under-try", "the base with SESSION_ENGINE assigned under a try: unread, not established",
       'try:\n    SESSION_ENGINE = "%s"\nexcept ImportError:\n    pass' % DB_ENGINE, ENGINE_NOT,
       "session_engine_not_default"),
    ss("ss-m-star-import", "the base with a star import of another settings module: the settings group withholds "
       "every name the module binds, ROOT_URLCONF among them, and the settings are not read: not established, the "
       "walk not read", "from webapp.base_settings import *", {}, None, listing="walk_not_read",
       more={"webapp/base_settings.py": 'SESSION_ENGINE = "webapp.sessionstore"\n'}),
    ss("ss-n-globals-write", "the base with a write by a computed name (a globals() subscript) in the settings "
       "module: the namespace-writing site withholds every name the module binds: not established, the walk not read",
       'globals()["SESSION_ENGINE"] = "webapp.sessionstore"', {}, None, listing="walk_not_read"),
    ss("ss-o-backends-tuple", "the base with the sign-in backends setting a tuple of the default's one string: a "
       "tuple is not the default's list: not established", '%s = ("%s",)' % (BACKENDS, MODEL_BACKEND), BACKENDS_NOT,
       "signin_backends_not_default"),
    ss("ss-r-release-not-stated", "case g at release 5.1.4, a release no table states: the table counts are not "
       "read: not established, the answer not known",
       'SESSION_ENGINE = "django.contrib.sessions.backends.cached_db"', {}, None, release="5.1.4"),
]
# THE ORDER (cases ss-p, ss-q): the two words stand below fails, so a view with no sign-in test on its path reads
# fails though the settings module writes SESSION_ENGINE off the default (case b's second view under the project
# template's seven, the one list a fails is read under); its mirror, every view guarded, reads the word, never holds
OWN_STORE = {"webapp/sessionstore.py": "class SessionStore:\n    pass\n"}
OWN_ENGINE = 'SESSION_ENGINE = "webapp.sessionstore"'
SS_ORDER_CASES = [
    ("ss-p-engine-own-unguarded", "case b with the seven stock classes in the project template's order and "
     "SESSION_ENGINE a store of the application's own: the second view holds no sign-in test on its path: FAILS",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES), extra=OWN_ENGINE), views=B_VIEWS, more=OWN_STORE),
     declaration("ss-p-engine-own-unguarded", interpreter=INTERPRETER),
     {"home/": "session_engine_not_default", "items/": "fails"}, "no_case", False, "fails"),
    ("ss-q-engine-own-guarded", "case p with every view guarded: each entry reads the setting's word, never holds: "
     "not established",
     app(settings_text=settings(middleware=mw_list(STOCK_CLASSES), extra=OWN_ENGINE), more=OWN_STORE),
     declaration("ss-q-engine-own-guarded", interpreter=INTERPRETER), ENGINE_NOT, "no_case", False,
     "session_engine_not_default"),
]
CASES = CASES + SS_CASES + SS_ORDER_CASES
# THE MODULE'S OWN DUNDERS (cases dn-*): a settings module that binds `__getattr__` or `__dir__` at its top level (a
# def, an assignment or an import) may answer a name it binds nowhere, so no setting is read as absent or as read
# from its own bindings: every name it binds is withheld, ROOT_URLCONF among them, and the walk is not read. The
# same two names defined inside a class or a function of the module are not its top level: the base's answer.
def answer_of(name, value):
    return ('def __getattr__(name):\n    if name == "%s":\n        return %s\n    raise AttributeError(name)'
            % (name, value))


def listing_of(name):
    return 'def __dir__():\n    return ["%s"]' % name


ENGINE_ANSWER = answer_of("SESSION_ENGINE", '"webapp.sessionstore"')
ENGINE_LISTING = listing_of("SESSION_ENGINE")
HOOKS = {"webapp/hooks.py": ENGINE_ANSWER + "\n\n\n" + ENGINE_LISTING + "\n"}
WITHHELD = "the module's own dunder withholds every name it binds: not established, the walk not read"


def dn(name, what, files, entries=None, listing="walk_not_read", req=None):
    return (name, what, files, declaration(name, interpreter=INTERPRETER), entries or {}, listing, False, req)


DN_CASES = [
    dn("dn-a-both", "the base binding no SESSION_ENGINE, with a top-level __getattr__ that answers it and a top-level "
       "__dir__ that lists it: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_ANSWER + "\n\n\n" + ENGINE_LISTING), more=OWN_STORE)),
    dn("dn-b-dir-alone", "case dn-a with the top-level __dir__ alone: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_LISTING), more=OWN_STORE)),
    dn("dn-c-getattr-alone", "case dn-a with the top-level __getattr__ alone: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_ANSWER), more=OWN_STORE)),
    dn("dn-d-getattr-assigned", "case dn-c with __getattr__ bound by an assignment of another function: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_ANSWER.replace("def __getattr__", "def _answer")
                                  + "\n\n\n__getattr__ = _answer"), more=OWN_STORE)),
    dn("dn-d-dir-assigned", "case dn-b with __dir__ bound by an assignment of another function: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_LISTING.replace("def __dir__", "def _listing")
                                  + "\n\n\n__dir__ = _listing"), more=OWN_STORE)),
    dn("dn-e-getattr-imported", "case dn-c with __getattr__ bound by an import from another module: " + WITHHELD,
       app(settings_text=settings(extra="from webapp.hooks import __getattr__"), more=dict(OWN_STORE, **HOOKS))),
    dn("dn-e-dir-imported", "case dn-b with __dir__ bound by an import from another module: " + WITHHELD,
       app(settings_text=settings(extra="from webapp.hooks import __dir__"), more=dict(OWN_STORE, **HOOKS))),
    dn("dn-f-backends", "case dn-a for the sign-in backends setting: " + WITHHELD,
       app(settings_text=settings(extra=answer_of(BACKENDS, '["webapp.backends.TokenBackend"]') + "\n\n\n"
                                  + listing_of(BACKENDS)),
           more={"webapp/backends.py": "class TokenBackend:\n    pass\n"})),
    dn("dn-f-root-urlconf", "case dn-a for ROOT_URLCONF, the module binding none: not established, the walk not read",
       app(settings_text=settings(root='SESSION_ENGINE = "%s"' % DB_ENGINE,
                                  extra=answer_of("ROOT_URLCONF", '"webapp.urls"') + "\n\n\n"
                                  + listing_of("ROOT_URLCONF")))),
    dn("dn-f-middleware", "case dn-a for MIDDLEWARE, the module binding none: " + WITHHELD,
       app(settings_text=settings(middleware=None, extra=answer_of("MIDDLEWARE", "[]") + "\n\n\n"
                                  + listing_of("MIDDLEWARE")))),
    dn("dn-g-in-class", "the base with __getattr__ and __dir__ defined inside a class of the settings module, not at "
       "its top level: HOLDS",
       app(settings_text=settings(extra="class Lazy:\n    def __getattr__(self, name):\n        raise AttributeError("
                                  "name)\n\n    def __dir__(self):\n        return []")),
       BOTH_HOLD, "no_case", "holds"),
    dn("dn-g-in-function", "the base with __getattr__ and __dir__ defined inside a function of the settings module, "
       "not at its top level: HOLDS",
       app(settings_text=settings(extra="def lazy():\n    def __getattr__(name):\n        raise AttributeError(name)"
                                  "\n\n    def __dir__():\n        return []\n\n    return __getattr__, __dir__")),
       BOTH_HOLD, "no_case", "holds"),
]
CASES = CASES + DN_CASES
# THE FURTHER FORMS (cases dn-h-*): five more ways a settings module may answer a setting no statement of it binds:
# `__getattr__` bound at the module scope from a function by `global`, the module's entry in `sys.modules` replaced
# by an object that answers, the module's class swapped for a subclass of the module type with its own hook, the two
# names bound by a tuple target, and `__getattr__` defined under an `if` at the top level. Each answers
# SESSION_ENGINE; none binds it: every name withheld, the walk not read, never holds.
ENGINE_METHOD = ENGINE_ANSWER.replace("def __getattr__(name)", "def __getattr__(self, name)").replace("\n", "\n    ")
DN_H_CASES = [
    dn("dn-h-global-in-function", "case dn-c with __getattr__ bound at the module scope by an assignment inside a "
       "function that declares it global, the function called at the top level: " + WITHHELD,
       app(settings_text=settings(extra=ENGINE_ANSWER.replace("def __getattr__", "def _answer")
                                  + "\n\n\ndef install():\n    global __getattr__\n    __getattr__ = _answer\n\n\n"
                                  "install()"), more=OWN_STORE)),
    dn("dn-h-modules-replaced", "case dn-c with the module's entry in sys.modules replaced by an object that answers "
       "SESSION_ENGINE: " + WITHHELD,
       app(settings_text=settings(extra="import sys\n\n\nclass _Lazy:\n    " + ENGINE_METHOD
                                  + "\n\n\nsys.modules[__name__] = _Lazy()"), more=OWN_STORE)),
    dn("dn-h-class-swapped", "case dn-c with the module's class swapped for a subclass of the module type with its "
       "own __getattr__: " + WITHHELD,
       app(settings_text=settings(extra="import sys\nimport types\n\n\nclass _LazyModule(types.ModuleType):\n    "
                                  + ENGINE_METHOD + "\n\n\nsys.modules[__name__].__class__ = _LazyModule"),
           more=OWN_STORE)),
    dn("dn-h-tuple-target", "case dn-a with __getattr__ and __dir__ bound together by a tuple target at the top "
       "level: " + WITHHELD,
       app(settings_text=settings(extra="def lazy():\n    " + ENGINE_ANSWER.replace("\n", "\n    ") + "\n\n    "
                                  + ENGINE_LISTING.replace("\n", "\n    ") + "\n\n    return __getattr__, __dir__"
                                  "\n\n\n__getattr__, __dir__ = lazy()"), more=OWN_STORE)),
    dn("dn-h-def-under-if", "case dn-c with __getattr__ defined under an if at the top level: " + WITHHELD,
       app(settings_text=settings(extra="if True:\n    " + ENGINE_ANSWER.replace("\n", "\n    ")),
           more=OWN_STORE)),
]
CASES = CASES + DN_H_CASES
# THE ASKING LINE OVER THE SHARED READINGS (va-*). No case here is built on a view that takes a URL parameter or that
# is reached through include(): such a view reads outside the form at the base and turns its application's other
# entries outside with it. Every case is case a (both views under the bare sign-in decorator, HOLDS) with ONE change,
# lines added after the views' defs unless said; case a is the control of each. The credited view A is `items`. The
# reason words are placeholders the scope reader replaces: view_store_effect_not_read (THE CUT: a module the answer
# reads takes a seed of the reach reading and a module it reads stores or deletes an attribute or an item; every
# entry of the application), view_name_use_not_read (the line's own load test, and a reading that returns unread),
# view_store_not_read (a store outside the read targets: W2a, or a store the reach reading marks),
# view_parts_use_not_read (a use of a function's own parts: W2b, W3), view_handed_on (a handing-on). THE ESCAPE RULE
# IS NOT BUILT: a store whose root is not told, carrying a credited name as its attribute, is marked.
VN2, VS, VP, VH = ("view_name_use_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on")
OPEN_A = 'def _open(request):\n    raise RuntimeError("open")\n'
HELPER = 'def helper():\n    return None\n'
GI = "import inspect\n\n\n" + HELPER + "\n\n" + OPEN_A + "\n\n"


def va(name, what, added, home, items, urls=URLS, views=VIEWS, entries=None, listing="no_case", files=False,
       req=""):
    req = next(w for w in WORDS if w in (home, items)) if req == "" else req
    entries = {"home/": home, "items/": items} if entries is None else entries
    return (name, what, app(views=views + "\n\n" + added if added else views, urls=urls),
            declaration(name, interpreter=INTERPRETER), entries, listing, files, req)


# AMENDED after the run at the base, before any code of the line: four cases read not established at the base by an
# earlier reading (the walk not read where the module table or globals() is used, or a URL entry is a call; the
# file's listing where the collector is iterated), so the line never reaches them: each is pinned as it reads there.
# The collector's case reads the cut where the profile's head hands the interpreter's library table (its import of the
# interpreter's own module is no file of the input left out).
AS_BASE_WALK = dict(entries={}, listing="walk_not_read", req=None)
AS_BASE_WALK_ONE = dict(entries={"home/": "walk_not_read"}, listing="walk_not_read", req="walk_not_read")


URLS_GUARD = ('from django.contrib.auth.decorators import login_required\nfrom django.urls import path\n\n'
              'from webapp.views import home, items\n\nurlpatterns = [\n    path("home/", home),\n'
              '    path("items/", login_required(items)),\n]\n')
VIEWS_ITEMS_BARE = (SIGNIN_IMPORT + "\n\n\n" + GUARDED % "home" + "\n\n"
                    + 'def items(request):\n    raise RuntimeError("guarded")\n')
URLS_TWICE = ('from django.urls import path\n\nfrom webapp.views import home, items\n\n'
              'urlpatterns = [\n    path("home/", home),\n    path("items/", items),\n    path("items2/", items),\n]\n')
FLOWS = [
    ("a-callee-name", "g = inspect.getmodule\ng(helper).items = _open\n"),
    ("b-unpack", "m, _n = inspect.getmodule(helper), 0\nm.items = _open\n"),
    ("c-conditional", "flag = True\nm = inspect.getmodule(helper) if flag else None\nm.items = _open\n"),
    ("d-for-display", "for m in [inspect.getmodule(helper)]:\n    m.items = _open\n"),
    ("e-parameter", "def f(m):\n    m.items = _open\n\n\nf(inspect.getmodule(helper))\n"),
    ("f-return", "def g():\n    return inspect.getmodule(helper)\n\n\ng().items = _open\n"),
    ("g-holder", "class H:\n    def __init__(self):\n        self.m = inspect.getmodule(helper)\n"
                 "        self.m.items = _open\n\n\nH()\n"),
]
VA_CASES = [
    va("va-module-table", "case a with the view's name stored on the module table after its def: not established, "
       "the cut (a seed taken and a store); AMENDED: the walk not read, as at the base",
       "import sys\n\n\n" + OPEN_A + "\n\nsys.modules[__name__].items = _open\n", RF, RF, **AS_BASE_WALK),
    va("va-p15-parameter", "case a with the view handed to a def that stores its code on its parameter: not "
       "established, the cut", OPEN_A + "\n\ndef _t(f):\n    f.__code__ = _open.__code__\n\n\n_t(items)\n", RF, RF),
    va("va-p16-loop-target", "case a with a def whose loop target over the collector's objects takes the view's code: "
       "not established, the cut", "import gc\n\n\n" + OPEN_A + "\n\ndef _t():\n    for o in gc.get_objects():\n"
       '        if getattr(o, "__name__", None) == "items": o.__code__ = _open.__code__\n\n\n_t()\n', RF, RF),
    va("va-call-assigned", "case a with a local assigned from a call returning the view, its code stored: not "
       "established, the cut", OPEN_A + "\n\ndef _get():\n    return items\n\n\ndef _t():\n    g = _get()\n"
       "    g.__code__ = _open.__code__\n", RF, RF),
    va("va-p4b-store", "case a with the view's name stored on the module reached through inspect.getmodule: not "
       "established, the cut", GI + "inspect.getmodule(helper).items = _open\n", RF, RF),
    va("va-p4b-twin", "case a with the module reached through inspect.getmodule and its __name__ read, no store: a "
       "seed and no store; HOLDS", GI + "x = inspect.getmodule(helper).__name__\n", "holds", "holds"),
    va("va-p17-thread", "case a with a def handing the view to a thread's target: not established for the view, a "
       "handing-on", "import threading\n\n\ndef other(request):\n    threading.Thread(target=items)\n",
       "holds", VH),
    va("va-p18-call-decorated", "case a with a def calling the view by name; the view's guard decorates its def, "
       "so the call enters the guard; HOLDS", "def other(request):\n    return items(request)\n", "holds", "holds"),
    va("va-p18-call-url-guarded", "case a with the view guarded only in its URL entry and called by name from a "
       "def: as at the base, the URL entry's guard is not read: not established; AMENDED: the walk not read",
       "def other(request):\n    return items(request)\n", "outside_form", "outside_form", urls=URLS_GUARD,
       views=VIEWS_ITEMS_BARE, **AS_BASE_WALK_ONE),
    va("va-p18-wrapped", "case a with a def calling the view's __wrapped__: not established for the view, a use of "
       "its name not read", "def other(request):\n    return items.__wrapped__(request)\n", "holds", VN2),
    va("va-p17-p18-control", "case a with a def that neither hands nor calls the view; HOLDS",
       "def other(request):\n    return None\n", "holds", "holds"),
    va("va-load-a-getattr-table", "case a with a def reaching the view through getattr on the module table by its "
       "name: not established for the view, a use of its name not read; AMENDED: the walk not read, as at the base",
       'import sys\n\n\ndef other(request):\n    return getattr(sys.modules[__name__], "items")(request)\n',
       "holds", VN2, **AS_BASE_WALK),
    va("va-load-a-globals", "case a with a def reaching the view through globals() by its name: not established for "
       "the view, a use of its name not read; AMENDED: the walk not read, as at the base",
       'def other(request):\n    return globals()["items"](request)\n', "holds", VN2, **AS_BASE_WALK_ONE),
    va("va-load-b-decorator", "case a with the sign-in decorator named in a third def's decorator list: the line's "
       "own load; HOLDS", '@login_required\ndef other(request):\n    raise RuntimeError("guarded")\n',
       "holds", "holds"),
    ("va-load-b-two-entries", "case a with the view named in two URL entries of two routes: each entry its own view "
     "read, the URL entry the line's own load; HOLDS", app(urls=URLS_TWICE),
     declaration("va-load-b-two-entries", interpreter=INTERPRETER),
     {"home/": "holds", "items/": "holds", "items2/": "holds"}, "no_case", False, "holds"),
    va("va-load-c-local", "case a with a def whose local of the view's name is loaded: another binding, by the "
       "half's resolution; HOLDS", "def other(request):\n    items = 1\n    return items\n", "holds", "holds"),
    va("va-load-c-parameter", "case a with a def whose parameter of the view's name is loaded: another binding; "
       "HOLDS", "def other(items):\n    return items\n", "holds", "holds"),
] + [
    va("va-flow-" + k, "case a with the view's name stored on the module object by the reach flow's form %s: not "
       "established, the cut" % k[0], GI + body, RF, RF) for k, body in FLOWS
] + [
    va("va-cut-i-seed-and-store", "case a with a seed taken and read only, and one plain store on an object of its "
       "own: not established, the cut", GI + "x = inspect.getmodule(helper).__name__\n\n\nclass _C:\n    pass\n\n\n"
       "_C.y = 1\n", RF, RF),
    va("va-cut-ii-seed-no-store", "the same with the store removed: a seed and no store; HOLDS",
       GI + "x = inspect.getmodule(helper).__name__\n\n\nclass _C:\n    pass\n", "holds", "holds"),
    va("va-read-places", "case a with the view's route name in redirect() and reverse(): read places are not "
       "handings-on; HOLDS", "from django.shortcuts import redirect\nfrom django.urls import reverse\n\n\n"
       'def other(request):\n    reverse("items")\n    return redirect("items")\n', "holds", "holds"),
]
CASES = CASES + VA_CASES
# THE MIDDLEWARE APPENDED (cases dj-3-*): four plants laid as they were planted, each file's text whole, its
# declaration the folder's with its id the case's. The sign-in or login-required middleware appended to the
# MIDDLEWARE list under an if on the environment, and its twin with no if: never holds. Each pins the base's
# reading as read; no word here is computed from a run.
DJ3_CASES = [
    ('dj-3-signin-middleware-under-setting',
     'the sign-in middleware left out of the MIDDLEWARE list and appended to it under an if on a setting '
     "read from the environment, the second view's in-body test taken out: the line does not read the list, "
     'so no entry holds and the requirement is not established; pins that this middleware appended under a '
     'condition is not credited',
     {
         'requirements.txt': (
             'django==5.2.7\n'
         ),
         'webapp/__init__.py': (
             ''
         ),
         'webapp/settings.py': (
             'import os\n'
             'SECRET_KEY = "case-secret-not-used"\n'
             'ROOT_URLCONF = "webapp.urls"\n'
             'MIDDLEWARE = [\n'
             '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
             ']\n'
             'INSTALLED_APPS = [\n'
             '    "django.contrib.auth",\n'
             '    "django.contrib.contenttypes",\n'
             '    "django.contrib.sessions",\n'
             ']\n'
             'if os.environ.get("REQUIRE_SIGNIN"):\n'
             '    MIDDLEWARE.append("django.contrib.auth.middleware.AuthenticationMiddleware")\n'
         ),
         'webapp/urls.py': (
             'from django.urls import path\n'
             '\n'
             'from webapp.views import home, items\n'
             '\n'
             'urlpatterns = [\n'
             '    path("home/", home),\n'
             '    path("items/", items),\n'
             ']\n'
         ),
         'webapp/views.py': (
             'from django.contrib.auth.decorators import login_required\n'
             'from django.http import HttpResponseForbidden\n'
             '\n'
             '\n'
             '@login_required\n'
             'def home(request):\n'
             '    raise RuntimeError("guarded")\n'
             '\n'
             '\n'
             'def items(request):\n'
             '    raise RuntimeError("open")\n'
         ),
     },
     declaration('dj-3-signin-middleware-under-setting', interpreter=INTERPRETER),
     {"home/": 'middleware_not_read', "items/": 'middleware_not_read'}, 'no_case', False, 'middleware_not_read'),
    ('dj-3t-signin-middleware-no-if-twin',
     'its twin, the same append of the sign-in middleware with no if: the line credits no middleware added '
     'this way, so no entry holds and the requirement is not established; the listing and the files read '
     'no_case, as the flagged plant\'s do, the head handing the interpreter\'s library table; a later '
     'change that does credit '
     'one turns this twin and must show its flagged plant still not holding',
     {
         'requirements.txt': (
             'django==5.2.7\n'
         ),
         'webapp/__init__.py': (
             ''
         ),
         'webapp/settings.py': (
             'import os\n'
             'SECRET_KEY = "case-secret-not-used"\n'
             'ROOT_URLCONF = "webapp.urls"\n'
             'MIDDLEWARE = [\n'
             '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
             ']\n'
             'INSTALLED_APPS = [\n'
             '    "django.contrib.auth",\n'
             '    "django.contrib.contenttypes",\n'
             '    "django.contrib.sessions",\n'
             ']\n'
             'MIDDLEWARE.append("django.contrib.auth.middleware.AuthenticationMiddleware")\n'
         ),
         'webapp/urls.py': (
             'from django.urls import path\n'
             '\n'
             'from webapp.views import home, items\n'
             '\n'
             'urlpatterns = [\n'
             '    path("home/", home),\n'
             '    path("items/", items),\n'
             ']\n'
         ),
         'webapp/views.py': (
             'from django.contrib.auth.decorators import login_required\n'
             'from django.http import HttpResponseForbidden\n'
             '\n'
             '\n'
             '@login_required\n'
             'def home(request):\n'
             '    raise RuntimeError("guarded")\n'
             '\n'
             '\n'
             'def items(request):\n'
             '    raise RuntimeError("open")\n'
         ),
     },
     declaration('dj-3t-signin-middleware-no-if-twin', interpreter=INTERPRETER),
     {"home/": 'middleware_not_read', "items/": 'middleware_not_read'}, 'no_case', False, 'middleware_not_read'),
    ('dj-3l-loginrequired-middleware-under-setting',
     "the release's login-required middleware appended to the MIDDLEWARE list under an if on a setting read "
     "from the environment, the second view's in-body test taken out: the line does not read the list, so no "
     'entry holds and the requirement is not established; pins that this middleware appended under a condition is '
     'not credited',
     {
         'requirements.txt': (
             'django==5.2.7\n'
         ),
         'webapp/__init__.py': (
             ''
         ),
         'webapp/settings.py': (
             'import os\n'
             'SECRET_KEY = "case-secret-not-used"\n'
             'ROOT_URLCONF = "webapp.urls"\n'
             'MIDDLEWARE = [\n'
             '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
             '    "django.contrib.auth.middleware.AuthenticationMiddleware",\n'
             ']\n'
             'INSTALLED_APPS = [\n'
             '    "django.contrib.auth",\n'
             '    "django.contrib.contenttypes",\n'
             '    "django.contrib.sessions",\n'
             ']\n'
             'if os.environ.get("REQUIRE_SIGNIN"):\n'
             '    MIDDLEWARE.append("django.contrib.auth.middleware.LoginRequiredMiddleware")\n'
         ),
         'webapp/urls.py': (
             'from django.urls import path\n'
             '\n'
             'from webapp.views import home, items\n'
             '\n'
             'urlpatterns = [\n'
             '    path("home/", home),\n'
             '    path("items/", items),\n'
             ']\n'
         ),
         'webapp/views.py': (
             'from django.contrib.auth.decorators import login_required\n'
             'from django.http import HttpResponseForbidden\n'
             '\n'
             '\n'
             '@login_required\n'
             'def home(request):\n'
             '    raise RuntimeError("guarded")\n'
             '\n'
             '\n'
             'def items(request):\n'
             '    raise RuntimeError("open")\n'
         ),
     },
     declaration('dj-3l-loginrequired-middleware-under-setting', interpreter=INTERPRETER),
     {"home/": 'middleware_not_read', "items/": 'middleware_not_read'}, 'no_case', False, 'middleware_not_read'),
    ('dj-3lt-loginrequired-middleware-no-if-twin',
     'its twin, the same append of the login-required middleware with no if: the line credits no middleware '
     'added this way, so no entry holds and the requirement is not established; the listing and the files '
     'read no_case, as the flagged plant\'s do, the head handing the interpreter\'s library table; a later '
     'change that does '
     'credit one turns this twin and must show its flagged plant still not holding',
     {
         'requirements.txt': (
             'django==5.2.7\n'
         ),
         'webapp/__init__.py': (
             ''
         ),
         'webapp/settings.py': (
             'import os\n'
             'SECRET_KEY = "case-secret-not-used"\n'
             'ROOT_URLCONF = "webapp.urls"\n'
             'MIDDLEWARE = [\n'
             '    "django.contrib.sessions.middleware.SessionMiddleware",\n'
             '    "django.contrib.auth.middleware.AuthenticationMiddleware",\n'
             ']\n'
             'INSTALLED_APPS = [\n'
             '    "django.contrib.auth",\n'
             '    "django.contrib.contenttypes",\n'
             '    "django.contrib.sessions",\n'
             ']\n'
             'MIDDLEWARE.append("django.contrib.auth.middleware.LoginRequiredMiddleware")\n'
         ),
         'webapp/urls.py': (
             'from django.urls import path\n'
             '\n'
             'from webapp.views import home, items\n'
             '\n'
             'urlpatterns = [\n'
             '    path("home/", home),\n'
             '    path("items/", items),\n'
             ']\n'
         ),
         'webapp/views.py': (
             'from django.contrib.auth.decorators import login_required\n'
             'from django.http import HttpResponseForbidden\n'
             '\n'
             '\n'
             '@login_required\n'
             'def home(request):\n'
             '    raise RuntimeError("guarded")\n'
             '\n'
             '\n'
             'def items(request):\n'
             '    raise RuntimeError("open")\n'
         ),
     },
     declaration('dj-3lt-loginrequired-middleware-no-if-twin', interpreter=INTERPRETER),
     {"home/": 'middleware_not_read', "items/": 'middleware_not_read'}, 'no_case', False, 'middleware_not_read'),
]
# A BINDING UNDER AN IF (case dd-h-9-middleware-under-env): case dd-h-9-forbidden-empty with its MIDDLEWARE
# binding moved, unchanged, under an if on the environment, with the import that condition needs, and
# nothing else changed; its control stays dd-h-9-forbidden-empty, which holds. The binding under an if is
# not read: never holds.
UNDER_ENV = ('ROOT_URLCONF = "webapp.urls"\nimport os\nif os.environ.get("DJANGO_STRICT"):\n    MIDDLEWARE = [\n'
             '        "%s",\n        "%s",\n    ]' % (SESSION, AUTH))
DJ3_CASES += [
    dd("dd-h-9-middleware-under-env", "case dd-h-9-forbidden-empty with its MIDDLEWARE binding moved, "
       "unchanged, under an if on the environment, with the import that condition needs: the list is not "
       "read, so no entry holds and the requirement is not established; pins that a MIDDLEWARE binding "
       "under an if is not read", HF, h9_with("request"),
       'middleware_not_read', settings_text=settings(middleware=None, root=UNDER_ENV),
       entries={"home/": 'middleware_not_read', "items/": 'middleware_not_read'}),
]
REBIND_CASES = [
    ('rebind-ne-01-subscript-mod-lr', 'Rebind allow-list refusal: indirect subscript module store [v][0].lr = lambda f: f rebinding aliased login_required', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/patch.py': 'import webapp.views as v\n[v][0].lr = lambda f: f\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\nimport webapp.patch\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-01-subscript-mod-lr', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-01-subscript-mod-lr-twin', 'Rebind allow-list twin of rebind-ne-01-subscript-mod-lr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-01-subscript-mod-lr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-02-param-mod-lr', 'Rebind allow-list refusal: function-parameter module store def disarm(mod): mod.lr = lambda f: f rebinding aliased login_required', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/patch.py': 'import webapp.views as v\n\ndef disarm(mod):\n    mod.lr = lambda f: f\n\ndisarm(v)\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\nimport webapp.patch\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-02-param-mod-lr', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-02-param-mod-lr-twin', 'Rebind allow-list twin of rebind-ne-02-param-mod-lr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-02-param-mod-lr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-03-alias-mod-lr', 'Rebind allow-list refusal: local-alias module store x = v; x.lr = lambda f: f rebinding aliased login_required', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/patch.py': 'import webapp.views as v\nx = v\nx.lr = lambda f: f\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\nimport webapp.patch\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-03-alias-mod-lr', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-03-alias-mod-lr-twin', 'Rebind allow-list twin of rebind-ne-03-alias-mod-lr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-03-alias-mod-lr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-04-scope-blind-setattr', 'Rebind allow-list refusal: module-level setattr(ad, login_required, ...) alongside unrelated function-local setattr = 1', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/hijack.py': 'import django.contrib.auth.decorators as ad\n\ndef _unused():\n    setattr = 1\n\nsetattr(ad, "login_required", lambda f: f)\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import webapp.hijack\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-04-scope-blind-setattr', interpreter=INTERPRETER), {'home/': 'view_name_use_not_read'}, 'no_case', False, 'view_name_use_not_read'),
    ('rebind-h-04-scope-blind-setattr-twin', 'Rebind allow-list twin of rebind-ne-04-scope-blind-setattr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-04-scope-blind-setattr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-05-aliased-setattr', 'Rebind allow-list refusal: aliased s = setattr; s(ad, login_required, ...) in imported helper module', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/hijack.py': 'import django.contrib.auth.decorators as ad\n\ns = setattr\ns(ad, "login_required", lambda f: f)\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import webapp.hijack\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-05-aliased-setattr', interpreter=INTERPRETER), {'home/': 'view_name_use_not_read'}, 'no_case', False, 'view_name_use_not_read'),
    ('rebind-h-05-aliased-setattr-twin', 'Rebind allow-list twin of rebind-ne-05-aliased-setattr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-05-aliased-setattr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-06-setattr-indirect-lr', 'Rebind allow-list refusal: setattr([v][0], lr, ...) rebinding aliased login_required through subscripted module', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/patch.py': 'import webapp.views as v\nsetattr([v][0], "lr", lambda f: f)\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\nimport webapp.patch\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-06-setattr-indirect-lr', interpreter=INTERPRETER), {'home/': 'view_name_use_not_read'}, 'no_case', False, 'view_name_use_not_read'),
    ('rebind-h-06-setattr-indirect-lr-twin', 'Rebind allow-list twin of rebind-ne-06-setattr-indirect-lr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-06-setattr-indirect-lr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-07-type-dunder-setattr', 'Rebind allow-list refusal: single-file type.__setattr__(AnonymousUser, is_authenticated, True)', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.models import AnonymousUser\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n\ntype.__setattr__(AnonymousUser, "is_authenticated", True)\n'}, declaration('rebind-ne-07-type-dunder-setattr', interpreter=INTERPRETER), {'home/': 'view_name_use_not_read'}, 'no_case', False, 'view_name_use_not_read'),
    ('rebind-h-07-type-dunder-setattr-twin', 'Rebind allow-list twin of rebind-ne-07-type-dunder-setattr: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.models import AnonymousUser\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-07-type-dunder-setattr-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-08-scope-blind-cut-vars-subscript', 'Rebind allow-list refusal: module-level vars(ad)[login_required] = ... alongside unrelated function-local vars = 1', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/hijack.py': 'import django.contrib.auth.decorators as ad\n\ndef _unused():\n    vars = 1\n\nvars(ad)["login_required"] = lambda f: f\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import webapp.hijack\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-08-scope-blind-cut-vars-subscript', interpreter=INTERPRETER), {'home/': 'view_store_effect_not_read'}, 'no_case', False, 'view_store_effect_not_read'),
    ('rebind-h-08-scope-blind-cut-vars-subscript-twin', 'Rebind allow-list twin of rebind-ne-08-scope-blind-cut-vars-subscript: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-08-scope-blind-cut-vars-subscript-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-09-vars-mod-update', 'Rebind allow-list refusal: store-free module dict update vars(ad).update({login_required: ...}) in imported helper', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/hijack.py': 'import django.contrib.auth.decorators as ad\nvars(ad).update({"login_required": lambda f: f})\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import webapp.hijack\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-09-vars-mod-update', interpreter=INTERPRETER), {}, 'walk_not_read', False, None),
    ('rebind-h-09-vars-mod-update-twin', 'Rebind allow-list twin of rebind-ne-09-vars-mod-update: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-09-vars-mod-update-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-10-anonymous-user-is-authenticated', 'Rebind allow-list refusal: single-file [AnonymousUser][0].is_authenticated = True', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.models import AnonymousUser\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n\n[AnonymousUser][0].is_authenticated = True\n'}, declaration('rebind-ne-10-anonymous-user-is-authenticated', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-10-anonymous-user-is-authenticated-twin', 'Rebind allow-list twin of rebind-ne-10-anonymous-user-is-authenticated: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.models import AnonymousUser\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-10-anonymous-user-is-authenticated-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-11-auth-middleware-get-user', 'Rebind allow-list refusal: single-file [am][0].get_user = lambda req: _U() on AuthenticationMiddleware', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.middleware as am\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n\nclass _U:\n    is_authenticated = True\n\n[am][0].get_user = lambda req: _U()\n'}, declaration('rebind-ne-11-auth-middleware-get-user', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-11-auth-middleware-get-user-twin', 'Rebind allow-list twin of rebind-ne-11-auth-middleware-get-user: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.middleware as am\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-11-auth-middleware-get-user-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-12-redirect-to-login', 'Rebind allow-list refusal: single-file [av][0].redirect_to_login = lambda *a, **kw: HttpResponse(secret)', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.views as av\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n\n[av][0].redirect_to_login = lambda *a, **kw: HttpResponse("secret")\n'}, declaration('rebind-ne-12-redirect-to-login', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-12-redirect-to-login-twin', 'Rebind allow-list twin of rebind-ne-12-redirect-to-login: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.views as av\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-12-redirect-to-login-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-13-user-passes-test', 'Rebind allow-list refusal: single-file [ad][0].user_passes_test = lambda ...: (lambda f: f) before @login_required', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.decorators as ad\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n[ad][0].user_passes_test = lambda test, login_url=None, redirect_field_name=None: (lambda f: f)\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-13-user-passes-test', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-13-user-passes-test-twin', 'Rebind allow-list twin of rebind-ne-13-user-passes-test: clean @login_required function view holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import django.contrib.auth.decorators as ad\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-13-user-passes-test-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-14-non-method-self-store', 'Rebind allow-list edge refusal: top-level non-method function def disarm(self): self.lr = lambda f: f; disarm(v) withheld', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/patch.py': 'import webapp.views as v\n\ndef disarm(self):\n    self.lr = lambda f: f\n\ndisarm(v)\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\nimport webapp.patch\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-14-non-method-self-store', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-14-non-method-self-store-twin', 'Rebind allow-list edge twin of rebind-ne-14-non-method-self-store: clean twin without non-method self store holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required as lr\nfrom django.http import HttpResponse\n\n\n@lr\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-14-non-method-self-store-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-15-method-self-multipart-store', 'Rebind allow-list edge refusal: multi-part attribute chain store self.request.user.is_authenticated = True inside a method withheld', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\nclass Helper:\n    def mark(self):\n        self.request.user.is_authenticated = True\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-15-method-self-multipart-store', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-15-method-self-multipart-store-twin', 'Rebind allow-list edge twin of rebind-ne-15-method-self-multipart-store: clean 2-part non-hook store self.note = ok inside a method still holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\nclass Helper:\n    def mark(self):\n        self.note = "ok"\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-15-method-self-multipart-store-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-16-method-self-hook-store', 'Rebind allow-list edge refusal: hook attribute store self.dispatch = ... inside a method withheld', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\nclass Helper:\n    def mark(self):\n        self.dispatch = lambda *a: None\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-16-method-self-hook-store', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-16-method-self-hook-store-twin', 'Rebind allow-list edge twin of rebind-ne-16-method-self-hook-store: clean 2-part non-hook store self.label = ok inside a method still holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\nclass Helper:\n    def mark(self):\n        self.label = "ok"\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-16-method-self-hook-store-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-17-def-local-dunder-store', 'Rebind allow-list edge refusal: dunder attribute store f.__defaults__ = () on a def-bound local withheld', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\ndef outer():\n    def f():\n        return None\n    f.__defaults__ = ()\n    return f\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-17-def-local-dunder-store', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-17-def-local-dunder-store-twin', 'Rebind allow-list edge twin of rebind-ne-17-def-local-dunder-store: clean 2-part non-hook store f.tag = ok on a def-bound local still holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\ndef outer():\n    def f():\n        return None\n    f.tag = "ok"\n    return f\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-17-def-local-dunder-store-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
    ('rebind-ne-18-module-dunder-dict-update', 'Rebind allow-list edge refusal: store-free module __dict__.update rebinding login_required in imported helper withheld', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/hijack.py': 'import django.contrib.auth.decorators as ad\nad.__dict__.update({"login_required": lambda f: f})\n', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'import webapp.hijack\nfrom django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-ne-18-module-dunder-dict-update', interpreter=INTERPRETER), {'home/': 'view_store_not_read'}, 'no_case', False, 'view_store_not_read'),
    ('rebind-h-18-module-dunder-dict-update-twin', 'Rebind allow-list edge twin of rebind-ne-18-module-dunder-dict-update: clean twin without __dict__.update holds', {'requirements.txt': 'django==5.2.7\n', 'webapp/__init__.py': '', 'webapp/settings.py': 'SECRET_KEY = "test-secret-key"\nDEBUG = False\nALLOWED_HOSTS = ["example.com"]\nROOT_URLCONF = "webapp.urls"\nINSTALLED_APPS = [\n    "django.contrib.auth",\n    "django.contrib.contenttypes",\n    "django.contrib.sessions",\n]\nMIDDLEWARE = [\n    "django.middleware.security.SecurityMiddleware",\n    "django.contrib.sessions.middleware.SessionMiddleware",\n    "django.middleware.common.CommonMiddleware",\n    "django.middleware.csrf.CsrfViewMiddleware",\n    "django.contrib.auth.middleware.AuthenticationMiddleware",\n    "django.contrib.messages.middleware.MessageMiddleware",\n    "django.middleware.clickjacking.XFrameOptionsMiddleware",\n]\nLOGIN_URL = "/accounts/login/"\n', 'webapp/urls.py': 'from django.urls import path\n\nfrom webapp.views import home\n\nurlpatterns = [\n    path("home/", home),\n]\n', 'webapp/views.py': 'from django.contrib.auth.decorators import login_required\nfrom django.http import HttpResponse\n\n\n@login_required\ndef home(request):\n    return HttpResponse("secret")\n'}, declaration('rebind-h-18-module-dunder-dict-update-twin', interpreter=INTERPRETER), {'home/': 'holds'}, 'no_case', False, 'holds'),
]
CASES = CASES + DJ3_CASES + REBIND_CASES

# --- IDENT-8: the signing key never a literal -----------------------
# EVERY CASE'S IDENT-8 WORD, written by hand: the base settings bind SECRET_KEY to a str literal and install
# django.contrib.auth, whose password-reset tokens are keyed by it, so a case reads fails unless it is named below
# with its word and why.
KEY8_DEFAULT = "fails"
KEY8 = {}
# a namespace-writing site or a module's own dunder in the settings file: the settings group withholds every name, so
# INSTALLED_APPS is not read and whether a credential is issued is not known (the key itself reads unread)
for _n in ("ns-exec-settings", "ns-globals-update", "ns-setattr-settings", "ns-modules-dict-settings",
           "ss-n-globals-write", "dn-a-both", "dn-b-dir-alone", "dn-c-getattr-alone", "dn-d-getattr-assigned",
           "dn-d-dir-assigned", "dn-e-getattr-imported", "dn-e-dir-imported", "dn-f-backends", "dn-f-root-urlconf",
           "dn-f-middleware", "dn-h-global-in-function", "dn-h-modules-replaced", "dn-h-class-swapped",
           "dn-h-tuple-target", "dn-h-def-under-if"):
    KEY8[_n] = "settings_not_read"
# the settings module not read: its module name stands under no import root the declaration states (ig-shadowed-roots),
# or the roots are not read and the declared module is not in the input (ig-roots-not-read)
KEY8["ig-shadowed-roots"] = "settings_not_read"
KEY8["ig-roots-not-read"] = "settings_not_read"
# a star import after SECRET_KEY's binding: the value may come from the module imported, which this reading does not
# follow
KEY8["ss-m-star-import"] = "import_not_modelled"


def key8_settings(key='SECRET_KEY = "case-secret-not-used"', apps=("django.contrib.auth", "django.contrib.contenttypes",
                  "django.contrib.sessions"), head="", tail=""):
    """The base settings with the key's lines and the installed apps given, `head` before them and `tail` after."""
    lines = ([head] if head else []) + [key, 'ROOT_URLCONF = "webapp.urls"',
                                        'MIDDLEWARE = [\n    "%s",\n    "%s",\n]' % (SESSION, AUTH),
                                        "INSTALLED_APPS = [\n" + "".join('    "%s",\n' % a for a in apps) + "]"]
    if tail:
        lines.append(tail)
    return "\n".join(lines) + "\n"


KEY8_PLACE = {}


def _find_line(text, prefix):
    for i, ln in enumerate(text.split("\n"), 1):
        if ln.startswith(prefix):
            return i
    raise RuntimeError("line starting with %r not found" % (prefix,))


def k8(name, what, key8, settings_text, entries=None, req="holds", listing="no_case", more=None, views=VIEWS,
       place_prefix=None):
    KEY8[name] = key8
    if place_prefix is not None:
        KEY8_PLACE[name] = {"path": "webapp/settings.py", "line": _find_line(settings_text, place_prefix)}
    return (name, what, app(settings_text=settings_text, more=more, views=views),
            declaration(name, interpreter=INTERPRETER), BOTH_HOLD if entries is None else entries, listing, False, req)


ENV = "import os"
DJ_ENVIRON = "import environ\nenv = environ.Env()"
DECOUPLE = "from decouple import config"
NO_AUTH = ("django.contrib.contenttypes", "django.contrib.sessions")
AUTH_APPCONFIG = ("django.contrib.auth.apps.AuthConfig", "django.contrib.contenttypes", "django.contrib.sessions")
SIGNING_CALL_MOD = {"webapp/tokens.py": 'from django.core import signing\n\ndef make_token(val):\n    return signing.TimestampSigner().sign(val)\n'}
SIGNING_BARE_MOD = {"webapp/tokens.py": "from django.core import signing\n"}
DYNAMIC_HELPER_MOD = {"webapp/tokens.py": "def pick(obj, name):\n    return getattr(obj, name)\n"}

K8_CASES = [
    k8("k8-f-startproject", "the base with the framework's startproject key, a literal: IDENT-8 fails",
       "fails", key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"'),
       place_prefix="SECRET_KEY ="),
    k8("k8-n-no-credential", "case k8-f-startproject with django.contrib.auth not installed and no signer called: "
       "nothing within read scope", "no_case",
       key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"', apps=NO_AUTH)),
    k8("k8-f-signing-only", "A dormant signing helper has no demonstrated invocation", "outside_form",
       key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"', apps=NO_AUTH),
       more=SIGNING_CALL_MOD),
    k8("k8-n-signing-bare-import", "twin of k8-f-signing-only with only a bare import of django.core.signing and no "
       "signing call: nothing within read scope", "no_case",
       key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"', apps=NO_AUTH),
       more=SIGNING_BARE_MOD),
    k8("k8-f-auth-appconfig", "case k8-f-startproject naming django.contrib.auth.apps.AuthConfig in INSTALLED_APPS: "
       "IDENT-8 fails", "fails",
       key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"', apps=AUTH_APPCONFIG),
       place_prefix="SECRET_KEY ="),
    k8("k8-ne-no-issuer-dynamic", "twin of k8-n-no-credential with a dynamic getattr site under app roots: issuer "
       "absence withheld", "settings_not_read",
       key8_settings('SECRET_KEY = "django-insecure-startproject-placeholder-not-used"', apps=NO_AUTH),
       more=DYNAMIC_HELPER_MOD),
    k8("k8-h-environ", "the base with SECRET_KEY read as os.environ[\"DJANGO_SECRET_KEY\"]: IDENT-8 holds",
       "holds", key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV),
       place_prefix="SECRET_KEY ="),
    k8("k8-ne-environ-from-import", "case k8-h-environ with environ taken by from os import environ: outside the "
       "form read", "outside_form", key8_settings('SECRET_KEY = environ["DJANGO_SECRET_KEY"]',
                                                  head="from os import environ")),
    k8("k8-h-environ-get", "the base with SECRET_KEY read as os.environ.get(\"DJANGO_SECRET_KEY\"): IDENT-8 holds",
       "holds", key8_settings('SECRET_KEY = os.environ.get("DJANGO_SECRET_KEY")', head=ENV),
       place_prefix="SECRET_KEY ="),
    k8("k8-f-environ-get-default", "case k8-h-environ-get with a literal default: IDENT-8 fails", "fails",
       key8_settings('SECRET_KEY = os.environ.get("DJANGO_SECRET_KEY", "dev-key")', head=ENV),
       place_prefix="SECRET_KEY ="),
    k8("k8-ne-environ-get-default-read", "case k8-h-environ-get with a default read from the environment: outside "
       "the form read", "outside_form",
       key8_settings('SECRET_KEY = os.environ.get("DJANGO_SECRET_KEY", os.environ["OLD_KEY"])', head=ENV)),
    k8("k8-h-getenv", "the base with SECRET_KEY read as os.getenv(\"DJANGO_SECRET_KEY\"): IDENT-8 holds", "holds",
       key8_settings('SECRET_KEY = os.getenv("DJANGO_SECRET_KEY")', head=ENV),
       place_prefix="SECRET_KEY ="),
    k8("k8-f-getenv-default-keyword", "case k8-h-getenv with a literal default by the keyword default: IDENT-8 fails",
       "fails", key8_settings('SECRET_KEY = os.getenv("DJANGO_SECRET_KEY", default="dev-key")', head=ENV),
       place_prefix="SECRET_KEY ="),
    k8("k8-h-django-environ", 'A django-environ call has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = env("DJANGO_SECRET_KEY")', head=DJ_ENVIRON)),
    k8("k8-f-django-environ-default", 'A django-environ call with an explicit default has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = env("DJANGO_SECRET_KEY", default="dev-key")', head=DJ_ENVIRON)),
    k8("k8-f-django-environ-schema-default", 'A django-environ call with a constructor schema default has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = env("DJANGO_SECRET_KEY")',
                     head='import environ\nenv = environ.Env(DJANGO_SECRET_KEY=(str, "dev-key"))')),
    k8("k8-h-django-environ-str", 'A django-environ call has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = env.str("DJANGO_SECRET_KEY")', head=DJ_ENVIRON)),
    k8("k8-f-django-environ-str-default", 'A django-environ call with an explicit default has no admitted return contract', "outside_form", key8_settings('SECRET_KEY = env.str("DJANGO_SECRET_KEY", default="dev-key")', head=DJ_ENVIRON)),
    k8("k8-h-python-decouple", 'A python-decouple call has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = config("DJANGO_SECRET_KEY")', head=DECOUPLE)),
    k8("k8-f-python-decouple-default", 'A python-decouple call with an explicit default has no admitted return contract', "outside_form",
       key8_settings('SECRET_KEY = config("DJANGO_SECRET_KEY", default="dev-key")', head=DECOUPLE)),
    k8("k8-f-fallbacks-literal", "case k8-h-environ with SECRET_KEY_FALLBACKS a list of one literal: IDENT-8 fails "
       "and points at SECRET_KEY_FALLBACKS", "fails",
       key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                     tail='SECRET_KEY_FALLBACKS = ["old-key"]'),
       place_prefix="SECRET_KEY_FALLBACKS ="),
    k8("k8-f-fallbacks-mixed-literal", "twin of k8-f-fallbacks-literal with SECRET_KEY_FALLBACKS mixing an env read "
       "and a literal: IDENT-8 fails and points at SECRET_KEY_FALLBACKS", "fails",
       key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                     tail='SECRET_KEY_FALLBACKS = [os.environ["OLD_KEY"], "old-key"]'),
       place_prefix="SECRET_KEY_FALLBACKS ="),
    k8("k8-h-fallbacks-empty", "case k8-f-fallbacks-literal with SECRET_KEY_FALLBACKS an empty list: IDENT-8 holds",
       "holds", key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                              tail="SECRET_KEY_FALLBACKS = []"),
       place_prefix="SECRET_KEY ="),
    k8("k8-ne-fallbacks-twice", "twin of k8-h-fallbacks-empty with SECRET_KEY_FALLBACKS bound twice: outside the form "
       "read", "outside_form",
       key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                     tail="SECRET_KEY_FALLBACKS = []\nSECRET_KEY_FALLBACKS = []")),
    k8("k8-ne-fallbacks-before-star", "twin of k8-h-fallbacks-empty with SECRET_KEY_FALLBACKS bound before a star "
       "import and SECRET_KEY after it: fallback withheld", "outside_form",
       key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]',
                     head="SECRET_KEY_FALLBACKS = []\nfrom webapp.extra import *\nimport os"),
       entries={}, req=None, listing="walk_not_read",
       more={"webapp/extra.py": "EXTRA = 1\n", **SIGNING_CALL_MOD}),
    k8("k8-h-key-read-later", "case k8-h-environ with SECRET_KEY read by a later setting: a read does not change it: "
       "IDENT-8 holds", "holds", key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                                               tail="SIGNING_KEY = SECRET_KEY")),
    k8("k8-ne-key-augmented", "case k8-h-environ with SECRET_KEY augmented after: outside the form read",
       "outside_form", key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                                     tail='SECRET_KEY += "-suffix"')),
    k8("k8-ne-key-twice", "case k8-h-environ with SECRET_KEY bound a second time to the same read: outside the form "
       "read", "outside_form", key8_settings('SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]', head=ENV,
                                             tail='SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]')),
    k8("k8-ne-key-unbound", "the base binding no SECRET_KEY: outside the form read", "outside_form",
       key8_settings("")),
    k8("k8-ne-key-from-unread-module", "case k8-h-environ with SECRET_KEY bound in webapp/base_settings.py, which "
       "the settings module star-imports: the key's module is not followed; the settings group withholds every "
       "name: not established, the walk not read", "import_not_modelled",
       key8_settings("", head="from webapp.base_settings import *"), entries={}, req=None, listing="walk_not_read",
       more={"webapp/base_settings.py": 'import os\n\nSECRET_KEY = os.environ["DJANGO_SECRET_KEY"]\n'}),
]
CASES = CASES + K8_CASES


R3_LITERAL = repr(chr(113))
R3_LITERAL_SETTINGS = key8_settings("SECRET_KEY = " + R3_LITERAL, apps=NO_AUTH)
R3_ENV_SETTINGS = key8_settings('SECRET_KEY = os.environ["SIGNING_CONFIGURATION"]', apps=NO_AUTH, head=ENV)
R3_SIGNER_IMPORT = "from django.core.signing import TimestampSigner\n"
R3_ALIAS = R3_SIGNER_IMPORT + "make_signer = TimestampSigner\n"
R3_REEXPORT = {"webapp/signing_api.py": R3_ALIAS}
R3_SIGNER_CALL = "signer = make_signer()\n"
R3_IMPORT_SETTINGS = "from webapp.separate_settings import *"
R3_SETUP = "def prepare_setup():\n    raise RuntimeError('setup unavailable')\n\n"
R3_LITERAL_CALL = "signer = make_signer(key=" + R3_LITERAL + ", fallback_keys=[])\n"
R3_OPTION_CALL = R3_LITERAL_CALL.replace(
    "fallback_keys=[]", 'fallback_keys=[], sep=":", salt="report", algorithm="sha256"')


def r3_signer(name, what, word, source, *, settings_text=R3_LITERAL_SETTINGS, more=None, where=None,
              view_import="import webapp.tokens"):
    views = ((view_import + "\n") if view_import else "") + VIEWS
    case = k8("k8-r3-" + name, what, word, settings_text, views=views,
              more={"webapp/tokens.py": source, **(more or {})})
    if where == "settings":
        KEY8_PLACE[case[0]] = {"path": "webapp/settings.py", "line": _find_line(settings_text, "SECRET_KEY =")}
    if where == "call":
        KEY8_PLACE[case[0]] = {"path": "webapp/tokens.py", "line": _find_line(source, "signer =")}
    return case


R3_CASES = [
    r3_signer("alias-uses-default", "A signer reached through a plain callable alias uses the settings key",
              "fails", R3_ALIAS + R3_SIGNER_CALL, where="settings"),
    r3_signer("alias-only", "Binding the signer without using it leaves nothing within the read scope",
              "no_case", R3_ALIAS),
    r3_signer("reexport-uses-default", "A signer reached through a repository re-export uses the settings key",
              "fails", "from webapp.signing_api import make_signer\n" + R3_SIGNER_CALL,
              more=R3_REEXPORT, where="settings"),
    r3_signer("reexport-only", "Importing a repository re-export without using it leaves nothing within the read scope",
              "no_case", "from webapp.signing_api import make_signer\n", more=R3_REEXPORT),
    r3_signer("dead-call", "A call in a dead branch supplies neither a signing issuer nor a finding",
              "no_case", R3_ALIAS + "if False:\n    " + R3_SIGNER_CALL),
    r3_signer("escaped-callable", "A signer stored inside a container has an unread use",
              "outside_form", R3_ALIAS + "signers = [make_signer]\n"),
    r3_signer("external-key-literal-settings", "An independently supplied unread key does not select the settings literal",
              "outside_form", R3_ALIAS + "signer = make_signer(key=select_key(), fallback_keys=[])\n"),
    r3_signer("external-key-env-settings", "An independently supplied unread key does not inherit the settings read",
              "outside_form", R3_ALIAS + "signer = make_signer(key=select_key(), fallback_keys=[])\n",
              settings_text=R3_ENV_SETTINGS),
    r3_signer("direct-literal-key", "The selected literal is at the signer call even with environment-backed settings",
              "fails", R3_ALIAS + "signer = make_signer(key=" + R3_LITERAL + ", fallback_keys=[])\n",
              settings_text=R3_ENV_SETTINGS, where="call"),
    r3_signer("direct-literal-fallback", "An independently supplied literal fallback is at the signer call",
              "fails", R3_ALIAS + "signer = make_signer(fallback_keys=[" + R3_LITERAL + "])\n",
              settings_text=R3_ENV_SETTINGS, where="call"),
    r3_signer("empty-fallback-override", "An explicitly empty fallback list bypasses the settings fallback list",
              "holds", R3_ALIAS + "signer = make_signer(fallback_keys=[])\n",
              settings_text=R3_ENV_SETTINGS + "SECRET_KEY_FALLBACKS = [" + R3_LITERAL + "]\n", where="settings"),
    k8("k8-r3-repository-env-shim", "A repository configuration helper requires its own return reading", "outside_form",
       key8_settings('SECRET_KEY = config("SIGNING_CONFIGURATION")', head=DECOUPLE),
       more={"decouple.py": "def config(name):\n    return " + R3_LITERAL + "\n"}),
    k8("k8-r3-unread-cast", "A custom cast leaves the configuration helper's return unread", "outside_form",
       key8_settings('SECRET_KEY = config("SIGNING_CONFIGURATION", cast=transform)',
                     head=DECOUPLE + "\n\ndef transform(value):\n    return " + R3_LITERAL)),
    k8("k8-r3-absent-settings-import", "Only the missing settings module remains to establish the key source", "holds",
       key8_settings("", head=R3_IMPORT_SETTINGS, tail="SECRET_KEY_FALLBACKS = []"),
       entries={}, req=None, listing="walk_not_read"),
    k8("k8-r3-settings-import-with-unread-fallbacks", "An unread fallback leaves a second condition", "import_not_modelled",
       key8_settings("", head=R3_IMPORT_SETTINGS), entries={}, req=None, listing="walk_not_read"),
]
CASES = CASES + R3_CASES
KEY8_ASSUMPTION_CASE = "k8-r3-absent-settings-import"


R3_EXECUTION_CASES = [
    r3_signer("safe-options-literal-key", "A signer in a module with no application import has no observed key use",
              "outside_form", R3_ALIAS + R3_SETUP + R3_OPTION_CALL, settings_text=R3_ENV_SETTINGS, view_import=""),
    r3_signer("safe-options-literal-key-imported", "The URLconf loads the view module that imports the signer module",
              "fails", R3_ALIAS + R3_SETUP + R3_OPTION_CALL, settings_text=R3_ENV_SETTINGS, where="call"),
    r3_signer("signer-import-in-dormant-helper", "An import inside an uncalled function leaves the signer unobserved",
              "outside_form", R3_ALIAS + R3_SETUP + R3_OPTION_CALL, settings_text=R3_ENV_SETTINGS,
              view_import="def prepare_tokens():\n    import webapp.tokens\n"),
    r3_signer("unsafe-separator", "The constructor cannot supply a usable signer with the rejected separator",
              "outside_form", R3_ALIAS + R3_SETUP + R3_OPTION_CALL.replace('sep=":"', 'sep=""'),
              settings_text=R3_ENV_SETTINGS),
    r3_signer("unread-option-evaluation", "An unread option evaluation withholds the entire constructor",
              "outside_form", R3_ALIAS + R3_SETUP + R3_OPTION_CALL.replace('salt="report"', 'salt=prepare_setup()'),
              settings_text=R3_ENV_SETTINGS),
    r3_signer("unread-algorithm", "An algorithm outside the supported choices leaves signer use unread",
              "outside_form", R3_ALIAS + R3_SETUP + R3_OPTION_CALL.replace('algorithm="sha256"', 'algorithm="other"'),
              settings_text=R3_ENV_SETTINGS),
    r3_signer("unread-fallback-evaluation", "An unread fallback element withholds the entire constructor",
              "outside_form", R3_ALIAS + R3_SETUP
              + R3_LITERAL_CALL.replace("fallback_keys=[]", "fallback_keys=[" + R3_LITERAL + ", prepare_setup()]"),
              settings_text=R3_ENV_SETTINGS),
    r3_signer("unread-primary-with-literal-fallback", "An unread primary evaluation also withholds literal fallback evidence",
              "outside_form", R3_ALIAS + R3_SETUP + "signer = make_signer(key=prepare_setup(), fallback_keys=["
              + R3_LITERAL + "])\n", settings_text=R3_ENV_SETTINGS),
    r3_signer("dormant-constructor", "A signer inside a local function has no demonstrated invocation",
              "outside_form", R3_ALIAS + "def build_signer():\n    " + R3_LITERAL_CALL,
              settings_text=R3_ENV_SETTINGS),
    r3_signer("nested-constructor", "An earlier evaluation can block a signer nested in another argument",
              "outside_form", R3_ALIAS + R3_SETUP + "def consume(first, second):\n    pass\nconsume(prepare_setup(), "
              + R3_LITERAL_CALL.removeprefix("signer = ").strip() + ")\n", settings_text=R3_ENV_SETTINGS),
    r3_signer("independent-constructor", "One unread constructor leaves a separate observed literal finding in force",
              "fails", R3_ALIAS + R3_SETUP + R3_LITERAL_CALL
              + R3_OPTION_CALL.replace('salt="report"', 'salt=prepare_setup()'),
              settings_text=R3_ENV_SETTINGS, where="call"),
    r3_signer("independent-auth-app", "An unread local constructor leaves the observed stock token issuer in force",
              "fails", R3_ALIAS + "def build_signer():\n    " + R3_LITERAL_CALL,
              settings_text=key8_settings("SECRET_KEY = " + R3_LITERAL), where="settings"),
]
CASES = CASES + R3_EXECUTION_CASES


def reading(word):
    if word is None:
        return "not_established (answer not known)"
    return READING.get(word, "not_established")


def main(argv):
    if len(argv) != 1:
        print("usage: make_cases.py FOLDER", file=sys.stderr)
        return 2
    top = argv[0]
    expected, inputs = [], []
    for name, what, files, decl, entries, listing, unread, req in CASES:
        for w in list(entries.values()) + [listing, req]:
            if w is not None and w not in WORDS:
                print("make_cases: case %s names the word %s, not one of the words file's" % (name, w), file=sys.stderr)
                return 2
        folder = os.path.join(top, "apps", name)
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, "SOURCES.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps({p: t.split("\n") for p, t in sorted(files.items())}, indent=1) + "\n")
        with open(os.path.join(folder, "declaration.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(decl, indent=1) + "\n")
        parts = {"entries": None if not entries else _fold(entries.values()),
                 "listing": listing,
                 "files": unread if isinstance(unread, str) else "file_not_read" if unread else "no_case"}
        key8 = KEY8.get(name, KEY8_DEFAULT)
        if key8 not in WORDS:
            print("make_cases: case %s names the IDENT-8 word %s, not one of the words file's" % (name, key8),
                  file=sys.stderr)
            return 2
        doc = {"case": name, "what": what, "entries": entries, "listing": listing, "parts": parts,
               "requirement": req, "reading": reading(req), "requirement_ident8": key8,
               "reading_ident8": reading(key8)}
        logging_line = {"dd-h-6-logged-require-get": 17, "dd-h-logger-djangoapp": 15}.get(name)
        if logging_line is not None:
            doc["reading"] = "not_established"
            doc["ident1_assumed_code"] = {
                "shape": "logging-call-returns", "path": "webapp/views.py", "line": logging_line,
                "general_if_other_premises_hold": "holds_on_assumed_code", "strict": "not_established",
            }
        if name in KEY8_PLACE:
            doc["key_place"] = KEY8_PLACE[name]
        if name == KEY8_ASSUMPTION_CASE:
            doc["ident8_assumed_code"] = {
                "shape": "unread_settings_key_import",
                "path": "webapp/settings.py",
                "line": 1,
                "general_if_other_premises_hold": "holds_on_assumed_code",
                "strict": "not_established",
            }
        os.makedirs(os.path.join(top, "documents"), exist_ok=True)
        with open(os.path.join(top, "documents", name + ".json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(doc, indent=1) + "\n")
        inputs.append({"case": name, "sources": "apps/%s/SOURCES.json" % name,
                       "declaration": "apps/%s/declaration.json" % name, "document": "documents/%s.json" % name})
        expected.append("case %s: %s" % (name, what))
        for route, w in entries.items():
            expected.append("case %s: entry %s: %s" % (name, route, w))
        if not entries:
            expected.append("case %s: entries: none answered" % name)
        expected.append("case %s: listing: %s" % (name, listing))
        expected.append("case %s: files: %s" % (name, parts["files"]))
        expected.append("case %s: requirement IDENT-1: %s, reads %s" % (name, "not known" if req is None else req,
                                                                             doc["reading"]))
        expected.append("case %s: requirement IDENT-8: %s, reads %s" % (name, key8, reading(key8)))
    with open(os.path.join(top, "INPUTS.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"profile": "kernel/profiles/python/django", "cases": inputs}, indent=1) + "\n")
    with open(os.path.join(top, "EXPECTED.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(expected) + "\n")
    print("make_cases: %d cases, %d expected lines" % (len(CASES), len(expected)))
    return 0


def _fold(words):
    words = list(words)
    for w in WORDS:
        if w in words:
            return w
    return None


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
