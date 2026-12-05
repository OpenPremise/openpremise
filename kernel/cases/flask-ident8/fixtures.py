"""Synthetic Flask signing-key twins and the expected strict answers."""

from dataclasses import asdict, dataclass
import json
from textwrap import indent


@dataclass(frozen=True)
class Case:
    name: str
    sources: dict[str, str]
    word: str
    places: tuple[str, ...]
    factory: bool = False
    extra_apps: tuple[str, ...] = ()


def application(*statements, factory=False, imports=()):
    lines = ("from flask import Flask", "import os", *imports, "")
    body = "\n".join(('app = Flask(__name__)', *statements))
    if factory:
        body = "def create_app():\n" + indent(body + "\nreturn app", "    ")
    return "\n".join(lines) + "\n" + body + "\n"


def case(name, word, *statements, places=(), factory=False, imports=(), files=None, extra_apps=()):
    # An independent module keeps the standing AUTH-1 claim renderable for
    # route-free single-module plants, including the no-slot and literal twins.
    sources = {
        "app.py": application(*statements, factory=factory, imports=imports),
        "support.py": "LABEL = 0\n",
        "requirements.txt": "flask==3.1.2\n",
        **(files or {}),
    }
    return Case(name, sources, word, places, factory, extra_apps)


def at(path, line):
    return (f"{path}:{line}",)


def app_line(line, factory=False, imports=()):
    return at("app.py", line + 4 + int(factory) + len(imports))


ENVIRON = 'os.environ["SITE_KEY"]'
GETENV = 'os.getenv("SITE_KEY")'
GET = 'os.environ.get("SITE_KEY")'
SYNTHETIC = '"dev"'

# Each target changes only the assigned value between its members. The factory
# mapping case is the Flask tutorial's create_app shape and development default.
FORMS = [
    ("attribute", "app.secret_key = {}", ENVIRON, False),
    ("subscript", 'app.config["SECRET_KEY"] = {}', GET, False),
    ("update-keyword", "app.config.update(SECRET_KEY={})", GETENV, False),
    ("update-dict", 'app.config.update({{"SECRET_KEY": {}}})', ENVIRON, False),
    ("mapping-tutorial", "app.config.from_mapping(SECRET_KEY={})", GET, True),
    ("mapping-dict", 'app.config.from_mapping({{"SECRET_KEY": {}}})', ENVIRON, False),
]

CASES = []
for name, form, environment, factory in FORMS:
    CASES.extend((
        case(name + "-literal", "disproven", form.format(SYNTHETIC),
             places=app_line(1, factory), factory=factory),
        case(name + "-environment", "holds", form.format(environment),
             places=app_line(1, factory), factory=factory),
    ))


def config_class(expression):
    return "import os\n\nclass ProductionConfig:\n    SECRET_KEY = " + expression + "\n"


def config_module(expression):
    return "import os\n\nSECRET_KEY = " + expression + "\n"


def class_pair(name, form, *, factory=False, imports=()):
    return (
        case(name + "-environment", "holds", form, factory=factory, imports=imports,
             places=at("config.py", 4), files={"config.py": config_class(GET)}),
        case(name + "-literal-fallback", "disproven", form, factory=factory, imports=imports,
             files={"config.py": config_class('os.environ.get("SITE_KEY", "dev")')},
             places=at("config.py", 4)),
    )


CASES.extend(class_pair(
    "class-import", "app.config.from_object(ProductionConfig)",
    imports=("from config import ProductionConfig",),
))
CASES.extend(class_pair(
    "factory-class-string", 'app.config.from_object("config.ProductionConfig")', factory=True,
))

CLASSES = (
    'import os\n\n'
    'class DevelopmentConfig:\n    SECRET_KEY = "dev"\n\n'
    'class ProductionConfig:\n    SECRET_KEY = os.environ.get("SITE_KEY")\n\n'
    'class AlternateConfig:\n    SECRET_KEY = "dev"\n'
)
INHERITED = 'import os\n\nclass BaseConfig:\n    SECRET_KEY = {}\n\nclass ProductionConfig(BaseConfig):\n    pass\n'
TESTS = 'class TestConfig:\n    SECRET_KEY = "dev"\n'

