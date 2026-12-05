"""The Django profile's source folder, its files but the manifest, written from this program's tables.

    python3.14 -I -B kernel/cases/django-guard/make_profile.py TREE
    python3.14 -I -B kernel/cases/django-guard/make_profile.py TREE --check

TREE is the tree's top. The program writes, under TREE/kernel/profiles/python/django/: HEAD.json, WORDS.json,
CLAIMS-TABLE.json and the groups `identity` and `withheld` (RULES.json, KINDS.maker.json, KINDS.answers.json); and the two tables
the head names beside the interpreter's, TREE/kernel/tables/django/T-DJ-STOCK-MIDDLEWARE.json (the stock middleware)
and TREE/kernel/tables/django/T-DJ-METHOD-DECORATORS.json (the release's method decorators), beside them the
in-body table and TREE/kernel/tables/django/T-DJ-SIGNIN-SETTINGS.json (the release's defaults of SESSION_ENGINE
and of the sign-in backends setting, each with its place in the release's archive). PROFILE.json is
the tree's folder tool's (`tools/profile_folder.py manifest`), never this program's. For its source-backed claims it reads the sign-in backend setting name from derived_read.rs and
the tree's ledger, TREE/premises/PREMISES.json, for the ids of the premise rows the claims table names, each found
by its alias (one release a row, one line of the table a release). The identity-claims.json source extends the shared
claim table and words with the role guard, principal read, sign-out and token obligations. Their rule and kind files
are independent source groups. With --check it writes nothing
and ends 1 where a file's bytes are not the ones it would write.

THE KINDS are the ones the makers of kernel/src/django/ write, operand for operand as their code writes them: the
kinds of the steps (`crate::django::STEPS`) and the gap constructs their code writes, each with the
kinds it withholds and the extents it is written at. No kind no maker writes is declared.

THE RULES decide IDENT-1 for the first group's form and IDENT-8 for the supported signing keys. IDENT-1 reads one word an entry (`dj_entry1`)
and the listing's word (`dj_listing1`, which also reads the counts of the input's files not read and
of its imports not modelled), each folded to its part, and the parts folded to the requirement. A row of an entry reads its own operands and the copies the entry carries; no name of a stock
middleware class and no name of a method decorator is written in a rule: each list is a table the head names, read
by the maker, which counts the entries that are no row of it; and no order of the middleware list is written in a
rule: the stock table carries each row's place in the project template's list, and the maker says whether the read
list is exactly the rows in their places (`mw_template`), which a disproven needs.
"""

import json
import os
import re
import sys

WORD = "python/django"
PROFILE = "python-django"

# --- the releases the tables and the claims lines state: the twenty final 5.2 releases, every one of which carries
# each premise stem's cited lines byte-equal (RELEASE-COVERAGE: SAME at every stem the lines name, at every release)
RELEASES = ["5.2"] + ["5.2.%d" % n for n in range(1, 20)]

# --- the stock table: the release's middleware classes this group reads, one row a class, each with its PLACE in
# the project template's MIDDLEWARE list (django/conf/project_template/project_name/settings.py-tpl:42-50, the seven
# in the order the premises PREMISES-DJANGO-G1.8.tsv name them), as data: the maker compares the read list with the
# rows in their places (mw_template); no order is written in a rule
STOCK_CLASSES = [
    ("django.middleware.security.SecurityMiddleware", "stock"),
    ("django.contrib.sessions.middleware.SessionMiddleware", "stock"),
    ("django.middleware.common.CommonMiddleware", "stock"),
    ("django.middleware.csrf.CsrfViewMiddleware", "stock"),
    ("django.contrib.auth.middleware.AuthenticationMiddleware", "signin"),
    ("django.contrib.messages.middleware.MessageMiddleware", "stock"),
    ("django.middleware.clickjacking.XFrameOptionsMiddleware", "stock"),
]
STOCK = {
    "schema": "assure-core.django.stock-middleware/v3",
    "releases": RELEASES,
    "rows": [{"class": c, "role": r, "place": i} for i, (c, r) in enumerate(STOCK_CLASSES)],
}
STOCK_PATH = "kernel/tables/django/T-DJ-STOCK-MIDDLEWARE.json"

# --- the method decorators' table: the release's four method decorators credited as calling the view through, one
# row a decorator, each with the one site form it is credited at (the premise method_decorators_call_view_or_405)
METHODS = {
    "schema": "assure-core.django.method-decorators/v2",
    "releases": RELEASES,
    "rows": [
        {"decorator": "django.views.decorators.http.require_http_methods", "site": "one_literal_list"},
        {"decorator": "django.views.decorators.http.require_GET", "site": "bare"},
        {"decorator": "django.views.decorators.http.require_POST", "site": "bare"},
        {"decorator": "django.views.decorators.http.require_safe", "site": "bare"},
    ],
}
METHODS_PATH = "kernel/tables/django/T-DJ-METHOD-DECORATORS.json"

# --- the in-body table (unit D-d, PAGE-D-d.2): the closed list of the six answering forms a view's first `if` may
# hold, each by import identity and the arguments it is read with, the two statuses, the request paths of the
# sign-in redirect and the logger form; names and statuses as data, never literals in a rule
# THE RELEASES the in-body table states: those at which every D-d premise stem has a row in the ledger (5.2.7 and
# 5.2.17: at every other release a stem's cited lines were read by no compare, or differ; lay_dd6.py's print)
INBODY_RELEASES = ["5.2.7", "5.2.17"]
INBODY = {
    "schema": "assure-core.django.inbody-answers/v1",
    "releases": INBODY_RELEASES,
    "rows": [
        {"form": "django.shortcuts.redirect", "statement": "return", "positional": "one_text",
         "keywords": {"permanent": "bool"}, "required": []},
        {"form": "django.contrib.auth.views.redirect_to_login", "statement": "return", "positional": "next_path",
         "keywords": {"login_url": "text", "redirect_field_name": "text"}, "required": []},
        {"form": "django.http.HttpResponseForbidden", "statement": "return", "positional": "none_or_one_text",
         "keywords": {"content_type": "text"}, "required": []},
        {"form": "django.http.HttpResponse", "statement": "return", "positional": "none_or_one_text",
         "keywords": {"status": "status", "content_type": "text"}, "required": ["status"]},
        {"form": "django.core.exceptions.PermissionDenied", "statement": "raise", "positional": "none_or_one_text",
         "keywords": {}, "required": []},
        {"form": "django.http.Http404", "statement": "raise", "positional": "none_or_one_text",
         "keywords": {}, "required": []},
    ],
    "statuses": [401, 403],
    "request_paths": {"attributes": ["request.path", "request.path_info"], "calls": ["request.get_full_path"]},
    "logger": {"factory": "logging.getLogger", "return_condition": "logging-call-returns",
               "methods": ["debug", "info", "warning", "error", "exception", "critical"]},
}
INBODY_PATH = "kernel/tables/django/T-DJ-INBODY-ANSWERS.json"

# --- the signin settings table: the release's default of SESSION_ENGINE and of the sign-in backends setting, each
# with its place in that release's archive (django/conf/global_settings.py), read as text out of the wheels of all
# twenty releases: each line the same bytes at all twenty. Its releases ARE the stock table's (one list, so the two
# cannot drift apart); the maker compares a setting the settings module binds with these values, never a value
# typed into a rule
SIGNIN = {
    "schema": "assure-core.django.signin-settings/v1",
    "releases": RELEASES,
    "rows": [
        {"default": "session_engine_default", "value": "django.contrib.sessions.backends.db",
         "place": "django/conf/global_settings.py:503"},
        {"default": "backends_default", "value": ["django.contrib.auth.backends.ModelBackend"],
         "place": "django/conf/global_settings.py:530"},
    ],
}
SIGNIN_PATH = "kernel/tables/django/T-DJ-SIGNIN-SETTINGS.json"

# --- the maker kinds ---------------------------------------------------------------------------------------------
CLOSED = ["str", "int", "bool", "none", "list", "tuple", "dict"]


# THE ASKING LINE's words of decorators_read (kernel/src/django/asking.rs), each with its reason word
ASKING = [("seed_and_store", "view_store_effect_not_read"), ("name_used", "view_name_use_not_read"),
          ("store_outside", "view_store_not_read"), ("parts_used", "view_parts_use_not_read"),
          ("handed_on", "view_handed_on")]


def o(name, typ, nullable=False, sort="value", words=None, names=None):
    d = {"name": name, "type": typ, "nullable": nullable}
    if words is not None:
        for word in words:
            if re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}", word) is None:
                raise ValueError(f"operand {name}: invalid vocabulary word {word!r}")
        d["words"] = words
    if names is not None:
        d["names"] = names
    d["sort"] = sort
    return d


