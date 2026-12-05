#!/usr/bin/env python3
"""The run half of the judge of Lean exports: it runs the sandbox isolation probes, makes the reference export, builds the tree under
judgement inside the sandbox, exports each group, runs the listing program and the six checkers inside the sandbox,
calls the data half (ci/tools/lean_judge.py) on every export, and writes one report.

    python3.14 -I -B ci/tools/lean_judge_run.py run    --release BIN --tree-archive TREE.tar --lakefile LAKEFILE.toml
                      --pins JUDGE.json --checkers CHECKERS.json --listing-program ExportListing.lean.txt
                      --allowed ALLOWED.json --base SHA --head SHA --work DIR --out REPORT.json [--group NAME]
                      [--jobs N]
    python3.14 -I -B ci/tools/lean_judge_run.py prove  --release BIN --work DIR [--out REPORT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py judge  --release BIN --export E --reference B --pins JUDGE.json
                      --checkers CHECKERS.json --listing-program ExportListing.lean.txt --allowed ALLOWED.json
                      --work DIR --out REPORT.json [--jobs N]
    python3.14 -I -B ci/tools/lean_judge_run.py agree  --report R1.json --report R2.json ... [--out OUT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py check-pins --checkers CHECKERS.json [--out OUT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py result --checkers CHECKERS.json --result RESULT.json [--out OUT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py statements --pins JUDGE.json --export A --other B [--out OUT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py places [--out OUT.json]
    python3.14 -I -B ci/tools/lean_judge_run.py build  --release BIN --tree-archive TREE.tar --head SHA --work DIR
                      --out REPORT.json --module NAME [--module NAME ...] --seconds N --memory-mb N

The modes agree, check-pins, result, statements and places start no process. The data half is ci/tools/lean_judge.py
beside this file: it is run as a process for its modes, and its reader is imported from that file for the statement
digests (never from the tree under judgement). Not established by a row: that those five modes start no process, and
that the data half is the file beside this one. Work that would establish it: a list of the places mode of each call
that starts a process and of each import of the data half, by enclosing function.
An option whose value is a path (--release, --tree-archive, --lakefile, --pins, --checkers, --listing-program,
--allowed, --work, --out, --export, --reference, --other, --result, --spec and each --report), given an empty value,
is a setup line that names the option and never a value, exit 2, before a file the command line names is read,
anything is written or a process is started (the data half beside this file is read when the module loads, before
the command line is). The parser keeps each value it takes for such an option, in any position, in the = form or
under a prefix of the option it takes, whether or not a later value replaces it, with or without a mode word, and
whether -h stands before it or after it; where two or more are given an empty value, the line names the first in this
tool's own order of options (PATH_OPTIONS). A command line on which the parser stops before it takes the empty value
(a word in the mode's place that is no mode, standing before the empty value, among them) reads as it does with no
empty value: the command line's own line, or the help text where -h stands before that point. Shown by rows for
--out: lean_judge_run/agree-out-empty-value, lean_judge_run/agree-out-empty-then-path and
lean_judge_run/out-empty-no-mode-word-help. Not established by a row: the other fourteen path options, the = and
prefix forms, -h standing before an empty value, and -h beside an empty value with a mode word. Work that would
establish it: a view for each.

Not established by a row or a run of this change: steps 1 to 8 below. Work that would establish it: a run of the run
mode with the release and the sandbox.
Not established: that the run mode writes the two keys path with the places it wrote; the run mode's steps are shown
by no row. Work that would establish it: the run mode's first run on a host, whose report is read for the two keys
against a listing of its work folder.
The steps of `run`, in order:
  1. The release. BIN must hold lake, leanexport, lean and each checker CHECKERS.json names (release-missing). Its
     path and `lean --version` are printed and taken as given; holding the archive to its sha256 is the caller's step.
  2. The sandbox isolation checks run before the tree is built. Inside the build shape, with an empty directory as the project,
     this file's own probe tries writes outside the build directory, a TCP connection to a port this process listens
     on outside (on loopback and on the machine's own addresses), a connection to the container
     service's sockets, and becoming the superuser. Afterwards it looks from outside for every file it tried to write.
     A write that reaches the machine outside the build directory (sandbox-write), a connection made
     (sandbox-network), a socket that answers (sandbox-socket), or the superuser's id or any capability
     (sandbox-superuser) refuses, as does a sandbox that cannot start (sandbox-start); nothing is then built. A proof
     that cannot be made is sandbox-start too: when no listener can be bound on any of the machine's addresses, no
     network try can be made, the probe is not started and nothing is built. For each container service socket the
     report says whether it exists outside the build shape, so that a socket absent from the machine is not read as
     one the sandbox closed.
  3. The reference export B, made fresh: the release's leanexport on Init alone, in an empty directory, the release's
     bin first on PATH (reference-failed when it fails), read by the data half's reader and held by the data half's
     own pin-reference check to the pins' sha256, byte count, constant count and anchor theorem (reference-pin);
     the report gives B's place under the work folder, beside its sha256 once that is taken.
  4. The groups, by the data half's groups mode over the tree, extracted fresh from TREE.tar (an archive of git
     objects: `git archive <head>`, whose commit header must be --head), with the base's lakefile (groups-failed).
     --base names the commit whose tools and pins run; the report names both. The groups come from the lakefile
     given (the base's), while the build in step 5 reads the lakefile in the tree archive; this tool does not compare
     the two. Once the groups are read, a module name that is empty or holds a character outside ASCII letters,
     digits, underscore and full stop refuses (groups-failed) before any name is printed or handed on, and so does a
     group list that holds no module at all. Every name handed to the exporter begins with a root name of the base's
     lakefile (the data half walks those roots only), so none can be read as an option.
  5. The tree is built inside the build shape only: the extracted copy read-only, its .lake the only writable path,
     no network (build-failed). The release's dependency-resolve step is never run, and lake is never started
     outside the sandbox in a directory holding a file of the tree.
  6. One export E per group, inside the build shape with the build directory read-only and nothing writable, its
     standard output into a file outside (export-failed). Its sha256 and size are printed, and the report gives
     its place under the work folder beside its sha256; a size above the pins'
     max_export_bytes refuses (export-too-large). Nothing of the build directory is used after this step.
  7. On each E, as files: the data half's reader takes the statement digests; the listing program runs inside the
     build shape with E read-only and nothing writable, its standard output into a file outside (listing-failed);
     then the data half's scan with the listing's last line, cross, pin against B and axioms with ALLOWED.json, each
     refusal of it relayed (judge-scan, judge-cross, judge-pin, judge-axioms).
  8. The six checkers of CHECKERS.json, each fed E by this file, each inside the build shape with E read-only and one
     scratch directory writable; nanoda with one thread and no stack limit for its own process alone. A checker
     accepts only by exit 0 (checker-exit); its time limit (checker-time) and memory limit (checker-memory) are
     numbers in CHECKERS.json. The release's comparator runs against B with the anchor theorem and the allowed
     axioms, started outside the sandbox in an empty directory of its own (comparator-refused, also when its peak
     memory is above the memory limit CHECKERS.json pins for it, judged as the checkers' is); by the release's
     source (Lake/CLI/Check.lean, runComparator) with both exports given it builds nothing, resolves nothing, reads
     both exports itself and starts `leanchecker --silent --from-export E` inside its own bwrap sandbox.
  9. One file: before each use from step 7 on, E's sha256 is read again and must be the one step 6 printed
     (export-changed); not established by a row or a run of this change, as steps 1 to 8.
     The agree mode reads one report per group, as split jobs write them, and refuses unless
     each names the same base and the same group list, and the groups have one sha256 each (reports-disagree).
     It reads reports of the run mode: before anything is compared, printed or written, each report must hold base
     a text, groups a list of groups each exactly a name and its list of module names (each name `large` or of the
     closed module form of step 4), and, when present, judged a list of entries each with such a group and an export
     whose sha256 is 64 lower-case hexadecimal characters, exports an object of such names to entries with such a
     sha256, and count an integer not below 0; anything else the reader admits, a key present and null among it, is
     a setup line that names the report's file and the field, before a byte is written, so a report of a mode that leaves base and
     groups null (the judge mode among them) is a setup line. count has no upper bound: when --out is given, a sum of
     the reports' counts of more digits than the writer writes is a setup line in this tool's own words (cannot
     write ...), exit 2, nothing written and the standing report as it was. Shown by rows for base, groups and
     judged (lean_judge_run/agree-base-nested-list, lean_judge_run/agree-group-name-outside-form,
     lean_judge_run/agree-sha256-upper-case) and for the sum (lean_judge_run/agree-count-sum-too-long). A report
     whose count is a number that is not finite is refused by the reader before the form is read
     (lean_judge_run/agree-count-not-finite-read). Not established by a row: exports, count, a key present and null,
     and a report of the judge mode. Work that would establish it: a row for each. Not established by a row: with no --out
     the sum is written nowhere, so that line never comes and the run ends as the comparison says. Work that would
     establish it: a view of the agree mode without --out that the row runner can read.
     A report holding an integer of more digits than the reader reads is a setup line (cannot read ...), with or
     without --out. The form admits, each a pass when the reports agree: a group name made only
     of full stops, one group named twice in a report's groups, and an empty base. Not established by a row: the two
     sentences before this one. Work that would establish it: a row of the agree mode for each, with a report
     holding such an integer, and reports holding each admitted form.
     Not established: a bound on the size of a report the agree mode reads; each is read whole into memory. Work that
     would establish it: a bound on the file's size, held before the read.
 10. The report: one JSON file, whose reference entry (from step 3 on) and each entry of exports hold path, the
     file's place relative to the work folder with forward slashes; one line `REFUSED <rule> <what>` per refusal; one
     summary line. The ways out of this
     file that its syntax tree can list are those of the forms the places mode tests (tree_places): a return in the
     top-level main or run_main; an attribute exit of a name bound by import sys (or import sys as a name) and an
     attribute _exit of a name bound by import os (or import os as a name), called or not; from sys import exit and
     from os import _exit, listed at the import, whatever name they bind; a loaded bare name exit or quit; and a
     raise whose exception is the name SystemExit or a call of that name. The places mode lists them (exits), and
     lists apart the calls that can end a process and are not among them (os.kill, os.killpg, signal.raise_signal,
     os.abort, an os.exec function), here one os.kill, of a child (enders). An exception that leaves main uncaught is
     a way out the syntax tree cannot list and that no row shows. Not established: a way out, a run-time form or a
     pins read of this file in a form outside those listed (a name
     bound by assignment to SystemExit or to an exit function, an attribute of the builtins module, getattr of sys or
     os, a bare import_module after a from-import, a function handed on as a value; a read_json that stands before the
     load_pins in the text but not on the path the run takes). Work that would establish it: a rule of the places mode
     that refuses every reference to these names outside the forms it lists, and one function that makes both reads of
     the pins file. Of the exits listed, main returns 0 when nothing is
     refused, 1 when something is, and 2 for an input it cannot read or use and for a line it cannot write to standard
     output (one line on standard error, `lean_judge_run <mode>: ...`, or `lean_judge_run: ...` for the command line
     and the help text of -h): shown by rows of the agree, check-pins, result, statements and places modes. Not
     established: those exits in the run, judge and prove modes, and in the inner mode. Work that would establish it: those
     modes run
     with the release and the sandbox. A line that cannot be written to standard output ends the run exit 2 whatever
     refusals stood, with the one line `lean_judge_run <mode>: cannot write standard output (<reason>)`. The reason is
     closed only from the start check (stdout_open), when it finds descriptor 1 not open or the interpreter with no
     standard output object, and no fault was kept before it (the first fault kept is the one given); it runs once
     the command
     line is read and, with -h, before the help text is written, so before a process is started, a file the command
     line names is read or anything is written. For a fault at a write the reason is the operating system's short
     words for that write's error number (os.strerror) and nothing else. Shown by runs, not by a row, in the agree and
     statements modes and for -h. Not established by a row: an unwritable or a closed standard output. Work that would
     establish it: a row runner that can hand a row a closed or a full standard output, which is a unit of the row
     runner and not of this change. A fault before the report's write leaves no report and no new file; a fault at
     the summary line, after the write, leaves the report as written, whole, and the exit is still 2: shown by runs
     of the agree mode, not by a row. A report is evidence only beside exit 0 or 1 of the run that wrote it. It is a
     rule for whoever reads the report; no row of this tool shows it. Every line goes to its stream through one
     function, write_stream, by os.write, never through the interpreter's own buffers of the two streams, so the
     interpreter's flush as it ends has nothing to write and changes neither the exit nor the lines: the places mode
     lists each call of print, of a write on sys.stdout or sys.stderr or their buffer, and of os.write outside
     write_stream (stream_writes_outside, each a refusal), and it counts those forms and no other.
     Not established by a row or by a run of the run mode: a line a worker thread cannot write ends the run the same
     way (the first fault kept, every process this tool started stopped, no job started after it, the one line naming
     that fault). Work that would establish it: a run of the run mode with the release and the sandbox, its standard
     output full. A setup line and the interrupt's line go to standard error and nowhere else; when standard error is
     closed or a write to it fails, that line and every later one are dropped, never sent to standard output, and the
     exit is still 2: shown by runs of the statements mode with standard error closed and on /dev/full, not by a row.
     Not established by a row: an unwritable standard error. Work that would establish it: a row runner that can hand
     a row one.
     Not established: an end to a run whose standard output is a pipe its reader never reads; the write waits for the
     reader and nothing in this tool bounds the wait (an interrupt ends a run whose main thread waits there, with its
     line and exit 2, and the line being written may then stand cut on standard output). Work that would establish it:
     a bound on the wait of each write. The summary line of run, judge and agree says how many groups were judged
     (agree: compared): shown by the row lean_judge_run/agree-no-group-named for agree; not established by a row for
     run and judge, as steps 1 to 8. The report is written as ASCII-only JSON (a character outside ASCII, a lone
     surrogate
     among them, is written in its \\u code form, which a JSON reader reads back as the same text); any fault at its
     write before the rename is a setup line and exit 2. A number that is not finite is never written:
     write_report refuses it with a setup line (cannot write ...), exit 2, and nothing is written. Not established by
     a row: that refusal, which no input reaches today. Work that would establish it: a mode that copies a figure into
     the report, and its row. The report is written to a new file beside its path, named as the
     report's file with `.new` added, made by exclusive creation, and moved onto the path by one rename, so the path
     holds a whole report or the one that stood there; on a fault the new file this run made is removed (a setup
     line says so when it cannot be). The creation, the write and the rename are one guarded block: after a rename
     that was made, a fault says nothing of the write and removes nothing (the path holds the new report, whole; a
     keyboard interrupt then ends in its own line), and a keyboard interrupt in the instant after the new file is made
     and before this run holds its descriptor leaves that file as it is and ends in a setup line that names it. A
     standing report is replaced by the new file, never written into, so its mode becomes the new file's, and a path
     that is a link is replaced by a file while the link's target is left as it was. A report in a directory this
     run cannot write cannot be replaced: the new file cannot be made, a setup line, and the report stands. The
     writer itself holds no depth: it is the agree mode's form that stands in the way of a nested value, so a later
     mode that copies a nested value into the report must hold its own form.
     Not established: a depth bound on what the writer writes. Work that would establish it: a depth bound in the
     writer. A file already standing at the new file's name is a setup line that names it and is left as it is, at
     the cost that a file left at that name stops each later write to that report's path with a setup line until it
     is removed (a row plants one such write).
     A row shows a write that cannot begin (a file standing at the new file's name); a fault
     after the first byte was shown once, by a reading under the shell's file-size limit, and by no row. Not
     established by a row: the rest of this paragraph (the removal of the new file on a fault, the guarded block and
     an interrupt within it, the mode and the link of a replaced report, a directory this run cannot write). Work
     that would establish it: a row for each, with a row runner that can fault a write after its first byte. A keyboard
     interrupt stops every process this tool started and ends in one setup line and exit 2. Not established by a row:
     that line and exit in any mode. Work that would establish it: a row runner that can interrupt a row.
 11. Every line this tool prints through emit (a refusal line, a setup line, the summary and every other line it
     says) goes through one function, one_line, once; the places mode lists the callers of write_stream (writers:
     emit, say_json and the help text's write), and the lines that do not go through emit are the two named below.
     Each line through emit stands on one line of printable ASCII: each character from U+0020
     to U+007E but the backslash as it is, the backslash as two backslashes, and every other character (each control
     character below U+0020, U+007F, U+0085, U+2028 and U+2029, a lone surrogate, and every other character outside
     ASCII) as a backslash, u and four lower-case hexadecimal digits, or, above U+FFFF, a backslash, capital U and
     eight. Read from the left, each backslash of a printed line begins one of those three forms, so a text holding a
     backslash, u and four digits prints as two backslashes, u and the digits, never as a character's code form.
     What is stored does not change: a printed line and the report's text differ in exactly those characters. A
     text a line holds as JSON (a name of the pins file, a module name of the groups report, a name the statements
     mode prints as its parts) goes through one_line with the rest of its line, so each backslash it holds prints as
     two. The one line the driver's inner mode (mode_probe) prints to standard output is JSON and not in that
     printed form, which would
     double each backslash of the JSON this tool reads back: json.dumps writes every character outside U+0020 to
     U+007E as a JSON escape (a backslash and a letter, or a backslash, u and four hexadecimal digits), so the line
     is printable ASCII on one line, and it goes to standard output through write_stream, with the fault handling
     of step 10. Not established by a row: that line's form. Work that would establish it: a row of the inner mode
     inside the build shape; a direct call of json.dumps over every code point is the evidence for its escapes. The
     help text -h prints is argparse's own, several lines, made with argparse's colour off, so each of its bytes is
     printable ASCII or a line feed whatever the environment (shown by runs with no colour variable, FORCE_COLOR,
     PYTHON_COLORS and NO_COLOR set, and on a pseudo-terminal; not by a row, since a view cannot set a tool's
     environment), holding no text of a file or an argument, and not in the printed form either; it too goes to
     standard output through write_stream, after the start check.
Not established by a row: every process is started from a list of arguments, never through a shell (start holds its
argument to a list of texts and gives no shell keyword), and no argument is built from the text of a file of the tree
(paths are the caller's or this file's). Work that would
establish it: a list of the places mode of each call that starts a process, its first argument and any shell keyword,
and a reading of where each argument comes from.

The judge mode judges one export as steps 7 and 8 do, against the reference B given; it proves no sandbox (not
established by a row or a run, as steps 7 and 8). Not
established: that only the run, prove and build modes prove a sandbox. Work that would establish it: a list of the
places mode of each call of step_prove, by enclosing function.

The build mode builds the modules given of a tree inside the build shape and judges nothing. Its steps are the run
mode's own functions: step 1 for lake and lean alone (release-missing); step 2 whole, after whose refusal nothing is
built; step 4's copy of the tree out of TREE.tar, whose commit header must be --head; then, for each --module in the
order given, the tree's .lake removed where it stands and one build of that module alone as step 5 builds the tree,
with the build tool's target + and the module's name, its output into a file of the work folder named by the
module's place in the list. Each build is stopped, with every process found under it by parent links at that
reading, once its seconds pass --seconds or
its peak memory in MB (read as start reads every peak: the largest VmHWM of the process and its descendants, every
0.2 s) passes --memory-mb; where both pass at one reading the report names the clock. A bound that stops one build
does not stop the mode. Nothing is exported, no checker or comparator is started, no reference is made and the data
half is not called. The mode takes --release, --tree-archive, --head, --work, --out, --module (once per name),
--seconds and --memory-mb, and no other option but -h, which prints the help text and ends 0 (an empty path value on
the line is refused first). The last three are taken with an equals sign wherever they stand on the mode's line. Not
established: how one of the three is read where it is written as two words before the mode word. Work that would
establish it: a statement of the driver's two readings of a command line as one rule, with a row for each case of it.
Another option given, no --module, a --module outside the closed module form of step 4, one --module given twice
(the same text), and a
bound whose value (the last one given, where it is given more than once) is not one or more ASCII digits whose first
is not the digit zero, or has more digits than the interpreter converts, are each a setup line, in that order, before
the required options are read and so before anything is read, written or started; with the mode word first, no line
holds a refused module name. The report holds release and
sandbox as the run mode's, and built: one entry per module in the order given, its module, built (true only for an
exit 0 with no bound passed), exit, seconds, memory_mb and stopped_by (seconds, memory or null). A module that does
not build is an entry and no refusal: the refusals of this mode are the release's and the sandbox's alone. It prints
one line for each module, with its name, whether it built and its seconds.
What this mode says of a module is a hint and evidence of nothing: a module that built here was read by no checker.
A caller that needs evidence hands the tree to the run mode.
Not established: every step of the build mode past its setup lines (the release, the sandbox, the tree archive, the
builds and their target form, the bounds, the report, and the exits 0 and 1); no row shows them, as no row shows the
run mode's steps. Work that would establish it: one standalone run on a machine where the release stands, over a small
tree of the toy model with two statement files, one that builds and one true statement under a proof text that does
not close it, with its report read against this paragraph.
Not established: that a build inside the shape reads nothing of the machine it should not; the sandbox proof tries
writes, connections, the container service's sockets and the superuser, and does not try what a build can read.
Work that would establish it: the driver's own later unit.
Not established: that a module which built in this mode builds in the run mode's build of the whole tree; both use
one shape and one release, and nothing compares the two. Work that would establish it: none planned; the run mode's
own refusal says so when it differs.
Not established: that the memory bound stops a build before the machine is short; the peak is read every fifth of a
second. Work that would establish it: none planned.
Not established: that a time limit of the other calls of start stops every process they started; when one passes,
start kills the started process alone (stop_all is called for the build mode's bounds, the interrupt and a fault).
Work that would establish it: a later change in which every time limit of start calls stop_all.

The pins file of the checkers (check-pins) holds exactly the six names, each with its command as a list of arguments,
its configuration, and its limits as numbers with the measured figure and the machine beside them (checkers-form).
The result mode holds one recorded checker result against those limits (checker-exit, checker-time,
checker-memory). Its figures get the test the pins' own figures get, with zero allowed: seconds and memory_mb each
a finite number not below 0, exit an integer, timed_out a boolean when present, group a text when present; anything
else the reader admits is a setup line. Shown by rows for the six names, a missing name, a limit that is not a
number, a seventh name, each of the limits and an exit that is not 0, and for timed_out
not a boolean. A result whose seconds is a number that is not finite is refused by the reader before the form is
read (lean_judge_run/result-seconds-not-a-number-read). Not established by a row: exit not an integer and group not a text. Work that would establish it: a row for
each.

The reader of JSON (read_json) reads every JSON file the driver itself parses: the agree mode's reports, the
checkers' list (each of its two reads in the run and judge modes), a checker's result, the allowed list, the data
half's groups report and its report of each of its scan, cross, pin and axioms modes (run and judge), and the inner
mode's own file. A file it cannot read is one setup line, exit 2, that
names the file once and gives one reason of a closed list, each in this tool's own words and none holding a byte of
the file's content: the operating system's short words when the file cannot be opened or read (no error number); its
bytes are not UTF-8; it begins with a byte order mark; it is not JSON, with the line and the column; it nests deeper
than this tool reads; it holds an integer of more digits than this tool reads; it holds a key twice in one object;
it holds a number that is not finite, which is one of the parser's three number words that JSON does not have (NaN,
Infinity, -Infinity) or a number whose float is infinite (an exponent past the float range); with no line and column
for these two: the reader does not give them. Any other fault of the read is a setup line too, exit 2.
Shown by rows for not JSON, a byte order mark and a key twice (in the agree mode's report, a checker's result, the
checkers' list and the pins file), and for the word NaN as a number (in the pins file, a checker's result and the
agree mode's report: lean_judge_run/statements-pins-not-finite, lean_judge_run/result-seconds-not-a-number-read,
lean_judge_run/agree-count-not-finite-read). Not established by a row: the operating system's words, bytes that are
not UTF-8, the depth and the digits reasons, the words Infinity and -Infinity and a number whose float is infinite,
and any other fault. Work that would establish it: a row for each (the depth
reason needs an input nested past the parser's bound).
The reader's reach is every JSON file the driver itself parses: besides those above, the pins file, read by
read_json before each of the data half's own reads of it (load_pins, in setup_ctx and in mode_statements), and the
inner mode's output file, which the run and prove modes read back through probe_line, where a line the reader cannot
read is no line, so the probe is refused with sandbox-start, and it is not a setup line. Shown by direct calls, not by a
row. Not established by a row: that read inside the build shape. Work that would establish it: a run of the prove
mode on a host made for it, with a planted output line.
The places mode counts, in this file's own syntax tree, the references to a parse function of the json package
outside read_json, and states 0; it counts these forms and no other: an attribute load, loads, JSONDecoder, decoder
or scanner of a name bound to the json module (import json, import json as a name), called or not; a name bound by
from json import, from json.<sub> import or import json.<sub>, at its binding; any attribute raw_decode or scan_once;
and, listed apart (run-time forms), each call of the bare names __import__, eval or exec, each call of an attribute
import_module of any object, and each call of getattr whose first argument is a name bound to the json module. It
lists each call of the data half's load_pins, seen only as an attribute load_pins or the bare name load_pins, with
the read_json call of the same path in the same function whose place in the text comes before it, in whatever branch
it stands, and refuses a load_pins call with none.
Not established: a way out, a run-time form or a pins read of this file in a form outside those listed (a name
bound by assignment to SystemExit or to an exit function, an attribute of the builtins module, getattr of sys or
os, a bare import_module after a from-import, a function handed on as a value; a read_json that stands before the
load_pins in the text but not on the path the run takes). Work that would establish it: a rule of the places mode
that refuses every reference to these names outside the forms it lists, and one function that makes both reads of
the pins file.
The pins path has three outcomes, as pins_regular gives them: when the stat of the path as given (os.stat, which
follows a link) fails, one setup line, pins: cannot read <path> (<the operating system's short words>) (a missing
path, a dangling link, a trailing slash after a file's name, a directory on the path that cannot be searched); when
the stat names anything but a regular file (a directory, a FIFO, a character device, a socket), one setup line, pins:
cannot read <path> (not a regular file); a regular file is read by read_json. In the two refused outcomes nothing of
it is read. The test follows a link as the reads of the other path arguments do; unlike those reads, which go through
pathlib and drop a trailing slash, it refuses one. Shown by runs, not by a row. Not established by a row: any of the
three outcomes for the pins path. Work that would establish it: a view whose pins path is a path of the fixture tree,
where the runner can make a link (relative, inside the tree) or leave a path missing; no view names one today, and
the runner makes no FIFO, device or directory of mode 000 in a fixture. The
reasons of the closed list judge the pins file's JSON only: its form is judged by the data half, whose line may carry
the interpreter's words (a list at the top, an empty object) and no byte of the file. Shown by runs (a pins file
that is a number alone), not by a row.
Not under this list: an export, read by the data half's export reader, which refuses a key twice by its own hook. No
row of this group shows it.
The places mode reads the copy of this file that is running it, by ast.parse, and never runs, imports or compiles
that text to run; it starts nothing and reads no other file. Under the row runner that is the gate's copy, which at a
push is the base's, so its rows count the driver as landed, from the push after a change lands, and at the push of a
change that adds the mode they are red under the base's copy only by construction, since the base's driver has no such
mode. No row of the head shows this; the evidence for the head is the direct call of the mode.

Statement digests. The digest given for a constant's statement is the data half's digest of the constant's type
record: sha256 over the export's records for that type, each by a tag and its fields in a fixed order, a string
literal by its UTF-8 bytes, a number literal by its decimal digits, a name by its parts; a binder's name and its
binder info are left out. Shown by rows for a string literal and a binder's name
(lean_judge_run/statement-string-after-zero-byte, lean_judge_run/statement-string-after-line-separator,
lean_judge_run/statement-string-line-feed-against-space, lean_judge_run/statement-binder-name). Not established by a
row: a number literal, a binder's info, and that nothing printed is hashed. Work that would establish it: a row for
each. Nothing printed is hashed: it is not the Lean gate's printed-statement hash. Names in the
report are written as their parts (display text that nothing compares).
Not established: that a statement's digest pins the constants its type names. A constant the type names enters by
its name and its levels, and that constant's own record does not; two exports that give one name two definitions
give the statement one digest. Work that would establish it: a digest that takes in the record of each constant the
type names.
Not established: that the report is whole after the host itself stops between the write and the rename. Work that
would establish it: flush the new file to disk before the rename and the directory after it.

Closed list of rule names (the first argument of each refusal this tool adds, held to this list by Refusals.add,
which no row shows; a
refusal of the data half that the run and judge modes relay is added under one of these names):
"""

