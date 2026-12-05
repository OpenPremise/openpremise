#!/usr/bin/env python3
"""A premise's footing made by a run on a host or by a read of its source: the records' closed form, their check, and
one print.

    python3 -I -B ci/tools/premise_footings.py check --repo TREE [--report REPORT.json]
    python3 -I -B ci/tools/premise_footings.py print --repo TREE --ids IDS.json --out PRINT.json [--statements]
                                                 [--tree-report TREE-CHECK.json]

THE RECORD is premises/footings/ID.json, ID a premise's id (64 lower-case hex), a regular file with no execute bit
(git mode 100644): one JSON object, ASCII, keys sorted, one space of indent, one line feed at its end (the bytes are
exactly json.dumps(obj, sort_keys=True, indent=1) + "\\n"), no key twice at any depth, of exactly
  schema          "assure-core.premise-footing/v1"
  premise         ID, equal to the file's name, and the id of a row of premises/PREMISES.json
  kind            "run" or "read" (a record of a model is not taken by this tool)
  releases        a list, not empty, of at most 256 items, sorted by the release text, no release twice; each an
                  object of exactly
                  release (digits and full stops, beginning and ending with a digit, no two full stops together),
                  built_from (exactly name, a plain file name, and sha256, 64 lower-case hex), expected and
                  as_expected (whole numbers, expected above 0, and the two equal: a run with a line not as expected
                  foots nothing)
  case, result    each an object of exactly path and sha256: premises/footings/ID/CASE.txt, .../RESULT.txt
  second_read     "another-model-or-a-person" or "any-second-sitting"
  not_established a list, not empty, of objects of exactly what and work, each one line of printable ASCII
A RECORD OF A READ is of the same file, form and schema, with kind "read" and exactly schema, premise, kind,
releases, read, second, second_read and not_established: releases is a list as a run's (not empty, at most 256
items, sorted, no release twice), and each release is an object of exactly release and
built_from (as for a run: built_from is the public archive whose source was read, or the public record that was read),
clauses and agreed (whole numbers,
clauses above 0, and the two equal: a read in which the second hand did not agree on a clause foots nothing and is
refused, record-not-agreed); read and second are each an object of exactly path and sha256:
premises/footings/ID/READ.txt (the first hand's read) and premises/footings/ID/SECOND.txt (the second hand's own read
of the same archive or record, made alone: the members and lines, or the places, it found). The keys are exact for the
kind: a run's key (case,
result; expected or as_expected in a release) in a read's record is refused, and a read's key (read, second; clauses
or agreed) in a run's record.
A RECORD OF EITHER KIND may carry one more key, under, or be without it. Where present, under is a list, not empty,
sorted by subject (by code points), no subject twice; each an object of exactly
  subject         a text of a-z, 0-9, full stop, underscore and hyphen, beginning with a letter or a digit, of 1 to 64
                  characters
  texts           a list, not empty, sorted (by code points), no text twice; each text a release text (by the rule
                  for a release above) or a sum (exactly 64 characters of 0-9 and a-f), and all the texts of one
                  subject of one form (a text of 64 digits is of both forms and stands with either)
An under off this form is refused under one rule, record-under: one fault line for each place where a sentence is
broken, its why naming the sentence and the place (under[J] where an item is at fault, and texts[K] where one text
is); the order of
the subjects is judged only where every item is of its keys and every subject of its form, and the order of a
subject's texts only where each of them is of one of the two forms. The key rule takes the kind's keys with or without
under (and a two-hand run's with or without the three keys of a carry, below) and refuses any other key. The tool
reads nothing else for under: it opens no file for it, parses no case and
no read for it, and compares none of its texts with a release of the record.
The texts a record lists under under are held of its run releases, the releases its key releases lists, every release
under every text. A carried release (below) stands under the texts of the run it is carried from and adds no pair of
its own: an item of carried has no key for a text, and the print's under is the record's under alone. The tool tests
none of this.
A RECORD OF EITHER KIND may carry the key grade, whose one value is "genesis". A grade of any other value is refused,
record-grade, one line, and the rest of that record is held against its kind's form above with grade exempt as under
is. A record that carries grade "genesis" is A GENESIS RECORD, a footing of one hand, and its keys are exact for its
kind (with or without under, as above):
  run             schema, premise, kind, grade, releases, case, result and not_established; each release as a
                  run's above (expected and as_expected equal, above 0)
  read            schema, premise, kind, grade, releases, read and not_established; each release exactly release,
                  built_from and clauses (a whole number above 0)
and a genesis record whose kind is neither run nor read is held as a genesis run. A second hand's key in a genesis
record (second or second_read in the record, agreed in a release) is refused by the rule of that key's place, as any
other key off the form: record-keys in the record, record-releases in a release. A record of two hands is no genesis
record; a record without grade is held as above, and one hand without the grade stays refused. A genesis record's
FIRST not_established item has as its what exactly "A read of it by a second hand, at each release the record
lists." (kind read) or "A second reading of its case, at each release the record lists." (kind run), else it is
refused, record-genesis-debt: the debt is judged only where not_established is a list, not empty, whose first item is
exactly what and work, and where it is not, the rule for not_established above speaks alone.
A RECORD OF THE IN-TREE FORM is a record that carries the key pinned: a footing of a premise about a file of this
tree, which has no release. It carries no key releases, and its keys are exact for its kind (with or without under),
of two hands or genesis (grade genesis; a grade of any other value is record-grade, as above, and the rest is held
against the two-hand in-tree form with grade exempt):
  run (two)       schema, premise, kind, pinned, expected, as_expected, case, result, second_read, not_established
  read (two)      schema, premise, kind, pinned, clauses, agreed, read, second, second_read, not_established
  run (genesis)   schema, premise, kind, grade, pinned, expected, as_expected, case, result, not_established
  read (genesis)  schema, premise, kind, grade, pinned, clauses, read, not_established
each as above; pinned is an object of exactly path (a text) and sha256 (64 lower-case hex), else record-keys; expected
and as_expected (clauses and agreed, or clauses alone on a genesis read) stand at the record's top and are held by the
rules that hold them in a release item (record-releases where they are not whole numbers with the first above 0,
record-not-as-expected or record-not-agreed where the two differ). An in-tree genesis record's first not_established
item has as its what exact IN_TREE_DEBT for its kind, else record-genesis-debt; it carries neither footed nor a
carry's keys. A record with both pinned and releases, or with neither, is off its keys (record-keys): a record with
pinned is held against the in-tree form, one without it as above, whatever its row's kind; and a row of kind file
whose statement speaks of a release (a toolchain's, an interpreter's) is footed by a record that names that release.
Its ledger row is the row whose id is the record's FILE NAME; where that name is no row of the ledger, the rules above
speak and the in-tree rule says nothing. Else the record is refused under one rule, record-in-tree, one line for each
sentence broken, its why naming the sentence: the row is of artefact kind file (a row of kind git-tree, commit or
external takes no
in-tree record); and, where pinned is of its form, pinned.path is the row's artefact path, pinned.sha256 is the row's
artefact sha, and the file at pinned.path in the tree is a regular file whose sha256 is pinned.sha256, read as every
file of this tool is read (a path inside the tree, no link on the path or above it, a regular file only, at most
1,048,576 bytes): a link, a file over the bound or one that cannot be read breaks the last sentence, its why saying
which. So a record on bytes the tree no longer holds is refused here, and its premise prints record-refused.
A RECORD OF THE SOURCE FORM is a record that carries the key sources: a read of files that stand on no release of the
stack (a product's served intake of a bundle, the filter a submission passes), made at those files' bytes. A record
that carries sources is held against this form and no other, whatever else it carries (pinned, releases or grade
among them). It is of kind read; it carries no releases, no pinned and none of the three keys of a carry; it carries
under (of the standing form of under above, so never empty). Its keys are exact:
  two hands       schema, premise, kind, sources, under, read, second, second_read, not_established
  genesis         schema, premise, kind, grade, sources, under, read, not_established
(a record that carries grade genesis is of the genesis form, else of two hands; a grade of another value is
record-grade, as above, and the rest is held against the form of two hands with grade exempt). sources is a list,
not empty, of at most 64 items, sorted by sha256, no sha256 twice; each an object of exactly name (a plain file name,
by the rule built_from has), sha256 (64 lower-case hex), clauses (a whole number above 0) and, in a record of two
hands only, agreed (equal to clauses, else record-not-agreed). Every text under every subject of under is the sha256
of one of the sources; a source need not stand under a subject (a helper the read opened is a source and is asked of
no answer). Its ledger row is the row whose id is the record's file name; where that name is a row, the row is of
artefact kind external or file and its artefact sha is the sha256 of one of the sources (the read is of the file the
row pins). A genesis record of this form has as its first not_established item's what exactly "A read of it by a
second hand, at each source the record lists." (record-genesis-debt, judged as above); the release form keeps its
own sentence, and each form refuses the other's. The sentences of this paragraph before the debt's are refused under
one rule, record-sources: one fault line for each sentence broken, its why naming the sentence and the place
(sources[J] where an item is at fault, under[J].texts[K] where a text is); the three keys of a carry on this form are
record-sources's alone (no line of record-carried), and releases and pinned are not read further. The files it cites
(READ.txt and SECOND.txt for two hands, READ.txt alone for genesis) are held as a read's are.
A RECORD OF A RUN OF TWO HANDS (kind run, the form that lists releases, no grade genesis, no pinned) may carry three
more keys, carried, carry and carry_second_read: all three or none. They are the record's own say that the
statement's source was read at other releases and found the same. A record without them is judged by the sentences
above alone. A record of the kind read may not carry them (a read at another release is one more item of its own
releases), nor a genesis record (one hand: a carry is a read by two), nor a record of the in-tree form (it has no
release to be carried from): on each of these the three are keys more (record-keys) and are refused under the rule
below too, in one line that names the form, and they are not judged further.
  carried            a list, not empty, of at most 256 items, sorted by the release text, no release twice; each
                     an object of exactly
                     release (by the rule for a release above; no release that stands in the record's releases),
                     built_from (exactly name and sha256, by the rules releases has for them: what was read at that
                     release), from (a release text that stands in the record's releases: the run it is carried
                     from), sentences and agreed (whole numbers, sentences above 0, and the two equal: a release with
                     a sentence not agreed carries nothing and is not listed)
  carry              an object of exactly path and sha256 (64 lower-case hex): premises/footings/ID/CARRY.txt, the
                     read's own page
  carry_second_read  "another-model-or-a-person" or "any-second-sitting", the words second_read has
A record off this form is refused under one rule, record-carried: one fault line for each place where a sentence is
broken, its why naming the sentence and the place (carried[J] where an item is at fault, else the member). The order
of carried is judged only where no release stands twice and every item is of its keys and its release of its form.
THE TWO FIGURES, 256 items of releases and 256 of carried, are the claims word's: kernel/src/claims.rs, the
constant PRINT_RELEASES_MAX, a footing's releases at most that many texts and its carried at most that many objects,
and a print over either is refused there (footings_not_held). A record's releases above 256 items, of a run or of a
read (of two hands or genesis), is one line under the rule for a release list, record-releases; a record's carried
above 256 items is one line under record-carried. The items are judged as above all the same.
A GENESIS RUN RECORD of the release form (kind run, grade genesis, not in-tree, not of the source form) may carry
one more key, footed, or be without it (a genesis run without it is of the form above, taken as before). On any other
record footed is a key more, refused under record-keys in one line of its own, and not judged further. footed is the
record's say that its row is premised the same as another row, at that row's release, and it is an object of exactly
  premise         64 characters of 0-9 and a-f: the id of the row this row is premised the same as
  release         a release text, by the rule for a release above: the footed row's release
  record_sha256   64 characters of 0-9 and a-f: the sha256 of the bytes of that row's record file
else it is refused under one rule, record-footed, one line for each sentence of the form broken. Then, under the same
rule, one line for each of these sentences broken, its why naming the sentence by its number and the value at fault:
  1. footed.premise is the id of a row of the ledger;
  2. footed.premise is not this record's own premise;
  3. premises/footings/<footed.premise>.json stands, the check takes it (it is not itself refused), and the sha256 of
     its bytes is footed.record_sha256;
  4. the footed record does not carry footed (no chain: sameness rests on a read or a run, never on another sameness);
  5. the footed record is of the release form and footed.release is the release of one item of its releases (a
     release it only carries, an item of its carried, is not one);
  6. footed.release is the release of no item of THIS record's releases;
  7. the two rows' scope in the ledger are the same text.
Sentence 1 is judged where footed.premise is 64 hex; the others only where footed is of its form whole; 2 only where 1
holds, 3 only where 2 holds, and those after 3 only where the footed record is one the check takes (so a footed record
that is no other row is judged no further). Sentences 3 and 4 are judged against the footed record's own check, its
own footed among it, whatever the order the files are read in: a record footed on a refused record is refused in the
same run, and records footed on each other in a loop are each refused under sentence 3. A record refused under
record-footed is a refused record, as any other. The tool reads nothing else for footed: it opens no archive, parses
no case and compares no bytes of two releases.
THE FOLDER premises/footings/ID/ stands beside each record and holds exactly the files the record's form cites
(CASE.txt and RESULT.txt for a run, READ.txt and SECOND.txt for a read, READ.txt alone for a genesis read, and so for
a record of the source form, whatever its kind; a record
that gives no kind of the two is held as a run), each a regular file of printable ASCII and line feeds, at most
1,048,576 bytes, with the sha256 the record gives; another file's name, a run's in a read's folder for one, is a file
more. Where a record held as a two-hand run has the key carry, the folder holds CARRY.txt too: there, no link, a
regular file with no execute bit, of printable ASCII and line feeds, at most 1,048,576 bytes, with the sha256 carry
gives (held where carry is exactly path and a sha256 of 64 lower-case hex); a fault of it is a line of record-carried
at the file's path. The tool hashes its bytes and tests their class, and reads nothing in it. Where the record is not
such a record, or has no key carry, CARRY.txt is a file more. Nothing else stands under premises/footings.

Reads are the tree gate's: tree_check.py's own ledger reader and no_repeats (beside this file in the gate copy), no
symlink on any path read (a link under premises/footings is a fault, never followed), every file opened without
following a link, a regular file only, read to a bound.

check: one line for each fault, sorted by rule, then path, then why, then one line of counts. Exit 0 with no fault,
1 with any, 2 for a setup error (no TREE, an unreadable ledger, a link at premises/). With no folder
premises/footings it prints the count 0 and exits 0. --report writes {"schema", "refused": [{rule, path, why}],
"records", "count"}.
A path in a fault line and in the report is written ASCII-safe: each byte of its file-system name that is not
printable ASCII (a name that is not UTF-8, for one) as \\xHH, so the check ends with its lines and its count under
any locale. A record whose bytes are the JSON value null is refused at its own path (record-keys).

print: IDS.json is one JSON list of premise ids (texts), none twice. It writes one JSON object (keys sorted, one
space of indent, one line feed), whole or not at all (a new file beside OUT, then a rename), of exactly schema,
floor (premises/FLOOR.json as parsed where it is of its form, else null) and premises, and shared_limits where an
entry it writes carries a pointer (below). WITHOUT --statements the
schema is the earlier text, assure-core.premise-footings-print/v1, and premises is, in the order asked, each of
exactly footing, id, meets_floor, status, why and work where the ledger row of its id carries no limit_items (or the
id is no row of the ledger): six members; and of those six and limit_items where the row carries limit_items: seven;
no entry carries statement and no footing carries footed, even where the record carries it. WITH --statements the
schema is the later text, assure-core.premise-footings-print/v2, and every entry carries one member more, statement:
seven members, or eight with limit_items; and the footing carries footed as below. statement is the ledger row's
statement, the text whole as the ledger holds it, with no cut, no trim and no change of a byte, written on every entry
whatever the word, and null where the word is not-in-ledger; the tool holds it to no bound of its own (the claims word
holds its own), and it plays no part in the word, in meets_floor or in work. The flag moves nothing else of the print,
and check takes no such flag: it judges footed under record-footed always.
limit_items is the ROW's own list as the ledger holds it, the same items in the same order, each as the row holds it:
an object of exactly not_established and work with the row's two texts, or a pointer, an object of exactly shared
with the row's shared item's id (SHARED-LIMIT-TEXT-1); nothing cut, joined, sorted, resolved or reworded; it is never
written as null, it is a member of the entry and never of footing, and it is written whatever the word and whatever
the form of the record (the release form, the in-tree form, the source form). It plays no part in the word, in
meets_floor, in work or in footing. WHERE AN ENTRY THE PRINT WRITES CARRIES A POINTER, and only there, the print
carries one member more at its top, shared_limits: a list, sorted by id, of exactly the shared items the written
entries' pointers name, each once, each an object of exactly id, not_established and work as
premises/SHARED-LIMITS.json holds it (read and held through the gate copy's tree_check reader, read_shared_limits);
no other shared item is written. A print in which no entry carries a pointer is, under either schema text, the print
written before the member was known, byte for byte. The floor's form is its seven keys (kind, cases, meaning_read,
read_second_hand, house, least_return_agreements, most_outside_share) and one optional key, genesis, "refused" or
"open": a floor without genesis is of its form and is read as refused; a genesis of any other value is a floor not of
its form, for every record, graded or not. The print's floor is the file as parsed: where the file has no genesis,
none is written into it. The rule, in this order:
  an id that is no row of the ledger          false  not-in-ledger
  a row whose status is proved                true   proved
  (with --tree-report, only a row that report certifies: its statement_binding reads checked and no refusal names
  it; any other proved row is judged by the rule below, as its footing stands, and never reads proved; the report
  names no tree and is taken as given)
  no floor file, or one not of its form       false  no-floor
  no record                                   false  no-record
  a record the check refuses                  false  record-refused
  (a record's name that is a link or no regular file, or premises/footings itself a link, is a refused record)
  for a genesis record, and no rule below it:
    the floor's genesis is absent or refused  false  genesis-refused
    kind read and the floor's kind is run or model
                                              false  below-floor-kind
    kind run and the floor's kind is model    false  below-floor-kind
    kind run and the floor's cases is drawn   false  cases-below-floor
    otherwise                                 true   meets-genesis
  (a genesis record is never given meets, nor second-read-below-floor: it names no second)
  for a record of the kind run:
    the floor's kind is model                 false  below-floor-kind
    the floor's cases is drawn                false  cases-below-floor
  for a record of the kind read:
    the floor's kind is run or model          false  below-floor-kind
    (the floor's cases is not tested: a read has no cases)
  second_read any-second-sitting where the floor's read_second_hand is another-model-or-a-person
                                              false  second-read-below-floor
  otherwise                                   true   meets
The floor's other four keys do not speak of a run: least_return_agreements and most_outside_share are counts of a
model's cases, meaning_read is of a model's meaning, house is of a record made by its author's program for a signed
premise; a record of the kind run is held against kind, cases and read_second_hand and no other key. A record of
the kind read is held against the floor's kind and read_second_hand and no other key. A genesis record is held
against the floor's genesis and kind, and a genesis run against its cases too, and no other key.
meets is of the id's own record and folder, and says nothing of the rest of the tree.
footing is null where the word is not-in-ledger, no-record or record-refused, and wherever there is no record the
check takes; else {kind (run or read: what a reader of the print labels a holds by), releases (the release texts),
second_read, record_sha256 (the sha256 of the record file's bytes), not_established (the what texts)}, releases
null for an in-tree record and for a record of the source form (the word and meets_floor follow the rule above for
its kind unchanged): five
members where the record has neither under nor carried. The footing carries the member under only where the record
carries it: under is then a member more, an object whose keys are the record's subjects, written sorted as every key of
the print is, each with its subject's list of texts as the record gives it. under is never written as null. under
plays no part in the word or in meets_floor; a record refused under record-under is a refused record, as any other.
The footing carries the member carried only where the record carries carried: a footing of a record without it is
the footing above, with no such member. Where written, carried is null where the floor's read_second_hand is
another-model-or-a-person and the record's carry_second_read is any-second-sitting (a carry whose second reading is
below the floor carries nothing); else (and wherever there is no floor of its form) a list, in the record's order, of
objects of exactly release and from. Nothing else of the print moves for it: releases is the run's releases alone,
and carried plays no part in the word (why), in work or in meets_floor. A record refused under record-carried is a
refused record, as any other.
A genesis record's footing has grade ("genesis") in second_read's place: kind, releases, record_sha256,
not_established and grade, with under as above; a record with no grade has the footing above. Under --statements
the footing of a record that carries footed carries the member footed, an object of the same three members with the
record's values; a footing of a record without it, or of a print without the flag, has no such member, and it is
never written as null. It plays no part in the word, in meets_floor or in work.
The footing of a record of the source form is exactly kind, releases null, record_sha256, not_established,
second_read (two hands) or grade (genesis), and under as the record gives it: six members, always; no member sources
and no carried. The word, meets_floor and work follow the rule for a read of its hands unchanged.
work is null where meets_floor is true, else the fixed sentence of the word (for genesis-refused: a record of the
two-hand form in this one's place). Exit 0 where it wrote the object, whatever the words; 2 for a setup error. One
line of counts by word, genesis-refused and meets-genesis after the other nine.

Not established by this tool: that a result file is what a server answered; that a run at one release speaks of
another; that the second reader a record names read it;
that expected and as_expected are the counts of the case's lines (the record's own say, held by its own unit's
readers); that built_from is what the subject was built from (the record's own say, held by its own unit's readers);
that the lines a read cites say what the read says they say (held by the second hand and by the record's own unit's
readers); that a source read at one release reads the same at another; that the program behaves at a run as its
source reads; that a record's run or read was made under the texts its under lists (the record's own say, held by its
own unit's readers); that a genesis record's one hand read or ran what it says (nothing of a second hand stands
behind it); that an in-tree record's run or read was made on the bytes the row pins (the record's own say, held by its
own unit's readers and by the run made again); that a record of the in-tree form stands on a row whose statement
speaks of no release outside this tree (the tool reads no statement; the record's own unit's readers hold it); that a
carried release's source was read, by whom, or that CARRY.txt says what the read says (the record's own say, held by
its own unit's readers); that from is a run of the same line of releases as the carried release; that a statement
true at the release run is true at a carried one (what a read of a source carries is its readers' and the floor's
owner's to say); that the two figures this tool holds releases and carried to, 256 each, are the kernel's
PRINT_RELEASES_MAX (they are held equal by a reader and by no program: the tool reads no file of the kernel); that a
source's bytes are what the product ran at any release of its own (the record's say, held by its unit's readers);
that the text an answer holds for a subject is the sum of the file that ran (the say of the fact's maker); that a
footed record's case is a comparison of the two releases' cited bytes or that it printed them equal (the record's own
say, held by its own unit's readers); that the two rows' statements are the same sentence at two releases
(held by the record's own unit's readers); that a clause which speaks of code it does not cite is carried by equal
bytes of the lines it cites (it is not: the record's own unit's readers say clause by clause what is carried).
"""
import argparse
import hashlib
import json
import os
import re
import stat
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))   # -I drops the script's own directory; tree_check is beside it
import tree_check as tc   # the gate copy's readers: the ledger, no_repeats, SetupError

