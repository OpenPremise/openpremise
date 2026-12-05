"""Print a check's verdict for a person: the counts; each decided claim with its premises and their footings and
the chain of answers and facts beneath it; each claim that is not established and has a reason of its own, with that
reason and its work; and the claims whose reason is that their unit is not built, listed together as one line of ids
under that reason, with no work.

    python3.14 -I -B tools/read_verdict.py --out DIR [--claim OBLIGATION] [--full]

DIR is the folder a `assure-kernel check` wrote claims.json, answer.json and facts.json into. With --claim only that
obligation's claim is printed, whole, with its chain, whatever its word and its reason; where the documents hold no
claim of that obligation it prints one line that says so and ends 1. It reads those three files and nothing else,
decides nothing and changes nothing. Under a claim it prints, where the document holds them, its basis (a theorem or
a judgement), its theorem's name and file, each limit of what its requirement covers (the member `limits`) as a
"limit" line with its work, each thing the claim lists as not proved with its work, and each stated item: the
limits, one line an item and no header, directly before the first "not proved" line. Under a decided claim, for a
premise whose entry carries the ledger row's `limit_items`, it prints each of those items, its text as a "does not
establish" line and its work as a "work" line, in the entry's order, and not the record's list of what the footing
does not establish; for any other premise, the record's list. An item that is a pointer (exactly `shared`, an id) is
printed as the item it points at, the two texts of the item of the document's `shared_limits` that has that id, in
the same two lines. Under a claim that is not decided (it prints a premise
there where the claim carries `premise_ids`), for every premise, an entry that carries `limit_items` among them, it
prints the record's list and none of the items.

Under a premise whose entry carries `label` (the claims word writes it on a premise that meets the floor at the
genesis grade, footed by its authors alone) it prints that sentence as a "label" line, the FIRST line under the
premise, before its footing, so that a holds that rests on such a premise says so before anything else of it. The
sentence is the document's own; an entry without the member has no such line.

Under a disproven claim, after its basis and its theorem and before its limits and what is not proved, it prints the
claim's `counterexample` where the document holds one: one "decided by" line for each of its `facts`, in the
document's order, the fact's kind and values as the claims document wrote them, printed as a fact of the chain is;
where a fact's `values` is null, its kind, "no values written" and its id; and where `cut` is true, one more line
with the document's `count` and how many are printed. Where the claim's `counterexample_absent` is not null it
prints one line with that word. It names no deciding fact of its own finding: a claim without those members has no
such line.

Where the claims document carries `record_findings` (a record of these facts whose word differs from the answer's),
it prints, after every claim and the lines of ids, one blank line and then one "record finding" line a finding, in
the document's order: the obligation, the record's word, the answer's word and the record's facts sum; with --claim,
only that obligation's. A document without the member prints no such line.

Where a claim carries a `reading` (the claims word copies it from a reading grades document) and a basis, the basis
line carries the reading's grade beside the basis, "basis: theorem (reading: read)", so that no basis is printed
without the grade of the reading it stands on. A claim its reading turned (reason `reading_below_asked` or
`read_back_unchecked`) is printed with the engine's word as read beside why it is held back, on its word line:
"OB: not established (as read: WORD); reading GRADE: WORK", WORD its `answer_word`, GRADE its reading's grade and
WORK its work's texts joined by "; "; its work line joins the same texts so. Directly below the word line, a decided
claim whose reading grade is `read_back`, and any claim turned for `reading_below_asked` or `read_back_unchecked`,
prints "  read as: SENTENCE" from the claim's `reading.printed` where that sentence is non-empty (and no such line
where it is empty). Every other claim prints as it did. Where the claims document carries
`lines_unread`, one "lines unread" line follows the release line: the sums, or "none" where the list is empty; a
document without the member prints no such line.

Where the claims document carries `premise_floor`, assumed-interpreter counts (`holds_on_assumed_interpreter`,
`disproven_on_assumed_interpreter`), or assumed-code counts (`holds_on_assumed_code`, `disproven_on_assumed_code`,
`assumed_code`), the count line prints those assumed counts apart (never folded into `holds` or `disproven`), prints
the count of claims carrying code-assumption items when `assumed_code` stands in `counts`, and prints the premise floor
on the same line. A claim whose word is `holds_on_assumed_interpreter`, `disproven_on_assumed_interpreter`,
`holds_on_assumed_code`, or `disproven_on_assumed_code` is treated as decided: its `limit_items` and `rests on:` chain
are printed, and on `disproven_on_assumed_interpreter` or `disproven_on_assumed_code` its deciding facts
(`counterexample` / `counterexample_absent`) are printed as on `disproven`. Where a decided claim carries an `assumed`
object, its "assumed" line (subject, release or `none`, grade, and the files it was read from or that no repository
file stated a release, plus `not looked at:` when non-empty) is printed first directly beneath the claim's word line;
where an undecided claim carries an `assumed` object, the same line prints under "not assumed" without the grade. Where
a claim carries an `assumed_code` list (or reads `holds_on_assumed_code`, `disproven_on_assumed_code`, or
`assumed_code_not_read`), its word line carries the plain display sentence beside the raw word (singular for one code
item, plural for multiple code items, and tailored when `premise_floor` is omitted), and each code item prints beneath
it (after any interpreter `assumed` / `not assumed` lines) under "Code assumptions:" on a decided claim or
"Code assumptions (not admitted):" on an undecided claim, ordering `subject` items before `surroundings`, with
"Assumption name", "What the assumption concerns", "What this answer assumes" (on a decided claim) or
"Condition to establish" (on an undecided claim), "Evidence level" (on a decided claim), "Why this assumption is listed"
(explaining `decider`, `no_deciders_written`, `walk_bound`, and `no_fact_reached`), "Locations" ("File ..., Line ..."),
and the full `On Enterprise: ...` closer.

Every verdict word, basis, reason, work, sentence, id, kind and value it prints is the documents' own; the labels
around them ("release in use", "premise floor", "holds on assumed interpreter", "disproven on assumed interpreter",
"holds on assumed code", "disproven on assumed code", "claims with code assumptions, including claims also listed under
another result", "assumed", "not assumed", "Code assumptions", "Assumption name", "What the assumption concerns",
"What this answer assumes", "Condition to establish", "Evidence level", "Why this assumption is listed", "Locations",
"not looked at", "meets the floor", "does not establish", "not proved", "limit", "decided by", "rests on",
"not in these documents", "record finding" and the like) are this tool's and fixed.

A text from a document is printed with these characters written as a visible escape, \\xNN or \\uNNNN, and no
others: U+0000 to U+001F, U+007F, U+0080 to U+009F, U+200E, U+200F, U+2028, U+2029, U+202A to U+202E and U+2066 to
U+2069 (the control characters of both ranges, the line and paragraph separators, and the marks and overrides that
change the order a line is read in). A character the terminal's encoding cannot write is written as an escape by
the output stream. A stated item is printed as its JSON text with keys sorted, in which a quote mark, a backslash
and a control character are written in JSON's own way, and that text is passed through the same escape. Values are
written by the JSON writer in its default form, which escapes every character outside U+0020 to U+007E (U+007F
among them), and the text it writes is then passed through the same escape as every other.

The whole print is made before any of it is written. A file that is absent or is not JSON, or a document in which a
member this tool reads is not of the form a check writes, ends in one line on standard error and exit 2, with
nothing printed. Of the limits it holds every member exactly, before anything is printed: each premise entry's
`limit_items`, where it stands, is a list, not empty, each item an object of exactly `not_established` and `work`,
each a text, or of exactly `shared`, 64 lowercase hex, an id the document's `shared_limits` holds; and
`shared_limits`, where it stands, is a list, not empty, each item an object of exactly `id` (64 lowercase hex, none
twice), `not_established` and `work`, each a text. Any other form, a pointer whose id the document does not hold
among them, is a document not of the form a check writes: refused, exit 2, nothing printed. Of `assumed_code`, where it
stands, it refuses a plain `holds` or plain `disproven` claim carrying it, and holds every item to its exact seven keys
(`class`, `kind`, `sentence`, `places`, `closer`, `grade`, `bearing`) and every place to its exact two keys (`path`,
`line`). Other objects it holds only as far as it reads them. Exit 0: the verdict was printed. Stdlib only.
"""
import json
import os
import re
import sys