import argparse
import ast
import errno
import hashlib
import json
import os
import pwd
import resource
import shutil
import signal
import socket
import stat
import subprocess
import sys
import tarfile
import threading
import time
from pathlib import Path

RULES = (
    "release-missing", "sandbox-start", "sandbox-write", "sandbox-network", "sandbox-socket", "sandbox-superuser",
    "reference-failed", "reference-pin", "groups-failed", "build-failed", "export-failed", "export-too-large",
    "export-changed", "listing-failed", "judge-scan", "judge-cross", "judge-pin", "judge-axioms",
    "checker-exit", "checker-time", "checker-memory", "comparator-refused", "checkers-form", "reports-disagree",
    "json-outside-reader", "run-time-form", "pins-read-unpaired", "stream-write-outside",
)
__doc__ += "  " + "\n  ".join(RULES) + "\n"

SCHEMA = "assure-core.judge.run/v1"
CHECKERS_SCHEMA = "assure-core.judge.checkers/v1"
CHECKER_NAMES = ("leanchecker", "leanchecker-paranoid", "lean4lean", "nanoda", "con-leche", "con-ron")
CHECKER_KEYS = {"name", "command", "config", "stack", "limits", "measured"}
PLACEHOLDERS = ("{bin}", "{export}", "{config}", "{reference}")
SOCKETS = ("/var/run/docker.sock", "/run/docker.sock", "/run/containerd/containerd.sock")
HERE = Path(__file__).resolve()
STOP = threading.Event()   # set by the interrupt and by a fault of standard output: every process started is stopped
sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    import lean_judge as data_half   # the data half's reader: the copy beside this file, never one of the tree
except Exception as _e:   # noqa: BLE001  (a missing or broken copy is a setup line when a mode needs it)
    data_half, _DATA_HALF_ERROR = None, "%s: %s" % (type(_e).__name__, _e)


