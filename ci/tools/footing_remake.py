#!/usr/bin/env python3
"""The tree's footing job: it makes a model footing again from pinned files and writes its report.

    python3.14 -I -S -B ci/tools/footing_remake.py run --repo TREE --inputs DIR --work DIR --out REPORT.json
                       --records DIR [--lean LEAN] [--only PREMISE_ID ...] [--lower-library-seconds N]
                       [--lower-lean-seconds N] [--lower-file-bytes N]
    python3.14 -I -S -B ci/tools/footing_remake.py read --report REPORT.json

The standard library only. The per-node part is the tree's data file ci/footing/NODES.json, {"form": 3,
"bounds": {...}, "footings": [...]} (a data file of another form is a setup error): per footing the proposed row's premise_id, the node and release, the model's Lean file and
module, the committed case list and conformance record, five program files (driver, generator, reader, literals,
commands) by name in --inputs and sha256, the release files by name and sha256, artefact_sha256 and release_file,
unpacked_checks, the three argument lists, outcome_key, rule10_form and pins. A key more or less, a premise_id that is not
64 characters of 0-9a-f, or an argument list element outside the closed form is a setup error, exit 2, named with the
entry and the element. The closed form of an element: a flag (two hyphens, then one or more of a-z, 0-9 and hyphen,
no `=`), a placeholder ({cases} {observed} {out} {map} {replay} {lean_output} {lean_exit} {lean_file} {lean_version}
{commands} {driver} {src:NAME} {file:NAME} {expect:NAME}, NAME one of the entry's release file names), each list
admitting only the plain placeholders its own step fills (driver_args {cases} {observed} {out} {commands} {driver};
generator_args {cases} {observed} {map} {replay} {commands} {driver}; reader_args all eleven; else `data file:
footing <premise id>: <list> element <the element>: a placeholder its step does not fill`), or a literal
(one or more of A-Z a-z 0-9 full stop and hyphen, not led by a hyphen). The kit's programs the job runs are the files
whose sha256 the data file names, found by name in --inputs. The tool starts three programs, and setup holds
outside --repo, --work, --records and --inputs: the prover, through the build tool beside it (--lean); the
interpreter of the kit's three programs.

--records and --work must lie outside --repo, or the run is a setup error. The data file is UTF-8 JSON with no
byte order mark and no key twice in any object, or the run is a setup error. --only takes ids of the data file only
(64 characters of 0-9a-f; the same id twice is admitted once). Each --lower-* flag takes a value that matches
[1-9][0-9]{0,8} as a whole, no larger than every bound it lowers; it can only lower those bounds:
--lower-library-seconds lowers library_run, generator, plant_generator and reader, --lower-lean-seconds lowers
lake_build, lean_replay and plant_replay, and --lower-file-bytes lowers file_bytes.

pins says which form a kit has, as data; nothing about a kit's form is found by looking inside the kit. It is null
for a kit that holds its own digests, or exactly file (the name of the pins file the kit reads), archive (the name
under which the kit expects the release archive) and names (for each cited file of the release, that is each
unpacked_checks inner path of release_file and no other, the name the kit's pins file uses for it) and echo (where
the kit's observed record repeats the pins file's digest, as pins_sha256: `top` at its top level, `environment`
inside its environment object); any other pins is the setup line `data file: footing <premise id>: pins is not null
or exactly file, archive, names and echo, names holding exactly the cited files of the release file and echo top or
environment`. The pins file's name is none of the names the tool places or expects in the run folder (driver.py,
CASES.json, OBSERVED.json, REPLAY-MAP.json, DRIVER.out, lib, each release file's name) nor the archive's stated name,
and the archive's stated name is none of them but the release file's own, each compared whole, byte for byte (the
name of the pins file and .part, through which write_pins writes it, is not among the names compared); else
the setup line `data file: footing <premise id>: pins names a name the tool places in the run folder`. The digests come from the data file only: the archive's is artefact_sha256, each cited file's its
unpacked_checks sha256; never from the kit, its own sums file or an earlier run's record. Where the tree holds a
subject record of the premise, premises/nodes/<node>/SUBJECT-<premise id>.json, its release_sha256 is compared with
artefact_sha256 before anything runs, and a difference refuses the footing subject-digest. For a kit whose pins is
not null, before each library-side run, in this order: the archive the tool holds is hashed and compared with
artefact_sha256 (pins-archive-digest when it differs, before any run; the same check is made at step 1); the archive
is placed in the run folder under the given name; the pins file is written there by the one function write_pins,
which takes the digests as arguments: exactly the keys sdist and files, sdist the archive's sha256, files each given
name to its file's sha256, every digest 64 characters of 0-9a-f, keys sorted, one line feed at the end; and the
pins file's sha256 is taken from the bytes it wrote, in memory; the file written is not read again. The entry's pins is null, or exactly the pins file's sha256 and its contents. At step
4 the digest is read from the first run's observed record at the place echo names: where nothing is there (at
`environment` the object absent or no object, or at either place the key absent or holding no text) the footing is
refused pins-echo, why `the kit repeats no pins digest at <top level or environment>`; where a text there differs
from the pins file's sha256 it is refused pins-echo, why `the kit repeats another pins digest than the one the tool
wrote`. So a kit handed pins that repeats no digest gets no entry, and the entry's limits says, exactly where the
digest was found equal, that this shows the kit read the file, not that its checks use it. A kit
whose pins is null runs as before: its entry differs from the one the tool wrote before pins were data in pins
(null) and in seconds; and where the tree holds a subject record whose release_sha256 differs, it is refused
subject-digest, as every kit is.

The job, per footing, in this order; each step's failure refuses the footing under the rule named, no entry is
written for it, the report lists the refusal and the run goes on to the next footing:
  1. input-digest / release-digest: every file the entry names but the committed record (a release file by its name in
     the driver's folder of --inputs; the committed record, which the data file holds to no sha256, see 2a) is
     checked by sha256 before anything runs or is unpacked (the five program files, each release file, the model file
     against the committed record's lean.sha256, the case list against its cases_sha256, artefact_sha256 against the record's); an absent file is
     the same refusal, its why `absent`, but for a kit whose pins is not null, whose archive is first compared with
     artefact_sha256 (pins-archive-digest, above), so that an absent archive is that refusal. HMAC's one release file is the interpreter's own module, read in place at
     the running interpreter's stdlib folder, never copied, its digest checked before the library side starts.
  2. job-folder / release-digest / cached-bytecode: a new empty job folder per footing under --work (one that exists
     by the time its footing starts refuses job-folder), and the five programs and the case list copied into it.
     Where release_file is not null, each release file is copied into the job folder and the copy checked by sha256
     (release-digest), then unpacked by tarfile with filter="data" into a new folder of its own under lib; an archive
     that does not unpack (a tarfile error or an OSError), or that does not unpack to one top folder, refuses the
     footing release-digest; then any file or folder under lib whose name is __pycache__ or ends in .pyc refuses it
     cached-bytecode; then each unpacked_checks file is checked by sha256 (release-digest).
  2a. input-digest: each copy the tool makes of a pinned file (the five programs and the case list in the job
     folder, and in each run folder the case list, the driver, each release file and each unpacked_checks file) is
     checked against its pin: those in the job folder before any child starts, those in a run folder before that
     run's child starts. For a kit whose pins is not null the run folder also holds the pins file the tool wrote,
     written after that check, through a new file of the pins file's name and .part, under a name the data file's
     form keeps apart from every checked copy's (the .part name is not kept apart from the archive's stated name), and the
     archive under its stated name: where that name is the release file's own, the archive is that checked copy;
     else a copy written after that check, under a name kept apart in the same way. The committed record is the one
     file the entry names that the data file holds to no sha256: it is where the model's and the case list's pins come from, and its sha256
     stands in the entry's committed.sha256.
  3. The case list given to the programs is a copy of the tree's file, byte-equal to it.
  4. runs-differ / bound-met / library-side-failed: two fresh library-side runs, each a new process
     `<the interpreter> -I -S -B` (the real path setup held), in the same run folder path (made new and empty for each run, then moved aside),
     holding only copies of the inputs at the same relative paths (and, for a kit whose pins is not null, the pins
     file and the archive under its stated name), with an environment of a fixed PATH and
     LC_ALL=C.UTF-8 only. The two observed records must be byte-equal after the fields of compare_drops (empty)
     are taken out. A run that meets a bound is never read as an outcome. A driver exit other than 0 refuses.
  5. Without --lean the footing goes to not_made, why `no Lean given`. With it, lake is K, the regular file named
     lake in the folder of L, --lean's real path (setup holds both), and each Lean child is started with K as its first
     argument and the search path L's folder, a colon and the fixed path, with LC_ALL and no other variable: the
     generator on the first run's observed record (generator-failed), `lake build +MODULE` in --repo
     (lean-build-failed), `lake env lean -DautoImplicit=false -DrelaxedAutoImplicit=false REPLAY` in --repo (the two
     options stated off because with the release's default an unbound name in a declaration's header is bound
     silently, and `lake env` hands the file no option of the lakefile's),
     then the reader (reader-void when it writes no record or exits with any code but 0
     and 1).
  5a. reader-void: the reader's record's void is not JSON false, absent included (the why carries void_reasons);
     not-replayed: its not_replayed is not the empty list. An entry is never written from a partial run.
  5b. expected-not-observed: the `id` of each object of the reader's `results`, sorted, is exactly the case list's
     ids, sorted (each case once, no other id, none twice; a result with no `id` that is a text is refused, its why
     naming the result's place from 0), and each result holds the key `library` (a result with no such key is refused, why `result <its place
     from 0> has no library value`, whatever the observed value), whose value, in canonical JSON, equals the value
     under outcome_key for that case id in the first run's observed record. An empty results list is refused. The why
     names the first id missing, repeated or not a case.
  5c. rule10-form-differs: rule10_form `miss-equations` exactly when the reader's miss_equations is a JSON integer
     of 1 or more; `empty-default` and `none` exactly when that key is absent or null.
  6. no-plant / plant-not-reported: the job's own planted change. A copy of the first run's observed record in which
     one value changes: P, the first case in case-list order, takes under outcome_key the value of the first later
     case Q whose value differs from P's and has the same JSON kind, the kinds being exactly null; true or false; a
     number (an integer or not, never true or false); a text; a list, of the same length as P's; an object. A value
     differs from P's exactly when its canonical JSON differs, but for two numbers, which differ exactly when they are
     not equal as numbers (1 and 1.0 are one kind and the same value). The copy goes through the generator and Lean
     whole. The plant is reported exactly when every one of P's outcome equations closes in step 5's replay, at least
     one of P's outcome equations fails in the plant's replay, no error line of the plant's replay maps to no example, and every other case's equations
     close or fail exactly as in step 5's replay (equations matched by case, checks and order). When
     one of P's outcome equations already fails in step 5's replay the footing is refused plant-not-reported, why `the
     planted case <P> already fails in the main replay`. The author's planted
     equation is reported beside it (whether it failed in step 5) and never stands in for the job's.
  7. reader-inconsistent / counts-differ: cases, agree and inside_domain are the reader's top-level figures, each a
     JSON integer of 0 or more and never true or false, each per-case kernel_closed and inside_domain true or false
     (the same form is held of the committed record in step 1, input-digest, why `the committed record's counts
     break their form`), and each must equal the count from its per-case results. Then agree_on_raise (agreeing cases whose raised is not
     null), differ (cases less agree), outside (cases less inside_domain) and distinct_inputs (cases' canonical JSON
     with id, clauses and class taken out). The same function counts the committed record; any difference refuses
     the footing with both count sets on the why line, and no entry, record or receipt is written. The entry's
     premise_standing is `in the ledger` exactly when the ledger read once at setup names the premise id.
  The receipt's inputs digests are taken once, from the job folder's checked copies (the case list, the five
  programs and, where release_file is not null, each release file; for HMAC the receipt names the interpreter's own
  module by the data file's sha256, checked in place at step 1), after step 2a's checks and before any program of the kit runs. After the plant
  generator, the kit's last program, ends, each is taken again: a copy whose path no longer holds a regular file that
  is not a link (by os.lstat), or whose sha256 differs, refuses the footing input-digest, why `a checked copy changed
  while the kit's programs ran: <its name>`, and no entry, record or receipt is written.
  8. No expected value is read from the case list: the entry lists, sorted, every top-level key of the case list but
     `cases` and every per-case key but `id`, and says the job took none of them as an expected value.

The bounds are data, the data file's bounds: an object of exactly library_run, generator, lake_build, lean_replay,
plant_generator, plant_replay, reader (seconds of wall clock) and file_bytes (the bytes of each file any child
process writes, RLIMIT_FSIZE, set in the child before it starts). The data file holds each bound and the tool holds
its ceiling: library_run, generator, plant_generator and reader 900, lake_build, lean_replay and plant_replay 3600,
file_bytes 10485760. Each bound is a JSON integer, never true or false, from 1 to its ceiling, so a data file can lower
a bound and cannot raise one; a bounds that is not an object of exactly the eight steps is the setup line
`data file: bounds is not exactly the eight steps (<the eight names>)`, and then a value outside its range is
`data file: bounds: <step> is not a whole number from 1 to <its ceiling>`. Each library-side run runs under library_run, the version query of Lean under lake_build, and each
other step under its own name. The report's bounds holds, for each of the eight, the value the run used, the data
file's value and whether a flag lowered it. A step that meets its bound refuses the footing bound-met: it never
passes and is never counted as a differing case, and its why line names the step, its seconds and its bound. A child process (each library-side run, the generator, the reader, the build, each Lean run) has met a
bound exactly when (a) it was stopped at its wall-clock bound, (b) it ended by the signal SIGXFSZ, (c) a regular file
under its working folder that was not there before it started, or whose size or modification time changed while it
ran, has a size of the file bound or more, or (d) its standard output and standard error together came to the file
bound or more; a file of exactly the bound is taken as met. A child that met a bound refuses the footing bound-met,
the why naming the step and which of (a) to (d), and nothing it wrote is read. Beside these bounds, which the report
prints, the tool holds one more limit that can decide whether an entry is written: no file it reads is nested deeper
than the depth bound (below); a file at a setup role deeper than that is a setup error, and a file a kit's program
wrote deeper than that refuses the footing. That limit is not among the bounds the report prints.

The report (--out), written where nothing stands at --out or a regular file that is not a link stands there; such a
file is replaced by a new file made beside it and renamed over it. Before that rename the tool reads the new file's
bytes back with read's own checks (below); a refusal there is the internal line with step report, exit 3. Every key is always present: form 1, tool_sha256, base_commit, library_side, bounds, compare_drops,
definitions, made_at, entries, refused (objects of rule, premise_id and seconds), not_made (objects of premise_id,
why and seconds). An entry's seconds, and each refused and not_made object's, holds each step the footing ran (among
digests, unpack, library_run_1, library_run_2, generator, lake_build, lean_replay, lean_version, reader,
plant_generator, plant_replay and total), each as its seconds to 3 decimals and the bound it ran under, null for
digests, unpack and total, which start no child.
One line per entry on standard output, then one `REFUSED <rule> <premise id>: <why>` line per refusal, `footing_remake:
R refused`, one `NOT MADE <premise id>: <why>` line per footing not made, and `footing_remake: E entries written, X
footings not made`. Every text printed that came from a file or an argument
stands on one line, in the closed code form: a character is written as it is exactly when it is in U+0020 to U+007E
and is not the backslash, or it is U+00A0 or above and its general category (unicodedata.category) is none of Cc, Cf,
Cs, Co, Cn, Zl and Zp; every other character is written as a backslash and its code point in decimal, three digits
when it is below 1000 (a line feed is \\010) and otherwise the digits between braces (\\{8232}). Every value an entry
line takes from the entry goes through the code form, the counts included; the two plant figures, which the line
counts itself, are printed as decimal integers.
The report, each record and each receipt, and the files the job itself writes under the job folder (OBSERVED.json,
plant/OBSERVED.json, LEAN.exit and BUILD.out in it, and in each run folder DRIVER.out and, for a kit whose pins is not
null, the pins file), are written beside their path and renamed once; each run folder is then renamed whole to run1
or run2. The Lean replays' outputs, LEAN.out and plant/LEAN.out, are files the tool opens as the replay's standard
output, written by the child as it runs and not renamed. The copies of the inputs are made by copying, and each child
process writes its own files. In `command` every path is written
so that it does not depend on --work or --repo: a path inside the job folder relative to it, and a path inside the
tree as `{repo}/` and its tree path (the model file passed as {lean_file} included; the reader itself is handed the
real path relative to the job folder). The Lean replay, which runs from --repo on the replay's path relative to
--repo, is written with cwd `{repo}` and the replay's path in the job folder. So two runs over the same tree, inputs
and flags whose --work differs, or whose --repo is another place holding the same commit, write reports that are
byte-equal once made_at and every seconds value are taken out; where --repo holds the same files under another
commit, base_commit differs, and where `git rev-parse HEAD` run in it gives no
commit (no git data in it or in any folder above it, among the cases), base_commit is null. Git is started by the
first of /usr/bin/git and /bin/git that is a regular file, by that path; where neither is, base_commit is null. For each entry the job writes
FOOTING-<premise id>.json and RECEIPT-<premise id>.json under --records, both beside their paths first, then both
renamed (the receipt first): when either write or either rename fails, neither new file stands. Of an older pair
already under --records, when the second rename fails, the first older file is gone (replaced, then removed) and the
second stands. A write that fails removes its .part file.
Forms read in each footing: the case list (its pin agreeing) is a UTF-8 JSON object whose cases is a list of one or
more objects, each with an id that is a text, the ids distinct, or the footing is refused input-digest, why `the case
list breaks its form`; each observed record is a UTF-8 JSON object whose observed is a list of objects, each with an
id that is a text, the ids distinct and, as a set, exactly the case list's ids, or library-side-failed, why `the
observed record breaks its form`; the reader's record is a UTF-8 JSON object whose results is a list of objects, or
reader-void.
Depth and keys given twice: every JSON file the tool reads is read by one function, read_json, with two kinds of
read beside it: the observed record, once read_json has admitted its bytes, is parsed again from the same bytes by
json.loads (at step 4 for the pins echo and the values step 5b compares, for the plant's copy and for the
receipt), and at setup scan_depth finds the depth of the
three setup files by json_depth alone (below), without read_json. read_json first finds the
file's depth by one pass over its bytes, with no recursion and no decoder (a byte `"` outside a string opens a
string and inside one closes it; inside a string a backslash makes the next byte part of the string; outside a
string `[` and `{` add one and `]` and `}` take one away; the depth is the largest value reached), and a file nested
deeper than 64 lists and objects (the depth bound) is refused before any parse, whether the decoder would read it or
not. At setup, before --work and --records are made, these are scanned, in this order: the data file; then for each
footing to be made the subject record (where it stands), the committed record and the case list; then once the
ledger premises/PREMISES.json (where it stands); and in read, the report. One of them deeper than the depth bound is
a setup error, the one line `footing_remake: setup: <role>: nested deeper than <the depth bound> lists and objects`,
the role one of `the data file`, `the subject record of footing <premise id>`, `the committed record of footing
<premise id>`, `the case list of footing <premise id>`, `the ledger` and `the report`; the line prints no byte of the
file. A file at one of those roles that stands but is not a regular file that opens and reads is not scanned and
keeps its way (the ledger's way is its setup line, below; a ledger that is a link is not scanned either and gives
that line whatever it points to). At setup the subject record, the committed record and the case list are scanned only (and
the committed record tested for its encoding, below); the subject record and the committed record are parsed at
step 1 and the case list at step 3. Just before its scan the committed record, where it stands as a regular file that opens and
reads, is admitted exactly when its bytes decode as strict UTF-8, do not begin with the byte order mark and hold no
zero byte; else the one line `footing_remake: setup: the committed record of footing <premise id>: not UTF-8 text`.
At step 1 it is read by read_json as every other role is, so the depth bound is true of every file the tool reads. During a footing, a file a kit's program wrote deeper than the depth bound refuses that footing under its
step's rule, why `<role>: nested deeper than <the depth bound> lists and objects`: the observed record of run 1 or of
run 2 library-side-failed, the reader's record reader-void, the generator's map and the plant generator's map
generator-failed; the report is written and the run goes on. Every text of every JSON file the tool reads, keys included, is held
at its read to encode as UTF-8 (a lone surrogate written as its escape does not), with that role's refusal for a
file that is not JSON, below; the data file keeps its own line, `data file: a text does not encode as UTF-8`. A key
given twice in any object, the literals NaN, Infinity and -Infinity outside a string, and a number whose
value as a float is infinite (1e999) are refused at every role, with that role's refusal for a file that is not JSON but for a key twice at the data
file and at the report, each of which has its own line for it (above and below): the subject record subject-digest,
the committed record and the case list input-digest, each
observed record library-side-failed, the reader's record reader-void, each generator's map generator-failed, the
ledger the ledger's setup line. Each of the two maps (the generator's, read after the main replay; the plant
generator's, read after the plant's replay) is admitted exactly when it is an object whose examples is a list of
objects, each holding line (a JSON integer of 1 or more, never true or false), case (a text) and checks (a text),
other keys admitted (a map with no examples is refused); a map that is not UTF-8, not JSON or not of that form
refuses that footing generator-failed, why `the generator's map breaks its form` or `the plant generator's map breaks
its form`, the report written and the run going on. The ledger premises/PREMISES.json is read once, at setup, after
the footings' setup files: nothing standing at the path (judged without following a link) names no id; a ledger that
stands is admitted exactly when it is a regular file, not a link, that opens and reads whole, no deeper than the
depth bound, UTF-8 JSON with no key twice, an object whose premises is a list of objects (an id that is no text names
nothing). A ledger that is a regular file, not a link, that opens and reads whole and is deeper than the depth bound
gives, by the depth scan, which comes first in its reading, the line for its role above, `footing_remake: setup: the
ledger: nested deeper than <the depth bound> lists and objects`; any other ledger that stands and is not admitted (a
link, whatever it points to, among them) is a setup error, the one line `footing_remake: setup: the ledger breaks its
form`. Neither line prints a byte of the file. A RecursionError that reaches the top level from any step gives the one line `footing_remake: setup: step
<step>: nested deeper than the interpreter reads (RecursionError)`, exit 2, no report written, <step> the step the
tool was in, one of setup, 1, 2, 2a, 3, 4, 5, 5a, 5b, 5c, 6, 7, 8, records, report and read. A line of a Lean replay's
output read in the error form (`:<line>:<column>: error`) whose line number or column is a run of more than
LEAN_DIGITS (640) digits, counted before any conversion, gives the one line `footing_remake: setup: step 6: a Lean
error line's line number or column is longer than 640 digits`, exit 2, no report written; the run is not printed.
A child that cannot be started refuses under its step's rule (library-side-failed, generator-failed,
lean-build-failed for the build, the replay and the version query, reader-void), why `not started: <the error's
class name>`. A job folder absent at setup that exists when its footing starts is refused job-folder.
The ways out, and no other, with no traceback. Every line the tool prints, on standard output or standard
error, is written whole as UTF-8 and flushed inside main's handlers, so the interpreter's own flush at exit has
nothing left: a write to standard output that fails, or a standard output closed at start, is the one line
`footing_remake: write failed: standard output: <the error's class name>` (`closed` for a closed one) on standard
error, exit 2, and in run no report is then renamed over --out; a write to standard error that fails, or a standard
error closed at start, is exit 2 and nothing more on either stream. Exit 0: every footing listed (or named by --only) has an entry and
nothing is refused; 1: something is refused or not made; in both, in this order, the step is set to report, the
report's bytes are made, written to a new file beside --out and read back by read's checks, every line of standard
output is printed and flushed, and then the new file is renamed over --out, the run's last act: nothing is printed
after it. An exception before that rename, of any class and the write-failed way included, removes the new file and
leaves --out as it stood, absent or the regular file that stood there, byte for byte; a failed rename is the
write-failed line naming --out, exit 2, after the summary lines were printed. Exit 2 with one line `footing_remake: setup: <why>` on standard error, before any
footing runs, with nothing written under --work, --records or --out: the data file breaks its form (a text that
does not encode as UTF-8, or {src:NAME} or {file:NAME} in an entry whose release_file is null, among them), a flag
breaks its form, --repo is not a directory, --inputs is not a readable directory, the data file cannot be opened and
read, --out is a link (to anything or to nothing: `--out is a link`), is a folder, is another kind of file that is
not a regular file (`--out is not a regular file`), lies inside --repo by real path or names a path whose folder is not a writable
folder, --work or --records lies inside --repo or is not a writable folder (or, absent, the folder that would hold
it is not), the three programs, in this order: --lean is not an absolute path (`--lean is not an absolute
path`), its real path L is not a regular file whose own name is lean (`--lean is not a regular file named lean`),
the entry named lake in L's folder, not made real, is not a regular file that is not a link (`--lean has no regular
file named lake beside it`), L lies in or under --repo, --work, --records or --inputs, the first that holds named
(`--lean lies inside <flag>`); the interpreter's record of its own path (sys.executable) is not a non-empty absolute
path whose real path is a regular file in or under none of those four (`the interpreter is not an absolute path to
a regular file outside the four folders`), tested with --lean given or not; the real path of one of the four folders
is /usr/bin or /bin or lies under one (`<flag> lies in or under a folder git is taken from`, the first of the four in
that order); then a file a footing to be made names in --inputs or
--repo exists and cannot be opened and read (an absent one stays the refusal `absent`), the subject record's path
holds something that is not a regular file, reached through any links, that opens and reads whole (a folder, a link
to nothing, a link to a folder, a file that cannot be opened or read: `footing <premise id>: the subject record is not
a readable file`), a job folder of a
footing to be made is already under --work, the committed record is not UTF-8 text (above), a file at a setup role
is nested deeper than the depth bound, or the ledger that stands breaks its form. Exit 2 with one line `footing_remake: write failed: <the path>: <the
error's class name>` when a write of the tool's own fails after setup, or when any other OSError is raised inside a
footing (the path the error names, or the job folder's when it names none): the run stops there, the records and
receipts renamed before stay whole, the pair being written is absent, and no report is renamed over --out. Exit 3 with one
line `footing_remake: internal: step <step>: <the class name>` on standard error (the step as the depth backstop
names it) when an exception of any other class reaches the top level from any step (a RecursionError keeps the
depth backstop's line and exit 2): no report is written and nothing of the footing in progress is written under
--records; records and receipts renamed for earlier footings stay. Among those: the report the run made, read back
by read's checks from the new file beside --out before it is renamed, is refused (`footing_remake: internal: step
report: ReadBackRefused`): the new file is removed and --out stays as it stood before the run, absent or the
regular file that stood there, byte for byte; records and receipts already renamed stay.

read: checks, in this order, the first fault ending it with exit 2: the file is nested no deeper than the depth
bound (else the setup line for the report, above); the file is UTF-8 JSON with no key twice in any
object (else `unknown form (not JSON)` or `unknown form (a key twice)`); the top level is an object whose form is
the JSON integer 1 (not a boolean) (else `unknown form <the form>`) and whose keys are exactly the tool's (form,
tool_sha256, base_commit, library_side, bounds, compare_drops, definitions, made_at, entries, refused, not_made)
(else `unknown form (the report's keys are not exactly the tool's)`); entries is a list (else `unknown form (no
entries list)`) and every entry's form the JSON integer 1 (else `unknown form <the form>`); every entry's digests
exactly the closed table (model, cases, driver, generator, reader, literals, commands, artefact_sha256: digests;
call_description: exactly sha256 and what, a text; release_files: one or more lists of exactly a name, a text, and a
digest; interpreter: exactly sha256 and version, a text; image null; a digest is 64 characters of 0-9a-f) (else
`entry digests <the fault>`: `digests` where it is not an object; where its keys are not exactly the table's, the
keys more or less, sorted and joined by commas; else the first key at fault, in the table's order); then refused and not_made are lists of objects of exactly their keys,
each seconds an object, and every entry is an object of exactly the keys the tool writes, premise_id a digest, node
and release texts, library_side author or tree, kind model or run, cases_from author or drawn, counts exactly the
seven count names each a JSON integer of 0 or more (never true or false), equal_to_committed true, plants a list of
objects of exactly by (job or author), case (a text) and reported (true or false) with exactly one by job,
rule10_form one of the three, seconds an object, pins null or an object of exactly sha256 (a digest) and contents
(else `unknown form (an entry breaks its form)`). Then every object of the report at every depth holds exactly the
keys the tool writes there, each value of the kind the tool writes, else `unknown form (an object breaks its form:
<its place>)`, the place of the first object found at fault, as entries[0].committed, in the code form: at the top
level tool_sha256 a digest, base_commit 40 characters of 0-9a-f or null, library_side author or tree, made_at a text
of the form YYYY-MM-DDTHH:MM:SSZ (place `the report`); bounds exactly the eight steps, each exactly value and data,
JSON integers of 1 or more, and lowered, true or false; definitions exactly the seven count names, each a text;
compare_drops a list of texts; in each entry premise_standing `in the ledger` or `proposed, not in the ledger` and
limits a list of texts (place the entry), case_file_values exactly keys (a list of texts) and words (a text),
command a list of objects of exactly cwd (a text) and argv (a list of texts), committed exactly path (a text), sha256
(a digest) and counts (the seven count names, each a JSON integer of 0 or more), pins' contents exactly sdist (a
digest) and files (an object of texts to digests); each refused object's rule and each not_made object's why a
text, and its premise_id a digest (place the object); and every seconds object, an entry's or a refused or not_made
object's, of keys among the twelve step names, each exactly seconds (a JSON number of 0 or more, never true or false)
and bound (a JSON integer of 1 or more, or null). Last, no premise id stands twice among the entries, the refused
objects and the not_made objects together, else `unknown form (a premise id twice)`. An author's planted example's
case is a text there because each map's form holds every example's case to a text (above) and the tool copies that
text into plants. When every check holds, read prints the entry lines again and exits 0. Each refusal is the line
`footing_remake: refused: ` and the words above on standard error, exit 2; `footing_remake: setup: the report is not
readable` when the file cannot be opened or read. The run's own read-back uses these same checks.

The program on the library's side:

the program on the library's side is the model author's own; this job shows the run is the same twice and reports its own planted change; it does not show that the author's program reports what the library did

Not established: that the program on the library's side reports what the library did. Work that would establish it: the tree's own program on the library's side, with the call given as data in a closed form (the unit after this one).
Not established: that the call is described in a closed form and named by its digest; no call description exists in this cut, and call_description names the author's driver. Work that would establish it: the same later unit.
Not established: for HMAC, that the checked file is the release's own; it is the interpreter's own copy of the module, and the distribution file's digest is named and not checked. Work that would establish it: the subject record of the gate unit's second part.
Not established: that the run had no network and carried no state from one run to the next beyond the inputs; the tree's footing job, run on a host with no network and no sandbox. Work that would establish it: the sandbox shape of the judge's run half.
Not established: that the kernel settled the model's side; the model's value is computed by Lean's kernel deciding each equation the author's generator wrote (`decide +kernel` in the HMAC generator, `rfl` in the Werkzeug generator and in the others as their --proof flag names it), and the tree has no record appender. Work that would establish it: a generator and a record appender of the tree's own, with the Lean kernel's check result read per equation.
Not established: that rule 10 holds for every node; it holds only in the form each node's own replay writes (rule10_form), and for `none` not at all. Work that would establish it: a miss equation for every recorded row, from a generator of the tree's own.
Not established: that only the release's own files ran on the library's side. Work that would establish it: the job's own trace of the files and lines run (rules 1 and 9).
Not established: that the cases were drawn after the model was fixed (cases_from is `author`). Work that would establish it: the job draws the cases from the described call (rule 3).
Not established: the covered-inputs share. Work that would establish it: a described input space and the count of its inputs the cases reach (rule 8).
Not established: the closed list of call shapes beyond the shapes the five nodes use. Work that would establish it: a closed list of call shapes, each with its rows (rule 12).
Not established: that the cases reach beyond the inputs the author found easy. Work that would establish it: the job draws the cases from the described call, and says when it ran the described space whole.
Not established: that the cases ran the code the model speaks of. Work that would establish it: the job's own trace, printing the lines of the callable no agreeing case ran.
Not established: that the model covers what the library did, not only what was handed to it. Work that would establish it: the same trace, counting run lines inside and outside the model's cited ranges; and handed values the job draws.
Not established: that the record and the receipt are the same wherever --work lies; the Lean output digests name the replay's path. Work that would establish it: a replay path that does not depend on --work.
Not established: that an older pair under --records stays whole when a new pair's second rename fails. Work that would establish it: both older files kept until both new ones are in place.
Not established: that a child whose write was cut at the file bound and that then removed or shortened the file met a bound. Work that would establish it: the bound watched by the job's own launcher, which sees the signal.
Not established: that a child writes nothing outside its working folder; the tool sees a met file bound only under the child's working folder and in its output. Work that would establish it: the sandbox shape of the judge's run half.
Not established: that a kit checks the release against the pins it was handed. Work that would establish it: a run of the kit on a changed copy of the release with the true pins, which must stop.
Not established: that a kit holds no other constant about the release; one kit names an outcome by a line number of a release file. Work that would establish it: the kit's read by someone who did not write it.
Not established: that the release archive the tool holds is the one its publisher published. Work that would establish it: the digest compared with the publisher's own, outside this tool.
Not established: that the cover leaves no kept failure out. Work that would establish it: the standing lists, and the count of kept failures outside the cover.
"""
import hashlib, json, os, platform, re, resource, shutil, signal, stat, subprocess, sys, sysconfig, tarfile, time, unicodedata

