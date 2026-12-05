#!/usr/bin/env python3
"""A HOLDS RESTS ON A PREMISE: a judge of every profile's claims table against the words its rules can write.

    python3 -I -B ci/tools/holds_premise.py --repo HEAD [--base BASE] [--answers ANSWER.json ...] [--out REPORT.json]

THE STATIC GATE. It reads the tree's files as data and starts no program: no kernel, no tool of the tree. The
kernel's own words of a round, written by the kernel and held to each line's derived set, are held by the kernel
step of this gate (ci/tools/holds_premise_kernel.py, which imports this file; this file imports no file of the tree),
not by this tool; --answers below judges only an answer document handed by hand. The comparison of a word with a
line's set is one generator (`answer_words`) that --answers and the kernel step both call: --answers reads every fact
that fits, as it always has; the kernel step reads a line's answer as the kernel does.

HEAD (and BASE) is a tree's root; every folder under its kernel/profiles that holds a CLAIMS-TABLE.json is a profile
folder (a link is never followed), and its rules are the RULES.json of each folder directly inside it (its groups).
A HEAD whose kernel/profiles is absent, no folder or a link is a setup line (the report written, exit 2); with
--base, a profile the base holds and the head lacks is printed, `holds_premise listing: profile NAME: held by the
base, not by the head`, and the exit does not move.

THE WORDS A LINE'S RULE CAN WRITE. For each built line (its `answer_kind` a text) the chain is the rule named by
`answer_rule`, EVERY other rule of the profile whose `emit` is the line's answer kind unless its stamp gives
`obligation` a literal that is another id, and every rule that writes a kind one of those reads (its `input_kind` and
its bindings' kinds), to the end of the chain. Why every emitter of the kind: the kernel reads a line's answer as the
one fact of the line's answer kind whose `values.obligation` is the line's id, whoever wrote it
(kernel/src/claims.rs:1808-1813 `answers_of`, and :1833-1837 in `read_answer`, where `answer_rule` is read only
where no such fact is found), and `obligation` need not be a stamp: an O14 row copies every value key of its group
into its answer (kernel/src/eval/each.rs:303-309, `copied_keys`, before the stamp's literals). A copied key's value is
a fact's, so it cannot be ruled out from the rule files alone; the larger set is taken, on the conservative side: a
rule that emits the kind with `obligation` a copied key, with no stamp of it, or with this id's literal, enters. A
rule stays out only where EVERY stamp entry named `obligation` is a literal that is another id (at least one such
entry): a stamp field that is also a key of the row is refused by the load (kernel/src/eval/admit.rs:519-520,
`StampKeyed`), and an answer copies only fields of the row's key (kernel/src/eval/each.rs:74-76, `value_keys`); so a
row that stamps `obligation` copies none, and its answer carries the stamp's literal. A rule of another operation
that emits the answer kind enters too, and is met by the setup error below (an operation this tool does not read).
Each rule is a row of O14 (kernel/src/eval/each.rs): a group's word is the `reason_ref` of the firing row met by a
known member, or `no_case` where the group has no member and every agreeing expected entry read its relation whole
and empty. So a rule can write the `reason_ref` of each row of its table, and `no_case` where its `expects` is not
empty; a row one of whose `when` tests is a `literal` (or `member`) test of the field `word` over a kind that only
rules of the profile write is set aside where no rule that writes that kind can write that word (or a word of the
set), since a fact of a kind the evaluator writes is never taken from a document (kernel/src/eval/values.rs, a fact
of an evaluator kind is refused) and an O14 row never writes a fact-maker's kind (kernel/src/eval/admit.rs,
who_writes); where NO rule of the profile writes the kind, no test is set aside. No membership's fill can carry a
field named `word` onto a fact such a row reads: the fills are made once, before any row runs, over the facts read
from the document (kernel/src/eval/run.rs:683-685, `read_facts` then `lookup::fill`), and `with_fills`
(run.rs:470-478) adds each to the fact at its own place in that list, so a fill lands only on a fact of the document;
the facts rows write are added after (run.rs:810) and carry none. A fold's relation is of a kind an O14 row emits, so
of no fact-maker's kind (admit.rs:258-262), so either a kind the evaluator writes, which a document never holds
(values.rs:325-327), or a kind no file declares, which a document never holds either (run.rs:262-264): no fact of a
fold's relation is a fact of the document, and none carries a fill. The line's derived words are the words of every
rule of its chain. They may be more than the kernel ever writes; they are never fewer.
EVERY WORD IS READ THROUGH THE TABLE's OWN `word_readings` (kernel/src/claims.rs `read_fact`, which reads a known
answer's word by that member alone); a word it does not list (the table's `no_case` word, which the kernel's load
refuses to see listed there, among them) is of another reading. No word is set aside by its name: a table that reads
`vacuous` as holds is judged as any table that reads a word as holds. A rule whose operation is not O14, a parameter,
table row or test of a form this tool does not read, a line whose answer rule no group holds, two rules of one id,
or a chain that reads itself is a SETUP ERROR naming the profile, the rule and the row: never passed over. A file of
any other form this tool does not read is one setup line naming the fault's kind, exit 2: never a traceback.

THE THREE REFUSALS, read from HEAD alone, each naming the profile, the line's id and the word:
  holds-rests-on-no-premise      a derived word reads holds, `premise_ids` is empty and the line names no theorem.
                                 A theorem is named where `theorem` is of the form the kernel's load holds
                                 (kernel/src/claims.rs:1020-1036, `load_theorem`): an object of exactly `file` (a tree
                                 path, one line), `name` (one line) and `statement_sha256` (64 lower-case hex). A line
                                 that names a theorem and no premise passes: its holds rests on the theorem. Any other
                                 non-null `theorem` names none (the kernel refuses that table; a holds rests on nothing).
  disproven-rests-on-no-premise  a derived word reads disproven and `disproven_premise_ids` is empty.
  rests-on-nothing-off-form      `disproven_rests_on_nothing` is a text not of the one form below.
  rests-on-nothing-counts        it is of the form, and its id, counts or list are not the derived ones, or a derived
                                 word reads disproven.
A word that reads not established, or that the table does not list, carries no premise rule.

THE ONE FORM of `disproven_rests_on_nothing` (N the derived words, H those that read holds, E those that read not
established, O those of another reading, listed by name in byte order, joined by ", "; "reads" and "is" where the
count is 1, "read" and "are" otherwise; the parenthesis absent where O is 0; ID the line's obligation id):
  No row of this rule set writes, for this requirement or a part of it, a word whose reading is disproven: of the N
  words those rows write, H reads holds, E read not established and O are of another reading (W, W read none); so
  ID answers no disproven, and a disproven of it rests on no premise.
(one line, one space at each break above).

THE LISTING, read from BASE and HEAD (only where --base is given): every built line of HEAD whose deciding rows moved
(a row of its chain whose word the table reads holds or disproven: added, removed, or its `when` or word changed; a
row is its rule's id, its word and its tests, so a change of rank alone is no move) while its `premise_ids` and
`disproven_premise_ids` are the base's and every ledger entry they name (premises/PREMISES.json, by `id`) is the
base's, byte for byte as canonical JSON: printed by profile and id with the count of such rows. A move among words of
other readings alone is not listed.

TEXTS TAKEN FROM A FILE (ids, words, profile names) are printed through one function, `shown`: each byte outside
printable ASCII is written \\xHH (and a backslash \\\\), so no text of a file begins a line this tool did not write.

TWO OUTPUTS, ONE EXIT RULE. The listing is printed first, at the top, and reads "none" where there is none; it is
never a refusal and never changes the exit. Then the refusals, the setup errors and one count line a profile. Exit 0:
no refusal and no setup error; exit 1: a refusal; exit 2: a setup error (with or without refusals), or a usage fault.

AN ANSWER DOCUMENT BY HAND (--answers, any number): each an object naming its profile by a text `profile_id` or
`profile` and holding `facts`, a list of objects (the kernel's facts, each with `kind` and `values`). Any other form
is one setup line naming the document. Every fact of a built line's answer kind whose `values.obligation` is the
line's id and whose `values.word` is a text is a word read; a word not in that line's derived set is a refusal,
kernel-word-outside-the-set, naming the profile, the line's id and the word. One total line: words read, in the set,
not in the set.

The report (--out) holds the listing, the refusals, the setup errors and the counts; a report that cannot be
written is its own setup line, `holds_premise: setup: the report cannot be written (NAME)`, exit 2. It is for the round alone: no
text of this tool reaches an answer, a claim or anything a customer reads.

THE CLASS ASSUMED (read from HEAD alone). A claims table may carry `assumed_items`, each an item of EXACTLY the seven
keys of ITEM_KEYS below, and `condition_words`, whose entries of the footing assumed or stated name an item by their
`assumed` member; absent reads as none, present and not a list is a setup line naming the profile. Every name read of
a table, a kernel row or a claim is one constant below. THE COUNT PASS: before any rule file is read, the items of
every table are counted in a pass of their own, and on every road that has a tree (the setup roads too; a usage
fault has none) one line is printed,
`holds_premise assumed items: N (PROFILE#ID, ...)`, each item taken or refused (`PROFILE#[i]` where it has no label),
or, where a table could not be read, `holds_premise assumed items: not counted (TABLE not read)`, naming it and
giving no number. Then, on the road that ends with the counts, one line an item: its WORDS (the words of the footing
assumed that name it) and its LINES (each built line whose derived words hold one of them), and the report's
`assumed` holds the same. WITH --base, one listing line for each item of the base that left the table or whose
members moved, never a refusal; the base's items are read for nothing else.
A tree with no item is read as it is today: the judge opens, beyond today's files, ONLY the rows file
ci/spec/G/ROWS.json of a row an item names (G the text before the row id's first `/`, of the form kernel_[a-z0-9_]+)
and that row's claims document, the file ci/spec/G/LABEL.claims.json (LABEL the text after the `/`): the name is
computed from the row id, never taken from a member of the item or of the row. Each file is opened under the head's
checkout with no link on the way, the rows file once a run, read to at most ROWS_FILE_MAX_BYTES (67108864) bytes, the
claims file to at most CLAIMS_FILE_MAX_BYTES (8388608) bytes. THE FILE IS HELD TO THE PIN, THE PIN TO THE KERNEL: the
judge holds the claims file's sha256 and length to the row's own `expect.state_files[NAME]` (NAME from the row's one
`--out {{state}}/NAME`), and the round's kernel rows hold that pin to what the kernel wrote; the file is never the
source of either. A rows file that is no JSON, no list of objects, holds the named id twice, or lies behind a link is
a setup line naming the file; one that cannot be read is one setup line naming it by its tree path, never the host's
(`cannot be read`), as a claims file that cannot be read is `no-document-file` (a git tree carries no mode, so no row
plants either: the rows' README says so). No program starts and no file of the tree is imported: a rows file is read
as data. The args the judge reads are the rows file's own texts.
THE REFUSALS OF AN ITEM, each naming the profile, the item (or [i]) and the detail; none counts an item as a premise:
  assumed-item-with-footing  a key beside the seven (G1: an item or a premise, never both), the key named.
  assumed-item-off-form      an entry no object; `id` no label, 64 lower-case hex (a ledger premise's form) or twice;
                             `class` not the text assumed; a key of the seven absent; `raised_by` not exactly key,
                             value, row with `key` and `row` texts and `value` a text or an integer; `overturned_by`
                             not a list, empty, or an entry not exactly `exception` (one line of printable ASCII, not
                             blank, as `sentence_text`) and `rows` (a list, not empty, of texts); `not_seen` not exactly `text` and `sha256`, both texts; `carried_by`
                             not exactly `row`, a text.
  assumed-naming             a naming entry off form (`off-form`) or naming no item (`W:no-item`); an item no word of
                             the footing assumed names (`no-word`); an item no stated word names (`no-stated-word`) or
                             two or more name (`stated-word-twice`); an item whose LINES are empty (`no-line`); a
                             word that stands in two entries the judge reads, of either footing (`W:word-twice`, once
                             for each item an entry of that word names: one word ties one item).
  assumed-item-as-premise    an item's id written in a built line's `premise_ids` or `disproven_premise_ids`. Those
                             lists are read with the item ids taken out, so such a line is ALSO refused as a holds (or
                             a disproven) on no premise, and counted among the lines with no premise: an item never
                             makes a line premised, and is never reported under the cause of a missing footing.
  assumed-carried-row        ROW:CAUSE for `carried_by.row`: the row does not stand (below); `floor-handed` (its args
                             hand --condition-floor); `not-carried` (no claim of its document, of a line of LINES,
                             carries `condition_footing` assumed with `assumed.id` the item's). CARRIED is the set of
                             obligations that so carry it there. `word-not-shown:W` (below).
  assumed-raising-row        ROW:CAUSE for `raised_by.row`: the row does not stand; `no-declaration` (its one
                             --declaration is no {{tree}}/P with P a file of its overlay holding a JSON object);
                             `declaration-differs` (that object's member `key` is not `value`, as canonical JSON);
                             `names-not-declaration` (its expect pins no names.json in the open whose text has its
                             pin's sum and length and whose `declaration_sha256` is the sha256 of P's overlay bytes:
                             what the judge read is what the kernel took); `no-stated-holds` (no claim of a line of
                             LINES reads holds at `condition_footing` stated with `answer_word` the item's one stated
                             word and a `stated` entry whose `text` is the value's text, an integer in decimal);
                             `not-carried-plus-line` (where it and the carried row both stand: its args are not the
                             carried row's, or its fixture is not the carried row's with the declaration's member
                             `key` added at `value` and nothing else, compared as the rows files write them; held
                             within one rows group: a raising row in another group than the carried row's is this
                             cause, since a base or a manifest is one thing by its name only inside one group).
                             `word-not-shown:W` (below).
  assumed-overturning-row    ROW:CAUSE for each row of each entry: the row does not stand; `row-twice` (the id named
                             already by this item: its carried or raising row, or a row of an entry before);
                             `kind-not-named` (no whole line of its overlay's README.md is the entry's `exception`,
                             byte for byte; the line stands there at least once); `not-overturned` (no ONE obligation
                             of CARRIED that, in this row's document, BOTH reads disproven or not established for a
                             reason of the answer's own, one of OWN_REASONS: gap, answer_word, answer_uncertain,
                             list_withheld, no_case; any other reason, one a later kernel gains among them, is no
                             overturn; AND does not carry the item). `word-not-shown:W` (below).
  word-not-shown             AN ITEM IS SHOWN ONCE FOR EACH ASSUMED WORD THAT NAMES IT. For each such word W, LINES(W)
                             the lines its derived set reaches with W: the carried row shows W where a claim of its
                             document on a line of LINES(W) carries the item; the raising row where its document holds
                             the stated holds on a line of LINES(W); the overturning rows where one overturns an
                             obligation of LINES(W) that the carried row carried. Where no word is shown the causes
                             above stand; where some word is shown and W is not, ROW:word-not-shown:W under the same
                             rule (for the overturning rows, each row that overturned). An item of one word prints as
                             before. A showing is of a word, not a row a word: one document may show two words.
  assumed-not-seen           `empty` (`not_seen.text` is not one line of printable ASCII, not blank, as
                             `sentence_text`) or `sum` (the sha256, lower-case hex, of the decoded text's UTF-8 bytes
                             and nothing added is not `not_seen.sha256`).
A NAMED ROW STANDS where, in order (the first cause found is the one named): its group's rows file holds one object of
that id (`no-row`, also for a group or label off its form); its tool is kernel (`not-kernel`); its args are texts whose
first is check (`not-check`); --profile, --declaration and --out each at most once (`flag-twice`); its --profile is
the item's profile (`other-profile`); one --out {{state}}/NAME (`no-out`); its fixture's `bytes` and `symlinks` hold
neither README.md, the declaration's P nor NAME (`read-file-replaced`), and every key of its fixture's `overlay`,
`bytes` and `symlinks` is a path in one form: parts joined by one `/`, no empty part, no part `.` or `..`, no leading
`/`, no `{{` (`fixture-path-off-form`, tried before `read-file-replaced`, so that compare of a path's text is of the
file the runner lays); its expect's exit is 0 (`exit-not-0`); its claims file stands, through no link and readable
(`no-document-file`), is its pin (`file-not-its-pin`, a file over the bound included; an empty file that is its pin
is read on), is UTF-8 JSON with no key twice, an object whose `claims` is a list of objects each with an
`obligation_id` text and no two of one obligation, as the kernel writes it (`not-claims`), and its `profile_id` is
the item's profile (`other-profile`). --out stands exactly once in every named row; --declaration exactly once in a
raising row (its declaration is read), at most once in a carried or an overturning row; a flag is read at a flag's
place alone, so a flag's word at a value's place is no flag. A row id stands in one place of an item and no more
(`row-twice` is of one item); a row may serve two items, and each item's own tests are made of the row.
NOT HELD HERE, each a later unit's or a reader's:
  - The showing's named limit: an item is shown once for each of its words; a word's other lines rest on it unshown.
  - T-A1: that no line resting on an item stands on the kernel step's list of lines shown on nothing (one read of one
    file; a later unit's, when that list and this judge are both main).
  - THE SERVED ROW: the carried row's fixture at the floor assumed, reading holds and carrying the item (it needs the
    kernel's --condition-floor): the first item's unit's.
  - S-STAYS, the read of scope at each item: that a fixture plants the exception its line names; that the kinds
    listed are all the kinds; every word of `condition`, `exception` and `not_seen.text`.
  - That a named row RUNS as its expect says (the round's kernel rows job); that its fixture holds the head's rules and
    table (it runs its own copy: the tie is the ids of LINES and of the item, as texts); that `raised_by.key` is one
    of the ingest's declaration keys; G5 and both floors (the claims word and the kernel step); the three orders and
    the sentence forms of the item's texts (the claims word); an assumption nobody listed.
"""