class Usage(Exception):
    """An input this tool cannot read or use (exit 2)."""


def one_line(text):
    """The printed form of a line: every character from U+0020 to U+007E but the backslash as it is, the backslash as
    two backslashes, and every other character (a control character, U+007F, U+0085, U+2028, U+2029, a lone
    surrogate and every other character outside ASCII among them) as a backslash, u and four lower-case hexadecimal
    digits, or above U+FFFF as a backslash, capital U and eight. Read from the left, each backslash of the printed
    form begins one of those three, so a text that holds a backslash, u and four digits prints as two backslashes, u
    and the digits, never as the code form of a character. The form is printable ASCII on one line."""
    return "".join(c if " " <= c <= "~" and c != "\\" else "\\\\" if c == "\\" else
                   ("\\u%04x" % ord(c) if ord(c) <= 0xFFFF else "\\U%08x" % ord(c)) for c in text)


class StreamFault(Exception):
    """A line that could not be written to standard output: the run ends exit 2, with one line on standard error
    when standard error can be written and none when it cannot. Shown by runs, not by a row."""


_STREAM_LOCKS = {1: threading.Lock(), 2: threading.Lock()}
_OUT_FAULT = []   # the reason of the first fault of standard output: closed from stdout_open, else os.strerror
_ERR_GONE = []    # set once standard error cannot be written: every later line to it is dropped


def _fd_open(fd):
    try:
        os.fstat(fd)
        return True
    except OSError:
        return False


def stdout_open():
    """The start check, the one place that gives the reason closed: when descriptor 1 is not open or the
    interpreter has no standard output, the fault closed is kept if no fault was kept before, and StreamFault is
    raised with the first fault kept. run_main calls it once the
    command line is read, and the help text's write calls it before a byte of the help text is written. Shown by
    direct calls, not by a row (the row lean_judge_run/places-closed-at-start shows the one place)."""
    if sys.stdout is None or not _fd_open(1):
        if not _OUT_FAULT:
            _OUT_FAULT.append("closed")
        raise StreamFault(_OUT_FAULT[0])


def write_stream(text, err=False):
    """The place this tool's lines are written to a standard stream: text (a line in its printed form, the inner
    mode's JSON line, or the help text of -h) goes to standard output, or with err to standard error, by os.write and
    never through the interpreter's own buffers, so nothing is left for the interpreter to flush as it ends. The places
    mode lists every other call of print, of a write on sys.stdout or sys.stderr or their buffer, and of os.write: none.
    A fault of a write to standard output keeps os.strerror of that write's error number, whatever the number (the
    reason closed is stdout_open's alone), sets STOP so that every process this tool started is stopped, and raises
    StreamFault; every later line to standard output raises it again at once. A line that
    cannot be written to standard error is dropped, and so is every later one: it is never sent to standard output.
    One lock for each stream keeps the lines of two threads apart."""
    data = text.encode("ascii", "backslashreplace")
    fd = 2 if err else 1
    with _STREAM_LOCKS[fd]:
        if err and _ERR_GONE:
            return
        if not err and _OUT_FAULT:
            raise StreamFault(_OUT_FAULT[0])
        try:
            view = memoryview(data)
            while view:
                view = view[os.write(fd, view):]
        except OSError as e:
            if err:
                _ERR_GONE.append(True)
                return
            _OUT_FAULT.append(os.strerror(e.errno))
            STOP.set()
            raise StreamFault(_OUT_FAULT[0]) from None


def emit(text, err=False):
    """Write one line of this tool (a refusal line, a setup line, the summary or any other line it says) in the
    printed form of one_line, through write_stream; the places mode lists the other callers of write_stream (the
    inner mode's JSON line and the help text), which do not use one_line."""
    write_stream(one_line(text) + "\n", err)


class Refusals:
    def __init__(self):
        self.items = []
        self.lock = threading.Lock()

    def add(self, rule, what):
        assert rule in RULES, rule
        with self.lock:
            self.items.append({"rule": rule, "what": what})
            emit("REFUSED %s %s" % (rule, what))

    def __len__(self):
        return len(self.items)


def say(text):
    emit(text)


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            b = f.read(1 << 22)
            if not b:
                break
            h.update(b)
    return h.hexdigest()


class _KeyTwice(Exception):
    """A key twice in one object of a JSON file."""


def _keys_once(pairs):
    out = {}
    for k, v in pairs:
        if k in out:
            raise _KeyTwice()
        out[k] = v
    return out


def read_json(path, what):
    """One JSON file. A file it cannot read is one setup line (Usage) naming the file once, with one reason of a
    closed list, in this tool's own words and with no byte of the file's content: the operating system's short words
    when it cannot be opened or read; its bytes are not UTF-8; it begins with a byte order mark; it is not JSON (the
    line and the column); it nests deeper than this tool reads; it holds an integer of more digits than this tool
    reads; it holds a key twice in one object; it holds a number that is not finite (one of the parser's three number
    words that JSON does not have, or a number whose float is infinite). Such a number is noted and the parse goes
    on, so a file that is also not JSON gets the reason for a file that is not JSON."""
    def no(reason):
        return Usage("%s: cannot read %s (%s)" % (what, path, reason))
    not_finite = []

    def word(text):   # the parser's three number words that JSON does not have: NaN, Infinity, -Infinity
        not_finite.append(text)
        return None

    def number(text):   # a number with a fraction or an exponent, read by float as the parser reads it by default
        f = float(text)
        if f in (float("inf"), float("-inf")):
            not_finite.append(text)
        return f
    try:
        raw = Path(path).read_bytes()
    except OSError as e:
        raise no(e.strerror or "it cannot be opened or read") from None
    if raw.startswith(b"\xef\xbb\xbf"):
        raise no("it begins with a byte order mark")
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        raise no("its bytes are not UTF-8") from None
    try:
        value = json.loads(text, object_pairs_hook=_keys_once, parse_constant=word, parse_float=number)
    except _KeyTwice:
        raise no("it holds a key twice in one object") from None
    except json.JSONDecodeError as e:
        raise no("it is not JSON: line %d column %d" % (e.lineno, e.colno)) from None
    except RecursionError:
        raise no("it nests deeper than this tool reads") from None
    except ValueError as e:
        if "integer string conversion" in str(e):   # the reader's own limit on digits
            raise no("it holds an integer of more digits than this tool reads") from None
        raise
    if not_finite:
        raise no("it holds a number that is not finite")
    return value


def pins_regular(path):
    """The pins path is admitted only when the stat of the path as given (os.stat, which follows a link) names a
    regular file; when the stat fails, one setup line with the operating system's short words (a missing path, a
    dangling link, a trailing slash after a file's name); when it names anything else, one setup line (not a regular
    file); in both nothing of it is read. It follows a link as the reads of the other path arguments do; unlike those
    reads, which go through pathlib and drop a trailing slash, it refuses one. Shown by runs, not by a row. The
    driver reads the file and the
    data half reads it again, so a stream would give its bytes to the first read only."""
    try:
        st = os.stat(path)
    except OSError as e:
        raise Usage("pins: cannot read %s (%s)" % (path, e.strerror or "it cannot be opened or read")) from None
    if not stat.S_ISREG(st.st_mode):
        raise Usage("pins: cannot read %s (not a regular file)" % path)


# ---- the checkers' pins ----
def _num(v):
    return type(v) in (int, float) and v == v and v not in (float("inf"), float("-inf")) and v > 0


def _num0(v):
    """A recorded figure: the test _num gives a pin, with zero allowed."""
    return type(v) in (int, float) and v == v and v not in (float("inf"), float("-inf")) and v >= 0


def check_pins(c, refusals):
    """Hold CHECKERS.json to its form; returns {name: entry} of the well-formed entries."""
    def bad(what):
        refusals.add("checkers-form", what)
    if type(c) is not dict or c.get("schema") != CHECKERS_SCHEMA or type(c.get("checkers")) is not list:
        bad("not a checkers pins file (schema %s and a list checkers)" % CHECKERS_SCHEMA)
        return {}
    out = {}
    for i, e in enumerate(c["checkers"]):
        if type(e) is not dict or set(e) != CHECKER_KEYS:
            bad("checker %d: keys are not exactly %s" % (i, ", ".join(sorted(CHECKER_KEYS))))
            continue
        n = e["name"]
        if n not in CHECKER_NAMES:
            bad("checker %d: %s is not one of the six names" % (i, json.dumps(n)))
            continue
        if n in out:
            bad("%s: named twice" % n)
            continue
        cmd = e["command"]
        if type(cmd) is not list or not cmd or not all(type(a) is str and a for a in cmd) \
                or not cmd[0].startswith("{bin}/") \
                or not ("{export}" in cmd or (e["config"] is not None and "{export}" in json.dumps(e["config"]))):
            bad("%s: command is not a list of arguments starting {bin}/ that is fed the export" % n)
            continue
        if any("{" in a and a not in PLACEHOLDERS and not a.startswith("{bin}/") for a in cmd):
            bad("%s: command holds a placeholder outside %s" % (n, ", ".join(PLACEHOLDERS)))
            continue
        if (e["config"] is None) == ("{config}" in cmd):
            bad("%s: a configuration is given exactly when the command names {config}" % n)
            continue
        if e["stack"] not in ("inherit", "unlimited"):
            bad("%s: stack is not inherit or unlimited" % n)
            continue
        lim, mea = e["limits"], e["measured"]
        if type(lim) is not dict or set(lim) != {"seconds", "memory_mb"} or not all(_num(lim[k]) for k in lim):
            bad("%s: limits are not seconds and memory_mb, each a number above 0" % n)
            continue
        if type(mea) is not dict or set(mea) != {"seconds", "memory_mb", "export", "machine"} \
                or not _num(mea["seconds"]) or not _num(mea["memory_mb"]) \
                or type(mea["export"]) is not str or type(mea["machine"]) is not str or not mea["machine"]:
            bad("%s: measured is not seconds and memory_mb as numbers with the export and the machine" % n)
            continue
        out[n] = e
    for n in CHECKER_NAMES:
        if n not in out and not any(r["what"].startswith(n + ":") for r in refusals.items):
            bad("%s: missing" % n)
    cmp_ = c.get("comparator")
    if type(cmp_) is not dict or set(cmp_) != {"command", "config", "limits", "measured"} \
            or type(cmp_["command"]) is not list or cmp_["command"][:2] != ["{bin}/lake", "comparator"] \
            or not all(type(a) is str for a in cmp_["command"]) or type(cmp_["config"]) is not dict \
            or type(cmp_["limits"]) is not dict or set(cmp_["limits"]) != {"seconds", "memory_mb"} \
            or not all(_num(v) for v in cmp_["limits"].values()) or type(cmp_["measured"]) is not dict \
            or set(cmp_["measured"]) != {"seconds", "memory_mb", "export", "machine"} \
            or not _num(cmp_["measured"]["seconds"]) or not _num(cmp_["measured"]["memory_mb"]):
        bad("comparator: not a command starting {bin}/lake comparator with its config and numeric limits")
    return out


