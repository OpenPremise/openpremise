"""Source twins for Flask's principal-read obligation."""

import json
import re
import sys
from dataclasses import asdict, dataclass
from pathlib import Path
from textwrap import indent

HEADER = """from flask import Flask, abort, session
from flask_login import current_user, login_required

app = Flask(__name__)
"""
LIBRARIES = (("flask", "3.1.2"), ("werkzeug", "3.1.5"), ("flask_login", "0.6.3"))
READ = "return current_user.email"
DENY = "    abort(401)"
ANONYMOUS = "if current_user.is_anonymous:\n"
AUTHENTICATED = "if current_user.is_authenticated:\n"
SESSION_TEST = 'if not session.get("member_id"):\n'
SESSION_READ = 'return session["member_id"]'


@dataclass(frozen=True)
class Case:
    name: str
    source: str
    word: str
    count: int
    read_line: str | None = None
    gap: str | None = None
    incomplete: bool = False
    factory: bool = False
    route: str = "GET /account"
    safe_site: tuple[str, str] | None = None
    general_word: str | None = None
    shape_anchor: str | None = None

    def line_number(self, anchor=None):
        if anchor is None:
            anchor = self.read_line
        lines = [i for i, line in enumerate(self.source.splitlines(), 1) if line.strip() == anchor]
        if len(lines) != 1:
            raise ValueError("expected one read anchor")
        return lines[0]


def case(name, word, body, *, decorator="", above="", setup="", line=None, gap=None,
         count=1, incomplete=False, footer="", registration='@app.get("/account")', route="GET /account",
         safe_site=None, general_word=None, shape_anchor=None):
    return Case(
        name, HEADER + setup + above + "\n" + registration + "\n" + decorator
        + 'def account():\n' + indent(body, "    ") + "\n" + footer,
        word, count, line, gap, incomplete, route=route, safe_site=safe_site,
        general_word=general_word, shape_anchor=shape_anchor,
    )


def factory_case(name, word, body, line=None, gap=None):
    source = """from flask import Blueprint, Flask, abort
from flask_login import current_user

views = Blueprint("accounts", __name__)

@views.get("/account")
def account():
{body}

def create_app():
    app = Flask(__name__)
    app.register_blueprint(views, url_prefix="/v1")
    return app
"""
    return Case(
        name, source.format(body=indent(body, "    ")), word, 1, line, gap,
        factory=True, route="GET /v1/account",
    )


