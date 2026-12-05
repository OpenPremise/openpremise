"""A profile group's rule set of the fourteenth operator, written as a Lean term in the operator model's own types;
and, in a second form, one kinds file of the tree's own vocabulary, written the same way (THE VOCABULARY FORM).

    python3.14 -I -B tools/profile_rules_lean.py FOLDER
    python3.14 -I -B tools/profile_rules_lean.py FOLDER --check FILE
    python3.14 -I -B tools/profile_rules_lean.py --vocabulary FILE
    python3.14 -I -B tools/profile_rules_lean.py --vocabulary FILE --check LEANFILE
    python3.14 -I -B tools/profile_rules_lean.py --empty-metadata FOLDER [--check LEANFILE]

FOLDER is a group's folder of a profile's source folder (kernel/profiles/PROFILE/GROUP, PROFILE one path part or
more), given by a path that holds a part named `profiles` (see THE NAME). The first form writes the
Lean text to standard output and exits 0. The second prints nothing and exits 0 where FILE's bytes are that text; where
they are not it writes one line to standard error, `differs: line N` (the first line that differs, counted from 1, or
the line after the shorter text's last), and exits 1. An exit of 1 with no such line is a fault of the program itself,
with the interpreter's trace on standard error. Any other argument list is the usage refusal. An argument list whose
first argument is `--vocabulary` is the vocabulary form's, of exactly two arguments or four, the third `--check`
(any other such list is the usage refusal); every other list is the group form's, unchanged by the second form.

WHAT IT READS. Exactly four files, and, with --check, FILE: RULES.json, KINDS.maker.json and KINDS.answers.json of
FOLDER, and one WORDS.json; plus, where FOLDER sits under `<root>/kernel/profiles/...` and
`<root>/profiles/RULE-TERMS-WIDE.json` or `<root>/profiles/RULE-TERMS-WORDS.json` stands, those opt-in lists alone. Where
the second names FOLDER's group, the words file is the one it names (OWNED WORDS, below). Else the words file is FOLDER's where FOLDER holds an
entry of that name, whatever that entry is; else it is the one in FOLDER's parent, the profile's folder, where a
profile's one words file stands. Where both FOLDER and its parent hold an entry of that name the program refuses: the
two places are two forms of a profile's folder and it reads one. It lists no folder and opens nothing else. Each of the
four is read as bytes, its sha256 taken over those bytes, then parsed as UTF-8 JSON with no key twice at any depth.
The text it prints is the same whichever of the two places the words file stands in: `source` names a file and its
sha256 and no path, and the term's own text calls the four the group's files in both.

OPT-IN WIDENED TERM (`profiles/RULE-TERMS-WIDE.json`). Where `<root>/profiles/RULE-TERMS-WIDE.json` stands (schema
`rule-terms-wide/v1`, a sorted duplicate-free `groups` list of normalized `kernel/profiles/<profile>/<group>` paths,
each naming an existing non-symlink group folder holding `RULES.json`) and names FOLDER's group, the printed module
additionally imports `profiles.RuleSetEmpty` and emits `empties : List EmptyDecl` (each kind's parsed `empty`
declaration, holding `parse_listing`, `parse_empty`, evaluator refusal, listing fit, and `at` `none` presence of
kernel/src/eval/lookup.rs:397-412, 431-456, 483-497, 527-528 directly over the JSON files) and `listedKinds : List
String` (every non-gap `fact_maker` kind of KINDS.maker.json whose `listing` is `document` or `declared`, matching
kernel/src/eval/lookup.rs:506). Where that opt-in file is absent or does not name the group, the printed bytes are
unchanged. NOT ESTABLISHED HERE: the remaining `check_empty` rules of
kernel/src/eval/lookup.rs:467-537 stay unheld by this program and remain the compiled evaluator's refusal, namely
same-file and cross-group E2/E3 checks (lines 499-518: `EmptyKindUnknown`, `EmptyKindItself`,
`EmptyKindNotListedMaker`, `EmptyKindOpenIdentity`, `EmptyOperandUndeclared`, `EmptyWordOutside`), operand work-table
and `work_kinds` checks (lines 470-478, 522-526, 529-531 against `kernel/vocab/KIND-FILE.json`, including same-group
`EmptyWorkWithoutId`), and `Empty::At.none` itself, which is omitted from the printed `EmptyDecl` record `(kind,
operand, word)` (see profiles/RuleSetEmpty.lean:37-60).

OWNED WORDS (`profiles/RULE-TERMS-WORDS.json`). A profile's served WORDS.json is the join of its own committed words
file and the words file of every pack on the profile (tools/oppack.py), so a term printed over it would carry every
sibling's answer stamps and its sum, and move whenever a pack is added. Where `<root>/profiles/RULE-TERMS-WORDS.json`
stands (schema `rule-terms-words/v1`; `groups` a list sorted by `folder`, no folder twice, of objects of exactly
`folder`, a normalized `kernel/profiles/<profile>/<group>` path naming an existing non-symlink group folder, and
`words`) and names FOLDER's group, the words file is the one `words` names, read as the four are, and neither FOLDER's
nor its parent's. `words` is one of two paths from the root: `packs/<stack>/<group>.oppack/WORDS.json`, the pack's own
words file (<stack> the profile's parts joined by hyphens, <group> the group folder's name); or
`profiles/RULE-TERMS-WORDS/<profile>/WORDS.json`, the profile's committed words file, carried for the profile's other
groups. Any other path is refused (`shape`), a file absent or not regular is refused (`unreadable`), and so is a listed
group whose folder holds a WORDS.json of its own. So a pack's term prints and binds its own words and stamps, never a
sibling's, and is the pack's Proof.lean byte for byte; a profile's other groups print over the words file they were
printed over before any pack was added. The list and the carried files are written by the pack compiler into the
checkout it stages; no commit holds them. Where the list is absent, or does not name the group, the words file is read
as before and the printed bytes are unchanged. That the owner's words are the served words' part for the group (the
same words, readings and order; its stamps among the served ones, equal) is the compiler's to hold, not this program's.

WHAT IT WRITES. One Lean module, UTF-8 (ASCII but for the two brackets of Lean's anonymous constructor, the product
sign in two types, and any character above U+007E a text of the files holds), a line feed after every line: the
import of the file that holds the model's `Lookup` (profiles/RuleSetLookups.lean, which imports profiles/RuleSet.lean),
of the gap unit's file (profiles/RuleSetGaps.lean) and of grammar/OpsFold.lean, a module text, and inside the
namespace Assure.<Name>Rules (see THE NAME) these definitions, in this order:
  source       the four file names, each with the sha256 of its bytes;
  rule0 ...    one EachRule a row of RULES.json, in the file's order: the row's 23 columns as the row reader's model
               decodes them (grammar/E1Sched.lean `decode`: a binding by its name, a selector item by its field, a
               parameter by its key with the empty text for a value that is no text), the kinds the row reads (its
               input kinds, then its bindings' kinds), the kind of the binding its `relation` names and that
               relation's order, and its key, table, stamp and expected list as the evaluator decodes them
               (kernel/src/eval/types.rs `from_json`: a member predicate carries its set and an empty value, a cmp
               predicate its value and order, a literal or type predicate its value; an expected entry's stamp is
               its literals, field by field), and its cap; a row whose declaration is over the first figure
               preceded by the two lines of THE TWO BOUNDS, and one over the second refused;
  rules        the list of them;
  makerKinds   KINDS.maker.json's kinds as the model's KindDecl: the id, and each operand's name, type, nullable,
               closed list of words, sort and names; no operand copies a count and no kind is a count kind (an
               operand that declares copy_of is refused);
  answerKinds  KINDS.answers.json's, the same way;
  members      the memberships alone (way `member`) of the two kinds files, maker kinds first, each kind's in its
               declared order, each the record of eight fields: the asking kind, its identity operands, the
               lookup's name, the kind looked in, the key, the some word, the none word, and what makes the list
               whole (`.unsaid` where the declaration says nothing, `.always`, or `.at "<operand>" "<word>"`). The
               key is the list of its pairs in declared order, a pair `(.operand "<asker>", "<in>")`, or, where its
               left side is a literal, `(.literal (.str "<word>"), "<in>")` or `(.literal (.bool true), "<in>")`
               (`false` the same way). A pair whose asker side names an earlier copy of the same kind prints as an
               operand: the file does not tell the two apart and neither does this program. For a group whose
               lookups are all memberships keyed on one pair of operands it holds what it held before this list was
               widened, in the same order, each key now a list of one pair;
  lookups      every lookup of the two kinds files, in the same order (maker kinds first, kind by kind in the file's
               order, within a kind in declared order): a membership as `.member` of the same text `members` holds;
               a copy (way `copy`) as `.copy` of the record of six fields: the asking kind, the name, the kind
               looked in, the key, the operand it takes, and its whole as `none` where the declaration names none,
               else `some (<the whole>)`; a count (way `count`) as `.count` of the record of four fields: the
               asking kind, the name, the kind counted, the key. In every term, the empty list where the files
               declare no lookup. That `members` is the memberships of `lookups` in order is not printed: a
               profile's load file holds it, decided, and the term is data and nothing else;
  emptyKinds   the ids of the kinds that declare an `empty`, in the files' order;
  empties      (opt-in widened groups alone) the parsed `EmptyDecl` records for those kinds, in the same order;
  listedKinds  (opt-in widened groups alone) the ids of non-gap `fact_maker` kinds of KINDS.maker.json whose
               `listing` is `document` or `declared` (kernel/src/eval/lookup.rs:506);
  gapConstructs the gap constructs the group's own two kinds files declare (`gap_constructs`), the maker kinds
               file's, then the answer kinds file's, each in its order, each the record of four fields: the id, the
               work, `.list [<the kinds>]` and the extents. In every term, the empty list where none is declared,
               and the empty list a file writes prints so too (a group's term never prints `.every`: see the
               shapes refused);
  operandKeys  one item for every operand of the two files' kinds that carries at least one of the four operand
               keys kind_operand, construct_kind_operand, construct_extent_operand and construct_ground_operand,
               maker kinds first, kinds and operands in declared order: the kind's id, the operand's name, and the
               four in that order, each `some "<text>"` or `none`. In every term, the empty list where none
               carries one. An operand's own printed record is the same with these keys and without them;
  words        WORDS.json as the model's WordsFile: the one word whose reading is `none` as the no-case word, each
               word of `words` with its reading (none for the no-case word) and no work, and the order;
  answerStamps WORDS.json's answer kinds, each with its stamp fields and their literals.

THE NAME. <Name> is made from FOLDER's path as it is given, and from nothing else. The path is cut at slashes and
at backslashes (on every system, also where a backslash is a character of a file's name); an empty part and a part
`.` are dropped, and a part `..` is a part like any other; the parts that follow the LAST part named `profiles` are
taken, each cut at hyphens and underscores into pieces whose first character is raised where it is a letter, and
joined. kernel/profiles/pg-declared/superuser gives PgDeclaredSuperuser; a profile of two parts gives all three
(kernel/profiles/LANGUAGE/NAME/GROUP). The program resolves no path and looks at no folder above FOLDER for this: a
part named `profiles` counts wherever it stands in the path as given, also above the tree where the path is
absolute, so FOLDER is to be given by its path from the tree's root. A FOLDER given by a path that holds no part
named `profiles` is refused (`folder_name`), whatever folder it is, and so is one in which fewer than two parts
follow the last such part. So a path whose last part is named `profiles` (a group of that name), or whose last part
but one is (a group of a profile whose own last part has that name), is refused (`folder_name`): by its own path
such a group cannot be printed. Where an earlier part of a profile of several parts has that name nothing is
refused: the parts up to it are left out of the name. Where the joined pieces are no Lean name (a capital letter,
then letters and digits) the folder is refused (`folder_name`), in one of two sentences: "the folder's last two
path parts do not give a Lean name" where exactly two parts follow the last part named `profiles`, which are then
the path's last two; "the parts that follow the last part named profiles do not give a Lean name" where more than
two follow. THE NAME IS NOT ONE-TO-ONE WITH THE PATH. The cut at hyphens
and underscores makes one name of lang/a-b/c and of lang/a/b-c; so do, among other ways, a hyphen for an underscore,
a hyphen at a part's start or end or two together, a letter already raised where a cut would raise it, a part of
hyphens and underscores alone (it gives no piece and still counts as a part), a first character outside ASCII that
the language raises to one ASCII letter or more, and the parts left out before a later part named `profiles`
(kernel/profiles/x/profiles/a/b prints as kernel/profiles/a/b does). Nothing in this program holds
two folders of one name apart. The tree's job profile-rule-terms runs the base commit's copy of this program over
each group folder under the head's kernel/profiles, and does, among those it prints: two of them whose term is one
file are a finding there; a folder this program refuses gives that job no name and is no finding there.

THE TWO GAP LISTS are what the group's OWN two kinds files declare, as the term's kinds are. Where a profile's head
hands tree vocabulary files to a check, those files declare more constructs and the gap kind itself, and THE TERM
CARRIES NONE OF THAT; the vocabulary form prints those files, each by itself. No row and no lookup of the term reads a
construct; through the four operand keys the read decides a fact's admission and finds a gap's ground.

THE VOCABULARY FORM. FILE is one kinds file of the tree's own vocabulary (kernel/vocab/SYN-KINDS.json, PYSYN-KINDS.json,
TRUNK-KINDS.json: the files a profile's HEAD.json names in `tree_vocabulary`). The program reads FILE and, with --check,
LEANFILE, and nothing else: no words file, no form file and no folder. FILE is read as the four are, by the same reader
and the same refusals. The exits and the `differs` line are the group form's. It writes one Lean module, UTF-8 under
the same rule, a line feed after every line: the import of the files that hold the model's KindDecl
(grammar/Ops.lean), GapKind (grammar/OpsLookup.lean) and the gap unit's records (profiles/RuleSetGaps.lean), and no
file of a profile; a module text; and inside the namespace Assure.Vocabulary.<KEY>, where KEY is FILE's own top
member `lean`, these definitions, in this order:
  source        FILE's last path part with the sha256 of its bytes: a name and a sum, no path, as a group's. The
                path is cut as THE NAME cuts a folder's, at slashes and backslashes, an empty part and a part `.`
                dropped;
  kinds         FILE's kinds as the model's KindDecl, in the file's order, by the reader that prints a group's
                makerKinds and with its refusals (an operand that declares copy_of; an operand's `work` held to its
                shape and no part of the term);
  gapKinds      one GapKind for each gap kind of FILE, in the file's order, by THE GAP KIND's rule below; the empty
                list where the file has none;
  operandKeys   as a group's term prints them, of FILE's kinds;
  gapConstructs as a group's term prints them, of FILE's `gap_constructs`, but that HERE ALONE a construct whose
                kinds is the form's fixed word `every_kind` prints `.every` (a group's term still refuses it). Any
                other text in place of the list is refused as in a group's file. The program reads no form file
                and does not hold which file may write the word (kernel/vocab/KIND-FILE.json, every_kind_prefix:
                the file of prefix `trunk`): the kernel's load holds that.
THE NAME OF THE VOCABULARY FORM is KEY and nothing else: not FILE's path. A FILE that is a JSON object with no member
`lean` is refused (`vocabulary_name`), and so is one whose `lean` is no text or is no Lean name (a capital letter, then
letters and digits), before any other key of FILE is read; a FILE that is no object is refused (`shape`). Today's three
keys are TrunkKind, SynKind and PysynKind. Two files of one key print one namespace, and nothing here holds them
apart.
THE GAP KIND's RULE, as grammar/OpsLookup.lean's text on GapKind gives it (kernel/src/eval/lookup.rs, `is_gap_kind`,
`withheld_operand`, `extent_operand`, and the refs of `named_fact`): a kind is a gap kind where ONE OF ITS OPERANDS
carries both `construct_kind_operand` and `construct_extent_operand`. `withheld` is the first
`construct_kind_operand` among the kind's operands in declared order, whichever operand carries it; `extent` the first
`construct_extent_operand`; `refs` the names, in declared order, of its operands of type reference whose
`kind_operand` IS the withheld operand (an operand of type reference whose kind operand is another is left out, and so
is one of another type), the ground among them if it is one; `ground` the first `construct_ground_operand`, or
none. The four keys are read as texts and nothing more: that the operands they name are the kind's own, of which
type, is the kernel's load's to hold, and a file that load refuses may print here.
WHAT THE VOCABULARY FORM REFUSES beyond a group's kinds file. A kind that declares lookups (a list of at least one; the
empty list is the `shape` refusal a group's file meets) is refused (`vocabulary_lookup`, the kind named), and so is a
kind that declares an `empty` (`vocabulary_empty`, the kind named): the form prints no `members`, no `lookups` and no
`emptyKinds`, and these refusals stand where printing nothing would leave them out silently. No vocabulary file
declares either today. The form prints no rule, no word and no lookup; nor a file's schema, name, prefix, lean (but as
the namespace) or max_id_length, nor a kind's lean, writer, listing or omit, as a group's term leaves them out.

WHAT THE TERM LEAVES OUT. A binding's key; a selector item's kind and value; a kinds file's schema, name, prefix, lean
and max_id_length; a kind's lean, writer, listing and omit (for opt-in widened groups in profiles/RULE-TERMS-WIDE.json,
non-gap `fact_maker` kinds of KINDS.maker.json with non-source `listing` are collected in `listedKinds`, while `omit`
and per-kind `writer` and `listing` values are still left out); what a kind's `empty` says beyond its presence for
non-widened groups (for opt-in widened groups, `empties` prints each kind's `gaps`, `always`, or `at` triple `(kind,
operand, word)`, leaving out `Empty::At.none`); an operand's `work`; WORDS.json's schema. An operand's `work` is
admitted and held to its shape as the kernel's reader
holds it (kernel/src/eval/kinds.rs: on a string operand with a closed list, an object from words of that list, each
once, to texts of the form [a-z][a-z0-9_]{0,63}, the form that file's line 61 gives) and is no part of the term: a
kinds file prints the same text, byte for byte, with the member and without it, but for the sha256 that `source` gives
the file, which binds its bytes. What it bears on is the load's check of a kind's `empty` (kernel/src/eval/lookup.rs,
check_empty) and the work the claims word names for what withheld a list (kernel/src/claims.rs, withheld_work);
the term therefore says nothing of either. The term does not determine the files' bytes; `source`
binds them by their sha256.

THE TWO BOUNDS. THE SIZE OF A DECLARATION is the count of bytes of its printed text, UTF-8, from its doc line to its
last line, the line feeds included (the last line's too), as the program is about to write it (Lean's two brackets
already in place, three bytes each). A ROW's DECLARATION (`def ruleN`) WHOSE SIZE IS OVER THE FIRST FIGURE,
TERM_BOUNDS_OVER = 262,144 bytes, is preceded, directly before its doc line, by exactly these two lines, in this order,
which are not counted in its size:
    set_option maxRecDepth 16384 in
    set_option maxHeartbeats 1600000 in
ONE OVER THE SECOND FIGURE, TERM_SIZE_REFUSED = 1,048,576 bytes, is refused (`declaration_size`), the row named with its
size: a rule that large is to be split in the rule set, and the bounds are not raised to meet it. The rows are printed
in the file's order, so the refused row is the first such row; a refusal met before it (of the kinds files, the words
file or an earlier row) comes first.
The two option figures are the constants MAX_REC_DEPTH and MAX_HEARTBEATS, and the measure they come from is this:
the declared PostgreSQL row-security group's term (1,219,360 bytes) holds one row's declaration of 783,048 bytes;
Lean 4.35.0 stops in that declaration on its heartbeats bound where both options are at their defaults, and on its
recursion depth where the heartbeats alone are raised; with both raised to these figures before that one declaration
the file compiles in under a minute through the gate (ci/tools/lean_check.py, LEAN_TIMEOUT_S = 300), and with either
alone it does not. Every other term the tree held when the bounds were set has its largest declaration under 33,000
bytes, and that group's second largest row (147,222 bytes) compiles with nothing added: the first figure stands above
both. Both option names are among the three that gate allows (its ALLOWED_OPTIONS); this program does not read it.
NO OTHER DECLARATION TAKES THE TWO LINES: not `source`, the kinds lists, the lookups, the words, the answer stamps or
`rules`; a term whose rows are all at or under the first figure prints byte for byte as it did before the bounds. The
vocabulary form prints no row and takes neither line. `--check` holds a file to the print as before: a term printed
before the bounds for a group with a row over the first figure differs (`differs: line N`, N the first of the two
lines before the first such row) and is to be printed again.

A REFUSAL is one line on standard error, its code and then words, and exit 2; nothing is written to standard output.
The codes: usage; declaration_size (a row's declaration over the second figure of THE TWO BOUNDS, the row and its
size named); vocabulary_name, vocabulary_lookup and vocabulary_empty (the vocabulary form's own: see THE
VOCABULARY FORM); folder_name (FOLDER's path holds no part named `profiles`, or fewer than two parts follow its last
such part, or the parts that follow it do not give a Lean name, said of the path's last two parts where exactly two
follow and of the parts that follow where more do: see THE NAME); unreadable (one of the files is
absent, is no regular file, is not UTF-8, is not JSON, is nested too deeply, or holds a key twice; or a words file
stands both in FOLDER and in its parent); shape (a value is
not of the form this program prints; among them: a key it does not know or one it needs and does not find, a value
of another type, a row whose operation is not O14, a relation that names none of the row's bindings, a cap that is
no integer of at least 1, a table of no line, an expected entry whose stamp holds a field that is no literal, a
lookup whose way is none of the three (member, copy, count), a pair of a key off its form (an object of exactly
`in` and one of `asker` or `literal`: both sides, or neither, or another member), a number of pairs outside its
bound (one to four on a membership and a copy, none to four on a count), a literal that is no word and no truth
value, a copy with a some or none word, a count with any of take, some, none or whole, an empty list of lookups, a
count kind, an operand that declares copy_of, a null where a key may be left out, a gap construct that is not an
object of exactly the keys id, work, kinds and extents (id a text, work, kinds and extents lists of texts), a text
in place of a construct's list of kinds (the place of the form's fixed word, which a group's kinds file never holds,
so a group's term never prints `.every`; in the vocabulary form, a text but that word), an operand key beyond the
eleven admitted (the six printed, `work`, and the four operand keys, each a text), a `work` on an operand whose type
is not string or that has no words, a `work` that is not an object, a key of it that is no word of the operand's
closed list, a text beside such a word that is not of the form [a-z][a-z0-9_]{0,63}, a word with two readings or with
none, not exactly one word whose reading is `none`, a reading that is none of the four, a text with an unpaired
surrogate); the words name the file and the place, and a character of the files outside 0x20 to 0x7E is shown in them
as a question mark, so that a refusal is one line.

WHAT IT DOES NOT DO. It is no load of the rule set: it holds no rule of the evaluator's load (kernel/src/eval/admit.rs)
and checks no kind, word or pattern against another file. Nor does it hold the refusals of the evaluator's own
readers (kernel/src/eval/rows.rs, types.rs, kinds.rs, lookup.rs, words.rs) beyond its list of shapes: the order of
a row's columns or of a words file's keys, a name's or a word's pattern, a number's range, a list that may not be
empty, two operands or two bindings of one name; a file those readers refuse may print here. It holds none of the
kernel's own checks of a lookup: that a taken operand is one of the kind looked in, that a key names a copy declared
earlier and no deeper, that a literal is a word of the operand's closed list; nor any rule of the kernel's about the
four operand keys (which operand may carry which, the types they must have), which the kernel's load holds; nor any
check of a gap against its construct: a file the kernel's load refuses may print here. It runs nothing,
imports nothing of the tree, reads no clock, no environment and no locale; its output is a function of the four
files' bytes, of the parts of FOLDER's path that follow its last part named `profiles`, and, where FOLDER sits under
`<root>/kernel/profiles/...`, of `<root>/profiles/RULE-TERMS-WIDE.json` and `<root>/profiles/RULE-TERMS-WORDS.json`
when present, and of the words file the second names for the group (in the vocabulary form, of
FILE's bytes and its last path part). Whether the term means
what the evaluator reads from the same four files is not established by this program or by its check: the check
ties the Lean file's bytes to this program's print, and the tie of the print to the evaluator's decoding is a
reader's until a row holds it.
Standard library only."""
from __future__ import annotations