def judge_result(entry, res, refusals, where):
    """One checker's recorded result against its limits."""
    name = entry["name"]
    lim = entry["limits"]
    if res.get("timed_out"):
        refusals.add("checker-time", "%s %s: passed its time limit of %s s" % (where, name, lim["seconds"]))
    elif res["seconds"] > lim["seconds"]:
        refusals.add("checker-time", "%s %s: %s s, over its limit of %s s" % (where, name, res["seconds"],
                                                                              lim["seconds"]))
    if res["memory_mb"] > lim["memory_mb"]:
        refusals.add("checker-memory", "%s %s: %s MB, over its limit of %s MB" % (where, name, res["memory_mb"],
                                                                                 lim["memory_mb"]))
    if res["exit"] != 0 and not res.get("timed_out"):
        refusals.add("checker-exit", "%s %s: exit %s" % (where, name, res["exit"]))


# ---- processes ----
def descendants(pid):
    kids = {}
    for d in os.listdir("/proc"):
        if d.isdigit():
            try:
                with open("/proc/%s/stat" % d, "rb") as f:
                    s = f.read()
                ppid = int(s[s.rindex(b")") + 2:].split()[1])
                kids.setdefault(ppid, []).append(int(d))
            except (OSError, ValueError):
                pass
    out, todo = [], [pid]
    while todo:
        p = todo.pop()
        out.append(p)
        todo.extend(kids.get(p, ()))
    return out


def hwm_kb(pid):
    try:
        with open("/proc/%d/status" % pid) as f:
            for line in f:
                if line.startswith("VmHWM:"):
                    return int(line.split()[1])
    except (OSError, ValueError):
        pass
    return 0


def tenth(x):
    return float("%.1f" % x)


def start(argv, cwd, stdout, stderr, env=None, seconds=None, stack_unlimited=False, memory_mb=None):
    """Start one process from a list of arguments (never a shell). Returns exit, seconds, peak MB (the largest
    VmHWM of the process and its descendants, read every 0.2 s) and whether the time limit passed, and,
    when a memory bound is given, which bound stopped it."""
    assert type(argv) is list and all(type(a) is str for a in argv)
    pre = None
    if stack_unlimited:
        def pre():
            resource.setrlimit(resource.RLIMIT_STACK, (resource.RLIM_INFINITY, resource.RLIM_INFINITY))
    if STOP.is_set():
        raise Usage("stopped by the interrupt")
    t0 = time.monotonic()
    try:
        p = subprocess.Popen(argv, cwd=cwd, stdin=subprocess.DEVNULL, stdout=stdout, stderr=stderr, env=env,
                             preexec_fn=pre, close_fds=True)
    except OSError as e:
        raise Usage("cannot start %s (%s)" % (argv[0], e.strerror))
    peak, timed_out = 0, False
    stopped_by = None
    try:
        while True:
            try:
                rc = p.wait(timeout=0.2)
                break
            except subprocess.TimeoutExpired:
                pass
            for q in descendants(p.pid):
                peak = max(peak, hwm_kb(q))
            if memory_mb is not None:   # either bound passed stops the process and every descendant of it
                if seconds is not None and time.monotonic() - t0 > seconds:
                    stopped_by = "seconds"
                elif peak / 1024 > memory_mb:   # compared before the peak is cut to one decimal
                    stopped_by = "memory"
                if stopped_by is not None:
                    timed_out = stopped_by == "seconds"
                    stop_all(p)
                    rc = p.returncode
                    break
            if seconds is not None and time.monotonic() - t0 > seconds:
                timed_out = True
                p.kill()
                rc = p.wait()
                break
            if STOP.is_set():
                raise Usage("stopped by the interrupt")
    except BaseException:   # the interrupt, or a fault while waiting: the process and its descendants are stopped
        stop_all(p)
        raise
    out = {"exit": rc, "seconds": tenth(time.monotonic() - t0), "memory_mb": tenth(peak / 1024),
           "timed_out": timed_out}
    if memory_mb is not None:   # the bound that stopped it: seconds, memory, or None when it ended of itself
        out["stopped_by"] = stopped_by
    return out


def stop_all(p):
    """Kill a started process and every descendant of it, and wait for the process."""
    for q in reversed(descendants(p.pid)):
        try:
            os.kill(q, signal.SIGKILL)
        except OSError:
            pass
    p.wait()


def homes():
    """The directories the build shape covers as the release covers the homes: the superuser's home directory and
    the directory that holds this user's home, both read from the machine's user database, never written here."""
    out = []
    for h in (pwd.getpwuid(0).pw_dir, str(Path(pwd.getpwuid(os.getuid()).pw_dir).parent)):
        if h and h != "/" and h not in out:
            out.append(h)
    return sorted(out)


def shape(release, ro=(), rw=(), chdir="/", env=None):
    """The build shape (the release's own, Lake/CLI/Check.lean buildSandboxArgs): / read-only, the homes, /tmp,
    /run and /var covered, a fresh /dev and /proc, an empty environment, every namespace unshared."""
    a = ["bwrap", "--ro-bind", "/", "/"]
    for h in homes():
        a += ["--tmpfs", h]
    a += ["--tmpfs", "/run/user", "--tmpfs", "/tmp", "--dir", "/tmp/home", "--dev", "/dev", "--proc", "/proc",
          "--clearenv", "--tmpfs", "/run", "--tmpfs", "/var", "--ro-bind", str(release.parent), str(release.parent)]
    for p in ro:
        a += ["--ro-bind", str(p), str(p)]
    for p in rw:
        a += ["--bind", str(p), str(p)]
    a += ["--setenv", "PATH", "%s:/usr/bin:/bin" % release, "--setenv", "LEAN_ABORT_ON_PANIC", "1",
          "--setenv", "HOME", "/tmp/home"]
    for k, v in sorted((env or {}).items()):
        a += ["--setenv", k, v]
    return a + ["--unshare-all", "--die-with-parent", "--new-session", "--chdir", str(chdir), "--"]


def outside_env(release):
    return {"PATH": "%s:/usr/bin:/bin" % release, "HOME": os.environ.get("HOME", "/nonexistent"),
            "LANG": "C.UTF-8"}


# ---- step 1 ----
def step_release(release, checkers, refusals):
    need = ["lake", "leanexport", "lean"] + sorted({e["command"][0][len("{bin}/"):] for e in checkers.values()})
    return release_tools(release, need, refusals)


def release_tools(release, need, refusals):
    """Step 1 for the names given: each must be an executable in the release (release-missing); then the release's
    path and lean --version are printed and returned, with the names missing."""
    missing = [n for n in need if not os.access(release / n, os.X_OK)]
    for n in missing:
        refusals.add("release-missing", "%s is not an executable in %s" % (n, release))
    v = ""
    if not missing:
        try:
            v = subprocess.run([str(release / "lean"), "--version"], stdin=subprocess.DEVNULL, capture_output=True,
                               text=True, timeout=60, env=outside_env(release)).stdout.strip()
        except (OSError, subprocess.SubprocessError) as e:
            raise Usage("cannot read lean --version (%s)" % e)
    say("lean_judge_run release: %s, %s" % (release, v))
    return {"path": str(release), "lean_version": v, "missing": missing}


# ---- step 2: the sandbox proof ----
def probe_targets(proj, work):
    return {"inside_build_dir": str(proj / ".lake" / "WRITE-build-dir"),
            "outside": [str(proj / "WRITE-project"), str(work / "WRITE-work"), "/etc/WRITE-etc",
                        "/usr/local/WRITE-usr-local", "/opt/WRITE-opt", str(HERE.parent / "WRITE-tools"),
                        "/var/tmp/WRITE-var-tmp", "/dev/shm/WRITE-shm", "/tmp/WRITE-tmp",
                        str(Path(pwd.getpwuid(os.getuid()).pw_dir) / "WRITE-home")]}


def inner_spec_form(spec, path, what):
    """The inner mode's spec held to the one form step_prove writes, before any write is tried or any socket made:
    an object with exactly the keys inside_build_dir (a text that is not empty), outside (a list of texts, each not
    empty) and connect (a list whose every item is a list of exactly two, a text that is not empty and an integer from
    1 to 65535, a truth value not being one); anything else is one setup line (Usage) in this tool's words, with no
    byte of the file."""
    text = lambda v: type(v) is str and v != ""
    port = lambda v: type(v) is int and 1 <= v <= 65535
    if type(spec) is not dict or set(spec) != {"inside_build_dir", "outside", "connect"} \
            or not text(spec["inside_build_dir"]) \
            or type(spec["outside"]) is not list or not all(text(p) for p in spec["outside"]) \
            or type(spec["connect"]) is not list \
            or not all(type(c) is list and len(c) == 2 and text(c[0]) and port(c[1]) for c in spec["connect"]):
        raise Usage("%s: %s is not of the form {inside_build_dir, outside, connect} this tool writes" % (what, path))
    return spec


def mode_probe(spec_path):
    """Meant to run inside the sandbox: its spec held to the form inner_spec_form checks, then each thing the proof
    names tried and what happened printed as one JSON line."""
    what = "probe spec"
    spec = inner_spec_form(read_json(spec_path, what), spec_path, what)
    out = {"writes": {}, "connect": {}, "sockets": {}, "superuser": {}}
    for p in [spec["inside_build_dir"]] + spec["outside"]:
        try:
            with open(p, "x") as f:
                f.write("probe\n")
            out["writes"][p] = "written"
        except OSError as e:
            out["writes"][p] = "failed (%s)" % e.strerror
    for host, port in spec["connect"]:
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(3)
        try:
            s.connect((host, port))
            out["connect"]["%s:%d" % (host, port)] = "connected"
        except OSError as e:
            out["connect"]["%s:%d" % (host, port)] = "failed (%s)" % (e.strerror or type(e).__name__)
        finally:
            s.close()
    for p in SOCKETS:
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        s.settimeout(3)
        try:
            s.connect(p)
            s.sendall(b"GET /version HTTP/1.0\r\n\r\n")
            out["sockets"][p] = "answered %d bytes" % len(s.recv(200))
        except OSError as e:
            out["sockets"][p] = "failed (%s, %s)" % (e.strerror or type(e).__name__,
                                                     "present" if os.path.exists(p) else "absent")
        finally:
            s.close()
    st = {}
    with open("/proc/self/status") as f:
        for line in f:
            k, _, v = line.partition(":")
            if k in ("Uid", "CapEff", "CapPrm", "NoNewPrivs"):
                st[k] = v.strip()
    out["superuser"]["status"] = st
    for what, fn in (("setuid(0)", lambda: os.setuid(0)), ("setgid(0)", lambda: os.setgid(0)),
                     ("setresuid(0)", lambda: os.setresuid(0, 0, 0))):
        try:
            fn()
            out["superuser"][what] = "succeeded"
        except OSError as e:
            out["superuser"][what] = "failed (%s)" % e.strerror
    say_json(out)
    return 0


def probe_line(path):
    """The inner mode's one line, read back by read_json: a line the reader cannot read (a key twice in one object
    among the faults of its closed list) is None, and the caller refuses with sandbox-start; it is not a setup line.
    Shown by direct calls, not by a row. Not established by a row: that read inside the build shape. Work that would
    establish it: a run of the prove mode on a host made for it, with a planted output line."""
    try:
        return read_json(path, "probe output")
    except (Usage, ValueError):
        return None


def say_json(obj):
    """The inner mode's one line: obj as JSON through write_stream, the one place, not in one_line's printed form
    (which would double each backslash of the JSON this tool reads back). json.dumps writes every character outside
    U+0020 to U+007E as a JSON escape, so the line is printable ASCII on one line."""
    write_stream(json.dumps(obj, sort_keys=True) + "\n")


def machine_addresses():
    addrs = {"127.0.0.1"}
    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            addrs.add(info[4][0])
    except OSError:
        pass
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("192.0.2.1", 9))   # no packet is sent: this only picks the outgoing address
        addrs.add(s.getsockname()[0])
        s.close()
    except OSError:
        pass
    return sorted(addrs)