FORM = 1
DATA_FORM = 3
STEP_BOUNDS = ["library_run", "generator", "lake_build", "lean_replay", "plant_generator", "plant_replay", "reader",
               "file_bytes"]
CEILING = {"library_run": 900, "generator": 900, "lake_build": 3600, "lean_replay": 3600, "plant_generator": 900,
           "plant_replay": 3600, "reader": 900, "file_bytes": 10485760}
LOWER = {"--lower-library-seconds": ["library_run", "generator", "plant_generator", "reader"],
         "--lower-lean-seconds": ["lake_build", "lean_replay", "plant_replay"],
         "--lower-file-bytes": ["file_bytes"]}
BOUND_OF = {"library_run_1": "library_run", "library_run_2": "library_run", "generator": "generator",
            "lake_build": "lake_build", "lean_replay": "lean_replay", "lean_version": "lake_build", "reader": "reader",
            "plant_generator": "plant_generator", "plant_replay": "plant_replay"}
COMPARE_DROPS = []
FIXED_PATH = "/usr/bin:/bin"
GIT_FOLDERS = ("/usr/bin", "/bin")
GIT_FILES = ("/usr/bin/git", "/bin/git")
LIBRARY_SIDE = "author"
WORDS = ("the program on the library's side is the model author's own; this job shows the run is the same twice and "
         "reports its own planted change; it does not show that the author's program reports what the library did")