RECORD_SCHEMA = "assure-core.premise-footing/v1"
PRINT_SCHEMA = "assure-core.premise-footings-print/v1"   # the print without --statements: today's, byte for byte
PRINT_SCHEMA_STATEMENTS = "assure-core.premise-footings-print/v2"   # with it: statement on every entry, and footed
CHECK_SCHEMA = "assure-core.premise-footings-check/v1"
FOOTINGS = "premises/footings"
FLOOR = "premises/FLOOR.json"
CAP = 1048576
HEX64 = re.compile(r"[0-9a-f]{64}")
RELEASE = re.compile(r"[0-9]+(\.[0-9]+)*")
FILE_NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9._+-]*")
SUBJECT = re.compile(r"[a-z0-9][a-z0-9._-]{0,63}")
UNDER_KEYS = {"subject", "texts"}
RECORD_KEYS = {"schema", "premise", "kind", "releases", "case", "result", "second_read", "not_established"}
RELEASE_KEYS = {"release", "built_from", "expected", "as_expected"}
SECOND_READS = ("another-model-or-a-person", "any-second-sitting")
CITED = {"case": "CASE.txt", "result": "RESULT.txt"}
READ_RECORD_KEYS = {"schema", "premise", "kind", "releases", "read", "second", "second_read", "not_established"}
READ_RELEASE_KEYS = {"release", "built_from", "clauses", "agreed"}
READ_CITED = {"read": "READ.txt", "second": "SECOND.txt"}
CARRY_KEYS = ("carried", "carry", "carry_second_read")   # a two-hand run's three more keys: all three or none
CARRIED_KEYS = {"release", "built_from", "from", "sentences", "agreed"}
CARRY_FILE = "CARRY.txt"
# the claims word's two figures (kernel/src/claims.rs, PRINT_RELEASES_MAX): a footing's releases at most this many
# texts, its carried at most this many objects; held equal to the kernel's by a reader, by no program
RELEASES_MAX = 256
# a source-form record's sources at most this many items: this tool's own figure, not the claims word's
SOURCES_MAX = 64
FIGURE = f"above {RELEASES_MAX} (the claims word's figure, PRINT_RELEASES_MAX in kernel/src/claims.rs)"
# per kind: the record's keys, a release's keys, the counts (first above 0, the two equal) and their rule, the cited
FORMS = {"run": (RECORD_KEYS, RELEASE_KEYS, ("expected", "as_expected"), "record-not-as-expected", CITED),
         "read": (READ_RECORD_KEYS, READ_RELEASE_KEYS, ("clauses", "agreed"), "record-not-agreed", READ_CITED)}