CASES.extend((
    case("module-string-environment", "holds", 'app.config.from_object("config")',
         files={"config.py": config_module(GETENV)}, places=at("config.py", 3)),
    case("module-string-keyword-fallback", "disproven", 'app.config.from_object("config")',
         files={"config.py": config_module('os.getenv("SITE_KEY", default="dev")')},
         places=at("config.py", 3)),
    case("inherited-environment", "holds", 'app.config.from_object("config.ProductionConfig")',
         files={"config.py": INHERITED.format(ENVIRON)}, places=at("config.py", 4)),
    case("inherited-literal", "disproven", 'app.config.from_object("config.ProductionConfig")',
         files={"config.py": INHERITED.format(SYNTHETIC)}, places=at("config.py", 4)),
    case("choose-production", "holds", 'app.config.from_object("config.ProductionConfig")',
         files={"config.py": CLASSES}, places=at("config.py", 7)),
    case("choose-development", "disproven", 'app.config.from_object("config.DevelopmentConfig")',
         files={"config.py": CLASSES}, places=at("config.py", 4)),
    case("choose-at-runtime", "not_established", "app.config.from_object(" + GETENV + ")",
         files={"config.py": CLASSES}, places=app_line(1) + at("config.py", 4) + at("config.py", 10)),
    case("choose-at-runtime-if-else", "not_established",
         'if os.getenv("SITE_MODE"):\n'
         '    app.config.from_object("config.DevelopmentConfig")\n'
         'else:\n'
         '    app.config.from_object("config.ProductionConfig")',
         files={"config.py": CLASSES}, places=app_line(2) + at("config.py", 4)),
    case("external-file", "holds", 'app.config.from_pyfile("/run/site-config.py")', places=app_line(1)),
    case("relative-file", "not_established", 'app.config.from_pyfile("site-config.py")', places=app_line(1)),
    case("environment-file", "holds", 'app.config.from_envvar("SITE_CONFIG_PATH")', places=app_line(1)),
    case("dynamic-environment-file", "not_established", "app.config.from_envvar(provider())",
         places=app_line(1)),
    case("prefixed-environment", "holds", "app.config.from_prefixed_env()", places=app_line(1)),
    case("prefixed-environment-literal-override", "disproven", "app.config.from_prefixed_env()",
         'app.secret_key = "dev"', places=app_line(2)),
    case("unknown-source", "not_established", "app.secret_key = provider()", places=app_line(1)),
    case("missing-slot", "not_established", places=app_line(0)),
    case("environment-alias", "holds", 'app.secret_key = environment["SITE_KEY"]',
         imports=("from os import environ as environment",),
         places=app_line(1, imports=("from os import environ as environment",))),
    case("shadowed-environment-alias", "not_established", "environment = provider()",
         'app.secret_key = environment["SITE_KEY"]', imports=("from os import environ as environment",),
         places=app_line(2, imports=("from os import environ as environment",))),
    case("shadowed-os", "not_established", "os = provider()", "app.secret_key = " + GETENV,
         places=app_line(2)),
    case("imported-getenv", "holds", 'app.secret_key = getenv("SITE_KEY")',
         imports=("from os import getenv",), places=app_line(1, imports=("from os import getenv",))),
    case("local-getenv", "not_established", 'app.secret_key = getenv("SITE_KEY")',
         imports=("def getenv(name): return name",),
         places=app_line(1, imports=("def getenv(name): return name",))),
    case("environment-wins", "holds", 'app.secret_key = "dev"',
         'app.config["SECRET_KEY"] = ' + ENVIRON, places=app_line(2)),
    case("literal-wins", "disproven", "app.secret_key = " + ENVIRON,
         'app.config["SECRET_KEY"] = "dev"', places=app_line(2)),
    case("test-config-dormant", "holds", "app.secret_key = " + ENVIRON,
         files={"tests/conftest.py": TESTS}, places=app_line(1)),
    case("test-config-only", "not_established", files={"tests/conftest.py": TESTS}, places=app_line(0)),
    case("test-config-selected", "disproven", 'app.config.from_object("tests.conftest.TestConfig")',
         files={"tests/__init__.py": "", "tests/conftest.py": TESTS}, places=at("tests/conftest.py", 2)),
))

