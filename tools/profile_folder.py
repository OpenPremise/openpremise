"""A profile's source folder in the tree (kernel/profiles/WORD/): its manifest written, and the flat folder the
kernel's word `check` reads (--pinned) laid from it and from the tree's own files, from nothing else.

    python3.14 -I -B tools/profile_folder.py manifest --repo R --profile WORD --out O
    python3.14 -I -B tools/profile_folder.py lay --repo R --profile WORD --served yes|no --out DIR

The input spelling python/stdlib selects the canonical python/stdlib-http profile. Its manifest and claims retain that canonical identifier.

Flags come as pairs, each once, in any order; WORD is one path part or more, held as a tree path is (below).
R and DIR may be written relative to the working directory: where the working directory can be read the tool makes
each absolute once, before it reads anything; where it cannot be read, each is left as written.
Any other argument list is the usage refusal: a flag's value empty, or itself one of the verb's flags, among them.
THE SOURCE FOLDER R/kernel/profiles/WORD/ holds exactly HEAD.json, PROFILE.json (absent only before `manifest` first
writes it), CLAIMS-TABLE.json (required), WORDS.json, ROSTER.json and PINS.json (each may be absent), all regular
files, and one or more group folders, each named by one or more of a-z, 0-9 and the hyphen. A group folder holds
exactly three regular files, RULES.json, KINDS.maker.json and KINDS.answers.json, all required, and no other entry.
The groups laid are exactly the group folders the profile's folder holds, in the order of their names (bytes,
ascending); a group folder there is the binding of that group. A group file's part, in this order: rules, maker_kinds,
answer_kinds; a profile file's part, in this order: claims_table, words, roster, pins. HEAD.json is
one JSON object, no key twice at any depth, of exactly ten members, its set of members tested before any other test
of it; an object of any other set of members, or no object, is refused with the ten members' line. The ten members:
schema ("assure-core.profile.head/v2"), profile (WORD), tree_vocabulary (a list of {path, open, cut}, no path twice),
group_vocabulary ({KINDS.maker.json, KINDS.answers.json}, each {open, cut}), declaration_rows and declaration_listing
(each a tree path or null), interpreter (null, or {release, tables}, release exactly three parts joined by full
stops, each one or more of the digits 0-9, leading zeros kept and no part read as a number), tables (a list, which
may be empty, as is the interpreter's tables, of {name, path}, name 1 to 128 of the ASCII letters, digits, `.`, `_`
and `-` and neither `.` nor `..`, path a tree path; no name stands twice across the two lists), takes_record (true
or false) and caps (a list, which may be empty, of tree paths, no path twice and no two paths with one last part); a
tree path has / between parts, no part empty, `.` or `..`, and does not begin with /; open and cut are true or false.
A path stands once among the head's
paths: over tree_vocabulary, declaration_rows, declaration_listing, the interpreter's tables, the head's tables and
caps, in that order, the first path met a second time is refused as a head's shape in a line that names the path and
its two places; that test comes after every other test of the head's shape, so a path twice within tree_vocabulary
or within caps is refused with that list's own line. The paths are compared as texts, letter for letter, and the file
system is asked nothing of them: on a file system that folds letter case, two paths that differ only in case name one
file and are not refused. And each of the interpreter's tables stands in a folder named by its release: the part of
its path before its last part is the release, letter for letter.

THE JOIN, one function that manifest and lay both run, after the head and the tree's paths are read. Each group file
is read as JSON with no key twice, every number in it an integer, written with no fraction and no exponent and read
as an integer (a number written with either is refused as the file's shape, the file named; an integer of more
digits than the interpreter reads from a text, 4300 as it is released, is refused as that shape too, in the line
that says the file is not UTF-8 JSON with no key twice): a kinds file an object of the members schema, name, prefix,
lean,
max_id_length (an integer), kinds (a list of objects, each with an id that is a text) and, where it has it,
gap_constructs (the same form), and no other member; RULES.json a list of objects, each with a rule_id that is a text.
Within one group's kinds file a kind, or a gap construct, stands once: an id written twice in its kinds, or twice in
its gap_constructs, is refused by kind_twice in a line that names the id, says whether it is a kind or a gap
construct, and names the file and the group, whether the two declarations are equal or not, in a profile of one group
as of two or more, so nothing is laid; it is tested as each group's file is read, before any test across groups,
and its line says `the kind` of an answer kind as of a maker kind. Of the maker kinds and of the answer kinds apart,
over the groups laid in
their order and each group's list in its own order: a kind is kept at its first place, and a kind of an id that a
later group declares again is dropped where its declaration is equal to the kept one as a parsed JSON value, and
refused by its id and the two groups (kind_differs) where it is not; the gap constructs are joined the same way by
their ids. Then schema and prefix must be equal as values across the joined files. The rules are the groups' lists in
their order, each group's rows in its own order; a rule_id met a second time, in another group or in the same one, is
refused by its id. Where the profile holds exactly one group, the one group's three files are laid as its own bytes,
never parsed and written again (the join of one list is the list), and a group that writes a kind twice is refused at
the lay, as at manifest, by kind_twice; where it holds two or more, the three are made: the bytes
json.dumps(obj, indent=1) + a line feed, ASCII, a kinds file's obj
of schema, name, prefix, lean, max_id_length, kinds and, where any joined file has it, gap_constructs, in that order,
with schema and prefix the joined files' own, max_id_length the greatest of theirs, name the profile's word with
every character outside a-z and 0-9 made an underscore and then `_maker` or `_answers`, and lean the fixed text
`Laid`; RULES.json's the joined list. Then the claims table is held to the groups laid: it
is read as JSON with no key twice, an object with a list lines of objects, and of a line its answer_kind, a text or
null (an absent member read as null), is read for the test and its obligation_id only for a refusal's words; every
answer_kind that is not null must be a kind of the joined answer kinds, a line that names another refused by its
obligation_id, or, where that is no text, by its place in the list of lines, counted from 0.

THE MADE NAME AND LEAN. The kernel's load (kernel/src/eval/kinds.rs) reads the FORM of a laid kinds file's name and
lean, each held to its pattern, and words its own refusals of the file with the name; so the made name, the profile's
word with every character outside a-z and 0-9 made an underscore and then `_maker` or `_answers`, is held to the
pattern the load holds a kinds file's name to, its constant IDENT, ^[a-z][a-z0-9_]{0,63}$: at manifest and at lay,
for every profile whatever its number of groups, a word that makes either made name outside it (a word whose first
character is no letter a-z, or a name of more than 64 characters) is refused by made_name_shape, in a line that says
the made name. The made lean is the fixed text `Laid`, which names no inductive, and it MUST BE PRESENT: the presence
of a lean is what tells the load that the file is of the form whose facts carry values. No program takes a Lean name,
a list or a member of an answer from the name or the lean of a laid kinds file.

manifest walks the source folder and writes at O, which must not exist, the bytes json.dumps(obj, sort_keys=True,
indent=1) + a line feed, ASCII, of exactly schema ("assure-core.profile.manifest/v2"), profile, head_sha256, parts
({part, file, sha256, bytes} for each profile file that stands, in the profile parts' order), files ({group, part,
file, sha256, bytes} for the three files of every group, by group's name, then by the group parts' order) and
tree_files ({path, sha256} for each tree path the head names: tree_vocabulary in its order, then declaration_rows,
then declaration_listing where not null, then the interpreter's tables in their list's order, then the head's own
tables in theirs, then caps in its list's order). It never reads the folder's own PROFILE.json, and it opens a caps
file, ROSTER.json and PINS.json only to sum them; it runs the join, so a folder the join refuses has no manifest. On
success it prints one line on standard output, `profile_folder manifest: O written, sha256 H`, O as written and H the
manifest's sum, and exits 0.

lay makes those bytes in memory and stops where the folder's PROFILE.json is absent, cannot be read, or is not those
bytes. Then it
lays DIR, which must not exist, flat: each tree_vocabulary file under its last path part; KINDS.maker.json and
KINDS.answers.json and RULES.json as the join gives them; BUILT-MAKERS.json, the cut that R's tools/cut_makers_table.py
writes from R's kernel/src/trunk/BUILT-MAKERS.json over the kind files whose cut is true, in the order tree_vocabulary,
then the laid maker, then the laid answer kinds; CLAIMS-TABLE.json; WORDS.json, ROSTER.json and PINS.json where the
profile has them; the declaration rows and listing under their last path parts where the head names them; each table
the head names, the interpreter's then the head's own, under its name; each caps file under its last path part;
FOOTINGS.json, which R's ci/tools/premise_footings.py print writes over every text of every list premise_ids and
disproven_premise_ids of the claims table's lines and every text of the table's top member reading_tool_premise_ids
where it stands, each once, sorted; and MANIFEST.json, the check word's form
(schema "assure-core.check.pinned/v2" and its nineteen keys in the word's order: schema, profile, groups (the names
laid), joined (true where two or more groups are made into one, false where one group's bytes are laid), vocabulary,
rules, table, answer_table, words, roster, pins ({file, sha256} or null), declaration_rows, declaration_listing,
interpreter_release (the interpreter's release or null), tables ({name, file, sha256}, file the laid name, which is
the name), takes_record, caps ({file, sha256}), footings, served; the bytes json.dumps(obj, indent=1) + a line feed),
served true for yes and false for no. Every laid file but the cut, the footings, the made files and MANIFEST.json is
its source's bytes, never parsed and written again. The two tools are run as programs of R
(this interpreter, -I -B, the tool's path in R), never imported; their working files and reports, and the laid kinds
files the cut reads, stand in a new folder inside DIR that this tool makes and removes before it writes a laid file,
MANIFEST.json last; on a stop DIR, which it made, is removed whole. On success it prints one line a file,
`NAME sha256`, in the laid manifest's order, then MANIFEST.json's line, and exits 0.

A LINE SHARES A RELEASE. lay, once the footing tool's print is in its working folder and before it writes a laid file,
reads the print's premises by their ids and, for each line of the claims table and for each of the line's two lists,
premise_ids and disproven_premise_ids, apart: it takes the premises of the list whose printed footing is an object whose
releases is a list; a premise's release texts are the texts of its releases and the release text of each item of its
carried, where the footing has that member as a list; the intersection of those sets over the list must hold one text at
least. A premise whose footing is null, or whose `releases` is null (a premise about a file of the tree), is passed
over, as the claims word asks it no release; a list with no premise that has releases is not judged. A premise whose
footing is an object whose `releases` is absent, or is neither null nor a list, is passed over here too: the claims word
refuses a print that holds one, whole (`footings_not_held`), so a folder laid over such a print answers no check. An id
of a list that the print does not hold is passed over too; the claims word refuses that document, footing_absent. A
premise whose releases is an empty list has no release text, so its list shares none. A list whose intersection is empty
is refused, line_shares_no_release, in a line that names, in this order, the line's place among the lines of that
obligation (from 1), the obligation (its obligation_id as JSON, null where it has none), the table's file
(kernel/profiles/WORD/CLAIMS-TABLE.json) and which of the two lists: one line a list so refused (but see the limits
below), the lines sorted as texts (so a place of two digits may stand before a place of one), and nothing is laid. Lines
with no `obligation_id` are counted together under `null`. NOT REFUSED: two lines of one obligation, each of whose lists
shares a release, whether the two lines' releases meet or are disjoint (each list is judged alone; the claims word,
kernel/src/claims.rs, tries an obligation's lines in the table's order and takes the first that reads holds or
disproven); and a list whose premises stand at one release only, where they share it. The rule adds nothing to
MANIFEST.json and changes no laid byte. The rule reads the footing tool's print with this tool's own reader and goes
through `premises` item by item, taking each item's `id` and `footing`. WHERE THAT READING FAILS the lay now stops,
tool_failed, where before the rule the print was laid unread: the reader refuses the bytes, as it refuses any file it
reads (not UTF-8, a key twice, a constant that is no JSON value, nested past its depth, an integer of more digits than
it takes); the print is no object, or has no `premises`; `premises` cannot be gone through; an item of it is no object
holding `id` and `footing`; or an `id` cannot be a key (a list, an object). A `premises` that is no list and holds no
item (an empty object, an empty text) is read as holding none. WHERE THE READING DOES NOT FAIL, a folder none of whose
lists the rule refuses lays as it laid before the rule.

A LINE'S PREMISES ARE HELD TO THE TABLE'S UNDER. In the same pass, after the release rule and over the same reading of
the print, lay holds each line of the claims table, and each of its two lists, premise_ids and disproven_premise_ids,
apart, to the table's top member under: for each premise the list names whose printed footing is an object whose
under is an object, and for each subject S that under has as a member, the table's under holds an item whose subject
is S, letter for letter, that covers the premise. An item covers it where its premises is a list and the premise is
one of them, or where its text is a text and that text is one of the texts the footing lists under S, letter for
letter (the texts of S's list; a member S that is no list lists none). A table whose under is absent or no list holds
no item. Each (line, list, premise, subject) not covered is refused, premise_under_unlisted, in one line that names,
in this order, the line's place among the lines of its obligation (from 1, counted as above), the obligation (as
above), the table's file, the list, the premise's id and the subject (each as JSON); the lines sorted as texts, each
(line, list, premise, subject) said once however often the list names the premise, and nothing is laid. WHERE BOTH
RULES WOULD REFUSE, the release rule's refusal is the one said: it is tried first, and this rule is not run. NOT
JUDGED, each for its reason: a premise whose footing is null, carries no under, or whose under is null, or an object
with no member (it says nothing of what its runs were made under); a premise whose under is neither absent, null nor
an object, passed over as the release rule passes over a releases off its form (the claims word refuses a print that
holds one, whole, footings_not_held); an id of a list that the print does not hold (footing_absent, as above); the
ids of the table's top member reading_tool_premise_ids (the claims word asks no under of them), though an id that
stands there and in a line's list is judged for that list; and an item that names a premise whose footing lists
nothing under the item's subject (the claims word turns that claim itself, at the answer; a premise is judged only
for the subjects its own footing lists). manifest does not run the rule; a print not of its form is the stop said
above, tool_failed. The rule adds nothing to MANIFEST.json and changes no laid byte: a folder that neither rule
refuses lays as it laid before either. So of a claims table lay holds, beside the join's test of its answer kinds,
three rules: two over the footing tool's print, the release rule above and this one, and the word maps' rule below,
which reads no print.

THE TWO WORD MAPS READ A WORD ONE WAY. A word's reading is written twice in a profile's folder: the claims table's
top member word_readings (an object, word to reading), which the customer's answer follows, and WORDS.json's top
member readings (a list of {word, reading}), which the kernel's load follows when it chooses a line's admission
rules. WHERE THE FOLDER HOLDS WORDS.json, lay reads the two, and for each word both carry the two readings are equal,
letter for letter; else word_reading_differs, one line for each such word, the lines sorted as texts, each naming, in
this order and each as JSON, the word, WORDS.json's reading, the table's reading, WORDS.json's path
(kernel/profiles/WORD/WORDS.json) and the table's path, and nothing is laid. THE NO-CASE WORD: where the table's top
member no_case is an object, its word is the one word of WORDS.json whose reading is `none`, letter for letter; else
no_case_word_differs, one line naming the no_case's word, that one word (or, where WORDS.json has no such word or
more than one, the list of them, which no word equals) and the two paths, each as JSON; it is asked only where no word
differs. Where no_case is null, absent or of another kind, nothing is asked of it. THE FORM READ: WORDS.json an object
whose readings is a list of objects, each with a word and a reading that are texts, no word twice; the table's
word_readings an object whose values are texts (absent is off the form, where WORDS.json stands). A map off that form
is word_maps_shape, its file named, and it is tested before any word is compared. A WORD ONE MAP CARRIES AND THE OTHER
DOES NOT is named and not refused: one line on standard error for each, `word_in_one_map: profile_folder named, `
then the word, the file that carries it and the file that does not, each as JSON, the lines sorted as texts, written
where the rule has passed, so they stand before any later refusal's line; the exit and every laid byte are as they
were. A word of WORDS.json whose reading is `none` is not named so: the table carries no reading for it by its form,
and its place in the table is no_case's. WHERE IT RUNS: in lay, after the manifest is held to the folder's
PROFILE.json and before the claims table's two lists are read, the laid names are held, DIR is made or a tool is
started, so it needs no print and leaves nothing; where this rule and the release rule or the under rule would both
refuse, this rule's refusal is the one said, as it is tried first. manifest does not run it. NOT JUDGED, each for its
reason: a folder with no WORDS.json (it has one map, and there is nothing to compare); which readings exist and what
each means (the claims word's and the load's own); which words each map must carry (the scope reader's read of the
folder); and the group folders' files (they carry no reading of a word). The rule adds nothing to MANIFEST.json and
changes no laid byte: a folder whose maps agree lays as it laid before the rule.

A refusal is one line on standard error, its code and then words, and exit 2 (line_shares_no_release one line a
list, premise_under_unlisted one line a (line, list, premise, subject), word_reading_differs one line a word, as
above), with three limits that stand: a path
the head names that holds a lone surrogate is not refused, the tool ending in the interpreter's own lines and exit
1; profile_absent says WORD as it was written, so a WORD that holds a line feed is said on two lines; and a
line_shares_no_release or premise_under_unlisted line names the table's path with WORD in it, so such a WORD splits
that line as well (the word maps' lines name their paths as JSON, so theirs does not). A value
nested too deep is refused where a file is read, by that file's own code, and where the join walks a group file's
parsed value again, by group_file_shape: to compare two values, naming the later group's file; to write a made
file, naming the made file and its groups. manifest removes O where the write of its bytes fails; where the file's
close or that removal fails, O may be left, empty or cut short. lay leaves no DIR and no working folder.
The codes: usage; out_exists; profile_absent (no folder for WORD, or the
folder cannot be listed); folder_entry (an entry of the profile's folder that is none of the above, no group folder,
no CLAIMS-TABLE.json, a group folder's entry that is none of the three names or no regular file, or one of the three
absent, a group folder that cannot be listed, or an entry that cannot be read; the words name the entry);
head_unreadable (HEAD.json absent, unreadable, not UTF-8, not JSON or a key twice);
head_shape; profile_not_the_folder; release_not_the_folder (one of the interpreter's tables whose path's part before
its last part is not the interpreter's release); tree_path_absent (a path the head names is no regular file of R,
a link on the way counted as none, or one that cannot be read); made_name_shape (a made name outside the load's
pattern, the name said); group_file_shape (a group file not of the form the join reads, a number in it that is no
integer, or a value in it nested too deep; the file named, or the made file and its groups); kind_twice (an id
written twice within one group's kinds
file, kind or gap construct, the file and the group named); kind_differs (an id and its two groups);
kinds_head_differs (schema or prefix, and its two groups); rule_twice (its id); claims_table_shape (not JSON with no
key twice, no list lines, a line that is no object, an answer_kind neither text nor null, or, for lay, a line without
the two lists of texts, or a reading_tool_premise_ids that is not a list of texts each 64 lower-case hex, sorted,
none twice); table_kind_not_laid (its obligation id, or its place); out_unwritable (for manifest, O cannot
be written; for lay, DIR or the working folder inside it cannot be made, written or read, or a tool cannot be
started); and for lay then: manifest_absent (PROFILE.json absent, or there and not read); manifest_differs;
laid_name_twice; tool_failed (a tool of R ended other than 0: its code and its standard error passed through, its lines
joined by ` | `, or the rule's reading of the footing tool's print fails, as said above); line_shares_no_release (one
line a list, as above); premise_under_unlisted (one line a (line, list, premise, subject), as above);
word_maps_shape (WORDS.json, or the table's word_readings where WORDS.json stands, off the form the word maps' rule
reads, the file named); word_reading_differs (one line a word both maps carry and read two ways, as above);
no_case_word_differs (the table's no_case an object whose word is not WORDS.json's one word read `none`).

What it does not do: it names no profile, group or kind; it reads nothing outside R but its own working files, and
writes nowhere but O, or DIR and the working folder inside it; it reads no member of a claims table's line for the
join but answer_kind, for a line's releases and for its premises' under only obligation_id and the two lists, of the
table's top members for these rules only lines and under, and of an item of under only its subject, text and
premises, of the table's top members for the word maps' rule only word_readings and no_case (of no_case only its
word), and of WORDS.json only readings (of an item only its word and reading), and no theorem; it does not
judge whether a premise belongs on a line, nor what a claim reads at a release no line covers; it reads nothing of what a table, a caps file or a pins file holds; it imports
and runs nothing of the kernel, and holds no head's cut flags to any clause. Stdlib only."""
from __future__ import annotations