S, I, B = "string", "integer", "boolean"
PLACE = [o("line", I, True), o("col", I, True), o("end_line", I, True), o("end_col", I, True)]
SETTINGS_VALUES = [
    o("settings_read", S, words=["complete", "gap"]),
    o("settings_module", S, True),
    o("named_by", S, True, words=["declaration", "launcher"]),
    o("release", S, True),
    o("secret_key_bound", B),
    o("mw", I, True), o("mw0", S, True), o("mw1", S, True),
    o("session_engine", S, True),
    o("apps", I, True), o("app0", S, True), o("app1", S, True), o("app2", S, True),
    o("login_url_slash", B, True),
    o("allowed_hosts", I, True),
    o("allowed_host_plain", B, True),
    o("others_off_default", I, True),
    o("session_engine_form", S, True, words=["default", "off_default", "unread"]),
    o("backends_form", S, True, words=["default", "off_default", "unread"]),
]
# IDENT-8: the form of the signing key the settings module binds, of SECRET_KEY_FALLBACKS, and whether the input issues a
# non-session credential keyed by it (kernel/src/django/key_form.rs); the place of the key's statement where its value
# was read
KEY_VALUES = [
    o("key_form", S, words=["not_read", "literal", "literal_default", "environment", "assumed_environment",
                            "unread_module", "unread", "unbound"]),
    o("fallbacks_form", S, words=["not_read", "unbound", "empty", "literal", "unread"]),
    o("key_issuer", S, words=["auth_app", "signing", "none", "unread", "candidate"]),
    o("path", S, True),
] + PLACE + [
    o("fallbacks_path", S, True),
    o("fallbacks_line", I, True),
    o("fallbacks_col", I, True),
    o("fallbacks_end_line", I, True),
    o("fallbacks_end_col", I, True),
]
LISTING_VALUES = [
    o("routes_read", S, words=["complete", "gap"]),
    o("entries", I), o("not_plain", I), o("repeated", I), o("unviewed", I), o("other_views", I),
    o("files_not_read", I), o("imports_not_modelled", I),
]
S_COPIES = ["settings_read", "named_by", "release", "secret_key_bound", "mw", "mw0", "mw1", "session_engine",
            "apps", "app0", "app1", "app2", "login_url_slash", "allowed_hosts", "allowed_host_plain",
            "others_off_default", "session_engine_form", "backends_form"]


def copies(prefix, names, of):
    out = []
    for n in names:
        src = next(x for x in of if x["name"] == n)
        c = dict(src)
        c["name"] = prefix + n
        out.append(c)
    return out


def kind(kid, lean, operands):
    return {"id": kid, "lean": lean, "writer": "fact_maker", "operands": operands}


MAKER_KINDS = [
    kind("django.assumed_shape", "djangoAssumedShape",
         [o("shape", S, sort="identity"), o("path", S, sort="identity"), o("line", I, sort="identity"),
          o("on_kind", "kind"),
          {"name": "on", "type": "reference", "nullable": False, "kind_operand": "on_kind", "sort": "identity"}]),
    kind("django.decl_settings_module", "djangoDeclSettingsModule",
         [o("pointer", S, sort="identity"), o("module", S)]),
    kind("django.launcher_default", "djangoLauncherDefault",
         [o("path", S, sort="identity"), o("line", I, sort="identity"), o("col", I, sort="identity"),
          o("end_line", I), o("end_col", I), o("launcher", S, words=["manage", "wsgi", "asgi"]),
          o("module_level", B), o("value_str", S, True)]),
    kind("django.settings_binding", "djangoSettingsBinding",
         [o("settings_module", S, sort="identity"), o("name", S, sort="identity"), o("path", S)] + PLACE +
         [o("form", S, words=CLOSED), o("value_str", S, True), o("value_int", I, True), o("value_bool", B, True),
          o("items", I, True)]),
    kind("django.settings_item", "djangoSettingsItem",
         [o("settings_module", S, sort="identity"), o("name", S, sort="identity"), o("index", I, sort="identity"),
          o("binding", S, names="django.settings_binding"), o("key_str", S, True), o("value_str", S, True),
          o("value_form", S, words=CLOSED)]),
    kind("django.urlconf_list", "djangoUrlconfList",
         [o("module", S, sort="identity"), o("path", S)] + PLACE +
         [o("form", S, words=["literal_list"]), o("entries", I)]),
    kind("django.url_entry", "djangoUrlEntry",
         [o("module", S, sort="identity"), o("index", I, sort="identity"),
          o("urlconf", S, names="django.urlconf_list"), o("path", S)] + PLACE +
         [o("constructor", S, words=["path", "re_path"]), o("route_value", S), o("route_form", S, words=["route", "regex"]),
          o("target", S, words=["include", "view"])]),
    kind("django.include_edge", "djangoIncludeEdge",
         [o("module", S, sort="identity"), o("index", I, sort="identity"), o("entry", S, names="django.url_entry"),
          o("child", S, words=["module"]), o("child_module", S)]),
    kind("django.view_ref", "djangoViewRef",
         [o("module", S, sort="identity"), o("index", I, sort="identity"), o("entry", S, names="django.url_entry"),
          o("view_kind", S, words=["function_def"]), o("definition", S, names="syn.definition"), o("qualified", S),
          o("def_path", S), o("def_line", I, True), o("is_async", B, True)]),
    kind("django.path_component", "djangoPathComponent",
         [o("module", S, sort="identity"), o("index", I, sort="identity"),
          o("layer", S, sort="identity", words=["middleware", "decorator"]), o("position", I, sort="identity"),
          o("view", S, names="django.view_ref"), o("settings_module", S, True), o("qualified", S),
          o("origin", S, words=["library", "repository"]), o("site_args", S, words=["bare", "keywords", "other"]),
          o("path", S)] + PLACE),
    kind("django.settings_state", "djangoSettingsState",
         [o("doc", S, sort="identity", words=["settings"])] + SETTINGS_VALUES),
    kind("django.key_form", "djangoKeyForm",
         [o("doc", S, sort="identity", words=["key"])] + KEY_VALUES),
    kind("django.key_form_assumption", "djangoKeyFormAssumption",
         [o("shape", S, sort="identity", words=["unread_settings_key_import"]),
          o("path", S, sort="identity"), o("line", I, sort="identity"),
          o("on_kind", "kind"),
          o("on", "reference") | {"kind_operand": "on_kind"}]),
    kind("django.listing_state", "djangoListingState",
         [o("doc", S, sort="identity", words=["urls"])] + LISTING_VALUES),
    kind("django.entry_guard", "djangoEntryGuard",
         [o("entry", S, sort="identity", names="django.view_ref"), o("is_async", B, True), o("params", I),
          o("body_plain", B), o("body_raises", B), o("decorators_read", S, words=["complete", "gap"] + [w for w, _ in ASKING]),
          o("decorators", I, True), o("signin_decorators", I, True), o("outer", S, True),
          o("outer_origin", S, True, words=["library", "repository"]), o("outer_call", B, True),
          o("method_decorators", I, True), o("decorators_uncredited", I, True),
          o("mw_read", S, words=["complete", "gap", "unbound"]), o("mw_listed", I, True), o("mw_not_stock", I, True),
          o("mw_signin", I, True), o("mw_template", I, True), o("public_listed", I, True), o("excluded_listed", I, True),
          o("ib_read", S, words=["complete", "gap", "default_not_read"]),
          o("ib_first", S, True, words=["not_is_authenticated", "is_anonymous", "other", "no_if"]),
          o("ib_request", B, True), o("ib_orelse", B, True), o("ib_answer", B, True), o("ib_unlisted", I, True)] +
         copies("s_", S_COPIES, SETTINGS_VALUES) + copies("l_", [x["name"] for x in LISTING_VALUES], LISTING_VALUES)),
]


def gc(cid, work, kinds, extents):
    return {"id": cid, "work": work, "kinds": kinds, "extents": extents}


RC, DE, IN = "reader_construct", "declaration", "input"
GAP_CONSTRUCTS = [
    gc("django.launcher_default_computed", [RC], ["django.launcher_default"], ["fact"]),
    gc("django.settings_module_not_named", [DE], ["django.settings_binding"], ["input"]),
    gc("django.launcher_defaults_differ", [DE], ["django.settings_binding"], ["input"]),
    gc("django.declared_module_not_in_input", [DE, IN], ["django.settings_binding"], ["input"]),
    gc("django.declared_module_below_top", [DE], ["django.listing_state"], ["input"]),
    gc("django.declared_modules_differ", [DE], ["django.settings_binding"], ["input"]),
    gc("django.settings_module_unread", [RC, IN], ["django.settings_binding"], ["input"]),
    gc("django.settings_value_unread", [RC], ["django.settings_binding"], ["name_in_scope"]),
    gc("django.root_urlconf_unread", [RC, IN], ["django.urlconf_list"], ["input"]),
    gc("django.urlconf_form_outside", [RC], ["django.urlconf_list"], ["module"]),
    gc("django.include_target_unread", [RC, IN], ["django.urlconf_list", "django.include_edge"], ["module", "fact"]),
    gc("django.entry_form_outside", [RC], ["django.url_entry"], ["fact"]),
    gc("django.view_unresolved", [RC], ["django.view_ref"], ["fact"]),
    gc("django.middleware_unread", [RC, IN], ["django.path_component"], ["input"]),
    gc("django.decorator_unresolved", [RC], ["django.path_component"], ["fact"]),
]

