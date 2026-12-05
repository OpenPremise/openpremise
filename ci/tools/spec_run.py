#!/usr/bin/env python3
"""GATE-SPEC-001: the gate tools specified by data rows (format paper r3.1).

    python3 -I -B ci/tools/spec_run.py --gate GATE --spec SPEC [--base-spec BASE_SPEC] [--root TREE]
                                       [--lean-report REPORT.json --axioms ALLOWED.json] [--out OUT_DIR]
                                       [--jobs auto|N] [--group-timings FILE]
                                       [--plan-only | --needs lean --lean LEAN --deferred DEFERRED.json | --needs root --deferred DEFERRED.json]
                                       [--needs kernel --kernel KERNEL [--head-tree TREE] [--laid-root DIR] --deferred DEFERRED.json]
    python3 -I -B ci/tools/spec_run.py --gate GATE --meta META.json [--lean LEAN] [--kernel KERNEL --head-tree TREE [--laid-root DIR]]
    python3 -I -B ci/tools/spec_run.py --kernel-user-count NAME [--end]

GATE is the base commit's copy of the repository: its ci/spec/TOOLS.json says how each tool is run and how its verdict
is read, and its ci/tools run every row. This file judges every row itself, by its own equality: a row's finding is
whether the canonical JSON of its expect (keys sorted, no whitespace, UTF-8) is, byte for byte, the canonical JSON of
its verdict, with no member set aside; it starts no other program to judge a row and writes neither document to a
file. SPEC is the change's ci/spec directory (a directory TOOLS.json gives to another row kind, as vocab/, is not read):
  VALUES.json        planted values, each assembled from parts; text in a fixture names one as {{v:NAME}}
  PLANTS.json        per self-test file, the plant ids it had when it was frozen, and its status
  DEFECTIVE.json     plants no row can state, each with a reason and a replacement
  groups/<owner>.json  additive rows owned by one contributor and their fixture group
  <group>/ROWS.json  the rows; <group>/BASES/ the named base trees and manifests rows use (templates, as text)
  shards/<stack>/<pack>/  the same ledgers, limited to 4 MiB together; each pack owns its BASES
  shards/legacy/<group>--NNNN/  segments of a root group, whose original BASES and identity still apply
  <group>/SUPERSEDED.json  rows retired by a proved Lean statement: the full row, the theorem and its pinned statement
  <group>/REPLACED.json    rows replaced in the open: the full row, the row that replaces it and why (with
                           REPLACED-2.json, REPLACED-3.json and onward, read after it, in that order)
BASE_SPEC is the base commit's ci/spec: each of its rows must be kept byte-identical (canonical JSON) in SPEC's rows or
moved, unchanged, into a SUPERSEDED or a REPLACED entry, each of its SUPERSEDED and REPLACED entries kept, and each of
its DEFECTIVE entries kept or moved, unchanged, into exactly one item of SPEC's DEFECTIVE `replaced` list while SPEC's
entries hold exactly one entry of its plant and that one is no entry of BASE_SPEC's, with BASE_SPEC's `replaced` items
kept unchanged, in order, before any SPEC adds, and each item SPEC adds holding an entry of BASE_SPEC's (each
DEFECTIVE.json, at SPEC and at BASE_SPEC, an object whose `entries` is a list of objects and whose `replaced`, absent
as [], is a list of objects of exactly `entry`, an object no entry of the same file's `entries` equals, and `because`,
a text not blank with no character below U+0020 and no U+007F; any other form is a setup error in the default mode);
each of its PLANTS ids stays unless its self-test file is `retired` in SPEC and absent from TREE; a DEFECTIVE
entry SPEC adds is named (DEFECTIVE-ADDED), and so is a `replaced` item SPEC adds (DEFECTIVE-REPLACED), for the
landing read.
No symlink under SPEC or BASE_SPEC, or on the path to a SUPERSEDED file, is
followed: each is a setup error. TREE is the change's tree, where a
SUPERSEDED theorem's file is read. REPORT.json and ALLOWED.json are the lean_check report and the axiom allow-list made
by the base's tools in the same run (never files of the change).

A row: {"id", "plant", "tool", "fixture", "args"?, "expect", "formal", "fixture_sha256"}. The fixture (kind git-tree) is
materialized in a scratch directory: a named base tree, the named manifest at ci/boundary/BOUNDARY.json, then the
overlay (path -> text) and bytes (path -> hex), committed once by a fixed identity and date; aux files (name -> text or
a named manifest) sit beside it; symlinks (path -> relative target inside the tree after {{v:}} substitution, never absolute,
escaping, through a .git segment, under another link, or resolving outside the tree once all exist) are made in
the fixture tree only, hashed by their target text (mode 120000). fixture_sha256 is sha256 over the sorted lines "<kind> <mode> <sha256> <path>" of every
file materialized, recomputed on every run, save a file the row's view places from the gate (tree_from_gate, below),
which adds no line: a row's pin stands across a change of the gate's copy, and what the row ran against is said by
the gate, whose view table it is, as its scripts are. Every git call of a row, the fixture's and its tool's (which
runs in the same environment), runs with git's background upkeep off, set in that environment (GIT_CONFIG_COUNT:
gc.auto 0, maintenance.auto false), so no git a row starts outlives its call; the setting is in no file of the
fixture and enters no line of the pin. The verdict is {"exit": the tool's exit, "refused": the sorted
distinct [rule, path] pairs of its report} ("refused" only when a report was written), plus "count" (the number of refusals)
and any optional key TOOLS.json lists for the tool, each only when the row's expect names it.
A row's (or step's) own args come after its view's and never re-set a flag the view's args set, by its name, a prefix
of it or its `=` form, unless the view's row_may_reset lists that flag exactly, with its kind: a `label`
([A-Za-z0-9._-], at most 64, no `..`) or a `path` inside the row's own work directory. Either is a setup error, judged
on the filled args (a {{got:}} value is held as a literal is), before the tool runs. Every other flag a row passes is
one its view's row_flags lists, exactly ({flag: kind, with + or * for one or more or any number of values}): a
`switch` (no value), a closed grammar (`label`, a commit `sha`, a `hex64` digest, a git `ref` under refs/, a record
`recref`; never `-`-led, no whitespace, `=` or `..`), an `enum(a|b)`, a path inside the row's `aux`, `tree` or `state`, anywhere in the `row`, or for `read` the row or the gate's oracle/public/. Any other flag, a prefix of
one, a value of the wrong kind or count, or a positional arg is a setup error, judged on the filled args.
A path value (a reset `path`, or a row flag of the kind aux, tree, state, row or read) is held twice, on the filled
value: first on its folded text (its `..` parts folded away as text), which must lie where its kind says with no
symlink on the way; then, once every arg has passed that test, on the value as written: its real path (every link on
the way followed, a part that does not exist taken as written) must be the real path of its folded text, or it is a
setup error (the value is another file by its real path). Both tests are made before the tool runs; for a row with
steps, before step 0's tool for every step that stands before the first step whose args, where present and not false,
are not a list of texts, and whose own args hold no {{got:}} reference, and again at each step before its tool.

Exit 0: every row's verdict equals its expect, every listed plant is covered, the base rows and entries are kept, and
        every supersession holds.
Exit 1: a row differs; a plant is uncovered, unknown or removed (PLANT-REMOVED); BASE-ROW-CHANGED;
        SUPERSESSION-CHANGED (the theorem's elaborated statement in the lean_check report, statements[theorem], is not
        the entry's statement_sha256 or is absent, or the theorem is not proved with allowed axioms: the row then runs
        again, live). The statement is never read from the source text.
Exit 2: setup: an assembled value present in a spec file's raw bytes, a fixture that differs from its pin, a row with
        no `formal`, an unknown tool, fixture kind or value (in a fixture or in an expect), a fixture symlink whose
        target is absolute or leaves the tree, a fixture path that leaves the tree once its values are substituted.
Fixture paths (overlay, bytes, symlinks, a history's files and deletions) may name values too; each is substituted,
then held to the tree (relative, no `..`, no `.git` segment).
Every live, superseded and replaced row in every group has a globally unique id. With each slash written as two
hyphens, the id has 1 to 64 ASCII letters, digits, full stops, underscores or hyphens, starting with a letter or
digit. Two such names that differ only in ASCII letter case collide. This is checked before execution or deferral.
A `history` fixture is an ordered list of commits {message, author?, committer?, files?, bytes?, delete?} (identities
as [name, email]); TOOLS may name a report field holding a commit sha (index_commits), read as the commit's 0-based place
in the fixture's history. An expect's `absent` lists value NAMES whose values must not occur in the tool's stdout,
stderr or report (the verdict lists those that do not; a leak reads as a missing name, and no value is ever printed);
its `mentions` lists text the tool's stdout or stderr must carry.
An expect may name planted values as {{v:NAME}} (a report's target text, for one): they are substituted in memory after
the raw-bytes scan, and the substituted expect is what is compared.

A REPLACED.json is a list of entries {"row", "by", "why"}, exactly those keys: "row" the base row whole and unchanged,
"by" the id of the row that replaces it, "why" one sentence, not empty. It keeps a base row whose stated value or
fixture must change because its tool changed: the old row is kept whole, the new row is named, nothing is edited in
place, and no Lean report or allow-list is needed. "by" names a row of the same group that is live, or is itself the row
of a REPLACED entry; the chain from any entry ends in a live row, holds no cycle, and keeps the same tool and the same
plant at every step. A row is replaced at most once; one live row may replace several. Ids stay unique across live,
superseded and replaced rows. A replaced row is never run, deferred or counted as run; its plant is covered only through
the live row at the end of its chain. A new entry (one the base does not hold) may hold only a row the base holds live,
in the same group. For each new entry the default mode prints `ROW-REPLACED <old id> by <new id>`, and after the
summary line, in every default-mode run, `spec_run: N replaced entries, M new in this change`. With no BASE_SPEC given
the runner cannot tell a new entry from an old one: it judges only each entry's form and its chain, prints no
ROW-REPLACED line, and the further line reads `spec_run: N replaced entries; no base given, so none is judged new`.
A malformed entry, or a fault of the chain (a "by" that names no row, a superseded row or another group's row, a cycle,
a change of tool or plant, a row replaced twice, a replaced id used again), is a setup error, exit 2, in every mode. A
fault of keeping the base (an entry whose row is not the base's live row, a base entry dropped) is BASE-ROW-CHANGED,
exit 1, judged once, in the default mode.
A group's entries stand in a set of files, each held to a bound: REPLACED.json, then REPLACED-2.json, REPLACED-3.json
and onward while they stand, numbered without a gap, read in number order as one list; every rule above reads that one
list, at SPEC as at BASE_SPEC (a row id stands in at most one entry across the set: the row is replaced once), and the
lines printed count across the set. Each file is a list, and each file after REPLACED.json holds at least one entry. A
gap in the numbering, a REPLACED-n.json with no REPLACED.json, a file of the set that is not a regular file, a later
file that is empty or no list, any other name in the group folder that reads REPLACED*.json with its letters' case
ignored (REPLACED-1.json, REPLACED-02.json, REPLACED-2.JSON), and a file of the set over 16777216 bytes is a setup
error, exit 2, in every mode, its line naming the file (a link is refused before, as under SPEC everywhere). The names
are read from the folder's listing, never looked up, so a filesystem that ignores case reads them as written.
The base's entries stand where they stood: each entry of the base's set is at the head in the same file, at the same
place, unchanged; new entries are appended to the base's last file or open the next, and an earlier file is never
written again. In the default mode with BASE_SPEC, an entry of the base the head holds elsewhere is
`BASE-ROW-CHANGED replaced <id> (the base holds it in <file> at entry <n>, ...)`, an entry the head appends to a file
before the base's last is `BASE-ROW-CHANGED replaced <id> (<file> gains an entry, ...)`, each exit 1, beside the lines
above (an entry dropped or changed reads as before).
Not established: that a replacement keeps what the old row showed. Work that would establish it: the landing read,
which is given each ROW-REPLACED line with its reason.
Not established: that a replacing row can be retired by a proved statement (a row that has replaced another cannot
later be moved to a superseded entry, because a chain must end in a live row and an old entry cannot be edited; it
fails closed as a setup error). Work that would establish it: let a chain end in a superseded entry whose statement
holds.

--meta runs this file over committed cases that prove it can fail; each case is a directory holding `spec/` and,
optionally, `base-spec/`, `root/`, `lean-report.json`, `axioms.json` and `deferred.json`, pinned by files_sha256; each
must give its stated exit, and print each of its `expect_lines` (substrings), if any (a setup error's message
counts as a printed line, so a refusal case names its refusal). A case that needs a symlink names
it in `make_links` ({path: relative target inside the case}); it is made in a scratch copy, never committed. A case
that needs a file past a size names it in `pad_to` ({path: bytes}, a regular file of the case, its bytes more than the
file's and at most twice the REPLACED bound): the scratch copy's file is given ASCII spaces at its end up to that size,
so no file the repository holds passes the bound. A case's
`mode` (all, plan or lean) is the mode it runs in; --lean, given with --meta, is the Lean its lean rows use.

Rows that need Lean. A TOOLS view with "needs": ["lean"] runs only where Lean is: its args name {{lean}}, filled from
this file's own --lean (never from a row: a row or step arg that names --lean, or {{lean}}, is a setup error).
  default mode   every other row runs; each lean row is DEFERRED (named, never passed) and listed, with the sha256 of
                 its canonical JSON, in OUT_DIR/DEFERRED.json;
  --plan-only    no row runs: DEFERRED.json is written and the exit is 0 (or 2 on a setup error);
  --needs lean   (with --lean and --deferred DEFERRED.json) only the lean rows run, and none of them unless the
                 spec's lean rows are exactly the deferred list (each id with its sha256): a lean row the list lacks
                 is LEAN-ROW-NOT-RUN, a listed row the spec lacks or has changed is DEFERRED-NOT-IN-SPEC, both exit 1
                 before Lean starts. The base rows and plants are judged once, in the default mode.
Rows that need root. A TOOLS view with "needs": ["root"] runs only in spec-root-rows, as root on a throwaway hosted VM,
the same way: deferred by name in the default mode (each DEFERRED.json entry names its need), and under --needs root
(euid 0, with --deferred) only the deferred root rows run, ROOT-ROW-NOT-RUN / DEFERRED-NOT-IN-SPEC as for lean. A root
row's work directory is 0755, so the producer user its tool drops to can reach the fixture. A root view may name
"run_as", a fixed local user the tool then runs as (runuser), with the row's work directory given to that user; a row
never names one. A run_as view may also fix "umask" (three octal digits): the tool then starts under it, as a host
runner does (the build_kernel harness views run under 077, the runner's own).
Rows that need the kernel. A TOOLS view with "kernel": true runs the kernel copy that spec_run's own --kernel names
(a regular file, no link, owned by root, not writable by group or others, executable by others; tested once at the
start of a --needs kernel or --meta run), never a script. Its keys are exactly kernel, needs (["kernel"]), run_as
(the local user the kernel runs as, shared only with its bounded kernel_oppack view, named by no producer_user of the table and no producer_user or
run_as of a live row's aux JSON), kernel_flags ({flag: [kinds]}, each kind tree, aux, state, label, head, profile or laid:
a profile value is, as the row writes it, with no placeholder, one label or two labels joined by one stroke /, and is
handed to the kernel as written, no path made from it and nothing opened by it) and kernel_seconds (1 to 120, else
120). Its rows are deferred and listed as the other needs' are (KERNEL-ROW-NOT-RUN /
DEFERRED-NOT-IN-SPEC), and run only under --needs kernel as root, where the user is looked up once. A kernel row
holds args and no steps: a word ([a-z][a-z0-9-]{0,31}), then pairs of a listed flag and its value; a value may name
{{tree}}, {{state}}, {{aux:NAME}} and, at its start only, {{head}} (a regular file under --head-tree, readable and
not writable by the kernel user up to that tree's top, digested before and after). A value of the kind laid is
{{laid}}/LABEL, {{laid}} at its start and nowhere else and LABEL one label or two joined by one stroke (the form of
the kind profile): it names the folder LABEL under --laid-root DIR (given beside --head-tree, under --needs kernel or
--meta only, a folder reached through no link: the job's profile folders of the head, laid by the gate's folder
tool). That folder is reached through no link, a link on the way to it a setup error naming the row, and holds
regular files and folders only, a link anywhere in it a setup error naming the row and the path. The kernel user can
write nothing of it, by the owner, group and other bits tested for a head file: no file in it, no folder in it, not
the folder itself, and no folder above it up to and with DIR; each a setup error naming the row and the path. Each
file in it is readable by that user, each folder in it and the folder itself one it can list and pass, and each
folder above it up to DIR one it can pass. The folder is digested before and after the kernel runs, as a head file
is: one sha256 over the sorted relative paths, each folder's as a folder and each file's with the file's sha256.
After the kernel ends the digest is compared first, a difference a setup error naming the row (its digest moved), and
the folder's form is held again after it, a fault a setup error of its own naming the row (off its form). A laid
value where the flag's kinds do not list laid, no --laid-root in the run, no such folder, {{laid}} and {{head}} in
one value, or a LABEL off its form is a setup error naming the row. A laid folder adds no line to the
row's pin, which stays over the row's own files: what the row ran over is said by the round (the head's tree, laid
by the base's tool), as the gate says of a file placed by tree_from_gate. No argument names --kernel, a
prefix of it or {{kernel}}, and none holds a control character. The kernel runs in the row's work directory (under
the run's own root folder, mode 0711, the work directory given to the user) with an empty environment, under
`unshare -n` and `setpriv` as that user with no groups, privileges or capabilities. Its run ends when its process
ends; the user's processes are counted before and after (and ended after), as are its entries under /tmp, /var/tmp
and /dev/shm, which spec_run never removes (a file a meta case hands the user by laid_kernel_owned aside: its case
folder is made under /tmp, and its laid folder's digest and form still hold it); a stream past 1048576 bytes or a run past the bound ends it, as a setup
error. Its expect names exit, stdout and stderr ({sha256, length, text?}, text given only where named, at most 1024
bytes and UTF-8), no_write (the work directory's listing before and after), state_count, state_globs and
state_files ({name: null | {sha256, length, text?}}). Optional claim_words maps up to 64 obligation ids to their
expected words. Each must occur exactly once in the claims list of the regular state/claims.json (at most 16 MiB).
--kernel-user-count NAME [--end], given alone, prints the
count of NAME's processes (with --end, ends them and counts again). A meta case may carry "table" (a view table
in the gate's place) and, in mode kernel, "kernel_stand_in", "head_tree", "head_other_writable", "laid_root" (a
folder of the case, as head_tree is), "laid_other_writable" (paths under it given the other write bit),
"laid_kernel_owned" (files under it given to the kernel user at mode 0444, once that user is looked up) and "without"
(of "kernel", "head-tree" and "laid-root").
An aux file may carry a path (segments of [A-Za-z0-9_.-]), a mode (100644, 100755 or 100600) and
"filled": true (its text's {{tree}}, {{state}}, {{gate}}, {{auxdir}} (the row's aux directory) and {{aux:NAME}} filled
for the row, after the fixture's pin is taken over the template). A view may read one JSON file under {{state}} by a glob ("state_json", exactly one match)
as the expect key "state_json_as" names, keeping the fields that key's expect object names; "state_globs" in an expect
maps state-relative globs to the count of files each matches. A view may fix keys of a row's aux JSON file ("pin":
{"aux": NAME, "set": {...}, "set_kernel": {...}}): a row whose file names any key the view sets (top level, or under
"kernel" for set_kernel) is a setup error, and the view's values (strings filled as an aux template) are written into
the file before the tool runs, so a privileged choice (which helper runs, as which user, where the build writes) is
always the base gate's, never a row's.

A view may read a second list: "list" names the report list and "list_pair" its fields, read as the verdict key of the
same name. Each entry is the list of its fields' JSON values (a field written `name?` reads whether the entry has it);
entries are kept once each and sorted by their canonical JSON, and the expect's entries go through the same function,
so neither the order of entries nor the order of keys inside a field decides equality.

A view may name "tree_from_gate": a sorted list of 1 to 16 tree paths, none twice, each relative, with no `..`, no
.git part and no empty or `.` part; a kernel view, or a view with needs, run_as or pin, that names it is a setup error,
and so is a list of any other form (each view of the table held so, whatever rows use it). Each named path is a
regular file of the gate reached through no link: one the gate lacks, or that is a directory or a link there, is a
setup error naming the view and the path, found before any row runs, in every mode. In each row of such a view the
named files are placed in the tree at the same paths, bytes equal to the gate's, mode 100755 where the gate's file is
executable by its owner and 100644 otherwise, before the fixture's commit. That is held by its outcome: after the
fixture's files are added and before its commit, each placed path must hold one index entry, at that mode, whose blob
is git's own unfiltered object id of the gate's file (hash-object --no-filters, in the fixture's repository), else a
setup error naming the row and the path; so each is a tracked file of the fixture, whatever ignore, attributes or
other file of the row's git reads (a row that needs such a file to cover a placed path uses a second view without
the key);
the pin takes no line over them. A row never names a placed path: a fixture whose base, manifest target, overlay,
bytes or symlinks hold one, a path under which one would stand or a path under one (a link there is a link on the way
to one), or a step whose write, edit or delete target is one or lies under one, is a setup error naming the row and
the path; a row that must plant a stand-in for such a file uses a second view of the same script without the key.
Such a view's rows are git-tree fixtures only: a history fixture is a setup error.

A row with "steps" in place of "expect" (and of "args") runs its tool once per step over one fixture and one
row-owned state directory ({{state}}, fresh per row). A step is {"args"?, "write"?, "edit"?, "delete"?, "expect"}:
write is {"tree/<path>" | "state/<path>": text}, edit is {target: {"from"?: source, "set": {key: value}}} (the JSON
object at source, or at target, with those top-level keys set, written to target), delete lists targets; the writes,
then the edits, then the deletions run before the step's tool. Step texts may name {{commit:N}} (the fixture history's N-th commit, from 0), {{script_sha256}}
(the sha256 of the gate's copy of the tool) and {{got:N:/pointer}} (a value of step N's report: a JSON pointer whose
segment `[key=value]` picks a list's first entry with that field). A step's expect may also name state_count (the
files under {{state}}) and state_fields (the sorted distinct key lists of its JSON files). The steps run in order; the
first whose verdict is not its expect stops the row, named ROW-DIFFERS <id> step <N>.
"""
import argparse
import hashlib
import hmac
import ipaddress
import json
import os
import re
import secrets
import shutil
import socket
import stat
import subprocess
import sys
import tempfile
import threading
import time
from collections import deque
from concurrent.futures import ThreadPoolExecutor
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