import argparse
import json
import os
import re
import sys

SCHEMA = "assure-core.gate.holds-premise/v1"
EVAL_NO_CASE = "no_case"   # kernel/src/eval/words.rs NO_CASE: the word of a group that read no case
PARAM_KEYS = {"relation", "keys", "table", "stamp", "expects"}
ROW_KEYS = {"rank", "when", "outcome", "reason_ref"}
TEST_KEYS = {"literal": {"kind", "field", "value"}, "type": {"kind", "field", "value"},
             "member": {"kind", "field", "set"}, "cmp": {"kind", "field", "value", "op"}}
OUTCOMES = ("selection",)
THEOREM_KEYS = {"file", "name", "statement_sha256"}
HEX64 = re.compile(r"[0-9a-f]{64}")
SENTENCE_MAX_BYTES = 1024   # kernel/src/claims.rs SENTENCE_MAX_BYTES

# THE CLASS ASSUMED: every name read of a table, a kernel row or a claim, each once, here
T_ITEMS = "assumed_items"                # the table's items (the footing floor's block, section 3)
T_WORDS = "condition_words"              # the table's words of a condition footing (the block, C2)
W_WORD, W_FOOTING, W_ASSUMED = "word", "footing", "assumed"   # an entry of condition_words
FOOTING_ASSUMED, FOOTING_STATED = "assumed", "stated"
ITEM_KEYS = ("id", "class", "condition", "raised_by", "overturned_by", "not_seen", "carried_by")   # the seven
I_ID, I_CLASS, I_CONDITION, I_RAISED, I_OVER, I_SEEN, I_CARRIED = ITEM_KEYS
CLASS_WORD = "assumed"
RAISED_KEYS = ("key", "value", "row")
R_KEY, R_VALUE, R_ROW = RAISED_KEYS
OVER_KEYS = ("exception", "rows")
O_EXCEPTION, O_ROWS = OVER_KEYS
SEEN_KEYS = ("text", "sha256")
S_TEXT, S_SUM = SEEN_KEYS
CARRIED_KEYS = ("row",)
C_ROW = CARRIED_KEYS[0]
ITEM_LABEL = re.compile(r"[A-Za-z0-9_][A-Za-z0-9._-]{0,63}")   # the block's label of an item
ROWS_GROUP = re.compile(r"kernel_[a-z0-9_]+")                   # a kernel rows folder
ROW_LABEL = re.compile(r"[A-Za-z0-9._-]+")
ROWS_FILE, CLAIMS_ENDING = "ROWS.json", ".claims.json"
ROWS_FILE_MAX_BYTES = 67108864
CLAIMS_FILE_MAX_BYTES = 8388608
K_ID, K_TOOL, K_ARGS, K_FIXTURE, K_EXPECT = "id", "tool", "args", "fixture", "expect"   # a kernel row
FX_OVERLAY, FX_BYTES, FX_SYMLINKS = "overlay", "bytes", "symlinks"
EX_EXIT, EX_STATE_FILES = "exit", "state_files"
PIN_SUM, PIN_LENGTH, PIN_TEXT = "sha256", "length", "text"
KERNEL_TOOL, WORD_CHECK = "kernel", "check"
F_PROFILE, F_DECLARATION, F_OUT, F_CONDITION_FLOOR = "--profile", "--declaration", "--out", "--condition-floor"
ONCE_FLAGS = (F_PROFILE, F_DECLARATION, F_OUT)
TREE_REF, STATE_REF = "{{tree}}/", "{{state}}/"
README_FILE = "README.md"
NAMES_FILE, NAMES_DECLARATION_SUM = "names.json", "declaration_sha256"   # the check word's names print
D_CLAIMS, D_PROFILE = "claims", "profile_id"                            # a claims document
C_OBLIGATION, C_WORD, C_REASON, C_ANSWER_WORD = "obligation_id", "word", "reason", "answer_word"   # a claim
C_STATED, C_STATED_TEXT = "stated", "text"
C_FOOTING, C_ASSUMED, C_ASSUMED_ID = "condition_footing", "assumed", "id"
HOLDS, DISPROVEN, NOT_ESTABLISHED = "holds", "disproven", "not_established"
# the reasons of a not established that are the answer's own (S-Q7): an overturn; any other reason is none, so a
# reason a later kernel gains lands on the refusing side
OWN_REASONS = ("gap", "answer_word", "answer_uncertain", "list_withheld", "no_case")
A_WITH_FOOTING, A_OFF_FORM, A_AS_PREMISE = "assumed-item-with-footing", "assumed-item-off-form", "assumed-item-as-premise"
A_NAMING, A_CARRIED, A_RAISING = "assumed-naming", "assumed-carried-row", "assumed-raising-row"
A_OVERTURNING, A_NOT_SEEN = "assumed-overturning-row", "assumed-not-seen"
PREMISE_LISTS = ("premise_ids", "disproven_premise_ids")