MAKER = {"schema": "assure-core.vocab.kind-file/v1", "name": "django_kinds_guard", "prefix": "django",
         "lean": "DjangoKindsGuard", "max_id_length": 128, "kinds": MAKER_KINDS, "gap_constructs": GAP_CONSTRUCTS}

# --- the words ---------------------------------------------------------------------------------------------------
# each word once, in the folds' order: the disproving word first, then each word of a thing not read or not of the
# form (each read not established), then holds, then the word of a part that binds nothing
WORDS_ORDER = [
    ("fails", "disproven"),
    ("settings_not_read", "not_established"),
    ("settings_not_declared", "not_established"),
    ("walk_not_read", "not_established"),
    ("middleware_not_read", "not_established"),
    ("middleware_unbound", "not_established"),
    ("middleware_not_stock", "not_established"),
    ("middleware_not_template", "not_established"),
    ("decorator_not_credited", "not_established"),
    ("signin_middleware_absent", "not_established"),
    ("decorators_not_read", "not_established"),
    ("session_engine_not_default", "not_established"),
    ("signin_backends_not_default", "not_established"),
    ("file_not_read", "not_established"),
    ("import_not_modelled", "not_established"),
    ("no_entry", "not_established"),
    ("view_parameter_default_not_read", "not_established"),
    ("view_name_use_not_read", "not_established"),
    ("view_store_effect_not_read", "not_established"),
    ("view_store_not_read", "not_established"),
    ("view_parts_use_not_read", "not_established"),
    ("view_handed_on", "not_established"),
    ("outside_form", "not_established"),
    ("holds", "holds"),
    ("no_case", "none"),
]
WORDS = [w for w, _ in WORDS_ORDER]
PARTS = ["entries", "listing"]
REQ = "IDENT-1"
KEY_REQ = "IDENT-8"


def akind(kid, lean, identity):
    return {"id": kid, "lean": lean, "writer": "evaluator",
            "operands": identity + [o("word", S, True, words=WORDS), {"name": "missing", "type": S, "nullable": True,
                                                                       "sort": "note"}]}


ANSWER_KINDS = [
    akind("djangoa.entry1", "djangoaEntry1",
          [o("entry", S, True, sort="identity"), o("area", S, sort="identity", words=["entry"])]),
    akind("djangoa.listing1", "djangoaListing1", [o("area", S, sort="identity", words=["listing"])]),
    akind("djangoa.fold_part", "djangoaFoldPart",
          [o("for", S, sort="identity", words=[REQ]), o("part", S, sort="identity", words=PARTS)]),
    akind("djangoa.obligation", "djangoaObligation", [o("obligation", S, sort="identity", words=[REQ, KEY_REQ])]),
]
ANSWERS = {"schema": "assure-core.vocab.kind-file/v1", "name": "django_kinds_guard_answers", "prefix": "djangoa",
           "lean": "DjangoKindsGuardAnswers", "max_id_length": 256, "kinds": ANSWER_KINDS}

WORDS_FILE = {
    "schema": "assure-core.vocab.words-file/v1",
    "answer_kinds": [
        {"kind": "djangoa.entry1", "stamp": [{"field": "area", "literals": ["entry"]}]},
        {"kind": "djangoa.listing1", "stamp": [{"field": "area", "literals": ["listing"]}]},
        {"kind": "djangoa.fold_part", "stamp": [{"field": "for", "literals": [REQ]}, {"field": "part", "literals": PARTS}]},
        {"kind": "djangoa.obligation", "stamp": [{"field": "obligation", "literals": [REQ, KEY_REQ]}]},
    ],
    "count_kinds": [],
    "words": WORDS,
    "readings": [{"word": w, "reading": r} for w, r in WORDS_ORDER],
    "order": WORDS,
}

# --- the rules ---------------------------------------------------------------------------------------------------
def lit(field, value):
    return {"kind": "literal", "field": {"name": field}, "value": value}


def cmp(field, op, value):
    return {"kind": "cmp", "field": {"name": field}, "value": str(value), "op": op}


def stamp(**kv):
    return {"entries": [{"out": {"name": k}, "from_field": None, "literal": v} for k, v in kv.items()]}


def row(rule_id, priority, order, kind_in, emit, keys, table, st, expects):
    return {
        "rule_id": rule_id, "profile": PROFILE, "schema_version": 1, "phase": "parse_binding", "priority": priority,
        "source_order": order, "input_kind": [kind_in], "bindings": [{"name": "over", "fact_kind": kind_in, "key": "id"}],
        "selector": [], "operation": "O14",
        "parameters": {"relation": {"facts": "over", "order": "source"},
                       "keys": [{"field": {"name": k}, "key_type": t} for k, t in keys],
                       "table": {"rows": [{"rank": i + 1, "when": w, "outcome": "selection", "reason_ref": r}
                                          for i, (w, r) in enumerate(table)]},
                       "stamp": st, "expects": expects},
        "domain": None, "cap": 4096, "coverage_required": False, "question": "other", "unknown": "unread",
        "refusal": None, "scope": "scoped", "emit": emit, "evidence": [], "order": [], "literal_refs": [],
        "policy_refs": [],
    }


# D-a and the walk: the declared settings module read, the URL walk read whole, its entries of the plain form
READ_WHOLE = [lit("s_settings_read", "complete"), lit("s_named_by", "declaration"), lit("l_routes_read", "complete"),
              cmp("l_entries", "ge", 1), cmp("l_not_plain", "le", 0), cmp("l_repeated", "le", 0),
              cmp("l_unviewed", "le", 0), cmp("l_files_not_read", "le", 0),
              cmp("l_imports_not_modelled", "le", 0)]
# D-b: every entry of the one literal list a row of the stock table, by its own text and of no file of the input
STOCK_LIST = [lit("mw_read", "complete"), cmp("mw_not_stock", "le", 0)]
# the sign-in settings at the release's default: a null operand (the settings not read, the table not held to the
# pin's release) never reaches holds
SIGNIN_DEFAULT = [lit("s_session_engine_form", "default"), lit("s_backends_form", "default")]
# D-c: the shape of a fails row beyond the read-whole and stock-list conditions and its body's form
FAILS_SHAPE = [cmp("public_listed", "le", 0), cmp("excluded_listed", "le", 0), lit("decorators_read", "complete"),
               cmp("decorators", "le", 0), lit("is_async", "false"), cmp("params", "ge", 1), cmp("params", "le", 1)]
