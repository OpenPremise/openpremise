#!/usr/bin/env python3
"""Generate the planted acceptance suite for Flask application factories.

Writes under TOP (kernel/cases/flask-factory):
  - apps/<case>/SOURCES.json, apps/<case>/declaration.json (and optional inert-extensions-table.json)
  - documents/<case>.json (expected AUTH-1 reading, answer_word, required gaps, stated, answer_item, or decl_refused)
  - INPUTS.json
  - EXPECTED.txt

Covers all 55 active WF groups (WF-01..WF-54), including B.add_url_rule (WF-40g),
multi-file blueprints (WF-46a/b), customer-stated external call conditions
(WF-14c-a/b/c, WF-47a/b, WF-48a/b/c/d), the 12-item 3,982-byte max-length
stated_calls boundary (WF-48d), and Row 5 Cut 19 soundness cases (WF-49..WF-53).
"""
import json
import os
import sys

INTERPRETER = "3.14.8"
FLASK_VER = "3.1.2"
WERKZEUG_VER = "3.1.5"
REQ_TXT = f"flask=={FLASK_VER}\nwerkzeug=={WERKZEUG_VER}\n"

GUARD_SNIPPET = """\
def members_only(view):
    @functools.wraps(view)
    def wrapper(*args, **kwargs):
        if session.get("member") is None:
            abort(401)
        return view(*args, **kwargs)
    return wrapper
"""

BASE_ITEMS_BP = """\
import functools
from flask import Blueprint, abort, session

items_bp = Blueprint("items", __name__)


""" + GUARD_SNIPPET + """

@items_bp.route("/list")
@members_only
def list_items():
    return "items"
"""

UNGUARDED_ITEMS_BP = """\
from flask import Blueprint

items_bp = Blueprint("items", __name__)


@items_bp.route("/internal")
def internal():
    return "internal"
"""

UNGUARDED_ITEMS_BP_WITH_SESSION = """\
import functools
from flask import Blueprint, abort, session

items_bp = Blueprint("items", __name__)


""" + GUARD_SNIPPET + """

@items_bp.route("/list")
@members_only
def list_items():
    return "items"


@items_bp.route("/internal")
def internal():
    return "internal"
"""

INERT_TEST_TABLE = {
    "schema": "assure-core.flask.inert-extensions-table/v1",
    "note": "Planted test-only inert-extension row for WF-14b, WF-43a, WF-47b, and WF-50a/b; not part of the production table.",
    "rows": [
        {
            "package": "demo_inert",
            "class": "demo_inert.DemoInert",
            "methods": ["init_app", "__init__"],
            "releases": ["1.0.0"],
            "note": "Planted fixture row for B(2) table-match and unpinned-version tests.",
        }
    ],
}