class Setup(Exception):
    pass


def shown(text):
    """A text taken from a file, as printed: each byte outside printable ASCII written \\xHH, a backslash \\\\."""
    out = []
    for c in str(text).encode("utf-8", "surrogatepass"):
        out.append("\\\\" if c == 0x5C else chr(c) if 0x20 <= c <= 0x7E else "\\x%02x" % c)
    return "".join(out)


def canon(v):
    return json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def no_twice(pairs):
    keys = [k for k, _ in pairs]
    if len(set(keys)) != len(keys):
        raise ValueError("a key twice")
    return dict(pairs)


def load(path):
    with open(path, "rb") as h:
        return json.loads(h.read().decode("utf-8"), object_pairs_hook=no_twice)


NO_PROFILE_FOLDER = "the head holds no profile folder (kernel/profiles is absent, no folder or a link)"


def has_profiles(tree):
    root = os.path.join(tree, "kernel", "profiles")
    return os.path.isdir(root) and not os.path.islink(root)


def profile_folders(tree):
    root = os.path.join(tree, "kernel", "profiles")
    out = []
    if not os.path.isdir(root) or os.path.islink(root):
        return out

    def walk(folder, word):
        for e in sorted(os.scandir(folder), key=lambda e: e.name):
            if e.is_symlink():
                continue
            if e.is_dir(follow_symlinks=False):
                w = word + "/" + e.name if word else e.name
                t = os.path.join(e.path, "CLAIMS-TABLE.json")
                if os.path.isfile(t) and not os.path.islink(t):
                    out.append((w, e.path))
                else:
                    walk(e.path, w)
    walk(root, "")
    return out


def profile_links(tree):
    """The links the walk of profile_folders meets, each a setup line naming it: a profile folder (or any entry of a
    folder the walk reads) that is a link, a folder whose CLAIMS-TABLE.json is a link, and, in a profile folder, a
    group folder that is a link or a group's kinds file (KINDS.maker.json, KINDS.answers.json) that is a link. None is
    passed over: JUDGE and this judge read the head's groups through this one reader's lines."""
    root = os.path.join(tree, "kernel", "profiles")
    out = []
    if not os.path.isdir(root) or os.path.islink(root):
        return out

    def walk(folder, word):
        for e in sorted(os.scandir(folder), key=lambda e: e.name):
            w = word + "/" + e.name if word else e.name
            if e.is_symlink():
                out.append("profile folder kernel/profiles/%s: a link, not read" % shown(w))
            elif e.is_dir(follow_symlinks=False):
                t = os.path.join(e.path, "CLAIMS-TABLE.json")
                if os.path.islink(t):
                    out.append("profile folder kernel/profiles/%s: its CLAIMS-TABLE.json is a link, not read" % shown(w))
                elif not os.path.isfile(t):
                    walk(e.path, w)
                else:
                    groups(e.path, w)

    def groups(folder, word):
        for e in sorted(os.scandir(folder), key=lambda e: e.name):
            if e.is_symlink():
                out.append("profile folder kernel/profiles/%s: its group %s is a link, not read" % (shown(word), shown(e.name)))
            elif e.is_dir(follow_symlinks=False):
                for f in ("KINDS.maker.json", "KINDS.answers.json"):
                    if os.path.islink(os.path.join(e.path, f)):
                        out.append("profile folder kernel/profiles/%s: its group %s's %s is a link, not read"
                                   % (shown(word), shown(e.name), f))
    walk(root, "")
    return out


def reading(table, word):
    r = table.get("word_readings") or {}
    return r.get(word, "none") if isinstance(r, dict) else "none"


def sentence_text(s):
    """kernel/src/claims.rs `sentence`: one line of printable ASCII, not blank, at most SENTENCE_MAX_BYTES bytes."""
    if not isinstance(s, str):
        return False
    b = s.encode("utf-8")
    return all(0x20 <= c <= 0x7E for c in b) and any(c != 0x20 for c in b) and len(b) <= SENTENCE_MAX_BYTES


def tree_path(s):
    """kernel/src/claims.rs `tree_path`: not empty, not absolute, no empty, `.` or `..` part, no NUL."""
    return isinstance(s, str) and s != "" and not s.startswith("/") and \
        all(p not in ("", ".", "..") and "\0" not in p for p in s.split("/"))


def names_theorem(t):
    """A line's `theorem` of the form the kernel's load holds (claims.rs:1020-1036, `load_theorem`)."""
    return isinstance(t, dict) and set(t) == THEOREM_KEYS and tree_path(t["file"]) and sentence_text(t["file"]) \
        and sentence_text(t["name"]) and isinstance(t["statement_sha256"], str) and bool(HEX64.fullmatch(t["statement_sha256"]))


def stamps_another(rule, oid):
    """True where the rule's stamp has an entry named `obligation` and EVERY such entry is a literal text that is not
    `oid`; an entry of the name that is no literal, or this id's literal, keeps the rule in."""
    p = rule.get("parameters")
    st = p.get("stamp") if isinstance(p, dict) else None
    ents = st.get("entries") if isinstance(st, dict) else None
    named = [e for e in (ents if isinstance(ents, list) else [])
             if isinstance(e, dict) and isinstance(e.get("out"), dict) and e["out"].get("name") == "obligation"]
    return bool(named) and all(isinstance(e.get("literal"), str) and e["literal"] != oid for e in named)


