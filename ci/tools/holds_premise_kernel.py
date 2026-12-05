#!/usr/bin/env python3
"""THE PREMISE GATE's KERNEL STEP: each word the kernel wrote, against the set the judge derives on the rules it ran on.

    sudo python3 -I -B ci/tools/holds_premise_kernel.py take --gate GATE --spec SPEC --root TREE --kernel KERNEL \\
        --head-tree HEAD [--laid-root LAID] --deferred DEFERRED.json --out TAKEN
    python3 -I -B ci/tools/holds_premise_kernel.py take --plan --gate GATE --spec SPEC --root TREE --deferred DEFERRED.json
    python3 -I -B ci/tools/holds_premise_kernel.py judge --taken TAKEN --repo CHECKOUT --list LIST \\
        [--base-list BASELIST] [--copy HEADCOPY] [--out REPORT]

WHAT IT HOLDS, the sentence that would be false without it: "every word the head's kernel wrote for a built line, in
this round's second run of the kernel check rows, lies in the set the judge derives for that line from the rules it
ran on; and every built line of the head was seen so on a chain of rules equal to its own, as the judge gathers a
line's chain, by a record whose kinds are exactly the head's kinds, entry for entry, or stands by name on the list."

This file imports the judge (holds_premise.py) and the rows' runner (spec_run.py) from beside itself; neither imports
this file. Exits, each command: 0; 1 a refusal (judge alone); 2 a setup error or a usage fault. TAKE takes the
runner's own setup classes (its SetupError, a failed or timed-out start of a command), a missing key, and the classes
JUDGE takes (AttributeError and RecursionError among them) as setup errors: it never ends 1. JUDGE writes its report BEFORE it prints: a report that cannot be written is a setup error
the totals line counts. A profile folder, a claims table, a group folder of a profile folder, or a group's kinds file, that is a link, is a
setup line naming it, in JUDGE and in the static judge alike (one reader, holds_premise.profile_links); the list is
opened with no link followed; an INDEX number that is no whole number (a bool among them) is refused; a member name
the system cannot open (a NUL in it) is the record's names-outside, and the count line and the report still stand.
THE PAIR (profile, id) IS KEPT A PAIR: a refusal's report path is the JSON list of its parts, the causes are a
list of {profile, id, cause}, and a refusal's printed line holds the pair in the report's form (that JSON list), so no
two pairs print one line. The count lines say "built ids" where they count ids, and "built lines" beside them.

TAKE (as the superuser, in the kernel rows job, after the kernel rows step). It is handed what the kernel rows
step hands the runner, including the same --laid-root when a row binds a laid profile. It repeats the runner's
preflight using the runner's own functions:
  check_kernel_copy, checked_laid_root, refuse_links
  groups, the gate's view table, load_values and scan_values
  read_ledgers: the live rows, retired entries, replacement chains, global ids and pack twin ownership
  run_set, gate_files_check, kernel_table_check, kernel_row_check
  a kernel copy given where kernel rows stand; the superuser test
  the deferred compare: each kernel row of the spec on the list by id and sha256, and each listed one in the spec
  the kernel user, looked up once
A finding `run` makes before the rows (SUPERSESSION-CHANGED) is printed and ends TAKE 2: no set is taken. Then, TAKE's
own, before any start: the CLOSED LIST of a check row's flags (below), read over the row's FILLED arguments (each
assembled value filled, as the runner hands them to the kernel), by place: the word, then flag and value pairs; a row
whose filled first word is `check` is a check row. `--pinned` names the fixture pin, or the matching laid profile for a pack check. Then it calls the runner's `judge` with the check rows alone and `expect_ran`
their ids, the Kern's two calls set: `after_pin` copies the very folder named by `--pinned`, where it is a folder
reached through no link holding only regular files and folders within the bounds (else the record carries the fault,
THE RECORD's, written into the record: an error only beside an answer); `after_verdict` takes the entry `answer.json`
of the row's own fresh state folder, opened with no link followed, a regular file of one link, at most 16 MiB. Each
call is handed the row's id, its tree and its work folder, and nothing a row names; TAKE opens no path a file's
content names and parses no file of a lay or of the kernel. The isolation lines (the run's folder and its mode, the
row's folder, the lay's environment, the pin compare, the removals) are `judge_rows`' own; TAKE holds none of them.
A row's exit is its expect's, held equal to the second run's by the runner's own equality: any row that differs is a
setup error naming the first that does, and no INDEX is written; an exit 0 with no answer, or an answer beside
another exit, is a setup error naming the row. INDEX.json is written last: no partial set is judged. TAKE prints the
kernel rows by first word, the check rows, and its seconds.

TAKE's PLAN MODE (`take --plan`, no --kernel, --head-tree, --laid-root or --out): it starts no kernel and lays nothing. It is TAKE's
own function `take` run to the end of TAKE's checks before any start, and so its row set and its order are TAKE's
run's by construction: the rows come from the runner's `groups` and `read_ledgers` (including migrated and pack-owned shards), the live set from `run_set`, the kernel rows by
`row_need`, the check rows by TAKE's `filled` (a filled first word `check`), the closed list by `check_flags`, and the
deferred compare as TAKE makes it: the list `check` it computes is the very list TAKE's run hands the runner's `judge`,
which runs and prints them in that order. It skips what needs the superuser or a kernel and nothing else:
check_kernel_copy, the superuser test and the kernel user's lookup. It needs no more than the step's runner user has:
read access to the gate's copy, the spec and the deferred list. It prints ONE line, the id of THE FIRST CHECK ROW, IN
THE ORDER TAKE RUNS THEM, WHOSE EXPECT A KERNEL THAT EXITS 0 AND WRITES NOTHING DOES NOT MEET, and ends 0; with no such
row, or on any setup error, one setup line and the seconds, and ends 2. Whether such a kernel meets a row is decided
FROM THE EXPECT's SHAPE by `silent_meets` (this file), never by the runner's comparing of a run's verdict with an
expect (spec_run.py `judge_rows`, the one equality `canon(exp) == canon(got)`), so the control that holds TAKE's line
to this print is not a control that agrees with itself. The runner's kernel row form (KERNEL_EXPECT, and the verdict
`kernel_run` builds: the exit, and each other key only where the expect names it) gives the shapes: such a kernel
MEETS an expect whose exit is the whole number 0 (not a bool, not 0.0) and whose every other key is one of: stdout or
stderr pinned to the empty stream ({sha256 of no bytes, length 0}, with text "" where text is named), no_write true,
state_count 0, state_globs with every count 0, state_files with every file null (the state folder is made empty for
each row). It FAILS every other: an exit other than 0, or one that is no whole number, a stream pinned to any bytes,
no_write false, a count above 0, a state file pinned to content, a key the kernel view does not take, an expect that
is no object.

THE CLOSED LIST of a check row's flags (the kernel's `check` word reads them at kernel/src/check.rs:1107-1181,
`flags`; an unknown flag stops at check.rs:1169-1171; at most once each, check.rs:1158-1160 and 1172-1174). Each flag
on the list names no rules, no claims table, no words and no kinds but `--pinned`, which names the one folder all of
them are read from (check.rs:1152, check.rs:782-822, check.rs:1339-1340), and which TAKE copies:
  --pinned                 {{tree}}/pinned, or {{laid}}/PROFILE on a kernel_oppack row of that profile
  --profile                a text; picks the line and must be the manifest's profile (check.rs:1156-1160, 1341-1343)
  --out                    the output place (check.rs:1154, 1570-1573)
  --snapshot               facts input only (check.rs:1150, 1534, 1637)
  --declaration            facts input only (check.rs:1151, 1535-1537)
  On the pack view, the extra file flags below supply only fixture inputs or reporting metadata;
  --premise-floor selects general or strict. None replaces the pinned rules, claims, kinds or footings.
  --side-file              facts input only, the bundle's sidecar (check.rs:320, 1625-1628)
  --access-file            facts input only, the bundle's pg_hba_conf (check.rs:321, 1625-1629)
  --postgresql-conf        facts input only (check.rs:322, 1630)
  --postgresql-auto-conf   facts input only (check.rs:323, 1631)
`--pinned`, `--profile` and `--out` stand at most once. Any other flag (among them `--footings`, which replaces a
pinned member with a file held to no sum, check.rs:1565-1569, and `--only` and `--closed-lists`, under which an exit 0
leaves no answer, check.rs:1467, 1494-1496) keeps its row out: a setup error naming the row.

JUDGE (as the runner user). TAKEN is read whole and held to its INDEX.json: its form, its counts against its records,
an exit 0 with an answer and a pinned copy, no file INDEX does not name. Each record with an answer is judged AGAINST
THE RULES IT RAN ON: the rules and the claims table are the two files its pinned MANIFEST.json names (`rules`,
`answer_table`), each a plain name of the copy reached through no link and held to the manifest's sum, built into
the judge's Profile by `Profile.of`, and the record's profile word is its row's `--profile` text alone (the kernel's
answer names no profile; the kernel holds that word equal to the manifest's). A line's word is read AS THE KERNEL
READS IT (holds_premise.answer_words, kernel True): exactly one fact of the line's answer kind and id, its word only
where its status is `known`; two such facts are a fault of the record. A word outside the line's own derived set is
refused (kernel-word-outside-the-set: "A word outside the set is a finding against the judge's derivation or
against the kernel, and no table, row or list entry mends it."). A fact of a built line's answer kind whose id is no
built line's is set aside and counted. JUDGE repeats none of the static step's refusals over a record's own table.
THE HEAD's PROFILE FOLDERS AND THE LIST are read from the checkout the static step reads (--repo); with --copy (the
superuser's copy of the head), a difference of the two trees' profile folder lists, or of the list's bytes, ends 2.

IDENTITY IS A LINE's, BY THE DIGEST OF ITS CHAIN: the sha256 of the canonical JSON of its answer_kind, answer_rule,
obligation_id and its chain as `line_chain` gathers it (each rule id with its rule object, by id): the rules alone.
THE KINDS ARE A SECOND TEST, OF THE RECORD, made once a record and a profile and not once a line, and ONE test: a
record's kinds are THE HEAD's KINDS EXACTLY, for the groups the record names and the tree's vocabulary files, where
(a) the kind ids of its own vocabulary (each file its MANIFEST's `vocabulary` names) are the head's kind ids for those
groups and files (HEAD.json's tree_vocabulary files and the named groups' KINDS.maker.json and KINDS.answers.json),
no fewer and no more, and each entry equals, as canonical JSON, the head's entry of that id: a kind the head holds and
the record lacks makes the record not the head's, as a kind the record holds and the head lacks does; (b) each such file's
file-level members (every member but `kinds`) equal the head's file of the same laid name: a tree_vocabulary file by
its last path part, its members as the file holds them; KINDS.maker.json and KINDS.answers.json as the lay makes
them from the groups the record's MANIFEST names (all the folder's groups where it names none): one group, that
group's file's members; several, schema and prefix of the first, the made name (the profile word, each byte outside
a-z and 0-9 an underscore, then _maker or _answers), lean `Laid`, the greatest max_id_length, and gap_constructs joined
by id at each id's first place, present where any group's file holds it; and (c) THE MAKERS' TABLE: each kind has the
same line, as canonical JSON, in the record's table (its MANIFEST's `table`; a record that names none holds no line)
and in the head's, the head's being the lines of kernel/src/trunk/BUILT-MAKERS.json whose kind a head kinds file whose
cut is true declares (HEAD.json's tree_vocabulary and group_vocabulary), as the lay cuts it; a kind with no line is
null on that side. A record short of one kind of the head's exercises no line; its words are still held to their sets. An equal digest on the head's kinds hands the judge's derivation equal bytes; it does not say the
kernel read nothing else. A record EXERCISES a built line of the head's profile P where its profile word is P (and its
copy's MANIFEST profile is that word: else a setup error naming the row), its kinds are the head's, its table holds a
built line of the same digest and a word was read for that line. THE UNIT OF THE COUNT AND OF THE LIST IS
(profile, id): exercised where EVERY built line of the id is. Each (profile, id) not exercised has one cause,
computed and PRINTED each round and pinned by nothing:
  no-row       "No kernel check row of this tree runs this profile."
  other-rules  "Check rows run this profile; none that wrote an answer ran this line's chain of rules, on kinds that are this tree's, as this tree holds them."
  no-word      "A check row ran this line's chain of rules as this tree holds it, and the kernel wrote no word for the line."
THE LIST (ci/spec/holds_premise_kernel/SHOWN-ON-NOTHING.json): "In this round's second run of the kernel check rows,
no word the kernel wrote was compared with the derived set of any line named here." It holds lines and no cause:
`{"profile": P, "id": I}` one a line, sorted by profile then id in byte order, none twice, in the one form `listing`
writes (any other bytes: a setup error). HELD EQUAL BOTH WAYS, each a refusal: shown-on-nothing-not-pinned (a
(profile, id) not exercised and not listed); pinned-nothing-shown (listed and exercised); pinned-names-no-built-line
(listed, no built line of the head). The list's refusals are judged only on a run with no setup error. JUDGE prints,
in the list's one form, each line to add and each to take out, so one red round mends the list; and, with
--base-list, the delta against the base's list (`+ P I`, `- P I`, or `none moved`), never a refusal. Per profile it
prints the count of distinct stamp.vocabulary_sha256 and of distinct stamp.rules_sha256 values its judged answers
carry, and how many of its exercised ids rest on a record whose rules list is WHOLLY the head's (every rule of the
head's folder, by id, each equal) and how many on the line's chain of rules alone (the kinds half is the kinds test
itself, which every exercised id has passed). Every text taken from a file is printed through holds_premise.shown. JUDGE prints its seconds.

WHAT IS NOT HELD (by reading; no row holds these):
 1. No row runs TAKE: it needs the superuser, which no plain user's rows job has. It is held by reading, by its two
    controls in the step each round (a deferred list short of one kernel row ends 2 with the row set's line, before
    any start; a superuser-owned copy of /usr/bin/true as --kernel ends 2 naming the first check row), and by the
    show branch that ran the step over the head's own files before the tool was laid.
 2. That TAKE's set-up lines are the runner's: by reading; a looser folder mode than the runner's is not red.
 3. No row runs the kernel on the head's folder as laid this round: the list says what no fixture copy equals.
 4. Identity is of the judge's chain, and a record's kinds and makers' lines are the head's; that anything else the
    kernel reads moves no word is not held (term T-K1, below, by name: entries 5 with its two leftovers, 10, 12, 13,
    14, 16's listing and 20).
 5. The second run's answer may differ from the first's where a row's expect does not pin it; the second is judged.
 6. The three profiles with no kernel check row (observed HTTP, observed PostgreSQL, declared MySQL), and the Python
    fixtures' answers, which hold few words: most such lines stand on the list.
 7. A change that deletes this file alone, and the pipefail class, are another unit's: the one that guards the gate's own files.
 8. The list is first the builder's plain-user run's; where the forge's run finds another, that round is red.
 9. Taking the copies in the kernel rows step's own run (one run of the check rows, not two) is not done: it puts new
    code on the exit path of the standing kernel rows verdict. It is for the day the job's minutes or a differing
    second run press, on two conditions: the exit is the runner's, and a call never raises.

TERM T-K1: what the kernel's `check` reads to write a built line's word beside the chain (kernel/src at main f6737acc,
whose kernel/src is byte for byte that of 6493f89b), each with one verdict: (i) held: inside the digest (entries 1
and 3), or held equal to the head's by the record's exact test of the kinds (entries 6, 7, 8, 10's vocabulary and
11), where three forms are left to the kernel's own refusal of the record: a record that names one vocabulary file
fewer than the head lays, a makers' table with a line or a member beyond the head's kinds, and a makers' table in
which a kind's line stands twice; (ii) can stop a load and cannot change a word; (iii) not held, by name.
  1 the line's answer_kind, obligation_id, answer_rule (claims.rs:1832-1837) .................. (i)
  2 every other member of the claims table (claims.rs:1936, check.rs:1700, 1708, 1712-1718) ... (ii)
  3 chain rules as whole objects (eval/run.rs:592-605, eval/each.rs:226-243) .................. (i)
  4 rules outside the chain, at eval (eval/admit.rs:289-291, eval/run.rs:779-783, 810) ......... (ii)
  5 rules outside the chain, at the facts stage (check.rs:1642, 1657; trunk::facts) ........... (iii), with its two
    leftovers: a lookup that looks into the gap kind itself; the count of ids against the lookup's cap
  6 the kinds files: every kind's lookups (eval/lookup.rs:988-1050, 1076-1092) ................ (i)
  7 the kinds files: every kind's empty and gap operands, gap_constructs (eval/lookup.rs:1194-1203, eval/run.rs:274-295) ... (i)
  8 the kinds files: every kind's other members, identity sorts, listing, a kind a lookup looks in (eval/lookup.rs:1186-1188, 1315-1319) ... (i)
  8b the manifest's served and each vocabulary entry's open mark (eval/mod.rs:91-93, 101-112) ... (ii)
  9 the words file, at eval (eval/mod.rs:87-99, 114) ......................................... (ii)
 10 the words file and served, at the facts stage (check.rs:1640-1644, 1655-1659) ............ (iii); the vocabulary there: (i)
 11 the makers' table (check.rs:1643, 1658) ................................................... (i)
 12 any table a lookup reads: the document's facts of the kind looked in (eval/lookup.rs:1079) ... (iii)
 13 the roster (check.rs:1627, 1828) .......................................................... (iii)
 14 pins, pinned tables, caps (check.rs:1634, 1422-1434) ...................................... (iii)
 15 interpreter_release (check.rs:95-98, 397) ................................................. (ii)
 16 declaration_rows (check.rs:1352-1367): (ii); declaration_listing on the Python line (check.rs:1265, 1273-1284) ... (iii)
 17 footings (check.rs:1708, claims.rs:2619-2626): (ii) for the word; `--footings` is off the closed list
 18 --record (check.rs:1413-1418, 1549-1556): input, off the closed list
 19 the snapshot, the declaration, the bundle files (check.rs:1534-1548): input
 20 the kernel binary: its makers, PYTHON_LINES, compiled vocab files, the lookup cap (eval/vocab.rs:13-16,
    eval/kinds.rs:93, eval/lookup.rs:76, 1289-1291) ........................................... (iii)
 21 environment, clock (eval/mod.rs:7; check.rs:766) .......................................... (ii)
 22 a gate, a fold: not reached by a chain the judge passes (eval/gate.rs:1-5; holds_premise.py rows_of) ... (ii)
"""