CASES = (
    case("stock-guard", "holds", READ, decorator="@login_required\n"),
    case("no-stock-guard", "disproven", READ, line=READ),
    case("guard-above-registration", "disproven", READ, above="\n@login_required", line=READ),
    case("stock-guard-options-exempt", "disproven", READ, decorator="@login_required\n", line=READ,
         registration='@app.route("/account", methods=["GET", "OPTIONS"])', route="OPTIONS /account"),
    case("stock-guard-disabled", "disproven", READ, decorator="@login_required\n", line=READ,
         setup='\napp.config["LOGIN_DISABLED"] = True\n'),
    case("login-redirect-destination-is-ordinary-route", "disproven", READ, line=READ,
         setup='\nfrom flask_login import LoginManager\nmanager = LoginManager(app)\n'
               'manager.login_view = "account"\n'),
    case("loader-callback-exposed-as-ordinary-route", "disproven", READ, line=READ,
         decorator="@manager.user_loader\n",
         setup="\nfrom flask_login import LoginManager\nmanager = LoginManager(app)\n"),
    case("condition-only", "holds", ANONYMOUS + '    return "public"\nreturn "signed in"'),
    case("anonymous-denied", "holds", ANONYMOUS + DENY + "\n" + READ),
    case("anonymous-falls-through", "disproven", ANONYMOUS + "    pass\n" + READ, line=READ),
    case("positive-branch-with-absent-denial", "holds", AUTHENTICATED + "    pass\nelse:\n" + DENY + "\n" + READ),
    case("positive-branch-without-absent-denial", "disproven", AUTHENTICATED + "    pass\n" + READ, line=READ),
    case("denial-before-read", "holds", ANONYMOUS + DENY + "\nemail = current_user.email\nreturn email"),
    case("read-before-denial", "disproven", "email = current_user.email\n" + ANONYMOUS + DENY + "\nreturn email",
         line="email = current_user.email"),
    case("session-key-denied", "holds", SESSION_TEST + DENY + "\n" + SESSION_READ),
    case("session-key-falls-through", "disproven", SESSION_TEST + "    pass\n" + SESSION_READ, line=SESSION_READ),
    case("session-key-with-unrelated-denial", "disproven", ANONYMOUS + DENY + "\n" + SESSION_READ, line=SESSION_READ),
    case("route-without-principal-read", "no_case", 'return "public"', count=0),
    case("principal-import-alias", "disproven", "return principal.email",
         setup="\nfrom flask_login import current_user as principal\n", line="return principal.email"),
    case("ordinary-shadow", "no_case", 'principal = "public"\nreturn principal',
         setup="\nfrom flask_login import current_user as principal\n", count=0),
    case("read-helper-protected", "holds", ANONYMOUS + DENY + "\nreturn profile_email()",
         setup="\ndef profile_email():\n    return current_user.email\n"),
    case("read-helper-unprotected", "disproven", "return profile_email()", line=READ,
         setup="\ndef profile_email():\n    return current_user.email\n"),
    case("unread-helper", "not_established", "return resolve_profile()", gap="helper body", count=0),
    case("unread-decorator", "not_established", READ, decorator="@external_decorator\n", gap="decorator"),
    case("before-request-denial", "holds", READ,
         setup="\n@app.before_request\ndef require_identity():\n    if current_user.is_anonymous:\n        abort(401)\n"),
    case("before-request-registration-unread", "not_established", READ, gap="hook registration",
         setup="\napp.before_request(resolve_hook())\n"),
    factory_case("factory-blueprint-guarded", "not_established", ANONYMOUS + DENY + "\n" + READ,
                 gap="application use"),
    factory_case("factory-blueprint-unguarded", "disproven", READ, line=READ),
    case("application-unlisted", "not_established", READ, count=0, incomplete=True, gap="application module"),
    case(
        "local-principal-alias-after-denial",
        "holds",
        ANONYMOUS + DENY + '\nprofile = current_user\nactive = profile.is_active\nreturn "Example"',
    ),
    case(
        "ordinary-local-value-without-principal",
        "no_case",
        'profile = "Example"\nreturn profile',
        count=0,
    ),
    case(
        "passive-hook-principal-read-after-denial",
        "holds",
        'return "Example"',
        setup=(
            "\n@app.before_request\ndef prepare_page():\n"
            "    if current_user.is_anonymous:\n        abort(401)\n"
            "    active = current_user.is_active\n"
        ),
    ),
    case(
        "passive-hook-ordinary-label",
        "no_case",
        'return "Example"',
        setup='\n@app.before_request\ndef prepare_page():\n    label = "Example"\n',
        count=0,
    ),
    case(
        "principal-read-with-credited-decorator",
        "holds",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@login_required\n",
    ),
    case(
        "principal-read-with-unresolved-wrapper",
        "not_established",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@presentation_wrapper\n",
        setup="\ndef presentation_wrapper(handler):\n    return handler\n",
        gap="view decorator",
    ),
    case(
        "immutable-session-key-after-denial",
        "holds",
        'if not session.get(MEMBER_KEY):\n    abort(401)\nmarker = session[MEMBER_KEY]\nreturn "Example"',
        setup='\nMEMBER_KEY = "member_id"\n',
    ),
    case(
        "computed-display-session-key",
        "not_established",
        'label = session.get("page_" + "theme")\nreturn "Example"',
        count=0,
        gap="computed session key",
    ),
    case(
        "principal-read-in-positive-branch",
        "holds",
        AUTHENTICATED + '    active = current_user.is_active\n    return "Example"\nabort(401)',
    ),
    case(
        "principal-read-with-unread-alternate-response",
        "not_established",
        AUTHENTICATED + '    active = current_user.is_active\n    return "Example"\nreturn alternate_response()',
        gap="helper body",
    ),
    case(
        "module-principal-alias-after-denial", "holds",
        ANONYMOUS + DENY + '\nactive = profile.is_active\nreturn "Example"',
        setup="\nprofile = current_user\n",
    ),
    case(
        "session-alias-with-missing-key-denial", "holds",
        'page = session\nif "member_id" not in page:\n    abort(401)\n'
        'marker = page["member_id"]\nreturn "Example"',
    ),
    case(
        "whole-session-passed-to-display-helper", "not_established",
        SESSION_TEST + DENY + '\nlabel = format_label(session)\nreturn "Example"',
        setup='\ndef format_label(mapping):\n    return "Example"\n',
        gap="use of the whole session",
    ),
    case(
        "blueprint-passive-hook-principal-read-after-denial", "holds", 'return "Example"',
        registration='@pages.get("/account")',
        footer='\napp.register_blueprint(pages)\n',
        setup=(
            '\nfrom flask import Blueprint\npages = Blueprint("pages", __name__)\n'
            '@pages.before_request\ndef prepare_page():\n'
            '    if current_user.is_anonymous:\n        abort(401)\n'
            '    active = current_user.is_active\n'
            '@pages.get("/about")\ndef about():\n    return "About"\n'
            '@app.get("/help")\ndef help_page():\n    return "Help"\n'
        ),
    ),
    case(
        "read-only-display-config-alias", "not_established",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@login_required\n",
        setup='\npage_settings = app.config\npage_title = page_settings["PAGE_" + "TITLE"]\n',
        gap="Flask-Login guard configuration",
    ),
    case(
        "computed-display-setting-write", "not_established",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@login_required\n",
        setup='\napp.config["PAGE_" + "TITLE"] = "Example"\n',
        gap="Flask-Login guard configuration",
    ),
    case(
        "literal-display-setting-write", "holds",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@login_required\n",
        setup='\napp.config["PAGE_TITLE"] = "Example"\n',
    ),
    case(
        "read-only-method-metadata-alias", "not_established",
        ANONYMOUS + DENY + '\nactive = current_user.is_active\nreturn "Example"',
        decorator="@login_required\n",
        setup="\nfrom flask_login.config import EXEMPT_METHODS as shipped_methods\n"
              "method_names = tuple(shipped_methods)\n",
        gap="Flask-Login guard configuration",
    ),
    case(
        "repeated-display-key", "not_established",
        'label = session[DISPLAY_KEY]\nreturn "Example"',
        setup='\nDISPLAY_KEY = "page_theme"\nDISPLAY_KEY = "page_style"\n',
        count=0, gap="computed session key",
    ),
    case(
        "conditional-display-key", "not_established",
        'label = session[DISPLAY_KEY]\nreturn "Example"',
        setup='\nif __name__ == "__main__":\n    DISPLAY_KEY = "page_theme"\n'
              'else:\n    DISPLAY_KEY = "page_style"\n',
        count=0, gap="computed session key",
    ),
    case(
        "guarded-in-place-session-marker", "holds",
        SESSION_TEST + DENY + '\nsession["member_id"] += ""\nreturn "Example"',
        safe_site=('session["member_id"] += ""', "session identity read"),
    ),
    case(
        "in-place-display-session-value", "no_case",
        'session["page_theme"] += ""\nreturn "Example"', count=0,
    ),
    case(
        "denial-helper-refines-caller-flow", "holds",
        'require_member()\nactive = current_user.is_active\nreturn "Example"',
        setup="\ndef require_member():\n    if current_user.is_anonymous:\n        abort(401)\n",
    ),
    case(
        "ordinary-call-before-multistatement-denial", "holds",
        'label = str("Example")\n' + ANONYMOUS + '    note = "Please sign in"\n'
        + DENY + '\nactive = current_user.is_active\nreturn label',
    ),
)