class Profile:
    def __init__(self, name, folder, items=False):
        table = load(os.path.join(folder, "CLAIMS-TABLE.json"))
        rules = []
        for e in sorted(os.scandir(folder), key=lambda e: e.name):
            p = os.path.join(e.path, "RULES.json")
            if e.is_dir(follow_symlinks=False) and os.path.isfile(p) and not os.path.islink(p):
                rs = load(p)
                if not isinstance(rs, list):
                    raise Setup("%s: %s/RULES.json is not a list of rules" % (name, e.name))
                rules.extend(rs)
        self.index(name, table, rules)
        for k in (T_ITEMS, T_WORDS) if items else ():
            if self.table.get(k) is not None and not isinstance(self.table.get(k), list):
                raise Setup("%s: CLAIMS-TABLE.json %s is not a list" % (name, k))

    @classmethod
    def of(cls, name, table, rules):
        """A Profile from a claims table and a rule LIST (a pinned copy's one rules file), indexed as a folder's."""
        if not isinstance(rules, list):
            raise Setup("%s: the rules are not a list of rules" % name)
        pr = cls.__new__(cls)
        pr.index(name, table, list(rules))
        return pr

    def index(self, name, table, rules):
        self.name = name
        self.table = table
        if not isinstance(self.table, dict) or not isinstance(self.table.get("lines"), list):
            raise Setup("%s: CLAIMS-TABLE.json is not an object whose lines is a list" % name)
        alternatives = table.get("alternative_lines", [])
        if not isinstance(alternatives, list) or any(not isinstance(line, dict) for line in alternatives):
            raise Setup("%s: CLAIMS-TABLE.json alternative_lines is not a list of lines" % name)
        self.lines = table["lines"] + alternatives
        self.rules = rules
        self.by_id = {}
        self.emitters = {}
        for i, r in enumerate(self.rules):
            if not isinstance(r, dict) or not isinstance(r.get("rule_id"), str):
                raise Setup("%s: rule %d has no rule_id" % (name, i))
            if r["rule_id"] in self.by_id:
                raise Setup("%s rule %s: two rules of one id" % (name, r["rule_id"]))
            self.by_id[r["rule_id"]] = r
            if isinstance(r.get("emit"), str):
                self.emitters.setdefault(r["emit"], []).append(r["rule_id"])
        self.memo = {}

    def bad(self, rid, row, what):
        return Setup("%s rule %s %s: %s" % (self.name, rid, row, what))

    def reads(self, rid):
        """The kinds a rule reads: its input_kind and its bindings' kinds (kernel/src/eval/run.rs, rows covered)."""
        r = self.by_id[rid]
        ks = r.get("input_kind")
        bs = r.get("bindings")
        if not isinstance(ks, list) or not all(isinstance(k, str) for k in ks):
            raise self.bad(rid, "input_kind", "not a list of kinds")
        if not isinstance(bs, list) or not all(isinstance(b, dict) and isinstance(b.get("fact_kind"), str) and isinstance(b.get("name"), str) for b in bs):
            raise self.bad(rid, "bindings", "not a list of named kinds")
        return ks + [b["fact_kind"] for b in bs if b["fact_kind"] not in ks]

    def rows_of(self, rid):
        """The rows of a rule's table, each checked to be of the one form the tool reads (kernel/src/eval/types.rs)."""
        self.reads(rid)   # its kinds and bindings first: every name below is then one of a binding
        r = self.by_id[rid]
        if r.get("operation") != "O14":
            raise self.bad(rid, "operation", "operation %s is not one this tool reads" % canon(r.get("operation")))
        p = r.get("parameters")
        if not isinstance(p, dict) or set(p) != PARAM_KEYS:
            raise self.bad(rid, "parameters", "not the five parameters of O14")
        rel = p["relation"]
        if not isinstance(rel, dict) or set(rel) != {"facts", "order"} or not isinstance(rel["facts"], str):
            raise self.bad(rid, "relation", "not a relation of one binding")
        names = [b["name"] for b in r["bindings"]]
        if rel["facts"] not in names:
            raise self.bad(rid, "relation", "names no binding of the rule")
        if not isinstance(p["expects"], list):
            raise self.bad(rid, "expects", "not a list")
        t = p["table"]
        if not isinstance(t, dict) or set(t) != {"rows"} or not isinstance(t["rows"], list):
            raise self.bad(rid, "table", "not a table of rows")
        for i, row in enumerate(t["rows"]):
            at = "row %d" % (i + 1)
            if not isinstance(row, dict) or set(row) != ROW_KEYS:
                raise self.bad(rid, at, "not a row of rank, when, outcome and reason_ref")
            if row["outcome"] not in OUTCOMES:
                raise self.bad(rid, at, "outcome %s is not one this tool reads" % canon(row["outcome"]))
            if row["reason_ref"] is not None and not isinstance(row["reason_ref"], str):
                raise self.bad(rid, at, "reason_ref is neither a word nor null")
            if not isinstance(row["when"], list):
                raise self.bad(rid, at, "when is not a list")
            for w in row["when"]:
                k = w.get("kind") if isinstance(w, dict) else None
                if k not in TEST_KEYS or set(w) != TEST_KEYS[k]:
                    raise self.bad(rid, at, "a test of a kind or form this tool does not read")
                if not isinstance(w["field"], dict) or set(w["field"]) != {"name"} or not isinstance(w["field"]["name"], str):
                    raise self.bad(rid, at, "a test whose field is not one name")
                if k == "member" and not (isinstance(w["set"], list) and all(isinstance(s, str) for s in w["set"])):
                    raise self.bad(rid, at, "a member test whose set is not a list of texts")
        relkind = next(b["fact_kind"] for b in r["bindings"] if b["name"] == rel["facts"])
        return relkind, t["rows"], bool(p["expects"])

    def words(self, rid, stack=()):
        """(the words a rule can write, the rows that can write them as (rule, word, tests)) and its chain."""
        if rid in self.memo:
            return self.memo[rid]
        if rid in stack:
            raise self.bad(rid, "chain", "the chain reads itself")
        relkind, rows, expects = self.rows_of(rid)
        chain = {rid}
        src = {}
        for k in self.reads(rid):
            ws = set()
            for e in self.emitters.get(k, []):
                w, c = self.words(e, stack + (rid,))
                ws |= w[0]
                chain |= c
            src[k] = ws if self.emitters.get(k) else None   # None: no rule writes it, so no test is set aside
        live = set()
        out = []
        for row in rows:
            ok = True
            src_words = src.get(relkind)
            for w in row["when"]:
                if w["field"]["name"] != "word" or src_words is None:
                    continue
                if w["kind"] == "literal" and w["value"] not in src_words:
                    ok = False
                if w["kind"] == "member" and not (set(w["set"]) & src_words):
                    ok = False
            if ok and row["reason_ref"] is not None:
                live.add(row["reason_ref"])
                out.append((rid, row["reason_ref"], canon(row["when"])))
        if expects:
            live.add(EVAL_NO_CASE)
        self.memo[rid] = ((live, out), chain)
        return self.memo[rid]

    def line_chain(self, line):
        rid = line.get("answer_rule")
        oid = line.get("obligation_id")
        if not isinstance(rid, str):
            raise Setup("%s line %s: a built line names no answer_rule" % (self.name, oid))
        if rid not in self.by_id:
            raise Setup("%s line %s rule %s: no group holds it" % (self.name, oid, rid))
        starts = [rid]   # every emitter of the answer kind, but one whose stamp names another id by literal
        for r in self.rules:
            if r["rule_id"] != rid and r.get("emit") == line.get("answer_kind") and not stamps_another(r, oid):
                starts.append(r["rule_id"])
        chain = set()
        for s in starts:
            chain |= self.words(s)[1]
        words, rows = set(), []
        for c in sorted(chain):
            (w, rs), _ = self.words(c)
            words |= w
            rows.extend(rs)
        return words, rows, sorted(chain)


def counts_of(table, words):
    h = sorted(w for w in words if reading(table, w) == "holds")
    d = sorted(w for w in words if reading(table, w) == "disproven")
    e = sorted(w for w in words if reading(table, w) == "not_established")
    o = sorted(w for w in words if w not in h + d + e)
    return h, d, e, o


def sentence(oid, n, h, e, others):
    s = ("No row of this rule set writes, for this requirement or a part of it, a word whose reading is disproven: "
         "of the %d words those rows write, %d %s holds, %d %s not established and %d %s of another reading"
         % (n, h, "reads" if h == 1 else "read", e, "reads" if e == 1 else "read",
            len(others), "is" if len(others) == 1 else "are"))
    if others:
        s += " (%s %s none)" % (", ".join(others), "reads" if len(others) == 1 else "read")
    return s + "; so %s answers no disproven, and a disproven of it rests on no premise." % oid


def parse_sentence(text):
    """(oid, n, h, e, others) where the text is of the one form, else None: the form is held by writing it again."""
    m = re.fullmatch(r"No row of this rule set writes, for this requirement or a part of it, a word whose reading is "
                     r"disproven: of the (0|[1-9][0-9]*) words those rows write, (0|[1-9][0-9]*) (?:reads|read) holds, "
                     r"(0|[1-9][0-9]*) (?:reads|read) not established and (0|[1-9][0-9]*) (?:is|are) of another reading"
                     r"(?: \(([a-z0-9_]+(?:, [a-z0-9_]+)*) (?:reads|read) none\))?; so (\S+) answers no disproven, and "
                     r"a disproven of it rests on no premise\.", text)
    if not m:
        return None
    n, h, e = (int(m.group(i)) for i in (1, 2, 3))
    others = m.group(5).split(", ") if m.group(5) else []
    if sentence(m.group(6), n, h, e, others) != text:   # the count of others and its verb are written again with them
        return None
    return m.group(6), n, h, e, others