import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile



HEAD_SCHEMA = "assure-core.profile.head/v2"
PROFILE_SCHEMA = "assure-core.profile.manifest/v2"
PINNED_SCHEMA = "assure-core.check.pinned/v2"
HEAD = "HEAD.json"
PROFILE = "PROFILE.json"
LAID_MANIFEST = "MANIFEST.json"
CUT = "BUILT-MAKERS.json"
FOOTINGS = "FOOTINGS.json"
CLAIMS = "CLAIMS-TABLE.json"
WORDS = "WORDS.json"
GROUP_PARTS = (("RULES.json", "rules"), ("KINDS.maker.json", "maker_kinds"), ("KINDS.answers.json", "answer_kinds"))
PROFILE_PARTS = ((CLAIMS, "claims_table"), ("WORDS.json", "words"), ("ROSTER.json", "roster"), ("PINS.json", "pins"))
KINDS_PARTS = ("KINDS.maker.json", "KINDS.answers.json")
MADE_SUFFIX = {"KINDS.maker.json": "_maker", "KINDS.answers.json": "_answers"}
KINDS_KEYS = ("schema", "name", "prefix", "lean", "max_id_length", "kinds", "gap_constructs")
MADE_LEAN = "Laid"
MADE_NAME = re.compile(r"[a-z][a-z0-9_]{0,63}")   # the load's IDENT, kernel/src/eval/kinds.rs
HEAD_KEYS = ("schema", "profile", "tree_vocabulary", "group_vocabulary", "declaration_rows", "declaration_listing",
             "interpreter", "tables", "takes_record", "caps")