DENIAL_RESPONSES = (
    ("json-status-tuple", 'return jsonify({"message": "Example"}), 401'),
    ("dict-status-tuple", 'return {"message": "Example"}, 401'),
    ("make-response-status", 'return make_response("Example", 401)'),
    ("response-status-keyword", 'return Response("Example", status=401)'),
    ("redirect-with-literal-url-keyword", 'return redirect(url_for("help_page", display="plain"))'),
    ("abort-with-description", 'abort(401, description="Example")'),
    ("raise-stock-http-exception", 'raise Unauthorized("Example")'),
)

RESPONSE_SETUP = (
    "\nfrom flask import Response, jsonify, make_response, redirect, url_for\n"
    "from werkzeug.exceptions import Unauthorized\n"
    '@app.get("/help")\ndef help_page():\n    return "Help"\n'
)

CASES += tuple(
    case(
        name, "holds",
        ANONYMOUS + "    " + response + '\nactive = current_user.is_active\nreturn "Example"',
        setup=RESPONSE_SETUP,
    )
    for name, response in DENIAL_RESPONSES
)

SESSION_CONDITIONS = (
    ("session-get-is-none", 'session.get("member_id") is None'),
    ("session-get-with-explicit-none", 'not session.get("member_id", None)'),
)

CASES += tuple(
    case(
        name, "holds",
        f"if {test}:\n{DENY}\n" + 'marker = session["member_id"]\nreturn "Example"',
    )
    for name, test in SESSION_CONDITIONS
)