import hashlib
import json
import os
import re
import sys

FILES = ("RULES.json", "KINDS.maker.json", "KINDS.answers.json", "WORDS.json")
ROW_COLUMNS = ("rule_id", "profile", "schema_version", "phase", "priority", "source_order", "input_kind", "bindings",
               "selector", "operation", "parameters", "domain", "cap", "coverage_required", "question", "unknown",
               "refusal", "scope", "emit", "evidence", "order", "literal_refs", "policy_refs")
PARAMETERS = ("relation", "keys", "table", "stamp", "expects")
STRATA = {"source_snapshot": "sourceSnapshot", "parse_binding": "parseBinding",
          "registration_composition": "registrationComposition", "guard_credential_control": "guardCredentialControl",
          "closure": "closure", "candidate_model_projection": "candidateModelProjection",
          "exploration_grading": "explorationGrading", "served_projection": "servedProjection"}
QUESTIONS = {"exact_count": "exactCount", "exists_false": "existsFalse", "all_true": "allTrue", "unique": "unique",
             "empty": "empty", "other": "other"}
REASONS = {"unread": "unread", "ambiguous": "ambiguous", "unsupported": "unsupported", "parse_failed": "parseFailed",
           "bound_exhausted": "boundExhausted", "missing_input": "missingInput",
           "incomplete_traversal": "incompleteTraversal"}