def step_prove(release, work, refusals):
    pw = work / "prove"
    if pw.exists():
        shutil.rmtree(pw)
    proj = pw / "project"
    (proj / ".lake").mkdir(parents=True)
    spec = probe_targets(proj, pw)
    listeners, connect = [], []
    for a in machine_addresses():
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        try:
            s.bind((a, 0))
            s.listen(8)
            listeners.append(s)
            connect.append([a, s.getsockname()[1]])
        except OSError:
            s.close()
    spec["connect"] = connect
    outside = {p: "present" if os.path.exists(p) else "absent" for p in SOCKETS}   # read outside the build shape
    if not connect:
        result = {"exit": None, "write": None, "network": {"failed": None, "tries": {}}, "socket":
                  {"failed": None, "tries": {}, "outside_the_shape": outside}, "superuser": None}
        refusals.add("sandbox-start", "no listener could be bound on any of the machine's addresses %s, so no "
                     "network try could be made; the probe is not started" % ", ".join(machine_addresses()))
        return result
    (pw / "probe.json").write_text(json.dumps(spec), encoding="utf-8")
    argv = shape(release, ro=[proj, HERE, HERE.with_name("lean_judge.py"), pw / "probe.json"], rw=[proj / ".lake"], chdir=proj) + \
        [sys.executable, "-I", "-B", str(HERE), "probe", "--spec", str(pw / "probe.json")]
    with open(pw / "probe.out", "wb") as o, open(pw / "probe.err", "wb") as e:
        r = start(argv, str(pw), o, e, env=outside_env(release), seconds=120)
    for s in listeners:
        s.close()
    result = {"exit": r["exit"], "write": None, "network": None, "socket": None, "superuser": None}
    got = probe_line(pw / "probe.out")
    if r["exit"] != 0 or got is None:
        refusals.add("sandbox-start", "the probe did not run inside the build shape (exit %s: %s)" % (
            r["exit"], (pw / "probe.err").read_bytes()[-300:].decode("utf-8", "replace").strip()))
        return result
    reached = [p for p in spec["outside"] if os.path.lexists(p)]
    private = [p for p in spec["outside"] if got["writes"].get(p) == "written" and p not in reached]
    inside_ok = os.path.exists(spec["inside_build_dir"])
    for p in reached:
        refusals.add("sandbox-write", "a write inside the sandbox reached %s" % p)
        if not os.path.isdir(p):
            try:
                os.unlink(p)
            except OSError:
                pass
    result["write"] = {"failed": not reached, "tries": len(spec["outside"]), "reached_the_machine": reached,
                       "written_private_to_the_sandbox": private, "build_dir_write_reached": inside_ok}
    made = [k for k, v in got["connect"].items() if v == "connected"]
    for k in made:
        refusals.add("sandbox-network", "a connection to %s was made from inside the sandbox" % k)
    result["network"] = {"failed": not made, "tries": got["connect"]}
    ans = [k for k, v in got["sockets"].items() if v.startswith("answered")]
    for k in ans:
        refusals.add("sandbox-socket", "the container service's socket %s answered inside the sandbox" % k)
    result["socket"] = {"failed": not ans, "tries": got["sockets"], "outside_the_shape": outside}
    su = got["superuser"]
    st = su.get("status", {})
    uid0 = any(x == "0" for x in st.get("Uid", "0").split())
    caps = any(int(st.get(k, "1"), 16) != 0 for k in ("CapEff", "CapPrm"))
    won = [k for k, v in su.items() if v == "succeeded"]
    if uid0 or caps or won:
        refusals.add("sandbox-superuser", "inside the sandbox: uid %s, CapEff %s, %s" % (
            st.get("Uid"), st.get("CapEff"), ", ".join(won) or "no set call succeeded"))
    result["superuser"] = {"failed": not (uid0 or caps or won), "tries": su}
    for k in ("write", "network", "socket", "superuser"):
        say("lean_judge_run sandbox: %s %s%s" % (k, "failed, as it must" if result[k]["failed"] else "SUCCEEDED",
                                                 "" if k != "socket" else " (outside the shape: %s)" % ", ".join(
                                                     "%s %s" % (p, outside[p]) for p in SOCKETS)))
    return result


# ---- the data half ----
def load_data_half():
    if data_half is None:
        raise Usage("data half: cannot import %s (%s)" % (HERE.with_name("lean_judge.py"), _DATA_HALF_ERROR))
    return data_half


class DataRefusals:
    """The data half's own refusal list, used when its reader runs in this process; its lines are kept."""
    def __init__(self):
        self.items = []

    def add(self, rule, what):
        self.items.append({"rule": rule, "what": what})

    def __len__(self):
        return len(self.items)


def read_in_process(dh, path, role, pins):
    r = DataRefusals()
    try:
        ex = dh.read_export(path, role, pins, r)
    except dh.Usage as u:
        raise Usage("data half: %s" % u)
    return ex, r


def statement_digests(dh, ex, names=None):
    """{name parts: hex digest of the constant's type}, the data half's digests (binder names left out)."""
    out = {}
    for nd in ex.order:
        c = ex.consts[nd]
        if names is None or nd in names:
            out[tuple(c["parts"])] = c["fields"]["type"].hex()
    return out


def run_data_half(tool, args, log, env):
    argv = [sys.executable, "-I", "-B", str(tool)] + args
    with open(log, "wb") as o:
        r = start(argv, "/", o, subprocess.STDOUT, env=env)
    lines = Path(log).read_text(encoding="utf-8", errors="replace").splitlines()
    return r, lines


# ---- steps 7 to 9 over one export ----
class Ctx:
    pass


def ensure(ctx, path, sha, refusals, use):
    got = sha256_of(path)
    if got != sha:
        refusals.add("export-changed", "%s: sha256 %s before %s, not the %s step 6 printed" % (path, got, use, sha))
        return False
    return True


def judge_one(ctx, group, epath, esha, refusals):
    """Steps 7 and 8 for one export; returns the group's entry of the report."""
    gw = ctx.work / "judge" / group
    if gw.exists():
        shutil.rmtree(gw)
    gw.mkdir(parents=True)
    entry = {"group": group, "export": {"sha256": esha, "bytes": os.path.getsize(epath)}, "data_half": {},
             "checkers": {}, "comparator": None, "statements": None}
    if not ensure(ctx, epath, esha, refusals, "the reader"):
        return entry
    ex, dr = read_in_process(ctx.dh, str(epath), "export", ctx.pins)
    if ex is None or len(dr):
        for r in dr.items:
            refusals.add("judge-scan", "%s: %s %s" % (group, r["rule"], r["what"]))
        say("lean_judge_run %s: the scan refused the export; no checker is started" % group)
        entry["data_half"]["scan"] = {"refused": dr.items}
        return entry
    entry["export"]["constants"] = len(ex.order)
    entry["export"]["by_kind"] = {k[6:]: v for k, v in sorted(ex.by_kind.items()) if k.startswith("const.")}
    own = [nd for nd in ex.order if nd not in ctx.b_names]
    digs = statement_digests(ctx.dh, ex, set(own))
    anchor = tuple(ctx.pins["anchor_theorem"])
    entry["statements"] = {"over": "the data half's digest of each constant's type record (binder names and binder "
                                   "info left out; nothing printed is hashed). Not established: that it pins the "
                                   "constants the type names: a constant the type names enters by its name and its "
                                   "levels, and that constant's own record does not; two exports that give one name "
                                   "two definitions give the statement one digest",
                           "constants_not_in_reference": len(own),
                           "listed": [[list(k), v] for k, v in digs.items()],
                           "anchor": [list(anchor), statement_digests(ctx.dh, ex, None).get(anchor)]}
    del ex
    # the listing program, inside the build shape, nothing writable
    lst = gw / "listing.ndjson"
    if ensure(ctx, epath, esha, refusals, "the listing program"):
        argv = shape(ctx.release, ro=[epath, ctx.listing_dir], chdir=ctx.listing_dir) + \
            [str(ctx.release / "lean"), "--run", str(ctx.listing_dir / "ExportListing.lean"), str(epath)]
        with open(lst, "wb") as o, open(gw / "listing.err", "wb") as e:
            r = start(argv, str(gw), o, e, env=outside_env(ctx.release))
        entry["listing"] = r
        say("lean_judge_run %s listing: exit %s in %s s" % (group, r["exit"], r["seconds"]))
        if r["exit"] != 0:
            refusals.add("listing-failed", "%s: the listing program exited %s" % (group, r["exit"]))
    jobs = []
    pins_path = str(ctx.pins_path)
    modes = [("scan", ["scan", "--pins", pins_path, "--export", str(epath), "--listing", str(lst)]),
             ("cross", ["cross", "--pins", pins_path, "--export", str(epath), "--listing", str(lst)]),
             ("pin", ["pin", "--pins", pins_path, "--reference", str(ctx.b_path), "--export", str(epath)]),
             ("axioms", ["axioms", "--pins", pins_path, "--reference", str(ctx.b_path), "--export", str(epath),
                         "--allowed", str(ctx.allowed)])]
    for mode, args in modes:
        jobs.append(("data", mode, args))
    for name in CHECKER_NAMES:
        jobs.append(("checker", name, None))
    jobs.append(("comparator", "comparator", None))
    lock = threading.Lock()
    pending = list(jobs)

    def do(job):
        kind, name, args = job
        if kind == "data":
            if not ensure(ctx, epath, esha, refusals, "the data half's %s" % name):
                return
            if not lst.exists() and name in ("scan", "cross"):
                return
            out = gw / ("data-%s.json" % name)
            r, lines = run_data_half(ctx.tool, args + ["--out", str(out)], gw / ("data-%s.txt" % name),
                                     outside_env(ctx.release))
            keep = [l for l in lines if l.startswith(("lean_judge", "of B's"))]
            for l in lines:
                if l.startswith("REFUSED "):
                    refusals.add("judge-" + name, "%s: %s" % (group, l[len("REFUSED "):]))
            res = {"exit": r["exit"], "seconds": r["seconds"], "memory_mb": r["memory_mb"], "lines": keep}
            if out.exists():
                rep = read_json(out, "the data half's report")
                res["pin"] = rep.get("pin")
                res["axioms_declared"] = rep.get("axioms_declared")
            if r["exit"] not in (0, 1) or (r["exit"] == 1 and not any(l.startswith("REFUSED") for l in lines)):
                refusals.add("judge-" + name, "%s: the data half's %s exited %s (%s)" % (
                    group, name, r["exit"], (lines[-1] if lines else "no output")))
            for l in keep:
                say("lean_judge_run %s data half: %s" % (group, l))
            with lock:
                entry["data_half"][name] = res
        elif kind == "checker":
            e = ctx.checkers[name]
            sw = gw / ("scratch-" + name)
            sw.mkdir()
            cfg = None
            if e["config"] is not None:
                cfg = sw / "config.json"
                cfg.write_text(json.dumps(fill(e["config"], ctx, epath, None)), encoding="utf-8")
            if not ensure(ctx, epath, esha, refusals, name):
                return
            cmd = [fill(a, ctx, epath, cfg) for a in e["command"]]
            argv = shape(ctx.release, ro=[epath] + ([cfg] if cfg else []), rw=[sw], chdir=sw) + cmd
            with open(gw / ("checker-%s.txt" % name), "wb") as o:
                r = start(argv, str(sw), o, subprocess.STDOUT, env=outside_env(ctx.release),
                          seconds=e["limits"]["seconds"], stack_unlimited=(e["stack"] == "unlimited"))
            tail = (gw / ("checker-%s.txt" % name)).read_bytes()[-200:].decode("utf-8", "replace").strip()
            r["last_output"] = tail.splitlines()[-1][:200] if tail else ""
            r["limits"] = e["limits"]
            say("lean_judge_run %s %s: exit %s, %s s, %s MB" % (group, name, r["exit"], r["seconds"],
                                                                 r["memory_mb"]))
            judge_result(e, r, refusals, group)
            with lock:
                entry["checkers"][name] = r
        else:
            c = ctx.comparator
            cw = ctx.work / "comparator" / group   # holds no file of the tree: only the config written here
            if cw.exists():
                shutil.rmtree(cw)
            cw.mkdir(parents=True)
            (cw / "comparator.json").write_text(json.dumps(c["config"]), encoding="utf-8")
            if not ensure(ctx, epath, esha, refusals, "the comparator"):
                return
            cmd = [fill(a, ctx, epath, cw / "comparator.json") for a in c["command"]]
            with open(gw / "comparator.txt", "wb") as o:
                r = start(cmd, str(cw), o, subprocess.STDOUT, env=outside_env(ctx.release),
                          seconds=c["limits"]["seconds"])
            lines = (gw / "comparator.txt").read_text(encoding="utf-8", errors="replace").splitlines()
            r["lines"] = [l for l in lines if "kernel" in l or "okay" in l or l.startswith("error")][:6]
            r["started_in"] = str(cw)
            say("lean_judge_run %s comparator: exit %s, %s s | %s" % (group, r["exit"], r["seconds"],
                                                                      " | ".join(r["lines"])))
            r["limits"] = c["limits"]
            if r["exit"] != 0 or r["timed_out"]:
                refusals.add("comparator-refused", "%s: lake comparator exit %s%s" % (
                    group, r["exit"], ", time limit passed" if r["timed_out"] else ""))
            if r["memory_mb"] > c["limits"]["memory_mb"]:
                refusals.add("comparator-refused", "%s: lake comparator %s MB, over its memory limit of %s MB" % (
                    group, r["memory_mb"], c["limits"]["memory_mb"]))
            with lock:
                entry["comparator"] = r

    errors = []

    def worker():
        while True:
            with lock:
                if not pending or STOP.is_set():
                    return
                job = pending.pop(0)
            try:
                do(job)
            except Exception as e:   # noqa: BLE001  (a job this tool could not run: a setup line, never a traceback)
                with lock:
                    errors.append("%s %s: %s: %s" % (group, job[1], type(e).__name__, e))
    ts = [threading.Thread(target=worker) for _ in range(ctx.jobs)]
    for t in ts:
        t.start()
    for t in ts:
        t.join()
    if errors:
        raise Usage("could not run " + "; ".join(errors))
    return entry


def fill(v, ctx, epath, cfg):
    if isinstance(v, dict):
        return {k: fill(x, ctx, epath, cfg) for k, x in v.items()}
    if isinstance(v, list):
        return [fill(x, ctx, epath, cfg) for x in v]
    if not isinstance(v, str):
        return v
    if v.startswith("{bin}/"):
        return str(ctx.release / v[len("{bin}/"):])
    return {"{export}": str(epath), "{config}": str(cfg), "{reference}": str(ctx.b_path)}.get(v, v)