VALUE_REF = re.compile(r"\{\{v:([A-Za-z0-9_]+)\}\}")
STEP_REF = re.compile(r"\{\{(commit:([0-9]+)|script_sha256|got:([0-9]+):([^}]*)|gate_sha256:([^}]*))\}\}")
OUTPUT_FLAGS = ("--out", "--detail", "--out-dir")
FORMAL_NONE = "none yet"
ROW_ID_NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}")   # a row's id with each / written --
ROW_KEYS = {"id", "plant", "tool", "fixture", "args", "expect", "steps", "formal", "fixture_sha256"}
STEP_KEYS = {"args", "write", "edit", "delete", "expect"}
NEEDS = {"lean", "root", "kernel"}
RESERVED_EXPECT = {"exit", "refused", "count", "absent", "mentions", "state_count", "state_fields", "state_globs"}
AUX_MODES = {"100644": 0o644, "100755": 0o755, "100600": 0o600}
GATE_FILES_MAX = 16      # the most files one view places from the gate (tree_from_gate)
AUX_NAME = re.compile(r"[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*")
RUN_AS = re.compile(r"[a-z_][a-z0-9_-]{0,31}")
ENTRY_KEYS = {"row", "theorem", "file", "statement_sha256", "read_sha256", "disagreed"}
REPLACED_KEYS = {"row", "by", "why"}
REPLACEMENTS = {"tool-change", "host-row", "lean", "dropped"}
STATUSES = {"open", "covered", "blocked-host-row", "retired"}
KERNEL_KEYS = {"kernel", "needs", "run_as", "kernel_flags", "kernel_seconds"}
KERNEL_KINDS = {"tree", "aux", "state", "label", "head", "profile", "laid"}
KERNEL_EXPECT = {"exit", "stdout", "stderr", "no_write", "state_count", "state_globs", "state_files", "claim_words"}
CLAIM_WORDS = {"holds", "disproven", "not_established", "holds_on_assumed_code", "disproven_on_assumed_code",
               "holds_on_assumed_interpreter", "disproven_on_assumed_interpreter"}
CLAIMS_BOUND = 16 * 1024 * 1024
KERNEL_WORD = re.compile(r"[a-z][a-z0-9-]{0,31}")
KERNEL_FLAG = re.compile(r"--[a-z][a-z0-9-]*")
KERNEL_BAD_CHAR = re.compile("[\x00-\x1f\x7f-\x9f\u2028\u2029]")
KERNEL_PLACEHOLDER = re.compile(r"\{\{(?:tree|state|head|laid|aux:[A-Za-z0-9_./-]+)\}\}")
KERNEL_GATE_AUX = "{{gate}}/ci/spec/TOOLS.json\n"
STREAM_BOUND = 1048576   # the bytes a stream may hold; one more ends the kernel process
TEXT_BOUND = 1024        # a stream or state file is given as text only up to this length


class SetupError(Exception):
    pass


def canon(obj) -> bytes:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")


def load_json(p: Path):
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        raise SetupError(f"{p}: unreadable JSON ({e})")


def safe_rel(path: str) -> str:
    parts = Path(path).parts
    if not path or Path(path).is_absolute() or ".." in parts or any(x.lower() == ".git" for x in parts):
        raise SetupError(f"a fixture path must stay inside the tree: {path!r}")
    return path


def refuse_links(top: Path):
    """No symlink anywhere under a spec directory (never followed, so no runner bytes reach a fixture)."""
    if os.path.islink(top):
        raise SetupError(f"{top} is a symlink")
    for d, dirs, files in os.walk(top, followlinks=False):
        for n in dirs + files:
            if os.path.islink(os.path.join(d, n)):
                raise SetupError(f"{os.path.relpath(os.path.join(d, n), top)}: a symlink under {top.name}/ is refused")


def real_path_under(root: Path, rel: str) -> Path:
    """root/rel, refusing a symlink at any segment of rel."""
    cur = root
    for part in Path(safe_rel(rel)).parts:
        cur = cur / part
        if os.path.islink(cur):
            raise SetupError(f"{rel}: a symlink on the path is refused")
    return cur


# -- the gate's files a view places in its rows' trees (tree_from_gate)

def check_gate_files_form(t: dict, name: str):
    """A view's tree_from_gate, where it names the key: no kernel view, no needs, run_as or pin; a sorted list of 1 to
    GATE_FILES_MAX tree paths, none twice, each in the runner's path form and written as one (no empty or `.` part)."""
    if "tree_from_gate" not in t:
        return
    if "kernel" in t or t.get("needs") == ["kernel"]:
        raise SetupError(f"tool {name}: a view that names tree_from_gate is no kernel view")
    for k in ("needs", "run_as", "pin"):
        if k in t:
            raise SetupError(f"tool {name}: a view that names tree_from_gate carries no {k}")
    fg = t["tree_from_gate"]
    if not isinstance(fg, list) or not 1 <= len(fg) <= GATE_FILES_MAX or not all(isinstance(p, str) for p in fg):
        raise SetupError(f"tool {name}: tree_from_gate is a list of 1 to {GATE_FILES_MAX} tree paths")
    for p in fg:
        try:
            ok = safe_rel(p) == Path(p).as_posix() and len(Path(p).parts) > 0
        except SetupError:
            ok = False
        if not ok:
            raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which is not a tree path (relative, no `..`, "
                             "no .git part, no empty or `.` part)")
    for i, p in enumerate(fg):
        if p in fg[:i]:
            raise SetupError(f"tool {name}: tree_from_gate names {p!r} twice")
    if fg != sorted(fg):
        raise SetupError(f"tool {name}: tree_from_gate is not sorted")


def gate_file(gate: Path, name: str, p: str) -> Path:
    """The gate's own copy of a placed path: a regular file of the gate reached through no link."""
    try:
        f = real_path_under(gate, p)
    except SetupError:
        raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which is a link of the gate or lies under one")
    try:
        st = os.lstat(f)
    except FileNotFoundError:
        raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which the gate lacks")
    except NotADirectoryError:
        raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which lies under a file of the gate")
    if stat.S_ISDIR(st.st_mode):
        raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which is a directory of the gate")
    if not stat.S_ISREG(st.st_mode):
        raise SetupError(f"tool {name}: tree_from_gate names {p!r}, which is no regular file of the gate")
    return f


def gate_files_check(tools: dict, rows: list, gate: Path):
    """Before any row runs, in every mode: each view's tree_from_gate in its form, then each named file of a view a
    row of `rows` uses a regular file of the gate reached through no link."""
    for name, t in tools.items():
        if isinstance(t, dict):
            check_gate_files_form(t, name)
    for name in sorted({r["tool"] for _g, r in rows if isinstance(r.get("tool"), str)}):
        t = tools.get(name)
        for p in (t.get("tree_from_gate") or []) if isinstance(t, dict) else []:
            gate_file(gate, name, p)


def placed_of(t, name, gate: Path) -> dict:
    """{path: the gate's copy} of the files a row's view places in its tree; empty for a view without the key."""
    if not isinstance(t, dict) or "tree_from_gate" not in t:
        return {}
    return {p: gate_file(gate, name, p) for p in t["tree_from_gate"]}


# -- values

def load_values(spec: Path) -> dict:
    p = spec / "VALUES.json"
    doc = load_json(p) if p.is_file() else {}
    vals = {}
    for name, v in (doc.get("values") or {}).items():
        if not re.fullmatch(r"[A-Za-z0-9_]+", name) or not isinstance(v.get("parts"), list) or len(v["parts"]) < 2:
            raise SetupError(f"value {name!r}: a value is assembled from two parts or more")
        vals[name] = str(v.get("join", "")).join(str(x) for x in v["parts"])
    return vals


def scan_values(spec: Path, vals: dict):
    """No spec file's raw bytes may hold an assembled value: a spec can never leak the plant it names."""
    for f in sorted(p for p in spec.rglob("*") if p.is_file()):
        raw = f.read_bytes()
        for name, v in vals.items():
            if v.encode("utf-8") in raw:
                raise SetupError(f"{f.relative_to(spec).as_posix()}: holds the assembled value {name} in its raw bytes")


def subst_obj(obj, vals: dict):
    """An expect with {{v:NAME}} substituted in every string, in memory only (the raw-bytes scan has already run)."""
    if isinstance(obj, str):
        return subst(obj, vals)
    if isinstance(obj, list):
        return [subst_obj(x, vals) for x in obj]
    if isinstance(obj, dict):
        return {k: subst_obj(v, vals) for k, v in obj.items()}
    return obj


def subst(text: str, vals: dict) -> str:
    def one(m):
        if m.group(1) not in vals:
            raise SetupError(f"unknown value {{{{v:{m.group(1)}}}}}")
        return vals[m.group(1)]
    return VALUE_REF.sub(one, text)


# -- fixtures

def git(cwd: Path, *args, env=None):
    return subprocess.run(["git", "-C", str(cwd), *args], check=True, capture_output=True, text=True, env=env).stdout


def plain_name(v) -> bool:
    """One plain name: a text of 1 to 64 of the ASCII letters, digits, `.`, `-` and `_`, not `.`-led, and nothing else."""
    return isinstance(v, str) and re.fullmatch(r"[A-Za-z0-9_-][A-Za-z0-9._-]{0,63}", v) is not None


def placed_clash(rid, what: str, q: str, placed, link=False):
    """A fixture's own path q (from its base, manifest, overlay, bytes or symlinks: `what`) that is a placed path, a
    path under which one would stand (a link there: on the way to one), or a path under one: a setup error."""
    qp = Path(q).parts
    for p in placed:
        pp = Path(p).parts
        if qp == pp:
            raise SetupError(f"row {rid}: its {what} {'hold' if what == 'symlinks' else 'holds'} {q!r}, a path its "
                             "view places from the gate")
        if pp[:len(qp)] == qp:
            if link:
                raise SetupError(f"row {rid}: its symlinks hold {q!r}, a link on the way to the placed path {p!r}")
            raise SetupError(f"row {rid}: its {what} holds {q!r}, under which the placed path {p!r} would stand")
        if qp[:len(pp)] == pp:
            raise SetupError(f"row {rid}: its {what} {'hold' if what == 'symlinks' else 'holds'} {q!r}, under the "
                             f"placed path {p!r}")


def materialize(row: dict, group: Path, vals: dict, work: Path, env: dict, placed=None):
    """(tree dir, aux {name: path}, fixture sha256) for a row's fixture. `placed` ({path: the gate's copy}, from the
    row's view's tree_from_gate) is laid in the tree before its commit, and no line of the pin is taken over it."""
    fx = row["fixture"]
    placed = placed or {}
    if placed and isinstance(fx, dict) and fx.get("kind") == "history":
        raise SetupError(f"row {row['id']}: its view places files from the gate, and a history fixture takes none "
                         "(git-tree only)")
    if isinstance(fx, dict) and fx.get("kind") == "history":
        return materialize_history(row, fx, group, vals, work, env)
    if not isinstance(fx, dict) or fx.get("kind") != "git-tree":
        raise SetupError(f"row {row['id']}: fixture kind {fx.get('kind') if isinstance(fx, dict) else fx!r} is not one "
                         "this runner reads (git-tree, history)")
    unknown = set(fx) - {"kind", "base", "manifest", "overlay", "bytes", "symlinks", "aux"}
    if unknown:
        raise SetupError(f"row {row['id']}: fixture keys this runner does not read: {sorted(unknown)}")
    tree, auxd = work / "tree", work / "aux"
    tree.mkdir(parents=True)
    auxd.mkdir()
    files = {}
    if "base" in fx and not plain_name(fx["base"]):
        raise SetupError(f"row {row['id']}: base {fx['base']!r} is not one plain name")
    if fx.get("base"):
        b = group / "BASES" / fx["base"]
        if not b.is_dir():
            raise SetupError(f"row {row['id']}: no base tree {fx['base']!r}")
        for f in sorted(p for p in b.rglob("*") if p.is_file()):
            placed_clash(row["id"], "base", f.relative_to(b).as_posix(), placed)
            files[f.relative_to(b).as_posix()] = subst(f.read_text(encoding="utf-8"), vals).encode("utf-8")
    if "manifest" in fx and not plain_name(fx["manifest"]):
        raise SetupError(f"row {row['id']}: manifest {fx['manifest']!r} is not one plain name")
    if fx.get("manifest"):
        m = group / "BASES" / (fx["manifest"] + ".json")
        if not m.is_file():
            raise SetupError(f"row {row['id']}: no manifest {fx['manifest']!r}")
        placed_clash(row["id"], "manifest target", "ci/boundary/BOUNDARY.json", placed)
        files["ci/boundary/BOUNDARY.json"] = subst(m.read_text(encoding="utf-8"), vals).encode("utf-8")
    for p, t in (fx.get("overlay") or {}).items():
        placed_clash(row["id"], "overlay", safe_rel(subst(p, vals)), placed)
        files[safe_rel(subst(p, vals))] = subst(t, vals).encode("utf-8")
    for p, h in (fx.get("bytes") or {}).items():
        placed_clash(row["id"], "bytes", safe_rel(subst(p, vals)), placed)
        files[safe_rel(subst(p, vals))] = bytes.fromhex(h)
    git(tree, "init", "-q", "-b", "main", env=env)
    for p, data in files.items():
        f = tree / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(data)
    links = {safe_rel(subst(p, vals)): t for p, t in (fx.get("symlinks") or {}).items()}
    for p in links:
        placed_clash(row["id"], "symlinks", p, placed, link=True)
    for p, target in links.items():
        link = tree / p
        target = subst(target, vals) if isinstance(target, str) else target
        tparts = Path(target).parts
        if (not isinstance(target, str) or not target or Path(target).is_absolute()
                or any(x.lower() == ".git" for x in tparts)
                or not os.path.normpath(link.parent / target).startswith(os.path.normpath(tree) + os.sep)):
            raise SetupError(f"row {row['id']}: a fixture symlink's target must be relative and stay inside the tree: "
                             f"{p} -> {target!r}")
        cur = tree
        for part in Path(p).parts[:-1]:   # no link under a link: a path through an earlier link could leave the tree
            cur = cur / part
            if os.path.islink(cur):
                raise SetupError(f"row {row['id']}: a fixture symlink under another symlink is refused: {p}")
        try:
            link.parent.mkdir(parents=True, exist_ok=True)
            os.symlink(target, link)
        except OSError as e:   # e.g. a link listed after a path made under it: a setup fault, exit 2
            raise SetupError(f"row {row['id']}: the fixture symlink {p} cannot be made: {e.strerror}")
    root_real = os.path.realpath(tree)
    for p in links:   # and, once every link exists, each resolves inside the tree
        real = os.path.realpath(tree / p)
        if real != root_real and not real.startswith(root_real + os.sep):
            raise SetupError(f"row {row['id']}: a fixture symlink resolves outside the tree: {p}")
    for p, src in placed.items():   # the gate's own bytes, at the same path, tracked like any file of the fixture
        f = tree / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(src.read_bytes())
        os.chmod(f, 0o755 if os.stat(src).st_mode & stat.S_IXUSR else 0o644)
    git(tree, "add", "-A", env=env)
    if placed:   # held by its outcome: each placed path is in the index at its mode as the gate's unfiltered bytes
        index = {}
        for ent in git(tree, "ls-files", "-s", "-z", env=env).split("\0"):
            if ent:
                meta, path = ent.split("\t", 1)
                index.setdefault(path, []).append(meta.split())
        for p, src in placed.items():
            mode = "100755" if os.stat(src).st_mode & stat.S_IXUSR else "100644"
            blob = git(tree, "hash-object", "--no-filters", "--", str(src), env=env).strip()
            if p not in index:
                raise SetupError(f"row {row['id']}: its index holds no entry at the placed path {p!r}")
            if index[p] != [[mode, blob, "0"]]:
                raise SetupError(f"row {row['id']}: its index holds the placed path {p!r} at other bytes or another "
                                 "mode than the gate's")
    git(tree, "commit", "-q", "--allow-empty", "-m", "spec fixture", env=env)
    lines = []
    for ent in git(tree, "ls-files", "-s", "-z", env=env).split("\0"):
        if ent:
            meta, path = ent.split("\t", 1)
            if path in placed:   # a placed file is the gate's: it adds no line, so the pin stands across the gate
                continue
            mode = meta.split()[0]
            data = os.readlink(tree / path).encode("utf-8") if mode == "120000" else (tree / path).read_bytes()
            lines.append("tree %s %s %s" % (mode, hashlib.sha256(data).hexdigest(), path))
    aux = make_aux(row, fx, group, vals, auxd, lines)
    return tree, aux, hashlib.sha256(("\n".join(sorted(lines)) + "\n").encode("utf-8")).hexdigest()


def make_aux(row, fx, group, vals, auxd, lines):
    """The fixture's aux files (name -> text or a named manifest), each hashed into `lines`."""
    aux = {}
    for name, spec in (fx.get("aux") or {}).items():
        if not AUX_NAME.fullmatch(name) or ".." in name.split("/"):
            raise SetupError(f"row {row['id']}: aux name {name!r}")
        if set(spec) - {"text", "manifest", "mode", "filled"} or spec.get("mode", "100644") not in AUX_MODES:
            raise SetupError(f"row {row['id']}: aux {name!r} is {{text | manifest, mode?, filled?}}, mode one of "
                             f"{sorted(AUX_MODES)}")
        if "manifest" in spec and not plain_name(spec["manifest"]):
            raise SetupError(f"row {row['id']}: aux {name!r} manifest {spec['manifest']!r} is not one plain name")
        if "manifest" in spec:
            m = group / "BASES" / (spec["manifest"] + ".json")
            if not m.is_file():
                raise SetupError(f"row {row['id']}: no manifest {spec['manifest']!r}")
            data = subst(m.read_text(encoding="utf-8"), vals).encode("utf-8")
        else:
            data = subst(spec["text"], vals).encode("utf-8")
        f = auxd / name
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(data)
        mode = spec.get("mode", "100644")
        os.chmod(f, AUX_MODES[mode])
        aux[name] = f
        lines.append("aux %s %s %s" % (mode, hashlib.sha256(data).hexdigest(), name))
    return aux