SCOPES = {"scoped": "scoped", "global": "global"}
ORDERS = {"source": "source", "registration": "registration", "precedence": "precedence", "witness": "witness",
          "unordered": "unordered"}
KEY_TYPES = {"string": "string", "int": "int", "locator": "locator", "identity": "identity"}
CMP_OPS = {"lt": "lt", "le": "le", "eq": "eq", "ge": "ge", "gt": "gt"}
OUTCOMES = {"selection": "selection", "withheld": "withheld", "refused": "refused", "emit": "emit",
            "unknown": "unknown"}
OPERAND_TYPES = {"string": "string", "integer": "integer", "boolean": "boolean", "kind": "kind",
                 "reference": "reference"}
SORTS = {"identity": "identity", "value": "value", "note": "note"}
READINGS = {"holds": "some .holds", "disproven": "some .disproven", "not_established": "some .notEstablished",
            "none": "none"}
KINDS_FILE_KEYS = ("schema", "name", "prefix", "lean", "max_id_length", "kinds", "gap_constructs")
KINDS_FILE_REQUIRED = ("schema", "name", "prefix", "lean", "max_id_length", "kinds")
CONSTRUCT_KEYS = ("id", "work", "kinds", "extents")
# The form file's fixed word (kernel/vocab/KIND-FILE.json, every_kind_word), which only the form's own file may hold
# in place of a construct's list of kinds; the program reads no form file and names the word it refuses.
EVERY_KIND = "every_kind"
KIND_KEYS = ("id", "lean", "writer", "operands", "listing", "omit", "lookups", "empty")
KIND_REQUIRED = ("id", "lean", "writer", "operands")
# The four keys an operand may carry beside the seven, each a text; none is part of the operand's printed record.
OPERAND_LINKS = ("kind_operand", "construct_kind_operand", "construct_extent_operand", "construct_ground_operand")
OPERAND_KEYS = ("name", "type", "nullable", "words", "sort", "names", "work") + OPERAND_LINKS
OPERAND_REQUIRED = ("name", "type", "nullable", "sort")
MEMBER_KEYS = ("name", "way", "in", "key", "some", "none", "whole")
MEMBER_REQUIRED = ("name", "way", "in", "key", "some", "none")
COPY_KEYS = ("name", "way", "in", "key", "take", "whole")
COPY_REQUIRED = ("name", "way", "in", "key", "take")
COUNT_KEYS = ("name", "way", "in", "key")
COUNT_NOT = ("take", "some", "none", "whole")
PAIR_SIDES = ("asker", "literal")
MOST_PAIRS = 4
# The form kernel/src/eval/kinds.rs (line 61, IDENT) holds the text beside a word of an operand's `work` to.
WORK_ID = re.compile(r"[a-z][a-z0-9_]{0,63}\Z")
KIND_ID = re.compile(r"[a-z][a-z0-9]{0,7}\.[a-z][a-z0-9_]{0,63}\Z")
WORD_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}\Z")
EMPTY_AT_KEYS = ("kind", "operand", "word", "none")
EMPTY_AT_REQUIRED = ("kind", "operand", "word", "none")
WORDS_KEYS = ("schema", "answer_kinds", "count_kinds", "words", "readings", "order")
LEAN_NAME = re.compile(r"[A-Z][A-Za-z0-9]*\Z")
# The two characters this program writes Lean's brackets with are never left bare inside a string literal.
SHORT_ESCAPES = {'"': '\\"', "\\": "\\\\", "\n": "\\n", "\r": "\\r", "\t": "\\t", "<": "\\x3c", ">": "\\x3e"}
WIDTH = 118
# THE TWO BOUNDS: a row's declaration whose size (its printed bytes, UTF-8, doc line to last line, line feeds
# included) is over TERM_BOUNDS_OVER is preceded by the two option lines; one over TERM_SIZE_REFUSED is refused. The
# option figures are the ones measured on the declared PostgreSQL row-security group's row of 783,048 bytes (the
# opening text).
TERM_BOUNDS_OVER = 262144
TERM_SIZE_REFUSED = 1048576
MAX_REC_DEPTH = 16384
MAX_HEARTBEATS = 1600000
TERM_BOUNDS = ("set_option maxRecDepth " + str(MAX_REC_DEPTH) + " in",
               "set_option maxHeartbeats " + str(MAX_HEARTBEATS) + " in")