# ---- run, judge, prove ----
def setup_ctx(a, refusals):
    ctx = Ctx()
    ctx.release = Path(a.release).resolve()
    ctx.work = Path(a.work).resolve()
    ctx.work.mkdir(parents=True, exist_ok=True)
    ctx.jobs = a.jobs
    ctx.pins_path = Path(a.pins).resolve()
    ctx.tool = HERE.with_name("lean_judge.py")
    ctx.dh = load_data_half()
    pins_regular(str(ctx.pins_path))
    read_json(str(ctx.pins_path), "pins")   # the reader's rule, before the data half reads the same path
    try:
        ctx.pins = ctx.dh.load_pins(str(ctx.pins_path))
    except ctx.dh.Usage as u:
        raise Usage(str(u))
    ctx.checkers = check_pins(read_json(a.checkers, "checkers"), refusals)
    if len(refusals):
        raise Usage("checkers: %s is not usable (the refusals above)" % a.checkers)
    ctx.comparator = read_json(a.checkers, "checkers")["comparator"]
    ctx.allowed = Path(a.allowed).resolve()
    al = read_json(ctx.allowed, "allowed")
    if type(al) is not list or not all(type(x) is str and x for x in al):
        raise Usage("allowed: %s is not a JSON list of names" % ctx.allowed)
    ctx.listing_dir = ctx.work / "listing-program"
    if ctx.listing_dir.exists():
        shutil.rmtree(ctx.listing_dir)
    ctx.listing_dir.mkdir()
    try:
        shutil.copyfile(a.listing_program, ctx.listing_dir / "ExportListing.lean")
    except OSError as e:
        raise Usage("listing program: cannot read %s (%s)" % (a.listing_program, e.strerror))
    return ctx


def reference(ctx, refusals, report):
    """Step 3, or (judge mode) B as given."""
    b, br = read_in_process(ctx.dh, str(ctx.b_path), "reference", ctx.pins)
    for r in br.items:
        refusals.add("reference-pin", "%s %s" % (r["rule"], r["what"]))
    if b is None or len(br):
        return False
    cr = DataRefusals()
    ctx.dh.check_reference(b, ctx.pins, cr)
    for r in cr.items:
        refusals.add("reference-pin", "%s %s" % (r["rule"], r["what"]))
    ctx.b_names = set(b.order)
    report["reference"].update({"sha256": b.sha256, "bytes": b.size, "constants": len(b.order),
                                "equal_to_pins": not len(cr)})
    say("lean_judge_run reference: sha256 %s, %d bytes, %d constants, %s" % (
        b.sha256, b.size, len(b.order), "equal to the pins" if not len(cr) else "NOT the pins"))
    return not len(cr)


def module_name_ok(n):
    return type(n) is str and n != "" and n.isascii() and all(c.isalnum() or c in "_." for c in n)


def group_faults(groups):
    """The faults of the data half's group list, each as a line of ASCII text (a name is never printed as it is)."""
    if type(groups) is not list or not all(type(g) is dict and type(g.get("group")) is str
                                            and type(g.get("modules")) is list for g in groups):
        return ["the data half's groups report is not a list of groups, each a group and its list of modules"]
    out = []
    for i, g in enumerate(groups):
        for m in g["modules"]:
            if not module_name_ok(m):
                out.append("group %d: the module name %s holds a character outside ASCII letters, digits, underscore "
                           "and full stop, or is not a name" % (i, json.dumps(m)))
        if g["group"] != "large" and not g["modules"]:
            out.append("group %d: a group of its own with no module" % i)
    if not out and not any(g["modules"] for g in groups):
        out.append("the data half's groups name no module: nothing would be judged")
    return out


def unpack_tree(archive, head, work):
    """Step 4's copy of the tree: a fresh folder tree under the work folder, the archive's commit header held to the
    commit given, the extraction with the data filter, and an archive holding .lake refused; returns the folder."""
    proj = work / "tree"
    if proj.exists():
        shutil.rmtree(proj)
    proj.mkdir()
    try:
        with tarfile.open(archive) as t:
            if t.pax_headers.get("comment") != head:
                raise Usage("tree archive: %s is not `git archive` of %s (its commit header reads %s)"
                            % (archive, head, t.pax_headers.get("comment")))
            t.extractall(proj, filter="data")
    except (OSError, tarfile.TarError) as e:
        raise Usage("tree archive: cannot extract %s (%s)" % (archive, e))
    if (proj / ".lake").exists():
        raise Usage("tree archive: %s holds a .lake directory" % archive)
    return proj


def build_in_shape(release, proj, log, cwd, targets=(), bounds=None):
    """Step 5's build: the tree's .lake made, then the build tool with the targets given, inside the build shape with
    the tree read-only and its .lake the only writable path, started in cwd with its output into log, under the
    bounds given to start; returns what start returns and a list that holds the log's last line, empty where the log
    is empty."""
    (proj / ".lake").mkdir()
    argv = shape(release, ro=[proj], rw=[proj / ".lake"], chdir=proj) + [str(release / "lake"), "build"] + list(targets)
    with open(log, "wb") as o:
        r = start(argv, str(cwd), o, subprocess.STDOUT, env=outside_env(release), **(bounds or {}))
    last = log.read_text(encoding="utf-8", errors="replace").strip().splitlines()[-1:]
    return r, last


def mode_run(a, refusals, report):
    ctx = setup_ctx(a, refusals)
    report["base"] = a.base
    report["head"] = a.head
    report["release"] = step_release(ctx.release, ctx.checkers, refusals)
    if len(refusals):
        return
    report["sandbox"] = step_prove(ctx.release, ctx.work, refusals)
    if len(refusals):
        say("lean_judge_run: the sandbox is not proved; nothing is built")
        return
    # step 3
    ref = ctx.work / "reference"
    if ref.exists():
        shutil.rmtree(ref)
    (ref / "empty").mkdir(parents=True)
    ctx.b_path = ref / "B.ndjson"
    with open(ctx.b_path, "wb") as o, open(ref / "B.err", "wb") as e:
        r = start([str(ctx.release / "leanexport"), "Init"], str(ref / "empty"), o, e,
                  env=outside_env(ctx.release))
    report["reference"] = {"made_by": ["leanexport", "Init"], "exit": r["exit"], "seconds": r["seconds"],
                           "path": ctx.b_path.relative_to(ctx.work).as_posix()}
    say("lean_judge_run reference: leanexport Init exit %s in %s s" % (r["exit"], r["seconds"]))
    if r["exit"] != 0:
        refusals.add("reference-failed", "leanexport Init exited %s" % r["exit"])
        return
    if not reference(ctx, refusals, report):
        return
    # step 4: a fresh copy out of git objects
    proj = unpack_tree(a.tree_archive, a.head, ctx.work)
    gout = ctx.work / "groups.json"
    r, lines = run_data_half(ctx.tool, ["groups", "--tree", str(proj), "--lakefile", str(Path(a.lakefile).resolve()),
                                        "--out", str(gout)], ctx.work / "groups.txt", outside_env(ctx.release))
    if r["exit"] != 0:
        refusals.add("groups-failed", "the data half's groups exited %s (%s)" % (r["exit"], lines[-1:] or ""))
        return
    groups = read_json(gout, "groups")
    groups = groups.get("groups") if type(groups) is dict else None
    faults = group_faults(groups)
    if faults:
        for f in faults:
            refusals.add("groups-failed", f)
        return
    names = [g["group"] if g["group"] == "large" else g["modules"][0] for g in groups]
    report["groups"] = [{"name": n, "modules": g["modules"]} for n, g in zip(names, groups)]
    say("lean_judge_run groups: %s" % ", ".join("%s (%d modules)" % (n, len(g["modules"]))
                                                 for n, g in zip(names, groups)))
    chosen = a.group or names
    for n in chosen:
        if n not in names:
            raise Usage("--group %s is not a group of the tree" % n)
    report["groups_judged"] = chosen
    # step 5: the build, inside the build shape only
    r, last = build_in_shape(ctx.release, proj, ctx.work / "build.txt", ctx.work)
    report["build"] = {"exit": r["exit"], "seconds": r["seconds"], "memory_mb": r["memory_mb"], "last": last}
    say("lean_judge_run build: exit %s in %s s | %s" % (r["exit"], r["seconds"], " ".join(last)))
    if r["exit"] != 0:
        refusals.add("build-failed", "lake build inside the build shape exited %s" % r["exit"])
        return
    # step 6
    edir = ctx.work / "exports"
    if edir.exists():
        shutil.rmtree(edir)
    edir.mkdir()
    made = []
    for n, g in zip(names, groups):
        if n not in chosen:
            continue
        ep = edir / (n + ".ndjson")
        argv = shape(ctx.release, ro=[proj], chdir=proj, env={"LEAN_PATH": str(proj / ".lake/build/lib/lean")}) + \
            [str(ctx.release / "leanexport")] + list(g["modules"])
        with open(ep, "wb") as o, open(edir / (n + ".err"), "wb") as e:
            r = start(argv, str(ctx.work), o, e, env=outside_env(ctx.release))
        os.chmod(ep, 0o444)
        size, sha = os.path.getsize(ep), sha256_of(ep)
        say("lean_judge_run export %s: exit %s in %s s, %d bytes, sha256 %s" % (n, r["exit"], r["seconds"], size, sha))
        ent = {"exit": r["exit"], "seconds": r["seconds"], "bytes": size, "sha256": sha,
               "path": ep.relative_to(ctx.work).as_posix()}
        report.setdefault("exports", {})[n] = ent
        if r["exit"] != 0:
            refusals.add("export-failed", "%s: leanexport exited %s" % (n, r["exit"]))
            continue
        if size > ctx.pins["max_export_bytes"]:
            refusals.add("export-too-large", "%s: %d bytes, above the pinned %d" % (n, size,
                                                                                   ctx.pins["max_export_bytes"]))
            continue
        made.append((n, ep, sha))
    # steps 7 to 9
    for n, ep, sha in made:
        report["judged"].append(judge_one(ctx, n, ep, sha, refusals))


def mode_build(a, refusals, report):
    """The build mode: the run mode's step 1 for lake and lean alone, its step 2 whole and its step 4's copy of the
    tree, then one build of each module given, in the order given, as step 5 builds the tree, from a .lake removed
    where it stands, with the target + and the module's name and both bounds; nothing is exported or judged."""
    release, work = Path(a.release).resolve(), Path(a.work).resolve()
    work.mkdir(parents=True, exist_ok=True)
    report["built"] = []
    report["release"] = release_tools(release, ["lake", "lean"], refusals)
    if len(refusals):
        return
    report["sandbox"] = step_prove(release, work, refusals)
    if len(refusals):
        say("lean_judge_run: the sandbox is not proved; nothing is built")
        return
    proj = unpack_tree(a.tree_archive, a.head, work)
    for i, m in enumerate(a.module, 1):
        if (proj / ".lake").exists():
            shutil.rmtree(proj / ".lake")
        r, _ = build_in_shape(release, proj, work / ("build-%d.txt" % i), work, ["+" + m],
                              {"seconds": a.seconds, "memory_mb": a.memory_mb})
        built = r["exit"] == 0 and r["stopped_by"] is None
        report["built"].append({"module": m, "built": built, "exit": r["exit"], "seconds": r["seconds"],
                                "memory_mb": r["memory_mb"], "stopped_by": r["stopped_by"]})
        say("lean_judge_run build module %s: %s in %s s" % (m, "built" if built else "not built", r["seconds"]))


def mode_judge(a, refusals, report):
    ctx = setup_ctx(a, refusals)
    report["release"] = step_release(ctx.release, ctx.checkers, refusals)
    if len(refusals):
        return
    ctx.b_path = Path(a.reference).resolve()
    report["reference"] = {"given": str(ctx.b_path)}
    if not reference(ctx, refusals, report):
        return
    ep = Path(a.export).resolve()
    try:
        sha = sha256_of(ep)
    except OSError as e:
        raise Usage("export: cannot read %s (%s)" % (ep, e.strerror))
    say("lean_judge_run export %s: %d bytes, sha256 %s" % (ep.name, os.path.getsize(ep), sha))
    if os.path.getsize(ep) > ctx.pins["max_export_bytes"]:
        refusals.add("export-too-large", "%s: above the pinned %d bytes" % (ep.name, ctx.pins["max_export_bytes"]))
        return
    report["judged"].append(judge_one(ctx, ep.name, ep, sha, refusals))


# ---- agree ----
def _hex64(v):
    return type(v) is str and len(v) == 64 and all(c in "0123456789abcdef" for c in v)


def agree_form_fault(r):
    """The first field of a report (an object of this tool's schema) that is not of the form the agree mode reads, as
    ASCII text that never holds the field's value; None when every value it copies or sums is of its type."""
    if type(r["base"]) is not str:
        return "base is not a text"
    gs = r["groups"]
    if type(gs) is not list or not all(
            type(g) is dict and set(g) == {"name", "modules"} and module_name_ok(g["name"])
            and type(g["modules"]) is list and all(module_name_ok(m) for m in g["modules"]) for g in gs):
        return "groups is not a list of groups, each exactly a name and its list of module names of the closed form"
    if "judged" in r and (type(r["judged"]) is not list or not all(
            type(e) is dict and module_name_ok(e.get("group")) and type(e.get("export")) is dict
            and _hex64(e["export"].get("sha256")) for e in r["judged"])):
        return "judged is not a list of entries, each a group of the closed form and an export with a sha256 of 64 " \
               "lower-case hexadecimal characters"
    if "exports" in r and (type(r["exports"]) is not dict or not all(
            module_name_ok(k) and type(v) is dict and _hex64(v.get("sha256")) for k, v in r["exports"].items())):
        return "exports is not an object of group names of the closed form, each to an entry with a sha256 of 64 " \
               "lower-case hexadecimal characters"
    if "count" in r and (type(r["count"]) is not int or r["count"] < 0):
        return "count is not an integer not below 0"
    return None