def ledger(tree):
    p = os.path.join(tree, "premises", "PREMISES.json")
    if not os.path.isfile(p):
        return {}
    d = load(p)
    rows = d.get("premises") if isinstance(d, dict) else None
    if not isinstance(rows, list):
        raise Setup("premises/PREMISES.json: premises is not a list")
    return {e["id"]: canon(e) for e in rows if isinstance(e, dict) and isinstance(e.get("id"), str)}


def built(line):
    return isinstance(line, dict) and isinstance(line.get("answer_kind"), str)


def utf8(s):
    try:
        return s.encode("utf-8")
    except UnicodeEncodeError:
        return None


def sha256_hex(b):
    import hashlib
    return hashlib.sha256(b).hexdigest()


def no_link_on_way(top, parts):
    """The path top/parts..., each part reached through no link: (path, True) or (path, False) where a part is a link."""
    p = top
    for part in parts:
        p = os.path.join(p, part)
        if os.path.islink(p):
            return p, False
    return p, True


def read_bounded(path, bound):
    with open(path, "rb") as h:
        b = h.read(bound + 1)
    return b if len(b) <= bound else None


def load_bytes(b):
    return json.loads(b.decode("utf-8"), object_pairs_hook=no_twice)


class RowsFiles:
    """The kernel rows files a named row lies in: each opened once a run, under the head's checkout, no link on the
    way, including bounded numbered segments sharing the named legacy group. A malformed file is a setup line."""

    def __init__(self, tree, setups):
        self.tree, self.setups, self.files, self.twice = tree, setups, {}, set()

    def group(self, g):
        if g in self.files:
            return self.files[g]
        base = ["ci", "spec", g, ROWS_FILE]
        parts = [base]
        legacy = ["ci", "spec", "shards", "legacy"]
        directory, ok = no_link_on_way(self.tree, legacy)
        if not ok:
            self.setups.append("%s: a link on the way" % "/".join(legacy))
            self.files[g] = "bad"
            return "bad"
        if os.path.isdir(directory):
            for name in sorted(os.listdir(directory)):
                if re.fullmatch(re.escape(g) + r"--[0-9]{4,}", name):
                    parts.append(legacy + [name, ROWS_FILE])
        got = None
        for names in parts:
            rel = "/".join(names)
            path, ok = no_link_on_way(self.tree, names)
            bound = ROWS_FILE_MAX_BYTES if names == base else 4 * 1024 * 1024
            if not ok:
                self.setups.append("%s: a link on the way" % rel)
            elif not os.path.isfile(path):
                if names == base and len(parts) == 1:
                    continue
                self.setups.append("%s: missing rows ledger" % rel)
            else:
                try:
                    b = read_bounded(path, bound)
                    if b is None:
                        self.setups.append("%s: larger than %d bytes" % (rel, bound))
                    else:
                        rows = load_bytes(b)
                        if isinstance(rows, list) and all(isinstance(r, dict) for r in rows):
                            if got is None:
                                got = []
                            got.extend(rows)
                            continue
                        self.setups.append("%s: not a list of objects" % rel)
                except OSError:
                    self.setups.append("%s: cannot be read" % rel)
                except (ValueError, RecursionError):
                    self.setups.append("%s: not UTF-8 JSON with no key twice" % rel)
            got = "bad"
            break
        self.files[g] = got
        return got

    def row(self, rid):
        """(row, None) where it stands in its file; (None, "no-row"); (None, None) where its file is a setup line."""
        g, sep, label = rid.partition("/")
        if not sep or not ROWS_GROUP.fullmatch(g) or not ROW_LABEL.fullmatch(label) or label in (".", ".."):
            return None, "no-row"
        rows = self.group(g)
        if rows == "bad":
            return None, None
        hits = [r for r in rows or [] if r.get(K_ID) == rid]
        if len(hits) > 1:
            if rid not in self.twice:
                self.twice.add(rid)
                self.setups.append("ci/spec/%s/%s: the id %s twice" % (g, ROWS_FILE, shown(rid)))
            return None, None
        return (hits[0], None) if hits else (None, "no-row")

    def document(self, rid):
        """The bytes of the row's claims file, computed from its id (b"" an empty file); None where none stands or it
        cannot be read; False over the bound."""
        g, _, label = rid.partition("/")
        path, ok = no_link_on_way(self.tree, ["ci", "spec", g, label + CLAIMS_ENDING])
        if not ok or not os.path.isfile(path):
            return None
        try:
            b = read_bounded(path, CLAIMS_FILE_MAX_BYTES)
        except OSError:
            return None
        return False if b is None else b


def flag_values(args, flag):
    return [args[i + 1] if i + 1 < len(args) else None for i in range(1, len(args)) if args[i] == flag and (i % 2 == 1)]


def one_form(p):
    """A fixture path in one form: parts joined by one `/`, no empty part, no part `.` or `..`, no leading `/`, no
    `{{`: so the exact compare of a path's text is a compare of the file the runner lays."""
    return isinstance(p, str) and "{{" not in p and all(x not in ("", ".", "..") for x in p.split("/"))


def carries(c, iid):
    a = c.get(C_ASSUMED)
    return c.get(C_FOOTING) == FOOTING_ASSUMED and isinstance(a, dict) and a.get(C_ASSUMED_ID) == iid


class Named:
    """A row an item names, as it stands: the row, its args' values, its overlay, its document's claims."""

    def __init__(self, row, flags, overlay, decl, claims):
        self.row, self.flags, self.overlay, self.decl, self.claims = row, flags, overlay, decl, claims