import argparse
import hashlib
import json
import os
import stat
import subprocess
import sys
import time
from pathlib import Path

if __name__ == "__main__" and sys.flags.isolated:
    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                             "holds_premise_kernel", *sys.argv[1:]])
import holds_premise as J

SCHEMA = "assure-core.gate.holds-premise-kernel/v1"
TAKEN_SCHEMA = "assure-core.gate.holds-premise-kernel.taken/v1"
INDEX_KEYS = {"schema", "kernel_rows", "by_word", "check_rows", "records"}
RECORD_KEYS = {"row", "exit", "profile", "pinned", "pinned_fault", "answer"}
ANSWER_KEYS = {"certificates", "facts", "readings", "stamp"}
CLOSED_FLAGS = ("--pinned", "--profile", "--out", "--snapshot", "--declaration", "--side-file", "--access-file",
                "--postgresql-conf", "--postgresql-auto-conf")
PACK_INPUT_FLAGS = ("--facts-file", "--sidecar", "--intake", "--repository", "--clients-file",
                    "--intent", "--record", "--looked", "--premise-floor")
ONCE = ("--pinned", "--profile", "--out")
PINNED_TEXT = "{{tree}}/pinned"
ANSWER_MAX = 16 * 1024 * 1024
PINNED_MAX_ENTRIES, PINNED_MAX_FILE, PINNED_MAX_TOTAL = 4096, 64 * 1024 * 1024, 512 * 1024 * 1024
CAUSES = {
    "no-row": "No kernel check row of this tree runs this profile.",
    "other-rules": "Check rows run this profile; none that wrote an answer ran this line's chain of rules, on kinds that are this tree's, as this tree holds them.",
    "no-word": "A check row ran this line's chain of rules as this tree holds it, and the kernel wrote no word for the line.",
}
LIST_SENTENCE = ("In this round's second run of the kernel check rows, no word the kernel wrote was compared with the "
                 "derived set of any line named here.")