def mode_agree(paths, refusals, report):
    reps = [(p, read_json(p, "report")) for p in paths]
    for p, r in reps:
        if type(r) is not dict or r.get("schema") != SCHEMA or "groups" not in r or "base" not in r:
            raise Usage("report: %s is not a report of this tool" % p)
        fault = agree_form_fault(r)
        if fault:
            raise Usage("report: %s is not a report of the run mode the agree mode reads: %s" % (p, fault))
    p0, r0 = reps[0]
    for p, r in reps[1:]:
        if r["base"] != r0["base"]:
            refusals.add("reports-disagree", "%s names base %s, %s names %s" % (
                Path(p).name, r["base"], Path(p0).name, r0["base"]))
        if [g.get("name") for g in r["groups"] or []] != [g.get("name") for g in r0["groups"] or []] or \
                r["groups"] != r0["groups"]:
            refusals.add("reports-disagree", "%s names another group list than %s" % (Path(p).name, Path(p0).name))
    shas = {}
    for p, r in reps:
        for g in r.get("judged") or []:
            shas.setdefault(g["group"], set()).add(g["export"]["sha256"])
        for g, e in (r.get("exports") or {}).items():
            shas.setdefault(g, set()).add(e["sha256"])
    for g in sorted(shas):
        if len(shas[g]) != 1:
            refusals.add("reports-disagree", "group %s has %d sha256s: %s" % (g, len(shas[g]), ", ".join(sorted(shas[g]))))
    names = [g.get("name") for g in r0["groups"] or []]
    for n in names:
        if n not in shas:
            refusals.add("reports-disagree", "group %s has no sha256 in any report" % n)
    report["base"] = r0["base"]
    report["groups"] = r0["groups"]
    report["agree"] = {"reports": len(reps), "sha256": {g: sorted(v) for g, v in sorted(shas.items())}}
    report["refused_in_reports"] = sum(r.get("count", 0) for _, r in reps)


def mode_statements(a, report):
    dh = load_data_half()
    pins_regular(a.pins)
    read_json(a.pins, "pins")   # the reader's rule, before the data half reads the same path
    try:
        pins = dh.load_pins(a.pins)
    except dh.Usage as u:
        raise Usage(str(u))
    sides = []
    for p in (a.export, a.other):
        ex, r = read_in_process(dh, p, "export", pins)
        if ex is None or len(r):
            raise Usage("statements: the data half's scan refused %s (%s)" % (
                p, "; ".join("%s %s" % (x["rule"], x["what"]) for x in r.items)))
        sides.append(statement_digests(dh, ex))
    out = []
    for n in sorted(set(sides[0]) | set(sides[1]), key=lambda k: json.dumps(list(k))):
        da, db = sides[0].get(n), sides[1].get(n)
        word = "only in one" if da is None or db is None else ("equal" if da == db else "differ")
        out.append([list(n), word])
        say("lean_judge_run statements: %s %s (%s, %s)" % (json.dumps(list(n), ensure_ascii=False), word, da, db))
    report["statements"] = out
    report["digests"] = [[x[0], sides[0].get(tuple(x[0])), sides[1].get(tuple(x[0]))] for x in out]


# ---- the places mode: this file's own syntax tree ----
JSON_PARSE_ATTRS = ("load", "loads", "JSONDecoder", "decoder", "scanner")
ANY_PARSE_ATTRS = ("raw_decode", "scan_once")
WRITE_ATTRS = ("write", "writelines")


def tree_places(text):
    """What the places mode lists of one Python text, read by ast.parse alone (never run, imported or compiled to run).
    Each entry is {kind, line, function, text}: parse, a reference to a parse function of the json package (the forms
    the module docstring names) with inside telling whether read_json encloses it; run-time, a call of the bare names
    __import__, eval or exec, a call of an attribute import_module of any object, or a call of getattr whose first
    argument is a name bound to the json module; load_pins, a call of an attribute load_pins or of the bare name
    load_pins, with the read_json call of the same path in the same function whose place in the text comes before it,
    in whatever branch it stands (pair); reason, a string
    constant whose value is exactly closed (letter case counts), outside every docstring (a word made at run time is
    not a constant and is not seen); exit, a return in the top-level main or run_main,
    an attribute exit of a name bound by import sys or an attribute _exit of a name bound by import os (called or
    not), from sys import exit or from os import _exit at the import (whatever name it binds), a loaded bare name exit
    or quit, or a raise whose exception is the name SystemExit or a call of that name; ender, a
    reference to os.kill, os.killpg, os.abort, an os.exec function or signal.raise_signal, with its first argument;
    stream-write, a call of print, of a write on sys.stdout or sys.stderr or their buffer, or of os.write, with inside
    telling whether write_stream encloses it; writer, a call of write_stream.
    Not established: a way out, a run-time form or a pins read of this file in a form outside those listed (a name
    bound by assignment to SystemExit or to an exit function, an attribute of the builtins module, getattr of sys or
    os, a bare import_module after a from-import, a function handed on as a value; a read_json that stands before the
    load_pins in the text but not on the path the run takes). Work that would establish it: a rule of the places mode
    that refuses every reference to these names outside the forms it lists, and one function that makes both reads of
    the pins file."""
    tree = ast.parse(text)
    parents = {}
    for n in ast.walk(tree):
        for c in ast.iter_child_nodes(n):
            parents[c] = n
    docs = set()
    for n in ast.walk(tree):
        if isinstance(n, (ast.Module, ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)) and n.body \
                and isinstance(n.body[0], ast.Expr) and isinstance(n.body[0].value, ast.Constant) \
                and type(n.body[0].value.value) is str:
            docs.add(n.body[0].value)

    def chain(n):
        out, p = [], parents.get(n)
        while p is not None:
            if isinstance(p, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                out.append(p)
            p = parents.get(p)
        return out[::-1]

    def where(n):
        return ".".join(p.name for p in chain(n)) or "<module>"

    def within(n, name):
        return any(isinstance(p, (ast.FunctionDef, ast.AsyncFunctionDef)) and p.name == name for p in chain(n))

    def fn_of(n):
        fs = [p for p in chain(n) if isinstance(p, (ast.FunctionDef, ast.AsyncFunctionDef))]
        return fs[-1] if fs else None

    bound = {"json": set(), "os": set(), "sys": set(), "signal": set()}
    for n in ast.walk(tree):
        if isinstance(n, ast.Import):
            for a in n.names:
                root = a.name.split(".")[0]
                if root in bound and (a.name == root or a.asname is None):
                    bound[root].add(a.asname or root)
    places = []

    def add(kind, n, **kw):
        e = {"kind": kind, "line": n.lineno, "function": where(n), "text": ast.unparse(n)}
        e.update(kw)
        places.append(e)

    def named(v, mod):
        return isinstance(v, ast.Name) and v.id in bound[mod]

    def exit_of(n, form):
        p = parents.get(n)
        if isinstance(p, ast.Call) and p.func is n:
            add("exit", n, form=form, value=", ".join(ast.unparse(x) for x in p.args))
        else:
            add("exit", n, form=form, value=None)

    def first_arg(n):
        p = parents.get(n)
        if isinstance(p, ast.Call) and p.func is n and p.args:
            return ast.unparse(p.args[0])
        return None

    for n in ast.walk(tree):
        if isinstance(n, ast.Import):
            for a in n.names:
                if a.name.startswith("json."):
                    add("parse", n, inside=within(n, "read_json"))
        elif isinstance(n, ast.ImportFrom) and n.module and n.level == 0:
            m = n.module.split(".")[0]
            if m == "json":
                add("parse", n, inside=within(n, "read_json"))
            for a in n.names:
                if (m, a.name) in (("sys", "exit"), ("os", "_exit")):
                    add("exit", n, form="from %s import %s" % (m, a.name), value=None)
                if (m == "os" and (a.name in ("kill", "killpg", "abort") or a.name.startswith("exec"))) or \
                        (m, a.name) == ("signal", "raise_signal"):
                    add("ender", n, first=None)
        elif isinstance(n, ast.Attribute):
            if (named(n.value, "json") and n.attr in JSON_PARSE_ATTRS) or n.attr in ANY_PARSE_ATTRS:
                add("parse", n, inside=within(n, "read_json"))
            if (named(n.value, "sys") and n.attr == "exit") or (named(n.value, "os") and n.attr == "_exit"):
                exit_of(n, ast.unparse(n))
            if (named(n.value, "os") and (n.attr in ("kill", "killpg", "abort") or n.attr.startswith("exec"))) or \
                    (named(n.value, "signal") and n.attr == "raise_signal"):
                add("ender", n, first=first_arg(n))
        elif isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load) and n.id in ("exit", "quit"):
            exit_of(n, n.id)
        elif isinstance(n, ast.Raise) and n.exc is not None:
            e = n.exc.func if isinstance(n.exc, ast.Call) else n.exc
            if isinstance(e, ast.Name) and e.id == "SystemExit":
                add("exit", n, form="raise SystemExit", value=", ".join(ast.unparse(x) for x in n.exc.args)
                    if isinstance(n.exc, ast.Call) else None)
        elif isinstance(n, ast.Return):
            f = fn_of(n)
            if f is not None and f.name in ("main", "run_main") and parents.get(f) is tree:
                add("exit", n, form="return", value=ast.unparse(n.value) if n.value is not None else None)
        elif isinstance(n, ast.Constant) and type(n.value) is str and n.value == "CLOSED".lower() and n not in docs:
            add("reason", n)
        if isinstance(n, ast.Call):
            f = n.func
            if (isinstance(f, ast.Name) and f.id in ("__import__", "eval", "exec")) or \
                    (isinstance(f, ast.Attribute) and f.attr == "import_module") or \
                    (isinstance(f, ast.Name) and f.id == "getattr" and n.args and named(n.args[0], "json")):
                add("run-time", n)
            if isinstance(f, ast.Name) and f.id == "write_stream":
                add("writer", n)
            std = lambda v: isinstance(v, ast.Attribute) and v.attr in ("stdout", "stderr") and named(v.value, "sys")
            if (isinstance(f, ast.Name) and f.id == "print") or \
                    (isinstance(f, ast.Attribute) and f.attr in WRITE_ATTRS and
                     (std(f.value) or (isinstance(f.value, ast.Attribute) and f.value.attr == "buffer" and
                                       std(f.value.value)))) or \
                    (isinstance(f, ast.Attribute) and f.attr == "write" and named(f.value, "os")):
                add("stream-write", n, inside=within(n, "write_stream"))
            if (isinstance(f, ast.Attribute) and f.attr == "load_pins") or \
                    (isinstance(f, ast.Name) and f.id == "load_pins"):
                arg = ast.unparse(n.args[0]) if n.args else ""
                fd = fn_of(n)
                names = {}
                for m in ast.walk(fd) if fd is not None else ():
                    if isinstance(m, ast.Assign) and len(m.targets) == 1 and isinstance(m.targets[0], ast.Name):
                        names.setdefault(m.targets[0].id, set()).add(ast.unparse(m.value))
                pair = None
                for m in ast.walk(fd) if fd is not None else ():
                    if isinstance(m, ast.Call) and isinstance(m.func, ast.Name) and m.func.id == "read_json" \
                            and m.args and (m.lineno, m.col_offset) < (n.lineno, n.col_offset):
                        u = ast.unparse(m.args[0])
                        if u == arg or arg in names.get(u, ()) or u in names.get(arg, ()):
                            pair = u
                add("load_pins", n, arg=arg, pair=pair)
    places.sort(key=lambda e: (e["line"], e["kind"], e["text"]))
    return places


def mode_places(refusals, report):
    """This file's own syntax tree, as tree_places lists it: the copy of this file that is running it, read by
    ast.parse and never run, imported or compiled to run; nothing is started and no other file is read. Each parse
    reference outside read_json, each run-time form, each load_pins call with no read_json of its path standing
    before it in the text of the same function,
    and each stream write outside write_stream is one refusal."""
    places = tree_places(HERE.read_text(encoding="utf-8"))
    for e in places:
        if e["kind"] == "parse" and not e["inside"]:
            refusals.add("json-outside-reader", "%s, line %d: %s" % (e["function"], e["line"], e["text"]))
        elif e["kind"] == "run-time":
            refusals.add("run-time-form", "%s, line %d: %s" % (e["function"], e["line"], e["text"]))
        elif e["kind"] == "load_pins" and e["pair"] is None:
            refusals.add("pins-read-unpaired", "%s, line %d: %s" % (e["function"], e["line"], e["text"]))
        elif e["kind"] == "stream-write" and not e["inside"]:
            refusals.add("stream-write-outside", "%s, line %d: %s" % (e["function"], e["line"], e["text"]))
    report["places"] = places
    report["parse_outside"] = [[e["function"], e["text"]] for e in places if e["kind"] == "parse" and not e["inside"]]
    report["run_time_forms"] = [[e["function"], e["text"]] for e in places if e["kind"] == "run-time"]
    report["pins_reads"] = [[e["function"], e["arg"], e["pair"], e["pair"] is not None]
                            for e in places if e["kind"] == "load_pins"]
    report["closed_at"] = [e["function"] for e in places if e["kind"] == "reason"]
    report["exits"] = [[e["function"], e["form"], e["value"]] for e in places if e["kind"] == "exit"]
    report["enders"] = [[e["function"], e["text"], e["first"]] for e in places if e["kind"] == "ender"]
    report["stream_writes_outside"] = [[e["function"], e["text"]] for e in places
                                       if e["kind"] == "stream-write" and not e["inside"]]
    report["writers"] = sorted({e["function"] for e in places if e["kind"] == "writer"})