ESCAPED = set(range(0x00, 0x20)) | {0x7f} | set(range(0x80, 0xa0)) | {0x200e, 0x200f, 0x2028, 0x2029} | set(
    range(0x202a, 0x202f)) | set(range(0x2066, 0x206a))


def shown(text) -> str:
    """A document's text for the terminal: each character of ESCAPED as \\xNN (below U+0100) or \\uNNNN."""
    return "".join(("\\x%02x" % ord(ch) if ord(ch) < 0x100 else "\\u%04x" % ord(ch)) if ord(ch) in ESCAPED else ch
                   for ch in str(text))


HEX64 = re.compile(r"[0-9a-f]{64}")
LIMIT_PARTS, POINTER, SHARED_ITEM = {"not_established", "work"}, {"shared"}, {"id", "not_established", "work"}
ASSUMED_CODE_ITEM = {"class", "kind", "sentence", "places", "closer", "grade", "bearing"}
ASSUMED_CODE_PLACE = {"path", "line"}
HOLDS_ASSUMED = "holds_on_assumed_interpreter"
DISPROVEN_ASSUMED = "disproven_on_assumed_interpreter"
HOLDS_ASSUMED_CODE = "holds_on_assumed_code"
DISPROVEN_ASSUMED_CODE = "disproven_on_assumed_code"
PLAIN_DECIDED_WORDS = ("holds", "disproven")
DECIDED_WORDS = ("holds", "disproven", HOLDS_ASSUMED, DISPROVEN_ASSUMED, HOLDS_ASSUMED_CODE, DISPROVEN_ASSUMED_CODE)
DISPROVEN_WORDS = ("disproven", DISPROVEN_ASSUMED, DISPROVEN_ASSUMED_CODE)
CODE_ASSUMED_KINDS = ("subject", "surroundings")
CODE_KIND_TEXT = {
    "subject": "The code the claim is about",
    "surroundings": "Other code that could change the answer",
}
BEARING_TEXT = {
    "decider": "The analysis traced this location to a fact or intermediate answer used by the claim.",
    "no_deciders_written": (
        "The record is missing a dependency list, so the analysis included all recorded code assumptions."
    ),
    "walk_bound": (
        "The dependency trace reached its limit, so the analysis included all recorded code assumptions."
    ),
    "no_fact_reached": (
        "The trace ended without reaching a deciding fact, so the analysis included all recorded code assumptions."
    ),
}


