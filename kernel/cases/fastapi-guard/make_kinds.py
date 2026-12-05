"""Writes the FastAPI group's maker kind file and its operand table from one list.

    python3.14 -I -B make_kinds.py OUT_DIR

OUT_DIR/KINDS.maker.json is the kind file (assure-core.vocab.kind-file/v1), the bytes json.dumps(obj, indent=1) and a
line feed. OUT_DIR/KINDS.md is the table: for each operand, where it is read from, what is written when the thing is
absent, and what is written when it is of another shape. Both come from the one list below, so they cannot disagree.
Stdlib only. It reads nothing and prints one line a file written.
"""
import json
import os
import re
import sys

FIVE = ["get", "post", "put", "patch", "delete"]
# what the tree's reader of a declaration refuses, or reads as no object: said once, used by three texts
NOT_ONE = ("not read as one JSON object by the tree's reader of a declaration (they are no JSON, or no object, or "
           "hold a key twice, or nest containers deeper than 256, or hold an integer of more than 4300 digits)")
ATTRIBUTES = FIVE + ["head", "options", "trace", "api_route", "websocket", "add_api_route",
                     "add_api_websocket_route", "route", "add_route", "websocket_route", "add_websocket_route"]


# the tried pairs no longer bind: the route's kind carries no membership over the trunk's pair
TREE_LOOKUPS = []
# the in-body form (a guard called in the handler's body): whether the handler's own scope holds a call, and whether a definition, a
# comprehension, a generator expression or a type alias is opened in it; read by the lines off a tried application at the none words
IN_BODY_LOOKUPS = [
    {"name": "handler_calls", "way": "member", "in": "syn.call",
     "key": [{"asker": "handler_scope", "in": "scope"}], "some": "calls", "none": "no_call"},
    {"name": "handler_nests", "way": "member", "in": "syn.definition",
     "key": [{"asker": "handler_scope", "in": "written_in"}], "some": "nests", "none": "no_nest"},
    {"name": "handler_comprehensions", "way": "member", "in": "syn.scope",
     "key": [{"asker": "handler_scope", "in": "parent"}, {"literal": "comprehension", "in": "scope_kind"}],
     "some": "nests", "none": "no_nest"},
    {"name": "handler_generator_expressions", "way": "member", "in": "syn.scope",
     "key": [{"asker": "handler_scope", "in": "parent"}, {"literal": "generator_expression", "in": "scope_kind"}],
     "some": "nests", "none": "no_nest"},
    {"name": "handler_type_aliases", "way": "member", "in": "syn.scope",
     "key": [{"asker": "handler_scope", "in": "parent"}, {"literal": "type_alias", "in": "scope_kind"}],
     "some": "nests", "none": "no_nest"},
]


def op(name, ty, nullable, sort, read, absent, other, **extra):
    d = {"name": name, "type": ty, "nullable": nullable}
    d.update(extra)
    d["sort"] = sort
    return {"decl": d, "read": read, "absent": absent, "other": other}


def place(of):
    never = "no fact is made"
    return [
        op("path", "string", False, "identity", "`path` of " + of, never, never),
        op("node", "integer", False, "identity", "`node` of " + of, never, never),
        op("line", "integer", False, "value", "`line` of " + of, never, never),
        op("col", "integer", False, "value", "`col` of " + of, never, never),
        op("end_line", "integer", False, "value", "`end_line` of " + of, never, never),
        op("end_col", "integer", False, "value", "`end_col` of " + of, never, never),
    ]


def words(*w):
    return {"words": list(w)}


def bound(what):
    return [
        op("bound_form", "string", False, "value",
           "the syn.statement that holds the call (class Assign, body field module) and the syn.binding of construct "
           "assign written by it", "`other`: the call is not the whole value of a module-level assignment",
           "`other`: two targets or more, a target that is not one name, an annotated or augmented assignment",
           **words("module_name", "other")),
        op("name", "string", True, "value", "`name` of that syn.binding; where that binding is not told (the count of "
           "its name is not told, or no binding fact stands beneath a gap of the closed list), the name as written "
           "at the assignment's target, with `binding_count` null under `fastapi.name_not_told`",
           "null, gap `fastapi.construction_not_named`", "null, gap `fastapi.construction_not_named`"),
        op("binding_count", "integer", True, "value",
           "`count` of the syn.binding_count of that name in the module's scope",
           "null where `name` is null (no second gap)",
           "null, gap `fastapi.binding_count_unread`, where the Python half makes no count for the name; null, gap "
           "`fastapi.name_not_told`, where the count stands and is not told (its fact is not known, or a gap "
           "names it)"),
    ]


def owner(what):
    return [
        op("owner_form", "string", False, "value",
           "the receiver of " + what + ": a syn.reference of form name whose syn.binding_site names the one binding "
           "of a fastapi.application or fastapi.router fact", "`unread`: the receiver is no name",
           "`unread`: the name is bound twice or more, is bound outside the read set, or names no construction",
           **words("application", "router", "unread")),
        op("owner_kind", "kind", True, "value", "the kind of the fact the receiver names",
           "null, gap `fastapi.owner_unread`", "null, gap `fastapi.owner_unread`"),
        op("owner", "reference", True, "value", "the id of that fact", "null, the same gap", "null, the same gap",
           kind_operand="owner_kind"),
    ]


def deps(call):
    return [
        op("dependencies_form", "string", False, "value",
           "the syn.call_argument of " + call + " whose keyword is `dependencies`", "`absent`",
           "`other`: the value is not a list display, or holds a starred item", **words("absent", "list_literal", "other")),
        op("dependencies", "integer", True, "value", "`items` of that argument's syn.literal", "0",
           "null, gap `fastapi.dependencies_not_listed`"),
    ]


def prefix(call):
    return [
        op("prefix_form", "string", False, "value",
           "the syn.call_argument of " + call + " whose keyword is `prefix`", "`absent`",
           "`other`: the value is not one str literal", **words("absent", "str_literal", "other")),
        op("prefix", "string", True, "value", "`value_str` of that argument's syn.literal", "the empty text",
           "null, gap `fastapi.prefix_not_literal`"),
    ]


