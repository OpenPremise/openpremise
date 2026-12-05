"""Writes the FastAPI guard group's answer kinds, rule set and words file.

    python3.14 -I -B make_rules.py OUT_DIR

OUT_DIR/KINDS.answers.json, RULES.json and WORDS.json, each the bytes json.dumps(obj, indent=1) and a line feed.
The first requirement: every route not declared public is guarded by a dependency, taken as a parameter's default,
that raises. One row reads each fastapi.route fact into a word by a table of lines; one row folds the routes' words
into the part's word, and one row folds the part into the obligation's word. The tried pairs no longer bind: no
line asks whether the input is a tried application, and the values the cited rows' modules were run at are lifted
by the read premise the claims line cites (kernel/src/fastapi/tried.rs). The first rung's lines and list D's decode
lines are not of the rule set: no premise the claims line cites speaks of their forms, so their shapes read the last
line's open. The port's lines (`port_lines`), ranked after the tried lines: four answer fails and two answer
`absence_guard_not_premised` (the absence test's, ABSENCE below); the module's imports each reads are admitted by the names table ADMITTED-NAMES.tsv, read here.
A route of an application outside the form ONLY because it adds a middleware reads `middleware_not_read` where it
would read fails were the middleware not there (`beside_a_middleware`), ranked before the first line.
Stdlib only.
"""
import json
import os
import sys

PROFILE = "python-fastapi"
OBLIGATION = "IDENT-1"
PART = "routes"
AREA = "guard"
# THE ONE ORDER of every fold (the evaluator makes each fold's table from the words file's order, the no-case word
# last): the first of these that stands. A fails stands first: one route shown unguarded decides, whatever else is
# unread. Then an open. Then the declared carrier's word, then the absence guard's word, then a holds, and the
# no-case word, read only where every member carries it. (The folder's word of the cut test of the tree is no longer a word of the order.)
# THE DECLARED CARRIER's word: a guard of the forms whose test reads a place and a name no declared credential has
# (the route's `declared` undeclared) is credited for nothing; it reads this word, not established, ranked after an
# open and before a holds.
UNDECLARED = "carrier_not_declared"
UNDECLARED_SENTENCE = ("The guard turns away a request that lacks a value at a place the declaration does not name "
                       "as a key or a sign-in.")
# A MIDDLEWARE THE APPLICATION ADDS (an add_middleware call, a middleware decorator) may turn a request away before
# any route is reached, and it is not read: every line that answers fails asks the route's `middleware` none. The
# twin that asked `middleware` added and answered this word before each such line has left (`unreached`): a route
# whose form a line decides reads `middleware` none by the maker's own definition (kernel/src/fastapi/route.rs), so
# no input reaches that twin, and a row no input can reach cannot be shown by a case. The lines ranked first answer
# this word (`beside_a_middleware`). A holds does not turn on it.
MIDDLEWARE = "middleware_not_read"
MIDDLEWARE_SENTENCE = ("The application adds a middleware, which this check does not read. A middleware may turn a "
                       "request away before any route is reached, so a route without a guard is not shown to be open.")
# THE INTERPRETER RELEASE: every line that decides a word has a twin ranked directly before it that asks the
# route's `release` not_stated (the declaration states no `interpreter_release`) and answers this word, not
# established; the line itself asks `release` stated. A route of a form no line decides reads its own open. Its
# work and what-sentence are the product's served words, held here as written.
RELEASE = "release_not_stated"
RELEASE_WORK = "State `interpreter_release` in the declaration as three numbers, for example 3.14.8."
RELEASE_WHAT = ("The interpreter release this application runs under is not stated: the declaration carries no "
                "`interpreter_release`, and the files sent include none that pins one.")