CALL_WHAT = ("no call description in a closed form exists in this cut; the call is built by the author's driver, "
             "named here by its digest")
HOST_WORDS = "the tree's footing job, run on a host with no network and no sandbox"
HMAC_WORDS = ("the checked file is the interpreter's own copy of the module and not the distribution file; the "
              "distribution file's digest is named and not checked")
CASE_FILE_WORDS = "the job took none of these as an expected value; expected values come only from this run's observed record"
DEFINITIONS = {
    "cases": "the reader's count of cases",
    "agree": "a case whose outcome equations all closed in the kernel",
    "agree_on_raise": "a case whose library outcome was a raise and whose equations closed",
    "differ": "cases less agree",
    "inside_domain": "a case whose domain equation closed",
    "outside": "cases less inside_domain",
    "distinct_inputs": "the distinct canonical JSON of the cases with the keys id, clauses and class taken out",
}
ENTRY_KEYS = ["premise_id", "node", "release", "model", "case_list", "record", "programs", "release_files",
              "artefact_sha256", "release_file", "unpacked_checks", "driver_args", "generator_args", "reader_args",
              "outcome_key", "rule10_form", "pins"]
PINS_NAME = re.compile(r"[A-Za-z0-9._-]+")
RUN_FOLDER_NAMES = ["driver.py", "CASES.json", "OBSERVED.json", "REPLAY-MAP.json", "DRIVER.out", "lib"]
PINS_WORDS = ("the kit's observed record repeats the digest of the pins file it read, which shows the kit read the "
              "file, not that the kit's checks use it")
# the replay's compile states both auto-bound options off: `lake env lean` hands the file no option of the lakefile's
LEAN_OPTIONS_OFF = ("-DautoImplicit=false", "-DrelaxedAutoImplicit=false")
PROGRAMS = ["driver", "generator", "reader", "literals", "commands"]
PROGRAM_FILE = {"driver": "driver.py", "generator": "replay_gen.py", "reader": "replay_read.py",
                "literals": "leanlit.py", "commands": "COMMANDS.sh"}
PLAIN = ["cases", "observed", "out", "map", "replay", "lean_output", "lean_exit", "lean_file", "lean_version",
         "commands", "driver"]
FILLS = {"driver_args": ["cases", "observed", "out", "commands", "driver"],
         "generator_args": ["cases", "observed", "map", "replay", "commands", "driver"],
         "reader_args": PLAIN}
HEX64 = re.compile(r"[0-9a-f]{64}")
FLAG = re.compile(r"--[a-z0-9-]+")
LITERAL = re.compile(r"[A-Za-z0-9.][A-Za-z0-9.-]*")
WHOLE = re.compile(r"[1-9][0-9]{0,8}")
DIGEST_FIELDS = ["model", "cases", "driver", "generator", "reader", "literals", "commands"]
DIGEST_KEYS = DIGEST_FIELDS + ["call_description", "release_files", "artefact_sha256", "interpreter", "image"]


class Setup(Exception):
    pass


STEP = ["setup"]


def at(step):
    """The step the tool is in, named by the depth backstop's line."""
    STEP[0] = step


class WriteFailed(Exception):
    def __init__(self, path, err):
        Exception.__init__(self, path)
        self.path, self.err = path, err.__class__.__name__


class StdoutFailed(Exception):
    def __init__(self, name):
        Exception.__init__(self, name)
        self.name = name


class StderrFailed(Exception):
    pass


def emit(fd, text):
    """One line written whole to a file descriptor, as UTF-8, with no buffer left behind."""
    b = (text + "\n").encode("utf-8")
    while b:
        b = b[os.write(fd, b):]


def say(text):
    """A line on standard output, written and flushed here; a failure is StdoutFailed with the error's class name."""
    try:
        emit(1, text)
    except OSError as x:
        raise StdoutFailed(x.__class__.__name__)


def warn(text):
    """A line on standard error, written and flushed here; a failure is StderrFailed."""
    try:
        emit(2, text)
    except OSError:
        raise StderrFailed()


class Refuse(Exception):
    def __init__(self, rule, why):
        Exception.__init__(self, why)
        self.rule, self.why = rule, why


CODE_OUT = frozenset(("Cc", "Cf", "Cs", "Co", "Cn", "Zl", "Zp"))


def raw_char(c):
    """A character the code form writes as it is: U+0020 to U+007E but the backslash, or U+00A0 or above whose
    general category is none of Cc, Cf, Cs, Co, Cn, Zl and Zp."""
    o = ord(c)
    if 0x20 <= o <= 0x7E:
        return c != "\\"
    return o >= 0xA0 and unicodedata.category(c) not in CODE_OUT


def code(text):
    """One line, in the closed code form: every other character as a backslash and its code point in decimal, three
    digits below 1000 (a line feed is \\010) and otherwise the digits between braces (\\{8232})."""
    return "".join(c if raw_char(c) else ("\\%03d" % ord(c) if ord(c) < 1000 else "\\{%d}" % ord(c)) for c in str(text))


def sha_bytes(b):
    return hashlib.sha256(b).hexdigest()


def sha_file(path):
    with open(path, "rb") as f:
        return sha_bytes(f.read())


def canon(v):
    return json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def write_part(path, data):
    """Write <path>.part whole; on a failure the .part file is removed and WriteFailed names the path."""
    tmp = path + ".part"
    try:
        with open(tmp, "wb") as f:
            f.write(data)
    except OSError as x:
        try:
            os.remove(tmp)
        except OSError:
            pass
        raise WriteFailed(path, x)
    return tmp


def write_whole(path, data):
    """Write beside the path, then one rename: the file is whole or absent."""
    write_pair([(path, data)])


def write_pair(items):
    """Each (path, data) written beside its path first, then each renamed: when any write or rename fails, none of
    them stands and no .part file is left."""
    done, parts = [], []
    try:
        for path, data in items:
            parts.append((write_part(path, data), path))
        for tmp, path in parts:
            try:
                os.replace(tmp, path)
            except OSError as x:
                raise WriteFailed(path, x)
            done.append(path)
    except WriteFailed:
        for tmp, path in parts:
            for q in ([tmp] + ([path] if path in done else [])):
                try:
                    os.remove(q)
                except OSError:
                    pass
        raise


def dump(v):
    return (json.dumps(v, indent=1, sort_keys=True, ensure_ascii=False) + "\n").encode("utf-8")


def inside(child, parent):
    c, p = os.path.realpath(child), os.path.realpath(parent)
    return c == p or c.startswith(p.rstrip(os.sep) + os.sep)


# ---------------------------------------------------------------- the data file's form

def check_element(fid, which, el, names):
    if not isinstance(el, str) or el == "":
        raise Setup("data file: footing %s: %s element %s: empty or not a string" % (fid, which, code(repr(el))))
    if el.startswith("--"):
        if FLAG.fullmatch(el):
            return
        raise Setup("data file: footing %s: %s element %s: a flag outside the closed form" % (fid, which, code(el)))
    if el.startswith("{"):
        m = re.fullmatch(r"\{([a-z_]+)(?::(.*))?\}", el, re.S)
        if m and m.group(2) is None and m.group(1) in PLAIN:
            if m.group(1) in FILLS[which]:
                return
            raise Setup("data file: footing %s: %s element %s: a placeholder its step does not fill" % (fid, which, code(el)))
        if m and m.group(2) is not None and m.group(1) in ("src", "file", "expect"):
            if m.group(2) in names:
                return
            raise Setup("data file: footing %s: %s element %s: a placeholder with an unknown NAME" % (fid, which, code(el)))
        raise Setup("data file: footing %s: %s element %s: an unknown placeholder" % (fid, which, code(el)))
    if LITERAL.fullmatch(el):
        return
    raise Setup("data file: footing %s: %s element %s: a literal outside the closed form" % (fid, which, code(el)))


def is_digest(v):
    return isinstance(v, str) and HEX64.fullmatch(v) is not None


def texts_encode(v):
    """True when every text in v, keys included, encodes as UTF-8 (no lone surrogate)."""
    try:
        if isinstance(v, str):
            v.encode("utf-8")
        elif isinstance(v, list):
            return all(texts_encode(x) for x in v)
        elif isinstance(v, dict):
            return all(texts_encode(k) and texts_encode(x) for k, x in v.items())
    except UnicodeEncodeError:
        return False
    return True