GENESIS = "genesis"   # a record's one grade: a footing of one hand
# a genesis record's form per kind, as FORMS: no second hand's key (second, second_read, agreed), a read's one count
GENESIS_FORMS = {"run": ((RECORD_KEYS - {"second_read"}) | {"grade"}, RELEASE_KEYS, ("expected", "as_expected"),
                         "record-not-as-expected", CITED),
                 "read": ((READ_RECORD_KEYS - {"second", "second_read"}) | {"grade"}, READ_RELEASE_KEYS - {"agreed"},
                          ("clauses", None), None, {"read": "READ.txt"})}
# a record of the in-tree form (it carries pinned, and no releases): per kind as FORMS, the counts at the record's top
IN_TREE = "pinned"
IN_TREE_FORMS = {"run": ((RECORD_KEYS - {"releases"}) | {IN_TREE, "expected", "as_expected"}, None,
                         ("expected", "as_expected"), "record-not-as-expected", CITED),
                 "read": ((READ_RECORD_KEYS - {"releases"}) | {IN_TREE, "clauses", "agreed"}, None,
                          ("clauses", "agreed"), "record-not-agreed", READ_CITED)}
IN_TREE_GENESIS_FORMS = {
    "run": ((RECORD_KEYS - {"releases", "second_read"}) | {"grade", IN_TREE, "expected", "as_expected"}, None,
            ("expected", "as_expected"), "record-not-as-expected", CITED),
    "read": ((READ_RECORD_KEYS - {"releases", "second", "second_read"}) | {"grade", IN_TREE, "clauses"}, None,
             ("clauses", None), None, {"read": "READ.txt"}),
}
GENESIS_DEBT = {"read": "A read of it by a second hand, at each release the record lists.",
                "run": "A second reading of its case, at each release the record lists."}
IN_TREE_DEBT = {"read": "A read of it by a second hand, at the sum the record pins.",
                "run": "A second reading of its case, at the sum the record pins."}
# a record of the source form (it carries sources: a read of files that stand on no release of the stack), of two
# hands or genesis, as FORMS: its keys (under among them, never absent), a source's keys, the counts and their rule
SOURCES = "sources"
SOURCE_KEYS = {"name", "sha256", "clauses", "agreed"}
SOURCES_FORMS = {"two": ({"schema", "premise", "kind", SOURCES, "under", "read", "second", "second_read",
                          "not_established"}, SOURCE_KEYS, ("clauses", "agreed"), "record-not-agreed", READ_CITED),
                 "genesis": ({"schema", "premise", "kind", "grade", SOURCES, "under", "read", "not_established"},
                             SOURCE_KEYS - {"agreed"}, ("clauses", None), None, {"read": "READ.txt"})}