# THE ABSENCE GUARD's word: the absence test's port lines (a route whose every default dependency is credited by the
# absence test, its handler closed) rest on no premise sentence the claims line cites: none says what such a guard
# is handed where a request carries no header, cookie or query value of that name. They read this word, not
# established, ranked below every word that reads disproven and above a holds; their tests do not move.
ABSENCE = "absence_guard_not_premised"
# THE TEST THAT MISSES A VALUE: a guard whose test of the credential is true where the value is missing and not
# where it is sent empty, or the other way round (kernel/src/fastapi/absence.rs `first_test`: none_only,
# absent_false), on both roads: form 2's header read (body.rs) and the absence test's carrier. It credits nothing;
# it reads not established and folds where an open folds, directly after it: below a fails, above a holds. The word
# is laid alone: no sentence of its own is written here.
MISSES = "absence_test_misses_a_value"
WORDS = ["fails", RELEASE, "open", MISSES, MIDDLEWARE, UNDECLARED, ABSENCE, "holds", "no_case"]
READINGS = {"fails": "disproven", RELEASE: "not_established", "open": "not_established", MISSES: "not_established",
            MIDDLEWARE: "not_established", UNDECLARED: "not_established", ABSENCE: "not_established",
            "holds": "holds", "no_case": "none"}


def lit(name, value):
    return {"kind": "literal", "field": {"name": name}, "value": value}


def row(rank, when, word):
    return {"rank": rank, "when": when, "outcome": "selection", "reason_ref": word}


def stamp(*pairs):
    return {"entries": [{"out": {"name": n}, "from_field": None, "literal": v} for n, v in pairs]}


def rule(rule_id, priority, source_order, kind, keys, rows, out_stamp, expects, emit):
    return {
        "rule_id": rule_id, "profile": PROFILE, "schema_version": 1, "phase": "parse_binding", "priority": priority,
        "source_order": source_order, "input_kind": [kind],
        "bindings": [{"name": "over", "fact_kind": kind, "key": "id"}], "selector": [], "operation": "O14",
        "parameters": {"relation": {"facts": "over", "order": "source"}, "keys": keys, "table": {"rows": rows},
                       "stamp": out_stamp, "expects": expects},
        "domain": None, "cap": 4096, "coverage_required": False, "question": "other", "unknown": "unread",
        "refusal": None, "scope": "scoped", "emit": emit, "evidence": [], "order": [], "literal_refs": [],
        "policy_refs": [],
    }


def fold_rows():
    return [row(i + 1, [lit("word", w)], w) for i, w in enumerate(WORDS)]


# The route's lines, in rank order; the first whose every test agrees gives the word. A line that holds names the
# guard-form row's written form for the route and for its guards alike (the first rung's form and list D's decode
# form are of no line: below, `lines`).
# A line that holds asks besides that every other registration of the route's application and method is of the
# rows' path form (ALONE), so that no other registration may take a request the route's path names.
UNLISTED = [lit("public", "unlisted"), lit("public_list", "declared")]      # the list is whole and names it not
NO_LIST = [lit("public_list", "absent")]                                    # no public list: no route is public
GUARD_ROW = [lit("route_form", "guard_row_form"), lit("parameter_form", "plain_default_depends"),
             lit("guards_form", "guard_row_form")]