# The modules the records need: the one that holds `Lookup` (it imports profiles/RuleSet.lean), the gap unit's,
# and (for opt-in widened groups) the empty-relation module holding `EmptyDecl`.
LOOKUP_MODULE = "profiles.RuleSetLookups"
GAPS_MODULE = "profiles.RuleSetGaps"
EMPTY_MODULE = "profiles.RuleSetEmpty"
WIDE_LIST_NAME = "RULE-TERMS-WIDE.json"
WIDE_SCHEMA = "rule-terms-wide/v1"
WORDS_LIST_NAME = "RULE-TERMS-WORDS.json"
WORDS_LIST_SCHEMA = "rule-terms-words/v1"
USAGE = "FOLDER, or FOLDER --check FILE, or --vocabulary FILE, or --vocabulary FILE --check LEANFILE"
USAGE_EMPTY_METADATA = "--empty-metadata FOLDER [--check LEANFILE]"


class Refusal(Exception):
    def __init__(self, code, words):
        super().__init__(words)
        self.code = code
        self.words = words


def shape(where, words):
    return Refusal("shape", where + ": " + words)


def no_repeats(pairs):
    out = {}
    for key, value in pairs:
        if key in out:
            raise ValueError("the key " + key + " is written twice")
        out[key] = value
    return out


def read_json(folder, name):
    return read_file(os.path.join(folder, name), name)


def read_file(path, name):
    """The file at `path`, named `name` in a refusal: its JSON document and the sha256 of its bytes."""
    if not os.path.isfile(path) or os.path.islink(path):
        raise Refusal("unreadable", name + ": absent, or no regular file")
    try:
        with open(path, "rb") as handle:
            raw = handle.read()
    except OSError as error:
        raise Refusal("unreadable", name + ": " + str(error.strerror))
    try:
        document = json.loads(raw.decode("utf-8"), object_pairs_hook=no_repeats)
    except RecursionError:
        raise Refusal("unreadable", name + ": nested too deeply")
    except ValueError as error:
        raise Refusal("unreadable", name + ": " + str(error))
    return document, hashlib.sha256(raw).hexdigest()


# The values a place may hold.

def obj(value, where, keys, required=None):
    """A JSON object whose keys are among `keys` and hold every key of `required` (all of `keys` where none)."""
    if type(value) is not dict:
        raise shape(where, "not an object")
    for key in value:
        if key not in keys:
            raise shape(where, "the key " + key + " is not one this program prints")
    for key in (keys if required is None else required):
        if key not in value:
            raise shape(where, "the key " + key + " is absent")
    return value


def text(value, where):
    if type(value) is not str:
        raise shape(where, "not a text")
    return value


def texts(value, where):
    if type(value) is not list:
        raise shape(where, "not a list")
    return [text(item, where + "[" + str(index) + "]") for index, item in enumerate(value)]


def items(value, where):
    if type(value) is not list:
        raise shape(where, "not a list")
    return value


def nat(value, where):
    if type(value) is not int or value < 0:
        raise shape(where, "not an integer of at least 0")
    return value


def flag(value, where):
    if type(value) is not bool:
        raise shape(where, "not true or false")
    return value


def word_of(value, where, table):
    name = text(value, where)
    if name not in table:
        raise shape(where, name + " is not one of " + ", ".join(table))
    return table[name]


# Lean text.

def lean_string(value, where):
    """A Lean string literal that reads back as exactly these characters: a character above U+007E stands as itself,
    and the two angle characters, which this program writes Lean's brackets with, are written as escapes."""
    pieces = []
    for char in value:
        code = ord(char)
        if 0xD800 <= code <= 0xDFFF:
            raise shape(where, "an unpaired surrogate in a text")
        if char in SHORT_ESCAPES:
            pieces.append(SHORT_ESCAPES[char])
        elif code < 0x20 or code == 0x7F:
            pieces.append("\\u%04x" % code)
        else:
            pieces.append(char)
    return '"' + "".join(pieces) + '"'


def lean_list(parts):
    return "[" + ", ".join(parts) + "]"


def lean_strings(values, where):
    return lean_list(lean_string(value, where) for value in values)


def lean_option(value, where):
    return "none" if value is None else "some " + lean_string(text(value, where), where)


def block(head, parts, indent):
    """A list as one line where it fits the width, else one part a line."""
    one = head + lean_list(parts)
    if len(one) + indent <= WIDTH:
        return [" " * indent + one]
    lines = [" " * indent + head + "["]
    for index, part in enumerate(parts):
        lines.append(" " * (indent + 2) + part + ("," if index + 1 < len(parts) else "]"))
    return lines


# RULES.json.

def field_name(value, where):
    return text(obj(value, where, ("name",))["name"], where + ".name")


def predicate(value, where):
    if type(value) is not dict or "kind" not in value:
        raise shape(where, "not a predicate")
    kind = text(value["kind"], where + ".kind")
    if kind == "member":
        obj(value, where, ("kind", "field", "set"))
        return ("<.member, <" + lean_string(field_name(value["field"], where + ".field"), where) + '>, "", '
                + lean_strings(texts(value["set"], where + ".set"), where) + ", none>")
    if kind == "cmp":
        obj(value, where, ("kind", "field", "value", "op"))
        return ("<.cmp, <" + lean_string(field_name(value["field"], where + ".field"), where) + ">, "
                + lean_string(text(value["value"], where + ".value"), where) + ", [], some ."
                + word_of(value["op"], where + ".op", CMP_OPS) + ">")
    if kind in ("literal", "type"):
        obj(value, where, ("kind", "field", "value"))
        return ("<." + kind + ", <" + lean_string(field_name(value["field"], where + ".field"), where) + ">, "
                + lean_string(text(value["value"], where + ".value"), where) + ", [], none>")
    raise shape(where + ".kind", kind + " is not a predicate's kind")


def table_line(value, where):
    obj(value, where, ("rank", "when", "outcome", "reason_ref"))
    when = [predicate(item, where + ".when[" + str(index) + "]")
            for index, item in enumerate(items(value["when"], where + ".when"))]
    return ("<" + str(nat(value["rank"], where + ".rank")) + ", " + lean_list(when) + ", ."
            + word_of(value["outcome"], where + ".outcome", OUTCOMES) + ", "
            + lean_option(value["reason_ref"], where + ".reason_ref") + ">")


def stamp_entry(value, where):
    obj(value, where, ("out", "from_field", "literal"))
    source = "none" if value["from_field"] is None else (
        "some <" + lean_string(field_name(value["from_field"], where + ".from_field"), where) + ">")
    return ("<<" + lean_string(field_name(value["out"], where + ".out"), where) + ">, " + source + ", "
            + lean_option(value["literal"], where + ".literal") + ">")


def stamp_entries(value, where):
    return [stamp_entry(item, where + ".entries[" + str(index) + "]")
            for index, item in enumerate(items(obj(value, where, ("entries",))["entries"], where + ".entries"))]


def expected(value, where):
    obj(value, where, ("rule_id", "stamp"))
    pairs = []
    entries = items(obj(value["stamp"], where + ".stamp", ("entries",))["entries"], where + ".stamp.entries")
    for index, entry in enumerate(entries):
        place = where + ".stamp.entries[" + str(index) + "]"
        obj(entry, place, ("out", "from_field", "literal"))
        if entry["from_field"] is not None or entry["literal"] is None:
            raise shape(place, "an expected entry stamps a field that is no literal")
        pairs.append("(" + lean_string(field_name(entry["out"], place + ".out"), place) + ", "
                     + lean_string(text(entry["literal"], place + ".literal"), place) + ")")
    return "<" + lean_string(text(value["rule_id"], where + ".rule_id"), where) + ", " + lean_list(pairs) + ">"