def materialize_history(row, fx, group, vals, work, env):
    """(tree, aux, sha) for a `history` fixture: its commits in order, each with its message, identities, files and
    deletions; fixture_sha256 covers every commit's message, author, committer and files (mode, sha, path) in order."""
    unknown = set(fx) - {"kind", "commits", "aux"}
    if unknown or not isinstance(fx.get("commits"), list) or not fx["commits"]:
        raise SetupError(f"row {row['id']}: a history fixture is {{kind, commits (a non-empty list), aux?}}")
    tree, auxd = work / "tree", work / "aux"
    tree.mkdir(parents=True)
    auxd.mkdir()
    git(tree, "init", "-q", "-b", "main", env=env)
    lines = []
    for i, c in enumerate(fx["commits"]):
        if not isinstance(c, dict) or set(c) - {"message", "author", "committer", "files", "bytes", "delete"}:
            raise SetupError(f"row {row['id']}: commit {i} has keys a history commit does not take")
        e = dict(env)
        for role in ("author", "committer"):
            if c.get(role):
                if not (isinstance(c[role], list) and len(c[role]) == 2):
                    raise SetupError(f"row {row['id']}: commit {i} {role} is [name, email]")
                e["GIT_%s_NAME" % role.upper()], e["GIT_%s_EMAIL" % role.upper()] = (subst(x, vals) for x in c[role])
            who = e["GIT_%s_NAME" % role.upper()] + "\0" + e["GIT_%s_EMAIL" % role.upper()]
            lines.append("c%04d %s %s" % (i, role, hashlib.sha256(who.encode("utf-8")).hexdigest()))
        files = {safe_rel(subst(p, vals)): subst(t, vals).encode("utf-8") for p, t in (c.get("files") or {}).items()}
        files.update({safe_rel(subst(p, vals)): bytes.fromhex(h) for p, h in (c.get("bytes") or {}).items()})
        for p, data in files.items():
            f = tree / p
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(data)
            lines.append("c%04d file 100644 %s %s" % (i, hashlib.sha256(data).hexdigest(), p))
        for p in (safe_rel(subst(d, vals)) for d in c.get("delete") or []):
            (tree / p).unlink()
            lines.append("c%04d delete %s" % (i, p))
        msg = subst(c.get("message") or "", vals)
        lines.append("c%04d message %s" % (i, hashlib.sha256(msg.encode("utf-8")).hexdigest()))
        git(tree, "add", "-A", env=e)
        git(tree, "commit", "-q", "--allow-empty", "-m", msg, env=e)
    aux = make_aux(row, fx, group, vals, auxd, lines)
    return tree, aux, hashlib.sha256(("\n".join(sorted(lines)) + "\n").encode("utf-8")).hexdigest()


# -- running a row

def tool_of(row: dict, tools: dict) -> dict:
    t = tools.get(row["tool"])
    if not isinstance(t, dict) or not (t.get("script") or t.get("kernel") is True):
        raise SetupError(f"row {row['id']}: tool {row['tool']!r} is not in TOOLS.json")
    needs_of(t, row["tool"])
    return t


def needs_of(t: dict, name: str) -> set:
    n = t.get("needs") or []
    if not isinstance(n, list) or set(n) - NEEDS or len(n) > 1:
        raise SetupError(f"tool {name}: needs is a list of at most one of {sorted(NEEDS)}")
    if "kernel" in t or n == ["kernel"]:
        check_kernel_view(t, name)
    if t.get("run_as") is not None and (n not in (["root"], ["kernel"]) or not isinstance(t["run_as"], str) or not RUN_AS.fullmatch(t["run_as"])):
        raise SetupError(f"tool {name}: run_as is a local user name, only in a view that needs root")
    if t.get("umask") is not None and (not t.get("run_as") or not isinstance(t["umask"], str)
                                       or not re.fullmatch(r"[0-7]{3}", t["umask"])):
        raise SetupError(f"tool {name}: umask is three octal digits, only in a run_as view")
    pv = t.get("pin")
    if pv is not None and (not isinstance(pv, dict) or not isinstance(pv.get("aux"), str) or set(pv) - {"aux", "set", "set_kernel"}
                           or not all(isinstance(pv.get(k) or {}, dict) for k in ("set", "set_kernel"))):
        raise SetupError(f"tool {name}: pin is {{aux, set?, set_kernel?}}")
    return set(n)


def check_kernel_view(t: dict, name: str):
    """A kernel view: exactly the keys kernel (true), needs (["kernel"]), run_as, kernel_flags and kernel_seconds."""
    for k in sorted(set(t) - KERNEL_KEYS):
        raise SetupError(f"tool {name}: a kernel view's keys are {', '.join(sorted(KERNEL_KEYS))}; it carries {k}")
    if t.get("kernel") is not True or t.get("needs") != ["kernel"]:
        raise SetupError(f"tool {name}: a view that needs kernel carries kernel: true, and a kernel view's needs are "
                         "exactly [\"kernel\"]")
    if not isinstance(t.get("run_as"), str) or not RUN_AS.fullmatch(t["run_as"]):
        raise SetupError(f"tool {name}: a kernel view carries run_as, the local user name its kernel runs as")
    fl = t.get("kernel_flags")
    if not isinstance(fl, dict) or not all(
            isinstance(f, str) and KERNEL_FLAG.fullmatch(f) and isinstance(ks, list) and ks
            and all(isinstance(k, str) and k in KERNEL_KINDS for k in ks) and len(set(ks)) == len(ks)
            for f, ks in fl.items()):
        raise SetupError(f"tool {name}: kernel_flags maps each flag to a list of distinct kinds of "
                         f"{sorted(KERNEL_KINDS)}")
    sec = t.get("kernel_seconds", 120)
    if not isinstance(sec, int) or isinstance(sec, bool) or not 1 <= sec <= 120:
        raise SetupError(f"tool {name}: kernel_seconds is an integer from 1 to 120")


def row_need(row: dict, tools: dict):
    """The one need of a row's view (lean, root) or None."""
    t = tools.get(row["tool"])
    n = needs_of(t, row["tool"]) if isinstance(t, dict) else set()
    return next(iter(n)) if n else None


def row_sha(row: dict) -> str:
    return hashlib.sha256(canon(row)).hexdigest()


def norm_entries(entries) -> list:
    """Each entry once, sorted by its canonical JSON (so key order inside a field never decides): both sides use it."""
    if not isinstance(entries, list):
        return entries
    uniq = {canon(x): x for x in entries}
    return [json.loads(k) for k in sorted(uniq)]


def entry_field(e: dict, k: str):
    return (k[:-1] in e) if k.endswith("?") else e.get(k)


def norm_expect(exp: dict, t: dict) -> dict:
    lk = t.get("list_as") or t.get("list")
    if lk and lk in exp:
        return dict(exp, **{lk: norm_entries(exp[lk])})
    return exp


def pointer(doc, ptr: str, rid: str):
    """A JSON pointer into a step's report; a segment [key=value] picks a list's first entry with that field."""
    segs = re.findall(r"/(\[[^\]]*\]|[^/\[]*)", ptr)   # a [key=value] segment is whole: its value may hold a /
    if not ptr.startswith("/") or "".join("/" + s for s in segs) != ptr:
        raise SetupError(f"row {rid}: a got pointer is /segment/... ([key=value] picks an entry): {ptr!r}")
    cur = doc
    for seg in segs:
        m = re.fullmatch(r"\[([^=\]]+)=([^\]]*)\]", seg)
        seg = seg.replace("~1", "/").replace("~0", "~")
        if m and isinstance(cur, list):
            cur = next((e for e in cur if isinstance(e, dict) and e.get(m.group(1)) == m.group(2)), None)
        elif isinstance(cur, list) and seg.isdigit() and int(seg) < len(cur):
            cur = cur[int(seg)]
        elif isinstance(cur, dict) and seg in cur:
            cur = cur[seg]
        else:
            cur = None
        if cur is None:
            raise SetupError(f"row {rid}: the got pointer {ptr!r} names nothing in its step's report")
    return cur if isinstance(cur, str) else json.dumps(cur, sort_keys=True, separators=(",", ":"))


BUS_HOST = "localhost"   # loopback only: the stub never listens beyond this machine


class BusStub:
    """A local fixture service for one row, not a bus: it answers atlas_lane_queue queries (one record by
    addressee and sequence) from the row's own aux bus.json, refuses any token but the row's, keeps nothing, relays
    nothing, and stops when the row ends."""

    # A parallel fixture must not acquire a just-released port while its owner checks that it closed.
    port_lock = threading.Lock()

    def __init__(self, bus_file: Path, state: Path, rid: str):
        try:
            doc = json.loads(bus_file.read_text(encoding="utf-8"))
        except (OSError, ValueError) as e:
            raise SetupError(f"row {rid}: bus.json is not readable JSON ({e})")
        recs = doc.get("records") if isinstance(doc, dict) else None
        if not isinstance(recs, list) or not all(isinstance(r, dict) and {"id", "sequence", "addressee"} <= set(r)
                                                for r in recs):
            raise SetupError(f"row {rid}: bus.json is {{records: [{{id, sequence, addressee, ...}}]}}")
        self.token = secrets.token_hex(16)
        self.token_file = state / "atlas-token"
        # created 0600 at open, never at a wider mode, never through a link, never over an existing file
        fd = os.open(self.token_file, os.O_CREAT | os.O_EXCL | os.O_WRONLY | os.O_NOFOLLOW, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(self.token + "\n")
        stub = self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *a):
                pass

            def do_POST(self):
                if not hmac.compare_digest((self.headers.get("X-Atlas-Token") or "").encode(), stub.token.encode()):
                    self.send_response(403)
                    self.end_headers()
                    return
                try:
                    body = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)))
                    a = body["params"]["arguments"]
                    assert body["params"]["name"] == "atlas_lane_queue"
                    want = int(a["after"]) + 1
                except (ValueError, KeyError, TypeError, AssertionError):
                    self.send_response(400)
                    self.end_headers()
                    return
                rows = [r for r in recs if r["addressee"] == a.get("addressee") and int(r["sequence"]) == want]
                out = json.dumps({"result": {"content": [{"type": "text", "text": json.dumps({"records": rows})}]}})
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(out.encode("utf-8"))
        with self.port_lock:
            self.server = ThreadingHTTPServer((BUS_HOST, 0), Handler)
        if not ipaddress.ip_address(self.server.server_address[0]).is_loopback:   # e.g. an unusual hosts file
            self.server.server_close()
            raise SetupError(f"row {rid}: the bus stub would listen off the loopback "
                             f"({BUS_HOST} resolved to {self.server.server_address[0]}): refused")
        self.port = self.server.server_address[1]
        self.url = "http://" + BUS_HOST + ":" + str(self.port) + "/mcp"
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def close(self) -> bool:
        """Stop it; True when nothing listens on its port afterwards."""
        self.server.shutdown()
        with self.port_lock:
            self.server.server_close()
            try:
                socket.create_connection((BUS_HOST, self.port), timeout=1).close()
                return False
            except OSError:
                return True


class Ctx:
    """What a row's texts may name: the fixture, its state directory, its history, its tool, the earlier reports."""

    def __init__(self, row, t, gate, tree, aux, work, env, lean):
        self.row, self.t, self.tree, self.aux, self.env, self.lean = row, t, tree, aux, env, lean
        self.gate = gate
        self.state = work / "state"
        self.state.mkdir()
        self.script = None if t.get("kernel") else gate / t["script"]
        self.reports, self._commits = [], None
        self.bus = None   # the row's BusStub, when its fixture carries an aux bus.json
        self.placed = {Path(p).parts for p in t.get("tree_from_gate") or []}   # the view's files from the gate

    def commits(self):
        if self._commits is None:
            self._commits = git(self.tree, "rev-list", "--reverse", "HEAD", env=self.env).split()
        return self._commits

    def refs(self, a: str) -> str:
        rid = self.row["id"]

        def one(m):
            if m.group(1) == "script_sha256":
                return hashlib.sha256(self.script.read_bytes()).hexdigest()
            if m.group(5) is not None:   # a file of the gate archive, by its path inside it
                f = real_path_under(self.gate, m.group(5))
                if not f.is_file():
                    raise SetupError(f"row {rid}: gate_sha256 names {m.group(5)!r}, which is not a file of the gate")
                return hashlib.sha256(f.read_bytes()).hexdigest()
            if m.group(2) is not None:
                n = int(m.group(2))
                if n >= len(self.commits()):
                    raise SetupError(f"row {rid}: the fixture has no commit {n}")
                return self.commits()[n]
            n = int(m.group(3))
            if n >= len(self.reports) or self.reports[n] is None:
                raise SetupError(f"row {rid}: got names step {n}, which has no report before this step")
            return pointer(self.reports[n], m.group(4), rid)
        return STEP_REF.sub(one, a)

    def fill(self, a: str, report: Path, from_tools: bool) -> str:
        if not from_tools:
            head = a.split("=", 1)[0]
            if "{{lean}}" in a or ("lean" in needs_of(self.t, self.row["tool"]) and len(head) >= 3
                                   and head.startswith("--") and "--lean".startswith(head)):
                raise SetupError(f"row {self.row['id']}: a row never names Lean (spec_run's own --lean does): {a!r}")
        a = a.replace("{{tree}}", str(self.tree)).replace("{{report}}", str(report)).replace("{{state}}", str(self.state))
        a = a.replace("{{gate}}", str(self.gate))
        if "{{atlas}}" in a or "{{atlas_token}}" in a:
            if self.bus is None:
                raise SetupError(f"row {self.row['id']}: it names the bus stub, and its fixture carries no aux bus.json")
            if "{{atlas}}" in a and not from_tools:
                raise SetupError(f"row {self.row['id']}: a row never names the bus URL (its view does): {a!r}")
            a = a.replace("{{atlas}}", self.bus.url).replace("{{atlas_token}}", str(self.bus.token_file))
        if "{{lean}}" in a:
            if self.lean is None:
                raise SetupError(f"row {self.row['id']}: its tool needs Lean, and this run has no --lean")
            a = a.replace("{{lean}}", str(self.lean))
        for name, p in self.aux.items():
            a = a.replace("{{aux:%s}}" % name, str(p))
        a = self.refs(a)
        if "{{" in a:
            raise SetupError(f"row {self.row['id']}: an unfilled placeholder in {a!r}")
        return a

    def fill_aux(self, text: str) -> str:
        """A filled aux file's text: the row's own tree, state, gate and aux paths, nothing else."""
        text = text.replace("{{tree}}", str(self.tree)).replace("{{state}}", str(self.state)).replace("{{gate}}", str(self.gate))
        text = text.replace("{{auxdir}}", str(self.tree.parent / "aux"))
        for name, p in self.aux.items():
            text = text.replace("{{aux:%s}}" % name, str(p))
        if "{{" in text:
            raise SetupError(f"row {self.row['id']}: a filled aux file names a placeholder other than tree, state, gate, auxdir, aux")
        return text

    def target(self, key: str, vals: dict) -> Path:
        key = subst(key, vals)
        if "{{gate}}" in key:
            raise SetupError(f"row {self.row['id']}: the gate is read-only: a step never writes, edits or deletes in it")
        top, _, rel = key.partition("/")
        if top not in ("tree", "state") or not rel:
            raise SetupError(f"row {self.row['id']}: a step target is tree/<path> or state/<path>: {key!r}")
        rel = self.refs(rel)
        if top == "tree" and any(Path(rel).parts[:len(pp)] == pp for pp in self.placed):
            raise SetupError(f"row {self.row['id']}: a step's write, edit or delete target {key!r} is a path its view "
                             "places from the gate, or under one")
        return real_path_under(self.tree if top == "tree" else self.state, rel)


def step_ops(step: dict, ctx: Ctx, vals: dict):
    """A step's writes, then its edits, then its deletions, each before the step's tool runs."""
    rid = ctx.row["id"]
    for key, text in (step.get("write") or {}).items():
        f = ctx.target(key, vals)
        f.parent.mkdir(parents=True, exist_ok=True)
        text = ctx.refs(subst(text, vals))
        if "{{atlas_token}}" in text:
            if ctx.bus is None:
                raise SetupError(f"row {rid}: it names the bus stub's token, and its fixture carries no aux bus.json")
            text = text.replace("{{atlas_token}}", str(ctx.bus.token_file))
        f.write_bytes(text.encode("utf-8"))
    for key, ed in (step.get("edit") or {}).items():
        if not isinstance(ed, dict) or set(ed) - {"from", "set"} or not isinstance(ed.get("set"), dict):
            raise SetupError(f"row {rid}: an edit is {{from?, set}}")
        f = ctx.target(key, vals)
        src = ctx.target(ed["from"], vals) if ed.get("from") else f
        try:
            obj = json.loads(src.read_text(encoding="utf-8"))
        except (OSError, ValueError) as e:
            raise SetupError(f"row {rid}: an edit's source is not readable JSON ({e})")
        if not isinstance(obj, dict):
            raise SetupError(f"row {rid}: an edit's source is not a JSON object")
        for k, v in ed["set"].items():
            obj[k] = ctx.refs(subst(v, vals)) if isinstance(v, str) else v
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(json.dumps(obj, sort_keys=True), encoding="utf-8")
    for key in step.get("delete") or []:
        f = ctx.target(key, vals)
        if not f.is_file():
            raise SetupError(f"row {rid}: a step deletes {key!r}, which is not there")
        f.unlink()


