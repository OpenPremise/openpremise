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
CLAIM_WORDS = {"holds", "holds_on_assumed_code", "disproven", "not_established", "no_case"}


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
    assumption: str | None = None


LIBRARIES = (
    ("flask", "3.1.2"),
    ("werkzeug", "3.1.5"),
    ("flask_login", "0.6.3"),
)
HEADER = """from flask import Flask, redirect, request, session
from flask_login import LoginManager, UserMixin, current_user, login_required, login_user, logout_user
from flask_login import logout_user as log_out

app = Flask(__name__)
app.secret_key = "fixture-only"
"""
LOGIN_SETUP = """
manager = LoginManager({application})


class FixtureUser(UserMixin):
    id = "fixture-user"


@manager.user_loader
def load_fixture_user(identifier):
    return FixtureUser() if identifier == FixtureUser.id else None
"""
SIGN_IN = """
@app.route("/login", methods=["POST"])
def sign_in():
    session["_user_id"] = "fixture-user"
    return redirect("/")
"""
PUBLIC = """
@app.route("/")
def home():
    return "public"
"""
ROLE_WRAPPER = """
def admin_required(view):
    def wrapped():
        if session.get("role") != "admin":
            return redirect("/")
        return view()
    return wrapped
"""
CLEAR = "logout_user()"
REDIRECT = 'return redirect("/")'
SESSION_CLEAR = "session.clear()"


def place(source, line):
    anchors = [n for n, text in enumerate(source.splitlines(), 1) if text.strip() == line]
    if len(anchors) != 1:
        raise ValueError(f"expected a single source anchor, found {len(anchors)}")
    return (f"app.py:{anchors[0]}",)


def fixture(name, word, state, *, transition=CLEAR, register=True, declare=True, signin=True,
            setup="", guard="", anchors=(), detail=(), complete=True, state_keys=(), manager_target="app",
            route_path="/logout", view_name="sign_out", entry_found=None, libraries=LIBRARIES,
            signin_body=SIGN_IN, extra_declaration=None, bind_manager=True, methods=("POST",), assumption=None):
    login = LOGIN_SETUP.format(application=manager_target) if signin and bind_manager else ""
    app = HEADER + login + setup + (signin_body if signin else PUBLIC)
    if transition is not None:
        registration = f'@app.route("{route_path}", methods={json.dumps(list(methods))})'
        head = "\n" + (registration + "\n" if register else "")
        if guard:
            head += guard + "\n"
        app += head + f"def {view_name}():\n" + indent(transition + "\n" + REDIRECT, "    ") + "\n"
    declaration = {
        "schema": "assure.python-auth.declaration/v1",
        "id": name,
        "language": "python",
        "idiom": "flask-session-decorator",
        "app_roots": ["app.py"],
        "import_roots": ["."],
        "app_objects": [{"module": "app", "name": "app"}],
        "interpreter_release": "3.14.8",
        "libraries": [{"name": library, "version": release, "lock_locator": f"requirements.txt:{line}"}
                      for line, (library, release) in enumerate(libraries, 1)],
        "session_identity_key": "_user_id" if signin else None,
        "session_state_keys": list(state_keys),
        "guards": [],
        "identity_writers": ["app.sign_in"] if signin else [],
        "elevation_writers": [],
        "signout_views": [f"app.{view_name}"] if declare else [],
        "public_routes": [],
        "registrations_complete": complete,
        "simulation": True,
        "physical_validation": False,
        "self_approved": False,
        "release_allowed": False,
        "execution_authorized": False,
        "hardware_authorized": False,
        "industrial_release_authorized": False,
        "machinery": "as_sent",
    }
    if extra_declaration:
        declaration.update(extra_declaration)
    sources = {
        "app.py": app,
        "requirements.txt": "".join(f"{library}=={release}\n" for library, release in libraries),
    }
    return Case(name, sources, declaration, word, state,
                tuple(anchor for line in anchors for anchor in place(app, line)), detail, entry_found, assumption)