OUTSIDE_SENTENCE = ("A word outside the set is a finding against the judge's derivation or against the kernel, and no "
                    "table, row or list entry mends it.")
P1_SENTENCE = ("every word the head's kernel wrote for a built line, in this round's second run of the kernel check "
               "rows, lies in the set the judge derives for that line from the rules it ran on; and every built line "
               "of the head was seen so on a chain of rules equal to its own, as the judge gathers a line's chain, by "
               "a record whose kinds are exactly the head's kinds, entry for entry, or stands by name on the list.")
P1_SECOND_HALF = P1_SENTENCE[P1_SENTENCE.index("and every built line"):]
EMPTY_SHA = hashlib.sha256(b"").hexdigest()
shown = J.shown


class Setup(Exception):
    def __init__(self, kind, text):
        super().__init__(text)
        self.kind = kind


def sha(b):
    return hashlib.sha256(b).hexdigest()


# -- the list's one form

def listing(entries):
    """The list's one form: one entry a line, sorted by profile then id in byte order, none twice."""
    es = sorted(set(entries), key=lambda e: (e[0].encode("utf-8"), e[1].encode("utf-8")))
    if not es:
        return "[]\n"
    return "[\n" + ",\n".join('{"profile": %s, "id": %s}' % (json.dumps(p), json.dumps(i)) for p, i in es) + "\n]\n"


def read_list(path, what):
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
    except OSError:
        raise Setup("list-form", "%s: not a list this tool reads (absent, or a link: it is opened with no link followed)" % what)
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            raise Setup("list-form", "%s: not a list this tool reads (no regular file)" % what)
        with os.fdopen(fd, "rb") as h:
            fd = None
            raw = h.read()
        doc = json.loads(raw.decode("utf-8"), object_pairs_hook=J.no_twice)
    except (OSError, ValueError):
        raise Setup("list-form", "%s: not a list this tool reads (not UTF-8 JSON with no key twice)" % what)
    finally:
        if fd is not None:
            os.close(fd)
    if not isinstance(doc, list) or not all(isinstance(e, dict) and set(e) == {"profile", "id"}
                                            and isinstance(e["profile"], str) and isinstance(e["id"], str) for e in doc):
        raise Setup("list-form", "%s: not a list of {profile, id} entries of texts" % what)
    entries = [(e["profile"], e["id"]) for e in doc]
    if len(set(entries)) != len(entries) or listing(entries).encode("utf-8") != raw:
        raise Setup("list-form", "%s: not in the list's one form (one entry a line, sorted by profile then id, none twice)" % what)
    return set(entries)


# -- the kinds a chain names, and the digest of a line

def kinds_of_files(docs, where):
    out = {}
    for name, doc in docs:
        ks = doc.get("kinds") if isinstance(doc, dict) else None
        if not isinstance(ks, list):
            raise J.Setup("%s: %s is not a kinds file whose kinds is a list" % (where, name))
        for k in ks:
            if not isinstance(k, dict) or not isinstance(k.get("id"), str):
                raise J.Setup("%s: %s holds a kind with no text id" % (where, name))
            if k["id"] in out and J.canon(out[k["id"]]) != J.canon(k):
                raise J.Setup("%s: the kind %s is declared twice, differing" % (where, shown(k["id"])))
            out[k["id"]] = k
    return out


def inside(top, parts):
    """The path of parts under top, each part reached through no link; the last a regular file."""
    cur = top
    for i, part in enumerate(parts):
        cur = os.path.join(cur, part)
        st = os.lstat(cur)
        if stat.S_ISLNK(st.st_mode) or (i < len(parts) - 1 and not stat.S_ISDIR(st.st_mode)) \
                or (i == len(parts) - 1 and not stat.S_ISREG(st.st_mode)):
            raise OSError("not reached through no link: %s" % "/".join(parts))
    return cur