def verdict(row: dict, tools: dict, gate: Path, tree: Path, aux: dict, work: Path, env: dict, vals: dict,
            lean=None, closed=None, kern=None):
    """(got, expected, the index of the step that stopped the row or None). A row whose fixture carries an aux
    bus.json runs with its own bus stub, stopped when the row ends (also on error); `closed` gets whether it is gone."""
    t = tool_of(row, tools)
    ctx = Ctx(row, t, gate, tree, aux, work, env, lean)
    for name, spec in (row["fixture"].get("aux") or {}).items():
        if spec.get("filled"):
            f = aux[name]
            f.write_text(ctx.fill_aux(f.read_text(encoding="utf-8")), encoding="utf-8")
            os.chmod(f, AUX_MODES[spec.get("mode", "100644")])
    if t.get("kernel"):   # a kernel row: its own run, no view args, no report, no pin, no bus
        return kernel_run(row, t, ctx, work, vals, kern), subst_obj(row["expect"], vals), None
    pv = t.get("pin")
    if pv:   # the view's fixed keys: a row never names them, the base gate's values are written in
        f = aux.get(pv["aux"])
        if f is None:
            raise SetupError(f"row {row['id']}: its view reads an aux {pv['aux']!r} the fixture does not carry")
        try:
            doc = json.loads(f.read_text(encoding="utf-8"))
        except ValueError as e:
            raise SetupError(f"row {row['id']}: aux {pv['aux']} is not JSON ({e})")
        if not isinstance(doc, dict) or not isinstance(doc.get("kernel", {}), dict):
            raise SetupError(f"row {row['id']}: aux {pv['aux']} is not an object with an object kernel")
        named = sorted(set(doc) & set(pv.get("set") or {})) + \
            sorted("kernel." + k for k in set(doc.get("kernel", {})) & set(pv.get("set_kernel") or {}))
        if named:
            raise SetupError(f"row {row['id']}: its {pv['aux']} names {', '.join(named)}, which only its view sets")
        def filled(v):
            return ctx.fill_aux(v) if isinstance(v, str) else [filled(x) for x in v] if isinstance(v, list) else v
        for k, v in (pv.get("set") or {}).items():
            doc[k] = filled(v)
        if pv.get("set_kernel"):
            doc.setdefault("kernel", {})
            for k, v in pv["set_kernel"].items():
                doc["kernel"][k] = filled(v)
        f.write_text(json.dumps(doc, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    if t.get("run_as"):   # the row's work directory is the run_as user's: its tool runs as that user (root rows only)
        import pwd
        try:
            pw = pwd.getpwnam(t["run_as"])
        except KeyError:
            raise SetupError(f"tool {row['tool']}: its run_as {t['run_as']} is no user of this machine")
        for d, dirs, files in os.walk(work):
            for n in [d] + [os.path.join(d, x) for x in dirs + files]:
                try:
                    os.lchown(n, pw.pw_uid, pw.pw_gid)
                except FileNotFoundError:   # gone between the walk's listing and this call: no entry to hand
                    continue
    if "bus.json" in aux:
        ctx.bus = BusStub(aux["bus.json"], ctx.state, row["id"])
    try:
        return verdict_runs(row, t, ctx, work, vals)
    finally:
        if ctx.bus is not None:
            ok = ctx.bus.close()
            if closed is not None:
                closed.append(ok)


def verdict_runs(row: dict, t: dict, ctx, work: Path, vals: dict):
    if "steps" not in row:
        exp = norm_expect(subst_obj(row["expect"], vals), t)
        return one_run(row, t, ctx, row.get("args") or [], row["expect"], work / "report.json", vals), exp, None
    gots, exps = [], [norm_expect(subst_obj(step["expect"], vals), t) for step in row["steps"]]
    # The lead: the index of the first step whose args, where present and not false, is not a list whose every member
    # is a text (the count of steps where there is none). The two loops below, before step 0's tool, run over the
    # steps before the lead and no other: first the standing check, which needs no fill, for each of them, in order;
    # then both tests on each of them whose args can be filled.
    lead = next((i for i, step in enumerate(row["steps"]) if step.get("args") and not (
        isinstance(step["args"], list) and all(isinstance(a, str) for a in step["args"]))), len(row["steps"]))
    for step in row["steps"][:lead]:
        check_row_args(row, t, [subst(a, vals) for a in step.get("args") or []])
    early = []
    for i, step in enumerate(row["steps"][:lead]):
        own = [subst(a, vals) for a in step.get("args") or []]
        if not any("{{got:" in a for a in own):
            filled, paths = [ctx.fill(a, work / ("report-%d.json" % i), False) for a in own], []
            check_row_flags(row, t, filled, ctx.state.parent, paths)
            check_row_list(row, t, filled, ctx.state.parent, ctx.gate, paths)
            early.append(paths)
    for paths in early:   # then the second test, once every such step has passed today's checks
        check_real_paths(row, paths)
    for i, step in enumerate(row["steps"]):
        step_ops(step, ctx, vals)
        report = work / ("report-%d.json" % i)
        gots.append(one_run(row, t, ctx, step.get("args") or [], step["expect"], report, vals))
        try:
            ctx.reports.append(json.loads(report.read_text(encoding="utf-8")) if report.is_file() else None)
        except ValueError:
            ctx.reports.append(None)
        if canon(gots[-1]) != canon(exps[i]):
            return {"steps": gots}, {"steps": exps}, i
    return {"steps": gots}, {"steps": exps}, None


# -- the kernel view: the tree's own kernel copy run on a row's argument list, as the view's own local user

class Kern:
    """What a run gives its kernel rows: the kernel copy (--kernel), the head tree (--head-tree), the laid root
    (--laid-root), the kernel user's
    name and ids (looked up once, before the first kernel row) and the run's own folder for their work directories."""

    def __init__(self, kernel=None, head=None, laid=None):
        self.kernel, self.head, self.laid = kernel, head, laid
        self.laid_owned = []   # a meta case's laid files given to the kernel user, mode 0444 (laid_kernel_owned)
        self.user = self.uid = self.gid = None
        self.root = self.own_root = None   # own_root: a run folder judge made, and removes
        # two optional calls of a caller that imports this file (the premise gate's kernel step), each handed
        # exactly (the row's id, its tree, its work folder): after the fixture's pin compare and after verdict
        # returns; a run that sets neither is this runner as it stands (kern_call)
        self.after_pin = self.after_verdict = None


def check_kernel_copy(path: str, what: str = "--kernel"):
    """A regular file that is no link, owned by the superuser, with no write bit for group or others and an execute
    bit for others."""
    try:
        st = os.lstat(path)
    except OSError:
        st = None
    if (st is None or stat.S_ISLNK(st.st_mode) or not stat.S_ISREG(st.st_mode) or st.st_uid != 0
            or st.st_mode & 0o022 or not st.st_mode & 0o001):
        raise SetupError(f"{what} names no regular file that is no link, owned by the superuser, not writable by "
                         "group or others and executable by others")


def kernel_user(name: str, what: str):
    """(uid, gid) of a local user by the machine's user database; no such user, or a uid or gid of 0, is refused."""
    import pwd
    try:
        pw = pwd.getpwnam(name)
    except KeyError:
        raise SetupError(f"{what}: its kernel user {name} is no user of this machine")
    if pw.pw_uid == 0 or pw.pw_gid == 0:
        raise SetupError(f"{what}: its kernel user {name} has the uid or gid 0")
    return pw.pw_uid, pw.pw_gid


def user_procs(uid: int) -> list:
    """The ids of the processes whose status Uid: line holds uid in any of its four fields."""
    pids = []
    for e in os.listdir("/proc"):
        if not e.isdigit():
            continue
        try:
            with open(f"/proc/{e}/status", encoding="utf-8", errors="replace") as fh:
                for line in fh:
                    if line.startswith("Uid:"):
                        if str(uid) in line.split()[1:5]:
                            pids.append(int(e))
                        break
        except OSError:   # gone between the listing and the read: not counted
            continue
    return pids


def end_user_procs(uid: int) -> int:
    """SIGKILL every process of uid, then count again for at most five seconds; the count after."""
    import signal
    import time
    for pid in user_procs(uid):
        try:
            os.kill(pid, signal.SIGKILL)
        except OSError:
            pass
    stop = time.monotonic() + 5
    left = user_procs(uid)
    while left and time.monotonic() < stop:
        time.sleep(0.1)
        left = user_procs(uid)
    return len(left)


TMP_TOPS = ("/tmp", "/var/tmp", "/dev/shm")


def tmp_owned(uid: int, skip=None, handed=()) -> int:
    """The entries uid owns under /tmp, /var/tmp and /dev/shm, found without following a link, skip's folder aside,
    and aside each file of handed: the files the superuser gave the user itself (a meta case's laid_kernel_owned,
    whose case folder is made under the temporary folder); that file is still held, as part of its laid folder."""
    n, given = 0, {os.path.realpath(q) for q in handed}
    for top in TMP_TOPS:
        for d, dirs, files in os.walk(top, followlinks=False):
            if skip is not None:
                dirs[:] = [x for x in dirs if os.path.join(d, x) != str(skip)]
            for x in dirs + files:
                q = os.path.join(d, x)
                try:
                    st = os.lstat(q)
                except OSError:
                    continue
                n += st.st_uid == uid and not (stat.S_ISREG(st.st_mode) and os.path.realpath(q) in given)
    return n


def listing(top: Path) -> list:
    """Each entry under top: its path, its kind, its mode and, for a regular file, its sha256."""
    out = []
    for d, dirs, files in os.walk(top, followlinks=False):
        for x in sorted(dirs + files):
            p = os.path.join(d, x)
            st = os.lstat(p)
            kind = ("file" if stat.S_ISREG(st.st_mode) else "dir" if stat.S_ISDIR(st.st_mode)
                    else "link" if stat.S_ISLNK(st.st_mode) else "other")
            sha = ""
            if kind == "file":
                with open(p, "rb", opener=lambda f, fl: os.open(f, fl | os.O_NOFOLLOW)) as fh:
                    sha = hashlib.sha256(fh.read()).hexdigest()
            out.append("%r %s %o %s" % (os.path.relpath(p, top), kind, stat.S_IMODE(st.st_mode), sha))
    return sorted(out)


def kernel_stream_ok(v) -> bool:
    return (isinstance(v, dict) and {"sha256", "length"} <= set(v) <= {"sha256", "length", "text"}
            and isinstance(v["sha256"], str) and isinstance(v["length"], int) and not isinstance(v["length"], bool)
            and isinstance(v.get("text", ""), str))


def kernel_aux_text(rid: str, name: str, a: dict, g: Path):
    """A kernel row's aux text as make_aux takes it before filling: its own text, or its manifest's base file read as
    UTF-8; None where it gives neither (make_aux refuses that form). A base file that is not UTF-8 is a setup error
    whose line carries none of its bytes."""
    if isinstance(a.get("text"), str):
        return a["text"]
    if "text" in a:
        raise SetupError(f"row {rid}: the text of aux {name} is not a string")
    if "manifest" not in a:
        return None
    if not plain_name(a["manifest"]):
        raise SetupError(f"row {rid}: aux {name!r} manifest {a['manifest']!r} is not one plain name")
    m = g / "BASES" / (a["manifest"] + ".json")
    if not m.is_file():
        raise SetupError(f"row {rid}: no manifest {a['manifest']!r}")
    try:
        return m.read_bytes().decode("utf-8")
    except UnicodeDecodeError:
        raise SetupError(f"row {rid}: the manifest of aux {name} is not UTF-8")


def kernel_row_check(row: dict, t: dict, vals: dict, head_given, g: Path, laid_given=None):
    """A kernel row's own form, before any row runs: no steps, no aux bus.json, an aux text that names the gate is
    exactly KERNEL_GATE_AUX, the argument list's grammar, and its expect's keys. head_given is None where the run is
    not one that runs kernel rows (a head value is then judged by its form only); laid_given likewise for a laid
    value and --laid-root."""
    rid = row["id"]
    if "steps" in row:
        raise SetupError(f"row {rid}: a kernel row holds no steps")
    fx = row.get("fixture") if isinstance(row.get("fixture"), dict) else {}
    aux = fx.get("aux") or {}
    if not isinstance(aux, dict):
        raise SetupError(f"row {rid}: a kernel row's fixture aux maps each name to an object")
    if "bus.json" in aux:
        raise SetupError(f"row {rid}: a kernel row's fixture carries no aux bus.json")
    for name, a in aux.items():
        if not isinstance(a, dict):
            raise SetupError(f"row {rid}: a kernel row's aux {name} is not an object")
        text = kernel_aux_text(rid, name, a, g)
        if text is not None and "{{gate}}" in subst(text, vals) and subst(text, vals) != KERNEL_GATE_AUX:
            raise SetupError(f"row {rid}: an aux text of a kernel row that names the gate is exactly "
                             f"{KERNEL_GATE_AUX.strip()!r} and a line feed; aux {name} is not")
    args = row.get("args", [])
    if not isinstance(args, list) or not all(isinstance(a, str) for a in args):
        raise SetupError(f"row {rid}: a kernel row's args is a list of strings")
    args = [subst(a, vals) for a in args]
    for a in args:
        head = a.split("=", 1)[0]
        if "{{kernel}}" in a or (len(head) >= 3 and head.startswith("--") and "--kernel".startswith(head)):
            raise SetupError(f"row {rid}: a row never names the kernel copy (spec_run's own --kernel does)")
    for a in args:
        try:
            a.encode("utf-8")
        except UnicodeEncodeError:
            raise SetupError(f"row {rid}: an argument does not encode as UTF-8")
        if KERNEL_BAD_CHAR.search(a):
            raise SetupError(f"row {rid}: an argument holds a control character, U+2028 or U+2029")
    if not args:
        raise SetupError(f"row {rid}: a kernel row's args is a word, then flag and value pairs; it is empty")
    if not KERNEL_WORD.fullmatch(args[0]):
        raise SetupError(f"row {rid}: a kernel row's first argument is a word ([a-z][a-z0-9-]{{0,31}})")
    flags = t["kernel_flags"]
    i = 1
    while i < len(args):
        f = args[i]
        if f not in flags:
            raise SetupError(f"row {rid}: its view lists no kernel flag in the place of argument {i}")
        if i + 1 >= len(args):
            raise SetupError(f"row {rid}: the kernel flag {f} has no value after it")
        v = args[i + 1]
        if KERNEL_PLACEHOLDER.sub("", v).count("{{") or "}}" in KERNEL_PLACEHOLDER.sub("", v):
            raise SetupError(f"row {rid}: {f}: a kernel row's value names no placeholder but tree, state, aux and head "
                             "(and laid)")
        if "{{laid}}" in v:
            if "{{head}}" in v:
                raise SetupError(f"row {rid}: {f}: a value names {{{{laid}}}} and {{{{head}}}} together")
            if not v.startswith("{{laid}}") or v.count("{{laid}}") != 1:
                raise SetupError(f"row {rid}: {f}: {{{{laid}}}} stands at a value's start and nowhere else")
            if "laid" not in flags[f]:
                raise SetupError(f"row {rid}: {f}: its view does not list the kind laid for this flag")
            if not v.startswith("{{laid}}/") or not profile_word(v[len("{{laid}}/"):]):
                raise SetupError(f"row {rid}: {f}: a laid value is {{{{laid}}}}, a slash and one label or two labels "
                                 "joined by one stroke")
            if laid_given is False:
                raise SetupError(f"row {rid}: it names a laid folder, and this run has no --laid-root")
        if "{{head}}" in v:
            if not v.startswith("{{head}}") or v.count("{{head}}") != 1:
                raise SetupError(f"row {rid}: {f}: {{{{head}}}} stands at a value's start and nowhere else")
            if "head" not in flags[f]:
                raise SetupError(f"row {rid}: {f}: its view does not list the kind head for this flag")
            rel = v[len("{{head}}"):]
            parts = Path(rel[1:]).parts if rel.startswith("/") else ()
            if not parts or rel[1:].startswith("/") or "{{" in rel or any(x in (".", "..") for x in rel[1:].split("/")) \
                    or any(x.lower() == ".git" for x in parts):
                raise SetupError(f"row {rid}: {f}: a head value is {{{{head}}}}, a slash and a relative path with no "
                                 ".git part")
            if head_given is False:
                raise SetupError(f"row {rid}: it names a head file, and this run has no --head-tree")
        i += 2
    exp = row.get("expect") or {}
    for k in exp:
        if k not in KERNEL_EXPECT:
            raise SetupError(f"row {rid}: expect key {k!r} is not one a kernel view takes "
                             f"({', '.join(sorted(KERNEL_EXPECT))})")
    for k in ("stdout", "stderr"):
        if k in exp and not kernel_stream_ok(exp[k]):
            raise SetupError(f"row {rid}: expect {k} is {{sha256, length, text?}}")
    if "no_write" in exp and not isinstance(exp["no_write"], bool):
        raise SetupError(f"row {rid}: expect no_write is true or false")
    if "claim_words" in exp:
        words = exp["claim_words"]
        if (not isinstance(words, dict) or not 1 <= len(words) <= 64
                or any(not isinstance(key, str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}", key)
                       or not isinstance(word, str) or word not in CLAIM_WORDS for key, word in words.items())):
            raise SetupError(f"row {rid}: claim_words requires 1 to 64 obligation ids with known claim words")
    sf = exp.get("state_files", {})
    if not isinstance(sf, dict) or not all(ROW_GRAMMARS["label"].fullmatch(n) and (v is None or kernel_stream_ok(v))
                                           for n, v in sf.items()):
        raise SetupError(f"row {rid}: expect state_files maps a label to null or {{sha256, length, text?}}")


def json_users(obj, keys=("producer_user", "run_as")):
    """Every (key, value) at any depth of obj whose key is one of keys."""
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k in keys:
                yield k, v
            yield from json_users(v, keys)
    elif isinstance(obj, list):
        for x in obj:
            yield from json_users(x, keys)


def table_places(obj, path=()):
    """Every place of a JSON document: (path, key) for each object key and (path, value) for each string, at any
    depth, path the keys and list indexes that lead to it."""
    if isinstance(obj, dict):
        for k, v in obj.items():
            yield path + (k,), k
            yield from table_places(v, path + (k,))
    elif isinstance(obj, list):
        for i, x in enumerate(obj):
            yield from table_places(x, path + (i,))
    elif isinstance(obj, str):
        yield path, obj


def kernel_table_check(tdoc: dict, tools: dict, rows: list, vals: dict):
    """The kernel's views name exactly one execution user. No other table or fixture value may name that user."""
    kviews = [name for name, t in tools.items() if isinstance(t, dict) and ("kernel" in t or t.get("needs") == ["kernel"])]
    pack_pair = set(kviews) == {"kernel", "kernel_oppack"}
    if len(kviews) > 1 and not pack_pair:
        raise SetupError(f"tool {kviews[1]}: the table admits one kernel view, and {kviews[0]} is one")
    for name in kviews:
        check_kernel_view(tools[name], name)
    if "kernel_oppack" in kviews:
        if not pack_pair:
            raise SetupError("tool kernel_oppack: the kernel view is required")
        source, pack = tools["kernel"], tools["kernel_oppack"]
        if pack["run_as"] != source["run_as"] or pack.get("kernel_seconds", 120) != source.get("kernel_seconds", 120):
            raise SetupError("tool kernel_oppack: the user and time bound must equal the kernel view's")
        flags = pack["kernel_flags"]
        fixed = {"--pinned": ["laid"], "--profile": ["profile"], "--out": ["state"]}
        if any(flags.get(k) != v for k, v in fixed.items()):
            raise SetupError("tool kernel_oppack: the view requires a laid profile and a claims output")
        for flag, kinds in flags.items():
            native = source["kernel_flags"].get(flag, [])
            if flag == "--pinned":
                allowed = "tree" in native
            else:
                kind = fixed[flag][0] if flag in fixed else ("label" if flag == "--premise-floor" else "tree")
                allowed = kinds == [kind] and kind in native
            if not allowed:
                raise SetupError(f"tool kernel_oppack: {flag} must narrow an existing kernel input")
    if kviews:
        name = "kernel" if pack_pair else kviews[0]
        user = tools[name]["run_as"]
        for other, o in tools.items():
            if other in kviews:
                continue
            if isinstance(o, dict) and o.get("run_as") == user:
                raise SetupError(f"tool {name}: its run_as {user} is the run_as of the view {other}; the kernel "
                                 "user is named by no other view")
            if any(v == user for _k, v in json_users(o, ("producer_user",))):
                raise SetupError(f"tool {name}: its run_as {user} is a producer_user value of the view {other}; "
                                 "the kernel user is named by no other view")
        own = {("tools", view, "run_as") for view in kviews}
        for place, v in table_places(tdoc):
            if v == user and place not in own:
                raise SetupError(f"tool {name}: its run_as {user} is named in the view table at "
                                 f"{'/'.join(str(x) for x in place)}; the kernel user is named at no other place "
                                 "of the table")
        for g, r in rows:
            fx = r.get("fixture") if isinstance(r, dict) else None
            aux = fx.get("aux") if isinstance(fx, dict) else None
            for an, a in (aux.items() if isinstance(aux, dict) else ()):
                if not isinstance(a, dict):
                    continue
                if isinstance(a.get("text"), str):
                    text = a["text"]
                elif plain_name(a.get("manifest")) and (g / "BASES" / (a["manifest"] + ".json")).is_file():
                    try:
                        text = (g / "BASES" / (a["manifest"] + ".json")).read_bytes().decode("utf-8")
                    except UnicodeDecodeError:   # judged for a kernel row by kernel_aux_text, for another as before
                        continue
                else:
                    continue
                try:
                    doc = json.loads(subst(text, vals))
                except ValueError:
                    continue
                for k, v in json_users(doc):
                    if v == user:
                        raise SetupError(f"row {r['id']}: its aux {an} names the kernel user {user} ({k}); the "
                                         "kernel user is named by no fixture")


def profile_word(v: str) -> bool:
    """The kind profile: one label, or two labels joined by exactly one stroke, each as ROW_GRAMMARS["label"] has it."""
    parts = v.split("/")
    return "{{" not in v and len(parts) <= 2 and all(ROW_GRAMMARS["label"].fullmatch(x) for x in parts)


def kernel_value(row, ctx, f: str, v: str, kinds: list, kern, written=None) -> str:
    """A kernel row's flag value filled for the row and held to one kind of its flag's list (`written`, the value as
    the row writes it, for the kind profile, which a value holding a placeholder never meets)."""
    rid = row["id"]
    if v.startswith("{{laid}}"):
        try:
            fp = real_path_under(kern.laid, v[len("{{laid}}/"):])
        except SetupError:
            raise SetupError(f"row {rid}: {f}: a laid value has a link on its path")
        if not fp.is_dir() or fp.is_symlink():
            raise SetupError(f"row {rid}: {f}: a laid value names no folder under --laid-root")
        return str(fp)
    if v.startswith("{{head}}"):
        top = kern.head
        p = str(top) + v[len("{{head}}"):]
        try:
            fp = real_path_under(top, v[len("{{head}}/"):])
        except SetupError:
            raise SetupError(f"row {rid}: {f}: a head value has a link on its path")
        if not fp.is_file() or fp.is_symlink():
            raise SetupError(f"row {rid}: {f}: a head value names no regular file of the head tree")
        return p
    p = v.replace("{{tree}}", str(ctx.tree)).replace("{{state}}", str(ctx.state))
    for name, ap in ctx.aux.items():
        p = p.replace("{{aux:%s}}" % name, str(ap))
    if "{{" in p:
        raise SetupError(f"row {rid}: {f}: an unfilled placeholder")
    for k in kinds:
        if k == "profile" and profile_word(v) and profile_word(v if written is None else written):
            return v   # as written: no path is made from it and nothing is opened by it
        if k == "label" and ROW_GRAMMARS["label"].fullmatch(p):
            return p
        if k == "state" and os.path.isabs(p) and os.path.normpath(p) == p and os.path.dirname(p) == str(ctx.state) \
                and os.path.basename(p) not in ("", ".", ".."):
            return p
        if k in ("tree", "aux") and os.path.isabs(p) and os.path.normpath(p) == p:
            top = ctx.tree if k == "tree" else ctx.tree.parent / "aux"
            rel = os.path.relpath(p, top)
            if rel != "." and not rel.startswith(".."):
                try:
                    real_path_under(top, rel)
                    return p
                except SetupError:
                    pass
    raise SetupError(f"row {rid}: {f} takes one of {', '.join(kinds)}; its value meets none")


def head_files_ok(row, kern, files: list) -> dict:
    """Each head file: the kernel user can read it and pass every folder up to the head tree's top, and can write
    neither the file nor any of those folders by owner, group or other bits; its sha256."""
    rid, out = row["id"], {}

    def bits(st):
        return (st.st_mode >> 6) & 7 if st.st_uid == kern.uid else (st.st_mode >> 3) & 7 if st.st_gid == kern.gid \
            else st.st_mode & 7

    for p in files:
        cur, need = Path(p), 4
        while True:
            st = os.lstat(cur)
            b = bits(st)
            writable = (st.st_uid == kern.uid and st.st_mode & 0o200) or (st.st_gid == kern.gid and st.st_mode & 0o020) \
                or st.st_mode & 0o002
            if writable:
                raise SetupError(f"row {rid}: a head file or a folder above it is writable by the kernel user")
            if not b & need:
                raise SetupError(f"row {rid}: the kernel user cannot read a head file or pass a folder above it")
            if cur == kern.head:
                break
            cur, need = cur.parent, 1
        with open(p, "rb", opener=lambda f, fl: os.open(f, fl | os.O_NOFOLLOW)) as fh:
            out[p] = hashlib.sha256(fh.read()).hexdigest()
    return out


def kernel_bits(kern, st) -> int:
    """The kernel user's rwx bits of an entry, by owner, group or other."""
    return (st.st_mode >> 6) & 7 if st.st_uid == kern.uid else (st.st_mode >> 3) & 7 if st.st_gid == kern.gid \
        else st.st_mode & 7


def kernel_writes(kern, st) -> bool:
    """The kernel user can write the entry by owner, group or other bits: the test head_files_ok makes."""
    return bool((st.st_uid == kern.uid and st.st_mode & 0o200) or (st.st_gid == kern.gid and st.st_mode & 0o020)
                or st.st_mode & 0o002)


def checked_laid_root(path):
    """Open only a directory name whose ancestors are directories and never links."""
    root = Path(os.path.abspath(path))
    current = Path(root.anchor)
    if current == root:
        raise SetupError("--laid-root names no folder reached through no link")
    for part in root.parts[1:]:
        current = current / part
        if current.is_symlink() or not current.is_dir():
            raise SetupError("--laid-root names no folder reached through no link")
    return root


def laid_form_ok(row, kern, folders: list):
    """Each laid folder held to its form: the kernel user can write nothing of it, by owner, group or other bits: no
    file in it, no folder in it, not the folder itself, and no folder above it up to and with --laid-root. Under it,
    regular files and folders only (a link anywhere is refused, naming the path); each file one the user can read,
    each folder in it and the folder itself one it can list and pass, each folder above it one it can pass."""
    rid = row["id"]
    for p in folders:
        top, cur, need = Path(p), Path(p), 5
        while True:
            st = os.lstat(cur)
            if stat.S_ISLNK(st.st_mode) or not stat.S_ISDIR(st.st_mode):
                raise SetupError(f"row {rid}: a laid folder or a folder above it is a link or no folder")
            where = os.path.relpath(cur, kern.laid)
            if kernel_writes(kern, st):
                raise SetupError(f"row {rid}: " + ("a laid folder" if cur == top else "a folder above a laid folder")
                                 + f" is writable by the kernel user: {where}")
            if kernel_bits(kern, st) & need != need:
                raise SetupError(f"row {rid}: the kernel user cannot " + ("list or pass a laid folder" if cur == top
                                 else "pass a folder above a laid folder") + f": {where}")
            if cur == kern.laid:
                break
            if cur.parent == cur:
                raise SetupError(f"row {rid}: a laid folder is not under --laid-root")
            cur, need = cur.parent, 1
        for d, dirs, files in os.walk(top, followlinks=False):
            for x in sorted(dirs + files):
                q = os.path.join(d, x)
                where = os.path.relpath(q, kern.laid)
                st = os.lstat(q)
                if stat.S_ISLNK(st.st_mode):
                    raise SetupError(f"row {rid}: a laid folder holds a link: {where}")
                if not (stat.S_ISDIR(st.st_mode) or stat.S_ISREG(st.st_mode)):
                    raise SetupError(f"row {rid}: a laid folder holds an entry that is neither a regular file nor a "
                                     f"folder: {where}")
                if kernel_writes(kern, st):
                    raise SetupError(f"row {rid}: a " + ("folder" if stat.S_ISDIR(st.st_mode) else "file")
                                     + f" of a laid folder is writable by the kernel user: {where}")
                if stat.S_ISDIR(st.st_mode) and kernel_bits(kern, st) & 5 != 5:
                    raise SetupError(f"row {rid}: the kernel user cannot list or pass a folder of a laid folder: "
                                     f"{where}")
                if stat.S_ISREG(st.st_mode) and not kernel_bits(kern, st) & 4:
                    raise SetupError(f"row {rid}: the kernel user cannot read a file of a laid folder: {where}")


def laid_digests(kern, folders: list) -> dict:
    """Each laid folder's digest: one sha256 over the sorted lines of its entries' relative paths, each folder's as a
    folder (`dir`) and each file's with the file's sha256; no link is followed (a link is a line of its own, with its
    target, and any other entry one of its own), so a digest is taken of a folder off its form as well."""
    out = {}
    for p in folders:
        top, lines = Path(p), []
        for d, dirs, files in os.walk(top, followlinks=False):
            for x in dirs + files:
                q = os.path.join(d, x)
                rel = os.path.relpath(q, top)
                st = os.lstat(q)
                if stat.S_ISDIR(st.st_mode):
                    lines.append("dir - %r" % rel)
                elif stat.S_ISLNK(st.st_mode):
                    lines.append("link %r %r" % (os.readlink(q), rel))
                elif stat.S_ISREG(st.st_mode):
                    fd = os.open(q, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
                    with os.fdopen(fd, "rb") as fh:
                        lines.append("file %s %r" % (hashlib.sha256(fh.read()).hexdigest(), rel))
                else:
                    lines.append("other - %r" % rel)
        out[p] = hashlib.sha256(("\n".join(sorted(lines)) + "\n").encode()).hexdigest()
    return out


def kernel_capture(cmd, cwd, seconds: int):
    """Run cmd; (exit, stdout, stderr, why) where why names a passed bound. The run ends when the process itself
    ends: what each pipe then holds is taken without waiting for its far end to close."""
    import selectors
    import time
    p = subprocess.Popen(cmd, cwd=cwd, env={}, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                         stderr=subprocess.PIPE)
    ofd, efd = p.stdout.fileno(), p.stderr.fileno()
    bufs = {ofd: bytearray(), efd: bytearray()}
    names = {ofd: "stdout", efd: "stderr"}
    for fd in bufs:
        os.set_blocking(fd, False)
    sel = selectors.DefaultSelector()
    for fd in bufs:
        sel.register(fd, selectors.EVENT_READ)
    why, stop = None, time.monotonic() + seconds

    def drain(fd):
        nonlocal why
        while True:
            try:
                chunk = os.read(fd, min(65536, STREAM_BOUND + 1 - len(bufs[fd])) or 1)
            except BlockingIOError:
                return True
            if not chunk:
                if fd in sel.get_map():
                    sel.unregister(fd)
                return False
            bufs[fd] += chunk
            if len(bufs[fd]) > STREAM_BOUND:
                why = why or names[fd]
                return False
    try:
        while p.poll() is None and why is None:
            if time.monotonic() > stop:
                why = "time"
                break
            for key, _ in sel.select(timeout=0.05) if sel.get_map() else []:
                drain(key.fd)
            if not sel.get_map():
                time.sleep(0.02)
        if why is not None:
            p.kill()
        p.wait()
        if why is None:
            for fd in list(bufs):
                if fd in sel.get_map():
                    drain(fd)
    finally:
        sel.close()
        p.stdout.close()
        p.stderr.close()
    return p.returncode, bytes(bufs[ofd]), bytes(bufs[efd]), why


def kernel_given(exp, data: bytes) -> dict:
    """A stream or state file as a row may state it: sha256 and length, and text only where exp names text and the
    bytes are at most TEXT_BOUND and valid UTF-8."""
    got = {"sha256": hashlib.sha256(data).hexdigest(), "length": len(data)}
    if isinstance(exp, dict) and "text" in exp and len(data) <= TEXT_BOUND:
        try:
            got["text"] = data.decode("utf-8")
        except UnicodeDecodeError:
            pass
    return got


def kernel_claim_words(state: Path, expected: dict, rid: str) -> dict:
    """Read exactly one named obligation per requested grade from the kernel's regular claims.json output."""
    def unique(pairs):
        obj = dict(pairs)
        if len(obj) != len(pairs):
            raise ValueError("duplicate JSON key")
        return obj

    try:
        parent = os.open(state, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
        try:
            fd = os.open("claims.json", os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=parent)
        finally:
            os.close(parent)
        with os.fdopen(fd, "rb") as stream:
            st = os.fstat(stream.fileno())
            if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1 or st.st_size > CLAIMS_BOUND:
                raise ValueError("claims.json must be a single regular file within the size bound")
            data = stream.read(CLAIMS_BOUND + 1)
        if len(data) > CLAIMS_BOUND:
            raise ValueError("claims.json exceeds the size bound")
        document = json.loads(data.decode("utf-8"), object_pairs_hook=unique)
        if not isinstance(document, dict) or not isinstance(document.get("claims"), list):
            raise ValueError("claims.json must contain a claims list")
        result = {}
        for claim in document["claims"]:
            if not isinstance(claim, dict) or not isinstance(claim.get("obligation_id"), str):
                raise ValueError("invalid obligation in claims.json")
            key = claim["obligation_id"]
            if key in expected:
                if key in result or not isinstance(claim.get("word"), str):
                    raise ValueError("ambiguous or invalid requested claim")
                result[key] = claim["word"]
        return result
    except (OSError, ValueError, RecursionError) as error:
        raise SetupError(f"row {rid}: cannot read claim_words: {error}") from None


def kernel_run(row: dict, t: dict, ctx, work: Path, vals: dict, kern) -> dict:
    """One run of the kernel copy on the row's argument list (judged by kernel_row_check before any row ran)."""
    rid, exp = row["id"], subst_obj(row["expect"], vals)
    own = [subst(a, vals) for a in row.get("args") or []]
    check_row_args(row, t, own)
    filled, heads, laid = [own[0]], [], []
    for i in range(1, len(own), 2):
        f, v = own[i], own[i + 1]
        filled += [f, kernel_value(row, ctx, f, v, t["kernel_flags"][f], kern, written=row["args"][i + 1])]
        if v.startswith("{{head}}"):
            heads.append(filled[-1])
        if v.startswith("{{laid}}"):
            laid.append(filled[-1])
    for d, dirs, files in os.walk(work):   # the hand-over: the work directory and everything in it, nothing else
        for n in [d] + [os.path.join(d, x) for x in dirs + files]:
            try:
                os.lchown(n, kern.uid, kern.gid)
            except FileNotFoundError:   # gone between the walk's listing and this call: no entry to hand
                continue
    if user_procs(kern.uid):
        raise SetupError(f"tool {row['tool']}: the kernel user has processes before a kernel row starts")
    if tmp_owned(kern.uid, skip=work, handed=kern.laid_owned):
        raise SetupError(f"tool {row['tool']}: the kernel user owns entries under /tmp, /var/tmp or /dev/shm before "
                         "a kernel row starts")
    digests = head_files_ok(row, kern, heads)
    laid_form_ok(row, kern, laid)
    laid_before = laid_digests(kern, laid)
    before = listing(work)
    cmd = ["unshare", "-n", "--", "setpriv", "--no-new-privs", "--inh-caps=-all", "--bounding-set=-all",
           "--reuid=%d" % kern.uid, "--regid=%d" % kern.gid, "--clear-groups", "--", str(kern.kernel), *filled]
    try:
        code, out, err, why = kernel_capture(cmd, str(work), t.get("kernel_seconds", 120))
    finally:
        found = len(user_procs(kern.uid))
        left = end_user_procs(kern.uid) if found else 0
    if why == "time":
        raise SetupError(f"row {rid}: the kernel ran past its {t.get('kernel_seconds', 120)} seconds and was ended")
    if why:
        raise SetupError(f"row {rid}: the kernel's {why} passed {STREAM_BOUND} bytes and the kernel was ended")
    if found:
        raise SetupError(f"row {rid}: the kernel left {found} processes of the kernel user ({left} after ending them)")
    if tmp_owned(kern.uid, skip=work, handed=kern.laid_owned):
        raise SetupError(f"row {rid}: the kernel user owns entries under /tmp, /var/tmp or /dev/shm after the row")
    for d, dirs, files in os.walk(ctx.state, followlinks=False):
        for x in dirs + files:
            m = os.lstat(os.path.join(d, x)).st_mode
            if not (stat.S_ISREG(m) or stat.S_ISDIR(m)):
                raise SetupError(f"row {rid}: an entry under its state folder is neither a regular file nor a folder")
    if head_files_ok(row, kern, heads) != digests:
        raise SetupError(f"row {rid}: a head file's sha256 moved during the row")
    laid_after = laid_digests(kern, laid)   # the digest first, then the form, each with its own line
    for p in laid:
        if laid_after[p] != laid_before[p]:
            raise SetupError(f"row {rid}: a laid folder's digest moved during the row: {os.path.relpath(p, kern.laid)}")
    try:
        laid_form_ok(row, kern, laid)
    except SetupError as e:
        raise SetupError(f"row {rid}: a laid folder is off its form after the row ({e})")
    got = {"exit": code}
    for k, data in (("stdout", out), ("stderr", err)):
        if k in exp:
            got[k] = kernel_given(exp[k], data)
    if "no_write" in exp:
        got["no_write"] = listing(work) == before
    if "claim_words" in exp:
        got["claim_words"] = kernel_claim_words(ctx.state, exp["claim_words"], rid)
    if "state_globs" in exp:
        if not isinstance(exp["state_globs"], dict):
            raise SetupError(f"row {rid}: state_globs maps globs to counts")
        got["state_globs"] = {g: sum(1 for f in ctx.state.glob(safe_rel(g)) if f.is_file() or f.is_symlink())
                              for g in exp["state_globs"]}
    if "state_count" in exp:
        got["state_count"] = sum(1 for f in ctx.state.rglob("*") if f.is_file())
    if "state_files" in exp:
        got["state_files"] = {}
        for name in exp["state_files"]:
            p = ctx.state / name
            try:
                st = os.lstat(p)
            except FileNotFoundError:
                st = None
            if st is None or stat.S_ISDIR(st.st_mode):
                got["state_files"][name] = None
                continue
            if st.st_nlink > 1:
                raise SetupError(f"row {rid}: the state file {name} has more than one link")
            with open(p, "rb", opener=lambda f, fl: os.open(f, fl | os.O_NOFOLLOW)) as fh:
                got["state_files"][name] = kernel_given(exp["state_files"][name], fh.read())
    return got


def output_flag(a: str):
    """The output flag an argument names, prefix or `=` form, or None."""
    head = a.split("=", 1)[0]
    return next((f for f in OUTPUT_FLAGS if len(head) >= 4 and head.startswith("--") and f.startswith(head)), None)


def check_row_args(row: dict, t: dict, args: list):
    """A row's own args never point an output at the gate, never name an output its view fixes, and never name a bus:
    no URL and no --atlas (a view using the fixture service supplies the stub and its token file placeholder, {{atlas_token}}, itself)."""
    for i, a in enumerate(args):
        head = a.split("=", 1)[0]
        if "://" in a:
            raise SetupError(f"row {row['id']}: a row never names a URL ({a!r})")
        if len(head) >= 4 and head.startswith("--") and "--atlas".startswith(head):
            raise SetupError(f"row {row['id']}: a row never names --atlas (its view names the stub)")
        flag = output_flag(a)
        if flag and t.get("fixed_outputs"):
            raise SetupError(f"row {row['id']}: its view fixes its outputs; a row never names {flag}")
        names_out = flag or (i > 0 and output_flag(args[i - 1]) and "=" not in args[i - 1])
        if names_out and "{{gate}}" in a:
            raise SetupError(f"row {row['id']}: the gate is read-only: an output never points into it ({a!r})")


RESET_LABEL = re.compile(r"[A-Za-z0-9._-]{1,64}")


def check_row_flags(row: dict, t: dict, filled: list, work: Path, paths: list):
    """A row never re-sets a flag its view sets (by its name, a prefix of it, or its `=` form), unless the view lists
    it, exactly, in row_may_reset, with the kind of value it takes: a `label` ([A-Za-z0-9._-], at most 64, no `..`)
    or a `path` whose folded text (its `..` parts folded away as text) lies inside the row's own work directory (its
    tree, aux files or state; no symlink on the way), and whose real path, as written, is the real path of its folded
    text. Judged on the filled args, so a value a placeholder fills in is held as a literal one is. This function
    tests the folded text and gives each path value to `paths`; the second test, on the real path of the value as
    written, is check_real_paths', made once this function and check_row_list have passed."""
    own = {a.split("=", 1)[0] for a in t.get("args", []) if a.startswith("--")}
    may = t.get("row_may_reset", {})
    if not isinstance(may, dict) or set(may) - own or set(may.values()) - {"label", "path"}:
        raise SetupError(f"row {row['id']}: its view's row_may_reset is not {{flag the view sets: label|path}}")
    for i, a in enumerate(filled):
        head, eq, val = a.partition("=")
        if not head.startswith("--"):
            continue
        if head in may:
            if not eq:
                val = filled[i + 1] if i + 1 < len(filled) else None
            if val is not None and not reset_value_ok(may[head], val, work):
                raise SetupError(f"row {row['id']}: {head} takes a {may[head]} "
                                 f"({'[A-Za-z0-9._-], at most 64' if may[head] == 'label' else 'inside the row'}): {val!r}")
            if val is not None and may[head] == "path":
                paths.append((i, head, val))
            continue
        hit = next((f for f in sorted(own) if f.startswith(head)), None)
        if hit:
            raise SetupError(f"row {row['id']}: its view sets {hit}; a row never re-sets it ({head!r})")


ROW_FLAG_KINDS = {"switch", "label", "sha", "hex64", "ref", "recref", "aux", "tree", "state", "row", "read"}
ROW_GRAMMARS = {   # closed grammars, each a fullmatch on the filled value: never `-`-led, no whitespace, `=` or `..`
    "label": re.compile(r"(?!.*\.\.)[A-Za-z0-9_][A-Za-z0-9._-]{0,63}"),
    "sha": re.compile(r"[0-9a-f]{40}"),
    "hex64": re.compile(r"[0-9a-f]{64}"),
    "ref": re.compile(r"refs/(?:(?:heads|tags)/(?!.*\.\.)(?!\.)[A-Za-z0-9._-]{1,64}(?<!\.lock)|pull/[1-9][0-9]{0,8}/(?:merge|head))"),
    "recref": re.compile(r"sha256:[0-9a-f]{64},[1-9][0-9]{0,11},[a-z0-9][a-z0-9-]{0,63}"),
}
ROW_ENUM = re.compile(r"enum\(([a-z0-9_-]+(?:\|[a-z0-9_-]+)*)\)")


def check_row_list(row: dict, t: dict, filled: list, work: Path, gate: Path, paths: list):
    """Every flag a row passes is one its view lists, exactly: in row_flags ({flag: kind with an optional + or *}) or
    in row_may_reset; anything else, a prefix or abbreviation included, is refused, as is any arg that is neither a
    listed flag nor one of its values. A value is held to its kind: a closed grammar (ROW_GRAMMARS: `label`, a commit
    `sha`, a `hex64` digest, a git `ref` under refs/, a record `recref`), an `enum(a|b)`, a path inside the row's aux, tree or state directory, or anywhere in the row
    (`row`), or in the row or the gate's public sets (`read`); a `switch` takes none. Judged on the filled args. A path
    value is held here on its folded text (its `..` parts folded away as text) and given to `paths`; the second test,
    that the real path of the value as written is the real path of its folded text, is check_real_paths', made once
    check_row_flags and this function have passed."""
    flags = t.get("row_flags", {})
    if not isinstance(flags, dict):
        raise SetupError(f"row {row['id']}: its view's row_flags is not {{flag: kind}}")
    specs = {}
    for f, spec in flags.items():
        kind, arity = spec.rstrip("+*"), spec[len(spec.rstrip("+*")):]
        if (kind not in ROW_FLAG_KINDS and not ROW_ENUM.fullmatch(kind)) or arity not in ("", "+", "*") \
                or (kind == "switch" and arity):
            raise SetupError(f"row {row['id']}: its view's row_flags entry {f}: {spec!r} is not a kind[+|*]")
        specs[f] = (kind, arity)
    specs.update({f: ("path" if k == "path" else "label-reset", "") for f, k in t.get("row_may_reset", {}).items()})
    i = 0
    while i < len(filled):
        a = filled[i]
        head, eq, val = a.partition("=")
        if not a.startswith("-"):
            raise SetupError(f"row {row['id']}: a row passes no positional arg ({a!r})")
        if head not in specs:
            raise SetupError(f"row {row['id']}: its view lists no row flag {head}")
        kind, arity = specs[head]
        if kind in ("path", "label-reset"):   # held to its kind by check_row_flags
            i += 1 if eq or i + 1 >= len(filled) else 2
            continue
        if kind == "switch":
            if eq:
                raise SetupError(f"row {row['id']}: {head} takes no value")
            i += 1
            continue
        at, vals = i, [val] if eq else []
        i += 1
        while not eq and i < len(filled) and not filled[i].startswith("-") and (arity or not vals):
            vals.append(filled[i])
            i += 1
        if (arity != "*" and not vals) or (arity == "" and len(vals) != 1):
            raise SetupError(f"row {row['id']}: {head} takes {'one value' if not arity else 'values'}")
        for v in vals:
            if not row_value_ok(kind, v, work, gate):
                m = ROW_ENUM.fullmatch(kind)
                what = f"one of {m.group(1)}" if m else f"a {kind}"
                raise SetupError(f"row {row['id']}: {head} takes {what}: {v!r}")
            if kind in ("aux", "tree", "state", "row", "read"):
                paths.append((at, head, v))


def row_value_ok(kind: str, val: str, work: Path, gate: Path) -> bool:
    if kind in ROW_GRAMMARS:
        return bool(ROW_GRAMMARS[kind].fullmatch(val))
    m = ROW_ENUM.fullmatch(kind)
    if m:
        return val in m.group(1).split("|")
    tops = {"aux": {"aux"}, "tree": {"tree"}, "state": {"state"}}.get(kind, {"aux", "tree", "state"})
    for root, allowed in ((work, tops), (gate / "oracle/public", None)):
        if allowed is None and kind != "read":
            continue
        rel = os.path.relpath(os.path.abspath(val), os.path.abspath(root))
        if rel.startswith("..") or rel == ".":
            continue
        if allowed is not None and Path(rel).parts[0] not in allowed:
            continue
        try:
            real_path_under(root, rel)   # no symlink on the way
        except SetupError:
            continue
        return True
    return False


def reset_value_ok(kind: str, val: str, work: Path) -> bool:
    if kind == "label":
        return bool(RESET_LABEL.fullmatch(val)) and ".." not in val
    rel = os.path.relpath(os.path.abspath(val), os.path.abspath(work))
    if rel == "." or rel.startswith(".."):
        return False
    try:
        real_path_under(work, rel)
    except SetupError:
        return False
    return True


def check_real_paths(row: dict, paths: list):
    """The second test of a row's path values, in arg order, made once the first has passed over the whole filled
    args: the value's real path (os.path.realpath, not strict: every link on the way followed, a part that does not
    exist taken as written) must be the real path of its folded text (os.path.abspath). The same for every kind."""
    for _, head, val in sorted(paths, key=lambda x: x[0]):
        if os.path.realpath(val) != os.path.realpath(os.path.abspath(val)):
            raise SetupError(f"row {row['id']}: {head} {val!r} is another file by its real path")


def one_run(row: dict, t: dict, ctx: Ctx, args: list, exp: dict, report: Path, vals: dict) -> dict:
    own = [subst(a, vals) for a in args]
    check_row_args(row, t, own)
    view = [ctx.fill(a, report, True) for a in t.get("args", [])]
    filled = [ctx.fill(a, report, False) for a in own]
    paths = []
    check_row_flags(row, t, filled, ctx.state.parent, paths)
    check_row_list(row, t, filled, ctx.state.parent, ctx.gate, paths)
    check_real_paths(row, paths)
    rest = [*view, *filled]
    if t.get("module"):   # a gate module run as the gate runs it: -m from the gate root, environment ignored
        cmd, cwd = [sys.executable, "-E", "-s", "-B", "-m", t["module"], *rest], str(ctx.gate)
    else:
        cmd, cwd = [sys.executable, "-I", "-B", str(ctx.script), *rest], str(report.parent)
    if t.get("run_as"):
        if t.get("umask"):   # the view's fixed umask (checked in needs_of), then the tool itself, argv unchanged
            cmd = ["/bin/sh", "-c", 'umask %s && exec "$@"' % t["umask"], "sh", *cmd]
        cmd = ["/usr/sbin/runuser", "-u", t["run_as"], "--", *cmd]
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, env=ctx.env, timeout=600)
    got = {"exit": p.returncode}
    rep = None
    if report.is_file():
        try:
            rep = json.loads(report.read_text(encoding="utf-8"))
        except ValueError:
            rep = None
    tree, env = ctx.tree, ctx.env
    if rep is not None:
        entries = (rep.get(t.get("refusals", "refused")) or []) if isinstance(rep, dict) else []
        if t.get("index_commits"):   # a commit named by its 0-based place in the fixture's own history, never its sha
            order = {sha: i for i, sha in enumerate(git(tree, "rev-list", "--reverse", "HEAD", env=env).split())}
            entries = [dict(e, **{t["index_commits"]: order.get(e.get(t["index_commits"]), e.get(t["index_commits"]))})
                       for e in entries]
        keys = t.get("pair", ["rule", "path"])
        got["refused"] = sorted({tuple(e.get(k) for k in keys) for e in entries})
        got["refused"] = [list(x) for x in got["refused"]]
        if "count" in exp:
            got["count"] = len(entries)
        lk = t.get("list")
        if lk:   # the second list: each entry the JSON values of its fields, kept once each, in canonical order
            items = rep if lk == "." else (rep.get(lk) if isinstance(rep, dict) else None)
            if isinstance(items, dict):   # an object of named entries: each entry carries its name
                items = [dict(v, name=k) for k, v in items.items() if isinstance(v, dict)]
            got[t.get("list_as") or lk] = norm_entries([[entry_field(e, k) for k in t.get("list_pair") or []]
                                    for e in items or [] if isinstance(e, dict)])
    jl = t.get("state_jsonl")
    if jl and t.get("state_jsonl_as") in exp:   # a JSONL file in {{state}}, in order: each line its pair's values
        f = real_path_under(ctx.state, jl)
        rows = []
        for line in (f.read_text(encoding="utf-8").splitlines() if f.is_file() else []):
            try:
                e = json.loads(line)
            except ValueError:
                rows.append(["<unreadable>"])
                continue
            rows.append([e.get(k) if isinstance(e, dict) else None for k in t.get("state_jsonl_pair") or []])
        got[t["state_jsonl_as"]] = rows
    sj = t.get("state_json")
    if sj and t.get("state_json_as") in exp:   # one JSON file under {{state}} by its glob: the fields the expect names
        want = exp[t["state_json_as"]]
        if not isinstance(want, dict):
            raise SetupError(f"row {row['id']}: {t['state_json_as']} is an object of the fields to read")
        hits = sorted(f for f in ctx.state.glob(sj) if f.is_file() and not f.is_symlink())
        obj = None
        if len(hits) == 1:
            try:
                obj = json.loads(hits[0].read_text(encoding="utf-8"))
            except ValueError:
                obj = None
        got[t["state_json_as"]] = ({k: obj.get(k) for k in want} if isinstance(obj, dict)
                                   else {"<files>": len(hits), "<readable>": isinstance(obj, dict)})
    if "state_globs" in exp:   # state-relative globs, each with the count of files it matches
        if not isinstance(exp["state_globs"], dict):
            raise SetupError(f"row {row['id']}: state_globs maps globs to counts")
        got["state_globs"] = {g: sum(1 for f in ctx.state.glob(safe_rel(g)) if f.is_file() or f.is_symlink())
                              for g in exp["state_globs"]}
    if "state_count" in exp:
        got["state_count"] = sum(1 for f in ctx.state.rglob("*") if f.is_file())
    if "state_fields" in exp:
        fields = []
        for f in sorted(ctx.state.rglob("*.json")):
            if f.is_symlink() or not f.is_file():   # a run_as tool's state: read only its own regular files, never a link
                continue
            try:
                obj = json.loads(f.read_text(encoding="utf-8"))
            except ValueError:
                continue
            if isinstance(obj, dict):
                fields.append(sorted(obj))
        got["state_fields"] = norm_entries(fields)
    seen = p.stdout + p.stderr + (report.read_text(encoding="utf-8", errors="replace") if report.is_file() else "")
    if "absent" in exp:   # value names whose values must not appear in the output or report (named, never printed)
        for n in exp["absent"]:
            if n not in vals:
                raise SetupError(f"row {row['id']}: absent names an unknown value {n!r}")
        got["absent"] = [n for n in exp["absent"] if vals[n] not in seen]
    if "mentions" in exp:   # text the tool's stdout or stderr must carry
        got["mentions"] = [subst(m, vals) for m in exp["mentions"] if subst(m, vals) in p.stdout + p.stderr]
    for k in exp:
        if k in RESERVED_EXPECT or (t.get("list") and k == (t.get("list_as") or t["list"])) \
                or (t.get("state_jsonl") and k == t.get("state_jsonl_as")) \
                or (t.get("state_json") and k == t.get("state_json_as")):
            continue
        if k not in (t.get("optional") or []):
            raise SetupError(f"row {row['id']}: expect key {k!r} is not one TOOLS.json lists for {row['tool']}")
        got[k] = rep.get(k) if isinstance(rep, dict) else None
    return got


# -- a SUPERSEDED entry: its theorem proved, its axioms allowed, its elaborated statement the pinned one

def supersession_holds(e: dict, root: Path, lean: dict, allowed: set):
    """None when the entry still holds, else the reason it does not."""
    f = real_path_under(root, e["file"])
    if not f.is_file():
        return f"its file {e['file']} is gone"
    res = [r for r in lean.get("results") or [] if r.get("file") == e["file"]]
    if not res or res[0].get("result") != "pass" or e["theorem"] not in (res[0].get("axioms") or {}):
        return f"{e['theorem']} is not proved in the lean_check report"
    extra = set(res[0]["axioms"][e["theorem"]] or []) - allowed
    if extra:
        return f"{e['theorem']} uses axioms outside the allow-list: {sorted(extra)}"
    # the statement is the one Lean elaborated (lean_check's statements[theorem]), as tree_check reads a certificate's:
    # never the file's text, so no spelling, string, decoy copy or #exit in the source can stand in for it
    elaborated = (res[0].get("statements") or {}).get(e["theorem"])
    if elaborated is None:
        return f"the lean_check report carries no elaborated statement for {e['theorem']}"
    if elaborated != e["statement_sha256"]:
        return f"the elaborated statement of {e['theorem']} changed"
    return None


# -- one run

SHARD_BYTES = 4 * 1024 * 1024
SHARD_WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}")
LEGACY_PACK = re.compile(r"(.+)--([0-9]{4,})")
LEDGER_FILES = ("ROWS.json", "REPLACED.json", "SUPERSEDED.json")


def check_ledger_size(directory, spec):
    names = ("ROWS.json", "SUPERSEDED.json", *replaced_files(directory))
    size = sum((directory / name).stat().st_size for name in names if (directory / name).exists())
    if size >= SHARD_BYTES:
        raise SetupError(f"{directory.relative_to(spec)}: spec ledgers exceed the allowed maximum of "
                         f"{SHARD_BYTES - 1} bytes")


def groups(spec: Path, other: set):
    """Yield physical ledgers, their fixture root, and additive rows in stable reader order."""
    roots = {d for d in spec.iterdir() if d.is_dir() and (d / "ROWS.json").is_file() and d.name not in other}
    extras = {}
    if (spec / "groups").exists():
        if __package__:
            from .discover_dropins import group_fragments
        else:
            from discover_dropins import group_fragments
        try:
            for path, name, rows, _digest in group_fragments(spec):
                if name in other or name in {"groups", "shards"}:
                    raise SetupError(f"{path}: {name} belongs to another row kind")
                group = spec / name
                if group.exists() and not group.is_dir():
                    raise SetupError(f"{group}: expected a fixture directory")
                extras.setdefault(group, []).extend(rows)
        except (OSError, ValueError) as exc:
            raise SetupError(str(exc)) from exc
    segments = {d: [] for d in roots}
    native = []
    shards = spec / "shards"
    if shards.exists() and not shards.is_dir():
        raise SetupError("shards: expected a directory")
    for stack in sorted(shards.iterdir()) if shards.exists() else []:
        if not stack.is_dir() or not SHARD_WORD.fullmatch(stack.name):
            raise SetupError(f"{stack.relative_to(spec)}: expected a stack directory")
        children = sorted(stack.iterdir())
        if children and all(child.is_file() for child in children):
            continue
        for pack in children:
            where = pack.relative_to(spec)
            if not pack.is_dir() or not SHARD_WORD.fullmatch(pack.name):
                raise SetupError(f"{where}: expected a pack directory")
            for name in LEDGER_FILES:
                file = pack / name
                if (name != "SUPERSEDED.json" or file.exists()) and not file.is_file():
                    raise SetupError(f"{where}/{name}: expected a regular ledger")
            check_ledger_size(pack, spec)
            if stack.name == "legacy":
                key = LEGACY_PACK.fullmatch(pack.name)
                if key is None or spec / key[1] not in roots or (pack / "BASES").exists():
                    raise SetupError(f"{where}: expected a numbered segment of a root group using its BASES")
                owner, number = spec / key[1], int(key[2])
                if number < 1 or key[2] != f"{number:04d}":
                    raise SetupError(f"{where}: noncanonical legacy segment number")
                segments[owner].append((number, pack))
            else:
                native.append((pack, pack, []))
    for root in sorted(roots | extras.keys()):
        published = sorted(segments.get(root, []))
        for expected, (number, directory) in enumerate(published, 1):
            if number != expected:
                raise SetupError(f"{root.name}: missing legacy segment {expected:04d}")
            yield directory, root, []
        if published:
            check_ledger_size(root, spec)
        # Segments are the immutable prefix. New root rows are its append buffer.
        yield root if root in roots else None, root, extras.get(root, [])
    yield from native


def group_ledgers(spec, discovered, files=None):
    for directory, group, extra_rows in discovered:
        if directory is None:
            yield group, extra_rows, [], []
            continue
        rows, sup, rep, physical = read_group(directory)
        if files is not None:
            files[directory.relative_to(spec)] = physical
        yield group, rows + extra_rows, sup, rep


def pack_plants(spec, group, rows, superseded, replaced):
    """A generated twin is its own source plant in exactly one pack; legacy plants still come from PLANTS."""
    parts = group.relative_to(spec).parts
    expected = set()
    if len(parts) == 3 and parts[0] == "shards":
        expected = {f"oppack/{parts[1]}/{parts[2]}/{case}" for case in ("positive", "negative")}
    found = {r["id"] for r in rows if isinstance(r["id"], str) and r["id"] in expected}
    for row in rows + [entry["row"] for entry in superseded + replaced]:
        rid, plant = row["id"], row["plant"]
        if any(isinstance(word, str) and word.startswith("oppack/") for word in (rid, plant)):
            if not isinstance(rid, str) or rid != plant or rid not in expected:
                raise SetupError(f"row {rid!r}: the pack plant must name its own shard and witness")
    if expected and found != expected:
        raise SetupError(f"{group.relative_to(spec)}: missing a live positive or negative pack witness")
    return found


def read_group(d: Path):
    rows = load_json(d / "ROWS.json")
    sup = load_json(d / "SUPERSEDED.json") if (d / "SUPERSEDED.json").is_file() else []
    if not isinstance(rows, list) or not isinstance(sup, list):
        raise SetupError(f"{d.name}: ROWS.json and SUPERSEDED.json are lists")
    rep, files = [], []
    for name in replaced_files(d):
        size = os.lstat(d / name).st_size
        if size > REPLACED_BOUND:
            raise SetupError(f"{d.name}: {name} is {size} bytes, over the bound of {REPLACED_BOUND} bytes a file of "
                             "the set is held to")
        part = load_json(d / name)
        if not isinstance(part, list):
            raise SetupError(f"{d.name}: {name} is a list")
        if name != "REPLACED.json" and not part:
            raise SetupError(f"{d.name}: {name} is empty: a file after REPLACED.json holds at least one entry")
        rep += part
        files.append((name, part))
    return rows, sup, rep, files


REPLACED_SPLIT = re.compile(r"REPLACED-([2-9]|[1-9][0-9]+)\.json")
REPLACED_BOUND = 16777216   # the bytes one file of a group's REPLACED set may hold (16 MiB)


def replaced_files(d: Path) -> list:
    """The group's REPLACED files in their order: REPLACED.json, then REPLACED-2.json, REPLACED-3.json and onward,
    numbered without a gap; any other REPLACED*.json name (its case ignored) is a setup error. The names come from the
    folder's listing, as written, so a filesystem that ignores case cannot read REPLACED-2.JSON as REPLACED-2.json."""
    first, split = False, {}
    for name in sorted(os.listdir(d)):
        low = name.lower()
        if not (low.startswith("replaced") and low.endswith(".json")):
            continue
        m = REPLACED_SPLIT.fullmatch(name)
        if name != "REPLACED.json" and m is None:
            raise SetupError(f"{d.name}: {name} is no name of a REPLACED file (REPLACED.json, then REPLACED-2.json, "
                             "REPLACED-3.json and onward)")
        if not stat.S_ISREG(os.lstat(d / name).st_mode):
            raise SetupError(f"{d.name}: {name} is not a regular file")
        if m is None:
            first = True
        else:
            split[int(m.group(1))] = name
    if split and not first:
        raise SetupError(f"{d.name}: {split[min(split)]} stands with no REPLACED.json")
    for want, n in enumerate(sorted(split), start=2):
        if n != want:
            raise SetupError(f"{d.name}: {split[n]} stands with no REPLACED-{want}.json")
    return (["REPLACED.json"] if first else []) + [split[n] for n in sorted(split)]


def entry_id(e):
    """A REPLACED entry's row id, or None where the entry or its row is no object."""
    r = e.get("row") if isinstance(e, dict) else None
    return r.get("id") if isinstance(r, dict) else None


def additive_shards(spec, discovered):
    """Read immutable entry-door leaves with the installed reader."""
    contribution = spec.parent.parent / "contributed"
    if not os.path.lexists(spec / "shards") and not (
        spec.name == "spec" and spec.parent.name == "ci" and os.path.lexists(contribution)
    ):
        return None, [], set()
    if __package__:
        from . import spec_shards as adapter
    else:
        import spec_shards as adapter
    try:
        shards = adapter.load_shards(spec)
        root_groups = {group.name for _, group, _ in discovered if group.parent == spec}
        adapter.check_groups(shards, root_groups)
    except (ValueError, OSError) as error:
        raise SetupError(f"spec shards: {error}") from error
    return adapter, shards, {hashlib.sha256(adapter.canonical_bytes(s)).digest() for s in shards}


def effective_ledgers(spec, discovered, files=None):
    """Project additive leaves against their complete logical ledger, once per group."""
    discovered = list(discovered)
    adapter, shards, digests = additive_shards(spec, discovered)
    physical = list(group_ledgers(spec, discovered, files))
    if not shards:
        return physical, digests
    shard_names = {s["row"]["id"].replace("/", "--").lower() for s in shards if s["schema"] == adapter.SCHEMA}
    all_groups = {}
    for group, rows, superseded, replaced in physical:
        effective = all_groups.setdefault(group, ([], [], []))
        for target, part in zip(effective, (rows, superseded, replaced)):
            target.extend(part)
        for row in [*rows, *(e.get("row") for e in [*superseded, *replaced] if isinstance(e, dict))]:
            rid = row.get("id") if isinstance(row, dict) else None
            if isinstance(rid, str) and rid.replace("/", "--").lower() in shard_names:
                raise SetupError("spec shards: existing_expectation_id")
    for group, (rows, superseded, replaced) in all_groups.items():
        if group.parent != spec:
            continue
        try:
            all_groups[group] = (adapter.compatibility(group.name, rows, superseded, replaced, shards),
                                 superseded, replaced)
        except (ValueError, OSError) as error:
            raise SetupError(f"spec shards: {error}") from error
    return [(group, *ledgers) for group, ledgers in all_groups.items()], digests


def replaced_head(g, e) -> str:
    r = e.get("row") if isinstance(e, dict) else None
    return f"{g.name}: REPLACED entry {r.get('id') if isinstance(r, dict) else '(no row id)'!r}"


def check_replaced(g, e):
    """A REPLACED entry's form: exactly row, by, why; a well-formed row with a text id; by text; why not blank."""
    head = replaced_head(g, e)
    if not isinstance(e, dict) or set(e) != REPLACED_KEYS:
        raise SetupError(f"{head}: an entry is an object with exactly the keys {sorted(REPLACED_KEYS)}")
    try:
        check_row(e["row"])
    except SetupError as x:
        raise SetupError(f"{head}: its row is not a well-formed row ({x})")
    if not isinstance(e["row"]["id"], str):
        raise SetupError(f"{head}: its row's id is not text")
    if not isinstance(e["why"], str) or not e["why"].strip():
        raise SetupError(f"{head}: why is one sentence, not empty")
    if not isinstance(e["by"], str) or not e["by"]:
        raise SetupError(f"{head}: by is the id of a row of the same group, as text")


def check_chains(replaced, live, entries):
    """Each row replaced once, its id never used again, and each entry's chain: every step to a live or replaced row
    of the same group, with the same tool and plant, no cycle, ending in a live row."""
    old = {}
    for g, e in replaced:
        if e["row"]["id"] in old:
            raise SetupError(f"{replaced_head(g, e)}: the row is replaced more than once")
        old[e["row"]["id"]] = (g, e)
    live_ids = {}
    for g, r in live:
        live_ids.setdefault(r["id"], (g, r))
    sup_ids = {e["row"]["id"]: g for g, e in entries}
    for g, e in replaced:
        if e["row"]["id"] in live_ids:
            raise SetupError(f"{replaced_head(g, e)}: its id is used again by a live row")
        if e["row"]["id"] in sup_ids:
            raise SetupError(f"{replaced_head(g, e)}: its id is used again by a superseded row")
    for g, e in replaced:
        head, ent, path = replaced_head(g, e), e, [e["row"]["id"]]
        while True:
            a, b = ent["row"]["id"], ent["by"]
            if b in path:
                raise SetupError(f"{head}: the chain of replacements holds a cycle ({' -> '.join(path + [b])})")
            path.append(b)
            if old.get(b, (None,))[0] == g:
                nxt = old[b][1]
                row = nxt["row"]
            elif live_ids.get(b, (None,))[0] == g:
                nxt, row = None, live_ids[b][1]
            else:
                what = ("a superseded row" if sup_ids.get(b) == g else
                        "a row of another group" if b in live_ids or b in sup_ids or b in old else "no row")
                raise SetupError(f"{head}: the chain step {a!r} -> {b!r} names {what}; by names a live or replaced "
                                 "row of the same group")
            for k in ("tool", "plant"):
                if row[k] != ent["row"][k]:
                    raise SetupError(f"{head}: the chain step {a!r} -> {b!r} changes the {k} "
                                     f"({ent['row'][k]!r} to {row[k]!r})")
            if nxt is None:
                break
            ent = nxt


def check_row(r: dict):
    if not isinstance(r, dict) or not {"id", "plant", "tool", "fixture", "formal", "fixture_sha256"} <= set(r) \
            or set(r) - ROW_KEYS or ("expect" in r) == ("steps" in r) or ("steps" in r and "args" in r):
        raise SetupError(f"row {r.get('id') if isinstance(r, dict) else r!r}: keys must be {sorted(ROW_KEYS)}, with "
                         "expect (and args?) or steps")
    f = r["formal"]
    if not (f == FORMAL_NONE or (isinstance(f, dict) and set(f) == {"theorem", "file"})):
        raise SetupError(f"row {r['id']}: formal is \"none yet\" or {{theorem, file}}")
    if "steps" in r:
        if not isinstance(r["steps"], list) or not r["steps"]:
            raise SetupError(f"row {r['id']}: steps is a non-empty list")
        for i, s in enumerate(r["steps"]):
            if not isinstance(s, dict) or set(s) - STEP_KEYS or not isinstance(s.get("expect"), dict) \
                    or "exit" not in s["expect"]:
                raise SetupError(f"row {r['id']}: step {i} is {sorted(STEP_KEYS)}, its expect naming at least the exit")
    elif not isinstance(r["expect"], dict) or "exit" not in r["expect"]:
        raise SetupError(f"row {r['id']}: expect names at least the exit")


def check_row_ids(rows: list):
    """The form of a row's id (the opening text), for the rows a run will run or defer, in the order they run: a row
    off the form, then a row whose id is an earlier row's once both are written with `--` and their ASCII letters are
    lowered, is a setup error; the first failure is the one raised."""
    seen = {}
    for _g, r in rows:
        rid = r["id"]
        name = rid.replace("/", "--") if isinstance(rid, str) else None
        if name is None or not ROW_ID_NAME.fullmatch(name):
            raise SetupError(f"row {rid!r}: its id, with each / written --, is not 1 to 64 characters of A-Z, a-z, 0-9, "
                             "full stop, underscore and hyphen, beginning with a letter or a digit")
        low = name.lower()   # the name is ASCII here, so only its ASCII letters are lowered
        if low in seen:
            raise SetupError(f"rows {seen[low]!r} and {rid!r}: their ids, with each / written --, are equal once "
                             "ASCII letters are lowered")
        seen[low] = rid


def run_set(live: list, entries: list, root, lean_report, axioms):
    """The rows a run will run or defer, in the order they run: every live row, then the row of each SUPERSEDED entry
    whose supersession no longer holds. Gives (rows, again, report): again is (group, entry, why) for each such
    entry, report the lean_check report read (None with no entries)."""
    again, report = [], None
    if entries:
        if lean_report is None or axioms is None:
            raise SetupError("SUPERSEDED entries need the base's lean_check report and axiom allow-list")
        report, allowed = load_json(lean_report), set(load_json(axioms))
        for g, e in entries:
            why = supersession_holds(e, root, report, allowed)
            if why:
                again.append((g, e, why))
    return live + [(g, e["row"]) for g, e, _why in again], again, report


def read_ledgers(spec, head_groups, files=None, additive_ids=None):
    """Read and validate the complete live and historical id space before selecting a job's rows."""
    live, entries, all_rows, replaced = [], [], [], []
    local_plants = set()
    physical, shard_ids = effective_ledgers(spec, head_groups, files)
    for g, rows, sup, rep in physical:
        for r in rows:
            check_row(r)
            live.append((g, r))
        for e in sup:
            if not isinstance(e, dict) or set(e) != ENTRY_KEYS:
                raise SetupError(f"{g.name}: a SUPERSEDED entry has the keys {sorted(ENTRY_KEYS)}")
            check_row(e["row"])
            entries.append((g, e))
        all_rows += rows + [e["row"] for e in sup]
        for e in rep:   # replaced rows: never live, never in all_rows (not run, plant covered through the chain's end)
            check_replaced(g, e)
            replaced.append((g, e))
        local_plants.update(pack_plants(spec, g, rows, sup, rep))
    ids = [r["id"] for r in all_rows] + [e["row"]["id"] for _g, e in replaced]
    if not all(isinstance(rid, str) for rid in ids):
        raise SetupError("row id must be text")
    check_chains(replaced, live, entries)
    if len(ids) != len(set(ids)):
        raise SetupError("row ids repeat")
    check_row_ids(live + [(g, e["row"]) for g, e in entries + replaced])
    if additive_ids is not None:
        additive_ids.update(shard_ids)
    return live, entries, all_rows, replaced, local_plants


def check_replaced_positions(base, head, head_rep, failed):
    """Preserve each file's entry positions, including across append-only segment publication."""
    new_segments = {}
    for directory, files in head.items():
        if directory.parent == Path("shards/legacy") and directory not in base:
            owner, number = directory.name.rsplit("--", 1)
            new_segments.setdefault(Path(owner), []).append((int(number), dict(files).get("REPLACED.json", [])))
    for directory, files in base.items():
        current = dict(head.get(directory, []))
        # A migration can move a single root replacement ledger into new numbered
        # segments in its original order. A previously split set retains its file anchors.
        if (directory in new_segments and files and not any(current.values())
                and not any(p.parent == Path("shards/legacy") and
                            p.name.rsplit("--", 1)[0] == directory.name for p in base)):
            migrated = [entry for _n, part in sorted(new_segments[directory]) for entry in part]
            prior = [entry for _name, part in files for entry in part]
            if migrated[:len(prior)] == prior:
                continue
        for k, (name, part) in enumerate(files):
            there = current.get(name, [])
            for i, entry in enumerate(part):
                if canon(entry) in head_rep and (i >= len(there) or canon(there[i]) != canon(entry)):
                    failed.append(f"BASE-ROW-CHANGED replaced {entry_id(entry)} (the base holds it in {name} at entry "
                                  f"{i}, and the head's {name} does not: a base entry stands where it stood)")
            if k < len(files) - 1:
                for entry in there[len(part):]:
                    failed.append(f"BASE-ROW-CHANGED replaced {entry_id(entry)} ({name} gains an entry, a file before "
                                  f"the base's last {files[-1][0]}: an earlier file is never written again)")


def compare_base(spec, base_spec, other, live, entries, replaced, failed, say, head_files=None, head_shard_ids=frozenset()):
    """Apply the existing add-only checks across both on-disk layouts, with logical group ownership."""
    head_rows = {canon(r) for _g, r in live} | {canon(e["row"]) for _g, e in entries} \
        | {canon(e["row"]) for _g, e in replaced}
    head_sup = {canon(e) for _g, e in entries}
    head_rep = {canon(e) for _g, e in replaced}
    base_live, base_rep = set(), set()
    if head_files is None:
        head_files = {}
        for _ in group_ledgers(spec, groups(spec, other), head_files):
            pass
    base_files = {}
    base_ledgers, base_shard_ids = effective_ledgers(base_spec, groups(base_spec, other), base_files)
    if not base_shard_ids <= head_shard_ids:
        failed.append("BASE-ROW-CHANGED existing spec shard")
    for g, rows, sup, rep in base_ledgers:
        for r in rows:
            base_live.add((g.relative_to(base_spec), canon(r)))
            if canon(r) not in head_rows:
                failed.append(f"BASE-ROW-CHANGED {r.get('id')}")
        for e in sup:
            if canon(e) not in head_sup:
                failed.append(f"BASE-ROW-CHANGED superseded {e.get('row', {}).get('id')}")
        for e in rep:
            base_rep.add(canon(e))
            if canon(e) not in head_rep:
                r = e.get("row") if isinstance(e, dict) else None
                failed.append(f"BASE-ROW-CHANGED replaced {r.get('id') if isinstance(r, dict) else None}")
    check_replaced_positions(base_files, head_files, head_rep, failed)
    new_rep = [(g, e) for g, e in replaced if canon(e) not in base_rep]
    for g, e in new_rep:   # a new entry holds a row the base holds live, in the same group, unchanged
        if (g.relative_to(spec), canon(e["row"])) in base_live:
            say(f"ROW-REPLACED {e['row']['id']} by {e['by']}")
        else:
            failed.append(f"BASE-ROW-CHANGED replaced {e['row']['id']} (the new entry's row is not a live row "
                          f"of the base's {g.name})")
    return new_rep


def run(gate: Path, spec: Path, base_spec, root, lean_report, axioms, out, quiet=False, lines=None, mode="all",
        lean=None, deferred=None, kern=None, table=None, jobs=1, group_timings=None):
    report_lines = [] if out is not None else None

    def say(*a):
        if report_lines is not None:
            report_lines.append(" ".join(str(x) for x in a))
        if lines is not None:
            lines.append(" ".join(str(x) for x in a))
        if not quiet:
            print(*a)
    refuse_links(spec)
    if base_spec is not None:
        refuse_links(base_spec)
    tdoc = load_json(table if table is not None else gate / "ci/spec/TOOLS.json")
    tools, other = tdoc.get("tools") or {}, set(tdoc.get("other_row_kinds") or {})
    head_groups = groups(spec, other)
    vals = load_values(spec)
    scan_values(spec, vals)
    failed = []
    head_files = {} if base_spec is not None and mode == "all" else None
    head_shard_ids = set()
    live, entries, all_rows, replaced, local_plants = read_ledgers(spec, head_groups, head_files, head_shard_ids)
    # the kernel view: its form and its user, then each kernel row's form, before any row runs, in every mode
    kern = kern if kern is not None else Kern()
    judged, again, report = run_set(live, entries, root, lean_report, axioms)
    gate_files_check(tools, judged, gate)   # tree_from_gate: each view's form, then each named file of the gate
    kernel_table_check(tdoc, tools, judged, vals)
    kernel_rows = [(g, r) for g, r in judged if row_need(r, tools) == "kernel"]
    for g, r in kernel_rows:
        kernel_row_check(r, tools[r["tool"]], vals, (kern.head is not None) if mode == "kernel" else None, g,
                         (kern.laid is not None) if mode == "kernel" else None)
    if mode == "kernel" and kernel_rows and kern.kernel is None:
        raise SetupError("--needs kernel: the spec has kernel rows, and this run has no --kernel")
    # base rows and entries kept (add-only), judged once: in the default mode
    new_rep = None   # the replaced entries the base does not hold; None with no base (none can be told new)
    if mode == "all" and base_spec is not None:
        new_rep = compare_base(spec, base_spec, other, live, entries, replaced, failed, say, head_files, head_shard_ids)
    # supersessions hold, or their rows run again
    if entries:
        lean = report
        for _g, e, why in again:
            failed.append(f"SUPERSESSION-CHANGED {e['row']['id']}: {why}; the row runs again")
    live = judged   # the set the kernel checks judged is the set run
    if mode == "all":
        coverage(spec, base_spec, root, all_rows, failed, say, local_plants)
    # the rows: a row whose view needs lean or root runs only where that is (--needs X), and there only the rows the
    # default mode deferred; each DEFERRED.json entry names its need (an entry without one is a lean row's)
    need_rows = [(g, r, row_need(r, tools)) for g, r in live]
    listed = {"schema": "assure-core.spec.deferred/v1",
              "rows": sorted(({"id": r["id"], "sha256": row_sha(r), **({"needs": n} if n != "lean" else {})}
                              for _g, r, n in need_rows if n), key=lambda x: x["id"])}
    expect_ran = None
    if mode in NEEDS:
        if deferred is None:
            raise SetupError(f"--needs {mode} takes --deferred, the default mode's DEFERRED.json")
        if mode in ("root", "kernel") and os.geteuid() != 0:
            raise SetupError(f"--needs {mode} runs as root (on the throwaway VM of spec-{mode}-rows)")
        want = load_json(Path(deferred))
        if not isinstance(want, dict) or want.get("schema") != listed["schema"] or not isinstance(want.get("rows"), list):
            raise SetupError(f"{deferred}: not a {listed['schema']} list")
        want_rows = {x.get("id"): x.get("sha256") for x in want["rows"]
                     if isinstance(x, dict) and x.get("needs", "lean") == mode}
        have = {x["id"]: x["sha256"] for x in listed["rows"] if x.get("needs", "lean") == mode}
        tag = mode.upper()
        guard = [f"{tag}-ROW-NOT-RUN {i} (a {mode} row the deferred list lacks)" for i in sorted(set(have) - set(want_rows))]
        guard += [f"DEFERRED-NOT-IN-SPEC {i} (a listed row the spec lacks or has changed)"
                  for i in sorted(want_rows) if have.get(i) != want_rows[i]]
        if guard:   # the message names only these: any other finding is printed as itself
            failed += guard
            for f in failed:
                say(f)
            say(f"spec_run: the {mode} rows are not run: {len(guard)} {tag}-ROW-NOT-RUN / DEFERRED-NOT-IN-SPEC findings "
                f"(the spec's {mode} rows are not the deferred list)")
            return 1
        run_rows = [(g, r) for g, r, n in need_rows if n == mode]
        if mode == "lean" and run_rows and lean is None:
            raise SetupError("--needs lean takes --lean, the Lean its rows run with")
        if mode == "kernel" and run_rows:   # the kernel user, looked up once, before the first kernel row
            t0 = tools[run_rows[0][1]["tool"]]
            kern.user = t0["run_as"]
            kern.uid, kern.gid = kernel_user(kern.user, f"tool {run_rows[0][1]['tool']}")
            for q in kern.laid_owned:   # once the user is known: a meta case's laid_kernel_owned files
                os.lchown(q, kern.uid, kern.gid)
                os.chmod(q, 0o444)
        expect_ran = set(have)
    else:
        run_rows = [(g, r) for g, r, n in need_rows if not n]
    keep = out is not None
    out = Path(out) if keep else Path(tempfile.mkdtemp(prefix="spec-out-"))
    try:
        out.mkdir(parents=True, exist_ok=True)
        if mode not in NEEDS:
            (out / "DEFERRED.json").write_text(json.dumps(listed, indent=1, sort_keys=True) + "\n", encoding="utf-8")
            for x in listed["rows"]:
                n = x.get("needs", "lean")
                say(f"DEFERRED {x['id']} (needs {n}: run by spec-{n}-rows, not passed here)")
        by_need = {n: sum(1 for x in listed["rows"] if x.get("needs", "lean") == n) for n in sorted(NEEDS)}
        if mode == "plan":
            say(f"spec_run --plan-only: " + ", ".join(f"{c} {n} rows" for n, c in by_need.items() if c or n == "lean")
                + " listed, none run")
            return 0
        seconds = {}
        rc = judge(gate, run_rows, entries, vals, tools, failed, say, lean=lean, expect_ran=expect_ran,
                   need=mode if mode in NEEDS else None, kern=kern, jobs=jobs, seconds=seconds)
        if listed["rows"] and mode == "all":
            for n, c in by_need.items():
                if c:
                    say(f"spec_run: {c} rows deferred (needs {n})")
        if mode == "all":
            say(f"spec_run: {len(replaced)} replaced entries, {len(new_rep)} new in this change" if new_rep is not None
                else f"spec_run: {len(replaced)} replaced entries; no base given, so none is judged new")
        if keep:
            with (out / "spec-report.json").open("w", encoding="utf-8") as f:
                json.dump({"schema": "openpremise.spec-report/v1", "exit": rc, "lines": report_lines}, f, indent=1)
                f.write("\n")
        if group_timings is not None:
            Path(group_timings).write_text(json.dumps(seconds, sort_keys=True) + "\n", encoding="utf-8")
        return rc
    finally:
        if not keep:
            shutil.rmtree(out, ignore_errors=True)


def lone_surrogate(obj) -> bool:
    """Whether a value holds a text (a key or a value) with a code point from U+D800 to U+DFFF, which UTF-8 cannot
    encode, by a walk with its own stack."""
    stack = [obj]
    while stack:
        v = stack.pop()
        if isinstance(v, dict):
            stack.extend(v)
            stack.extend(v.values())
        elif isinstance(v, list):
            stack.extend(v)
        elif isinstance(v, str) and any("\ud800" <= c <= "\udfff" for c in v):
            return True
    return False


def defective_doc(spec: Path, which: str):
    doc = load_json(spec / "DEFECTIVE.json") if (spec / "DEFECTIVE.json").is_file() else {"entries": []}
    if not (isinstance(doc, dict) and isinstance(doc.get("entries"), list)
            and all(isinstance(d, dict) for d in doc["entries"])):
        raise SetupError(f"{which} DEFECTIVE.json: the file's form is an object whose entries is a list of objects")
    if not all(isinstance(d.get("plant"), str) for d in doc["entries"]):
        raise SetupError(f"{which} DEFECTIVE.json: an entry's plant is not a text")
    if any(lone_surrogate(d) for d in doc["entries"]):
        raise SetupError(f"{which} DEFECTIVE.json: an entry holds a lone surrogate")
    replaced = doc.get("replaced", [])
    if not isinstance(replaced, list):
        raise SetupError(f"{which} DEFECTIVE.json: replaced's form is a list")
    held = {canon(d) for d in doc["entries"]}
    for it in replaced:
        if not (isinstance(it, dict) and set(it) == {"entry", "because"} and isinstance(it["entry"], dict)
                and isinstance(it["because"], str) and it["because"].strip()
                and not any(c < " " or c == "\x7f" for c in it["because"])):
            raise SetupError(f"{which} DEFECTIVE.json: a replaced item's form is exactly entry (an object) and because"
                             " (a text not blank, no character below U+0020 and no U+007F)")
        if not isinstance(it["entry"].get("plant"), str):
            raise SetupError(f"{which} DEFECTIVE.json: an entry's plant is not a text")
        if lone_surrogate(it):
            raise SetupError(f"{which} DEFECTIVE.json: a replaced item holds a lone surrogate")
        if canon(it["entry"]) in held:
            raise SetupError(f"{which} DEFECTIVE.json: a replaced item's entry {it['entry'].get('plant')!r} also"
                             " stands in entries")
    return doc["entries"], replaced


def coverage(spec, base_spec, root, all_rows, failed, say, local_plants):
    """Every listed plant covered by a row or a DEFECTIVE entry, each DEFECTIVE.json in its form, and coverage
    add-only against the base, a DEFECTIVE entry leaving only into one `replaced` item (the default mode only)."""
    plants_doc = load_json(spec / "PLANTS.json") if (spec / "PLANTS.json").is_file() else {"files": {}}
    entries, replaced = defective_doc(spec, "SPEC")
    for d in entries:
        rep = (d.get("replacement") or {}).get("kind")
        if rep not in REPLACEMENTS or (rep == "dropped" and not d.get("ruling_sha256")):
            raise SetupError(f"DEFECTIVE {d.get('plant')}: replacement {rep!r} (dropped needs ruling_sha256)")
    if base_spec is not None:
        # coverage is add-only too: a plant leaves only with its retired self-test file; DEFECTIVE entries are kept,
        # or replaced in the open: moved unchanged into one `replaced` item, one new entry of its plant in their place
        bp = load_json(base_spec / "PLANTS.json") if (base_spec / "PLANTS.json").is_file() else {"files": {}}
        base_entries, base_replaced = defective_doc(base_spec, "BASE_SPEC")
        head_files = plants_doc.get("files") or {}
        for fname, f in (bp.get("files") or {}).items():
            hf = head_files.get(fname) or {}
            retired = hf.get("status") == "retired" and not real_path_under(root, fname).exists()
            for pid in sorted(set(f.get("plants") or []) - set(hf.get("plants") or [])):
                if not retired:
                    failed.append(f"PLANT-REMOVED {pid} (its file {fname} is not retired and absent)")
        head_def = {canon(d) for d in entries}
        base_def = {canon(d) for d in base_entries}
        for d in base_entries:
            if canon(d) not in head_def:
                items = [it for it in replaced if canon(it["entry"]) == canon(d)]
                same = [e for e in entries if e.get("plant") == d.get("plant")]
                if not (len(items) == 1 and len(same) == 1 and canon(same[0]) not in base_def):
                    failed.append(f"BASE-ROW-CHANGED defective {d.get('plant')}")
        for i, it in enumerate(base_replaced):
            if i >= len(replaced) or canon(replaced[i]) != canon(it):
                failed.append(f"BASE-ROW-CHANGED defective {it['entry'].get('plant')}")
        for it in replaced[len(base_replaced):]:
            plant = it["entry"].get("plant")
            if canon(it["entry"]) not in base_def:
                failed.append(f"BASE-ROW-CHANGED defective {plant}")
            shown = "".join("\\\\" if c == "\\" else f"\\x{ord(c):02x}" if c < " " or c == "\x7f" else c
                            for c in str(plant))
            say(f"DEFECTIVE-REPLACED {shown}: named for the landing read")
        for d in entries:
            if canon(d) not in base_def:
                say(f"DEFECTIVE-ADDED {d.get('plant')} ({(d.get('replacement') or {}).get('kind')}): named for the landing read")
    covered = {r["plant"] for r in all_rows} | {d["plant"] for d in entries}
    known = set(local_plants)
    for fname, f in (plants_doc.get("files") or {}).items():
        if f.get("status") not in STATUSES:
            raise SetupError(f"PLANTS {fname}: status {f.get('status')!r}")
        known |= set(f["plants"])
        for p in sorted(set(f["plants"]) - covered):
            failed.append(f"UNCOVERED {p}")
    for p in sorted(covered - known):
        failed.append(f"UNKNOWN-PLANT {p}")


def judge_row(gate, g, r, vals, tools, lean, kern):
    """Run one isolated fixture and return its comparison and display text."""
    if row_need(r, tools) == "kernel":   # inside the run's own folder: root's, 0711, passed and not listed
        if kern.root is None:
            kern.root = kern.own_root = Path(tempfile.mkdtemp(prefix="spec-kernel-"))
            os.chmod(kern.root, 0o711)
        work = Path(tempfile.mkdtemp(prefix="spec-row-", dir=kern.root))
    else:
        work = Path(tempfile.mkdtemp(prefix="spec-row-"))
    if row_need(r, tools) == "root":   # the producer user the tool drops to must reach the fixture
        os.chmod(work, 0o755)
    closed = []
    try:
        env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "TMPDIR": str(work), "HOME": str(work),
               "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull, "LC_ALL": "C.UTF-8",
               "GIT_AUTHOR_NAME": "spec", "GIT_AUTHOR_EMAIL": "spec@example.com", "GIT_COMMITTER_NAME": "spec",
               "GIT_COMMITTER_EMAIL": "spec@example.com", "GIT_AUTHOR_DATE": "2026-11-07T00:00:00Z",
               "GIT_COMMITTER_DATE": "2026-11-07T00:00:00Z",
               # git's background upkeep off for every git call made in this environment (the fixture's and
               # the tool's): no detached gc or maintenance outlives its call, so none takes or drops a lock
               # (objects/maintenance.lock) under the hand-over's walk; command-scope config, in no file
               "GIT_CONFIG_COUNT": "2", "GIT_CONFIG_KEY_0": "gc.auto", "GIT_CONFIG_VALUE_0": "0",
               "GIT_CONFIG_KEY_1": "maintenance.auto", "GIT_CONFIG_VALUE_1": "false"}
        tree, aux, sha = materialize(r, g, vals, work, env, placed_of(tools.get(r["tool"]), r["tool"], gate))
        if sha != r["fixture_sha256"]:
            raise SetupError(f"row {r['id']}: the fixture differs from its pin (fixture_sha256)")
        kern_call(kern, "after_pin", r, tree, work)
        got, exp, stopped = verdict(r, tools, gate, tree, aux, work, env, vals, lean=lean, closed=closed, kern=kern)
        kern_call(kern, "after_verdict", r, tree, work)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    same = canon(exp) == canon(got)
    line = ("ROW-OK " if same else "ROW-DIFFERS ") + r["id"] + ("" if stopped is None else " step %d" % stopped)
    return same, closed, line + ("" if same else " | got " + canon(got).decode())


def row_verdicts(gate, live, vals, tools, lean, kern, jobs, seconds):
    """Schedule individual rows so even a single large group can occupy every worker.
    Ordered consumption keeps setup errors, supersession reruns and reports in serial order."""
    def timed(pair):
        group, row = pair
        begin = time.monotonic()
        result = judge_row(gate, group, row, vals, tools, lean, kern)
        return group, row, result, time.monotonic() - begin

    def ordered():
        if jobs == 1:
            yield from map(timed, live)
        else:
            # Keep one row running and one ready per slot. A slow early row bounds both
            # memory and speculative work. Retire from the front in canonical order.
            rows = iter(live)
            with ThreadPoolExecutor(max_workers=jobs) as pool:
                pending = deque(pool.submit(timed, pair) for _, pair in zip(range(2 * jobs), rows))
                try:
                    while pending:
                        result = pending.popleft().result()
                        pair = next(rows, None)
                        if pair is not None:
                            pending.append(pool.submit(timed, pair))
                        yield result
                finally:
                    for future in pending:
                        future.cancel()

    for group, row, result, elapsed in ordered():
        seconds[group.name] = seconds.get(group.name, 0) + elapsed
        yield row, result


def judge(gate, live, entries, vals, tools, failed, say, lean=None, expect_ran=None, need=None, kern=None,
          jobs=1, seconds=None):
    """Keep the kernel's shared process sweeps, root-user work and caller hooks serial."""
    if need in ("root", "kernel") or getattr(kern, "after_pin", None) or getattr(kern, "after_verdict", None):
        jobs = 1
    own_wrong, ran = [], set()
    try:
        for r, (same, closed, line) in row_verdicts(gate, live, vals, tools, lean, kern, jobs,
                                                     seconds if seconds is not None else {}):
            ran.add(r["id"])
            if closed:
                if closed[0]:
                    say(f"BUS-CLOSED {r['id']}")
                else:
                    failed.append(f"BUS-STILL-OPEN {r['id']}")
            if not same:
                own_wrong.append(r["id"])
            say(line)
    finally:
        if kern is not None and kern.own_root is not None:
            shutil.rmtree(kern.own_root, ignore_errors=True)
            kern.root = kern.own_root = None
    if expect_ran is not None and ran != expect_ran:
        failed.append(f"{(need or 'lean').upper()}-ROW-NOT-RUN {sorted(expect_ran - ran)} (the run set is not the deferred list)")
    for i in own_wrong:
        failed.append(f"DIFFERS {i} (spec_run's own equality)")
    for f in failed:
        say(f)
    say(f"spec_run: {len(live)} rows run, {len(entries)} superseded, {len(failed)} findings")
    return 1 if failed else 0


def kern_call(kern, name: str, row: dict, tree: Path, work: Path):
    """The Kern's call of that name, where one is set, handed exactly the row's id, its tree and its work folder; an
    error out of it is a setup error naming the row, never a verdict and never passed over."""
    call = getattr(kern, name, None) if kern is not None else None
    if call is None:
        return
    try:
        call(row["id"], tree, work)
    except Exception as e:
        raise SetupError(f"row {row['id']}: the run's {name} call failed ({type(e).__name__}: {e})")


def files_sha(d: Path) -> str:
    lines = sorted("%s  %s" % (hashlib.sha256(p.read_bytes()).hexdigest(), p.relative_to(d).as_posix())
                   for p in d.rglob("*") if p.is_file())
    return hashlib.sha256(("\n".join(lines) + "\n").encode()).hexdigest()


CASE_KERNEL_KEYS = ("kernel_stand_in", "head_tree", "head_other_writable", "laid_root", "laid_other_writable",
                    "laid_kernel_owned", "without")


def case_kernel(c: dict, d: Path, kernel, head, laid=None):
    """A case's table and, in mode kernel, its stand-in kernel copy, its head tree, its laid root and the flags it
    runs without: (table, Kern), each path held inside the case folder with no link on the way. The stand-in, the
    head tree and the laid root are copied into folders of the superuser's, mode 0755, inside the case's own 0711
    folder (the laid root's links kept as links, so a case can plant one)."""
    cid, mode = c["id"], c.get("mode", "all")
    for k in CASE_KERNEL_KEYS:
        if k in c and mode != "kernel":
            raise SetupError(f"case {cid!r}: {k} is read only in mode kernel")
    if "head_other_writable" in c and "head_tree" not in c:
        raise SetupError(f"case {cid!r}: head_other_writable is read only beside head_tree")
    for k in ("laid_other_writable", "laid_kernel_owned"):
        if k in c and "laid_root" not in c:
            raise SetupError(f"case {cid!r}: {k} is read only beside laid_root")

    def inside(k, want):
        if not isinstance(c[k], str):
            raise SetupError(f"case {cid!r}: {k} is a path inside the case folder")
        p = real_path_under(d, c[k])
        if not (p.is_file() if want == "file" else p.is_dir()) or p.is_symlink():
            raise SetupError(f"case {cid!r}: {k} names no {want} inside the case folder")
        return p
    table = inside("table", "file") if "table" in c else None
    kern = Kern(kernel, head, laid)
    if mode != "kernel":
        return table, kern
    wo = c.get("without", [])
    if not isinstance(wo, list) or set(wo) - {"kernel", "head-tree", "laid-root"}:
        raise SetupError(f"case {cid!r}: without is a list of \"kernel\", \"head-tree\" and \"laid-root\"")
    if "kernel" in wo:
        kern.kernel = None
    if "head-tree" in wo:
        kern.head = None
    kern.root = Path(tempfile.mkdtemp(prefix="spec-kernel-"))
    try:
        case_kernel_fill(c, kern, inside)
        if "laid-root" in wo:   # after the fill: a case may hold a laid root and run without it
            kern.laid = None
    except BaseException:   # the case's folder, with what it holds, where its setup ends in an error
        shutil.rmtree(kern.root, ignore_errors=True)
        raise
    return table, kern


def case_kernel_fill(c: dict, kern, inside):
    """case_kernel's own folder: mode 0711, the stand-in kernel copy, the head tree and the laid root."""
    cid = c["id"]
    os.chmod(kern.root, 0o711)
    if "kernel_stand_in" in c:
        src = inside("kernel_stand_in", "file")
        (kern.root / "kernel").mkdir(mode=0o755)
        os.chmod(kern.root / "kernel", 0o755)
        dst = kern.root / "kernel" / "assure-kernel"
        shutil.copyfile(src, dst, follow_symlinks=False)
        os.chmod(dst, 0o755)
        check_kernel_copy(str(dst), f"case {cid!r}: kernel_stand_in")
        kern.kernel = str(dst)
    if "head_tree" in c:
        src = inside("head_tree", "folder")
        shutil.copytree(src, kern.root / "head", symlinks=True)
        os.chmod(kern.root / "head", 0o755)
        kern.head = kern.root / "head"
        hw = c.get("head_other_writable", [])
        if not isinstance(hw, list):
            raise SetupError(f"case {cid!r}: head_other_writable is a list of paths inside the head tree")
        for rel in hw:
            if not isinstance(rel, str):
                raise SetupError(f"case {cid!r}: head_other_writable is a list of paths inside the head tree")
            p = real_path_under(kern.head, rel)
            os.chmod(p, stat.S_IMODE(os.lstat(p).st_mode) | 0o002)
    if "laid_root" in c:
        src = inside("laid_root", "folder")
        shutil.copytree(src, kern.root / "laid", symlinks=True)
        os.chmod(kern.root / "laid", 0o755)
        kern.laid = kern.root / "laid"
        lw = c.get("laid_other_writable", [])
        if not isinstance(lw, list) or not all(isinstance(rel, str) for rel in lw):
            raise SetupError(f"case {cid!r}: laid_other_writable is a list of paths inside the laid root")
        for rel in lw:
            p = real_path_under(kern.laid, rel)
            os.chmod(p, stat.S_IMODE(os.lstat(p).st_mode) | 0o002)
        lo = c.get("laid_kernel_owned", [])
        if not isinstance(lo, list) or not all(isinstance(rel, str) for rel in lo):
            raise SetupError(f"case {cid!r}: laid_kernel_owned is a list of files inside the laid root")
        for rel in lo:
            p = real_path_under(kern.laid, rel)
            if not stat.S_ISREG(os.lstat(p).st_mode):
                raise SetupError(f"case {cid!r}: laid_kernel_owned is a list of files inside the laid root")
            kern.laid_owned.append(p)


def run_meta(gate: Path, meta_path: Path, lean=None, kernel=None, head=None, laid=None):
    try:
        if kernel is not None:   # once, at the start, before any case
            check_kernel_copy(kernel)
        cases = load_json(meta_path).get("cases")
        if not isinstance(cases, list) or not cases:
            raise SetupError("the meta file has no cases")
        for c in cases:
            d = gate / c["dir"]
            if Path(c["dir"]).is_absolute() or ".." in Path(c["dir"]).parts or not (d / "spec").is_dir():
                raise SetupError(f"case {c.get('id')!r}: no case directory {c['dir']!r} with a spec/ in the gate")
            if files_sha(d) != c["files_sha256"]:
                raise SetupError(f"case {c['id']!r}: its files differ from the pinned sha256")
            if c.get("mode", "all") not in ("all", "plan", *sorted(NEEDS)):
                raise SetupError(f"case {c['id']!r}: mode is all, plan, " + " or ".join(sorted(NEEDS)))
    except (KeyError, SetupError) as e:
        print(f"spec_run --meta: setup error: {e}")
        return 2
    wrong = 0
    for c in cases:
        d, scratch = gate / c["dir"], None
        if c.get("make_links") or c.get("pad_to"):
            # a case that needs a symlink, or a file past a size, makes it in a scratch copy: the repository itself
            # never holds one
            scratch = Path(tempfile.mkdtemp(prefix="spec-meta-"))
            shutil.copytree(d, scratch / "case", symlinks=True)
            d = scratch / "case"
            for rel, size in (c.get("pad_to") or {}).items():
                try:
                    f = d / safe_rel(rel)
                except SetupError:
                    f = None
                st = os.lstat(f) if f is not None and os.path.lexists(f) else None
                if st is None or not stat.S_ISREG(st.st_mode) or type(size) is not int \
                        or not st.st_size < size <= 2 * REPLACED_BOUND:
                    shutil.rmtree(scratch, ignore_errors=True)
                    print(f"spec_run --meta: setup error: case {c['id']!r}: pad_to names a regular file of the case "
                          f"and a size past its own, at most {2 * REPLACED_BOUND} bytes")
                    return 2
                os.chmod(f, st.st_mode | stat.S_IWUSR)
                with open(f, "ab") as out:
                    left = size - st.st_size
                    while left:
                        n = min(left, 1048576)
                        out.write(b" " * n)
                        left -= n
            for rel, target in (c.get("make_links") or {}).items():
                link = d / safe_rel(rel)
                if Path(target).is_absolute() or not (link.parent / target).resolve().is_relative_to(d.resolve()):
                    print(f"spec_run --meta: setup error: case {c['id']!r}: a link must stay inside its case")
                    return 2
                link.parent.mkdir(parents=True, exist_ok=True)
                os.symlink(target, link)
        opt = lambda n: d / n if (d / n).exists() else None   # noqa: E731
        lines, kern = [], None
        try:
            table, kern = case_kernel(c, d, kernel, head, laid)
            got = run(gate, d / "spec", opt("base-spec"), opt("root") or d, opt("lean-report.json"),
                      opt("axioms.json"), None, quiet=True, lines=lines, mode=c.get("mode", "all"), lean=lean,
                      deferred=opt("deferred.json"), kern=kern, table=table)
        except SetupError as e:   # the refusal's own message, so a case can name which refusal it is
            got = 2
            lines.append(f"setup error: {e}")
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired, OSError):
            got = 2
        finally:
            if scratch is not None:
                shutil.rmtree(scratch, ignore_errors=True)
            if kern is not None and kern.root is not None:
                shutil.rmtree(kern.root, ignore_errors=True)
        missing = [w for w in c.get("expect_lines") or [] if not any(w in ln for ln in lines)]
        good = got == c["expect_exit"] and not missing
        wrong += not good
        print(("META-OK " if good else "META-WRONG ") + f"{c['id']}: exit {got}, expected {c['expect_exit']}"
              + (f"; lines not printed: {missing}" if missing else ""))
    print(f"spec_run --meta: {len(cases)} cases, {len(cases) - wrong} as stated, {wrong} not")
    return 1 if wrong else 0