def int_held(value, label):
    """Hold a count value to an exact non-boolean integer, else ValueError."""
    if not isinstance(value, int) or isinstance(value, bool):
        raise ValueError("%s is not an integer" % label)
    return value


def assumed_held(claims):
    """Hold premise_floor, assumed counts and each claim's assumed/assumed_code members before anything is printed."""
    floor = claims.get("premise_floor")
    if floor is not None and not isinstance(floor, str):
        raise ValueError("premise_floor is not a string")
    counts = claims["counts"]
    for key in (HOLDS_ASSUMED, DISPROVEN_ASSUMED, HOLDS_ASSUMED_CODE, DISPROVEN_ASSUMED_CODE, "assumed_code"):
        if key in counts:
            int_held(counts[key], key)
    for claim in claims["claims"]:
        a = claim.get("assumed")
        if a is not None:
            if not isinstance(a, dict):
                raise ValueError("assumed is not an object")
            for key in ("subject", "grade", "basis"):
                if not isinstance(a.get(key), str):
                    raise ValueError("assumed.%s is not a string" % key)
            if a.get("text") is not None and not isinstance(a.get("text"), str):
                raise ValueError("assumed.text is not a string or null")
            files = a.get("files")
            if not isinstance(files, list):
                raise ValueError("assumed.files is not a list")
            for item in files:
                if not (isinstance(item, dict) and isinstance(item.get("path"), str)
                        and (item.get("set") is None or isinstance(item.get("set"), str))):
                    raise ValueError("an assumed.files item is off its form")
            not_looked = a.get("not_looked_at")
            if not_looked is not None:
                if not isinstance(not_looked, list):
                    raise ValueError("assumed.not_looked_at is not a list")
                for item in not_looked:
                    if not (isinstance(item, dict) and isinstance(item.get("kind"), str)
                            and isinstance(item.get("place"), str)):
                        raise ValueError("an assumed.not_looked_at item is off its form")
        ac = claim.get("assumed_code")
        if ac is not None:
            if claim.get("word") in PLAIN_DECIDED_WORDS:
                raise ValueError("plain %s claim carries assumed_code" % claim["word"])
            if not (isinstance(ac, list) and ac):
                raise ValueError("assumed_code is not a non-empty list")
            for item in ac:
                if not (isinstance(item, dict) and set(item) == ASSUMED_CODE_ITEM):
                    raise ValueError("an assumed_code item is off its exact form")
                for key in ("class", "sentence", "closer", "grade", "bearing"):
                    val = item.get(key)
                    if not (isinstance(val, str) and val):
                        raise ValueError("assumed_code.%s is not a non-empty string" % key)
                if item.get("kind") not in CODE_ASSUMED_KINDS:
                    raise ValueError("assumed_code.kind is not subject or surroundings")
                places = item.get("places")
                if not (isinstance(places, list) and places):
                    raise ValueError("assumed_code.places is not a non-empty list")
                for place in places:
                    if not (isinstance(place, dict) and set(place) == ASSUMED_CODE_PLACE
                            and isinstance(place.get("path"), str) and place["path"]):
                        raise ValueError("an assumed_code.places item is off its exact form")
                    line = int_held(place.get("line"), "assumed_code.places.line")
                    if line < 0:
                        raise ValueError("assumed_code.places.line is negative")
        for key in ("premise", "act"):
            val = claim.get(key)
            if val is not None and not (isinstance(val, str) and val):
                raise ValueError("claim.%s is not a non-empty string" % key)