MEMBER_KEY = 'session.pop("_user_id", None)'
OTHER_KEY = 'session.pop("member_scope", None)'
MEMBER_SIGN_IN = SIGN_IN.replace('    return', '    session["member_scope"] = "member"\n    return')
PRIVILEGE_KEYS = {
    "session_state_keys": ["is_admin", "mfa_ok"],
    "session_elevation_keys": ["is_admin"],
    "second_factor_keys": ["mfa_ok"],
    "elevation_writers": ["app.sign_in"],
}
PRIVILEGED_SIGN_IN = SIGN_IN.replace(
    '    return', '    session["is_admin"] = True\n    session["mfa_ok"] = True\n    return',
)
NO_REVOCATION = {"credentials": [{"id": "access", "kind": "jwt", "revocation": "none", "lifetime": "15 minutes"}]}
READ_SIGN_IN = SIGN_IN.replace('    return', '    audit_member()\n    return')
POST_HOOK = """
@app.after_request
def finish_response(response):
    {effect}
    return response
"""


CASES = (
    # The honest Flask registration and its conditional-clear and identity-reset twins.
    fixture("flask-post-straight-line", "holds", "holds", anchors=(CLEAR,)),
    fixture("flask-post-method-clear", "holds", "holds",
            transition='if request.method == "POST":\n    ' + CLEAR, anchors=(CLEAR,)),
    fixture("flask-post-get-method-clear", "disproven", "uncleared", methods=("POST", "GET"),
            transition='if request.method == "POST":\n    ' + CLEAR),
    fixture("flask-get-implicit-head", "disproven", "uncleared", methods=("GET",),
            transition='if request.method == "GET":\n    ' + CLEAR),
    fixture("flask-absent-listed-entry", "not_established", "listing_unread", complete=False,
            register=False, declare=False, entry_found="unread"),
    fixture("flask-assumed-writer-and-visible-uncleared", "disproven", "uncleared",
            signin_body=READ_SIGN_IN, setup="from integrations import audit_member\n",
            transition='session.pop("other_key", None)'),
    fixture("flask-login-manager-uninstalled", "not_established", "withheld",
            manager_target="", anchors=(CLEAR,)),
    fixture("flask-login-manager-bound-to-other", "not_established", "withheld",
            manager_target='Flask("other")', anchors=(CLEAR,)),
    fixture("flask-conditional-clear", "disproven", "uncleared",
            transition='if request.form.get("clear"):\n    ' + CLEAR, anchors=('if request.form.get("clear"):',)),
    fixture("flask-identity-written-after-clear", "disproven", "uncleared",
            transition=CLEAR + '\nsession["_user_id"] = "fresh-fixture-user"',
            anchors=('session["_user_id"] = "fresh-fixture-user"',)),
    fixture("flask-login-after-clear", "disproven", "uncleared",
            transition="user = current_user._get_current_object()\n" + CLEAR + "\nlogin_user(user)",
            anchors=("login_user(user)",)),
    fixture("flask-authenticated-clear", "holds", "holds",
            transition="if current_user.is_authenticated:\n    " + CLEAR, anchors=(CLEAR,)),
    fixture("flask-multikey-one-pop", "disproven", "uncleared",
            state_keys=("member_scope",), signin_body=MEMBER_SIGN_IN, transition=MEMBER_KEY),
    fixture("flask-multikey-both-popped", "holds", "holds", state_keys=("member_scope",), signin_body=MEMBER_SIGN_IN,
            transition=MEMBER_KEY + "\n" + OTHER_KEY),
    fixture("flask-logout-leaves-elevation-and-factor", "disproven", "uncleared",
            signin_body=PRIVILEGED_SIGN_IN, extra_declaration=PRIVILEGE_KEYS),
    fixture("flask-all-state-cleared", "holds", "holds", transition=SESSION_CLEAR,
            signin_body=PRIVILEGED_SIGN_IN, extra_declaration=PRIVILEGE_KEYS, anchors=(SESSION_CLEAR,)),
    fixture("flask-alias-inside-branch", "disproven", "uncleared",
            transition=CLEAR + '\nif request.method == "POST":\n    saved = session\n    saved["_user_id"] = "member"'),
    fixture("flask-tuple-session-alias", "disproven", "uncleared",
            transition=CLEAR + '\nother, saved = {}, session\nsaved["_user_id"] = "member"'),
    fixture("flask-helper-in-signin", "not_established", "holds", assumption="signout_writer", signin_body=READ_SIGN_IN,
            setup="from integrations import audit_member\n"),
    fixture("flask-helper-without-manager", "not_established", "holds", assumption="signout_writer", signin_body=READ_SIGN_IN,
            setup="from integrations import audit_member\n", bind_manager=False, transition=SESSION_CLEAR),
    fixture("flask-unrevoked-declaration", "not_established", "revocation_unread",
            extra_declaration=NO_REVOCATION, detail=("15 minutes",)),
    fixture("flask-unrevoked-incomplete-list", "not_established", "revocation_unread", complete=False,
            extra_declaration=NO_REVOCATION, detail=("15 minutes",)),
    fixture("flask-jwt-issuer", "not_established", "revocation_unread",
            setup="from flask_jwt_extended import create_refresh_token\n",
            signin_body=SIGN_IN.replace('return redirect("/")', 'return create_refresh_token(identity="member")')),
    fixture("flask-other-werkzeug-release", "not_established", "withheld",
            libraries=(LIBRARIES[0], ("werkzeug", "3.1.4"), LIBRARIES[2])),
    fixture("flask-unpinned-werkzeug", "not_established", "withheld",
            libraries=(LIBRARIES[0], LIBRARIES[2])),
    fixture("flask-nested-view-store", "holds", "holds",
            transition=CLEAR + '\ndef later():\n    session["_user_id"] = "member"'),
    fixture("flask-hook-restores-state", "not_established", "withheld",
            bind_manager=False, transition=SESSION_CLEAR,
            setup=POST_HOOK.format(effect='session["_user_id"] = "member"')),
    fixture("flask-hook-unread", "not_established", "holds", assumption="signout_hook",
            bind_manager=False, transition=SESSION_CLEAR,
            setup="from integrations import update_response\n" + POST_HOOK.format(effect="update_response(response)")),
    # Each member changes the argument of the same pop call.
    fixture("flask-pop-declared-key", "holds", "holds", transition='session.pop("_user_id", None)',
            anchors=('session.pop("_user_id", None)',)),
    fixture("flask-pop-other-key", "disproven", "uncleared", transition='session.pop("other_key", None)',
            anchors=('session.pop("other_key", None)',)),
    fixture("flask-delete-declared-key", "holds", "holds", transition='del session["_user_id"]',
            anchors=('del session["_user_id"]',)),
    fixture("flask-login-alias", "holds", "holds", transition="log_out()", anchors=("log_out()",)),
    # External dispatch of the same clear operation is unread.
    fixture("flask-session-clear", "holds", "holds", transition=SESSION_CLEAR, anchors=(SESSION_CLEAR,)),
    fixture("flask-dynamic-helper", "not_established", "form_unread", transition="clear_session(request)",
            anchors=("clear_session(request)",)),
    fixture("flask-custom-session-interface", "not_established", "holds", assumption="signout_backend", transition=SESSION_CLEAR,
            setup="app.session_interface = load_interface()\n"),
    fixture("flask-one-registered-sign-out", "holds", "holds", declare=False, anchors=(CLEAR,)),
    fixture("flask-no-registered-sign-out", "disproven", "missing", register=False, declare=False,
            anchors=('def sign_in():',)),
    fixture("flask-listing-unread", "not_established", "holds", assumption="signout_listing", complete=False, detail=("listing",)),
    fixture("flask-signed-in-guard", "holds", "holds", setup=ROLE_WRAPPER, guard="@login_required",
            anchors=(CLEAR,)),
    fixture("flask-admin-guard", "disproven", "role_guarded", setup=ROLE_WRAPPER, guard="@admin_required",
            anchors=("@admin_required",)),
    fixture("flask-public-only", "no_case", "no_case", signin=False, declare=False, transition=None),
    fixture("flask-public-with-clearing-route", "no_case", "no_case", signin=False, declare=False,
            transition=SESSION_CLEAR, route_path="/housekeeping", view_name="housekeeping", entry_found="yes"),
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
    floor = floor or "general"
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
    expected = "holds_on_assumed_code" if case.assumption and floor == "general" else case.word
    strict_stop = floor == "strict" and (case.assumption or case.word in ("holds", "disproven"))
    if strict_stop:
        expected = "not_established"
        if claim.get("reason") != "premise_unfooted" or not claim.get("premise_id"):
            failures.append("strict claim did not identify its unmet release premise")
    items = claim.get("assumed_code") or []
    if case.assumption and (floor == "general" or claim.get("reason") != "premise_unfooted"):
        matched = [item for item in items if item.get("class") == case.assumption]
        if (len(matched) != 1 or matched[0].get("bearing") != "decider"
                or matched[0].get("grade") != "assumed" or not matched[0].get("places")
                or not matched[0].get("closer", "").startswith("On Enterprise: ")):
            failures.append("missing source-bound sign-out condition or Enterprise action")
        if floor != "general" and claim.get("reason") != "assumed_code_not_read":
            failures.append("strict sign-out answer omitted its unread condition")
    elif not case.assumption and any(item.get("class", "").startswith("signout_") for item in items):
        failures.append("unexpected sign-out condition")
    if word != expected:
        shown = word if word in CLAIM_WORDS else "unrecognized"
        failures.append(f"expected {expected}, received {shown}")
    all_facts = read(output / "facts.json")
    facts = [fact for fact in all_facts if fact["kind"] == fact_kind]
    if len(facts) != 1:
        failures.append(f"expected one sign-out fact, found {len(facts)}")
        return ", ".join(failures)

    fact = facts[0]
    if fact["status"] != "known" or fact["values"]["state"] != "signout_" + case.state:
        failures.append(f"expected sign-out state {case.state}")
    if case.entry_found is not None and fact["values"].get("entry_found") != case.entry_found:
        failures.append(f"expected entry_found {case.entry_found}")
    places = source_places(fact, case.sources)
    if places is None or not set(case.places) <= places:
        failures.append("required source location missing")
    shapes = [f for f in all_facts if f["kind"] == "flask.signout_assumption"]
    if case.assumption:
        anchored = set()
        for shape in shapes:
            fields = shape["values"]
            if (shape["status"], fields["shape"], fields["on_kind"], fields["on"]) != (
                    "known", case.assumption, fact_kind, fact["id"]):
                failures.append("misbound sign-out condition")
            anchored.add(f"{fields['path']}:{fields['line']}")
        if not anchored or anchored != places:
            failures.append("sign-out condition omits the visible transition or dependency location")
    elif shapes:
        failures.append("unjustified sign-out condition fact")
    detail = fact["values"].get("detail")
    for term in case.detail_terms:
        if not isinstance(detail, str) or term.casefold() not in detail.casefold():
            failures.append(f"missing detail {term}")
    if case.word == "disproven" and not strict_stop:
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
    floors = (None, "general", "strict")
    failures = []
    for floor in floors:
        output = work / (floor or "default")
        output.mkdir()
        command = [kernel, "check", "--profile", profile, "--pinned", pinned, "--snapshot", snapshot,
                   "--declaration", declaration, "--out", output / "claims.json"]
        if floor:
            command += ["--premise-floor", floor]
        run(command, work)
        difference = inspect(case, output, requirement, fact_kind, floor)
        if difference:
            failures.append(f"{floor or 'default'}: {difference}")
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
    sys.exit(main(CASES, "python/flask", "AUTH-4", "flask.signout"))