ALONE = [lit("others_form", "all_row_form")]
# A line that credits a guard of the forms reads the place and the name its test reads as a declared credential's
# (DECLARED); its twin with the name no declared credential's (UNDECLARED_NAME) answers carrier_not_declared; a
# route whose `declared` reads unread (the declared credentials withheld by their gap) reaches no such line and
# reads the last line's open.
DECLARED = [lit("declared", "declared")]
# The claims line (kernel/profiles/python/fastapi/CLAIMS-TABLE.json) carries no `limits` item: its one item said why
# list D's decode lines held on their form, and it left with them. This program stops where the line carries one.
UNDECLARED_NAME = [lit("declared", "undeclared")]
# A line that decides the guard-form row's form reads only inside the values that row's and the route-form row's
# modules were run at (INSIDE).
INSIDE = [lit("tried_values", "inside")]
# THE ONE SET OF PORT LINES (the group "the guard runs first and denies on every path"), ranked directly after the
# tried lines and before the last: each a tried line that answers fails with the tree's membership and the tried
# values dropped, and NOTHING ELSE dropped. A decided route form already holds every scope's dependency list absent
# (the registration's arguments the path alone, the owner an application called with no argument, its surface
# registrations only, so no router, no include, no middleware and no mount), one decorator and a top-level async
# def. Each line asks besides:
#   the in-body form absent, OBSERVED: by five memberships, the handler's own scope holds no call and opens no
#     definition, comprehension, generator expression or type alias (IN_BODY_ABSENT);
#   the handler's own body one return of a value held to constants at every depth (RETURNS_CONSTANTS);
#   the module's closed form, its imports ADMITTED BY THE NAMES TABLE (ADMITTED-NAMES.tsv): the route's
#     `module_closed` is one of the sets of names the table admits for the line (`admitted`).
# These four lines answer fails; the absence test's lines (ABSENCE) are below. The first rung's form has no port line,
# and list D's decode lines are no longer of the rule set: the names table's rows for `port_decode` stand, read by
# no line.
IN_BODY_ABSENT = [lit("handler_calls", "no_call"), lit("handler_nests", "no_nest"),
                  lit("handler_comprehensions", "no_nest"), lit("handler_generator_expressions", "no_nest"),
                  lit("handler_type_aliases", "no_nest")]
RETURNS_CONSTANTS = [lit("handler_return", "constants")]
TABLE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ADMITTED-NAMES.tsv")
PORT_LINE_NAMES = ("port_bare", "port_silent", "port_decode", "port_absence")

# LIST D's VERIFYING DECODE (guards_form decode_row_form, guards_raise verified_return) has no line: its holds rested
# on the bearer scheme's conduct and on a signed-credential library refusing a bad credential, and no premise the
# claims line cites states either. Such a route reads the last line's open; the maker still writes the form word
# (kernel/src/fastapi/body.rs, `read_decode`).

# THE ABSENCE TEST's PORT LINES: what the line reads is that a request without the value is refused before the
# handler, and it credits that and no more. It asks the route form and the parameter form the guard-form lines
# ask; in place of the guards' form word and the raise word, the route's absence word (every default dependency of
# the handler credited by the absence test); the others' form; the module's closed form, `module_closed`, admitted
# by the names table's rows for `port_absence`.
PORT = [lit("route_form", "guard_row_form"), lit("parameter_form", "plain_default_depends"),
        lit("absence_guards", "every_credited")] + ALONE

def names_table():
    """The names table: one row a name, the module it is imported from, the name, and the port lines that need it
    (by their names, PORT_LINE_NAMES). A row that names no line, a line not of the list, or a name twice stops."""
    with open(TABLE, encoding="ascii") as f:
        rows = [line.rstrip("\n").split("\t") for line in f]
    if rows[0] != ["module", "name", "lines"]:
        raise SystemExit("make_rules: the names table's head is not module, name, lines")
    out = []
    for r in rows[1:]:
        lines_ = r[2].split(",") if len(r) == 3 else []
        if not lines_ or any(x not in PORT_LINE_NAMES for x in lines_):
            raise SystemExit("make_rules: a row of the names table names no port line or one not of the list: %r" % r)
        out.append((r[0], r[1], lines_))
    if len({(m, n) for m, n, _ in out}) != len(out):
        raise SystemExit("make_rules: a name stands twice in the names table")
    return out


def admitted(line):
    """The values of `module_closed` that a port line admits: `imports:` and every set of the pairs module.name
    that the table admits for that line, sorted and joined by a comma (the maker writes the module's own set so;
    a row whose name is `-` admits the plain import of its module, written by the module's name alone). The line
    reads the row: a module whose every import is admitted, and nothing else."""
    names = sorted(m if n == "-" else "%s.%s" % (m, n) for m, n, lines_ in names_table() if line in lines_)
    sets = []
    for mask in range(1 << len(names)):
        sets.append("imports:" + ",".join(n for i, n in enumerate(names) if mask >> i & 1))
    return {"kind": "member", "field": {"name": "module_closed"}, "set": sorted(sets)}