KINDS = [
    {
        "id": "fastapi.application", "lean": "fastapiApplication",
        "one": "One fact for each syn.call whose callee is a name or attribute chain that the Python half resolves "
               "(syn.binding_site, pysyn.import_link) to `fastapi.FastAPI` or `fastapi.applications.FastAPI`. A file "
               "with no pysyn.module_name gives no fact.",
        "operands": place("the syn.call") + [
            op("module", "string", False, "value", "`module` of the file's pysyn.module_name", "no fact is made",
               "no fact is made"),
            op("module_form", "string", False, "value", "`is_package_init` of the file's pysyn.module_name",
               "no fact is made", "`package_init` where it is true, `module` where it is false",
               **words("module", "package_init")),
            op("call", "string", False, "value", "the id of the syn.call", "no fact is made", "no fact is made",
               names="syn.call"),
            op("arguments_form", "string", False, "value", "`positional`, `keywords`, `has_star` and "
               "`has_double_star` of the syn.call", "`none`: no argument is written",
               "`some`: one argument or more, or a starred argument", **words("none", "some")),
        ] + bound("application") + [
            op("surface_form", "string", False, "value",
               "every syn.reference of the read set whose syn.binding_site names the application's binding; "
               "every syn.import with its syn.import_target, and every syn.dynamic_site, of the read set",
               "`unread`: `name` is null or `binding_count` is not 1",
               "`registrations_only` ONLY where a fact tells each of these: every reference to the application's "
               "binding is the receiver of a decorator call of get, post, put, patch or delete; no file of the "
               "read set imports a module of the input by a plain import (`import M`, `import M as X`) or a star "
               "import; no from-import of the read set takes the application's name from its module, or takes "
               "as a name the application's module or a package above it; the read set holds no "
               "syn.dynamic_site. `other`: one of those is seen (a mount, an include, a middleware, a method "
               "call, the name handed on or stored; the application reached through its module, through an "
               "import of its name, or by a computed lookup). `unread`: a file of the read set is not accepted; "
               "a syn.binding_site, syn.import or syn.import_target of the read set is not known; the "
               "pysyn.import_link of the application's name at the scope that binds it is not known, or a gap "
               "names that link (what reads the name is then not told, whatever the binding sites say; the "
               "maker's further loop, over links of ANOTHER scope, asks each link's status before its site: a "
               "link of another scope and of this name that is not known, or that a gap names, reads `unread`; "
               "a known one whose site is this binding reads `other`. No fact reaches either arm: the Python "
               "half keys a link by the scope that binds the name, and a link's site is a binding of that same "
               "scope; counted over the documents the makers write for this folder's cases run from source, no "
               "link's site is of another scope. No row can be made for the loop and none tries it); a syn.gap "
               "withholds the kind syn.import, syn.import_target or syn.dynamic_site; and, gap "
               "`fastapi.python_fact_absent`, where this tree's kinds declare no syn.dynamic_site",
               **words("registrations_only", "other", "unread")),
            op("name_values", "string", False, "value", "`name`",
               "`unread`: `name` is null",
               "`tried`: any name, lifted with no premise (the name the declaration's module binds is no "
               "framework behaviour); `untried` is no longer written",
               **words("tried", "untried", "unread")),
            op("names_form", "string", False, "value",
               "the syn.reference that is the callee of the application's call, its syn.binding_site, and the "
               "syn.import that binds its name",
               "no fact is made",
               "`row_form`: the construction is written as the bare name `FastAPI`, a name bound once in the "
               "module by `from fastapi import FastAPI` with no alias, that import a statement of the module's own "
               "body, as the cited rows' statements give it; "
               "`other`: any other spelling that reaches the same class (an alias, a dotted name through a plain "
               "import, an import from a submodule of the package); `unread`: the binding the constructor's name "
               "resolves to is not told (the count of that name in its scope is not told): the spelling is not "
               "read, and the width word is not written on its account",
               **words("row_form", "other", "unread")),
            op("module_statements", "string", False, "value",
               "the syn.statement facts of the application's module that are statements of the module's own body "
               "(owned by no statement and no definition), each held to a closed list: an ImportFrom of no "
               "relative level every name of which is bound under the name imported (no `as`), whatever module "
               "and names it takes; an Import of one module name, not dotted, under no `as`; an Assign of one "
               "name whose value is this application's construction, an empty list display, a non-empty str "
               "literal, or the framework's bearer scheme's construction READ WHOLE (no star argument, its URL "
               "written once as a str literal, by the one positional or `tokenUrl`, and its only other argument "
               "`auto_error` as a bool literal: kernel/src/fastapi/body.rs `scheme_construction`) (the name not "
               "one that begins and ends with two underscores); an AsyncFunctionDef with no decorator whose name "
               "is the one argument of a call of Depends somewhere in the input; an AsyncFunctionDef with one "
               "decorator, a call of get, post, put, patch or delete on this application's name. EVERY NAME A "
               "LISTED STATEMENT BINDS IS BOUND ONCE IN THE MODULE's SCOPE (the syn.binding_count of the name): "
               "an import's names, an assignment's name, a guard's and a registration's function",
               "`unread`: a statement of the module is not known, no fact tells an assignment's value, or the "
               "scheme's construction is not told (its callee's site or an argument's literal)",
               "`closed_list`: every statement of the module's own body is one of the list; `other`: one "
               "statement is anything else (another def, a class, another assignment, an if, an expression, a "
               "dotted or aliased import, a scheme constructed with any other argument or a URL of any other "
               "form). Which modules and names the imports take is not this word's: `module_closed` writes them "
               "and the names table admits them",
               **words("closed_list", "other", "unread")),
            op("input_files", "string", False, "value",
               "the syn.file_outcome facts of the input whose language is python: one a Python file the "
               "snapshot lists, accepted or not",
               "`unread`: a file outcome of the input is not known",
               "`one`: the input holds one Python file, the application's module; `more`: it holds another, "
               "whatever that file reaches. NO LINE OF THE RULE SET ASKS THIS OPERAND while the test of the tree "
               "stands",
               **words("one", "more", "unread")),
            op("module_lists", "string", False, "value",
               "the statements of the module's own body that assign an empty list display",
               "`unread`: `module_statements` reads `unread`",
               "`none`: no such statement; `some`: one or more. The row that says a registration decides alone "
               "names no list in its form. It says what it counts; no line asks it",
               **words("none", "some", "unread")),
            op("function_names", "string", False, "value",
               "the syn.definition facts of the application's module whose `definition_kind` is function (the "
               "word the Python half writes for a def and for an async def alike; `is_async` tells them apart, and "
               "this count takes both) and whose name is bound at the module's own "
               "scope, and the syn.binding_count of each such name in that scope (the Python half's count of every "
               "binding of a name in a scope: a def, a class, an import, an assignment, and a name a function's "
               "body declares global and binds). A def nested in a function and a method of a class bind a name "
               "of their own scope, not the module's, and are not counted",
               "`unread`: the Python half gives no count for one of them",
               "`once`: every name a top-level def of the application's module binds is bound exactly once in "
               "that module's scope; `more`: one is bound again there, by another def, by an import or by an "
               "assignment, so that a name written in a later registration may no longer be the function a "
               "reader of the source takes it for",
               **words("once", "more", "unread")),
        ],
    },
    {
        "id": "fastapi.router", "lean": "fastapiRouter",
        "one": "One fact for each syn.call whose callee resolves to `fastapi.APIRouter` or "
               "`fastapi.routing.APIRouter`. A file with no pysyn.module_name gives no fact.",
        "operands": place("the syn.call") + [
            op("module", "string", False, "value", "`module` of the file's pysyn.module_name", "no fact is made",
               "no fact is made"),
            op("call", "string", False, "value", "the id of the syn.call", "no fact is made", "no fact is made",
               names="syn.call"),
        ] + bound("router") + prefix("the syn.call") + deps("the syn.call") + [
            op("other_arguments", "integer", False, "value",
               "the syn.call_argument facts of the syn.call that are neither `prefix=` nor `dependencies=`", "0",
               "their count, a positional or starred argument counted"),
        ],
    },
    {
        "id": "fastapi.route", "lean": "fastapiRoute",
        "one": "One fact for each method of each registration. A registration is a syn.decorator that is a call "
               "whose callee is an attribute chain of two parts, the last one of get, post, put, patch, delete, "
               "head, options, trace, api_route, websocket, route or websocket_route; or a syn.call that is a "
               "statement of its own whose callee is such a chain, the last one of add_api_route, "
               "add_api_websocket_route, add_route or add_websocket_route. Any other pairing of the two (a "
               "decorator of add_api_route, a bare call of get) gives no fact. A decorator of get, post, put, "
               "patch, delete, head, options, trace or "
               "websocket gives one fact, index 0. `api_route`, `add_api_route`, `route` and `add_route` give one "
               "fact for each str literal item of `methods=`, by its place in the list, and one fact, index 0, "
               "method null, where `methods=` is absent or is no list of str literals. The receiver is not asked to "
               "resolve: an unresolved receiver gives the fact with owner_form `unread`.",
        "operands": place("the registering call (the decorator's syn.call, or the method call)") + [
            op("index", "integer", False, "identity", "the place of the method in `methods=`", "0", "0"),
            op("registration_form", "string", False, "value", "syn.decorator (decorator) or syn.call with a "
               "statement of class Expr (method_call)", "no fact is made", "no fact is made",
               **words("decorator", "method_call")),
            op("attribute", "string", False, "value", "`last` of the callee", "no fact is made",
               "no fact is made: a last part outside the list registers nothing this file reads",
               **words(*ATTRIBUTES)),
            op("method", "string", True, "value",
               "the attribute in upper case for the eight method attributes; `WEBSOCKET` for the websocket "
               "attributes; else `value_str` of the item of `methods=`, in upper case",
               "null, gap `fastapi.method_not_written`: `methods=` is absent and the release's default is not read",
               "null, gap `fastapi.method_not_written`: `methods=` is no list display of str literals"),
        ] + owner("the registering call") + [
            op("path_form", "string", False, "value",
               "the first positional syn.call_argument of the registering call, or the one whose keyword is `path`",
               "`absent`", "`other`: not one str literal (a name, a formatted text, a concatenation)",
               **words("str_literal", "absent", "other")),
            op("path_template", "string", True, "value", "`value_str` of that argument's syn.literal, as written",
               "null, gap `fastapi.path_not_literal`", "null, gap `fastapi.path_not_literal`"),
            op("path_text_form", "string", False, "value", "the text of `path_template`",
               "`unread`: `path_template` is null",
               "`row_form`: the single slash, or one to six segments, each a slash and one or more ASCII letters, "
               "digits, hyphens and underscores, and none of the four reserved paths; `reserved`: `/openapi.json`, "
               "`/docs`, `/docs/oauth2-redirect` or `/redoc`; `other_form`: any other text (a brace, a seventh "
               "segment, a slash at the end, another character)",
               **words("row_form", "reserved", "other_form", "unread")),
            op("pair_form", "string", False, "value",
               "the fastapi.route facts of the read set with this fact's `owner`, `method` and `path_template`",
               "`unread`: `owner`, `method` or `path_template` is null",
               "`once`: this fact alone; `twice_or_more`: another registration of the same owner, method and path",
               **words("once", "twice_or_more", "unread")),
            op("others_form", "string", False, "value",
               "the other fastapi.route facts of the read set with this fact's `owner` whose `method` is this "
               "fact's or is null",
               "`unread`: `owner` or `method` is null",
               "`all_row_form`: every one of them reads path_text_form row_form (there may be none); "
               "`some_outside`: one or more reads another word, so a request this route's path names may be "
               "another registration's",
               **words("all_row_form", "some_outside", "unread")),
            op("path_values", "string", False, "value", "the text of `path_template`",
               "`unread`: `path_text_form` is not row_form",
               "`tried`: every path of the form, any count of segments (the read premise "
               "P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0, clause 3); `untried` is no longer written. The path form admits the single slash, or one to "
               "six segments, each one or more of ASCII letters, digits, hyphen and underscore: a slash added at "
               "the end leaves an empty segment and is not of the form, so no such text reaches this count. A "
               "KNOWN COST of the careful side: one registration outside the path form turns every other "
               "registration of its application and method to open, through `others_form`",
               **words("tried", "untried", "unread")),
            op("method_values", "string", False, "value", "`attribute` and `parameter_form`",
               "`unread`: `attribute` is not one of get, post, put, patch, delete, head, options, trace and "
               "api_route, or `parameter_form` is unread",
               "`tried`: any of those attributes, guarded or not (the read premise "
               "P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0, clause 2); `untried` is no longer written",
               **words("tried", "untried", "unread")),
            op("count_values", "string", False, "value", "`parameters`",
               "`unread`: `parameters` is null",
               "`tried`: any count of parameters, and so of guards (the read premise "
               "P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0, clause 4); `untried` is no longer written",
               **words("tried", "untried", "unread")),
            op("guard_values", "string", False, "value",
               "`error_values` and `header_values` of the fastapi.dependency facts that are the handler's "
               "parameter defaults",
               "`none`: there is none; `unread` where `handler` is null",
               "`tried`: every one reads tried or none at both; `untried`: one or more reads untried at "
               "either; `unread`: none reads untried and one or more reads unread",
               **words("tried", "untried", "none", "unread")),
            op("tried_values", "string", False, "value",
               "`name_values` of the route's application and this fact's `path_values`, `method_values`, "
               "`count_values` and `guard_values`",
               "`unread`: the owner is no application",
               "`inside`: the application's name, the path, the method and the count read tried and the guards "
               "read tried or none; `outside`: one or more reads untried; `unread`: none reads untried and one "
               "or more reads unread. A line of the rule that decides the guard-form row's form asks `inside`",
               **words("inside", "outside", "unread")),
            op("module_closed", "string", True, "value",
               "the route's application's `input_files` and `module_statements`, and every syn.statement of the "
               "application's module with the bindings and the syn.import of each from-import of its own body, "
               "each list read WHOLE: THE MODULE's CLOSED FORM, OBSERVED, with the names the module imports as "
               "they stand. The same word stands on every route of one application. THE ONE OPERAND of the "
               "module's closed form: no other operand of this folder says it",
               "null, gap `fastapi.width_unread`: the route's owner is no application of the input; or the "
               "application's files or statements are not read (`input_files` or `module_statements` reads "
               "`unread`, which it does where the list of the module's statements is not whole or not told, a "
               "gap of any extent withholds a statement of the file, or a statement of it is not known); or the "
               "list of the file's statements, bindings or imports is not whole, or a from-import's binding or "
               "its import's module or name is not told",
               "the first thing the module is outside of, the tests asked IN THIS ORDER: `more_files`: the input "
               "holds another Python file; `other_statement`: a statement of the module's own body is none of the "
               "closed list (`module_statements` other); `other_import`: an import statement stands anywhere in "
               "the module but its own body (under a def, a class, an `if`, a `try` or a `with`); else `imports:` "
               "and, sorted and joined by a comma, the pairs `module.name` its from-imports take and the module "
               "names `module` its plain imports take (`imports:fastapi.FastAPI`; `imports:fastapi.Depends,jwt`). "
               "WHICH NAMES ARE ADMITTED IS NOT THIS WORD's: the port lines of the rule guard1 read it "
               "against the names table `ADMITTED-NAMES.tsv` of this folder, one row a name with the lines that "
               "need it (a row whose name is `-` the plain import of its module), and a line fires only where the "
               "word is one of the sets that table admits for it. EVERY PORT LINE asks it, the two holds lines "
               "(the verifying decode's, the absence test's) and the two fails lines alike. It "
               "says nothing of the application's own form or of its registrations' forms (the route's form word "
               "asks them)"),
            op("arguments_form", "string", False, "value", "`positional`, `keywords`, `has_star` and "
               "`has_double_star` of the registering call",
               "`other`", "`other`: anything but one positional argument and no keyword on a decorator; always "
               "`other` on a method call", **words("path_only", "other")),
        ] + deps("the registering call") + [
            op("handler_form", "string", False, "value",
               "decorator: the syn.definition the syn.decorator stands on; method call: the second positional "
               "argument or `endpoint=`, a name whose one binding is a function_def",
               "`unread`: the method call names no such definition",
               "`top_level_async_def`, `top_level_def`: a def that is a statement of the module's own body, "
               "owned by no other statement and no definition (A MEANING CORRECTED ON 2026-11-14: the words read a "
               "def under an `if`, a `try` or a `with` of the module as top level before that date, which is more "
               "than their name says and than the cited rows' statements give); `other_def`: any other def (under "
               "an `if`, a `try` or a `with` of the module, a method, a nested def), or a lambda",
               **words("top_level_async_def", "top_level_def", "other_def", "unread")),
            op("handler", "string", True, "value", "the id of that syn.definition",
               "null, gap `fastapi.handler_unread`; null, gap `fastapi.name_not_told` in its place, where the "
               "endpoint's name is bound by a def of the module's top and the count of that name's bindings is "
               "not told", "the id (other_def is read)", names="syn.definition"),
            op("handler_decorators", "integer", True, "value", "`decorators` of the syn.definition",
               "null where `handler` is null", "the count"),
            op("handler_returns_annotated", "boolean", True, "value",
               "`returns_annotated` of the syn.definition where the handed list declares that operand; else a "
               "syn.enclosure whose ancestor is the definition's node and whose role is `returns` tells true",
               "null where `handler` is null; null, gap `fastapi.python_fact_absent`, where the list does not "
               "declare the operand and no such enclosure stands (an annotation that is a literal leaves none)",
               "the value; false for a handler that is no function. It is OF THE DEFINITION FOUND (a class has no "
               "return annotation of its own), not of what a call of the handler runs"),
            op("handler_generator", "boolean", True, "value", "`is_generator` of the syn.definition",
               "null where `handler` is null",
               "the value; false for a handler that is no function. It is OF THE DEFINITION FOUND (a class is no "
               "generator), not of what a call of the handler runs"),
            op("handler_return", "string", False, "value",
               "the syn.statement facts whose owner_definition is the handler and that no statement owns, the "
               "syn.exit of such a statement, and every syn.literal of the handler's file, each list read WHOLE",
               "`unread` where `handler` is null, where a list of syn.statement, syn.exit or syn.literal of the "
               "handler's file is not whole or not told (by the module's own whole-list test: a gap of any "
               "extent, one of one fact among them, that withholds the kind at the file refuses it), or where a "
               "fact of those kinds is not known",
               "`constants` only where the handler is a function whose own body is one statement, a `return` "
               "whose value_form is literal or container_literal, AND whose value is held to constants at every "
               "depth, read from the syn.literal facts of the file, that list whole: the one syn.literal within "
               "the statement's lines that is no item of a display is a constant (literal_type str, bytes, int, "
               "float, complex, bool, none or ellipsis), or a display (list, tuple, set, dict) with `has_spread` "
               "false, `all_items_literal` true, as many items told one by one as `items` says (of a dict, "
               "besides, one fact with no index for each key), every key of a dict of key_form literal or "
               "container_literal, and each display among its items and keys so in turn; `other` for anything "
               "else (a raise, a second statement, a return of a name or of no value, a handler that is no "
               "function; within the value a name, an attribute, a subscript, a call, a formatted text, a "
               "comprehension, a starred item, a lambda, a conditional expression, an await, a key that is no "
               "constant); `unread` besides where no such literal stands or a display's items are not told one "
               "by one. Whether the handler's own scope holds a call or opens a scope is not this word's: the "
               "five lookups on `handler_scope` read it",
               **words("constants", "other", "unread")),
            op("handler_scope", "string", True, "value", "`opens` of the handler's syn.definition, copied: the "
               "syn.scope the definition opens",
               "null where `handler` is null (no gap of its own: the handler's gap says why)",
               "the id. It is read by the five lookups `handler_calls`, `handler_nests`, `handler_comprehensions`, "
               "`handler_generator_expressions` and `handler_type_aliases` alone, which say whether the handler's "
               "own body holds a call and whether a definition or a scope is opened inside it",
               names="syn.scope"),
            op("parameters", "integer", True, "value", "the syn.parameter facts of the handler",
               "null where `handler` is null (the handler's own gap says why); null, gap "
               "`fastapi.parameters_unread`, where the handler is found and is no function: its parameters are "
               "not read", "their count"),
            op("parameter_form", "string", False, "value",
               "the syn.parameter facts of the handler and the fastapi.dependency facts held by it",
               "`none`: the handler has no parameter; `unread` where `handler` is null",
               "`plain_default_depends`: every parameter is positional_or_keyword, has no annotation and has a "
               "default that is a dependency of marker_form depends_one_name; `annotated_default_depends`: every "
               "parameter is positional_or_keyword, has an annotation that is one name and has such a default; "
               "`other`: any other parameter list, a mixture of the two among them",
               **words("none", "plain_default_depends", "annotated_default_depends", "other", "unread")),
            op("guards_form", "string", False, "value",
               "`guard_form` of each fastapi.dependency of site_form parameter_default held by the handler",
               "`none`: no such dependency; `unread` where `handler` is null",
               "`guard_row_form`: every one reads guard_row_form; `rung_row_form`: every one reads rung_row_form; "
               "`decode_row_form`: every one reads decode_row_form; "
               "`outside_form`: one or more reads outside_form, or the forms are mixed",
               **words("none", "guard_row_form", "rung_row_form", "decode_row_form", "outside_form", "unread")),
            op("guards_raise", "string", False, "value",
               "`raise_form` of the same dependencies",
               "`none`: there is none, or every one reads no_raise; `unread` where `handler` is null",
               "`one_or_more`: one or more reads raises_guard_row_form or raises_rung_row_form and every other "
               "reads one of those or no_raise; `verified_return`: every one reads returns_after_decode; `unread`: "
               "one or more reads raises_outside_form, raises_setting_only or unread, or returns_after_decode "
               "beside another word; `misses_a_value`: not unread, and one or more reads "
               "raises_test_misses_a_value (a test of form 2 that misses a value)",
               **words("one_or_more", "none", "verified_return", "unread", "misses_a_value")),
            op("absence_guards", "string", False, "value",
               "`absence_form` of each fastapi.dependency of site_form parameter_default held by the handler, "
               "and the absence words those dependencies carry",
               "`none`: no such dependency; `unread` where `handler` is null or a default's callee is not told",
               "`every_credited`: every one reads credited; `unread`: not every one reads credited and one or "
               "more carries `unread` in carrier_form, carrier_default, first_test, test_body or test_raise, or a null "
               "callee_generator; `misses_a_value`: not every one reads credited, none is unread, and every one "
               "reads credited or test_misses_a_value; `other`: anything else. A word made in this maker from the "
               "dependencies' facts: "
               "a rule row over the route kind reads one fact, and no operator of the evaluator joins a route to "
               "its dependencies today",
               **words("every_credited", "none", "other", "unread", "misses_a_value")),
            op("declared", "string", False, "value",
               "over the dependencies of site_form parameter_default the handler holds: `header_declared` of each "
               "of guard_form guard_row_form, `carrier_declared` of each of absence_form credited",
               "`none`: no such dependency names a carrier (`none` at each); `unread` where `handler` is null or a "
               "default's callee is not told",
               "`unread`: one reads unread; `undeclared`: one reads undeclared; `declared`: every other",
               **words("declared", "undeclared", "unread", "none")),
            op("middleware", "string", False, "value",
               "the route's application: its `surface_form` and `arguments_form`, and every call written "
               "`NAME.add_middleware` and every decorator written `NAME.middleware` whose receiver is that "
               "application",
               "`unread`: the route's owner is no application",
               "`none`: the application's surface_form is registrations_only and its arguments_form none, so no "
               "use of its name adds a middleware and no `middleware` argument is written; `added`: such a call "
               "or decorator stands on that application; `unread`: anything else",
               **words("none", "added", "unread")),
            op("release", "string", False, "value",
               "the declaration's top-level member `interpreter_release`",
               "`not_stated`: the declaration is one object and holds no such member",
               "`stated`: the member is a text of exactly three parts of ASCII digits joined by full stops; "
               "`unread`: the declaration is no one object, or the member is anything else",
               **words("stated", "not_stated", "unread")),
            op("route_form", "string", False, "value",
               "this fact's own operands and its application's",
               "`outside_form`",
               "BOTH decided words ask ALL of: registration_form decorator; attribute one of get, post, put, "
               "patch, delete; owner_form application, that application's arguments_form none, bound_form "
               "module_name, binding_count 1 and surface_form registrations_only; path_form str_literal; "
               "path_text_form row_form; pair_form once; arguments_form path_only; the handler written in the "
               "application's module; handler_decorators 1; handler_returns_annotated false; handler_generator "
               "false. `guard_row_form` asks besides: handler_form top_level_async_def and the application's "
               "module_form module, its names_form row_form and its function_names once. `rung_row_form` asks besides: handler_form top_level_def and the application's "
               "module_form package_init. Any other form, an unknown one among them, is `outside_form`",
               **words("guard_row_form", "rung_row_form", "outside_form")),
            op("middleware_alone", "string", False, "value",
               "this fact's `route_form`; its application's construction call and its arguments; every call "
               "written `NAME.add_middleware` and every decorator written `NAME.middleware`; the application's "
               "surface read again with the receivers of those calls and decorators taken as registrations' "
               "(application.rs `surface_beside_middleware`)",
               "`unread`: the route's owner is no application",
               "`guard_row_form`: the route's form is outside_form ONLY because the application adds a "
               "middleware (such a call or decorator stands on it, or its construction is written with a "
               "`middleware` keyword): with those set aside the surface reads registrations_only, every argument "
               "of the construction is a `middleware` keyword, and every other test of the route's form holds "
               "for guard_row_form. `no`: the route's form is decided, no middleware is added, or the form is "
               "outside for another cause too. `unread`: the surface so read, or the construction's arguments, "
               "are not told. The middleware itself is not read",
               **words("guard_row_form", "no", "unread")),
            op("public_list", "string", True, "value", "the declaration's member `public_routes`",
               "`absent`: the declaration is one object and holds no such member: the customer states no public "
               "route, and the list is read as whole and empty",
               "`declared`: the member is a list and every item of it is an object with a text `method` and a "
               "text `path` (the empty list among them). null, gap `fastapi.public_list_not_of_type`: the member "
               "is present and is not a list, or one item of it is not of that form: THE MEMBER IS NOT READ, "
               "WHOLE, never a shorter list read as whole. null, gap `fastapi.declaration_not_one_object`: the "
               "declaration's bytes are " + NOT_ONE + ": no member of it is read. Either "
               "gap is the customer's to mend by what they declare",
               **words("declared", "absent")),
        ],
        "lookups": [{
            "name": "public", "way": "member", "in": "fastapi.declared_public_route",
            "key": [{"asker": "method", "in": "method"}, {"asker": "path_template", "in": "path_template"}],
            "some": "listed", "none": "unlisted", "whole": {"operand": "public_list", "at": "declared"},
        }] + TREE_LOOKUPS + IN_BODY_LOOKUPS,
    },
    {
        "id": "fastapi.dependency", "lean": "fastapiDependency",
        "one": "One fact for each dependency site: a parameter of a handler whose default is a call (site "
               "parameter_default) or whose annotation holds a call (parameter_annotation) of a callee that "
               "resolves to `fastapi.Depends` or `fastapi.Security`; and each item of a `dependencies=` list "
               "display of a registering call (route_list), an APIRouter call (router_list), an include_router "
               "call (include_list) or a FastAPI call (application_list). A site is read whatever its marker: an "
               "item that is no such call gives the fact with marker_form `other`. A dependency is never followed "
               "past its own callee: a callee's own dependencies give no fact.",
        "operands": place("the marker call, or the list item where it is no call") + [
            op("site_form", "string", False, "value", "where the site stands", "no fact is made", "no fact is made",
               **words("parameter_default", "parameter_annotation", "route_list", "router_list", "include_list",
                       "application_list")),
            op("holder_kind", "kind", False, "value", "`syn.definition` on the two parameter sites, `syn.call` on "
               "the four list sites", "no fact is made", "no fact is made"),
            op("holder", "reference", False, "value", "the handler's syn.definition, or the syn.call whose "
               "`dependencies=` holds the item", "no fact is made", "no fact is made", kind_operand="holder_kind"),
            op("parameter", "string", True, "value", "`name` of the syn.parameter",
               "null on a list site: there is no parameter (not a gap)", "the name"),
            op("index", "integer", False, "value", "`index` of the syn.parameter, or the item's place in the list",
               "no fact is made", "no fact is made"),
            op("annotation_form", "string", False, "value",
               "`has_annotation` of the syn.parameter and the syn.enclosure facts of role annotation whose ancestor "
               "is the parameter's node", "`none`: the parameter has no annotation; `not_a_parameter` on a list site",
               "`one_name`: the annotation is one syn.reference of form name and nothing else; `other`: any other "
               "annotation (a subscript, an attribute chain, a text, a call)",
               **words("none", "one_name", "other", "not_a_parameter")),
            op("marker_form", "string", False, "value", "the marker call's callee and its syn.call_argument facts",
               "`other`: the default, annotation or item holds no call of Depends or Security",
               "`depends_one_name`: Depends with one positional argument, a name, and no keyword; `depends_other`: "
               "any other call of Depends (no argument, an attribute chain, a call, a lambda, `use_cache=`, "
               "`scope=`); `security`: a call of Security",
               **words("depends_one_name", "depends_other", "security", "other")),
            op("callee_form", "string", False, "value",
               "the syn.binding_site of the argument's name and the syn.definition its one binding writes",
               "`unread`: marker_form is not depends_one_name, or the name is bound outside the read set, twice "
               "or more, or by no def or class",
               "`top_level_async_def`, `top_level_def` (a def that is not async), `class`: a def or class that is a "
               "statement of the module's own body, owned by no other statement and no definition (A MEANING "
               "CORRECTED ON 2026-11-14, as for `handler_form`). A name bound by a def or class under an `if`, a "
               "`try` or a `with` of the module is not followed: `callee` is null and this reads `unread`. "
               "`other`: a nested def or a method",
               **words("top_level_async_def", "top_level_def", "class", "other", "unread")),
            op("callee", "string", True, "value", "the id of that syn.definition",
               "null, gap `fastapi.callee_unread`; null, gap `fastapi.name_not_told` in its place, where the "
               "callee's name is followed as far as the count of its bindings (in its own module, or in the "
               "module a from-import leads to) and that count is not told", "the id", names="syn.definition"),
            op("callee_reach", "string", False, "value",
               "the syn.binding the argument's name resolves to (syn.binding_site) and, for an import, its syn.import "
               "and the syn.import_target that gives the module's file", "`unread` where `callee` is null",
               "`same_module`: bound once by a def or class written in the module of the site; `relative_import`: "
               "bound once by `from .M import NAME` (level 1, no alias) to a def or class bound once at the top of "
               "module M of the read set, M beside the site's file. Any other way (an absolute import of the read "
               "set, a deeper relative import, an alias) is not followed: `callee` is null and this reads `unread`",
               **words("same_module", "relative_import", "unread")),
            op("callee_returns_annotated", "boolean", True, "value",
               "`returns_annotated` of the callee's syn.definition", "null where `callee` is null, or where this "
               "tree's Python half does not tell a return annotation",
               "true where the callee's def is written with an annotation of what it returns; false where it is "
               "not, and for a class"),
            op("names_form", "string", False, "value",
               "the syn.reference that is the callee of the marker's call, of the annotation of the callee's "
               "request parameter and of each call the callee's body raises, each with its syn.binding_site and "
               "the syn.import that binds its name",
               "`unread` where `callee` is null or is a class",
               "`row_form`: the marker is written as the bare name `Depends`, the request parameter's annotation "
               "(where the callee takes one) as the bare name `Request`, and each call the body raises as the bare "
               "name `HTTPException`, each a name bound once in its module by `from fastapi import NAME` with no "
               "alias, that import a statement of the module's own body, as the cited rows' statements give them; "
               "`other`: any other spelling that reaches the same object, or an import that stands under an `if`, "
               "a `try` or a `with` of the module (it may import nothing, and the module still loads)",
               **words("row_form", "other", "unread")),
            op("callee_uses", "string", False, "value",
               "every syn.binding_site of the read set that names the binding the argument's name resolves to, "
               "and every syn.import of the read set with its syn.import_target",
               "`unread` where `callee` is null, or a binding site, an import or an import's target of the read "
               "set is not known",
               "`depends_only`: every use of that name in the read set is the one argument of a call of Depends "
               "with one positional name, and no from-import of the read set takes the name from its module; "
               "`other`: one use is anything else (the name handed on, bound to another name, or the root of an "
               "attribute that is read or set), so the function a registration bound may be changed or reached "
               "by code these makers do not follow",
               **words("depends_only", "other", "unread")),
            op("callee_decorators", "integer", True, "value", "`decorators` of the callee",
               "null where `callee` is null", "the count"),
            op("callee_parameter_form", "string", False, "value",
               "the syn.parameter facts of the callee and the syn.reference inside each annotation",
               "`none`: no parameter; `unread` where `callee` is null",
               "`request_annotated`: one parameter named `request`, positional_or_keyword, no default, its "
               "annotation one name that resolves to `fastapi.Request` or `starlette.requests.Request`; `other`: "
               "any other parameter list; `proof_from_bearer_scheme`: one parameter, positional_or_keyword, its default "
               "a call of Depends or Security with one positional name and nothing else, every other use of that name "
               "the one argument of a Depends call with one positional name, that name bound once by "
               "an assignment of the module's own body to a call of `fastapi.security.OAuth2PasswordBearer` with "
               "no star argument, its arguments the URL (the one positional, or `tokenUrl`) and at most "
               "`auto_error`, with no `auto_error` keyword or one whose value is the literal True; "
               "`bearer_auto_error_not_true`: the same, its `auto_error` keyword anything but the literal True "
               "(with False the scheme hands the guard None for a caller with no bearer value)",
               **words("none", "request_annotated", "proof_from_bearer_scheme", "bearer_auto_error_not_true",
                       "other", "unread")),
            op("body_form", "string", False, "value",
               "EVERY statement of the callee's own scope (its syn.statement facts, a nested def, class or lambda "
               "left out) and every expression in each (syn.call, syn.call_argument, syn.literal, syn.reference, "
               "syn.exit, pysyn.comparison, syn.enclosure), held to the two closed lists under The closed lists "
               "below", "`unread` where `callee` is null or is a class",
               "`guard_row_list`: every statement is of list G; `rung_row_list`: every statement is of list R; "
               "`decode_row_list`: the callee's parameter form is proof_from_bearer_scheme and its statements are "
               "list D's two, in order (a verifying decode assigned to a local, then the return of that local); "
               "`outside_list`: any statement or expression of neither list, a statement after a top-level return "
               "or raise, or statements of both lists; `unread` besides where a fact the lists ask is one the "
               "Python half does not write (gap `fastapi.python_fact_absent`), where a name of the callee's "
               "own definition has a binding site or a count that is not known (gap `fastapi.name_not_told`), "
               "and where a guard hands its "
               "request to a list and a binding site, an import or an import's target of the input is not known",
               **words("guard_row_list", "rung_row_list", "decode_row_list", "outside_list", "unread")),
            op("header_name_form", "string", False, "value", "the header reads of the statements of the list",
               "`none`: the body holds no header read, or body_form is no list: it reads `none` beside a body "
               "that is not read too, so it is read only WITH `body_form`; no line of the rule set names this "
               "operand, and `make_rules.py` stops if one does",
               "`str_literal`: every read names its header by a str literal; `environ_name`: every read names it "
               "by a module-level name bound once to `os.environ.get` of a str literal; `other`: both",
               **words("none", "str_literal", "environ_name", "other")),
            op("guard_form", "string", False, "value", "this fact's own operands",
               "`outside_form`",
               "`guard_row_form` only where ALL hold: site_form parameter_default; annotation_form none; "
               "marker_form depends_one_name; callee_form top_level_async_def; callee_reach same_module; "
               "callee_uses depends_only; callee_decorators 0; callee_returns_annotated false; names_form row_form; callee_parameter_form none or "
               "request_annotated; body_form guard_row_list; "
               "raise_form raises_guard_row_form, raises_test_misses_a_value or no_raise. `rung_row_form` only "
               "where ALL hold: site_form "
               "parameter_default; annotation_form one_name; marker_form depends_one_name; callee_form "
               "top_level_def; callee_reach relative_import; callee_decorators 0; callee_parameter_form "
               "request_annotated; body_form rung_row_list; raise_form raises_rung_row_form. `decode_row_form` only "
               "where ALL hold: site_form parameter_default; annotation_form none; marker_form depends_one_name; "
               "callee_form top_level_async_def or top_level_def; callee_reach same_module; callee_uses "
               "depends_only; callee_decorators 0; callee_returns_annotated false; names_form row_form; "
               "callee_parameter_form proof_from_bearer_scheme; body_form decode_row_list; raise_form "
               "returns_after_decode",
               **words("guard_row_form", "rung_row_form", "decode_row_form", "outside_form")),
            op("raise_form", "string", False, "value",
               "the raise statements of the callee's own scope, read with body_form",
               "`no_raise`: body_form is a list and it holds no raise; `unread` where body_form is unread",
               "`raises_guard_row_form`: body_form guard_row_list and one raise or more, no test of form 2 missing "
               "a value; `raises_test_misses_a_value`: body_form guard_row_list and one test of form 2 or more "
               "whose word over the absence reading's list is none_only or absent_false; "
               "`raises_rung_row_form`: body_form rung_row_list and one raising `if` or more tests a local name "
               "bound by a read of the request (form 5); `raises_setting_only`: body_form rung_row_list, one "
               "raise or more, and every raising `if` tests a module-level name: the guard refuses only where "
               "the process's own setting is unset and asks nothing of the request; `raises_outside_form`: "
               "body_form outside_list and the scope holds a raise; `returns_after_decode`: body_form "
               "decode_row_list: the one return stands after the decode on the one path, reached only by the "
               "decode completing; `unread`: body_form outside_list and the "
               "scope holds no raise (the callee may raise through what the lists do not read)",
               **words("raises_guard_row_form", "raises_rung_row_form", "raises_setting_only",
                       "raises_outside_form", "returns_after_decode", "no_raise", "unread",
                       "raises_test_misses_a_value")),
            op("error_values", "string", False, "value",
               "the status and the detail text of each error a statement of list G raises (form 2)",
               "`none`: body_form is guard_row_list and it holds no raise; `unread` where body_form is not "
               "guard_row_list",
               "`tried`: every status is from 400 to 499 (any detail text), which the read premise "
               "P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0 covers; `untried`: a status outside that range; `unread`: "
               "a detail no fact tells",
               **words("tried", "untried", "none", "unread")),
            op("header_values", "string", False, "value",
               "the header name of each header read of list G (form 2)",
               "`none`: body_form is guard_row_list and it holds no header read; `unread` where body_form is "
               "not guard_row_list",
               "`tried`: every name is `x-key` or `x-role`, the names the guard-form row's module reads; "
               "`untried`: any other name. A name is compared letter for letter: another spelling of case reads "
               "untried, the careful side, at the cost that such a folder reads not established",
               **words("tried", "untried", "none", "unread")),
            op("raises", "integer", True, "value", "the count of those exits", "null where `callee` is null",
               "the count"),
            op("carrier_form", "string", False, "value",
               "the callee's syn.parameter facts, the default's syn.call and the binding site of its callee "
               "(absence.rs)",
               "`unread` where `callee` is null, the callee's bindings are covered by a gap, a fact of the kinds "
               "the reading asks stands not known in the callee's file, or the default's callee is not told",
               "`header`, `cookie`, `query`: the callee has exactly one parameter, positional_or_keyword or "
               "keyword_only, with no annotation or the one builtin name `str`, whose default is a call that "
               "resolves by its import to the framework's Header, Cookie or Query; `other`: any other parameter "
               "list (a class among them)",
               **words("header", "cookie", "query", "other", "unread")),
            op("carrier_default", "string", False, "value",
               "the arguments of that default's call and their syn.literal facts",
               "`unread` as `carrier_form`, and where an argument's literal is not told; `no_carrier` where "
               "`carrier_form` is no carrier",
               "`required`: no argument; `none_literal`, `empty_text`: one argument, the first positional or "
               "the keyword `default`, the literal None or the empty str literal; `other`: any other argument "
               "list or value (`...`, a name, another keyword, a star argument among them): a value not told to "
               "be absent is not read as absent",
               **words("required", "none_literal", "empty_text", "other", "no_carrier", "unread")),
            op("first_test", "string", False, "value",
               "the callee's first statement of its own body and, where it is an `if`, the pysyn.comparison at "
               "its test and the facts under it",
               "`unread` as `carrier_form`, and where the comparison or a fact an operand asks is not known; "
               "`no_if` where the first statement is no `if`; `no_carrier` where the carrier is read as no "
               "carrier",
               "the value Q-ABSENT gives the test for the carrier None and for the empty text, over the closed "
               "list `not v`; `v is None`, `v == None`; `v is not None`, `v != None`; `v == \"\"`, `v != \"\"` "
               "for the empty str literal; `v == S`, `v != S` for S a non-empty str literal; and `or` / `and` of these by short circuit; where true for both, taken again at "
               "any other non-empty text and at each non-empty text the test writes as a literal: `absent_true` "
               "(true for the absent values ALONE: false at any other text and at each written literal), "
               "`all_but_one_literal` (true for the absent values and for every text but ONE written literal), "
               "`none_only`, `absent_false`, `outside_list` (true for both absent values and of neither form, or "
               "an operand reached is of no form of the list). A "
               "word for the body's shape made in this maker: the evaluator has no operator that evaluates a "
               "test",
               **words("absent_true", "all_but_one_literal", "none_only", "absent_false", "outside_list", "no_if",
                     "no_carrier", "unread")),
            op("test_body", "string", False, "value",
               "the statements the first statement owns in its field `body`, and the syn.exit of the one",
               "`unread` as `carrier_form`, and where the exit is not known; `no_if` where the first statement "
               "is no `if`",
               "`one_raise`: exactly one statement, a Raise that owns nothing, its exit of kind raise, AND what "
               "follows the `if` in the callee's own body is nothing or one `return` of a literal, the last "
               "statement; `other`: anything else",
               **words("one_raise", "other", "no_if", "unread")),
            op("test_raise", "string", False, "value",
               "the exception of the one raise `test_body` reads, and the import link of its callee: THE "
               "REFUSING RAISE (kernel/src/fastapi/body.rs `refusing_raise`), the one reading of a raise a port "
               "line credits",
               "`unread` as `carrier_form`, and where the callee's binding site, the exception's node or a "
               "literal is not known; `no_raise` where the body is no one raise",
               "`refusing`: a call of the framework's HTTPException by its import's own link, no star argument, "
               "`status_code` written once (the first positional or by keyword) as an integer literal of no "
               "written sign that is 401, 403 or 404, its only other arguments the keywords `detail` (a str "
               "literal or None) and `headers` (None, or a dict display of literals); `other`: anything else",
               **words("refusing", "other", "no_raise", "unread")),
            op("callee_generator", "boolean", True, "value",
               "syn.definition `is_generator` of the callee",
               "null where `callee` is null; null, gap `fastapi.python_fact_absent`, where the definition's "
               "operand is null",
               "its value"),
            op("absence_form", "string", False, "value", "this fact's own operands",
               "`outside_form`",
               "`credited` only where ALL hold: site_form parameter_default; marker_form depends_one_name; "
               "annotation_form none; callee_decorators 0; callee_form top_level_async_def or top_level_def; "
               "callee_reach same_module; callee_uses depends_only; callee_generator false; carrier_form header, "
               "cookie or query; carrier_default required, none_literal or empty_text; first_test absent_true or "
               "all_but_one_literal (each apart); "
               "test_body one_raise; test_raise refusing. `test_misses_a_value` where all of these hold but "
               "first_test, which reads none_only or absent_false (the test misses a value). A decision made in "
               "this maker from this fact's own words",
               **words("credited", "outside_form", "test_misses_a_value")),
            op("header_declared", "string", False, "value",
               "each header name a body of list G reads by form 2, against the fastapi.declared_carrier facts",
               "`none`: the body reads no header name of form 2 (a class, a body of no form 2 read); `unread` "
               "where the callee is not followed, the body is not read, or the declared kind is withheld by its gap",
               "`declared`: every name is a declared credential's of carrier header (compared case-folded); "
               "`undeclared`: one or more is no declared credential's",
               **words("declared", "undeclared", "unread", "none")),
            op("carrier_declared", "string", False, "value",
               "the absence test's carrier (carrier_form) and its name, the callee's one parameter's name (of a "
               "Header with each `_` written `-`, as the framework reads it), against the fastapi.declared_carrier "
               "facts",
               "`none`: the carrier is no header, cookie or query; `unread` where carrier_form is unread, the "
               "callee is not followed, or the declared kind is withheld by its gap",
               "`declared`: a declared credential has the same carrier word and the same name (a header's "
               "compared case-folded, a cookie's or a query's as written); `undeclared`: none has",
               **words("declared", "undeclared", "unread", "none")),
        ],
    },
    {
        "id": "fastapi.include", "lean": "fastapiInclude",
        "one": "One fact for each syn.call whose callee is an attribute chain of two parts, the last "
               "`include_router`.",
        "operands": place("the syn.call") + owner("the call") + [
            op("child_form", "string", False, "value",
               "the first positional syn.call_argument or `router=`: a name whose one binding is a "
               "fastapi.router fact's", "`unread`: no such argument",
               "`unread`: an attribute chain (a router of another module), a call, or a name bound otherwise",
               **words("router", "unread")),
            op("child", "string", True, "value", "the id of that fastapi.router",
               "null, gap `fastapi.child_router_unread`", "null, gap `fastapi.child_router_unread`",
               names="fastapi.router"),
        ] + prefix("the call") + deps("the call") + [
            op("other_arguments", "integer", False, "value",
               "the syn.call_argument facts that are not the router, `prefix=` or `dependencies=`", "0",
               "their count"),
        ],
    },
    {
        "id": "fastapi.mount", "lean": "fastapiMount",
        "one": "One fact for each syn.call whose callee is an attribute chain of two parts, the last `mount`.",
        "operands": place("the syn.call") + owner("the call") + [
            op("path_form", "string", False, "value", "the first positional syn.call_argument or `path=`",
               "`absent`", "`other`: not one str literal", **words("str_literal", "absent", "other")),
            op("mount_path", "string", True, "value", "`value_str` of that argument's syn.literal",
               "null, gap `fastapi.path_not_literal`", "null, gap `fastapi.path_not_literal`"),
            op("target_form", "string", False, "value",
               "the second positional syn.call_argument or `app=`: a name whose one binding is a "
               "fastapi.application fact's", "`unread`: no such argument",
               "`other`: a call (StaticFiles(...), a wrapped application); `unread`: a name bound otherwise",
               **words("application", "other", "unread")),
            op("target", "string", True, "value", "the id of that fastapi.application",
               "null, gap `fastapi.mount_target_unread`", "null, gap `fastapi.mount_target_unread`",
               names="fastapi.application"),
        ],
    },
    {
        "id": "fastapi.middleware", "lean": "fastapiMiddleware",
        "one": "One fact for each syn.call whose callee is an attribute chain of two parts, the last "
               "`add_middleware` (form add_middleware_call), and for each syn.decorator that is a call of an "
               "attribute chain of two parts, the last `middleware` (form middleware_decorator).",
        "operands": place("the syn.call") + [
            op("form", "string", False, "value", "which of the two it is", "no fact is made", "no fact is made",
               **words("add_middleware_call", "middleware_decorator")),
        ] + owner("the call") + [
            op("class_form", "string", False, "value",
               "add_middleware_call: `form` of the first positional syn.call_argument",
               "`absent`: no positional argument, or the decorator form",
               "`other`: a call, a lambda, a literal", **words("name", "attribute_chain", "other", "absent")),
            op("class_dotted", "string", True, "value", "`dotted` of that argument as written",
               "null on the decorator form: there is no class (not a gap)",
               "null, gap `fastapi.middleware_class_unread`"),
            op("class_qualified", "string", True, "value",
               "`qualified` of the syn.binding_site of the argument's root name, with the rest of the chain",
               "null on the decorator form (not a gap)", "null, gap `fastapi.middleware_class_unread`"),
            op("handler", "string", True, "value",
               "middleware_decorator: the id of the syn.definition the decorator stands on",
               "null on the call form: there is no handler (not a gap)", "the id", names="syn.definition"),
            op("keywords", "integer", False, "value", "`keywords` of the syn.call", "0", "the count"),
        ],
    },
    {
        "id": "fastapi.declared_carrier", "lean": "fastapiDeclaredCarrier",
        "listing": "declared", "omit": "may",
        "one": "One fact for each entry of the declaration's `credentials`, placed by its JSON pointer, in the form "
               "of stdhttp.declared_carrier, WHERE THE MEMBER IS READ WHOLE: a list every entry of which is an "
               "object with a text `id`, a text `carrier_name` and a `carrier` that is a word of the product's "
               "closed list CARRIERS (cookie, header, query, body, path, basic_password). The text `none` is read "
               "as a list of no entries: no fact and no gap. Where the member is present and not read whole, or the "
               "declaration's bytes are " + NOT_ONE + ", no fact and ONE GAP of "
               "`fastapi.declaration_member_not_read` at the input's extent that withholds the kind; where the "
               "member is absent, ONE GAP of `fastapi.declaration_member_not_given`. stdhttp.declared_carrier "
               "reads the text `none` as no list (its gap `stdhttp.declaration_member_not_read`).",
        "operands": [
            op("pointer", "string", False, "identity", "`/credentials/I`, I the entry's place", "no fact is made",
               "no fact is made: the member is not read"),
            op("credential", "string", False, "value", "the entry's `id`", "no fact is made",
               "no fact is made: the member is not read"),
            op("carrier", "string", False, "value", "the entry's `carrier`", "no fact is made",
               "no fact is made: the member is not read",
               **words("cookie", "header", "query", "body", "path", "basic_password")),
            op("carrier_name", "string", False, "value",
               "the entry's `carrier_name`: a header's case-folded, any other carrier's as written",
               "no fact is made", "no fact is made: the member is not read"),
        ],
    },
    {
        "id": "fastapi.declared_public_route", "lean": "fastapiDeclaredPublicRoute",
        "listing": "declared", "omit": "may",
        "one": "One fact for each entry of the declaration's `public_routes`, placed by its JSON pointer, WHERE "
               "THE MEMBER IS READ: it is a list and every entry of it is an object with a text `method` and a "
               "text `path`. Where the member is present and not of that form (it is no list, or one entry is of "
               "another shape) it is not read, whole: no fact of this kind is written, ONE GAP of "
               "`fastapi.public_list_not_of_type` WITHHOLDS THE KIND AT THE INPUT's EXTENT, and every route fact "
               "carries `public_list` null under a gap of the same construct. Where the declaration's bytes are "
               + NOT_ONE + ", no member is read: no fact, one gap of "
               "`fastapi.declaration_not_one_object` at the input's extent, and every route's `public_list` null "
               "under it. The kind's gap is written whether the input holds a route or none, and only where no "
               "fact of the kind is written. A list a gap withholds is not whole: a route a fact of it names "
               "still reads listed, and of a route no fact names, whether it is listed is not known, to any row "
               "that asks. NO "
               "FACT AND NO GAP reads as the relation whole and empty, and that reading is right in exactly two "
               "places: the member is absent (the customer states none), or it is a list of the form and empty; "
               "a route's `public_list` says which of the three it is (`absent`, `declared`, null). What the "
               "product's own "
               "reader does with the member is read in `kernel/vocab/K1-REFUSALS.json`, the rows of the codes "
               "declaration_list_type and declaration_required, each of which names the product's file and "
               "lines: a member present and not a list is refused at ingest; the member is not required.",
        "operands": [
            op("pointer", "string", False, "identity", "`/public_routes/I`, I the entry's place", "no fact is made",
               "no fact is made: the member is not read"),
            op("method", "string", False, "value", "the entry's `method`, in upper case", "no fact is made",
               "no fact is made: the member is not read"),
            op("path_template", "string", False, "value", "the entry's `path`, as sent", "no fact is made",
               "no fact is made: the member is not read"),
        ],
    },
]