def check_data(d):
    if not texts_encode(d):
        raise Setup("data file: a text does not encode as UTF-8")
    if not isinstance(d, dict):
        raise Setup("data file: not a JSON object")
    if type(d.get("form")) is not int or d["form"] != DATA_FORM:
        raise Setup("data file: unknown form %s" % code(canon(d.get("form"))))
    if sorted(d) != ["bounds", "footings", "form"]:
        raise Setup("data file: the keys are not exactly form, bounds and footings")
    b = d["bounds"]
    if not isinstance(b, dict) or sorted(b) != sorted(STEP_BOUNDS):
        raise Setup("data file: bounds is not exactly the eight steps (%s)" % ", ".join(STEP_BOUNDS))
    for k in STEP_BOUNDS:
        if type(b[k]) is not int or not 1 <= b[k] <= CEILING[k]:
            raise Setup("data file: bounds: %s is not a whole number from 1 to %d" % (k, CEILING[k]))
    if not isinstance(d["footings"], list) or not d["footings"]:
        raise Setup("data file: footings is not a list of one or more")
    seen = set()
    for i, e in enumerate(d["footings"]):
        fid = "#%d" % i
        if not isinstance(e, dict) or sorted(e) != sorted(ENTRY_KEYS):
            raise Setup("data file: footing %s: the keys are not exactly the entry's keys" % fid)
        if not is_digest(e["premise_id"]):
            raise Setup("data file: footing %s: premise_id is not 64 characters of 0-9a-f" % fid)
        fid = e["premise_id"]
        if fid in seen:
            raise Setup("data file: footing %s: premise_id twice" % fid)
        seen.add(fid)
        for k in ("node", "release", "case_list", "record", "outcome_key"):
            if not isinstance(e[k], str) or not e[k]:
                raise Setup("data file: footing %s: %s is not a string" % (fid, k))
        m = e["model"]
        if not isinstance(m, dict) or sorted(m) != ["module", "path"] or not all(isinstance(m[k], str) and m[k] for k in m):
            raise Setup("data file: footing %s: model is not exactly path and module" % fid)
        if not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*", m["module"]):
            raise Setup("data file: footing %s: model module %s outside its form" % (fid, code(m["module"])))
        for p in (e["node"], e["case_list"], e["record"], m["path"]):
            if p.startswith("/") or ".." in p.split("/") or "\\" in p:
                raise Setup("data file: footing %s: path %s is not relative inside the tree" % (fid, code(p)))
        pr = e["programs"]
        if not isinstance(pr, dict) or sorted(pr) != sorted(PROGRAMS):
            raise Setup("data file: footing %s: programs is not exactly %s" % (fid, ", ".join(PROGRAMS)))
        for k in PROGRAMS:
            v = pr[k]
            if not isinstance(v, dict) or sorted(v) != ["name", "sha256"] or not is_digest(v["sha256"]) \
                    or not isinstance(v["name"], str) or not re.fullmatch(r"[A-Za-z0-9._-]+/[A-Za-z0-9._-]+", v["name"]) \
                    or ".." in v["name"].split("/") or os.path.basename(v["name"]) != PROGRAM_FILE[k]:
                raise Setup("data file: footing %s: programs %s outside its form" % (fid, k))
        rf = e["release_files"]
        if not isinstance(rf, list) or not rf:
            raise Setup("data file: footing %s: release_files is not a list of one or more" % fid)
        names = []
        for x in rf:
            if not (isinstance(x, list) and len(x) == 2 and isinstance(x[0], str) and is_digest(x[1])
                    and re.fullmatch(r"[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)?", x[0]) and ".." not in x[0].split("/")):
                raise Setup("data file: footing %s: a release_files element outside its form" % fid)
            names.append(os.path.basename(x[0]))
        if len(set(names)) != len(names):
            raise Setup("data file: footing %s: a release file name twice" % fid)
        if not is_digest(e["artefact_sha256"]):
            raise Setup("data file: footing %s: artefact_sha256 is not a digest" % fid)
        if e["release_file"] is not None:
            hit = [x for x in rf if x[0] == e["release_file"]]
            if len(hit) != 1 or hit[0][1] != e["artefact_sha256"]:
                raise Setup("data file: footing %s: release_file is not the release file whose sha256 is artefact_sha256" % fid)
        if e["release_file"] is None and not (len(rf) == 1 and rf[0][0] == "hmac.py"):
            raise Setup("data file: footing %s: release_file null outside the interpreter's own module" % fid)
        uc = e["unpacked_checks"]
        if not isinstance(uc, list) or not all(
                isinstance(x, list) and len(x) == 3 and x[0] in [y[0] for y in rf] and isinstance(x[1], str)
                and re.fullmatch(r"[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*", x[1]) and ".." not in x[1].split("/")
                and is_digest(x[2]) for x in uc):
            raise Setup("data file: footing %s: unpacked_checks outside its form" % fid)
        for k in ("driver_args", "generator_args", "reader_args"):
            if not isinstance(e[k], list):
                raise Setup("data file: footing %s: %s is not a list" % (fid, k))
            for el in e[k]:
                check_element(fid, k, el, [x[0] for x in rf])
        if e["release_file"] is None and any(isinstance(el, str) and (el.startswith("{src:") or el.startswith("{file:"))
                                             for k in ("driver_args", "generator_args", "reader_args") for el in e[k]):
            raise Setup("data file: footing %s: {src:NAME} or {file:NAME} in an entry whose release_file is null" % fid)
        if e["rule10_form"] not in ("miss-equations", "empty-default", "none"):
            raise Setup("data file: footing %s: rule10_form outside its form" % fid)
        pn = e["pins"]
        if pn is not None:
            cited = sorted(x[1] for x in uc if x[0] == e["release_file"])
            if (e["release_file"] is None or not isinstance(pn, dict) or sorted(pn) != ["archive", "echo", "file", "names"]
                    or not isinstance(pn["echo"], str) or pn["echo"] not in ("top", "environment")
                    or not all(isinstance(pn[k], str) and PINS_NAME.fullmatch(pn[k]) and pn[k] not in (".", "..")
                               for k in ("archive", "file"))
                    or not isinstance(pn["names"], dict) or sorted(pn["names"]) != cited
                    or not all(isinstance(v, str) and PINS_NAME.fullmatch(v) and v not in (".", "..") for v in pn["names"].values())):
                raise Setup("data file: footing %s: pins is not null or exactly file, archive, names and echo, names holding "
                            "exactly the cited files of the release file and echo top or environment" % fid)
            placed = set(RUN_FOLDER_NAMES) | {os.path.basename(x[0]) for x in rf}
            if pn["file"] in placed | {pn["archive"]} or pn["archive"] in placed - {e["release_file"]}:
                raise Setup("data file: footing %s: pins names a name the tool places in the run folder" % fid)
    return d


# ---------------------------------------------------------------- the forms of the case list and the observed record

NOT_JSON = object()
KEY_TWICE = object()
TOO_DEEP = object()
DEPTH = 64
DEEP_WORDS = "nested deeper than %d lists and objects" % DEPTH


class _KeyTwice(Exception):
    pass


def _pairs(ps):
    d = {}
    for k, v in ps:
        if k in d:
            raise _KeyTwice()
        d[k] = v
    return d


def json_depth(b):
    """The depth of JSON bytes by one pass over the bytes, with no recursion and no decoder: a byte `"` outside a
    string opens a string and inside one closes it; inside a string a backslash makes the next byte part of the
    string; outside a string `[` and `{` add one and `]` and `}` take one away; the depth is the largest value
    reached."""
    depth = top = 0
    in_str = esc = False
    for c in b:
        if in_str:
            if esc:
                esc = False
            elif c == 0x5C:
                esc = True
            elif c == 0x22:
                in_str = False
        elif c == 0x22:
            in_str = True
        elif c == 0x5B or c == 0x7B:
            depth += 1
            if depth > top:
                top = depth
        elif c == 0x5D or c == 0x7D:
            depth -= 1
    return top


def _no_constant(name):
    raise ValueError("the literal %s is not JSON here" % name)


def _finite(text):
    v = float(text)
    if v in (float("inf"), float("-inf")):
        raise ValueError("a number whose value as a float is infinite")
    return v


def read_json(b, texts=True):
    """The one reading of every JSON file the tool reads: TOO_DEEP when the bytes are nested deeper than DEPTH by
    json_depth, decided before any parse; then the value, with no key twice in any object (else KEY_TWICE), or
    NOT_JSON; the literals NaN, Infinity and -Infinity, and a number whose value as a float is infinite, are no JSON,
    and so is a value holding a text, a key among them, that does not encode as UTF-8 (a lone surrogate written as
    its escape). texts False leaves that last test to the caller: the data file, which has its own line for it.
    The bytes are decoded as UTF-8 first (a byte order mark is then no JSON)."""
    if json_depth(b) > DEPTH:
        return TOO_DEEP
    try:
        v = json.loads(b.decode("utf-8"), object_pairs_hook=_pairs, parse_constant=_no_constant,
                       parse_float=_finite)
        return v if not texts or texts_encode(v) else NOT_JSON
    except _KeyTwice:
        return KEY_TWICE
    except (ValueError, RecursionError):
        return NOT_JSON


def is_value(v):
    return v is not NOT_JSON and v is not KEY_TWICE and v is not TOO_DEEP


def load_json_strict(b):
    """The value of UTF-8 JSON bytes with no byte order mark and no key twice in any object; else NOT_JSON,
    KEY_TWICE or TOO_DEEP."""
    return read_json(b)


def scan_depth(path, role):
    """At setup: a file that stands as a regular file that opens and reads, nested deeper than DEPTH, is a setup
    error naming its role; any other file is left to its present way."""
    try:
        if not os.path.isfile(path):
            return
        with open(path, "rb") as f:
            b = f.read()
    except OSError:
        return
    if json_depth(b) > DEPTH:
        raise Setup("%s: %s" % (role, DEEP_WORDS))


def utf8_text(path, role):
    """At setup: a file that stands as a regular file that opens and reads is admitted exactly when its bytes decode
    as strict UTF-8, do not begin with the byte order mark and hold no zero byte; else a setup error naming its role.
    Any other file is left to its present way."""
    try:
        if not os.path.isfile(path):
            return
        with open(path, "rb") as f:
            b = f.read()
    except OSError:
        return
    try:
        b.decode("utf-8")
        ok = not b.startswith(b"\xef\xbb\xbf") and b"\x00" not in b
    except UnicodeDecodeError:
        ok = False
    if not ok:
        raise Setup("%s: not UTF-8 text" % role)


def ids_of(items):
    """The ids of a list of objects each with an id that is a text, the ids distinct; else None."""
    if not isinstance(items, list) or not all(isinstance(x, dict) and isinstance(x.get("id"), str) for x in items):
        return None
    ids = [x["id"] for x in items]
    return ids if len(set(ids)) == len(ids) else None


def form_cases(b):
    """The case list when it is a UTF-8 JSON object whose cases is a list of one or more objects, each with an id
    that is a text, the ids distinct; else None."""
    d = read_json(b)
    if not isinstance(d, dict) or not ids_of(d.get("cases")):
        return None
    return d


def form_observed(b, case_ids):
    """True when the observed record is a UTF-8 JSON object whose observed is a list of objects, each with an id
    that is a text, the ids distinct and, as a set, exactly the case list's ids."""
    d = read_json(b)
    if not isinstance(d, dict):
        return False
    ids = ids_of(d.get("observed"))
    return ids is not None and set(ids) == set(case_ids)


# ---------------------------------------------------------------- children

def child_limits(fsize):
    def go():
        resource.setrlimit(resource.RLIMIT_FSIZE, (fsize, fsize))
    return go


def file_state(root):
    """Each regular file under root (links not followed): its path, size and modification time."""
    st = {}
    for dp, ds, fs_ in os.walk(root):
        for n in fs_:
            p = os.path.join(dp, n)
            try:
                x = os.lstat(p)
            except OSError:
                continue
            if stat.S_ISREG(x.st_mode):
                st[p] = (x.st_size, x.st_mtime_ns)
    return st


def met_bound(rc, timed_out, before, cwd, fsize, out_bytes):
    """Which way a child met a bound, or None: (a) its wall-clock bound, (b) the signal SIGXFSZ, (c) a regular file
    under its working folder, new or changed while it ran, of the file bound or more, (d) its standard output and
    standard error together of the file bound or more."""
    if timed_out:
        return "(a) it was stopped at its wall-clock bound"
    if rc == -signal.SIGXFSZ:
        return "(b) it ended by the signal SIGXFSZ"
    for p, (size, mt) in sorted(file_state(cwd).items()):
        if before.get(p) != (size, mt) and size >= fsize:
            return "(c) a file it wrote under its working folder came to the file bound"
    if out_bytes >= fsize:
        return "(d) its standard output and standard error came to the file bound"
    return None


def ended(rc):
    """How a child ended, from its return code: `with exit <n>`, or `by signal <n>` for a negative code."""
    return "by signal %d" % -rc if rc < 0 else "with exit %d" % rc


def run_child(argv, cwd, seconds, fsize, env, stdout_path=None, rule="library-side-failed"):
    """Run one child; returns (exit, met_bound, output bytes). met_bound is None or the way the bound was met, and
    a child that met a bound is never read. A child that cannot be started refuses the footing under its step's
    rule, why `not started: <the error's class name>`."""
    before = file_state(cwd)
    try:
        out = open(stdout_path, "wb") if stdout_path else subprocess.PIPE
    except OSError as x:
        raise WriteFailed(stdout_path, x)
    timed_out = False
    o = b""
    try:
        try:
            p = subprocess.Popen(argv, cwd=cwd, env=env, stdout=out, stderr=subprocess.STDOUT,
                                 stdin=subprocess.DEVNULL, preexec_fn=child_limits(fsize), start_new_session=True)
        except (OSError, ValueError, subprocess.SubprocessError) as x:
            raise Refuse(rule, "not started: " + x.__class__.__name__)
        try:
            o, _ = p.communicate(timeout=seconds)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, 9)
            p.communicate()
            timed_out = True
    finally:
        if stdout_path:
            out.close()
    n = os.path.getsize(stdout_path) if stdout_path else len(o or b"")
    met = met_bound(p.returncode, timed_out, before, cwd, fsize, n)
    if timed_out:
        return None, met, b""
    return p.returncode, met, (o or b"")


# ---------------------------------------------------------------- counts

def distinct_inputs(cases):
    return len({canon({k: v for k, v in c.items() if k not in ("id", "clauses", "class")}) for c in cases})