CASES += (
    case(
        "principal-explicitly-unauthenticated", "holds",
        "if current_user.is_authenticated is False:\n" + DENY
        + '\nactive = current_user.is_active\nreturn "Example"',
    ),
    case(
        "public-response-on-tested-absence-with-principal-read", "not_established",
        ANONYMOUS + '    return "Public"\n' + READ,
        gap="absent principal response",
        safe_site=(READ, "principal read"),
    ),
    case(
        "positive-first-with-later-public-response", "not_established",
        AUTHENTICATED + "    " + READ + '\nreturn "Public"',
        gap="absent principal response",
        safe_site=(READ, "principal read"),
    ),
    case(
        "positive-first-condition-only", "holds",
        AUTHENTICATED + '    return "Signed in"\nreturn "Public"',
        safe_site=("if current_user.is_authenticated:", "identity condition"),
    ),
    case(
        "direct-boolean-binding-guards-principal-read", "holds",
        "signed_in = current_user.is_authenticated\nif not signed_in:\n" + DENY + "\n" + READ,
        safe_site=(READ, "principal read"),
    ),
    case(
        "direct-boolean-binding-for-display-only", "holds",
        'signed_in = current_user.is_authenticated\n'
        'return "Signed in" if signed_in else "Public"',
        safe_site=('return "Signed in" if signed_in else "Public"', "identity condition"),
    ),
    case(
        "unrelated-status-computation-before-principal-read", "disproven",
        'signed_in = current_user.is_authenticated\nlabel = str(signed_in)\n' + READ,
        line=READ,
        safe_site=("label = str(signed_in)", "identity condition"),
    ),
    case(
        "nested-principal-proxy-binding", "not_established",
        ANONYMOUS + DENY + '\nactive = profile.is_active\nreturn "Example"',
        setup="\nprofile = ((current_user,),)[0][0]\n",
        gap="identity proxy alias binding",
    ),
    case(
        "destructured-principal-proxy-binding", "not_established",
        "return profile.is_active",
        setup="\nprofile, fallback = current_user, None\n",
        count=0, gap="identity proxy alias binding",
    ),
    case(
        "conditional-principal-proxy-binding", "not_established",
        "return profile.is_active",
        setup='\nprofile = current_user if __name__ == "__main__" else None\n',
        count=0, gap="identity proxy alias binding",
    ),
    case(
        "container-session-proxy-binding", "not_established",
        'return profile["member_id"]',
        setup='\nprofiles = {"page": [session]}\nprofile = profiles["page"][0]\n',
        count=0, gap="identity proxy alias binding",
    ),
    case(
        "literal-display-session-value-binding", "no_case",
        'label = session["page_theme"]\nreturn label',
        count=0,
    ),
    case(
        "literal-display-session-get-binding", "no_case",
        'label = session.get("page_theme")\nreturn label',
        count=0,
    ),
    case(
        "present-session-key-with-null-value", "disproven",
        'if "member_id" in session:\n'
        '    if session.get("member_id") is None:\n'
        '        active = current_user.is_active\nreturn "Example"',
        line="active = current_user.is_active",
    ),
    case(
        "direct-status-helper-for-display", "holds",
        'return "Signed in" if principal_status() else "Public"',
        setup="\ndef principal_status():\n    return current_user.is_authenticated\n",
        safe_site=("return current_user.is_authenticated", "identity condition"),
    ),
    case(
        "helper-status-binding-as-principal-guard", "not_established",
        "signed_in = principal_status()\nif not signed_in:\n" + DENY + "\n" + READ,
        setup="\ndef principal_status():\n    return current_user.is_authenticated\n",
        gap="principal status condition",
    ),
    case(
        "opaque-status-helper-for-display", "not_established",
        'return "Signed in" if status_reader() else "Public"',
        setup="\ndef principal_status():\n    return current_user.is_authenticated\n"
              "status_reader = (principal_status,)[0]\n",
        count=0, gap="helper body",
    ),
)