FACT = ["fact"]
R = ["reader_construct"]
GAPS = [
    ("fastapi.construction_not_named", R, ["fastapi.application", "fastapi.router"], FACT,
     "an application or router that is not the whole value of a module-level assignment to one name"),
    ("fastapi.binding_count_unread", R, ["fastapi.application", "fastapi.router"], FACT,
     "the Python half makes no count of the name's bindings. A count that stands and is not told is not of this "
     "construct: `fastapi.name_not_told` names `binding_count` there"),
    ("fastapi.owner_unread", R, ["fastapi.route", "fastapi.include", "fastapi.mount", "fastapi.middleware"], FACT,
     "the receiver names no one application or router of the read set"),
    ("fastapi.path_not_literal", R, ["fastapi.route", "fastapi.mount"], FACT, "a path that is not one str literal"),
    ("fastapi.prefix_not_literal", R, ["fastapi.router", "fastapi.include"], FACT,
     "a prefix that is not one str literal"),
    ("fastapi.dependencies_not_listed", R, ["fastapi.route", "fastapi.router", "fastapi.include"], FACT,
     "a `dependencies=` that is not a list display"),
    ("fastapi.method_not_written", R, ["fastapi.route"], FACT,
     "a registration whose methods are not written as str literals"),
    ("fastapi.handler_unread", R, ["fastapi.route"], FACT,
     "a method-call registration whose endpoint names no one def of the read set. Where the endpoint's name is "
     "bound by a def of the module's top and the count of its bindings is not told, the gap on `handler` is "
     "`fastapi.name_not_told` in place of this one"),
    ("fastapi.callee_unread", R, ["fastapi.dependency"], FACT,
     "a dependency whose callee is not one def or class. Where the callee's name is followed as far as the count "
     "of its bindings and that count is not told, the gap on `callee` is `fastapi.name_not_told` in place of "
     "this one"),
    ("fastapi.child_router_unread", R, ["fastapi.include"], FACT, "an included router that is not read"),
    ("fastapi.mount_target_unread", R, ["fastapi.mount"], FACT, "a mounted object that is not read"),
    ("fastapi.middleware_class_unread", R, ["fastapi.middleware"], FACT, "a middleware class that is not read"),
    ("fastapi.width_unread", R, ["fastapi.route"], FACT,
     "the module's closed form `module_closed` that is not read: the application's files or its module's "
     "statements are not read, the list of the module's statements, bindings or imports is not whole, or a "
     "route's owner is no application of the input; the gap names the operand"),
    ("fastapi.python_fact_absent", ["unit"], ["fastapi.application", "fastapi.route", "fastapi.dependency"], FACT,
     "a form word that reads `unread` because the Python half writes no fact that tells it at this tree (a return "
     "annotation that is a literal; which literal is an assignment's value; which comparison is the test of an "
     "`if`; whether the input holds a dynamic site); the gap names the operand"),
    ("fastapi.public_list_not_of_type", ["declaration"], ["fastapi.declared_public_route", "fastapi.route"],
     ["input", "fact"],
     "the declaration's `public_routes` is present and is not a list, or holds an item that is not an object with "
     "a text `method` and a text `path`: the member is not read, whole. At the input's extent it withholds the "
     "declared kind; at a route's fact it names the operand `public_list`. The makers write those two pairs and "
     "no other; this file lists a construct's kinds and its extents apart, so its form does not rule the other "
     "two out. The customer mends it by what they declare"),
    ("fastapi.declaration_not_one_object", ["declaration"], ["fastapi.declared_public_route", "fastapi.route"],
     ["input", "fact"],
     "the declaration's bytes are " + NOT_ONE + ": no member of it is read. At the "
     "input's extent it withholds the declared kind; at a route's fact it names the operand `public_list`. The "
     "makers write those two pairs and no other; this file lists a construct's kinds and its extents apart, so "
     "its form does not rule the other two out. No run through the entry reaches it: the entry reads the "
     "declaration by the same reader and refuses such bytes first; a maker handed them does not lean on that"),
    ("fastapi.declaration_member_not_read", ["declaration"], ["fastapi.declared_carrier"], ["input"],
     "the declaration's `credentials` is present and is not read whole: no list and not the text `none`, an "
     "entry no object, an entry's `id` or `carrier_name` absent or no text, its `carrier` absent or no word of "
     "the product's CARRIERS; or the declaration's bytes are no one object. It withholds the declared kind at the "
     "input's extent, and every guard's `declared` reads `unread`. The customer mends it by what they declare"),
    ("fastapi.declaration_entry_not_read", ["declaration"], ["fastapi.declared_carrier"], ["input"],
     "one entry of the declaration's `credentials` list is not of the form: no object, its `id` or `carrier_name` "
     "absent or no text, its `carrier` absent or no word of the product's CARRIERS. The entry is passed over and "
     "every other entry is read; the gap names the entry's pointer in its field operand. A guard's place that "
     "matches no read entry reads `unread`, never `undeclared`. The customer mends it by what they declare"),
    ("fastapi.declaration_member_not_given", ["declaration"], ["fastapi.declared_carrier"], ["input"],
     "the declaration holds no member `credentials`. It withholds the declared kind at the input's extent, and "
     "every guard's `declared` reads `unread`. The customer mends it by what they declare"),
    ("fastapi.callee_not_told", R,
     ["fastapi.application", "fastapi.router", "fastapi.dependency"], ["file"],
     "a file that holds a call whose callee's binding site is not known, or is named by a gap: what that call "
     "makes is not told, and it may make an application, a router or a dependency's marker. The maker of each of "
     "those kinds, and of the application's width fact, writes no fact of the call and one gap that withholds ITS "
     "OWN KIND for that file, its ground the site. (One fact of such a call is still written: an item of a "
     "registration's `dependencies=` list whose marker's callee is not told is a dependency's fact with "
     "`marker_form` `other`, beside the gap. No row reads a dependency of a list.) The file's other facts stand, facts of these kinds among "
     "them: the kind is not whole there. So no application, router or dependency is ever absent in silence where "
     "a callee was not told"),
    ("fastapi.name_not_told", R, ["fastapi.dependency", "fastapi.route", "fastapi.application", "fastapi.router"],
     FACT,
     "a name the callee's own definition holds (in its parameter list or its body) has a binding site that is "
     "not known, or that a gap names: what the name is bound to is not told, so the body is not read. "
     "`body_form`, `raise_form` and `names_form` read `unread`, never a word of place; the gap stands at the "
     "dependency's fact and names the operand `body_form`, its ground the site. ALSO, IN PLACE OF THE GAP OF "
     "THE FORM, on the operand that is null because the COUNT of a name's bindings is not told (the count's "
     "fact stands and is not known, or a gap names it): a dependency's `callee`, a route's `handler`, an "
     "application's or a router's `binding_count`; the gap names that operand, its ground the count's fact. A "
     "count not told is not a name bound more than once: the maker asks which before it reads the count. (A "
     "binding SITE of the callee's or the endpoint's own name that is not told is not told the same way: the "
     "operand is null under this gap, its ground the site: the rows of those sites hold that line.) "
     "THE RULE IT IS ONE CASE OF: an "
     "operand of this file that asks a name's binding site, or the count of a name's bindings, and is not told, "
     "reads its not-read word, or null under its gap where it has none (`callee_parameter_form`, `names_form`, "
     "`body_form`, `raise_form`, `callee_uses` on a dependency; `parameter_form`, `guards_form`, `guards_raise`, "
     "`guard_values` on a route; `module_statements`, `module_lists`, `function_names`, "
     "`surface_form` on an application; the module's closed form null). NOT OF THE RULE: `guard_form`, `guards_form` "
     "where it copies a dependency's `guard_form`, and `route_form`: each has no not-read word by its own "
     "sentence, and `outside_form` there takes in a thing not known"),
    ("fastapi.dependencies_unseen", R, ["fastapi.dependency"], ["file"],
     "a file that holds a registration whose handler's parameters are not seen: a registration made by a call "
     "(`add_api_route` and its like) whose endpoint is no name of one function of the file's own top level bound "
     "once (a lambda, an attribute, a name an import binds), or whose endpoint's name has a binding site or a "
     "count that is not told; or a registering decorator that stands on a class. A dependency such a handler's "
     "parameters hold is made no fact: the dependency kind is withheld for that file, never read as holding "
     "none there. The route says so of itself: `parameters` null, and `parameter_form`, `guards_form`, "
     "`guards_raise` and `guard_values` read `unread` (with `handler` null under `fastapi.handler_unread`, or "
     "under `fastapi.name_not_told` where the count of the endpoint's name is not told, where the handler is "
     "not read)"),
    ("fastapi.parameters_unread", R, ["fastapi.route"], FACT,
     "a route whose handler is found and is no function (a class under a registering decorator): the handler's "
     "parameters are not read, so `parameters` is null; the gap stands at the route's fact and names that "
     "operand. Where the handler itself is not read `parameters` is null too, and there the handler's own gap "
     "(`fastapi.handler_unread`, or `fastapi.name_not_told` in its place) says why: no second gap is written"),
    ("fastapi.python_fact_not_known", R,
     ["fastapi.application", "fastapi.router", "fastapi.route", "fastapi.dependency", "fastapi.include",
      "fastapi.mount", "fastapi.middleware"], ["file"],
     "a file in which the Python half writes NOT KNOWN a fact of a kind these makers gather a node's children "
     "from or look a node up in (a statement, an import statement, a binding, an enclosure, a call, a call's "
     "argument, an exit, a literal, a definition, a decorator, a parameter, a reference, a node, a scope, a "
     "comparison, a module's name: sixteen kinds): every fact of these kinds is withheld for the file, as for a file the half did not accept. A child "
     "that is not known is never passed over so that the short list reads as whole. A binding site, a count "
     "of a name's bindings, an import's target and a link that are not known are read by their own operands' "
     "words (`fastapi.name_not_told`, `fastapi.callee_not_told`) and are not of this construct"),
    ("fastapi.registration_unread", R,
     ["fastapi.application", "fastapi.router", "fastapi.route", "fastapi.dependency", "fastapi.include",
      "fastapi.mount", "fastapi.middleware"], ["file", "input"],
     "a file the Python half did not accept (its syn.file_outcome): every fact of these kinds is withheld for "
     "the file, or for the whole input where the file is not known. The makers write it for nothing else: a "
     "registration made by code they do not follow is told by a form word (`other`, `outside_form`, `unread`)"),
]