def count_int(v):
    return type(v) is int and v >= 0


def counts_form(record):
    """True when the record's cases, agree and inside_domain are JSON integers of 0 or more (never true or false)
    and each per-case kernel_closed and inside_domain is true or false."""
    if not isinstance(record, dict) or not all(count_int(record.get(k)) for k in ("cases", "agree", "inside_domain")):
        return False
    res = record.get("results", [])
    return isinstance(res, list) and all(isinstance(x, dict) and type(x.get("kernel_closed")) is bool
                                         and type(x.get("inside_domain")) is bool for x in res)


def counts_of(record, cases):
    res = record.get("results", [])
    n, agree, ins = record.get("cases"), record.get("agree"), record.get("inside_domain")
    return {"cases": n, "agree": agree,
            "agree_on_raise": sum(1 for x in res if x.get("kernel_closed") is True and x.get("raised") is not None),
            "differ": (n - agree) if isinstance(n, int) and isinstance(agree, int) else None,
            "inside_domain": ins,
            "outside": (n - ins) if isinstance(n, int) and isinstance(ins, int) else None,
            "distinct_inputs": distinct_inputs(cases)}


# the least limit the interpreter admits for int_max_str_digits (sys.int_info.str_digits_check_threshold): a run of
# at most this many digits converts under every setting of the limit, the default of 4300 among them
LEAN_DIGITS = 640


def failed_lines(lean_out, examples):
    by_line = {e["line"] for e in examples}
    failed, stray = set(), []
    for ln in lean_out.decode("utf-8", "replace").splitlines():
        g = re.search(r":(\d+):(\d+): error", ln)
        if not g:
            continue
        if len(g.group(1)) > LEAN_DIGITS or len(g.group(2)) > LEAN_DIGITS:
            raise Setup("step %s: a Lean error line's line number or column is longer than %d digits"
                        % (STEP[0], LEAN_DIGITS))
        line = int(g.group(1))
        if line in by_line:
            failed.add(line)
        elif line + 1 in by_line:
            failed.add(line + 1)
        else:
            stray.append(ln)
    return failed, stray


def per_case_status(examples, failed):
    st, seen = {}, {}
    for e in examples:
        k = (e["case"], e["checks"])
        seen[k] = seen.get(k, 0) + 1
        st.setdefault(e["case"], []).append((e["checks"], seen[k], e["line"] not in failed))
    return st


def check_results(results, cases, by_id, ok_key):
    """Rule 5b: the results' ids, sorted, are the case list's ids, sorted (each case once, no other id, none twice),
    and each result's library value, in canonical JSON, is the observed value under outcome_key for that id. Every
    other reader record is refused expected-not-observed, the why naming the first fault."""
    case_ids = [c.get("id") for c in cases if isinstance(c, dict)]
    known = set(x for x in case_ids if isinstance(x, str))
    if not isinstance(results, list) or not results:
        raise Refuse("expected-not-observed", "the reader's record holds no result")
    seen = set()
    for i, r in enumerate(results):
        rid = r.get("id") if isinstance(r, dict) else None
        if not isinstance(rid, str):
            raise Refuse("expected-not-observed", "result %d has no id that is a text" % i)
        if rid not in known:
            raise Refuse("expected-not-observed", "result %d: id %s is not a case of the case list" % (i, code(rid)))
        if rid in seen:
            raise Refuse("expected-not-observed", "result %d: case %s is listed twice" % (i, code(rid)))
        if "library" not in r:
            raise Refuse("expected-not-observed", "result %d has no library value" % i)
        seen.add(rid)
    for cid in case_ids:
        if cid not in seen:
            raise Refuse("expected-not-observed", "case %s has no result in the reader's record" % code(cid))
    if sorted(r["id"] for r in results) != sorted(case_ids):
        raise Refuse("expected-not-observed", "the reader's results are not the case list's ids, each once")
    for r in results:
        o = by_id.get(r["id"])
        if o is None or ok_key not in o or canon(r.get("library")) != canon(o[ok_key]):
            raise Refuse("expected-not-observed", "case %s: the reader's library value is not the observed %s"
                         % (code(r["id"]), code(ok_key)))


def kind_of(v):
    """The JSON kind: null; true or false; a number (an integer or not, never true or false); a text; a list; an
    object."""
    if v is None:
        return "null"
    if isinstance(v, bool):
        return "bool"
    if isinstance(v, (int, float)):
        return "number"
    if isinstance(v, str):
        return "text"
    if isinstance(v, list):
        return "list"
    if isinstance(v, dict):
        return "object"
    return "other"


def differs(a, b):
    """Two values of one kind differ exactly when their canonical JSON differs, but for two numbers, which differ
    exactly when they are not equal as numbers (1 and 1.0 are the same value)."""
    if kind_of(a) == "number" and kind_of(b) == "number":
        return a != b
    return canon(a) != canon(b)


def choose_q(cases, by_id, ok_key):
    """Q: the first later case whose value under ok_key differs from P's (the first case's) and has the same kind,
    a list of the same length as P's."""
    pv = by_id.get(cases[0]["id"], {}).get(ok_key)
    for c in cases[1:]:
        qv = by_id.get(c["id"], {}).get(ok_key)
        if kind_of(qv) == kind_of(pv) and differs(pv, qv) and (not isinstance(pv, list) or len(pv) == len(qv)):
            return c["id"]
    return None


def pins_bytes(archive_sha, files):
    """The pins file: exactly the keys sdist and files, sdist the archive's sha256, files each given name to its
    file's sha256, keys sorted, one line feed at the end."""
    return (json.dumps({"files": dict(sorted(files.items())), "sdist": archive_sha}, sort_keys=True) + "\n").encode("utf-8")


def write_pins(folder, file_name, archive_sha, files):
    """The one function that writes a kit's pins file; it takes the digests as arguments and knows nothing of whether
    the copy they describe is the true release. Returns the pins file's sha256 and its contents."""
    for v in [archive_sha] + list(files.values()):
        if not is_digest(v):
            raise Refuse("input-digest", "a pins digest is not 64 characters of 0-9a-f")
    b = pins_bytes(archive_sha, files)
    write_whole(os.path.join(folder, file_name), b)
    return sha_bytes(b), json.loads(b)


def check_copies(folder, pinned):
    """Each copy the tool made of a pinned file, against its pin, before any child starts: input-digest when one
    differs or is absent."""
    for rel, pin in pinned:
        p = os.path.join(folder, rel)
        if not os.path.isfile(p) or sha_file(p) != pin:
            raise Refuse("input-digest", "the copy %s is not its pin's sha256" % code(rel))


def copy_changed(folder, checked):
    """The first name, in sorted order, of a checked copy that changed: its path no longer holds a regular file that
    is not a link (by os.lstat: removed, a folder, a link or another kind), or it does and its sha256 differs from the
    one taken before any program of the kit ran; None when none changed. No error of the system leaves this test."""
    for n in sorted(checked):
        p = os.path.join(folder, n)
        try:
            if not stat.S_ISREG(os.lstat(p).st_mode) or sha_file(p) != checked[n]:
                return n
        except OSError:
            return n
    return None


def set_library_side():
    return LIBRARY_SIDE


# ---------------------------------------------------------------- one footing