def digests(pr):
    """{line index: (digest, (words, rows))} for each built line of the profile, by its chain of rules alone."""
    out = {}
    for i, line in enumerate(pr.lines):
        if not J.built(line):
            continue
        words, rows, chain = pr.line_chain(line)
        doc = {"answer_kind": line.get("answer_kind"), "answer_rule": line.get("answer_rule"),
               "obligation_id": line.get("obligation_id"), "chain": [[c, pr.by_id[c]] for c in chain]}
        out[i] = (sha(J.canon(doc).encode("utf-8")), (words, rows))
    return out


GROUP_KINDS = ("KINDS.maker.json", "KINDS.answers.json")
MADE_SUFFIX = {"KINDS.maker.json": "_maker", "KINDS.answers.json": "_answers"}


def first_by_id(items):
    kept, seen = [], set()
    for x in items:
        i = x.get("id") if isinstance(x, dict) else None
        if i not in seen:
            seen.add(i)
            kept.append(x)
    return kept


class Head:
    """The head's side of the record's second test, for one profile folder: its tree vocabulary files by laid name,
    its groups' kinds files, the cut flags, and the makers' table as the lay cuts it."""

    def __init__(self, repo, folder, name):
        self.name, self.folder = name, folder
        self.groups = {}
        for e in sorted(os.scandir(folder), key=lambda e: e.name):
            if not e.is_dir(follow_symlinks=False):
                continue
            for f in GROUP_KINDS:
                p = os.path.join(e.path, f)
                if os.path.isfile(p) and not os.path.islink(p):
                    self.groups.setdefault(e.name, {})[f] = J.load(p)
        self.tree, self.cut = {}, {}
        hp = os.path.join(folder, "HEAD.json")
        head = J.load(hp) if os.path.isfile(hp) and not os.path.islink(hp) else {}
        head = head if isinstance(head, dict) else {}
        for item in head.get("tree_vocabulary") or []:
            p = item.get("path") if isinstance(item, dict) else None
            if not J.tree_path(p):
                raise J.Setup("%s: HEAD.json names a tree_vocabulary path that is no tree path" % name)
            last = p.split("/")[-1]
            self.tree[last] = J.load(inside(repo, p.split("/")))
            self.cut[last] = item.get("cut") is True
        gv = head.get("group_vocabulary") if isinstance(head.get("group_vocabulary"), dict) else {}
        for f in GROUP_KINDS:
            self.cut[f] = isinstance(gv.get(f), dict) and gv[f].get("cut") is True
        docs = [(n, d) for n, d in self.tree.items()]
        docs += [("%s/%s" % (g, f), d) for g in sorted(self.groups) for f, d in sorted(self.groups[g].items())]
        self.kinds = kinds_of_files(docs, name)
        self.makers = None
        try:
            t = J.load(inside(repo, ["kernel", "src", "trunk", "BUILT-MAKERS.json"]))
            lines = t.get("lines") if isinstance(t, dict) else None
            if isinstance(lines, list):
                self.makers = {x["kind"]: x for x in lines if isinstance(x, dict) and isinstance(x.get("kind"), str)}
        except (OSError, ValueError):
            self.makers = None

    def laid(self, groups):
        """{laid name: the file-level members (all but kinds), and the ids each laid file declares} for these groups."""
        files = {}
        for last, d in self.tree.items():
            files[last] = d
        for f in GROUP_KINDS:
            ds = [self.groups[g][f] for g in groups if f in self.groups.get(g, {})]
            if not ds:
                continue
            if len(groups) == 1:
                files[f] = ds[0]
                continue
            d0 = ds[0]
            made = {"schema": d0.get("schema"), "name": "".join(c if "a" <= c <= "z" or "0" <= c <= "9" else "_"
                                                                 for c in self.name) + MADE_SUFFIX[f],
                    "prefix": d0.get("prefix"), "lean": "Laid", "max_id_length": max(d.get("max_id_length") for d in ds),
                    "kinds": first_by_id([k for d in ds for k in d.get("kinds") or []])}
            if any("gap_constructs" in d for d in ds):
                made["gap_constructs"] = first_by_id([x for d in ds for x in d.get("gap_constructs") or []])
            files[f] = made
        return files

    def test(self, man, rec_files, rec_kinds, rec_makers):
        """None where the record's kinds are the head's kinds exactly (X-2: the ids, no fewer and no more, each entry,
        each makers' line, the files' other members; for the groups it names and the tree's vocabulary files), else
        the first difference, as a text. ONE test, computed once a record and a profile."""
        groups = man.get("groups") if isinstance(man.get("groups"), list) else sorted(self.groups)
        for g in groups:
            if g not in self.groups:
                return "the record's group %s is no group of the head's folder" % shown(g)
        laid = self.laid(groups)
        for fname, doc in rec_files:
            h = laid.get(fname)
            if h is None:
                return "the record's kinds file %s is no laid file of the head" % shown(fname)
            mine = {k: v for k, v in doc.items() if k != "kinds"}
            theirs = {k: v for k, v in h.items() if k != "kinds"}
            if J.canon(mine) != J.canon(theirs):
                return "the file-level members of %s differ" % shown(fname)
        head_ids = {x["id"] for d in laid.values() for x in d.get("kinds") or []
                    if isinstance(x, dict) and isinstance(x.get("id"), str)}
        for k in sorted(set(rec_kinds) | head_ids):
            if k not in rec_kinds:
                return "the head's kind %s is not the record's" % shown(k)
            if k not in head_ids or J.canon(self.kinds[k]) != J.canon(rec_kinds[k]):
                return "the kind %s is not the head's" % shown(k)
        cut = set()
        for fname, d in laid.items():
            if self.cut.get(fname):
                cut |= {x["id"] for x in d.get("kinds") or [] if isinstance(x, dict) and isinstance(x.get("id"), str)}
        head_lines = {k: v for k, v in (self.makers or {}).items() if k in cut}
        mine = rec_makers if rec_makers is not None else {}
        for k in sorted(head_ids):
            if J.canon(mine.get(k)) != J.canon(head_lines.get(k)):
                return "the makers' line of the kind %s is not the head's" % shown(k)
        return None


# -- JUDGE

def whole(v):
    """A whole number of JSON: an int that is no bool."""
    return isinstance(v, int) and not isinstance(v, bool)


def read_index(taken):
    p = os.path.join(taken, "INDEX.json")
    try:
        idx = J.load(inside(taken, ["INDEX.json"]))
    except (OSError, ValueError):
        raise Setup("index-form", "INDEX.json: absent or not UTF-8 JSON with no key twice")
    ok = (isinstance(idx, dict) and set(idx) == INDEX_KEYS and idx["schema"] == TAKEN_SCHEMA
          and isinstance(idx["records"], list) and isinstance(idx["by_word"], dict)
          and all(whole(v) for v in idx["by_word"].values())
          and whole(idx["kernel_rows"]) and whole(idx["check_rows"]))
    if not ok:
        raise Setup("index-form", "INDEX.json: not of its form")
    if idx["check_rows"] != len(idx["records"]) or idx["by_word"].get("check", 0) != idx["check_rows"] \
            or sum(idx["by_word"].values()) != idx["kernel_rows"]:
        raise Setup("index-form", "INDEX.json: its counts are not its records'")
    for n, r in enumerate(idx["records"]):
        if not (isinstance(r, dict) and set(r) == RECORD_KEYS and isinstance(r["row"], str)
                and whole(r["exit"]) and isinstance(r["pinned"], bool) and isinstance(r["answer"], bool)
                and (r["pinned_fault"] is None or isinstance(r["pinned_fault"], str))):
            raise Setup("index-form", "INDEX.json: record %d is not of its form" % n)
        if not isinstance(r["profile"], str):
            raise Setup("index-form", "row %s: its record holds no profile word" % shown(r["row"]))
        if r["exit"] == 0 and not r["answer"]:
            raise Setup("index-form", "row %s: an exit 0 with no answer" % shown(r["row"]))
        if r["exit"] != 0 and r["answer"]:
            raise Setup("index-form", "row %s: an answer beside the exit %d" % (shown(r["row"]), r["exit"]))
        if r["answer"] and not r["pinned"]:
            raise Setup("index-form", "row %s: an answer beside a pinned copy that was not taken (%s): the record's fault"
                        % (shown(r["row"]), shown(r["pinned_fault"])))
    # no file INDEX does not name
    named = {"INDEX.json"}
    for n, r in enumerate(idx["records"]):
        d = "%04d" % n
        named.add(d)
        if r["answer"]:
            named.add(d + "/answer.json")
        if r["pinned"]:
            named.add(d + "/pinned")
    for top, dirs, files in os.walk(taken):
        rel = os.path.relpath(top, taken)
        rel = "" if rel == "." else rel + "/"
        if rel.endswith("/pinned/") and rel[:-1] in named:
            dirs[:] = []
            continue
        for x in sorted(dirs + files):
            if rel + x not in named:
                raise Setup("index-stray", "TAKEN holds %s, which INDEX.json does not name" % shown(rel + x))
        dirs[:] = [x for x in dirs if not os.path.islink(os.path.join(top, x))]
    return idx