def kind_file():
    kinds = []
    for k in KINDS:
        d = {"id": k["id"], "lean": k["lean"], "writer": "fact_maker"}
        for extra in ("listing", "omit"):
            if extra in k:
                d[extra] = k[extra]
        d["operands"] = [o["decl"] for o in k["operands"]]
        if "lookups" in k:
            d["lookups"] = k["lookups"]
        kinds.append(d)
    return {
        "schema": "assure-core.vocab.kind-file/v1",
        "name": "fastapi_kinds_guard",
        "prefix": "fastapi",
        "lean": "FastapiKindsGuard",
        "max_id_length": 96,
        "kinds": kinds,
        "gap_constructs": [{"id": i, "work": w, "kinds": ks, "extents": e} for i, w, ks, e, _ in GAPS],
    }


def cell(s):
    return s.replace("|", "\\|")


def table():
    out = ["# FastAPI maker kinds: where each operand is read from", "",
           "A reference: for each kind of fact the FastAPI makers write, where every operand is read from. Start at "
           "this folder's `README.md`.", "",
           "The kind file is this folder's `KINDS.maker.json`; it moves to the profile's group folder when the "
           "rule set and the claims table stand beside it. Every operand is read from "
           "the Python half's facts (`syn.*`, `pysyn.*`) or from the declaration's bytes, never from source text. "
           "A form word is never null: an unknown form is written as its own word (`other`, `unread`, "
           "`outside_form`), never as a guard and never as a form that holds. A value that is not known is null "
           "with a gap of the named construct. A null the table calls not a gap is a value that does not exist "
           "for that fact.", ""]
    for k in KINDS:
        out += ["## " + k["id"], "", k["one"], "",
                "| operand | type | read from | absent | another shape |", "|---|---|---|---|---|"]
        for o in k["operands"]:
            d = o["decl"]
            ty = d["type"] + ("?" if d["nullable"] else "") + (", identity" if d["sort"] == "identity" else "")
            if "words" in d:
                ty += ": " + ", ".join(d["words"])
            if "names" in d:
                ty += ", names " + d["names"]
            out.append("| `%s` | %s | %s | %s | %s |" % (d["name"], cell(ty), cell(o["read"]), cell(o["absent"]),
                                                       cell(o["other"])))
        for lk in k.get("lookups", []):
            if "whole" in lk:
                out += ["", "Lookup `%s`: a membership in `%s` on %s; `%s` where an entry agrees, `%s` where none "
                        "does and `%s` reads `%s`." % (lk["name"], lk["in"],
                                                       " and ".join("`%s`" % p["asker"] for p in lk["key"]),
                                                       lk["some"], lk["none"], lk["whole"]["operand"],
                                                       lk["whole"]["at"])]
            elif any("asker" in p for p in lk["key"]):
                on = " and ".join(("`%s` against `%s`" % (p["asker"], p["in"])) if "asker" in p else
                                  ("the literal `%s` at `%s`" % (p["literal"], p["in"])) for p in lk["key"])
                out += ["", "Lookup `%s`: a membership in `%s` on %s; `%s` where a fact of that kind agrees, `%s` "
                        "where none does or may; null where the asker's operand is null, a fact may agree, or a gap "
                        "withholds that kind. It is read for the in-body form (a guard called in the handler's body): a call in the "
                        "handler's own scope, or a definition or scope opened inside it, may run a guard, so only "
                        "`no_call` and `no_nest` at all five tell that form absent." % (
                            lk["name"], lk["in"], on, lk["some"], lk["none"])]
            else:
                out += ["", "Lookup `%s`: a membership in `%s` on %s; `%s` where the document's fact agrees, `%s` "
                        "where none does. It says of the input, not of the route, whether the folder and its "
                        "declaration are a tried application's; no maker writes it." % (
                            lk["name"], lk["in"],
                            " and ".join("the literal `%s` at `%s`" % (p["literal"], p["in"]) for p in lk["key"]),
                            lk["some"], lk["none"])]
        out.append("")
    out += ["## The two written forms", "",
            "A decided form word names the premise row it is the form of. A rule's line that holds names one form.",
            "", "| word | the form of | premise rows |", "|---|---|---|",
            "| `guard_row_form` | a module that binds its application once, with async def handlers under one "
            "decorator and async def guards taken as plain parameter defaults | route form "
            "`3a9a2c4f1c469098fdacdc858629c083c90bdfde370f22590c38ccfb20f4edb7`, guard form "
            "`752095106db20e6d4ee5667b3c42baaf9507c38c3cbebddcdff9c2d6d91fa14f`, header read "
            "`903370677dea6ece7690d425fc604ccf5d0303e7c12e29e9967d2813ca01acdd` |",
            "| `rung_row_form` | a package whose `__init__` binds its application once, with plain def handlers "
            "under one decorator and a plain def guard, imported from a module beside it, taken as the default of "
            "an annotated parameter | the first rung's row and its control's row, which left the ledger when the "
            "FastAPI rows were restated |", "",
            "## What the read of the release leaves out, and what turns each", "",
            "The count and the order of registrations are closed by a read of the release: a request that a "
            "registration has by method and path is answered by that registration alone. The read states two "
            "conditions and leaves several things out. Each is turned to not established by a fact, or bound by "
            "no route fact:", "",
            "| what | what turns it |", "|---|---|",
            "| condition: no function of the module has the name of another function of the module or of a "
            "name it imports | fastapi.application `function_names` reads `more`, and no route of that "
            "application is of the guard form (cases two-handlers-one-name, function-defined-twice, "
            "function-takes-imported-name) |",
            "| condition: whether a guard returns or raises, and with what, turns on nothing but the method, "
            "path and headers of its request | list G admits an append to a list read nowhere, the one test of "
            "one header's absence with a raise of written constants, and a return of a literal; any other body "
            "is outside the list |",
            "| a module-scope binding that takes the name FastAPI, Depends, HTTPException or Request, or a "
            "function's body that rebinds one by a global statement | the name is then bound twice in the "
            "module's scope and no longer resolves to the framework's: no application fact, no marker, no error "
            "of the list or no request parameter is read (cases error-name-assigned, "
            "handler-rebinds-error-name) |",
            "| a guard's function changed after it is registered: an attribute of it set, the name bound to "
            "another name or handed on | fastapi.dependency `callee_uses` reads `other` and the dependency is "
            "no guard of the form (cases guard-attribute-set-by-handler, guard-attribute-set-in-module, "
            "guard-aliased) |",
            "| a list a guard appends to, read or rebound by another function | list G's form 1 asks that the "
            "list is written and never read over the whole read set (case guard-list-read-back) |",
            "| a path with a parameter | `path_text_form` is not row_form; `others_form` turns the other routes "
            "of that application and method (case variable-path-before-guarded-literal) |",
            "| a mount, an included router, a registration by a method call, added middleware, a handler of "
            "errors, overrides of dependencies | each is a use of the application's name that is no registering "
            "decorator: `surface_form` reads other, or the route is outside the form (cases middleware-call, "
            "middleware-decorator, override-through-name-import, override-in-module, "
            "error-handler-on-application) |",
            "| a second application | in one module its name is not the tried one (`name_values`); in two "
            "modules no operand of this rule set turns it: it is for the claims table to hold a claim to one "
            "application fact |",
            "| a registered path under a method no registration has; a path with a slash added by the client; "
            "a path no registration has | no route fact: the requirement binds registered routes and says "
            "nothing of these requests |",
            "| what is sent where the route's function is entered | not asked: the requirement is that a "
            "guard raises |", "",
            "## The closed lists of a guard's body", "",
            "`body_form` reads a list only where EVERY statement of the guard's own scope is one of the list's "
            "forms, written exactly so, and a top-level return or raise is the last statement. The test of an `if` "
            "is the pysyn.comparison known at the node under the `if` at role `test` at distance 1 (the "
            "enclosure of a comparison); where the tree writes no such enclosure, or no comparison is known at "
            "that node, the body reads `unread` under the gap. A test is tied to its `if` by that fact and by "
            "nothing else. "
            "`request` is the "
            "guard's one parameter. Each form stands in a tried module. Anything else (a subscript, an operator, an attribute read, an assert, a call of another "
            "function, an else branch, a loop, a second target) reads `outside_list`.", "",
            "List G (the guard-form row's):", "",
            "1. `M.append(X)` as a statement: M a module-level name that does not begin and end with two underscores, bound once, by an assignment that is a statement of the module's own body, to an empty list display, X a str "
            "literal or `request`. Where X is `request` the list is written and never read: every reference "
            "to M in the input is the receiver of an `append` call that is a statement of its own, and no "
            "from-import takes M's name from its module. Where a binding site, an import or an import's "
            "target of the input is not known, that is not told and the body reads `unread`.",
            "2. `if T: raise E` with no else, T a test the absence reading's closed list reads (absence.rs "
            "`first_test`) with v the header read `request.headers.get(K)`, K a str literal, leading it: of the "
            "list and credited where T is true for a missing header and for one sent empty alone "
            "(`absent_true`); of the list and credited for nothing where T misses one of the two (`none_only`, "
            "`absent_false`: `raise_form` raises_test_misses_a_value, and the route reads "
            "absence_test_misses_a_value); any other T reads `outside_list`. The tried module holds `is None` "
            "alone; no run has tried a header sent empty (the read premise's clauses speak of no header value).",
            "3. `return V`: V a str or int literal.",
            "", "E in list G is `HTTPException(status_code=I, detail=S)`: the name resolving to "
            "`fastapi.HTTPException`, I an int literal 400 to 499, S a str literal, no other argument. The list "
            "holds what the guard-form row's tried module holds and no more. A form enters it when a module that "
            "holds it has been run under the row's statement. Two forms a made-up case would decide are NOT of "
            "the list and read `outside_list`: a `raise E` at the top of the body (case guard-no-parameter) and a "
            "`return` of a header read (case dependency-returns).", "",
            "List R (the first rung's):", "",
            "4. `if N is None: raise E` with no else: N a module-level name bound once to "
            "`os.environ.get(S)`, S a str literal, or a local name bound by form 5 above it.",
            "5. `X = request.headers.get(N)`: X one new local name, N such a module-level name.",
            "6. `return {S: X, ...}`: a dict display whose keys are str literals and whose values are such local "
            "names.",
            "", "E in list R is `HTTPException(status_code=I)`: I an int literal 400 to 499, no other argument.", "",
            "A body of list R reads `raises_rung_row_form` only where one raising `if` or more is form 4 on a "
            "local name bound by form 5: the refusal asks something of the request. Where every raising `if` "
            "tests a module-level name, the guard refuses only when the process's own setting is unset; "
            "`raise_form` reads `raises_setting_only`, the guard is outside the form, and no line of the rule "
            "that holds or fails names it. Case guard-raises-on-setting-only. List G has no such form: its one "
            "raising form is the header read.", "",
            "## The test of the tree, cut", "",
            "The rule set no longer asks whether the input's pair is a tried application's literal: the rows "
            "`tree1` and `tree1_part` are cut, no line of the routes' table asks a membership of the route's kind "
            "over the trunk's pair, and the obligation folds the routes' part alone. The trunk's fact "
            "`trunk.input_pair` is still written by the trunk and read by no row. What the cited runs tried is "
            "kept as their premises' own word: the run premise of the first rung stays in the claims table's lists "
            "as the run that tried two applications, and the values its rows' modules were run at are lifted "
            "below. The fold has one order of words for every row, the first that stands: fails, open, "
            "`carrier_not_declared`, holds, and the no-case word where every member carries it.", "",
            "## The tried values", "",
            "A cited row was run on a module, and a run foots the values it was run at. The read premise "
            "P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0 (fastapi 0.162.0 with starlette 1.10.0, read in both "
            "archives) foots that the framework treats alike, for what the line decides, every value of four of "
            "these differences; the application's name is no framework behaviour and is lifted with no premise. "
            "`tried_values` on the route reads `inside` only where every one is told by a fact and none is "
            "`untried`:", "",
            "| what | reads tried | read at | lifted by |",
            "|---|---|---|---|",
            "| the application's name | any name | fastapi.application `name_values` | no premise: the name the "
            "declaration's module binds is no framework behaviour |",
            "| the path's shape | every path of the rows' path form, any count of segments | `path_values` | the "
            "read premise's clause 3 |",
            "| the status of a guard's error | any status from 400 to 499 | fastapi.dependency `error_values` | "
            "the read premise's clause 1 (a status outside that range reads `untried`) |",
            "| the detail text of a guard's error | any text (`unread` where no fact tells it) | `error_values` | "
            "the read premise's clause 1 |",
            "| the header a guard reads | `x-key`, `x-role` | fastapi.dependency `header_values` | not lifted: the "
            "declared carrier's |",
            "| the method of a registration | get, post, put, patch, delete, head, options, trace, api_route | "
            "`method_values` | the read premise's clause 2 |",
            "| the count of parameters and of guards | any count | `count_values` | the read premise's clause 4 |",
            "",
            "The cases once outside these values now read them tried: application-named-otherwise, "
            "path-three-segments, guard-status-untried, guard-detail-untried, plain-guarded-five-methods, "
            "four-guards. A header name outside the two reads untried (cases guard-header-untried, "
            "guard-header-other-case). A path with a slash added is outside the path form before any count "
            "(case path-slash-added).", "",
            "TWO DIFFERENCES HAVE NO VALUES and are not narrowed here: the count and the order of an "
            "application's registrations; the row P-LIB-FASTAPI-REGISTRATION-DECIDES-ALONE-0-162-0 reads them.", "",
            "## What keeps a holds on one route from being undone by another registration", "",
            "A holds of the obligation is read over the whole application, by these facts and no other:", "",
            "- The obligation's fold reads holds only where every fastapi.route fact of the input is decided and "
            "none reads fails or open. One route whose form is not read reads open and the obligation is not "
            "established, whatever the other routes read.",
            "- A registration whose path is outside the rows' path form (a variable part in braces among them) "
            "reads `outside_form` by `path_text_form`, so it reads open. Case variable-path-before-guarded-literal.",
            "- Inside the rows' path form, two registrations of one method on one application match one request "
            "only where their path texts are equal; `pair_form` reads `twice_or_more` on both and each is outside "
            "the form. Case pair-registered-twice.",
            "- A route's own word holds only where `others_form` reads `all_row_form`: every other "
            "registration of its application and method is of the rows' path form, so none takes a request "
            "its path names. In case variable-path-before-guarded-literal the guarded literal route's own "
            "word is open.",
            "- The application's `surface_form` reads `registrations_only` only where facts tell that nothing "
            "but decorator registrations on the application's own name reaches it. A method call, a router, a "
            "mount, the name handed on, a plain or star import of a module of the input, a from-import of the "
            "application's name or of its module, and a dynamic site anywhere in the input each make it read "
            "`other`, and every route of that application is outside the form. So a registration, an include, "
            "a mount, a middleware or an override made through the application's MODULE (`import M`, then "
            "`M.app`), of which these makers make no fact, cannot stand beside a holds. This is over-careful "
            "by design: a plain import of a module beside the application's that never touches it reads "
            "`other` too. Cases registered-through-module-import, registered-through-module-from-import, "
            "override-through-name-import and sibling-module-plain-import read open; "
            "from-import-of-another-name holds.",
            "- ONE TERM A HOLDS OR A DISPROVEN STANDS UNDER, which these makers do not establish: that the "
            "input reaches its own modules and names by no computed lookup outside the Python half's closed "
            "list of written forms. \"No dynamic site\" says that none of those forms is written, and nothing "
            "wider; a call of an outside function that turns a text into a module or an attribute is written "
            "in none of them. It is a statement about the code under check, so it is no premise and no "
            "reading shows it. A claims table whose line reads this rule lists it among that line's unproved "
            "items, as one sentence, the same in every Python profile's table, with its work, and the "
            "claim's basis is then judgement. Said on this page "
            "alone it would be a holds that hides what it rests on: the draft table of this folder carries "
            "the item on its one line, copied by program, and stays a draft.",
            "- THE ROAD THROUGH THE REQUEST needs no item of its own, on three grounds of the decided forms. A "
            "handler is handed no request: in a route of either form every parameter is a default dependency "
            "of the form (`parameter_form`). A guard is handed one, and its body is of a closed list whose "
            "forms read one attribute of it, `headers.get`. And where a guard hands its request on, by form 1 "
            "of list G, it is to a module-level list that is written and never read, which is the form's own "
            "condition. So no code of a decided route takes the application from a request (`request.app`, "
            "`request.scope`), and a handler's own body reaches the application only by its module's name, "
            "which `surface_form` counts, or by a computed lookup, which is the term above. WHAT RE-OPENS IT: "
            "a form that lets a handler take a request, a list form that reads another attribute of the "
            "request, or a list form that hands the request anywhere else, asks this again before it is "
            "admitted. Case guard-list-read-back: a handler reads the list back, and the route reads open.",
            "- A file the Python half did not accept withholds every kind of this file's for that file, and the "
            "rows over them are uncertain.", "",
            "## Gap constructs", "", "| construct | work | withholds | extents | when |", "|---|---|---|---|---|"]
    for i, w, ks, e, when in GAPS:
        out.append("| `%s` | %s | %s | %s | %s |" % (i, ", ".join(w), ", ".join(ks), ", ".join(e), cell(when)))
    out += ["", "## Not read", "",
            "- A dependency's own dependencies (a callee whose parameters hold Depends).",
            "- `app.dependency_overrides`, exception handlers, lifespan and event hooks: each is a use of the "
            "application's name that makes `surface_form` read `other`.",
            "- What code does to the application while a request is served, through a request it holds "
            "(`request.app`, `request.scope`): no fact of these kinds reads it. The decided forms hand a "
            "request to a guard's closed list alone (the section on what keeps a holds).",
            "- Routes added by a class-based view, by `add_api_route` on a router built in another module, or by a "
            "sub-application's own includes: the first two give facts with `unread` words; a mounted application's "
            "routes are its own facts, joined to no path of the parent.",
            "- The served path of a router's route (the include's and the router's prefixes joined). The lookup "
            "`public` keys on the path as written, so a router's route reads `outside_form` and is never matched "
            "against the public list by a rule that holds.", ""]
    out += five_operands()
    out += arguments_whole()
    return "\n".join(out) + wide_table() + "\n"