def claim_word_line(claim, floor=None):
    """Render one claim's obligation and word line, adding the display sentence for code-assumption outcomes."""
    ob, word = shown(claim["obligation_id"]), shown(claim["word"])
    code_items = claim.get("assumed_code")
    has_code = code_items is not None
    many = has_code and len(code_items) > 1
    reason = claim.get("reason")
    if word == HOLDS_ASSUMED_CODE:
        if many:
            return "%s: %s -- Holds if all the code assumptions below are true." % (ob, word)
        return "%s: %s -- Holds if the code assumption below is true." % (ob, word)
    if word == DISPROVEN_ASSUMED_CODE:
        if many:
            return "%s: %s -- Disproven if all the code assumptions below are true." % (ob, word)
        return "%s: %s -- Disproven if the code assumption below is true." % (ob, word)
    if word == HOLDS_ASSUMED and has_code:
        if many:
            return "%s: %s -- Holds if the interpreter assumption and all the code assumptions below are true." % (
                ob, word)
        return "%s: %s -- Holds if both the interpreter and code assumptions below are true." % (ob, word)
    if word == DISPROVEN_ASSUMED and has_code:
        if many:
            return "%s: %s -- Disproven if the interpreter assumption and all the code assumptions below are true." % (
                ob, word)
        return "%s: %s -- Disproven if both the interpreter and code assumptions below are true." % (ob, word)
    if word == "not_established" and reason == "assumed_code_not_read":
        if floor is None:
            if many:
                return "%s: %s -- Not established. This claim requires all the code assumptions below. Select the general floor to see the conditional result." % (
                    ob, word)
            return "%s: %s -- Not established. This claim requires the code assumption below. Select the general floor to see the conditional result." % (
                ob, word)
        if many:
            floor_name = "the strict floor" if floor == "strict" else "this floor"
            return "%s: %s -- Not established. This claim depends on the code assumptions below, which %s does not admit." % (
                ob, word, floor_name)
        return "%s: %s -- Not established. This claim depends on the code assumption below, which this floor does not admit." % (
            ob, word)
    if word == "not_established" and reason == "interpreter_not_stated" and has_code:
        if many:
            return "%s: %s -- Not established. State the interpreter release and resolve each code assumption listed below." % (
                ob, word)
        return "%s: %s -- Not established. State the interpreter release and resolve the code assumption listed below." % (
            ob, word)
    return "%s: %s" % (ob, word)