PINNED_KEYS = ("schema", "profile", "groups", "joined", "vocabulary", "rules", "table", "answer_table", "words",
               "roster", "pins", "declaration_rows", "declaration_listing", "interpreter_release", "tables",
               "takes_record", "caps", "footings", "served")
GROUP_NAME = re.compile(r"[a-z0-9-]+")
TABLE_NAME = re.compile(r"[A-Za-z0-9._-]{1,128}")
RELEASE = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+")
TABLE = ("kernel", "src", "trunk", "BUILT-MAKERS.json")
CUT_TOOL = ("tools", "cut_makers_table.py")
FOOTINGS_TOOL = ("ci", "tools", "premise_footings.py")
ROW_ID = re.compile("[0-9a-f]{64}")


class Refused(Exception):
    """A refusal of the tool's own: its code and its words."""

    def __init__(self, code, words):
        super().__init__(code, words)
        self.code, self.words = code, words


def no_repeats(pairs):
    out = {}
    for k, v in pairs:
        if k in out:
            raise ValueError("the key %r stands twice" % k)
        out[k] = v
    return out


def no_constant(name):
    raise ValueError("the constant %s is not JSON" % name)


class NotInteger(ValueError):
    """A number of a group file written with a fraction or an exponent."""


def no_fraction(text):
    raise NotInteger("the number %s is written with a fraction or an exponent" % text[:40])