SOURCES_DEBT = "A read of it by a second hand, at each source the record lists."
SOURCES_ROW_KINDS = ("external", "file")   # the artefact kinds of a row a record of the source form stands on
# a genesis run record's one more key, footed: the row it is premised the same as, that row's release, its record's sum
FOOTED = "footed"
FOOTED_KEYS = {"premise", "release", "record_sha256"}
FOOTED_ELSEWHERE = f"{FOOTED} on a record that is not a genesis run of the release form: keys more ['{FOOTED}']"
NOT_JSON = object()   # a record's bytes that do not parse (None is the JSON value null, a record off its form)
FLOOR_FORM = {"kind": ("read", "run", "model"), "cases": ("author", "drawn"), "meaning_read": ("required", "reported"),
              "read_second_hand": SECOND_READS, "house": ("refused", "admitted")}
FLOOR_KEYS = set(FLOOR_FORM) | {"least_return_agreements", "most_outside_share"}
FLOOR_GENESIS = ("refused", "open")   # the floor's one optional key, genesis: its values (absent is read as refused)
WORDS = ("proved", "meets", "not-in-ledger", "no-floor", "no-record", "record-refused", "below-floor-kind",
         "cases-below-floor", "second-read-below-floor", "genesis-refused", "meets-genesis")
WORK = {"not-in-ledger": "a row of the ledger for this premise",
        "no-floor": "the floor's file in the tree",
        "no-record": "a footing record for this premise: a read of its statement by two hands, each alone, or a run with its case and its result",
        "record-refused": "a footing record of the form; the check names its fault",
        "below-floor-kind": "a footing of the kind the floor asks",
        "cases-below-floor": "a footing whose cases are drawn and not written by their author",
        "second-read-below-floor": "a second read by another model or a person",
        "genesis-refused": "the floor's file admits no genesis footing: a record of the two-hand form in this one's "
                           "place, with a second hand's read or a second reading of the case"}


class SetupError(Exception):
    pass


class Unreadable(Exception):
    pass


def safe(path: str) -> str:
    """The path ASCII-safe: each byte of its file-system name that is not printable ASCII as \\xHH."""
    return "".join(chr(b) if 0x20 <= b <= 0x7e else f"\\x{b:02x}" for b in os.fsencode(path))


def is_genesis(rec) -> bool:
    """A record that carries grade genesis: a genesis record."""
    return isinstance(rec, dict) and isinstance(rec.get("grade"), str) and rec["grade"] == GENESIS


def is_sources(rec) -> bool:
    """A record that carries the key sources: a record of the source form, held against that form and no other."""
    return isinstance(rec, dict) and SOURCES in rec


def footed_form(rec) -> bool:
    """Whether a parsed record may carry footed: a genesis run record of the release form (not in-tree, not the source
    form), its kind run or held as a run."""
    return (isinstance(rec, dict) and is_genesis(rec) and not is_sources(rec) and IN_TREE not in rec
            and form_of(rec) is GENESIS_FORMS["run"])


def footed_faults(fo) -> list:
    """The why of each sentence of footed's own form it breaks ([] where it is of its form): exactly premise, release
    and record_sha256; premise and record_sha256 64 lower-case hex; release a release text."""
    if not (isinstance(fo, dict) and set(fo) == FOOTED_KEYS):
        return [f"{FOOTED} is not an object of exactly {sorted(FOOTED_KEYS)}"]
    out = []
    if not (isinstance(fo["premise"], str) and HEX64.fullmatch(fo["premise"])):
        out.append(f"{FOOTED}.premise is not 64 of 0-9 and a-f")
    if not (isinstance(fo["release"], str) and RELEASE.fullmatch(fo["release"])):
        out.append(f"{FOOTED}.release is not a release text (digits and full stops, a digit at each end, "
                   "no two full stops together)")
    if not (isinstance(fo["record_sha256"], str) and HEX64.fullmatch(fo["record_sha256"])):
        out.append(f"{FOOTED}.record_sha256 is not 64 of 0-9 and a-f")
    return out


def is_in_tree(rec) -> bool:
    """A record that carries the key pinned and not sources: a record of the in-tree form."""
    return isinstance(rec, dict) and IN_TREE in rec and not is_sources(rec)


def form_of(rec):
    """The form a parsed record is held against: the source form where it carries sources (genesis where it carries
    grade genesis, else of two hands), whatever its kind; else the in-tree form of its kind where it carries pinned
    (genesis where it carries grade genesis, else of two hands); else a genesis record's form of its kind where it
    carries grade genesis; else its kind's two-hand release form (a run's where kind is neither run nor read)."""
    if is_sources(rec):
        return SOURCES_FORMS["genesis" if is_genesis(rec) else "two"]
    k = rec.get("kind") if isinstance(rec, dict) else None
    if is_in_tree(rec):
        forms = IN_TREE_GENESIS_FORMS if is_genesis(rec) else IN_TREE_FORMS
    else:
        forms = GENESIS_FORMS if is_genesis(rec) else FORMS
    return forms[k] if isinstance(k, str) and k in forms else forms["run"]


def read_bounded(p: Path) -> bytes:
    """The bytes of a regular file opened without following a link, at most CAP of them, else Unreadable."""
    try:
        fd = os.open(p, os.O_RDONLY | os.O_NOFOLLOW | getattr(os, "O_NONBLOCK", 0))
    except OSError as e:
        raise Unreadable(f"cannot be opened ({e.strerror})")
    try:
        st = os.fstat(fd)
        if not stat.S_ISREG(st.st_mode):
            raise Unreadable("is not a regular file")
        if st.st_size > CAP:
            raise Unreadable(f"is above {CAP} bytes")
        chunks, n = [], 0
        while True:
            b = os.read(fd, CAP + 1 - n)
            if not b:
                break
            chunks.append(b)
            n += len(b)
            if n > CAP:
                raise Unreadable(f"is above {CAP} bytes")
        return b"".join(chunks)
    finally:
        os.close(fd)


def parse_json(data: bytes):
    """A JSON value, refusing a key twice at any depth; Unreadable(rule, why) otherwise."""
    try:
        return json.loads(data.decode("utf-8"), object_pairs_hook=tc.no_repeats)
    except tc.SetupError as e:
        raise Unreadable("record-key-twice", str(e))
    except (UnicodeDecodeError, ValueError, RecursionError) as e:
        raise Unreadable("record-not-json", str(e).splitlines()[0] if str(e) else type(e).__name__)


def canonical(obj) -> bytes:
    return (json.dumps(obj, sort_keys=True, indent=1, ensure_ascii=True) + "\n").encode("ascii")


def whole(v) -> bool:
    return type(v) is int


def one_line(v) -> bool:
    return isinstance(v, str) and bool(v.strip()) and all(" " <= c <= "~" for c in v)


def under_faults(under) -> list:
    """The why of each sentence a record's under breaks ([] where it is of its form); nothing but the value is read."""
    if not isinstance(under, list) or not under:
        return ["under is not a list that is not empty"]
    out, subjects = [], []
    for j, item in enumerate(under):
        w = f"under[{j}]"
        if not isinstance(item, dict) or set(item) != UNDER_KEYS:
            out.append(f"{w} is not an object of exactly {sorted(UNDER_KEYS)}")
            continue
        subject, texts = item["subject"], item["texts"]
        if not (isinstance(subject, str) and SUBJECT.fullmatch(subject)):
            out.append(f"{w} subject is not 1 to 64 of a-z, 0-9, full stop, underscore and hyphen, "
                       "a letter or a digit first")
        else:
            if subject in subjects:
                out.append(f"{w} subject stands twice")
            subjects.append(subject)
        if not isinstance(texts, list) or not texts:
            out.append(f"{w} texts is not a list that is not empty")
            continue
        forms, seen, formed = None, [], True
        for k, t in enumerate(texts):
            of = set()
            if isinstance(t, str) and RELEASE.fullmatch(t):
                of.add("release")
            if isinstance(t, str) and HEX64.fullmatch(t):
                of.add("sum")
            if not of:
                out.append(f"{w} texts[{k}] is neither a release text nor a sum of 64 of 0-9 and a-f")
                formed = False
                continue
            if t in seen:
                out.append(f"{w} texts[{k}] stands twice")
            seen.append(t)
            if forms is not None and not (forms & of):
                out.append(f"{w} texts[{k}] is not of the form of the texts before it "
                           "(a subject's texts are of one form)")
            else:
                forms = of if forms is None else forms & of
        if formed and seen != sorted(seen):
            out.append(f"{w} texts are not sorted")
    if len(subjects) == len(under) and subjects != sorted(subjects):
        out.append("under subjects are not sorted")
    return out


def pinned_well(rec) -> bool:
    """pinned of its form: an object of exactly path, a text, and sha256, 64 lower-case hex."""
    pin = rec.get(IN_TREE)
    return (isinstance(pin, dict) and set(pin) == {"path", "sha256"} and isinstance(pin["path"], str)
            and isinstance(pin["sha256"], str) and HEX64.fullmatch(pin["sha256"]) is not None)