def assumed_code_lines(items, decided):
    """Render lines for one claim's held assumed_code items, subject before surroundings."""
    ordered = [i for i in items if i["kind"] == "subject"] + [i for i in items if i["kind"] != "subject"]
    lines = ["  Code assumptions:" if decided else "  Code assumptions (not admitted):"]
    sentence_label = "What this answer assumes" if decided else "Condition to establish"
    for item in ordered:
        lines.append("    - Assumption name: %s" % shown(item["class"]))
        lines.append("      What the assumption concerns: %s (%s)" % (
            CODE_KIND_TEXT[item["kind"]], shown(item["kind"])))
        lines.append("      %s: %s" % (sentence_label, shown(item["sentence"])))
        if decided:
            lines.append("      Evidence level: %s" % shown(item["grade"]))
        bearing_note = BEARING_TEXT.get(item["bearing"])
        if bearing_note is not None:
            lines.append("      Why this assumption is listed: %s (%s)" % (bearing_note, shown(item["bearing"])))
        else:
            lines.append("      Why this assumption is listed: %s" % shown(item["bearing"]))
        locs = ", ".join("File %s, Line %d" % (shown(p["path"]), p["line"]) for p in item["places"])
        lines.append("      Locations: %s" % locs)
        lines.append("      %s" % shown(item["closer"]))
    return lines


def assumed_lines(assumed, decided):
    """Render the lines for one claim's held assumed object."""
    val = shown(assumed["text"]) if assumed["text"] is not None else "none"
    if assumed["files"]:
        parts = [
            "%s [%s]" % (shown(f["path"]), shown(f["set"]) if f["set"] is not None else "not read")
            for f in assumed["files"]
        ]
        source = "from files: %s" % ", ".join(parts)
    else:
        source = "no repository file stated a release"
    if decided:
        lines = ["  assumed: %s = %s (grade: %s; %s)" % (
            shown(assumed["subject"]), val, shown(assumed["grade"]), source)]
    else:
        lines = ["  not assumed: %s = %s (%s)" % (
            shown(assumed["subject"]), val, source)]
    if assumed.get("not_looked_at"):
        missed = ["%s at %s" % (shown(x["kind"]), shown(x["place"])) for x in assumed["not_looked_at"]]
        lines.append("    not looked at: %s" % ", ".join(missed))
    return lines


def limits_held(claims):
    """The document's shared items by id, every limit item and shared item held to its exact form first; a form off
    it, a shared id twice or a pointer naming no shared item raises ValueError (refused: exit 2, nothing printed)."""
    shared = {}
    if "shared_limits" in claims:
        items = claims["shared_limits"]
        if not (isinstance(items, list) and items):
            raise ValueError("shared_limits is not a list of shared items, not empty")
        for s in items:
            if not (isinstance(s, dict) and set(s) == SHARED_ITEM and isinstance(s["id"], str) and HEX64.fullmatch(s["id"])
                    and all(isinstance(s[k], str) for k in LIMIT_PARTS)):
                raise ValueError("a shared item off its form")
            if s["id"] in shared:
                raise ValueError("a shared id twice")
            shared[s["id"]] = s
    for p in claims["premises"]:
        if "limit_items" not in p:
            continue
        items = p["limit_items"]
        if not (isinstance(items, list) and items):
            raise ValueError("limit_items is not a list of limit items, not empty")
        for item in items:
            if isinstance(item, dict) and set(item) == LIMIT_PARTS and all(isinstance(item[k], str) for k in LIMIT_PARTS):
                continue
            if isinstance(item, dict) and set(item) == POINTER and isinstance(item["shared"], str) and item["shared"] in shared:
                continue
            raise ValueError("a limit item off its form, or a pointer naming no shared item of the document")
    return shared