def loads(raw, integers=False):
    """JSON with no key twice and no constant; where integers, a number with a fraction or an exponent refused."""
    return json.loads(raw.decode("utf-8"), object_pairs_hook=no_repeats, parse_constant=no_constant,
                      **({"parse_float": no_fraction} if integers else {}))


def sha(b):
    return hashlib.sha256(b).hexdigest()


def one_part(s):
    return isinstance(s, str) and s not in ("", ".", "..") and "/" not in s and "\0" not in s


def tree_path(s):
    return isinstance(s, str) and s != "" and not s.startswith("/") and all(one_part(p) for p in s.split("/"))


def table_name(s):
    return isinstance(s, str) and TABLE_NAME.fullmatch(s) is not None and s not in (".", "..")


def parse_args(argv):
    """(verb, {flag: value}) for the two verbs' flag lists; None for any other argument list."""
    if not argv or argv[0] not in ("manifest", "lay"):
        return None
    verb, rest = argv[0], argv[1:]
    flags = ("--repo", "--profile", "--out") + (("--served",) if verb == "lay" else ())
    if verb == "lay" and "--entry-report" in rest:
        flags += ("--entry-report",)
    if len(rest) != 2 * len(flags):
        return None
    got = {}
    for i in range(0, len(rest), 2):
        flag, value = rest[i], rest[i + 1]
        if flag not in flags or flag in got or not value or value in flags:
            return None
        got[flag] = value
    if not tree_path(got["--profile"]) or (verb == "lay" and got["--served"] not in ("yes", "no")):
        return None
    return verb, got


def kind_of(path):
    """'dir', 'file', 'link', 'other' or None, by lstat."""
    try:
        m = os.lstat(path).st_mode
    except OSError:
        return None
    if stat.S_ISLNK(m):
        return "link"
    return "dir" if stat.S_ISDIR(m) else "file" if stat.S_ISREG(m) else "other"


def read_bytes(path):
    with open(path, "rb") as f:
        return f.read()


def tree_file(repo, path):
    """The bytes of a regular file of R at a tree path, no link on the way; None where there is none."""
    parts = path.split("/")
    at = repo
    for n, p in enumerate(parts):
        at = os.path.join(at, p)
        if kind_of(at) != ("file" if n == len(parts) - 1 else "dir"):
            return None
    try:
        return read_bytes(at)
    except OSError:
        return None


def walk(repo, word):
    """The source folder: (folder, {group: [(name, part, path)]} in group order, [(name, part, path)] of the profile's
    own files in their parts' order, has PROFILE.json)."""
    way = ["kernel", "profiles"] + word.split("/")
    for n in range(1, len(way) + 1):
        if kind_of(os.path.join(repo, *way[:n])) != "dir":
            raise Refused("profile_absent", "no folder kernel/profiles/%s in the tree" % word)
    folder = os.path.join(repo, *way)
    try:
        names = sorted(os.listdir(folder))
    except OSError as e:
        raise Refused("profile_absent", "the folder kernel/profiles/%s cannot be listed (%s)" % (word, e.strerror))
    own = dict(PROFILE_PARTS)
    groups, has_profile, present = {}, False, set()
    for name in names:
        k = kind_of(os.path.join(folder, name))
        if name in (HEAD, PROFILE) and k == "file":
            has_profile = has_profile or name == PROFILE
        elif name in own and k == "file":
            present.add(name)
        elif GROUP_NAME.fullmatch(name) and k == "dir":
            groups[name] = None
        else:
            raise Refused("folder_entry", "the entry %s of the profile's folder is none of %s, %s, %s and a group "
                          "folder" % (json.dumps(name), HEAD, PROFILE, ", ".join(f for f, _ in PROFILE_PARTS)))
    if not groups:
        raise Refused("folder_entry", "the profile's folder holds no group folder")
    if CLAIMS not in present:
        raise Refused("folder_entry", "the profile's folder has no %s" % CLAIMS)
    names_of_parts = dict(GROUP_PARTS)
    for g in groups:
        gdir = os.path.join(folder, g)
        try:
            entries = sorted(os.listdir(gdir))
        except OSError as e:
            raise Refused("folder_entry", "the group folder %s cannot be listed (%s)" % (g, e.strerror))
        for e in entries:
            if e not in names_of_parts or kind_of(os.path.join(gdir, e)) != "file":
                raise Refused("folder_entry", "the entry %s/%s is not one of the three names %s as a regular file"
                              % (g, json.dumps(e)[1:-1], ", ".join(f for f, _ in GROUP_PARTS)))
        for f, _ in GROUP_PARTS:
            if f not in entries:
                raise Refused("folder_entry", "the group folder %s has no %s" % (g, f))
        groups[g] = [(f, part, os.path.join(gdir, f)) for f, part in GROUP_PARTS]
    parts = [(f, part, os.path.join(folder, f)) for f, part in PROFILE_PARTS if f in present]
    return folder, groups, parts, has_profile


def bool_pair(v):
    return isinstance(v, dict) and set(v) == {"open", "cut"} and all(isinstance(v[k], bool) for k in v)


def read_head(folder, word):
    path = os.path.join(folder, HEAD)
    if kind_of(path) is None:
        raise Refused("head_unreadable", "the profile's folder has no %s" % HEAD)
    try:
        raw = read_bytes(path)
        head = loads(raw)
    except OSError as e:
        raise Refused("head_unreadable", "%s cannot be read (%s)" % (HEAD, e.strerror))
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("head_unreadable", "%s is not UTF-8 JSON with no key twice (%s)" % (HEAD, str(e)[:80]))
    if not isinstance(head, dict) or set(head) != set(HEAD_KEYS):
        raise Refused("head_shape", "the head is not an object of exactly the members %s" % ", ".join(HEAD_KEYS))
    if head["schema"] != HEAD_SCHEMA:
        raise Refused("head_shape", "the head's schema is not %s" % HEAD_SCHEMA)
    if not isinstance(head["profile"], str):
        raise Refused("head_shape", "the head's profile is not a text")
    tv = head["tree_vocabulary"]
    if not isinstance(tv, list):
        raise Refused("head_shape", "the head's tree_vocabulary is not a list")
    seen = set()
    for i, e in enumerate(tv):
        if not (isinstance(e, dict) and set(e) == {"path", "open", "cut"} and tree_path(e["path"])
                and isinstance(e["open"], bool) and isinstance(e["cut"], bool)):
            raise Refused("head_shape", "item %d of tree_vocabulary is not {path, open, cut} of a tree path" % i)
        if e["path"] in seen:
            raise Refused("head_shape", "item %d of tree_vocabulary names a path twice" % i)
        seen.add(e["path"])
    gv = head["group_vocabulary"]
    if not (isinstance(gv, dict) and set(gv) == set(KINDS_PARTS) and all(bool_pair(gv[k]) for k in KINDS_PARTS)):
        raise Refused("head_shape", "the head's group_vocabulary is not {%s} of {open, cut}" % ", ".join(KINDS_PARTS))
    for k in ("declaration_rows", "declaration_listing"):
        if head[k] is not None and not tree_path(head[k]):
            raise Refused("head_shape", "the head's %s is neither a tree path nor null" % k)
    interp = head["interpreter"]
    if interp is not None and not (isinstance(interp, dict) and set(interp) == {"release", "tables"}):
        raise Refused("head_shape", "the head's interpreter is neither null nor an object of exactly release, tables")
    if interp is not None and not (isinstance(interp["release"], str) and RELEASE.fullmatch(interp["release"])):
        raise Refused("head_shape", "the interpreter's release is not three parts of digits joined by full stops")
    names = set()
    for what, tl in ((("the interpreter's tables", interp["tables"]),) if interp is not None else ()) + (
            ("the head's tables", head["tables"]),):
        if not isinstance(tl, list):
            raise Refused("head_shape", "%s is not a list" % what)
        for i, e in enumerate(tl):
            if not (isinstance(e, dict) and set(e) == {"name", "path"} and table_name(e["name"])
                    and tree_path(e["path"])):
                raise Refused("head_shape", "item %d of %s is not {name, path} of a table's name (1 to 128 of the "
                              "ASCII letters, digits, ., _ and -, neither . nor ..) and a tree path" % (i, what))
            if e["name"] in names:
                raise Refused("head_shape", "item %d of %s names a table that one of the two lists names before it"
                              % (i, what))
            names.add(e["name"])
    if not isinstance(head["takes_record"], bool):
        raise Refused("head_shape", "the head's takes_record is not true or false")
    caps = head["caps"]
    if not isinstance(caps, list):
        raise Refused("head_shape", "the head's caps is not a list")
    lasts = {}
    for i, p in enumerate(caps):
        if not tree_path(p):
            raise Refused("head_shape", "item %d of caps is not a tree path" % i)
        if p in lasts.values():
            raise Refused("head_shape", "item %d of caps names a path twice" % i)
        last = p.split("/")[-1]
        if last in lasts:
            raise Refused("head_shape", "item %d of caps has the last part %s of the path %s before it"
                          % (i, json.dumps(last), json.dumps(lasts[last])))
        lasts[last] = p
    held = {}
    for where, p in places(head):
        if p in held:
            raise Refused("head_shape", "the path %s stands in %s and again in %s" % (json.dumps(p), held[p], where))
        held[p] = where
    if head["profile"] != word:
        raise Refused("profile_not_the_folder", "the head's profile is not the folder's name")
    for e in interp["tables"] if interp is not None else ():
        if e["path"].split("/")[:-1][-1:] != [interp["release"]]:
            raise Refused("release_not_the_folder", "the interpreter's table %s does not stand in a folder named "
                          "%s" % (json.dumps(e["path"]), json.dumps(interp["release"])))
    return raw, head