ENTRY_TABLE = [
    ([lit("s_settings_read", "gap")], "settings_not_read"),
    ([lit("s_named_by", "launcher")], "settings_not_declared"),
    ([lit("l_routes_read", "gap")], "walk_not_read"),
    ([lit("mw_read", "gap")], "middleware_not_read"),
    ([lit("mw_read", "unbound")], "middleware_unbound"),
    ([lit("decorators_read", "gap")], "decorators_not_read"),
] + [
    # THE ASKING LINE (kernel/src/django/asking.rs): a view it withholds reads its word, never complete, so no row
    # below reaches holds or fails for it; each word its reason, a placeholder the scope reader words
    ([lit("decorators_read", read)], word) for read, word in ASKING
] + [
    ([cmp("mw_not_stock", "ge", 1)], "middleware_not_stock"),
    # a decorator of the chain credited neither as the bare sign-in decorator nor as a row of the method
    # decorators' table at its row's site form (the maker's count): not established, named
    ([lit("decorators_read", "complete"), cmp("decorators_uncredited", "ge", 1)], "decorator_not_credited"),
] + [
    # D-c holds: the bare sign-in decorator by import identity, once, over a function view, every other decorator
    # of the chain a row of the method decorators' table (call-through), with the framework's sign-in middleware
    # in the list
    (READ_WHOLE + STOCK_LIST + SIGNIN_DEFAULT + [cmp("mw_signin", "ge", 1), lit("decorators_read", "complete"),
                                lit("is_async", "false"), cmp("decorators", "ge", 1),
                                cmp("signin_decorators", "ge", 1), cmp("signin_decorators", "le", 1),
                                cmp("decorators_uncredited", "le", 0)], "holds"),
    # D-d holds: the project's own in-body test (PAGE-D-d.2), under no sign-in decorator, every decorator of the
    # chain a row of the method decorators' table (clause 6), the first group's middleware read (clause 5): the
    # first statement an `if` of one of the two signed-out spellings over the parameter `request` (clauses 1, 2),
    # no else or elif, its body logging lines and then one answering form of the in-body table (clauses 3, 4).
    # THE PARAMETERS' DEFAULTS: a default is evaluated where the def runs, at import; where all that holds
    # but a parameter, the first among them, has a default the Python half does not write as `literal` (the maker's
    # `ib_read` default_not_read), the view reads not established by its own word, ranked directly after the
    # holds rows
] + [
    (READ_WHOLE + STOCK_LIST + SIGNIN_DEFAULT + [cmp("mw_signin", "ge", 1), lit("decorators_read", "complete"),
                                lit("is_async", "false"), cmp("signin_decorators", "le", 0),
                                cmp("decorators_uncredited", "le", 0), lit("ib_read", read),
                                lit("ib_first", first), lit("ib_request", "true"), lit("ib_orelse", "false"),
                                lit("ib_answer", "true"), cmp("ib_unlisted", "le", 0)], word)
    for read, word in (("complete", "holds"), ("default_not_read", "view_parameter_default_not_read"))
    for first in ("not_is_authenticated", "is_anonymous")
] + [
    # NOT THE TEMPLATE'S LIST: everything a fails row below needs holds, but the read list is not exactly the stock
    # table's rows in their places (mw_template 0): the premise a disproven rests on
    # (plain_view_called_for_any_request) speaks of the seven in the project template's order only; one row for
    # each fails row, ranked directly before them
    (READ_WHOLE + STOCK_LIST + FAILS_SHAPE + [lit(body, "true"), cmp("mw_template", "le", 0)],
     "middleware_not_template")
    for body in ("body_plain", "body_raises")
] + [
    # D-c fails: an entry not declared public reached with no guard of any form the group reads, its body of a form
    # that holds no test, the walk, the settings and the files under the roots read whole, the list the template's
    # seven in its order
    (READ_WHOLE + STOCK_LIST + FAILS_SHAPE + [lit(body, "true"), cmp("mw_template", "ge", 1)], "fails")
    for body in ("body_plain", "body_raises")
] + [
    # the sign-in settings: SESSION_ENGINE and the sign-in backends setting each off the release's default, or in a
    # form the settings reader does not take whole (the maker's words; the default is the signin settings table's),
    # ranked below the fails rows, so an entry with no sign-in test on its path reads fails whatever the two settings
    # say, and above every other row of a word; the holds rows above read both at default (SIGNIN_DEFAULT), so an
    # off-default or unread setting never reaches holds
    ([lit(operand, form)], word)
    for operand, word in (("s_session_engine_form", "session_engine_not_default"),
                          ("s_backends_form", "signin_backends_not_default"))
    for form in ("off_default", "unread")
] + [
    ([cmp("mw_signin", "le", 0), lit("mw_read", "complete")], "signin_middleware_absent"),
    ([], "outside_form"),
]
LISTING_TABLE = [
    ([lit("routes_read", "gap")], "walk_not_read"),
    ([cmp("files_not_read", "ge", 1)], "file_not_read"),
    # an import whose files were sent and read and which the Python half does not model (a bare folder, another
    # spelling, a gap of no construct): ours to read, never a file to send; ranked after file_not_read
    ([cmp("imports_not_modelled", "ge", 1)], "import_not_modelled"),
    ([cmp("entries", "le", 0)], "no_entry"),
    ([], "no_case"),
]
FOLD = [([lit("word", w)], w) for w in WORDS]
# IDENT-8: the signing key of every non-session credential resolves to
# a configuration surface and never to a literal or a literal default in the repository. The settings module not read
# first; then no credential issued (nothing is sought); then a key bound in a module this reading does not follow, by
# an existing word; then an issuer not read (a literal key is no finding where no credential may be keyed by it); then
# the three disproving forms; holds only where the key is read from the environment and SECRET_KEY_FALLBACKS is
# unbound or empty; every other form outside it
KEY8_TABLE = [
    ([lit("key_issuer", "none")], "no_case"),
    ([lit("key_form", "literal")], "fails"),
    ([lit("key_form", "literal_default")], "fails"),
    ([lit("fallbacks_form", "literal")], "fails"),
    ([lit("key_form", "unread_module")], "import_not_modelled"),
    ([lit("key_issuer", "candidate")], "outside_form"),
    ([lit("key_issuer", "unread")], "settings_not_read"),
    ([lit("key_form", "not_read")], "settings_not_read"),
    ([lit("key_form", "environment"), lit("fallbacks_form", "unbound")], "holds"),
    ([lit("key_form", "environment"), lit("fallbacks_form", "empty")], "holds"),
    ([lit("key_form", "assumed_environment"), lit("fallbacks_form", "empty")], "holds"),
    ([], "outside_form"),
]


def rules():
    exp = lambda rid, **kv: {"rule_id": rid, "stamp": stamp(**kv)}
    return [
        row("dj_entry1", 0, 0, "django.entry_guard", "djangoa.entry1", [("entry", "string")], ENTRY_TABLE,
            stamp(area="entry"), []),
        row("dj_listing1", 0, 1, "django.listing_state", "djangoa.listing1", [], LISTING_TABLE,
            stamp(area="listing"), []),
        row("dj_entry1_part", 1, 2, "djangoa.entry1", "djangoa.fold_part", [], FOLD,
            stamp(**{"for": REQ, "part": "entries"}), [exp("dj_entry1", area="entry")]),
        row("dj_listing1_part", 1, 3, "djangoa.listing1", "djangoa.fold_part", [], FOLD,
            stamp(**{"for": REQ, "part": "listing"}), [exp("dj_listing1", area="listing")]),
        row("dj_guard1_obligation", 2, 4, "djangoa.fold_part", "djangoa.obligation", [], FOLD,
            stamp(obligation=REQ),
            [exp("dj_entry1_part", **{"for": REQ, "part": "entries"}),
             exp("dj_listing1_part", **{"for": REQ, "part": "listing"})]),
        row("dj_key8_obligation", 2, 5, "django.key_form", "djangoa.obligation", [], KEY8_TABLE,
            stamp(obligation=KEY_REQ), []),
    ]


# --- the claims table --------------------------------------------------------------------------------------------
# the premise rows, one release a row, read from the tree's own ledger (premises/PREMISES.json) by each row's alias
# P-LIB-DJANGO-SRC-<STEM>-<release>: the rows the first group's premise set lays, its sentences read from each
# release's source archive; the off-group session engine row (D10) is laid by none and named by no line. The ids
# are the ledger's, never written here: a row missing from the ledger stops this program.
def alias(stem, release):
    return "P-LIB-DJANGO-SRC-%s-%s" % (stem.upper().replace("_", "-"), release.replace(".", "-"))


def premise_ids(tree):
    with open(os.path.join(tree, "premises", "PREMISES.json"), encoding="utf-8") as f:
        rows = json.load(f)["premises"]
    by_alias = {}
    for r in rows:
        if r.get("alias") in by_alias:
            raise SystemExit("make_profile: the alias %s stands twice in the ledger" % r.get("alias"))
        by_alias[r.get("alias")] = r["id"]
    out = {}
    for rel in RELEASES:
        for stem in HOLDS_ROWS + [n for n in DISPROVEN_ROWS if n not in HOLDS_ROWS] + dd_rows(rel) + KEY8_ROWS:
            a = alias(stem, rel)
            if a not in by_alias:
                raise SystemExit("make_profile: no row of the ledger has the alias %s" % a)
            out.setdefault(rel, {})[stem] = by_alias[a]
    return out


# holds rests on D-a, D-b and D-c: every row of the set but the off-group one
HOLDS_ROWS = ["root_urlconf_names_root", "first_pattern_answers", "root_urlconf_and_middleware_constant_is_value_read",
              "middleware_chain_order_one_view_call", "stock_middleware_only_auth_binds_user",
              "middleware_entry_is_imported_dotted_path", "login_required_calls_view_for_authenticated",
              "user_is_signed_in_only_with_session_key", "method_decorators_call_view_or_405"]
# the in-body credit (D-d) rests besides on the eight stems of PREMISES-DJANGO-Dd.6.tsv, at the releases the in-body
# table states: holds at those releases names them too (a holds there may be the in-body credit's)
DD_ROWS = ["anonymous_user_flags", "signed_in_user_flags", "permission_denied_answers_403_without_rest_of_view",
           "http404_answers_404_without_rest_of_view", "view_return_is_the_response_and_ends_the_view",
           "redirect_shortcuts_return_redirect", "response_status_literal", "logger_call_hands_nothing_of_the_request"]