def plain_archive(b) -> bool:
    """Whether a built_from is exactly name, a plain file name, and sha256, 64 lower-case hex."""
    return (isinstance(b, dict) and set(b) == {"name", "sha256"} and isinstance(b["name"], str)
            and bool(FILE_NAME.fullmatch(b["name"])) and isinstance(b["sha256"], str)
            and bool(HEX64.fullmatch(b["sha256"])))


def two_hand_run(rec) -> bool:
    """Whether a parsed record is held against a two-hand run's form (form_of): no pinned, no grade genesis, kind run
    or held as a run. Such a record alone may carry the three keys of a carry."""
    return isinstance(rec, dict) and form_of(rec) is FORMS["run"]


def carries(rec) -> bool:
    """Whether a record held as a two-hand run has the key carry: its folder may then hold CARRY.txt."""
    return two_hand_run(rec) and "carry" in rec


def carried_faults(rid: str, rec: dict) -> list:
    """The why of each sentence a record's carried, carry and carry_second_read break ([] where none of the three is
    there, or all three are of their form); the record's values alone are read here (CARRY.txt is check_tree's)."""
    here = [k for k in CARRY_KEYS if k in rec]
    if not here:
        return []
    if is_in_tree(rec):
        return [f"a record of the in-tree form carries {here} (it has no release to be carried from)"]
    if is_genesis(rec):
        return [f"a genesis record carries {here} (one hand: a carry is a read by two)"]
    if not two_hand_run(rec):
        return [f"a record of the kind read carries {here} (a run's keys alone)"]
    out = []
    if len(here) != len(CARRY_KEYS):
        out.append(f"the record carries {here} without {[k for k in CARRY_KEYS if k not in rec]} "
                   "(the three stand together or not at all)")
    rs = rec.get("releases")
    run = [r["release"] for r in rs if isinstance(r, dict) and isinstance(r.get("release"), str)] \
        if isinstance(rs, list) else []
    if "carried" in rec:
        cs = rec["carried"]
        if not isinstance(cs, list) or not cs:
            out.append("carried is not a list that is not empty")
        else:
            if len(cs) > RELEASES_MAX:   # the claims word's figure for a footing's carried, as for its releases
                out.append(f"carried has {len(cs)} items, {FIGURE}")
            texts = []
            for j, c in enumerate(cs):
                w = f"carried[{j}]"
                if not isinstance(c, dict) or set(c) != CARRIED_KEYS:
                    out.append(f"{w} is not an object of exactly {sorted(CARRIED_KEYS)}")
                    continue
                if isinstance(c["release"], str) and ".." in c["release"]:
                    out.append(f"{w} release has two full stops together")
                elif not (isinstance(c["release"], str) and RELEASE.fullmatch(c["release"])):
                    out.append(f"{w} release is not digits and full stops, a digit at each end")
                else:
                    texts.append(c["release"])
                    if c["release"] in run:
                        out.append(f"{w} release stands in the record's releases (a release run is not carried)")
                if not plain_archive(c["built_from"]):
                    out.append(f"{w} built_from is not exactly a plain file name and a sha256")
                if not (isinstance(c["from"], str) and c["from"] in run):
                    out.append(f"{w} from is not a release of the record's releases")
                n, a = c["sentences"], c["agreed"]
                if not (whole(n) and whole(a) and n > 0 and a >= 0):
                    out.append(f"{w} sentences and agreed are not whole numbers, sentences above 0")
                elif a != n:
                    out.append(f"{w} agreed {a} is not sentences {n}")
            if len(set(texts)) != len(texts):
                out.append("carried: a release stands twice")
            elif len(texts) == len(cs) and texts != sorted(texts):
                out.append("carried is not sorted by release")
    if "carry" in rec:
        c = rec["carry"]
        if not (isinstance(c, dict) and set(c) == {"path", "sha256"} and isinstance(c["sha256"], str)
                and HEX64.fullmatch(c["sha256"])):
            out.append("carry is not an object of exactly path and sha256")
        elif c["path"] != f"{FOOTINGS}/{rid}/{CARRY_FILE}":
            out.append(f"carry path is not {FOOTINGS}/{rid}/{CARRY_FILE}")
    if "carry_second_read" in rec and rec["carry_second_read"] not in SECOND_READS:
        out.append(f"carry_second_read is not one of {list(SECOND_READS)}")
    return out


def sources_key_faults(rec, record_keys) -> list:
    """The why of each sentence of the source form's keys a record of that form breaks (record-sources): of kind read;
    no releases, no pinned, none of the three keys of a carry; under carried; its keys exact (grade exempt where
    record-grade speaks for it)."""
    keys = set(rec) - ({"grade"} if "grade" in rec and not is_genesis(rec) else set()) - {FOOTED}   # record-keys's
    out = []
    if "kind" in rec and rec["kind"] != "read":
        out.append("a record of the source form is not of kind read")
    if "releases" in keys:
        out.append("a record of the source form carries releases beside sources (it names no release)")
    if IN_TREE in keys:
        out.append("a record of the source form carries pinned beside sources (it is no in-tree record)")
    carry = [k for k in CARRY_KEYS if k in keys]
    if carry:
        out.append(f"a record of the source form carries {carry} beside sources (a carry's keys are a run's)")
    if "under" not in keys:
        out.append("a record of the source form carries no under")
    rest = keys - {"releases", IN_TREE, "under", *CARRY_KEYS}
    want = record_keys - {"under"}
    if rest != want:
        out.append(f"keys of the source form: keys more {sorted(rest - want)}, keys less {sorted(want - rest)}")
    return out


def sources_faults(rec, source_keys, first, second, unequal) -> list:
    """[(rule, why)] of a record of the source form's sources and of its under's texts against them: record-sources
    for each sentence broken, the place named (sources[J], under[J].texts[K]); unequal where agreed is not clauses."""
    out = []
    ss = rec[SOURCES]
    if not isinstance(ss, list) or not ss:
        return [("record-sources", "sources is not a list that is not empty")]
    if len(ss) > SOURCES_MAX:
        out.append(("record-sources", f"sources has {len(ss)} items, above {SOURCES_MAX}"))
    sums = []
    for j, x in enumerate(ss):
        w = f"sources[{j}]"
        if not isinstance(x, dict) or set(x) != source_keys:
            out.append(("record-sources", f"{w} is not an object of exactly {sorted(source_keys)}"))
            continue
        if not (isinstance(x["name"], str) and FILE_NAME.fullmatch(x["name"])):
            out.append(("record-sources", f"{w} name is not a plain file name"))
        if isinstance(x["sha256"], str) and HEX64.fullmatch(x["sha256"]):
            sums.append(x["sha256"])
        else:
            out.append(("record-sources", f"{w} sha256 is not 64 of 0-9 and a-f"))
        c = x[first]
        if second is None:   # a genesis read's one count: no second hand agreed on its clauses
            if not (whole(c) and c > 0):
                out.append(("record-sources", f"{w} {first} is not a whole number above 0"))
            continue
        a = x[second]
        if not (whole(c) and whole(a) and c > 0 and a >= 0):
            out.append(("record-sources", f"{w} {first} and {second} are not whole numbers, {first} above 0"))
        elif a != c:
            out.append((unequal, f"{w} {second} {a} is not {first} {c}"))
    if len(set(sums)) != len(sums):
        out.append(("record-sources", "sources: a sha256 stands twice"))
    elif len(sums) == len(ss) and sums != sorted(sums):
        out.append(("record-sources", "sources are not sorted by sha256"))
    under = rec.get("under")
    for j, item in enumerate(under if isinstance(under, list) else []):
        texts = item.get("texts") if isinstance(item, dict) else None
        for k, t in enumerate(texts if isinstance(texts, list) else []):
            if not (isinstance(t, str) and t in sums):
                out.append(("record-sources", f"under[{j}].texts[{k}] is not the sha256 of a source"))
    return out


def sources_row_faults(rec, row) -> list:
    """[(record-sources, why)] for a record of the source form and the ledger row whose id is the record's file name:
    the row is of artefact kind external or file, and its artefact sha is the sha256 of one of the sources (held only
    where sources is a list)."""
    out = []
    a = row["artefact"]
    if a["kind"] not in SOURCES_ROW_KINDS:
        out.append(("record-sources", f"the row is of artefact kind {a['kind']}, not external or file "
                                      "(the read is of the file the row pins)"))
    ss = rec[SOURCES]
    if isinstance(ss, list) and ss and a["sha"] not in [x.get("sha256") for x in ss if isinstance(x, dict)]:
        out.append(("record-sources", "the row's artefact sha is the sha256 of no source"))
    return out