def base_decl(
    cid,
    *,
    app_roots=None,
    app_objects=None,
    guards=None,
    public_routes=None,
    libraries=None,
    session_identity_key="member",
    machinery=None,
    factory_external_call_conditions=None,
):
    libs = [
        {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
        {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
    ]
    if libraries is not None:
        libs = libraries
    d = {
        "id": cid,
        "schema": "assure.python-auth.declaration/v1",
        "language": "python",
        "idiom": "flask-session-decorator",
        "interpreter_release": INTERPRETER,
        "app_roots": app_roots if app_roots is not None else ["flaskr"],
        "app_objects": app_objects if app_objects is not None else [
            {"module": "flaskr", "name": "app", "factory": "create_app"}
        ],
        "registrations_complete": True,
        "libraries": libs,
        "session_identity_key": session_identity_key,
        "session_state_keys": [],
        "guards": guards if guards is not None else [
            {
                "decorator": "members_only",
                "definition": "flaskr.items.members_only",
                "requires": "session_key_present",
                "key": "member",
            }
        ],
        "identity_writers": [],
        "elevation_writers": [],
        "signout_views": [],
        "public_routes": public_routes if public_routes is not None else [],
        "simulation": True,
        "physical_validation": False,
        "self_approved": False,
        "release_allowed": False,
        "execution_authorized": False,
        "hardware_authorized": False,
        "industrial_release_authorized": False,
    }
    if machinery is not None:
        d["machinery"] = machinery
    if factory_external_call_conditions is not None:
        d["factory_external_call_conditions"] = factory_external_call_conditions
    return d


def case(
    name,
    wf_id,
    what,
    files,
    decl,
    expected_word,
    *,
    answer_word=None,
    required_gaps=None,
    expect_stated=None,
    expect_answer_item=None,
    decl_refused=False,
    inert_overlay=False,
    red_on_main=True,
):
    f = dict(files)
    f.setdefault("requirements.txt", REQ_TXT)
    return {
        "name": name,
        "wf_id": wf_id,
        "what": what,
        "files": f,
        "decl": decl,
        "expected": {
            "wf_id": wf_id,
            "claim_word": expected_word,
            "answer_word": answer_word,
            "required_gaps": required_gaps or [],
            "expect_stated": expect_stated,
            "expect_answer_item": expect_answer_item,
            "decl_refused": decl_refused,
            "inert_overlay": inert_overlay,
            "red_on_main": red_on_main,
        },
    }


def build_cases():
    out = []

    # ── Group 1: Admitted Positive & Failure Cases (WF-01..WF-14c, WF-14a retired) ──

    out.append(case(
        "WF-01-basic-factory-bp-holds", "WF-01",
        "Basic create_app() registering guarded items_bp with url_prefix='/items': holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-01", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-02-basic-factory-bp-fails", "WF-02",
        "Basic create_app() registering items_bp with unguarded /internal route: disproven (fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP,
        },
        base_decl("wf-02", guards=[], machinery="as_sent"),
        "disproven", answer_word="fails",
    ))

    out.append(case(
        "WF-03a-optional-param-docstring-holds", "WF-03",
        "create_app(test_config=None) with str docstring and instance_relative_config=True: holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(test_config=None):\n"
                "    \"Build the application.\"\n"
                "    app = Flask(__name__, static_folder=None, instance_relative_config=True)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-03a", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-03b-optional-param-docstring-fails", "WF-03",
        "create_app(test_config=None) with str docstring and unguarded view: disproven (fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(test_config=None):\n"
                "    \"Build the application.\"\n"
                "    app = Flask(__name__, static_folder=None, instance_relative_config=True)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP,
        },
        base_decl("wf-03b", guards=[], machinery="as_sent"),
        "disproven", answer_word="fails",
    ))

    out.append(case(
        "WF-04a-make-app-arm1-holds", "WF-04",
        "make_app() with no sibling create_app (Arm 1): holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def make_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-04a",
            app_objects=[{"module": "flaskr", "name": "app", "factory": "make_app"}],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-04b-required-param-factory-args-holds", "WF-04",
        "Required-parameter make_service(mode) declared with factory_args=['prod'] (Arm 2): holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def make_service(mode):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config[\"MODE\"] = mode\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n\napp = make_service('prod')\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-04b",
            app_objects=[{"module": "flaskr", "name": "app", "factory": "make_service", "factory_args": ["prod"]}],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-04c-conditional-reg-refused", "WF-04",
        "make_service(mode) conditionally registering extra_bp: refused flask.factory_conditional_registration.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def make_service(mode):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if mode == \"x\":\n"
                "        app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n\napp = make_service('prod')\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-04c",
            app_objects=[{"module": "flaskr", "name": "app", "factory": "make_service", "factory_args": ["prod"]}],
        ),
        "not_established", required_gaps=["flask.factory_conditional_registration"],
    ))

    out.append(case(
        "WF-05-post-flask-imports-and-repo-config", "WF-05",
        "Post-Flask repo import, clean RepoConfig MRO from_object, and non-sensitive config subscript: holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .cfg import RepoConfig\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config.from_object(RepoConfig)\n"
                "    app.config[\"CUSTOM_KEY\"] = 1\n"
                "    from . import items\n"
                "    app.register_blueprint(items.items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/cfg.py": (
                "class BaseConfig:\n"
                "    APP_TITLE = \"demo\"\n\n\n"
                "class RepoConfig(BaseConfig):\n"
                "    PAGE_SIZE = 20\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-05", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-06-nonrouting-setup-and-census-hooks", "WF-06",
        "Admitted non-routing Flask setup (cli, jinja_env.filters, logger, extensions, custom attr) + clean M2 hooks: holds.",
        {
            "flaskr/__init__.py": (
                "import logging\n"
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def init_cmd():\n"
                "    return None\n\n\n"
                "def fmt_tag(v):\n"
                "    return str(v)\n\n\n"
                "def make_obj():\n"
                "    return {}\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.cli.add_command(init_cmd)\n"
                "    app.jinja_env.filters[\"f\"] = fmt_tag\n"
                "    app.logger.setLevel(logging.INFO)\n"
                "    app.extensions[\"k\"] = \"v\"\n"
                "    app.custom_client = make_obj()\n\n"
                "    @app.errorhandler(404)\n"
                "    def not_found(err):\n"
                "        return \"missing\", 404\n\n"
                "    @app.context_processor\n"
                "    def inject_flag():\n"
                "        return {\"flag\": True}\n\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-06", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-07a-direct-route-add-url-rule-holds", "WF-07",
        "Direct @app.route('/hello') and app.add_url_rule('/', endpoint='index', view_func=guarded_idx) beside items_bp: holds.",
        {
            "flaskr/__init__.py": (
                "import functools\n"
                "from flask import Flask, abort, session\n"
                "from .items import items_bp\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@members_only\n"
                "def guarded_idx():\n"
                "    return \"home\"\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n\n"
                "    @app.route(\"/hello\")\n"
                "    @members_only\n"
                "    def hello():\n"
                "        return \"hi\"\n\n"
                "    app.add_url_rule(\"/\", endpoint=\"index\", view_func=guarded_idx)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-07a",
            guards=[
                {"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"},
                {"decorator": "members_only", "definition": "flaskr.items.members_only", "requires": "session_key_present", "key": "member"},
            ],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-07b-direct-route-fails", "WF-07",
        "Direct unguarded @app.route('/hello') inside factory: disproven (fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n\n"
                "    @app.route(\"/hello\")\n"
                "    def hello():\n"
                "        return \"hi\"\n\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP,
        },
        base_decl("wf-07b", guards=[], machinery="as_sent"),
        "disproven", answer_word="fails",
    ))

    out.append(case(
        "WF-08a-same-mod-and-repo-helper-holds", "WF-08",
        "Same-module helper, repo routes.init_app(app), and db.init_app(app) calling app.teardown_appcontext(close_db): holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from . import db, routes\n"
                "from .items import items_bp\n\n\n"
                "def register_blueprints(app):\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    register_blueprints(app)\n"
                "    routes.init_app(app)\n"
                "    db.init_app(app)\n"
                "    return app\n"
            ),
            "flaskr/db.py": (
                "def close_db(err=None):\n"
                "    return None\n\n\n"
                "def init_db_cmd():\n"
                "    return None\n\n\n"
                "def init_app(app):\n"
                "    app.teardown_appcontext(close_db)\n"
                "    app.cli.add_command(init_db_cmd)\n"
            ),
            "flaskr/routes.py": (
                "import functools\n"
                "from flask import Blueprint, abort, session\n\n"
                "extra_bp = Blueprint(\"extra\", __name__)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@extra_bp.route(\"/status\")\n"
                "@members_only\n"
                "def status():\n"
                "    return \"ok\"\n\n\n"
                "def init_app(app):\n"
                "    app.register_blueprint(extra_bp, url_prefix=\"/extra\")\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-08a",
            guards=[
                {"decorator": "members_only", "definition": "flaskr.items.members_only", "requires": "session_key_present", "key": "member"},
                {"decorator": "members_only", "definition": "flaskr.routes.members_only", "requires": "session_key_present", "key": "member"},
            ],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-08b-helper-bp-fails", "WF-08",
        "Repo helper registering blueprint with unguarded view: disproven (fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from . import routes\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    routes.init_app(app)\n"
                "    return app\n"
            ),
            "flaskr/routes.py": (
                "from flask import Blueprint\n\n"
                "extra_bp = Blueprint(\"extra\", __name__)\n\n\n"
                "@extra_bp.route(\"/open\")\n"
                "def open_view():\n"
                "    return \"open\"\n\n\n"
                "def init_app(app):\n"
                "    app.register_blueprint(extra_bp, url_prefix=\"/extra\")\n"
            ),
        },
        base_decl("wf-08b", guards=[], machinery="as_sent"),
        "disproven", answer_word="fails",
    ))

    out.append(case(
        "WF-09a-nonrouting-cf-holds", "WF-09",
        "Pure non-routing if/else config and app.debug logging + for loop local setup: holds.",
        {
            "flaskr/__init__.py": (
                "import logging\n"
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(flag=True):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if flag:\n"
                "        app.config[\"A\"] = 1\n"
                "    else:\n"
                "        app.config[\"A\"] = 2\n"
                "    if not app.debug:\n"
                "        app.logger.setLevel(logging.WARNING)\n"
                "    names = []\n"
                "    for d in (\"a\", \"b\"):\n"
                "        names.append(d)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-09a", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-09b-ext-config-pyfile-refused", "WF-09",
        "if test_config is None: app.config.from_pyfile('cfg.py', silent=True): refused flask.factory_external_config_unread.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(test_config=None):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if test_config is None:\n"
                "        app.config.from_pyfile(\"cfg.py\", silent=True)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-09b"),
        "not_established", required_gaps=["flask.factory_external_config_unread"],
    ))

    wf10_files = {
        "flaskr/__init__.py": (
            "from flask import Flask\n"
            "from .api import api_bp\n\n\n"
            "def create_app():\n"
            "    app = Flask(__name__, static_folder=None)\n"
            "    app.register_blueprint(api_bp, url_prefix=\"/v2/\")\n"
            "    return app\n"
        ),
        "flaskr/api.py": (
            "import functools\n"
            "from flask import Blueprint, abort, session\n\n"
            "api_bp = Blueprint(\"api\", __name__, url_prefix=\"/v1/\")\n\n\n"
            + GUARD_SNIPPET + "\n\n"
            "@api_bp.route(\"/users\")\n"
            "def users():\n"
            "    return \"users\"\n\n\n"
            "@api_bp.route(\"\")\n"
            "@members_only\n"
            "def root():\n"
            "    return \"root\"\n"
        ),
    }
    out.append(case(
        "WF-10a-prefix-override-empty-rule-holds", "WF-10",
        "register_blueprint url_prefix='/v2/' overrides bp url_prefix='/v1/' with empty rule '': public /v2/users holds.",
        wf10_files,
        base_decl(
            "wf-10a",
            guards=[{"decorator": "members_only", "definition": "flaskr.api.members_only", "requires": "session_key_present", "key": "member"}],
            public_routes=[{"method": "GET", "path": "/v2/users"}],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    wf10b_files = {
        "flaskr/__init__.py": wf10_files["flaskr/__init__.py"],
        "flaskr/api.py": (
            "from flask import Blueprint\n\n"
            "api_bp = Blueprint(\"api\", __name__, url_prefix=\"/v1/\")\n\n\n"
            "@api_bp.route(\"/users\")\n"
            "def users():\n"
            "    return \"users\"\n"
        ),
    }
    out.append(case(
        "WF-10b-prefix-override-fails", "WF-10",
        "Same prefix override listing stale /v1/users as public (closed reach, machinery as_sent): disproven (fails) on /v2/users.",
        wf10b_files,
        base_decl(
            "wf-10b",
            guards=[],
            public_routes=[{"method": "GET", "path": "/v1/users"}],
            machinery="as_sent",
        ),
        "disproven", answer_word="fails",
    ))

    wf11_files = {
        "flaskr/__init__.py": (
            "from flask import Flask\n"
            "from .api import api_bp\n\n\n"
            "def create_app():\n"
            "    app = Flask(__name__, static_folder=None)\n"
            "    app.register_blueprint(api_bp, url_prefix=None)\n"
            "    return app\n"
        ),
        "flaskr/api.py": (
            "import functools\n"
            "from flask import Blueprint, abort, session\n\n"
            "api_bp = Blueprint(\"api\", __name__, url_prefix=\"/v1\")\n\n\n"
            + GUARD_SNIPPET + "\n\n"
            "@api_bp.route(\"/ping\")\n"
            "def ping():\n"
            "    return \"pong\"\n\n\n"
            "@api_bp.route(\"/secret\")\n"
            "@members_only\n"
            "def secret():\n"
            "    return \"secret\"\n"
        ),
    }
    out.append(case(
        "WF-11a-bp-own-prefix-fallback-holds", "WF-11",
        "register_blueprint(api_bp, url_prefix=None) falls back to bp own url_prefix='/v1': public /v1/ping beside guarded /v1/secret holds.",
        wf11_files,
        base_decl(
            "wf-11a",
            guards=[{"decorator": "members_only", "definition": "flaskr.api.members_only", "requires": "session_key_present", "key": "member"}],
            public_routes=[{"method": "GET", "path": "/v1/ping"}],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    wf11b_files = {
        "flaskr/__init__.py": wf11_files["flaskr/__init__.py"],
        "flaskr/api.py": (
            "from flask import Blueprint\n\n"
            "api_bp = Blueprint(\"api\", __name__, url_prefix=\"/v1\")\n\n\n"
            "@api_bp.route(\"/ping\")\n"
            "def ping():\n"
            "    return \"pong\"\n"
        ),
    }
    out.append(case(
        "WF-11b-bp-own-prefix-fallback-fails", "WF-11",
        "Same bp own prefix fallback with /v1/ping unlisted (closed reach, machinery as_sent): disproven (fails).",
        wf11b_files,
        base_decl(
            "wf-11b",
            guards=[],
            public_routes=[],
            machinery="as_sent",
        ),
        "disproven", answer_word="fails",
    ))

    out.append(case(
        "WF-12-unregistered-orphan-bp-holds", "WF-12",
        "Repo defines unguarded orphan_bp beside guarded items_bp; factory registers only items_bp: holds (no false fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/orphan.py": (
                "from flask import Blueprint\n\n"
                "orphan_bp = Blueprint(\"orphan\", __name__)\n\n\n"
                "@orphan_bp.route(\"/debug\")\n"
                "def debug_view():\n"
                "    return \"debug\"\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-12", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-13-bp-methods-auto-options-holds", "WF-13",
        "Blueprint @bp.post('/submit') and @bp.route('/info', methods=['get']) (lowercase normalized): holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": (
                "import functools\n"
                "from flask import Blueprint, abort, session\n\n"
                "items_bp = Blueprint(\"items\", __name__)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@items_bp.post(\"/submit\")\n"
                "@members_only\n"
                "def submit():\n"
                "    return \"ok\"\n\n\n"
                "@items_bp.route(\"/info\", methods=[\"get\"])\n"
                "@members_only\n"
                "def info():\n"
                "    return \"info\"\n"
            ),
        },
        base_decl("wf-13", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    # WF-14b: pinned inert-table extension call.

    out.append(case(
        "WF-14b-ext-call-arm-b-tabled-holds", "WF-14b",
        "B(2) standalone pinned inert-table extension demo_inert.init_app(app) with lock_locator: holds.",
        {
            "requirements.txt": REQ_TXT + "demo_inert==1.0.0\n",
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from demo_inert import DemoInert\n"
                "from .items import items_bp\n\n"
                "inert = DemoInert()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    inert.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-14b",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                {"name": "demo_inert", "version": "1.0.0", "lock_locator": "requirements.txt:3"},
            ],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery", inert_overlay=True,
    ))

    wf14c_src = {
        "flaskr/__init__.py": (
            "from flask import Flask\n"
            "import other_ext\n"
            "from .items import items_bp\n\n\n"
            "def create_app():\n"
            "    app = Flask(__name__, static_folder=None)\n"
            "    other_ext.init_app(app)\n"
            "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
            "    return app\n"
        ),
        "flaskr/items.py": BASE_ITEMS_BP,
    }
    wf14c_libs = [
        {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
        {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
        "other_ext",
    ]
    out.append(case(
        "WF-14c-a-b3-unstated", "WF-14c",
        "B(3) unlisted standalone other_ext.init_app(app) without declaration condition: not_established (factory_external_call_not_stated).",
        wf14c_src,
        base_decl("wf-14c-a", libraries=wf14c_libs),
        "not_established",
        answer_word="factory_external_call_not_stated",
        expect_stated=[],
        expect_answer_item="factory_external_call_not_stated",
    ))

    wf14cb_line = next(i for i, ln in enumerate(wf14c_src["flaskr/__init__.py"].split("\n"), 1) if ln.strip() == "other_ext.init_app(app)")
    assert wf14cb_line == 8, f"expected line 8, got {wf14cb_line}"
    out.append(case(
        "WF-14c-b-b3-stated-holds", "WF-14c",
        "B(3) unlisted standalone other_ext.init_app(app) stated in factory_external_call_conditions with machinery as_sent: holds_on_stated_machinery_and_factory_calls.",
        wf14c_src,
        base_decl(
            "wf-14c-b",
            libraries=wf14c_libs,
            machinery="as_sent",
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:8", "callee": "other_ext.init_app", "effect": "no_routing_hook_or_guard_effect"}
            ],
        ),
        "holds",
        answer_word="holds_on_stated_machinery_and_factory_calls",
        expect_stated=[{"subject": "stated_factory_external_calls", "text": "flaskr/__init__.py:8 other_ext.init_app"}],
        expect_answer_item="stated_machinery_and_factory_calls",
    ))

    out.append(case(
        "WF-14c-c-b3-stated-and-machinery-holds", "WF-14c",
        "B(3) stated call beside an outside reach opener with machinery: as_sent: holds_on_stated_machinery_and_factory_calls.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "import other_ext\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    other_ext.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": (
                "import functools\n"
                "import metrics_lib\n"
                "from flask import Blueprint, abort, request, session\n\n"
                "items_bp = Blueprint(\"items\", __name__)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@items_bp.route(\"/list\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    metrics_lib.record(request)\n"
                "    return \"items\"\n"
            ),
        },
        base_decl(
            "wf-14c-c",
            libraries=wf14c_libs + ["metrics_lib"],
            machinery="as_sent",
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:8", "callee": "other_ext.init_app", "effect": "no_routing_hook_or_guard_effect"}
            ],
        ),
        "holds",
        answer_word="holds_on_stated_machinery_and_factory_calls",
        expect_stated=[{"subject": "stated_factory_external_calls", "text": "flaskr/__init__.py:8 other_ext.init_app"}],
        expect_answer_item="stated_machinery_and_factory_calls",
    ))

    # ── Group 2: Soundness & Boundary Refusal Cases (WF-15..WF-48) ──

    out.append(case(
        "WF-15-top-level-app-shadows-factory", "WF-15",
        "Top-level Flask instance shadows create_app(): refused flask.factory_shadowed_by_app (never holds).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n"
                "app = Flask(__name__, static_folder=None)\n\n\n"
                "@app.route(\"/admin\")\n"
                "def admin():\n"
                "    return \"admin\"\n\n\n"
                "def create_app():\n"
                "    a = Flask(__name__, static_folder=None)\n"
                "    a.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return a\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-15"),
        "not_established", required_gaps=["flask.factory_shadowed_by_app"],
    ))

    out.append(case(
        "WF-16a-module-dunder-getattr", "WF-16",
        "Factory module defines top-level __getattr__: refused flask.module_dunder_unread.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def __getattr__(name):\n"
                "    raise AttributeError(name)\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-16a"),
        "not_established", required_gaps=["flask.module_dunder_unread"],
    ))

    out.append(case(
        "WF-16b-module-dunder-dir", "WF-16",
        "Factory module defines top-level __dir__: refused flask.module_dunder_unread.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def __dir__():\n"
                "    return [\"create_app\"]\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-16b"),
        "not_established", required_gaps=["flask.module_dunder_unread"],
    ))

    out.append(case(
        "WF-17a-required-param-unbound", "WF-17",
        "Factory create_app(config_name) without factory_args: refused flask.factory_required_param_unbound.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(config_name):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-17a", machinery="as_sent"),
        "not_established", required_gaps=["flask.factory_required_param_unbound"],
    ))

    out.append(case(
        "WF-17b-non-literal-default", "WF-17",
        "Factory parameter default is a call make_default(): refused flask.factory_non_literal_default.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def make_default():\n"
                "    return \"dev\"\n\n\n"
                "def create_app(mode=make_default()):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-17b"),
        "not_established", required_gaps=["flask.factory_non_literal_default"],
    ))

    out.append(case(
        "WF-18a-conditional-register-bp", "WF-18",
        "if flag: app.register_blueprint(items_bp): refused flask.factory_conditional_registration.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(flag=True):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if flag:\n"
                "        app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-18a"),
        "not_established", required_gaps=["flask.factory_conditional_registration"],
    ))

    out.append(case(
        "WF-18b-loop-register-bp", "WF-18",
        "for bp in (items_bp,): app.register_blueprint(bp): refused flask.factory_conditional_registration.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    for bp in (items_bp,):\n"
                "        app.register_blueprint(bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-18b"),
        "not_established", required_gaps=["flask.factory_conditional_registration"],
    ))

    out.append(case(
        "WF-19-dynamic-prefix-register-bp", "WF-19",
        "app.register_blueprint(items_bp, url_prefix=app.config['WEB_ADMIN']): refused flask.factory_non_literal_prefix.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config[\"WEB_ADMIN\"] = \"/items\"\n"
                "    app.register_blueprint(items_bp, url_prefix=app.config[\"WEB_ADMIN\"])\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-19"),
        "not_established", required_gaps=["flask.factory_non_literal_prefix"],
    ))

    out.append(case(
        "WF-20-dynamic-plugin-hook-bp", "WF-20",
        "pluggy plugin manager hook receiving app: refused flask.factory_extension_active.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "import pluggy\n"
                "from .items import items_bp\n\n"
                "pm = pluggy.PluginManager(\"app\")\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    pm.hook.load_blueprints(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-20", libraries=[
            {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
            {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
            "pluggy",
        ]),
        "not_established", required_gaps=["flask.factory_extension_active"],
    ))

    out.append(case(
        "WF-21-wsgi-app-wrap", "WF-21",
        "app.wsgi_app = WhiteNoise(app.wsgi_app): refused flask.factory_reserved_attr_write.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from whitenoise import WhiteNoise\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.wsgi_app = WhiteNoise(app.wsgi_app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-21", libraries=[
            {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
            {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
            "whitenoise",
        ]),
        "not_established", required_gaps=["flask.factory_reserved_attr_write"],
    ))

    out.append(case(
        "WF-22-routing-active-extension", "WF-22",
        "Known-active B(1) extension toolbar.init_app(app): refused flask.factory_extension_active.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from flask_debugtoolbar import DebugToolbarExtension\n"
                "from .items import items_bp\n\n"
                "toolbar = DebugToolbarExtension()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    toolbar.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-22", libraries=[
            {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
            {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
            "flask_debugtoolbar",
        ]),
        "not_established", required_gaps=["flask.factory_extension_active"],
    ))

    out.append(case(
        "WF-23-sensitive-config-subscript", "WF-23",
        "app.config['PROVIDE_AUTOMATIC_OPTIONS'] = False: refused flask.factory_sensitive_config_write.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config[\"PROVIDE_AUTOMATIC_OPTIONS\"] = False\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-23"),
        "not_established", required_gaps=["flask.factory_sensitive_config_write"],
    ))

    out.append(case(
        "WF-24-duplicate-bp-registration", "WF-24",
        "app.register_blueprint(items_bp) called twice: refused flask.factory_duplicate_bp.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, name=\"a\", url_prefix=\"/a\")\n"
                "    app.register_blueprint(items_bp, name=\"b\", url_prefix=\"/b\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-24"),
        "not_established", required_gaps=["flask.factory_duplicate_bp"],
    ))

    out.append(case(
        "WF-25-nested-bp-registration", "WF-25",
        "parent_bp.register_blueprint(child_bp, url_prefix='/sub'): refused flask.factory_nested_bp.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import parent_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(parent_bp, url_prefix=\"/p\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": (
                "import functools\n"
                "from flask import Blueprint, abort, session\n\n"
                "parent_bp = Blueprint(\"parent\", __name__)\n"
                "child_bp = Blueprint(\"child\", __name__)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@child_bp.route(\"/list\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    return \"items\"\n\n\n"
                "parent_bp.register_blueprint(child_bp, url_prefix=\"/sub\")\n"
            ),
        },
        base_decl("wf-25"),
        "not_established", required_gaps=["flask.factory_nested_bp"],
    ))

    out.append(case(
        "WF-26-bp-static-folder-set", "WF-26",
        "Blueprint with static_folder='static' registered in factory: refused flask.factory_bp_static_folder.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP.replace(
                'Blueprint("items", __name__)',
                'Blueprint("items", __name__, static_folder="static")',
            ),
        },
        base_decl("wf-26"),
        "not_established", required_gaps=["flask.factory_bp_static_folder"],
    ))

    out.append(case(
        "WF-27-bp-before-request-hook", "WF-27",
        "Blueprint @items_bp.before_request hook: census marks pre_view non-none (not_established).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP + "\n\n@items_bp.before_request\ndef prep():\n    session[\"member\"] = \"guest\"\n",
        },
        base_decl("wf-27"),
        "not_established", red_on_main=False,
    ))

    out.append(case(
        "WF-28-late-route-after-registration", "WF-28",
        "Route added to bp after app.register_blueprint(bp): refused flask.factory_setup_after_registration.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n\n"
                "    @items_bp.route(\"/late\")\n"
                "    def late():\n"
                "        return \"late\"\n\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-28"),
        "not_established", required_gaps=["flask.factory_setup_after_registration"],
    ))

    out.append(case(
        "WF-29a-two-flask", "WF-29",
        "Two Flask(...) constructions in factory: refused flask.factory_multiple_apps.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    a = Flask(__name__, static_folder=None)\n"
                "    b = Flask(__name__, static_folder=None)\n"
                "    a.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return b\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-29a"),
        "not_established", required_gaps=["flask.factory_multiple_apps"],
    ))

    out.append(case(
        "WF-29b-wrong-return", "WF-29",
        "Factory returns call make_other() instead of bare A: refused flask.factory_return_unbound.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n\n\n"
                "def make_other():\n"
                "    return Flask(__name__, static_folder=None)\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    return make_other()\n"
            ),
        },
        base_decl("wf-29b", guards=[]),
        "not_established", required_gaps=["flask.factory_return_unbound"],
    ))

    out.append(case(
        "WF-30a-side-effect-import-body", "WF-30",
        "In-body import of repo module with __getattr__: refused flask.factory_import_side_effect.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    from . import side_mod\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/side_mod.py": "def __getattr__(name):\n    raise AttributeError(name)\n",
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-30a"),
        "not_established", required_gaps=["flask.factory_import_side_effect"],
    ))

    out.append(case(
        "WF-30b-side-effect-import-top", "WF-30",
        "Module-top-level import of repo module with __getattr__: refused flask.factory_import_side_effect.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from . import side_mod\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/side_mod.py": "def __getattr__(name):\n    raise AttributeError(name)\n",
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-30b"),
        "not_established", required_gaps=["flask.factory_import_side_effect"],
    ))

    out.append(case(
        "WF-31-with-app-context-current-app", "WF-31",
        "with app.app_context(): inside factory: refused flask.factory_with_app_context_unread.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def setup():\n"
                "    return None\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    with app.app_context():\n"
                "        setup()\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-31"),
        "not_established", required_gaps=["flask.factory_with_app_context_unread"],
    ))

    out.append(case(
        "WF-32-bp-record-and-deferred-before-reg", "WF-32",
        "items_bp.record(fn) before registration: refused flask.factory_bp_mutated.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP + "\n\ndef hook(state):\n    return None\n\nitems_bp.record(hook)\n",
        },
        base_decl("wf-32"),
        "not_established", required_gaps=["flask.factory_bp_mutated"],
    ))

    out.append(case(
        "WF-33-bp-ext-and-post-init-mut", "WF-33",
        "Post-init mutation items_bp.url_prefix = '/other': refused flask.factory_bp_mutated.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP + "\nitems_bp.url_prefix = \"/other\"\n",
        },
        base_decl("wf-33"),
        "not_established", required_gaps=["flask.factory_bp_mutated"],
    ))

    out.append(case(
        "WF-34-omitted-flask-and-scaffold-attrs", "WF-34",
        "Writing reserved Scaffold attribute app.view_functions = {}: refused flask.factory_reserved_attr_write.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.view_functions = {}\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-34"),
        "not_established", required_gaps=["flask.factory_reserved_attr_write"],
    ))

    out.append(case(
        "WF-35-after-request-writes-session", "WF-35",
        "@app.after_request inside factory writes session['member']: census e2a (not_established, never holds).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask, session\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n\n"
                "    @app.after_request\n"
                "    def stamp(resp):\n"
                "        session[\"member\"] = \"forced\"\n"
                "        return resp\n\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-35"),
        "not_established", answer_word="guard_form_outside_subset", red_on_main=False,
    ))

    out.append(case(
        "WF-36-app-alias-subobj-and-expr-escape", "WF-36",
        "Aliasing sub-object cfg = app.config: refused flask.factory_app_escape.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    cfg = app.config\n"
                "    cfg[\"LOGIN_DISABLED\"] = True\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-36"),
        "not_established", required_gaps=["flask.factory_app_escape"],
    ))

    out.append(case(
        "WF-37a-ext-config-mro-sensitive", "WF-37",
        "from_object(Prod) where base class sets LOGIN_DISABLED = True: refused flask.factory_sensitive_config_write.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .cfg import Prod\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config.from_object(Prod)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/cfg.py": (
                "class Base:\n"
                "    LOGIN_DISABLED = True\n\n\n"
                "class Prod(Base):\n"
                "    APP_NAME = \"prod\"\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-37a"),
        "not_established", required_gaps=["flask.factory_sensitive_config_write"],
    ))

    out.append(case(
        "WF-37b-config-dict-mutator", "WF-37",
        "app.config.clear(): refused flask.factory_app_escape.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.config.clear()\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-37b"),
        "not_established", required_gaps=["flask.factory_app_escape"],
    ))

    out.append(case(
        "WF-38-app-static-and-pathlike-ctor", "WF-38",
        "Flask(__name__, static_url_path=''): refused flask.factory_unadmitted_ctor_arg.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_url_path=\"\")\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-38"),
        "not_established", required_gaps=["flask.factory_unadmitted_ctor_arg"],
    ))

    out.append(case(
        "WF-39-conditional-import-and-hook", "WF-39",
        "if flag: from . import extra_views: refused flask.factory_conditional_import_or_hook.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app(flag=True):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if flag:\n"
                "        from . import extra_views\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/extra_views.py": "X = 1\n",
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-39"),
        "not_established", required_gaps=["flask.factory_conditional_import_or_hook"],
    ))

    out.append(case(
        "WF-40a-bp-dyn-prefix", "WF-40",
        "Blueprint('items', __name__, url_prefix=dyn_var): refused flask.factory_non_literal_prefix.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp)\n"
                "    return app\n"
            ),
            "flaskr/items.py": (
                "import functools\n"
                "from flask import Blueprint, abort, session\n\n"
                "dyn_var = \"/items\"\n"
                "items_bp = Blueprint(\"items\", __name__, url_prefix=dyn_var)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@items_bp.route(\"/list\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    return \"items\"\n"
            ),
        },
        base_decl("wf-40a"),
        "not_established", required_gaps=["flask.factory_non_literal_prefix"],
    ))

    out.append(case(
        "WF-40b-dotted-bp-name", "WF-40",
        "app.register_blueprint(items_bp, name='a.b'): refused flask.factory_dotted_name_or_endpoint.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, name=\"a.b\", url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-40b"),
        "not_established", required_gaps=["flask.factory_dotted_name_or_endpoint"],
    ))

    out.append(case(
        "WF-40c-dotted-endpoint", "WF-40",
        "app.add_url_rule('/x', endpoint='bp.x', view_func=guarded): refused flask.factory_dotted_name_or_endpoint.",
        {
            "flaskr/__init__.py": (
                "import functools\n"
                "from flask import Flask, abort, session\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@members_only\n"
                "def guarded():\n"
                "    return \"ok\"\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.add_url_rule(\"/x\", endpoint=\"bp.x\", view_func=guarded)\n"
                "    return app\n"
            ),
        },
        base_decl("wf-40c", guards=[
            {"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"},
        ]),
        "not_established", required_gaps=["flask.factory_dotted_name_or_endpoint"],
    ))

    out.append(case(
        "WF-40d-add-url-rule-4th-pos", "WF-40",
        "app.add_url_rule('/admin', 'admin', guarded, False) (4th positional provide_automatic_options): refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                "import functools\n"
                "from flask import Flask, abort, session\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@members_only\n"
                "def guarded():\n"
                "    return \"ok\"\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.add_url_rule(\"/admin\", \"admin\", guarded, False)\n"
                "    return app\n"
            ),
        },
        base_decl("wf-40d", guards=[
            {"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"},
        ]),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-40e-bp-3rd-pos", "WF-40",
        "Blueprint('items', __name__, 'static') (3rd positional arg): refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP.replace(
                'Blueprint("items", __name__)',
                'Blueprint("items", __name__, "static")',
            ),
        },
        base_decl("wf-40e"),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-40g-bp-add-url-rule-4th-pos", "WF-40",
        "items_bp.add_url_rule('/admin', 'admin', guarded, False): refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP + (
                "\n\n@members_only\ndef guarded():\n    return \"ok\"\n\n"
                "items_bp.add_url_rule(\"/admin\", \"admin\", guarded, False)\n"
            ),
        },
        base_decl("wf-40g"),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-41a-sibling-create-app", "WF-41",
        "Module defines unguarded create_app() beside declared make_app(): refused flask.factory_shadowed_by_create_app.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n\n"
                "    @app.route(\"/open\")\n"
                "    def open_v():\n"
                "        return \"open\"\n\n"
                "    return app\n\n\n"
                "def make_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-41a", app_objects=[{"module": "flaskr", "name": "app", "factory": "make_app"}]),
        "not_established", required_gaps=["flask.factory_shadowed_by_create_app"],
    ))

    out.append(case(
        "WF-41b-imported-app", "WF-41",
        "Top-level imported Flask app beside create_app(): refused flask.factory_shadowed_by_app.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .other import app\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    a = Flask(__name__, static_folder=None)\n"
                "    a.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return a\n"
            ),
            "flaskr/other.py": "from flask import Flask\napp = Flask(__name__, static_folder=None)\n",
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-41b"),
        "not_established", required_gaps=["flask.factory_shadowed_by_app"],
    ))

    out.append(case(
        "WF-42a-helper-diamond", "WF-42",
        "Diamond helper call graph h1(app); h2(app) both calling h3(p): refused flask.factory_helper_diamond_or_global.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def h3(p):\n"
                "    p.config[\"X\"] = 1\n\n\n"
                "def h1(p):\n"
                "    h3(p)\n\n\n"
                "def h2(p):\n"
                "    h3(p)\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    h1(app)\n"
                "    h2(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-42a"),
        "not_established", required_gaps=["flask.factory_helper_diamond_or_global"],
    ))

    out.append(case(
        "WF-42b-helper-global", "WF-42",
        "Helper containing global declaration: refused flask.factory_helper_diamond_or_global.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n"
                "STATE = 0\n\n\n"
                "def helper(p):\n"
                "    global STATE\n"
                "    STATE = 1\n"
                "    p.config[\"X\"] = 1\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    helper(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-42b"),
        "not_established", required_gaps=["flask.factory_helper_diamond_or_global"],
    ))

    out.append(case(
        "WF-43a-b2-unpinned-version", "WF-43",
        "B(2) inert-table package demo_inert without pinned version/lock_locator: refused flask.factory_extension_version_unpinned_or_unlisted (never falls through to B(3)).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from demo_inert import DemoInert\n"
                "from .items import items_bp\n\n"
                "inert = DemoInert()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    inert.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-43a",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "demo_inert",
            ],
        ),
        "not_established",
        required_gaps=["flask.factory_extension_version_unpinned_or_unlisted"],
        inert_overlay=True,
    ))

    out.append(case(
        "WF-43b-rhs-ext-assign", "WF-43",
        "Non-standalone RHS assignment app.mail = Mail(app): refused flask.factory_app_escape.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from other_ext import Mail\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.mail = Mail(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-43b", libraries=wf14c_libs),
        "not_established", required_gaps=["flask.factory_app_escape"],
    ))

    out.append(case(
        "WF-43c-add-url-rule-missing-vf", "WF-43",
        "app.add_url_rule('/', endpoint='index') missing view_func: refused flask.factory_add_url_rule_missing_view_func.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.add_url_rule(\"/\", endpoint=\"index\")\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-43c"),
        "not_established", required_gaps=["flask.factory_add_url_rule_missing_view_func"],
    ))

    out.append(case(
        "WF-44-route-forbidden-kwargs-and-vf-attrs", "WF-44",
        "@app.get('/x', methods=['POST']) (forbidden methods= on shorthand): refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                "import functools\n"
                "from flask import Flask, abort, session\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n\n"
                "    @app.get(\"/x\", methods=[\"POST\"])\n"
                "    @members_only\n"
                "    def view_x():\n"
                "        return \"x\"\n\n"
                "    return app\n"
            ),
        },
        base_decl("wf-44", guards=[
            {"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"},
        ]),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-45a-bp-subclass", "WF-45",
        "Subclass class CustomBP(Blueprint) registered in factory: refused flask.factory_bp_mutated.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": (
                "import functools\n"
                "from flask import Blueprint, abort, session\n\n\n"
                "class CustomBP(Blueprint):\n"
                "    pass\n\n\n"
                "items_bp = CustomBP(\"items\", __name__)\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@items_bp.route(\"/list\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    return \"items\"\n"
            ),
        },
        base_decl("wf-45a"),
        "not_established", required_gaps=["flask.factory_bp_mutated"],
    ))

    out.append(case(
        "WF-45b-bp-forbidden-kwargs", "WF-45",
        "Blueprint('items', __name__, subdomain='admin'): refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP.replace(
                'Blueprint("items", __name__)',
                'Blueprint("items", __name__, subdomain="admin")',
            ),
        },
        base_decl("wf-45b"),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-46a-multifile-bp-holds", "WF-46",
        "Admitted multi-file blueprint: api_bp.py binds bp; api_routes.py imports bp and decorates guarded route; app_factory.py registers bp: holds.",
        {
            "app_factory.py": (
                "from flask import Flask\n"
                "from api_bp import bp\n"
                "import api_routes\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(bp, url_prefix=\"/api\")\n"
                "    return app\n"
            ),
            "api_bp.py": "from flask import Blueprint\n\nbp = Blueprint(\"api\", __name__)\n",
            "api_routes.py": (
                "import functools\n"
                "from flask import abort, session\n"
                "from api_bp import bp\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@bp.route(\"/items\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    return \"items\"\n"
            ),
        },
        base_decl(
            "wf-46a",
            app_roots=["app_factory.py", "api_bp.py", "api_routes.py"],
            app_objects=[{"module": "app_factory", "name": "app", "factory": "create_app"}],
            guards=[
                {"decorator": "members_only", "definition": "api_routes.members_only", "requires": "session_key_present", "key": "member"},
            ],
            machinery="as_sent",
        ),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-46b-multifile-bp-mutated-refused", "WF-46",
        "Refused two-file blueprint: importing module pkg/api/routes.py adds off-list bp.record(hook): refused flask.factory_blueprint_mutated.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .api import bp\n"
                "from .api import routes\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(bp, url_prefix=\"/api\")\n"
                "    return app\n"
            ),
            "flaskr/api/__init__.py": "from flask import Blueprint\n\nbp = Blueprint(\"api\", __name__)\n",
            "flaskr/api/routes.py": (
                "import functools\n"
                "from flask import abort, session\n"
                "from . import bp\n\n\n"
                + GUARD_SNIPPET + "\n\n"
                "@bp.route(\"/items\")\n"
                "@members_only\n"
                "def list_items():\n"
                "    return \"items\"\n\n\n"
                "def setup_hook(state):\n"
                "    return None\n\n\n"
                "bp.record(setup_hook)\n"
            ),
        },
        base_decl("wf-46b", guards=[
            {"decorator": "members_only", "definition": "flaskr.api.routes.members_only", "requires": "session_key_present", "key": "member"},
        ]),
        "not_established", required_gaps=["flask.factory_blueprint_mutated"],
    ))

    out.append(case(
        "WF-47a-stated-cannot-override-b1", "WF-47",
        "factory_external_call_conditions listing known-active toolbar.init_app(app) still refuses flask.factory_extension_active (never holds).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from flask_debugtoolbar import DebugToolbarExtension\n"
                "from .items import items_bp\n\n"
                "toolbar = DebugToolbarExtension()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    toolbar.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-47a",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "flask_debugtoolbar",
            ],
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:10", "callee": "toolbar.init_app", "effect": "no_routing_hook_or_guard_effect"}
            ],
        ),
        "not_established", required_gaps=["flask.factory_extension_active"],
    ))

    out.append(case(
        "WF-47b-stated-cannot-override-b2", "WF-47",
        "factory_external_call_conditions listing unpinned inert-table inert.init_app(app) still refuses flask.factory_extension_version_unpinned_or_unlisted (never holds).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from demo_inert import DemoInert\n"
                "from .items import items_bp\n\n"
                "inert = DemoInert()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    inert.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-47b",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "demo_inert",
            ],
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:10", "callee": "inert.init_app", "effect": "no_routing_hook_or_guard_effect"}
            ],
        ),
        "not_established",
        required_gaps=["flask.factory_extension_version_unpinned_or_unlisted"],
        inert_overlay=True,
    ))

    out.append(case(
        "WF-48a-partial-b3-coverage", "WF-48",
        "Two B(3) calls with only one stated: not_established (factory_external_call_not_stated).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "import ext_one\n"
                "import ext_two\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    ext_one.init_app(app)\n"
                "    ext_two.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-48a",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "ext_one",
                "ext_two",
            ],
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:9", "callee": "ext_one.init_app", "effect": "no_routing_hook_or_guard_effect"}
            ],
        ),
        "not_established",
        answer_word="factory_external_call_not_stated",
        expect_stated=[],
        expect_answer_item="factory_external_call_not_stated",
    ))

    out.append(case(
        "WF-48b-unguarded-beside-unstated-b3", "WF-48",
        "Unguarded view beside unstated B(3) call: not_established (factory_external_call_not_stated, NEVER false fails).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "import other_ext\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    other_ext.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP,
        },
        base_decl("wf-48b", libraries=wf14c_libs),
        "not_established",
        answer_word="factory_external_call_not_stated",
        expect_stated=[],
        expect_answer_item="factory_external_call_not_stated",
    ))

    out.append(case(
        "WF-48c1-wrong-effect-decl-refused", "WF-48",
        "Wrong effect value in factory_external_call_conditions: refused at declaration stage.",
        wf14c_src,
        base_decl(
            "wf-48c1",
            libraries=wf14c_libs,
            factory_external_call_conditions=[
                {"call": "flaskr/__init__.py:8", "callee": "other_ext.init_app", "effect": "no_flask_effect"}
            ],
        ),
        "refused",
        decl_refused=True,
        red_on_main=False,
    ))

    out.append(case(
        "WF-48c2-13-items-decl-refused", "WF-48",
        "13 items (> max_items: 12) in factory_external_call_conditions: refused at declaration stage.",
        wf14c_src,
        base_decl(
            "wf-48c2",
            libraries=wf14c_libs,
            factory_external_call_conditions=[
                {"call": f"flaskr/__init__.py:{8 + i}", "callee": f"ext_{i:02d}.init_app", "effect": "no_routing_hook_or_guard_effect"}
                for i in range(13)
            ],
        ),
        "refused",
        decl_refused=True,
        red_on_main=False,
    ))

    # Exact 12-item 3,982-byte max-length stated_calls boundary case.
    # python_file_line max = 255 stem + ".py" + ":" + 6 digits = 265 bytes.
    # label_64 max = 64 bytes -> item "<call> <callee>" = 330 bytes -> 12*330 + 11*2 = 3,982 <= 4,096 bytes!
    p1 = "a" * 60
    p2 = "b" * 60
    p3 = "c" * 60
    p4 = "d" * 65
    fac_path = f"flaskr/{p1}/{p2}/{p3}/{p4}.py"
    assert len(fac_path) == 258  # exact max python_file_line path (255 stem + ".py")
    mod_names = [f"ext{i:02d}_" + ("x" * 49) for i in range(12)]
    callees_64 = [f"{m}.init_app" for m in mod_names]
    assert all(len(c) == 64 for c in callees_64)
    imports_12 = "\n".join(f"import {m}" for m in mod_names)
    calls_12 = "\n".join(f"    {c}(app)" for c in callees_64)
    header_48d = (
        "import functools\n"
        "from flask import Blueprint, Flask, abort, session\n"
        + imports_12 + "\n\n"
        "items_bp = Blueprint(\"items\", __name__)\n\n\n"
        + GUARD_SNIPPET + "\n\n"
        "@items_bp.route(\"/list\")\n"
        "@members_only\n"
        "def list_items():\n"
        "    return \"items\"\n"
    )
    # Place the 12 ext00..ext11.init_app(app) calls on exact lines 100000..100011 (6-digit line numbers -> 265B call each!).
    prefix_body = (
        "def create_app():\n"
        "    app = Flask(__name__, static_folder=None)\n"
    )
    pad_lines = 99999 - header_48d.count("\n") - prefix_body.count("\n")
    assert pad_lines > 0
    fac_src_48d = (
        header_48d
        + ("\n" * pad_lines)
        + prefix_body
        + calls_12 + "\n"
        "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
        "    return app\n"
    )
    fac_lines = fac_src_48d.split("\n")
    assert fac_lines[99999].strip() == f"{callees_64[0]}(app)", f"got line 100000: {fac_lines[99999]!r}"
    assert fac_lines[100010].strip() == f"{callees_64[11]}(app)", f"got line 100011: {fac_lines[100010]!r}"
    conds_48d = [
        {"call": f"{fac_path}:{100000 + i}", "callee": callees_64[i], "effect": "no_routing_hook_or_guard_effect"}
        for i in range(12)
    ]
    assert all(len(c["call"]) == 265 and len(c["callee"]) == 64 for c in conds_48d)
    stated_48d_text = ", ".join(sorted(f"{c['call']} {c['callee']}" for c in conds_48d))
    assert len(stated_48d_text) == 3982, f"Expected exact 3982 bytes, got {len(stated_48d_text)}"
    mod_48d = f"flaskr.{p1}.{p2}.{p3}.{p4}"
    out.append(case(
        "WF-48d-12-items-max-bound-holds", "WF-48",
        "12 max-width factory_external_call_conditions items (call=265B, callee=64B, stated_calls=3982B <= 4096B) with machinery as_sent: holds_on_stated_machinery_and_factory_calls.",
        {
            "flaskr/__init__.py": "",
            f"flaskr/{p1}/__init__.py": "",
            f"flaskr/{p1}/{p2}/__init__.py": "",
            f"flaskr/{p1}/{p2}/{p3}/__init__.py": "",
            fac_path: fac_src_48d,
        },
        base_decl(
            "wf-48d",
            app_objects=[{"module": mod_48d, "name": "app", "factory": "create_app"}],
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
            ] + mod_names,
            guards=[
                {"decorator": "members_only", "definition": f"{mod_48d}.members_only", "requires": "session_key_present", "key": "member"}
            ],
            machinery="as_sent",
            factory_external_call_conditions=conds_48d,
        ),
        "holds",
        answer_word="holds_on_stated_machinery_and_factory_calls",
        expect_stated=[{"subject": "stated_factory_external_calls", "text": stated_48d_text}],
        expect_answer_item="stated_machinery_and_factory_calls",
    ))


    # --- Row 5 Cut 19 Astra counterexample cases (WF-49..WF-53) ---

    # WF-49a/b (Astra Q1 item a): view_func attribute on a guarded def (secret.__wrapped__) must NOT inherit secret's guard.
    wf49_guard_src = (
        "import functools\n"
        "from flask import Flask, abort, session\n\n\n"
        + GUARD_SNIPPET + "\n\n"
        "@members_only\n"
        "def secret():\n"
        "    return \"secret\"\n\n\n"
    )
    out.append(case(
        "WF-49a-view-attr-add-url-rule-refused", "WF-49",
        "add_url_rule(view_func=secret.__wrapped__) selects an attribute on a guarded def: refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                wf49_guard_src
                + "def create_app():\n"
                + "    app = Flask(__name__, static_folder=None)\n"
                + "    app.add_url_rule(\"/leak\", view_func=secret.__wrapped__)\n"
                + "    return app\n"
            ),
        },
        base_decl(
            "wf-49a",
            guards=[{"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"}],
            machinery="as_sent",
        ),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    out.append(case(
        "WF-49b-view-attr-direct-route-refused", "WF-49",
        "app.route('/leak')(secret.__wrapped__) selects an attribute on a guarded def: refused flask.factory_unadmitted_route_or_bp_arg.",
        {
            "flaskr/__init__.py": (
                wf49_guard_src
                + "def create_app():\n"
                + "    app = Flask(__name__, static_folder=None)\n"
                + "    app.route(\"/leak\")(secret.__wrapped__)\n"
                + "    return app\n"
            ),
        },
        base_decl(
            "wf-49b",
            guards=[{"decorator": "members_only", "definition": "flaskr.members_only", "requires": "session_key_present", "key": "member"}],
            machinery="as_sent",
        ),
        "not_established", required_gaps=["flask.factory_unadmitted_route_or_bp_arg"],
    ))

    # WF-50a/b/c (Astra Q1 item b): non-direct extension receiver RHS & unfooted LoginManager shortcut.
    wf50_libs = [
        {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
        {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
        {"name": "demo_inert", "version": "1.0.0", "lock_locator": "requirements.txt:3"},
        "flask_admin",
    ]
    out.append(case(
        "WF-50a-ext-receiver-tuple-rhs-refused", "WF-50",
        "Extension receiver ext = (DemoInert(), Admin())[1] is not a direct constructor call: refused flask.factory_external_call_unread.",
        {
            "requirements.txt": REQ_TXT + "demo_inert==1.0.0\n",
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from demo_inert import DemoInert\n"
                "from flask_admin import Admin\n"
                "from .items import items_bp\n\n"
                "ext = (DemoInert(), Admin())[1]\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    ext.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-50a", libraries=wf50_libs, machinery="as_sent"),
        "not_established", required_gaps=["flask.factory_external_call_unread"], inert_overlay=True,
    ))

    out.append(case(
        "WF-50b-ext-receiver-cond-rhs-refused", "WF-50",
        "Extension receiver ext = DemoInert() if False else Admin() is conditional, not a direct call: refused flask.factory_external_call_unread.",
        {
            "requirements.txt": REQ_TXT + "demo_inert==1.0.0\n",
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from demo_inert import DemoInert\n"
                "from flask_admin import Admin\n"
                "from .items import items_bp\n\n"
                "ext = DemoInert() if False else Admin()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    ext.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-50b", libraries=wf50_libs, machinery="as_sent"),
        "not_established", required_gaps=["flask.factory_external_call_unread"], inert_overlay=True,
    ))

    out.append(case(
        "WF-50c-login-manager-unstated-refused", "WF-50",
        "Unfooted LoginManager.init_app(app) with bare flask_login in libraries and no declared condition: not_established (factory_external_call_not_stated).",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from flask_login import LoginManager\n"
                "from .items import items_bp\n\n"
                "lm = LoginManager()\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    lm.init_app(app)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-50c",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "flask_login",
            ],
            machinery="as_sent",
        ),
        "not_established",
        answer_word="factory_external_call_not_stated",
        expect_stated=[],
        expect_answer_item="factory_external_call_not_stated",
    ))

    # WF-51a (Astra Q1 item c): attribute-chain parameter default must NOT be admitted as pure.
    out.append(case(
        "WF-51a-attr-default-refused", "WF-51",
        "Factory parameter default is an attribute chain settings.ProdConfig (may run __getattr__ at def time): refused flask.factory_non_literal_default.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "import settings\n"
                "from .items import items_bp\n\n\n"
                "def create_app(cfg=settings.ProdConfig):\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl(
            "wf-51a",
            libraries=[
                {"name": "flask", "version": FLASK_VER, "lock_locator": "requirements.txt:1"},
                {"name": "werkzeug", "version": WERKZEUG_VER, "lock_locator": "requirements.txt:2"},
                "settings",
            ],
            machinery="as_sent",
        ),
        "not_established", required_gaps=["flask.factory_non_literal_default"],
    ))

    # WF-52a/b (Astra Q3 item d): fails rows require footing_reach == closes and footing_key == as_sent.
    out.append(case(
        "WF-52a-fails-open-reach-not-disproven", "WF-52",
        "Unguarded factory route with open reach (session.get opener) and machinery as_sent: not_established (no_guard_of_a_read_form), not disproven.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP_WITH_SESSION,
        },
        base_decl("wf-52a", machinery="as_sent"),
        "not_established", answer_word="no_guard_of_a_read_form",
    ))

    out.append(case(
        "WF-52b-fails-machinery-absent-not-disproven", "WF-52",
        "Unguarded factory route with closed reach but machinery absent: not_established (no_guard_of_a_read_form), not disproven.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": UNGUARDED_ITEMS_BP,
        },
        base_decl("wf-52b", guards=[]),
        "not_established", answer_word="no_guard_of_a_read_form",
    ))

    # WF-53a/b (Astra Q2 walrus scoping): ordinary local walrus holds; app-involving walrus still refuses factory_app_escape.
    out.append(case(
        "WF-53a-local-walrus-holds", "WF-53",
        "Ordinary local named expression (flag := True) not touching app or blueprint inside factory: holds.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if (flag := True):\n"
                "        app.config[\"N\"] = 1\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-53a", machinery="as_sent"),
        "holds", answer_word="holds_on_stated_machinery",
    ))

    out.append(case(
        "WF-53b-app-walrus-escape-refused", "WF-53",
        "Named expression binding app (alias := app) inside factory: refused flask.factory_app_escape.",
        {
            "flaskr/__init__.py": (
                "from flask import Flask\n"
                "from .items import items_bp\n\n\n"
                "def create_app():\n"
                "    app = Flask(__name__, static_folder=None)\n"
                "    if (alias := app):\n"
                "        app.config[\"N\"] = 1\n"
                "    app.register_blueprint(items_bp, url_prefix=\"/items\")\n"
                "    return app\n"
            ),
            "flaskr/items.py": BASE_ITEMS_BP,
        },
        base_decl("wf-53b", machinery="as_sent"),
        "not_established", required_gaps=["flask.factory_app_escape"],
    ))

    # Source startup and its counterexamples share the selected factory and protected route.
    factory54 = (
        "from flask import Flask\nfrom .items import items_bp\n\n"
        "def create_app(mode, /, scheme='https', *, cache):\n"
        "    app = Flask(__name__, static_folder=None)\n"
        "    app.register_blueprint(items_bp, url_prefix='/items')\n"
        "    return app\n"
    )
    startup54 = "app = create_app('prod', cache=False)\n"
    open54 = "flask.factory_required_param_unbound"
    cases54 = [
        ("a", "selected-export", startup54, None),
        ("b", "missing-keyword-only", "app = create_app('prod')\n", open54),
        ("c", "wrong-callee", "app = other('prod', cache=False)\n", open54),
        ("d", "wrong-export", "test_app = create_app('prod', cache=False)\n", open54),
        ("e", "posonly-keyword", "app = create_app(mode='prod', cache=False)\n", open54),
        ("f", "double-binding", "app = create_app('prod', 'https', scheme='http', cache=False)\n", open54),
        ("g", "starred", "app = create_app(*('prod',), cache=False)\n", open54),
        ("h", "unread-argument", "app = create_app(read_mode(), cache=False)\n", open54),
        ("i", "dead-statement", "if False:\n    " + startup54, open54),
        ("j", "conditional-value", "app = create_app('prod', cache=False) if False else None\n", open54),
        ("k", "unread-dependency", startup54 + "from vendor import setup\nsetup(app)\n", open54),
        ("l", "bad-export-rebind", startup54 + "app = None\n", open54),
        ("m", "wrapper", "app = wrap(create_app('prod', cache=False))\n", open54),
        ("n", "chain-target", "test_app = app = create_app('prod', cache=False)\n", open54),
        ("o", "early-raise", "raise SystemExit\n" + startup54, open54),
        ("p", "extra-keyword", "app = create_app('prod', cache=False, unknown=0)\n", open54),
        ("q", "extra-positional", "app = create_app('prod', 'https', False, cache=True)\n", open54),
    ]
    for suffix, label, startup_code, gap in cases54:
        out.append(case(
            f"WF-54{suffix}-{label}", "WF-54",
            f"Declared module export and source argument binding: {label}.",
            {"flaskr/__init__.py": factory54 + "\n" + startup_code, "flaskr/items.py": BASE_ITEMS_BP},
            base_decl("wf-54" + suffix, machinery="as_sent"),
            "not_established" if gap else "holds",
            required_gaps=[gap] if gap else [],
            answer_word=None if gap else "holds_on_stated_machinery",
        ))

    # The declaration selects the export in the WSGI module. A test caller in an
    # unrelated module is never searched to manufacture a binding.
    out.append(case(
        "WF-54r-imported-factory", "WF-54", "Direct startup import uses the selected factory definition.",
        {"flaskr/__init__.py": factory54, "flaskr/items.py": BASE_ITEMS_BP,
         "flaskr/wsgi.py": "from flaskr import create_app as make\napplication = make('prod', cache=False)\n"},
        base_decl("wf-54r", machinery="as_sent", app_objects=[
            {"module": "flaskr.wsgi", "name": "application", "factory": "make"}]),
        "holds", answer_word="holds_on_stated_machinery",
    ))
    for suffix, label, old, replacement in [
        ("s", "returns-tuple", "return app", "return (app,)"),
        ("t", "conditional-constructor", "Flask(__name__, static_folder=None)", "Flask(__name__, static_folder=None) if False else None"),
    ]:
        out.append(case(
            f"WF-54{suffix}-{label}", "WF-54", "The factory must return the enumerated application itself.",
            {"flaskr/__init__.py": factory54.replace(old, replacement) + "\n" + startup54,
             "flaskr/items.py": BASE_ITEMS_BP},
            base_decl("wf-54" + suffix, machinery="as_sent"),
            "not_established", required_gaps=["flask.factory_return_unbound"],
        ))

    for suffix, startup, declared, effect in [
        ("u", "", ["prod"], False),
        ("v", "app = create_app('prod')\n", ["dev"], False),
        ("w", "app = create_app('prod')\n", ["prod"], True),
    ]:
        src = factory54.replace("mode, /, scheme='https', *, cache", "mode")
        files = {"flaskr/__init__.py": src + "\n" + startup, "flaskr/items.py": BASE_ITEMS_BP}
        if effect:
            files["flaskr/items.py"] += "\nfrom .extra import value\n"
            files["flaskr/extra.py"] = "raise RuntimeError('module startup stops')\nvalue = 1\n"
        out.append(case(
            f"WF-54{suffix}-declared-arguments", "WF-54",
            "Declared arguments need a matching, reachable source call and traced dependencies.",
            files, base_decl("wf-54" + suffix, machinery="as_sent", app_objects=[
                {"module": "flaskr", "name": "app", "factory": "create_app", "factory_args": declared}]),
            "not_established", required_gaps=[open54],
        ))

    out.append(case(
        "WF-54x-expression-stops-startup", "WF-54",
        "A route-inert configuration expression raises before the returned app exists.",
        {"flaskr/__init__.py": factory54.replace("    app.register_blueprint", "    app.config['MODE'] = 1 / 0\n    app.register_blueprint") + startup54,
         "flaskr/items.py": BASE_ITEMS_BP},
        base_decl("wf-54x", machinery="as_sent"), "not_established", required_gaps=["flask.factory_return_unbound"],
    ))

    for suffix, imported, description in [
        ("y", "from flask import Flask", "constructor-import"),
        ("z", "from .items import items_bp", "blueprint-import"),
    ]:
        late = factory54.replace(imported + "\n", "") + startup54 + imported + "\n"
        out.append(case(
            f"WF-54{suffix}-late-{description}", "WF-54",
            "The selected export invokes the factory before an input needed in its body has been bound.",
            {"flaskr/__init__.py": late, "flaskr/items.py": BASE_ITEMS_BP},
            base_decl("wf-54" + suffix, machinery="as_sent"), "not_established",
            required_gaps=["flask.factory_required_param_unbound"],
        ))

    # The factory has a literal default. The selected export supplies
    # a different literal. Only the matching declared call can identify this app.
    optional = factory54.replace("mode, /, scheme='https', *, cache", "mode='dev'")
    for suffix, label, declared in [
        ("aa", "default-overridden-by-export", "prod"),
        ("ab", "default-conflicts-with-export", "dev"),
    ]:
        matches = declared == "prod"
        out.append(case(
            f"WF-54{suffix}-{label}", "WF-54",
            "The selected same-module call overrides the factory's literal default.",
            {"flaskr/__init__.py": optional + "\napp = create_app('prod')\n", "flaskr/items.py": BASE_ITEMS_BP},
            base_decl("wf-54" + suffix, machinery="as_sent", app_objects=[
                {"module": "flaskr", "name": "app", "factory": "create_app", "factory_args": [declared]}]),
            "holds" if matches else "not_established",
            answer_word="holds_on_stated_machinery" if matches else None,
            required_gaps=[] if matches else [open54],
        ))

    return out