# signed_in_user_flags leaves every line's lists (and the under item's) with the restated sentences; its rows stay in
# the ledger, named by no line
DD_ROWS = [n for n in DD_ROWS if n != "signed_in_user_flags"]
# four answer families leave every line's holds list (and the under item's, since the claims word refuses an
# item naming a premise no line names); their rows stay in the ledger
DD_LEFT = ["http404_answers_404_without_rest_of_view", "permission_denied_answers_403_without_rest_of_view",
           "response_status_literal", "redirect_shortcuts_return_redirect"]
DD_ROWS = [n for n in DD_ROWS if n not in DD_LEFT]
# THE SIGN-IN LINES' THREE SOURCE FAMILIES: the rows of D-d that every release's ledger holds, each footed, are
# named by the line of every release, not of the in-body table's releases only (the in-body table still states
# 5.2.7 and 5.2.17); at those two the line names them as before
EVERY_RELEASE_DD_ROWS = ["anonymous_user_flags", "view_return_is_the_response_and_ends_the_view",
                         "logger_call_hands_nothing_of_the_request"]


def dd_rows(release):
    # the D-d rows the line of a release names, in DD_ROWS's order
    return [n for n in DD_ROWS if release in INBODY_RELEASES or n in EVERY_RELEASE_DD_ROWS]


# disproven rests on D-a, D-b and the walk to the one view, on none of the guard's rows, and on the row that a plain
# view is called for any request (plain_view_called_for_any_request)
DISPROVEN_ROWS = ["root_urlconf_names_root", "first_pattern_answers", "root_urlconf_and_middleware_constant_is_value_read",
                  "middleware_chain_order_one_view_call", "stock_middleware_only_auth_binds_user",
                  "middleware_entry_is_imported_dotted_path", "plain_view_called_for_any_request"]
# THE IMPORT READER'S LIMIT (e4e28fb36, "state the import-reader limit for stdlib, declared-library top names, and
# outside-library effects"), laid in the table by hand there and written here since: every Python line's second item
IMPORT_LIMIT = {"what": "This answer takes as given that the sent folder holds every module of the application that its files import by a name belonging to Python 3.14.8's standard library or by a name whose first part (in package-index normal form) matches a library named in the declaration; any such imported module absent from the sent folder is read as that outside library, and an unsent application module sharing that name is not read. It likewise takes as given that any module imported by another top-level name and used in the code, and absent from the sent folder, is an outside library, and that neither the import-time nor the runtime effects of any outside library (declared or unlisted) alter what this answer reads.",
                "work": "Send every module of the application that its files import, name each outside library in the declaration, and read each outside library at its release for import-time and runtime effects."}
# IDENT-8 rests, holds and disproven alike, on one row a release: the release's password-reset tokens and its signer
# are keyed by SECRET_KEY (and SECRET_KEY_FALLBACKS) where no key is handed to them
KEY8_ROWS = ["secret_key_keys_tokens_and_signing"]
KEY8_UNPROVED = [
    {"what": "The submitted code reaches its own modules and names only through its written imports and names, or through dynamic name lookups recorded by the syntax reader; a lookup by a computed name written in another form, a namespace taken as a mapping in another form, and an object reached through live runtime objects or frames are not read here.",
     "work": "Read every call in the submitted code whose callee is defined outside it against a closed list of callees that resolve a name from text, return a namespace as a mapping, or list live objects or frames."},
    {"what": "No theorem in this tree states that the rule this answer was read by says what the requirement's sentence says.",
     "work": "A Lean statement and its proof that where this rule's table answers holds over a document of facts, the requirement's sentence is true of every application those facts are true of."},
]
KEY8_LIMITS = [
    {"what": "This reads the key selected by Django's password-reset token generator or by a supported Signer or TimestampSigner call. When those calls use Django's settings, it reads SECRET_KEY and SECRET_KEY_FALLBACKS. Independently supplied values outside the supported literal forms remain unread.",
     "work": "On Enterprise: Supply the code that passes the effective key and fallback keys to each signer."},
    {"what": "An environment lookup names a configuration source. The value set in the process environment remains outside this reading.",
     "work": "On Enterprise: Supply the deployment configuration that identifies the source of the key without exposing the key's value."},
    {"what": "A call through a project or third-party configuration helper needs the implementation at the version the application uses, including any default and transformation of the value.",
     "work": "On Enterprise: Supply the helper's implementation at that version and the code that configures its defaults and transformations."},
]
KEY8_WORK = ("On Enterprise: Supply the effective settings and signer calls. Move a literal key or literal fallback "
             "to a configuration source and remove any literal default.")
KEY8_ASSUMPTION = {
    "kind": "django.key_form_assumption",
    "classes": [{
        "class": "django_settings_key_source",
        "kind": "subject",
        "shapes": ["unread_settings_key_import"],
        "sentence": ("The imported settings supply the signing key from a configuration source without a literal "
                     "value or default, preserve the observed signer and fallback settings, and supply no other signing key."),
        "closer": "On Enterprise: Supply the module imported at the named line and its key configuration.",
    }],
}
# the line's limit items: the first re-worded whole, the default settings item after it, the four laid with the restated sentences,
# then limits (a) and (b), two items each (given/limits.txt of the conditional restatement, word for word)
LIMITS = [
    {"what": "Read: the settings module the declaration names, and the URL lists and views reached from its ROOT_URLCONF, as written. A statement that runs when a module is imported and writes to a name or an object that another module defines (a setting, a decorator, a view, or the user class the sign-in test reads) is not read, in a module this answer reads as in any other; nor is what an application's ready hook does to them. Where a view turns a caller away by its own statement (a redirect, a response with status 401 or 403, or a raise of PermissionDenied or Http404), this answer reads that the statement ends the view for that caller; what is then sent, the page the project's handler403 or handler404 writes or the address a redirect names, is outside this answer.",
     "work": "A reading of the code each module runs at import time, the modules this answer reads among them, and of each listed application's ready hook, for a write to a setting, a rebinding of the sign-in decorator, of a method decorator or of a view, and a write to the user class."},
    IMPORT_LIMIT,
    {"what": "This answer takes the release's own defaults for SESSION_ENGINE and AUTHENTICATION_BACKENDS; whether the project sets either is not read. Where it sets one, the class it names decides which requests Django counts as signed in, and a request may be signed in by a road this answer does not read. A holds then says the test it credits turns away a caller that Django, so configured, does not count as signed in.",
     "work": "A reading of the project's values for SESSION_ENGINE and AUTHENTICATION_BACKENDS and of each class they name."},
    {"what": "The Python source is read as the interpreter at the stated release runs it: a return or a raise ends the function, an import binds the name the module defines, and a decorated name holds what its decorators return.",
     "work": "A statement, with its proof, that the reading of returns, raises, imports and decorators is the interpreter's at the stated release."},
    {"what": "Where the project sets LOGGING or LOGGING_CONFIG, what its logging handlers do with a record is not read.",
     "work": "A reading of the logging configuration the project sets and of each handler it names."},
    {"what": "The error handler views (handler400, handler403, handler404, handler500), the debug pages and a redirect a middleware answers with are not routes: any caller can reach them, and this requirement says nothing of what they return.",
     "work": "A requirement that speaks of the error handler views, the debug pages and a middleware's redirect, and a reading of what each returns."},
    {"what": "A fails names a request whose Host the application admits; whether ALLOWED_HOSTS admits any host is not read.",
     "work": "A reading of ALLOWED_HOSTS against the Host of the request a fails names."},
    {"what": "Where a step of Django's own fails before the view is called (the database or another service fails, a signal's receiver raises, the client disconnects), the caller gets an error answer or none; a holds counts that caller as turned away, and what the error answer says is not read.",
     "work": "A reading of what the application answers when a step of the framework fails."},
    {"what": "What a setting names for Django to call on the way to the view (a session engine, a message storage, a handler on a logger, an exception reporter), and code the project registers for Django to call there, is not read. Nor is a value of a setting that Django itself calls: a key of DATABASES that is a callable is called with the view where ATOMIC_REQUESTS is on, and what it returns stands in the view's place. A LOGIN_URL that is not a plain string is another: Django may call it, or what it wraps, to build the sign-in redirect. A fails says that no sign-in test stands on the path to the view for a request that reaches it, and such code may stop some callers first. A holds says the test it credits turns away a caller who has not signed in, and such code may sign a caller in before the test.",
     "work": "A reading of each class or function a setting names or holds or the project registers that Django calls before the view."},
    {"what": "Django is read as its release ships it, served through its own handler, one thread serving a request at a time. Three parts of Python's own library that these readings lean on (functools.wraps, contextlib.ContextDecorator and logging.config.dictConfig) are read as Python ships them. What the readings need of the first two was shown by a run on Python 3.10.22, 3.11.18, 3.12.3, 3.12.16, 3.13.18, 3.14.8 and 3.14.10; what they need of the third was shown on Python 3.14.8. What the readings need of asgiref, the library Django calls a view through (that it does not take a plain function for a coroutine function, and that each of its two adapters calls the function it was handed, once, with the arguments given), was shown by a run on those releases of Python with asgiref 3.8.1 to 3.13.0; the rest of asgiref is not read. On any other release of Python or of asgiref these are taken as shipped, not shown. The rest of Python's library that Django runs on the way is taken as Python ships it.",
     "work": "A reading of asgiref at its release."},
    {"what": "Where other code in the process changes Django's own code, Python's own library or built-in functions, the modules Python has loaded, asgiref, or the objects Django keeps or is handed for its own use, by any means (replacing a function, method or class, as an error-reporting or tracing library may; changing a value Django sets on one of its classes or modules; writing a value Django keeps for itself; a debugging hook that alters what running code does), or serves the application through a handler of its own, or changes one of Django's settings while the application runs, or where two threads act on one request at once, what follows is not read. Where the project's own code writes to an object Django made for the request (the request, its session or a response) or to Django's admin site, what follows from that write is not read.",
     "work": "A reading of each such library at its release for what it changes of Django, of Python's own library and of asgiref; and of the application's own handler, its changes to Django's classes, modules and settings, and its use of threads."},
]
UNPROVED = [
    {"what": "The checked code reaches its own modules and names only by its written imports and names, or by one of the written forms listed for the kind syn.dynamic_site (operand form) in kernel/vocab/SYN-KINDS.json; a lookup by a computed name written in any other way, a namespace taken as a mapping by a form not listed there, and an object reached through the runtime's own listing of live objects or frames are not seen by this check.",
     "work": "Read every call in the checked code whose callee is defined outside it against a closed list of callees that take a name as text and return a module or an attribute, that return a namespace as a mapping, or that list live objects or frames."},
    {"what": "No theorem in this tree states that the rule this answer was read by says what the requirement's sentence says.",
     "work": "A Lean statement and its proof that where this rule's table answers holds over a document of facts, the requirement's sentence is true of every application those facts are true of."},
]
# the product's ids: the rule's requirement IDENT-1 is the line IDENT-1 (its rule, premises and limits), and
# IDENT-2 to IDENT-11 are lines with no rule, which the claims word reads not established, reason unit_not_built;
# each with a work sentence that says in plain words the line is not built (once the standard library's copy)
UNBUILT_IDS = ["IDENT-%d" % n for n in range(2, 12) if n != 8]
UNBUILT_WORK = ("This engine does not read this requirement yet. Nothing was checked for it, and not established here "
                "is no finding about the application. What is needed: a rule for this requirement, the facts it reads "
                "and the premises it names.")