WRAPPER_IMPORT = "\nfrom presentation_support import display_wrapper\n"
WRAPPED_GUARD = "@display_wrapper\n@login_required\n"
ACTIVITY_READ = "return current_user.is_active"

CASES += (
    case("dead-integer-branch", "no_case", "if 0:\n    " + READ + '\nreturn "Public"', count=0),
    case("dead-condition-expression", "no_case", 'return current_user.email if 0 else "Public"', count=0),
    case("short-circuited-read", "no_case", "return 0 and current_user.email", count=0),
    case("live-integer-branch", "disproven", "if 1:\n    " + READ + '\nreturn "Public"', line=READ),
    case("guarded-read-with-docstring", "holds", '"Account view"\n' + READ,
         decorator="@login_required\n", safe_site=(READ, "principal read")),
    case("guarded-wrapped-read-with-docstring", "not_established", '"Account view"\n' + ACTIVITY_READ,
         setup=WRAPPER_IMPORT, decorator=WRAPPED_GUARD,
         general_word="holds_on_assumed_code", shape_anchor="@display_wrapper",
         safe_site=(ACTIVITY_READ, "principal read")),
    case(
        "guarded-view-with-external-wrapper", "not_established", ACTIVITY_READ,
        setup=WRAPPER_IMPORT, decorator=WRAPPED_GUARD,
        general_word="holds_on_assumed_code", shape_anchor="@display_wrapper",
        safe_site=(ACTIVITY_READ, "principal read"),
    ),
    case(
        "external-wrapper-without-stock-guard", "not_established", ACTIVITY_READ,
        setup=WRAPPER_IMPORT, decorator="@display_wrapper\n", gap="view decorator",
    ),
    case(
        "external-wrapper-inside-stock-guard", "not_established", ACTIVITY_READ,
        setup=WRAPPER_IMPORT, decorator="@login_required\n@display_wrapper\n", gap="view decorator",
    ),
    case(
        "external-wrapper-without-principal-read", "not_established", 'return "Public"',
        setup=WRAPPER_IMPORT, decorator=WRAPPED_GUARD, count=0, gap="view decorator",
    ),
    case(
        "external-wrapper-with-status-only", "not_established",
        "return current_user.is_authenticated",
        setup=WRAPPER_IMPORT, decorator=WRAPPED_GUARD, gap="view decorator",
    ),
    case(
        "external-wrapper-with-unread-body", "not_established",
        "active = current_user.is_active\nreturn presentation_label()",
        setup=WRAPPER_IMPORT, decorator=WRAPPED_GUARD, gap="view decorator",
    ),
    case(
        "wrapped-guard-with-independent-unguarded-route", "disproven", READ,
        setup=WRAPPER_IMPORT + '@app.get("/other")\n' + WRAPPED_GUARD
              + "def other():\n    " + ACTIVITY_READ + "\n",
        line=READ, count=2,
    ),
)


def check_profile_wording():
    tree = Path(__file__).resolve().parents[3]
    claims = json.loads((tree / "kernel/profiles/python/flask/CLAIMS-TABLE.json").read_text())
    work = claims["no_case"]["work"]
    assert isinstance(work, str) and work.strip(), "shared no_case work must be present"
    assert not re.search(r"\b(?:principal|session|identity\s+read)\b", work, re.IGNORECASE), work

    ledger = json.loads((tree / "premises/PREMISES.json").read_text())
    (row,) = (
        row for row in ledger["premises"] if row["alias"] == "P-LIB-FLASK-SRC-PRINCIPAL-READ-3-1-2"
    )
    c5 = row["statement"].split("C5. ", 1)[1]
    assert "an authenticated principal" in c5 and "verified" not in c5.lower(), c5


if __name__ == "__main__":
    if sys.argv[1:] == ["--json"]:
        cases = []
        for fixture in CASES:
            row = asdict(fixture)
            row["read_at"] = fixture.line_number() if fixture.read_line else None
            row["safe_at"] = fixture.line_number(fixture.safe_site[0]) if fixture.safe_site else None
            row["shape_at"] = fixture.line_number(fixture.shape_anchor) if fixture.shape_anchor else None
            cases.append(row)
        print(json.dumps({"cases": cases, "libraries": LIBRARIES}))
    else:
        check_profile_wording()