class Items:
    """The assumed items of one profile's table: their form, their naming, the rows they name, what is not seen."""

    def __init__(self, pr, derived, path, refusals, rows_files):
        self.pr, self.derived, self.path, self.refusals, self.rf = pr, derived, path, refusals, rows_files

    def refuse(self, rule, iid, word):
        self.refusals.append({"rule": rule, "path": "%s#%s#%s" % (self.path, shown(iid), shown(word)),
                              "profile": self.pr.name, "id": shown(iid), "word": shown(word)})

    def form(self, e, i, seen):
        """(label, the faults of G1 and of the form as (rule, detail)), the faults in a fixed order."""
        if not isinstance(e, dict):
            return "[%d]" % i, [(A_OFF_FORM, "entry")]
        iid = e.get(I_ID)
        label = iid if isinstance(iid, str) and ITEM_LABEL.fullmatch(iid) else "[%d]" % i
        out = []
        if label != iid or HEX64.fullmatch(iid) or iid in seen:
            out.append((A_OFF_FORM, I_ID))
        out += [(A_WITH_FOOTING, k) for k in sorted(set(e) - set(ITEM_KEYS))]
        out += [(A_OFF_FORM, k) for k in ITEM_KEYS if k not in e]
        if I_CLASS in e and e[I_CLASS] != CLASS_WORD:
            out.append((A_OFF_FORM, I_CLASS))
        rb = e.get(I_RAISED)
        if I_RAISED in e:
            if not isinstance(rb, dict) or set(rb) != set(RAISED_KEYS):
                out.append((A_OFF_FORM, I_RAISED))
            else:
                if not isinstance(rb[R_KEY], str):
                    out.append((A_OFF_FORM, I_RAISED + "." + R_KEY))
                if isinstance(rb[R_VALUE], bool) or not isinstance(rb[R_VALUE], (str, int)):
                    out.append((A_OFF_FORM, I_RAISED + "." + R_VALUE))
                if not isinstance(rb[R_ROW], str):
                    out.append((A_OFF_FORM, I_RAISED + "." + R_ROW))
        ob = e.get(I_OVER)
        if I_OVER in e:
            if not isinstance(ob, list) or not ob:
                out.append((A_OFF_FORM, I_OVER))
            else:
                bad = []
                for x in ob:
                    if not isinstance(x, dict) or set(x) != set(OVER_KEYS):
                        bad.append(I_OVER + ".entry")
                        continue
                    if utf8(x[O_EXCEPTION]) is None if isinstance(x[O_EXCEPTION], str) else True:
                        bad.append(I_OVER + "." + O_EXCEPTION)
                    elif not sentence_text(x[O_EXCEPTION]):   # an empty or blank exception names no line
                        bad.append(I_OVER + "." + O_EXCEPTION)
                    rs = x[O_ROWS]
                    if not isinstance(rs, list) or not rs or not all(isinstance(r, str) for r in rs):
                        bad.append(I_OVER + "." + O_ROWS)
                out += [(A_OFF_FORM, b) for b in dict.fromkeys(bad)]
        ns = e.get(I_SEEN)
        if I_SEEN in e:
            if not isinstance(ns, dict) or set(ns) != set(SEEN_KEYS):
                out.append((A_OFF_FORM, I_SEEN))
            else:
                if not isinstance(ns[S_TEXT], str):
                    out.append((A_OFF_FORM, I_SEEN + "." + S_TEXT))
                if not isinstance(ns[S_SUM], str):
                    out.append((A_OFF_FORM, I_SEEN + "." + S_SUM))
        cb = e.get(I_CARRIED)
        if I_CARRIED in e and (not isinstance(cb, dict) or set(cb) != set(CARRIED_KEYS) or not isinstance(cb[C_ROW], str)):
            out.append((A_OFF_FORM, I_CARRIED))
        return label, out

    def lines_of(self, words):
        """LINES(item): each built line whose derived set holds a word of WORDS(item), in the table's order, once."""
        out = []
        for i, line in enumerate(self.pr.lines):
            if i in self.derived and self.derived[i][0] & set(words) and line.get("obligation_id") not in out:
                out.append(line.get("obligation_id"))
        return out

    def judge(self):
        t = self.pr.table
        its = t.get(T_ITEMS) or []
        ids = item_ids(t)
        assumed_words, stated_words, entries = {}, {}, {}
        for j, w in enumerate(t.get(T_WORDS) or [], 1):   # the naming: entries of the footings assumed and stated
            if not isinstance(w, dict):
                self.refuse(A_NAMING, "[%d]" % j, "off-form")
                continue
            f = w.get(W_FOOTING)
            if f not in (FOOTING_ASSUMED, FOOTING_STATED) or (f == FOOTING_STATED and W_ASSUMED not in w):
                continue   # the claims word's alone
            word, a = w.get(W_WORD), w.get(W_ASSUMED)
            if not isinstance(word, str) or not isinstance(a, str):
                self.refuse(A_NAMING, "[%d]" % j, "off-form")
            elif a not in ids:
                self.refuse(A_NAMING, "[%d]" % j, "%s:no-item" % word)
            else:
                (assumed_words if f == FOOTING_ASSUMED else stated_words).setdefault(a, []).append(word)
            if isinstance(word, str) and isinstance(a, str):
                entries.setdefault(word, []).append(a)
        for word, named in entries.items():   # a word in two entries the judge reads, of either footing
            if len(named) > 1:
                for a in dict.fromkeys(named):
                    if a in ids:
                        self.refuse(A_NAMING, a, "%s:word-twice" % word)
        rests, seen = [], set()
        for i, e in enumerate(its, 1):
            label, faults = self.form(e, i, seen)
            if isinstance(e, dict) and isinstance(e.get(I_ID), str):
                seen.add(e[I_ID])
            iid = e.get(I_ID) if isinstance(e, dict) else None
            words = sorted(assumed_words.get(iid, [])) if isinstance(iid, str) else []
            lines = self.lines_of(words)
            rests.append({"item": "%s#%s" % (self.pr.name, shown(label)), "words": [shown(w) for w in words],
                          "lines": [shown(l) for l in lines]})
            for rule, d in faults:
                self.refuse(rule, label, d)
            if faults:
                continue   # an item off its form is tried no further
            self.not_seen(e)
            if not words:
                self.refuse(A_NAMING, iid, "no-word")
                continue
            if not lines:
                self.refuse(A_NAMING, iid, "no-line")
                continue
            sw = stated_words.get(iid, [])
            if len(sw) != 1:
                self.refuse(A_NAMING, iid, "no-stated-word" if not sw else "stated-word-twice")
            self.rows(e, lines, sw[0] if len(sw) == 1 else None, {w: self.lines_of([w]) for w in words})
        return rests

    def not_seen(self, e):
        text, s = e[I_SEEN][S_TEXT], e[I_SEEN][S_SUM]
        b = utf8(text)
        if b is None or not (all(0x20 <= c <= 0x7E for c in b) and any(c != 0x20 for c in b) and len(b) <= SENTENCE_MAX_BYTES):
            self.refuse(A_NOT_SEEN, e[I_ID], "empty")
        if b is None or sha256_hex(b) != s:   # the decoded text's UTF-8 bytes and nothing added
            self.refuse(A_NOT_SEEN, e[I_ID], "sum")

    def stand(self, rid):
        """(Named, None) where the row stands; (None, cause); (None, None) where its file is a setup line."""
        row, cause = self.rf.row(rid)
        if row is None:
            return None, cause
        if row.get(K_TOOL) != KERNEL_TOOL:
            return None, "not-kernel"
        args = row.get(K_ARGS)
        if not isinstance(args, list) or not args or not all(isinstance(a, str) for a in args) or args[0] != WORD_CHECK:
            return None, "not-check"
        flags = {f: flag_values(args, f) for f in ONCE_FLAGS + (F_CONDITION_FLOOR,)}
        if any(len(flags[f]) > 1 for f in ONCE_FLAGS):
            return None, "flag-twice"
        if flags[F_PROFILE] != [self.pr.name]:
            return None, "other-profile"
        out = flags[F_OUT][0] if flags[F_OUT] else None
        name = out[len(STATE_REF):] if isinstance(out, str) and out.startswith(STATE_REF) else None
        if not name or not ROW_LABEL.fullmatch(name) or name in (".", ".."):
            return None, "no-out"
        fx = row.get(K_FIXTURE) if isinstance(row.get(K_FIXTURE), dict) else {}
        overlay = fx.get(FX_OVERLAY) if isinstance(fx.get(FX_OVERLAY), dict) else {}
        d = flags[F_DECLARATION][0] if flags[F_DECLARATION] else None
        decl = d[len(TREE_REF):] if isinstance(d, str) and d.startswith(TREE_REF) else None
        if any(isinstance(fx.get(k), dict) and not all(one_form(p) for p in fx[k]) for k in (FX_OVERLAY, FX_BYTES, FX_SYMLINKS)):
            return None, "fixture-path-off-form"
        read = {README_FILE, name} | ({decl} if decl else set())
        for k in (FX_BYTES, FX_SYMLINKS):
            if isinstance(fx.get(k), dict) and read & set(fx[k]):
                return None, "read-file-replaced"
        exp = row.get(K_EXPECT) if isinstance(row.get(K_EXPECT), dict) else {}
        if exp.get(EX_EXIT) != 0 or isinstance(exp.get(EX_EXIT), bool):
            return None, "exit-not-0"
        b = self.rf.document(rid)
        if b is None:
            return None, "no-document-file"
        sf = exp.get(EX_STATE_FILES) if isinstance(exp.get(EX_STATE_FILES), dict) else {}
        pin = sf.get(name)
        if b is False or not isinstance(pin, dict) or pin.get(PIN_SUM) != sha256_hex(b) or pin.get(PIN_LENGTH) != len(b) \
                or isinstance(pin.get(PIN_LENGTH), bool):
            return None, "file-not-its-pin"
        try:
            doc = load_bytes(b)
        except (ValueError, RecursionError):
            doc = None
        if not isinstance(doc, dict) or not isinstance(doc.get(D_CLAIMS), list) or \
                not all(isinstance(c, dict) and isinstance(c.get(C_OBLIGATION), str) for c in doc[D_CLAIMS]) or \
                len({c[C_OBLIGATION] for c in doc[D_CLAIMS]}) != len(doc[D_CLAIMS]):
            return None, "not-claims"   # the kernel writes one claim an obligation, its id a text
        if doc.get(D_PROFILE) != self.pr.name:
            return None, "other-profile"
        return Named(row, flags, overlay, decl, doc[D_CLAIMS]), None

    def tried(self, rule, iid, rid):
        n, cause = self.stand(rid)
        if cause:
            self.refuse(rule, iid, "%s:%s" % (rid, cause))
        return n

    def unshown(self, rule, iid, rid, by_word, shown_words):
        """The showing: where some word of the item is shown and W is not, W's refusal under the rule, the row named."""
        if shown_words:
            for w in by_word:
                if w not in shown_words:
                    self.refuse(rule, iid, "%s:word-not-shown:%s" % (rid, w))

    def rows(self, e, lines, stated_word, by_word):
        iid = e[I_ID]
        crid, rrid = e[I_CARRIED][C_ROW], e[I_RAISED][R_ROW]
        carried, carried_ok = set(), False
        c = self.tried(A_CARRIED, iid, crid)
        if c is not None:   # G5's static side: the carried row carries the item on a resting line
            carried = {x.get(C_OBLIGATION) for x in c.claims if x.get(C_OBLIGATION) in lines and carries(x, iid)}
            if c.flags[F_CONDITION_FLOOR]:
                self.refuse(A_CARRIED, iid, "%s:floor-handed" % crid)
            elif not carried:
                self.refuse(A_CARRIED, iid, "%s:not-carried" % crid)
            else:
                carried_ok = True
                self.unshown(A_CARRIED, iid, crid, by_word, {w for w, ls in by_word.items() if carried & set(ls)})
        if rrid == crid:
            self.refuse(A_RAISING, iid, "%s:row-twice" % rrid)
        elif stated_word is not None:
            r = self.tried(A_RAISING, iid, rrid)
            if r is not None:
                cause = self.raising(e, r, lines, stated_word)
                if cause:
                    self.refuse(A_RAISING, iid, "%s:%s" % (rrid, cause))
                else:
                    if carried_ok and not self.plus_line(e, r, c):
                        self.refuse(A_RAISING, iid, "%s:not-carried-plus-line" % rrid)
                    self.unshown(A_RAISING, iid, rrid, by_word,
                                 {w for w, ls in by_word.items() if self.raising(e, r, ls, stated_word) is None})
        named, overturning = {crid, rrid}, []
        for x in e[I_OVER]:
            for orid in x[O_ROWS]:
                if orid in named:
                    self.refuse(A_OVERTURNING, iid, "%s:row-twice" % orid)
                    continue
                named.add(orid)
                o = self.tried(A_OVERTURNING, iid, orid)
                if o is None:
                    continue
                readme = o.overlay.get(README_FILE)
                if not isinstance(readme, str) or x[O_EXCEPTION] not in readme.split("\n"):
                    self.refuse(A_OVERTURNING, iid, "%s:kind-not-named" % orid)
                elif not self.overturned(o, carried, iid):
                    self.refuse(A_OVERTURNING, iid, "%s:not-overturned" % orid)
                else:
                    overturning.append((orid, o))
        shown_words = {w for w, ls in by_word.items() for _, o in overturning if self.overturned(o, carried & set(ls), iid)}
        for orid, _ in overturning:
            self.unshown(A_OVERTURNING, iid, orid, by_word, shown_words)

    def declaration(self, n):
        t = n.overlay.get(n.decl) if n.decl else None
        try:
            d = load_bytes(t.encode("utf-8")) if isinstance(t, str) else None
        except (ValueError, RecursionError):
            d = None
        return d if isinstance(d, dict) else None

    def raising(self, e, r, lines, stated_word):
        key, value = e[I_RAISED][R_KEY], e[I_RAISED][R_VALUE]
        d = self.declaration(r)
        if d is None:
            return "no-declaration"
        if key not in d or canon(d[key]) != canon(value):
            return "declaration-differs"
        sf = r.row[K_EXPECT].get(EX_STATE_FILES)
        pin = sf.get(NAMES_FILE) if isinstance(sf, dict) else None
        text = pin.get(PIN_TEXT) if isinstance(pin, dict) else None
        tb = utf8(text) if isinstance(text, str) else None
        names = None
        if tb is not None and pin.get(PIN_SUM) == sha256_hex(tb) and pin.get(PIN_LENGTH) == len(tb):
            try:
                names = load_bytes(tb)
            except (ValueError, RecursionError):
                names = None
        db = utf8(r.overlay[r.decl])
        if not isinstance(names, dict) or db is None or names.get(NAMES_DECLARATION_SUM) != sha256_hex(db):
            return "names-not-declaration"
        vtext = value if isinstance(value, str) else str(value)
        for c in r.claims:
            st = c.get(C_STATED)
            if c.get(C_OBLIGATION) in lines and c.get(C_WORD) == HOLDS and c.get(C_FOOTING) == FOOTING_STATED \
                    and c.get(C_ANSWER_WORD) == stated_word and isinstance(st, list) \
                    and any(isinstance(s, dict) and s.get(C_STATED_TEXT) == vtext for s in st):
                return None
        return "no-stated-holds"

    def plus_line(self, e, r, c):
        """S-Q8's last clause: the raising row's fixture is the carried row's with the declared member added and
        nothing else, its args the carried row's: compared as the rows files write them."""
        rf, cf = r.row.get(K_FIXTURE), c.row.get(K_FIXTURE)
        if not isinstance(rf, dict) or not isinstance(cf, dict):
            return False
        if e[I_RAISED][R_ROW].partition("/")[0] != e[I_CARRIED][C_ROW].partition("/")[0]:
            return False   # a base or a manifest is one thing by its name only inside one group
        if r.row.get(K_ARGS) != c.row.get(K_ARGS) or set(rf) != set(cf) or set(r.overlay) != set(c.overlay):
            return False
        if any(canon(rf[k]) != canon(cf[k]) for k in rf if k != FX_OVERLAY):
            return False
        if any(r.overlay[p] != c.overlay[p] for p in r.overlay if p != r.decl):
            return False
        cd, rd = self.declaration(c), self.declaration(r)
        key = e[I_RAISED][R_KEY]
        return cd is not None and rd is not None and key not in cd and canon(rd) == canon(dict(cd, **{key: e[I_RAISED][R_VALUE]}))

    def overturned(self, o, carried, iid):
        """S-Q7: SOME ONE obligation of CARRIED that, in this row's document, (i) reads disproven, or not established
        for a reason of the answer's own (one of OWN_REASONS), AND (ii) does not carry the item."""
        for c in o.claims:
            if c.get(C_OBLIGATION) not in carried:
                continue
            w, why = c.get(C_WORD), c.get(C_REASON)
            own = w == DISPROVEN or (w == NOT_ESTABLISHED and isinstance(why, str) and why in OWN_REASONS)
            if own and not carries(c, iid):
                return True
        return False