def main(argv):
    if len(argv) != 1:
        print("usage: make_cases.py FOLDER", file=sys.stderr)
        return 2
    top = argv[0]
    cases = build_cases()
    wf_ids = sorted({c["wf_id"] for c in cases})
    expected_wf = [f"WF-{i:02d}" for i in range(1, 14)] + ["WF-14b", "WF-14c"] + [f"WF-{i:02d}" for i in range(15, 55)]
    assert wf_ids == sorted(expected_wf), f"WF ID set mismatch: got {len(wf_ids)}: {wf_ids}"
    assert "WF-14a" not in wf_ids

    inputs = []
    expected_lines = []
    for c in cases:
        name = c["name"]
        folder = os.path.join(top, "apps", name)
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, "SOURCES.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps({p: t.split("\n") for p, t in sorted(c["files"].items())}, indent=1) + "\n")
        with open(os.path.join(folder, "declaration.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(c["decl"], indent=1) + "\n")
        overlay_rel = None
        if c["expected"]["inert_overlay"]:
            overlay_rel = f"apps/{name}/inert-extensions-table.json"
            with open(os.path.join(folder, "inert-extensions-table.json"), "w", encoding="utf-8", newline="\n") as f:
                f.write(json.dumps(INERT_TEST_TABLE, indent=1) + "\n")
        doc = {"case": name, "what": c["what"], **c["expected"]}
        os.makedirs(os.path.join(top, "documents"), exist_ok=True)
        with open(os.path.join(top, "documents", f"{name}.json"), "w", encoding="utf-8", newline="\n") as f:
            f.write(json.dumps(doc, indent=1) + "\n")
        entry = {
            "case": name,
            "wf_id": c["wf_id"],
            "sources": f"apps/{name}/SOURCES.json",
            "declaration": f"apps/{name}/declaration.json",
            "document": f"documents/{name}.json",
        }
        if overlay_rel:
            entry["inert_overlay"] = overlay_rel
        inputs.append(entry)
        expected_lines.append(
            f"{name} ({c['wf_id']}): claim={c['expected']['claim_word']} "
            f"answer={c['expected']['answer_word'] or '-'} "
            f"gaps={','.join(c['expected']['required_gaps']) or '-'}"
        )

    with open(os.path.join(top, "INPUTS.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"profile": "kernel/profiles/python/flask", "wf_id_count": len(wf_ids), "cases": inputs}, indent=1) + "\n")
    with open(os.path.join(top, "EXPECTED.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(expected_lines) + "\n")
    print(f"make_cases: {len(cases)} sub-cases across {len(wf_ids)} active WF IDs")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