def places(head):
    """A head's paths, each with the place that holds it, in the order of its tree_files."""
    return [("tree_vocabulary", e["path"]) for e in head["tree_vocabulary"]] + [
        (k, head[k]) for k in ("declaration_rows", "declaration_listing") if head[k] is not None] + [
        ("the interpreter's tables", e["path"]) for e in (head["interpreter"]["tables"] if head["interpreter"]
                                                           is not None else [])] + [
        ("the head's tables", e["path"]) for e in head["tables"]] + [("caps", p) for p in head["caps"]]


def head_paths(head):
    return [p for _, p in places(head)]


def head_tables(head):
    """The tables a head names, the interpreter's then the head's own: [(name, path)]."""
    return [(e["name"], e["path"]) for e in (head["interpreter"]["tables"] if head["interpreter"] is not None
                                              else [])] + [(e["name"], e["path"]) for e in head["tables"]]


def group_doc(g, f, raw):
    """A group file's value, held to the form the join reads; group_file_shape where it is not."""
    where = "%s/%s" % (g, f)
    try:
        doc = loads(raw, integers=True)
    except NotInteger as e:
        raise Refused("group_file_shape", "%s: %s, and every number of a group file is an integer" % (where, e))
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("group_file_shape", "%s is not UTF-8 JSON with no key twice (%s)" % (where, str(e)[:80]))
    def ids(v, member):
        if not isinstance(v, list) or not all(isinstance(x, dict) and isinstance(x.get(member), str) for x in v):
            raise Refused("group_file_shape", "%s: a list that is not of objects each with a text %s" % (where, member))
    if f == "RULES.json":
        ids(doc, "rule_id")
        return doc
    if not isinstance(doc, dict) or not set(doc) <= set(KINDS_KEYS) or not set(KINDS_KEYS[:6]) <= set(doc):
        raise Refused("group_file_shape", "%s is not an object of the members %s and, where it has it, %s"
                      % (where, ", ".join(KINDS_KEYS[:6]), KINDS_KEYS[6]))
    n = doc["max_id_length"]
    if not isinstance(n, int) or isinstance(n, bool):
        raise Refused("group_file_shape", "%s: max_id_length is not an integer" % where)
    for member, what in (("kinds", "kind"), ("gap_constructs", "gap construct")):
        if member in doc:
            ids(doc[member], "id")
            met = set()
            for x in doc[member]:
                if x["id"] in met:
                    raise Refused("kind_twice", "the %s %s stands twice in %s of the group %s"
                                  % (what, json.dumps(x["id"]), f, g))
                met.add(x["id"])
    return doc


def same(a, b):
    """Equal as parsed JSON values: of one JSON type at every depth (true is not 1, 1 is not 1.0), objects by their
    members whatever their order, lists item for item."""
    if type(a) is not type(b):
        return False
    if isinstance(a, dict):
        return set(a) == set(b) and all(same(a[k], b[k]) for k in a)
    if isinstance(a, list):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    return a == b


def deep(walk, where, doing):
    """A walk of a parsed value that has been read: a value nested too deep for it is group_file_shape, the file
    named, as where the file is read."""
    try:
        return walk()
    except RecursionError:
        raise Refused("group_file_shape", "%s holds a value nested too deep for the join to %s" % (where, doing))


def join_by_id(lists, what, f):
    """[(group, [item])] joined, each group's list holding an id once (group_doc): each id kept at its first place,
    an equal item of a later group dropped, a differing one refused by its id and its two groups."""
    kept, first = [], {}
    for g, items in lists:
        for x in items:
            i = x["id"]
            if i not in first:
                first[i] = (g, x)
                kept.append(x)
            elif not deep(lambda: same(first[i][1], x), "%s/%s" % (g, f), "compare"):
                raise Refused("kind_differs", "the %s %s of the group %s is not, as a value, its declaration in the "
                              "group %s" % (what, json.dumps(i), g, first[i][0]))
    return kept


def made_names(word):
    """The made kinds files' names, held to the load's pattern; made_name_shape where one is outside it."""
    names = {f: re.sub(r"[^a-z0-9]", "_", word) + MADE_SUFFIX[f] for f in KINDS_PARTS}
    for f in KINDS_PARTS:
        if MADE_NAME.fullmatch(names[f]) is None:
            raise Refused("made_name_shape", "the made name %s of %s is not of the pattern ^[a-z][a-z0-9_]{0,63}$ the "
                          "kernel's load holds a kinds file's name to" % (json.dumps(names[f]), f))
    return names


def made(obj):
    return (json.dumps(obj, indent=1) + "\n").encode("ascii")


def join(word, groups, group_bytes, claims_raw):
    """J1 to J5, the same function for manifest and for lay: ({laid name: bytes} of the three, joined) where the
    claims table is held to the groups laid."""
    docs = {(g, f): group_doc(g, f, group_bytes[(g, f)]) for g in groups for f, _ in GROUP_PARTS}
    order = list(groups)
    out = {}
    answer_ids = None
    for f in KINDS_PARTS:
        files = [(g, docs[(g, f)]) for g in order]
        what = "kind" if f == "KINDS.maker.json" else "answer kind"
        kinds = join_by_id([(g, d["kinds"]) for g, d in files], what, f)
        has_gaps = any("gap_constructs" in d for _, d in files)
        gaps = join_by_id([(g, d.get("gap_constructs", [])) for g, d in files], "gap construct", f)
        g0, d0 = files[0]
        for member in ("schema", "prefix"):
            for g, d in files[1:]:
                if not deep(lambda: same(d[member], d0[member]), "%s/%s" % (g, f), "compare"):
                    raise Refused("kinds_head_differs", "the member %s of %s in the group %s differs from the group %s"
                                  % (member, f, g, g0))
        if f == "KINDS.answers.json":
            answer_ids = {k["id"] for k in kinds}
        if len(order) == 1:
            out[f] = group_bytes[(g0, f)]
            continue
        obj = {"schema": d0["schema"], "name": made_names(word)[f],
               "prefix": d0["prefix"], "lean": MADE_LEAN, "max_id_length": max(d["max_id_length"] for _, d in files),
               "kinds": kinds}
        if has_gaps:
            obj["gap_constructs"] = gaps
        out[f] = deep(lambda: made(obj), "the made %s of the groups %s" % (f, ", ".join(order)), "write")
    rules, seen = [], set()
    for g in order:
        for r in docs[(g, "RULES.json")]:
            if r["rule_id"] in seen:
                raise Refused("rule_twice", "the rule_id %s stands a second time, in the group %s"
                              % (json.dumps(r["rule_id"]), g))
            seen.add(r["rule_id"])
            rules.append(r)
    out["RULES.json"] = group_bytes[(order[0], "RULES.json")] if len(order) == 1 else deep(
        lambda: made(rules), "the made RULES.json of the groups %s" % ", ".join(order), "write")
    held_to_groups(claims_raw, answer_ids, {r["rule_id"]: r.get("emit") for r in rules})
    return out, len(order) > 1