def member(pinned, entry, what, row):
    if not (isinstance(entry, dict) and isinstance(entry.get("file"), str) and isinstance(entry.get("sha256"), str)):
        raise Setup("record-unread", "row %s: the manifest's %s is not {file, sha256}" % (shown(row), what))
    f = entry["file"]
    if "/" in f or f in ("", ".", ".."):
        raise Setup("record-names-outside", "row %s: the manifest's %s names %s, no plain name of the copy"
                    % (shown(row), what, shown(f)))
    try:
        p = inside(pinned, [f])
    except (OSError, ValueError):
        raise Setup("record-names-outside", "row %s: the manifest's %s names %s, no regular file of the copy reached "
                    "through no link" % (shown(row), what, shown(f)))
    raw = open(p, "rb").read()
    if sha(raw) != entry["sha256"]:
        raise Setup("record-unread", "row %s: the copy's %s is not the manifest's sum" % (shown(row), shown(f)))
    try:
        return json.loads(raw.decode("utf-8"), object_pairs_hook=J.no_twice)
    except ValueError:
        raise Setup("record-unread", "row %s: the copy's %s is not UTF-8 JSON with no key twice" % (shown(row), shown(f)))


def read_record(taken, n, rec):
    """(Profile, its digests, its facts, its stamp) of a record with an answer, by its own pinned copy."""
    row = rec["row"]
    pinned = os.path.join(taken, "%04d" % n, "pinned")
    try:
        man = J.load(inside(taken, ["%04d" % n, "pinned", "MANIFEST.json"]))
    except (OSError, ValueError):
        raise Setup("record-unread", "row %s: the copy's MANIFEST.json is absent or not JSON" % shown(row))
    if not isinstance(man, dict):
        raise Setup("record-unread", "row %s: the copy's MANIFEST.json is not an object" % shown(row))
    if man.get("profile") != rec["profile"]:
        raise Setup("record-profile-differs", "row %s: its record's profile word %s is not its copy's MANIFEST profile %s"
                    % (shown(row), shown(rec["profile"]), shown(man.get("profile"))))
    rules = member(pinned, man.get("rules"), "rules", row)
    table = member(pinned, man.get("answer_table"), "answer_table", row)
    voc = man.get("vocabulary") or []
    if not isinstance(voc, list):
        raise Setup("record-unread", "row %s: the manifest's vocabulary is not a list" % shown(row))
    files = [(v.get("file") if isinstance(v, dict) else "?", member(pinned, v, "vocabulary", row)) for v in voc]
    makers = None
    if man.get("table") is not None:
        t = member(pinned, man.get("table"), "table", row)
        lines = t.get("lines") if isinstance(t, dict) else None
        if not isinstance(lines, list) or not all(isinstance(x, dict) and isinstance(x.get("kind"), str) for x in lines):
            raise Setup("record-unread", "row %s: the copy's makers' table is not of its form (lines, each with a text kind)"
                        % shown(row))
        makers = {x["kind"]: x for x in lines}
    try:
        kinds = kinds_of_files(files, "row %s" % shown(row))
        if not all(isinstance(d, dict) for _, d in files):
            raise J.Setup("a vocabulary file is not an object")
        pr = J.Profile.of(rec["profile"], table, rules)
        dg = digests(pr)
    except (J.Setup, ValueError, KeyError, TypeError, AttributeError, IndexError, RecursionError) as x:
        raise Setup("record-unread", "row %s: its rules or table cannot be read (%s)" % (shown(row), shown(x)))
    try:
        ans = J.load(inside(taken, ["%04d" % n, "answer.json"]))
    except (OSError, ValueError):
        raise Setup("record-unread", "row %s: its answer is not UTF-8 JSON with no key twice" % shown(row))
    ok = isinstance(ans, dict) and ANSWER_KEYS <= set(ans) <= ANSWER_KEYS | {"declaration_sha256"} \
        and isinstance(ans["facts"], list) and all(isinstance(f, dict) and isinstance(f.get("id"), str)
                                                   and isinstance(f.get("kind"), str) for f in ans["facts"])
    if ok:
        ids = [f["id"] for f in ans["facts"]]
        ok = len(ids) == len(set(ids))
    if not ok:
        raise Setup("record-unread", "row %s: its answer is not of the kernel's form (certificates, facts, readings, "
                    "stamp; each fact an object with a text id and kind, no id twice)" % shown(row))
    return pr, dg, ans["facts"], ans["stamp"] if isinstance(ans["stamp"], dict) else {}, (man, files, kinds, makers)


def pair_path(*parts):
    """A report's path for a refusal: the JSON list of its parts, so a pair is kept a pair (no joined text)."""
    return json.dumps(list(parts))