def job_count(text):
    if text == "auto":
        count = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else (os.cpu_count() or 1)
        return min(8, max(1, count))
    if not re.fullmatch("[1-9][0-9]*", text):
        raise argparse.ArgumentTypeError("jobs must be auto or a positive integer")
    return int(text)


def main(argv=None):
    ap = argparse.ArgumentParser(description="GATE-SPEC-001: run the gate tools over the spec rows")
    ap.add_argument("--gate", help="the base commit's copy: TOOLS.json and the tools the rows run")
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--spec")
    g.add_argument("--meta")
    ap.add_argument("--base-spec")
    ap.add_argument("--root", default=".")
    ap.add_argument("--lean-report")
    ap.add_argument("--axioms")
    ap.add_argument("--out")
    ap.add_argument("--jobs", type=job_count, default=1, help="isolated rows in parallel: auto or a positive integer")
    ap.add_argument("--group-timings", help="record the sum of row wall times per group, in seconds")
    m = ap.add_mutually_exclusive_group()
    m.add_argument("--plan-only", action="store_true", help="write OUT_DIR/DEFERRED.json and run no row")
    m.add_argument("--needs", choices=sorted(NEEDS), help="run only the rows whose tool needs this (with --deferred)")
    ap.add_argument("--lean", help="the Lean binary a lean row's {{lean}} names (the job's pinned toolchain)")
    ap.add_argument("--deferred", help="the default mode's DEFERRED.json: the rows --needs X must run, exactly")
    ap.add_argument("--kernel", help="the kernel copy a kernel row runs (the job's copy of the head's build)")
    ap.add_argument("--head-tree", help="the tree a kernel row's {{head}} names (the job's copy of the head's tree)")
    ap.add_argument("--laid-root", help="the folder a kernel row's {{laid}} names (the job's head profile folders, "
                    "laid by the gate's folder tool), reached through no link; with --needs kernel or --meta only")
    ap.add_argument("--kernel-user-count", metavar="NAME", help="print the count of NAME's processes, and nothing else")
    ap.add_argument("--end", action="store_true", help="with --kernel-user-count: end what it counts, then count again")
    a = ap.parse_args(argv)
    if a.kernel_user_count is not None:
        try:
            if a.gate or a.spec or a.meta:
                raise SetupError("--kernel-user-count is given alone, without --gate, --spec or --meta")
            uid, _gid = kernel_user(a.kernel_user_count, "--kernel-user-count")
            found = len(user_procs(uid))
            if not a.end:
                print(f"spec_run --kernel-user-count: {a.kernel_user_count}: {found} processes")
                return 0
            after = end_user_procs(uid)
            print(f"spec_run --kernel-user-count --end: {a.kernel_user_count}: {found} processes found, {after} after "
                  "ending them")
            return 0 if after == 0 else 1
        except (SetupError, OSError) as e:
            print(f"spec_run: setup error: {e}")
            return 2
    if a.end:
        ap.error("--end is given only with --kernel-user-count")
    if not a.gate or not (a.spec or a.meta):
        ap.error("--gate and one of --spec or --meta are required")
    gate = Path(a.gate).resolve()
    head = Path(a.head_tree).resolve() if a.head_tree else None
    laid = None
    if a.laid_root is not None:
        if not (a.meta or a.needs == "kernel"):
            ap.error("--laid-root is given only with --needs kernel or --meta")
        try:
            laid = checked_laid_root(a.laid_root)
        except SetupError as e:
            print(f"spec_run{' --meta' if a.meta else ''}: setup error: {e}")
            return 2
    if a.kernel is not None:
        a.kernel = os.path.abspath(a.kernel)   # absolute, with no link followed: its test is of the file as named
    if a.meta:
        return run_meta(gate, Path(a.meta), lean=a.lean, kernel=a.kernel, head=head, laid=laid)
    try:
        if a.needs == "kernel" and a.kernel is not None:   # once, at the start, before any row
            check_kernel_copy(a.kernel)
        return run(gate, Path(a.spec), Path(a.base_spec) if a.base_spec else None, Path(a.root),
                   Path(a.lean_report) if a.lean_report else None, Path(a.axioms) if a.axioms else None, a.out,
                   mode="plan" if a.plan_only else (a.needs or "all"), lean=a.lean, deferred=a.deferred,
                   kern=Kern(a.kernel, head, laid), jobs=a.jobs, group_timings=a.group_timings)
    except (SetupError, subprocess.CalledProcessError, subprocess.TimeoutExpired, OSError) as e:
        print(f"spec_run: setup error: {e}")
        return 2


if __name__ == "__main__":
    if sys.flags.isolated and not __package__:
        os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                                 "spec_run", *sys.argv[1:]])
    sys.exit(main())