# THE FIVE DERIVING OPERANDS OF THE ABSENCE TEST: for each, one statement of exactly what it computes, and the
# cases of this folder on both sides of each word the port's absence line credits. The tests are made in the
# maker (absence.rs) and are outside the proved rules: the cases, not a rule term, are what hold them today.
DERIVING = (
    ("first_test", "Where the guard's one carrier V stands and its callee's first statement of its own body is an "
     "`if` with test T: Q-ABSENT(T) taken twice, with V None and with V the empty text, over the closed list (`not "
     "V`; `V is None`, `V == None`; `V is not None`, `V != None`; `V == \"\"`, `V != \"\"` for the empty str "
     "literal; `V == S`, `V != S` for S a non-empty str literal; "
     "`or` and `and` of these by short circuit). Where both are true, Q-ABSENT(T) is taken again at any other "
     "non-empty text and at each non-empty text T writes as a literal of a comparison (each literal a taking "
     "reaches, until no new one is reached): the word `absent_true` where T is true for the absent values ALONE "
     "(false at any other text and at each written literal); `all_but_one_literal` where T is true for the absent "
     "values and for every text but ONE written literal (true at any other text, exactly one literal reached, "
     "false at it); `outside_list` where T is true for both and of neither form. `none_only` where only the first "
     "is true, `absent_false` where neither or only the second is, `outside_list` where an operand reached at any "
     "taking is of no form of the list; `no_if` where the first statement is no `if`, `no_carrier` where the carrier "
     "is read as no carrier, `unread` where the carrier is not read or a fact it asks is not known."),
    ("test_body", "`one_raise` where that `if` owns in its body exactly one statement, a raise with an exception "
     "and no cause, no `else` branch, and what follows the `if` in the callee's own body is nothing or one "
     "`return` of a literal; `no_if` where the first statement is no `if`; `unread` where a fact it asks is not "
     "known; `other` else."),
    ("test_raise", "Where `test_body`'s one raise stands: `refusing` where its exception is a call of the "
     "framework's HTTPException by its import's own link, no star argument, status_code written once (the first "
     "positional or by keyword) as an integer literal of no written sign that is 401, 403 or 404, and its only "
     "other arguments the keywords `detail` (a str literal or None) and `headers` (None, or a dict display of "
     "literals); `other` else; `no_raise` where there is no one raise; `unread` where a fact it asks is not "
     "known."),
    ("absence_form", "`credited` where every one of these holds of the dependency: site_form parameter_default, "
     "marker_form depends_one_name, annotation_form none, callee_decorators 0, callee_form top_level_async_def or "
     "top_level_def, callee_reach same_module, callee_uses depends_only, callee_generator false, carrier_form "
     "header, cookie or query, carrier_default required, none_literal or empty_text, first_test absent_true or "
     "all_but_one_literal (both credited today, each apart), "
     "test_body one_raise, test_raise refusing; `test_misses_a_value` where every one of these holds but the "
     "first test, which reads none_only or absent_false; `outside_form` else."),
    ("absence_guards", "Over the dependencies of site_form parameter_default the route's handler holds: `none` "
     "where there is none, `every_credited` where each reads absence_form credited, `unread` where not each does "
     "and one carries `unread` in carrier_form, carrier_default, first_test, test_body or test_raise, or a null "
     "callee_generator; `misses_a_value` where not each reads credited, none is unread and each reads credited or "
     "test_misses_a_value; `other` else; `unread` too where the handler is null or a default's callee is not "
     "told."),
)
SIDES = (
    ("every_credited", "absence_guards", "absence-two-guards-both-credited",
     "absence-two-guards-one-not-credited (the second guard's test `y_key is None`)"),
    ("absent_true", "first_test", "absence-header-none-default (`not x_key`)",
     "absence-test-absent-or-equal-to-a-literal (`not x_key or x_key == \"k1\"`, true for one literal too)"),
    ("all_but_one_literal", "first_test", "absence-test-compared-to-a-literal (`x_key != \"k1\"`)",
     "absence-test-other-than-two-literals (`x_key != \"k1\" and x_key != \"k2\"`)"),
    ("one_raise", "test_body", "absence-header-none-default",
     "absence-test-with-another-branch (an `else` beside the one raise)"),
    ("refusing", "test_raise", "absence-raise-status-401 (`HTTPException(401)`)",
     "absence-raise-status-200 (`status_code=200`)"),
)