def req_n(oid):
    # a requirement's number, so that the lines stand in the catalogue's order (IDENT-2 to IDENT-11)
    return int(oid.split("-")[1])


def unbuilt_line(oid):
    return {"obligation_id": oid, "answer_kind": None, "answer_rule": None, "premise_ids": [],
            "disproven_premise_ids": [], "disproven_rests_on_nothing": None, "release": None, "theorem": None,
            "unproved": [], "work": UNBUILT_WORK}


# --- the answer items: the sentences of the five owner-act words, each held once under its word and
# keyed to the one row of the requirement's rule (`dj_guard1_obligation`, the answer rule of every IDENT-1 line) that
# writes that word, so the claim that row decides carries it as `answer_item`. Each text is laid byte for byte; two
# carry a mark filled here by program from its source: `<CLASS>` from the stock table's one row of role signin
# (STOCK, the table this program writes), and the mark of the sign-in backends setting from the text of the constant
# BACKENDS in TREE/kernel/src/django/derived_read.rs, the name read in the settings module; a restated source moves the
# filled string, and the table's bytes with it.
ANSWER_RULE = "dj_guard1_obligation"
CLASS_MARK = "<CLASS>"
BACKENDS_MARK = "«BACKENDS»"
BACKENDS_SOURCE = "kernel/src/django/derived_read.rs"
ANSWER_ITEMS = [
    ("settings_not_declared",
     "The declaration names no settings module. The one read was taken from a launcher's default, the second argument of `os.environ.setdefault(\"DJANGO_SETTINGS_MODULE\", ...)` in manage.py, wsgi.py or asgi.py, which gives way to a value set in the environment where the application runs.",
     "Name the settings module the application runs with in the declaration: an item of `config_surfaces` whose `assertion` reads `DJANGO_SETTINGS_MODULE=<module>`."),
    ("middleware_unbound",
     "The settings module read binds no `MIDDLEWARE`. The release's own default for it is not read, so which middleware stands before a view is not known.",
     "Bind `MIDDLEWARE` in the settings module, once, to a plain list or tuple of the middleware the application runs with."),
    ("signin_middleware_absent",
     "The `MIDDLEWARE` list read holds none of the release's sign-in middleware (<CLASS>). This requirement is read under it.",
     "Add <CLASS> to `MIDDLEWARE`. Where another component signs users in, that component needs a reading of its own, which this answer does not hold."),
    ("session_engine_not_default",
     "SESSION_ENGINE is set to something other than Django's default session store, or the settings module is written in a form from which this answer cannot tell what it is set to. This answer reads Django's default store only, so how this project's store decides that a request is signed in was not checked. Not established here is no finding about the application.",
     "If the project uses Django's default session store, leave SESSION_ENGINE out of the settings module the declaration names, or write it there once as one plain string, and this answer reads it. If the project needs another store, what is needed is a rule for that store, the facts it reads and the premises it names; this engine has none yet."),
    ("signin_backends_not_default",
     "«BACKENDS» is set to something other than Django's default backend, or the settings module is written in a form from which this answer cannot tell what it is set to. This answer reads Django's default backend only, so which requests this project's backends sign in was not checked. Not established here is no finding about the application.",
     "If the project uses Django's default backend alone, leave «BACKENDS» out of the settings module the declaration names, or write it there once as one plain list of one string, and this answer reads it. If the project needs other backends, what is needed is a rule for each, the facts it reads and the premises it names; this engine has none yet."),
]


def signin_class():
    """The `class` of the stock table's one row of role signin."""
    rows = [r["class"] for r in STOCK["rows"] if r["role"] == "signin"]
    if len(rows) != 1:
        raise SystemExit("make_profile: the stock table holds %d rows of role signin, not one" % len(rows))
    return rows[0]


def backends_name(tree):
    """The text of the constant BACKENDS in derived_read.rs, from its one line `const BACKENDS: &str = "...";`."""
    with open(os.path.join(tree, *BACKENDS_SOURCE.split("/")), encoding="utf-8") as f:
        found = [l for l in f.read().split("\n") if l.startswith("const BACKENDS: &str = \"")]
    if len(found) != 1 or not found[0].endswith("\";") or found[0].count("\"") != 2:
        raise SystemExit("make_profile: %s holds no one plain line of the constant BACKENDS" % BACKENDS_SOURCE)
    return found[0].split("\"")[1]


def answer_items(tree):
    """The claims table's `answer_items`: each item once under its word, each keyed to the one row of ANSWER_RULE that
    writes that word, its rank read from the rules this program writes."""
    fill = {CLASS_MARK: signin_class(), BACKENDS_MARK: backends_name(tree)}

    def filled(t):
        for mark, value in fill.items():
            t = t.replace(mark, value)
        return t

    rows = next(r for r in rules() if r["rule_id"] == ANSWER_RULE)["parameters"]["table"]["rows"]
    keys = []
    for word, _, _ in ANSWER_ITEMS:
        at = [r["rank"] for r in rows if r["reason_ref"] == word]
        if len(at) != 1:
            raise SystemExit("make_profile: %d rows of %s write %s, not one" % (len(at), ANSWER_RULE, word))
        keys.append({"rule_id": ANSWER_RULE, "rank": at[0], "word": word, "item": word})
    return {"items": {word: {"what": filled(what), "work": filled(work)} for word, what, work in ANSWER_ITEMS},
            "rows": sorted(keys, key=lambda k: k["rank"])}


WITHHELD_ASSUMPTIONS = {
    "kind": "django.withheld_assumption",
    "classes": [
        {
            "class": "env-mutation",
            "kind": "surroundings",
            "shapes": ["env-mutation"],
            "sentence": "The environment operation at the listed place completes without changing the Django settings or Python imports used by this answer. This also applies to any calls through the listed reference.",
            "closer": "On Enterprise: follow the environment operation or calls through the reference at the listed place, and establish the effective settings and import path after it runs.",
        },
        {
            "class": "local-pkg-shadow",
            "kind": "surroundings",
            "shapes": ["local-pkg-shadow"],
            "sentence": "At the listed import, the application resolves logging to Python's standard library in the runtime configuration used by this route.",
            "closer": "On Enterprise: provide the deployed startup import path and the resolved origin of logging at the listed import.",
        },
        {
            "class": "logging-call-returns",
            "kind": "surroundings",
            "shapes": ["logging-call-returns"],
            "sentence": "At each listed line, the application uses the standard Python logger and the logging call, including its configured handlers and filters, returns normally without changing the request or the denial that follows.",
            "closer": "On Enterprise: trace the listed logging calls with the deployed import path, logging configuration, handlers and filters to establish their return and effects before the denial.",
        },
    ],
}