def port_lines():
    out = []
    for tail in (UNLISTED, NO_LIST):
        out.append(([lit("route_form", "guard_row_form"), lit("parameter_form", "none")] + IN_BODY_ABSENT
                    + RETURNS_CONSTANTS + [admitted("port_bare")] + tail, "fails", "port_bare"))
    for tail in (UNLISTED, NO_LIST):
        out.append((GUARD_ROW + [lit("guards_raise", "none")] + IN_BODY_ABSENT + RETURNS_CONSTANTS
                    + [admitted("port_silent")] + tail, "fails", "port_silent"))
    # the absence lines ask the handler's own body held as the fails lines ask it: every expression of an admitted
    # statement is held, the registration's def among them; they answer ABSENCE, not holds (no premise sentence)
    for tail in (UNLISTED, NO_LIST):
        when = PORT + IN_BODY_ABSENT + RETURNS_CONSTANTS + [admitted("port_absence")] + tail
        out += [(when + DECLARED, ABSENCE, "port_absence"), (when + UNDECLARED_NAME, UNDECLARED, "port_absence")]
    return out


def with_middleware(lines_):
    """Every line that answers fails, with its twin before it: the twin asks `middleware` added and answers
    MIDDLEWARE; the line asks `middleware` none. Every other line as it stands."""
    out = []
    for when, word in lines_:
        if word == "fails":
            out.append((when + [lit("middleware", "added")], MIDDLEWARE))
            out.append((when + [lit("middleware", "none")], word))
        else:
            out.append((when, word))
    return out


def unreached(lines_):
    """Every line but the middleware's twins of the fails lines: a line that asks `middleware` added and answers
    MIDDLEWARE leaves, for no input reaches it (a decided form reads `middleware` none by construction). Its twin
    that asks the release not stated stays, as it was made. Every other line as it stands."""
    return [(when, word) for when, word in lines_
            if not (word == MIDDLEWARE and lit("middleware", "added") in when)]


def with_release(lines_):
    """Every line that decides a word (fails, holds, the absence guard's, the declared carrier's, the middleware's),
    with its twin before
    it: the twin asks `release` not_stated and answers RELEASE; the line asks `release` stated. A route whose
    declaration's release is not read reaches no such line: the last line's open. Every other line as it stands."""
    out = []
    for when, word in lines_:
        if word in ("fails", "holds", ABSENCE, UNDECLARED, MIDDLEWARE):
            out.append((when + [lit("release", "not_stated")], RELEASE))
            out.append((when + [lit("release", "stated")], word))
        else:
            out.append((when, word))
    return out


def beside_a_middleware(lines_):
    """THE ROUTES OF AN APPLICATION OUTSIDE THE FORM ONLY FOR A MIDDLEWARE: the maker writes the route's
    `middleware_alone` guard_row_form where the application adds a middleware (an add_middleware call, a middleware
    decorator or a `middleware=` argument), the route's form is outside the rows' for that alone, and with it set
    aside the form is the guard-form row's (kernel/src/fastapi/route.rs, `middleware_alone`). For every line of
    `lines_` that answers fails, one line that asks the route's form outside_form, `middleware_alone`
    guard_row_form, the release stated, and every other test of that line (its form and middleware tests dropped),
    and answers MIDDLEWARE: the route would read fails were the middleware not there. A route that would read any
    other word keeps the word it reads today (the first line's open): no holds and no disproven moves."""
    out = []
    for when, word in lines_:
        if word != "fails":
            continue
        rest = [t for t in when if t["field"]["name"] not in ("route_form", "middleware")]
        if [t for t in when if t["field"]["name"] == "route_form"] != [lit("route_form", "guard_row_form")]:
            raise SystemExit("make_rules: a fails line asks a route form other than the guard-form row's")
        out.append(([lit("route_form", "outside_form"), lit("middleware_alone", "guard_row_form")] + rest
                    + [lit("release", "stated")], MIDDLEWARE))
    return out