def record_faults(rid: str, rec) -> list:
    """[(rule, why)] for a parsed record of premise rid against the closed form (the ledger is held by the caller)."""
    out = []
    if not isinstance(rec, dict):
        return [("record-keys", "the record is not a JSON object")]
    record_keys, release_keys, (first, second), unequal, cited = form_of(rec)
    keys = set(rec) - {"under"}   # under may stand with either kind's keys; any other key more is refused
    in_tree = is_in_tree(rec)
    sources = is_sources(rec)   # the source form: its keys are record-sources's, under among them
    if "grade" in rec and not is_genesis(rec):
        out.append(("record-grade", f"grade is not {GENESIS} (no other grade is taken)"))
        keys -= {"grade"}   # the rest is held against its kind's form of today, grade exempt as under is
    if two_hand_run(rec):   # a two-hand run's three more keys are record-carried's; on any other form, keys more
        keys -= set(CARRY_KEYS)
    if FOOTED in rec:   # a genesis run's one more key, of its own form (record-footed); on any other record a key more
        keys -= {FOOTED}
        if footed_form(rec):
            out.extend(("record-footed", why) for why in footed_faults(rec[FOOTED]))
        else:
            out.append(("record-keys", FOOTED_ELSEWHERE))
    if sources:
        out.extend(("record-sources", why) for why in sources_key_faults(rec, record_keys))
        out.extend(sources_faults(rec, release_keys, first, second, unequal))
    elif keys != record_keys:
        more, less = sorted(keys - record_keys), sorted(record_keys - keys)
        out.append(("record-keys", f"keys more {more}, keys less {less}"))
    if "schema" in rec and rec["schema"] != RECORD_SCHEMA:
        out.append(("record-schema", f"schema is not {RECORD_SCHEMA}"))
    if "premise" in rec and rec["premise"] != rid:
        out.append(("record-premise-name", "premise is not the file's name"))
    if "kind" in rec and not (isinstance(rec["kind"], str) and rec["kind"] in FORMS):
        out.append(("record-kind", "kind is neither run nor read (no other kind is taken)"))
    if in_tree:
        if not pinned_well(rec):
            out.append(("record-keys", "pinned is not an object of exactly path (a text) and sha256 (64 of 0-9, a-f)"))
        if second is None:   # an in-tree genesis read's one count: no second hand agreed on its clauses
            if first in rec and not (whole(rec[first]) and rec[first] > 0):
                out.append(("record-releases", f"{first} is not a whole number above 0"))
        elif first in rec and second in rec:   # the counts at the record's top, by the rules of a release item's
            e, a = rec[first], rec[second]
            if not (whole(e) and whole(a) and e > 0 and a >= 0):
                out.append(("record-releases", f"{first} and {second} are not whole numbers, {first} above 0"))
            elif a != e:
                out.append((unequal, f"{second} {a} is not {first} {e}"))
    elif "releases" in rec and not sources:   # an in-tree or source record's releases is a key more, no more read
        rs = rec["releases"]
        if not isinstance(rs, list) or not rs:
            out.append(("record-releases", "releases is not a list that is not empty"))
        else:
            if len(rs) > RELEASES_MAX:   # the claims word's figure: over it, its print refuses the claims document
                out.append(("record-releases", f"releases has {len(rs)} items, {FIGURE}"))
            texts = []
            for j, r in enumerate(rs):
                w = f"releases[{j}]"
                if not isinstance(r, dict) or set(r) != release_keys:
                    out.append(("record-releases", f"{w} is not an object of exactly {sorted(release_keys)}"))
                    continue
                if isinstance(r["release"], str) and ".." in r["release"]:
                    out.append(("record-releases", f"{w} release has two full stops together"))
                elif not (isinstance(r["release"], str) and RELEASE.fullmatch(r["release"])):
                    out.append(("record-releases", f"{w} release is not digits and full stops, a digit at each end"))
                else:
                    texts.append(r["release"])
                if not plain_archive(r["built_from"]):
                    out.append(("record-releases", f"{w} built_from is not exactly a plain file name and a sha256"))
                if second is None:   # a genesis read's one count: no second hand agreed on its clauses
                    if not (whole(r[first]) and r[first] > 0):
                        out.append(("record-releases", f"{w} {first} is not a whole number above 0"))
                    continue
                e, a = r[first], r[second]
                if not (whole(e) and whole(a) and e > 0 and a >= 0):
                    out.append(("record-releases", f"{w} {first} and {second} are not whole numbers, {first} above 0"))
                elif a != e:
                    out.append((unequal, f"{w} {second} {a} is not {first} {e}"))
            if len(set(texts)) != len(texts):
                out.append(("record-release-twice", "a release stands twice"))
            elif len(texts) == len(rs) and texts != sorted(texts):
                out.append(("record-releases", "releases are not sorted by release"))
    for k, name in cited.items():
        if k in rec:
            c = rec[k]
            if not (isinstance(c, dict) and set(c) == {"path", "sha256"} and isinstance(c["sha256"], str)
                    and HEX64.fullmatch(c["sha256"])):
                out.append(("record-cited", f"{k} is not an object of exactly path and sha256"))
            elif c["path"] != f"{FOOTINGS}/{rid}/{name}":
                out.append(("record-cited", f"{k} path is not {FOOTINGS}/{rid}/{name}"))
    if "under" in rec:
        out.extend(("record-under", why) for why in under_faults(rec["under"]))
    if not sources:   # on the source form a carry's keys are record-sources's alone
        out.extend(("record-carried", why) for why in carried_faults(rid, rec))
    if "second_read" in rec and rec["second_read"] not in SECOND_READS:
        out.append(("record-second-read", f"second_read is not one of {list(SECOND_READS)}"))
    if "not_established" in rec:
        ne = rec["not_established"]
        if not isinstance(ne, list):
            out.append(("record-not-established", "not_established is not a list"))
        elif not ne:
            out.append(("record-not-established-empty", "not_established is empty"))
        else:
            for j, x in enumerate(ne):
                if not (isinstance(x, dict) and set(x) == {"what", "work"} and one_line(x["what"])
                        and one_line(x["work"])):
                    out.append(("record-not-established",
                                f"not_established[{j}] is not exactly what and work, each one line of printable ASCII"))
            # a genesis record's fixed debt: judged only where the first item is exactly what and work
            debt = (SOURCES_DEBT if sources
                    else IN_TREE_DEBT["read" if rec.get("kind") == "read" else "run"] if in_tree
                    else GENESIS_DEBT["read" if rec.get("kind") == "read" else "run"])
            if (is_genesis(rec) and isinstance(ne[0], dict) and set(ne[0]) == {"what", "work"}
                    and ne[0]["what"] != debt):
                out.append(("record-genesis-debt", f"not_established[0] what is not the genesis record's debt: {debt}"))
    return out


def pinned_file_fault(tree: Path, rel: str, want: str):
    """None where tree/rel is a regular file whose sha256 is want, read as every file of this tool is read (no link on
    the path or above it, a regular file only, to the bound); else the why."""
    parts = rel.split("/")
    if not rel or rel.startswith("/") or "\0" in rel or any(x in ("", ".", "..") for x in parts):
        return "the file at pinned.path: the path is not a path inside the tree"
    cur = tree
    for x in parts:
        cur = cur / x
        if os.path.islink(cur):
            return "the file at pinned.path: a link on the path or above it"
    try:
        data = read_bounded(cur)
    except Unreadable as e:
        return f"the file at pinned.path {e.args[0]}"
    if hashlib.sha256(data).hexdigest() != want:
        return "the file at pinned.path has a sha256 that is not pinned.sha256"
    return None


def in_tree_faults(tree: Path, rec, row) -> list:
    """[(record-in-tree, why)] for an in-tree record and the ledger row whose id is the record's file name: one for each
    sentence broken. The sentences of pinned are judged only where pinned is of its form (record-keys else)."""
    out = []
    a = row["artefact"]
    if a["kind"] != "file":
        out.append(("record-in-tree", f"the row is of artefact kind {a['kind']}, not file "
                                      "(a row of kind git-tree, commit or external takes no in-tree record)"))
    if pinned_well(rec):
        pin = rec[IN_TREE]
        if pin["path"] != a["path"]:
            out.append(("record-in-tree", "pinned.path is not the row's artefact path"))
        if pin["sha256"] != a["sha"]:
            out.append(("record-in-tree", "pinned.sha256 is not the row's artefact sha"))
        why = pinned_file_fault(tree, pin["path"], pin["sha256"])
        if why:
            out.append(("record-in-tree", why))
    return out


def text_fault(data: bytes):
    bad = next((i for i, b in enumerate(data) if not (0x20 <= b <= 0x7e or b == 0x0a)), None)
    return None if bad is None else f"byte {data[bad]:#04x} at offset {bad} is not printable ASCII or a line feed"


def carry_file_faults(p: Path, c) -> list:
    """The why of each sentence the carry's page breaks: there, no link, a regular file with no execute bit, printable
    ASCII and line feeds, at most CAP bytes, of the sha256 the record's carry gives. Its bytes are hashed and tested
    for their class and nothing in them is read. The sum is held only where carry is of its form (else the record's
    own line says so)."""
    if not os.path.lexists(p):
        return ["the carry's file is not in the record's folder"]
    st = os.lstat(p)
    if stat.S_ISLNK(st.st_mode):
        return ["the carry's file is a symlink"]
    out = []
    if stat.S_ISREG(st.st_mode) and st.st_mode & 0o111:
        out.append("the carry's file has an execute bit")
    try:
        data = read_bounded(p)
    except Unreadable as e:
        return out + [f"the carry's file {e.args[0]}"]
    tf = text_fault(data)
    if tf:
        out.append(f"the carry's file: {tf}")
    want = c.get("sha256") if isinstance(c, dict) and set(c) == {"path", "sha256"} else None
    if isinstance(want, str) and HEX64.fullmatch(want) and hashlib.sha256(data).hexdigest() != want:
        out.append("the carry's file: its sha256 is not the record's")
    return out


def ledger(tree: Path) -> dict:
    try:
        return tc.read_premises(tree, False)
    except tc.SetupError as e:
        raise SetupError(f"the ledger: {e}")


def shared_limits(tree: Path, rows: dict) -> dict:
    """SHARED-LIMIT-TEXT-1: {id: shared item} of premises/SHARED-LIMITS.json, held whole by the gate copy's reader
    against the ledger's rows (every pointer names an item, no item is an orphan)."""
    try:
        return tc.read_shared_limits(tree, rows)
    except tc.SetupError as e:
        raise SetupError(f"the ledger: {e}")