WITHHELD_OPERANDS = [
    o("shape", S, sort="identity"),
    o("path", S, sort="identity"),
    o("line", I, sort="identity"),
    o("on_kind", "kind", sort="identity"),
    {"name": "on", "type": "reference", "nullable": False, "kind_operand": "on_kind", "sort": "identity"},
]
WITHHELD_MAKER = {
    **MAKER,
    "name": "django_withheld_maker",
    "lean": "DjangoWithheldMaker",
    "kinds": [kind("django.withheld_assumption", "djangoWithheldAssumption", WITHHELD_OPERANDS)],
}
WITHHELD_MAKER.pop("gap_constructs", None)
WITHHELD_ANSWERS = {
    **ANSWERS,
    "name": "django_withheld_answers",
    "lean": "DjangoWithheldAnswers",
    "kinds": [],
}


PAS_ASSUMPTIONS = {
    "kind": "django.assumed_shape",
    "classes": [
        {
            "class": "decorator_form",
            "kind": "subject",
            "shapes": [
                "django.decorator_form"
            ],
            "sentence": "The decorator at the listed lines applies or preserves the guard read for this view without bypassing, weakening, or adding authentication outside it.",
            "closer": "On Enterprise: add a profile rule and version-pinned premise covering that decorator call form, custom wrapper, or decorator expression, or apply bare @login_required directly."
        },
        {
            "class": "view_form",
            "kind": "subject",
            "shapes": [
                "django.view_form"
            ],
            "sentence": "The view at the listed lines answers requests under the guard read for this route, even though it is an async view, class-based view, nested yield form, or call expression not read directly.",
            "closer": "On Enterprise: add a profile rule that reads async views, class-based views, nested yield scopes, or that URL view expression directly, or route the path to a plain synchronous view function."
        },
        {
            "class": "urlconf_form",
            "kind": "subject",
            "shapes": [
                "django.urlconf_form"
            ],
            "sentence": "The non-literal urlpatterns expression, route pattern, or computed include() target at the listed lines registers no route that alters the route set read for this claim.",
            "closer": "On Enterprise: add a URLconf evaluation rule that resolves computed urlpatterns, route variables, and dynamic include() targets, or write urlpatterns as a single literal list of static path() entries."
        },
        {
            "class": "view_default_expr",
            "kind": "subject",
            "shapes": [
                "django.view_default_expr"
            ],
            "sentence": "The non-literal parameter default expression on the view at the listed lines has no side effect that alters authentication, settings, or the guard when the module loads.",
            "closer": "On Enterprise: trace the expression evaluated in that parameter default to establish its import-time effects, or replace the parameter default with a literal value."
        },
        {
            "class": "claim_file_unread",
            "kind": "subject",
            "shapes": [
                "django.claim_file_unread"
            ],
            "sentence": "The unread repository file at the listed path holding this claim's own route, view, or guard implements the route and guard behaviour read for this claim without bypassing authentication.",
            "closer": "On Enterprise: include the listed claim file with valid Python syntax, UTF-8 encoding, within size bounds, and under a declared import root so the run reads it in full."
        },
        {
            "class": "non_local_store",
            "kind": "surroundings",
            "shapes": [
                "django.non_local_store"
            ],
            "sentence": "No attribute or subscript assignment at the listed lines replaces login_required, the view, Django's authentication helpers, or settings this answer rests on.",
            "closer": "On Enterprise: add a whole-program alias and store trace that resolves the target of each listed assignment, or restrict assignments to direct, non-hook attributes on self or cls inside a method, or on function-local variables."
        },
        {
            "class": "dynamic_site",
            "kind": "surroundings",
            "shapes": [
                "django.dynamic_site"
            ],
            "sentence": "No dynamic call or namespace access (such as setattr, delattr, vars, globals, locals, exec, eval, __setattr__, __dict__, or __wrapped__) at the listed lines rebinds the guard, view, or Django authentication objects.",
            "closer": "On Enterprise: add a dynamic-site rule that resolves the target object and attribute name at each listed line, or replace those dynamic calls or namespace accesses with static Python."
        },
        {
            "class": "name_handed_on",
            "kind": "surroundings",
            "shapes": [
                "django.name_handed_on"
            ],
            "sentence": "No code that receives the view, guard, URL list, or settings object handed on or aliased at the listed lines modifies, unwraps, or appends unguarded routes to it.",
            "closer": "On Enterprise: trace every downstream consumer of that passed or aliased reference across files to establish that the view, guard, urlpatterns, and settings remain unchanged."
        },
        {
            "class": "settings_toplevel_call",
            "kind": "surroundings",
            "shapes": [
                "django.settings_toplevel_call"
            ],
            "sentence": "The top-level function call in the Django settings module at the listed lines does not alter MIDDLEWARE, AUTHENTICATION_BACKENDS, SESSION_ENGINE, or Django's authentication state.",
            "closer": "On Enterprise: trace the body of that top-level settings helper call to establish its effect on settings and authentication state, or define settings as plain module-level literals."
        },
        {
            "class": "settings_not_declared",
            "kind": "surroundings",
            "shapes": [
                "django.settings_not_declared"
            ],
            "sentence": "The running application uses the DJANGO_SETTINGS_MODULE default found in manage.py, wsgi.py, or asgi.py rather than an environment override.",
            "closer": "On Enterprise: declare DJANGO_SETTINGS_MODULE=<module> explicitly in the repository declaration's config_surfaces, or bind the run to the deployment's pinned environment configuration."
        },
        {
            "class": "middleware_form_unread",
            "kind": "surroundings",
            "shapes": [
                "django.middleware_form_unread"
            ],
            "sentence": "The computed MIDDLEWARE expression at the listed lines includes Django's required authentication middleware and adds no middleware that alters authentication.",
            "closer": "On Enterprise: add a settings evaluation rule that resolves that MIDDLEWARE expression directly, or define MIDDLEWARE as a plain literal list or tuple of dotted strings."
        },
        {
            "class": "middleware_custom",
            "kind": "surroundings",
            "shapes": [
                "django.middleware_custom"
            ],
            "sentence": "The custom or non-default middleware list at the listed lines neither bypasses authentication nor guards unguarded views differently from Django's modelled middleware stack.",
            "closer": "On Enterprise: add a profile rule and version-pinned premise modelling each listed custom middleware class so its effect on request.user and unauthenticated requests is established."
        },
        {
            "class": "session_engine_custom",
            "kind": "surroundings",
            "shapes": [
                "django.session_engine_custom"
            ],
            "sentence": "The custom or unread SESSION_ENGINE setting at the listed lines does not treat an anonymous request as signed in.",
            "closer": "On Enterprise: add a profile rule and version-pinned premise for that session store so its session loading is established, or use Django's default session engine."
        },
        {
            "class": "auth_backends_custom",
            "kind": "surroundings",
            "shapes": [
                "django.auth_backends_custom"
            ],
            "sentence": "The custom or unread AUTHENTICATION_BACKENDS setting at the listed lines signs in only visitors who present valid credentials.",
            "closer": "On Enterprise: add a profile rule and version-pinned premise for each listed authentication backend, or use Django's default ModelBackend alone."
        },
        {
            "class": "auxiliary_file_unread",
            "kind": "surroundings",
            "shapes": [
                "django.auxiliary_file_unread"
            ],
            "sentence": "No code in the unread auxiliary repository file at the listed path replaces login_required, the view, urlpatterns, or Django settings.",
            "closer": "On Enterprise: include the listed auxiliary file with valid Python syntax, UTF-8 encoding, within size bounds, and under a declared import root so the run reads it in full."
        },
        {
            "class": "import_unread",
            "kind": "surroundings",
            "shapes": [
                "django.import_unread"
            ],
            "sentence": "No dynamic import, star import, import cycle, module __getattr__, or missing imported module at the listed lines loads code that alters the guard, view, or routing.",
            "closer": "On Enterprise: supply any missing module and add a rule resolving that dynamic import, star import, import cycle, or module __getattr__, or replace it with static explicit imports."
        },
        {
            "class": "local_package_shadow_unreached",
            "kind": "surroundings",
            "shapes": [
                "django.local_package_shadow_unreached"
            ],
            "sentence": "No local django package or module at the listed path shadows or alters the Django authentication modules this answer rests on.",
            "closer": "On Enterprise: resolve module import precedence and read any local django module in full to establish that it does not shadow Django's authentication modules, or remove the local django package from the repository."
        }
    ]
}