def misses_lines(field, outside=False):
    """THE LINES OF A TEST THAT MISSES A VALUE, one for each tail of a route not public: the route's `field` reads
    misses_a_value (guards_raise: a guard of list G whose form 2 test misses a value; absence_guards: every guard of
    the absence test credited but one or more whose test misses a value) and the line answers MISSES. With
    `outside`, first one line for a route of a form outside the rows' that asks nothing of the declared list: such a
    route read the first line's open whatever its membership, and its membership is not known where its path is
    no literal, so a line that asked it would leave the route not known."""
    first = [([lit(field, "misses_a_value"), lit("route_form", "outside_form")], MISSES)] if outside else []
    return first + [([lit(field, "misses_a_value")] + tail, MISSES) for tail in (UNLISTED, NO_LIST)]


def lines():
    # form 2's lines stand ahead of the first line's open; the absence test's directly before the last line
    out = misses_lines("guards_raise", outside=True) + [([lit("route_form", "outside_form")], "open"),
           ([lit("public", "listed"), lit("public_list", "declared")], "no_case")]
    for tail in (UNLISTED, NO_LIST):
        out.append(([lit("route_form", "guard_row_form"), lit("parameter_form", "none")] + INSIDE + tail, "fails"))
    for tail in (UNLISTED, NO_LIST):
        when = GUARD_ROW + [lit("guards_raise", "one_or_more")] + ALONE + INSIDE + tail
        out += [(when + DECLARED, "holds"), (when + UNDECLARED_NAME, UNDECLARED)]
    for tail in (UNLISTED, NO_LIST):
        out.append((GUARD_ROW + [lit("guards_raise", "none")] + INSIDE + tail, "fails"))
    # THE RUNG ROWS AND THE DECODE ROWS ARE NOT OF THE RULE SET: no line asks route_form or guards_form
    # rung_row_form, and none asks guards_form decode_row_form. No premise the claims line cites speaks of either
    # form (the read premise's clause speaks of the guard-form row's form alone), so a route of either shape reaches
    # no line that decides and reads the last line's open, until each has a premise of its own.
    # the tried pairs no longer bind: a line that answers holds or fails reads no tree word (the values it was
    # narrowed to are lifted by the read premise the claims line cites, kernel/src/fastapi/tried.rs)
    whole = list(out)
    whole += [(when, word) for when, word, _ in port_lines()]
    whole = beside_a_middleware(whole) + unreached(with_release(with_middleware(whole)))
    whole += misses_lines("absence_guards")
    whole.append(([], "open"))
    return [row(i + 1, when, word) for i, (when, word) in enumerate(whole)]


ROUTE_ROWS = lines()


def rules():
    keys = [{"field": {"name": "path"}, "key_type": "string"}, {"field": {"name": "node"}, "key_type": "int"},
            {"field": {"name": "index"}, "key_type": "int"}]
    part = stamp(("area", AREA))
    fold = stamp(("for", OBLIGATION), ("part", PART))
    return [
        rule("guard1", 0, 0, "fastapi.route", keys, ROUTE_ROWS, part, [], "fastapia.guard1"),
        rule("guard1_part", 1, 1, "fastapia.guard1", [], fold_rows(), fold, [{"rule_id": "guard1", "stamp": part}],
             "fastapia.fold_part"),
        rule("guard1_obligation", 2, 2, "fastapia.fold_part", [], fold_rows(), stamp(("obligation", OBLIGATION)),
             [{"rule_id": "guard1_part", "stamp": fold}], "fastapia.obligation"),
    ]


def operand(name, ty, nullable, sort, words=None):
    d = {"name": name, "type": ty, "nullable": nullable}
    if words:
        d["words"] = words
    d["sort"] = sort
    return d