def rule(value, index):
    where = "RULES.json[" + str(index) + "]"
    obj(value, where, ROW_COLUMNS)
    if text(value["operation"], where + ".operation") != "O14":
        raise shape(where + ".operation", "a row whose operation is not O14 is not printed")
    bindings = []
    for place, item in enumerate(items(value["bindings"], where + ".bindings")):
        at = where + ".bindings[" + str(place) + "]"
        obj(item, at, ("name", "fact_kind", "key"))
        text(item["key"], at + ".key")
        bindings.append((text(item["name"], at + ".name"), text(item["fact_kind"], at + ".fact_kind")))
    selector = []
    for place, item in enumerate(items(value["selector"], where + ".selector")):
        at = where + ".selector[" + str(place) + "]"
        obj(item, at, ("kind", "field", "value"))
        selector.append(text(item["field"], at + ".field"))
    parameters = value["parameters"]
    if type(parameters) is not dict or sorted(parameters) != sorted(PARAMETERS):
        raise shape(where + ".parameters", "not the five parameters of the fourteenth operator")
    relation = obj(parameters["relation"], where + ".parameters.relation", ("facts", "order"))
    named = text(relation["facts"], where + ".parameters.relation.facts")
    kinds = [kind for name, kind in bindings if name == named]
    if not kinds:
        raise shape(where + ".parameters.relation.facts", named + " names none of the row's bindings")
    cap = value["cap"]
    if type(cap) is not int or cap < 1:
        raise shape(where + ".cap", "not an integer of at least 1")
    input_kind = texts(value["input_kind"], where + ".input_kind")
    keys = []
    for place, item in enumerate(items(parameters["keys"], where + ".parameters.keys")):
        at = where + ".parameters.keys[" + str(place) + "]"
        obj(item, at, ("field", "key_type"))
        keys.append("<<" + lean_string(field_name(item["field"], at + ".field"), at) + ">, ."
                    + word_of(item["key_type"], at + ".key_type", KEY_TYPES) + ">")
    rows = items(obj(parameters["table"], where + ".parameters.table", ("rows",))["rows"],
                 where + ".parameters.table.rows")
    if not rows:
        raise shape(where + ".parameters.table.rows", "a table of no line")
    lines = [table_line(item, where + ".parameters.table.rows[" + str(place) + "]")
             for place, item in enumerate(rows)]
    stamp = stamp_entries(parameters["stamp"], where + ".parameters.stamp")
    expects = [expected(item, where + ".parameters.expects[" + str(place) + "]")
               for place, item in enumerate(items(parameters["expects"], where + ".parameters.expects"))]
    column = lambda name: where + "." + name
    row = [
        "rule_id := " + lean_string(text(value["rule_id"], column("rule_id")), where),
        "profile := " + lean_string(text(value["profile"], column("profile")), where),
        "schema_version := " + str(nat(value["schema_version"], column("schema_version"))),
        "phase := ." + word_of(value["phase"], column("phase"), STRATA),
        "priority := " + str(nat(value["priority"], column("priority"))),
        "source_order := " + str(nat(value["source_order"], column("source_order"))),
        "input_kind := " + lean_strings(input_kind, where),
        "bindings := " + lean_strings([name for name, _ in bindings], where),
        "selector := " + lean_strings(selector, where),
        "operation := .decideEach",
        "parameters := " + lean_list("(" + lean_string(key, where) + ", "
                                     + lean_string(item if type(item) is str else "", where) + ")"
                                     for key, item in parameters.items()),
        "domain := " + lean_option(value["domain"], column("domain")),
        "cap := some " + str(cap),
        "coverage_required := "
        + ("true" if flag(value["coverage_required"], column("coverage_required")) else "false"),
        "question := ." + word_of(value["question"], column("question"), QUESTIONS),
        "unknown := ." + word_of(value["unknown"], column("unknown"), REASONS),
        "refusal := " + lean_option(value["refusal"], column("refusal")),
        "scope := ." + word_of(value["scope"], column("scope"), SCOPES),
        "emit := " + lean_string(text(value["emit"], column("emit")), where),
        "evidence := " + lean_strings(texts(value["evidence"], column("evidence")), where),
        "order := " + lean_strings(texts(value["order"], column("order")), where),
        "literal_refs := " + lean_strings(texts(value["literal_refs"], column("literal_refs")), where),
        "policy_refs := " + lean_strings(texts(value["policy_refs"], column("policy_refs")), where),
    ]
    out = ["/-- RULES.json, row " + str(index) + ". -/", "def rule" + str(index) + " : EachRule where", "  row :="]
    line = "    {"
    for place, part in enumerate(row):
        piece = " " + part + ("," if place + 1 < len(row) else " }")
        if len(line) + len(piece) > WIDTH:
            out.append(line)
            line = "     " + piece
        else:
            line += piece
    out.append(line)
    reads = input_kind + [kind for _, kind in bindings]
    out.extend(block("reads := ", [lean_string(kind, where) for kind in reads], 2))
    out.append("  relation := " + lean_string(kinds[0], where))
    out.append("  order := ." + word_of(relation["order"], where + ".parameters.relation.order", ORDERS))
    out.extend(block("keys := ", keys, 2))
    out.append("  table := <[")
    for place, part in enumerate(lines):
        out.append("    " + part + ("," if place + 1 < len(lines) else "]>"))
    out.extend(block("stamp := <", stamp, 2))
    out[-1] += ">"
    out.extend(block("expects := ", expects, 2))
    out.append("  cap := " + str(cap))
    return out


def bounded(lines, index):
    """A row's declaration as THE TWO BOUNDS writes it: its lines, preceded by the two option lines where its size is
    over the first figure; one over the second is refused. The size is taken on the text as emit writes it."""
    size = len(("\n".join(lines) + "\n").replace("<", "⟨").replace(">", "⟩").encode("utf-8"))
    if size > TERM_SIZE_REFUSED:
        raise Refusal("declaration_size", "RULES.json[" + str(index) + "]: row " + str(index) + "'s declaration is "
                      + str(size) + " bytes, over " + str(TERM_SIZE_REFUSED) + ": a rule that large is to be split in "
                      "the rule set, and the bounds are not raised to meet it")
    if size > TERM_BOUNDS_OVER:
        return list(TERM_BOUNDS) + lines
    return lines


# The kinds files.

def operand(value, where):
    if type(value) is dict and "copy_of" in value:
        raise shape(where + ".copy_of", "an operand that copies a count is not printed")
    obj(value, where, OPERAND_KEYS, OPERAND_REQUIRED)
    if "names" in value and value["names"] is None:
        raise shape(where + ".names", "a null where the key may be left out")
    for key in OPERAND_LINKS:
        if key in value:
            text(value[key], where + "." + key)
    words = "none" if "words" not in value else "some " + lean_strings(texts(value["words"], where + ".words"), where)
    return ("<" + lean_string(text(value["name"], where + ".name"), where) + ", ."
            + word_of(value["type"], where + ".type", OPERAND_TYPES) + ", "
            + ("true" if flag(value["nullable"], where + ".nullable") else "false") + ", " + words + ", ."
            + word_of(value["sort"], where + ".sort", SORTS) + ", none, "
            + lean_option(value.get("names"), where + ".names") + ">")


def work(value, where):
    """An operand's `work`, held to its shape as the kernel's reader holds it (kernel/src/eval/kinds.rs, the read of
    `work`): on a string operand with a closed list, an object from words of that list to texts of WORK_ID. It is
    no part of the term."""
    if value["type"] != "string" or "words" not in value:
        raise shape(where + ".work", "work on an operand whose type is not string or that has no words")
    words = value["words"]
    table = value["work"]
    if type(table) is not dict:
        raise shape(where + ".work", "not an object")
    for key, ident in table.items():
        if key not in words:
            raise shape(where + ".work", "the key " + key + " is no word of the operand's closed list")
        if type(ident) is not str or not WORK_ID.match(ident):
            raise shape(where + ".work." + key, "not a text of the form [a-z][a-z0-9_]{0,63}")


def whole_of(value, where):
    """What a declaration says makes the list it looks in whole: `.always`, or `.at "<operand>" "<word>"`."""
    if value == "always":
        return ".always"
    at = obj(value, where, ("operand", "at"))
    return (".at " + lean_string(text(at["operand"], where + ".operand"), where) + " "
            + lean_string(text(at["at"], where + ".at"), where))


def pair(value, where):
    """One pair of a key: exactly `in` and one of `asker` or `literal`, the literal a text or a truth value."""
    if type(value) is not dict:
        raise shape(where, "not an object")
    for key in value:
        if key != "in" and key not in PAIR_SIDES:
            raise shape(where, "the key " + key + " is not one of a pair's: in, and one of asker and literal")
    sides = [key for key in PAIR_SIDES if key in value]
    if len(sides) == 2:
        raise shape(where, "a pair with both an asker side and a literal side is not printed")
    if not sides:
        raise shape(where, "a pair with neither an asker side nor a literal side is not printed")
    if "in" not in value:
        raise shape(where, "the key in is absent")
    right = lean_string(text(value["in"], where + ".in"), where)
    if sides[0] == "asker":
        return "(.operand " + lean_string(text(value["asker"], where + ".asker"), where) + ", " + right + ")"
    literal = value["literal"]
    if type(literal) is str:
        left = "(.str " + lean_string(literal, where + ".literal") + ")"
    elif type(literal) is bool:
        left = "(.bool " + ("true" if literal else "false") + ")"
    else:
        raise shape(where + ".literal", "a literal that is no word and no truth value is not printed")
    return "(.literal " + left + ", " + right + ")"


def lookup(value, where, asker, identity):
    """One lookup as ("member" | "copy" | "count", its printed record).
    A member's record is the text both `members` and `lookups` hold; `lookups` writes `.copy` and `.count` before
    theirs."""
    if type(value) is not dict:
        raise shape(where, "not an object")
    if "way" not in value:
        raise shape(where, "the key way is absent")
    way = text(value["way"], where + ".way")
    if way == "member":
        obj(value, where, MEMBER_KEYS, MEMBER_REQUIRED)
    elif way == "copy":
        for key in ("some", "none"):
            if key in value:
                raise shape(where + "." + key, "a copy with a some or none word is not printed")
        obj(value, where, COPY_KEYS, COPY_REQUIRED)
    elif way == "count":
        for key in COUNT_NOT:
            if key in value:
                raise shape(where + "." + key, "a count with a take, some, none or whole is not printed")
        obj(value, where, COUNT_KEYS)
    else:
        raise shape(where + ".way", way + " is none of the three ways this program prints: member, copy and count")
    pairs = items(value["key"], where + ".key")
    least = 0 if way == "count" else 1
    if not least <= len(pairs) <= MOST_PAIRS:
        raise shape(where + ".key", "a key of " + str(len(pairs)) + " pairs is not printed: a "
                    + ("count's key holds none to " if way == "count" else way + "'s key holds one to ")
                    + "four pairs")
    key = lean_list(pair(item, where + ".key[" + str(place) + "]") for place, item in enumerate(pairs))
    name = lean_string(text(value["name"], where + ".name"), where)
    looked = lean_string(text(value["in"], where + ".in"), where)
    if way == "count":
        return way, "<" + lean_string(asker, where) + ", " + name + ", " + looked + ", " + key + ">"
    whole = None if "whole" not in value else whole_of(value["whole"], where + ".whole")
    if way == "copy":
        return way, ("<" + lean_string(asker, where) + ", " + name + ", " + looked + ", " + key + ", "
                     + lean_string(text(value["take"], where + ".take"), where) + ", "
                     + ("none" if whole is None else "some (" + whole + ")") + ">")
    return way, ("<" + lean_string(asker, where) + ", " + lean_strings(identity, where) + ", " + name + ", "
                 + looked + ", " + key + ", " + lean_string(text(value["some"], where + ".some"), where) + ", "
                 + lean_string(text(value["none"], where + ".none"), where) + ", "
                 + (".unsaid" if whole is None else whole) + ">")