class Job:
    def __init__(self, a, data_sha, tool_sha):
        self.a, self.data_sha, self.tool_sha = a, data_sha, tool_sha

    def seconds_form(self):
        """Each step the footing ran: its seconds to 3 decimals and the bound it ran under (null for digests, unpack
        and total, which start no child)."""
        s = dict(self.secs)
        s.setdefault("total", time.monotonic() - self.t0)
        return {k: {"seconds": float("%.3f" % v), "bound": self.a.bounds[BOUND_OF[k]] if k in BOUND_OF else None}
                for k, v in sorted(s.items())}

    def met_why(self, step, what, way):
        return "%s met a bound: step %s, %.3f s, its bound %d s and %d bytes: %s" % (
            what, step, self.secs.get(step, 0.0), self.a.bounds[BOUND_OF[step]], self.a.bounds["file_bytes"], way)

    def fill(self, args, e, slots):
        out = []
        for el in args:
            m = re.fullmatch(r"\{([a-z_]+)(?::(.*))?\}", el, re.S)
            if not m:
                out.append(el)
            elif m.group(2) is None:
                out.append(slots[m.group(1)])
            else:
                kind, name = m.group(1), m.group(2)
                if kind == "file":
                    out.append(os.path.basename(name))
                elif kind == "expect":
                    out.append([x[1] for x in e["release_files"] if x[0] == name][0])
                else:
                    out.append(slots["src:" + name])
        return out

    def footing(self, e, report):
        a, repo = self.a, self.a.repo
        pid = e["premise_id"]
        cmds = []
        secs = self.secs = {}
        t0 = self.t0 = time.monotonic()
        fs = a.bounds["file_bytes"]
        # step 1: every digest before anything runs or is unpacked
        at("1")
        subj = os.path.join(repo, "premises", "nodes", e["node"], "SUBJECT-%s.json" % pid)
        if os.path.lexists(subj):
            sd = load_json_strict(open(subj, "rb").read())
            if not isinstance(sd, dict) or sd.get("release_sha256") != e["artefact_sha256"]:
                raise Refuse("subject-digest", "the subject record's release_sha256 is not the data file's artefact_sha256")
        pn = e["pins"]
        if pn is not None:
            ap = os.path.join(a.inputs, os.path.dirname(e["programs"]["driver"]["name"]), e["release_file"])
            if not os.path.isfile(ap) or sha_file(ap) != e["artefact_sha256"]:
                raise Refuse("pins-archive-digest", "the archive the tool holds is not the data file's artefact_sha256")
            pins_files = {pn["names"][inner]: pin for nm, inner, pin in e["unpacked_checks"] if nm == e["release_file"]}
        pins_entry = None
        rec_path = os.path.join(repo, e["record"])
        if not os.path.isfile(rec_path):
            raise Refuse("input-digest", "absent: the committed record " + e["record"])
        rec_bytes = open(rec_path, "rb").read()
        try:
            committed = read_json(rec_bytes)
            if not is_value(committed):
                raise ValueError("not JSON")
            lean_pin, cases_pin, art = committed["lean"]["sha256"], committed["cases_sha256"], committed["artefact_sha256"]
        except (ValueError, KeyError, TypeError):
            raise Refuse("input-digest", "the committed record " + e["record"] + " does not name lean.sha256, cases_sha256 and artefact_sha256")
        if not counts_form(committed):
            raise Refuse("input-digest", "the committed record's counts break their form")
        prog_paths = {}
        for k in PROGRAMS:
            p = os.path.join(a.inputs, e["programs"][k]["name"])
            if not os.path.isfile(p):
                raise Refuse("input-digest", "absent: " + e["programs"][k]["name"])
            if sha_file(p) != e["programs"][k]["sha256"]:
                raise Refuse("input-digest", "the %s %s is not the data file's sha256" % (k, e["programs"][k]["name"]))
            prog_paths[k] = p
        for path, pin, what in ((e["model"]["path"], lean_pin, "the model file"), (e["case_list"], cases_pin, "the case list")):
            p = os.path.join(repo, path)
            if not os.path.isfile(p):
                raise Refuse("input-digest", "absent: " + path)
            if sha_file(p) != pin:
                raise Refuse("input-digest", "%s %s is not the committed record's sha256" % (what, path))
        if e["artefact_sha256"] != art:
            raise Refuse("input-digest", "artefact_sha256 is not the committed record's")
        rel_paths = {}
        for name, pin in e["release_files"]:
            if e["release_file"] is None:
                p = os.path.join(sysconfig.get_paths()["stdlib"], name)
            else:
                p = os.path.join(a.inputs, os.path.dirname(e["programs"]["driver"]["name"]), name)
            if not os.path.isfile(p):
                raise Refuse("release-digest", "absent: " + os.path.basename(name))
            if sha_file(p) != pin:
                raise Refuse("release-digest", "the release file %s is not the data file's sha256" % os.path.basename(name))
            rel_paths[name] = p
        secs["digests"] = time.monotonic() - t0
        # step 2: a new job folder; unpack each archive into a folder of its own
        at("2")
        t = time.monotonic()
        job = os.path.join(a.work, pid)
        try:
            os.mkdir(job)
        except FileExistsError:
            raise Refuse("job-folder", "the job folder exists by the time its footing starts")
        except OSError as x:
            raise WriteFailed(job, x)
        slots = {}
        copies = []  # relative paths the library-side run folder holds
        for k in PROGRAMS:
            shutil.copyfile(prog_paths[k], os.path.join(job, PROGRAM_FILE[k]))
        shutil.copyfile(os.path.join(repo, e["case_list"]), os.path.join(job, "CASES.json"))
        copies += ["CASES.json", "driver.py"]
        at("2a")
        check_copies(job, [(PROGRAM_FILE[k], e["programs"][k]["sha256"]) for k in PROGRAMS] + [("CASES.json", cases_pin)])
        receipt_names = ["CASES.json"] + [PROGRAM_FILE[k] for k in PROGRAMS]
        run_pins = [("CASES.json", cases_pin), ("driver.py", e["programs"]["driver"]["sha256"])]
        if e["release_file"] is not None:
            run_pins += [(os.path.basename(n_), p_) for n_, p_ in e["release_files"]]
            run_pins += [(os.path.join("lib", os.path.basename(n_), inner), p_) for n_, inner, p_ in e["unpacked_checks"]]
        if e["release_file"] is not None:
            os.makedirs(os.path.join(job, "lib"))
            for name, pin in e["release_files"]:
                base = os.path.basename(name)
                shutil.copyfile(rel_paths[name], os.path.join(job, base))
                if sha_file(os.path.join(job, base)) != pin:
                    raise Refuse("release-digest", "the copy of %s is not the data file's sha256" % base)
                copies.append(base)
                dest = os.path.join(job, "lib", base)
                os.makedirs(dest)
                try:
                    with tarfile.open(os.path.join(job, base)) as tf:
                        tf.extractall(dest, filter="data")
                except Exception as x:
                    raise Refuse("release-digest", "%s did not unpack: %s" % (base, x.__class__.__name__))
                for dp, ds, fs_ in os.walk(dest):
                    for n in ds + fs_:
                        try:
                            n.encode("utf-8")
                        except UnicodeEncodeError:
                            raise Refuse("release-digest", "%s unpacks a member or folder name that is not UTF-8" % base)
                tops = sorted(os.listdir(dest))
                if len(tops) != 1 or not os.path.isdir(os.path.join(dest, tops[0])):
                    raise Refuse("release-digest", "%s does not unpack to one top folder" % base)
                top = os.path.join("lib", base, tops[0])
                slots["src:" + name] = top + "/src" if os.path.isdir(os.path.join(job, top, "src")) else top
            for dp, ds, fs_ in os.walk(os.path.join(job, "lib")):
                for n in ds + fs_:
                    if n == "__pycache__" or n.endswith(".pyc"):
                        raise Refuse("cached-bytecode", "a .pyc file or a __pycache__ folder lies under an unpacked folder: "
                                     + os.path.relpath(os.path.join(dp, n), job))
            for name, inner, pin in e["unpacked_checks"]:
                p = os.path.join(job, "lib", os.path.basename(name), inner)
                if not os.path.isfile(p) or sha_file(p) != pin:
                    raise Refuse("release-digest", "the unpacked file %s of %s is not its sha256" % (inner, os.path.basename(name)))
            copies.append("lib")
        secs["unpack"] = time.monotonic() - t
        if e["release_file"] is not None:
            receipt_names += [os.path.basename(x[0]) for x in e["release_files"]]
        checked = {n: sha_file(os.path.join(job, n)) for n in receipt_names}
        at("3")
        # step 3: the case list is a copy of the tree's, byte-equal
        if open(os.path.join(job, "CASES.json"), "rb").read() != open(os.path.join(repo, e["case_list"]), "rb").read():
            raise Refuse("input-digest", "the case list copy is not byte-equal to the tree's")
        cases_doc = form_cases(open(os.path.join(job, "CASES.json"), "rb").read())
        if cases_doc is None:
            raise Refuse("input-digest", "the case list breaks its form")
        cases = cases_doc["cases"]
        case_ids = [c["id"] for c in cases]
        # step 4: two fresh library-side runs in the same run folder path
        at("4")
        slots.update({"cases": "CASES.json", "observed": "OBSERVED.json", "driver": "driver.py",
                      "commands": "COMMANDS.sh"})
        env = {"PATH": FIXED_PATH, "LC_ALL": "C.UTF-8"}
        dargs = [a.python, "-I", "-S", "-B", "driver.py"] + self.fill(e["driver_args"], e, dict(slots, out="OBSERVED.json"))
        observed = []
        for n in (1, 2):
            t = time.monotonic()
            rf = os.path.join(job, "run")
            os.makedirs(rf)
            for c in copies:
                src = os.path.join(job, c)
                if os.path.isdir(src):
                    shutil.copytree(src, os.path.join(rf, c), symlinks=True)
                else:
                    shutil.copyfile(src, os.path.join(rf, c))
            check_copies(rf, run_pins)
            if pn is not None:
                held = os.path.join(rf, e["release_file"])
                if sha_file(held) != e["artefact_sha256"]:
                    raise Refuse("pins-archive-digest", "the archive the tool holds is not the data file's artefact_sha256")
                if pn["archive"] != e["release_file"]:
                    shutil.copyfile(held, os.path.join(rf, pn["archive"]))
                psha, pcont = write_pins(rf, pn["file"], e["artefact_sha256"], pins_files)
                pins_entry = {"sha256": psha, "contents": pcont}
            rc, met, out = run_child(dargs, rf, a.bounds["library_run"], fs, env)
            write_whole(os.path.join(rf, "DRIVER.out"), out)
            os.rename(rf, os.path.join(job, "run%d" % n))
            secs["library_run_%d" % n] = time.monotonic() - t
            if met:
                raise Refuse("bound-met", self.met_why("library_run_%d" % n, "library-side run %d" % n, met))
            if rc != 0:
                raise Refuse("library-side-failed", "library-side run %d exited %s" % (n, rc))
            p = os.path.join(job, "run%d" % n, "OBSERVED.json")
            if not os.path.isfile(p):
                raise Refuse("library-side-failed", "library-side run %d wrote no observed record" % n)
            ob = open(p, "rb").read()
            if json_depth(ob) > DEPTH:
                raise Refuse("library-side-failed", "the observed record of run %d: %s" % (n, DEEP_WORDS))
            if not form_observed(ob, case_ids):
                raise Refuse("library-side-failed", "the observed record breaks its form")
            observed.append(ob)
        cmds.append({"cwd": "run1 and run2", "argv": ["{python}"] + dargs[1:]})
        if observed[0] != observed[1]:
            raise Refuse("runs-differ", "the two library-side runs wrote different observed records")
        write_whole(os.path.join(job, "OBSERVED.json"), observed[0])
        obs = json.loads(observed[0])
        if pn is not None:
            place = obs if pn["echo"] == "top" else obs.get("environment")
            echoed = place.get("pins_sha256") if isinstance(place, dict) else None
            if not isinstance(echoed, str):
                raise Refuse("pins-echo", "the kit repeats no pins digest at %s"
                             % ("top level" if pn["echo"] == "top" else "environment"))
            if echoed != pins_entry["sha256"]:
                raise Refuse("pins-echo", "the kit repeats another pins digest than the one the tool wrote")
        if not a.lean:
            return ("not_made", "no Lean given")
        # step 5: generator, build, replay, reader
        at("5")
        lake = a.lake
        lenv = {"PATH": os.path.dirname(a.lean) + ":" + FIXED_PATH, "LC_ALL": "C.UTF-8"}
        rel_job = os.path.relpath(job, repo)

        def generate(sub):
            step = "plant_generator" if sub else "generator"
            t = time.monotonic()
            g = dict(slots, observed=os.path.join(sub, "OBSERVED.json") if sub else "OBSERVED.json",
                     replay=os.path.join(sub, "Replay.lean") if sub else "Replay.lean",
                     map=os.path.join(sub, "REPLAY-MAP.json") if sub else "REPLAY-MAP.json")
            argv = [a.python, "-I", "-S", "-B", "replay_gen.py"] + self.fill(e["generator_args"], e, g)
            rc, met, out = run_child(argv, job, a.bounds[step], fs, env, rule="generator-failed")
            cmds.append({"cwd": ".", "argv": ["{python}"] + argv[1:]})
            secs[step] = time.monotonic() - t
            if met:
                raise Refuse("bound-met", self.met_why(step, "the generator", met))
            if rc != 0 or not os.path.isfile(os.path.join(job, g["replay"])) or not os.path.isfile(os.path.join(job, g["map"])):
                raise Refuse("generator-failed", "the generator exited %s or wrote no replay file and map" % rc)
            return g

        def replay(g, outname, step):
            t = time.monotonic()
            argv = [lake, "env", "lean", *LEAN_OPTIONS_OFF, os.path.join(rel_job, g["replay"])]
            rc, met, _ = run_child(argv, repo, a.bounds[step], fs, lenv, os.path.join(job, outname),
                                   rule="lean-build-failed")
            cmds.append({"cwd": "{repo}", "argv": ["{lake}", "env", "lean", *LEAN_OPTIONS_OFF, g["replay"]]})
            secs[step] = time.monotonic() - t
            if met:
                raise Refuse("bound-met", self.met_why(step, "the Lean replay " + g["replay"], met))
            if rc not in (0, 1):
                raise Refuse("lean-build-failed", "the Lean replay %s ended %s" % (g["replay"], ended(rc)))
            return rc, open(os.path.join(job, outname), "rb").read()

        g = generate("")
        t = time.monotonic()
        rc, met, out = run_child([lake, "build", "+" + e["model"]["module"]], repo, a.bounds["lake_build"], fs, lenv,
                                 rule="lean-build-failed")
        write_whole(os.path.join(job, "BUILD.out"), out)
        cmds.append({"cwd": "{repo}", "argv": ["{lake}", "build", "+" + e["model"]["module"]]})
        secs["lake_build"] = time.monotonic() - t
        if met:
            raise Refuse("bound-met", self.met_why("lake_build", "lake build", met))
        if rc != 0:
            raise Refuse("lean-build-failed", "lake build +%s exited %s" % (e["model"]["module"], rc))
        lean_exit, lean_out = replay(g, "LEAN.out", "lean_replay")
        write_whole(os.path.join(job, "LEAN.exit"), b"%d\n" % lean_exit)
        t = time.monotonic()
        rc, met, vline = run_child([lake, "env", "lean", "--version"], repo, a.bounds["lake_build"], fs, lenv,
                                   rule="lean-build-failed")
        secs["lean_version"] = time.monotonic() - t
        if met:
            raise Refuse("bound-met", self.met_why("lean_version", "lean --version", met))
        if rc != 0:
            raise Refuse("lean-build-failed", "lean --version ended %s" % ended(rc))
        vline = vline.decode("utf-8", "replace").strip()
        t = time.monotonic()
        rs = dict(slots, map="REPLAY-MAP.json", replay="Replay.lean", lean_output="LEAN.out", lean_exit=str(lean_exit),
                  lean_file=os.path.relpath(os.path.join(repo, e["model"]["path"]), job), lean_version=vline,
                  out="CONFORMANCE.json")
        rargv = [a.python, "-I", "-S", "-B", "replay_read.py"] + self.fill(e["reader_args"], e, rs)
        rc, met, out = run_child(rargv, job, a.bounds["reader"], fs, env, rule="reader-void")
        placed = self.fill(e["reader_args"], e, dict(rs, lean_file="{repo}/" + e["model"]["path"]))
        cmds.append({"cwd": ".", "argv": ["{python}", "-I", "-S", "-B", "replay_read.py"] + placed})
        secs["reader"] = time.monotonic() - t
        if met:
            raise Refuse("bound-met", self.met_why("reader", "the reader", met))
        rp = os.path.join(job, "CONFORMANCE.json")
        if rc not in (0, 1) or not os.path.isfile(rp):
            raise Refuse("reader-void", "the reader exited %s and its record is not read" % rc)
        rd = read_json(open(rp, "rb").read())
        if rd is TOO_DEEP:
            raise Refuse("reader-void", "the reader's record: " + DEEP_WORDS)
        if not isinstance(rd, dict) or not isinstance(rd.get("results"), list) \
                or not all(isinstance(x, dict) for x in rd["results"]):
            raise Refuse("reader-void", "the reader's record is not a JSON object whose results is a list of objects")
        # 5a
        at("5a")
        if rd.get("void") is not False:
            raise Refuse("reader-void", "the reader's record is void: " + code(canon(rd.get("void_reasons"))))
        if rd.get("not_replayed") != []:
            raise Refuse("not-replayed", "the reader's record lists cases not replayed: " + code(canon(rd.get("not_replayed"))))
        # 5b
        at("5b")
        by_id = {o.get("id"): o for o in obs.get("observed", []) if isinstance(o, dict) and isinstance(o.get("id"), str)}
        ok_key = e["outcome_key"]
        check_results(rd.get("results"), cases, by_id, ok_key)
        # 5c
        at("5c")
        me = rd.get("miss_equations")
        is_miss = type(me) is int and me >= 1
        if not ((e["rule10_form"] == "miss-equations" and is_miss) or (e["rule10_form"] != "miss-equations" and me is None)):
            raise Refuse("rule10-form-differs", "rule10_form %s, the reader's miss_equations %s" % (e["rule10_form"], code(canon(me))))
        # step 6: the job's own planted change
        at("6")
        t = time.monotonic()
        mp = read_map(os.path.join(job, "REPLAY-MAP.json"), "the generator's map")
        examples = mp["examples"]
        f_main, stray_main = failed_lines(lean_out, examples)
        authors = [x for x in examples if x.get("checks") == "planted"]
        p_id = cases[0]["id"]
        s_main = per_case_status(examples, f_main)
        if not all(x[2] for x in s_main.get(p_id, []) if x[0].startswith("outcome")):
            raise Refuse("plant-not-reported", "the planted case %s already fails in the main replay" % code(p_id))
        q_id = choose_q(cases, by_id, ok_key)
        if q_id is None:
            raise Refuse("no-plant", "no later case whose %s differs from the first case's in value and not in kind" % code(ok_key))
        planted = json.loads(observed[0])
        for o in planted["observed"]:
            if o.get("id") == p_id:
                o[ok_key] = json.loads(canon(by_id[q_id][ok_key]))
        os.makedirs(os.path.join(job, "plant"))
        write_whole(os.path.join(job, "plant", "OBSERVED.json"), dump(planted))
        gp = generate("plant")
        _, plant_out = replay(gp, os.path.join("plant", "LEAN.out"), "plant_replay")
        pmap = read_map(os.path.join(job, gp["map"]), "the plant generator's map")
        f_plant, stray_plant = failed_lines(plant_out, pmap["examples"])
        s_plant = per_case_status(pmap["examples"], f_plant)
        p_out = [x for x in s_plant.get(p_id, []) if x[0].startswith("outcome")]
        p_fails = bool(p_out) and not all(x[2] for x in p_out)
        others = all(s_plant.get(c["id"]) == s_main.get(c["id"]) for c in cases if c["id"] != p_id)
        if not (p_fails and others and not stray_plant):
            why = []
            if not p_fails:
                why.append("the planted case %s does not fail in the plant's replay" % code(p_id))
            if not others:
                why.append("another case closes or fails otherwise than in the main replay")
            if stray_plant:
                why.append("an error line maps to no example")
            raise Refuse("plant-not-reported", "the job's planted change to case %s was not reported: %s" % (code(p_id), "; ".join(why)))
        changed = copy_changed(job, checked)
        if changed is not None:
            raise Refuse("input-digest", "a checked copy changed while the kit's programs ran: " + code(changed))
        plants = [{"by": "job", "case": p_id, "reported": True}]
        for x in authors:
            plants.append({"by": "author", "case": x.get("case"), "reported": x["line"] in f_main})
        # step 7: counts
        at("7")
        res = rd.get("results", [])
        if not counts_form(rd):
            raise Refuse("reader-inconsistent", "the reader's counts break their form")
        if not (rd.get("cases") == len(res) and rd.get("agree") == sum(1 for x in res if x.get("kernel_closed") is True)
                and rd.get("inside_domain") == sum(1 for x in res if x.get("inside_domain") is True)):
            raise Refuse("reader-inconsistent", "the reader's top-level counts are not the counts of its per-case results")
        mine = counts_of(rd, cases)
        theirs = counts_of(committed, cases)
        if mine != theirs:
            raise Refuse("counts-differ", "the job's counts %s; the committed record's %s" % (code(canon(mine)), code(canon(theirs))))
        # step 8: keys of the case list
        at("8")
        keys = sorted({k for k in cases_doc if k != "cases"} | {k for c in cases for k in c if k != "id"})
        hmac_case = e["release_file"] is None
        interp = a.python
        rel_name = (sys.implementation.name + " " + platform.python_version()) if hmac_case else e["release"]
        digests = {
            "model": lean_pin, "cases": cases_pin,
            **{k: e["programs"][k]["sha256"] for k in PROGRAMS},
            "call_description": {"sha256": e["programs"]["driver"]["sha256"], "what": CALL_WHAT},
            "release_files": [[os.path.basename(n), s] for n, s in e["release_files"]],
            "artefact_sha256": e["artefact_sha256"],
            "interpreter": {"sha256": sha_file(interp), "version": sys.version.replace("\n", " ")},
            "image": None,
        }
        limits = [WORDS, "Not established: that the call is described in a closed form and named by its digest; " + CALL_WHAT
                  + ". Work that would establish it: the tree's own program on the library's side, with the call given as data in a closed form.",
                  "Not established: that the run had no network and carried no state from one run to the next beyond the inputs; "
                  + HOST_WORDS + ". Work that would establish it: the sandbox shape of the judge's run half."]
        if pn is not None:
            limits.append("Not established: that the kit's checks use the pins file it was handed; " + PINS_WORDS
                          + ". Work that would establish it: a run of the kit on a changed copy of the release with the true pins, which must stop.")
        if hmac_case:
            limits.append("Not established: that the checked file is the release's own; " + HMAC_WORDS
                          + ". Work that would establish it: the subject record of the gate unit's second part.")
        ids = a.ledger_ids
        secs["total"] = time.monotonic() - t0
        entry = {
            "form": FORM, "premise_id": pid,
            "premise_standing": "in the ledger" if pid in ids else "proposed, not in the ledger",
            "node": e["node"], "release": rel_name, "library_side": set_library_side(), "kind": "model",
            "cases_from": "author", "digests": digests, "counts": mine,
            "committed": {"path": e["record"], "sha256": sha_bytes(rec_bytes), "counts": theirs},
            "equal_to_committed": True, "plants": plants, "rule10_form": e["rule10_form"],
            "case_file_values": {"keys": keys, "words": CASE_FILE_WORDS},
            "limits": limits, "command": cmds, "pins": pins_entry,
            "seconds": self.seconds_form(),
        }
        receipt = {
            "form": FORM, "tool_sha256": self.tool_sha,
            "inputs": sorted([[n, checked[n]] for n in receipt_names]
                             + ([["hmac.py (the interpreter's own, read in place)", e["release_files"][0][1]]] if hmac_case else [])),
            "interpreter": digests["interpreter"], "image": None,
            "observed": {n: {o.get("id"): sha_bytes(canon(o).encode("utf-8")) for o in json.loads(observed[n - 1])["observed"]}
                         for n in (1, 2)},
            "lean_outputs": {"LEAN.out": sha_bytes(lean_out), "plant/LEAN.out": sha_bytes(plant_out)},
        }
        rbytes = dump(receipt)
        record = {
            "form": FORM, "premise_id": pid, "kind": "model", "subject": "release", "library_side": entry["library_side"],
            "rule10_form": e["rule10_form"], "call_description": digests["call_description"],
            "release": {"name": e["node"] if not hmac_case else sys.implementation.name,
                        "version": e["release"] if not hmac_case else platform.python_version(),
                        "sha256": e["artefact_sha256"] if not hmac_case else e["release_files"][0][1]},
            "pinned": [[e["model"]["path"], lean_pin], [e["case_list"], cases_pin],
                       ["ci/footing/NODES.json", self.data_sha], ["ci/tools/footing_remake.py", self.tool_sha]],
            "domain": {"inside": mine["inside_domain"], "cases": mine["cases"]},
            "made_at": report["made_at"], "made_by": HOST_WORDS, "written_by": "the model's author",
            "cases_from": "author", "expected_from": "reference-at-pin",
            "observed": {"cases": mine["cases"], "agree": mine["agree"], "agree_on_raise": mine["agree_on_raise"],
                         "differ": mine["differ"], "inside_domain": mine["inside_domain"], "outside": mine["outside"],
                         "distinct_inputs": mine["distinct_inputs"], "plants": plants},
            "command": cmds, "receipt_sha256": sha_bytes(rbytes), "meaning_read": None,
        }
        at("records")
        write_pair([(os.path.join(a.records, "RECEIPT-%s.json" % pid), rbytes),
                    (os.path.join(a.records, "FOOTING-%s.json" % pid), dump(record))])
        return ("entry", entry)