def count_items(tree):
    """THE COUNT PASS, before any rule file is read: (the labels PROFILE#ID of every table's items, in byte order of
    profile then the table's order; the tables that could not be read)."""
    labels, unread = [], []
    try:
        folders = profile_folders(tree)
    except (OSError, ValueError):
        return [], ["kernel/profiles"]
    for name, folder in sorted(folders):
        rel = "kernel/profiles/%s/CLAIMS-TABLE.json" % name
        try:
            t = load(os.path.join(folder, "CLAIMS-TABLE.json"))
        except (OSError, ValueError, RecursionError):
            unread.append(rel)
            continue
        its = t.get(T_ITEMS) if isinstance(t, dict) else None
        if not isinstance(t, dict) or (its is not None and not isinstance(its, list)):
            unread.append(rel)
            continue
        for i, e in enumerate(its or [], 1):
            iid = e.get(I_ID) if isinstance(e, dict) else None
            labels.append("%s#%s" % (name, shown(iid) if isinstance(iid, str) and ITEM_LABEL.fullmatch(iid) else "[%d]" % i))
    return labels, unread


def count_line(counted):
    labels, unread = counted
    if unread:
        return "holds_premise assumed items: not counted (%s not read)" % ", ".join(unread)
    return "holds_premise assumed items: %d%s" % (len(labels), " (%s)" % ", ".join(labels) if labels else "")


def base_items(tree):
    """{(profile, id): canonical JSON} of each item of a tree with a text id: the --base listing's read, and no other."""
    out = {}
    try:
        folders = profile_folders(tree)
    except (OSError, ValueError):
        return out
    for name, folder in sorted(folders):
        try:
            t = load(os.path.join(folder, "CLAIMS-TABLE.json"))
        except (OSError, ValueError, RecursionError):
            continue
        its = t.get(T_ITEMS) if isinstance(t, dict) else None
        for e in its if isinstance(its, list) else []:
            if isinstance(e, dict) and isinstance(e.get(I_ID), str):
                out.setdefault((name, e[I_ID]), canon(e))
    return out


def items_listing(base, head):
    b, h = base_items(base), base_items(head)
    out = []
    for (name, iid) in sorted(b):
        if (name, iid) not in h:
            out.append({"item": "%s#%s" % (name, shown(iid)), "moved": "left the table"})
        elif h[(name, iid)] != b[(name, iid)]:
            out.append({"item": "%s#%s" % (name, shown(iid)), "moved": "members moved"})
    return out


def premised(line, key, ids):
    """[c]: whether a line's premise list names a premise, read with the table's item ids taken out (with no item, the
    standing test: the list is not empty)."""
    v = line.get(key)
    if isinstance(v, list):
        return any(not (isinstance(p, str) and p in ids) for p in v)
    return bool(v)


def item_ids(table):
    its = table.get(T_ITEMS)
    return {e[I_ID] for e in its if isinstance(e, dict) and isinstance(e.get(I_ID), str)} if isinstance(its, list) else set()


def judge(tree, head=False, items=False):
    """Per profile: (Profile, {line index: (words, rows)}), the refusals, the setup errors, the count lines. For the
    head alone, a kernel/profiles absent, no folder or a link is a setup line; with `items` (the head alone), each
    profile's assumed items judged and their rests."""
    refusals, setups, counts, profiles = [], [], [], {}
    if head and not has_profiles(tree):
        setups.append(NO_PROFILE_FOLDER)
    if head:
        setups += profile_links(tree)
    rows_files = RowsFiles(tree, setups)
    rests = []
    for name, folder in profile_folders(tree):
        try:
            pr = Profile(name, folder, items)
        except (Setup, ValueError, OSError) as x:
            setups.append(str(x))
            continue
        path = "kernel/profiles/%s/CLAIMS-TABLE.json" % name
        ids = item_ids(pr.table) if items else set()
        derived = {}
        c = {"profile": name, "lines": len(pr.lines), "built": 0, "holds_no_premise": 0,
             "disproven_no_premise": 0, "rests_on_nothing": 0, "setup": 0, "bare": 0}
        for i, line in enumerate(pr.lines):
            if not built(line):
                continue
            c["built"] += 1
            oid = line.get("obligation_id")
            theorem = names_theorem(line.get("theorem"))
            for key in PREMISE_LISTS:   # [d]: an item's id among a line's premises, refused
                v = line.get(key)
                for p in v if isinstance(v, list) else []:
                    if isinstance(p, str) and p in ids:
                        refusals.append({"rule": A_AS_PREMISE, "path": "%s#%s#%s:%s" % (path, p, oid, key),
                                         "profile": name, "id": p, "word": "%s:%s" % (oid, key)})
            if not premised(line, "premise_ids", ids) and not theorem:
                c["bare"] += 1
            try:
                words, rows, _chain = pr.line_chain(line)
            except Setup as x:
                setups.append(str(x))
                c["setup"] += 1
                continue
            derived[i] = (words, rows)
            h, d, e, o = counts_of(pr.table, words)

            def refuse(rule, word, key):
                refusals.append({"rule": rule, "path": "%s#%s#%s" % (path, oid, word), "profile": name, "id": oid, "word": word})
                c[key] += 1
            for w in h:   # by the table's reading alone: no word is set aside by its name
                if not premised(line, "premise_ids", ids) and not theorem:
                    refuse("holds-rests-on-no-premise", w, "holds_no_premise")
            for w in d:
                if not premised(line, "disproven_premise_ids", ids):
                    refuse("disproven-rests-on-no-premise", w, "disproven_no_premise")
            text = line.get("disproven_rests_on_nothing")
            if text is not None:
                got = parse_sentence(text) if isinstance(text, str) else None
                if got is None:
                    refuse("rests-on-nothing-off-form", "-", "rests_on_nothing")
                elif got != (oid, len(words), len(h), len(e), o) or d:
                    refuse("rests-on-nothing-counts", ",".join(h) or "-", "rests_on_nothing")
        profiles[name] = (pr, derived)
        counts.append(c)
        if items:
            rests.extend(Items(pr, derived, path, refusals, rows_files).judge())
    if items:
        return profiles, refusals, setups, counts, rests
    return profiles, refusals, setups, counts