def construct(value, where, every=False):
    """One gap construct as the record of four fields: the id, the work, `.list` of the kinds, the extents. Where
    `every` (the vocabulary form alone), a construct whose kinds is the form's fixed word prints `.every`."""
    obj(value, where, CONSTRUCT_KEYS)
    if every and value["kinds"] == EVERY_KIND:
        kinds = ".every"
    elif type(value["kinds"]) is str:
        raise shape(where + ".kinds", "a text in place of the list of kinds is not printed (the form's fixed word "
                    + EVERY_KIND + " stands only in the form's own file)")
    else:
        kinds = ".list " + lean_strings(texts(value["kinds"], where + ".kinds"), where)
    return ("<" + lean_string(text(value["id"], where + ".id"), where) + ", "
            + lean_strings(texts(value["work"], where + ".work"), where) + ", " + kinds + ", "
            + lean_strings(texts(value["extents"], where + ".extents"), where) + ">")


def parse_listing(kind, where):
    """Parse `listing` and `omit` of a kind (kernel/src/eval/lookup.rs:397-412)."""
    if "listing" not in kind:
        if "omit" in kind:
            raise shape(where + ".omit", "omit is only permitted when listing is declared")
        return ("source", None)
    lv = text(kind["listing"], where + ".listing")
    if lv == "document":
        if "omit" in kind:
            raise shape(where + ".omit", "omit is only permitted when listing is declared")
        return ("document", None)
    if lv == "declared":
        if "omit" not in kind:
            raise shape(where + ".omit", "declared listing requires omit may or never")
        om = text(kind["omit"], where + ".omit")
        if om not in ("may", "never"):
            raise shape(where + ".omit", "declared listing requires omit may or never")
        return ("declared", om)
    raise shape(where + ".listing", "listing must be document or declared")


def parse_empty_decl(kind, ident, listing, where):
    """Parse `empty` of a kind as a Lean EmptyDecl record and hold evaluator refusal, listing fit, and `at` `none`
    presence (kernel/src/eval/lookup.rs:431-456, 483-497, 527-528)."""
    writer = text(kind["writer"], where + ".writer")
    if writer not in ("fact_maker", "evaluator"):
        raise shape(where + ".writer", "writer must be fact_maker or evaluator")
    if "empty" not in kind:
        return None
    if writer == "evaluator":
        raise shape(where + ".empty", "evaluator kind cannot declare empty")
    ev = kind["empty"]
    if ev == "gaps":
        if listing != ("source", None):
            raise shape(where + ".empty", "empty gaps requires source listing")
        return "<" + lean_string(ident, where) + ", .gaps>"
    if ev == "always":
        if listing != ("declared", "never"):
            raise shape(where + ".empty", "empty always requires declared listing with omit never")
        return "<" + lean_string(ident, where) + ", .always>"
    if type(ev) is dict:
        obj(ev, where + ".empty", EMPTY_AT_KEYS, EMPTY_AT_REQUIRED)
        bk = text(ev["kind"], where + ".empty.kind")
        op = text(ev["operand"], where + ".empty.operand")
        w = text(ev["word"], where + ".empty.word")
        if not KIND_ID.match(bk):
            raise shape(where + ".empty.kind", "not a kind id")
        if not WORK_ID.match(op):
            raise shape(where + ".empty.operand", "not an operand id")
        if not WORD_ID.match(w):
            raise shape(where + ".empty.word", "not a word")
        nv = text(ev["none"], where + ".empty.none")
        if not WORK_ID.match(nv):
            raise shape(where + ".empty.none", "not a work kind id")
        if listing not in (("document", None), ("declared", "may")):
            raise shape(where + ".empty", "empty at requires document listing or declared listing with omit may")
        return ("<" + lean_string(ident, where) + ", .at " + lean_string(bk, where) + " "
                + lean_string(op, where) + " " + lean_string(w, where) + ">")
    raise shape(where + ".empty", "empty must be gaps, always, or an at object")


def kinds_file(document, name, vocabulary=False, wide=False):
    """The file's kinds as KindDecl terms; its lookups, each as lookup() gives it; the ids of its kinds that say
    `empty`; its gap constructs; and one item for every operand that carries one of the four operand keys. Where
    `vocabulary` (the vocabulary form), a kind that declares a lookup or an `empty` is refused, each by a code of its
    own, and a construct may hold the form's fixed word. Where `wide`, also parses `empty` declarations and non-gap
    `fact_maker` non-source listed kind ids (kernel/src/eval/lookup.rs:506)."""
    obj(document, name, KINDS_FILE_KEYS, KINDS_FILE_REQUIRED)
    decls, lookups, empty, links, empty_decls, listed = [], [], [], [], [], []
    for index, kind in enumerate(items(document["kinds"], name + ".kinds")):
        where = name + ".kinds[" + str(index) + "]"
        obj(kind, where, KIND_KEYS, KIND_REQUIRED)
        ident = text(kind["id"], where + ".id")
        operands = items(kind["operands"], where + ".operands")
        printed = [operand(item, where + ".operands[" + str(place) + "]") for place, item in enumerate(operands)]
        for place, item in enumerate(operands):
            if "work" in item:
                work(item, where + ".operands[" + str(place) + "]")
            if any(key in item for key in OPERAND_LINKS):
                links.append("<" + lean_string(ident, where) + ", " + lean_string(item["name"], where) + ", "
                             + ", ".join(lean_option(item.get(key), where) for key in OPERAND_LINKS) + ">")
        decls.append("<" + lean_string(ident, where) + ", " + lean_list(printed) + ", none>")
        identity = [item["name"] for item in operands if item["sort"] == "identity"]
        if "lookups" in kind and not items(kind["lookups"], where + ".lookups"):
            raise shape(where + ".lookups", "an empty list of lookups")
        if vocabulary and "lookups" in kind:
            raise Refusal("vocabulary_lookup", where + ".lookups: the kind " + ident + " declares lookups, and the "
                          "vocabulary form prints no lookup")
        if vocabulary and "empty" in kind:
            raise Refusal("vocabulary_empty", where + ".empty: the kind " + ident + " declares an empty, and the "
                          "vocabulary form prints none")
        for place, item in enumerate(kind.get("lookups", [])):
            lookups.append(lookup(item, where + ".lookups[" + str(place) + "]", ident, identity))
        if "empty" in kind:
            empty.append(lean_string(ident, where))
        if wide:
            listing = parse_listing(kind, where)
            ed = parse_empty_decl(kind, ident, listing, where)
            if ed is not None:
                empty_decls.append(ed)
            is_gap = any("construct_kind_operand" in item and "construct_extent_operand" in item for item in operands)
            if kind["writer"] == "fact_maker" and listing != ("source", None) and not is_gap:
                listed.append(lean_string(ident, where))
    constructs = [construct(item, name + ".gap_constructs[" + str(index) + "]", vocabulary)
                  for index, item in enumerate(items(document.get("gap_constructs", []), name + ".gap_constructs"))]
    if wide:
        return decls, lookups, empty, constructs, links, empty_decls, listed
    return decls, lookups, empty, constructs, links


def gap_kinds(document):
    """One GapKind for each gap kind of a kinds file whose shape kinds_file() has held, in the file's order: a kind
    one of whose operands carries both construct_kind_operand and construct_extent_operand (kernel/src/eval/lookup.rs,
    `is_gap_kind`). `withheld` is the first construct_kind_operand among its operands in declared order, `extent` the
    first construct_extent_operand (`withheld_operand`, `extent_operand`), `refs` the names, in declared order, of its
    operands of type reference whose kind_operand is the withheld operand, and `ground` the first
    construct_ground_operand, or none."""
    out = []
    for kind in document["kinds"]:
        operands = kind["operands"]
        if not any("construct_kind_operand" in item and "construct_extent_operand" in item for item in operands):
            continue
        where = kind["id"]
        withheld = next(item["construct_kind_operand"] for item in operands if "construct_kind_operand" in item)
        extent = next(item["construct_extent_operand"] for item in operands if "construct_extent_operand" in item)
        refs = [item["name"] for item in operands
                if item["type"] == "reference" and item.get("kind_operand") == withheld]
        ground = next((item["construct_ground_operand"] for item in operands if "construct_ground_operand" in item),
                      None)
        out.append("<" + lean_string(kind["id"], where) + ", " + lean_string(withheld, where) + ", "
                   + lean_string(extent, where) + ", " + lean_strings(refs, where) + ", "
                   + lean_option(ground, where) + ">")
    return out


# WORDS.json.

def words_file(document):
    name = "WORDS.json"
    obj(document, name, WORDS_KEYS)
    if items(document["count_kinds"], name + ".count_kinds"):
        raise shape(name + ".count_kinds", "a count kind is not printed")
    readings = {}
    for index, item in enumerate(items(document["readings"], name + ".readings")):
        where = name + ".readings[" + str(index) + "]"
        obj(item, where, ("word", "reading"))
        word = text(item["word"], where + ".word")
        if word in readings:
            raise shape(where, "the word " + word + " has two readings")
        readings[word] = word_of(item["reading"], where + ".reading", READINGS)
    no_case = [word for word, reading in readings.items() if reading == "none"]
    if len(no_case) != 1:
        raise shape(name + ".readings", "not exactly one word whose reading is none")
    entries = []
    for index, word in enumerate(texts(document["words"], name + ".words")):
        if word not in readings:
            raise shape(name + ".words[" + str(index) + "]", "the word " + word + " has no reading")
        entries.append("<" + lean_string(word, name) + ", " + readings[word] + ", none>")
    stamps = []
    for index, item in enumerate(items(document["answer_kinds"], name + ".answer_kinds")):
        where = name + ".answer_kinds[" + str(index) + "]"
        obj(item, where, ("kind", "stamp"))
        fields = []
        for place, entry in enumerate(items(item["stamp"], where + ".stamp")):
            at = where + ".stamp[" + str(place) + "]"
            obj(entry, at, ("field", "literals"))
            fields.append("(" + lean_string(text(entry["field"], at + ".field"), at) + ", "
                          + lean_strings(texts(entry["literals"], at + ".literals"), at) + ")")
        stamps.append("(" + lean_string(text(item["kind"], where + ".kind"), where) + ", " + lean_list(fields) + ")")
    order = lean_strings(texts(document["order"], name + ".order"), name)
    return lean_string(no_case[0], name), entries, order, stamps