PRODUCTION_BINDING = "app.secret_key = " + GETENV
DEVELOPMENT_BINDING = "app.secret_key = " + SYNTHETIC
OTHER_APP = 'other = Flask("other")'
OTHER_OBJECT = ("other",)
SELECTOR_IMPORTS = ("from config import DevelopmentConfig, ProductionConfig",)
SELECTOR_MAP = 'CONFIGS = {"dev": DevelopmentConfig, "prod": ProductionConfig}'
SELECTOR_FILES = {
    "config.py": (
        'import os\n'
        'class DevelopmentConfig:\n    SECRET_KEY = "dev"\n'
        'class ProductionConfig:\n    SECRET_KEY = os.getenv("SITE_KEY")\n'
    ),
    "unrelated.py": 'class UnrelatedConfig:\n    SECRET_KEY = "dev"\n',
}

CASES.extend((
    case("dead-helper-env", "not_established",
         'def configure():\n    app.config.from_envvar("SITE_CONFIG_PATH")', places=app_line(0)),
    case("dead-helper-literal", "holds", PRODUCTION_BINDING,
         "def configure():\n    " + DEVELOPMENT_BINDING, places=app_line(1)),
    case("conditional-literal-false", "holds", PRODUCTION_BINDING,
         "if False:\n    " + DEVELOPMENT_BINDING, places=app_line(1)),
    case("conditional-environment-loader", "not_established",
         'if os.getenv("ENABLE_CONFIG"):\n    app.config.from_envvar("SITE_CONFIG_PATH")',
         places=app_line(2)),
    case("declared-one-of-two", "holds", PRODUCTION_BINDING, OTHER_APP,
         'other.secret_key = "dev"', places=app_line(1)),
    case("declared-two-one-missing", "not_established", PRODUCTION_BINDING, OTHER_APP,
         places=app_line(2), extra_apps=OTHER_OBJECT),
    case("declared-two-one-unresolved", "not_established", PRODUCTION_BINDING,
         "other = create_application()", places=app_line(2), extra_apps=OTHER_OBJECT),
    case("declared-two-unread-source", "not_established", PRODUCTION_BINDING, OTHER_APP,
         "other.secret_key = provider()", places=app_line(3), extra_apps=OTHER_OBJECT),
    case("selector-known-production", "holds", SELECTOR_MAP,
         'app.config.from_object(CONFIGS["prod"])', places=at("config.py", 5),
         imports=SELECTOR_IMPORTS, files=SELECTOR_FILES),
    case("selector-unrelated-candidate", "not_established", SELECTOR_MAP,
         'app.config.from_object(CONFIGS[os.getenv("SITE_MODE")])',
         places=app_line(2, imports=SELECTOR_IMPORTS) + at("config.py", 3),
         imports=SELECTOR_IMPORTS, files=SELECTOR_FILES),
))


# Pin the exact expression supplying the key in the two common settings forms.
for label, expression, word, witness in (
    ("environment-required", 'os.environ["SECRET_KEY"]', "holds", "os.environ"),
    ("environment-default", 'os.environ.get("SECRET_KEY", "dev")', "disproven", '"dev"'),
    ("environment-or", 'os.environ.get("SECRET_KEY") or "dev"', "disproven", '"dev"'),
):
    assignment = "    SECRET_KEY = " + expression
    CASES.append(case("settings-" + label, word, 'app.config.from_object("settings.Config")',
                      files={"settings.py": "import os\nclass Config:\n" + assignment + "\n"},
                      places=(f"settings.py:3:{assignment.index(witness)}",)))