def five_operands():
    out = ["## The five deriving operands of the absence test", "",
           "Each is a word made in this maker (absence.rs) and is outside the proved rules: no operator of the "
           "evaluator computes it, and the cases below, not a rule term, are what hold it today. What each "
           "computes, exactly:", ""]
    for name, said in DERIVING:
        out.append("- `%s`: %s" % (name, said))
    out += ["", "The cases on both sides of each word the port's absence line credits: where the word is given, "
            "and where the same form just misses it.", "",
            "| word | operand | given | just missed |", "|---|---|---|---|"]
    for word, operand, given, missed in SIDES:
        out.append("| `%s` | `%s` | %s | %s |" % (word, operand, given, missed))
    return out + [""]


# A CALL's ARGUMENTS READ WHOLE: every place the makers read a call's arguments, with what each writes where the
# one helper (mod.rs `arguments_whole`) says the list is not whole.
WHOLE_PLACES = (
    ("fastapi.dependency `carrier_default`", "absence.rs `default_word`", "`unread`"),
    ("fastapi.dependency `test_raise`, and `raise_form` through list R's raise", "body.rs `refusing_raise`",
     "`unread`"),
    ("fastapi.dependency `body_form` (list G's error, header read and append; list R's environment read)",
     "body.rs `error`, `header`, `statement`, `module_name_shape`", "`unread`: the statement reads `unread`"),
    ("fastapi.dependency `callee_parameter_form` (the bearer marker), `body_form` (the scheme)",
     "body.rs `bearer_parameter`, `scheme_construction`", "`unread`; the module's statements `unread` where the "
     "scheme's construction is the one read"),
    ("fastapi.dependency `body_form` (list D's decode)", "body.rs `verifying_decode`", "`unread`"),
    ("fastapi.dependency `marker_form`, and the callee it follows", "dependency.rs `marker`, `depends_arguments`, "
     "`callee_of`", "`depends_other`: no one name is read, and no callee followed"),
    ("the sites of a `dependencies=` list", "dependency.rs `list_sites`", "no site: the owner's `dependencies_form` "
     "is `other`"),
    ("fastapi.route `path_form`, `dependencies_form`; its `handler` for a call", "route.rs `registration`, mod.rs "
     "`handler_told`", "`other` (the path and the count null under their gaps); no handler for a call"),
    ("fastapi.router and fastapi.include `prefix_form`, `dependencies_form`, `other_arguments`; the include's "
     "`child_form`", "router.rs, include_router.rs", "`other` (null under their gaps), one argument more counted, "
     "the child `unread`"),
    ("fastapi.mount `path_form`, `target_form`", "mount.rs", "`other` (null under its gap), the target `unread`"),
    ("fastapi.middleware `class_form`", "middleware.rs", "`other` (the names null under their gaps)"),
)


def arguments_whole():
    out = ["## A call's arguments read whole", "",
           "Every reading of these makers that reads a call's arguments goes through one helper (mod.rs "
           "`arguments_whole`): it asks that the call's fact is known and tells its two counts, and that the "
           "argument facts that name the call, each known, are as many as its positional count plus its keyword "
           "count. Where they are not (an argument a gap of one fact withholds stands missing), no argument of the "
           "call is read, and each place writes what this table says, never the word of a shorter list. THE "
           "ABSENCE READING HOLDS THE CALLEE's OWN STATEMENT LIST WHOLE BY ITSELF (absence.rs `read`): the "
           "statements of its own body as many as the definition's `statements`, else `first_test`, `test_body` "
           "and `test_raise` read `unread`.", "",
           "| operand | read at | where the arguments are not whole |", "|---|---|---|"]
    for operand, at, word in WHOLE_PLACES:
        out.append("| %s | %s | %s |" % (operand, at, word))
    return out + [""]