def render(folder, only, full=False):
    """The lines of the print, and whether a claim was printed; raises on a document off form."""
    def load(name):
        with open(os.path.join(folder, name), encoding="utf-8") as handle:
            return json.load(handle)

    claims, answer, facts = load("claims.json"), load("answer.json"), load("facts.json")
    by_id = {f["id"]: f for f in answer["facts"]}
    by_id.update({f["id"]: f for f in facts if "id" in f})
    premises = {p["id"]: p for p in claims["premises"]}
    shared = limits_held(claims)   # a pointer's texts, by the item's id; every limit form held before any print
    assumed_held(claims)           # premise_floor, assumed counts and each claim's assumed object held before any print
    counts = claims["counts"]
    out = []
    if only is None:
        if HOLDS_ASSUMED_CODE in counts or DISPROVEN_ASSUMED_CODE in counts:
            head = (
                "profile %s: %d claims; holds %d, disproven %d, "
                "holds on assumed interpreter %d, disproven on assumed interpreter %d, "
                "holds on assumed code %d, disproven on assumed code %d, not established %d"
            ) % (
                shown(claims["profile_id"]), counts["claims"], counts["holds"], counts["disproven"],
                counts.get(HOLDS_ASSUMED, 0), counts.get(DISPROVEN_ASSUMED, 0),
                counts.get(HOLDS_ASSUMED_CODE, 0), counts.get(DISPROVEN_ASSUMED_CODE, 0),
                counts["not_established"],
            )
        elif HOLDS_ASSUMED in counts or DISPROVEN_ASSUMED in counts:
            head = (
                "profile %s: %d claims; holds %d, disproven %d, "
                "holds on assumed interpreter %d, disproven on assumed interpreter %d, not established %d"
            ) % (
                shown(claims["profile_id"]), counts["claims"], counts["holds"], counts["disproven"],
                counts.get(HOLDS_ASSUMED, 0), counts.get(DISPROVEN_ASSUMED, 0), counts["not_established"],
            )
        else:
            head = "profile %s: %d claims; holds %d, disproven %d, not established %d" % (
                shown(claims["profile_id"]), counts["claims"], counts["holds"], counts["disproven"],
                counts["not_established"])
        if "assumed_code" in counts:
            head = "%s; claims with code assumptions, including claims also listed under another result: %d" % (
                head, counts["assumed_code"])
        if claims.get("premise_floor") is not None:
            head = "%s; premise floor: %s" % (head, shown(claims["premise_floor"]))
        out.append(head)
        held = claims.get("releases_in_use")
        out.append("release in use: %s" % (", ".join(shown(r) for r in held) if held else "none held"))
        if "lines_unread" in claims:
            unread = claims["lines_unread"]
            out.append("lines unread: %s" % (", ".join(shown(s) for s in unread) if unread else "none"))

    def kind_and_values(fact):
        values = ", ".join("%s=%s" % (shown(k), shown(json.dumps(v))) for k, v in sorted(fact["values"].items())
                           if v is not None)
        return "%s  [%s]" % (shown(fact["kind"]), values)

    def is_no_case_fact(ident):
        fact = by_id.get(ident)
        if not isinstance(fact, dict):
            return False
        vals = fact.get("values")
        return isinstance(vals, dict) and (vals.get("word") == "no_case" or vals.get("reason_ref") == "no_case")

    def chain(ident, depth, seen):
        fact = by_id.get(ident)
        if fact is None:
            out.append("%s- %s (not in these documents)" % ("  " * depth, shown(ident)))
            return
        out.append("%s- %s" % ("  " * depth, kind_and_values(fact)))
        if ident in seen:
            return
        seen.add(ident)
        omitted = 0
        for e in fact.get("evidence") or []:
            if not full and is_no_case_fact(e["id"]):
                omitted += 1
                continue
            chain(e["id"], depth + 1, seen)
        if omitted:
            out.append("%s- (%d no_case facts omitted; pass --full to show all)" % ("  " * (depth + 1), omitted))

    quiet, printed = {}, False
    for claim in claims["claims"]:
        if only is not None and claim["obligation_id"] != only:
            continue
        printed = True
        decided = claim["word"] in DECIDED_WORDS
        if not decided and only is None and not full and claim.get("reason") in ("unit_not_built", "no_case"):
            quiet.setdefault(claim["reason"], []).append(claim["obligation_id"])
            continue
        if out:
            out.append("")
        reading = claim.get("reading")

        def joined(v):
            # a work that is a list of texts (a claim its reading turned): the texts joined by "; "
            return "; ".join(shown(t) for t in v) if isinstance(v, list) else shown(v)
        if reading is not None and claim.get("reason") in ("reading_below_asked", "read_back_unchecked"):
            out.append("%s: not established (as read: %s); reading %s: %s" % (
                shown(claim["obligation_id"]), shown(claim["answer_word"]), shown(reading["grade"]),
                joined(claim["work"])))
        else:
            out.append(claim_word_line(claim, claims.get("premise_floor")))
        if reading is not None and (
            (decided and reading.get("grade") == "read_back")
            or claim.get("reason") in ("reading_below_asked", "read_back_unchecked")
        ):
            printed_sentence = reading.get("printed")
            if isinstance(printed_sentence, str) and printed_sentence:
                out.append("  read as: %s" % shown(printed_sentence))
        if claim.get("assumed") is not None:
            out.extend(assumed_lines(claim["assumed"], decided))
        if claim.get("assumed_code") is not None:
            out.extend(assumed_code_lines(claim["assumed_code"], decided))
        elif claim.get("premise") is not None or claim.get("act") is not None:
            out.append("  Code assumption:" if decided else "  Code assumption (not admitted):")
            if claim.get("premise") is not None:
                out.append("    What this answer assumes: %s" % shown(claim["premise"]))
            if claim.get("act") is not None:
                out.append("    %s" % shown(claim["act"]))
        if not decided and claim.get("gaps"):
            places = []
            for gid in claim["gaps"]:
                gf = by_id.get(gid)
                if not isinstance(gf, dict):
                    continue
                vals = gf.get("values") or {}
                construct = vals.get("construct")
                fpath = vals.get("path")
                fline = vals.get("line")
                loc = None
                if isinstance(fpath, str) and fpath:
                    if isinstance(fline, int) and not isinstance(fline, bool):
                        loc = "File %s, Line %d" % (shown(fpath), fline)
                    else:
                        loc = shown(fpath)
                if loc and isinstance(construct, str) and construct:
                    places.append("%s (%s)" % (loc, shown(construct)))
                elif loc:
                    places.append(loc)
                elif isinstance(construct, str) and construct:
                    places.append(shown(construct))
            if places:
                out.append("  unread places: %s" % "; ".join(places))
        for key in ("basis", "reason", "answer_word", "work"):
            if claim.get(key) is not None:
                if key == "basis" and reading is not None:
                    out.append("  basis: %s (reading: %s)" % (shown(claim["basis"]), shown(reading["grade"])))
                else:
                    out.append("  %s: %s" % (key, joined(claim[key])))
        theorem = claim.get("theorem")
        if isinstance(theorem, dict):
            out.append("  theorem: %s in %s" % (shown(theorem["name"]), shown(theorem["file"])))
        elif theorem is not None:
            out.append("  theorem: %s" % shown(theorem))
        if claim["word"] in DISPROVEN_WORDS:
            # the facts the claims document names as having decided the word; this tool finds none itself
            witness = claim.get("counterexample")
            if witness is not None:
                for fact in witness["facts"]:
                    if fact["values"] is None:
                        out.append("  decided by: %s  [no values written] (%s)" % (
                            shown(fact["kind"]), shown(fact["id"])))
                    else:
                        out.append("  decided by: %s" % kind_and_values(fact))
                if witness["cut"]:
                    out.append("  decided by: %d deciding facts in all; the first %d are printed" % (
                        witness["count"], len(witness["facts"])))
            if claim.get("counterexample_absent") is not None:
                out.append("  decided by: not named in these documents (%s)" % shown(claim["counterexample_absent"]))
        for item in claim.get("limits") or []:
            # the limits of what the claim's requirement covers, where the document holds them
            out.append("  limit: %s" % shown(item["what"]))
            out.append("    work: %s" % shown(item["work"]))
        for item in claim.get("unproved") or []:
            out.append("  not proved: %s" % shown(item["what"]))
            out.append("    work: %s" % shown(item["work"]))
        for item in claim.get("stated") or []:
            out.append("  stated: %s" % shown(json.dumps(item, sort_keys=True, ensure_ascii=False)))
        for pid in claim.get("premise_ids") or []:
            p = premises.get(pid)
            if p is None:
                out.append("  premise %s (not printed)" % shown(pid))
                continue
            foot = p.get("footing") or {}
            out.append("  premise %s" % shown(pid))
            if p.get("label") is not None:
                # a premise footed at the genesis grade: the document's own sentence, printed first
                out.append("    label: %s" % shown(p["label"]))
            out.append("    footing: %s at %s; meets the floor: %s (%s)" % (
                shown(foot.get("kind")), ", ".join(shown(r) for r in foot.get("releases") or []) or "no release",
                shown(p["meets_floor"]), shown(p["why"])))
            if p.get("work"):
                out.append("    work: %s" % shown(p["work"]))
            if decided and "limit_items" in p:
                # the ledger row's own limit items, where the entry carries them: each its text and its work
                for item in p["limit_items"]:
                    if set(item) == POINTER:   # a pointer: the texts of the shared item it names (held above)
                        item = shared[item["shared"]]
                    out.append("    does not establish: %s" % shown(item["not_established"]))
                    out.append("    work: %s" % shown(item["work"]))
            else:
                for item in foot.get("not_established") or []:
                    out.append("    does not establish: %s" % shown(item))
        if claim.get("answer_ref") and (decided or only is not None):
            out.append("  rests on:")
            chain(claim["answer_ref"], 2, set())
    for reason, ids in quiet.items():
        if out:
            out.append("")
        out.append("not established, %s (%d): %s" % (shown(reason), len(ids), ", ".join(shown(i) for i in ids)))
    found = [f for f in claims.get("record_findings") or [] if only is None or f["obligation_id"] == only]
    if found and out:
        out.append("")
    for f in found:
        # a model-word record of these facts whose word differs from the answer's: the document's own four members, one line
        out.append("record finding: %s: the record's word %s, the answer's word %s (facts_sha256 %s)" % (
            shown(f["obligation_id"]), shown(f["record_word"]), shown(f["answer_word"]), shown(f["facts_sha256"])))
    return out, printed


def main(argv):
    opts = {}
    full = False
    i = 0
    bad = False
    while i < len(argv):
        if argv[i] == "--full":
            if full:
                bad = True
                break
            full = True
            i += 1
        elif argv[i] in ("--out", "--claim") and i + 1 < len(argv) and argv[i] not in opts:
            opts[argv[i]] = argv[i + 1]
            i += 2
        else:
            bad = True
            break
    if bad or "--out" not in opts:
        print("usage: read_verdict.py --out DIR [--claim OBLIGATION] [--full]", file=sys.stderr)
        return 2
    only = opts.get("--claim")
    sys.stdout.reconfigure(errors="backslashreplace")
    try:
        out, printed = render(opts["--out"], only, full=full)
    except (OSError, ValueError, KeyError, TypeError, AttributeError, RecursionError) as fault:
        print("read_verdict: %s: cannot be read as a check's documents (%s)" % (
            shown(opts["--out"]), type(fault).__name__), file=sys.stderr)
        return 2
    if only is not None and not printed:
        print("the documents hold no claim of the obligation %s" % shown(only))
        return 1
    print("\n".join(out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