def alias_cases():
    environment = 'os.environ["SITE_KEY"]'
    primary = "app.secret_key = " + environment
    rows = []
    for name, alias, target in (
        ("app", "selected = app", "selected.secret_key"),
        ("config", "selected = app.config", 'selected["SECRET_KEY"]'),
    ):
        for label, value, word in (("literal", '"dev"', "disproven"), ("environment", environment, "holds")):
            rows.append(case("alias-" + name + "-" + label, word, primary, alias,
                             target + " = " + value, places=app_line(3)))
    for label, value, word in (("literal", '"dev"', "disproven"), ("environment", environment, "holds")):
        rows.append(case("alias-chain-" + label, word, "one = app", "two = one.config",
                         primary, 'app.config["SECRET_KEY_FALLBACKS"] = []',
                         "two.from_mapping(SECRET_KEY=" + value + ")", places=app_line(5)))
    rows.extend((
        case("helper-selected-receiver", "not_established", primary,
             'def configure(target):\n    target.secret_key = "dev"', "configure(app)",
             places=app_line(4)),
        case("helper-other-receiver", "holds", primary, 'other = Flask("another")',
             'def configure(target):\n    target.secret_key = "dev"', "configure(other)",
             places=app_line(1)),
        case("escape-retained", "not_established", "remember(app.config)", primary,
             'app.config["SECRET_KEY_FALLBACKS"] = []', places=app_line(1)),
        case("detached-config-mutator", "not_established", primary, "write = app.config.update",
             'write(SECRET_KEY="dev")', places=app_line(2)),
        case("detached-other-mutator", "holds", primary, 'other = Flask("another")',
             "write = other.config.update", 'write(SECRET_KEY="dev")', places=app_line(1)),
        case("imported-config-alias", "not_established", primary, "cfg = app.config", "import consumer",
             files={"consumer.py": "import app as entry\nconfigure(entry.cfg)\n"}, places=("consumer.py:2",)),
        case("imported-other-alias", "holds", primary, 'other = Flask("another")', "cfg = other.config",
             "import consumer", files={"consumer.py": "from app import cfg\nconfigure(cfg)\n"},
             places=app_line(1)),
        case("reflective-write", "not_established", primary, 'setattr(app, "secret_key", "dev")',
             places=app_line(2)),
        # The constructor and exec share a line. The resolver can withhold the
        # constructor site itself when exec makes its namespace unreadable.
        case("exec-in-app-scope", "not_established",
             files={"app.py": "from flask import Flask\nimport os\n\n"
                    "app = Flask(__name__); " + primary + "; exec(\"app.secret_key = 'dev'\")\n"},
             places=app_line(0)),
        case("inactive-exec-helper", "holds", primary,
             'def spare():\n    exec("unused = 0")', places=app_line(1)),
    ))
    for name, target in (("attribute", "app.testing"), ("config", 'app.config["TESTING"]')):
        for flag, word, line in (("True", "disproven", 4), ("False", "holds", 1)):
            rows.append(case("app-testing-" + name + "-" + flag.lower(), word, primary,
                             target + " = " + flag, 'if app.testing:\n    app.secret_key = "dev"',
                             places=app_line(line)))
    return rows