def judge(a):
    t0 = time.monotonic()
    refused, setups, prints = [], [], []
    taken, repo = os.path.abspath(a.taken), os.path.abspath(a.repo)
    totals = {"built": 0, "exercised": 0, "on_nothing": 0, "words": 0, "outside": 0, "set_aside": 0}
    other = {"documents": 0, "words": 0, "outside": 0}
    causes, delta, add, remove, stamps, counts = {}, [], [], [], {}, []
    lines_of = {}   # profile -> the count of its built lines (an id may have several)

    def setup(x):
        setups.append((x.kind, str(x)))
    head = {}
    try:
        if not J.has_profiles(repo):
            raise Setup("no-profile-folder", J.NO_PROFILE_FOLDER)
        for t in J.profile_links(repo):
            setup(Setup("profile-link", t))
        folders = J.profile_folders(repo)
        if a.copy:
            mine = [n for n, _ in folders]
            theirs = [n for n, _ in J.profile_folders(os.path.abspath(a.copy))]
            if mine != theirs:
                raise Setup("copy-differs", "the profile folders of the checkout (%s) are not those of the head's copy (%s)"
                            % (shown(", ".join(mine)), shown(", ".join(theirs))))
            lp = os.path.relpath(os.path.abspath(a.list), repo)
            other_list = os.path.join(os.path.abspath(a.copy), lp)
            if not os.path.isfile(other_list) or os.path.islink(other_list) or os.path.islink(a.list) \
                    or open(other_list, "rb").read() != open(a.list, "rb").read():
                raise Setup("copy-differs", "the list of the checkout is not the head copy's")
        for name, folder in folders:
            try:
                pr = J.Profile(name, folder)
                head[name] = (pr, digests(pr), Head(repo, folder, name))
            except (J.Setup, ValueError, OSError, KeyError, TypeError, AttributeError, IndexError, RecursionError) as x:
                raise Setup("head-unread", "profile %s: %s" % (shown(name), shown(x)))
        listed = read_list(a.list, "the list")
        base = read_list(a.base_list, "the base's list") if a.base_list else None
    except Setup as x:
        setup(x)
        listed, base = set(), None
    idx = None
    try:
        idx = read_index(taken)
    except Setup as x:
        setup(x)
    # each record against its own rules
    seen_profiles = set()
    word_digests, line_digests, whole_digests = {}, {}, {}   # profile -> digests: a word read / any built line / a word read on a record wholly the head's
    for n, rec in enumerate(idx["records"] if idx else []):
        seen_profiles.add(rec["profile"])
        if not rec["answer"]:
            continue
        try:
            pr, dg, facts, stamp, (man, files, kinds, makers) = read_record(taken, n, rec)
            lines = pr.lines
            derived = {i: v[1] for i, v in dg.items()}
            got = list(J.answer_words(lines, derived, facts, kernel=True))
        except J.TwoFacts as x:
            setup(Setup("record-two-facts", "row %s: two facts of the line %s: a fault of the record"
                        % (shown(rec["row"]), shown(x))))
            continue
        except Setup as x:
            setup(x)
            continue
        st = stamps.setdefault(rec["profile"], (set(), set()))
        st[0].add(J.canon(stamp.get("vocabulary_sha256")))
        st[1].add(J.canon(stamp.get("rules_sha256")))
        hp = head.get(rec["profile"])
        # the second test, once a record and a profile: its kinds (and its makers' lines) are the head's
        try:
            differs = hp[2].test(man, files, kinds, makers) if hp else "no profile folder of the head"
        except (ValueError, KeyError, TypeError, AttributeError) as x:
            setup(Setup("record-unread", "row %s: its kinds cannot be held to the head's (%s)" % (shown(rec["row"]), shown(x))))
            continue
        whole_rec = False
        if hp and differs is None:
            hpr = hp[0]
            whole_rec = J.canon(pr.by_id) == J.canon(hpr.by_id)
        head_dg = {d for d, _ in hp[1].values()} if (hp and differs is None) else set()
        mine = line_digests.setdefault(rec["profile"], set())
        mine |= {d for d, _ in dg.values()} if differs is None else set()
        shown_dg = word_digests.setdefault(rec["profile"], set())
        whole_dg = whole_digests.setdefault(rec["profile"], set())
        read_keys = set()
        for i, line, w, inset in got:
            key = (line["answer_kind"], line["obligation_id"])
            first = key not in read_keys
            read_keys.add(key)
            if differs is None:
                shown_dg.add(dg[i][0])
                if whole_rec:
                    whole_dg.add(dg[i][0])
            on_head = dg[i][0] in head_dg
            if first:
                totals["words"] += 1
                if not on_head:
                    other["words"] += 1
            if not inset:
                if first:
                    totals["outside"] += 1
                    other["outside"] += 0 if on_head else 1
                refused.append({"rule": "kernel-word-outside-the-set", "row": rec["row"], "profile": rec["profile"],
                                "id": line["obligation_id"], "word": w,
                                "path": pair_path(rec["row"], rec["profile"], line["obligation_id"], w)})
        if not any(d in head_dg for d, _ in dg.values()):
            other["documents"] += 1
        kinds_ids = {(l["answer_kind"], l["obligation_id"]) for i, l in enumerate(lines) if i in dg}
        answer_kinds = {k for k, _ in kinds_ids}
        for f in facts:
            v = f.get("values") if isinstance(f.get("values"), dict) else {}
            if f["kind"] in answer_kinds and isinstance(v.get("obligation"), str) \
                    and (f["kind"], v["obligation"]) not in kinds_ids:
                totals["set_aside"] += 1
    # the head's built lines, by (profile, id): the pair is kept a pair
    built = {}
    for name in sorted(head):
        pr, dg, _h = head[name]
        ids = {}
        for i, (d, _) in dg.items():
            ids.setdefault(pr.lines[i]["obligation_id"], []).append(d)
        lines_of[name] = len(dg)
        x = whole_n = 0
        mine = {}
        for oid in sorted(ids, key=lambda s: str(s).encode("utf-8")):
            ds = ids[oid]
            built[(name, oid)] = True
            if all(d in word_digests.get(name, set()) for d in ds):
                x += 1
                if all(d in whole_digests.get(name, set()) for d in ds):
                    whole_n += 1
                continue
            if name not in seen_profiles:
                c = "no-row"
            elif not all(d in line_digests.get(name, set()) for d in ds):
                c = "other-rules"
            else:
                c = "no-word"
            causes[(name, oid)] = c
            mine[c] = mine.get(c, 0) + 1
        b = len(ids)
        totals["built"] += b
        totals["exercised"] += x
        totals["on_nothing"] += b - x
        counts.append({"profile": name, "built": b, "built_lines": len(dg), "exercised": x, "on_nothing": b - x,
                       "whole": whole_n, "part": x - whole_n, "no_row": mine.get("no-row", 0),
                       "other_rules": mine.get("other-rules", 0), "no_word": mine.get("no-word", 0)})
    unshown = set(causes)
    if not setups:   # the list is held both ways on a whole run alone
        for p, i in sorted(unshown - listed):
            refused.append({"rule": "shown-on-nothing-not-pinned", "profile": p, "id": i, "path": pair_path(p, i)})
        for p, i in sorted(listed):
            if (p, i) not in built:
                refused.append({"rule": "pinned-names-no-built-line", "profile": p, "id": i, "path": pair_path(p, i)})
            elif (p, i) not in unshown:
                refused.append({"rule": "pinned-nothing-shown", "profile": p, "id": i, "path": pair_path(p, i)})
        add = sorted(unshown - listed)
        remove = sorted(listed - unshown)
    if base is not None:
        delta = ["+ %s %s" % e for e in sorted(listed - base)] + ["- %s %s" % e for e in sorted(base - listed)]
        delta = delta or ["none moved"]
    # the report first: a report that cannot be written is a setup error the totals line counts
    if a.out:
        def report():
            return {"schema": SCHEMA, "refused": refused, "count": len(refused), "setup": [s for _, s in setups],
                    "setup_kinds": sorted({k for k, _ in setups}), "totals": totals,
                    "causes": [{"profile": p, "id": i, "cause": c} for (p, i), c in sorted(causes.items())],
                    "delta": delta, "profiles": counts, "add": [{"profile": p, "id": i} for p, i in add],
                    "remove": [{"profile": p, "id": i} for p, i in remove],
                    "stamps": {p: {"vocabulary_sha256": len(v[0]), "rules_sha256": len(v[1])} for p, v in stamps.items()},
                    "other_rules": other}
        try:
            with open(a.out, "w", encoding="utf-8") as h:
                h.write(json.dumps(report(), indent=1, sort_keys=True) + "\n")
        except OSError:
            setup(Setup("report-unwritable", "the report cannot be written (%s)" % shown(os.path.basename(a.out))))
    # the prints
    say = prints.append
    for d in delta:
        say("holds_premise kernel list: %s" % shown(d))
    for r in refused:
        if r["rule"] == "kernel-word-outside-the-set":
            say("holds_premise kernel refused %s: row %s, %s, the word %s. %s" % (r["rule"], shown(r["row"]),
                shown(pair_path(r["profile"], r["id"])), shown(r["word"]), OUTSIDE_SENTENCE))
        else:
            say("holds_premise kernel refused %s: %s" % (r["rule"], shown(r["path"])))
    for k, s in setups:
        say("holds_premise kernel setup: %s" % shown(s))
    for c in counts:
        say("holds_premise kernel %s: %d built ids (%d built lines), %d exercised, %d on nothing (no-row %d, other-rules %d, no-word %d)"
            % (shown(c["profile"]), c["built"], c["built_lines"], c["exercised"], c["on_nothing"], c["no_row"],
               c["other_rules"], c["no_word"]))
        say("holds_premise kernel %s: of %d exercised ids, %d on a record whose rules list is wholly the head's, "
            "%d on the line's chain of rules alone" % (shown(c["profile"]), c["exercised"], c["whole"], c["part"]))
    for (p, i) in sorted(causes):
        c = causes[(p, i)]
        say("holds_premise kernel cause %s %s: %s %s" % (shown(p), shown(i), c, CAUSES[c]))
    for c in counts:
        if c["built"] and not c["exercised"]:
            say("holds_premise kernel shown on nothing: %s" % shown(c["profile"]))
    for p in sorted(stamps):
        say("holds_premise kernel stamps %s: %d distinct vocabulary_sha256, %d distinct rules_sha256"
            % (shown(p), len(stamps[p][0]), len(stamps[p][1])))
    if add or remove:
        say("holds_premise kernel list to add (%d), in the list's one form:" % len(add))
        for line in listing(add).splitlines()[1:-1] if add else []:
            say("holds_premise kernel   " + shown(line.rstrip(",")))
        say("holds_premise kernel list to take out (%d):" % len(remove))
        for p, i in remove:
            say("holds_premise kernel   " + shown('{"profile": %s, "id": %s}' % (json.dumps(p), json.dumps(i))))
    say("holds_premise kernel other rules: %d documents, %d words, %d outside" % (other["documents"], other["words"], other["outside"]))
    if idx:
        say("holds_premise kernel rows: %d kernel rows, %d check rows, %d answers, %d stopped, %d words set aside"
            % (idx["kernel_rows"], idx["check_rows"], sum(1 for r in idx["records"] if r["answer"]),
               sum(1 for r in idx["records"] if not r["answer"]), totals["set_aside"]))
    say("holds_premise kernel: %d profiles, %d built ids, %d built lines, %d exercised, %d on nothing, %d refused, %d setup errors"
        % (len(counts), totals["built"], sum(lines_of.values()), totals["exercised"], totals["on_nothing"], len(refused),
           len(setups)))
    say("holds_premise kernel judge: %.1f seconds" % (time.monotonic() - t0))
    for line in prints:
        print(line)
    return 2 if setups else (1 if refused else 0)