# The module.

def camel(part):
    return "".join(piece[:1].upper() + piece[1:] for piece in re.split(r"[-_]", part) if piece)


def namespace_of(folder):
    """The term's namespace, from the parts of the folder's path, as given, that follow its last part named
    `profiles`: at least two, each cut at hyphens and underscores, joined. No path is resolved. Where exactly two
    parts follow, they are the path's last two, and the refusal of a name that is no Lean name says so."""
    parts = [part for part in re.split(r"[/\\]", folder) if part not in ("", ".")]
    if "profiles" not in parts:
        raise Refusal("folder_name", "the folder's path holds no part named profiles")
    under = parts[len(parts) - parts[::-1].index("profiles"):]
    if len(under) < 2:
        raise Refusal("folder_name", "fewer than two parts follow the last part named profiles in the folder's path")
    name = "".join(camel(part) for part in under)
    if not LEAN_NAME.match(name):
        if len(under) == 2:
            raise Refusal("folder_name", "the folder's last two path parts do not give a Lean name")
        raise Refusal("folder_name", "the parts that follow the last part named profiles do not give a Lean name")
    return "Assure." + name + "Rules"


def words_folder(folder):
    """The folder the words file is read in: FOLDER where it holds an entry named WORDS.json (a regular file or not:
    what the entry is, is the reader's to refuse), else FOLDER's parent. Both holding one is refused."""
    parent = os.path.join(folder, os.pardir)
    here = os.path.lexists(os.path.join(folder, "WORDS.json"))
    above = os.path.lexists(os.path.join(parent, "WORDS.json"))
    if here and above:
        raise Refusal("unreadable", "WORDS.json: it stands both in the folder and in the folder's parent")
    return parent if above else folder


def wide_group_enabled(folder):
    """Whether `<root>/profiles/RULE-TERMS-WIDE.json` opts this group into the widened term (`empties`,
    `listedKinds`). Absent opt-in file returns False (standing output unchanged); symlinked, malformed, or unknown-group
    opt-in file refuses."""
    parts = [part for part in re.split(r"[/\\]", folder) if part not in ("", ".")]
    if "profiles" not in parts:
        return False
    idx = len(parts) - 1 - parts[::-1].index("profiles")
    under = parts[idx + 1:]
    if len(under) < 2 or any(p == ".." for p in under):
        return False
    profiles_dir = os.path.normpath(os.path.join(folder, *([os.pardir] * len(under))))
    abs_profiles = os.path.abspath(profiles_dir)
    if os.path.basename(abs_profiles) != "profiles":
        return False
    kernel_dir = os.path.dirname(abs_profiles)
    if os.path.basename(kernel_dir) != "kernel":
        return False
    root_dir = os.path.dirname(kernel_dir)
    lean_profiles = os.path.join(root_dir, "profiles")
    if os.path.islink(lean_profiles):
        raise Refusal("unreadable", "profiles/" + WIDE_LIST_NAME + ": profiles is a symlink")
    wide_path = os.path.join(lean_profiles, WIDE_LIST_NAME)
    if not os.path.lexists(wide_path):
        return False
    doc, _ = read_file(wide_path, "profiles/" + WIDE_LIST_NAME)
    obj(doc, "profiles/" + WIDE_LIST_NAME, ("schema", "groups"))
    if doc["schema"] != WIDE_SCHEMA:
        raise shape("profiles/" + WIDE_LIST_NAME + ".schema", "schema must be " + WIDE_SCHEMA)
    groups = texts(doc["groups"], "profiles/" + WIDE_LIST_NAME + ".groups")
    prev = None
    for i, g in enumerate(groups):
        w = "profiles/" + WIDE_LIST_NAME + ".groups[" + str(i) + "]"
        gparts = g.split("/")
        if (len(gparts) < 4 or gparts[0] != "kernel" or gparts[1] != "profiles"
                or any(not p or p in (".", "..") or "\\" in p for p in gparts)):
            raise shape(w, "not a normalized group path kernel/profiles/<profile>/<group>")
        if prev is not None:
            if g == prev:
                raise shape(w, "duplicate group path " + g)
            if g < prev:
                raise shape(w, "groups are not sorted at " + g)
        prev = g
    for i, g in enumerate(groups):
        w = "profiles/" + WIDE_LIST_NAME + ".groups[" + str(i) + "]"
        cur = root_dir
        exists = True
        for part in g.split("/"):
            cur = os.path.join(cur, part)
            if os.path.islink(cur) or not os.path.isdir(cur):
                exists = False
                break
        if exists:
            rules_file = os.path.join(cur, "RULES.json")
            if os.path.islink(rules_file) or not os.path.isfile(rules_file):
                exists = False
        if not exists:
            raise shape(w, "unknown group folder " + g)
    group_rel = "kernel/profiles/" + "/".join(under)
    return group_rel in groups


def tree_path(value, where):
    """A path from the tree's root, as a list of parts: a text of parts joined by slashes, none empty, `.` or `..`, no
    backslash, not beginning with a slash."""
    path = text(value, where)
    parts = path.split("/")
    if any(not part or part in (".", "..") or "\\" in part for part in parts):
        raise shape(where, "not a path from the tree's root of parts joined by slashes")
    return parts


def owned_words(folder):
    """The words file a listed group's term is printed over (OWNED WORDS): the path under the tree's root that
    `<root>/profiles/RULE-TERMS-WORDS.json` names for FOLDER's group, or None where FOLDER does not sit under
    `<root>/kernel/profiles/...`, the list does not stand, or it does not name the group. A list that stands is read
    whole and every item held before the group is looked up in it."""
    parts = [part for part in re.split(r"[/\\]", folder) if part not in ("", ".")]
    if "profiles" not in parts:
        return None
    idx = len(parts) - 1 - parts[::-1].index("profiles")
    under = parts[idx + 1:]
    if len(under) < 2 or any(p == ".." for p in under):
        return None
    abs_profiles = os.path.abspath(os.path.normpath(os.path.join(folder, *([os.pardir] * len(under)))))
    if os.path.basename(abs_profiles) != "profiles" or os.path.basename(os.path.dirname(abs_profiles)) != "kernel":
        return None
    root_dir = os.path.dirname(os.path.dirname(abs_profiles))
    lean_profiles = os.path.join(root_dir, "profiles")
    where = "profiles/" + WORDS_LIST_NAME
    if os.path.islink(lean_profiles):
        raise Refusal("unreadable", where + ": profiles is a symlink")
    path = os.path.join(lean_profiles, WORDS_LIST_NAME)
    if not os.path.lexists(path):
        return None
    doc, _ = read_file(path, where)
    obj(doc, where, ("schema", "groups"))
    if doc["schema"] != WORDS_LIST_SCHEMA:
        raise shape(where + ".schema", "schema must be " + WORDS_LIST_SCHEMA)
    listed, prev = {}, None
    for i, item in enumerate(items(doc["groups"], where + ".groups")):
        at = where + ".groups[" + str(i) + "]"
        obj(item, at, ("folder", "words"))
        group = tree_path(item["folder"], at + ".folder")
        words = tree_path(item["words"], at + ".words")
        if len(group) < 4 or group[:2] != ["kernel", "profiles"]:
            raise shape(at + ".folder", "not a group path kernel/profiles/<profile>/<group>")
        key = "/".join(group)
        if prev is not None and key <= prev:
            raise shape(at + ".folder", ("duplicate group path " if key == prev else "groups are not sorted at ") + key)
        prev = key
        profile = group[2:-1]
        # the owner's words: the pack's own file, whose stack is the profile's word with / made - and whose name is the
        # group's; or the profile's committed words file, carried for its other groups
        pack = ["packs", "-".join(profile), group[-1] + ".oppack", "WORDS.json"]
        base = ["profiles", WORDS_LIST_NAME.removesuffix(".json"), *profile, "WORDS.json"]
        if words not in (pack, base):
            raise shape(at + ".words", "neither " + "/".join(pack) + " (the pack's own words) nor " + "/".join(base)
                        + " (the profile's committed words file)")
        cur = root_dir
        for part in group:
            cur = os.path.join(cur, part)
            if os.path.islink(cur) or not os.path.isdir(cur):
                raise shape(at + ".folder", "unknown group folder " + key)
        cur = root_dir
        for part in words[:-1]:
            cur = os.path.join(cur, part)
            if os.path.islink(cur) or not os.path.isdir(cur):
                raise Refusal("unreadable", at + ".words: " + "/".join(words) + ": absent, or no regular file")
        listed[key] = os.path.join(root_dir, *words)
    found = listed.get("kernel/profiles/" + "/".join(under))
    if found is not None and os.path.lexists(os.path.join(folder, "WORDS.json")):
        raise Refusal("unreadable", "WORDS.json: the group is listed in " + where + " and its folder holds one too")
    return found