def binding_cases():
    plant = 'app.secret_key = "dev"'
    load = 'app.config.from_object("settings")'
    getter = 'os.environ.get("SITE_KEY", default=DEFAULT)'
    rows = [
        case("named-default-literal", "disproven", "DEFAULT = 'dev'",
             f"app.secret_key = {getter}", places=app_line(1)),
        case("named-default-environment", "holds", 'DEFAULT = os.environ["DEFAULT_KEY"]',
             f"app.secret_key = {getter}", places=app_line(1)),
        case("rebound-default", "not_established", 'DEFAULT = os.environ["DEFAULT_KEY"]',
             "if os.getenv('LOCAL'):\n    DEFAULT = 'dev'",
             f"app.secret_key = {getter}", places=app_line(4)),
        case("rebound-environment", "not_established", "env = os.environ",
             "if os.getenv('LOCAL'):\n    env = {}",
             'app.secret_key = env["SITE_KEY"]', places=app_line(4)),
    ]
    for name, condition, word, places in (
        ("false", "False", "disproven", app_line(1)),
        ("unknown", 'os.getenv("ENABLED")', "disproven", app_line(1)),
        ("true", "True", "holds", at("settings.py", 3)),
    ):
        module = f'import os\nif {condition}:\n    SECRET_KEY = os.environ["SITE_KEY"]\n'
        rows.append(case(f"module-{name}-after-literal", word, plant, load,
                         places=places, files={"settings.py": module}))

    rows.extend((
        case("module-conditional-alone", "not_established", load,
             files={"settings.py": 'import os\nif os.getenv("ENABLED"):\n    SECRET_KEY = os.getenv("SITE_KEY")\n'},
             places=at("settings.py", 3)),
        case("class-dead-literal", "holds", 'app.config.from_object("settings.Config")',
             files={"settings.py": 'import os\nclass Config:\n    SECRET_KEY = os.getenv("SITE_KEY")\n'
                                   '    if False:\n        SECRET_KEY = "dev"\n'},
             places=at("settings.py", 3)),
        case("class-effective-literal", "disproven", 'app.config.from_object("settings.Config")',
             files={"settings.py": 'import os\nclass Config:\n    SECRET_KEY = os.getenv("SITE_KEY")\n'
                                   '    if True:\n        SECRET_KEY = "dev"\n'},
             places=at("settings.py", 5)),
        case("module-literal-replaced", "holds", load,
             files={"settings.py": 'import os\nSECRET_KEY = "dev"\nSECRET_KEY = os.environ["SITE_KEY"]\n'},
             places=at("settings.py", 3)),
    ))
    factory = (
        "from flask import Flask\n"
        "from settings import Production\n\n"
        "def create_app(settings=Production):\n"
        "    app = Flask(__name__)\n"
        "    app.config.from_object(settings)\n"
        "    return app\n"
    )
    configs = ('import os\nclass Production:\n    SECRET_KEY = os.getenv("SITE_KEY")\n'
               'class Development:\n    SECRET_KEY = "dev"\n')
    for name, caller, word, places in (
        ("default", "from app import create_app as make\napplication = make()\n",
         "holds", at("settings.py", 3)),
        ("override", "from app import create_app as make\napplication = make(Development)\n",
         "not_established", at("app.py", 6) + at("settings.py", 5)),
        ("qualified-override", "import app as module\napplication = module.create_app(settings=Development)\n",
         "not_established", at("app.py", 6) + at("settings.py", 5)),
    ):
        rows.append(case(f"cross-module-{name}", word, factory=True, places=places,
                         files={"app.py": factory, "settings.py": configs,
                                "serve.py": "from settings import Development\n" + caller}))
    return rows