# -- TAKE

def filled(r, vals, subst):
    """A row's arguments with its assembled values filled, as the runner hands them to the kernel."""
    args = r.get("args") or []
    if not isinstance(args, list) or not all(isinstance(x, str) for x in args):
        raise SystemExit_("row %s: its args is not a list of texts" % shown(r["id"]))
    return [subst(x, vals) for x in args]


def check_flags(r, args):
    """The closed list over one check row's FILLED arguments, read by place as the runner reads them (the word, then
    flag and value pairs). Pack rows must pin their own profile's laid folder."""
    if len(args) % 2 != 1:
        raise SystemExit_("row %s: its arguments are not a word and flag and value pairs" % shown(r["id"]))
    flags = [args[i] for i in range(1, len(args), 2)]
    pack = r.get("tool") == "kernel_oppack"
    allowed = CLOSED_FLAGS + PACK_INPUT_FLAGS if pack else CLOSED_FLAGS
    off = [f for f in flags if f not in allowed]
    if off:
        raise SystemExit_("row %s: passes %s, a flag off the closed list" % (shown(r["id"]), shown(off[0])))
    for f in ONCE:
        if flags.count(f) > 1:
            raise SystemExit_("row %s: passes %s more than once" % (shown(r["id"]), f))
    if "--profile" not in flags:
        raise SystemExit_("row %s: passes no --profile" % shown(r["id"]))
    profile = args[2 + 2 * flags.index("--profile")]
    pinned = "{{laid}}/" + profile if pack else PINNED_TEXT
    vals = [args[i + 1] for i in range(1, len(args), 2) if args[i] == "--pinned"]
    if vals != [pinned]:
        raise SystemExit_("row %s: its --pinned is not the text %s" % (shown(r["id"]), pinned))
    if pack and "--premise-floor" in flags:
        if args[2 + 2 * flags.index("--premise-floor")] not in ("general", "strict"):
            raise SystemExit_("row %s: unknown pack premise floor" % shown(r["id"]))
    return profile


class SystemExit_(Exception):
    pass


def silent_meets(exp):
    """Whether a kernel that exits 0 and writes nothing (no byte on stdout or stderr, no file) meets a check row's
    expect (its values filled), decided FROM THE EXPECT's SHAPE alone: what it pins, read against the runner's kernel
    row form (KERNEL_EXPECT; `kernel_run` names each key but the exit only where the expect does). It never runs or
    compares a verdict: the runner's comparing of a run with an expect is `judge_rows`' equality, not this."""
    if not isinstance(exp, dict):
        return False
    if type(exp.get("exit")) is not int or exp["exit"] != 0:
        return False
    for k, v in exp.items():
        if k == "exit":
            continue
        if k in ("stdout", "stderr"):
            if not (isinstance(v, dict) and set(v) in ({"sha256", "length"}, {"sha256", "length", "text"})
                    and v["sha256"] == EMPTY_SHA and type(v["length"]) is int and v["length"] == 0
                    and ("text" not in v or v["text"] == "")):
                return False
        elif k == "no_write":
            if v is not True:
                return False
        elif k == "state_count":
            if type(v) is not int or v != 0:
                return False
        elif k == "state_globs":
            if not (isinstance(v, dict) and all(type(n) is int and n == 0 for n in v.values())):
                return False
        elif k == "state_files":
            if not (isinstance(v, dict) and all(x is None for x in v.values())):
                return False
        else:
            return False
    return True


def copy_pinned(src, dst):
    """Copy the folder src (reached through no link) to dst; None, or the fault, the record's."""
    try:
        st = os.lstat(src)
    except FileNotFoundError:
        return "absent"
    if stat.S_ISLNK(st.st_mode):
        return "a link"
    if not stat.S_ISDIR(st.st_mode):
        return "no folder"
    plan, total = [], 0
    for top, dirs, files in os.walk(src):
        for x in dirs + files:
            p = os.path.join(top, x)
            s = os.lstat(p)
            if stat.S_ISLNK(s.st_mode) or not (stat.S_ISDIR(s.st_mode) or stat.S_ISREG(s.st_mode)):
                return "holds a link or an entry that is no file or folder"
            if stat.S_ISREG(s.st_mode):
                total += s.st_size
                if s.st_size > PINNED_MAX_FILE:
                    return "past the bounds"
            plan.append((os.path.relpath(p, src), stat.S_ISDIR(s.st_mode)))
        if len(plan) > PINNED_MAX_ENTRIES or total > PINNED_MAX_TOTAL:
            return "past the bounds"
    os.makedirs(dst, mode=0o755)
    for rel, is_dir in sorted(plan):
        to = os.path.join(dst, rel)
        if is_dir:
            os.makedirs(to, mode=0o755, exist_ok=True)
            continue
        fd = os.open(os.path.join(src, rel), os.O_RDONLY | os.O_NOFOLLOW)
        try:
            if not stat.S_ISREG(os.fstat(fd).st_mode):
                raise OSError("%s: no regular file" % rel)
            data = b""
            while True:
                chunk = os.read(fd, 1 << 20)
                if not chunk:
                    break
                data += chunk
        finally:
            os.close(fd)
        with open(to, "xb") as h:
            h.write(data)
        os.chmod(to, 0o644)
    return None


def take_answer(state, dst):
    """The entry answer.json of the row's state folder: no link followed, a regular file of one link, at most 16 MiB;
    True where one was taken."""
    p = os.path.join(state, "answer.json")
    if not os.path.lexists(p):
        return False
    fd = os.open(p, os.O_RDONLY | os.O_NOFOLLOW)
    try:
        st = os.fstat(fd)
        if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1 or st.st_size > ANSWER_MAX:
            raise OSError("the answer is no regular file of one link at most 16 MiB")
        data = os.read(fd, ANSWER_MAX + 1)
        if len(data) > ANSWER_MAX:
            raise OSError("the answer is past 16 MiB")
    finally:
        os.close(fd)
    with open(dst, "xb") as h:
        h.write(data)
    os.chmod(dst, 0o644)
    return True