def map_form(v):
    """True when a generator's map is an object whose examples is a list of objects, each holding line (a JSON
    integer of 1 or more, never true or false), case (a text) and checks (a text); other keys are admitted."""
    return (isinstance(v, dict) and isinstance(v.get("examples"), list)
            and all(isinstance(x, dict) and type(x.get("line")) is int and x["line"] >= 1
                    and isinstance(x.get("case"), str) and isinstance(x.get("checks"), str) for x in v["examples"]))


def read_map(path, role):
    """A generator's map, read by the one reading and held to its form: deeper than DEPTH, not UTF-8, not JSON, a
    key twice or outside map_form refuses the footing generator-failed, naming the role."""
    with open(path, "rb") as f:
        b = f.read()
    v = read_json(b)
    if v is TOO_DEEP:
        raise Refuse("generator-failed", "%s: %s" % (role, DEEP_WORDS))
    if not is_value(v) or not map_form(v):
        raise Refuse("generator-failed", "%s breaks its form" % role)
    return v


LEDGER_LINE = "the ledger breaks its form"


def read_ledger(path):
    """The ledger, read once at setup: nothing standing at the path (judged without following a link) names no id;
    else it must be a regular file, not a link, that opens and reads whole, no deeper than DEPTH, JSON with no key
    twice, an object whose premises is a list of objects; anything else is a setup error. The ids it names are the
    entries' ids that are texts."""
    if not os.path.lexists(path):
        return set()
    try:
        if not stat.S_ISREG(os.lstat(path).st_mode):
            raise Setup(LEDGER_LINE)
        with open(path, "rb") as f:
            b = f.read()
    except OSError:
        raise Setup(LEDGER_LINE)
    v = read_json(b)
    if v is TOO_DEEP:
        raise Setup("the ledger: " + DEEP_WORDS)
    if not is_value(v) or not isinstance(v, dict) or not isinstance(v.get("premises"), list) \
            or not all(isinstance(x, dict) for x in v["premises"]):
        raise Setup(LEDGER_LINE)
    return {x["id"] for x in v["premises"] if isinstance(x.get("id"), str)}


def entry_line(x):
    c = x["counts"]
    rep = sum(1 for p in x["plants"] if p.get("reported") is True)
    return ("footing_remake: %s %s %s kind %s; library_side %s; agree %s (on a raise %s), differ %s, outside %s, of %s cases, "
            "%s distinct inputs; plants %d of %d reported; equal to the committed record: yes"
            % (code(x["premise_id"]), code(x["node"]), code(x["release"]), code(x["kind"]), code(x["library_side"]),
               code(c["agree"]), code(c["agree_on_raise"]), code(c["differ"]), code(c["outside"]), code(c["cases"]),
               code(c["distinct_inputs"]), rep, len(x["plants"])))


# ---------------------------------------------------------------- the two modes

def parse(argv):
    if not argv or argv[0] not in ("run", "read"):
        raise Setup("the first argument is run or read")
    mode, rest = argv[0], argv[1:]
    one = {"run": ["--repo", "--inputs", "--work", "--out", "--records", "--lean"] + list(LOWER), "read": ["--report"]}[mode]
    got, only, i = {}, [], 0
    while i < len(rest):
        f = rest[i]
        if mode == "run" and f == "--only":
            i += 1
            n = 0
            while i < len(rest) and not rest[i].startswith("--"):
                only.append(rest[i])
                i += 1
                n += 1
            if n == 0:
                raise Setup("--only takes one or more ids")
            continue
        if f not in one:
            raise Setup("unknown flag %s" % code(f))
        if f in got:
            raise Setup("%s given twice" % f)
        if i + 1 >= len(rest):
            raise Setup("%s takes a value" % f)
        got[f] = rest[i + 1]
        i += 2
    need = ["--repo", "--inputs", "--work", "--out", "--records"] if mode == "run" else ["--report"]
    for f in need:
        if f not in got:
            raise Setup("%s is required" % f)
    return mode, got, only


class A:
    pass


def do_run(got, only):
    at("setup")
    a = A()
    a.repo, a.inputs, a.work, a.records, a.out = (got[k] for k in ("--repo", "--inputs", "--work", "--records", "--out"))
    a.lean = got.get("--lean")
    for f in LOWER:
        if f in got and not WHOLE.fullmatch(got[f]):
            raise Setup("%s %s: not a value of the form [1-9][0-9]{0,8}" % (f, code(got[f])))
    if not os.path.isdir(a.repo):
        raise Setup("--repo is not a directory")
    if not os.path.isdir(a.inputs) or not os.access(a.inputs, os.R_OK | os.X_OK):
        raise Setup("--inputs is not a readable directory")
    for f, p in (("--work", a.work), ("--records", a.records)):
        if inside(p, a.repo):
            raise Setup("%s lies inside --repo" % f)
        if os.path.lexists(p):
            if not os.path.isdir(p) or not os.access(p, os.W_OK | os.X_OK):
                raise Setup("%s is not a writable folder" % f)
        else:
            par = os.path.dirname(os.path.abspath(p))
            if not os.path.isdir(par) or not os.access(par, os.W_OK | os.X_OK):
                raise Setup("%s is absent and the folder that would hold it is not a writable folder" % f)
    op = os.path.dirname(os.path.abspath(a.out))
    if not os.path.isdir(op) or not os.access(op, os.W_OK | os.X_OK):
        raise Setup("--out names a path whose folder is not a writable folder")
    if os.path.islink(a.out):
        raise Setup("--out is a link")
    if os.path.isdir(a.out):
        raise Setup("--out names a folder")
    if os.path.lexists(a.out) and not stat.S_ISREG(os.lstat(a.out).st_mode):
        raise Setup("--out is not a regular file")
    if inside(a.out, a.repo):
        raise Setup("--out lies inside --repo")
    folders = (("--repo", a.repo), ("--work", a.work), ("--records", a.records), ("--inputs", a.inputs))
    a.lake = None
    if a.lean is not None:
        if not os.path.isabs(a.lean):
            raise Setup("--lean is not an absolute path")
        try:
            real = os.path.realpath(a.lean, strict=True)
        except (OSError, ValueError):
            real = None
        if real is None or not os.path.isfile(real) or os.path.basename(real) != "lean":
            raise Setup("--lean is not a regular file named lean")
        lake = os.path.join(os.path.dirname(real), "lake")
        try:
            lake_ok = stat.S_ISREG(os.lstat(lake).st_mode)
        except (OSError, ValueError):
            lake_ok = False
        if not lake_ok:
            raise Setup("--lean has no regular file named lake beside it")
        for f, p in folders:
            if inside(real, p):
                raise Setup("--lean lies inside %s" % f)
        a.lean, a.lake = real, lake
    a.python = None
    try:
        if sys.executable and os.path.isabs(sys.executable):
            a.python = os.path.realpath(sys.executable, strict=True)
    except (OSError, ValueError):
        a.python = None
    if a.python is None or not os.path.isfile(a.python) or any(inside(a.python, p) for _, p in folders):
        raise Setup("the interpreter is not an absolute path to a regular file outside the four folders")
    for f, p in folders:
        rp = os.path.realpath(p)
        if any(rp == g or rp.startswith(g + os.sep) for g in GIT_FOLDERS):
            raise Setup("%s lies in or under a folder git is taken from" % f)
    dpath = os.path.join(a.repo, "ci", "footing", "NODES.json")
    try:
        dbytes = open(dpath, "rb").read()
    except OSError:
        raise Setup("data file ci/footing/NODES.json is not readable")
    data = read_json(dbytes, texts=False)
    if data is TOO_DEEP:
        raise Setup("the data file: " + DEEP_WORDS)
    if data is NOT_JSON:
        raise Setup("data file ci/footing/NODES.json is not UTF-8 JSON with no byte order mark")
    if data is KEY_TWICE:
        raise Setup("data file ci/footing/NODES.json holds a key twice in an object")
    check_data(data)
    a.bounds = dict(data["bounds"])
    for f, ks in LOWER.items():
        if f in got:
            v = int(got[f])
            low = min(data["bounds"][k] for k in ks)
            if v > low:
                raise Setup("%s %s: larger than the lowest bound it lowers, %d" % (f, code(got[f]), low))
            for k in ks:
                a.bounds[k] = v
    ids = [x["premise_id"] for x in data["footings"]]
    want = []
    for v in only:
        if not HEX64.fullmatch(v):
            raise Setup("--only %s is not 64 characters of 0-9a-f" % code(v))
        if v not in ids:
            raise Setup("--only %s is not a premise_id of the data file" % code(v))
        if v not in want:
            want.append(v)
    todo = [x for x in data["footings"] if not want or x["premise_id"] in want]
    for x in todo:
        if os.path.lexists(os.path.join(a.work, x["premise_id"])):
            raise Setup("a job folder for %s is already under --work" % x["premise_id"])
        for q in named_files(a, x):
            if os.path.lexists(q):
                try:
                    with open(q, "rb") as f:
                        while f.read(1 << 20):
                            pass
                except OSError:
                    raise Setup("footing %s: a file it names cannot be opened and read: %s"
                                % (x["premise_id"], code(os.path.basename(q))))
        sp = os.path.join(a.repo, "premises", "nodes", x["node"], "SUBJECT-%s.json" % x["premise_id"])
        if os.path.lexists(sp):
            try:
                if not os.path.isfile(sp):
                    raise OSError("not a regular file")
                with open(sp, "rb") as f:
                    while f.read(1 << 20):
                        pass
            except OSError:
                raise Setup("footing %s: the subject record is not a readable file" % x["premise_id"])
        for q, role in ((sp, "the subject record"),
                        (os.path.join(a.repo, x["record"]), "the committed record"),
                        (os.path.join(a.repo, x["case_list"]), "the case list")):
            if role == "the committed record":
                utf8_text(q, role + " of footing " + x["premise_id"])
            scan_depth(q, role + " of footing " + x["premise_id"])
    a.ledger_ids = read_ledger(os.path.join(a.repo, "premises", "PREMISES.json"))
    for p in (a.work, a.records):
        try:
            os.makedirs(p, exist_ok=True)
        except OSError as x:
            raise WriteFailed(p, x)
    tool_sha = sha_file(os.path.abspath(__file__))
    gits = [g for g in GIT_FILES if os.path.isfile(g)]
    bc = ""
    if gits:
        try:
            bc = subprocess.run([gits[0], "-C", a.repo, "rev-parse", "HEAD"], capture_output=True, text=True,
                                env={"PATH": FIXED_PATH, "LC_ALL": "C.UTF-8"}).stdout.strip()
        except OSError:
            bc = ""
    report = {"form": FORM, "tool_sha256": tool_sha, "base_commit": bc if re.fullmatch(r"[0-9a-f]{40}", bc) else None,
              "library_side": LIBRARY_SIDE,
              "bounds": {k: {"value": a.bounds[k], "data": data["bounds"][k], "lowered": a.bounds[k] < data["bounds"][k]}
                         for k in STEP_BOUNDS},
              "compare_drops": list(COMPARE_DROPS), "definitions": DEFINITIONS,
              "made_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
              "entries": [], "refused": [], "not_made": []}
    whys = []
    job = Job(a, sha_bytes(dbytes), tool_sha)
    for e in todo:
        try:
            try:
                kind, v = job.footing(e, report)
            except WriteFailed:
                raise
            except OSError as x:
                raise WriteFailed(x.filename if isinstance(x.filename, str) else os.path.join(a.work, e["premise_id"]), x)
            if kind == "entry":
                report["entries"].append(v)
            else:
                report["not_made"].append({"premise_id": e["premise_id"], "why": v, "seconds": job.seconds_form()})
        except Refuse as r:
            report["refused"].append({"rule": r.rule, "premise_id": e["premise_id"], "seconds": job.seconds_form()})
            whys.append((r.rule, e["premise_id"], r.why))
    at("report")
    data = dump(report)
    lines = [entry_line(x) for x in report["entries"]]
    lines += ["REFUSED %s %s: %s" % (rule, pid, code(why)) for rule, pid, why in whys]
    lines.append("footing_remake: %d refused" % len(whys))
    lines += ["NOT MADE %s: %s" % (n["premise_id"], code(n["why"])) for n in report["not_made"]]
    lines.append("footing_remake: %d entries written, %d footings not made" % (len(report["entries"]), len(report["not_made"])))
    write_report(a.out, data, lines)
    return 0 if (not whys and not report["not_made"] and len(report["entries"]) == len(todo)) else 1