def check_tree(tree: Path):
    """({record id: (record object or None, record bytes or None)}, [(rule, path, why)], the ledger or None)."""
    if not tree.is_dir():
        raise SetupError(f"{tree}: no tree")
    if os.path.islink(tree / "premises"):
        raise SetupError("premises: a symlink on the path is refused")
    folder = tree / FOOTINGS
    faults, records = [], {}
    if os.path.islink(folder):
        return records, [("footing-link", FOOTINGS, "premises/footings is a symlink")], None
    if not os.path.lexists(folder):
        return records, faults, None
    if not folder.is_dir():
        return records, [("footing-stray", FOOTINGS, "premises/footings is not a directory")], None
    rows = ledger(tree)
    names = sorted(os.listdir(folder))
    ids = {n[:-5] for n in names if n.endswith(".json") and HEX64.fullmatch(n[:-5])}
    for n in names:
        p, rel = folder / n, f"{FOOTINGS}/{n}"
        st = os.lstat(p)
        if stat.S_ISLNK(st.st_mode):
            faults.append(("footing-link", rel, "a symlink in the folder"))   # a record's name: refused
            continue
        if n.endswith(".json") and n[:-5] in ids:
            rid = n[:-5]
            if not stat.S_ISREG(st.st_mode):
                faults.append(("footing-stray", rel, "a record name that is not a regular file"))
                continue
            if st.st_mode & 0o111:
                faults.append(("record-mode", rel, "the record has an execute bit (mode 100644 is asked)"))
            try:
                data = read_bounded(p)
            except Unreadable as e:
                faults.append(("record-bytes", rel, f"the record {e.args[0]}"))
                records[rid] = (None, None)
                continue
            rec = NOT_JSON
            if not data.isascii():
                faults.append(("record-bytes", rel, "the record is not ASCII"))
            try:
                rec = parse_json(data)
            except Unreadable as e:
                faults.append((e.args[0], rel, e.args[1]))
            if rec is NOT_JSON:
                rec = None
            else:
                if canonical(rec) != data:
                    faults.append(("record-form", rel, "bytes not in the sorted form (keys sorted, indent 1, one line feed)"))
                for rule, why in record_faults(rid, rec):
                    faults.append((rule, rel, why))
                if isinstance(rec, dict) and isinstance(rec.get("premise"), str) and rec["premise"] not in rows:
                    faults.append(("record-premise-unknown", rel, "premise is the id of no row of the ledger"))
                if is_in_tree(rec) and rid in rows:   # the row the file's name names; no row: the rule says nothing
                    for rule, why in in_tree_faults(tree, rec, rows[rid]):
                        faults.append((rule, rel, why))
                if is_sources(rec) and rid in rows:   # the same row: the read is of the file it pins
                    for rule, why in sources_row_faults(rec, rows[rid]):
                        faults.append((rule, rel, why))
            records[rid] = (rec, data)
        elif HEX64.fullmatch(n) and n in ids:
            if not stat.S_ISDIR(st.st_mode):
                faults.append(("footing-stray", rel, "a record's folder that is not a directory"))
        else:
            faults.append(("footing-stray", rel, "neither a record nor the folder of one"))
    for rid in sorted(ids):
        d, drel = folder / rid, f"{FOOTINGS}/{rid}"
        rec = records.get(rid, (None, None))[0]
        cited = form_of(rec)[4]
        if os.path.islink(d) or (os.path.lexists(d) and not os.path.isdir(d)):
            for name in cited.values():
                faults.append(("footing-absent", f"{drel}/{name}", "the cited file is not in the record's folder"))
            if carries(rec):
                faults.append(("record-carried", f"{drel}/{CARRY_FILE}",
                               "the carry's file is not in the record's folder"))
            continue
        present = sorted(os.listdir(d)) if os.path.isdir(d) else []
        carry = carries(rec)   # a two-hand run's record with the key carry: CARRY.txt is a file of its folder
        for n in present:
            if n not in cited.values() and not (carry and n == CARRY_FILE):
                faults.append(("footing-extra", f"{drel}/{n}", "a file more in the record's folder"))
        if carry:
            faults.extend(("record-carried", f"{drel}/{CARRY_FILE}", why)
                          for why in carry_file_faults(d / CARRY_FILE, rec["carry"]))
        for k, name in cited.items():
            p, rel = d / name, f"{drel}/{name}"
            if not os.path.lexists(p):
                faults.append(("footing-absent", rel, "the cited file is not in the record's folder"))
                continue
            if os.path.islink(p):
                faults.append(("footing-link", rel, "a symlink in the folder"))
                continue
            try:
                data = read_bounded(p)
            except Unreadable as e:
                faults.append(("footing-bytes", rel, f"the cited file {e.args[0]}"))
                continue
            tf = text_fault(data)
            if tf:
                faults.append(("footing-bytes", rel, tf))
            c = rec.get(k) if isinstance(rec, dict) else None
            want = c.get("sha256") if isinstance(c, dict) else None
            if not (isinstance(want, str) and HEX64.fullmatch(want)):
                faults.append(("footing-digest", rel, "the record gives no sha256 for this file"))
            elif hashlib.sha256(data).hexdigest() != want:
                faults.append(("footing-digest", rel, "its sha256 is not the record's"))
    faults.extend(footed_lines(records, faults, rows))   # after every record's own check: the order plays no part
    return records, sorted({(rule, safe(path), why) for rule, path, why in faults}), rows


def footed_lines(records: dict, faults: list, rows: dict) -> list:
    """[(record-footed, path, why)]: for each record that may carry footed and carries it of its form, one line for
    each of the seven sentences it breaks, in their order. Sentence 1 is judged where footed.premise is 64 hex, the
    others where footed is of its form, and 2 and those after it only where 1 holds, 3 and after it only where 2 holds,
    4 and after it only where the footed record is one the check takes. Whether the check takes the footed record is
    its own check whole, its own footed among it, whatever the order the files were read in: a record footed on itself
    by a loop of records is taken by none of them."""
    hurt = {rid for rid in records
            if any(p == f"{FOOTINGS}/{rid}.json" or p.startswith(f"{FOOTINGS}/{rid}/") for _, p, _ in faults)}
    memo, open_ = {}, set()

    def taken(rid) -> bool:
        if rid not in records or records[rid][0] is None or rid in hurt or rid in open_:
            return False
        return not judged(rid)

    def judged(rid) -> list:
        if rid in memo:
            return memo[rid]
        rec = records[rid][0]
        fo = rec.get(FOOTED) if isinstance(rec, dict) else None
        if not (footed_form(rec) and isinstance(fo, dict) and isinstance(fo.get("premise"), str)
                and HEX64.fullmatch(fo["premise"])):
            memo[rid] = []
            return []
        open_.add(rid)
        out, pid, path = [], fo["premise"], f"{FOOTINGS}/{fo['premise']}.json"
        whole = not footed_faults(fo)
        if pid not in rows:
            out.append(f"sentence 1: {FOOTED}.premise {pid} is the id of no row of the ledger")
        elif not whole:
            pass
        elif pid == rid:
            out.append(f"sentence 2: {FOOTED}.premise {pid} is this record's own premise")
        elif pid not in records:
            out.append(f"sentence 3: {path} does not stand")
        elif not taken(pid):
            out.append(f"sentence 3: the check refuses {path}")
        elif hashlib.sha256(records[pid][1]).hexdigest() != fo["record_sha256"]:
            out.append(f"sentence 3: {FOOTED}.record_sha256 {fo['record_sha256']} is not the sha256 of {path}")
        else:
            other = records[pid][0]
            if FOOTED in other:
                out.append(f"sentence 4: the footed record {path} carries {FOOTED} (no chain)")
            rel = fo["release"]
            # a record of the in-tree or the source form lists no releases: no release is one of its items
            listed = [] if is_in_tree(other) or is_sources(other) else [r["release"] for r in other["releases"]]
            if rel not in listed:
                out.append(f"sentence 5: {FOOTED}.release {rel} is the release of no item of the footed record's "
                           "releases")
            if rel in [r["release"] for r in rec["releases"]]:
                out.append(f"sentence 6: {FOOTED}.release {rel} is the release of an item of this record's releases")
            if rid in rows and rows[rid]["scope"] != rows[pid]["scope"]:
                out.append(f"sentence 7: the two rows' scope are not the same text "
                           f"({rows[rid]['scope']}, {rows[pid]['scope']})")
        open_.discard(rid)
        memo[rid] = out
        return out

    return [("record-footed", f"{FOOTINGS}/{rid}.json", why) for rid in sorted(records) for why in judged(rid)]


def write_whole(out: Path, data: bytes):
    """A new file beside out, then a rename: out is the whole bytes or untouched."""
    d = out.parent
    if not d.is_dir() or os.path.isdir(out):
        raise SetupError(f"{out}: not a file path in a directory")
    fd, tmp = tempfile.mkstemp(prefix=".premise-footings-", dir=d)
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, out)
    except BaseException:
        if os.path.lexists(tmp):
            os.unlink(tmp)
        raise


def cmd_check(a) -> int:
    tree = Path(a.repo)
    records, faults, _ = check_tree(tree)
    for rule, path, why in faults:
        print(f"premise_footings check: FAULT {rule} {path}: {why}")
    print(f"premise_footings check: {len(records)} records, {len(faults)} faults")
    if a.report:
        rep = {"schema": CHECK_SCHEMA, "records": len(records), "count": len(faults),
               "refused": [{"rule": r, "path": p, "why": w} for r, p, w in faults]}
        write_whole(Path(a.report), canonical(rep))
    return 1 if faults else 0