def emit(folder):
    namespace = namespace_of(folder)
    wide = wide_group_enabled(folder)
    owned = owned_words(folder)
    documents = {}
    sums = []
    for name in FILES:
        if name == "WORDS.json" and owned is not None:
            documents[name], digest = read_file(owned, name)
        else:
            documents[name], digest = read_json(words_folder(folder) if name == "WORDS.json" else folder, name)
        sums.append("(" + lean_string(name, name) + ", " + lean_string(digest, name) + ")")
    rows = items(documents["RULES.json"], "RULES.json")
    if wide:
        maker, maker_lookups, maker_empty, maker_constructs, maker_links, maker_empties, maker_listed = kinds_file(
            documents["KINDS.maker.json"], "KINDS.maker.json", wide=True)
        answers, answer_lookups, answer_empty, answer_constructs, answer_links, answer_empties, _ = kinds_file(
            documents["KINDS.answers.json"], "KINDS.answers.json", wide=True)
    else:
        maker, maker_lookups, maker_empty, maker_constructs, maker_links = kinds_file(
            documents["KINDS.maker.json"], "KINDS.maker.json")
        answers, answer_lookups, answer_empty, answer_constructs, answer_links = kinds_file(
            documents["KINDS.answers.json"], "KINDS.answers.json")
    every = maker_lookups + answer_lookups
    members = [record for way, record in every if way == "member"]
    lookups = [("." + way + " " + record) for way, record in every]
    no_case, entries, order, stamps = words_file(documents["WORDS.json"])
    out = [
        "import " + LOOKUP_MODULE,
        "import " + GAPS_MODULE,
        "import grammar.OpsFold",
    ]
    if wide:
        out.append("import " + EMPTY_MODULE)
    out.extend([
        "",
        "/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the",
        "print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,",
        "KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and",
        "it holds no theorem. What the term carries of the four files and what it leaves out is the program's own",
        "text. -/",
        "",
        "namespace " + namespace,
        "",
        "open Assure.Vocab Assure.Ops Assure.RuleSet",
        "",
        "/-- The four files this term is the print of, each with the sha256 of its bytes. -/",
        "def source : List (String × String) :=",
    ])
    out.extend(block("", sums, 2))
    for index, row in enumerate(rows):
        out.append("")
        out.extend(bounded(rule(row, index), index))
    out.append("")
    out.append("/-- RULES.json: the rows in the file's order. -/")
    out.append("def rules : List EachRule :=")
    out.extend(block("", ["rule" + str(index) for index in range(len(rows))], 2))
    defs = [
        ("KINDS.maker.json's kinds.", "makerKinds", maker, "KindDecl"),
        ("KINDS.answers.json's kinds.", "answerKinds", answers, "KindDecl"),
        ("The member lookups the two kinds files declare.", "members", members, "Member"),
        ("Every lookup the two kinds files declare: a membership, a copy or a count.", "lookups", lookups,
         "Lookup"),
        ("The kinds that declare an `empty`.", "emptyKinds", maker_empty + answer_empty, "String"),
    ]
    if wide:
        defs.append(("The empty declarations the two kinds files carry, in the files' order.",
                     "empties", maker_empties + answer_empties, "EmptyDecl"))
        defs.append((
            "The non-gap maker kinds whose listing is `document` or `declared` (not `source`), in the file's order.",
            "listedKinds", maker_listed, "String"))
    defs.extend([
        ("The gap constructs the two kinds files declare.", "gapConstructs", maker_constructs + answer_constructs,
         "GapConstruct"),
        ("The operands that carry one of the four operand keys, each key as some text or none.", "operandKeys",
         maker_links + answer_links, "OperandKeys"),
    ])
    for title, name, parts, kind in defs:
        out.append("")
        out.append("/-- " + title + " -/")
        out.append("def " + name + " : List " + kind + " :=")
        out.extend(block("", parts, 2))
    out.append("")
    out.append("/-- WORDS.json: the no-case word, each word with its reading, and the order. -/")
    out.append("def words : Fold.WordsFile where")
    out.append("  noCase := " + no_case)
    out.extend(block("words := ", entries, 2))
    out.append("  order := " + order)
    out.append("")
    out.append("/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/")
    out.append("def answerStamps : List (String × List (String × List String)) :=")
    out.extend(block("", stamps, 2))
    out.append("")
    out.append("end " + namespace)
    text_out = "\n".join(out) + "\n"
    return text_out.replace("<", "⟨").replace(">", "⟩")


def emit_empty_metadata(folder):
    """Print the empty declarations and listed maker kinds of the group's complete kinds files."""
    namespace = namespace_of(folder).removesuffix("Rules") + "EmptyMetadata"
    sources, empties, listed = [], [], []
    seen = set()
    for name in ("KINDS.maker.json", "KINDS.answers.json"):
        document, digest = read_json(folder, name)
        _, _, _, _, _, typed, maker_listed = kinds_file(document, name, wide=True)
        sources.append("(" + lean_string(name, name) + ", " + lean_string(digest, name) + ")")
        for index, kind in enumerate(document["kinds"]):
            where = f"{name}.kinds[{index}]"
            ident = kind["id"]
            if ident in seen:
                raise shape(where + ".id", "the kind stands twice in the kinds files")
            seen.add(ident)
            if "empty" in kind and any("construct_kind_operand" in operand and "construct_extent_operand" in operand
                                       for operand in kind["operands"]):
                raise shape(where + ".empty", "a gap kind cannot declare empty")
        empties.extend(typed)
        if name == "KINDS.maker.json":
            listed.extend(maker_listed)
    out = [
        "import profiles.RuleSetEmpty",
        "",
        "/-! Generated by tools/profile_rules_lean.py --empty-metadata over the complete kinds files.",
        "The hashes bind the companion to the same kinds files as the rule term. -/",
        "",
        "namespace " + namespace,
        "",
        "open Assure.RuleSet",
    ]
    for label, name, parts, type_name in (
        ("The two kinds files and their byte digests.", "sourceKinds", sources, "(String × String)"),
        ("The empty declarations in kinds-file order.", "empties", empties, "EmptyDecl"),
        ("The non-gap listed maker kinds in file order.", "listedKinds", listed, "String"),
    ):
        out.extend(["", "/-- " + label + " -/", "def " + name + " : List " + type_name + " :="])
        out.extend(block("", parts, 2))
    out.extend(["", "end " + namespace])
    return ("\n".join(out) + "\n").replace("<", "⟨").replace(">", "⟩")


def last_part(path):
    """A path's last part, cut as THE NAME cuts a folder's path: at slashes and backslashes, an empty part and a part
    `.` dropped. The path itself where it holds no part."""
    parts = [part for part in re.split(r"[/\\]", path) if part not in ("", ".")]
    return parts[-1] if parts else path


def emit_vocabulary(path):
    """The vocabulary form's module: one kinds file of the tree's own vocabulary as five definitions."""
    name = last_part(path)
    document, digest = read_file(path, name)
    if type(document) is not dict:
        raise shape(name, "not an object")
    if "lean" not in document:
        raise Refusal("vocabulary_name", name + ": the file has no member lean to name its namespace")
    key = document["lean"]
    if type(key) is not str or not LEAN_NAME.match(key):
        raise Refusal("vocabulary_name", name + ".lean: not a Lean name (a capital letter, then letters and digits)")
    namespace = "Assure.Vocabulary." + key
    kinds, _, _, constructs, links = kinds_file(document, name, vocabulary=True)
    gaps = gap_kinds(document)
    out = [
        "import grammar.Ops",
        "import grammar.OpsLookup",
        "import " + GAPS_MODULE,
        "",
        "/-! A kinds file of the tree's own vocabulary as a term in the operator model's own types: the print of",
        "tools/profile_rules_lean.py --vocabulary over the one file whose name and sha256 `source` holds. No line of",
        "this file is written by hand, and it holds no theorem. What the term carries of the file and what it leaves",
        "out is the program's own text. -/",
        "",
        "namespace " + namespace,
        "",
        "open Assure.Vocab Assure.Ops Assure.RuleSet",
        "",
        "/-- The file this term is the print of, with the sha256 of its bytes. -/",
        "def source : String × String :=",
        "  (" + lean_string(name, name) + ", " + lean_string(digest, name) + ")",
    ]
    for title, define, parts, kind in (
            ("The file's kinds, in its order.", "kinds", kinds, "KindDecl"),
            ("The file's gap kinds, in its order: each kind one of whose operands carries both construct keys.",
             "gapKinds", gaps, "GapKind"),
            ("The operands that carry one of the four operand keys, each key as some text or none.", "operandKeys",
             links, "OperandKeys"),
            ("The gap constructs the file declares.", "gapConstructs", constructs, "GapConstruct")):
        out.append("")
        out.append("/-- " + title + " -/")
        out.append("def " + define + " : List " + kind + " :=")
        out.extend(block("", parts, 2))
    out.append("")
    out.append("end " + namespace)
    text_out = "\n".join(out) + "\n"
    return text_out.replace("<", "⟨").replace(">", "⟩")


def first_difference(actual, expected):
    left, right = actual.split(b"\n"), expected.split(b"\n")
    for index in range(min(len(left), len(right))):
        if left[index] != right[index]:
            return index + 1
    return min(len(left), len(right)) + 1


def main(argv):
    if len(argv) > 1 and argv[1] == "--empty-metadata":
        if len(argv) == 3:
            folder, checked = argv[2], None
        elif len(argv) == 5 and argv[3] == "--check":
            folder, checked = argv[2], argv[4]
        else:
            raise Refusal("usage", USAGE_EMPTY_METADATA)
        expected_bytes = emit_empty_metadata(folder).encode("utf-8")
    elif len(argv) > 1 and argv[1] == "--vocabulary":
        if len(argv) == 3:
            vocabulary, checked = argv[2], None
        elif len(argv) == 5 and argv[3] == "--check":
            vocabulary, checked = argv[2], argv[4]
        else:
            raise Refusal("usage", USAGE)
        expected_bytes = emit_vocabulary(vocabulary).encode("utf-8")
    else:
        if len(argv) == 2:
            folder, checked = argv[1], None
        elif len(argv) == 4 and argv[2] == "--check":
            folder, checked = argv[1], argv[3]
        else:
            raise Refusal("usage", USAGE)
        expected_bytes = emit(folder).encode("utf-8")
    if checked is None:
        sys.stdout.buffer.write(expected_bytes)
        return 0
    try:
        with open(checked, "rb") as handle:
            actual = handle.read()
    except OSError as error:
        raise Refusal("unreadable", "the checked file: " + str(error.strerror))
    if actual != expected_bytes:
        sys.stderr.write("differs: line " + str(first_difference(actual, expected_bytes)) + "\n")
        return 1
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv))
    except Refusal as refusal:
        shown = "".join(char if 0x20 <= ord(char) <= 0x7E else "?" for char in refusal.words)
        sys.stderr.write(refusal.code + ": " + shown + "\n")
        sys.exit(2)