def claims(PREMISE_IDS, ANSWER_ITEMS_MEMBER):
    return {
        "schema": "assure-core.claims.answer-table/v1",
        "profile_id": WORD,
        "stack": WORD,
        "release": {"kind": "pysyn.pinned_package", "operand": "release", "where": {"operand": "package", "text": "django"}},
        "under": [
            {"subject": "interpreter.release", "kind": "pysyn.declared_interpreter_release", "operand": "release",
             "text": None, "where": None,
             "premises": [PREMISE_IDS[r][n] for r in RELEASES
                          for n in HOLDS_ROWS + [m for m in DISPROVEN_ROWS if m not in HOLDS_ROWS] + dd_rows(r) + KEY8_ROWS]},
        ],
        # one line a release, the same in every member but the two premise lists: a claim is the first line that reads
        # holds or disproven, and a premise is asked the release its footing lists
        "lines": [
            {"obligation_id": REQ, "answer_kind": "djangoa.obligation", "answer_rule": "dj_guard1_obligation",
             "premise_ids": [PREMISE_IDS[r][n] for n in HOLDS_ROWS + dd_rows(r)],
             "disproven_premise_ids": [PREMISE_IDS[r][n] for n in DISPROVEN_ROWS],
             "disproven_rests_on_nothing": None, "release": None, "theorem": None, "unproved": UNPROVED,
             "work": "A footing for each premise this line names, and an application in the first group's form: its declared settings module read whole, its MIDDLEWARE every entry a row of the stock table, each entry a function view under the framework's bare sign-in decorator and the release's method decorators only or, for a disproven, under none.",
             "limits": LIMITS}
            for r in RELEASES
        ] + [unbuilt_line(i) for i in UNBUILT_IDS if req_n(i) < req_n(KEY_REQ)] + [
            {"obligation_id": KEY_REQ, "answer_kind": "djangoa.obligation", "answer_rule": "dj_key8_obligation",
             "premise_ids": [PREMISE_IDS[r][n] for n in KEY8_ROWS],
             "disproven_premise_ids": [PREMISE_IDS[r][n] for n in KEY8_ROWS],
             "disproven_rests_on_nothing": None, "release": None, "theorem": None, "unproved": KEY8_UNPROVED,
             "work": KEY8_WORK, "limits": KEY8_LIMITS}
            for r in RELEASES
        ] + [unbuilt_line(i) for i in UNBUILT_IDS if req_n(i) > req_n(KEY_REQ)],
        "word_readings": {w: r for w, r in WORDS_ORDER if w != "no_case"},
        "no_case": {"word": "no_case",
                    "work": "Nothing within the read scope was found for this requirement; credentials or routes outside the stated reading scope are not read here."},
        "stated": [
            {"subject": "django.release", "kind": "pysyn.pinned_package", "operand": "release",
             "where": {"operand": "package", "text": "django"}},
            {"subject": "interpreter.release", "kind": "pysyn.declared_interpreter_release", "operand": "release",
             "where": None},
        ],
        "answer_items": ANSWER_ITEMS_MEMBER,
        "assumed_shapes": [PAS_ASSUMPTIONS, WITHHELD_ASSUMPTIONS, KEY8_ASSUMPTION],
    }


HEAD = {
    "schema": "assure-core.profile.head/v2",
    "profile": WORD,
    "tree_vocabulary": [{"path": "kernel/vocab/%s" % n, "open": True, "cut": True}
                        for n in ("SYN-KINDS.json", "PYSYN-KINDS.json", "TRUNK-KINDS.json")],
    "group_vocabulary": {"KINDS.maker.json": {"open": True, "cut": True}, "KINDS.answers.json": {"open": True, "cut": True}},
    "declaration_rows": None,
    "declaration_listing": None,
    "interpreter": {"release": "3.14.8", "tables": [{"name": "interpreter-builtin-names.json",
                                                     "path": "kernel/tables/3.14.8/interpreter-builtin-names.json"}]},
    "tables": [{"name": "module-own-names.json", "path": "kernel/tables/3.14.8/module-own-names.json"},
               {"name": "module-file-endings.json", "path": "kernel/tables/3.14.8/module-file-endings.json"},
               {"name": "interpreter-library-names.json", "path": "kernel/tables/3.14.8/interpreter-library-names.json"},
               {"name": "interpreter-library-modules.json", "path": "kernel/tables/3.14.8/interpreter-library-modules.json"},
               {"name": "T-DJ-STOCK-MIDDLEWARE.json", "path": STOCK_PATH},
               {"name": "T-DJ-METHOD-DECORATORS.json", "path": METHODS_PATH},
               {"name": "T-DJ-INBODY-ANSWERS.json", "path": INBODY_PATH},
               {"name": "T-DJ-SIGNIN-SETTINGS.json", "path": SIGNIN_PATH}],
    "takes_record": False,
    "caps": ["kernel/vocab/EVALUATOR-CAPS.json", "kernel/vocab/SYNTAX-CAPS.json"],
}


def text(obj):
    return (json.dumps(obj, indent=1, ensure_ascii=True) + "\n").encode("ascii")


def identity_profile(tree):
    """Compose the per-obligation release bindings against this tree's named premise records."""
    with open(os.path.join(tree, "kernel", "cases", "django-guard", "identity-claims.json"), encoding="utf-8") as f:
        source = json.load(f)
    with open(os.path.join(tree, "premises", "PREMISES.json"), encoding="utf-8") as f:
        aliases = {record["alias"]: record["id"] for record in json.load(f)["premises"]}

    table = claims(premise_ids(tree), answer_items(tree))
    lines_by_id = {}
    under = table["under"][0]["premises"]
    for obligation in source["obligations"]:
        lines = []
        for binding in obligation["bindings"]:
            releases = RELEASES if binding.get("django_releases") else [""]
            for release in releases:
                resolve = lambda names: [aliases[name.format(release=release.replace(".", "-"))] for name in names]
                positive = resolve(binding["holds"])
                contrary = resolve(binding["disproven"])
                lines.append(dict(obligation["line"], premise_ids=positive, disproven_premise_ids=contrary,
                                  release=binding["release"]))
                for premise in positive + contrary:
                    if premise not in under:
                        under.append(premise)
        lines_by_id[obligation["line"]["obligation_id"]] = lines
    table["lines"] = [row for current in table["lines"]
                      for row in lines_by_id.get(current["obligation_id"], [current])]
    table["stated"].extend(source["stated"])
    for item in source["under"]:
        table["under"].append(dict(item, premises=[aliases[name] for name in item["premises"]]))
    table["assumed_shapes"].extend(source["assumed_shapes"])
    table["answer_items"]["items"].update(source["answer_items"]["items"])
    table["answer_items"]["rows"].extend(source["answer_items"]["rows"])
    words = dict(WORDS_FILE, answer_kinds=WORDS_FILE["answer_kinds"] + source["answer_kinds"])
    return table, words


def files(tree):
    base = os.path.join(tree, "kernel", "profiles", "python", "django")
    table, words = identity_profile(tree)
    return [
        (os.path.join(base, "HEAD.json"), text(HEAD)),
        (os.path.join(base, "WORDS.json"), text(words)),
        (os.path.join(base, "CLAIMS-TABLE.json"), text(table)),
        (os.path.join(base, "identity", "RULES.json"), text(rules())),
        (os.path.join(base, "identity", "KINDS.maker.json"), text(MAKER)),
        (os.path.join(base, "identity", "KINDS.answers.json"), text(ANSWERS)),
        (os.path.join(base, "withheld", "RULES.json"), text([])),
        (os.path.join(base, "withheld", "KINDS.maker.json"), text(WITHHELD_MAKER)),
        (os.path.join(base, "withheld", "KINDS.answers.json"), text(WITHHELD_ANSWERS)),
        (os.path.join(tree, *STOCK_PATH.split("/")), text(STOCK)),
        (os.path.join(tree, *METHODS_PATH.split("/")), text(METHODS)),
        (os.path.join(tree, *INBODY_PATH.split("/")), text(INBODY)),
        (os.path.join(tree, *SIGNIN_PATH.split("/")), text(SIGNIN)),
    ]


def main(argv):
    if len(argv) not in (1, 2) or (len(argv) == 2 and argv[1] != "--check"):
        print("usage: make_profile.py TREE [--check]", file=sys.stderr)
        return 2
    tree, check = argv[0], len(argv) == 2
    differs = 0
    for path, b in files(tree):
        if check:
            try:
                with open(path, "rb") as f:
                    same = f.read() == b
            except OSError:
                same = False
            if not same:
                print("differs: %s" % os.path.relpath(path, tree), file=sys.stderr)
                differs += 1
            continue
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(b)
        print("wrote %s (%d bytes)" % (os.path.relpath(path, tree), len(b)))
    return 1 if differs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