def take(a):
    t0 = time.monotonic()
    import spec_run as R
    gate, spec, out = Path(a.gate).resolve(), Path(a.spec), Path(a.out) if a.out is not None else None
    plan = bool(a.plan)
    kernel = os.path.abspath(a.kernel) if not plan else None
    head = Path(a.head_tree).resolve() if not plan else None
    say = print
    try:
        if not plan:   # the plan mode starts no kernel: no copy of one to test
            R.check_kernel_copy(kernel)                                   # main
        R.refuse_links(spec)                                              # run: the link refusal
        tdoc = R.load_json(gate / "ci/spec/TOOLS.json")                   # run: the table and values
        tools, other = tdoc.get("tools") or {}, set(tdoc.get("other_row_kinds") or {})
        groups = R.groups(spec, other)
        vals = R.load_values(spec)
        R.scan_values(spec, vals)
        live, entries, _, _, _ = R.read_ledgers(spec, groups)
        laid = R.checked_laid_root(a.laid_root) if a.laid_root is not None else None
        kern = R.Kern(kernel, head, laid) if not plan else None
        judged, again, _report = R.run_set(live, entries, Path(a.root), None, None)
        if again:   # run's own finding before the rows: carried, and TAKE takes no set
            for _g, e, why in again:
                say("holds_premise kernel take: SUPERSESSION-CHANGED %s: %s; the row runs again" % (shown(e["row"]["id"]), shown(why)))
            raise R.SetupError("run's findings before the rows stand (SUPERSESSION-CHANGED): the set is not taken")
        R.gate_files_check(tools, judged, gate)                           # run: the gate's files
        R.kernel_table_check(tdoc, tools, judged, vals)
        kernel_rows = [(g, r) for g, r in judged if R.row_need(r, tools) == "kernel"]
        for g, r in kernel_rows:
            R.kernel_row_check(r, tools[r["tool"]], vals, True, g, None if plan else laid is not None)
        if not plan and kernel_rows and kern.kernel is None:
            raise R.SetupError("--needs kernel: the spec has kernel rows, and this run has no --kernel")
        if not plan and os.geteuid() != 0:                                # run: the superuser test (not the plan's)
            raise R.SetupError("take runs as the superuser (in the kernel rows job), as the kernel rows step does")
        want = R.load_json(Path(a.deferred))                              # run: the deferred compare
        if not isinstance(want, dict) or want.get("schema") != "assure-core.spec.deferred/v1" \
                or not isinstance(want.get("rows"), list):
            raise R.SetupError(f"{a.deferred}: not a deferred list")
        want_rows = {x.get("id"): x.get("sha256") for x in want["rows"]
                     if isinstance(x, dict) and x.get("needs", "lean") == "kernel"}
        have = {r["id"]: R.row_sha(r) for _g, r in kernel_rows}
        guard = [f"KERNEL-ROW-NOT-RUN {i}" for i in sorted(set(have) - set(want_rows))]
        guard += [f"DEFERRED-NOT-IN-SPEC {i}" for i in sorted(want_rows) if have.get(i) != want_rows[i]]
        if guard:
            raise R.SetupError("the row set: the spec's kernel rows are not the deferred list (%d: %s)"
                               % (len(guard), "; ".join(guard)))
        if kernel_rows and not plan:                                      # run: the kernel user
            kern.user = tools[kernel_rows[0][1]["tool"]]["run_as"]
            kern.uid, kern.gid = R.kernel_user(kern.user, f"tool {kernel_rows[0][1]['tool']}")
        full = {r["id"]: filled(r, vals, R.subst) for _g, r in kernel_rows}
        check = [(g, r) for g, r in kernel_rows if (full[r["id"]] or [None])[0] == "check"]
        by_word = {}
        for _g, r in kernel_rows:
            w = (full[r["id"]] or [None])[0]
            by_word[str(w)] = by_word.get(str(w), 0) + 1
        profiles = {r["id"]: check_flags(r, full[r["id"]]) for _g, r in check}   # TAKE's own: the closed list
        if plan:   # the list `check`, in the order the runner's judge runs it below: the first a silent kernel fails
            first = next((r["id"] for _g, r in check if not silent_meets(R.subst_obj(r.get("expect"), vals))), None)
            if first is None:
                raise R.SetupError("the plan: no check row's expect is one a kernel that exits 0 and writes nothing fails")
            say(shown(first))
            return 0
        if out.exists() or out.is_symlink():
            raise R.SetupError(f"--out {out}: it stands already; TAKE writes a fresh folder")
        out.mkdir(parents=True, mode=0o755)
        order = {r["id"]: n for n, (_g, r) in enumerate(check)}
        pack_rows = {r["id"]: r for _g, r in check if r["tool"] == "kernel_oppack"}
        faults, answers = {}, {}

        def after_pin(rid, tree, work):
            source = tree / "pinned"
            if rid in pack_rows:
                source = laid / profiles[rid]
                R.laid_form_ok(pack_rows[rid], kern, [source])
            faults[rid] = copy_pinned(str(source), str(out / ("%04d" % order[rid]) / "pinned"))
            (out / ("%04d" % order[rid])).mkdir(mode=0o755, exist_ok=True)

        def after_verdict(rid, tree, work):
            answers[rid] = take_answer(str(work / "state"), str(out / ("%04d" % order[rid]) / "answer.json"))
        kern.after_pin, kern.after_verdict = after_pin, after_verdict
        lines = []
        rc = R.judge(gate, check, [], vals, tools, [], lambda *x: lines.append(" ".join(str(y) for y in x)),
                     lean=None, expect_ran={r["id"] for _g, r in check}, need="kernel", kern=kern)
        for line in lines:
            say("holds_premise kernel take: " + shown(line))
        if rc != 0:
            first = next((l.split()[1] for l in lines if l.startswith("ROW-DIFFERS ")), None)
            raise R.SetupError("the second run of the check rows is not each row's expect (the first that differs: %s)"
                               % shown(first if first else check[0][1]["id"] if check else "none"))
        records = []
        for _g, r in check:
            rid = r["id"]
            ex = r["expect"].get("exit") if isinstance(r.get("expect"), dict) else None
            if not isinstance(ex, int):
                raise R.SetupError(f"row {rid}: its expect pins no exit")
            if ex == 0 and not answers.get(rid):
                raise R.SetupError(f"row {rid}: an exit 0 with no answer")
            if ex != 0 and answers.get(rid):
                raise R.SetupError(f"row {rid}: an answer beside the exit {ex}")
            records.append({"row": rid, "exit": ex, "profile": profiles[rid], "pinned": faults.get(rid) is None,
                            "pinned_fault": faults.get(rid), "answer": bool(answers.get(rid))})
        idx = {"schema": TAKEN_SCHEMA, "kernel_rows": len(kernel_rows), "by_word": by_word,
               "check_rows": len(check), "records": records}
        (out / "INDEX.json").write_text(json.dumps(idx, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    except (R.SetupError, SystemExit_, OSError, ValueError, KeyError, TypeError, IndexError, AttributeError,
            RecursionError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as e:
        print("holds_premise kernel take: setup: %s" % shown(e if not isinstance(e, KeyError) else "a missing key %s" % e))
        print("holds_premise kernel take: %.1f seconds" % (time.monotonic() - t0))
        return 2
    say("holds_premise kernel take: kernel rows by first word: " + ", ".join(
        "%s %d" % (shown(w), c) for w, c in sorted(by_word.items())))
    say("holds_premise kernel take: %d kernel rows, %d check rows, %d answers, %d pinned faults"
        % (len(kernel_rows), len(check), sum(1 for r in records if r["answer"]),
           sum(1 for r in records if r["pinned_fault"])))
    say("holds_premise kernel take: %.1f seconds" % (time.monotonic() - t0))
    return 0


def main(argv):
    ap = argparse.ArgumentParser(prog="holds_premise_kernel.py")
    sub = ap.add_subparsers(dest="cmd", required=True)
    t = sub.add_parser("take")
    for f in ("--gate", "--spec", "--root", "--deferred"):
        t.add_argument(f, required=True)
    for f in ("--kernel", "--head-tree", "--out"):
        t.add_argument(f)
    t.add_argument("--laid-root", help="the same laid profiles handed to the kernel row gate")
    t.add_argument("--plan", action="store_true")
    j = sub.add_parser("judge")
    j.add_argument("--taken", required=True)
    j.add_argument("--repo", required=True)
    j.add_argument("--list", required=True)
    j.add_argument("--base-list")
    j.add_argument("--copy")
    j.add_argument("--out")
    a = ap.parse_args(argv)
    if a.cmd == "take":
        given = [f for f in ("kernel", "head_tree", "out") if getattr(a, f) is not None]
        if a.plan and (given or a.laid_root is not None):
            ap.error("take --plan starts no kernel and writes nothing: no --kernel, --head-tree, --laid-root or --out")
        if not a.plan and len(given) != 3:
            ap.error("take needs --kernel, --head-tree and --out (or --plan)")
        return take(a)
    try:
        return judge(a)
    except (KeyError, TypeError, AttributeError, IndexError, RecursionError, OSError, ValueError) as x:
        print("holds_premise kernel: setup: a file of a form this tool does not read (%s)" % type(x).__name__)
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