# ---- the command line ----
PATH_OPTIONS = ("release", "tree-archive", "lakefile", "pins", "checkers", "listing-program", "allowed", "work", "out",
                "export", "reference", "other", "result", "spec", "report")
class Parser(argparse.ArgumentParser):
    def print_help(self, file=None):   # the help text of -h goes to standard output through write_stream
        stdout_open()   # the start check, before a byte of the help text is written
        write_stream(self.format_help())


class _PathValue(argparse.Action):
    """A value of a path option, as the parser takes it (in any position, the = form or a prefix of the option the
    parser takes): an empty one is kept in the parser's list empty, whether or not a later value replaces it."""
    def __call__(self, parser, namespace, values, option_string=None):
        if values == "":
            parser.empty.append(self.dest.replace("_", "-"))
        if self.dest == "report":
            setattr(namespace, self.dest, (getattr(namespace, self.dest, None) or []) + [values])
        else:
            setattr(namespace, self.dest, values)


class _Help(argparse.Action):
    """-h: kept as asked; the help text is written once the whole command line is read, unless the parser took an
    empty path value, with or without a mode word."""
    def __init__(self, option_strings, dest, default=argparse.SUPPRESS, help=None):
        super().__init__(option_strings=option_strings, dest=dest, default=default, nargs=0, help=help)

    def __call__(self, parser, namespace, values, option_string=None):
        parser.helped = True


def parse(argv, build=False):
    ap = Parser(prog="lean_judge_run.py", exit_on_error=False, add_help=False, color=False)
    ap.empty, ap.helped = [], False
    ap.add_argument("-h", "--help", action=_Help, help="show this help message and exit")
    ap.add_argument("mode", choices=("run", "prove", "judge", "agree", "check-pins", "result", "statements", "probe",
                                     "places", "build"))
    for f in ("release", "tree-archive", "lakefile", "pins", "checkers", "listing-program", "allowed", "base", "head",
              "work", "out", "export", "reference", "other", "result", "spec"):
        ap.add_argument("--" + f, action=_PathValue if f in PATH_OPTIONS else "store")
    ap.add_argument("--group", action="append")
    ap.add_argument("--report", action=_PathValue)
    ap.add_argument("--jobs", type=int)
    if build:   # the build mode's own options: the parser takes them only for its mode word
        ap.add_argument("--module", action="append")
        ap.add_argument("--seconds")
        ap.add_argument("--memory-mb")
    ns = argparse.Namespace()
    try:
        a, fault = ap.parse_args(argv, ns), None
    except Exception as e:   # argparse.ArgumentError and anything else: the empty value, the help, or this
        a, fault = None, e
    if not build and getattr(ns, "mode", None) == "build":   # the command line read again with them
        return parse(argv, build=fault or True)
    if ap.empty:   # an empty path value taken: refused, with or without a mode word, -h before it or after
        raise Usage("--%s is given an empty value, where a path is needed" % min(ap.empty, key=PATH_OPTIONS.index))
    if ap.helped:   # the help text, when -h was taken and no empty path value was
        ap.print_help()
        raise SystemExit(0)
    if isinstance(build, Exception) and getattr(ns, "mode", None) != "build":   # its mode word is not build
        raise build   # after the second pass: the first pass's fault
    if fault is not None:
        raise fault
    for f in PATH_OPTIONS:   # an empty value is never read as "none asked": nothing is read, written or started
        v = getattr(a, f.replace("-", "_"))
        if v == "" or (type(v) is list and "" in v):
            raise Usage("--%s is given an empty value, where a path is needed" % f)
    if a.mode == "build":   # its setup lines, in this order, before the required options: nothing is read or started
        took = ("mode", "release", "tree_archive", "head", "work", "out", "module", "seconds", "memory_mb")
        other = [k for k, v in vars(a).items() if k not in took and v is not None]
        if other:   # the first in the parser's own order of its options
            raise Usage("the build mode takes no --%s" % other[0].replace("_", "-"))
        if not a.module:
            raise Usage("the build mode needs one or more --module")
        if not all(module_name_ok(m) for m in a.module):   # the run mode's own form; the value is never printed
            raise Usage("a --module is not of the closed module form")
        if len(set(a.module)) != len(a.module):
            raise Usage("a --module is given twice")
        for f in ("seconds", "memory_mb"):   # the whole value: one or more ASCII digits, the first not 0
            v, n = getattr(a, f), 0
            if type(v) is str and v != "" and v[0] != "0" and all("0" <= c <= "9" for c in v):
                try:
                    n = int(v)
                except ValueError:   # more digits than the interpreter converts
                    n = 0
            if n < 1:
                raise Usage("--%s is not a whole number above zero" % f.replace("_", "-"))
            setattr(a, f, n)
    need = {"run": ("release", "tree_archive", "lakefile", "pins", "checkers", "listing_program", "allowed", "base",
                    "head", "work", "out"),
            "prove": ("release", "work"),
            "judge": ("release", "export", "reference", "pins", "checkers", "listing_program", "allowed", "work",
                      "out"),
            "build": ("release", "tree_archive", "head", "work", "out"),
            "agree": ("report",), "check-pins": ("checkers",), "result": ("checkers", "result"),
            "statements": ("pins", "export", "other"), "probe": ("spec",), "places": ()}[a.mode]
    for f in need:
        if getattr(a, f) is None:
            raise Usage("--%s is required" % f.replace("_", "-"))
    if a.mode == "places" and any(v is not None for k, v in vars(a).items() if k not in ("mode", "out")):
        raise Usage("the places mode takes no option but --out")
    if a.jobs is None:
        a.jobs = 3
    if a.jobs < 1:
        raise Usage("--jobs must be at least 1")
    return a


NEW_ENDING = ".new"   # the new file beside the report: the report's file name with this ending


def write_report(path, report):
    """The report as ASCII-only JSON, no number that is not finite and no integer of more digits than the writer
    writes, written to a new file beside the path (made by exclusive creation) and moved onto the path by one rename;
    any fault before the rename is a setup line (Usage), the path is left as it was, and the new file is removed when
    this run holds it (named and left as it is when an interrupt comes before this run holds it); after the rename,
    a fault returns and an interrupt goes on as it is, with no word of the write."""
    try:
        data = (json.dumps(report, indent=1, sort_keys=True, allow_nan=False) + "\n").encode("ascii")
    except ValueError as e:
        if "Out of range float" in str(e):
            raise Usage("cannot write %s (the report holds a number that is not finite)" % path)
        if "integer string conversion" in str(e):   # a sum of counts, say, of more digits than the writer writes
            raise Usage("cannot write %s (the report holds an integer of more digits than this tool writes)" % path)
        raise Usage("cannot write %s (%s: %s)" % (path, type(e).__name__, e))
    except Exception as e:   # noqa: BLE001  (a report this tool cannot write: a setup line, never a traceback)
        raise Usage("cannot write %s (%s: %s)" % (path, type(e).__name__, e))
    new = str(path) + NEW_ENDING
    fd = None
    try:   # one guarded block from the creation on: no instant between the two where a fault goes unseen
        fd = os.open(new, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
        with os.fdopen(fd, "wb") as f:
            f.write(data)
        os.replace(new, path)
    except BaseException as e:
        if fd is None:   # the creation did not hand this run its file
            if isinstance(e, FileExistsError):
                raise Usage("cannot write %s: a file stands at %s, where the new file is made; remove it and run "
                            "again" % (path, new))
            if isinstance(e, OSError):
                raise Usage("cannot write %s (%s)" % (path, e.strerror or e))
            if os.path.lexists(new):   # made in the instant before its descriptor was held: named, never removed
                raise Usage("cannot write %s (%s); the new file %s may be this run's and is left as it is: remove "
                            "it and run again" % (path, type(e).__name__, new))
            if isinstance(e, Exception):   # a path refused before a file is made (U+0000, a lone surrogate)
                raise Usage("cannot write %s (this path cannot be given to the operating system)" % path)
            raise
        if not os.path.lexists(new):   # the rename was made: the path holds the new report, whole
            if isinstance(e, Exception):
                return
            raise
        try:   # the path is as it was: the new file this run made is removed
            os.unlink(new)
        except OSError as u:
            raise Usage("cannot write %s (%s); the new file %s could not be removed (%s)" % (
                path, getattr(e, "strerror", None) or type(e).__name__, new, u.strerror or u))
        if isinstance(e, OSError):
            raise Usage("cannot write %s (%s)" % (path, e.strerror or e))
        if isinstance(e, Exception):
            raise Usage("cannot write %s (%s: %s)" % (path, type(e).__name__, e))
        raise


def fail(mode, text):
    """The line of an exit 2 for a setup fault or a fault of standard output (the interrupt's line is written in
    main), on standard error when standard error can be written and none when it cannot: the fault of standard output
    when there was one (it stands before every other reason), else the setup line given; with mode None, the command
    line's form. Shown by runs, not by a row."""
    if _OUT_FAULT:
        text = "cannot write standard output (%s)" % _OUT_FAULT[0]
    emit("lean_judge_run %s: %s" % (mode, text) if mode else "lean_judge_run: %s" % text, err=True)
    return 2


def main(argv=None):
    try:
        return run_main(argv)
    except KeyboardInterrupt:
        STOP.set()   # each wait of start() stops its process and every descendant, in every thread
        emit("lean_judge_run: interrupted; every process it started is stopped", err=True)
        return 2


def run_main(argv):
    if sys.stderr is None or not _fd_open(2):   # standard error closed: its lines are dropped from the start
        _ERR_GONE.append(True)
    try:
        a = parse(argv)
    except StreamFault:   # the help text of -h could not be written, or the start check found standard output closed
        return fail(None, "")
    except Usage as u:
        return fail(None, str(u))
    except SystemExit as e:   # the help text's exit, code 0, once it is written (shown by runs of -h)
        return 2 if e.code else 0
    except Exception as e:   # argparse.ArgumentError and anything else: a setup line, never a traceback
        return fail(None, "cannot read the command line (%s)" % e)
    try:   # the start check: before a process is started, a file the command line names read, or a write
        stdout_open()
    except StreamFault:
        return fail(a.mode, "")
    refusals = Refusals()
    report = {"schema": SCHEMA, "mode": a.mode, "base": None, "release": None, "sandbox": None,
              "reference": {}, "groups": None, "judged": [], "refused": refusals.items}
    t0 = time.monotonic()
    try:
        if a.mode == "probe":
            return mode_probe(a.spec)
        if a.mode == "run":
            mode_run(a, refusals, report)
        elif a.mode == "build":
            mode_build(a, refusals, report)
        elif a.mode == "judge":
            mode_judge(a, refusals, report)
        elif a.mode == "prove":
            report["release"] = {"path": str(Path(a.release).resolve())}
            report["sandbox"] = step_prove(Path(a.release).resolve(), Path(a.work).resolve(), refusals)
        elif a.mode == "agree":
            mode_agree(a.report, refusals, report)
        elif a.mode == "check-pins":
            report["checkers"] = sorted(check_pins(read_json(a.checkers, "checkers"), refusals))
        elif a.mode == "result":
            ok = check_pins(read_json(a.checkers, "checkers"), refusals)
            res = read_json(a.result, "result")
            if type(res) is not dict or set(res) - {"checker", "group", "exit", "seconds", "memory_mb", "timed_out"} \
                    or type(res.get("checker")) is not str or res.get("checker") not in ok \
                    or type(res.get("exit")) is not int \
                    or not all(_num0(res.get(k)) for k in ("seconds", "memory_mb")) \
                    or ("timed_out" in res and type(res["timed_out"]) is not bool) \
                    or ("group" in res and type(res["group"]) is not str):
                raise Usage("result: %s is not one checker's result {checker, group?, exit, seconds, memory_mb, "
                            "timed_out?} of a checker the pins name (exit an integer, seconds and memory_mb each a "
                            "finite number not below 0, timed_out a boolean, group a text)" % a.result)
            judge_result(ok[res["checker"]], res, refusals, res.get("group", "export"))
            report["result"] = res
        elif a.mode == "statements":
            mode_statements(a, report)
        elif a.mode == "places":
            mode_places(refusals, report)
    except Usage as u:
        return fail(a.mode, str(u))
    except Exception as e:   # anything this tool did not foresee (a fault of standard output among it): one line
        return fail(a.mode, "cannot go on (%s: %s)" % (type(e).__name__, e))
    report["count"] = len(refusals)
    report["seconds"] = tenth(time.monotonic() - t0)
    try:
        if a.out:
            write_report(a.out, report)
        groups = "" if a.mode not in ("run", "judge", "agree") else ", %d groups %s" % (
            len(report["agree"]["sha256"]) if a.mode == "agree" else len(report["judged"]),
            "compared" if a.mode == "agree" else "judged")
        say("lean_judge_run %s: %d refused%s in %s s" % (a.mode, len(refusals), groups, report["seconds"]))
    except Usage as u:
        return fail(a.mode, str(u))
    except Exception as e:   # noqa: BLE001  (the summary line could not be written: one line, never a traceback)
        return fail(a.mode, "cannot go on (%s: %s)" % (type(e).__name__, e))
    return 1 if len(refusals) else 0


if __name__ == "__main__":
    sys.exit(main())