def deciding(table, rows):
    out = {}
    for rid, w, tests in rows:
        if reading(table, w) not in ("holds", "disproven"):
            continue
        k = (rid, w, tests)
        out[k] = out.get(k, 0) + 1
    return out


def listing(base, head, bprofiles, hprofiles):
    listed = []
    bl, hl = ledger(base), ledger(head)
    for name in sorted(hprofiles):
        if name not in bprofiles:
            continue
        hp, hd = hprofiles[name]
        bp, bd = bprofiles[name]
        def source(line):
            oid = line.get("obligation_id")
            if hp.table.get("alternative_lines") or bp.table.get("alternative_lines"):
                return oid, line.get("answer_kind"), line.get("answer_rule")
            return oid
        bylines = {source(l): (i, l) for i, l in enumerate(bp.lines) if built(l)}
        for i, line in enumerate(hp.lines):
            oid = line.get("obligation_id") if built(line) else None
            if oid is None or i not in hd:
                continue
            key = source(line)
            if key not in bylines or bylines[key][0] not in bd:
                continue
            bi, bline = bylines[key]
            same = all(line.get(k) == bline.get(k) for k in ("premise_ids", "disproven_premise_ids"))
            ids = list(line.get("premise_ids") or []) + list(line.get("disproven_premise_ids") or [])
            same = same and all(hl.get(p) == bl.get(p) for p in ids)
            if not same:
                continue
            a, b = deciding(hp.table, hd[i][1]), deciding(bp.table, bd[bi][1])
            moved = sum(abs(a.get(k, 0) - b.get(k, 0)) for k in set(a) | set(b))
            if moved:
                listed.append({"profile": name, "id": oid, "rows": moved})
    return listed


def answer_documents(paths, setups):
    """(name, profile, facts) of each answer document handed by --answers: an object naming its profile by a text
    `profile_id` or `profile`, its `facts` a list of objects. Any other form: one setup line naming the document."""
    out = []
    for p in paths:
        n = os.path.basename(p)
        try:
            doc = load(p)
        except (ValueError, OSError):
            setups.append("%s: not an answer document this tool reads (not UTF-8 JSON with no key twice)" % n)
            continue
        if not isinstance(doc, dict):
            setups.append("%s: not an answer document this tool reads (not an object)" % n)
            continue
        prof = doc.get("profile_id", doc.get("profile"))
        if not isinstance(prof, str):
            setups.append("%s: not an answer document this tool reads (its profile is not a text)" % n)
            continue
        facts = doc.get("facts")
        if not isinstance(facts, list) or not all(isinstance(f, dict) for f in facts):
            setups.append("%s: not an answer document this tool reads (its facts are not a list of objects)" % n)
            continue
        out.append((n, prof, facts))
    return out


class TwoFacts(Exception):
    """Two facts of a line's answer kind and id: the kernel stops (kernel/src/claims.rs:1833-1836) and writes no
    answer, so in an answer it left this is a fault of the record, never two words."""


def answer_words(lines, derived, facts, kernel=False):
    """(line index, line, word, in its derived set) for each word read for a built line. kernel False (--answers):
    every fact of the line's answer kind whose values.obligation is the line's id and whose values.word is a text.
    kernel True, AS THE KERNEL READS A LINE (kernel/src/claims.rs:1808-1813 `answers_of`, :1822-1848 `read_answer`,
    :1921-1937 `read_fact`): exactly one such fact, whatever its word, and its word only where its status is `known`
    and values.word a text; none: no word (the one reading of the answer rule the kernel asks then carries none);
    two or more: TwoFacts."""
    for i, line in enumerate(lines):
        if i not in derived:
            continue
        found = [f for f in facts if f.get("kind") == line["answer_kind"] and isinstance(f.get("values"), dict)
                 and f["values"].get("obligation") == line["obligation_id"]] if kernel else facts
        if kernel and len(found) > 1:
            raise TwoFacts(line["obligation_id"])
        for f in found:
            v = f.get("values") if isinstance(f.get("values"), dict) else {}
            if f.get("kind") != line["answer_kind"] or v.get("obligation") != line["obligation_id"]:
                continue
            w = v.get("word")
            if not isinstance(w, str) or (kernel and f.get("status") != "known"):
                continue
            yield i, line, w, w in derived[i][0]


def kernel_words(docs, profiles, refusals, setups):
    """The words of the handed documents: words read, words outside the line's derived set (each a refusal naming
    the profile, the line's id and the word)."""
    written = outside = 0
    for dname, prof, facts in docs:
        if prof not in profiles:
            setups.append("%s: names no profile folder of the tree (%s)" % (dname, canon(prof)))
            continue
        pr, derived = profiles[prof]
        for _i, line, w, inset in answer_words(pr.lines, derived, facts):
            written += 1
            if not inset:
                outside += 1
                refusals.append({"rule": "kernel-word-outside-the-set", "path": "kernel/profiles/%s/CLAIMS-TABLE.json#%s#%s" % (prof, line["obligation_id"], w), "profile": prof, "id": line["obligation_id"], "word": w})
    return {"written": written, "in_set": written - outside, "not_in_set": outside}


def main(argv):
    ap = argparse.ArgumentParser(prog="holds_premise.py", add_help=True)
    ap.add_argument("--repo", required=True)
    ap.add_argument("--base")
    ap.add_argument("--answers", action="extend", nargs="+", default=[])
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    head = os.path.abspath(a.repo)
    kernel = None
    counted = count_items(head)   # the items' own pass, before any rule file is read: its line is on every road
    try:
        hprofiles, refusals, setups, counts, rests = judge(head, head=True, items=True)
        listed = items_listed = None
        gone = []
        if a.base:
            bprofiles, _, bsetups, _ = judge(os.path.abspath(a.base))
            setups.extend("base: " + s for s in bsetups)
            listed = listing(os.path.abspath(a.base), head, bprofiles, hprofiles)
            gone = sorted(set(bprofiles) - set(hprofiles))
            items_listed = items_listing(os.path.abspath(a.base), head)
        if a.answers:
            kernel = kernel_words(answer_documents(a.answers, setups), hprofiles, refusals, setups)
    except (Setup, ValueError, OSError) as x:
        print("holds_premise: setup: %s" % x)
        print(count_line(counted))
        return 2
    except (KeyError, TypeError, AttributeError, IndexError, RecursionError) as x:   # never a traceback read as exit 1
        print("holds_premise: setup: a file of a form this tool does not read (%s)" % type(x).__name__)
        print(count_line(counted))
        return 2
    if listed is None:
        print("holds_premise listing: no base given")
    elif not listed:
        print("holds_premise listing: none")
    else:
        for l in listed:
            print("holds_premise listing: %s %s: %d deciding rows moved, its premises and their ledger entries unchanged" % (shown(l["profile"]), shown(l["id"]), l["rows"]))
    for name in gone:
        print("holds_premise listing: profile %s: held by the base, not by the head" % shown(name))
    for l in items_listed or []:   # never a refusal
        print("holds_premise assumed listing: %s %s" % (l["item"], l["moved"]))
    for r in refusals:
        print("holds_premise refused %s: %s %s %s" % (r["rule"], shown(r["profile"]), shown(r["id"]), shown(r["word"])))
    for s in setups:
        print("holds_premise setup: %s" % shown(s))
    for c in counts:
        print("holds_premise %s: %d lines, %d built, %d holds rests on no premise, %d disproven rests on no premise, "
              "%d rests-on-nothing text refused, %d setup errors; %d built lines with no premise and no theorem"
              % (shown(c["profile"]), c["lines"], c["built"], c["holds_no_premise"], c["disproven_no_premise"],
                 c["rests_on_nothing"], c["setup"], c["bare"]))
    print(count_line(counted))
    for r in rests:
        print("holds_premise assumed item %s: words %s; lines %s" % (r["item"], ", ".join(r["words"]) or "none",
                                                                     ", ".join(r["lines"]) or "none"))
    if kernel is not None:
        print("holds_premise answers: %d words read, %d in the set, %d not in the set"
              % (kernel["written"], kernel["in_set"], kernel["not_in_set"]))
    print("holds_premise: %d profiles, %d refused, %d setup errors, %d listed" % (len(counts), len(refusals), len(setups), len(listed or [])))
    if a.out:
        rep = {"schema": SCHEMA, "listed": listed if listed is not None else [], "refused": refusals,
               "setup": setups, "profiles": counts, "count": len(refusals)}
        if kernel is not None:
            rep["kernel"] = kernel
        rep["assumed"] = {"count": None if counted[1] else len(counted[0]), "items": counted[0], "rests": rests}
        if counted[1]:
            rep["assumed"]["not_read"] = counted[1]
        if items_listed is not None:
            rep["assumed"]["listed"] = items_listed
        try:
            with open(a.out, "w", encoding="utf-8") as h:
                h.write(json.dumps(rep, indent=1, sort_keys=True) + "\n")
        except OSError:
            print("holds_premise: setup: the report cannot be written (%s)" % shown(os.path.basename(a.out)))
            return 2
    return 2 if setups else (1 if refusals else 0)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