def claim_lines(doc):
    if not isinstance(doc, dict) or not isinstance(doc.get("lines"), list):
        raise Refused("claims_table_shape", "%s has no list lines" % CLAIMS)
    alternatives = doc.get("alternative_lines", [])
    if not isinstance(alternatives, list):
        raise Refused("claims_table_shape", "%s has no list alternative_lines" % CLAIMS)
    return doc["lines"] + alternatives


def held_to_groups(raw, answer_ids, emitters):
    """J5: every answer_kind of the claims table that is not null is a kind of the joined answer kinds."""
    try:
        doc = loads(raw)
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("claims_table_shape", "%s is not UTF-8 JSON with no key twice (%s)" % (CLAIMS, str(e)[:80]))
    for i, line in enumerate(claim_lines(doc)):
        if not isinstance(line, dict):
            raise Refused("claims_table_shape", "line %d of %s is no object" % (i, CLAIMS))
        a = line.get("answer_kind")
        if a is not None and not isinstance(a, str):
            raise Refused("claims_table_shape", "line %d of %s has an answer_kind neither a text nor null"
                          % (i, CLAIMS))
        if a is not None and a not in answer_ids:
            ob = line.get("obligation_id")
            raise Refused("table_kind_not_laid", "the line %s of %s names the answer kind %s, which no group laid "
                          "declares" % (json.dumps(ob) if isinstance(ob, str) else "%d" % i, CLAIMS, json.dumps(a)))
        if i >= len(doc["lines"]):
            rule = line.get("answer_rule")
            if not isinstance(a, str) or not isinstance(rule, str) or emitters.get(rule) != a:
                raise Refused("claims_table_shape", "%s alternative_lines[%d] needs a rule that emits its answer kind"
                              % (CLAIMS, i - len(doc["lines"])))


def make_manifest(repo, word):
    """F4's bytes, with what lay needs of the walk and of the join."""
    folder, groups, own, has_profile = walk(repo, word)
    head_raw, head = read_head(folder, word)
    made_names(word)
    trees = {}
    for p in head_paths(head):
        b = tree_file(repo, p)
        if b is None:
            raise Refused("tree_path_absent", "the head's path %s is no regular file of the tree" % json.dumps(p))
        trees[p] = b
    def read(where, path):
        try:
            return read_bytes(path)
        except OSError as e:
            raise Refused("folder_entry", "the entry %s cannot be read (%s)" % (where, e.strerror))
    parts, own_bytes = [], {}
    for f, part, path in own:
        b = own_bytes[f] = read(f, path)
        parts.append({"part": part, "file": f, "sha256": sha(b), "bytes": len(b)})
    files, group_bytes = [], {}
    for g, gparts in groups.items():
        for f, part, path in gparts:
            b = group_bytes[(g, f)] = read("%s/%s" % (g, f), path)
            files.append({"group": g, "part": part, "file": f, "sha256": sha(b), "bytes": len(b)})
    laid3, joined = join(word, groups, group_bytes, own_bytes[CLAIMS])
    obj = {"schema": PROFILE_SCHEMA, "profile": word, "head_sha256": sha(head_raw), "parts": parts, "files": files,
           "tree_files": [{"path": p, "sha256": sha(trees[p])} for p in head_paths(head)]}
    out = (json.dumps(obj, sort_keys=True, indent=1) + "\n").encode("ascii")
    return out, folder, list(groups), has_profile, head, trees, own_bytes, laid3, joined


def premise_ids(raw):
    try:
        doc = loads(raw)
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("claims_table_shape", "CLAIMS-TABLE.json is not UTF-8 JSON with no key twice (%s)" % str(e)[:80])
    ids = set()
    for i, line in enumerate(claim_lines(doc)):
        for k in ("premise_ids", "disproven_premise_ids"):
            v = line.get(k) if isinstance(line, dict) else None
            if not isinstance(v, list) or not all(isinstance(x, str) for x in v):
                raise Refused("claims_table_shape", "line %d of CLAIMS-TABLE.json has no list %s of texts" % (i, k))
            ids.update(v)
    # the reading tools a claim of the profile may rest on: optional; where it stands, a list of row ids, each 64
    # lower-case hex, sorted, none twice: the form this member takes in a claims table
    if "reading_tool_premise_ids" in doc:
        v = doc["reading_tool_premise_ids"]
        if not isinstance(v, list) or not all(isinstance(x, str) for x in v):
            raise Refused("claims_table_shape",
                          "CLAIMS-TABLE.json has a reading_tool_premise_ids that is no list of texts")
        for x in v:
            if not ROW_ID.fullmatch(x):
                raise Refused("claims_table_shape", "CLAIMS-TABLE.json's reading_tool_premise_ids holds %s, which is "
                              "not 64 lower-case hex" % json.dumps(x))
        if v != sorted(set(v)):
            raise Refused("claims_table_shape", "CLAIMS-TABLE.json's reading_tool_premise_ids is not sorted, or "
                          "holds an id twice")
        ids.update(v)
    return sorted(ids)


def releases_of(footing):
    """A premise's release texts, as the claims word asks them: None where its footing is null or its releases is
    not a list (a premise about a file of the tree); else its releases and the release of each item of its carried,
    where the footing has that member."""
    if not isinstance(footing, dict) or not isinstance(footing.get("releases"), list):
        return None
    texts = set(r for r in footing["releases"] if isinstance(r, str))
    carried = footing.get("carried")
    if isinstance(carried, list):
        texts.update(c["release"] for c in carried if isinstance(c, dict) and isinstance(c.get("release"), str))
    return texts


def shares_a_release(word, claims_raw, print_raw):
    """Each list of each line of the claims table, premise_ids and disproven_premise_ids apart: the release texts of
    its premises that have releases share one text at least; a list with no such premise is not judged.
    line_shares_no_release, one line a list, sorted, where one does not."""
    try:
        footings = {p["id"]: p["footing"] for p in loads(print_raw)["premises"]}
    except (UnicodeDecodeError, ValueError, RecursionError, KeyError, TypeError) as e:
        raise Refused("tool_failed", "%s wrote a print that is not of its form (%s)" % ("/".join(FOOTINGS_TOOL),
                                                                                        str(e)[:80]))
    table = "kernel/profiles/%s/%s" % (word, CLAIMS)
    lines, places = [], {}
    for line in claim_lines(loads(claims_raw)):   # premise_ids has held the table to its form
        ob = line.get("obligation_id")
        key = json.dumps(ob, sort_keys=True)
        places[key] = places.get(key, 0) + 1
        for k in ("premise_ids", "disproven_premise_ids"):
            sets = [s for s in (releases_of(footings.get(i)) for i in line[k]) if s is not None]
            if sets and not set.intersection(*sets):
                lines.append("the line %d of the obligation %s in %s: its list %s names premises whose releases "
                             "share no release" % (places[key], key, table, k))
    if lines:
        raise Refused("line_shares_no_release", sorted(lines))
    return footings