def fallback_cases():
    primary = "app.secret_key = " + ENVIRON
    slot = 'app.config["SECRET_KEY_FALLBACKS"]'
    cases = []
    for name, template in (
        ("direct", slot + " = {}"),
        ("update", "app.config.update(SECRET_KEY_FALLBACKS={})"),
        ("mapping", 'app.config.from_mapping({{"SECRET_KEY_FALLBACKS": {}}})'),
    ):
        cases.extend((
            case("fallback-" + name + "-literal", "disproven", primary,
                 template.format('["old"]'), places=app_line(2)),
            case("fallback-" + name + "-empty", "holds", primary,
                 template.format("[]"), places=app_line(1)),
        ))
    for name, load, prefix, pad in (
        ("module", 'app.config.from_object("settings")', "", ""),
        ("class", 'app.config.from_object("settings.Config")', "class Config:\n", "    "),
        ("file", 'app.config.from_pyfile("settings.py")', "", ""),
    ):
        line = 2 if prefix else 1
        for label, value, word, places in (
            ("literal", '(b"old",)', "disproven",
             (f"settings.py:{line}:{len(pad + 'SECRET_KEY_FALLBACKS = (')}",)),
            ("none", "None", "holds", app_line(1)),
        ):
            cases.append(case("fallback-" + name + "-" + label, word, primary, load,
                              files={"settings.py": prefix + pad + "SECRET_KEY_FALLBACKS = " + value + "\n"},
                              places=places))
    cases.extend((
        case("fallback-dynamic", "not_established", primary, slot + " = keys()",
             places=app_line(2)),
        case("fallback-environment-entries", "holds", primary, slot + " = [" + ENVIRON + "]",
             places=app_line(1)),
        case("fallback-mixed-entries", "disproven", primary,
             slot + ' = [\n    keys(),\n    b"old",\n]', places=(app_line(4)[0] + ':4',)),
        case("fallback-independent-primary-write", "disproven", slot + ' = ["old"]',
             primary, places=app_line(1)),
        case("fallback-independent-clear", "disproven", 'app.secret_key = "dev"',
             slot + " = None", places=app_line(1)),
        case("fallback-replaced", "holds", primary, slot + ' = ["old"]',
             slot + " = []", places=app_line(1)),
        case("fallback-cleared-by-file", "holds", primary, slot + ' = ["old"]',
             'app.config.from_pyfile("settings.py")',
             files={"settings.py": "SECRET_KEY_FALLBACKS = None\n"}, places=app_line(1)),
        case("fallback-both-in-mapping", "disproven",
             "app.config.from_mapping(\n    SECRET_KEY=" + ENVIRON + ',\n    SECRET_KEY_FALLBACKS=["old"])',
             places=app_line(3)),
    ))
    cases.extend((
        case("fallback-without-primary", "not_established", slot + ' = ["old"]',
             places=app_line(0)),
        case("fallback-with-none-primary", "not_established", "app.secret_key = None",
             slot + ' = ["old"]', places=app_line(1)),
        case("fallback-with-empty-primary", "disproven", "app.secret_key = b''",
             slot + ' = ["old"]', places=app_line(1)),
        case("fallback-with-unknown-primary", "not_established", "app.secret_key = provider()",
             slot + ' = ["old"]', places=app_line(2)),
        case("primary-empty-default", "disproven",
             'app.secret_key = os.getenv("SITE_KEY", "")', places=app_line(1)),
        case("fallback-with-empty-default", "disproven", 'app.secret_key = os.getenv("SITE_KEY", "")',
             slot + ' = ["old"]', places=app_line(1) + app_line(2)),
        case("fallback-empty-element", "disproven", primary, slot + ' = [""]',
             places=app_line(2)),
    ))
    cases.extend((
        case("fallback-list-mutation", "not_established", primary, slot + " = []",
             slot + '.append("old")', places=app_line(3)),
        case("fallback-list-observation", "holds", primary, slot + " = []",
             "if " + slot + ": pass", places=app_line(1)),
        case("fallback-list-detached", "holds", primary, slot + " = []",
             slot + '.append("old")', slot + " = []", places=app_line(1)),
        case("fallback-named-list-mutation", "not_established", primary, "old_keys = []",
             slot + " = old_keys", 'old_keys.append("old")', places=app_line(3)),
    ))
    return cases


def factory_return_cases():
    result = []
    for form, replacement in (("direct", "app.secret_key = {}"),
                              ("loader", "app.config.from_mapping(SECRET_KEY={})")):
        for initial, updated, active_word, old_word in (
            (SYNTHETIC, ENVIRON, "holds", "disproven"),
            (ENVIRON, SYNTHETIC, "disproven", "holds"),
        ):
            for before in (True, False):
                name = f"factory-{form}-{active_word}-{'before' if before else 'after'}-return"
                lines = ["from flask import Flask", "import os", "", "def create_app():",
                         "    app = Flask(__name__)", "    app.secret_key = " + initial]
                change = "    " + replacement.format(updated)
                lines.extend([change, "    return app"] if before else ["    return app", change])
                result.append(Case(name, {"app.py": "\n".join(lines) + "\n", "support.py": "LABEL = 0\n",
                                          "requirements.txt": "flask==3.1.2\n"},
                                   active_word if before else old_word,
                                   at("app.py", 7 if before else 6), True))
    return result


CASES.extend(factory_return_cases())
CASES.extend(alias_cases())
CASES.extend(binding_cases())
CASES.extend(fallback_cases())


if __name__ == "__main__":
    print(json.dumps([asdict(item) for item in CASES]))