def named_files(a, e):
    """Every file a footing names in --inputs or --repo."""
    fs_ = [os.path.join(a.inputs, e["programs"][k]["name"]) for k in PROGRAMS]
    fs_ += [os.path.join(a.repo, p) for p in (e["record"], e["model"]["path"], e["case_list"])]
    if e["release_file"] is not None:
        fs_ += [os.path.join(a.inputs, os.path.dirname(e["programs"]["driver"]["name"]), n) for n, _ in e["release_files"]]
    return fs_


def digests_fault(d):
    if not isinstance(d, dict):
        return "digests"
    if sorted(d) != sorted(DIGEST_KEYS):
        return ",".join(sorted(set(d) ^ set(DIGEST_KEYS)))
    for k in DIGEST_FIELDS + ["artefact_sha256"]:
        if not is_digest(d[k]):
            return k
    cd = d["call_description"]
    if not isinstance(cd, dict) or sorted(cd) != ["sha256", "what"] or not is_digest(cd["sha256"]) or not isinstance(cd["what"], str):
        return "call_description"
    rf = d["release_files"]
    if not isinstance(rf, list) or not rf or not all(isinstance(x, list) and len(x) == 2 and isinstance(x[0], str) and is_digest(x[1]) for x in rf):
        return "release_files"
    it = d["interpreter"]
    if not isinstance(it, dict) or sorted(it) != ["sha256", "version"] or not is_digest(it["sha256"]) or not isinstance(it["version"], str):
        return "interpreter"
    if d["image"] is not None:
        return "image"
    return None


REPORT_KEYS = ["form", "tool_sha256", "base_commit", "library_side", "bounds", "compare_drops", "definitions",
               "made_at", "entries", "refused", "not_made"]
ENTRY_OUT_KEYS = ["form", "premise_id", "premise_standing", "node", "release", "library_side", "kind", "cases_from",
                  "digests", "counts", "committed", "equal_to_committed", "plants", "rule10_form", "case_file_values",
                  "limits", "command", "seconds", "pins"]
COUNT_NAMES = ["cases", "agree", "agree_on_raise", "differ", "inside_domain", "outside", "distinct_inputs"]


def entry_form(x):
    """True when an entry is an object of exactly the keys the tool writes, each in its closed form."""
    if not isinstance(x, dict) or sorted(x) != sorted(ENTRY_OUT_KEYS):
        return False
    c, pl = x["counts"], x["plants"]
    return (is_digest(x["premise_id"]) and isinstance(x["node"], str) and isinstance(x["release"], str)
            and x["library_side"] in ("author", "tree") and x["kind"] in ("model", "run")
            and x["cases_from"] in ("author", "drawn")
            and isinstance(c, dict) and sorted(c) == sorted(COUNT_NAMES) and all(count_int(c[k]) for k in COUNT_NAMES)
            and x["equal_to_committed"] is True
            and isinstance(pl, list) and all(isinstance(p, dict) and sorted(p) == ["by", "case", "reported"]
                                             and p["by"] in ("job", "author") and isinstance(p["case"], str)
                                             and type(p["reported"]) is bool for p in pl)
            and sum(1 for p in pl if p["by"] == "job") == 1
            and x["rule10_form"] in ("miss-equations", "empty-default", "none") and isinstance(x["seconds"], dict)
            and (x["pins"] is None or (isinstance(x["pins"], dict) and sorted(x["pins"]) == ["contents", "sha256"]
                                       and is_digest(x["pins"]["sha256"]))))


SECONDS_NAMES = ["digests", "unpack", "library_run_1", "library_run_2", "generator", "lake_build", "lean_replay",
                 "lean_version", "reader", "plant_generator", "plant_replay", "total"]
STANDING = ("in the ledger", "proposed, not in the ledger")
MADE_AT = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z")
COMMIT = re.compile(r"[0-9a-f]{40}")


def keys_are(v, keys):
    return isinstance(v, dict) and sorted(v) == sorted(keys)


def is_text_list(v):
    return isinstance(v, list) and all(isinstance(x, str) for x in v)


def is_whole(v, low):
    return type(v) is int and v >= low


def seconds_fault(s, place):
    """None when a seconds object is of the form the tool writes, else the place of the object that breaks it."""
    if not isinstance(s, dict) or not all(k in SECONDS_NAMES for k in s):
        return place
    for k in SECONDS_NAMES:
        if k in s:
            v = s[k]
            if (not keys_are(v, ["seconds", "bound"]) or type(v["seconds"]) not in (int, float) or not v["seconds"] >= 0
                    or not (v["bound"] is None or is_whole(v["bound"], 1))):
                return place + "." + k
    return None


def object_fault(r):
    """None when every object of the report, at every depth, holds exactly the keys the tool writes there, each value
    of the kind the tool writes; else the place of the first object that breaks its form, as entries[0].committed."""
    if not is_digest(r["tool_sha256"]) or not (r["base_commit"] is None or (isinstance(r["base_commit"], str)
                                                                            and COMMIT.fullmatch(r["base_commit"]))):
        return "the report"
    if r["library_side"] not in ("author", "tree") or not isinstance(r["made_at"], str) or not MADE_AT.fullmatch(r["made_at"]):
        return "the report"
    b = r["bounds"]
    if not keys_are(b, STEP_BOUNDS):
        return "bounds"
    for k in STEP_BOUNDS:
        if (not keys_are(b[k], ["value", "data", "lowered"]) or not is_whole(b[k]["value"], 1)
                or not is_whole(b[k]["data"], 1) or type(b[k]["lowered"]) is not bool):
            return "bounds." + k
    if not keys_are(r["definitions"], COUNT_NAMES) or not all(isinstance(v, str) for v in r["definitions"].values()):
        return "definitions"
    if not is_text_list(r["compare_drops"]):
        return "compare_drops"
    for i, x in enumerate(r["entries"]):
        p = "entries[%d]" % i
        if x["premise_standing"] not in STANDING or not is_text_list(x["limits"]):
            return p
        cf = x["case_file_values"]
        if not keys_are(cf, ["keys", "words"]) or not is_text_list(cf["keys"]) or not isinstance(cf["words"], str):
            return p + ".case_file_values"
        if not isinstance(x["command"], list):
            return p + ".command"
        for j, c in enumerate(x["command"]):
            if not keys_are(c, ["cwd", "argv"]) or not isinstance(c["cwd"], str) or not is_text_list(c["argv"]):
                return p + ".command[%d]" % j
        cm = x["committed"]
        if not keys_are(cm, ["path", "sha256", "counts"]) or not isinstance(cm["path"], str) or not is_digest(cm["sha256"]):
            return p + ".committed"
        if not keys_are(cm["counts"], COUNT_NAMES) or not all(count_int(cm["counts"][k]) for k in COUNT_NAMES):
            return p + ".committed.counts"
        sf = seconds_fault(x["seconds"], p + ".seconds")
        if sf:
            return sf
        pn = x["pins"]
        if pn is not None:
            ct = pn["contents"]
            if (not keys_are(ct, ["sdist", "files"]) or not is_digest(ct["sdist"]) or not isinstance(ct["files"], dict)
                    or not all(isinstance(k, str) and is_digest(v) for k, v in ct["files"].items())):
                return p + ".pins.contents"
    for name in ("refused", "not_made"):
        for i, y in enumerate(r[name]):
            p = "%s[%d]" % (name, i)
            if not is_digest(y["premise_id"]) or not isinstance(y["rule" if name == "refused" else "why"], str):
                return p
            sf = seconds_fault(y["seconds"], p + ".seconds")
            if sf:
                return sf
    return None


def report_fault(raw):
    """read's checks over a report's bytes, in their order. Returns (None, the report) when it is admitted, else
    (2, the line) for a refusal, or raises Setup for the report nested deeper than the depth bound."""
    r = load_json_strict(raw)
    if r is TOO_DEEP:
        raise Setup("the report: " + DEEP_WORDS)
    if r is NOT_JSON or r is KEY_TWICE:
        return 2, "footing_remake: refused: unknown form (%s)" % ("not JSON" if r is NOT_JSON else "a key twice")
    f = r.get("form", "(missing)") if isinstance(r, dict) else "(not an object)"
    if type(f) is not int or f != FORM:
        return 2, "footing_remake: refused: unknown form %s" % code(canon(f) if f not in ("(missing)", "(not an object)") else f)
    if sorted(r) != sorted(REPORT_KEYS):
        return 2, "footing_remake: refused: unknown form (the report's keys are not exactly the tool's)"
    ents = r.get("entries")
    if not isinstance(ents, list):
        return 2, "footing_remake: refused: unknown form (no entries list)"
    for x in ents:
        ef = x.get("form", "(missing)") if isinstance(x, dict) else "(not an object)"
        if type(ef) is not int or ef != FORM:
            return 2, "footing_remake: refused: unknown form %s" % code(canon(ef) if ef not in ("(missing)", "(not an object)") else ef)
    for x in ents:
        fault = digests_fault(x.get("digests"))
        if fault:
            return 2, "footing_remake: refused: entry digests %s" % code(fault)
    lists_ok = (isinstance(r["refused"], list) and all(isinstance(y, dict) and sorted(y) == ["premise_id", "rule", "seconds"]
                                                       and isinstance(y["seconds"], dict) for y in r["refused"])
                and isinstance(r["not_made"], list) and all(isinstance(y, dict) and sorted(y) == ["premise_id", "seconds", "why"]
                                                            and isinstance(y["seconds"], dict) for y in r["not_made"]))
    if not lists_ok or not all(entry_form(x) for x in ents):
        return 2, "footing_remake: refused: unknown form (an entry breaks its form)"
    place = object_fault(r)
    if place:
        return 2, "footing_remake: refused: unknown form (an object breaks its form: %s)" % code(place)
    pids = [x["premise_id"] for x in ents] + [y["premise_id"] for y in r["refused"]] + [y["premise_id"] for y in r["not_made"]]
    if len(set(pids)) != len(pids):
        return 2, "footing_remake: refused: unknown form (a premise id twice)"
    return None, r


class ReadBackRefused(Exception):
    pass


def write_report(path, data, lines):
    """The report written beside --out and read back from that new file's bytes by read's own checks; then every line
    of standard output printed and flushed; then the one rename over --out, the run's last act. An exception before
    the rename, a refused read-back (ReadBackRefused) among them, removes the new file and leaves --out as it stood.
    The step is report throughout."""
    at("report")
    tmp = write_part(path, data)
    try:
        try:
            with open(tmp, "rb") as f:
                back = f.read()
        except OSError as x:
            raise WriteFailed(path, x)
        try:
            fault = report_fault(back)[0]
        except Setup:
            fault = 2
        if fault is not None:
            raise ReadBackRefused()
        for ln in lines:
            say(ln)
        try:
            os.replace(tmp, path)
        except OSError as x:
            raise WriteFailed(path, x)
    except BaseException:
        try:
            os.remove(tmp)
        except OSError:
            pass
        raise


def do_read(got):
    at("read")
    try:
        with open(got["--report"], "rb") as f:
            raw = f.read()
    except OSError:
        raise Setup("the report is not readable")
    fault, r = report_fault(raw)
    if fault is not None:
        warn(r)
        return fault
    for x in r["entries"]:
        say(entry_line(x))
    return 0


def main(argv):
    """Every line is written and flushed here or in a function main calls, inside these handlers; a closed standard
    error at start, or a failed write to it, ends with exit 2 and nothing more."""
    try:
        os.fstat(2)
    except OSError:
        return 2
    try:
        try:
            try:
                os.fstat(1)
            except OSError:
                raise StdoutFailed("closed")
            mode, got, only = parse(argv)
            return do_run(got, only) if mode == "run" else do_read(got)
        except StderrFailed:
            return 2
        except StdoutFailed as x:
            warn("footing_remake: write failed: standard output: %s" % x.name)
            return 2
        except Setup as s:
            warn("footing_remake: setup: %s" % s)
            return 2
        except WriteFailed as w:
            warn("footing_remake: write failed: %s: %s" % (code(w.path), w.err))
            return 2
        except RecursionError:
            warn("footing_remake: setup: step %s: nested deeper than the interpreter reads (RecursionError)" % STEP[0])
            return 2
        except BaseException as x:
            warn("footing_remake: internal: step %s: %s" % (STEP[0], x.__class__.__name__))
            return 3
    except StderrFailed:
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