def under_of(footing):
    """The subjects a premise's footing lists texts under, each with its texts: None where the footing is null or
    its `under` is absent or is not an object (null among them)."""
    if not isinstance(footing, dict) or not isinstance(footing.get("under"), dict):
        return None
    return {s: [t for t in v if isinstance(t, str)] if isinstance(v, list) else [] for s, v in footing["under"].items()}


def covers(item, premise, subject, texts):
    """An item of the table's `under` of the subject that names the premise among its premises, or whose own text is
    one of the texts the premise's footing lists under the subject, letter for letter."""
    if not isinstance(item, dict) or item.get("subject") != subject:
        return False
    named = item.get("premises")
    text = item.get("text")
    return (isinstance(named, list) and premise in named) or (isinstance(text, str) and text in texts)


def under_listed(word, claims_raw, footings):
    """Each premise of each list of each line, premise_ids and disproven_premise_ids apart, whose footing lists texts
    under a subject: the table's `under` holds an item of that subject that covers it. premise_under_unlisted, one line
    for each (line, list, premise, subject) not covered, sorted, where one is not."""
    doc = loads(claims_raw)   # premise_ids has held the table to its form
    items = doc.get("under") if isinstance(doc.get("under"), list) else []
    table = "kernel/profiles/%s/%s" % (word, CLAIMS)
    lines, places = set(), {}
    for line in claim_lines(doc):
        key = json.dumps(line.get("obligation_id"), sort_keys=True)
        places[key] = places.get(key, 0) + 1
        for k in ("premise_ids", "disproven_premise_ids"):
            for p in line[k]:
                for s, texts in (under_of(footings.get(p)) or {}).items():
                    if not any(covers(i, p, s, texts) for i in items):
                        lines.add("the line %d of the obligation %s in %s: its list %s names the premise %s, whose "
                                  "footing lists texts under the subject %s, and no item of that subject in the "
                                  "table's under covers it" % (places[key], key, table, k, json.dumps(p),
                                                               json.dumps(s)))
    if lines:
        raise Refused("premise_under_unlisted", sorted(lines))


def word_maps(word, own):
    """W1 to W5: where the folder holds WORDS.json, each word its readings and the claims table's word_readings both
    carry is read the same way in both, letter for letter (word_reading_differs, one line a word, sorted), and the
    table's no_case, where it is an object, names WORDS.json's one word whose reading is `none`
    (no_case_word_differs); either map off its form is word_maps_shape. The named lines of the words one map carries
    and the other does not, sorted, are returned for standard error; nothing is refused for them."""
    if WORDS not in own:
        return []
    wpath, tpath = ("kernel/profiles/%s/%s" % (word, f) for f in (WORDS, CLAIMS))
    try:
        wdoc = loads(own[WORDS])
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Refused("word_maps_shape", "%s is not UTF-8 JSON with no key twice (%s)" % (json.dumps(wpath),
                                                                                         str(e)[:80]))
    readings = wdoc.get("readings") if isinstance(wdoc, dict) else None
    if not isinstance(readings, list):
        raise Refused("word_maps_shape", "%s is no object whose readings is a list" % json.dumps(wpath))
    wmap = {}
    for i, x in enumerate(readings):
        if not (isinstance(x, dict) and isinstance(x.get("word"), str) and isinstance(x.get("reading"), str)):
            raise Refused("word_maps_shape", "item %d of the readings of %s is no object whose word and reading are "
                          "texts" % (i, json.dumps(wpath)))
        if x["word"] in wmap:
            raise Refused("word_maps_shape", "the readings of %s hold the word %s twice"
                          % (json.dumps(wpath), json.dumps(x["word"])))
        wmap[x["word"]] = x["reading"]
    tdoc = loads(own[CLAIMS])   # held_to_groups has read it, an object
    tmap = tdoc.get("word_readings")
    if not isinstance(tmap, dict) or not all(isinstance(v, str) for v in tmap.values()):
        raise Refused("word_maps_shape", "the word_readings of %s is no object whose values are texts"
                      % json.dumps(tpath))
    differs = sorted("the word %s reads %s in WORDS.json and %s in the claims table (%s, %s)"
                     % (json.dumps(w), json.dumps(wmap[w]), json.dumps(tmap[w]), json.dumps(wpath),
                        json.dumps(tpath)) for w in wmap if w in tmap and wmap[w] != tmap[w])
    if differs:
        raise Refused("word_reading_differs", differs)
    nones = [w for w in wmap if wmap[w] == "none"]
    no_case = tdoc.get("no_case")
    if isinstance(no_case, dict):
        named = no_case.get("word")
        if len(nones) != 1 or not isinstance(named, str) or named != nones[0]:
            raise Refused("no_case_word_differs", "the claims table's no_case names the word %s and WORDS.json's one "
                          "word whose reading is \"none\" is %s (%s, %s)"
                          % (json.dumps(named), json.dumps(nones[0] if len(nones) == 1 else nones),
                             json.dumps(wpath), json.dumps(tpath)))
    one = [(w, wpath, tpath) for w in wmap if w not in tmap and wmap[w] != "none"] + [
        (w, tpath, wpath) for w in tmap if w not in wmap]
    return sorted("word_in_one_map: profile_folder named, the word %s stands in %s and not in %s"
                  % (json.dumps(w), json.dumps(a), json.dumps(b)) for w, a, b in one)


def run_tool(repo, parts, args, work, name):
    """A tool of R run as a program; its outputs kept in the working folder; a stop where it ends other than 0."""
    tool = os.path.join(repo, *parts)
    o, e = os.path.join(work, name + ".stdout"), os.path.join(work, name + ".stderr")
    with open(o, "xb") as out, open(e, "xb") as err:
        rc = subprocess.run([sys.executable, "-I", "-B", tool] + args, stdin=subprocess.DEVNULL, stdout=out,
                            stderr=err, cwd=work).returncode
    if rc != 0:
        said = read_bytes(e).decode("utf-8", "backslashreplace")
        said = " | ".join(t for t in said.splitlines() if t.strip()) or "(nothing on standard error)"
        raise Refused("tool_failed", "%s ended %d: %s" % ("/".join(parts), rc, said))


def remove_whole(top):
    """The owner's read, write and search bits are set on each folder in DIR, DIR first, before its entries are
    listed, a failure to set them ignored; then DIR is removed, every error of the removal ignored."""
    def bits_back(path):
        try:
            m = os.lstat(path).st_mode
            if stat.S_ISDIR(m):
                os.chmod(path, stat.S_IMODE(m) | stat.S_IRWXU)
        except OSError:
            pass
    bits_back(top)
    for here, dirs, _ in os.walk(top):
        for d in dirs:
            bits_back(os.path.join(here, d))
    shutil.rmtree(top, ignore_errors=True)