def answer_kinds():
    word = operand("word", "string", True, "value", WORDS)
    missing = operand("missing", "string", True, "note")
    return {
        "schema": "assure-core.vocab.kind-file/v1", "name": "fastapi_kinds_guard_answers", "prefix": "fastapia",
        "lean": "FastapiKindsGuardAnswers", "max_id_length": 256,
        "kinds": [
            {"id": "fastapia.guard1", "lean": "fastapiaGuard1", "writer": "evaluator", "operands": [
                operand("path", "string", True, "identity"), operand("node", "integer", True, "identity"),
                operand("index", "integer", True, "identity"), operand("area", "string", False, "identity", [AREA]),
                word, missing]},
            {"id": "fastapia.fold_part", "lean": "fastapiaFoldPart", "writer": "evaluator", "operands": [
                operand("for", "string", False, "identity", [OBLIGATION]),
                operand("part", "string", False, "identity", [PART]), word, missing]},
            {"id": "fastapia.obligation", "lean": "fastapiaObligation", "writer": "evaluator", "operands": [
                operand("obligation", "string", False, "identity", [OBLIGATION]), word, missing]},
        ],
    }


def words_file():
    return {
        "schema": "assure-core.vocab.words-file/v1",
        "answer_kinds": [
            {"kind": "fastapia.guard1", "stamp": [{"field": "area", "literals": [AREA]}]},
            {"kind": "fastapia.fold_part", "stamp": [{"field": "for", "literals": [OBLIGATION]},
                                                    {"field": "part", "literals": [PART]}]},
            {"kind": "fastapia.obligation", "stamp": [{"field": "obligation", "literals": [OBLIGATION]}]},
        ],
        "count_kinds": [],
        "words": WORDS,
        "readings": [{"word": w, "reading": READINGS[w]} for w in WORDS],
        "order": WORDS,
    }


def main(argv):
    if len(argv) != 1:
        sys.stderr.write("usage: make_rules.py OUT_DIR\n")
        return 2
    os.makedirs(argv[0], exist_ok=True)
    table = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "profiles",
                         "python", "fastapi", "CLAIMS-TABLE.json")
    with open(table, encoding="utf-8") as f:
        ident = [x for x in json.load(f)["lines"] if x["obligation_id"] == OBLIGATION]
    # the decode lines' limits item left with its rows; the line's other limits items (the reading of the files
    # sent, and of a module imported and not sent) are the tree's and stand
    decode_what = ("A guard that verifies a signed credential and returns its holder names its own credential; the "
                   "place it reads is not held to a declared credential.")
    if not ident or any(x.get("what") == decode_what for x in ident[0].get("limits", [])):
        raise SystemExit("make_rules: the claims line carries the decode lines' `limits` item, which left with its rows")
    for name, obj in (("KINDS.answers.json", answer_kinds()), ("RULES.json", rules()), ("WORDS.json", words_file())):
        text = json.dumps(obj, indent=1) + "\n"
        # an operand that is read only with another: no line of the rule set may name it alone, or at all today
        if name == "RULES.json" and "header_name_form" in text:
            raise SystemExit("make_rules: a rule line names header_name_form, which reads none beside a body not read")
        with open(os.path.join(argv[0], name), "w", encoding="ascii", newline="\n") as f:
            f.write(text)
        print(name, len(text))
    # the port lines by rank, and the rows of the names table each reads
    ports = unreached(with_release(with_middleware([(w, x) for w, x, _ in port_lines()])))
    first = len(ROUTE_ROWS) - len(ports) - len(misses_lines("absence_guards"))
    for r in ROUTE_ROWS:
        if any(t["field"]["name"] == "middleware_alone" for t in r["when"]):
            print("rank %d answers %s: a route outside the form only for a middleware, which would read fails" % (
                r["rank"], r["reason_ref"]))
    labels = [label for _, word, label in port_lines() for _ in range(3 if word == "fails" else 2)]
    for i, ((_, word), label) in enumerate(zip(ports, labels)):
        print("port line rank %d (%s) answers %s; admitted by the names table: %s" % (
            first + i, label, word,
            ", ".join(m if n == "-" else "%s.%s" % (m, n) for m, n, ls in names_table() if label in ls)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