# A WIDE GAP: a gap of the Python half that names no fact and withholds, for more than one fact, a kind the makers
# take. THE TABLE: every construct of the tree's kind files that may be one, with its extents but `fact` and the
# taken kinds it may withhold. This program stops where the kind files and this table differ, so that a construct
# or a kind the half adds is named here before a maker reads it by default.
WIDE_HELD = {
    "pysyn.builtins_write": (("global",),
        ("syn.binding_site",)),
    "pysyn.cap_reached": (("file",),
        ("syn.enclosure",)),
    "pysyn.file_code_refused": (("file",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration", "syn.binding", "syn.binding_site",
        "syn.call",
        "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.file_not_decoded": (("file",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_site", "syn.call",
        "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.file_not_read": (("file",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_site", "syn.call",
        "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.file_parse_failed": (("file",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_site", "syn.call",
        "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.file_path_form": (("input",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_count", "syn.binding_site",
        "syn.call", "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site",
        "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node",
        "syn.parameter", "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.file_symbol_table_refused": (("file",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_site", "syn.call",
        "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.import_dynamic": (("input",),
        ("pysyn.import_link", "syn.binding_site", "syn.import_target")),
    "pysyn.import_roots_not_read": (("input",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.import_system_changed": (("input",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.initialiser_root": (("file",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.module_shadowed": (("module",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.namespace_write_dynamic": (("input", "name_in_scope", "scope"),
        ("pysyn.import_link", "syn.binding", "syn.binding_site")),
    "pysyn.not_importable_name": (("file",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.root_not_text": (("input",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.root_reads_no_file": (("input",),
        ("pysyn.import_link", "pysyn.module_name", "syn.binding_site", "syn.import_target")),
    "pysyn.roots_read_no_source_file": (("input",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration", "syn.binding", "syn.binding_count",
        "syn.binding_site",
        "syn.call", "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.enclosure",
        "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter",
        "syn.reference", "syn.scope", "syn.statement")),
    "pysyn.star_import": (("scope",),
        ("pysyn.import_link", "syn.binding", "syn.binding_site")),
    "pysyn.submodule_bound_from_outside": (("name_in_scope", "scope"),
        ("pysyn.import_link", "syn.binding", "syn.binding_site")),
    "pysyn.submodule_side_unread": (("name_in_scope",),
        ("pysyn.import_link", "syn.binding", "syn.binding_site")),
    "pysyn.value_over_bound": (("input",),
        ("pysyn.import_link", "pysyn.module_name", "pysyn.scope_declaration", "syn.binding", "syn.binding_count",
        "syn.binding_site", "syn.call", "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site", "syn.exit",
        "syn.import", "syn.import_target", "syn.literal", "syn.parameter", "syn.reference", "syn.scope")),
    "pysyn.walk_left_out": (("input",),
        ("pysyn.comparison", "pysyn.import_link", "pysyn.scope_declaration",
        "syn.binding", "syn.binding_count", "syn.binding_site",
        "syn.call", "syn.call_argument", "syn.decorator", "syn.definition", "syn.dynamic_site",
        "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node",
        "syn.parameter", "syn.reference", "syn.scope", "syn.statement")),
}
# The lines that are NOT read by default, by the trunk's table of construct, extent and kind: the construct, the
# kind, the extents the line was classed at, the class. Held to the makers' own constant (`mod.rs` `WIDE`).
# Every other pair of WIDE_HELD, and these constructs at another extent, read as class A.
WIDE_LINES = [
    ("pysyn.root_reads_no_file", "pysyn.module_name", ("input",), "NotWhole"),
    ("pysyn.root_not_text", "pysyn.module_name", ("input",), "NotWhole"),
    ("pysyn.value_over_bound", "pysyn.module_name", ("input",), "NotWhole"),
    ("pysyn.star_import", "syn.binding", ("scope",), "NotWhole"),
    ("pysyn.submodule_bound_from_outside", "syn.binding", ("name_in_scope", "scope"), "Dropped"),
    ("pysyn.submodule_side_unread", "syn.binding", ("name_in_scope",), "Dropped"),
    ("pysyn.namespace_write_dynamic", "syn.binding", ("scope", "name_in_scope", "input"), "Dropped"),
    ("pysyn.import_dynamic", "syn.import_target", ("input",), "Dropped"),
    ("pysyn.import_system_changed", "pysyn.module_name", ("input",), "Dropped"),
    ("pysyn.import_dynamic", "pysyn.import_link", ("input",), "NotKnownBeneath"),
    ("pysyn.import_dynamic", "syn.binding_site", ("input",), "NotKnownBeneath"),
]
# THE CLOSED LIST of the gaps on syn.binding read at their own extent, through the count (`mod.rs`
# `AT_THEIR_EXTENT`): held to the makers' constant; each line is a line of WIDE_LINES at those extents.
AT_THEIR_EXTENT = [
    ("pysyn.star_import", ("scope",)),
    ("pysyn.submodule_bound_from_outside", ("name_in_scope", "scope")),
    ("pysyn.submodule_side_unread", ("name_in_scope",)),
    ("pysyn.namespace_write_dynamic", ("scope", "name_in_scope")),
]
WIDE_CLASS = {"NotWhole": "B, the list is not whole: the known facts are read; a whole-list reading is not told",
              "Dropped": "C, written known and dropped from the finished document: read as A, each file within the "
                         "extent not told; at the extent of a scope or of a name, by the closed list below",
              "NotKnownBeneath": "D, written not known beneath: met one by one; the list is not whole"}
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
TAKE = re.compile(r'(?:facts|self)\.(?:of|known|at|by_id)\("((?:syn|pysyn)\.[a-z_]+)"'
                  r'|with_node_id\(facts, "((?:syn|pysyn)\.[a-z_]+)"')


def hold_wide():
    """Stops where the makers' constants, their sources and the tree's kind files do not agree; gives the count
    of taken kinds, of constructs and of pairs."""
    src = os.path.join(REPO, "kernel", "src", "fastapi")
    texts = {n: open(os.path.join(src, n), encoding="utf-8").read() for n in sorted(os.listdir(src)) if n.endswith(".rs")}
    taken = set()
    for text in texts.values():
        for line in text.split("\n"):
            if not line.strip().startswith("//"):
                taken |= {a or b for a, b in TAKE.findall(line)}
    mod = texts["mod.rs"]
    kinds_in = lambda name: re.findall(r'"((?:syn|pysyn)\.[a-z_]+)"', mod.split("const %s" % name)[1].split("];")[0])
    taken |= set(kinds_in("GATHERED"))
    if "const TAKEN" not in mod or kinds_in("TAKEN") != sorted(taken):
        raise SystemExit("make_kinds: mod.rs TAKEN is not the kinds the makers' sources take: %s" % ", ".join(sorted(taken)))
    lines = re.findall(r'\("(pysyn\.[a-z_]+)", "((?:syn|pysyn)\.[a-z_]+)", &\[([^\]]*)\], Wide::([A-Za-z]+)\)',
                       mod.split("const WIDE")[1].split("];")[0])
    made = [(c, k, tuple(re.findall(r'"([a-z_]+)"', e)), w) for c, k, e, w in lines]
    if made != WIDE_LINES:
        raise SystemExit("make_kinds: mod.rs WIDE is not this program's WIDE_LINES")
    closed = re.findall(r'\("(pysyn\.[a-z_]+)", &\[([^\]]*)\]\)', mod.split("const AT_THEIR_EXTENT")[1].split("];")[0])
    if [(c, tuple(re.findall(r'"([a-z_]+)"', e))) for c, e in closed] != AT_THEIR_EXTENT:
        raise SystemExit("make_kinds: mod.rs AT_THEIR_EXTENT is not this program's AT_THEIR_EXTENT")
    for c, extents in AT_THEIR_EXTENT:
        if not any(c == lc and lk == "syn.binding" and set(extents) <= set(le) for lc, lk, le, _ in WIDE_LINES):
            raise SystemExit("make_kinds: a line of AT_THEIR_EXTENT is no line of WIDE_LINES for the binding kind: %s" % c)
    allowed = {}
    for name in ("SYN-KINDS.json", "PYSYN-KINDS.json", "TRUNK-KINDS.json"):
        with open(os.path.join(REPO, "kernel", "vocab", name)) as f:
            for c in json.load(f).get("gap_constructs", []):
                wide = tuple(e for e in c.get("extents", []) if e != "fact")
                kinds = tuple(sorted(k for k in c.get("kinds", []) if k in taken))
                if wide and kinds:
                    allowed[c["id"]] = (wide, kinds)
    for c in sorted(set(allowed) | set(WIDE_HELD)):
        if allowed.get(c) != WIDE_HELD.get(c):
            raise SystemExit("make_kinds: the kind files and WIDE_HELD differ on %s: the files %s, the table %s"
                             % (c, allowed.get(c), WIDE_HELD.get(c)))
    for c, k, extents, _ in WIDE_LINES:
        if c not in WIDE_HELD or k not in WIDE_HELD[c][1] or not set(extents) <= set(WIDE_HELD[c][0]):
            raise SystemExit("make_kinds: a line of WIDE_LINES names a pair or an extent the kind files do not allow: %s %s" % (c, k))
    return len(taken), len(WIDE_HELD), sum(len(v[1]) for v in WIDE_HELD.values())


FAMILY = ("binding_at", "binding_by_id", "bindings_of_statement")
PASS_ON = ("binding_any", "binding_of", "root_binding", "site_binding")
FN = re.compile(r'^\s*(?:pub(?:\(super\))? )?fn ([a-z_0-9]+)')
ID_TAKE = re.compile(r'(?:of|known|at|by_id)\("syn\.binding"|with_node_id\(facts, "syn\.binding"')
CALL = re.compile(r'(?:\.|::|\b)(%s)\(' % "|".join(FAMILY + PASS_ON))
# functions that give yes, no, or none where a binding they ask is not told
THREE_WAY = ("bare", "errors_bare", "callee_names_bare")
ASKS = re.compile(r'(?:\.|::|\b)(%s)\(' % "|".join(FAMILY + PASS_ON + THREE_WAY))
# A function that takes the family's answer and gives back "the fact or none" is ALLOWED BY NAME, with the places
# that show what is written from its none: (file, the operand that reads the not-read word, the gap's construct)
ALLOWED = (("named_construction", (("include_router.rs", "child_form", "fastapi.child_router_unread"),
                                   ("mount.rs", "target_form", "fastapi.mount_target_unread"))),)
TOLD_ELSE = re.compile(r'let (?:super::)?Taken::Told\(\w+\) = [^;]*? else \{([^}]*)\}', re.S)
KNOWN_ONLY_SITE = re.compile(r'(?:super::site\(|(?<![a-z_:.])site\(facts, )')


def hold_takes():
    """THE TAKES OF A BINDING. The binding kind's id is named as a take in the three functions of the family and
    nowhere else in the makers; a function that gives the family's answer on (PASS_ON) is a call of it. Every call
    handles NOT TOLD: by an arm that names it, or by taking the binding only where it is told (`let Taken::Told(..)
    = .. else`), and then the else gives the function's not-read word, or the function is ALLOWED BY NAME. A
    function that asks the family, a helper or a three-way reader and gives back plain yes or no stops. No helper
    of PASS_ON calls the reader of a site by its place. Stops where any fails; gives the calls
    (file, function, what is called, how NOT TOLD is handled), the lines of the functions allowed by name, and the
    functions that call the reader of a site by its place."""
    src = os.path.join(REPO, "kernel", "src", "fastapi")
    calls, known_only, texts = [], [], {}
    for name in sorted(os.listdir(src)):
        if not name.endswith(".rs"):
            continue
        with open(os.path.join(src, name), encoding="utf-8") as f:
            lines = f.read().split("\n")
        texts[name] = lines
        fn, gives = None, ""
        for i, line in enumerate(lines):
            if line.strip().startswith("//"):
                continue
            m = FN.match(line)
            if m:
                fn = m.group(1)
                head = " ".join(x.strip() for x in lines[i:i + 12]).split("{")[0]
                gives = head.split("->")[-1].strip() if "->" in head else ""
                continue
            if ASKS.search(line) and gives == "Result<bool, Stop>":
                raise SystemExit("make_kinds: %s %s asks a binding's three-way answer and gives back yes or no: %s"
                                 % (name, fn, line.strip()))
            if KNOWN_ONLY_SITE.search(line) and not (name == "dependency.rs" and "super::" not in line):
                # (dependency.rs holds a function of its own named `site`, which writes a use: no reader)
                if fn in PASS_ON:
                    raise SystemExit("make_kinds: %s %s passes the family's answer on and reads a site through the "
                                     "reader of a site by its place: %s" % (name, fn, line.strip()))
                known_only.append((name, fn))
            if ID_TAKE.search(line) and not (name == "mod.rs" and fn in FAMILY):
                raise SystemExit("make_kinds: %s %s names the binding kind's id as a take outside the family: %s"
                                 % (name, fn, line.strip()))
            for c in CALL.finditer(line):
                if fn in FAMILY or (fn in PASS_ON and c.group(1) in FAMILY and "Ok(" not in line and "=>" in line):
                    how = "passed on"                    # a function of PASS_ON gives the family's answer back
                elif fn in PASS_ON and c.group(1) in FAMILY:
                    how = "passed on"
                else:
                    after = "\n".join(lines[i:i + 9])
                    if "Taken::NotTold" in after:
                        how = "an arm of its own"
                    elif TOLD_ELSE.search(after):
                        if '"unread"' in TOLD_ELSE.search(after).group(1):
                            how = "the binding only where told; else the function's not-read word"
                        elif fn in [a for a, _ in ALLOWED]:
                            how = "the binding only where told; else none: ALLOWED BY NAME, its lines below"
                        else:
                            raise SystemExit("make_kinds: %s %s keeps a binding only where told, gives no not-read "
                                             "word where it is not, and is not allowed by name: %s"
                                             % (name, fn, line.strip()))
                    else:
                        raise SystemExit("make_kinds: %s %s calls %s and does not handle NOT TOLD: %s"
                                         % (name, fn, c.group(1), line.strip()))
                calls.append((name, fn, c.group(1), how))
    allowed = []
    for fn, places in ALLOWED:
        if not any(c[1] == fn and "ALLOWED BY NAME" in c[3] for c in calls):
            raise SystemExit("make_kinds: %s is allowed by name and keeps no binding only where told" % fn)
        for name, operand, construct in places:
            lines = texts[name]
            asks = [i for i, l in enumerate(lines) if "super::%s(" % fn in l]
            puts = [i for i, l in enumerate(lines) if 'd.put("%s"' % operand in l and '"unread"' in l]
            gaps = [i for i, l in enumerate(lines) if '"%s"' % construct in l and not l.strip().startswith("//")]
            if len(asks) != 1 or len(puts) != 1 or len(gaps) != 1:
                raise SystemExit("make_kinds: %s: the lines of what is written from the none of %s are not found "
                                 "once each (%d, %d, %d)" % (name, fn, len(asks), len(puts), len(gaps)))
            allowed.append((fn, name, [(i + 1, lines[i].strip()) for i in (asks[0], puts[0], gaps[0])]))
    return calls, allowed, sorted(set(known_only))


SITES = 'facts.of("syn.binding_site")'
# test 1: the whole list of binding sites handed to the index of places, as the call's list; a line that holds
# the list and a call of `index::places` is test 1's, and is admitted only where it is this, its third argument
# the literal `false` as written; a call of `index::places` not closed on its line stops the program
TO_PLACES = "index::places("
BY_PLACES = r'index::places\(\s*facts\s*,\s*facts\.of\("syn\.binding_site"\)\s*,\s*false\s*\)'
# test 2: one site taken from the whole list by a position and bound to a name
BY_POSITION = r'facts\.of\("syn\.binding_site"\)\s*\['
BOUND_AT = r'^\s*let\s+([a-z_][a-z_0-9]*)\s*=\s*facts\.of\("syn\.binding_site"\)\s*\[[^\[\]]+\]\s*;\s*$'


def code_of(line):
    """A line's code: what stands before a comment mark outside a string (a mark inside a string is kept)."""
    quoted = False
    for i, c in enumerate(line):
        if c == '"' and (i == 0 or line[i - 1] != "\\"):
            quoted = not quoted
        elif not quoted and line.startswith("//", i):
            return line[:i]
    return line


def whole_calls(code):
    """True where every call of the index of places in a line's code closes on that line: the parentheses opened
    at its `(` are all closed before the line ends (a parenthesis inside a string is not counted)."""
    at = code.find(TO_PLACES)
    while at >= 0:
        depth, quoted, i = 0, False, at + len(TO_PLACES) - 1
        while i < len(code):
            c = code[i]
            if c == '"' and code[i - 1] != "\\":
                quoted = not quoted
            elif not quoted and c in "()":
                depth += 1 if c == "(" else -1
                if depth == 0:
                    break
            i += 1
        if depth:
            return False
        at = code.find(TO_PLACES, at + 1)
    return True


def read_places():
    """TEST 1, THE INDEX READS PLACES ONLY. The body of index.rs's `places` reads, of each fact of the list it
    is handed, its path and its node and nothing else: the list is read in one loop that names each fact, and
    each line that names that fact reads `facts.s(<fact>, "path")` or `facts.i(<fact>, "node")`; the one other
    read admitted is the status, in the one line `if known_only && !matches!(<fact>.status, Status::Known) {`,
    which a call that passes `false` never reaches. Stops where the function is not found once, or a line of its
    body reads its list, a fact of it or the facts another way, naming the line; gives (the body's first and
    last line, the lines that read the path and node, the line of the status read under `known_only`)."""
    name = os.path.join(REPO, "kernel", "src", "fastapi", "index.rs")
    with open(name, encoding="utf-8") as f:
        lines = f.read().split("\n")
    heads = [i for i, l in enumerate(lines) if FN.match(l) and FN.match(l).group(1) == "places"]
    if len(heads) != 1:
        raise SystemExit("make_kinds: index.rs holds %d functions `places`, not one" % len(heads))
    head = heads[0]
    sig = re.match(r'^pub\(super\) fn places\(facts: &Facts, ([a-z_]+): &\[&Made\], ([a-z_]+): bool\) -> Places \{$',
                   lines[head])
    if not sig:
        raise SystemExit("make_kinds: index.rs:%d `places` is not of the form this test reads: %s"
                         % (head + 1, lines[head].strip()))
    lst, flag = sig.group(1), sig.group(2)
    end = next((i for i in range(head + 1, len(lines)) if lines[i] == "}"), None)
    if end is None:
        raise SystemExit("make_kinds: index.rs:%d `places` has no end" % (head + 1))
    each, read, status = None, [], []
    for i in range(head + 1, end):
        code = code_of(lines[i])
        if not code.strip():
            continue
        if re.search(r'\b%s\b' % lst, code):
            m = re.match(r'^\s*for \(([a-z_]+), ([a-z_]+)\) in %s\.iter\(\)\.enumerate\(\) \{\s*$' % lst, code)
            if not m or each is not None:
                raise SystemExit("make_kinds: index.rs:%d places reads its list another way than one loop that names "
                                 "each fact: %s" % (i + 1, lines[i].strip()))
            each = m.group(2)
            continue
        rest = code
        if each is not None:
            ok_status = "if %s && !matches!(%s.status, Status::Known) {" % (flag, each)
            if rest.strip() == ok_status:
                status.append(i + 1)
                continue
            got = [x for x in ('facts.s(%s, "path")' % each, 'facts.i(%s, "node")' % each) if x in rest]
            for x in got:
                rest = rest.replace(x, "")
            if got:
                read.append(i + 1)
            if re.search(r'\b%s\b' % each, rest):
                raise SystemExit("make_kinds: index.rs:%d places reads of a site more than its path and its node: %s"
                                 % (i + 1, lines[i].strip()))
        if re.search(r'\bfacts\b', rest):
            raise SystemExit("make_kinds: index.rs:%d places reads the facts another way than a site's path and "
                             "node: %s" % (i + 1, lines[i].strip()))
    if each is None or len(read) != 1 or len(status) > 1:
        raise SystemExit("make_kinds: index.rs:%d places does not read each fact's path and node in one line "
                         "(%d lines)" % (head + 1, len(read)))
    return head + 1, end + 1, read, status


def asked_first(name, fn, lines, i, var):
    """TEST 2, EVERY SITE TAKEN OUT IS ASKED: after the line `i` that binds `var` to a site taken by a position,
    the first use of that name in the function is `site_is_told(facts, <var>)`. Stops, naming the line, where the
    name is used first another way or not at all."""
    asked = r'site_is_told\(\s*facts\s*,\s*%s\s*\)' % var
    for j in range(i + 1, len(lines)):
        if FN.match(lines[j]):
            break
        code = code_of(lines[j])
        first = re.search(r'\b%s\b' % var, code)
        if not first:
            continue
        m = re.search(asked, code)
        if m and m.start() <= first.start() < m.end():
            return j + 1
        raise SystemExit("make_kinds: %s %s takes a binding site by its position and reads `%s` before it asks "
                         "whether it is told: %s" % (name, fn, var, lines[j].strip()))
    raise SystemExit("make_kinds: %s %s takes a binding site by its position and never asks whether it is told: %s"
                     % (name, fn, lines[i].strip()))


def hold_sites():
    """EVERY READER OF THE BINDING SITES ASKS ONE QUESTION. A use of the whole list of binding sites
    (`facts.of("syn.binding_site")`) is read by one of three tests, by its form. THE LOOP TEST: a use of any
    other form asks `site_is_told` of the site within three lines. TEST 1: the list handed whole to
    `index::places` as its list is admitted only where that function's body reads, of each site, its path and its
    node and nothing else (`read_places`), and the call's third argument is the literal `false` as written, so
    that the status read under its `known_only` is not reached; the index gives a place a position and is asked
    nothing of a site. A line that holds the list and a call of `index::places` is test 1's: any other third
    argument (`true`, a name, a constant, an expression, a call) is refused by test 1 itself, naming the file and
    line; a name, a constant or an expression in that place is not followed, whatever it evaluates to. A call of
    `index::places` is read only whole on one line: a line whose code holds that call and does not close it stops
    the program, naming the file and line, whatever the call's list or argument. TEST 2: a
    site taken from the list by a position is admitted only where it is bound by `let` to a name, and the first
    use of that name after it in the function is `site_is_told(facts, <name>)`. No line outside `site_is_told`
    reads a site's status through the name `bs`. The reader of a site by its place is the function `site`: a
    lookup of a binding site by its place stands in that function alone, and it asks `site_is_told` within three
    lines. Stops where any fails; gives the readers (file, function, form) and test 1's lines. A TEST OF THE TEXT:
    it sees the forms as they are written here; a reader written another way (a kind's id held in a constant, a
    walk of the facts as handed) it does not see, and it does not read whether the answer is used."""
    src = os.path.join(REPO, "kernel", "src", "fastapi")
    loops = []
    places = None
    for name in sorted(os.listdir(src)):
        if not name.endswith(".rs"):
            continue
        with open(os.path.join(src, name), encoding="utf-8") as f:
            lines = f.read().split("\n")
        fn = None
        for i, line in enumerate(lines):
            if line.strip().startswith("//"):
                continue
            m = FN.match(line)
            if m:
                fn = m.group(1)
                continue
            if 'facts.at("syn.binding_site"' in line:
                if not (name == "mod.rs" and fn == "site"):
                    raise SystemExit("make_kinds: %s %s looks a binding site up by its place outside `site`: %s"
                                     % (name, fn, line.strip()))
                if "site_is_told(" not in "\n".join(lines[i:i + 3]):
                    raise SystemExit("make_kinds: mod.rs site reads a site by its place and does not ask whether "
                                     "it is told: %s" % line.strip())
                loops.append((name, fn, "place"))
            if not whole_calls(code_of(line)):
                raise SystemExit("make_kinds: %s:%d %s calls the index of places and does not close that call on the "
                                 "line: a call of the index of places is read only whole on one line" % (name, i + 1, fn))
            if SITES in line:
                code = code_of(line)
                if code.count(SITES) != 1:
                    raise SystemExit("make_kinds: %s %s reads the binding sites more than once in one line: %s"
                                     % (name, fn, line.strip()))
                if TO_PLACES in code:
                    if not re.search(BY_PLACES, code):
                        raise SystemExit("make_kinds: %s:%d %s hands every binding site to the index of places, and "
                                         "test 1 admits that call only where its third argument is the literal "
                                         "`false` as written at the call: a name, a constant or an expression in "
                                         "that place is not followed, whatever it evaluates to" % (name, i + 1, fn))
                    if places is None:
                        places = read_places()
                    loops.append((name, fn, "places"))
                elif re.search(BY_POSITION, code):
                    bound = re.match(BOUND_AT, code)
                    if not bound:
                        raise SystemExit("make_kinds: %s %s takes a binding site by its position and binds it to no "
                                         "name: %s" % (name, fn, line.strip()))
                    asked_first(name, fn, lines, i, bound.group(1))
                    loops.append((name, fn, "position"))
                else:
                    if "site_is_told(" not in "\n".join(lines[i:i + 3]):
                        raise SystemExit("make_kinds: %s %s reads every binding site and does not ask whether each "
                                         "is told: %s" % (name, fn, line.strip()))
                    loops.append((name, fn, "loop"))
            if re.search(r'\bbs\.status\b', line) and fn != "site_is_told":
                raise SystemExit("make_kinds: %s %s reads a binding site's status itself: %s" % (name, fn, line.strip()))
    return loops, places


def readers(form):
    """The readers of the binding sites admitted by one form, each (file, function) once, in the order met."""
    out = []
    for name, fn, how in hold_sites()[0]:
        if how == form and (name, fn) not in out:
            out.append((name, fn))
    return out


def wide_table():
    out = ["", "## Wide gaps of the Python half", "",
           "A gap of the Python half that names no fact and withholds, for more than one fact, a kind these makers "
           "take is read once, by the accessor, by its construct, its extent and the kind. Which reading a construct "
           "asks is the trunk's to say. A PAIR IN NO LINE BELOW READS AS CLASS A: nothing of the kind is told within "
           "the gap's extent, and each file within it is a file not told (the whole input for the extents `input` "
           "and `global`, for an extent this code does not know, and where the gap names no file or a scope that is "
           "not found). A file the half did not accept keeps its own gap. This program stops where the tree's kind "
           "files allow a construct or a kind this table does not hold.", "",
           "| construct | kind | extents | read as |", "|---|---|---|---|"]
    for c, k, extents, w in WIDE_LINES:
        out.append("| `%s` | %s | %s | %s |" % (c, k, ", ".join(extents), WIDE_CLASS[w]))
    out += ["", "THE CLOSED LIST READ AT ITS OWN EXTENT. A gap on syn.binding of the extent of a scope, or of a name in "
            "a scope, under one of the constructs below, makes no file not told: the count of a name it covers (the "
            "scope's names; or the one name; a null name covers every name of the scope) is NOT TOLD, whether that "
            "count's fact stands known, stands not known, or the half made none. It is a list and no class: a "
            "construct joins it by a line and a row. It rests on every maker that takes a binding asking the count "
            "of its name, or a site, before it uses it.", "",
            "| construct | extents |", "|---|---|"]
    for c, extents in AT_THEIR_EXTENT:
        out.append("| `%s` | %s |" % (c, ", ".join(extents)))
    out += ["", "Every construct that may be a wide gap on a taken kind, with its extents and the count of taken "
            "kinds it may withhold (class A but for the lines above):", "",
            "| construct | extents | taken kinds |", "|---|---|---|"]
    for c in sorted(WIDE_HELD):
        out.append("| `%s` | %s | %d |" % (c, ", ".join(WIDE_HELD[c][0]), len(WIDE_HELD[c][1])))
    calls, allowed, known_only = hold_takes()
    out += ["", "## The takes of a binding", "",
            "A maker comes to a binding only through one family of functions of the accessor (`binding_at`, by a "
            "place; `binding_by_id`, by the id a site or a draft carries; `bindings_of_statement`). Each answers the "
            "binding where the count of its name in its scope is told, AND where no count's fact stands for that "
            "name and no gap of the closed list covers it (the half's census writes a count for each scope and name "
            "among the bindings it is handed, save beneath a gap on them, so a binding with no count and no such "
            "gap is a state its documents do not hold: it is read as told, and a caller then reads the missing "
            "count as not once); NOT TOLD where the count is not told, where no binding fact stands at a place of "
            "a file that holds a scope a gap of the closed list covers (a place does not say which scope the "
            "absent binding stood in, so every scope of the file counts: wider than the gap, the careful side), "
            "and where no fact of an id stands in an input that holds such a gap; or none. The family does not "
            "ask whether a gap of the extent of a fact names the binding itself. No other line of the makers names "
            "the binding kind's id as a take, and every call names NOT TOLD in an arm within nine lines of it, or "
            "keeps the binding only where told: this program stops where either fails. THAT IS A TEST OF THE "
            "MAKERS' TEXT: it does not read what an arm writes. The calls, %d:" % len(calls),
            "", "| file | function | calls | NOT TOLD is handled by |", "|---|---|---|---|"]
    for name, fn, callee, how in calls:
        out.append("| `%s` | `%s` | `%s` | %s |" % (name, fn, callee, how))
    out += ["", "A function that asks the family, a helper that passes its answer on, or a reader made from it "
            "(`%s`: yes, no, or none where a binding is not told) and gives back plain yes or no stops this "
            "program: none does (the test is of a function's written return type, and of calls of the family, the "
            "four helpers and those three readers; a function that folds the answer into a word, an option or a "
            "tuple is not held by it). A call that keeps the binding only where told gives its function's not-read word "
            "where it is not, or its function is ALLOWED BY NAME below, with the lines that show what is written "
            "from its none: the not-read word, and null under a gap." % "`, `".join(THREE_WAY), "",
            "| function | file | line | the line |", "|---|---|---|---|"]
    for fn, name, lines in allowed:
        for n, text in lines:
            out.append("| `%s` | `%s` | %d | `%s` |" % (fn, name, n, text.replace("|", "\\|")))
    out += ["", "A reference's binding site is read through one reader that tells a site not known, or named by a "
            "gap, from no site (`told`), and through one that gives a site only where it is told and does not tell "
            "the rest apart (`site`, the reader by a place). No helper that passes the family's answer on calls "
            "the second: this program stops where one does. The second is called by: %s; and that function by "
            "`names`, `calls`, `bare` (before it asks `told`) and the middleware's maker. A name read through it "
            "resolves to nothing where its site is not told: whether a call is a construction or a marker is then "
            "answered by the file's own gap of a callee not told, and the middleware's `class_qualified` is null "
            "under the gap of its class. EVERY READER OF A BINDING SITE ASKS ONE "
            "QUESTION, `site_is_told`: the site stands known and no gap names it. `told` asks it of one "
            "reference's site and tells a site not told from no site; `site` asks it and gives the site only "
            "where it is told; and each other reader of the list of binding sites asks it of each site it takes. A "
            "reader of that list is read by one of three tests, by its form. THE LOOP TEST: a loop that reads every "
            "binding site of the input asks it within three lines of taking each site and gives its not-read answer "
            "where one is not told: %s. TEST 1, THE INDEX READS PLACES ONLY: the list handed whole to the index of "
            "places (`index::places`, `index.rs`) is admitted only where that function's body reads, of each site, "
            "its path and its node and nothing else, and the call's third argument is the literal `false` as written "
            "at the call, so that the status it reads under its `known_only` is not reached: the index gives a "
            "place the site's position and asks nothing of a site. A name, a constant or an expression in that "
            "place is not admitted, whatever it evaluates to: this program does not follow it, and a line that "
            "holds the list and a call of the index whose third argument is anything but the literal `false` "
            "stops it, naming the file and line: %s. A call of the index of places is read only whole on one line: "
            "a line of the makers that calls it and does not close that call on the line stops this program, "
            "naming the file and line, whatever the call's list or third argument. TEST 2, EVERY SITE TAKEN OUT IS ASKED: a site taken from the list by a position is admitted "
            "only where it is bound to a name and the first use of that name after it is `site_is_told` of it: %s. "
            "This program stops where a reader of the list stands in none of those forms or fails its test, and "
            "where a line reads the status of a loop's site itself; and where a lookup of a binding site by its "
            "place stands outside `site` or does not ask it. "
            "THE LIMITS OF THOSE TESTS: they are of the text. They see a loop written `facts.of(..)`, a lookup written "
            "`facts.at(..)`, a take written `facts.of(..)[..]` and a site named `bs`. A reader written another way "
            "they do not see; they do not read whether the question is asked of the right fact or whether its "
            "answer is used; they do not read the question's own function; and a comment that names the question "
            "within the loop test's three lines satisfies it. A call of the index of places split across lines is "
            "not left to the loop test: it stops this program."
            % (", ".join("`%s` (`%s`)" % (fn, name) for name, fn in known_only),
               ", ".join("`%s` (`%s`)" % (fn, name) for name, fn in readers("loop") if fn not in ("told", "site")),
               ", ".join("`%s` (`%s`)" % (fn, name) for name, fn in readers("places")),
               ", ".join("`%s` (`%s`)" % (fn, name) for name, fn in readers("position"))),
            "", "WHAT THIS TEST DOES NOT SEE. It reads the makers' text line by line. It does not see what a "
            "caller writes from a three-way answer's none (a summary word may be written known beside an operand "
            "that is not read), a kind's id held in a constant, a binding's name or scope read through a fact of "
            "another kind (a reference's spelling, a definition's name), or a summary word made over a set that "
            "leaves out a member that is not told: a registration whose owner is not told is no member of its "
            "application's registrations (`pair_form`, `others_form`, the width word). What keeps a row's holds "
            "from resting on those, as the makers stand: the application's `surface_form` reads `unread` where "
            "any binding site of the input is not told, and its `binding_count` is null where its count is not "
            "told; a route's form word is then `outside_form`. Two rows of handed facts on a tried application's "
            "document hold that for a site that stands known and is named by a gap."]
    out += ["", "## What the makers lean on of the Python half", "",
            "ONE SENTENCE OF THE HALF, BY NAME: **%s.** It stands today in `%s`, on the tally of the count's "
            "maker; this program stops where no file of the half holds it." % (LEANT_ON[0].upper() + LEANT_ON[1:],
                                                                             leant_on()),
            "",
            "Why the makers need it. A binding that is not known keeps its path and holds its scope and its name "
            "null: the document does not say which scope it is a binding of. The makers make the file of that "
            "path a file not told, and every kind of this folder is withheld for it. By the half's sentence that "
            "file is the file of the binding's own scope, so no reader is asked of a scope of a told file beside "
            "a binding not known that may be of that scope. The count's reader answers none where no count is "
            "made for a scope and a name, and its callers read that as not once: the half's census makes a count "
            "for a scope and a name from the known bindings of that key, so in a scope that holds a binding not "
            "known a name with no known binding has no count; and by the sentence that scope's file is not told "
            "before a count is asked. A name the half finds bound from "
            "outside its scope's file is written as a gap on the bindings of that name in that scope, never as a "
            "binding fact of another file, and the table of wide gaps reads it through the count.",
            "",
            "What follows if the half ever writes a binding fact whose path is another file than its scope's: a "
            "count's reader would be asked of a told file beside a binding not known that may be of its scope, "
            "and the gap on a dependency's `callee` would say `fastapi.callee_unread` (the callee is not one def "
            "or class) where that is more than is told. A unit of the half that would write such a binding has "
            "this folder to mend first.",
            "",
            "The state was run once in scratch and is no row of this folder, since no source reaches it and no "
            "word of place is written in it. Three files: the package's own file with the application and one "
            "route whose default is a marker of a name taken by a from-import of a second file; the second file, "
            "which does not bind that name; a third file of one assignment. What the run printed:",
            "",
            "- the third file's binding, handed not known: its path stands, its scope and its name are null;",
            "- from source: the dependency's `callee` null and every word read from the callee its not-read word "
            "(`callee_form`, `callee_reach`, `names_form`, `callee_uses`, `callee_parameter_form`, `body_form`, "
            "`raise_form` all `unread`), one gap of `fastapi.callee_unread` on `callee`; the route's `route_form` "
            "`rung_row_form` and its `guards_form` `outside_form`;",
            "- with that binding handed not known: the third file a file not told, the application's "
            "`surface_form` `unread`, the route's `route_form` `outside_form`, and THE DEPENDENCY THE SAME, WORD "
            "FOR WORD, its gap still `fastapi.callee_unread`.",
            "",
            "So in that state every operand is already its not-read word and the route is not of the rows' form; "
            "the one thing the sentence's failure would make untrue is which of two not-read constructs the gap "
            "on the callee carries."]
    return "\n".join(out)


LEANT_ON = "every binding fact of a scope is of that scope's file"


def leant_on():
    """The file of the Python half that holds the sentence the makers lean on, by its path from the tree's top.
    A source's comment marks and line breaks are read as spaces. Stops where no file of the half holds it: the
    page's paragraph on it would then name a rule nobody states."""
    src = os.path.join(REPO, "kernel", "src", "pysyn")
    for name in sorted(os.listdir(src)):
        if not name.endswith(".rs"):
            continue
        with open(os.path.join(src, name), encoding="utf-8") as f:
            text = " ".join(f.read().replace("//!", " ").replace("///", " ").replace("//", " ").split())
        if LEANT_ON in text:
            return "kernel/src/pysyn/" + name
    raise SystemExit("make_kinds: no file of the Python half says: %s" % LEANT_ON)


def main(argv):
    if len(argv) != 1:
        sys.stderr.write("usage: make_kinds.py OUT_DIR\n")
        return 2
    print("wide gaps: taken kinds %d, constructs %d, pairs %d; the makers' constants are this program's" % hold_wide())
    loops, places = hold_sites()
    print("readers of a binding site: %d (one reference's site, a site by its place, the loops over every site of "
          "the input, the index of places and a site taken by its position); each asks whether the site is told"
          % len(loops))
    if places:
        print("test 1: index.rs places read at lines %d-%d; a site's path and node read at line %s; its status read "
              "only under known_only at line %s, which every call over the binding sites passes false"
              % (places[0], places[1], ", ".join(map(str, places[2])), ", ".join(map(str, places[3])) or "none"))
    calls, allowed, known_only = hold_takes()
    print("takes of a binding: calls of the family %d; the binding kind's id named as a take outside it: 0; calls "
          "that do not handle NOT TOLD: 0; functions that give back yes or no from a three-way answer: 0" % len(calls))
    print("allowed by name (the fact or none): %s; the reader of a site by its place is called by: %s"
          % (", ".join(sorted(set(a[0] for a in allowed))), ", ".join("%s %s" % k for k in known_only)))
    os.makedirs(argv[0], exist_ok=True)
    # the folder's page states this file's counts: held here, so that the page cannot go stale in silence
    made = kind_file()
    counts = "%d kinds, %d operands, %d gap constructs" % (
        len(made["kinds"]), sum(len(x["operands"]) for x in made["kinds"]), len(made["gap_constructs"]))
    page = os.path.join(argv[0], "README.md")
    if os.path.exists(page) and counts not in " ".join(open(page, encoding="utf-8").read().split()):
        raise SystemExit("make_kinds: README.md does not say: %s" % counts)
    for name, text in (("KINDS.maker.json", json.dumps(kind_file(), indent=1) + "\n"), ("KINDS.md", table())):
        with open(os.path.join(argv[0], name), "w", encoding="ascii", newline="\n") as f:
            f.write(text)
        print(name, len(text.encode("ascii")))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