def read_floor(tree: Path):
    """The floor as parsed where it is a regular file of its form, else None."""
    p = tree / FLOOR
    if os.path.islink(tree / "premises") or not os.path.lexists(p):
        return None
    try:
        f = parse_json(read_bounded(p))
    except Unreadable:
        return None
    if not (isinstance(f, dict) and set(f) - {"genesis"} == FLOOR_KEYS):   # genesis: the one optional key
        return None
    if any(f[k] not in v for k, v in FLOOR_FORM.items()):
        return None
    if "genesis" in f and not (isinstance(f["genesis"], str) and f["genesis"] in FLOOR_GENESIS):
        return None   # for every record, graded or not
    if not (whole(f["least_return_agreements"]) and f["least_return_agreements"] > 0):
        return None
    s = f["most_outside_share"]
    if not (isinstance(s, list) and len(s) == 2 and all(whole(x) and x >= 0 for x in s) and s[0] <= s[1] and s[1] > 0):
        return None
    return f


def read_certified(p: Path) -> set:
    """--tree-report: ci/tools/tree_check.py's report (its --out), the gate's certification of each proved premise.
    The ids whose statement_binding reads checked and that no refusal names. The report names no tree, so it is taken
    as given: the caller passes tree_check's report over the tree it prints. It is read as --ids is (a regular file,
    not followed through a link, at most CAP bytes). A report that is not of that form (one from a tree_check that
    writes no statement_binding among them) is a setup stop, never read as certifying nothing or everything."""
    try:
        doc = json.loads(read_bounded(p).decode("utf-8"), object_pairs_hook=tc.no_repeats)
    except (Unreadable, tc.SetupError, UnicodeDecodeError, ValueError, RecursionError) as e:
        raise SetupError(f"{p}: the tree report is not readable JSON ({e})")
    sb, refused = (doc.get("statement_binding"), doc.get("refused")) if isinstance(doc, dict) else (None, None)
    if not (isinstance(sb, dict) and all(v in ("checked", "unchecked") for v in sb.values())
            and isinstance(refused, list) and all(isinstance(r, dict) and isinstance(r.get("claim"), str)
                                                  for r in refused)):
        raise SetupError(f"{p}: the tree report carries no statement_binding map and refused list of tree_check's form")
    named = {r["claim"] for r in refused}
    return {pid for pid, v in sb.items() if v == "checked" and pid not in named}


def read_ids(p: Path) -> list:
    try:
        ids = json.loads(read_bounded(p).decode("utf-8"), object_pairs_hook=tc.no_repeats)
    except (Unreadable, tc.SetupError, UnicodeDecodeError, ValueError, RecursionError) as e:
        raise SetupError(f"{p}: the ids are not readable JSON ({e})")
    if not (isinstance(ids, list) and all(one_line(x) for x in ids)):
        raise SetupError(f"{p}: the ids are not one JSON list of texts")
    if len(set(ids)) != len(ids):
        raise SetupError(f"{p}: an id stands twice")
    return ids


def cmd_print(a) -> int:
    tree = Path(a.repo)
    ids = read_ids(Path(a.ids))
    records, faults, rows = check_tree(tree)
    if rows is None:
        rows = ledger(tree)
    refused = {p for _, p, _ in faults}
    folder_link = ("footing-link", FOOTINGS) in {(r, p) for r, p, _ in faults}
    floor = read_floor(tree)
    certified = None if a.tree_report is None else read_certified(Path(a.tree_report))
    entries, counts = [], dict.fromkeys(WORDS, 0)
    for pid in ids:
        row = rows.get(pid)
        rec, data = records.get(pid, (None, None))
        # a record's name that is a link or no regular file, or the folder itself a link: a record refused
        has = pid in records or f"{FOOTINGS}/{pid}.json" in refused or folder_link
        bad = has and (rec is None or folder_link or any(p == f"{FOOTINGS}/{pid}.json"
                                                         or p.startswith(f"{FOOTINGS}/{pid}/") for p in refused))
        genesis = has and not bad and is_genesis(rec)
        if row is None:
            word = "not-in-ledger"
        elif row["status"] == "proved" and (certified is None or pid in certified):
            word = "proved"
        elif floor is None:
            word = "no-floor"
        elif not has:
            word = "no-record"
        elif bad:
            word = "record-refused"
        elif genesis:   # a genesis record: never meets, never second-read-below-floor (it names no second)
            if floor.get("genesis", "refused") == "refused":
                word = "genesis-refused"
            elif rec["kind"] == "read" and floor["kind"] in ("run", "model"):
                word = "below-floor-kind"
            elif rec["kind"] == "run" and floor["kind"] == "model":
                word = "below-floor-kind"
            elif rec["kind"] == "run" and floor["cases"] == "drawn":
                word = "cases-below-floor"
            else:
                word = "meets-genesis"
        elif rec["kind"] == "read" and floor["kind"] in ("run", "model"):
            word = "below-floor-kind"   # a read meets a floor of read alone; the floor's cases is not tested for it
        elif rec["kind"] == "run" and floor["kind"] == "model":
            word = "below-floor-kind"
        elif rec["kind"] == "run" and floor["cases"] == "drawn":
            word = "cases-below-floor"
        elif rec["second_read"] == "any-second-sitting" and floor["read_second_hand"] == "another-model-or-a-person":
            word = "second-read-below-floor"
        else:
            word = "meets"
        footing = None
        if row is not None and has and not bad:
            footing = {"kind": rec["kind"],   # an in-tree or a source record names no release: null
                       "releases": None if is_in_tree(rec) or is_sources(rec)
                       else [r["release"] for r in rec["releases"]],
                       "record_sha256": hashlib.sha256(data).hexdigest(),
                       "not_established": [x["what"] for x in rec["not_established"]]}
            if genesis:   # grade in second_read's place: a genesis record names no second
                footing["grade"] = GENESIS
            else:
                footing["second_read"] = rec["second_read"]
            if "under" in rec:   # a sixth member only where the record carries it; never written as null
                footing["under"] = {x["subject"]: x["texts"] for x in rec["under"]}
            if a.statements and genesis and FOOTED in rec:   # a member more only where the record carries it and
                # the print asks for it; never written as null
                footing[FOOTED] = {k: rec[FOOTED][k] for k in sorted(FOOTED_KEYS)}
            if "carried" in rec:   # a member more only where the record carries it: null where the carry's second
                # reading is below the floor's, else the releases carried, each with the run it is carried from
                below = (floor is not None and floor["read_second_hand"] == "another-model-or-a-person"
                         and rec["carry_second_read"] == "any-second-sitting")
                footing["carried"] = None if below else [{"release": c["release"], "from": c["from"]}
                                                         for c in rec["carried"]]
        meets = word in ("proved", "meets", "meets-genesis")
        counts[word] += 1
        entry = {"footing": footing, "id": pid, "meets_floor": meets,
                 "status": None if row is None else row["status"], "why": word,
                 "work": None if meets else WORK[word]}
        if a.statements:   # the row's text whole, whatever the word; null where the id is no row
            entry["statement"] = None if row is None else row["statement"]
        if row is not None and "limit_items" in row:   # the ROW's own list, whatever the word; never written as null;
            # a pointer is copied as the row holds it, its shared item's id alone
            entry["limit_items"] = [{tc.SHARED_KEY: x[tc.SHARED_KEY]} if set(x) == {tc.SHARED_KEY}
                                    else {"not_established": x["not_established"], "work": x["work"]}
                                    for x in row["limit_items"]]
        entries.append(entry)
    obj = {"schema": PRINT_SCHEMA_STATEMENTS if a.statements else PRINT_SCHEMA, "floor": floor, "premises": entries}
    # SHARED-LIMIT-TEXT-1: the shared items the written entries' pointers name, each once, sorted by id; a member only
    # where one is named, so a print with no pointer is today's byte for byte
    named = sorted({x[tc.SHARED_KEY] for e in entries for x in e.get("limit_items", []) if set(x) == {tc.SHARED_KEY}})
    if named:
        shared = shared_limits(tree, rows)
        obj["shared_limits"] = [{"id": i, "not_established": shared[i]["not_established"], "work": shared[i]["work"]}
                                for i in named]
    write_whole(Path(a.out), canonical(obj))
    print(f"premise_footings print: {len(ids)} ids; " + ", ".join(f"{w} {counts[w]}" for w in WORDS))
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="premise_footings.py", allow_abbrev=False)
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("check", allow_abbrev=False)
    c.add_argument("--repo", required=True)
    c.add_argument("--report")
    p = sub.add_parser("print", allow_abbrev=False)
    p.add_argument("--repo", required=True)
    p.add_argument("--ids", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--statements", action="store_true")   # the later print: statement on every entry, and footed
    p.add_argument("--tree-report")   # tree_check's report: a proved row reads proved only where it certifies it
    for f in (sys.stdout, sys.stderr):   # a line ends whole under any locale
        if hasattr(f, "reconfigure"):
            f.reconfigure(errors="backslashreplace")
    try:
        a = ap.parse_args(argv)
    except SystemExit as e:
        return 2 if e.code else 0
    try:
        return cmd_check(a) if a.cmd == "check" else cmd_print(a)
    except (SetupError, tc.SetupError, OSError) as e:
        print(f"premise_footings {a.cmd}: setup: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