def lay(repo, word, served, out_dir):
    mbytes, folder, groups, has_profile, head, trees, own, laid3, joined = make_manifest(repo, word)
    if not has_profile:
        raise Refused("manifest_absent", "the profile's folder has no %s" % PROFILE)
    try:
        if read_bytes(os.path.join(folder, PROFILE)) != mbytes:
            raise Refused("manifest_differs", "the folder's %s is not the manifest of the folder as it stands"
                          % PROFILE)
    except OSError as e:
        raise Refused("manifest_absent", "the folder's %s cannot be read (%s)" % (PROFILE, e.strerror))
    for named in word_maps(word, own):   # before DIR is made or a tool started: a refusal here leaves nothing
        print(named, file=sys.stderr)
    ids = premise_ids(own[CLAIMS])
    tv = head["tree_vocabulary"]
    gv = head["group_vocabulary"]
    last = lambda p: p.split("/")[-1]
    # the laid names in the laid order: (laid name, the source's or the join's bytes, or None for a tool's output)
    vocab = [(last(e["path"]), trees[e["path"]], e["open"]) for e in tv] + [
        (k, laid3[k], gv[k]["open"]) for k in KINDS_PARTS]
    laid = [(n, b) for n, b, _ in vocab] + [("RULES.json", laid3["RULES.json"]), (CUT, None), (CLAIMS, own[CLAIMS])]
    for f in ("WORDS.json", "ROSTER.json", "PINS.json"):
        if f in own:
            laid.append((f, own[f]))
    for k in ("declaration_rows", "declaration_listing"):
        if head[k] is not None:
            laid.append((last(head[k]), trees[head[k]]))
    tables = head_tables(head)
    laid += [(n, trees[p]) for n, p in tables]
    laid += [(last(p), trees[p]) for p in head["caps"]]
    laid.append((FOOTINGS, None))
    names = [n for n, _ in laid] + [LAID_MANIFEST]
    for n in names:
        if names.count(n) > 1:
            raise Refused("laid_name_twice", "two laid files would stand under the name %s" % json.dumps(n))
    try:
        os.mkdir(out_dir)
    except FileExistsError:
        raise Refused("out_exists", "the out path exists")
    except OSError as e:
        raise Refused("out_unwritable", "DIR cannot be made (%s)" % e.strerror)
    done = False
    try:
        try:
            work = tempfile.mkdtemp(prefix=".work-", dir=out_dir)
        except OSError as e:
            raise Refused("out_unwritable", "the working folder inside DIR cannot be made (%s)" % e.strerror)
        kinds = [os.path.join(repo, *e["path"].split("/")) for e in tv if e["cut"]]
        for k in KINDS_PARTS:
            if gv[k]["cut"]:
                kinds.append(os.path.join(work, "laid." + k))
                with open(kinds[-1], "xb") as f:
                    f.write(laid3[k])
        args = ["--table", os.path.join(repo, *TABLE)]
        for k in kinds:
            args += ["--kinds", k]
        args += ["--out", os.path.join(work, "cut.json"), "--report", os.path.join(work, "cut-report.json")]
        run_tool(repo, CUT_TOOL, args, work, "cut")
        with open(os.path.join(work, "ids.json"), "x", encoding="ascii") as f:
            f.write(json.dumps(ids) + "\n")
        run_tool(repo, FOOTINGS_TOOL, ["print", "--repo", repo, "--ids", os.path.join(work, "ids.json"),
                                       "--out", os.path.join(work, "footings.json")], work, "footings")
        out_of_tools = {CUT: read_bytes(os.path.join(work, "cut.json")),
                        FOOTINGS: read_bytes(os.path.join(work, "footings.json"))}
        under_listed(word, own[CLAIMS], shares_a_release(word, own[CLAIMS], out_of_tools[FOOTINGS]))
        laid = [(n, out_of_tools[n] if b is None else b) for n, b in laid]
        by = dict(laid)
        ref = lambda n: {"file": n, "sha256": sha(by[n])}
        opt = lambda n: ref(n) if n in by else None
        obj = {
            "schema": PINNED_SCHEMA, "profile": word, "groups": groups, "joined": joined,
            "vocabulary": [{"file": n, "sha256": sha(by[n]), "open": o} for n, _, o in vocab],
            "rules": ref("RULES.json"), "table": ref(CUT), "answer_table": ref(CLAIMS),
            "words": opt("WORDS.json"), "roster": opt("ROSTER.json"), "pins": opt("PINS.json"),
            "declaration_rows": None if head["declaration_rows"] is None else ref(last(head["declaration_rows"])),
            "declaration_listing": None if head["declaration_listing"] is None
            else ref(last(head["declaration_listing"])),
            "interpreter_release": None if head["interpreter"] is None else head["interpreter"]["release"],
            "tables": [{"name": n, "file": n, "sha256": sha(by[n])} for n, _ in tables],
            "takes_record": head["takes_record"],
            "caps": [ref(last(p)) for p in head["caps"]],
            "footings": ref(FOOTINGS), "served": served == "yes",
        }
        assert tuple(obj) == PINNED_KEYS
        pinned = (json.dumps(obj, indent=1) + "\n").encode("ascii")
        order = [e["file"] for e in obj["vocabulary"]] + [obj[k]["file"] for k in PINNED_KEYS[5:13] if obj[k]] + [
            e["file"] for e in obj["tables"]] + [e["file"] for e in obj["caps"]] + [FOOTINGS]
        try:
            shutil.rmtree(work)
            for n, b in laid + [(LAID_MANIFEST, pinned)]:
                with open(os.path.join(out_dir, n), "xb") as f:
                    f.write(b)
        except OSError as e:
            raise Refused("out_unwritable", "DIR cannot be laid (%s)" % e.strerror)
        done = True
    except OSError as e:
        raise Refused("out_unwritable", "the working folder inside DIR cannot be written or read, or a tool cannot be "
                      "started (%s)" % (e.strerror or e))
    finally:
        if not done:
            remove_whole(out_dir)
    return [(n, sha(by[n])) for n in order] + [(LAID_MANIFEST, sha(pinned))]


def main(argv):
    got = parse_args(argv)
    if got is None:
        print("usage: profile_folder refused, the arguments are manifest --repo R --profile WORD --out O, or lay "
              "--repo R --profile WORD --served yes|no --out DIR [--entry-report FILE], as pairs, WORD one path part or more",
              file=sys.stderr)
        return 2
    verb, a = got
    # R, and lay's DIR, made absolute once, before anything is read: joined to the working directory where written
    # relative, no link resolved. The tools of R run in a folder inside DIR, so every path handed on follows from these.
    # manifest's O is opened from the working directory and printed as written, and is left as given.
    try:
        cwd = os.getcwd()
    except OSError:
        cwd = None
    absolute = lambda p: p if cwd is None or os.path.isabs(p) else os.path.join(cwd, p)
    repo, word, out = absolute(a["--repo"]), a["--profile"], a["--out"]
    if word == "python/stdlib":
        word = "python/stdlib-http"
    if verb == "lay":
        out = absolute(out)
    try:
        if os.path.lexists(out):
            raise Refused("out_exists", "the out path exists")
        if verb == "manifest":
            mbytes = make_manifest(repo, word)[0]
            try:
                with open(out, "xb") as f:
                    try:
                        f.write(mbytes)
                    except OSError:
                        f.close()
                        os.remove(out)
                        raise
            except FileExistsError:
                raise Refused("out_exists", "the out path exists")
            except OSError as e:
                raise Refused("out_unwritable", "the manifest cannot be written (%s)" % e.strerror)
            print("profile_folder manifest: %s written, sha256 %s" % (out, sha(mbytes)))
            return 0
        report = a.get("--entry-report")
        if report is not None:
            if os.path.lexists(report) or os.path.abspath(report) == os.path.abspath(out):
                raise Refused("out_exists", "the entry report path exists or names the output folder")
            try:
                # Isolated file entry points resolve sibling modules through the installed directory.
                if __name__ == "__main__" and sys.flags.isolated:
                    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                                             "profile_folder", *sys.argv[1:]])
                import open_entry_catalog
                entries = open_entry_catalog.entries(Path(repo), word)
            except (ValueError, OSError, KeyError) as exc:
                raise Refused("entry_invalid", str(exc)) from exc
        files = lay(repo, word, a["--served"], out)
        if report is not None:
            data = {"schema": "openpremise.profile-entry-report/v1", "profile": word,
                    "manifest_sha256": dict(files)[LAID_MANIFEST], "entry_door": entries}
            try:
                with open(report, "x", encoding="utf-8") as stream:
                    try:
                        stream.write(json.dumps(data, sort_keys=True, indent=2) + "\n")
                    except OSError:
                        os.remove(report)
                        raise
            except OSError as exc:
                remove_whole(out)
                raise Refused("out_unwritable", "the entry report could not be written") from exc
        for n, h in files:
            print("%s %s" % (n, h))
        return 0
    except Refused as r:
        for words in r.words if isinstance(r.words, list) else [r.words]:
            print("%s: profile_folder refused, %s" % (r.code, words), file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
