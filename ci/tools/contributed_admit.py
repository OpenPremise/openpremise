#!/usr/bin/env python3
"""The decider for an outside hand's pull request: is it add-only premise data of the closed form, and nothing else?

    python3.14 -I -S -B ci/tools/contributed_admit.py admit --repo DIR --base COMMIT --head COMMIT --out REPORT.json
    python3.14 -I -S -B ci/tools/contributed_admit.py authored --repo DIR --range BASE..HEAD --identity TEXT
        --out REPORT.json
    python3.14 -I -S -B ci/tools/contributed_admit.py whose --repo DIR --commit FULL-ID --identity TEXT
    python3.14 -I -S -B ci/tools/contributed_admit.py whose --repo DIR --walk FULL-ID --identity TEXT
    python3.14 -I -S -B ci/tools/contributed_admit.py whose --repo DIR --list --identity TEXT < IDS
    python3.14 -I -S -B ci/tools/contributed_admit.py headers --fixture DIFFERENTIAL.json --sha256 HEX
        --out REPORT.json
    python3.14 -I -S -B ci/tools/contributed_admit.py remake      (reserved: exit 2, not built)

REGISTERED FINITE MODEL. The base may enroll the four-row route-access table in its own ledger.
For this one content ID, ROW.json repeats the existing model row, RECORD.json carries the finite
certificate, CITES.json carries its positive and two contradiction models, and READ.txt states its
scope. The base must match the enrolled ledger row, policy and definition. SECOND.txt is outside
this registration. These are the only exceptions to the ordinary external-library content rules
below. Every input still passes the same Git-tree, filename, mode, object-budget and byte-form rules.

WHAT `admit` DECIDES. It reads the RAW TREE OBJECTS of the two commits, each tree it walks by the store's own object
read (`cat-file --batch-command`: git's own tree bytes, parsed entry by entry into the mode's text as written, the name's bytes
and the object id), and the blobs by their object ids; it never reads a listing folded by path, so a tree that names
an entry twice cannot hide the first under the second. It ADMITS (exit 0) only where the head differs from the base by
added contributions under the root `contributed/` and by nothing else. A contribution is one folder `contributed/<ID>/`,
ID 64 lower-case hex, holding exactly the regular files (mode `100644`) ROW.json, CITES.json, RECORD.json and READ.txt,
and optionally SECOND.txt, and no other entry. Every JSON file is in the canonical form (keys sorted, one space of
indent, ASCII, one line feed at the end, no key twice at any depth); every text file is printable ASCII and line feeds,
ending in one line feed. ROW.json holds exactly a ledger library row's keys (id, artefact {kind external, path null,
sha}, statement, scope (one of THE SCOPES below), source, status premised, proof null; no alias and no limit_items,
which are the tree's to give), and its id is
the content key the tree gate computes (the sha256 of the canonical JSON, sorted keys, separators `,` and `:`, UTF-8, of
{"pin": artefact.sha, "statement": statement}) and the folder's name, and is no row of the base's
premises/PREMISES.json. CITES.json and RECORD.json hold their closed keys. RECORD.json's `not_established` is a
list of at least one item, each exactly {what, work}, and each of the two is ONE LINE OF PRINTABLE ASCII OF AT LEAST
ONE CHARACTER (F5): an item whose `what` or `work` has no characters is `keys`, at RECORD.json.
The archive's name in CITES.json is exactly `[A-Za-z0-9][A-Za-z0-9._+-]{0,254}` (the archive check joins it into an
address, so no slash, space or mark of an address may stand in it); under the scope `library/cpython/cpython` it is
exactly `Python-<release>.tar.xz` or `Python-<release>.tgz`, <release> three whole numbers joined by full stops, none
with a leading zero (a final release's source archive; a pre-release name is `keys`); under `library/go/<module>` it is
the module proxy's own name, `v<major>.<minor>.<patch>[-<pre-release>][+incompatible].zip`; under
`kernel/linux/<release>` it is exactly `linux-<release>.tar.xz` or `linux-<release>.tar.gz` of the scope's own
release (each else `keys`). The cites are SORTED by (the
clause's number, so C2 before C10; the member; the lines, null first, then [first, last]; the sha256), and no whole
cite stands twice. The files agree: the three ids, the scope, the archive's sha256, every clause C1 to C<clauses>
cited and none beyond, under `library/cpython/cpython` RECORD.json's release equal to the three numbers of the
archive's name, under `kernel/linux/<release>` and `runtime/<name>/<release>` RECORD.json's release equal to the
scope's own release, and the sha256 of READ.txt (and of SECOND.txt where it stands) as RECORD.json names it.
THE SCOPES, a closed list; each is held whole to its form (`scope_fault`), and a scope off every form is `keys`:
  library/pypi/<package>, library/npm/<package>, library/crates/<package>   each registry's own name form (npm
      and crates with their registries' own lengths; PyPI publishes none);
  library/cpython/cpython   exactly: the standard library;
  library/go/<module>   a Go module path: a first element that is a lower-case host name holding a full stop, then
      elements of letters, digits, `_`, `-` and `.`, none empty, none beginning or ending with a full stop (so none
      is `.` or `..`); no `~` and no `+`; Go's proxy publishes no length;
  library/maven/<group>/<artifact>   Maven coordinates: a group of dot-joined parts of letters, digits, `_` and
      `-`, and an artifact of letters, digits, `_`, `-` and `.`, not beginning or ending with a full stop;
  library/nuget/<package>   a NuGet id: parts of letters, digits and `_` joined by single `.` or `-`, at most 100
      characters (NuGet's own bound);
  os/<distro>/<package>   distro one of alpine, almalinux, amazonlinux, arch, centos, debian, fedora, opensuse,
      rhel, rocky, ubuntu, and the package of that family's own name form (Debian policy's for debian and ubuntu;
      the RPM form for the RPM distributions; abuild's for alpine; pacman's for arch);
  kernel/linux/<release>   a kernel.org release: two to four whole numbers joined by full stops, each of at most
      nine digits with no leading zero (`6.6`, `6.6.12`; four for the 2.6 series); no other scope under `kernel/` is admitted;
  runtime/<name>/<release>   name one of bun, cpython, deno, dotnet, erlang-otp, go, node, openjdk, php, pypy, ruby,
      rust, and a final release of one to four such whole numbers.
  Every form is a regular expression held whole (`re.fullmatch`), of ASCII bytes only (ROW.json and CITES.json are
  ASCII before a key is read), and no part of a scope names a file this tool opens: a scope is data the row carries.
WHOLE NUMBERS. Every whole number in a JSON file (in CITES.json a clause's number and both numbers of `lines`; in
RECORD.json `clauses`) is written with at most nine digits, no sign and no leading zero, else `keys`. Its text is held
to that form BEFORE it is parsed, so no number of any length reaches the interpreter's own conversion, and no input
raises an error of the interpreter's own: each fault is a line. V5 READS: no sign; A NUMBER WRITTEN WITH A LEADING
ZERO IS NO JSON, and is refused as `bytes_form`, by D3's order (`01` is off F2, "not JSON this tool reads", and
`bytes_form` stands before `keys`); so is a plus sign. V5's `keys` is said of what is JSON (a minus sign, ten digits,
a fraction, an exponent, a boolean): a number written with a fraction or an exponent (`2.0`, `2E0`) is held as the
text it is, so its bytes are canonical and it is off V5's written form, `keys`.
THE TREES, held entry by entry (the mode's text, the name, the object id; equal object ids make all that lies beneath
equal, and nothing under them is walked):
  EVERY WALK READS AN ENTRY's KIND FROM ITS MODE and never from the type of the object it names; an entry whose mode
  and object type disagree is an entry of the wrong kind where it stands (in a folder the base holds `not_added` at
  that path, in an added one `entry_kind`). ONE function, `below`, decides "may I go below this entry" for all the
  walks (a folder's mode as git reads it, naming a tree), so a third walk cannot differ.
  EVERY TREE OBJECT IS HELD WHOLE OR REFUSED (V15), by ONE function, `hold_tree`, that `admit` and `authored` both
  call: (a) its entries stand strictly ascending in git's own order (names compared as bytes, a tree's name taken with
  "/" after it); (b) no two entries have the same name bytes (a file beside a folder of one name passes (a) and is
  refused here); (c) no name is empty, `.`, `..`, `.git` in any ASCII letter case, or holds a slash; (d) every entry's
  kind is one of the closed list (mode `40000` a tree; `100644`, `100755`, `120000` a blob; `160000` a commit, which
  the store need not hold, and which is never asked of it: by its mode's VALUE, in any spelling), an object of a
  type git does not know among the faults, a line and never a setup error.
  A tree whose id equals the base's (the parent's) at that place is not opened; every other is held in ALL its
  entries, kept ones included, since order and uniqueness are facts of the object and not of an entry. The fault this
  closes: a raw tree read one way and checked out by git another (an entry NAMED `<held>/ROW.json` beside a held
  folder is checked out over the admitted row). The rules below are its instances, and keep their codes.
  Outside the root, the head's top tree is held to the base's: its entries unique and in git's order, and every entry
  but `contributed` byte-equal to the base's. A changed, added or removed entry, an entry named twice, a name that
  holds a slash, an added empty tree, a mode written another way or an entry out of git's order is `changed_outside`
  at that top-level name; `contributed` itself standing out of git's order is `changed_outside` at `contributed`.
  AN ENTRY EQUAL TO ITS BASE TWIN IS ASKED NOTHING (V2 as revised at 17:20:37Z): a top-level entry byte-equal to its
  twin in the other top tree (the mode's text as written, the name, the object id; `top_twins`) is HELD BY V2, and
  nothing is asked of its object, not its bytes, its size or its kind: its kind is what its mode's text says in both
  trees, and V15 (d) is of trees the tool opens at or under the root. So an equal top-level blob of main whose file
  is gone, or holds other bytes, is not this run's matter. `contributed` and `premises` are asked only where THE
  ROOT's OWN PAIR differs (the revision of 00:15:48Z): where the head's root entry and the base's hold one id,
  nothing is asked of the root or of anything beneath it, by `admit` and by `authored` alike, and the two entries
  as written give the answer (an equal pair: the head adds nothing under the root, `empty` where nothing else
  differs; a mode text that differs: the entry's own line, `entry_kind contributed`); and THE BASE's LEDGER is
  asked of the store only where that pair differs (V5 as revised at 00:15:48Z), so a head that changes only outside
  the root is refused `changed_outside` from the top entries alone, the ledger's file present or absent. A TOP ENTRY THAT DIFFERS FROM ITS TWIN IS REFUSED UNREAD (V2 and V20 d as revised at
  17:36:10Z): its line, `changed_outside` at its name, comes from the two entries as written, and nothing is asked
  of its object either (`top_asked`), so V20 (d), which is of an asked object, does not arise there: the same exit 1
  and line whether that object stands in the store or not. The head's `premises` is asked only where it is equal.
  IN `authored` TOO (V25 as revised at 17:36:10Z): of the top trees `authored` compares, only the root's entry is
  asked; a top entry outside the root is read by neither mode, whether its two ids are equal (nothing is the run's
  matter there) or differ (the line comes from the two entries alone and nothing below is read).
  OUTSIDE THE ROOT THE HEAD's TOP TREE IS BOUNDED BEFORE IT IS READ (V28 a): its size is asked of the store first,
  and a top tree larger than the base's top tree and one entry of the root's name WITH A MODE OF SIX DIGITS (V31: the
  longest mode git writes, so the root written as a file, a link, a submodule or with `040000` is read and refused
  under V3 and V12 as `entry_kind contributed`, on a base with no root as on one with it) is refused
  UNREAD, one line, `changed_outside /`. Within that bound the report names each top-level entry at fault, and a
  name is printed bounded (`shown`). No tree outside the root is opened: a top-level entry whose id is the base's
  is equal with all beneath it, and one whose id differs is the refusal by itself, at its name (V28 b).
  `contributed` named more than once in the top tree is `changed_outside` at `contributed` (V2, V12: the top tree's
  entries unique and in git's order). The one entry `contributed` is of mode exactly `40000` holding a tree, else
  `entry_kind` at `contributed` (that code is of the root's MODE alone, V12). The root's own tree out of git's order,
  or a root whose tree object's bytes are no tree, is `entry_kind` at `contributed`.
  Under it, every entry the base holds is byte-equal to the base's, else `not_added` at that path: a file changed,
  deleted, re-moded or added inside a contribution the base holds is `not_added` at the file's path, and a held
  folder's own tree off V15 (its entries re-ordered, say) is `not_added` at the folder.
  Inside an added contribution (and in any added folder under the root), every entry name is unique, none is empty,
  `.`, `..`, `.git` in any letter case, or holds a slash, a folder entry's mode is exactly `40000` and a file entry's
  exactly `100644` as written in the raw tree (`100664` is not `100644`); else `entry_kind` at that path; an added
  folder's tree out of git's order is `entry_kind` at the folder.
  AN ENTRY UNDER THE ROOT THAT NAMES AN EMPTY TREE (V17), wherever it sits (directly under the root, in an added
  folder or in a folder the base holds) and whatever its name, how its folder's mode is written, or its count
  (written once or twice; a file's mode naming a tree, empty or not, is an entry of the wrong kind, not V17's):
  git writes no such entry. Where the change adds no other path (what differs is such entries, and folders holding
  nothing else), it is `empty`, one line; else `entry_kind` at that entry, one line.
  A TREE OBJECT UNDER THE ROOT WHOSE BYTES DO NOT PARSE is refused in both modes: `entry_kind` at its path here, and
  `authored_outside` at its path in `authored`.
  A TREE OF THE BASE that the comparison opens (its top tree, its root, a held folder beside a changed one) is held by
  the same function, and one that fails it is a setup error, exit 2 (V16): main's own object is wrong, and no
  contribution is blamed.
Otherwise it REFUSES (exit 1), one line for each fault, sorted, `REFUSED <code> <at>: <why>`, each fault under the
first code of this closed list of thirteen that it breaks: empty, changed_outside, not_added, entry_kind, folder_name,
file_name, file_missing, bytes_form, keys, id_key, id_in_ledger, files_disagree, too_many. `empty` is a head whose
tree is the base's tree (nothing is contributed, so nothing is admitted), or one whose only difference under the root
adds no path (empty trees, V17); it names `contributed/`. A head that differs only outside the root is
`changed_outside`, not `empty`. A file with a fault of its own is not read further (a link, an executable, a file off
its form); a check that needs it is not made, so one fault is said once.
A setup error (an argument off its form, no such commit, a store it cannot read, a store not read as it stands (V20,
below), an object asked of the store that it does not hold, an object whose bytes do not hash to its id (V25), a
commit's or a tag's header that git reads otherwise (V26), a top tree it cannot parse, a base ledger it cannot read)
is exit 2, with one line on standard error and no report of this run, and nothing at `--out` touched (THE OUTPUT
CLASS, below). AN ASKED OBJECT THAT IS ABSENT is exit 2 naming its id (V20 d): never a refusal of the contribution and never
a fetch. GIT's OWN EMPTY TREE IS NEVER ABSENT: git answers the tree of no entries (in each object format, the id that
format gives the zero bytes of a tree) whether or not a file or a pack entry holds it, and that answer is no fetch, no
other store and no substitute, for by V25 the object is the bytes its id names, whatever holds them: the tool hashes
the zero bytes it is given as a tree and holds the result to the id it asked (Git.know, where an entry's header says
a tree of no bytes; the one tree reader, where a tree is opened), so an asked empty tree is read as held and every
rule applies to it as to any tree. That exception is made BY THE HASH and by no list of ids: an id whose header says
a tree of no bytes and whose hash is not that id is V25, exit 2, and any other id git answers without the store
holding its bytes is still (d), exit 2. A MODE IS READ BY ITS VALUE, as git reads it (octal digits, leading zeros as git allows them): an entry git
takes for a submodule (`160000`, `0160000`, `00160000`, every value git's own reading makes a submodule) is NEVER
ASKED of the store, which need not hold its commit, and takes the refusal its place gives it (`changed_outside`
outside the root, where it differs from the base's entry; `entry_kind` inside it; `authored_outside` in `authored`).

V26, THE HEADERS: THE TOOL READS A COMMIT's AND A TAG's HEADER AS GIT READS IT, OR IT STOPS; IT NEVER PASSES A LINE
OVER. (a) An id in a header (a commit's `tree` and each `parent`; a tag's `object`) is hex digits of EITHER LETTER
CASE, of the store's own id length, LOWERED BEFORE ANY USE: the object is asked and held under the lowered id, and
V25 hashes what comes back. A full id given as a revision is read so too (V24 a). (b) In the header (the bytes before the
first empty line) every line that begins `tree ` or `parent ` (a commit) or `object ` (a tag) is taken in the place
git takes it (a commit: `tree` the first line, the `parent` lines straight after it; a tag: `object` the first
line), or the whole object is a SETUP REFUSAL, exit 2, naming the object and the line's number: an id of another
length or with a byte that is no hex digit; a second `tree` line; a `parent` line after the first line that is
neither; no `tree` line first. A range walk that meets such a commit stops the run; it does not go round it. Every
commit and tag the tool reads is read by this one rule, the base, the head and every commit of a walk alike. (c) So
a commit git walks is walked by the tool, and a contribution the rule admits is not refused for the letter case of
an id in the head's or the base's header. (d) A COMMIT HAS GIT's WRITTEN SHAPE OR IT STOPS THE RUN: its header is, in
this order and nothing between, ONE `tree` line, zero or more `parent` lines, ONE `author` line, ONE `committer` line,
then any further header lines, then the EMPTY LINE that ends the header, every one of these lines ended by a line feed
inside the object. A commit that lacks any of them, or ends before the empty line (a `parent` line with nothing after
it, which git does not take as a parent; a `tree` line alone), is a setup refusal, exit 2, naming the object and what
is missing, wherever the tool meets it: the head, the base, a range walk on either side, below the base. A further
`author` or `committer` line is judged too (the loud side); a further `tree` or `parent` line stops the run as (b)
says. (e) A TAG LIKEWISE: ONE `object` line, ONE `type` line (one of git's four kinds), ONE `tag` line, each ended by
a line feed, in that order, then any further header lines and the empty line; and the kind its `type` line names is
the kind of the object the tool finds and hashes at the `object` id (a commit; a tag, for a tag of a tag). Else exit
2 naming the tag. (git's own `mktag` takes a header with no empty line after it and writes that tag; `git tag`
writes the empty line, a message or none. Such a tag stops the run: the stopping side, as (e) rules it.)
(f) NO CONTROL BYTE IN A HEADER: a byte below 0x20 other than the line feeds that end its lines (a
NUL, a tab, a carriage return), anywhere in a commit's or a tag's header, the identity lines among them, is a setup
refusal naming the object and the line. So V23's test (the identity followed by a space) meets no byte it was not
written for. THREE NEAR-MISSES, BY CHOICE (V26 f stands strict, as the keeper ruled): a commit git writes with a tab
inside a name (git trims only a name's ends), and a merge of a signed tag whose message holds a tab (git copies the
tag, tabs and all, into the merge's `mergetag` header), are both refused with "header line N holds the control byte
0x09"; and an identity git itself writes in ISO-2022-JP (`i18n.commitEncoding=ISO-2022-JP`: its escape sequences
carry the byte 0x1b) is refused with "header line N holds the control byte 0x1b", the line saying to commit again
with an identity in UTF-8 (the commit that reaches main is the merging job's own, so nothing of the contributor's
identity is lost by asking for one the rule takes). That is stricter than git, and loud: `authored` reads every ancestor of the base, so such a commit is refused
at its own head's round and never stands below a base.
(g) THE KIND IS PART OF THE SHAPE: every header line that names an object names one of the kind git asks there: a
commit's `tree` line a tree, each `parent` line a commit, a tag's `object` line the kind its `type` line says. ONE
function, `Git.held_header`, holds it for every commit and tag the tool reads (`admit`'s base and head, a tag peeled
to its commit, every commit of `authored`'s walk on both sides of the base): it reads the object raw (V25), parses
its header (parse_commit or parse_tag), and holds the kind of each object a line names: a commit or a tag a line
names is read and hashed, its kind its hash's; a tree a line names is the store's header's word until the run opens
it, and it is hashed at that opening (V25, below); else exit 2 naming the object and the line. An object a line names that the store lacks is V20 d (exit 2 naming the id).
THE TAG's FLOOR (V26 e): a tag object shorter than its store's id in hex plus 24 bytes (64 bytes for sha1, 88 for
sha256) is refused, exit 2 naming the tag, whatever its shape: git 2.43.0's tag reader (the release whose reading
the kept fixture records) returns an error for any tag below that length, so git peels no such tag and neither does
this tool.
THE DIFFERENTIAL KEPT (`headers`): commit AND tag objects, each with git's recorded reading of it and the git release
that gave it (git version 2.43.0), are ONE fixture under ci/spec, held by its sha256 (`--sha256`, the view's, checked
before a byte is parsed): 2,204 random commit objects, four tags T1 to T4 and their control
in both forms, tags of every kind and of a wrong kind, and commits whose `tree` or `parent` line names an object of
the wrong kind (V26 g), beside the objects of the store they were recorded in (`store_holds`, each with its kind).
A commit's recorded reading is its tree and parents (rev-list --parents -1, log -1 --format=%T); a tag's, the object
git peels it to (rev-parse --verify TAG^{}); null where git refuses it. The sub-command reads every object by the
reading every other mode makes (parse_commit, parse_tag with the floor, the kinds of V26 g from the fixture's own
objects and `store_holds`), after hashing its bytes to its recorded id, and prints the counts by class and by kind:
both read the same, both refuse, git reads and the tool stops, the tool reads what git reads otherwise, the tool
reads what git refuses. Each object of the last two classes is a refusal line (exit 1); both are 0 over the kept fixture.
No object of the fixture is run and no git is called: its bytes are data, parsed.
NOT ESTABLISHED (V26): that git takes no other spelling of a header id than hex of either case. The forms tried are
the rows' (upper and mixed case in a `parent`, a `tree` and a tag's `object` line, in stores of both id lengths; 39
digits, a letter outside hex, a second `tree` line, a `parent` line after the author line; and V26 d to f's: an object
that ends inside its header, a header lacking its `author` or `committer` line, a tag whose `type` names another kind,
a NUL, tab or carriage return in a header line); a spelling found later is a member of this class.
The report (REPORT.json, canonical JSON; nine keys): {schema, base, head, ids (the contributions' ids, sorted), refused [{code,
at, why}], admit (a boolean), base_ref, head_ref (each null where the revision was a full id, else {name, id}: the
ref name as given and the id it resolved to, V24 a), object_format (the store's, V25)}; base and head are the
commits' ids (a tag peeled by its raw objects). A path or other text from the head is printed with each character outside printable
ASCII, and the backslash, written as an escape, so no text of the head can make a line of its own.

WHAT IT DOES NOT JUDGE. That the statement is true; that the cites say what the read says (the remake's two parts hold
that); that the archive exists (the remake fetches it); any word of the text against the tree's closed names (the
standing gates do, over the same head, and the merge waits for them). SECOND.txt counts for nothing here beyond its
form and its sha256. It does not ask that the base be an ancestor of the head.
NOT ESTABLISHED (V25): that no two byte strings share an id under the store's hash. The tool holds every object's
bytes to the id it asked for; that two different objects cannot share one id is the hash's property, not this tool's.

V24, THE TOOL ASKS GIT NO QUESTION WHOSE ANSWER A DERIVED FILE OF THE STORE CAN GIVE. (a) A REVISION IS A FULL OBJECT
ID OR A REF's FULL NAME, nothing else, DECIDED BY THE TEXT ALONE before any call:
a full id is exactly as many hex digits as the store's object format has (40 or 64; V26 (a): of either
letter case, lowered before any use); a ref's
full name begins `refs/`, is well formed (git's own rules, ref_well_formed) and is NO SYMBOLIC REF (the block's
revision of 14:59:11Z). Anything else is a setup refusal,
exit 2, one line, nothing at --out, before any object is read (before the store is opened at all): any `~`, `^`, `@`,
`:` or `..`, a short id, a bare branch name, HEAD, a path of the store (`info/refs`, `logs/HEAD`, `config`,
`packed-refs`, `objects/info/packs`, FETCH_HEAD). A full id is used as it is, with no git call. A ref's full name is
first asked, by ONE call that says whether THAT EXACT NAME is a symbolic ref (`git symbolic-ref --no-recurse -q --
NAME`: it reads the ref's own file alone and follows no target; exit 0 symbolic, exit 1 not, exit 128 where the file
holds no ref git reads, which is V24 (a)'s line that the refs give no id), and a SYMBOLIC REF IS
A SETUP REFUSAL, exit 2, one line naming it, wherever it points (to `info/refs`, to `logs/HEAD`, or to another true
ref: the rule is the form, not the target); the tool follows no ref to another name. Only then is the name
confirmed ONCE, by ONE call (`git show-ref --verify -- NAME`: the ref's own file under refs/ or packed-refs, by that
exact name, no other name tried, and the presence of the object it names tested), which gives its id, and the report
states the name and the id. That call reads NO OBJECT AND NO FILE NAMED BY THE CALLER's TEXT but the ref itself (git
also opens objects/pack and tests the named object's loose path, as the list under V20 says). No caller's text is handed to a resolver
that reads a file of the store by that text. (b)
EVERY PARENT, ANCESTRY AND REACHABILITY RELATION THE TOOL USES IS READ BY THE TOOL FROM RAW COMMIT OBJECTS, each
held by V25: `authored`'s range (the commits reachable from the head and not from the base), and a tag peeled to its
commit (its own `object` line). `admit` uses no such relation (it compares the two commits' trees). The tool runs no
git command that walks history or answers from an index of it (no rev-list, merge-base, log or name-rev), and no
call that resolves a revision but (a)'s one `show-ref --verify` of a ref's full name (beside (a)'s one `symbolic-ref
--no-recurse`, which resolves nothing: it says whether the name is symbolic). (c) EVERY git CALL runs with `core.commitGraph=false` (and
`core.multiPackIndex=false`), beside V20's terms: the second hold, (b) being the first. A store that HOLDS a
commit-graph, a commit-graph chain, a multi-pack index or bitmaps is not refused: they are never asked.
V25, THE TOOL HASHES WHAT IT READS, in one sentence: it holds to its id every object whose bytes it uses; of a tree it never opens it takes the store's word for the kind and no more, and whether such an object's bytes are its id's is the store's maker's to answer.
For EVERY object the tool reads, of any kind and through any git call (a commit, a tree, a blob, a tag; the objects
asked only for their type and size among them, which are read whole for it, a tree a header line names and the run
never opens alone excepted, which is asked its header and nothing more), it computes git's own object id over (type, size, bytes) as the store gave them and holds it to the id it asked for;
a difference is a setup refusal, exit 2, naming the id, and nothing of that object is used. So "the object" is the
bytes the id names, whatever file or pack holds them. An answer of the store shorter or longer than its header
states (a loose object whose header states another size) is caught by a fence (each `contents` question followed by
an `info` question of the same id) and the object is then read from its own loose file, inflated and hashed by this
tool: exit 2 naming the id. THAT READ IS HELD TO V28 AS EVERY OTHER IS: the inflating stops at the first piece
whose bytes past the header exceed the header's stated size, or the bound the caller holds for the object,
whichever is first, with one setup line naming the object and its stated size and saying it holds more; the stream
is never inflated to its end, and its full count is never printed. The tool's other own reads of a stream are held
so too: a header line of the batch's answer to `LINE_BOUND` bytes, and the answer of every other git call
(rev-parse, config) to `RUN_BOUND` bytes, each checked at every piece. An object of a type git does not know is read and hashed so too. The store's OBJECT
FORMAT is read once (its config's extensions.objectformat; none written is sha1) and stated in the report; a format
the tool does not hash (other than sha1 and sha256) is exit 2, its one setup line naming the format and the formats the tool hashes. A REVISION's OBJECT IS HASHED BEFORE ITS HEADER's
KIND IS BELIEVED: where the store's header says the object --base, --head or --range names is no commit and no
tag, the object is read (its size asked first, at most COMMIT_BOUND) and hashed before that word is used, so an
overwritten head commit whose bytes do not hash to its id is named by V25's hash line, as its tree and blob twins
are; one over COMMIT_BOUND is "no commit of the store" unread (V28: the size is judged before the bytes), the one
place the header's kind is said first, since no commit or tag the tool reads is larger. THE HEAD's ROOT TREE, read entry by entry against the
bound (V22), is still read to its end to be hashed: past the bound nothing more of it is parsed or kept, but it is
used only once its id is its hash.

WHAT IT NEVER DOES. It checks out nothing, runs no file of the head, follows no link (a link is refused as an entry,
never read) and opens no path outside the repository's store: every byte of the head it reads is an object read by its
object id. It writes nothing but its report, and nothing into the store. Of premises/ it reads only the ids of the
base's ledger (no other object under premises/ is asked of the store, not even its header).
THE STORE IS READ AS IT STANDS (V20). Before any object is read (`Git.hold_store`), a store is refused, a setup error,
exit 2, one line naming the cause, where any of these holds: (a) a promisor remote, `extensions.partialclone`, a
remote's partial clone filter or a promisor pack: a partial clone, whose git would fetch an absent object from
elsewhere and write it into the store; (b) an alternates file (`objects/info/alternates`,
`objects/info/http-alternates`): objects would be read from another store, a path outside this one; (c) a grafts
file (`info/grafts`) or a shallow file (`shallow`): the store
would answer a parent question with other parents than the commit objects hold; and a configuration of the store that
includes another file (`include.path`, `includeIf.<condition>.path`), which is configuration read from outside the
store. The answer is read from the store's own files: the git folder and the common folder that `rev-parse` names, and
their `config` and `config.worktree` read by `git config --file FILE --no-includes --list --null`.
THE INCLUDE, CLOSED AS A CLASS (V20): BEFORE ANY git CALL THAT SETS UP IN THE STORE, the store's `config` and
`config.worktree` (read by the tool itself, bounded, no link followed) are held by TWO GUARDS, EACH WITH ITS OWN LINE
FIRST, GIT's OWN PARSER asked from OUTSIDE the store, `git config --file FILE --no-includes --list --null`
with no `-C`, its working folder the tool's own empty home and git's search for a repository stopped there, so that
git sets up in no repository and reads nothing but FILE; a key `include.path`, `include.<x>.path` or
`includeIf.<condition>.path` in its answer, in any case, is refused with the include line (the store's config
includes another configuration file), one line for the whole class, and no process of the run opens the file the
include names. SECOND, the tool's own byte check: text shaped like an `include` or `includeIf` section's opening
(in any case, followed by any byte no section name holds) that git's parser did not read as an include (in a
comment, inside a value) is refused with ITS OWN line, which says the config holds such text and never that the
store includes a file. A FILE git's parser cannot read is a setup line naming that call. Each is exit 2.
THE STORE IS ONE REAL FOLDER (V20 e), asked FIRST, of the file system alone (lstat, no link followed), before any git
call: `--repo` is a real folder holding the repository itself (its `.git` a real folder, or the bare store itself);
a `.git` FILE pointing elsewhere (a linked worktree's, a submodule's) or a `.git` link is refused; so is a store
holding a `commondir` file; its `objects` folder, its `pack` and its `info` folder are real folders, no link; and
NOTHING UNDER THE STORE THAT THE TOOL's READS PASS THROUGH IS A LINK: every file and folder of the store that git
or the tool reads to answer the tool's questions is held by lstat as a real file or folder inside the store before
any object is read (a link, a pipe, a device or a socket is refused, one line naming it, nothing read through it).
WHICH FILES THAT IS, AND HOW THE LIST WAS FOUND: every git call this tool makes (the five below) was run under
`strace -f -e trace=%file` on stores of each kind, and every path it opened or tested inside the store was taken:
  `rev-parse --absolute-git-dir --git-common-dir`  HEAD, config, commondir (git's test that a folder is a store
                                                   reads HEAD, objects and refs)
  `config --file F --no-includes` (outside)        F alone: the store's config, config.worktree, asked from the
                                                   tool's empty home, no `-C`, before any call in the store
  `config --file F --no-includes`                  config, config.worktree (this tool's own question)
  `symbolic-ref --no-recurse -q -- refs/NAME`     config, the ref's own file refs/NAME (lstat and open; no
                                                   target followed, no object read)
  `show-ref --verify -- refs/NAME`           config, the ref's own file refs/NAME, packed-refs (a symbolic
                                                   ref is refused before it), objects/pack and the named object's loose
                                                   path (its presence tested, nothing read); reftable/ where a store
                                                   keeps its refs so. The revision's text is never tried as a file
                                                   at the store's top (`info/refs` and `logs/HEAD` given as revisions: refused
                                                   by rev_form before any call)
  `cat-file --batch-command`                       config, objects/ (the fan-out folders, the loose objects,
                                                   objects/pack and every pack, index and multi-pack-index,
                                                   objects/info/alternates), info/grafts, shallow
  and this tool itself                             objects/info/alternates, objects/info/http-alternates,
                                                   info/grafts, shallow and objects/pack's names (V20 a to c)
So the hold is of the CLASS, not of the files the trace happened to show: EVERY ENTRY AT THE STORE's TOP (since a
revision's text may name any file there) is a regular file or a real folder, and the folders the reads go into,
`objects`, `refs`, `logs`, `info`, `worktrees` and `reftable` (STORE_WALKED), are walked whole, every entry beneath
them a regular file or a real folder. A folder at the top that none of these calls reads (hooks, say) is held
itself but not walked. git must then name that same folder as both its git folder and its common folder.
The environment's object-folder and alternate variables (GIT_OBJECT_DIRECTORY,
GIT_ALTERNATE_OBJECT_DIRECTORIES, and GIT_DIR, GIT_COMMON_DIR and the others that would move the store) are UNSET BY
THE TOOL for every git call, not trusted to be absent: the store's own objects are read, whatever the caller's
environment names.

V28, NO OBJECT IS READ WHOSE SIZE IS OVER ITS BOUND, AND THE SIZE IS ASKED OF THE STORE BEFORE A BYTE IS READ: for
every object the tool opens, its type and size are asked of the store's own header of it (`Store.header`: git's
`info`, which inflates a loose object's header alone and reads a packed object's entry header; for an object of a
type git does not know, the loose file's header alone, at most 256 inflated bytes), and an object over its bound is
refused unread. The bounds: the head's top tree, the base's top tree's size plus one entry of the root's name with
a mode of six digits (V31; over it, `changed_outside /`); a tree of the root on the head's side, V11's figure (`4096` entries) times the
longest admitted entry (`LONGEST_ENTRY`, a folder's `40000`, a space, 64 hex, a NUL and the wider id: `103` bytes,
so `421888` bytes), beyond the size of its base twin where the base holds that path (over it, the root's own
refusal: V11's line, `bytes_form contributed/`); a file of the five, its form's bound below (over it, `bytes_form`
at its path); a commit or a tag, `COMMIT_BOUND` (1,048,576 bytes, THE BLOCK's TERM since its revision of 10:33:44Z,
the figure the tree's own gates take as the largest text file of a record; main's longest commit is about 8 KiB):
read whole only where the store gives its size at or under it; over it the run ends 2 with one line that says the
object's SIZE and the bound, never a line about the commit's shape, wherever it is met (a revision's commit, a
parent, a named landing), and no code of D3 is a commit's. A commit that large reaches main only by a hand of
ours through main's ordinary road; ONCE ONE STANDS IN MAIN's HISTORY, `authored` reads it as an ancestor of the base
and so ENDS EVERY LATER ROUND AT 2, and `admit` ends 2 while it is the base's parent: known and said, no refusal code
made of it. An entry's object whose header's kind is not its mode's
(within the larger of the two bounds) is read whole and hashed when its entry is known (V25: a forged pack index or
header is caught there, exit 2), and so is an entry's blob within KNOW_BOUND (`262144` bytes, the largest form's
bound); a larger one is never read, and a tree an entry names is asked its header alone until it is opened. UNDER
THE ROOT IN `admit` A BLOB IS READ ONCE IN THE RUN AND HASHED, as outside it: where a file of the five is
opened (V30: its bytes held for each other folder that names it and dropped after the last), and a blob refused by
its name, its place or its form's bound (within KNOW_BOUND) at Git.settle, before any line is printed; so its kind
and size are its hash's, and a store whose header states another is exit 2 by V25, never the refusal that header's
word would choose. A blob over KNOW_BOUND is never read (V28: the size is judged before the bytes; its line is
`bytes_form`, from the size the store gives, a refusal either way). THE ONE CLASS WITH NO HASH stays the block's:
a tree the run never opens (a tree equal to its twin; in `authored`, a range tree no commit of the identity needs).
A tree of the base's side in `admit` (its top tree, its root, a folder it holds) is main's own
object, asked its size and read without a bound (V16). MAIN's OWN IN `authored` is the range's base and what stands
below it, and nothing else: EVERY TREE OF A COMMIT IN THE RANGE is the pusher's until main's run has passed it, whoever
its author and whatever it is read for (the identity's own, a parent, a named landing, a named landing's parent): its
size is asked first and it is refused unread over the bound the tool holds for the identity's own trees (a top tree:
the base's top tree and V31's width; a tree under it: TREE_BYTES_BOUND beyond the base's tree at that place); over
it, the identity's commit that needed the tree is RED, `authored_outside`, at that tree's place, exit 1, the same
under any memory limit. A named landing below the base is main's own. THE IDS ARE COMPARED FIRST: a tree whose id
EQUALS its twin's (a commit's top tree and its parent's, a landing's and its parent's, any pair the walk compares) is
never opened and its size is never asked; an equal pair is the end of it, so a commit of the identity whose top tree
is its parent's changes nothing (one that claims to be an undo fails V34 (e) with no tree of the pair read). The size
question above is asked only of a tree whose id differs from its twin's. AN ID-EQUAL ENTRY IS ASKED NOTHING, AT
ANY DEPTH: where an entry's object id equals its twin's at that path, a tree's
or a file's, in `admit` and in `authored`, the store is asked nothing of that object (not its bytes, its size or its
header's kind); its kind is what its mode's text says on each side, and where the two mode texts differ the entry
gets the changed-mode line from the two entries as written, the id still unasked (twin_known). In `authored` the commit's top tree is bounded as the head's is (beyond its parents' largest), its
root tree and every tree it writes beyond the parent's twin as a tree of the root is; one over its bound is RED at
its place, or at `/`. OUTSIDE THE ROOT `authored` READS NOTHING BELOW A TOP-LEVEL ENTRY (V28 b and c):
where the top tree's two ids for an entry outside the root differ, that entry's name IS the first differing path,
and the line (`authored_outside <commit> ci`) is made from the two entries alone. V29's sum of the bytes of the
trees read holds of EVERY walk the tool makes, and in `authored` OF BOTH SIDES OF EVERY PAIR: each tree a walk
opens under the root, the commit's and the parent's alike (the root trees first, then each folder, a folder removed
or added among them), adds to the walk's one sum its bytes beyond the base's tree at its place, its size asked of
the store before a byte of it is read; a tree of main's own (the range's base and below) adds nothing. At the first
tree whose bytes take the sum past `421888` the walk stops, before that tree is read, with V29's one line (`bytes_form <commit>
contributed/`), the same under any memory limit: so a parent of another hand holding many wide folders, each
re-written by one commit of the identity, is that line, never a read of both sides whole. THE VERDICT NEVER DEPENDS ON THE MACHINE's MEMORY (V28 c), CORRECTED TO WHAT THE TOOL DOES: every
object a stranger can send is read under a bound of this text, so such a refusal is exit 1 with its code on a
small machine and a large one alike; the objects read without a bound are main's own (the base's side, V16), and
below the interpreter's own need no line of the tool runs (NO ANSWER, below). So "the same under any memory limit"
holds of every limit that leaves room for those two, and is not claimed beyond it. EVERY FIGURE OF THIS
PARAGRAPH AND THE NEXT IS MEASURED ON ONE NAMED HOST, the seat host `symbolia-seat-host-004`,
other jobs sharing it; ONE HOST's MEASURE, never a bound of the code, and another host's interpreter needs a little
more or less (a second host measured about 2 per cent above these figures); the tool
process's own peak resident set by the host's `/usr/bin/time`, its git batch apart, each case run with no limit and
under `ulimit -v 262144` (`prlimit --as=268435456`, THE LIMIT THIS TEXT NAMES), the larger of the two given: a top
tree naming one entry a million times (`29,000,000` bytes) refused unread, `changed_outside /`, in under 1 s at
`31,428` KiB, the print byte for byte the same under the limit; a ROW.json whose loose header gives 2,147,483,648
bytes, `bytes_form` at it, unread, at `31,436` KiB, the same under the limit; the WORST ADMITTED contribution, as
below.
THE PEAK, AS FIGURES (V28 c, V29, V30), on that host, the two prints byte for byte equal wherever the
run is inside the length below. `admit`: the highest seen was `59,756` KiB, a refusal inside the bounds of MANY
LONG LINES (one added folder of the five files and `3,887` more entries, each name `80` bytes of non-printable bytes
holding a slash, the tree `419,945` bytes inside its bound of `421,888`: `3,887` lines, each printing the name twice
at four characters a byte; over repeated runs on a loaded host from `58,544` to `58,712` KiB before the text grew by its kept sum's rule, from `58,680` to `58,804` KiB after, and from `59,404` to `59,756` KiB at the text that counts a header's chain,
three turns, the same shape with `4,080` names of `70` bytes from `58,724` to `59,008` KiB beside it), the print and the
report the same with the limit and without; measured over names of `70` to `1,000` bytes, each count the most the
tree's bound takes: `57,900` KiB at `70` bytes (`4,080` entries), `58,516` at `90`, `53,268` at `100`, `51,908` at
`400`, `43,028` at `1,000`; one blob under `3,990` names of six
bytes beside the five (its `file_name` lines) `39,676` KiB; `4,096` files directly under the root, `37,320` KiB. The worst contribution it admits (eight
contributions, each file at or just under its bound: `143678`, `261925`, `16207`, `262144` and `262144` bytes) is
ADMIT at `35,516` KiB. What `admit` keeps is bounded by V11's count and V29's sum, so it has no length. `authored`,
ONE FIGURE AND THE BYTES KEPT FOR EACH COMMIT: one commit of the identity adding 4,000 files is GREEN at `37,056`
KiB, one commit of another hand at COMMIT_BOUND at `35,132` KiB; and then what was learnt of each further commit of
the range, kept to the run's end so that no id is read twice (V30): its parsed header, whose author and committer
lines are kept whole for the identity's test, about 1 MiB for a commit at COMMIT_BOUND (eight such commits at
`42,560` KiB); and for a commit of the identity the parsed entries of the trees its walk opens, about 2.7 MiB under
V11's count and V29's one sum of both sides (eight such commits each adding 4,000 files at `56,508` KiB); the
commit re-writing 40 wide folders of a parent of another hand stops at V29's
line before either side's first wide folder is read, at about 29 MiB with no limit and under the limit, the two
prints the same). THE RANGE LENGTH
AT WHICH THAT REACHES THE LIMIT THIS TEXT NAMES: about 220 commits at the commit bound, and about 80 commits of the
identity each adding 4,000 files; commits of an ordinary size (a few hundred bytes kept each) reach it only past a
range of several hundred thousand. PAST THAT LENGTH THE RUN ENDS 2, WHICH IS NO ANSWER: one setup line naming the
interpreter's MemoryError, nothing at --out, never an admission. Measured: 260 commits at the commit bound, GREEN
with no limit at 284 MiB, exit 2 with that line under the limit. The gate's range is one push (the built commit, or
an undo, standing on the base), far inside both lengths.
WHAT git MUST INFLATE TO HAND AN OBJECT OVER: THE CHAIN SUM.
The limit is a fixed bound. A store may hold
an object as a delta, and git rebuilds it through its base, that base's base, and so down to an object stored whole,
holding a base and its result together as it does. BEFORE THIS TOOL ASKS git FOR ANY OBJECT's BYTES (Store._ask's
`contents`, the ONE place it asks: Store.read and Store.stream_tree are its only callers, and every read of an object
goes through one of them) it has, for that object, the size of EVERY object git rebuilds it through, the asked object
first, and THEIR SUM IS AT MOST THE CHAIN BOUND, `67108864` bytes (CHAIN_BOUND), else the run ends 2, NO ANSWER, with
ONE line naming the asked id, the count of objects in the chain, the sum and the bound; an object stored whole is a
chain of one. NEVER AN ADMISSION AND NEVER A REFUSAL CODE: the contribution may be valid, and the store's packing
stops the read (the same objects stored whole, or on smaller bases, are read). Every file a valid contribution holds
and every object of main the tool reads is far under it by the block's own bounds (a commit 1,048,576 bytes; ROW.json's
bound), so no valid contribution meets it. THE BOUND IS FIXED, A NUMBER OF THE BLOCK (its line: "THE CHAIN BOUND IS A
NUMBER OF THIS BLOCK: 67,108,864 bytes"), never measured, and is at most ONE QUARTER OF THE LIMIT THIS TEXT NAMES for
its own run, `prlimit --as=268435456` (RUN_LIMIT; 268435456 // 4 = 67108864, exactly at the line; held at import); if
that limit is ever lowered, the bound is lowered with it by a revision of the block, not by a change of this text. ONE PROCESS
: the chain is asked of THE SAME git process that then gives the bytes, the object batch itself (`cat-file
--batch-command`, whose every answer line is `%(objectname) %(objecttype) %(objectsize) %(deltabase)`): `info` of
the asked id and of each delta base in turn (a packed entry's header, a delta's own size header, a loose object's
header; no base inflated), then, in ONE question, its `contents` and the fence's `info`. EVERY OBJECT THE RUN
READS STANDS IN ONE COPY (V20 f): BEFORE THE FIRST QUESTION OF ANY KIND PUT TO git ABOUT AN ID (`info` as much as
`contents`: Store.header as much as Store.chain_held), and for every object of the chain git rebuilds it through, so
that no answer is made from the header of a copy git chose, it COUNTS THE COPIES of that object from the store's own
files, git asked nothing for it: the
loose path, and every pack index of objects/pack (versions 1 and 2), each read WHOLE once in a git process, its
ids held in order under its fan-out, and the id found by halving with its equal neighbours counted, so AN ID MET
TWICE IN ONE INDEX COUNTS TWICE (Store.one_copy). MORE THAN ONE COPY (twice in one index; in two packs; loose and
packed) IS NO ANSWER: exit 2, ONE line naming the object (and, where it is a base, the object git rebuilds through
it) and each copy, which pack and its entry, or loose; never a refusal code, a chain line, an admission, GREEN or an
answer for it. WHERE THE COUNT CANNOT BE MADE (an index of another version or form, ids out of order, a read that
fails, indexes over INDEX_BOUND bytes in all) THAT IS NO ANSWER TOO, its line naming the cause: never "one copy" by
default. WHY: every question this tool puts to git is by id, and where an id has two copies git chooses which it
reads, by an order no rule fixes (the pack it last found an object in; a copy it could not inflate set aside for
another; a delta naming its base by its place in the pack). A STORE FETCHED IN SEVERAL STEPS may hold an object in
two packs: such a store is NO ANSWER, its line naming the first doubled object the run meets; after `git repack -a
-d` (packed whole) it holds each object once and is read. A store made by one fetch into an empty folder, or packed
whole, holds each object once. NO ONE WRITES THE STORE WHILE THE TOOL RUNS, AND IT IS HELD: an id with NO counted copy
that git answers (other than the empty tree, which is answered by its hash) is NO ANSWER, its line naming the id (a
copy came that the count did not see); and the pack folder's listing (each name, its size and its time) is taken
when the indexes are read and held EQUAL before and after each read of bytes, for the whole run: a difference is NO
ANSWER, its line naming the change (Store._held). An index with no pack beside it counts as a copy, and an index
the tool cannot read makes the count fail: each is NO ANSWER, the safe side. THE CHAIN UNDER A HEADER: git takes
a delta's kind and size from its chain, so a header's answer rests on every object of that chain as a read of bytes
does; where the `info` of an id names a delta base, the chain is learnt by asking each link's `info` in turn
(Store.chain_held, its header form), each link COUNTED before its own question; the header's answer is KEPT FIRST
(Store.heads: the walk takes the asked id's size from it) and POPPED where the walk stops the run, each link's
header and base kept as the walk learns them (Store.heads, Store.bases), and no answer is made from any of it
before the whole chain is counted; a link in more than one copy is NO ANSWER, its line naming THAT link (the base)
and its copies, never the id asked. A HEADER's QUESTION HAS NO DEPTH TERM: the walk under a header HAS NO STOP ON ITS COUNT OF LINKS (and none that
reads the memo); it ends where a link is met twice (in two copies, or come back to) and where another term of the
block ends the run (a base the store does not give, an unreadable header, an uncounted copy, or a timeout). The
depth, the sum and the bound are terms of A READ OF BYTES alone, ONE test on every road, whether the chain's count
was walked there or kept with the memo; for a read of bytes the walk stops at the first link past CHAIN_DEPTH
deltas (CHAIN_DEPTH + 1 objects), with the same line on every road alike. THE COUNT IS KEPT WITH THE MEMO (Store.counted): under the
memo's own figure and drop order, with no figure of its own: the count's entry goes whenever the id's kept sum goes
(the drop at MEMO_FIGURE, a fresh git process, Git.forget between commits for every id the memo does not hold), and
an id is counted again BEFORE it is asked again; in `admit` and `authored` it is kept with the memo, NEVER LONGER
THAN ONE git PROCESS (both emptied at Store.start); a count whose id has no kept sum is held on the same terms; and
on the list form the id given is counted at each answer (at least once before each answer's first question). THE MEMO OF SUMS (V30): an object's
chain SUM, an integer with its chain's count, is kept by id (Store.sums; never bytes), and its delta base with its
size (Store.heads, Store.bases); since V20 (f) holds every object of a chain to one copy before its sum is made, A
KEPT SUM IS THE SUM OF THE ONLY COPY, and no order of reads can make it another's. After eviction at MEMO_FIGURE,
a kept sum of an upper link can outlive the dropped counts of lower links under it: those lower links are not asked
again while the upper sum stands, and any dropped link is counted again before it is asked again. With one copy of each object a
walk stops at the first id whose sum is kept, so N blobs stored as one chain cost N questions, and the walk is
linear. THE FENCE STAYS, A BACKSTOP THAT SHOULD NEVER FIRE: the `info` after each `contents` names the base of the
copy git has just read; where it is not the base the walk summed for that object, the run ends 2, NO ANSWER, its
line naming BOTH bases, and nothing of the object is used. Each object is asked its size and delta base ONCE IN A git
PROCESS (in `whose --walk` and `--list`, AT MOST TWICE while the memo holds it, term (3) below; its one `info`,
Store.header's or the walk's). THE MEMO IS OF ONE git PROCESS: the sums, the sizes and bases asked with them and the
indexes read (Store.sums, Store.heads, Store.bases, Store.indexes) start EMPTY with each batch the tool starts, at
every place it starts one again (Store.start). The `info` just before the bytes ('s) is dropped; WHAT HOLDS git
WHATEVER IT READS is the next term.
GIT UNDER THE TOOL's OWN LIMIT: every git process this tool
starts (the object batch and each other call) is started under an ADDRESS LIMIT OF THE TOOL's OWN, `134217728` bytes
(GIT_LIMIT, half of RUN_LIMIT; held at import), set by the tool on the child itself before git runs (git_child:
RLIMIT_AS, soft and hard), THE SAME WHETHER OR NOT THE CALLER LIMITS THE TOOL (a caller's hard limit under GIT_LIMIT
cannot be raised, and the child then keeps that lower figure; the limit this text names is twice GIT_LIMIT). ON
DARWIN ALONE (macOS; `sys.platform` "darwin", read once at import as DARWIN), whose kernel refuses an address limit
far above this one (measured on Darwin 24, arm64: RLIMIT_AS, which is RLIMIT_RSS there, and RLIMIT_DATA are each
refused with EINVAL at every figure tried from 2**27 bytes, GIT_LIMIT, up to 2**36, 64 GiB, which the interpreter
raises as ValueError),
the child holds that refusal and git runs without the limit, bounded by the rest of what bounds it (the pack window
and the pack limit, the delta base cache, the chain bound and the tool's own reads of git's answers); on every other
platform the limit is set as before, and a refusal of it still ends the run 2 (git cannot be run). Every
git call also bounds git's MAPPING OF PACKS on its own command line: `-c core.packedGitWindowSize=1048576` (the
window, PACK_WINDOW) and `-c core.packedGitLimit=16777216` (the total git may map, PACK_LIMIT), beside V20's, V24
(c)'s and the delta base cache's settings; so a large unrelated blob in a pack is mapped a window at a time, never
whole. A READ git CANNOT MAKE INSIDE ITS LIMIT ENDS THE RUN 2, NO ANSWER, never an admission and never a refusal
code, with ONE line naming the object the tool had asked and saying git's own read stopped (GIT_STOPPED): git ends
there either by its own message (an allocation it cannot make: `fatal: Out of memory`, exit 128) or by a signal (a
mapping it cannot make, or a signal sent from outside), and the line names what the tool knows (git's read stopped,
the object asked, what the tool itself checked of it) and lists those causes as ones it cannot tell apart, naming
none as the reason, so it is true of each and the same in both runs. Because the
limit is the tool's and not the caller's, the run with the limit this text names and the run without print the
same, whichever copy git chooses: git never holds more than GIT_LIMIT on the tool's behalf. THE TIME OF THE WALK
: THE ONE-CHAIN FIGURE is `10` seconds (CHAIN_TIME): a store whose added folder names `4092` small distinct
blobs (the largest count V11's walk takes beside the folder's own entries) stored as ONE delta chain, blob k a delta
on blob k-1, is answered in at most that, the same print as the same blobs stored loose. Measured on the host this
build ran on (git 2.43.0, a shared host): `2.1` s one chain against `1.6` s loose at `4092`; `1.9` s against `1.6` s
at `4000`; `0.7` s against `1.0` s at `1000` (the walk without the memo: `655.6` s at `4000`). Those seconds are
measured for chains up to `4092`; a header-only question has no stop on its count of links, so a synthetic chain
longer than `4092` is not bounded by CHAIN_TIME.
At a READ OF BYTES, a chain deeper than CHAIN_DEPTH (`4095` deltas, i.e. `4096` objects, the deepest git's own pack
writer makes; the 4097th object stops the walk at the first link past the depth, and the same count is judged on
kept sums by one test on every road alike, never at a header-only question), one that comes back to an id it passed,
or a base the store does not hold (including a packed delta whose base is absent from the store), ends 2 so too, named. WHAT git
KEEPS BETWEEN READS: every git call this tool makes passes `-c core.deltaBaseCacheLimit=16777216`
(DELTA_CACHE_BOUND, under the chain bound) on its own command line beside V20's and V24 (c)'s settings (Git.argv).
git's delta base cache, the bases it keeps after a read, then holds after any read at most the larger of that
setting and the one base it kept last (git keeps the newest base even over the setting). SO AFTER A READ WHOSE CHAIN
SUMMED PAST DELTA_CACHE_BOUND THE BATCH IS ENDED AND STARTED AGAIN (Store._fence: a fresh git, its cache empty,
under GIT_LIMIT as every git): at every read git then holds at most the setting from earlier reads, the packs it
maps (at most PACK_LIMIT) and, for the object it rebuilds, the chain's objects (their sum at most CHAIN_BOUND) AND
EACH DELTA's OWN BYTES, inflated, beside the object it makes from them, which no chain sum counts: a delta of literal
inserts holds about as many bytes as it makes, so git's holding for one chain can be about twice its sum. SO git's
HOLDING IS NOT BOUNDED BY THE CHAIN's SUM, and a store UNDER THE CHAIN BOUND can still end the run 2 at git's own
limit, NO ANSWER by the block's (3); since the limit is the tool's own, the print is the same with the limit this
text names and without, both ways round the edge. Measured on that host (git 2.43.0): a blob of 58 MiB of one byte
value stored as a delta of literal inserts on a base of one byte, with a READ.txt of 24 bytes a delta on it, is
ADMIT both ways; the same at 60 MiB (a chain sum of `62914585` bytes, under CHAIN_BOUND) ends 2 both ways, the
same line, no report. The rows' z7 at the bound (two separate chains, each summing to exactly the bound) ADMIT both ways
so; without the fresh batch git, holding the first chain's base, met its own limit at the second. The memo of sums
and the ids asked are emptied with the batch (Store.start) and outlive no git process. What bounds git is GIT_LIMIT above, not the setting (the
git also MAPS packs, which no chain sum counts), with the pack settings beside it. THE SETTING, NOT A SUM ACROSS THE RUN's READS, is what this text takes: the claim is the rows', not
the setting's, and the rows hold it (two separate chains, each summing to exactly the bound, ADMIT with no limit and
under the limit, the prints equal; two separate chains each over it, exit 2 with the same line both ways). V25 is
untouched: the object is still read through git and hashed to its id. WHAT IS CLAIMED, AND NO MORE: for every case
the rows hold, the limited and the unlimited run print the same; it is not claimed for every store that could be
made, and the run never ADMITS or REFUSES differently under the limit: where it cannot answer it says NO ANSWER with
a true line. MEASURED EDGES ARE SHOWINGS beside the bound and turn nothing; none is measured as a term.

THE BOUNDS, each a validation of a stranger's input; each is held on the blob's size, before the blob's bytes are
kept, so an oversized file is never held in memory (V28: the size is the store's header's, asked first):
  ROW.json      `196608` bytes (192 KiB): the statement's bound of `65536` bytes and the source's `16384`, each
                doubled for a quote or a backslash written escaped (a statement of `65536` quotes is `131072` bytes
                written), with room for the keys around them; the ledger's longest statement is near 52 KiB.
  RECORD.json   `16384` bytes (16 KiB): a short record of a read (the release, a count of clauses, two digests and the
                list of what it does not establish).
  CITES.json, READ.txt, SECOND.txt   `262144` bytes each (256 KiB): enough for the cites and the reads of the largest
                library reads the ledger holds, and small enough that one pull request is read in bounded memory.
                The cites file's bytes are its one bound: a count of cites beside it could never be reached under
                those bytes, so there is none.
  8 contributions (ids) in one pull request: each is read by a hand in the remake; more is a second pull request.
  The statement `65536` bytes and the source `16384` (one line each): the ledger's longest are near 52 KiB and 12 KiB.
  The scope's PACKAGE NAME for the PyPI registry: NO BOUND OF ITS OWN, as the block now says. Its registry
                publishes no length for a name (PEP 508's form has none), and ROW.json's own bound already bounds
                it; a name near that bound is admitted as any text inside its file's bound is. The npm and crates
                names keep their registries' own lengths.
  The clauses 1 to 64 (RECORD.json): a read of more than 64 clauses is more than one premise.
  A whole number nine digits: no clause, line or count of an honest read comes near it.
  A NAME `4096` bytes (NAME_BOUND, V11 and V15 by the block): ONE bound on an entry's name bytes, the same in every walk (`hold_tree`, the
                one function of V15), and the reason: no file system the tree is checked out on holds a path longer
                than `4096` bytes (a name of one component is far shorter), so a longer name is no file a checkout
                makes. A NAME IS JUDGED AGAINST THE BOUND WHILE ITS ENTRY STREAMS (V11), under the root and
                outside it, in every tree the tool reads (`Store.stream_tree`, the one tree reader): the bytes past
                the bound are not held, nor read further than to find where the entry ends (they are hashed, V25,
                and dropped); the entry keeps the first NAME_BOUND + 1 bytes of its name and its length, so the
                bound's test still holds it; the read of an entry is linear in its length (one pass, no search of
                what came before). A PRINTED TEXT IS BOUNDED: `shown` prints at most SHOWN_BOUND characters of a
                text and then says how many bytes it held, so a line names a long name cut. MEASURED ONCE,
                on an earlier text of this tool (not again on this one), over a set of such cases
                (seat host `symbolia-seat-host-001`, its load average near 20): the
                largest case (one valid contribution and one file whose name is 128 MiB of one letter) no
                longer streams a name: its root tree is over V28's bound and is refused unread,
                `bytes_form contributed/`, in about 1.3 s, the same under `ulimit -v 262144`. A name judged while it streams is
                reached inside the bound: a file directly under the root whose name is `400,000` bytes, `folder_name`,
                one line of 644 bytes, in about 1.1 s at 33 MiB peak resident memory of the run's processes (on this
                text, on seat host `symbolia-seat-host-004`: `31,432` KiB, the same under the limit).
                THE SECONDS ARE THE HOST's AND ITS LOAD's; the memory and the line are the tool's.
                Where one entry ends is decided by the object's bytes, never by how the pipe hands them
                over, so one object gives ONE ANSWER ON EVERY RUN AND IN BOTH MODES: in `admit` a name past the
                bound under the root is refused by the code its place gives it (directly under the root, and at each
                file beneath a folder so named, `folder_name` at the path; in a contribution `file_name`; in a folder
                the base holds `not_added`), outside the root `changed_outside`, and in a base's tree a setup error;
                in `authored` it is a tree off V15's form, `authored_outside` at the path (at each file beneath a
                folder so named, the path the walk names, WHETHER THE COMMIT ADDS THAT FOLDER OR THE PARENT HOLDS
                IT and the commit writes it anew: a kept long name is no exception). THE CHECK OF NAMES WRITTEN
                TWICE IS LINEAR in the tree's size (one grouping of a tree's names, never a scan of the tree for each
                name written twice), outside the root as inside it: V11's reason reaches every walk.  `4096` entries ADDED under the root (V16): the count is of the entries of the head's trees under the root that are
                not equal (name, mode, object id) to the base's entry of that name at that place, a tree named twice
                counted twice. Past it the report holds ONE line under the root, `REFUSED bytes_form contributed/`,
                that gives the count and says "added", and no other line under the root (lines outside it stand).
                The reason: a root that can be admitted adds at most eight folders of at most five files, so `4096`
                is far above any honest change; trees that name one another many times make a small upload ask for
                a walk and a report without end. The count is exact and its walk bounded: each pair of trees (the
                base's at that place, the head's) is read and counted once and its count kept; where more than
                `4096` such pairs would be read, or a head tree is larger than `4096` entries of the longest form
                could hold beyond its base twin, the count is past the bound before they are read. `bytes_form`, as
                a bound of the files' bounds. THE HEAD's ROOT TREE (L3) is read ENTRY BY ENTRY against the base's
                root (name, mode as written, object id), the entries it adds counted as the read goes; the parse
                stops at the first added entry past `4096`, and the rest of the object is read only to be hashed
                (V25: never parsed or kept), with the bound's one line ("more than `4096` entries added", L1). V15 is then asked of what was read; where
                both would apply, THE BOUND's REFUSAL IS THE ONE SAID (the read stopped, and what was read is not
                judged further). Only where the read does not stop is each entry's object asked and the tree held
                whole. The line gives the count where the count is whole, and says it is more than the bound where
                the bounded walk stops before the count is whole. The base's root tree is read whole: it is main's
                own object, not a contributor's, and reading it is linear in main's size.

`authored` (the guard on every push to main, a check after the fact): it reads each commit as the RAW COMMIT OBJECT
(the store's own object read, its header as written), never a field git formats from it: a commit's own `encoding`
header changes what a formatted read gives back and can empty a name, so a commit with any `encoding` header is judged
on its raw bytes like any other. The range BASE..HEAD is the commits reachable from HEAD by the raw objects' own
`parent` lines and not from BASE, walked by this tool, oldest first. For each commit whose `author` or `committer`
line, byte for byte (every such line the header writes), is the merging identity (TEXT equal to the line's name,
the bytes before its first `<` without spaces, tabs, carriage returns or line feeds at their ends, as git's own
name field is trimmed (git's own reading of a space); to its
email, the bytes from there to the first `>`: the name OR the address, the loud side, each held whole; THE IDENTITY
IS ONE TEXT: a TEXT holding `<` or `>` is refused at setup, exit 2, one line, before the store is read, and nothing
is parsed out of it; a line
with no address is the identity's where its text begins with the identity followed by a space (L2), never where a
name merely begins with the identity's letters; the tool has no default identity, and without --identity it is
exit 2; a view may fix one identity for its rows), the commit's top tree is held to its parent's ENTRY BY ENTRY AS
WRITTEN, as `admit` holds it (V10): any top-level entry but the one named exactly `contributed` that differs from the
parent's (added, deleted, changed, re-moded, named twice, out of git's order) is outside the root, whatever its name
holds (a name with a slash among them), and is refused `authored_outside` at `<commit> <path>`, the path walked down
to the file where both sides stand as one folder; under `contributed`, each path the commit changes or deletes is
refused the same way, and every tree object the commit writes there that is not its parent's at that place, ADDED
ONES INCLUDED, is held whole by `hold_tree` (V15, the same function as `admit`'s, the empty tree among its faults):
off it, `authored_outside` at the tree (its order) or at the entry; a tree object there whose bytes do not parse
(the root's own among them) is `authored_outside` at its path. EVERY TREE IT OPENS ON EITHER SIDE (V15), the
commit's and each parent's, at the top, at the root's own level and below, is held by the same function: a parent's
tree there whose bytes do not parse is NEVER READ AS AN EMPTY ONE (so nothing the commit writes is taken for an
addition over it): `authored_outside` at its path; a parent's tree the commit re-writes that is off git's order or
names one name twice is `authored_outside` at that tree; a top tree, the commit's or a parent's, whose bytes are no
tree is `authored_outside` at `<commit> /`. ORDER AND UNIQUENESS ARE JUDGED OVER EVERY ENTRY (V15 a), whatever fault an
entry has of its own (a name past the bound among them), so a kept long-named folder written out of git's order is
RED. So an addition's CONTENT is left to the decider and its FORM no longer is. No path is made by joining names
and then tested by how it begins: names are joined only to be printed. The walk of one difference is bounded at `4096`
differing entries, and an added tree larger than that bound could hold is past it before it is read; past it the line
names the top-level entry. V33: A COMMIT OF THE IDENTITY HAS EXACTLY ONE PARENT. One
with no parent, or with two or more, is RED, `identity_parents` at the commit, one line, whatever its tree holds
("changed" has a meaning only against one parent; the built commit's one parent is main's tip, G-a; a merge by
that identity is how a change made by another hand would ride in under its name). One whose message begins
`contributed: undone ` claims to be an undo and is V34's: it fails V34 (a), `undo_form` (the block does not order
V33 and V34 (a) for such a commit; this tool names the undo's clause, the more particular rule, one line either
way).
THE DOOR AND THE UNDO, TWO QUESTIONS WITH TWO ANSWERS (G-c and V34): a commit is JUDGED where its author OR its
committer line is the identity's (the wide side, above); it is AN UNDO only where its author AND its committer lines
are BOTH the identity's, byte for byte by V9 (none of them V32's other form), AND (a) to (e) all hold (the narrow
side: the leave to remove inside the root is the merging job's own, and that job writes both lines). ONE PREDICATE
answers "is an undo" (`undo_fault`, both lines first and then (a) to (e), its answer none where the commit is an
undo; `both_hands` its first clause): asked at the commit's own judgement (`judge_commit`, both doors and the claim
of a commit of other than one parent) and wherever (c) and (d) ask it of another commit (`undo_frame`, driven by
`drive_undo`). So a judged commit with ONE line the identity's that deletes or changes inside the root, or claims an
undo, is RED `undo_form`, its line saying that its author and its committer are not both the identity, before (a)
to (e) are asked, however exact its removal; it never counts as an undo under (c) and never bars one under (d).
V34 and V35, THE UNDO, TWO DOORS INTO ONE TEST: a one-parent commit of the identity that removes, changes or
re-modes a path inside the root, AND one whose message begins `contributed: undone ` WHATEVER it adds, removes or
leaves (the claim is the twenty bytes), is GREEN only as an UNDO: (a) one parent; (b) its message byte for byte `contributed: undone <id>` and one line feed, the id THE FULL ID
of a commit in the store's own object format, in lower-case hex (40 characters in a store of sha1, 64 in a store of
sha256; a shorter or longer text is not the form, and a prefix names nothing); (c) the named commit an ancestor on its first-parent line
(read from raw commit objects, V24 b), of the identity by V9 (its author and committer lines), of one parent, and not
itself an undo (V35: an undo is never undone); (d) no commit between them on that line an undo naming the same
commit. "AN UNDO" IN (c) AND (d) IS A COMMIT FOR WHICH ALL FIVE OF (a) TO (e) HOLD, never a commit whose message
alone has the form (`undo_frame`): the tool reads (a) to (e) of the named commit, and of each commit between that
carries the form and names the same commit, each over its own one walk under the bounds every walk has (V28, V29);
a commit of the identity that carries the message and only adds is no undo, so its exact undo is GREEN; a commit
between, of any hand, that carries the message and removes nothing does not bar; one the tool cannot read whole is
exit 2, never a pass. BY ITERATION: those judgements are asked of one another on a list the tool keeps (never
by a call that recurses, never on the interpreter's stack), each commit judged once and learnt by its id, so NO
COUNT OF READABLE COMMITS ENDS A RUN: however many claims stand between, below the base or in the range, the answer
is the rule's; (e) its change against its parent the removal of EXACTLY the files the named commit added against its own
parent, each the blob added there, mode `100644`, and nothing else added, changed or removed, inside the root or
outside it. Failing any, ONE line, `undo_form`, naming THE COMMIT AND THE FIRST PATH INSIDE THE ROOT it deletes,
changes or re-modes against its first parent (printed bounded, as every place; the root itself, `contributed/`, where
it has no parent); for a commit that only claims (it removes nothing inside), the first path inside the root the walk
has a line for, and the root's own name, `contributed`, where the walk has none; then the first clause it fails.
The undo test silences nothing, and it compares WHOLE-NAME TUPLES, never joined paths (a name may hold a slash).
V35, WHOSE ITS TWO SENTENCES ARE: `authored` holds V35's FIRST SENTENCE alone, an undo is never undone: a commit that
CLAIMS an undo of an undo is RED (`undo_form` at (c)). Its second sentence, that what an undo removed comes back
only as a new contribution through `admit`, is held by G-a and G-b (the merging job builds and pushes only what the
decider admitted), not by this tool: a commit of the identity that re-adds what an undo removed WITHOUT the claim (a
revert by hand, its message beginning otherwise) is to `authored` an addition inside the root like any landing,
GREEN by G-c. Whether a revert by the identity without the claim passed the decider is not visible to a check after
the fact. THE UNDO IS JUDGED BY THE ONE WALK (V15's, trees and files both):
it is GREEN only where the walk's own lines for that commit are exactly the deletions (e) lists and nothing else.
The undo test judges the walk's removal lines inside the root (its one `undo_form` line, or an exact undo) and
SILENCES NO OTHER LINE: every other line the walk gives at that commit (a tree off git's form, an empty tree, a
re-moded folder, an entry out of order, an entry added, changed or removed outside the root) is RED with its own
code at its place, exactly as on a commit that is no undo, and V27b's backstop stands after it. So an undo exact in
its files that also adds an empty tree at the top is the one line `authored_outside <commit> zz`, as the same
change without the removal is. A named commit the store does not hold (a shallow fetch) is a setup refusal, exit 2,
never a pass.
What an undo removed comes back only as a new contribution through `admit`.
V32: THE IDENTITY IN ANOTHER FORM IS NOBODY's. A commit whose author or committer name or address equals the
identity's with ASCII letter case folded and is not byte-equal to it is RED, `identity_form` at the commit, one line,
whatever it changes; it is never matched as the identity and not judged as another author's. NOT ESTABLISHED BY
THIS TOOL: who pushed a commit. A raw commit's name is its writer's own say; what holds the pusher is the forge's
record of the push, which the merging workflow reads. This line catches the job's own fault and a careless copy,
not a holder of the key. A commit of any other identity is not this rule's to
judge (its `author` and `committer` lines decide that, every such line of its header), but it IS WALKED, by its
parents AS GIT READS THEM (V26, THE HEADERS, below): so `authored` is never GREEN over a range smaller than git's,
and a commit whose header git reads otherwise or not at all STOPS THE RUN (exit 2, naming it and the line), whoever
wrote it and wherever the walk meets it (in the range or below the base); it does not go round it.
Exit 0 where none is refused; 1 where one is (the main is red); 2 for a setup error. Its report: {schema, range,
identity, commits (the range's commits, oldest first, each {commit, judged}), refused [{code, at, why, commit, path}],
red (a boolean), base_ref, head_ref (each as in `admit`'s report), object_format (the store's)}: nine keys, as
`admit`'s report has nine. Its lines name the commit and the path, never a text of a contributor's.

`remake` is reserved: its form is revision 2 of this tool's block, not yet written; it exits 2 and builds nothing.

WHAT IT ASKS OF THE STORE, AND HOW (no form git formats, lists or decodes is read for any of these):
  is the store one real      FIRST, before any git call and any object: lstat of --repo, of `--repo/.git`, of
  folder (V20 e)             `commondir`, `objects`, `objects/pack`, `objects/info`, of every entry at the store's
                             top (HEAD, config, config.worktree, packed-refs among them), and of every entry beneath
                             objects, refs, logs, info, worktrees and reftable (a walk that follows no link); then
                             git's own naming of the folder
  is the store whole (V20)   BEFORE ANY OBJECT: `rev-parse --absolute-git-dir --git-common-dir` (two folder names, no
                             object read); in each folder the files `objects/info/alternates`,
                             `objects/info/http-alternates`, `info/grafts` and `shallow` (their standing alone), the
                             names in `objects/pack` (a `.promisor` pack), and `config` and `config.worktree` by
                             `git config --file FILE --no-includes --list --null` (extensions.partialclone,
                             remote.<name>.promisor, remote.<name>.partialclonefilter, include.path,
                             includeIf.<condition>.path); the caller's object-folder variables are not read:
                             they are unset for every git call
  the object format (V25)    the store's config, read once by `git config --file config --no-includes --list --null`
                             (extensions.objectformat), with the question above; no object read
  a revision's resolution    V24 (a), its text held first (a full id or `refs/...`); a full id used
                             as it is, NO git call; a ref's full name by ONE `show-ref --verify -- NAME` to an id, no peeling
                             asked of git; the object then read raw and hashed, a tag followed by its own `object`
                             line to a commit (V24 b)
  a commit's tree, parents,  the raw commit object (`cat-file --batch-command`, `contents`, hashed: V25): its
  author and committer       `tree`, `parent`, `author` and `committer` header lines as written
  a range's commits          V24 (b): the raw commits' own `parent` lines, each commit hashed, walked by this tool; no
                             commit-graph, rev-list, merge-base, log or name-rev
  a tree's entries           the raw tree object (`contents`, hashed), parsed entry by entry; the head's root tree
                             parsed as its bytes come, its entries kept up to the bound (L3), all of it hashed
  a blob's bytes             the raw blob object (`contents`, hashed)
  an object's type and size  V25: the WHOLE object read (`contents`, its bytes hashed piece by piece and dropped) and
                             its id held to the one asked; under the root in `admit` a blob of the kind its mode
                             names is asked its header alone until a file of the five opens it (then read whole
                             and hashed)
  each answer's end          THE FENCE: an `info` question of the same id after every `contents`, its line read and
                             held to the id, type and size the answer began with
  an object git cannot read  its own loose file (objects/<2 hex>/<rest>, opened without following a link), inflated
  (an unknown type, a size   and hashed by this tool (zlib, the standard library); its header's size held to its
  its header misstates)      bytes, the inflating stopped at the first piece past that size or the caller's bound
git is run as the tree's other gate tools run it: `git --no-replace-objects -c core.commitGraph=false -c
core.multiPackIndex=false -C DIR` (V24 c), in an environment of its own
(no variable of the caller's reaches it but PATH; the object-folder and alternate variables among others unset by
name, V20 e): GIT_NO_REPLACE_OBJECTS (replace objects off), GIT_NO_LAZY_FETCH
(lazy fetching off where the host's git knows it; where it does not, the refusal of a partial clone above is the
hold), GIT_TERMINAL_PROMPT off and GIT_ASKPASS and SSH_ASKPASS empty (no prompt, no program to ask with),
GIT_PROTOCOL_FROM_USER off, the system and the user configuration shut out (GIT_CONFIG_NOSYSTEM, GIT_CONFIG_GLOBAL
the null device, GIT_ATTR_NOSYSTEM), an empty home of its own (HOME and XDG_CONFIG_HOME), the ceiling folder above
the repository, and a fixed locale; one `cat-file --batch-command` answers every object read; a git that cannot
start, that fails, that ends or that does not answer in time is a setup error. Replace refs and grafts are never
followed: a raw object is what the store holds, held by its hash.

V27, A TEXT CUT AT A BOUND IS NEVER COMPARED, KEYED OR COUNTED AS IF IT WERE WHOLE. Every entry's name and mode is
hashed WHOLE as it streams (Store.stream_tree); a name past NAME_BOUND or a mode past MODE_KEPT is held as its
WHOLE-KEYED TEXT (whole_keyed: the kept bytes, its whole length and the whole text's sha256), so two entries are equal
only where their kind, the whole name's digest, the whole mode's digest and their object id are equal, and no two
different long names are ever one name written twice. A mode longer than any git writes STOPS an `admit` run (exit
2, naming the tree and the entry); in `authored` it is equal to no other mode, so a commit of the identity that
writes, changes or removes it is RED at that entry. The kept bytes of a cut text are used for printing alone
(`shown`, which prints at most SHOWN_BOUND characters and the held text's length and digest). V27b, THE BACKSTOP: a
commit of the identity whose top tree id differs from its parent's and for which the walk names no path is RED,
`authored_outside` naming the commit and `/`.

V29 AND V30, THE WALK UNDER THE ROOT IS BOUNDED IN MEMORY AND IN TIME. V11's count of what is added is SUMMED WHILE
EACH TREE STREAMS (the root's own tree, then each distinct tree beneath it, one store read each), and the read stops
at the first entry past `4096`: nothing of a tree is kept past that entry. THE SUM OF THE BYTES of the head's trees
read under the root in one run (each beyond its base twin, the root's own among them) is bounded by the figure V28
(a) gives ONE tree of the root (`421888` bytes, no new number), each tree's size asked of the store before it is
read: an admitted change adds at most `4096` entries in all its trees together, so trees that sum to more are the
root's one line, `bytes_form contributed/`, exit 1, before the next is read whole. `authored` bounds its walk under
the root by the same two figures (past them, V29's one line, `bytes_form` at `<commit> contributed/`), and reads
nothing below a top-level entry outside the root (V28 b, c). So the answer is the same under any memory limit that
leaves room for main's own objects and the interpreter's need (above). V30, THE MEMO HOLDS WHAT WAS LEARNT, NEVER
BYTES: ONE memo by id of what was learnt of an object at its one read: its kind and its size, that its bytes hashed
to its id (Store.told), that it was held (its header and its kind check: Git.headers keeps a commit's or a tag's
parsed header and, of a message, only whether it claims an undo and the commit an undo names, judged of the whole
message at that read, Learnt; Git.shaped), a tree's parsed entries (Store.parsed and Git.trees, counted under V29), and a file's judgement
under the form asked of it (admit_root's `learnt`, by name and id, dropped after the last folder that names it). AN
OBJECT's BYTES ARE HELD ONLY FROM ITS READ TO THE END OF THE ONE USE THAT ASKED THEM, and dropped then. No id is
read from the store twice in a run: where a later use needs an object's content, the first read learns what that
use asks (a blob standing under two of the five names is judged under both at its one read; the base's ledger is
planned before its folder is read, so Git.know asks its header alone and the ledger's one read is its use).
EVERY ROAD BY WHICH AN ID COULD BE READ TWICE IN `admit` IS CLOSED: Git.know's hash-only read of a blob under the head's
root and of an object whose header's kind is not its mode's is PUT OFF (a blob main holds at the top, or under
the base's own contributed/, is asked its header alone and never read, as no rule needs its bytes) until every use of bytes is past (Git.settle, at admit's end), where an id a use has read is not read again; the
base's ledger is found by its entry and read once by its first use (Ledger), and where a file of the five has the
ledger's id that one read is both (admit_root); a blob under two names, or named by many folders, is read once
(admit_root's plan); a commit or a tag is read once with its header learnt (Git.header_object), in `authored` too
where a tree's entry names one; a tree is read once with its entries learnt (Store.stream_tree). The memo's count
of reads of an id already read (Store.rereads) is 0 on every row and every case. A memo
of a computation over two objects (added_count's) is keyed by the pair and takes each object through the one memo.
So the run holds at any moment one object's bytes, each under its own bound, and what it has learnt, and no more;
and git, to hand that object over, holds at most the objects of its delta chain, WHOSE SIZES SUM TO AT MOST THE
CHAIN BOUND (the chain is summed in the same process before the bytes, and over the bound git is not asked for
them at all), and its delta base cache, bounded at the same figure;
no sum is added for blobs and no refusal is made for size where the rule admits. MEASURED ONCE on an earlier text of
this tool (the time figures not again on this one; seat host `symbolia-seat-host-001`): a case of 120 added folders, each a distinct
tree of `14,547` entries inside the one-tree bound, `bytes_form contributed/` exit 1 in under 1 s at 32 MiB, byte for
byte the same under `ulimit -v 262144` (its `authored` twin likewise, under 2 s); its case of one 256 KiB blob under
`14,547` names, one tree or three, under 1 s; one added folder naming one 256 KiB blob under 4,000 names (each entry
known, inside V11's count), 1.6 s, where a read of the blob at every name took 15.9 s. THE MEMO BY ID ANSWERS EVERY
READ, KEPT OR NOT: a blob is read and hashed once whatever the read (its bytes, or only its kind and size), and
what a file of the five taught (its form's fault, or its parsed value) is held by (name, id) until the last folder
that names it. MEASURED ONCE on an earlier text of this tool (not again on this one; seat host
`symbolia-seat-host-001`, other jobs sharing it): a
case of 680 folders naming ONE tree of five files near their bounds, refused exit 1 in 1.3 s at 34 MiB (13
ids asked their contents, each once, the base's ledger among them), where the same tree under one folder's name
takes 0.2 s and an earlier text took 54 s.

THE EXIT IS THE ANSWER. Exit 0 admits (or, in `authored`, is GREEN); exit 1 refuses (RED); exit 2 is a setup error.
A line printed on standard output beside an exit 2 (an `ADMIT` line among them, where the run ended 2 after it was
printed) is NOT AN ADMISSION: the merging workflow reads the exit and never the line. A line for a tree refused
unread never states a count of its entries: the tool took none. AN EXIT OTHER THAN 0 WITH NO REPORT AT `--out` IS NO
ANSWER (neither a refusal nor RED): it says only that this run did not decide. NO ANSWER HAS A WINDOW, NOT AN EDGE
(; THE FIGURES OF THIS PARAGRAPH ARE ONE HOST's MEASURE, and another host's interpreter needs a little more or
less): its own modules and text are loaded inside its guard (an error there is one setup line, exit 2, never a
traceback and never exit 1), but the interpreter's own start and its reading of this text stand before any line of
the tool runs, and an exit 1 the interpreter makes there is no refusal of this tool's. MEASURED ON ONE
HOST, the seat host `symbolia-seat-host-004`, under `ulimit -v` from `12000` to `43000` KiB by steps of
`1000` (an admitted and a refused contribution at each): up to `28000` KiB, and at `30000`, the interpreter's own
exit 1 with nothing written; at `29000` and from `31000` to `33000` the guard's exit 2, one setup line; the true
answer at `34000` and `35000`; exit 2 AGAIN from `36000` to `38000` (the interpreter's MemoryError held by the
guard); the true answer at every step from `39000` up. So the window is the whole span below about `39000` KiB on
that host, with answers inside it and NO ANSWER on both sides of them: a run can end 2 at a limit above one where
it answered. A second host saw the same shape (exit 1 to `28000`, exit 2 from `29000` to `33000`,
answers at `34000` and `35000`, exit 2 from `36000` to `38000`, answers from `39000`); its edges move with the host.
Inside the window, wherever a run falls, it is NO ANSWER or the true answer, never another: THE EXIT IS NOT 0,
WHATEVER IT IS (1, 2, or the interpreter's own abort: 134 was seen under a limit of `16000` KiB), nothing is
written at --out and no ADMIT line is printed. THE STANDARD STREAMS: the three
descriptors the tool holds (0, 1 and 2) are set BLOCKING at the start, and no other descriptor is changed; a slow
reader that keeps taking is waited on to the end, however long the text takes it; a reader that takes NOTHING for
`OUTPUT_SECONDS` (30 s, counted again from every byte the stream takes) ends the run by its own time bound: one
setup line, exit 2, no report, never a hang. `--out`'s folder is judged
writable with the other paths BEFORE the store is read, so no line (no `ADMIT` line) stands beside that exit 2.

THE OUTPUT CLASS (`Out`): THE TOOL NEVER REPLACES ANYTHING AT `--out`, in all three sub-commands. FIRST, before any
git call and before the store (or the fixture) is read, every argument and path is held: the revisions' texts (V24
a), the identity and the range's form, and `--out`: not `--repo` itself and not inside it (a file of the store, its
HEAD or its packed-refs, or of its work folder, is an input this run reads), its folder a folder, and NOTHING
STANDING AT IT, OF ANY KIND: a file, a link, a folder, an earlier report of this tool among them, is one setup
line, exit 2, and nothing is touched. No function of the tool recognises an earlier report: JOB ONE HANDS `--out` A
PATH IN A FOLDER IT MADE IN THAT RUN. The report is written only at the run's end, into a NEW PART FILE beside
`--out` (made new, never opened over another file), put into place by a link that replaces nothing; the part's own
name is then removed. So EVERY EXIT 2, on either side of the store's first read, leaves nothing at `--out` and
touches nothing there; exit 0 and exit 1 leave this run's report. The exits after the store is first read (an
asked object that is absent, V20 d; one whose bytes do not hash to its id, V25; every V26 stop; a tree that does
not parse; a mode longer than git writes in `admit`; a base tree off V15; a base ledger it cannot read; a git that
fails) differ from those before it only in what they have read. THE TOOL REMOVES NOTHING, EVER, but its own part
file. NO ERROR OF THE INTERPRETER's OWN REACHES THE READER: every operating-system error the run meets (a folder
the run may not write, a file it may not read) and any other error of the interpreter's own is ONE setup line and
exit 2 (`guarded`), never a traceback, never exit 1. THE LINES ARE WRITTEN AND FLUSHED BEFORE THE REPORT IS PLACED
(THE OUTPUT), by the operating system's own writes: a standard output that cannot be written (a full disk, a pipe whose
reader has closed) is a setup line on standard error, exit 2, and no report is placed; a standard error that cannot
be written makes that exit 2 silent. Exit 120 (the interpreter's own, a flush failing at its end) is never this
tool's. So: exit 0 and 1 lie on the side of a report placed after every line was printed; every exit 2 on the side
of nothing at `--out`. An argument off its form, and a revision given as a separate word beginning with a hyphen
(`--head -pr`), is the tool's own one setup line, never the parser's usage text (V24 a). A TMPDIR that names no
folder is a setup line, exit 2: the tool's empty home is made in the folder TMPDIR names or not at all.
DESCRIPTORS 0, 1 AND 2 ARE HELD OPEN ON THE NULL DEVICE BEFORE ANY PIPE IS MADE (`hold_descriptors`, the first
thing `guarded` does): a standard stream closed at the start is opened on the null device at its own number, so no
pipe to git can take a standard stream's number and no line is ever written into git's pipe. A STANDARD OUTPUT
CLOSED AT THE START is found then and refused: a setup line on standard error, exit 2, nothing judged and nothing
at `--out` (a silent exit 2 where standard error is closed too). A closed standard input or standard error alone is
held on the null device and the run goes on. `-h` with a command line (anything beyond the mode) and any flag given
twice are each the tool's one setup line, exit 2, nothing judged; `-h` alone, or after the mode alone, prints the
help and ENDS 2 (THE OUTPUT). THERE IS NO ROAD TO EXIT 0 THAT LEAVES NO REPORT AT --out: every exit 0 has written its
report whole first; a usage word, a help word and an interruption (SIGINT, SIGTERM, SIGHUP or SIGQUIT before
the part file is made, named as one in its one setup line) are each exit 2, what the run made removed and nothing
placed. HOW A STOP IS TAKEN: the guard's handler of the four only RECORDS the stop and raises nothing (the
interpreter may run a handler inside a callback of its own, where a raised exception would be printed by it and
dropped); a wakeup pipe, written by the interpreter's C-level handler at the moment of the signal, wakes every wait
on a pipe; the stop is acted on by the tool's own code (`stop_check`, at each question to the store, each wait, each
git call's end and before the lines are printed), and ONCE MORE in Out.write AFTER the four are blocked and BEFORE
the part file is made, where the wakeup pipe is read, so a stop taken at any moment before the block ends the run 2
with nothing placed, and a run in which the guard took a stop never exits 0. No line of the interpreter's own then
reaches the second stream. The temporary home is made inside the guard that removes it, and no stop raises
between its making and that guard.
AFTER THE REPORT IS PLACED: the four are blocked from the making of the part file to the process's end;
once the report is placed THE EXIT IS THE VERDICT's OWN (0 where it admits, 1 where it refuses) and nothing after
changes it; a fault after the placing (closing git, removing the temporary home) is one line on the second stream
naming what was left behind, the exit unchanged; the run's own time bound is void after the placing; the run
leaves by the operating system's own exit, so no line of the interpreter's own follows the answer. WHAT NO LINE OF
THE TOOL CAN HOLD: a signal before the tool's first line ends the run by the signal with nothing at --out, which
is NO ANSWER; a kill that cannot be blocked may fall after the placing and leave this run's report beside an exit
that is not 0. `--out`'s NAME is judged with its folder before the store is read (THE OUTPUT): a name
that, with the part file's marks, is longer than its folder can hold is a setup line, exit 2, and no line is
printed. The base's ledger is read with the no-repeats hook, as the tree gate reads it: a key written twice in it
is main's own object off its form, exit 2 naming premises/PREMISES.json (V16's manner).
A NAMED OBJECT's KIND (V25 with V26 g), in the one sentence of V25: it holds to its id every object whose bytes it uses; of a tree it never opens it takes the store's word for
the kind and no more, and whether such an object's bytes are its id's is the store's maker's to answer.
So the commit or the tag a `parent` line or a tag's `object` line names is read (its size asked first, at most
COMMIT_BOUND) and hashed to its id, and its kind is the one its hash holds; a forged one is exit 2 naming the id. The
tree a commit's `tree` line names is asked its kind of the store's header and nothing more (`Git.kind_held`): where
the run opens it (a commit of the identity needs it, or admit's head and base), it is read whole and hashed at that
one opening, its size asked first by the bound of its place, before any entry of it is used; a header that says it
is no tree is refused as at any commit. L4, WHICH COMES FIRST: THE SIZE IS JUDGED BEFORE THE BYTES. An
object over its bound is never read: its kind is then the store's header's, and the walk that would open it refuses
it unread by V28. So a forged index handing admit a LARGER top tree under the head's tree id is `changed_outside /`,
exit 1, unread, where the same forgery at the same size is read, hashed and exit 2 by V25: two refusals, neither an
admission. THE MEMO HOLDS THE HOLDING (V30): what was learnt of an object is held once by its id (never its
bytes, above) AND that it was held (its header and its kind check): in one header each object is asked its kind
once, and a commit named by N `parent` lines is held once in the run, so a header's time is linear in its lines.
THE ROOT's OWN ENTRY (V17): the top tree's entry `contributed` naming the empty tree is a line of its own,
RED at `contributed` (`entry_kind contributed` in admit, `authored_outside <commit> contributed` in authored), on an
undo as on any commit; an exact undo of the root's last landing removes the root's entry, as git writes it.
`whose` (merging jobs use this command to test whether an identity line belongs to the supplied identity.
Its terms are D1 to D5):
`whose --repo DIR --commit FULL-ID --identity TEXT`. The store and the identity are taken as
`authored` takes them (V20's holding of the store before any object is read; the identity bare, one line of printable
ASCII, no `<` or `>`). The commit is named by its FULL ID alone (40 or 64 hex digits of either letter case, of the
store's format's length, lowered); a ref's name is refused at setup, and the id of a tag is refused, not peeled (a
choice the block leaves open, taken on the strict side). It reads THAT COMMIT OBJECT RAW and nothing else (V9: hashed
to its id, V25; bounded by COMMIT_BOUND, V28), its header held to git's written shape by the same parse_commit
`authored` uses (V26 a, b, d, f), and PRINTS (D2), for EVERY `author` line and EVERY `committer` line the commit
holds, in the commit's order, one line, then THE COUNT OF THE COMMIT's `parent` LINES (how a job learns that a commit
is a merge without parsing a header):
    author the identity's
    committer another's
    parents 1
the header word, one space, then ONE of three words given by `whose_line`, THE ONE PREDICATE that `authored` uses for
the same lines: `nobody's` where V32's case-folded form holds of the line (said first); `the identity's` where TEXT
equals the line's name trimmed as V18 trims it, or its address, each whole, or the line begins with TEXT and a space
(V13's loud side, V23); `another's` else. Exit 0 with those lines. EVERY LINE IS ANSWERED IN ONE PLACE: `whose_one`
makes every line of every form (`--commit`, each block of `--walk`, each block of `--list`) and is the one caller of
`whose_line` in `whose`. REFUSED BY RULE (D2, W2's fourth answer): a commit whose bytes were read and hashed and which
V26 (a), (b), (d) or (f) stops (a header not of git's written shape: a tab or another control byte in a header line,
V26 (f); an `author` line where the `committer` line stands, a second `author` line anywhere, an identity line
missing, V26 (d); a second `tree` line, a `parent` line out of its place, an id off its form, V26 (b)), or whose size
the store gives over COMMIT_BOUND, IS ANSWERED, exit 0, by ONE line in place of the lines, `refused by rule (MARK)`,
the rule's mark (`V26 (b)`, `V26 (d)`, `V26 (f)` or `COMMIT_BOUND`), AND NO PARENT COUNT (its header is not trusted
for one). WHERE THE RULE IS THE SIZE BOUND THE ANSWER RESTS ON THE STORE's HEADER, UNHASHED, and the line says so:
`refused by rule (COMMIT_BOUND): it rests on the store's header, unhashed: a commit of N bytes, over the bound of
1048576; the object is not read` (one `info` asked of it, no `contents`). `authored` ends 2 on the same commit: it must judge it and cannot. NO ANSWER, exit 2, one setup line and
nothing on standard output: an id the store does not give (V20 d), bytes that do not hash (V25), a delta chain whose
sum is over CHAIN_BOUND, a read git cannot make inside the address limit the tool sets on its own git (GIT_LIMIT),
an object that is not a commit (the id of a tag, a tree or a blob: one line, `not a commit`, the object read and
hashed first, V25, and nothing peeled), or an argument off its form. More than one space after the `author` or
`committer` keyword is NOT a stop: the name is trimmed of spaces at both its ends (V18) and matched whole, in
`whose`, `authored` and `admit` alike. It writes nothing but its print: no `--out`, no file. It does not hold the
objects the header names (V26 g: the tree's kind, each parent's shape), which `authored` holds when it walks a range:
the block says it reads nothing but that commit object.
WHAT `whose` CHECKS: `whose` holds V26 (a), (b), (d) and (f) of
each commit it reads, which are of that commit's own bytes, and says nothing of the objects its header names (V26 g:
the tree's kind, each parent's own shape), so a commit whose header names an absent or misshapen parent is exit 2 in
`authored` and is answered by `whose`, and in the walk below the first-parent read that finds the next commit is
that commit's own (a), (b), (d) and (f) when it is reached, a property of the walk and not a term of it.
THE WALK, `whose --walk FULL-ID` (D3; the admit block's term (2) of 22:41:57Z, the stop on both lines, is STRUCK by
D4): the same sub-command answers for many commits in one process, given in place of `--commit` the full id of the
line's top commit (of the same form: 40 or 64 hex digits, either letter case, lowered; a ref's name refused at
setup). (1) Each commit is answered by the SAME code path as `--commit` (`whose_one`). (2) It answers in walk order
and STOPS AFTER THE FIRST COMMIT THAT CARRIES THE IDENTITY ON ANY LINE (any `author` or `committer` line, a further
`committer` line among them, the identity's by the one predicate) OR IS REFUSED BY RULE, and reads nothing below
that commit. So a commit that cannot be read BELOW that stop is never met, and one ABOVE it (absent, not hashing to
its id, no commit, over the chain bound) ends the run at that commit, exit 2, NO ANSWER, as `--commit` would at it.
(3) It holds no number of commits: each commit's block is printed and flushed when it is answered, and what the
run learnt of that commit (its memo entries, Git.forget) is dropped before the next is read, so the run's memory is
one commit's (at most COMMIT_BOUND, V28) under V29's figures, whatever the count of commits, BUT THE MEMO OF CHAIN
SUMS (V30): an integer and a count by id, never bytes, and
of an object every link of whose chain stands in ONE copy (V20 f, Store.one_copy, above: a store where one does not
is NO ANSWER at that object, so every order of reading a store's commits gives each commit the answer a fresh process gives it),
KEPT across the commits of the walk and BOUNDED BY THE BLOCK's FIGURE, MEMO_FIGURE, `65536` ids, the oldest learnt
dropped first. So each object is asked its size and base AT MOST TWICE while the memo holds it (the ruling of
2026-11-20T01:33:17Z: once in the chain's question, and once more where it is the commit read next, whose
own size and kind the memo does not hold; the memo is not widened), and a line stored as ONE delta chain costs
questions linear in its count (V20 f's count of copies is kept WITH this memo, under its figure and drop order and
no figure of its own: an id leaves the count when it leaves the memo, and is counted again before it is asked
again): measured over such a line of `2000` commits (each a delta on its parent), 7,999
questions put to git and 1.3 s (`500`: 1,999; `1000`: 3,999), the same print as the line stored loose. WHEN THE WALK
LEARNS MORE IDS THAN THE FIGURE, an id dropped at the figure is asked its `info` again when a later chain reaches
it, the answer unchanged, within a constant of the figure. THE WALK's MEMORY BESIDE THE MEMO's FIGURE, measured on
a line of commits of another hand walked whole, MEASURED AGAIN with the count of copies kept with the memo (the
tool's own peak, VmHWM; a short walk by wait4's figure; git 2.43.0 on a shared host, load near 5): `48428` KiB at `70000`
commits and `57684` KiB at `280000`, the memo and the count held at `65536` ids in both (a short walk: `33904` KiB);
before the count was kept with the memo the same measures were `46196`, `51580` and `33264` KiB. The peak creeps
by a few MiB past the figure (`9256` KiB from `70000` to `280000` here) and is not the count's: between answers
(at each Git.forget) the count is never above the memo's size; inside a single header walk over a chain longer than
MEMO_FIGURE, Store.counted (with Store.heads, Store.bases and Store.fresh) holds each walked link until the post-walk
drop trims Store.sums and Store.counted back to MEMO_FIGURE. For `admit` and `authored` the memo is not bounded so: each object once in a git process. In
every mode the memo starts empty with each git process the tool starts (Store.start), so "at most twice" is of one
git process. (4) WHERE THE
NEXT ID COMES FROM: the tool finds it itself, from the FIRST `parent` line of the raw commit it has just read and
hashed (V24 b; parse_commit's first parent); a commit of no `parent` line is the root and ends the walk. No call of
git that walks history or answers from an index of it supplies an id: no rev-list and no log is called; the
commit-graph and replace refs are off on every git call; a store holding a grafts file or a shallow file is refused
before any object is read (V20 c). The walk's git calls are the store's holding (V20: its config listed, its folders
named) and the one object reader, `cat-file --batch-command`, asked of each commit by its id. A merge's second and
later parents are never asked. MEASURED (a line of commits of another hand ending at a root, walked whole): `32,892`
KiB at 1,000 commits and `32,896` KiB at 5,000, the same within the host's noise. THE PRINT, one block per commit in
walk order, then one line that says why the walk ended:
    commit <id>
    author another's
    committer another's
    parents 1
    commit <id>
    author the identity's
    committer another's
    parents 1
    stopped after <id>: the identity's on a line; nothing below it is read
or `stopped after <id>: refused by rule; nothing below it is read` after a block `refused by rule (MARK)`, or, at a
root of no parent line, `ended at <id>: it names no parent (the root)`. Exit 0 with those lines. A stop (exit 2) is
one setup line naming the commit, and the blocks printed before it are NO ANSWER: a job reads the exit first, and
takes no block of a run that did not end 0.
THE LIST FORM, `whose --list` (D3 (5)): the ids on STANDARD INPUT, one full id to a line (40 or 64 hex digits, either
letter case, lowered; each line ended by a line feed, at most LIST_LINE_BOUND bytes), EACH ANSWERED RAW, IN ORDER,
WITH NO STOP, by the same code path (`whose_one`), as `--commit` answers it: one block per id, `commit <id>` then
exactly the lines `--commit` prints for it (a refused-by-rule block its one line, no parent count). It is what the
merge check asks. It is streamed as the walk is (each id read, answered, printed and flushed before the next is
read; Git.forget between ids; the memo of sums bounded at MEMO_FIGURE, and the count of copies kept with it alone,
the id given counted again at each answer), so it holds no count of ids. A line off its
form ends the run 2 at that line, and so does an id the one-commit form gives NO ANSWER for; the blocks before it
are then NO ANSWER. An empty input is answered by nothing, exit 0.
`headers` has the same rule, its fixture in the store's place: exit 2 (nothing at `--out`) for an argument off its
form, `--sha256` not 64 lower-case hex, `--fixture` naming no file, `--out` the fixture itself or anything standing
at `--out`, the fixture unreadable or a link, over its bound, off its sum, off its closed form, or an object whose
bytes do not hash to its recorded id.
"""

import sys, posix   # THE TOOL's FIRST LINE; posix is built into the interpreter (no file is read for it)


def first_hook(kind, value, tb):
    """THE TOOL's SECOND AND THIRD LINES: from here to the guard, a stop (SIGINT raised by the interpreter's own
    handler, before the tool's handlers are set) or any error is ONE setup line and exit 2, never a traceback.
    Self-contained: it names nothing defined later in this text."""
    try:
        posix.write(2, b"contributed_admit: setup error: an interruption (SIGINT) before the tool's guard could hold "
                       b"it; NO ANSWER, nothing at --out is this run's\n"
                    if isinstance(kind, type) and issubclass(kind, KeyboardInterrupt) else
                    b"contributed_admit: setup error: an error of the interpreter's own before the tool's guard could "
                    b"hold it (its modules or its text could not be loaded: memory); NO ANSWER, nothing at --out is "
                    b"this run's\n")
    except BaseException:
        pass
    posix._exit(2)


if __name__ == "__main__":
    sys.excepthook = first_hook


NO_ANSWER = (b"contributed_admit: setup error: an error of the interpreter's own before the tool's guard could hold "
             b"it (its modules or its text could not be loaded: memory); NO ANSWER, nothing at --out is this run's\n")


NO_INTERRUPT = (b"contributed_admit: setup error: an interruption (SIGINT) before the tool's guard could hold it; "
                b"NO ANSWER, nothing at --out is this run's\n")
EARLY_STOP = (b"contributed_admit: setup error: an interruption (a stop: SIGINT, SIGTERM, SIGHUP or SIGQUIT) before the "
              b"tool's guard could hold it; NO ANSWER, nothing at --out is this run's\n")


def early_stop(signum, frame):
    """THE FOUR STOPS BEFORE THE GUARD: from the tool's first lines to the guard's own handlers, a stop is ONE setup
    line and exit 2 (nothing is at --out: nothing has been made), written by the interpreter's built-in module."""
    try:
        posix.write(2, EARLY_STOP)
    except BaseException:
        pass
    posix._exit(2)


def before_guard(kind=None, value=None, tb=None):
    """THE IMPORTS INSIDE THE GUARD: an error while the tool's modules are imported or its text is defined (a
    MemoryError under a small address limit) is ONE setup line on standard error and exit 2, never a traceback and
    never exit 1 (which E3 would read as a refusal). The line is written by the interpreter's own built-in module."""
    try:
        posix.write(2, NO_INTERRUPT if isinstance(kind, type) and issubclass(kind, KeyboardInterrupt) else NO_ANSWER)
    except BaseException:
        pass
    posix._exit(2)


def stopped_before_first_line():
    """A STOP BEFORE THE TOOL's FIRST LINE THAT THE INTERPRETER DROPPED: a SIGINT that falls while the interpreter
    itself starts (its check of argv[0] as an import path entry) is printed by the interpreter, which then DROPS it
    and runs this text, keeping it as `sys.last_exc`. Such a run never goes on to an answer: the stop fell before
    the tool's first line, so the run ends BY THE SIGNAL (its default action restored, the signal sent to the
    process itself), which is NO ANSWER with nothing at --out: the one death the rule names; never exit 0 with the
    interpreter's lines on the second stream. Where the signal does not end it, exit 2 with no line of the tool's."""
    if isinstance(getattr(sys, "last_exc", None), KeyboardInterrupt):
        try:
            import _signal
            _signal.signal(_signal.SIGINT, _signal.SIG_DFL)
            posix.kill(posix.getpid(), _signal.SIGINT)
        except BaseException:
            pass
        posix._exit(2)


if __name__ == "__main__":
    stopped_before_first_line()   # FIRST: a stop the interpreter took and dropped before this text began
    sys.excepthook = before_guard   # every error before `guarded` runs: the definitions of this text below too
    try:   # the four stops held from here, by the built-in signal module (no file is read for it), until the guard
        import _signal
        for _n in ("SIGINT", "SIGTERM", "SIGHUP", "SIGQUIT"):
            if hasattr(_signal, _n):
                _signal.signal(getattr(_signal, _n), early_stop)
    except BaseException:
        pass

try:
    import argparse
    import hashlib
    import json
    import os
    import re
    import resource
    import select
    import signal
    import stat
    import subprocess
    import tempfile
    import time
    import zlib
except BaseException as _e:
    if __name__ == "__main__":
        before_guard(type(_e))
    raise

ROOT = b"contributed/"
ROOT_NAME = b"contributed"
REPORT_SCHEMA = "assure-core.contributed-admit/v1"
AUTHORED_SCHEMA = "assure-core.contributed-authored/v1"
HEADERS_SCHEMA = "assure-core.contributed-headers/v1"
DIFFERENTIAL_SCHEMA = "assure-core.contributed-headers-differential/v1"
CITES_SCHEMA = "openpremise.contributed-cites/v1"
RECORD_SCHEMA = "openpremise.contributed-read/v1"

REQUIRED = ("CITES.json", "READ.txt", "RECORD.json", "ROW.json")
OPTIONAL = ("SECOND.txt",)
NAMES = REQUIRED + OPTIONAL
NAME_BYTES = tuple(n.encode("ascii") for n in NAMES)
KIB = 1024
BOUND = {"ROW.json": 192 * KIB, "RECORD.json": 16 * KIB, "CITES.json": 256 * KIB, "READ.txt": 256 * KIB,
         "SECOND.txt": 256 * KIB}
STATEMENT_BOUND = 64 * KIB
SOURCE_BOUND = 16 * KIB
CONTRIBUTIONS_BOUND = 8
CLAUSES_BOUND = 64
WALK_BOUND = 4096
COUNT_SAID = 10 ** 18   # a count of what is added is held whole below this; at it, the count is past every bound and is
#                          said so, never compared or printed as a number (V27)
LONGEST_ENTRY = len(b"%o" % 0o40000) + 1 + 64 + 1 + 32   # V28 (a): the longest entry an admitted root holds: a folder's
#   mode, a space, a contribution's 64 hex, the NUL and the wider object id (a file's entry, `100644 RECORD.json`,
#   is shorter)
TREE_BYTES_BOUND = WALK_BOUND * LONGEST_ENTRY   # V28 (a): a tree of the root is at most V11's figure times the longest
#   admitted entry beyond its base twin's size; its size is asked of the store before a byte of it is read
KNOW_BOUND = 256 * KIB   # V25 with V28: an entry's blob within the largest bound of a form (CITES.json's, READ.txt's,
#   SECOND.txt's) is read whole and hashed ONCE in the run (in `admit` where a file of the five is opened, else at
#   Git.settle: a refused blob too); a larger blob is never read (no file of the form
#   is larger, and outside the root no blob's bytes are judged)
COMMIT_BOUND = 1 << 20   # THE BLOCK's TERM (its revision of 10:33:44Z): a commit or a tag object is read whole
#   only where the store gives its size at or under 1,048,576 bytes; over it the run ends 2 with a line that says the
#   SIZE and the bound, never a line about the commit's shape (no code of D3 is a commit's)
CHAIN_BOUND = 67108864   # THE CHAIN BOUND, A NUMBER OF THE BLOCK (its revision of 12:58:49Z, (2): "THE
#   CHAIN BOUND IS A NUMBER OF THIS BLOCK: 67,108,864 bytes"), fixed, never measured: the SUM of the sizes of every
#   object git rebuilds an object through (the asked one, its base, down to one stored whole) is at most this, else
#   the run ends 2 before git is asked for the bytes (Store.chain_held)
RUN_LIMIT = 268435456   # THE LIMIT THIS TEXT NAMES for its own run (`prlimit --as=268435456`); the chain bound
#   is at most one quarter of it (268435456 // 4 >= 67108864, exactly at the line), held below at import
DELTA_CACHE_BOUND = 16777216   # git's delta base cache bounded on every git call's own command line
#   (`-c core.deltaBaseCacheLimit=16777216`, Git.argv), at most the chain bound (inside git's own limit)
GIT_LIMIT = 134217728   # THE TOOL's OWN LIMIT ON git: every git process
#   this tool starts is started under an address limit (RLIMIT_AS) of 134217728 bytes, HALF of RUN_LIMIT, set by the
#   tool on the child itself (git_child), the same whether or not the caller limits the tool; held below at import
PACK_WINDOW = 1048576   # git's mapping of packs bounded on every git call's own command line: the window
#   (`-c core.packedGitWindowSize=1048576`) and the total git may map (`-c core.packedGitLimit=16777216`)
PACK_LIMIT = 16777216
CHAIN_TIME = 10   # THE ONE-CHAIN FIGURE, seconds, stated in the text (THE TIME OF THE WALK); a figure, no check
CHAIN_DEPTH = 4095   # the deepest delta chain git's own pack writer makes (4095 deltas = 4096 objects); a read of bytes past it ends 2, named
INDEX_BOUND = 1 << 26   # Store.one_copy: the pack indexes read whole, at most this many bytes in all, else NO ANSWER
#   is kept in the run (every chain asked afresh): 64 MiB, about 2.3 million ids of sha1 in version 2's form
MEMO_FIGURE = 1 << 16   # THE WALK's MEMO OF CHAIN SUMS, A FIGURE OF THE BLOCK (its revision of 00:15:48Z: `65536`
#   ids, the oldest learnt dropped first): `whose --walk` keeps the sums across its commits, at most this many ids
if CHAIN_BOUND > RUN_LIMIT // 4:   # the block holds the bound to this; never met at this text
    raise SystemExit("contributed_admit: setup error: the chain bound is over a quarter of the limit this text names")
if GIT_LIMIT * 2 > RUN_LIMIT or DELTA_CACHE_BOUND > CHAIN_BOUND or \
        CHAIN_BOUND + DELTA_CACHE_BOUND + PACK_LIMIT >= GIT_LIMIT:
    raise SystemExit("contributed_admit: setup error: git's own limit is over half the limit this text names")
KIND_BOUND = max(COMMIT_BOUND, TREE_BYTES_BOUND, KNOW_BOUND)   # V25: the object a header line names is read
#   and hashed to its id before its kind is believed, at most this many bytes (the largest of V28's bounds of the
#   kinds a header line may name); a larger one is never read, its walk refusing it unread by its own bound

ORDER = ("empty", "changed_outside", "not_added", "entry_kind", "folder_name", "file_name", "file_missing", "bytes_form",
         "keys", "id_key", "id_in_ledger", "files_disagree", "too_many")
REGISTRY_NAME = {   # each registry's own form of a package's name
    "pypi": r"[A-Za-z0-9]|[A-Za-z0-9][A-Za-z0-9._-]*[A-Za-z0-9]",                       # PEP 508's name
    "npm": r"(?:@[a-z0-9~-][a-z0-9._~-]*/)?[a-z0-9~-][a-z0-9._~-]*",                     # npm's, at most 214 long
    "crates": r"[A-Za-z][A-Za-z0-9_-]{0,63}",                                            # crates.io's, at most 64 long
}
NPM_LONGEST = 214
REGISTRY_NAME["go"] = (r"[a-z0-9](?:[a-z0-9-]*[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]*[a-z0-9])?)+"   # the host
                       r"(?:/[A-Za-z0-9_-](?:[A-Za-z0-9._-]*[A-Za-z0-9_-])?)*")                     # the path
REGISTRY_NAME["nuget"] = r"[A-Za-z0-9_]+(?:[.-][A-Za-z0-9_]+)*"                     # NuGet's id, at most 100 long
REGISTRY_LONGEST = {"npm": NPM_LONGEST, "nuget": 100}   # crates' 64 stands in its form; PyPI and Go publish none
MAVEN_GROUP = r"[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*"
MAVEN_ARTIFACT = r"[A-Za-z0-9_-](?:[A-Za-z0-9._-]*[A-Za-z0-9_-])?"
DEB_NAME = r"[a-z0-9][a-z0-9+.-]+"           # Debian policy 5.6.1: at least two, lower case, + - . after the first
RPM_NAME = r"[A-Za-z0-9][A-Za-z0-9._+-]*"     # the RPM distributions' name form
OS_NAME = {"alpine": r"[a-z0-9][a-z0-9._+-]*", "almalinux": RPM_NAME, "amazonlinux": RPM_NAME,
           "arch": r"[a-z0-9@_+][a-z0-9@._+-]*", "centos": RPM_NAME, "debian": DEB_NAME, "fedora": RPM_NAME,
           "opensuse": RPM_NAME, "rhel": RPM_NAME, "rocky": RPM_NAME, "ubuntu": DEB_NAME}
RUNTIMES = ("bun", "cpython", "deno", "dotnet", "erlang-otp", "go", "node", "openjdk", "php", "pypy", "ruby", "rust")
RELEASE_PART = r"(?:0|[1-9][0-9]{0,8})"
LINUX_RELEASE = r"%s(?:\.%s){1,3}" % (RELEASE_PART, RELEASE_PART)     # two to four whole numbers
RUNTIME_RELEASE = r"%s(?:\.%s){0,3}" % (RELEASE_PART, RELEASE_PART)   # one to four
LINUX_ARCHIVE = r"linux-(%s)\.tar\.(?:xz|gz)" % LINUX_RELEASE
GO_ARCHIVE = (r"v(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?"
              r"(?:\+incompatible)?\.zip")
SCOPE_FORMS = ("library/<pypi|npm|crates|go|nuget>/<package>, library/maven/<group>/<artifact>, exactly "
               "library/cpython/cpython, os/<distro>/<package>, kernel/linux/<release> or runtime/<name>/<release>")
DARWIN = sys.platform == "darwin"   # the one platform whose kernel refuses git's address limit (git_child)
CPYTHON_SCOPE = "library/cpython/cpython"
ARCHIVE_NAME = r"[A-Za-z0-9][A-Za-z0-9._+-]{0,254}"
WHOLE = r"(?:0|[1-9][0-9]*)"
CPYTHON_ARCHIVE = r"Python-(%s\.%s\.%s)\.(?:tar\.xz|tgz)" % (WHOLE, WHOLE, WHOLE)
NUMBER_TEXT = r"0|[1-9][0-9]{0,8}"           # a whole number as written: at most nine digits, no sign, no leading zero
CLAUSE = r"C[1-9][0-9]{0,8}"
HEX64 = r"[0-9a-f]{64}"
GIT_SECONDS = 120
RUN_BOUND = 1 << 20   # V28 over the tool's own streams: a git call's answer (rev-parse, config) read to at most 1 MiB
LINE_BOUND = 4096     # V28: a header line of the batch's answer (an id, a type, a size) held to at most 4 KiB
NAME_BOUND = 4096   # ONE bound on an entry's name bytes, for every walk (see THE BOUNDS)
MODE_KEPT = 64      # V27: a mode's text of at most this many bytes is held whole; a longer one is longer than any mode
#                     git writes (six digits) or reads in any tree it writes, is whole-keyed (whole_keyed), equal to
#                     no other mode, and STOPS AN `admit` RUN (exit 2, Git.held_modes)
STORE_WALKED = ("objects", "refs", "logs", "info", "worktrees", "reftable")
#   V20 (e): the store's folders that git's reads for this tool's calls pass into (found by tracing every git call the
#   tool makes, below), each walked whole where it stands; every other entry at the store's top is held itself
UNSET_FOR_GIT = ("GIT_OBJECT_DIRECTORY", "GIT_ALTERNATE_OBJECT_DIRECTORIES", "GIT_DIR", "GIT_COMMON_DIR",
                 "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_NAMESPACE", "GIT_CONFIG", "GIT_CONFIG_PARAMETERS",
                 "GIT_CONFIG_COUNT", "GIT_REPLACE_REF_BASE", "GIT_SHALLOW_FILE", "GIT_GRAFT_FILE")
#   V20 (e): the variables that name an object folder of their own or alternate object folders (the first two), and
#   the others that would move the store, its configuration or its parents elsewhere: none reaches any git call
HASH_WIDTH = {b"sha1": 20, b"sha256": 32}   # V25: the object formats this tool hashes, and their ids' bytes
GIT_SPACE = b" \t\r\n"   # V18: what git's own name field trims at its ends (git's isspace: space, tab, CR, LF)
FOLDER_MODE = b"%o" % 0o40000      # a folder's mode as git writes it
FILE_MODE = b"%o" % 0o100644       # a regular file's
GITLINK_MODE = b"%o" % 0o160000    # a submodule's commit
ROOT_ENTRY_WIDEST = len(b"%o " % 0o100644) + len(ROOT_NAME) + 1   # V31: the root's one entry with a mode of SIX
#   digits, the longest mode git writes (and its name and NUL; the object id is added by the store's width), so V3's
#   own cases (the root as a file, a link, a submodule, or `040000` written with its zero) are read and refused under
#   V3 and V12 as `entry_kind contributed`; a top tree wider than that is refused unread, `changed_outside /`


def mode_value(mode: bytes):
    """A mode BY ITS VALUE, as git reads it (tree-walk's get_mode): octal digits, any count of them, leading zeros
    allowed, taken into an unsigned 32-bit number as git's own arithmetic takes them; None where the text is empty or
    holds a byte that is no octal digit (git reads no such tree)."""
    if not mode or re.fullmatch(rb"[0-7]+", mode) is None:
        return None
    return int(mode, 8) & 0xFFFFFFFF


def git_kind(mode: bytes):
    """What git takes an entry of this mode to be, BY ITS VALUE (git's canon_mode): "tree" (a folder), "blob" (a
    regular file or a link), or "commit" (a submodule: EVERY value that is none of those, `160000` in any spelling,
    `0160000` and `00160000` among them); None where git reads no mode at all. An entry git takes for a submodule
    names a commit the store need not hold, and the tool never asks the store for it (V26's rest, V21)."""
    v = mode_value(mode)
    if v is None:
        return None
    t = v & 0o170000
    return "tree" if t == 0o040000 else "blob" if t in (0o100000, 0o120000) else "commit"


class OverBound(Exception):
    """V28: an object whose size, ASKED OF THE STORE BEFORE A BYTE IS READ (its header, without unpacking), is over
    the bound its place gives it. Nothing of it is read; the caller refuses it at its place with its code."""

    def __init__(self, oid: str, kind: str, size: int, bound: int):
        Exception.__init__(self, "object %s, a %s of %d bytes, is over its bound of %d bytes and is not read (V28)"
                           % (oid, shown(kind), size, bound))
        self.oid, self.kind, self.size, self.bound = oid, kind, size, bound
        self.place, self.whose = b"/", "its own"   # V28 with MAIN's OWN: where the tree stands, and whose it is


class Path(bytes):
    """A path of the walk as printed (its names joined by `/`), CARRYING ITS WHOLE NAMES: `names` is the tuple of
    the whole names it is made of, and the undo test compares those tuples, never the joined bytes (a name may
    hold a slash)."""

    def __new__(cls, joined: bytes, names: tuple):
        self = bytes.__new__(cls, joined)
        self.names = names
        return self


class Setup(Exception):
    pass


class RuleStop(Setup):
    """A STOP BY A RULE OF THE TOOL's OWN ABOUT ONE COMMIT OBJECT's OWN BYTES (the merge block's W2 and D2): the header
    not of git's written shape by V26 (a), (b), (d) or (f), said with that rule's mark in `mark`. In `admit` and
    `authored` it is a setup refusal like any other (exit 2); `whose` answers such a commit, exit 0, by one closed
    word with the mark (whose_one)."""

    def __init__(self, line: str, mark: str):
        Setup.__init__(self, line)
        self.mark = mark


class Stop(Setup):
    """a setup line that is the run's whole cause and is said AS IT IS wherever it is met (hold_header does
    not wrap it in a line about a header's shape): the commit object's bound (its size and the bound) and the delta
    chain's figure (the asked id, the chain's object and its size)."""


SHOWN_BOUND = 512   # V11: the characters of one text a line prints; past it the text is cut and its length said


def shown(data) -> str:
    """A text or bytes from the head on one line: printable ASCII but the backslash as it is; the backslash doubled;
    every other byte (bytes are read as Latin-1) or character as an escape, so two texts never print alike. A text
    longer than SHOWN_BOUND is printed cut: its first SHOWN_BOUND characters, then how many it held and the sha256
    of what it held (so two cut texts still print apart), so no line is longer than the bound by much (V11). A name
    past NAME_BOUND is held to its first NAME_BOUND + 1 bytes as it streams (Store.stream_tree), so the count said
    of a path holding one is of what is held; the name's own length is said where hold_tree's "long" names it."""
    if len(data) > SHOWN_BOUND:
        whole = data if isinstance(data, bytes) else data.encode("utf-8", "surrogatepass")
        return "%s...[cut, %d %s held, sha256 %s]" % (shown(data[:SHOWN_BOUND]), len(data),
                                                       "bytes" if isinstance(data, bytes) else "characters",
                                                       hashlib.sha256(whole).hexdigest()[:16])
    s = data.decode("latin-1") if isinstance(data, bytes) else data
    return "".join(c if " " <= c <= "~" and c != "\\" else "\\\\" if c == "\\" else "\\x%02x" % ord(c) if ord(c) < 0x100
                   else "\\u%04x" % ord(c) if ord(c) <= 0xFFFF else "\\U%08x" % ord(c) for c in s)


def whole_keyed(kept: bytes, length: int, digest, bound: int) -> bytes:
    """V27: A TEXT CUT AT A BOUND IS NEVER COMPARED, KEYED OR COUNTED AS IF IT WERE WHOLE. A name or a mode no longer
    than its bound (`length` <= `bound`) is held WHOLE and given back as it is. A longer one was kept, as it
    streamed, to its first `bound` + 1 bytes and HASHED WHOLE (`digest`, sha256 over every byte of it); it is given
    back as THE WHOLE-KEYED TEXT: the kept bytes, a NUL, its whole length, a NUL, and the whole text's sha256. That
    text is longer than the bound, so the bound's own test still holds it; it holds a NUL, which no name of a tree
    entry can hold and which no mode held whole can be confused with (a whole mode or name is never longer than its
    bound); and two such texts are equal only where the whole texts' lengths and digests are equal. So every
    comparison, key, grouping and count the tool makes of an entry's name or mode (Entry.same, group, hold_tree,
    the tests against the five file names, the root's name and the modes of the closed list, git_kind) is of the
    WHOLE value's digest, and the kept bytes serve the printed line alone (shown)."""
    if length <= bound:
        return kept
    return kept + b"\x00%d\x00" % length + digest.digest()


class Entry:
    """One entry of a raw tree object, as written: the mode's text and the name's bytes, each whole or WHOLE-KEYED
    (whole_keyed, V27), the object id; the name's and the mode's lengths as written; and the object's type and size
    as the store gives them (None where the store holds no such object)."""
    __slots__ = ("mode", "name", "oid", "kind", "size", "length", "mode_length")

    def __init__(self, mode: bytes, name: bytes, oid: str, length=None, mode_length=None):
        self.mode, self.name, self.oid, self.kind, self.size = mode, name, oid, None, None
        self.length = len(name) if length is None else length   # the name's length as written
        self.mode_length = len(mode) if mode_length is None else mode_length   # the mode's, as written

    def same(self, other) -> bool:
        """V27: two entries are equal only where their kind (by the whole mode), the whole name's digest, the whole
        mode's digest and the object id are equal: name and mode are whole or whole-keyed (whole_keyed)."""
        return self.mode == other.mode and self.name == other.name and self.oid == other.oid

    def is_folder(self) -> bool:   # a folder of the closed form: mode `40000` exactly, a tree object
        return self.mode == FOLDER_MODE and below(self)

    def is_file(self) -> bool:     # a file of the closed form: mode `100644` exactly, a blob object
        return self.mode == FILE_MODE and self.kind == "blob"

    def dir_mode(self) -> bool:    # git's own reading of the mode BY ITS VALUE (leading zeros as git allows them)
        return git_kind(self.mode) == "tree"


def group(entries) -> dict:
    """name -> the list of entries of that name, in the order written (more than one is a name written twice)."""
    out = {}
    for e in entries:
        out.setdefault(e.name, []).append(e)
    return out


GIT_KINDS = {   # V15 (d): the closed list of kinds an entry may name, the mode as written and the object's type
    b"%o" % 0o40000: ("tree",), b"%o" % 0o100644: ("blob",), b"%o" % 0o100755: ("blob",),
    b"%o" % 0o120000: ("blob",), b"%o" % 0o160000: ("commit", None)}   # a submodule's commit is not in the store


def below(e) -> bool:
    """THE ONE FUNCTION THAT DECIDES "MAY I GO BELOW THIS ENTRY", for every walk of the tool (`leaves`, `hollow`,
    `empty_leaves`, `adds_path`, `added_count`, `admit`'s held and added folders, the ledger's folder, and
    `authored`'s `walk_diff`), so no two walks can differ. EVERY WALK READS AN ENTRY's KIND FROM ITS MODE, never from
    the type of the object it names: an entry is a folder to go below where its mode, as git reads a mode, is a
    folder's (`40000`, or the same written another way) AND the object it names is a tree. An entry whose mode and
    object type disagree (a file's mode naming a tree, a folder's mode naming a blob) is an entry of the wrong kind
    where it stands, and nothing beneath it is read: in a folder the base holds it is `not_added` at that path (V3),
    in an added one `entry_kind`, in `authored` a path the commit writes."""
    return e.dir_mode() and e.kind == "tree"


def names_empty(e) -> bool:
    """V17: the entry names an empty tree (a tree object of no bytes) under a folder's mode (below), whatever its
    name or how that mode is written. A file's mode naming an empty tree is an entry of the wrong kind, not V17's."""
    return below(e) and e.size == 0


def kept(name: bytes) -> bool:
    """V27: THE BOUND IS ASKED BEFORE EVERY NAME TEST. A name longer than NAME_BOUND is held as its whole-keyed text
    (whole_keyed: kept bytes, NUL, length, NUL, digest), never as a name: no test of a name's bytes (bad_name, the
    five names, the 64 hex, a slash) is made of it; its one fault is the bound's ("long", said where its place
    says it)."""
    return len(name) > NAME_BOUND


def bad_name(name: bytes) -> bool:
    """V15 (c): a name empty, `.`, `..`, `.git` in any ASCII letter case, or holding a slash. V27: the bound first:
    a kept form is no name and is not tested here (kept)."""
    if kept(name):
        return False
    return name in (b"", b".", b"..") or name.lower() == b".git" or b"/" in name


def hold_tree(entries, under_root: bool = True) -> list:
    """V15: THE ONE CHECK OF A TREE OBJECT'S FORM, held over ALL its entries (kept ones included: order and uniqueness
    are facts of the object, not of an entry). Every tree object the tool opens at or under the root is held by this
    function, in `admit` and in `authored` alike, and so are the top trees. It gives (fault, index) for each fault:
      "order"  (a) the entry at index does not stand strictly after the one before it in git's own order (names
               compared as bytes, a tree's name, by its mode, taken with "/" after it). JUDGED OVER EVERY ENTRY,
               WHATEVER FAULT AN ENTRY HAS OF ITS OWN (V15 a): an entry's own fault never hides its tree's order. Each
               name is compared by its whole-keyed text (whole_keyed): a name within the bound whole, a longer one
               by its first NAME_BOUND + 1 bytes, which decide git's order wherever they differ from the other
               name's; where TWO names past the bound hold the same first NAME_BOUND + 1 bytes, their order is
               decided by bytes no reader keeps, so it is not established and is said as "unsure" (below);
      "twice"  (b) the entry at index is the first of two or more of the same name bytes (a file beside a folder of
               one name passes (a) and is refused here);
      "unsure" (a) the order of two names past the bound whose kept bytes are equal is not established: in
               `authored` a line at the tree, as "order" is (the loud side); in `admit` each such name is already
               refused by "long" at its own path, so the tree is refused and no line more is said;
      "long"   the name is longer than NAME_BOUND bytes (the one bound on a name, said in THE BOUNDS);
      "name"   (c) the name is empty, `.`, `..`, `.git` in any ASCII letter case, or holds a slash;
      "kind"   (d) the mode as written and the object's type are not one of the closed list (GIT_KINDS): an unknown
               mode, a mode written another way, an object of an unknown type or of another type than its mode's;
      "empty"  under the root only (V17): an entry that names an empty tree (whatever its name or its mode's
               text), which git never writes; said before (c) and (d), so V17's code is the one said.
    An empty list is a tree held whole."""
    out, seen, own = [], {}, set()
    for i, e in enumerate(entries):
        seen.setdefault(e.name, []).append(i)
    for name, at in seen.items():
        if len(at) > 1:
            out.append(("twice", at[0]))
            own.update(at)
    for i, e in enumerate(entries):
        if under_root and names_empty(e):   # V17 first: whatever its name or its mode's text
            out.append(("empty", i))
            own.add(i)
        elif e.length > NAME_BOUND:   # the one bound on a name's bytes (its whole length), in every walk alike
            out.append(("long", i))
            own.add(i)
        elif bad_name(e.name):
            out.append(("name", i))
            own.add(i)
        elif e.mode not in GIT_KINDS or e.kind not in GIT_KINDS[e.mode]:
            out.append(("kind", i))
            own.add(i)
    for i in range(1, len(entries)):
        prev, e = entries[i - 1], entries[i]
        if not in_order(prev, e):
            out.append(("unsure" if unsure(prev, e) else "order", i))
    return sorted(out, key=lambda f: (f[1], f[0]))


def order_key(e) -> bytes:
    """An entry's key in git's order: its name, whole or whole-keyed (whole_keyed), and "/" after a tree's name (by
    its mode, as git reads a mode). A whole-keyed name's first NAME_BOUND + 1 bytes are the name's own, and the
    comparison is decided inside them wherever the other name differs from them or is shorter; the one case it is
    not (two names past the bound, equal in those bytes) is "unsure", judged before this key is compared."""
    return e.name + (b"/" if e.dir_mode() else b"")


def unsure(prev, e) -> bool:
    """Two names past the bound whose kept bytes are equal: their order in git's order is not established."""
    return prev.length > NAME_BOUND and e.length > NAME_BOUND and prev.name[:NAME_BOUND + 1] == e.name[:NAME_BOUND + 1]


def in_order(prev, e) -> bool:
    """V15 (a): `e` stands strictly after `prev` in git's order, as far as the bytes held can say. Two names
    past the bound whose kept bytes are equal are not established in order (False: the loud side); a name past the
    bound against any other is decided by its kept bytes, which are longer than every name within the bound."""
    if prev.name == e.name:   # one name written twice (equal whole digests): uniqueness's fault, "twice", said
        return True
    if unsure(prev, e):
        return False
    return order_key(prev) < order_key(e)


HOLD_WHY = {"order": "the tree's entries do not stand strictly in git's order",
            "twice": "a name is written more than once in one tree",
            "name": "a name is empty, ., .., .git in any letter case, or holds a slash",
            "kind": "an entry's mode and object are no kind of the closed list (%s)"
                    % ", ".join("%s %s" % (m.decode("ascii"), " or ".join(k or "absent" for k in ks))
                                for m, ks in GIT_KINDS.items()),
            "empty": "an entry names an empty tree, which git never writes",
            "long": "a name is longer than %d bytes, the bound on a name" % NAME_BOUND,
            "unsure": "two names past the bound share their first %d bytes, so their order is not established"
                      % (NAME_BOUND + 1)}


def held_whole(entries, under_root: bool = True):
    """Why the tree is not held whole by hold_tree, or None (for a base's tree: a setup error, V16)."""
    got = hold_tree(entries, under_root)
    if not got:
        return None
    e = entries[got[0][1]]
    return "%s (at %s%s)" % (HOLD_WHY[got[0][0]], shown(e.name),
                             ", a name of %d bytes" % e.length if e.length > NAME_BOUND else "")


def out_of_order(entries, faulty=lambda e: False) -> set:
    """The ids of the entries that hold_tree finds out of git's order or written twice (each of a name written twice
    after its first), where neither the entry nor the one before it has a fault of its own (`faulty`)."""
    bad, by_name = set(), group(entries)   # LINEAR in the tree: each name's entries taken from one grouping, never
    #                                        by a scan of the whole tree for each name written twice (V11's reason)
    for fault, i in hold_tree(entries, False):
        if fault == "order" and not faulty(entries[i]) and not faulty(entries[i - 1]):
            bad.add(id(entries[i]))
        elif fault == "twice":
            first = entries[i]
            bad.update(id(e) for e in by_name[first.name] if e is not first and not faulty(e))
    return bad


def same_list(a, b) -> bool:
    return len(a) == len(b) and all(x.same(y) for x, y in zip(a, b))


TWIN_ASKED = (b"contributed", b"premises")   # the two top names a rule reads beneath (V3, V5): always asked


def top_twins(bt, ht) -> set:
    """V2 AS REVISED AT 17:20:37Z: the names of the top trees whose entries are byte-equal to their base twins, the
    mode's text as written, the name and the object id (same_list): nothing is asked of their objects. The root and
    premises/ are not among them, as a rule reads beneath each."""
    gb, gh = group(bt), group(ht)
    return {n for n in gb if n not in TWIN_ASKED and same_list(gb[n], gh.get(n, []))}



def pair_entry(e):
    """A COPY of a top tree's root entry for ONE PAIR (the ruling of 01:33:17Z): its kind its mode's text says, a
    fact of that entry in that pair, never kept as the object's kind on the entry the run keeps."""
    c = Entry(e.mode, e.name, e.oid, e.length, e.mode_length)
    c.kind, c.size = git_kind(e.mode), e.size
    return c


def root_twice(ht) -> bool:
    """THE HEAD's TOP TREE NAMES THE ROOT MORE THAN ONCE (the ruling of 01:33:17Z): by V2 such a head is
    changed_outside at `contributed` from the top entries alone, so nothing of the root is asked."""
    return ht is not None and len(group(ht).get(ROOT_NAME, [])) > 1


def root_pair_equal(bt, ht) -> bool:
    """THE ROOT's OWN PAIR: the head's root entry and the base's hold ONE id
    (each tree one entry of the root's name, or neither any). Their mode texts may differ: the entry's own line is
    then given from the two entries as written, and the equal id is still not asked."""
    if ht is None:
        return False
    rb, rh = group(bt).get(ROOT_NAME, []), group(ht).get(ROOT_NAME, [])
    return len(rb) == len(rh) <= 1 and all(b.oid == h.oid for b, h in zip(rb, rh))


def top_asked(bt, ht) -> set:
    """THE TOP ENTRIES WHOSE OBJECTS ARE ASKED (by `id` of the entry): where THE ROOT's OWN PAIR holds one id
    (root_pair_equal), NONE: nothing is asked of the root or beneath it, and the base's ledger is not needed (V5 as
    revised at 00:15:48Z), so the base's premises/ is not asked either. Else the root's entry in either tree, as a
    rule reads beneath it (V3), and the base's premises/, whose ledger a rule reads (V5). Every other top entry is held
    by V2 from the two entries as written and nothing of its object is asked: one byte-equal to its twin is held
    whole (top_twins), and one that differs, or has no twin, is `changed_outside` at its name, unread. The head's
    premises/ is asked only where it is byte-equal to the base's (the same ids, so nothing new is asked)."""
    if root_pair_equal(bt, ht) or ht is None or root_twice(ht):
        # (the ruling of 01:33:17Z) a head whose top tree is not read (over its bound) has no pair, and a head
        #   naming the root twice is changed_outside from the top entries: nothing of the root or premises/ asked
        return set()
    gb = group(bt)
    gh = group(ht) if ht is not None else {}
    out = {id(e) for e in bt if e.name in TWIN_ASKED}
    if ht is not None:
        same_premises = same_list(gb.get(b"premises", []), gh.get(b"premises", []))
        out |= {id(e) for e in ht if e.name == ROOT_NAME or (e.name == b"premises" and same_premises)}
    return out


def git_child():
    """THE TOOL's OWN LIMIT ON git: run in each git child this tool
    starts, before git itself runs: the child's address limit (RLIMIT_AS, soft and hard) is set to GIT_LIMIT,
    `134217728` bytes, half of RUN_LIMIT, the same whether or not the caller limits the tool. A caller's hard limit
    below GIT_LIMIT cannot be raised by an unprivileged process; the child then keeps the caller's lower figure (no
    row runs so: the limit this text names is RUN_LIMIT, twice GIT_LIMIT). On DARWIN alone, whose kernel refuses an
    address limit far above GIT_LIMIT (ValueError, EINVAL; the opening text, GIT UNDER THE TOOL's OWN LIMIT), that
    refusal is held and git runs without the limit; on every other platform a refusal is raised as before, and the
    run ends 2."""
    _, hard = resource.getrlimit(resource.RLIMIT_AS)
    own = GIT_LIMIT if hard == resource.RLIM_INFINITY or hard >= GIT_LIMIT else hard
    try:
        resource.setrlimit(resource.RLIMIT_AS, (own, own))
    except (ValueError, OSError):
        if not DARWIN:
            raise


GIT_STOPPED = ("git's own read stopped there, and this tool does not know why: git runs under this tool's own "
               "address limit of %d bytes (GIT_LIMIT, half the limit this text names, set on git whether or not the "
               "caller limits the tool); a read git cannot make inside it, a copy of the object git cannot unpack, "
               "and git ended from outside by a signal are causes this tool cannot tell apart, and none is named as "
               "the cause; nothing of it is used. NO ANSWER, not a refusal (the block's NO ANSWER)" % GIT_LIMIT)


class Store:
    """One `git cat-file --batch-command` of the repository: each object read raw by its object id, the store's own
    header (type, size) and the object's own bytes; nothing formatted, listed or decoded by git. V25: EVERY OBJECT
    READ IS HASHED: git's own object id is computed over (type, size, bytes) as the store gives them, by the store's
    object format, and held to the id asked; a difference is a setup error naming the id, and nothing of the object
    is used. An `info` question (an entry's type and size) is answered by the same whole read and hash where the
    header's kind is not the entry's mode's (and for a blob within KNOW_BOUND, but under the root in `admit` and but
    a blob whose one read is a later use's, Git.plan), since a header can state another type or size than the bytes
    the id names; under the root in `admit` a blob is hashed where it is opened, once (V30). What the store keeps of
    an object after its read is what was learnt (`told`, `parsed`), never its bytes (V30). A read that does not
    answer within GIT_SECONDS, or a process that ends, is a setup error, but where the object it ended at is of a type
    git does not know (V18: that is an entry's fault, a line)."""

    CHUNK = 1 << 16
    WHAT = "the store's object reads"
    FORMAT = "%(objectname) %(objecttype) %(objectsize) %(deltabase)"   # every answer line names the delta
    #   base of the copy git found (the zero id for an object stored whole), so ONE process gives chain and bytes

    def __init__(self, git):
        self.git = git
        self.based = None   # the delta base the last answer line named (the zero id: stored whole)
        self.told = {}   # oid -> (type, size), each held by its hash
        self.heads = {}   # V28: oid -> (type, size) as the store's header gives them, asked before any byte is read
        self.parsed = {}   # V30, THE MEMO HOLDS WHAT WAS LEARNT, NEVER BYTES: a tree's parsed entries by id
        self.rereads = 0   # V30: reads of an id already read (0 on every path the rows reach; see Store.read)
        self.bases = {}   # oid -> the delta base its one `info` named, of its only copy (V20 f, Store.one_copy)
        self.sums = {}   # THE MEMO OF SUMS: oid -> (its chain's SUM, its count), ONLY where every object of the chain
        #   stands in ONE copy in the store, held before the sum is made (V20 f, Store.one_copy): the sum of the only
        #   copy
        self.indexes = None   # Store.one_copy: the pack indexes, read whole once a process; a text: the count cannot be made
        self.last_base = None   # the delta base the chain walk named for the `contents` now being read (Store._fence)
        self.figure = None   # the walk's bound on `sums` (MEMO_FIGURE); None in `admit` and `authored` (once a process)
        self.last_sum = 0   # the chain sum of the `contents` now being read (Store._fence)
        self.counted = {}   # V20 (f): oid -> its count of copies, taken before the first question of it; KEPT WITH
        #   THE MEMO, under the memo's own figure and drop order and no figure of its own: an entry goes whenever the
        #   id's kept sum goes (the drop at MEMO_FIGURE, Store.start, Git.forget), and the id is counted again
        #   before it is asked again; in `admit` and `authored` kept with the memo, never longer than one git process
        #   (Store.start empties both); a count with no kept sum on the same terms (Store.keep_with_memo)
        self.fresh = set()   # the ids counted since the walk's last Git.forget (the walk and the list only: `figure`
        #   set), so Store.keep_with_memo drops the counts the memo does not hold in one commit's work, not the memo's
        self.listing = None   # V20: the pack folder's listing, taken with the first indexes read; held for the RUN
        self.start()

    def start(self):
        """A git process, the object batch, started; THE MEMO IS OF ONE git PROCESS: the chain sums and the sizes and
        bases asked with them start EMPTY here, at every start (the first and each one again), so no sum learnt of
        the copy one process found is used for what another process reads."""
        self.sums.clear()
        self.heads.clear()
        self.bases.clear()
        self.counted.clear()
        self.fresh.clear()
        self.indexes = None   # the store's packs read again by the next Store.one_copy, of this process
        try:
            self.p = subprocess.Popen(self.git.argv(["cat-file", "--batch-command=" + self.FORMAT]), stdin=subprocess.PIPE,
                                      stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=self.git.env,
                                      preexec_fn=git_child)   # git under the tool's own limit
        except OSError:
            raise Setup("git cat-file could not be run (%s)" % self.WHAT)
        self.fd, self.buf = self.p.stdout.fileno(), b""

    def close(self):
        """The batch ended: its input closed, and ITS OUTPUT CLOSED BEFORE IT IS WAITED ON, so a git that is still
        writing an answer the run no longer reads (an interruption, or a setup error, in the middle of an object)
        ends on the closed pipe at once and is never waited on for GIT_SECONDS (THE OUTPUT: an interruption ends 2
        promptly)."""
        for f in (self.p.stdin, self.p.stdout):
            try:
                f.close()
            except OSError:
                pass
        try:
            self.p.wait(timeout=GIT_SECONDS)
        except subprocess.SubprocessError:
            self.p.kill()
            self.p.wait()

    def _more(self):
        stop_check()
        ready, _, _ = select.select([self.fd] + wake_fds(), [], [], GIT_SECONDS)
        stop_check()   # a stop wakes the wait (the wakeup pipe) and is acted on here
        ready = [f for f in ready if f == self.fd]
        chunk = os.read(self.fd, self.CHUNK) if ready else b""
        if not chunk:
            raise Setup("git cat-file ended or did not answer (%s)" % self.WHAT)
        self.buf += chunk

    def _line(self) -> bytes:
        """A header line of the batch's answer. V28: held to LINE_BOUND bytes, checked at every piece; a longer one
        is a setup error, the rest of the answer unread."""
        while b"\n" not in self.buf:
            if len(self.buf) > LINE_BOUND:
                raise Setup("git cat-file gave a header line of more than %d bytes: its reading stopped there, the "
                            "rest unread (V28)" % LINE_BOUND)
            self._more()
        ln, self.buf = self.buf.split(b"\n", 1)
        return ln

    def _head(self) -> list:
        """an answer line of the batch, split: `<id> missing`, or `<id> <type> <size>` with the delta base of
        the copy git found (FORMAT's fourth field) held to a full id and kept in `based`, not given back."""
        self.based = None
        head = self._line().split(b" ")
        if len(head) == 4:
            if not re.fullmatch(rb"[0-9a-f]{%d}" % (2 * self.git.width), head[3]):
                raise Setup("git cat-file gave a delta base this tool cannot read")
            self.based = head.pop().decode("ascii")
        return head

    def _pieces(self, n: int):
        """The next n bytes of the batch's answer, piece by piece as they come (each at most CHUNK long)."""
        while n > 0:
            if not self.buf:
                self._more()
            piece, self.buf = self.buf[:min(n, self.CHUNK)], self.buf[min(n, self.CHUNK):]
            n -= len(piece)
            yield piece

    def _say(self, data: bytes):
        """V11: THE QUESTION TO git's STANDARD INPUT IS BOUNDED IN TIME AS ITS ANSWERS ARE: each piece written
        only once the pipe takes it within GIT_SECONDS, else a setup error; never a write that waits unbounded.
        False where the batch has ended (its pipe closed), which _ask answers as the batch's end (_unknown)."""
        fd = self.p.stdin.fileno()
        while data:
            stop_check()
            try:
                woke, ready, _ = select.select(wake_fds(), [fd], [], GIT_SECONDS)
            except OSError:
                return False
            stop_check()   # a stop wakes the wait and is acted on here
            if woke and not ready:
                continue
            if not ready:
                raise Setup("git cat-file did not take a question within %d s (%s)" % (GIT_SECONDS, self.WHAT))
            try:
                data = data[os.write(fd, data[:select.PIPE_BUF]):]
            except OSError:
                return False
        return True

    def _ask(self, command: str, oid: str, bound=None):
        """THE ONE PLACE THIS TOOL ASKS git FOR AN OBJECT's BYTES (`contents`; Store.read and Store.stream_tree are its
        only callers, and every read of the tool goes through one of them). the chain is summed FIRST, here,
        in this same process (Store.chain_held, from the memo where an id's sum is known), and only then is the
        `contents` question written, with the fence's `info` after it. the copy git then reads is git's own
        choice; whichever it is, git reads it under the tool's own address limit (GIT_LIMIT), so no copy git chooses
        can make the limited and the unlimited run differ (the `info` just before the bytes, 's, is dropped: it
        held nothing git's choice of a copy could not undo)."""
        stop_check()   # each question to the store first asks whether a stop was taken
        if not re.fullmatch(r"[0-9a-f]{%d}" % (2 * self.git.width), oid):
            raise Setup("an object id of no form was asked of the store")
        if command == "contents":
            self.last_base = None
            self.last_sum = self.chain_held(oid) or 0
            self._held(oid, "before")   # V20: no writer during the run; the pack folder as the count found it
        if not self._say(("%s %s\n" % (command, oid)).encode("ascii") +
                         (("info %s\n" % oid).encode("ascii") if command == "contents" else b"")):
            return self._unknown(oid, bound)
        #   THE FENCE: each `contents` question is followed by an `info` question of the same id, so an answer
        #   shorter than its header states runs into the fence's line and is caught at once (V25), never waited on;
        #   its answer is held to the header's and is no question of the chain (the sum is asked once)
        try:
            head = self._head()
        except (OSError, Setup):
            return self._unknown(oid, bound)
        if len(head) == 2 and head[1] == b"missing":
            if command == "contents":   # V11: the fence's own answer read too, so the batch is left at a whole answer
                try:
                    self._line()
                except (OSError, Setup):
                    pass
            if self.counted.get(oid, 0) > 0 and not os.path.lexists(
                    os.path.join(self.git.store_dir, "objects", oid[:2], oid[2:])):
                self._packed_missing(oid, oid)
            raise Setup("object %s is absent from the store: it is not fetched, and no contribution is judged "
                        "on it (V20 d)" % oid)
        if len(head) != 3 or head[0].decode("ascii", "replace") != oid or not head[2].isdigit() or len(head[2]) > 18:
            raise Setup("git cat-file gave a header this tool cannot read at object %s" % oid)
        self._uncounted(oid)
        return head[1].decode("ascii", "replace"), int(head[2])

    def _too_deep(self, oid: str) -> Setup:
        return Setup("object %s: its delta chain is deeper than %d deltas (%d objects, git's own writer's deepest); "
                     "nothing of it is used (the store's packing stops the read; NO ANSWER, no refusal)"
                     % (oid, CHAIN_DEPTH, CHAIN_DEPTH + 1))

    def chain_held(self, oid: str, header_only: bool = False):
        """THE CHAIN SUM: BEFORE
        git is asked for an object's bytes, THIS SAME BATCH is asked, reading no object, `info` of the object and of
        each delta base in turn down to an object stored whole (FORMAT's `%(deltabase)`: a packed entry's header, a
        delta's own size header, a loose object's header; no base is inflated), and the SUM of the sizes of every
        object of that chain, the asked one first, is held to CHAIN_BOUND: over it, the run ends 2, NO ANSWER, with
        one line naming the asked id, the count of objects in the chain, the sum and the bound, and nothing of the
        object is used: never an admission, never a refusal code (the contribution may be valid; the store's packing
        stops the read). An object stored whole is a chain of one. For a read of bytes, a chain deeper than
        CHAIN_DEPTH deltas (CHAIN_DEPTH + 1 objects) stops the walk at the first link past the depth (and is judged
        by the same test on kept sums, giving the exact same line on every road alike); a base the store does not
        hold, or a chain that comes back to an id it passed, ends 2 so too, named. V20 (f): EACH LINK, the asked
        object first, has its copies counted (Store.one_copy) before it is asked anything; more than one copy, or
        a count that cannot be made, ends 2 at that link, NO ANSWER, its own line. THE MEMO OF SUMS: so a kept sum
        is the sum of the only copy; an id's chain sum and count are kept (`sums`, integers) and its base
        (`bases`). Store.start empties all of it, so the walk ENDS at the first id whose
        sum is kept (no stop of the run: each link under it was counted in this git process) and N objects of one copy in one chain cost N questions; the base the walk names for the asked
        object is held to the fence's (Store._fence). Gives the asked object's chain sum; None
        where the asked object itself is absent (the `contents` question gives V20 d's line) or is a loose file the
        batch cannot type (V18: the batch is started again and the `contents` question meets it as before).
        THE CHAIN UNDER A HEADER (V20 f): git takes a delta's kind and size from its chain, so Store.header calls
        this once its `info` names a delta base (with `header_only=True` for header-only questions, and
        `header_only=False` when the caller will read the object's bytes inside its bound), the header's answer KEPT
        FIRST (Store.heads: its size is read here) and POPPED by Store.header where this walk stops the run: every
        link is counted (Store.one_copy) before it is asked anything, and a link in more than one copy ends the run
        2 naming THAT link, the base, never the id asked. A HEADER's QUESTION HAS NO DEPTH TERM: its walk has no
        stop on its count of links and none reading the memo; it ends where a link is met twice (two copies; a chain
        come back) and where another term of the block ends the run. The depth, the sum and the bound are terms of a
        read of bytes, judged by one test on every road alike, whether or not the memo holds a sum."""
        walk, seen, cur, zero = [], set(), oid, "0" * (2 * self.git.width)
        if oid in self.sums:   # the memo's sum is of the only copy (V20 f); the fence holds the base learnt with it
            self.last_base = self.bases.get(oid)
        while cur not in self.sums:   # the walk stops at the first id whose sum the memo holds (one copy, Store.one_copy)
            if cur in seen:
                raise Setup("object %s: its delta chain comes back to %s; nothing of it is used (the store's packing "
                            "stops the read; NO ANSWER, no refusal)" % (oid, cur))
            if not header_only and len(walk) > CHAIN_DEPTH:   # read of bytes: stop at first link past depth (4097th object)
                raise self._too_deep(oid)
            copies = self.one_copy(cur, oid)   # V20 (f): it and every link below it stand in ONE copy, else exit 2 here
            kept = self.bases.get(cur) if cur in self.heads else None   # its one `info`, of its only copy
            if kept is not None:
                size, base = self.heads[cur][1], kept   # one copy has one base: no order of reads can move it
            else:   # ASKED NOW, of the only copy the store holds
                head = None
                if self._say(("info %s\n" % cur).encode("ascii")):
                    try:
                        head = self._head()
                    except (OSError, Setup):
                        head = None
                if head is None or (len(head) == 2 and head[1] == b"missing"):
                    if head is None or os.path.lexists(os.path.join(self.git.store_dir, "objects", cur[:2], cur[2:])):
                        if cur == oid:   # the batch ended at it (V18's unknown type): a loose object, stored whole,
                            self.close()   # whose own read is the tool's (Store._unknown); the batch started again
                            self.start()
                            return None
                        raise Setup("object %s is stored as a delta on %s, which git cannot give: git cannot rebuild "
                                    "it; nothing of it is used (V20 d)" % (oid, cur))
                    if copies > 0:
                        self._packed_missing(cur, oid)
                    if cur == oid:
                        return None   # absent: the `contents` question itself gives V20 (d)'s line, naming it
                    raise Setup("object %s is stored as a delta on %s, which the store does not hold: git cannot "
                                "rebuild it; nothing of it is used (V20 d)" % (oid, cur))
                if len(head) != 3 or head[0].decode("ascii", "replace") != cur or not head[2].isdigit() or \
                        len(head[2]) > 18 or self.based is None:
                    raise Setup("git cat-file gave a header this tool cannot read at object %s" % cur)
                self._uncounted(cur)   # V20: git answered an id; it must hold a counted copy
                size, base = int(head[2]), self.based
                self.bases[cur] = base   # a fact of the id: the id stands in one copy (V20 f, counted above)
                self.heads.setdefault(cur, (head[1].decode("ascii", "replace"), size))
            if cur == oid:
                self.last_base = base   # the base of the copy summed, held to the fence's after the bytes (_fence)
            walk.append((cur, size))
            seen.add(cur)
            if base == zero:
                cur = None
                break
            cur = base
        total, count = self.sums[cur] if cur is not None else (0, 0)
        for c, size in reversed(walk):   # from the bottom up: each a sum of the only copy (V20 f)
            total, count = total + size, count + 1
            self.sums[c] = (total, count)
        if self.figure is not None:   # the walk's memo at its figure: the oldest learnt dropped first (dict order)
            while len(self.sums) > self.figure:
                gone = next(iter(self.sums))
                del self.sums[gone]
                self.counted.pop(gone, None)   # V20 (f): the count goes with the sum; counted again before asked again
        if header_only:   # A HEADER's QUESTION HAS NO DEPTH TERM: no stop on the count of links, none reading
            return total   #   the memo; the depth and the bound are judged below, for a read of bytes alone
        if count > CHAIN_DEPTH + 1:   # ONE test for every road: the count walked now or kept with the memo
            raise self._too_deep(oid)
        if total > CHAIN_BOUND:
            raise Stop("object %s: git rebuilds it through a chain of %d objects (it, its delta bases, down to one "
                       "stored whole) whose sizes sum to %d bytes, over the chain bound of %d bytes; git is not asked "
                       "for it and nothing of it is used. NO ANSWER, not a refusal: the contribution may be valid, "
                       "and the store's packing stops the read" % (oid, count, total, CHAIN_BOUND))
        return total

    def keep_with_memo(self):
        """V20 (f)'s COUNT KEPT WITH THE MEMO: between the commits of a walk (and the ids of a list) the count of an
        id's copies stays only where the memo of sums holds the id, so it has the memo's figure and drop order and
        no figure of its own; every other count goes, and that id is counted again (Store.one_copy) before it is
        asked again."""
        for oid in self.fresh:   # every other count is of an id the memo held at the last forget: it is held
            if oid not in self.sums:   # still, or it left the count when it left the memo (Store.chain_held)
                self.counted.pop(oid, None)
        self.fresh.clear()

    def one_copy(self, oid: str, asked: str = None) -> int:
        """V20 (f), EVERY OBJECT THE RUN READS STANDS IN ONE COPY: BEFORE THE FIRST QUESTION OF ANY KIND PUT TO git
        ABOUT AN ID (Store.header calls this before its `info`, as Store.chain_held does for the asked id and for
        each delta base in turn, so no answer is made from the header of a copy git chose), the copies of `oid` are COUNTED FROM THE STORE's OWN FILES, git asked nothing: its loose
        path, and every pack index of objects/pack (`*.idx`, versions 1 and 2), each READ WHOLE once in a git process
        (Store.start empties it) and held as bytes; in each index the id is found by halving and its equal
        neighbours counted, so AN ID MET TWICE IN ONE INDEX COUNTS TWICE. More than one copy is NO ANSWER: exit 2,
        one line naming the object and each copy (which pack and its entry, or loose), never a refusal, a chain
        line or an answer. Where the count cannot be made (an index of a form this tool does not read, unsorted
        ids, a read that fails, indexes over INDEX_BOUND bytes in all) that is NO ANSWER too, named, never "one copy"
        by default. Gives the count (0: the store holds no copy; V20 d's line is then the caller's)."""
        if self.indexes is None:
            self.indexes = self._read_indexes()
        if isinstance(self.indexes, str):
            raise Stop("object %s: its copies in the store cannot be counted: %s; V20 (f) holds that every object "
                       "the run reads stands in one copy, and never takes one copy by default; nothing of it is "
                       "used. NO ANSWER, not a refusal" % (oid, self.indexes))
        want, w, where = bytes.fromhex(oid), self.git.width, []
        if os.path.lexists(os.path.join(self.git.store_dir, "objects", oid[:2], oid[2:])):
            where.append("loose")
        for name, idx, first, step in self.indexes:
            b = want[0]
            lo = 0 if b == 0 else int.from_bytes(idx[first - 1024 + 4 * (b - 1):first - 1024 + 4 * b], "big")
            hi = int.from_bytes(idx[first - 1024 + 4 * b:first - 1024 + 4 * (b + 1)], "big")
            at, top = (lambda i: idx[first + step * i + step - w:first + step * (i + 1)]), hi
            while lo < hi:
                mid = (lo + hi) // 2
                if at(mid) < want:
                    lo = mid + 1
                else:
                    hi = mid
            n = lo
            while n < top and at(n) == want:   # the equal neighbours: one id twice in one index, two copies
                where.append("pack %s entry %d" % (name[:-4] + ".pack", n))
                n += 1
        if len(where) > 1:
            raise Stop("object %s%s stands in %d copies in the store (%s), counted from its loose path and every "
                       "pack's index read whole, git asked nothing; V20 (f): every object the run reads stands in "
                       "one copy, since git, asked by id, chooses among copies by an order no rule fixes; nothing "
                       "of it is used. NO ANSWER, not a refusal: the store is read once it is packed whole"
                       % (oid, "" if asked in (None, oid) else " (an object git rebuilds %s through)" % asked,
                          len(where), "; ".join(where)))
        self.counted[oid] = len(where)
        if self.figure is not None:
            self.fresh.add(oid)
        return len(where)

    def _read_indexes(self):
        """The pack indexes of objects/pack, each read whole as bytes and held to version 1's or 2's form, its
        fan-out and its ids in order (equal neighbours allowed: Store.one_copy counts them): a list of (name,
        bytes, offset of the first entry, the entry's width). A text naming the cause where any index is not."""
        d, w, out, total = os.path.join(self.git.store_dir, "objects", "pack"), self.git.width, [], 0
        seen = self._listing()
        if seen is None:
            return "objects/pack cannot be listed"
        if self.listing is None:
            self.listing = seen   # V20: held for the whole run (Store._held), never emptied
        elif seen != self.listing:
            return "the pack folder changed during the run (%s)" % self._change(self.listing, seen)
        names = sorted(seen)
        for name in names:
            if not name.endswith(".idx"):
                continue
            try:
                fd = os.open(os.path.join(d, name), os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
            except OSError:
                return "the index %s cannot be opened" % shown(name)
            try:
                st = os.fstat(fd)
                if not stat.S_ISREG(st.st_mode):
                    return "the index %s is no regular file" % shown(name)
                if total + st.st_size > INDEX_BOUND:
                    return "the pack indexes hold more than %d bytes in all (INDEX_BOUND)" % INDEX_BOUND
                total += st.st_size
                with os.fdopen(fd, "rb") as f:
                    fd = None
                    idx = f.read(st.st_size + 1)
            except OSError:
                return "the index %s cannot be read" % shown(name)
            finally:
                if fd is not None:
                    os.close(fd)
            if idx[:4] == b"\377tOc":
                if idx[4:8] != b"\x00\x00\x00\x02":
                    return "the index %s is of a version this tool does not read" % shown(name)
                first, step = 1032, w   # version 2: the ids follow the fan-out
            else:
                first, step = 1024, 4 + w   # version 1: each entry an offset and an id
            if len(idx) < first:
                return "the index %s is shorter than its fan-out" % shown(name)
            fan = [int.from_bytes(idx[first - 1024 + 4 * i:first - 1020 + 4 * i], "big") for i in range(256)]
            n = fan[255]
            if len(idx) < first + n * step or any(fan[i] > fan[i + 1] for i in range(255)):
                return "the index %s is not of git's form (its fan-out or its length)" % shown(name)
            ids = [idx[first + step * i + step - w:first + step * (i + 1)] for i in range(n)]
            if any(ids[i] > ids[i + 1] for i in range(n - 1)) or \
                    any(ids[i][0] != b for b in range(256) for i in range(fan[b - 1] if b else 0, fan[b])):
                return "the index %s does not hold its ids in order under its fan-out" % shown(name)
            out.append((name, idx, first, step))
        if self._listing() != seen:
            return "the pack folder changed while its indexes were read"
        return out

    def _listing(self):
        """The pack folder's listing: each name with its size and its time (lstat), or None where it cannot be listed."""
        d, got = os.path.join(self.git.store_dir, "objects", "pack"), {}
        try:
            for name in (os.listdir(d) if os.path.lexists(d) else []):
                st = os.lstat(os.path.join(d, name))
                got[name] = (st.st_size, st.st_mtime_ns, st.st_ino)
        except OSError:
            return None
        return got

    @staticmethod
    def _change(was: dict, now: dict) -> str:
        parts = ["%s added" % shown(n) for n in sorted(set(now) - set(was))] + \
                ["%s removed" % shown(n) for n in sorted(set(was) - set(now))] + \
                ["%s rewritten" % shown(n) for n in sorted(set(was) & set(now)) if was[n] != now[n]]
        return "; ".join(parts[:4]) + ("; and %d more" % (len(parts) - 4) if len(parts) > 4 else "")

    def _held(self, oid: str, when: str):
        """V20, NO ONE WRITES THE STORE WHILE THE TOOL RUNS, HELD: the pack folder's listing, before and after each
        read of bytes, held equal to the listing the run's first count of copies was taken from; a difference is NO
        ANSWER, exit 2, the line naming the change, and nothing of the object is used."""
        if self.listing is None:
            return
        now = self._listing()
        if now != self.listing:
            raise Stop("object %s: the store's pack folder changed %s its bytes were read (%s); no one writes the "
                       "store while the tool runs (V20), and the copies counted are no longer the store's; nothing "
                       "of it is used. NO ANSWER, not a refusal" % (oid, when,
                       "it cannot be listed" if now is None else self._change(self.listing, now)))

    def _uncounted(self, oid: str):
        """V20 (f): git answered of `oid`; an id whose count found NO copy (the loose path and every index) is NO
        ANSWER, its line naming it, since a copy came that the count did not see; the empty tree alone is answered
        by its hash (git answers it with no file)."""
        if self.counted.get(oid, 1) == 0 and oid != self.git.empty_tree:
            raise Stop("object %s: git answered of it, but the store held no copy of it when its copies were counted "
                       "(its loose path and every pack's index read whole); no one writes the store while the tool "
                       "runs (V20), so a copy came that the count did not see; nothing of it is used. NO ANSWER, "
                       "not a refusal" % oid)

    def _fence(self, oid: str, told, bound=None):
        """The fence's line after an object's contents: the same id, type and size, else ended_inside; and THE BASE
        IT NAMES, of the copy git has just read, held to the base the chain walk summed (Store.last_base): A BACKSTOP
        THAT SHOULD NEVER FIRE, since V20 (f) has held that the object stands in one copy; where they differ the run
        ends 2, NO ANSWER, the line naming both bases, and nothing of the object is used."""
        try:
            ln = self._head()
        except Setup:
            self.ended_inside(oid, bound)
        if ln != ("%s %s %d" % (oid, told[0], told[1])).encode("ascii").split(b" "):
            self.ended_inside(oid, bound)
        self._held(oid, "after")   # V20: no writer during the run, held after the bytes as before them
        if self.last_base is not None and self.based is not None and self.based != self.last_base:
            raise Stop("object %s: git read it as a delta on %s, but the base summed before the read was %s; a "
                       "backstop that should never fire, since the object stands in one copy (V20 f); nothing of "
                       "it is used. NO ANSWER, not a refusal" % (oid, self.based, self.last_base))
        if self.last_sum > DELTA_CACHE_BOUND:
            # WHAT git KEEPS BETWEEN READS INSIDE ITS OWN LIMIT: git keeps the newest base it rebuilt through
            # even over its cache's setting, so after a read whose chain summed past DELTA_CACHE_BOUND the batch is
            # ended and started again (a fresh git, its cache empty, under GIT_LIMIT as every git); so at every read
            # git holds at most the cache's setting from earlier reads, the packs it maps (at most PACK_LIMIT), and
            # the chain it rebuilds (its sum at most CHAIN_BOUND) with each delta's own inflated bytes beside it,
            # which no sum counts: so a chain under the bound can still end git at GIT_LIMIT, NO ANSWER (the text)
            self.last_sum = 0
            self.close()
            self.start()

    def _guarded(self, oid: str, n: int, bound=None):
        """_pieces, where the batch's answer ending inside the object is ended_inside's question."""
        try:
            yield from self._pieces(n)
        except Setup:
            self.ended_inside(oid, bound)

    def ended_inside(self, oid: str, bound=None):
        """The batch's answer ended INSIDE the object `oid` (git stopped where the bytes it holds are not what the
        object's header states, say): the object is read from its loose file and hashed (_unknown), and in every case
        a setup error NAMING THE ID; nothing of it is used (V25)."""
        self._unknown(oid, bound)   # V28: inflated no further than the caller's bound
        raise Setup("object %s: the store's answer for it ended inside the object; nothing of it is used (V25)" % oid)

    def _mismatch(self, oid: str, got: str):
        raise Setup("object %s: the bytes the store gives under that id hash to %s, not to the id asked; nothing of "
                    "it is used (V25)" % (oid, got))

    def _unknown(self, oid: str, bound=None):
        """The batch read ended at `oid`. git's batch ends at an object of a type it does not know (V18: such an
        entry is a line, never a setup error), and at a loose object its own header misstates. The object is then
        read by this tool from its own LOOSE FILE (objects/<2 hex>/<rest>, held a regular file by V20 e and opened
        without following a link), inflated piece by piece and hashed whole (V25): its id must be the one asked and
        its header's size the bytes it holds, else a setup error naming the id. V28 holds over this read as over
        every other: the inflating STOPS at the first piece whose bytes past the header exceed the header's stated
        size, or `bound` (the bound the caller holds for the object; None, the stated size alone), whichever is first,
        with one setup line naming the object and its stated size and saying it holds more; the stream is never
        inflated to its end and its full count is never known or printed. A type outside git's four is given
        back as it is (no check takes it for a blob or a tree, so the entry is refused as an entry) and the batch is
        started again. Anything else is a setup error naming the id."""
        self.close()
        self.one_copy(oid)   # V20 (f): the tool's own read of a loose file takes bytes too
        self._held(oid, "before")
        path = os.path.join(self.git.store_dir, "objects", oid[:2], oid[2:])
        try:
            fd = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
        except OSError:   # the line names what is known, never V25 for an object whose hash never failed
            if oid in self.heads:
                raise Stop("git cat-file ended at object %s while handing its bytes over: the store holds it, packed "
                           "(its header was given: a %s of %d bytes), and this tool reads only a loose file itself, so "
                           "it is not read otherwise; %s" % (oid, shown(self.heads[oid][0]), self.heads[oid][1],
                                                             GIT_STOPPED))
            raise Stop("git cat-file ended at object %s before it gave its header, and the store holds no loose "
                       "file of it that this tool could read instead; %s" % (oid, GIT_STOPPED))
        h, z, st = hashlib.new(self.git.fmt), zlib.decompressobj(), {"head": b"", "size": None, "seen": 0}

        def took(out):   # the inflated bytes as they come: hashed whole, the header read from their start
            h.update(out)
            if st["size"] is not None:
                st["seen"] += len(out)
                past()
                return
            st["head"] += out
            if b"\x00" in st["head"]:
                hdr, rest = st["head"].split(b"\x00", 1)
                m = re.fullmatch(rb"([!-~]{1,64}) ([0-9]{1,18})", hdr)
                if m is None:
                    raise Setup("object %s: its loose file's header cannot be read (V25)" % oid)
                st["kind"], st["size"], st["seen"] = m.group(1), int(m.group(2)), len(rest)
                st["head"] = b""
                past()
            elif len(st["head"]) > 128:
                raise Setup("object %s: its loose file's header cannot be read (V25)" % oid)

        def past():   # V28 IN THE TOOL's OWN READ: checked at every piece, so the stream is never inflated past
            #   the header's stated size, nor past the bound the caller holds for the object, whichever is first
            if st["seen"] > st["size"]:
                raise Setup("object %s: its loose file's header states %d bytes and it holds more: the inflating "
                            "stopped there, the rest unread; nothing of it is used (V25, V28)" % (oid, st["size"]))
            if bound is not None and st["seen"] > bound:
                raise Setup("object %s: its loose file's header states %d bytes and it holds more than the %d bytes "
                            "this read is bound to: the inflating stopped there, the rest unread; nothing of it is "
                            "used (V28)" % (oid, st["size"], bound))

        try:
            with os.fdopen(fd, "rb") as f:
                while not z.eof:
                    data = f.read(self.CHUNK)
                    pending = z.unconsumed_tail + data
                    while pending and not z.eof:
                        took(z.decompress(pending, self.CHUNK))
                        pending = z.unconsumed_tail
                    if not data:
                        break
                took(z.flush())
                trailing = z.unused_data + f.read(1)
        except (OSError, zlib.error):
            raise Setup("object %s: its loose file cannot be read or inflated (V25)" % oid)
        size, seen, kind = st["size"], st["seen"], st.get("kind")
        if trailing:
            raise Setup("object %s: its loose file holds bytes after its object: nothing of it is used (V25)" % oid)
        if size is None or seen != size or not z.eof:
            raise Setup("object %s: its loose file's header states %s bytes and it holds %d: the bytes are not the "
                        "object asked; nothing of it is used (V25)" % (oid, size if size is not None else "no", seen))
        if h.hexdigest() != oid:
            self._mismatch(oid, h.hexdigest())
        self._held(oid, "after")
        if kind in (b"blob", b"tree", b"commit", b"tag"):
            raise Stop("git cat-file ended at object %s, a %s whose loose file this tool read and hashed to its "
                       "id: the object is sound (V25 holds of it); %s" % (oid, kind.decode("ascii"), GIT_STOPPED))
        self.start()
        return "unknown type " + kind.decode("ascii"), size

    def _pack_offset(self, oid: str):
        """(pack_name, offset) of `oid` in self.indexes (v1 or v2, including v2 64-bit offsets), or None."""
        if not isinstance(self.indexes, list):
            return None
        want, w = bytes.fromhex(oid), self.git.width
        for name, idx, first, step in self.indexes:
            b = want[0]
            lo = 0 if b == 0 else int.from_bytes(idx[first - 1024 + 4 * (b - 1):first - 1024 + 4 * b], "big")
            hi = int.from_bytes(idx[first - 1024 + 4 * b:first - 1024 + 4 * (b + 1)], "big")
            at = lambda i: idx[first + step * i + step - w:first + step * (i + 1)]
            while lo < hi:
                mid = (lo + hi) // 2
                if at(mid) < want:
                    lo = mid + 1
                else:
                    hi = mid
            if lo < int.from_bytes(idx[first - 4:first], "big") and at(lo) == want:
                pack_name = name[:-4] + ".pack"
                if first == 1024:   # index version 1: 4-byte offset precedes each hash
                    off = int.from_bytes(idx[first + step * lo:first + step * lo + 4], "big")
                    return pack_name, off
                n_obj = int.from_bytes(idx[first - 4:first], "big")
                off_pos = first + n_obj * (w + 4) + 4 * lo
                if off_pos + 4 > len(idx):
                    return pack_name, None
                u32 = int.from_bytes(idx[off_pos:off_pos + 4], "big")
                if u32 & 0x80000000:
                    large_pos = first + n_obj * (w + 8) + 8 * (u32 & 0x7fffffff)
                    if large_pos + 8 > len(idx):
                        return pack_name, None
                    return pack_name, int.from_bytes(idx[large_pos:large_pos + 8], "big")
                return pack_name, u32
        return None

    def _packed_missing(self, oid: str, asked: str):
        """V20 (d) for an id counted (one_copy == 1) yet git answered `missing`: if it stands in a pack index, read the
        pack entry's header (no inflation) to name an absent delta base truthfully, or say git gave no header though the
        store lists the object in that pack (never claiming a packed object is absent); if no pack index lists it (a
        loose copy removed after its count), return so the caller raises V20 (d)'s absent-object line."""
        first_pack, cur, seen = None, oid, set()
        pack_dir = os.path.join(self.git.store_dir, "objects", "pack")
        w = self.git.width
        for _ in range(CHAIN_DEPTH + 2):
            found = self._pack_offset(cur)
            if found is None:
                break
            pack_name, off = found
            if first_pack is None:
                first_pack = pack_name
            if off is None or off < 12:
                break
            fd = None
            try:
                fd = os.open(os.path.join(pack_dir, pack_name), os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
                st = os.fstat(fd)
                if not stat.S_ISREG(st.st_mode):
                    break
                next_oid = None
                for _ofs in range(CHAIN_DEPTH + 2):
                    if off < 12 or off >= st.st_size:
                        break
                    os.lseek(fd, off, os.SEEK_SET)
                    buf = os.read(fd, 64)
                    if not buf:
                        break
                    c, pos = buf[0], 1
                    otype = (c >> 4) & 7
                    while (c & 0x80) and pos < len(buf) and pos < 12:
                        c = buf[pos]
                        pos += 1
                    if c & 0x80:
                        break
                    if otype == 6:   # OBJ_OFS_DELTA: negative offset in the same pack
                        if pos >= len(buf):
                            break
                        b = buf[pos]
                        pos += 1
                        neg = b & 0x7f
                        while (b & 0x80) and pos < len(buf) and pos < 24:
                            b = buf[pos]
                            pos += 1
                            neg = ((neg + 1) << 7) | (b & 0x7f)
                        if (b & 0x80) or neg <= 0 or neg >= off:
                            break
                        off -= neg
                        continue
                    if otype == 7:   # OBJ_REF_DELTA: base object hash follows header
                        if pos + w > len(buf):
                            break
                        next_oid = buf[pos:pos + w].hex()
                    break
            except OSError:
                break
            finally:
                if fd is not None:
                    os.close(fd)
            if next_oid is None:
                break
            if next_oid in seen or next_oid == cur:
                raise Setup("object %s: its delta chain comes back to %s; nothing of it is used (the store's packing "
                            "stops the read; NO ANSWER, no refusal)" % (asked, next_oid))
            n_base = self.one_copy(next_oid, asked)
            if n_base == 0:
                raise Setup("object %s is stored as a delta on %s, which the store does not hold: git cannot "
                            "rebuild it; nothing of it is used (V20 d)" % (asked, next_oid))
            if os.path.lexists(os.path.join(self.git.store_dir, "objects", next_oid[:2], next_oid[2:])):
                break
            seen.add(cur)
            cur = next_oid
        if first_pack is None:
            return
        raise Setup("git cat-file gave no header for object %s, though the store lists it in pack %s (git cannot "
                    "rebuild or read it); nothing of it is used (V20 d)" % (oid, shown(first_pack)))

    def header(self, oid: str, for_read: bool = False, bound=None):
        """V28: THE SIZE IS ASKED OF THE STORE BEFORE A BYTE IS READ. (type, size) of `oid` from the store's own header
        of it (`info`: a loose object's header inflated alone, a packed object's entry header), no byte of the object
        read. An object the batch cannot answer of (a type git does not know) is asked of its loose file's header
        alone (_loose_header). An absent object is V20 d; a packed object git answers `missing` for (e.g. a delta on
        an absent base) is named truthfully by _packed_missing, never said to be absent itself. V20 (f): ITS COPIES
        ARE COUNTED FIRST (Store.one_copy), before git is asked anything of it, and an id git answers with no counted
        copy is NO ANSWER (_uncounted). THE CHAIN UNDER A HEADER: where the `info` names a delta base (git takes the
        delta's kind from its chain), the answer is KEPT FIRST (Store.heads: the walk reads its size) and POPPED
        where the walk stops the run, and used only once every object of that chain is counted, each before its own
        `info` (Store.chain_held), a base whose sum the memo holds being counted already; a link in more than one
        copy is NO ANSWER, its line naming that link (the base), not the id asked. NO DEPTH TERM for a header-only
        question (`not for_read`, or `bound is not None and size > bound`): its walk has no stop on its count of
        links and ends where a link is met twice or another term ends the run; where the caller will read bytes
        (`for_read` within `bound`), Store.chain_held stops at the first link past CHAIN_DEPTH deltas."""
        if oid in self.heads:
            return self.heads[oid]
        if not re.fullmatch(r"[0-9a-f]{%d}" % (2 * self.git.width), oid):
            raise Setup("an object id of no form was asked of the store")
        copies = self.one_copy(oid)   # V20 (f): THE COPIES ARE COUNTED BEFORE THE FIRST QUESTION put to git about an id
        head = None
        if self._say(("info %s\n" % oid).encode("ascii")):
            try:
                head = self._head()
            except (OSError, Setup):
                head = None
        if head is None or (len(head) == 2 and head[1] == b"missing" and os.path.lexists(
                os.path.join(self.git.store_dir, "objects", oid[:2], oid[2:]))):
            told = self._loose_header(oid)
        elif len(head) == 2 and head[1] == b"missing":
            if copies > 0:
                self._packed_missing(oid, oid)
            raise Setup("object %s is absent from the store: it is not fetched, and no contribution is judged "
                        "on it (V20 d)" % oid)
        elif len(head) != 3 or head[0].decode("ascii", "replace") != oid or not head[2].isdigit() or \
                len(head[2]) > 18:
            raise Setup("git cat-file gave a header this tool cannot read at object %s" % oid)
        else:
            self._uncounted(oid)
            told = (head[1].decode("ascii", "replace"), int(head[2]))
            based = self.based
            if based is not None:   # its delta base learnt with its size, by the same one `info`; used for
                self.bases[oid] = based   # a read only after V20 (f)'s count of it (Store.chain_held)
            if based is not None and based != "0" * (2 * self.git.width) and based not in self.sums:
                # V20 (f), THE CHAIN UNDER A HEADER: the kind and size git gave are its chain's, so every object of
                # the chain is counted before this answer is made or kept; a link in two copies ends 2 naming it
                self.heads[oid] = told
                try:
                    header_only = (not for_read) or (bound is not None and told[1] > bound)
                    self.chain_held(oid, header_only=header_only)
                except BaseException:
                    self.heads.pop(oid, None)
                    raise
        self.heads[oid] = told
        return told

    def _loose_header(self, oid: str):
        """V28: the header of `oid`'s loose file alone, inflated to its first NUL and no further (at most 256 inflated
        bytes: the loop stops past 128, each piece at most what brings the whole to 256), as (type, size); the batch is started again. A type git does not know is given as
        "unknown type X", as _unknown gives it. Anything else is a setup error naming the id."""
        self.close()
        path = os.path.join(self.git.store_dir, "objects", oid[:2], oid[2:])
        try:
            fd = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
        except OSError:
            raise Setup("git cat-file gave no header for object %s, and its loose file cannot be opened; nothing "
                        "of it is used" % oid)
        z, got = zlib.decompressobj(), b""
        try:
            with os.fdopen(fd, "rb") as f:
                while b"\x00" not in got and len(got) <= 128 and not z.eof:
                    data = f.read(256)
                    if not data:
                        break
                    got += z.decompress(data, 256 - len(got))
        except (OSError, zlib.error):
            raise Setup("object %s: its loose file cannot be read or inflated (V25)" % oid)
        m = re.match(rb"([!-~]{1,64}) ([0-9]{1,18})\x00", got)
        if m is None:
            raise Setup("object %s: its loose file's header cannot be read (V25)" % oid)
        self.start()
        kind = m.group(1).decode("ascii")
        return (kind if kind in ("blob", "tree", "commit", "tag") else "unknown type " + kind), int(m.group(2))

    def bounded(self, oid: str, bound, for_read: bool = False):
        """V28: the object's size asked first; over `bound` (None: the store's own object, bounded by nothing) it is
        OverBound and not read."""
        kind, size = self.header(oid, for_read=for_read, bound=bound)
        if bound is not None and size > bound:
            raise OverBound(oid, kind, size, bound)
        return kind, size

    def read(self, oid: str, keep: bool, bound=None):
        """V25: the object `oid` read WHOLE and hashed, (type, size, bytes): the bytes given only where `keep` (else
        None). V28: its size asked of the store first, and over `bound` not read at all (OverBound). V30, THE MEMO
        HOLDS WHAT WAS LEARNT, NEVER BYTES: what the run keeps of an object after its read is its kind and size
        (held by its hash, `told`) and, for a tree, its parsed entries (`parsed`, by the one tree reader); its BYTES
        are held only from this read to the end of the one use that asked them (the caller's), and dropped then.
        No id is read from the store twice: a later read of an id already read gives what was learnt of it, and a
        tree is read through the one tree reader, so its entries are learnt at its one read. A caller that asks the
        bytes of an id an earlier use read without them is a path no row reaches (each use that needs bytes is the
        first read of its id: the five files under the root, where no other read reaches them, the base's ledger,
        planned before its folder is read, and commits and tags, whose header is learnt at their read; in `admit`
        every hash-only read of a blob is put off to Git.settle, after every use of bytes); were one reached,
        the object is read again and hashed again, counted in `rereads`, never answered from a guess."""
        kind, _ = self.bounded(oid, bound, for_read=True)
        if oid in self.told and not keep:
            told = self.told[oid]
            return told[0], told[1], None
        if kind == "tree" and not keep and oid not in self.told:   # V30: a tree's one read learns its entries
            self.stream_tree(oid, self.git.width, lambda e: False, 0)
            told = self.told[oid]
            return told[0], told[1], None
        if oid in self.told:
            self.rereads += 1
        told = self._ask("contents", oid, bound)
        if told[0].startswith("unknown type "):
            self.told[oid] = told
            return told[0], told[1], b""   # hashed from its loose file; its bytes are never used
        h = hashlib.new(self.git.fmt)
        h.update(b"%s %d\x00" % (told[0].encode("ascii"), told[1]))
        kept = []
        try:
            for piece in self._pieces(told[1]):
                h.update(piece)
                if keep:
                    kept.append(piece)
            end = b"".join(self._pieces(1))
        except Setup:
            self.ended_inside(oid, bound)
        if end != b"\n":
            self.ended_inside(oid, bound)
        self._fence(oid, told, bound)
        if h.hexdigest() != oid:
            self._mismatch(oid, h.hexdigest())
        self.told[oid] = told
        return told[0], told[1], (b"".join(kept) if keep else None)

    def stream_tree(self, oid: str, width: int, counted, bound: int, size_bound=None):
        """THE ONE TREE READER (every walk's, L3 and V11): the raw tree object `oid` read ENTRY BY ENTRY from the
        store's answer as it comes, each entry handed to `counted` (True where it is one the change adds), the
        entries kept stopping at the first counted entry past `bound`. Gives (entries, past): entries None where the
        object is no tree or its bytes are no tree; past True where the bound was passed. V25 holds over V22's stop:
        the rest of the object is still READ, piece by piece, ONLY TO BE HASHED (nothing of it parsed or kept), and
        the object is used only once its id is its hash. Where an entry is whole is decided by the object's bytes
        alone, never by how the pipe hands them over, so one object gives one answer on every run. V11: A NAME IS
        JUDGED WHILE IT STREAMS: of a name only its first NAME_BOUND + 1 bytes are held (and of a mode its first
        MODE_KEPT + 1), the rest counted, HASHED WHOLE (V27) and dropped, each entry's name and mode given as
        whole_keyed makes them, so no cut text is ever compared as whole; the bound's test (hold_tree, "long") still holds the entry and
        nothing past the bound is held; each piece is scanned once from where the last scan ended, so the read of
        an entry is linear in its length. V28: the tree's size is asked of the store first; over `size_bound` it is
        OverBound and not read."""
        self.bounded(oid, size_bound, for_read=True)
        if oid in self.told:   # V30: read and hashed once in the run; its learnt entries answer every later walk
            told, got = self.told[oid], self.parsed.get(oid)
            if told[0] != "tree" or got is None or got[0] is None:
                return None, False
            learnt, whole = got
            out, n = [], 0
            for e in learnt:
                out.append(e)
                if counted(e):
                    n += 1
                    if n > bound:
                        return out, True
            if whole:
                return out, False
            self.rereads += 1   # an earlier read stopped at its bound; no row's run asks the rest after it
        kept = None
        told = self._ask("contents", oid, size_bound)
        if told[0].startswith("unknown type "):
            self.told[oid] = told
            return None, False
        h = hashlib.new(self.git.fmt)
        h.update(b"%s %d\x00" % (told[0].encode("ascii"), told[1]))
        out, n, past = [], 0, False
        part, mode, name, length, idb = 0, b"", b"", 0, b""   # part: 0 the mode, 1 the name, 2 the object id
        mlen, nh, mh = 0, hashlib.sha256(), hashlib.sha256()   # V27: every name and mode hashed WHOLE as it streams
        parsing = told[0] == "tree"
        for piece in ([kept] if kept is not None else self._guarded(oid, told[1], size_bound)):
            h.update(piece)
            if past or not parsing:
                continue
            i, size = 0, len(piece)
            while i < size:
                if part == 0:
                    j = piece.find(b" ", i)
                    end = size if j < 0 else j
                    if len(mode) <= MODE_KEPT:
                        mode += piece[i:min(end, i + MODE_KEPT + 1 - len(mode))]
                    mh.update(piece[i:end])
                    mlen += end - i
                    if j < 0:
                        break
                    i, part = j + 1, 1
                elif part == 1:
                    j = piece.find(b"\x00", i)
                    end = size if j < 0 else j
                    if len(name) <= NAME_BOUND:
                        name += piece[i:min(end, i + NAME_BOUND + 1 - len(name))]
                    nh.update(piece[i:end])
                    length += end - i
                    if j < 0:
                        break
                    i, part = j + 1, 2
                else:
                    take = piece[i:i + width - len(idb)]
                    idb += take
                    i += len(take)
                    if len(idb) < width:
                        break
                    e = Entry(whole_keyed(mode, mlen, mh, MODE_KEPT), whole_keyed(name, length, nh, NAME_BOUND),
                              idb.hex(), length, mlen)
                    out.append(e)
                    part, mode, name, length, idb = 0, b"", b"", 0, b""
                    mlen, nh, mh = 0, hashlib.sha256(), hashlib.sha256()
                    if counted(e):
                        n += 1
                        if n > bound:
                            past = True
                            break
        if kept is None:
            if b"".join(self._guarded(oid, 1, size_bound)) != b"\n":
                self.ended_inside(oid, size_bound)
            self._fence(oid, told, size_bound)
        if h.hexdigest() != oid:
            self._mismatch(oid, h.hexdigest())
        self.told[oid] = told
        if told[0] != "tree":
            return None, False
        if past:   # V29: nothing of the tree is kept past the bound's entry
            self.parsed[oid] = (out, False)
            return list(out), True
        whole = out if part == 0 and not mode else None
        self.parsed[oid] = (whole, True)   # V30: what was learnt of the tree, its parsed entries; its bytes dropped
        return (list(whole) if whole is not None else None), False

    def info(self, oid: str):
        """(type, size) AS THE STORE's HEADER GIVES THEM, no byte of the object read (V28: an entry's kind and size are
        asked before the object is opened). Every object the tool then OPENS is read whole and hashed (V25), its
        type and size held by that hash. every blob within KNOW_BOUND that an opened tree names is read ONCE,
        bounded, and hashed (Git.know), under the root in `admit` as everywhere else, so an entry refused by its
        name, its place or its form's bound is read once; in `admit` that read is put off to Git.settle, before any
        line is printed, so a later use of the same id's bytes is its one read. A tree never opened (one equal to
        its twin) is the one class with no hash."""
        return self.told.get(oid) or self.header(oid)

    def contents(self, oid: str, bound=None):
        """(type, the object's raw bytes), held by its hash (V25); over `bound` not read (V28)."""
        kind, _, data = self.read(oid, True, bound)
        return kind, data


class Commit:
    """A raw commit object's header as git reads it (parse_commit, V26): its tree, its parents (the `parent` lines
    straight after the first line, in order; `every_parent` is the same list, since V26 leaves no other `parent`
    line standing), every `author` and `committer` line's bytes after the header's name. A header out of git's form
    is a setup refusal when it is read, and is never kept (no field says otherwise)."""
    __slots__ = ("tree", "parents", "every_parent", "idents", "keys")

    def __init__(self, tree, parents, every_parent, idents, keys=None):
        self.tree, self.parents, self.every_parent, self.idents = tree, parents, every_parent, idents
        self.keys = keys if keys is not None else []   # each identity line's header word (`author`, `committer`)


def header_id(text: bytes, width: int):
    """V26 (a): an id in a commit's or a tag's header, as git reads it: hex digits OF EITHER LETTER CASE, exactly the
    store's own id length, nothing before or after; given back LOWERED, before any use. None where it is not that."""
    if re.fullmatch(rb"[0-9a-fA-F]{%d}" % (2 * width), text) is None:
        return None
    return text.decode("ascii").lower()


HEADER_KINDS = ("commit", "tree", "blob", "tag")   # the kinds a tag's `type` line may name (git's four)
TAG_FLOOR = 24   # V26 e: git 2.43.0's tag reader (parse_tag_buffer) refuses a tag object shorter than the id's hex
#                  length plus this many bytes: `object ` and its line feed, `type ` and the shortest kind with its
#                  line feed (`tag`), `tag ` and its line feed; the kept fixture records that release's reading


def header_lines(data: bytes, what: str, oid: str) -> list:
    """V26 (d, e, f): the header of a raw commit or tag object, as git WRITES it, or a setup refusal naming the
    object: the lines before the EMPTY LINE THAT ENDS THE HEADER, every one of them ended by a line feed inside the
    object. An object that ends before that empty line (no line feed after its last header line, or no empty line
    at all) is refused, and so is a header holding a byte below 0x20 other than the line feeds that end its lines
    (a NUL, a tab, a carriage return: V26 f), named by its line's number."""
    if data.startswith(b"\n"):
        raise RuleStop("%s %s: header line 1 is empty: the object has no header (V26 %s)"
                       % (what, oid, "d" if what == "commit" else "e"), "V26 (d)" if what == "commit" else "V26 (e)")
    end = data.find(b"\n\n")
    if end < 0:
        n = data.count(b"\n") + (0 if data.endswith(b"\n") else 1)
        raise RuleStop("%s %s: the object ends inside its header (after line %d), before the empty line that ends "
                       "it%s: the shape git's commit and tag writers give a header ends in that line, and the tool "
                       "reads no object without it (V26 %s)"
                       % (what, oid, n, "" if data.endswith(b"\n") else ", its last line ended by no line feed",
                          "d" if what == "commit" else "e"), "V26 (d)" if what == "commit" else "V26 (e)")
    head = data[:end].split(b"\n")
    for n, ln in enumerate(head, 1):
        bad = [c for c in ln if c < 0x20]
        if bad and bad[0] == 0x1b:   # V26 f's third named near-miss: an identity git writes in ISO-2022-JP
            raise RuleStop("%s %s: header line %d holds the control byte 0x1b, the escape byte an identity written "
                           "in ISO-2022-JP carries: no byte below 0x20 but the line feeds that end its lines stands in "
                           "a header (V26 f, refused by choice); commit again with an identity in UTF-8"
                           % (what, oid, n), "V26 (f)")
        if bad:
            raise RuleStop("%s %s: header line %d holds the control byte 0x%02x: no byte below 0x20 but the line "
                           "feeds that end its lines stands in a header (V26 f)" % (what, oid, n, bad[0]), "V26 (f)")
    return head


def parse_commit(data: bytes, width: int, oid: str = "?") -> Commit:
    """V26: A COMMIT HAS GIT's WRITTEN SHAPE OR IT STOPS THE RUN; NO HEADER LINE IS PASSED OVER. The header
    (header_lines: every line ended by a line feed inside the object, then the empty line that ends it; no control
    byte) is, in this order and nothing between: ONE `tree <id>` line; zero or more `parent <id>` lines; ONE `author`
    line; ONE `committer` line; then any further header lines (a line led by a space continues the one before it).
    Each id is hex of either letter case, of the store's own id length, LOWERED before any use (header_id). A
    commit that lacks any of those lines, holds them out of that order or with anything between, or holds a further
    line that begins `tree ` or `parent `, is a setup refusal (exit 2) naming the commit, the line's number and what
    is missing or wrong. So the tool never reads fewer parents than git does (`authored`'s range is never smaller
    than git's), reads no commit git reads not at all, and never refuses a contribution for the letter case of an id
    in a header. The `author` and `committer` lines are kept as written, and every further `committer` line too.
    UNDER V26 (d) AS SAID EXACTLY AT 19:50:57Z: a SECOND `author` line, wherever it stands, breaks (d)'s order and
    is a setup refusal (exit 2), as a `committer` line before the author's is; a FURTHER `committer` line after the
    first is one of (d)'s further header lines, so the commit is read and every author and committer line it holds
    is judged (the loud side), in `authored` and `whose` alike. UNDER V18 AND V26, AS REVISED AT
    17:36:10Z: more than one space after the `author ` or `committer ` keyword is of git's written shape (V26 d)
    and no control byte (V26 f), so it does not stop the run; the name field is trimmed at both its ends
    (ident_parts) and matched whole, in `authored`, `admit` and `whose` alike, this one code path."""
    head = header_lines(data, "commit", oid)

    def stop(n: int, why: str, mark: str = "d"):
        # the rule's mark (W2, D2): (b) a line that begins `tree ` or `parent ` not taken in its place, or an id off
        #   its form; (d) the author and committer lines missing, out of their order, or the author line twice
        raise RuleStop("commit %s: header line %d %s: git reads this header otherwise or not at all, or writes none of "
                       "its shape, and the tool does not pass a header line over (V26 %s)" % (oid, n, why, mark),
                       "V26 (%s)" % mark)

    if not head[0].startswith(b"tree "):
        stop(1, "is no `tree` line (a commit's first line is its tree)", "b")
    tree = header_id(head[0][5:], width)
    if tree is None:
        stop(1, "holds no id of %d hex digits (either letter case)" % (2 * width), "b")
    parents, idents, keys, i = [], [], [], 1
    while i < len(head) and head[i].startswith(b"parent "):
        q = header_id(head[i][7:], width)
        if q is None:
            stop(i + 1, "is a `parent` line holding no id of %d hex digits (either letter case)" % (2 * width), "b")
        parents.append(q)
        i += 1
    for key in (b"author ", b"committer "):
        if i >= len(head):
            stop(i + 1, "is missing: the header ends with no `%s` line where git writes it" % key.decode().strip())
        if head[i].startswith(b"tree "):   # V26 (b): a second `tree` line, before the identity lines
            stop(i + 1, "is a second `tree` line", "b")
        if head[i].startswith(b"parent "):   # V26 (b): a `parent` line after a line that is neither
            stop(i + 1, "is a `parent` line after a line that is neither `tree` nor `parent`", "b")
        if not head[i].startswith(key):
            stop(i + 1, "is no `%s` line, where git writes it (after the tree and parent lines, the author, then "
                        "the committer)" % key.decode().strip())
        idents.append(head[i][len(key):])
        keys.append(key.decode("ascii").strip())
        i += 1
    for n in range(i, len(head)):
        ln = head[n]
        if ln.startswith(b"tree "):
            stop(n + 1, "is a second `tree` line", "b")
        if ln.startswith(b"parent "):
            stop(n + 1, "is a `parent` line after a line that is neither `tree` nor `parent`", "b")
        if ln.startswith(b"author "):   # V26 (d), said exactly at 19:50:57Z: ONE `author` line
            stop(n + 1, "is a second `author` line (a header holds ONE `author` line, before its `committer` line)")
        if ln.startswith(b"committer "):   # a further committer line: read, and judged as the first is
            idents.append(ln[len(b"committer "):])
            keys.append("committer")
    return Commit(tree, parents, parents, idents, keys)


def parse_tag(data: bytes, width: int, oid: str):
    """V26 (e) for a TAG: it has git's written shape or it stops the run. The header (header_lines: each line ended
    by a line feed, then the empty line; no control byte) is ONE `object <id>` line (hex of either letter case, the
    store's id length, LOWERED), ONE `type <kind>` line (one of git's four kinds), ONE `tag <name>` line, in that
    order, then any further header lines; a further line that begins `object ` is refused. Gives (id, kind): the
    caller holds the kind to the object it finds and hashes at that id (Git.held_header, V26 g). THE FLOOR (V26 e):
    a tag object shorter than the id's hex length plus 24 bytes is refused before its header is read: git 2.43.0's
    tag reader returns an error for any tag below that length (see TAG_FLOOR)."""
    if len(data) < 2 * width + TAG_FLOOR:
        raise Setup("tag %s: the object is %d bytes, under git's floor for a tag of %d (the id's %d hex digits and "
                    "%d): git 2.43.0's tag reader refuses any tag shorter, so git peels it to nothing and the tool "
                    "reads it not at all (V26 e)" % (oid, len(data), 2 * width + TAG_FLOOR, 2 * width, TAG_FLOOR))
    head = header_lines(data, "tag", oid)

    def stop(n: int, why: str):
        raise Setup("tag %s: header line %d %s: git reads this header otherwise or not at all, or writes none of its "
                    "shape, and the tool does not pass a header line over (V26 b, e)" % (oid, n, why))

    if not head[0].startswith(b"object "):
        stop(1, "is no `object` line (a tag's first line is the object it names)")
    target = header_id(head[0][7:], width)
    if target is None:
        stop(1, "holds no id of %d hex digits (either letter case)" % (2 * width))
    if len(head) < 2:
        stop(2, "is missing: the header ends with no `type` line")
    kind = head[1][5:].decode("ascii", "replace") if head[1].startswith(b"type ") else None
    if kind not in HEADER_KINDS:
        stop(2, "is no `type` line naming one of git's kinds (%s)" % ", ".join(HEADER_KINDS))
    if len(head) < 3:
        stop(3, "is missing: the header ends with no `tag` line")
    if not head[2].startswith(b"tag "):
        stop(3, "is no `tag` line, where git writes it (after the object and type lines)")
    for n in range(3, len(head)):
        if head[n].startswith(b"object "):
            stop(n + 1, "is a second `object` line")
    return target, kind


class Learnt:
    """V30, THE MEMO HOLDS WHAT WAS LEARNT, NEVER BYTES: of a commit or a tag at its one read, its header as
    parse_commit or parse_tag reads it (or the setup refusal that reading gave, said again at every use) and of a
    commit's message only what a later use asks, judged of the WHOLE message at this read: whether it begins with the
    claim's twenty bytes (`claims`), and the commit an undo's message names, or None (`named`, V34 (b)). No part of
    the message is kept, so no cut text is ever compared (V27). The object's bytes are not kept."""

    def __init__(self, kind: str, data: bytes, width: int, oid: str):
        self.kind, self.parsed, self.fault = kind, None, None
        try:
            if kind == "commit":
                self.parsed = parse_commit(data, width, oid)
            elif kind == "tag":
                self.parsed = parse_tag(data, width, oid)
        except Setup as e:
            self.fault = e
        i = data.find(b"\n\n")
        message = data[i + 2:] if i >= 0 else b""
        self.claims, self.named = message.startswith(UNDO_PREFIX), undo_named(width, message)

    def header(self):
        if self.fault is not None:
            raise self.fault
        return self.parsed


def hold_header(data, kind: str, width: int, oid: str, kind_of, data_of=None, shaped=None):
    """V26 a to g: a commit's or a tag's raw bytes read as git reads them, AND THE KIND OF EVERY OBJECT A HEADER LINE
    NAMES (g): a commit's `tree` line (line 1) a tree, each `parent` line (lines 2 on) a commit, a tag's `object`
    line (line 1) the kind its `type` line says; `kind_of(id)` gives the kind of the object at an id (the store's,
    read and hashed, in admit and authored by Git.held_header; the fixture's recorded objects in `headers`). Else a
    setup refusal naming the object and the line. The one reading of a header for every mode.
    V26 g GAINS: EACH `parent` NAMES A COMMIT OF GIT's WRITTEN SHAPE. Where `data_of(id)` gives a commit's raw
    bytes (the store's, hashed, in admit and authored; the fixture's in `headers`), every parent's own header is held
    by THIS SAME FUNCTION, (d) to (g): its shape, its control bytes and the kinds of the objects it names (one step:
    a parent's parents are held by kind, not read). A parent git cannot parse stops the run, the line naming the
    commit, the header line and the parent. AN ABSENT OBJECT a header line names is exit 2 naming the id AND the
    object that names it, with its line (V20 d).
    V30 OF HOLDING: what was learnt of an object is held once, ITS HOLDING AMONG IT. In one header each
    (object, kind) is asked once (a commit naming one parent by N lines asks it once, the line of its first naming
    said in any refusal); a parent commit whose own header was held (its shape, its control bytes, its kinds) is put
    in `shaped` (the run's memo by id, Git.shaped; one per call in `headers`) and is never held again in the run. So
    the time of a header is linear in its lines, whatever they name."""
    shaped = set() if shaped is None else shaped
    if kind == "commit":
        c = data.header() if isinstance(data, Learnt) else parse_commit(data, width, oid)
        asked = [(1, "tree", c.tree)] + [(n, "commit", q) for n, q in enumerate(c.parents, 2)]
        parsed = c
    else:
        target, named = data.header() if isinstance(data, Learnt) else parse_tag(data, width, oid)
        asked, parsed = [(1, named, target)], (target, named)
    asked_once = set()
    for n, want, ref in asked:
        if (want, ref) in asked_once:
            continue   # V30: this object was asked this kind at an earlier line of this header, and held
        asked_once.add((want, ref))
        try:
            found = kind_of(ref)
        except Stop:
            raise   # said as it is
        except Setup as e:
            raise Setup("%s %s: header line %d names %s, which the store cannot give: %s" % (kind, oid, n, ref, e))
        if found == want == "commit" and data_of is not None and ref not in shaped:
            try:
                hold_header(data_of(ref), "commit", width, ref, kind_of)
                shaped.add(ref)   # V30: this parent's header is held once in the run
            except Stop:
                raise   # a parent over the commit's bound is its size's line, never "no commit of git's shape"
            except Setup as e:
                raise Setup("%s %s: header line %d names the parent %s, which is no commit of git's written shape "
                            "(V26 g): %s" % (kind, oid, n, ref, e))
        if found != want:
            raise Setup("%s %s: header line %d names %s, %s, where git asks %s %s there: the kind is part of the "
                        "header's shape, and the tool reads no header naming an object of another kind (V26 g)"
                        % (kind, oid, n, ref, "an object of no kind it knows" if found is None else
                           "a %s" % shown(found), "an" if want[0] in "aeiou" else "a", want))
    return parsed


def ident_parts(rest: bytes):
    """An `author` or `committer` line's NAME and EMAIL from its raw bytes `NAME <EMAIL> TIME ZONE`: the name the bytes
    before the first `<`, spaces, tabs, carriage returns and line feeds at its ends dropped (V18 by its model: git's
    own name field is trimmed of what git's isspace holds, `git log --format=%an` shows it so); the email the
    bytes from there to the first `>` after it. A line of no `<` or `>` gives its whole bytes as the name and no
    email."""
    lt = rest.find(b"<")
    gt = rest.find(b">", lt + 1) if lt >= 0 else -1
    if lt < 0 or gt < 0:
        return rest.strip(GIT_SPACE), None
    return rest[:lt].strip(GIT_SPACE), rest[lt + 1:gt]


REV_OPERATORS = ("~", "^", "@", ":", "..")
#   V24 (a): the ancestry, range, peel and path operators; a revision holding any is a setup refusal before any object
#   is read, so no parent, ancestry or reachability question is ever put to git


def rev_form(rev: str, what: str) -> str:
    """V24 (a): the text of a revision held BEFORE ANY CALL (and
    before the store is opened at all), the tool deciding WHICH OF TWO THINGS it is BY THE TEXT ALONE: "id" for a full
    object id (exactly 40 or 64 hex digits, of either letter case and LOWERED before any use, V26 a; held to the
    store's format's length once it is read), "ref" for
    a ref's FULL name (it begins `refs/` and is a well-formed ref name, ref_well_formed), confirmed later by ONE call
    that reads refs (Git.resolve). ANYTHING ELSE IS A SETUP REFUSAL naming the revision, exit 2, nothing at --out: a
    short id, a bare branch name, HEAD, a path of the store (`info/refs`, `logs/HEAD`, `config`, `packed-refs`), a
    name holding any operator of REV_OPERATORS. No caller's text is handed to a resolver that reads a file of the store
    by that text."""
    if not rev or rev.startswith("-") or any(not (" " < c <= "~") for c in rev):
        raise Setup("%s is not a commit's name of its form" % what)
    for op in REV_OPERATORS:
        if op in rev:
            raise Setup("%s %s holds %s: a revision is a full object id or a ref's full name, and no ancestry, "
                        "range, peel or path operator (~ ^ @ : ..) is read (V24 a)" % (what, shown(rev), op))
    if re.fullmatch(r"[0-9a-fA-F]{40}|[0-9a-fA-F]{64}", rev):
        return "id"   # V26 (a): a full id of either letter case, lowered before any use
    if not (rev.startswith("refs/") and ref_well_formed(rev)):
        raise Setup("%s %s is neither a full object id (40 or 64 hex digits, the store's format's length) "
                    "nor a ref's full name beginning refs/: a short id, a bare branch name, HEAD and a path of the "
                    "store are refused before any call (V24 a)" % (what, shown(rev)))
    return "ref"


def ref_well_formed(name: str) -> bool:
    """git's own rules for a ref's name (check-ref-format), held by the text alone: no part empty, beginning with
    `.` or ending with `.lock`; no `..`, `@{`, space, control byte, `~ ^ : ? * [` or backslash; not `@`; not ending in
    `/` or `.`."""
    if name == "@" or name.endswith(("/", ".")) or "//" in name or ".." in name or "@{" in name:
        return False
    if any(c in name for c in "~^:?*[\\") or any(not (" " < c <= "~") for c in name):
        return False
    return all(part and not part.startswith(".") and not part.endswith(".lock") for part in name.split("/"))


CONFIG_BOUND = 1 << 20   # V20: the most of a store's config file the tool reads itself (a longer one is refused)
INCLUDE_SECTION = rb"\[[ \t]*(include|includeif)(?![A-Za-z0-9-])"   # V20: a section's opening, any case; after the
#   name any byte that cannot be a byte of a section's name (git's own: letters, digits, `-`), so a blank of any kind
#   (space, TAB, carriage return), a quote, a dot, the closing bracket or the file's end; the tool's OWN check, held
#   beside git's own parser's answer (Git.outside_config), either refusing


INCLUDE_LINE = ("the store's config includes another configuration file (an include or includeIf section of its "
                "config or config.worktree): configuration from outside the store, refused before any git call, so "
                "the file it names is never opened and what it holds cannot change this line (V20)")
SHAPED_LINE = ("the store's config holds text shaped like the opening of an include or includeIf section, which git's "
               "own parser does not read as one (in a comment, a value or elsewhere): the tool's own byte check "
               "refuses such text, before any git call in the store, and no section is guessed away (V20)")


def no_include(store: str):
    """V20, BEFORE THE FIRST git CALL IN THE STORE: the store's `config` and `config.worktree` are read by the tool
    itself, as bytes (no link followed, at most CONFIG_BOUND bytes), and a section whose name is `include` or
    `includeIf` in any letter case (`[include]`, `[includeIf "..."]`, `[includeif.<condition>]`, a subsection or none,
    blanks after the bracket, any byte after the name that no section name holds: a carriage return or a TAB among
    them) is found here and refused by shaped_include, AFTER git's own parser (Git.outside_config) has found no
    include: TWO GUARDS, TWO LINES, EACH TRUE. A store git's parser reads as including a file is refused by
    that parser's answer, INCLUDE_LINE; text that only has an include section's SHAPE (in a comment, inside a value)
    is refused by this byte check with its OWN line, SHAPED_LINE, which says the config holds such text and never
    that the store includes a file. No section is guessed away. Returns each file that stands with its bytes."""
    held = []
    for name in ("config", "config.worktree"):
        f = os.path.join(store, name)
        try:
            fd = os.open(f, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_NONBLOCK", 0))
        except FileNotFoundError:
            continue
        except OSError as e:
            raise Setup("the store's %s cannot be read by the tool (%s) (V20)" % (name, e.strerror))
        try:
            if not stat.S_ISREG(os.fstat(fd).st_mode):
                raise Setup("the store's %s is no regular file (V20)" % name)
            got, data = b"", True
            while data and len(got) <= CONFIG_BOUND:
                data = os.read(fd, CONFIG_BOUND + 1 - len(got))
                got += data
        finally:
            os.close(fd)
        if len(got) > CONFIG_BOUND:
            raise Setup("the store's %s is over %d bytes: not read further (V20)" % (name, CONFIG_BOUND))
        held.append((f, got))
    return held


def shaped_include(held: list):
    """V20's SECOND GUARD: after git's own parser outside the store found no include, the bytes no_include read
    are held to INCLUDE_SECTION; text shaped like an include section is refused with its own line, SHAPED_LINE."""
    for _, got in held:
        if re.search(INCLUDE_SECTION, got, re.IGNORECASE):
            raise Setup(SHAPED_LINE)


def include_key(key: bytes) -> bool:
    """V20: a key of git's own listing that names another configuration file: `include.path`, `include.<x>.path`,
    `includeIf.<condition>.path`, in any letter case (git lowers a section's name and the key's last part)."""
    key = key.lower()
    return key.endswith(b".path") and (key == b"include.path" or key.startswith((b"include.", b"includeif.")))


class Git:
    """git with -C on the repository, its replace refs, system and user configuration shut out, an empty home. One
    plumbing call confirms a ref's full name and gives its id (`show-ref --verify`); every other question is a raw
    object read (Store)."""

    def __init__(self, repo: str, home: str):
        self.repo, self.home = repo, home
        self.env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": home, "XDG_CONFIG_HOME": home,
                    "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": os.devnull, "GIT_ATTR_NOSYSTEM": "1",
                    "GIT_NO_REPLACE_OBJECTS": "1", "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0",
                    "GIT_ASKPASS": "", "SSH_ASKPASS": "", "GIT_PROTOCOL_FROM_USER": "0", "LC_ALL": "C",
                    "GIT_CEILING_DIRECTORIES": os.path.dirname(os.path.realpath(repo))}
        for var in UNSET_FOR_GIT:   # V20 (e): unset by the tool for every git call, not trusted to be absent
            self.env.pop(var, None)
        #   V20: replace objects off (the flag and the variable), lazy fetching off where the host's git knows
        #   GIT_NO_LAZY_FETCH (a git that does not ignores it, and the store check below is then the hold), no prompt
        #   and no program to ask with, no system, user or home configuration; no other variable of the caller's
        #   environment reaches git (GIT_DIR, GIT_OBJECT_DIRECTORY, GIT_ALTERNATE_OBJECT_DIRECTORIES,
        #   GIT_CONFIG_PARAMETERS and the like among them).
        self.trees, self.commits, self.hollow = {}, {}, {}
        self.known, self.headers = {}, {}   # V30: by id, what was learnt of an object (kind, size; a header's bytes)
        self.top_only = set()   # top trees read for `authored` with only the root's entry asked (Git.tree, top)
        self.fmt, self.width = "sha1", 20   # V25: the store's object format, read once by hold_store
        self.planned = set()   # V30: blobs whose one read is a later use's (Git.plan)
        self.defer = False   # V30: set by `admit`: Git.know's hash-only reads wait until every use is planned
        self.ledger = None   # V30: admit's base ledger (Ledger), read once by its first use
        self.pending = {}   # V30: id -> the bound of the hash-only read Git.know put off (Git.settle)
        self.shaped = set()   # V30 OF HOLDING: the commits whose header was HELD (shape and kinds), by id
        self.line_bound = {}   # V25 with L4: a judged commit's `tree` line bound by V28 at its place (admit's head)
        self.store_dir = None
        self.store = None

    def argv(self, args: list) -> list:
        """Every git call this tool makes: replace objects off, and V24 (c) the commit-graph off and the
        multi-pack index off (no derived file of the store answers a question: the second hold, V24 (b) and V25
        being the first), beside V20's environment; git's delta base cache bounded at DELTA_CACHE_BOUND
        (`core.deltaBaseCacheLimit`), at most the chain bound, on the call's own command line."""
        return ["git", "--no-replace-objects", "-c", "core.commitGraph=false", "-c", "core.multiPackIndex=false",
                "-c", "core.deltaBaseCacheLimit=%d" % DELTA_CACHE_BOUND, "-c", "core.packedGitWindowSize=%d" % PACK_WINDOW,
                "-c", "core.packedGitLimit=%d" % PACK_LIMIT, "-C", self.repo, *args]

    def close(self):
        if self.store is not None:
            self.store.close()

    def forget(self):
        """`whose --walk`, term (3) with V30: what the run learnt of the commit
        just answered is dropped before the next is read (the commit's header, its kind and size, its parsed trees,
        each id's `info`), EXCEPT THE MEMO OF CHAIN SUMS (Store.sums: an integer and a count by id, never bytes),
        which is KEPT across the commits of the walk and BOUNDED at MEMO_FIGURE ids, the oldest learnt dropped
        first (Store.chain_held). So the walk's memory has a figure that is not the count of commits, and a line
        stored as one delta chain asks each member its info AT MOST TWICE while the memo holds it (the ruling of
        01:33:17Z: once in the chain's question, once more as the commit read next; the memo is not widened to
        hold a commit's own size and kind): linear in the count. When the walk learns MORE IDS THAN THE FIGURE, an
        id dropped at it is asked again when a later chain reaches it (within a constant of the figure)."""
        self.headers.clear()
        self.commits.clear()
        self.known.clear()
        self.shaped.clear()
        if self.store is not None:
            self.store.figure = MEMO_FIGURE
            for memo in (self.store.told, self.store.heads, self.store.parsed, self.store.bases):
                memo.clear()
            self.store.keep_with_memo()   # V20 (f)'s count: kept with the memo of sums alone, nothing else of it

    def objects(self) -> Store:
        """The one object reader. THE STORE IS FIRST READ HERE, on the first call; nothing stands at `--out` (THE
        OUTPUT CLASS) and nothing is written there before the run's end."""
        if self.store is None:
            if not self.whole:
                raise Setup("no object is read before the store is held whole (V20)")
            self.store = Store(self)
        return self.store

    whole = False

    def hold_store(self):
        """V20: THE STORE IS READ AS IT STANDS. Before any object is read, a store is refused, a setup error naming
        the cause, where any of these holds: (a) a promisor remote, `extensions.partialclone`, a remote's partial
        clone filter or a promisor pack (objects would be fetched from elsewhere and written into the store); (b) an
        alternates file (objects/info/alternates or objects/info/http-alternates) (objects would be read from
        another store, a path outside this one; the caller's alternate variables are unset, V20 e); (c) a
        grafts file (info/grafts) or a shallow file (the store would answer a parent question with other parents
        than the commit objects hold). Also refused: a configuration of the store that includes another file
        (`include.path`, `includeIf.<condition>.path`): that is configuration read from outside the store, which
        could name a program or a remote. The answer is read from the store's own files: its git folder and its
        common folder (two `rev-parse` questions, no object read) and their configuration files read by
        `git config --file FILE --no-includes --list --null` (which keeps that call's own answer to FILE's lines; git
        itself, setting up in the store, reads the store's configuration WITH its includes, whatever `--no-includes`
        says of FILE). So an include is held FIRST, before the first git call that sets up in the store, twice: by
        git's own parser asked from outside the store (outside_config, INCLUDE_LINE) and then by the tool's own byte
        check (shaped_include, SHAPED_LINE: text of an include section's shape that git does not read as one)."""
        own = self.one_real_folder()   # V20 (e), before any git call
        held = no_include(own)   # V20: the tool's own bounded read of config and config.worktree, before any git call
        self.outside_config([f for f, _ in held])   # V20, THE CLASS: git's own parser asked OUTSIDE the store,
        #   before any git call that sets up in it; an include key in its answer is INCLUDE_LINE
        shaped_include(held)   # the second guard: text shaped like an include section, SHAPED_LINE
        dirs = self.run(["rev-parse", "--absolute-git-dir", "--git-common-dir"], "the store's folders").split(b"\n")
        if len(dirs) < 2 or not dirs[0] or not dirs[1]:
            raise Setup("git rev-parse did not name the store's folders")
        gitdir = os.fsdecode(dirs[0])
        common = os.path.join(self.repo, os.fsdecode(dirs[1]))   # git names it from the folder it runs in (-C)
        here = list(dict.fromkeys((os.path.realpath(gitdir), os.path.realpath(common))))
        if here != [own]:   # V20 (e): git names the folder the tool held, and no common folder of another place
            raise Setup("git names the store's folder as %s, not the folder --repo holds: the store is not one real "
                        "folder (V20 e)" % shown(" and ".join(here)))
        formats = []
        for d in here:
            for name in ("config", "config.worktree"):
                f = os.path.join(d, name)
                if not os.path.lexists(f):
                    continue
                out = self.run(["config", "--file", f, "--no-includes", "--list", "--null"],
                               "the store's %s" % name)
                for item in out.split(b"\0"):
                    key, _, value = item.partition(b"\n")
                    key = key.lower()
                    if key == b"extensions.objectformat" and name == "config" and d == here[0]:
                        formats.append(value.strip().lower())
                    if key == b"extensions.partialclone":
                        raise Setup("the store's %s sets extensions.partialclone: a partial clone (V20 a)" % name)
                    if key.startswith(b"remote.") and key.endswith(b".promisor") and \
                            value.strip().lower() not in (b"false", b"no", b"off", b"0"):
                        raise Setup("the store's %s names a promisor remote: a partial clone (V20 a)" % name)
                    if key.startswith(b"remote.") and key.endswith(b".partialclonefilter"):
                        raise Setup("the store's %s names a partial clone filter: a partial clone (V20 a)" % name)
                    if include_key(key):   # a third hold, after the two before any git call: the same line
                        raise Setup(INCLUDE_LINE)
        for d in here:
            for rel, why in (("objects/info/alternates", "an alternates file (V20 b): objects would be read from "
                                                         "another store"),
                             ("objects/info/http-alternates", "an alternates file (V20 b): objects would be read from "
                                                              "another store"),
                             ("info/grafts", "a grafts file (V20 c): parents other than the commits hold"),
                             ("shallow", "a shallow file (V20 c): parents other than the commits hold")):
                if os.path.lexists(os.path.join(d, rel)):
                    raise Setup("the store holds %s: %s" % (rel, why))
            pack = os.path.join(d, "objects", "pack")
            try:
                promisor = [n for n in os.listdir(pack) if n.endswith(".promisor")]
            except OSError:
                promisor = []
            if promisor:
                raise Setup("the store holds a promisor pack (objects/pack/%s): a partial clone (V20 a)"
                            % shown(promisor[0]))
        # V25: THE STORE's OBJECT FORMAT, read once (its config's extensions.objectformat; none written is sha1, as
        # git reads it) and stated in the report; a format this tool does not hash is a setup error
        fmt = formats[-1] if formats else b"sha1"
        if fmt not in HASH_WIDTH:
            raise Setup("the store's object format %s is none this tool hashes (%s) (V25)"
                        % (shown(fmt), ", ".join(sorted(f.decode("ascii") for f in HASH_WIDTH))))
        self.fmt, self.width = fmt.decode("ascii"), HASH_WIDTH[fmt]
        self.empty_tree = hashlib.new(self.fmt, b"tree 0\x00").hexdigest()   # V17: the empty tree's id
        self.store_dir = own
        self.whole = True

    def outside_config(self, files: list):
        """V20, THE INCLUDE CLOSED AS A CLASS: before ANY git call that sets up in the store, each of the store's
        `config` and `config.worktree` (the files no_include held: real files, no link, at most CONFIG_BOUND bytes)
        is given to git's OWN configuration parser from OUTSIDE the store: `git config --file FILE --no-includes
        --list --null`, run with no `-C`, its working folder the tool's own empty home, git's search for a
        repository stopped at that home (Git.run with `outside`). So git sets up in no repository, reads no
        configuration of the store's but FILE, follows no include of FILE's, and reads nothing outside FILE (system
        and user configuration are shut out for every call, V20 e). Any key of its answer that names another file
        (include_key: `include.path`, `include.<x>.path`, `includeIf.<condition>.path`, any letter case) is
        refused, INCLUDE_LINE, exit 2, whatever spelling git took for the section's opening; so the file it names
        is never opened by any process of the run. A FILE git cannot parse is a setup error naming that call, exit
        2, also before any git call in the store."""
        for f in files:
            name = os.path.basename(f)
            out = self.run(["config", "--file", f, "--no-includes", "--list", "--null"],
                           "the store's %s, asked outside the store" % name, outside=True)
            for item in out.split(b"\0"):
                if include_key(item.partition(b"\n")[0]):
                    raise Setup(INCLUDE_LINE)

    def one_real_folder(self) -> str:
        """V20 (e): THE STORE IS ONE REAL FOLDER, asked of the file system alone (lstat, never following a link),
        before any git call and any object read. `--repo` is a real folder (no link) holding the repository itself:
        either a `.git` FOLDER (a real folder, no link) or, where no `.git` stands, the store itself (a bare store).
        A `.git` FILE (a linked worktree's or a submodule's `gitdir:` pointing elsewhere) or a `.git` link is
        refused. The store holds no `commondir` file (a store whose objects and refs are another folder's). Its
        `objects` folder, and its `pack` and `info` folders where they stand, are real folders, no link. Then EVERY
        FILE AND FOLDER OF THE STORE THAT GIT's READS FOR THIS TOOL's CALLS PASS THROUGH is held: every entry at the
        store's top (HEAD, config, config.worktree, packed-refs, shallow, any file a revision's text could name
        there, and the folders themselves), and every entry beneath the folders of STORE_WALKED (objects, refs,
        logs, info, worktrees, reftable), walked whole without following any link: each a real folder or a regular
        file; a link, a device, a pipe or a socket is refused, one line naming it, and nothing is read through it.
        Gives the store's folder (its real path)."""
        repo = self.repo.rstrip(os.sep) or os.sep
        try:
            st = os.lstat(repo)
        except OSError:
            raise Setup("--repo %s is no folder" % shown(self.repo))
        if stat.S_ISLNK(st.st_mode) or not stat.S_ISDIR(st.st_mode):
            raise Setup("--repo %s is %s, not a real folder: the store is not one real folder (V20 e)"
                        % (shown(self.repo), "a link" if stat.S_ISLNK(st.st_mode) else "no folder"))
        dot = os.path.join(repo, ".git")
        try:
            dst = os.lstat(dot)
        except FileNotFoundError:
            dst = None
        except OSError:
            raise Setup("--repo's .git cannot be read")
        if dst is not None and not stat.S_ISDIR(dst.st_mode):
            raise Setup("--repo's .git is %s, not the repository's own folder: it points elsewhere (a linked "
                        "worktree's or a submodule's); the store is not one real folder (V20 e)"
                        % ("a link" if stat.S_ISLNK(dst.st_mode) else "a file"))
        store = dot if dst is not None else repo
        if os.path.lexists(os.path.join(store, "commondir")):
            raise Setup("the store holds a commondir file: its objects and refs are another folder's; the store is "
                        "not one real folder (V20 e)")
        for rel in ("objects", "objects/pack", "objects/info"):
            try:
                ost = os.lstat(os.path.join(store, rel))
            except FileNotFoundError:
                if rel == "objects":
                    raise Setup("the store holds no objects folder")
                continue
            except OSError:
                raise Setup("the store's %s cannot be read" % rel)
            if stat.S_ISLNK(ost.st_mode) or not stat.S_ISDIR(ost.st_mode):
                raise Setup("the store's %s is %s, not a real folder: objects would be read from elsewhere; the "
                            "store is not one real folder (V20 e)"
                            % (rel, "a link" if stat.S_ISLNK(ost.st_mode) else "no folder"))
        held = [os.path.join(store, n) for n in STORE_WALKED]
        try:
            with os.scandir(store) as it:
                top = sorted(it, key=lambda x: x.name)
        except OSError:
            raise Setup("the store's folder cannot be listed")
        for item in top:   # every entry at the store's top: git reads a revision's text as a file there
            self.held_entry(item, store)
        stack = [d for d in held if os.path.isdir(d) and not os.path.islink(d)]
        while stack:
            d = stack.pop()
            try:
                with os.scandir(d) as it:
                    items = sorted(it, key=lambda x: x.name)
            except OSError:
                raise Setup("the store's %s cannot be listed" % shown(os.path.relpath(d, store)))
            for item in items:
                if self.held_entry(item, store):
                    stack.append(item.path)
        return os.path.realpath(store)

    @staticmethod
    def held_entry(item, store) -> bool:
        """One entry of the store held by lstat (no link followed): a link, or anything not a regular file or a
        folder (a pipe, a device, a socket), is a setup error naming it (V20 e); True where it is a real folder."""
        rel = os.path.relpath(item.path, store)
        if item.is_symlink():
            raise Setup("the store's %s is a link: git's reads would pass through it to elsewhere; nothing is "
                        "read through it; the store is not one real folder (V20 e)" % shown(rel))
        if item.is_dir(follow_symlinks=False):
            return True
        if not item.is_file(follow_symlinks=False):
            raise Setup("the store's %s is neither a regular file nor a folder; the store is not one real folder "
                        "(V20 e)" % shown(rel))
        return False

    def run(self, args: list, what: str, outside: bool = False, ok=(0,)) -> bytes:
        """A git call other than the batch, its answer read piece by piece. V28 OVER THE TOOL's OWN STREAMS: the
        reading stops at the first piece past RUN_BOUND bytes (a setup error, the rest unread, the call ended);
        the wait is bounded by GIT_SECONDS and woken by a stop, as the batch's is. With `outside` the call is made
        OUTSIDE THE STORE (Git.outside_config): no `-C`, its working folder the tool's own empty home, and git's
        search for a repository stopped there (GIT_CEILING_DIRECTORIES the home's own folder), so git sets up in no
        repository and reads no configuration but the one file the call names."""
        argv, env, cwd = self.argv(args), self.env, None
        if outside:
            argv = ["git", "--no-replace-objects", "-c", "core.deltaBaseCacheLimit=%d" % DELTA_CACHE_BOUND, "-c",
                    "core.packedGitWindowSize=%d" % PACK_WINDOW, "-c", "core.packedGitLimit=%d" % PACK_LIMIT, *args]
            env = dict(self.env, GIT_CEILING_DIRECTORIES=os.path.dirname(os.path.realpath(self.home)))
            cwd = self.home
        try:
            p = subprocess.Popen(argv, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env,
                                 stdin=subprocess.DEVNULL, cwd=cwd, preexec_fn=git_child)   # 
        except (OSError, subprocess.SubprocessError):
            raise Setup("git %s could not be run (%s)" % (args[0], what))
        got, n, deadline = [], 0, time.monotonic() + GIT_SECONDS
        try:
            fd = p.stdout.fileno()
            while True:
                stop_check()
                left = deadline - time.monotonic()
                if left <= 0:
                    raise Setup("git %s could not be run (%s)" % (args[0], what))
                ready, _, _ = select.select([fd] + wake_fds(), [], [], left)
                stop_check()   # a stop taken while the call ran is acted on before its answer is used
                if fd not in ready:
                    continue
                chunk = os.read(fd, 1 << 16)
                if not chunk:
                    break
                n += len(chunk)
                if n > RUN_BOUND:
                    raise Setup("git %s gave more than %d bytes at %s: its reading stopped there, the rest unread "
                                "(V28)" % (args[0], RUN_BOUND, what))
                got.append(chunk)
            p.wait(timeout=max(deadline - time.monotonic(), 0.01))
        except (OSError, subprocess.SubprocessError):
            raise Setup("git %s could not be run (%s)" % (args[0], what))
        finally:
            if p.returncode is None:
                p.kill()
                p.wait()
            p.stdout.close()
        stop_check()
        if p.returncode not in ok:
            raise Setup("git %s failed (exit %d) at %s" % (args[0], p.returncode, what))
        self.code = p.returncode
        return b"".join(got)

    def commit(self, rev: str, what: str):
        """V24 (a): a revision is A FULL OBJECT ID or A REF NAME, and nothing else (its text held by rev_form before
        any object is read). A full id is used as it is, no git call made of it. A ref's full name is confirmed ONCE,
        by one call that reads refs (`show-ref --verify` of that exact name), to an id; everything after uses the id. The
        object is then read raw and hashed (V25), and a tag is followed by its own `object` and `type` lines (at
        however many, each read once, V24 b: peeled by this tool from the raw tag objects, never by git) to a commit.
        Gives (the commit's id, the ref name or None, the id the name resolved to or None)."""
        return self.peel(*self.resolve(rev, what), what)

    def resolve(self, rev: str, what: str):
        """V24 (a), the part that reads NO OBJECT: the revision's text to an id (a full id lowered, or a ref's full
        name by its one `show-ref --verify`). Both revisions are resolved so before either is peeled, so a ref name that
        names nothing is a refusal before the store is first read (THE OUTPUT CLASS). Gives (id, name or None, rev)."""
        kind = rev_form(rev, what)
        if kind == "id":
            if len(rev) != 2 * self.width:
                raise Setup("%s %s is no full object id of this store's format (%s): a revision is a full object id "
                            "of the store's format's length or a ref's full name (V24 a)" % (what, shown(rev), self.fmt))
            out, name = rev.lower(), None   # V26 (a): hex of either letter case, lowered before any use
        else:
            # A SYMBOLIC REF IS NO REVISION: ONE call that says whether that
            # exact name is symbolic (`symbolic-ref --no-recurse -q -- NAME`: exit 0 and its target where it is,
            # exit 1 where it is not or is absent; the ref's own file alone is read, no target followed), BEFORE the
            # call that gives its id; a symbolic ref is a setup refusal, named, wherever it points
            self.run(["symbolic-ref", "--no-recurse", "-q", "--", rev], "%s %s" % (what, shown(rev)), ok=(0, 1, 128))
            if self.code == 128:   # git's own `fatal`: the name's file holds no ref git reads (an id of no length)
                raise Setup("%s %s: the store's refs give no one id of this store's format for it (V24 a)"
                            % (what, shown(rev)))
            if self.code == 0:
                raise Setup("%s %s is a symbolic ref: a symbolic ref is no revision, wherever it points, and this tool "
                            "follows no ref to another name (V24 a, a symbolic ref is not a revision)" % (what, shown(rev)))
            # ONE call that reads refs: the ref's loose file or packed-refs, by its full name alone; it reads
            # no object and no file named by the caller's text (it opens objects/pack and tests the named object's
            # loose path, as git does)
            got = self.run(["show-ref", "--verify", "--", rev], "%s %s" % (what, shown(rev))).split(b"\n")
            m = re.fullmatch(rb"([0-9a-f]{%d}) (.*)" % (2 * self.width), got[0]) if len(got) == 2 and not got[1] \
                else None
            if m is None or m.group(2) != rev.encode("ascii"):
                raise Setup("%s %s: the store's refs give no one id of this store's format for it (V24 a)"
                            % (what, shown(rev)))
            out, name = m.group(1).decode("ascii"), rev
        return out, name, rev

    def peel(self, out: str, name, rev: str, what: str, tree_bound=None):
        """The resolved id read raw and hashed (V25), a tag followed by its own `object` line (V24 b, V26) to a
        commit: each tag by held_header, which holds the kind of the object its `object` line names to its `type`
        line (V26 g), the commit reached then read by held_header too (Git.raw_commit). `tree_bound` (admit's head):
        the bound V28 gives the commit's top tree at its place, judged before its `tree` line's object is read for
        its kind (V25 with L4: the size before the bytes)."""
        named, seen = out, set()
        while out not in seen:   # no count of readable tags ends the run (TAG_DEPTH gone); each tag of the chain
            seen.add(out)   # is read once (V30), and a chain that came back to a tag would be a setup line below
            kind = self.objects().info(out)[0]
            if kind == "commit":
                if tree_bound is not None:
                    self.line_bound[out] = tree_bound
                self.raw_commit(out)
                return out, name, (named if name is not None else None)
            if kind != "tag":
                # V25 BEFORE THE HEADER's KIND: the store's header says the object a revision names is no
                # commit and no tag; before that word is believed the object is read and hashed (bounded by
                # COMMIT_BOUND, its size asked first), so an overwritten commit whose bytes do not hash to its id is
                # named by V25's hash line, as its tree and blob twins are. Only one over the bound is refused by
                # the header's kind unread (V28: the size is judged before the bytes)
                try:
                    self.objects().read(out, False, COMMIT_BOUND)
                except OverBound:
                    pass
                raise Setup("%s %s is no commit of the store" % (what, shown(rev)))
            out, kind = self.held_header(out, "tag")   # V26: its `object` id as git reads it, lowered, kind held
            if kind not in ("commit", "tag"):
                raise Setup("%s %s is no commit of the store (a tag of a %s)" % (what, shown(rev), kind))
        raise Setup("%s %s names a chain of tags that comes back to tag %s, which no store of hashed objects holds"
                    % (what, shown(rev), out))

    def held_header(self, oid: str, kind: str):
        """V26 g, THE KIND IS PART OF THE SHAPE: THE ONE FUNCTION THAT READS A COMMIT's OR A TAG's HEADER, for `admit`
        and `authored` alike (raw_commit for every commit either reads, peel for every tag). The object `oid` is read
        raw and hashed (V25) and must be of `kind`; its header is parsed as git reads it (parse_commit: V26 a, b, d,
        f; parse_tag: V26 a, b, e with the floor, f); then EVERY OBJECT A HEADER LINE NAMES is held to the kind git
        asks there (Git.kind_held): a commit's `tree` line (line 1) a tree, each `parent` line a commit, a tag's
        `object` line (line 1) the kind its `type` line says. A commit or a tag so named is read and hashed; a tree
        is the store's header's word for its kind and no more until the run opens it (hashed at that opening): the
        tool holds to its id every object whose bytes it uses. Else a setup refusal, exit 2, naming the object
        and the line; an object the store lacks is V20 d. Gives a Commit, or (the tag's object id, its kind)."""
        got = self.header_object(oid)
        if got[0] != kind:
            raise Setup("%s %s is no %s object of the store (it is a %s)" % (kind, oid, kind, shown(got[0])))
        bounds = {}
        if kind == "commit" and oid in self.line_bound:   # L4: the size is judged at its place before the bytes
            bounds[got[1].header().tree] = self.line_bound[oid]
        return hold_header(got[1], kind, self.width, oid, lambda ref: self.kind_held(ref, bounds.get(ref, KIND_BOUND)),
                           lambda ref: self.header_object(ref)[1], self.shaped)

    def kind_held(self, oid: str, bound: int):
        """V25 OF A NAMED OBJECT: A NAMED OBJECT IS HASHED BEFORE ITS KIND IS BELIEVED. A commit or a tag a
        header line names (each `parent`, a tag's `object`) is READ, its size asked of the store first (V28) and
        bounded by COMMIT_BOUND, and hashed to its id (V25); its kind is the one its hash holds. A TREE a header line
        names (a commit's `tree` line), and any object the header says is no commit or tag, is NOT read here (
        below): its kind is the header's word; a tree the run opens is hashed at its one opening, before any of its
        entries is used. A forged one (bytes
        that do not hash to the id) is exit 2 naming the id, by V25. An object OVER the bound is never read (V28): its
        kind is then the store's header's alone, and the walk that would open it refuses it unread by its own bound
        (L4: a forged index handing a LARGER top tree to admit is `changed_outside /`, exit 1, unread, where the same
        forgery at the same size is exit 2 here: the size is judged before the bytes). V30: an object known once by
        its id (read and hashed) answers every later question of its kind, and is never read again in the run."""
        store = self.objects()
        if oid in store.told:
            return store.told[oid][0]
        kind, size = store.header(oid)
        if kind in ("commit", "tag") and size <= COMMIT_BOUND:
            return self.header_object(oid)[0]   # V30: read and hashed once; its header learnt, its bytes dropped
        # A RANGE HAS TWO KINDS OF TREE: an object a header line names that is no commit or tag (a commit's
        # `tree` line's object above all) is NOT READ for its kind: its kind is the store's header's word, unhashed,
        # and its size is judged by no bound here. A tree the run never opens is so judged and nothing of it is
        # read; a tree the run OPENS (a commit of the identity needs it) is read and hashed at its one opening,
        # its size asked first by the bound of its place (V28 (a), V31), refused unread over it, and only then is
        # its kind the hash's. A header that says it is no tree is refused here, as at any commit (V26 g).
        return kind

    def header_object(self, oid: str):
        """V28: a commit or a tag read whole and hashed, its size asked of the store first: one over COMMIT_BOUND is
        not read, and stops the run naming it (exit 2, the same on every machine)."""
        if oid in self.headers:   # V30: a commit or a tag read once (at most COMMIT_BOUND bytes) is not read again
            return self.headers[oid]
        try:
            kind, data = self.objects().contents(oid, COMMIT_BOUND)
            self.headers[oid] = (kind, Learnt(kind, data, self.width, oid))   # its bytes dropped at this return
            return self.headers[oid]
        except OverBound as e:   # the line says THE SIZE and the bound, never the commit's shape
            stop = Stop("object %s, a %s of %d bytes, is over the bound of %d bytes the block gives a commit or a tag "
                        "object, and is not read: NO ANSWER, no refusal code (a commit this large on main ends every "
                        "later round of `authored` at 2)" % (e.oid, shown(e.kind), e.size, COMMIT_BOUND))
            stop.over = e   # `whose` answers a COMMIT over the bound by rule (whose_one); every other mode ends 2
            raise stop

    def raw_commit(self, oid: str) -> Commit:
        """The raw commit object `oid` (hashed, V25), read by held_header (V26 a to g). Read once and kept."""
        if oid not in self.commits:
            self.commits[oid] = self.held_header(oid, "commit")
        return self.commits[oid]

    def readable(self, oid: str) -> Commit:
        """A commit this tool JUDGES (admit's base and head; authored's commits of the identity): its header in git's
        own form, else a setup error naming it: such a commit is no commit git writes, and this tool does not guess
        its parents (loud, as red is). held by held_header at the commit's one read (raw_commit), which never
        keeps a header out of git's form."""
        return self.raw_commit(oid)

    def top_tree(self, commit: str) -> str:
        t = self.raw_commit(commit).tree
        if t is None:
            raise Setup("commit %s names no tree on its first line: a commit object this tool cannot read" % commit)
        return t

    def parents(self, commit: str) -> list:
        return self.raw_commit(commit).parents

    def tree_size(self, oid: str):
        """The tree object's size from its own header; None where it is no tree object of the store."""
        told = self.objects().info(oid)
        return told[1] if told is not None and told[0] == "tree" else None

    main_own = None   # MAIN's OWN (authored): the range's base and every commit below it; None: every commit is
    base_top = None   # the range base's top tree id (main's own)
    before_commit = None   # the commit whose trees are the walk's parent side just now (authored)
    after_commit = None   # the commit whose trees are the walk's own side just now (authored)

    def is_main_own(self, commit) -> bool:
        return self.main_own is None or commit in self.main_own

    def range_top_bound(self):
        """V28 (a) with V31, the measure the tool holds for the identity's own top trees, taken against the BASE's
        top tree: its size and one entry of the root's name with a six-digit mode."""
        return (self.tree_size(self.base_top) or 0) + ROOT_ENTRY_WIDEST + self.width

    def side_top(self, commit: str, whose: str):
        """THE TOP TREE OF A COMMIT read for its entries, where the commit is not the identity's own being judged (a
        parent, a named landing, a named landing's parent). MAIN's OWN is the range's base and what stands below
        it, and nothing else: such a tree is read bounded by nothing (V16). EVERY TREE OF A COMMIT IN THE RANGE is
        the pusher's until main's run has passed it, whoever its author: its size is asked first and over
        range_top_bound it is OverBound, refused unread, at `/`, the same under any memory limit."""
        self.ask_top(commit, whose)
        return self.tree(self.top_tree(commit), None if self.is_main_own(commit) else self.range_top_bound(), top=True)

    def ask_top(self, commit: str, whose: str):
        """V28: the size of a range commit's top tree asked of the store, no byte read; over range_top_bound it is
        OverBound at `/`. Asked BEFORE the identity's own tree is read, so a wide tree under it is never opened."""
        if self.is_main_own(commit):
            return
        try:
            self.objects().bounded(self.top_tree(commit), self.range_top_bound())
        except OverBound as e:
            e.place, e.whose = b"/", "%s (%s, a commit of the range)" % (whose, commit)
            raise

    def root_known(self, before: list, after: list):
        """THE ROOT's OWN PAIR in `authored`: the root's
        entries of two top trees read with `top` are asked of the store (Git.know) only where their pair's ids
        differ. Where the two hold one id, nothing is asked of the root or beneath it, and each entry's kind is what
        its mode's text says, A FACT OF THAT ENTRY IN THAT PAIR AND NEVER OF THE OBJECT: the pair gets its own copy
        of each root entry with that kind (pair_entry), and the kept tree's entry (Git.trees) is not touched, so a
        later pair whose root ids differ is asked of the store as if nothing had gone before. Where either tree
        names the root more than once, the question is idle (V2: an entry named twice in a top tree is
        changed_outside at its name from the top entries alone) and is dropped: nothing is asked, each copy given
        its mode's kind. Gives the two lists as this pair reads them (None stays None)."""
        rb = [e for e in before or [] if e.name == ROOT_NAME]
        ra = [e for e in after or [] if e.name == ROOT_NAME]
        twice = len(rb) > 1 or len(ra) > 1
        equal = twice or (len(rb) == len(ra) <= 1 and all(b.oid == a.oid for b, a in zip(rb, ra)))
        if not equal:
            for e in rb + ra:
                if e.kind is None:
                    self.know(e)
            return before, after
        return tuple(None if side is None else [pair_entry(e) if e.name == ROOT_NAME and e.kind is None else e
                                                 for e in side] for side in (before, after))

    def base_twin_size(self, names: tuple) -> int:
        """The size of the BASE's tree at the place `names` (a tuple of whole names from the top), 0 where the base
        holds no one folder there (main's own trees, read bounded by nothing)."""
        ents = self.tree(self.base_top, None, top=True) if self.base_top else None
        ents = self.root_known(ents, [])[0]
        size = 0
        for k, n in enumerate(names):
            got = [e for e in ents or [] if e.name == n]
            if len(got) != 1 or not below(got[0]):
                return 0
            size = self.tree_size(got[0].oid) or 0
            if k + 1 < len(names):
                ents = self.tree(got[0].oid, None)
        return size

    def before_bound(self, names: tuple):
        """The bound of a tree under the top on the walk's parent side at `names`: None where that side's commit is
        main's own; else V28 (a)'s measure for the identity's own trees under the root, TREE_BYTES_BOUND beyond the
        base's tree at that path."""
        if self.before_commit is None or self.is_main_own(self.before_commit):
            return None
        return TREE_BYTES_BOUND + self.base_twin_size(tuple(names))

    def v29_cost(self, oid: str, names: tuple, commit) -> int:
        """V29 OF EVERY WALK, BOTH SIDES: what one tree a walk of `authored` opens under the root adds to its
        one sum, asked of the store's header before a byte of it is read. A tree of MAIN's OWN (its commit the
        range's base or below) adds nothing. A tree of any other commit, on the commit's side or on the parent's
        side of a pair alike, adds its bytes beyond the base's tree at that path (`names`, whole names from the
        top), the measure V28 (a) holds the range's trees to (before_bound); a tree the run memo holds counts all
        the same, so the sum is the walk's own and never the order of the run's reads."""
        if commit is not None and self.main_own is not None and commit in self.main_own:
            return 0
        return max(0, (self.tree_size(oid) or 0) - self.base_twin_size(tuple(names)))

    def tree(self, oid: str, bound="root", hold=(), only=None, lazy=False, top=False):
        """The raw tree object `oid`, entry by entry as written, each with its object's type and size from the
        object's own header; None where `oid` is no tree object or its bytes are no tree. Read once and kept.
        V28: ITS SIZE IS ASKED OF THE STORE FIRST, and a tree over `bound` is OverBound, not read: "root" (a tree
        under the root on the head's side, of no base twin) is TREE_BYTES_BOUND; a number is that bound; None is a
        tree of the base's side (main's own object, as V16 says of the root's tree: bounded by nothing). with
        `only` (the base's premises/), the objects of the entries of those names alone are asked of the store; the
        other entries' objects are never asked (no rule uses them), and the tree is not kept for another use. With
        `lazy` (admit's two top trees, V2 as revised at 17:20:37Z) no entry's object is asked here: the caller asks
        each entry that is not byte-equal to its twin (Git.know), and the tree is not kept for another use. With `top`
        (`authored`'s top trees, V25 as revised at 17:36:10Z) only the root's entry is asked: a top entry outside
        the root is read by neither mode, its line made from the two entries as written, its kind its mode's; a
        later read of the same tree for its every entry asks the rest then, once each (V30)."""
        bound = TREE_BYTES_BOUND if bound == "root" else bound
        self.objects().bounded(oid, bound, for_read=(oid not in self.trees or only is not None or lazy))
        if oid in self.trees and only is None and not lazy:
            if oid in self.top_only and not top and self.trees[oid] is not None:
                self.top_only.discard(oid)
                for e in self.trees[oid]:
                    self.know(e)
            return self.trees[oid]
        entries, _ = self.objects().stream_tree(oid, self.width, lambda e: False, 0)   # V11: the one tree reader
        self.held_modes(oid, entries)
        if lazy:
            return entries   # V2 (17:20:37Z): the caller knows the entries V2 does not hold
        if top and only is None:
            for e in entries or []:
                if e.name != ROOT_NAME:
                    e.kind = git_kind(e.mode)   # outside the root: nothing of its object is asked
                #   THE ROOT's OWN PAIR (00:15:48Z): the root's entry is asked only by its use, where its pair's ids
                #   differ (root_known); an id-equal pair is held from the two entries as written
            self.trees[oid] = entries
            self.top_only.add(oid)
            return entries
        for e in entries or []:
            if only is not None and e.name not in only:
                continue   # under premises/ the tool reads the ledger's ids and nothing else
            if e.name in hold and git_kind(e.mode) == "blob":   # V30: its bytes will be read: one read serves both
                self.plan(e.oid, 1)
            self.know(e)
        if only is None:
            self.trees[oid] = entries
        return entries

    def root_tree(self, oid: str, base_ents: list, bound: int, size_bound=None, base_side=None):
        """L3: the HEAD's root tree read entry by entry against the base's (name, mode as written, object id), the
        entries it adds counted as the read goes, stopping at the first past `bound`: (entries, count, past).
        Where the read did not stop, each entry's object is then asked and the tree kept, as tree() keeps it."""
        gb = group(base_ents)
        got = self.objects().stream_tree(oid, self.width, lambda e: not any(e.same(x) for x in gb.get(e.name, [])),
                                         bound, size_bound)
        entries, past = got
        self.held_modes(oid, entries)
        count = sum(1 for e in entries or [] if not any(e.same(x) for x in gb.get(e.name, [])))
        if entries is not None and not past:
            twin_known(self, ([base_side] if base_side else []) + [(oid, entries, False)])   # the ids first
        elif base_side:
            twin_known(self, [base_side])
        return entries, count, past

    modes_stop = False   # V27: set by `admit` (a mode longer than any git writes stops the run)
    blobs_opened_only = False   # V30: set by `admit` under the root (a blob read where a file of the five opens it)

    def held_modes(self, oid: str, entries):
        """V27: in `admit`, an entry whose mode is longer than any git writes (more than MODE_KEPT bytes) STOPS THE
        RUN: a setup refusal, exit 2, naming the tree, the entry's place in it and the mode's length. In `authored`
        such a mode is whole-keyed, equal to no other mode, so a commit of the identity that writes, keeps changed or
        removes it is RED at that entry (the rows' reading: a guard says the commit, loud, where admit stops)."""
        if not self.modes_stop:
            return
        for n, e in enumerate(entries or [], 1):
            if e.mode_length > MODE_KEPT:
                raise Setup("tree %s: entry %d (%s) has a mode of %d bytes, longer than any mode git writes (V27)"
                            % (oid, n, shown(e.name), e.mode_length))

    def know(self, e):
        """An entry's object type and size, from a whole read of the object held by its hash (V25). THE MODE IS READ
        BY ITS VALUE, as git reads it (git_kind: octal, leading zeros as git allows them): an entry git takes for a
        SUBMODULE (`160000`, `0160000`, `00160000`, any value git's reading makes a submodule) names a commit the
        store need not hold, and is NEVER ASKED of the store; nor is an entry whose mode git reads as no mode at all
        (git reads no such tree). Either is then refused by the code its place gives it (its mode as written is
        none of the closed list: `changed_outside` outside the root, `entry_kind` inside it; `authored_outside` in
        `authored`), never a setup error. Every other object an entry names is asked, and one the store lacks is a
        setup error naming its id (V20 d)."""
        if git_kind(e.mode) in ("tree", "blob"):
            if e.oid in self.known:   # V30: an id known once is never asked or read again in the run
                e.kind, e.size = self.known[e.oid]
                return
            e.kind, e.size = self.objects().info(e.oid)   # V28: the header first, no byte read
            if e.kind == "tree" and e.size == 0:
                # V20 (d) WITH V25, GIT's OWN EMPTY TREE BY THE HASH: a tree whose header gives no bytes is all its
                # bytes, so it is held here, at once: the zero bytes it is given are hashed as a tree and the result
                # held to the id asked. The empty tree git answers whether or not the store holds a file of it
                # passes (read as held, then V17 or the walk judges it as any tree); an id the header calls a tree
                # of no bytes that is not that hash is V25, exit 2, never a refusal of the contribution
                got = hashlib.new(self.fmt, b"tree %d\x00" % e.size + b"").hexdigest()
                if got != e.oid:
                    self.objects()._mismatch(e.oid, got)
            if (e.kind == "blob" and e.size <= KNOW_BOUND and ((self.defer and self.blobs_opened_only) or
                    (not self.defer and not self.blobs_opened_only and e.oid not in self.planned))) or \
                    (e.kind != git_kind(e.mode) and e.size <= max(KNOW_BOUND, TREE_BYTES_BOUND)):
                # V25: a blob within the largest form's bound (in `authored`, where no blob's bytes are read again),
                # and any object whose header's kind is not its mode's (a forged index or header would make it so),
                # is read whole and hashed (its bytes dropped), so its type and size are its hash's; a larger one is
                # never read. V30 WITH IN `admit` a blob whose header gives the kind its mode names is
                # read and hashed ONCE in the run, under the root as outside it: where a file of the five is opened
                # (its bytes then held for every other folder naming it), and every other (a blob refused by its
                # name, its place or its form's bound, within KNOW_BOUND) at Git.settle, before any line is
                # printed, so a header whose kind or size its bytes do not hash to is exit 2 (V25) and no header's
                # word chooses the refusal printed; in `authored` here. in `admit`
                # a blob OUTSIDE the walk under the head's root (the top trees', the base's own contributed/) is not
                # read to be hashed: no rule needs its bytes, and its kind and size are its header's, asked above
                if self.defer:
                    # V30, IN `admit` THE HASH-ONLY READ WAITS FOR THE PLAN: a later use (a file of the five
                    # under the root, the base's ledger) may need this id's bytes, and that use is planned only once
                    # the root is walked; so the read is put off to Git.settle, at admit's end, where an id a use
                    # has read since is not read again. Until then its kind and size are the store's header's; the
                    # read at the end holds them to its hash (a forged one is exit 2 there, as it was here)
                    self.pending.setdefault(e.oid, max(KNOW_BOUND, TREE_BYTES_BOUND))
                elif e.kind in ("commit", "tag") and e.size <= COMMIT_BOUND:
                    self.header_object(e.oid)   # V30: a commit or a tag is read once WITH what a later use asks
                    e.kind, e.size = self.objects().told[e.oid]   # of it (its header), so raw_commit never reads it
                else:
                    self.objects().read(e.oid, False, max(KNOW_BOUND, TREE_BYTES_BOUND))
                    e.kind, e.size = self.objects().told[e.oid]
            self.known[e.oid] = (e.kind, e.size)

    def settle(self):
        """V30: admit's put-off hash-only reads, once every use of an id's bytes is past: each id Git.know met
        that no use has read is read now, ONCE, hashed (V25) and its bytes dropped; one a use read is not read
        again. The kind and size the run used (the store's header's) are held to what the hash gives: a store whose
        header states another kind or size than its bytes is exit 2 naming the id (V25)."""
        store = self.objects()
        for oid in sorted(self.pending):
            if oid not in store.told:
                store.read(oid, False, self.pending[oid])
            used, told = self.known.get(oid), store.told.get(oid)
            if used is not None and told is not None and tuple(used) != tuple(told):
                raise Setup("object %s: the store's header states %s %d and its bytes, hashed to its id, are %s %d; "
                            "nothing of it is used (V25)" % (oid, shown(used[0]), used[1], shown(told[0]), told[1]))
        self.pending = {}

    def plan(self, oid: str, reads: int):
        """V30: a blob whose bytes a later use will read (the base's ledger; a file of the five) is read ONCE, by that
        use: Git.know asks its header alone, so no id is read twice and no bytes wait for a later use."""
        self.planned.add(oid)   # V30: Git.know asks only its header; its one read is the use that needs its bytes

    def blob(self, oid: str, what: str, bound=None) -> bytes:
        got = self.objects().contents(oid, bound)   # V28: over `bound` OverBound, not read
        if got is None or got[0] != "blob":
            raise Setup("%s is no blob object of the store" % what)
        return got[1]


# -- forms

class Twice(Exception):
    pass


def no_twice(pairs):
    keys = [k for k, _ in pairs]
    if len(keys) != len(set(keys)):
        raise Twice()
    return dict(pairs)


def no_constant(name):
    raise ValueError(name)


def canonical(obj) -> bytes:
    return (json.dumps(obj, indent=1, sort_keys=True, ensure_ascii=True) + "\n").encode("ascii")


class Unread:
    """A number's text that is off a whole number's written form (more than nine digits, a sign; or any fraction or
    exponent, `2.0` and `2E0` alike, V5): held as the text it is, never parsed, so its length can raise nothing; it is
    no whole number to any check, so it is `keys`. (A leading zero is no JSON at all: `bytes_form`.)"""
    __slots__ = ("text",)

    def __init__(self, text: str):
        self.text = text


def number(text: str):
    """json's hook for a whole number: its text is held to NUMBER_TEXT before any parse."""
    return int(text) if re.fullmatch(NUMBER_TEXT, text, re.ASCII) else Unread(text)


def written(v, level: int = 0) -> str:
    """The canonical text of a value read with `number` (json.dumps with indent 1, sorted keys and ASCII, the same
    text), where an unread number is written as the text it was. D3 AT ANY DEPTH: written WITHOUT RECURSION, by a
    stack of its own, so no depth of a file inside its bound meets the interpreter's recursion limit and the file is
    judged by D3's order (a canonical file nested 500 deep is read, and its keys judged), never by that limit."""
    parts, stack = [], [(v, level)]
    while stack:
        x, lv = stack.pop()
        if isinstance(x, str) and lv is None:   # a piece of text already made: written as it stands
            parts.append(x)
            continue
        if isinstance(x, Unread):
            parts.append(x.text)
            continue
        if isinstance(x, (dict, list)) and x:
            pad = "\n" + " " * (lv + 1)
            items = [(json.dumps(k) + ": ", x[k]) for k in sorted(x)] if isinstance(x, dict) else \
                [("", y) for y in x]
            todo = [("[" if isinstance(x, list) else "{", None)]
            for k, (head, y) in enumerate(items):
                todo.append(((pad if k == 0 else "," + pad) + head, None))
                todo.append((y, lv + 1))
            todo.append(("\n" + " " * lv + ("]" if isinstance(x, list) else "}"), None))
            stack.extend(reversed(todo))
            continue
        if isinstance(x, dict):
            parts.append("{}")
            continue
        if isinstance(x, list):
            parts.append("[]")
            continue
        parts.append(json.dumps(x))
    return "".join(parts)


def content_key(pin: str, statement: str) -> str:
    """The tree gate's content key (ci/tools/tree_check.py content_key), the same call."""
    doc = {"pin": pin, "statement": statement}
    return hashlib.sha256(json.dumps(doc, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
                          ).hexdigest()


TEXT_BYTES = bytes(range(0x20, 0x7F)) + b"\n"   # F2: a text file's bytes


def bytes_fault(name: str, data: bytes):
    """(None, the parsed value) where the file is on F2's form; (why, None) where it is not."""
    if name.endswith(".txt"):
        if not data or not data.endswith(b"\n") or data.endswith(b"\n\n"):
            return "a text file ends in exactly one line feed", None
        if data.translate(None, TEXT_BYTES):   # any byte left once the printable ASCII and line feeds are taken out
            return "a text file is printable ASCII and line feeds only", None
        return None, data
    if not data.isascii():
        return "a JSON file is ASCII", None
    try:
        obj = json.loads(data.decode("ascii"), object_pairs_hook=no_twice, parse_constant=no_constant,
                         parse_int=number, parse_float=Unread)   # a fraction or an exponent (`2.0`, `2E0`) is
        #   JSON off V5's written form of a whole number: held as its text, so its bytes are canonical and it is `keys`
    except Twice:
        return "a key stands twice in one object", None
    except (ValueError, RecursionError):
        return "not JSON this tool reads", None
    try:
        again = (written(obj) + "\n").encode("ascii")
    except (ValueError, RecursionError):
        return "not JSON this tool reads", None
    if again != data:
        return "the bytes are not the canonical form (keys sorted, one space of indent, ASCII, one final line feed)", None
    return None, obj


def is_text_line(v, longest=None, blank_ok=True) -> bool:
    if not isinstance(v, str) or not v or any(not (" " <= c <= "~") for c in v):
        return False
    if longest is not None and len(v.encode("ascii")) > longest:
        return False
    return blank_ok or bool(v.strip(" "))


def is_hex64(v) -> bool:
    return isinstance(v, str) and re.fullmatch(HEX64, v) is not None


def is_whole(v) -> bool:
    return isinstance(v, int) and not isinstance(v, bool)


def scope_fault(v):
    """The scope held whole to one of THE SCOPES (the opening text), or the one line of its fault; each form a regular
    expression held to the whole text, so nothing of a scope stands outside its form."""
    if not isinstance(v, str):
        return "scope is not a text"
    if v == CPYTHON_SCOPE:
        return None
    m = re.fullmatch(r"library/(pypi|npm|crates|go|nuget)/(.+)", v)
    if m:
        reg, pkg = m.groups()
        if re.fullmatch(REGISTRY_NAME[reg], pkg) is None or len(pkg) > REGISTRY_LONGEST.get(reg, len(pkg)):
            return "the package is not of its registry's name form"
        return None
    m = re.fullmatch(r"library/maven/([^/]+)/([^/]+)", v)
    if m:
        if re.fullmatch(MAVEN_GROUP, m.group(1)) is None or re.fullmatch(MAVEN_ARTIFACT, m.group(2)) is None:
            return "the group or the artifact is not of Maven's coordinate form"
        return None
    m = re.fullmatch(r"os/([^/]+)/(.+)", v)
    if m:
        distro, pkg = m.groups()
        if distro not in OS_NAME:
            return "the distribution is not one of %s" % ", ".join(sorted(OS_NAME))
        if re.fullmatch(OS_NAME[distro], pkg) is None:
            return "the package is not of its distribution's name form"
        return None
    m = re.fullmatch(r"kernel/linux/(.+)", v)
    if m:
        if re.fullmatch(LINUX_RELEASE, m.group(1)) is None:
            return "the release is not a kernel.org release: two to four whole numbers joined by full stops, each " \
                "of at most nine digits with no leading zero"
        return None
    m = re.fullmatch(r"runtime/([^/]+)/(.+)", v)
    if m:
        name, release = m.groups()
        if name not in RUNTIMES:
            return "the runtime is not one of %s" % ", ".join(RUNTIMES)
        if re.fullmatch(RUNTIME_RELEASE, release) is None:
            return "the release is not one to four whole numbers joined by full stops, each of at most nine digits " \
                "with no leading zero"
        return None
    return "scope is not " + SCOPE_FORMS


def scope_release(scope):
    """The release a scope names itself (`kernel/linux/<release>`, `runtime/<name>/<release>`), which RECORD.json's
    release must equal; none for a scope that names no release. Asked only of a scope `scope_fault` admits."""
    m = re.fullmatch(r"(?:kernel/linux|runtime/[^/]+)/(.+)", scope)
    return m.group(1) if m else None


def keys_exact(obj, keys) -> bool:
    return isinstance(obj, dict) and set(obj) == set(keys)


def row_fault(r):
    if not keys_exact(r, ("id", "artefact", "statement", "scope", "source", "status", "proof")):
        return "keys are not exactly id, artefact, statement, scope, source, status, proof"
    if not is_hex64(r["id"]):
        return "id is not 64 lower-case hex"
    a = r["artefact"]
    if not keys_exact(a, ("kind", "path", "sha")) or a["kind"] != "external" or a["path"] is not None \
            or not is_hex64(a["sha"]):
        return "artefact is not exactly {kind external, path null, sha 64 lower-case hex}"
    if not is_text_line(r["statement"], STATEMENT_BOUND, blank_ok=False):
        return "statement is not one line of printable ASCII, 1 to `65536` bytes, not all spaces"
    f = scope_fault(r["scope"])
    if f:
        return f
    if not is_text_line(r["source"], SOURCE_BOUND):
        return "source is not one line of printable ASCII, 1 to `16384` bytes"
    if r["status"] != "premised":
        return "status is not premised"
    if r["proof"] is not None:
        return "proof is not null"
    return None


def member_ok(v) -> bool:
    return is_text_line(v) and not v.startswith("/") and "\\" not in v \
        and all(part not in ("", "..") for part in v.split("/"))


def cite_order(c):
    return (int(c["clause"][1:]), c["member"], c["lines"] is not None, c["lines"] or [], c["sha256"])


def cites_fault(c):
    if not keys_exact(c, ("schema", "premise", "scope", "archive", "cites")):
        return "keys are not exactly schema, premise, scope, archive, cites"
    if c["schema"] != CITES_SCHEMA:
        return "schema is not %s" % CITES_SCHEMA
    if not is_hex64(c["premise"]):
        return "premise is not 64 lower-case hex"
    f = scope_fault(c["scope"])
    if f:
        return f
    a = c["archive"]
    if not keys_exact(a, ("name", "sha256")) or not is_hex64(a["sha256"]) or not isinstance(a["name"], str) \
            or re.fullmatch(ARCHIVE_NAME, a["name"], re.ASCII) is None:
        return "archive is not exactly {name of the form [A-Za-z0-9][A-Za-z0-9._+-]{0,254}, sha256 64 lower-case hex}"
    if c["scope"] == CPYTHON_SCOPE and re.fullmatch(CPYTHON_ARCHIVE, a["name"], re.ASCII) is None:
        return "under library/cpython/cpython the archive's name is not Python-<three whole numbers>.tar.xz or .tgz"
    if c["scope"].startswith("library/go/") and re.fullmatch(GO_ARCHIVE, a["name"], re.ASCII) is None:
        return "under library/go/<module> the archive's name is not the module proxy's " \
            "v<major>.<minor>.<patch>[-<pre-release>][+incompatible].zip"
    if c["scope"].startswith("kernel/linux/"):
        m = re.fullmatch(LINUX_ARCHIVE, a["name"], re.ASCII)
        if m is None or m.group(1) != scope_release(c["scope"]):
            return "under kernel/linux/<release> the archive's name is not linux-<release>.tar.xz or .tar.gz of " \
                "the scope's release"
    cs = c["cites"]
    if not isinstance(cs, list) or not cs:
        return "cites is not a list that is not empty"
    for x in cs:
        if not keys_exact(x, ("clause", "member", "sha256", "lines")):
            return "a cite is not exactly {clause, member, sha256, lines}"
        if not isinstance(x["clause"], str) or re.fullmatch(CLAUSE, x["clause"], re.ASCII) is None:
            return "a cite's clause is not C and a whole number from 1 of at most nine digits"
        if not member_ok(x["member"]):
            return "a cite's member is not a relative stored name of printable ASCII"
        if not is_hex64(x["sha256"]):
            return "a cite's sha256 is not 64 lower-case hex"
        ln = x["lines"]
        if ln is not None and not (isinstance(ln, list) and len(ln) == 2 and all(is_whole(n) for n in ln)
                                   and 1 <= ln[0] <= ln[1]):
            return "a cite's lines are not null or [first, last], whole numbers of at most nine digits, with " \
                "1 <= first <= last"
    keyed = [cite_order(x) for x in cs]
    if len(set(json.dumps(x, sort_keys=True) for x in cs)) != len(cs):
        return "a cite stands twice"
    if keyed != sorted(keyed):
        return "cites are not sorted (by clause number, member, lines, sha256)"
    return None


def record_fault(r):
    if not keys_exact(r, ("schema", "premise", "release", "clauses", "read", "second", "not_established")):
        return "keys are not exactly schema, premise, release, clauses, read, second, not_established"
    if r["schema"] != RECORD_SCHEMA:
        return "schema is not %s" % RECORD_SCHEMA
    if not is_hex64(r["premise"]):
        return "premise is not 64 lower-case hex"
    if not isinstance(r["release"], str) or re.fullmatch(r"[0-9]+(?:\.[0-9]+)*", r["release"]) is None:
        return "release is not digits and single full stops, beginning and ending with a digit"
    if not is_whole(r["clauses"]) or not 1 <= r["clauses"] <= CLAUSES_BOUND:
        return "clauses is not a whole number from 1 to 64 (at most nine digits written)"
    rd = r["read"]
    if not keys_exact(rd, ("path", "sha256")) or rd["path"] != "READ.txt" or not is_hex64(rd["sha256"]):
        return "read is not exactly {path READ.txt, sha256 64 lower-case hex}"
    sd = r["second"]
    if sd is not None and (not keys_exact(sd, ("path", "sha256")) or sd["path"] != "SECOND.txt"
                           or not is_hex64(sd["sha256"])):
        return "second is not null or exactly {path SECOND.txt, sha256 64 lower-case hex}"
    ne = r["not_established"]
    if not isinstance(ne, list) or not ne:
        return "not_established is not a list that is not empty"
    for x in ne:
        if not keys_exact(x, ("what", "work")) or not is_text_line(x["what"]) or not is_text_line(x["work"]):
            return "a not_established item is not exactly {what, work}, each one line of printable ASCII"
    return None


KEYS_CHECK = {"ROW.json": row_fault, "CITES.json": cites_fault, "RECORD.json": record_fault}


# -- admit

# Registered finite discharge. The base owns the proposition, source and enrollment.
# The contributor supplies the complete certificate and both differential witnesses.
FINITE_ID = "7f57ef642d369649115c01edacb8667f68012a3dcf0b9d54c2287a964ac101ea"
FINITE_SOURCE = "profiles/OpenRouteAccess.lean"
FINITE_SOURCE_SHA = "17637758bb992f6d550ef6535a37b5ce22665c0aa335456a80ed28f139bdda20"
FINITE_REGISTRATION = "ci/open-entry/slots/route-access.json"
FINITE_REGISTRATION_SHA = "7d520ee9f2bde162f6a23fa211a9d4d05094220d0eb4ef4a204493dd61044893"
FINITE_INPUTS = ((False, False), (False, True), (True, False), (True, True))
FINITE_READ = (b"The certificate covers all four combinations of route protection and signed-in state.\n"
               b"The model grants access to public routes and to signed-in callers on protected routes.\n"
               b"This finite result makes no claim about a deployed application.\n")


def finite_row():
    return {
        "alias": "P-ROUTE-ACCESS-FINITE",
        "artefact": {"kind": "file", "path": FINITE_SOURCE, "sha": FINITE_SOURCE_SHA},
        "id": FINITE_ID, "scope": "model/route-access", "proof": None, "status": "premised",
        "source": "Published two-input route access definition and its finite contribution slot.",
        "statement": "For the finite route-access model, access is granted exactly when the route is public "
                     "or the caller is signed in, for all four combinations of protectedRoute and signedIn.",
    }


def finite_outputs():
    return [not protected or signed_in for protected, signed_in in FINITE_INPUTS]


def finite_certificate(outputs):
    namespace = "OpenPremise.RouteAccess.Certificate_route_access"
    def word(value):
        return "true" if value else "false"
    cases = "".join(f"  | {word(p)}, {word(s)} => {word(v)}\n" for (p, s), v in zip(FINITE_INPUTS, outputs))
    return (f"import profiles.OpenRouteAccess\n\nnamespace {namespace}\n\n"
            "def suppliedAccess : Bool → Bool → Bool\n" + cases +
            "\ntheorem suppliedAccess_agrees (protectedRoute signedIn : Bool) :\n"
            "    suppliedAccess protectedRoute signedIn = OpenPremise.RouteAccess.requiredAccess protectedRoute signedIn := by\n"
            f"  cases protectedRoute <;> cases signedIn <;> rfl\n\nend {namespace}\n")


def finite_values(outputs):
    return {"ROW.json": finite_row(), "READ.txt": FINITE_READ,
            "RECORD.json": {"schema": "openpremise.finite-certificate/v1", "premise": FINITE_ID,
                            "outputs": outputs, "certificate": finite_certificate(outputs)},
            "CITES.json": {"schema": "openpremise.finite-witnesses/v1", "premise": FINITE_ID,
                           "positive": [outputs], "contradiction": [[True, True, True, True], [True, True, False, False]]}}


def finite_faults(values):
    """Judge only F2-parsed bytes. Every result is independently computed on four Boolean inputs."""
    if "SECOND.txt" in values:
        yield "SECOND.txt", "finite_second_read_unregistered"
    if "ROW.json" in values and values["ROW.json"] != finite_row():
        yield "ROW.json", "finite_registered_row_mismatch"
    if "READ.txt" in values and values["READ.txt"] != FINITE_READ:
        yield "READ.txt", "finite_read_scope_mismatch"
    record = values.get("RECORD.json")
    if "RECORD.json" in values:
        if (not keys_exact(record, ("schema", "premise", "outputs", "certificate"))
                or record["schema"] != "openpremise.finite-certificate/v1" or record["premise"] != FINITE_ID):
            yield "RECORD.json", "finite_certificate_contract_mismatch"
        else:
            outputs = record["outputs"]
            if not isinstance(outputs, list) or len(outputs) != 4 or any(type(v) is not bool for v in outputs):
                yield "RECORD.json", "invalid_model_outputs"
            elif outputs != finite_outputs():
                yield "RECORD.json", "finite_model_counterexample"
            elif record["certificate"] != finite_certificate(outputs):
                yield "RECORD.json", "theorem_signature_mismatch"
    if "CITES.json" in values:
        cites = values["CITES.json"]
        if not isinstance(cites, dict) or "contradiction" not in cites or cites["contradiction"] == []:
            yield "CITES.json", "missing_contradiction_twin"
        elif not keys_exact(cites, ("schema", "premise", "positive", "contradiction")):
            yield "CITES.json", "witness_contract_mismatch"
        else:
            reference = finite_outputs()
            expected = finite_values(reference)["CITES.json"]
            # Use the protected canonical writer to distinguish JSON numbers from Booleans.
            # Each contradiction changes exactly one named decision and must independently fail.
            if (written(cites) != written(expected) or any(variant == reference for variant in cites["contradiction"])):
                yield "CITES.json", "witness_contract_mismatch"


def finite_base_file(git, base, path, pin):
    """Walk just the named protected path. No sibling object is opened."""
    oid = git.top_tree(base)
    parts = path.split("/")
    for index, part in enumerate(parts):
        name = part.encode("ascii")
        entries = git.tree(oid, None, (name,), (name,)) or []
        found = [entry for entry in entries if entry.name == name]
        if len(found) != 1:
            return False
        entry, = found
        if index == len(parts) - 1:
            return (entry.mode == FILE_MODE and entry.kind == "blob" and entry.size is not None
                    and entry.size <= 8192 and hashlib.sha256(git.blob(entry.oid, path, 8192)).hexdigest() == pin)
        if entry.mode != FOLDER_MODE or not below(entry):
            return False
        oid = entry.oid
    return False


class Ledger:
    """V30: the base's premises/PREMISES.json, found by its entry when the base's top tree is held and READ
    ONCE, by its first use: the question `fid in ledger` in admit_root, or the end of admit (so a ledger off its
    form is exit 2 on every path, as before). Where a file of the five under the root has the same id, that file's
    one read is the ledger's too (admit_root): the bytes are judged under each of the five names and the ledger's
    ids are learnt from them, and the id is not read again."""

    def __init__(self, git: Git, oid: str, base: str):
        self.git, self.oid, self.base, self.held = git, oid, base, None

    def learn(self, data: bytes):
        if self.held is None:
            self.finite_rows = []
            self.held = ledger_ids(data, self.finite_rows)

    def ids(self) -> set:
        if self.held is None:
            self.learn(self.git.blob(self.oid, "the base's premises/PREMISES.json"))
        return self.held

    def __contains__(self, fid) -> bool:
        return fid in self.ids()


def base_ledger(git: Git, top: list, base: str) -> Ledger:
    found = None
    folder = group(top).get(b"premises", [])
    if len(folder) == 1 and below(folder[0]):
        sub = git.tree(folder[0].oid, None, (b"PREMISES.json",), (b"PREMISES.json",)) or []   # V30, 
        files = group(sub).get(b"PREMISES.json", [])
        if len(files) == 1 and files[0].mode in (FILE_MODE, b"%o" % 0o100755) and files[0].kind == "blob":
            found = files[0]
    if found is None:
        raise Setup("the base %s holds no premises/PREMISES.json as a file" % base)
    return Ledger(git, found.oid, base)


def ledger_ids(data: bytes, finite_rows=None) -> set:
    try:
        # THE OUTPUT: the base's ledger read with the no-repeats hook, as the tree gate reads it: a key written
        # twice in any object of it is main's own object off its form, a setup refusal (V16's manner), exit 2
        doc = json.loads(data.decode("utf-8"), object_pairs_hook=no_twice)
        ids = {p["id"] for p in doc["premises"]}
        if finite_rows is not None:
            for row in doc["premises"]:
                if row["id"] == FINITE_ID:
                    finite_rows.append(row == finite_row())
                    if len(finite_rows) == 2:
                        break
    except Twice:
        raise Setup("the base's premises/PREMISES.json holds a key twice in one object: main's own ledger is off its "
                    "form, and no contribution is judged on it (V16)")
    except (ValueError, KeyError, TypeError, RecursionError):
        raise Setup("the base's premises/PREMISES.json is not a ledger this tool reads (its premises' ids)")
    if not all(isinstance(i, str) for i in ids):
        raise Setup("the base's premises/PREMISES.json holds an id that is not a text")
    return ids


KIND = {b"%o" % 0o120000: "a symbolic link", b"%o" % 0o160000: "a submodule", b"%o" % 0o100755: "an executable"}


def entry_fault(same_name: list):
    """Why an added entry (all the entries of its name in one tree) is off V4's form (V15's name rule and kinds, and
    V4's two kinds: a folder of mode `40000` and a file of mode `100644` as written), or None."""
    e = same_name[0]
    if any(names_empty(x) for x in same_name):   # V17: one line at it, whatever its name, mode or count
        return "an added entry names an empty tree, which git never writes" + \
            (" (its name written %d times)" % len(same_name) if len(same_name) > 1 else "")
    if len(same_name) > 1:
        return "an added entry's name is written %d times in one tree" % len(same_name)
    if bad_name(e.name):
        if b"/" in e.name:   # the place joins the folder's path and this ONE name, so it may read as
            #   another entry's path; the line says which entry it means
            return "an added entry's name is empty, ., .., .git in any letter case, or holds a slash (the entry " \
                   "meant is ONE entry whose own name is %s, holding a slash, in the folder before it; not the path " \
                   "its place reads as)" % shown(e.name)
        return "an added entry's name is empty, ., .., .git in any letter case, or holds a slash"
    if e.kind == "tree" and not e.dir_mode():   # V15: the kind is the mode's; a file's mode naming a tree is wrong
        return "an added entry of mode %s names a tree: an entry of the wrong kind where it stands" % shown(e.mode)
    if below(e):
        if e.mode != FOLDER_MODE:
            return "an added folder of mode %s as written, not %o" % (shown(e.mode), 0o40000)
        return None
    if e.kind == "blob" and e.mode == FILE_MODE:
        return None
    if e.mode in KIND:
        return "an added entry is %s, not a regular file of mode %o" % (KIND[e.mode], 0o100644)
    if git_kind(e.mode) == "commit":   # a submodule by its mode's value, however written (never asked of the store)
        return "an added entry is a submodule (mode %s as written), not a regular file of mode %o" \
            % (shown(e.mode), 0o100644)
    if e.kind == "blob":
        return "an added file of mode %s as written, not %o" % (shown(e.mode), 0o100644)
    if e.kind is not None and e.kind not in ("tree", "blob", "commit", "tag"):
        return "an added entry names an object of a type git does not know (mode %s)" % shown(e.mode)
    return "an added entry is no regular file of mode %o and no folder (mode %s)" % (0o100644, shown(e.mode))


def leaves(git: Git, entries: list, prefix: bytes) -> list:
    """Every path at or under the entries that is a file or an empty folder, walked by raw object (for a base's own
    folder: bounded by the store)."""
    out, stack = [], [(prefix, entries)]
    while stack:
        pre, ents = stack.pop()
        for e in ents:
            sub = git.tree(e.oid, None) if below(e) else None   # the base's own folder
            if sub:
                stack.append((pre + e.name + b"/", sub))
            else:
                out.append(pre + e.name)
    return sorted(out)


def hollow(git: Git, e) -> bool:
    """V17: the entry names a tree that holds no path: an empty tree, or a tree whose every entry is hollow (whatever
    the names and modes' texts). Walked by raw object, each tree once (kept by id), iteratively."""
    memo = git.hollow
    if not below(e):
        return False
    stack = [(e.oid, False)]
    while stack:
        oid, done = stack.pop()
        if oid in memo:
            continue
        ents = git.tree(oid)
        if ents is None:
            memo[oid] = False
            continue
        subs = [x.oid for x in ents if below(x)]
        if any(not below(x) for x in ents) or any(memo.get(o) is False for o in subs):
            memo[oid] = False
        elif done:
            memo[oid] = all(memo.get(o) for o in subs)
        else:
            stack.append((oid, True))
            stack.extend((o, False) for o in subs if o not in memo)
    return memo[e.oid]


def empty_leaves(git: Git, entries: list, prefix: bytes) -> list:
    """The paths of the entries naming an empty tree at or under hollow entries (V17's places)."""
    out, stack = [], [(prefix, entries)]
    while stack:
        pre, ents = stack.pop()
        for x in ents:
            if names_empty(x):
                out.append(pre + x.name)
            elif below(x):
                stack.append((pre + x.name + b"/", git.tree(x.oid) or []))
    return sorted(set(out))


def adds_path(git: Git, b_ents: list, h_ents: list) -> bool:
    """D3's `empty` with V17: does the head's tree at this place differ from the base's once the head's hollow
    entries (empty trees, and folders holding nothing else) are set aside? The rest is compared entry by entry AS
    WRITTEN, in its order (a held folder re-ordered is a change, `not_added`), and walked down only where both stand
    as one folder of one name and mode (the count's walk, bounded before this)."""
    names = {x.name for x in b_ents}
    h = [x for x in h_ents if x.name in names or not hollow(git, x)]
    if len(h) != len(b_ents):
        return True
    for x, y in zip(b_ents, h):
        if x.same(y):
            continue
        if x.name == y.name and x.mode == y.mode and x.is_folder() and below(y):
            sub_b = git.tree(x.oid, None)
            sub_h = git.tree(y.oid, TREE_BYTES_BOUND + (git.tree_size(x.oid) or 0))
            if sub_b is not None and sub_h is not None and not adds_path(git, sub_b, sub_h):
                continue
        return True
    return False


class Past(Exception):
    pass


def lazy_side(git: Git, oid: str, bound):
    """(oid, entries, kept) for one side of a pair the walk compares: the tree read and held (its size asked first
    where `bound` is a number), its entries' objects NOT yet asked (twin_known asks them); a tree the run already
    holds is taken as held (kept True), its entries asked when it was read (V30: nothing is read twice)."""
    if oid in git.trees or oid in git.top_only:
        return oid, git.tree(oid, bound), True
    return oid, git.tree(oid, bound, lazy=True), False


def twin_known(git: Git, sides: list):
    """THE IDS FIRST (V28 b), ONE LEVEL DOWN: the entries of the two trees of a pair (or of one side alone) are
    asked of the store (Git.know) EXCEPT AN ENTRY WHOSE OBJECT ID EQUALS ITS TWIN's, the other side's one entry of
    the same name, AT ANY DEPTH and of either kind (a tree or a file): the store
    is asked nothing of that object, not its bytes, not its size, not its header's kind, whatever the mode's text
    says (`040000` beside `40000` included). Its kind is what its mode's text says, on each side (git_kind); where
    the two mode texts differ the entry differs and gets the changed-mode line from the two entries as written, the
    id still unasked. Each tree is then held for the run."""
    trees = [{} for _ in sides]
    for k, (oid, ents, kept) in enumerate(sides):
        for e in ents or []:
            if git_kind(e.mode) in ("tree", "blob"):
                trees[k].setdefault(e.name, []).append(e)
    same = set()
    if len(sides) == 2:
        for n, es in trees[0].items():
            xs = trees[1].get(n, [])
            if len(es) == 1 and len(xs) == 1 and es[0].oid == xs[0].oid:
                same.add((n, es[0].oid))
    for oid, ents, kept in sides:
        if kept or oid is None:
            continue
        for e in ents or []:
            if (e.name, e.oid) in same and git_kind(e.mode) in ("tree", "blob"):
                e.kind = git_kind(e.mode)   # equal to its twin: nothing of its object is asked, its kind its mode's
                continue
            git.know(e)
        git.trees[oid] = ents
    for oid, ents, kept in sides:   # a base tree read lazily is held whole once its entries' kinds are known
        where = BASE_WHOLE.pop(id(ents), None) if ents is not None else None
        why = held_whole(ents) if where is not None else None
        if why:
            raise Setup("the base's tree at %s is not held whole: %s" % (shown(where), why))


BASE_WHOLE = {}   # id of a base tree's entries read lazily -> its place, held whole by twin_known


def base_tree(git: Git, oid: str, where: bytes, side=None) -> list:
    """A tree of the BASE under the root, read and held whole by hold_tree (V16: the count is a merge of two held
    trees, so a base tree off V15 is main's own object wrong: a setup error, and no contribution is blamed). With
    `side` (a list), the tree is read lazily and its side put there for twin_known, which asks its entries."""
    if side is not None:
        side.append(lazy_side(git, oid, None))
        ents = side[-1][1]
        if ents is not None and not side[-1][2]:
            BASE_WHOLE[id(ents)] = where   # held whole by twin_known, once its entries' kinds are known
            return ents
    else:
        ents = git.tree(oid, None)
    if ents is None:
        raise Setup("the base's %s is no tree this tool reads" % shown(where))
    why = held_whole(ents)
    if why:
        raise Setup("the base's tree at %s is not held whole: %s" % (shown(where), why))
    return ents


def added_count(git: Git, under_b: list, under_h: list, first: int = 0, spent: int = 0):
    """V16 with V29 and V30: the count of what the change ADDS under the root: the entries of the head's trees under the
    root that are not equal (name, mode, object id) to the base's entry of that name at that place, a tree named twice
    counted twice; beneath an equal entry nothing is walked. V29, THE WALK KEEPS NOTHING PAST ITS BOUND: the count is
    SUMMED WHILE EACH TREE STREAMS (`first`, the root's own tree's added entries, counted as it streamed, and then each
    distinct tree's, one store read each), and the read stops at the first entry past WALK_BOUND, nothing of that tree
    kept; and THE SUM OF THE BYTES of the head's trees read under the root (beyond each one's base twin; `spent`, the
    root's own tree's) is bounded by the figure V28 (a) gives ONE tree of the root (TREE_BYTES_BOUND, no new number),
    each tree's size asked of the store BEFORE it is read, so trees that sum to more are refused before the next is
    read whole. An admitted change adds at most WALK_BOUND entries in all its trees together, so either stop is past
    the bound before any figure of the machine's memory is reached: the answer is the same under any memory limit
    that leaves room for main's own objects and the interpreter's need (the tool's text, THE BOUNDS).
    Once every distinct tree is read inside those bounds, the count with a tree named twice counted twice is made
    over the kept pairs (object ids name no cycle). Gives (count, past): count None where the walk stopped before
    the count was whole (the line then says "more than", never a count it did not take)."""
    memo, kids, capped = {}, {}, set()
    total, used = [first], [spent]

    def children(key, b_ents, h_ents):
        gb, direct, subs = group(b_ents), 0, []
        for e in h_ents:
            held = gb.get(e.name, [])
            if any(e.same(x) for x in held):
                continue
            direct += 1
            if not below(e):
                continue
            if len(held) == 1 and below(held[0]) and held[0].oid == e.oid:
                continue   # THE IDS FIRST (V28 b): a tree whose id EQUALS its twin's is never opened, whatever the
                #            mode's text says (`040000` beside `40000` included): nothing beneath it is added
            twin = held[0] if len(held) == 1 and held[0].is_folder() else None
            subs.append((twin.oid if twin is not None else None, e.oid))
        kids[key] = (direct, subs)

    def read(key):
        side = []   # THE IDS FIRST (V28 b): the base twin's entries asked beside the head tree's (twin_known)
        try:
            return read_one(key, side)
        finally:   # BASE_WHOLE is emptied of this read's base sides on EVERY exit (twin_known's, Past, OverBound, a
            for s in side:   # setup error), so no entry outlives the read that made it
                if s[1] is not None:
                    BASE_WHOLE.pop(id(s[1]), None)

    def read_one(key, side):
        if len(kids) >= WALK_BOUND:
            raise Past()
        b_oid, h_oid = key
        b_ents = base_tree(git, b_oid, b"contributed/...", side) if b_oid is not None else []
        size = git.tree_size(h_oid)   # V28: the header alone, no byte read
        twin_size = (git.tree_size(b_oid) or 0) if b_oid is not None else 0
        if size is None:
            twin_known(git, side)
            children(key, b_ents, [])
            return
        used[0] += max(0, size - twin_size)
        if used[0] > TREE_BYTES_BOUND:   # V29: the sum past one tree's figure: refused before this one is read
            raise Past()
        gb = group(b_ents)
        entries, past = git.objects().stream_tree(
            h_oid, git.width, lambda e: not any(e.same(x) for x in gb.get(e.name, [])),
            WALK_BOUND - total[0], TREE_BYTES_BOUND + twin_size)
        if past:   # V29: the count summed as it streams is past the bound: nothing of this tree is kept
            raise Past()
        if entries is None:
            git.trees[h_oid] = None
            twin_known(git, side)
            children(key, b_ents, [])
            return
        git.held_modes(h_oid, entries)
        twin_known(git, side + [(h_oid, entries, False)])   # V30: each id asked once in the run; the ids first
        children(key, b_ents, entries)
        total[0] += kids[key][0]

    top = ("root", "root")
    children(top, under_b, under_h)
    try:
        stack = [(top, False)]   # each pair counted once its pairs beneath are (object ids name no cycle)
        while stack:
            key, expanded = stack.pop()
            if key in memo:
                continue
            direct, subs = kids[key]
            if expanded:
                if any(k not in memo for k in subs):
                    raise Past()   # cannot be where no object names itself; held so all the same
                if any(k in capped for k in subs):   # V27: a count held at its bound is never summed or compared
                    capped.add(key)
                    memo[key] = COUNT_SAID
                    continue
                whole = direct + sum(memo[k] for k in subs)
                if whole >= COUNT_SAID:
                    capped.add(key)
                memo[key] = min(whole, COUNT_SAID)   # held to a bound of its own, and then said as past the bound
                continue
            stack.append((key, True))
            for k in dict.fromkeys(subs):
                if k not in memo:
                    if k not in kids:
                        read(k)
                    stack.append((k, False))
    except Past:
        return None, True
    if top in capped:   # past the bound whatever it is (COUNT_SAID is past WALK_BOUND); said as such, not counted
        return None, True
    return memo[top], memo[top] > WALK_BOUND


def admit(git: Git, base: str, head: str):
    """V30: the judgement (judged), then, on every path that answers, the base's ledger read if no use has
    read it, and Git.know's put-off hash-only reads (Git.settle): each id read once in the run."""
    git.defer = True
    try:
        got = judged(git, base, head)
    finally:   # BASE_WHOLE holds nothing past the judgement, on every exit (an answer, a refusal, Past, a stop)
        BASE_WHOLE.clear()
    if git.ledger is not None:
        git.ledger.ids()
    git.settle()
    return got


def judged(git: Git, base: str, head: str):
    git.modes_stop = True   # V27: a mode longer than any git writes stops an admit run
    git.readable(base), git.readable(head)   # each judged commit in git's own form, else a setup error
    # (V25 with L4: the head was held by run_mode's peel with its `tree` line's object judged by its size at its
    # place, the base's top tree and one entry of the root's name, BEFORE it was read: a larger one is never read
    # there and is refused unread below, `changed_outside /`, exit 1)
    base_top, head_top = git.top_tree(base), git.top_tree(head)
    bt = git.tree(base_top, None, lazy=True)
    if bt is None:
        raise Setup("the base's top tree %s is no tree this tool reads" % base_top)
    over = ht = None
    if base_top == head_top:
        ht = bt   # equal ids: every entry is its own twin
    else:
        top_bound = git.tree_size(base_top) + ROOT_ENTRY_WIDEST + git.width
        try:   # V28 (a): the head's top tree is at most the base's top tree's size plus one entry of the root's name
            ht = git.tree(head_top, top_bound, lazy=True)
        except OverBound as e:
            over = e
    held = top_twins(bt, ht) if ht is not None else set()
    asked = top_asked(bt, ht)
    root_same = root_pair_equal(bt, ht)   # the revision of 00:15:48Z: the root's pair one id, nothing asked below
    for e in bt + (ht if ht is not None and ht is not bt else []):
        if id(e) in asked:
            git.know(e)
        else:
            # V2 AS REVISED AT 17:20:37Z: an entry byte-equal to its base twin (the mode's text as written, the
            #   name, the object id) is HELD BY V2 and nothing is asked of its object: not its bytes, its size or
            #   its kind; its kind is what its mode's text says in both trees (V15 (d) is of trees the tool
            #   opens at or under the root, and does not reach an unopened twin above it).
            # UNDER V2 AND V20 (d), AS REVISED AT 17:36:10Z: an entry outside the root that DIFFERS from its twin
            #   (or has none) is `changed_outside` at its name from the two entries as written, and its object is
            #   NOT ASKED either, so V20 (d) does not arise there, whether that object stands in the store or not
            e.kind = git_kind(e.mode)
    why = held_whole(bt, False)
    if why:
        raise Setup("the base's top tree %s is not held whole: %s" % (base_top, why))
    # UNDER V5, THE BASE's LEDGER IS READ ONLY WHERE THE RULE NEEDS IT (00:15:48Z): found (and later read once by
    #   its first use) only where the root's pair of ids differ; where it is equal, the head adds nothing under the
    #   root and is judged from the top entries alone, the ledger's file present or absent
    # (the ruling of 01:33:17Z) a head whose top tree is not read has no pair, and one naming the
    #   root twice is answered from the top entries: neither has the base's ledger read
    no_pair = over is not None or ht is None or root_twice(ht)
    ledger = git.ledger = None if root_same or no_pair else base_ledger(git, bt, base)
    if base_top == head_top:
        return [], merged([("empty", "contributed/", "the head's tree is the base's: nothing is contributed")])
    if over is not None:
        e = over
        return [], merged([("changed_outside", "/", "the head's top tree is %d bytes, over its bound of %d (the base's "
                                                    "top tree's size and one entry of contributed with a mode of six "
                                                    "digits, V31): refused unread, "
                                                    "its size asked of the store (V28)" % (e.size, e.bound))])
    if ht is None:
        raise Setup("the head's top tree %s is no tree this tool reads" % head_top)
    faults = []   # (code, at, why)

    def refuse(code, at, why):   # V27: the place kept whole beside its printed text, the key merged by
        faults.append((code, shown(at) if isinstance(at, bytes) else at, why, at))

    # V2: outside the root, entry by entry, nothing beneath an equal object walked
    gb, gh = group(bt), group(ht)
    for n in sorted(set(gb) | set(gh)):
        if n == ROOT_NAME:
            continue
        b, h = gb.get(n, []), gh.get(n, [])
        if same_list(b, h):
            continue
        why = "named %d times" % len(h) if len(h) > 1 else "added" if not b else "removed" if not h else \
            "re-moded (its mode written %s, the base's %s)" % (shown(h[0].mode), shown(b[0].mode)) \
            if h[0].mode != b[0].mode else "changed"
        if not b and not kept(n) and b"/" in n:
            why = "added, a name that holds a slash"
        refuse("changed_outside", n, "an entry outside contributed/ is %s" % why)
    # V15 on the head's top tree (its faults outside the root are changed_outside at the name; the root's own count
    # and mode are V3's entry_kind below); git's order (V2, V12): the entries but `contributed` held among themselves,
    # `contributed` held against the entries on either side of it, so a root out of its place is named at its own name
    for fault, i in hold_tree(ht, False):
        if fault not in ("order", "unsure") and ht[i].name != ROOT_NAME:
            refuse("changed_outside", ht[i].name, "an entry outside contributed/: %s" % HOLD_WHY[fault])
    late_top = out_of_order([e for e in ht if e.name != ROOT_NAME])   # V15 (a): over every entry, whatever its fault
    #   (a name refused above and out of order too is one line: the same code at the same whole name, merged)
    for e in ht:
        if id(e) in late_top:
            refuse("changed_outside", e.name, "an entry outside contributed/ does not stand in git's order")
    for i, e in enumerate(ht):
        if e.name == ROOT_NAME and len(gh[ROOT_NAME]) == 1 and (id(e) in out_of_order(ht[max(i - 1, 0):i + 1]) or
                                                                out_of_order(ht[i:i + 2])):
            refuse("changed_outside", "contributed", "contributed does not stand in git's order in the head's top tree")

    # V3: the root itself, then what the base holds under it
    hc, bc = gh.get(ROOT_NAME, []), gb.get(ROOT_NAME, [])
    if len(bc) > 1 or (bc and not bc[0].is_folder()):
        raise Setup("the base's contributed is not one folder")
    base_side = []   # THE IDS FIRST (V28 b): the base's root tree read, its entries asked beside the head's (twin_known)
    # THE ROOT's OWN PAIR (00:15:48Z): where the two root entries hold one id, the base's root tree is not read and
    #   nothing beneath it is asked; the two entries as written give the answer below (empty, or the entry's line)
    under_b = base_tree(git, bc[0].oid, b"contributed", base_side) if bc and not root_same and len(hc) <= 1 else []
    if not root_same and len(hc) <= 1 and not (len(hc) == 1 and hc[0].is_folder() and hc[0].oid != git.empty_tree and not (bc and hc[0].oid == bc[0].oid)
            and git.tree_size(hc[0].oid) is not None):
        twin_known(git, base_side)   # no walk of the root's pair follows: the base's entries asked here
        base_side = []
    if len(hc) > 1:   # V2 and V12: an entry of the top tree named twice is changed_outside at that name, the root's too
        refuse("changed_outside", "contributed", "contributed is named %d times in the head's top tree" % len(hc))
        return [], merged(faults)
    folders = {}   # id -> {name: (oid, size), or None for an entry that stands and is refused (its blob read once
    #   and hashed at Git.settle, never by this walk)}
    if hc and (not hc[0].is_folder() or (not root_same and git.tree_size(hc[0].oid) is None)):
        refuse("entry_kind", "contributed", "contributed is not one entry of mode %o holding a tree (mode %s)"
               % (0o40000, shown(hc[0].mode)))
        return [], merged(faults)
    if hc and hc[0].oid == git.empty_tree and not root_same:
        # V17 OF THE ROOT's OWN ENTRY: `contributed` naming the empty tree is `entry_kind` at its place,
        # one line (git writes no entry naming an empty tree), beside the base's paths it no longer holds
        gone = list(leaves(git, bc, b"")) if bc else []
        if not faults and not gone:
            # V17 FOR `admit` (its own second sentence, as revised at 08:39:42Z): a head whose whole change is
            #   the root's own entry naming the empty tree adds no path at all: `empty`, D3's first code, the same
            #   answer as an empty tree one level down; `entry_kind` stays for an empty tree BESIDE other changes
            return [], merged([("empty", "contributed/", "the change adds no path under contributed/: what differs is "
                                                         "the root's own entry naming the empty tree, which git never "
                                                         "writes")])
        for p in gone:
            refuse("not_added", p, "a path the base holds under contributed/ is deleted")
        refuse("entry_kind", "contributed", "contributed names the empty tree, which git never writes (V17, of the "
                                            "root's own entry)")
        return [], merged(faults)
    if not hc and bc:
        for p in leaves(git, bc, b""):
            refuse("not_added", p, "a path the base holds under contributed/ is deleted")
        return [], merged(faults)
    if not hc or (bc and hc[0].oid == bc[0].oid):
        return [], merged(faults) if faults else \
            merged([("empty", "contributed/", "nothing under contributed/ differs from the base")])
    # L3: the head's root tree read entry by entry against the base's, its added entries counted as the read goes,
    # stopping at the first past the bound with the bound's one line. V15 is then asked of what was read; where both
    # would apply (the read stopped, and what was read is off V15 too), the bound's refusal is the one said.
    try:
        return admit_root(git, faults, refuse, hc, bc, under_b, ledger, base_side[0] if base_side else None)
    except OverBound as e:   # V28 (a): inside the root, the root's own refusal (V11's line), the object unread
        refuse("bytes_form", "contributed/", "a tree under contributed/ is %d bytes, over the bound of what may be "
                                             "added there, %d (V11's figure times the longest admitted entry, "
                                             "beyond its base twin): refused unread, its size asked of the store "
                                             "(V28); no count of its entries is taken" % (e.size, e.bound))
        return [], merged(faults)


def admit_root(git, faults, refuse, hc, bc, under_b, ledger, base_side=None):
    """`admit` under the root, once the top tree is held (V3 on): the walk, the count and the five files."""
    git.blobs_opened_only = True   # V30: under the root a blob is read only where a file of the five is opened
    folders = {}
    under_h, count, past = git.root_tree(hc[0].oid, under_b, WALK_BOUND,
                                         git.tree_size(bc[0].oid) + TREE_BYTES_BOUND if bc else TREE_BYTES_BOUND,
                                         base_side)
    if past:
        refuse("bytes_form", "contributed/",
               "more than %d entries added under contributed/ (the read of the root's tree stops at the first "
               "added entry past the bound)" % WALK_BOUND)
        return [], merged(faults)
    if under_h is None:
        refuse("entry_kind", "contributed", "contributed is not one entry of mode %o holding a tree (its bytes are "
                                            "no tree)" % 0o40000)
        return [], merged(faults)
    root_size = git.tree_size(hc[0].oid) or 0
    count, past = added_count(git, under_b, under_h, count,
                              max(0, root_size - ((git.tree_size(bc[0].oid) or 0) if bc else 0)))
    if past:   # V16 with V29: one line under the root, and no other
        refuse("bytes_form", "contributed/",
               "%d entries added under contributed/: more than %d, the bound" % (count, WALK_BOUND)
               if count is not None else
               "more than %d entries added under contributed/ (V29: the count, summed as each tree streams, or the "
               "sum of the bytes of the trees read under the root, passed its bound; the walk stopped there and "
               "no count past it is said)" % WALK_BOUND)
        return [], merged(faults)
    if not faults and not adds_path(git, under_b, under_h):
        # V17: the change adds no path at all (what differs under the root is empty trees only, wherever they sit,
        # whatever their names, modes or counts, and folders holding nothing else): `empty`, one line
        return [], merged([("empty", "contributed/", "the change adds no path under contributed/: what differs is "
                                                     "empty trees only, which git never writes")])

    def held(b_ents, h_ents, prefix, top):
        """V3 and V15 under the root. Each name the base holds is byte-equal in the head, else not_added at its path
        (walked down where both are one folder); a held folder's own tree off V15 is not_added at the folder. The
        root's own tree off git's order is entry_kind at `contributed`. Names the base does not hold: added, returned
        at the root's top level (judged there), not_added below."""
        gb, gh = group(b_ents), group(h_ents)
        fault_at = {}
        for fault, i in hold_tree(h_ents):
            if fault == "order":
                if top:
                    refuse("entry_kind", "contributed", "the root's tree: %s" % HOLD_WHY[fault])
                else:
                    refuse("not_added", prefix[:-1], "a folder the base holds under contributed/ is re-written: %s"
                           % HOLD_WHY[fault])
            elif fault != "unsure":   # each such name is refused by "long" already (hold_tree)
                fault_at.setdefault(h_ents[i].name, fault)
        added = []
        for n in sorted(set(gb) | set(gh)):
            p, b, h = prefix + n, gb.get(n, []), gh.get(n, [])
            if not b:
                if top:
                    added.append(n)
                elif all(hollow(git, e) for e in h):   # V17: an empty tree in a held folder is entry_kind at it
                    for q in empty_leaves(git, h, prefix):
                        refuse("entry_kind", q, "an added entry names an empty tree, which git never writes")
                else:
                    refuse("not_added", p, "a path is added inside a folder the base holds under contributed/")
                continue
            if same_list(b, h):
                continue
            if not h:
                for q in leaves(git, b, prefix):
                    refuse("not_added", q, "a path the base holds under contributed/ is deleted or renamed")
            elif len(h) == 1 and h[0].is_folder() and b[0].is_folder() and h[0].oid != b[0].oid \
                    and git.tree(h[0].oid, TREE_BYTES_BOUND + (git.tree_size(b[0].oid) or 0)) is not None:
                held(base_tree(git, b[0].oid, p), git.tree(h[0].oid, TREE_BYTES_BOUND + (git.tree_size(b[0].oid)
                                                                                              or 0)),
                     p + b"/", False)
            else:
                why = "named %d times" % len(h) if len(h) > 1 else "re-moded" if h[0].mode != b[0].mode else \
                    HOLD_WHY[fault_at[n]] if n in fault_at else "changed"
                refuse("not_added", p, "a path the base holds under contributed/ is %s" % why)
        return added, gh

    added, gh_root = held(under_b, under_h, ROOT, True)

    def judge(ents, prefix, contribution=None):
        """V4 and V15 on an added folder's tree: the tree off git's order is entry_kind at the folder; each entry off
        its form is entry_kind at its path (an empty tree V17's); in a contribution, each name of the five stands as a
        file to be read or is refused as an entry; elsewhere every path is folder_name. A folder named as one of the
        five is that name standing, refused once (folder_name beneath it, never also file_missing)."""
        stack = [(prefix, ents, contribution)]
        while stack:
            pre, es, mine = stack.pop()
            g = group(es)
            if any(fault == "order" for fault, _ in hold_tree(es)):
                refuse("entry_kind", pre[:-1], "an added folder: %s" % HOLD_WHY["order"])
            for n in sorted(g):
                p, why = pre + n, entry_fault(g[n])
                standing = mine is not None and not kept(n) and n in NAME_BYTES
                if why:
                    refuse("entry_kind", p, why)
                    if standing:
                        mine[n.decode("ascii")] = None   # stands, refused as an entry (its blob hashed at settle)
                    continue
                e = g[n][0]
                if below(e):
                    sub = git.tree(e.oid)
                    if sub is None:
                        refuse("entry_kind", p, "an added folder is no tree this tool reads")
                    else:
                        stack.append((p + b"/", sub, None))
                    if standing:
                        mine[n.decode("ascii")] = None   # ROW.json as a folder: folder_name alone (V18)
                    continue
                if mine is None:
                    refuse("folder_name", p, "an added path is not contributed/<64 lower-case hex>/<file>")
                elif not standing:
                    refuse("file_name", p, "a file whose name is none of ROW.json, CITES.json, RECORD.json, "
                                           "READ.txt, SECOND.txt")
                else:
                    mine[n.decode("ascii")] = (e.oid, e.size)

    for n in added:   # V4 and V15: each added entry at the root's top level
        p, same, why = ROOT + n, gh_root[n], entry_fault(gh_root[n])
        if why:
            e = same[0]
            refuse("entry_kind", p, why)
            continue
        e = same[0]
        if not below(e):
            refuse("folder_name", p, "an added path is not contributed/<64 lower-case hex>/<file>")
            continue
        sub = git.tree(e.oid)
        if sub is None:
            refuse("entry_kind", p, "an added folder is no tree this tool reads")
            continue
        if kept(n) or re.fullmatch(rb"[0-9a-f]{64}", n) is None:
            judge(sub, p + b"/")
            continue
        judge(sub, p + b"/", folders.setdefault(n.decode("ascii"), {}))

    planned = {}   # V30: (name, blob id) -> the folders still to judge it; every use counted first, so a blob named
    for fid in folders:   # by many folders is read, hashed and judged ONCE, and what was learnt of it (its form's
        for n in NAMES:   # fault, or its parsed value) is held only until the last folder that names it
            e = folders[fid].get(n)
            if e is not None and e[1] is not None and e[1] <= BOUND[n]:
                planned[(n, e[0])] = planned.get((n, e[0]), 0) + 1
    names_of = {}   # V30: blob id -> every name it stands under; its one read is judged under each of them
    for n, oid in planned:
        git.plan(oid, 1)
        names_of.setdefault(oid, set()).add(n)
    learnt = {}
    finite_blobs = {(name, entry[0]) for name, entry in folders.get(FINITE_ID, {}).items() if entry is not None}

    def judged_bytes(n, data, oid):
        if len(data) > BOUND[n]:
            return ("bytes_form", "over its bound of %d bytes" % BOUND[n], None)
        why, value = bytes_fault(n, data)
        kwhy = KEYS_CHECK[n](value) if not why and n in KEYS_CHECK else None
        return ("bytes_form", why, None) if why else ("keys", kwhy, value if (n, oid) in finite_blobs else None) if kwhy else (None, None, value)

    def judged_file(n, oid, here):
        """(code, why, value) of one blob as the file `n`: read, hashed and judged once in the run (V30)."""
        key = (n, oid)
        got = learnt.get(key)
        if got is None:
            names = names_of.get(oid, {n}) | {n}
            data = git.blob(oid, "the head's %s%s" % (here, n), max(BOUND[m] for m in names))   # V28: size first
            for m in sorted(names):   # V30: the one read learns what every later use of the id asks
                if (m, oid) in planned and (m, oid) not in learnt:
                    learnt[(m, oid)] = judged_bytes(m, data, oid)
            del data   # V30: the bytes end with the use that asked them
            got = learnt.setdefault(key, ("bytes_form", "over its bound of %d bytes" % BOUND[n], None))
        planned[key] -= 1
        if planned[key] <= 0:
            learnt.pop(key, None)
        return got

    if ledger.oid in names_of:   # V30: the ledger's id is a file of the five too: ONE read serves both
        names = names_of[ledger.oid]
        data = git.blob(ledger.oid, "the base's premises/PREMISES.json", max(BOUND[m] for m in names))
        for m in sorted(names):
            learnt[(m, ledger.oid)] = judged_bytes(m, data, ledger.oid)
        ledger.learn(data)
        del data   # V30: the bytes end with the uses that asked them
    for fid in sorted(folders):
        entries = folders[fid]
        here = "contributed/%s/" % fid
        for n in REQUIRED:
            if n not in entries:
                refuse("file_missing", here + n, "a contribution without its required %s" % n)
        good = {}   # name -> parsed value, for files on their form and keys
        for n in NAMES:
            e = entries.get(n)
            if e is None:
                continue
            if e[1] is None or e[1] > BOUND[n]:
                refuse("bytes_form", here + n, "over its bound of %d bytes (or of a size the store does not give)"
                       % BOUND[n])
                continue
            code, why, value = judged_file(n, e[0], here)   # V30: read, hashed and judged once by its id
            if code and (code != "keys" or fid != FINITE_ID):
                refuse(code, here + n, why)
                continue
            good[n] = value
        if fid == FINITE_ID:
            if (fid not in ledger or ledger.finite_rows != [True]
                    or not finite_base_file(git, ledger.base, FINITE_REGISTRATION, FINITE_REGISTRATION_SHA)
                    or not finite_base_file(git, ledger.base, FINITE_SOURCE, FINITE_SOURCE_SHA)):
                refuse("finite_unregistered", here + "ROW.json", "the protected base does not enroll this exact row, slot and source")
            for name, why in finite_faults(good):
                refuse(why, here + name, why)
            continue
        row, cites, record = good.get("ROW.json"), good.get("CITES.json"), good.get("RECORD.json")
        if row is not None:
            if content_key(row["artefact"]["sha"], row["statement"]) != row["id"]:
                refuse("id_key", here + "ROW.json", "the id is not the content key of the artefact's sha and the "
                                                    "statement")
            elif row["id"] != fid:
                refuse("id_key", here + "ROW.json", "the id is not the folder's name")
        if fid in ledger:
            refuse("id_in_ledger", fid, "the id is a row of the base's premises/PREMISES.json")
        if cites is not None:
            whys = []
            if cites["premise"] != fid:
                whys.append("premise is not the folder's id")
            if row is not None and cites["scope"] != row["scope"]:
                whys.append("scope is not ROW.json's")
            if row is not None and cites["archive"]["sha256"] != row["artefact"]["sha"]:
                whys.append("archive.sha256 is not ROW.json's artefact.sha")
            if record is not None:
                named = {int(x["clause"][1:]) for x in cites["cites"]}   # each at most nine digits, held so above
                if any(k > record["clauses"] for k in named):
                    whys.append("a cite names a clause beyond RECORD.json's clauses")
                if any(k not in named for k in range(1, record["clauses"] + 1)):
                    whys.append("a clause of RECORD.json's clauses has no cite")
            if whys:
                refuse("files_disagree", here + "CITES.json", "; ".join(whys))
        if record is not None:
            whys = []
            if record["premise"] != fid:
                whys.append("premise is not the folder's id")
            if cites is not None and cites["scope"] == CPYTHON_SCOPE and record["release"] != \
                    re.fullmatch(CPYTHON_ARCHIVE, cites["archive"]["name"], re.ASCII).group(1):
                whys.append("release is not the three numbers of CITES.json's archive name")
            if cites is not None and scope_release(cites["scope"]) not in (None, record["release"]):
                whys.append("release is not the release CITES.json's scope names")
            if "READ.txt" in good and record["read"]["sha256"] != hashlib.sha256(good["READ.txt"]).hexdigest():
                whys.append("read.sha256 is not the sha256 of READ.txt")
            if entries.get("SECOND.txt", True) is None:
                pass   # SECOND.txt stands as no regular file: refused as an entry, so its agreement is not judged
            elif record["second"] is None and "SECOND.txt" in entries:
                whys.append("second is null and SECOND.txt stands")
            elif record["second"] is not None and "SECOND.txt" not in entries:
                whys.append("second names SECOND.txt and it does not stand")
            elif record["second"] is not None and "SECOND.txt" in good \
                    and record["second"]["sha256"] != hashlib.sha256(good["SECOND.txt"]).hexdigest():
                whys.append("second.sha256 is not the sha256 of SECOND.txt")
            if whys:
                refuse("files_disagree", here + "RECORD.json", "; ".join(whys))
    if len(folders) > CONTRIBUTIONS_BOUND:
        refuse("too_many", "contributed/", "%d contributions, more than %d in one pull request"
               % (len(folders), CONTRIBUTIONS_BOUND))
    if not faults and not folders:
        refuse("empty", "contributed/", "no contribution stands under contributed/: nothing is contributed")
    return sorted(folders), merged(faults)


def fault_key(f):
    """V27: the key a fault is merged by, NEVER A CUT OR PRINTED TEXT: the fault's own key where it carries
    one (the whole-keyed bytes of its place, whose long names hold their whole digests), else its place as given
    (a text the tool wrote, never cut), as bytes, so a place said by text and by name bytes is one place."""
    key = f[3] if len(f) > 3 else f[1]
    return f[0], key.encode("utf-8", "surrogateescape") if isinstance(key, str) else key


def merged(faults):
    """One line per fault's whole key (fault_key: its code and its place, by whole digests, never by a printed
    text): its reasons joined; sorted as the lines print."""
    out, shown_at = {}, {}
    for f in faults:
        k = fault_key(f)
        shown_at.setdefault(k, f[1])
        out.setdefault(k, [])
        if f[2] not in out[k]:
            out[k].append(f[2])
    return sorted(({"code": k[0], "at": shown_at[k], "why": "; ".join(w)} for k, w in out.items()), key=line)


def line(f) -> str:
    return "REFUSED %s %s: %s" % (f["code"], f["at"], f["why"])


# -- authored

def matches(identity: bytes, ident: bytes) -> bool:
    """The identity's text against one raw `author` or `committer` line: equal to its name or to its email, each
    whole (the loud side: either matches; THE IDENTITY IS ONE TEXT, and one holding `<` or `>` never reaches here,
    refused at setup); and (V23, on EVERY line, with an address or without) a line
    whose text, after the spaces, tabs, carriage returns and line feeds at its start, BEGINS WITH THE IDENTITY
    FOLLOWED BY A SPACE is the identity's (`<identity> <time> <zone>`, `<identity> <email>`, `<identity> helper
    <email>`); a name that merely begins with the identity's letters, no space after them, is not."""
    name, email = ident_parts(ident)
    if ident.lstrip(GIT_SPACE).startswith(identity + b" "):
        return True   # V23: the line's text begins with the identity and a space (the loud side)
    return identity == name or (email is not None and identity == email)


def range_commits(git: Git, base: str, head: str) -> list:
    """V24 (b): the commits of BASE..HEAD, every one read raw and hashed (V25), walked by THIS TOOL from the raw
    commit objects and by no git command: those reachable from HEAD and not from BASE, oldest first (each commit
    after all of its parents in the range, parents taken in the order written). What is reachable from BASE is
    walked by the parents AS GIT READS THEM (the `parent` lines straight after a first `tree` line; a commit whose
    header is out of that form has none more), and what is reachable from HEAD by EVERY `parent` line its header
    holds, wherever it stands: both the loud side (the range is never smaller than git's own, so no commit git
    would count is left unjudged). A commit below BASE is read only for its parent lines and is never judged, so
    nothing of its header out of its place can stop the guard; a commit of the range is judged only where its
    author or committer line is the identity's (`authored`)."""
    seen_base, stack = set(), [base]
    while stack:
        c = stack.pop()
        if c in seen_base:
            continue
        seen_base.add(c)
        stack.extend(git.parents(c))
    git.main_own, git.base_top = seen_base, git.top_tree(base)   # MAIN's OWN: the base and what stands below it
    order, done, stack = [], set(), [(head, False)]
    while stack:
        c, ready = stack.pop()
        if ready:
            order.append(c)
            continue
        if c in done or c in seen_base:
            continue
        done.add(c)
        stack.append((c, True))
        for q in reversed(git.raw_commit(c).every_parent):
            if q not in done and q not in seen_base:
                stack.append((q, False))
    return order


def proper_folder(entries: list) -> bool:
    return len(entries) == 1 and entries[0].is_folder()


def walk_diff(git: Git, pre: bytes, before, after, out: list, budget: list, walk_added: bool = True,
              names: tuple = ()):
    """(path, what) for each path where two raw trees differ below one top-level entry: what is adds, deletes,
    re-modes or changes; a folder added or deleted is walked to its files; a name written twice or out of git's order
    is a change at that name. Equal object ids are not walked; an added entry is not walked where `walk_added` is
    False (inside the root, where an addition is the decider's). The names are joined only to be printed; nothing is
    judged by a joined path. `budget` bounds the differing entries walked (WALK_BOUND): past it, False; and V29's sum
    of the bytes of the trees it reads (budget[1]: the commit's side beyond each twin, and a tree read on the
    parent's side alone, each size asked first): past TREE_BYTES_BOUND, False. V28 b, c: it walks UNDER THE ROOT
    only (the commit's root, or the parent's root the commit removes); outside the root top_diff names the top-level
    entry and walks nothing."""
    stack = [(pre, names, before, after, None)]
    while stack:
        pre, names, b_ents, a_ents, taint = stack.pop()
        gb, ga = group(b_ents or []), group(a_ents or [])
        long_folders = set()
        if pre.endswith(b"/"):   # V15: a tree of the PARENT's side opened here (its id not the commit's) is held by
            #                       the one function too; its order and uniqueness are facts of the object (V15 a)
            for fault, i in hold_tree(b_ents or [], False):
                if fault in ("order", "unsure", "twice"):
                    out.append((Path(pre[:-1], names), "re-writes a tree the parent holds off git's form (%s) at"
                                % HOLD_WHY[fault]))
                    break
        if walk_added:
            late = out_of_order(a_ents or [])
        else:   # V15 inside the root: every tree object opened (its id not the parent's) is held whole, added ones too
            late = set()
            for fault, i in hold_tree(a_ents or []):
                if fault == "long" and len(ga.get(a_ents[i].name, [])) == 1 and below(a_ents[i]):
                    if same_list(gb.get(a_ents[i].name, []), ga[a_ents[i].name]):
                        # THE LOUD SIDE FOR BOTH: a KEPT folder whose name is past the bound, in a tree the
                        # commit writes anew, is RED at its path as its file twin is (it is walked no further)
                        out.append((Path(pre + a_ents[i].name, names + (a_ents[i].name,)), "writes a tree off git's form (%s) at" % HOLD_WHY[fault]))
                        continue
                    long_folders.add(a_ents[i].name)   # said at each file beneath it, as the walk names a path
                    continue
                out.append((Path(pre[:-1], names) if fault in ("order", "unsure") else
                            Path(pre + a_ents[i].name, names + (a_ents[i].name,)),
                            "writes a tree off git's form (%s) at" % HOLD_WHY[fault]))
        for n in sorted(set(gb) | set(ga)):
            p, b, a = Path(pre + n, names + (n,)), gb.get(n, []), ga.get(n, [])
            if same_list(b, a) and not any(id(e) in late for e in a):
                continue
            budget[0] += 1
            if budget[0] > WALK_BOUND:
                return False
            if not b and not walk_added:
                out.append((p, "adds"))   # its content is the decider's; its form is held as it is walked
                here = taint or ("writes a tree off git's form (%s) at" % HOLD_WHY["long"]
                                 if n in long_folders else None)
                if len(a) == 1 and below(a[0]):
                    # V29 in authored: the sum of the bytes of the trees read under the root is bounded by one tree's
                    # figure, each size asked before the tree is read; past it, the walk stops before this one
                    budget[1] += git.v29_cost(a[0].oid, p.names, git.after_commit)
                    if budget[1] > TREE_BYTES_BOUND:
                        return False
                at = git.tree(a[0].oid) if len(a) == 1 and below(a[0]) \
                    and (git.tree_size(a[0].oid) or 0) <= TREE_BYTES_BOUND else None
                if len(a) == 1 and below(a[0]) and (git.tree_size(a[0].oid) or 0) > TREE_BYTES_BOUND:
                    return False   # an added tree larger than the walk's bound could hold: past it before it is read
                if here and not (len(a) == 1 and below(a[0])):
                    out.append((p, here))   # a file beneath a name past the bound: the path the walk names
                if at:
                    stack.append((p + b"/", p.names, [], at, here))
                elif here and len(a) == 1 and below(a[0]):
                    out.append((p, here))
                elif any(below(x) and git.tree(x.oid) is None for x in a):
                    # V15 in BOTH modes: a tree object under the root whose bytes do not parse is refused at its path
                    out.append((p, "writes a tree object whose bytes are no tree at"))
                continue
            if len(b) > 1 or len(a) > 1 or any(id(e) in late for e in a):
                out.append((p, "changes"))
                continue
            if len(b) == 1 and len(a) == 1 and below(b[0]) and below(a[0]) and b[0].oid == a[0].oid:
                # THE IDS FIRST (V28 b): a tree whose id EQUALS its twin's is never opened and its size never asked,
                # whatever the mode's text says (`040000` beside `40000` included): the entry alone is the line
                out.append((p, "re-modes" if b[0].mode != a[0].mode else "changes"))
                continue
            # V29 OF EVERY WALK, BOTH SIDES: every tree this pair opens under the root, the parent's side
            # and the commit's side alike, is summed in the walk's one sum (Git.v29_cost: main's own adds nothing),
            # each size asked before either is read; past the one-tree figure the walk stops before reading them
            if b and below(b[0]):
                budget[1] += git.v29_cost(b[0].oid, p.names, git.before_commit)
            if a and below(a[0]):
                budget[1] += git.v29_cost(a[0].oid, p.names, git.after_commit)
            if budget[1] > TREE_BYTES_BOUND:
                return False
            try:   # MAIN's OWN (V28): the parent's side is bounded where the parent is a commit of the range
                bs = lazy_side(git, b[0].oid, git.before_bound(p.names)) if b and below(b[0]) else None
            except OverBound as e:
                e.place, e.whose = p, "the parent's"
                raise
            bt = bs[1] if bs else None
            try:   # V28 (a): the commit's side asked its size first, bounded beyond its parent twin's
                sa = lazy_side(git, a[0].oid, TREE_BYTES_BOUND + ((git.tree_size(b[0].oid) or 0) if b and below(b[0])
                                                                  else 0)) if a and below(a[0]) else None
            except OverBound as e:
                twin_known(git, [bs] if bs else [])
                out.append((p, "writes a tree of %d bytes, over its bound of %d, refused unread (V28), at"
                            % (e.size, e.bound)))
                continue
            at = sa[1] if sa else None
            twin_known(git, [x for x in (bs, sa) if x])   # THE IDS FIRST one level down: an equal twin unasked
            if (b and below(b[0]) and bt is None) or (a and below(a[0]) and at is None):
                # V15: a tree either side holds whose bytes are no tree is never read as an empty one: the path
                out.append((p, "writes a tree object whose bytes are no tree at" if a and below(a[0]) and at is None
                            else "re-writes a tree the parent holds whose bytes are no tree at"))
                continue
            if b and a and b[0].mode == a[0].mode and bt is not None and at is not None:
                # a KEPT folder whose name is past NAME_BOUND (the parent holds it; the commit writes it anew): what
                # the commit writes beneath it is refused at each path the walk names, as for an added one
                stack.append((p + b"/", p.names, bt, at, taint or ("writes a tree off git's form (%s) at" % HOLD_WHY["long"]
                                                         if n in long_folders else None)))
            elif not b and at:
                stack.append((p + b"/", p.names, [], at, taint))
            elif not a and bt:
                stack.append((p + b"/", p.names, bt, [], taint))
            else:
                out.append((p, "adds" if not b else "deletes" if not a else
                            "re-modes" if b[0].mode != a[0].mode else "changes"))
    return True


PAST_WALK = "past"   # top_diff's word where the walk under the root stopped at its bound (V11, V29)


def top_diff(git: Git, before: list, after: list) -> list:
    """(path, what, inside) for each place two raw top trees differ, judged at the TOP-LEVEL ENTRY as written (V10):
    every top-level entry but the one named exactly `contributed` that differs from the parent's is outside the root,
    whatever its name holds (a name with a slash among them); under `contributed`, where both stand as one folder of
    mode `40000`, the walk names each path inside. Additions inside are returned with inside True."""
    out = []
    before, after = git.root_known(before, after)   # THE ROOT's OWN PAIR (00:15:48Z): asked only where its ids
    #   differ; an id-equal pair's kinds are its own copies' (01:33:17Z), the kept entries untouched
    gb, ga = group(before), group(after)
    late = out_of_order(after)
    if not same_list(before, after):   # V15: the parent's top tree, opened, held by the one function too
        for fault, i in hold_tree(before, False):
            if fault in ("order", "unsure", "twice"):
                out.append((before[i].name, "re-writes a top tree the parent holds off git's form (%s) at"
                            % HOLD_WHY[fault], False))
                break
    for n in sorted(set(gb) | set(ga)):
        b, a = gb.get(n, []), ga.get(n, [])
        if same_list(b, a) and not any(id(e) in late for e in a):
            continue
        if n != ROOT_NAME:
            # V28 b, c AND V29: OUTSIDE THE ROOT THE TOOL DESCENDS ONLY TO NAME THE FIRST DIFFERING PATH,
            # and where the top tree's two ids for an entry outside the root differ, that entry's name IS the first
            # differing path: the line is made from the two entries alone (mode as written, name, id), and nothing
            # below either is read, so the answer is the same on a small machine and a large one, in bounded time
            if len(b) == 1 and len(a) == 1 and not any(id(e) in late for e in a):
                what = "re-modes" if b[0].mode != a[0].mode else "changes"
            elif not b and len(a) == 1 and not any(id(e) in late for e in a):
                what = "adds"
            elif not a and len(b) == 1:
                what = "deletes"
            else:
                what = "changes"   # named twice, or out of git's order: a change at that name
            out.append((Path(n, (n,)), what, False))
            continue
        if len(a) == 1 and len(b) <= 1 and a[0].is_folder() and a[0].oid == git.empty_tree and \
                not any(id(e) in late for e in a):
            # V17 OF THE ROOT's OWN ENTRY: the top tree's entry `contributed` naming the EMPTY TREE is a
            # walk line of its own, RED at its place with V17's fault (git writes no entry naming an empty tree),
            # on an undo as on any other commit: the undo test cannot silence it (it is no removal line). An exact
            # undo of the root's last landing REMOVES the root's entry, as git's own removal writes it
            out.append((Path(n, (n,)), "writes the root's own entry naming the empty tree %s (V17: git writes no such "
                        "entry)" % a[0].oid, False))
            if b and proper_folder(b):
                # what the parent's root held is DELETED by this commit, walked as a removed root is (its paths
                # named, V29's sum held), so the undo test judges those deletions; the V17 line above stays, its own
                found, budget = [], [0, 0]
                if walk_diff(git, b"", b, [], found, budget):
                    out.extend((p, what, True) for p, what in found)
                else:
                    out.append((Path(n, (n,)), "deletes", True))
            continue
        if any(id(e) in late for e in a) or len(a) > 1 or (a and not proper_folder(a)) or \
                (b and a and not proper_folder(b)):
            out.append((Path(n, (n,)), "%s the root's own entry out of its one form (it names %s)"
                        % ("changes" if b else "adds", ", ".join(e.oid for e in a) or "nothing"), False))
            continue
        if not a:
            found, budget = [], [0, 0]
            if walk_diff(git, b"", b, [], found, budget):
                out.extend((p, what, True) for p, what in found)
            else:
                out.append((Path(n, (n,)), "deletes", True))
            continue
        root_bound = TREE_BYTES_BOUND + ((git.tree_size(b[0].oid) or 0) if b else 0)
        try:   # V28 (a): the commit's root tree asked its size first, bounded beyond the parent's root tree
            git.objects().bounded(a[0].oid, root_bound)
            if b:
                git.objects().bounded(b[0].oid, git.before_bound((ROOT_NAME,)))
        except OverBound as e:
            if e.oid != a[0].oid:   # MAIN's OWN (V28): the parent's root tree over its bound, refused unread
                e.place, e.whose = Path(n, (n,)), "the parent's"
                raise
            out.append((Path(n, (n,)), "writes a root tree of %d bytes, over its bound of %d, refused unread (V28), at"
                        % (e.size, e.bound), False))
            continue
        # V29, BOTH SIDES: the two root trees are the walk's first bytes, summed before either is read
        spent = git.v29_cost(a[0].oid, (ROOT_NAME,), git.after_commit) + \
            (git.v29_cost(b[0].oid, (ROOT_NAME,), git.before_commit) if b else 0)
        if spent > TREE_BYTES_BOUND:
            out.append((Path(ROOT, (ROOT_NAME,)), PAST_WALK, True))
            continue
        sa = lazy_side(git, a[0].oid, root_bound)
        if sa[1] is None:   # V15 in both modes: the root's own tree object, its bytes no tree
            git.trees.setdefault(a[0].oid, None)
            out.append((Path(n, (n,)), "writes a tree object whose bytes are no tree at", False))
            continue
        try:   # MAIN's OWN (V28): the parent's root tree bounded where the parent is a commit of the range
            bs = lazy_side(git, b[0].oid, git.before_bound((ROOT_NAME,))) if b else None
        except OverBound as e:
            twin_known(git, [sa])
            e.place, e.whose = Path(n, (n,)), "the parent's"
            raise
        broot = bs[1] if bs else []
        if b and broot is None:   # V15: the PARENT's root tree, its bytes no tree: never read as empty
            git.trees.setdefault(b[0].oid, None)
            twin_known(git, [sa])
            out.append((Path(n, (n,)), "re-writes a tree the parent holds whose bytes are no tree at", False))
            continue
        twin_known(git, ([bs] if bs else []) + [sa])   # THE IDS FIRST (V28 b): an equal twin's object unasked
        found, budget = [], [0, spent]
        if walk_diff(git, ROOT, broot, sa[1], found, budget, False, (ROOT_NAME,)):
            out.extend((p, what, True) for p, what in found)
        else:   # V29: the walk under the root stopped at its bound (entries, or the sum of the trees' bytes)
            out.append((Path(ROOT, (ROOT_NAME,)), PAST_WALK, True))
    return sorted(out)


def folded_form(identity: bytes, ident: bytes) -> bool:
    """V32: THE IDENTITY IN ANOTHER FORM IS NOBODY's. True where the raw `author` or `committer` line's name or address
    (or the line's text where it begins with the identity and a space, V23's form) EQUALS THE IDENTITY's WITH ASCII
    LETTER CASE FOLDED and is not byte-equal to it. Such a line is never matched as the identity (it gains none of
    its leave) and is not taken as another author: the commit is RED, `identity_form`, whatever it changes."""
    fold = identity.lower()
    name, email = ident_parts(ident)
    for v in (name, email):
        if v is not None and v.lower() == fold and v != identity:
            return True
    text = ident.lstrip(GIT_SPACE)
    return text.lower().startswith(fold + b" ") and not text.startswith(identity + b" ")


IDENTITY_WORD, NOBODY_WORD, ANOTHER_WORD = "the identity's", "nobody's", "another's"


def whose_line(identity: bytes, ident: bytes) -> str:
    """THE PREDICATE OF AN IDENTITY LINE:
    one raw `author` or `committer` line of a commit, after its header word, as `authored` and `whose` both read it.
    NOBODY's where V32's case-folded form holds of it (folded_form; said first, so such a line is never the
    identity's); THE IDENTITY's where the one text equals the line's name, trimmed as V18 trims it, or its address,
    each whole, or the line begins with the identity and a space (matches: V13's loud side, V23); else ANOTHER's."""
    if folded_form(identity, ident):
        return NOBODY_WORD
    if matches(identity, ident):
        return IDENTITY_WORD
    return ANOTHER_WORD


UNDO_PREFIX = b"contributed: undone "


def claims_undo(git: Git, c: str) -> bool:
    """V34 and V35, THE CLAIM IS THE TWENTY BYTES: whether commit `c`'s message begins `contributed: undone `, as
    learnt of its WHOLE message at the commit's one read (Learnt, V30)."""
    return git.header_object(c)[1].claims


def undo_of(git: Git, c: str):
    """V34 (b): the commit `c`'s undo message names (undo_named of its WHOLE message, learnt at its one read), or
    None."""
    return git.header_object(c)[1].named


def undo_named(width: int, message: bytes):
    """V34 (b): the commit an undo's message names, where the message is BYTE FOR BYTE `contributed: undone <id>` and
    one line feed, the id THE FULL ID in the store's own object format, lower-case hex (40 in a store of sha1, 64 in
    one of sha256; a prefix names nothing); else None. Asked once
    of a commit's WHOLE message, at the commit's one read (Learnt), never of a part of it."""
    if not (message.startswith(UNDO_PREFIX) and message.endswith(b"\n")):
        return None
    oid = message[len(UNDO_PREFIX):-1]
    if re.fullmatch(rb"[0-9a-f]{%d}" % (2 * width), oid):
        return oid.decode("ascii")
    return None


def file_diff(git: Git, before: list, after: list, bound: int):
    """V34 (e): {path (a tuple of whole names): (the parent's (mode, id) or None, the commit's or None)} for every
    FILE that differs between two raw trees, equal ids not walked, a folder added or removed walked to its files.
    None where it is not so read (a name written twice, a tree that does not parse, a kept long name, a mode git
    does not write) or where more than `bound` entries differ: such a change is never the exact removal V34 asks.
    V29 OF EVERY WALK: the bytes of the trees it opens are summed as walk_diff sums them (the commit's side beyond
    its twin; a tree on one side alone, whole; each size asked of the store first), and past TREE_BYTES_BOUND it
    stops with None before the next is read: no exact removal of one landing is that large."""
    before, after = git.root_known(before, after)   # THE ROOT's OWN PAIR (00:15:48Z): asked only where its ids
    #   differ; an id-equal pair's kinds are its own copies' (01:33:17Z), the kept entries untouched
    out, stack, seen, spent = {}, [((), before, after)], [0], [0]
    while stack:
        pre, b_ents, a_ents = stack.pop()
        gb, ga = group(b_ents or []), group(a_ents or [])
        for n in set(gb) | set(ga):
            b, a = gb.get(n, []), ga.get(n, [])
            if same_list(b, a):
                continue
            seen[0] += 1
            if seen[0] > bound or len(b) > 1 or len(a) > 1 or kept(n):
                return None
            bb, aa = (b[0] if b else None), (a[0] if a else None)
            if bb is not None and aa is not None and below(bb) and below(aa) and bb.oid == aa.oid:
                continue   # THE IDS FIRST (V28 b): a tree whose id EQUALS its twin's is never opened, whatever the
                #            mode's text says: no file beneath it differs
            sb = (git.tree_size(bb.oid) or 0) if bb is not None and below(bb) else None
            sa = (git.tree_size(aa.oid) or 0) if aa is not None and below(aa) else None
            spent[0] += (git.v29_cost(bb.oid, pre + (n,), git.before_commit) if sb is not None else 0) + \
                (git.v29_cost(aa.oid, pre + (n,), git.after_commit) if sa is not None else 0)   # both sides
            if spent[0] > TREE_BYTES_BOUND:
                return None
            try:   # MAIN's OWN (V28): the parent's side bounded where its commit is of the range
                bs = lazy_side(git, bb.oid, git.before_bound(pre + (n,))) if bb is not None and below(bb) else None
            except OverBound as e:
                e.place, e.whose = b"/".join(pre + (n,)), "a named landing's or its parent's"
                raise
            sub_b, sa = (bs[1] if bs else None), None
            if aa is not None and below(aa):
                try:
                    sa = lazy_side(git, aa.oid, TREE_BYTES_BOUND)
                except OverBound:
                    twin_known(git, [bs] if bs else [])
                    return None
            sub_a = sa[1] if sa else None
            twin_known(git, [x for x in (bs, sa) if x])   # THE IDS FIRST one level down: an equal twin unasked
            if (bb is not None and below(bb) and sub_b is None) or (aa is not None and below(aa) and sub_a is None):
                return None
            if (bb is None or below(bb)) and (aa is None or below(aa)):
                stack.append((pre + (n,), sub_b or [], sub_a or []))
                continue
            if (bb is not None and below(bb)) or (aa is not None and below(aa)):
                return None   # a folder turned file or the other way: no exact removal
            out[pre + (n,)] = ((bb.mode, bb.oid) if bb else None, (aa.mode, aa.oid) if aa else None)
    return out


REMOVALS = ("deletes", "changes", "re-modes")   # V34: the walk's lines inside the root that only an undo may give


HANDS = "(hands)"   # the first clause of the one predicate, asked before (a) to (e)
HANDS_WHY = "its author and its committer are not both the merging identity, byte for byte (V9): an undo is the " \
            "merging job's own, both lines; a commit with one line the identity's is judged (G-c) and is never an " \
            "undo"


def both_hands(who: bytes, raw) -> bool:
    """THE NARROW SIDE (V34 as revised at 08:39:42Z): whether EVERY `author` and `committer` line the commit's
    header writes is the merging identity's, byte for byte by V9 (matches), none of them the identity in another form
    (V32). The one test of "a commit of the identity" that V34 asks: of an undo itself (undo_fault, first) and of the
    commit an undo names ((c)). THE DOOR is the wide side and is not this test: `authored` judges a commit where ANY
    of its lines is the identity's (G-c)."""
    return bool(raw.idents) and all(whose_line(who, x) == IDENTITY_WORD for x in raw.idents)   # the one predicate


def undo_line(got) -> str:
    """the why of an `undo_form` line from the one predicate's answer (clause, why)."""
    if got[0] == HANDS:
        return "not an undo: %s" % got[1]
    return "not an undo: it fails V34 %s: %s" % got


def drive_undo(git: Git, who: bytes, frame, oid=None):
    """runs a judgement that asks other commits' judgements by `yield <id>` and is sent back each answer; a
    commit not yet learnt gets a frame of its own on `frames` (a list, never the interpreter's stack). The value
    of the first frame is returned; a frame for `oid` learns its value into the memo when it ends."""
    memo = git.__dict__.setdefault("undos", {})
    frames, answer, value = [(oid, frame)], None, None
    while frames:
        x, gen = frames[-1]
        try:
            q = gen.send(answer)
        except StopIteration as stop:
            frames.pop()
            answer = value = stop.value
            if x is not None:
                memo[x] = answer
            continue
        if q in memo:
            answer = memo[q]
        else:
            frames.append((q, undo_frame(git, who, q, memo)))
            answer = None
    return value


def undo_frame(git: Git, who: bytes, c: str, memo: dict):
    """AND V34 (c) AND (d): whether ONE OTHER commit (the commit an undo names, or a commit between that
    names the same one) IS AN UNDO, by THE ONE PREDICATE the commit's own judgement asks too: both_hands (both lines
    the identity's, byte for byte), then undo_fault's (a) to (e), and its walk's lines exactly deletions inside the
    root (the lines that at its own judgement would each be RED with their own code). Never a message's form alone,
    and never a commit of another hand or of one line the identity's. A frame drive_undo runs: what it asks of
    another commit it asks by `yield`, never by a call (a list of the tool's own, never the interpreter's stack);
    each commit judged once and learnt by its id (V30: `undos`). A commit this cannot read whole (a tree over its
    bound, no tree, an absent object, a walk past V29) is a setup refusal, exit 2, never a pass. The walk's sides
    are put back as they were."""
    if c in memo:
        return memo[c]
    raw = git.raw_commit(c)
    if not both_hands(who, raw):
        return False   # THE ONE PREDICATE's FIRST CLAUSE, the same both_hands that undo_fault asks first, asked
        #   here before any tree of the commit is read: a commit with one line or none the identity's is never an
        #   undo, so it never counts under (c) and never bars one under (d)
    if len(raw.parents) != 1 or undo_of(git, c) is None:
        return False
    sides = git.before_commit, git.after_commit
    try:
        found = ()
        if raw.tree != git.top_tree(raw.parents[0]):
            p = raw.parents[0]
            git.ask_top(p, "a parent's top tree")
            try:
                after = git.tree(raw.tree, (git.tree_size(git.top_tree(p)) or 0) + ROOT_ENTRY_WIDEST + git.width)
            except OverBound as e:
                raise Setup("commit %s carries an undo's message and its top tree is %d bytes, over its bound of %d: "
                            "whether it is an undo is not read, so the run ends here (V34 c, d; V28)"
                            % (c, e.size, e.bound))
            before = git.side_top(p, "its parent's top tree")
            if after is None or before is None:
                raise Setup("commit %s carries an undo's message and its top tree, or its parent's, is no tree this "
                            "tool reads: whether it is an undo is not read, so the run ends here (V34 c, d)" % c)
            git.before_commit, git.after_commit = p, c
            found = list(top_diff(git, before, after))
            if any(what == PAST_WALK for _, what, _ in found):
                raise Setup("commit %s carries an undo's message and its walk passes V29's bound: whether it is an "
                            "undo is not read, so the run ends here (V34 c, d; V29)" % c)
        got = yield from undo_fault(git, who, c, raw, found)
        holds = got is None and bool(found) and all(inside and what == "deletes" for _, what, inside in found)
    except OverBound as e:
        raise Setup("commit %s carries an undo's message and a tree its test reads is %d bytes, over its bound of %d: "
                    "whether it is an undo is not read, so the run ends here (V34 c, d; V28)" % (c, e.size, e.bound))
    finally:
        git.before_commit, git.after_commit = sides
    return holds


def first_parents(git: Git, start: str, stop: str):
    """the first-parent line from `start` down to `stop` (not included), read from raw commit objects (V24 b),
    one commit at a time and nothing kept: each id read once in the run (V30: Git.raw_commit's memo)."""
    q = start
    while q is not None and q != stop:
        yield q
        ps = git.raw_commit(q).parents
        q = ps[0] if ps else None


def on_line(git: Git, start: str, named: str) -> bool:
    """V34 (c): whether `named` stands on the first-parent line from `start` (start itself included)."""
    q = start
    while q is not None:
        if q == named:
            return True
        ps = git.raw_commit(q).parents
        q = ps[0] if ps else None
    return False


def undo_fault(git: Git, who: bytes, c: str, raw, found=()):
    """V34 and V35, THE ONE PREDICATE: None where the commit `c` is an UNDO, else the first clause it fails and
    why. FIRST, before (a) to (e), both its author and its committer lines the identity's (both_hands; HANDS where
    not). (a) exactly one parent (V33); (b) its message byte for byte `contributed: undone <id>` and one line feed;
    (c) the commit it names an ancestor on its FIRST-PARENT line, of the identity by V9 (its author and its committer
    line), of one parent, and NOT itself an undo (V35: an undo is never undone); (d) no commit between them on that
    line an undo naming the same commit (a landing is undone once); in (c) and (d) "an undo" is a commit for which
    all five hold (undo_frame), never a message's form alone, and only a commit of the identity on BOTH lines is
    one; (e) its change against its parent the removal of EXACTLY the files the named commit added against ITS parent, each the blob added there, mode `100644`, nothing else
    added, changed or removed, inside the root or outside it. A named commit the store does not hold (a shallow
    fetch) is a setup refusal, exit 2 (V20 d), never a pass. a frame drive_undo runs: the judgement of another
    commit it needs, (c)'s and (d)'s, it asks by `yield`, never by a call, and the first-parent line is walked
    again where it is needed, never kept."""
    if not both_hands(who, raw):
        return HANDS, HANDS_WHY   # before (a) to (e) are asked
    if len(raw.parents) != 1:
        return "(a)", "it has %d parents, and an undo has exactly one (V33)" % len(raw.parents)
    named = undo_of(git, c)
    if named is None:
        return "(b)", "its message is not, byte for byte, `contributed: undone <id>` and one line feed"
    git.objects().header(named)   # V20 d: absent, a setup refusal naming it, exit 2
    if not on_line(git, raw.parents[0], named):
        return "(c)", "the commit it names, %s, is not on its first-parent line" % named
    n_raw = git.raw_commit(named)
    if not both_hands(who, n_raw):
        return "(c)", "the commit it names, %s, is not the merging identity's (its author and committer)" % named
    if len(n_raw.parents) != 1:
        return "(c)", "the commit it names, %s, has %d parents" % (named, len(n_raw.parents))
    if undo_of(git, named) is not None and (yield named):
        # "an undo" in (c) is a commit for which ALL FIVE of (a) to (e) hold, never a message's form alone
        return "(c)", "the commit it names, %s, is itself an undo: an undo is never undone (V35)" % named
    for q in first_parents(git, raw.parents[0], named):   # walked again, never kept (no list grows)
        if undo_of(git, q) == named and (yield q):
            # in (d) as in (c): a commit between that carries the form and names the same commit bars this one
            #   only where (a) to (e) all hold of it; one that only carries the message (of any hand) is no undo
            return "(d)", "%s, between it and the commit it names, already undoes that commit" % q
    if git.top_tree(c) == git.top_tree(raw.parents[0]) or git.top_tree(named) == git.top_tree(n_raw.parents[0]):
        # THE IDS FIRST: an equal pair of top trees removes (or adds) nothing, so it is no exact removal of what
        #   the named commit added; neither tree of an equal pair is opened, nor its size asked
        return "(e)", "its change is not the removal of exactly the files %s added, each its blob, mode %s, and " \
                      "nothing else" % (named, FILE_MODE.decode("ascii"))
    tops = []
    for x, whose in ((n_raw.parents[0], "the named landing's parent's top tree"), (named, "the named landing's top "
                     "tree"), (raw.parents[0], "its parent's top tree"), (c, None)):
        # MAIN's OWN (V28): a named landing, or its parent, in the range is the pusher's: bounded, refused unread
        t = git.side_top(x, whose) if whose else git.tree(git.top_tree(x), (git.tree_size(git.top_tree(
            raw.parents[0])) or 0) + ROOT_ENTRY_WIDEST + git.width)
        if t is None:
            return "(e)", "a top tree of the commits it is held to is no tree this tool reads"
        tops.append(t)
    git.before_commit, git.after_commit = n_raw.parents[0], named
    added = file_diff(git, tops[0], tops[1], WALK_BOUND)
    git.before_commit, git.after_commit = raw.parents[0], c
    removed = file_diff(git, tops[2], tops[3], WALK_BOUND)
    if added is None or removed is None:
        return "(e)", "its change, or the named commit's, is not a change of files this tool reads whole"
    added = {p: v[1] for p, v in added.items() if v[0] is None}
    removed = {p: v for p, v in removed.items() if p and p[0] == ROOT_NAME}   # what differs outside the root is
    #   the walk's own lines' (authored_outside at their places, never silenced), not this clause's
    walked = {getattr(p, "names", None) or (p,) for p, what, inside in found if inside and what in REMOVALS}
    #   the walk's whole-name tuples (Path.names), never its joined paths split again
    carried = {p for p, what, inside in found if what != "adds" and what not in REMOVALS}   # a place with its own line
    if any(inside and what in REMOVALS and what != "deletes" for p, what, inside in found) or \
            any(inside and what == "adds" and p not in carried for p, what, inside in found) or \
            (found and walked != set(removed)):
        # THE ONE WALK. The walk's removal lines inside the root are exactly the deletions of the files named
        # below, and the walk adds nothing inside it: a re-moded or changed entry, an addition, or a deletion the
        # file reading does not name is no exact undo
        return "(e)", "its change inside contributed/ is not the removal of exactly the files %s added, and " \
                      "nothing else" % named
    if not added or set(removed) != set(added) or any(
            p[0] != ROOT_NAME or v[1] is not None or v[0] != added[p] or v[0][0] != FILE_MODE
            for p, v in removed.items()):
        return "(e)", "its change is not the removal of exactly the files %s added, each its blob, mode %s, and " \
                      "nothing else" % (named, FILE_MODE.decode("ascii"))
    return None


def authored(git: Git, base: str, head: str, identity: str):
    who = identity.encode("utf-8", "surrogateescape")
    judged, faults = [], []
    for c in range_commits(git, base, head):
        raw = git.raw_commit(c)
        words = [whose_line(who, x) for x in raw.idents]   # THE ONE PREDICATE, as `whose` prints it
        if NOBODY_WORD in words:
            # V32: RED whatever it changes; never matched as the identity, not judged as another author's
            judged.append({"commit": c, "judged": True})
            faults.append(("identity_form", c, "an author or committer name or address equals the merging "
                                               "identity's with ASCII letter case folded and is not byte-equal to "
                                               "it: no one writes that name in good faith (V32); this tool does not "
                                               "establish who pushed the commit", (c, b"")))
            continue
        mine = IDENTITY_WORD in words
        judged.append({"commit": c, "judged": mine})
        if not mine:
            continue   # a commit of another identity is not this rule's, whatever else of its header is out of place
        raw = git.readable(c)
        try:
            judge_commit(git, c, raw, faults, who)
        except OverBound as e:   # V28 (c): a tree over its bound is a refusal, RED, the same under any memory
            #   limit; MAIN's OWN: a tree of any commit of the range (a parent, a named landing, its parent) is the
            #   pusher's, refused unread at its place
            place = bytes(e.place or b"/")
            faults.append(("authored_outside", "%s %s" % (c, shown(place)),
                           "a commit of the merging identity needs a tree of %d bytes, %s, over its bound of %d: "
                           "refused unread, its size asked of the store (V28; a tree of a commit in the range is the "
                           "pusher's until main's run has passed it)" % (e.size, e.whose, e.bound), (c, place)))
    refused = merged(faults)
    for f in refused:   # the commit and the path apart as well, so a reader need not split the place
        f["commit"], _, f["path"] = f["at"].partition(" ")
    return judged, refused


def judge_commit(git: Git, c: str, raw, faults: list, who: bytes = b""):
    """`authored` on one commit of the identity (its header in git's form): its top tree against its parent's. V33: a
    commit of the identity with no parent or with two or more is RED, `identity_parents`, whatever its tree holds
    (one that claims to be an undo, its message beginning `contributed: undone `, is V34's and fails its (a):
    `undo_form`); one line, its tree unread. V34: one that deletes or changes a path inside the root is judged as an
    UNDO, and is GREEN only where it is one; else one line, `undo_form`, naming the first clause it fails."""
    git.after_commit = c   # the commit's side of every walk made for this commit
    if True:
        parents = raw.parents
        if len(parents) != 1:
            if claims_undo(git, c):
                # THE ORDER (V33 with V34): it claims an undo and fails (a); its one line is `undo_form` at (a),
                #   at the root itself, whatever its first parent's top tree: no tree of it or of a parent is read
                got = drive_undo(git, who, undo_fault(git, who, c, raw, ()))   # THE ONE PREDICATE, its hands
                #   first, then (a): it ends there, before any tree or named commit is read
                faults.append(("undo_form", "%s %s" % (c, shown(ROOT)), undo_line(got), (c, ROOT)))
                #   ONE PATH FOR AN UNDO CLAIM: the root as F1 names it, `contributed/`, the same text in the
                #   two-parent, the no-parent and the one-parent claim (the root's own name where it has none)
            else:
                faults.append(("identity_parents", c, "a commit of the merging identity has %d parents; it has "
                                                      "exactly one (V33), whatever its tree holds" % len(parents),
                               (c, b"")))
            return
        if raw.tree == git.top_tree(parents[0]):
            # THE IDS FIRST (V28 b): a top tree whose id EQUALS its parent's is never opened and its size never
            #   asked: the pair is equal, and an equal pair is the end of it; the commit changes nothing. Only a
            #   commit that claims to be an undo is judged further (V35), and its test reads no tree of an equal pair
            if claims_undo(git, c):
                got = drive_undo(git, who, undo_fault(git, who, c, raw, ()))
                if got is not None:
                    faults.append(("undo_form", "%s %s" % (c, shown(ROOT)), undo_line(got), (c, ROOT)))   # one path
            return
        for q in parents:   # MAIN's OWN (V28): a parent of the range has its top tree's size asked first, only
            git.ask_top(q, "a parent's top tree")   # where the ids differ
        top_bound = max([git.tree_size(git.top_tree(q)) or 0 for q in parents] or [0]) + ROOT_ENTRY_WIDEST + \
            git.width   # V28 (a) with V31: a parent's top tree and one entry of the root's name, six-digit mode
        try:
            after = git.tree(raw.tree, top_bound, top=True)
        except OverBound as e:
            faults.append(("authored_outside", "%s /" % c,
                           "a commit of the merging identity whose top tree is %d bytes, over its bound of %d (its "
                           "parent's top tree and one entry of contributed with a mode of six digits): refused "
                           "unread (V28, V31)"
                           % (e.size, e.bound), (c, b"/")))
            return
        if after is None or any(git.side_top(q, "a parent's top tree") is None for q in parents):
            # V15: a top tree, the commit's or a parent's, whose bytes are no tree is never read as empty: RED
            faults.append(("authored_outside", "%s /" % c,
                           "a commit of the merging identity whose top tree, or a parent's, is no tree this tool "
                           "reads: the commit is named", (c, b"/")))
            return
        before = git.side_top(parents[0], "its parent's top tree") if parents else []
        git.before_commit = parents[0] if parents else None
        found = top_diff(git, before, after)
        removals = [p for p, what, inside in found if inside and what in REMOVALS]
        claims = claims_undo(git, c)
        if removals or claims:
            # V34: it removes or changes inside the root: an undo, or ONE line naming the commit, the first path in
            # the root it deletes, changes or re-modes, and the first clause it fails. the
            # undo test judges the walk's removal lines inside the root and SILENCES NO OTHER LINE: every other line
            # the walk gives at this commit (a tree off git's form, an empty tree, a re-moded folder, an entry out
            # of order, in the root or out of it) is RED below with its own code at its place, as on a commit that
            # is no undo; nothing returns early, and V27b's backstop stands after it
            # V35, THE PLAIN WORD, TWO DOORS INTO ONE TEST: a one-parent commit of the identity whose message
            #   begins `contributed: undone ` is judged as an undo WHATEVER it adds, removes or leaves, beside one
            #   that deletes, changes or re-modes inside the root. Its line names the commit, then the first path
            #   inside the root it deletes, changes or re-modes; where it has none, the first path inside the root
            #   the walk has a line for; the root's own name where the walk has none
            got = drive_undo(git, who, undo_fault(git, who, c, raw, found))
            if got is not None:
                inside_lines = [p for p, what, inside in found if inside]
                first = removals[0] if removals else inside_lines[0] if inside_lines else ROOT   # one path (F1's root)
                faults.append(("undo_form", "%s %s" % (c, shown(first)), undo_line(got), (c, first)))
        for p, what, inside in found:
            if inside and what == "adds":
                continue   # an addition inside the root is the decider's to judge, not this rule's (in an undo,
                #            V34 (e)'s: undo_fault)
            if inside and what in REMOVALS:
                continue   # a removal inside the root: the undo test's, judged above (its one line, or an exact undo)
            where = "inside contributed/" if inside else "outside contributed/"
            if p == ROOT_NAME and not inside:   # V17: the root's own entry, its line at its place
                faults.append(("authored_outside", "%s %s" % (c, shown(p)), "a commit of the merging identity %s"
                               % what, (c, p)))
                continue
            if what == PAST_WALK:   # V29's own line, `bytes_form contributed/`, at the commit (V11's code)
                faults.append(("bytes_form", "%s %s" % (c, shown(p)),
                               "a commit of the merging identity adds or changes more under contributed/ than the "
                               "walk's bound (%d entries, or the trees read under the root summing to more than %d "
                               "bytes, V29): the walk stopped there, nothing past it kept" % (WALK_BOUND,
                                                                                                TREE_BYTES_BOUND),
                               (c, p)))
                continue
            faults.append(("authored_outside", "%s %s" % (c, shown(p)),
                           "a commit of the merging identity %s a path %s" % (what, where), (c, p)))
        if not found and raw.tree != (git.top_tree(parents[0]) if parents else None):
            # V27b, THE BACKSTOP: the top tree's id is not the parent's and the walk yields no line; a change the
            # reader cannot describe is never a change that did not happen
            faults.append(("authored_outside", "%s /" % c,
                           "a commit of the merging identity whose top tree differs from its parent's, where the "
                           "walk names no path that differs (V27b): the commit is named", (c, b"/")))


# -- main

class Out:
    """THE OUTPUT CLASS: THE TOOL NEVER REPLACES ANYTHING AT --out. Held FIRST, before the store (or the fixture) is
    read and before any git call, with nothing touched where it fails: `--out` is not `--repo` (or the fixture),
    does not lie inside it (a file of the store, or of its work folder, is an input the run reads), its folder is a
    real folder, and NOTHING STANDS AT `--out`, of any kind (a file, a link, a folder, an earlier report of this
    tool among them): anything there is one setup line, exit 2, and it is left as it stands. No function of this
    tool recognises an earlier report; the job that calls it (job one) hands `--out` a path in a folder that job
    made in that run. The report is written only at the run's end, into a NEW PART FILE beside `--out` (created,
    never opened over another), put into place by a link that replaces nothing, then the part's own name removed.
    So a run that ends 2, on either side of the store's first read, leaves nothing at `--out`, and a run that ends
    0 or 1 leaves this run's report there. The tool removes nothing, ever, but its own part file."""

    def __init__(self, path: str, repo: str):
        self.path = path
        if not path or path.endswith(os.sep):
            raise Setup("--out names no file")
        folder = os.path.dirname(os.path.abspath(path))
        try:
            fst = os.stat(folder)
        except OSError:
            raise Setup("--out's folder does not stand")
        if not stat.S_ISDIR(fst.st_mode):
            raise Setup("--out's folder is no folder")
        if not os.access(folder, os.W_OK | os.X_OK):   # judged with the other paths, BEFORE the store is
            raise Setup("--out's folder may not be written by this run: judged before the store is read, so no "
                        "line is printed; nothing is touched")
        name = os.path.basename(os.path.abspath(path))
        try:
            longest = os.pathconf(folder, "PC_NAME_MAX")
        except (OSError, ValueError):
            longest = 255
        if len(os.fsencode(self.part_name(name))) > longest:
            # THE OUTPUT: --out's NAME is judged with its folder, before the store is read: the part file
            # made beside it (its name and the part's marks) must be a name the folder can hold, else no line is
            # printed and nothing is touched (never an ADMIT line beside an exit 2)
            raise Setup("--out's name is %d bytes: with the part file's marks it is longer than the %d bytes a name "
                        "in its folder may have; judged before the store is read, nothing is touched"
                        % (len(os.fsencode(name)), longest))
        real_out = os.path.join(os.path.realpath(folder), name)
        real_repo = os.path.realpath(repo)
        if real_out == real_repo or real_out.startswith(real_repo.rstrip(os.sep) + os.sep):
            raise Setup("--out %s is --repo or lies inside it: it names an input this run reads; nothing is "
                        "touched" % shown(path))
        try:
            st = os.lstat(path)
        except FileNotFoundError:
            return
        except OSError:
            raise Setup("--out cannot be looked at; nothing is touched")
        raise Setup("%s stands at --out: this tool never replaces anything at --out (job one hands it a path in a "
                    "folder made in that run); nothing is touched"
                    % ("a link" if stat.S_ISLNK(st.st_mode) else "a folder" if stat.S_ISDIR(st.st_mode)
                       else "a file" if stat.S_ISREG(st.st_mode) else "an entry"))

    @staticmethod
    def part_name(name: str, mark: str = "0" * 12) -> str:
        """The part file's name beside --out: the same form at the check and at the write (the pid's digits and
        twelve hex marks)."""
        return ".%s.part-%d-%s" % (name, os.getpid(), mark)

    def write(self, doc: dict):
        """THE PLACING. From the making of the part file to the process's end the four stops (SIGINT, SIGTERM,
        SIGHUP, SIGQUIT) are BLOCKED: one that comes then is held and never taken, so once the report is placed THE
        EXIT IS THE VERDICT's OWN; a stop that came before the block ends the run 2 with nothing placed."""
        global HOLDING, PLACED
        folder, name = os.path.split(os.path.abspath(self.path))
        part = os.path.join(folder, self.part_name(name, os.urandom(6).hex()))
        hold_stops()   # the four stops blocked first; one sent from here on is pending, never taken
        if stop_taken():   # a stop taken at ANY moment before the block (its byte is in the wakeup pipe, put
            raise KeyboardInterrupt   # there by the C-level handler at the signal) ends the run 2, nothing placed
        HOLDING = True   # from here on nothing is raised for a stop (none can be taken: they are blocked)
        try:
            fd = os.open(part, os.O_WRONLY | os.O_CREAT | os.O_EXCL | getattr(os, "O_NOFOLLOW", 0), 0o644)
        except OSError:
            raise Setup("the report's part file could not be made beside --out")
        try:
            with os.fdopen(fd, "wb") as f:
                f.write(canonical(doc))
                f.flush()
                os.fsync(f.fileno())
            os.link(part, self.path)   # into place, replacing nothing
            PLACED = True
        except OSError:
            raise Setup("the report could not be put at --out (something stands there now, or the folder refused "
                        "it); nothing at --out is this run's")
        finally:
            try:
                os.unlink(part)   # the part's own name: a file this run made
            except OSError:
                pass


FIXTURE_BOUND = 16 * 1024 * 1024   # the recorded differential's bytes: its 2,204 objects take about 1 MiB
FIXTURE_OBJECTS = 64 * 1024         # and at most this many objects; neither bound is a stranger's input
FIXTURE_KIND = "commit and tag"    # the fixture's objects: commits and tags (V26 e, g: tags and kinds kept)
CLASSES = ("same_reading", "both_refuse", "git_reads_tool_stops", "reads_otherwise", "reads_what_git_refuses")


def read_fixture(path: str, want: str) -> tuple:
    """The recorded differential, HELD BY ITS SHA256 before a byte of it is parsed: a regular file (no link
    followed), at most FIXTURE_BOUND bytes, whose sha256 is `want`; then canonical JSON of its closed form. (LOW
    1): opened WITHOUT BLOCKING (O_NONBLOCK, as no_include opens the store's config), so a path that is no regular
    file (a pipe with no writer among them) is one setup line at once, never a wait."""
    try:
        fd = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_NONBLOCK", 0))
    except OSError:
        raise Setup("--fixture cannot be opened (a link is not followed)")
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):   # asked of the open file before any read (a pipe, a
            raise Setup("--fixture is no regular file")   # folder: one setup line at once)
        data, piece = b"", True
        while piece and len(data) <= FIXTURE_BOUND:
            piece = os.read(fd, FIXTURE_BOUND + 1 - len(data))
            data += piece
    except OSError:
        raise Setup("--fixture cannot be read")
    finally:
        os.close(fd)
    if len(data) > FIXTURE_BOUND:
        raise Setup("--fixture is over its bound of %d bytes" % FIXTURE_BOUND)
    got = hashlib.sha256(data).hexdigest()
    if got != want:
        raise Setup("--fixture's sha256 is %s, not the %s it is held by" % (got, want))
    try:
        doc = json.loads(data.decode("ascii"), object_pairs_hook=no_twice)
    except (ValueError, Twice, RecursionError, UnicodeDecodeError):
        raise Setup("--fixture is no JSON of its form")
    if not isinstance(doc, dict) or canonical(doc) != data or doc.get("schema") != DIFFERENTIAL_SCHEMA or \
            set(doc) != {"schema", "note", "object_format", "git_release", "kind", "store_holds", "objects"} or \
            doc["object_format"] not in ("sha1", "sha256") or doc["kind"] != FIXTURE_KIND or \
            not is_text_line(doc["git_release"]) or not isinstance(doc["objects"], list) or \
            not 1 <= len(doc["objects"]) <= FIXTURE_OBJECTS:
        raise Setup("--fixture is not the recorded differential in its closed form")
    return doc, got


def differential(doc: dict) -> dict:
    """THE DIFFERENTIAL KEPT (V26): every recorded commit and tag object read by hold_header, the one reading `admit`
    and `authored` make of every commit and tag they meet, and held to git's recorded reading of it: a commit's tree
    and parents, a tag's peeled object (the tags it names followed, each by hold_header, to an object of another
    kind), or null where git refused it. The kinds V26 g asks are taken from the fixture's own objects and from
    `store_holds` (the objects of the store git's reading was recorded in, each with its kind); an id named by
    neither is absent, and the tool stops (V20 d). Each object's bytes, and each of `store_holds`, are first hashed
    to its recorded id (V25's rule), so the object is the one the id names. Nothing of an object is run: its bytes
    are parsed, and no git is called. The classes, by kind: same_reading, both_refuse, git_reads_tool_stops
    (allowed: V26 b, d to g), and the two that must be 0: reads_otherwise (the tool reads a tree, parents or peeled
    object git does not) and reads_what_git_refuses."""
    fmt = doc["object_format"]
    width = HASH_WIDTH[fmt.encode()]
    counts, refused, kinds, data_of = dict.fromkeys(CLASSES, 0), [], {}, {}
    by_kind = {k: dict.fromkeys(CLASSES, 0) for k in ("commit", "tag")}
    hexid = "[0-9a-f]{%d}" % (2 * width)
    if not isinstance(doc["store_holds"], list):
        raise Setup("--fixture's store_holds is off its form")
    for o in doc["store_holds"]:
        if not isinstance(o, dict) or set(o) != {"id", "kind", "bytes"} or o.get("kind") not in HEADER_KINDS or \
                not isinstance(o["id"], str) or re.fullmatch(hexid, o["id"]) is None or \
                not isinstance(o["bytes"], str) or re.fullmatch("(?:[0-9a-f]{2})*", o["bytes"]) is None or \
                o["id"] in kinds:
            raise Setup("--fixture holds a store entry off its form")
        data = bytes.fromhex(o["bytes"])
        if hashlib.new(fmt, b"%s %d\0" % (o["kind"].encode(), len(data)) + data).hexdigest() != o["id"]:
            raise Setup("--fixture's store object %s: its bytes do not hash to its id (V25)" % o["id"])
        kinds[o["id"]], data_of[o["id"]] = o["kind"], data
    for o in doc["objects"]:
        if not isinstance(o, dict) or set(o) != {"id", "type", "bytes", "git"} or \
                o.get("type") not in ("commit", "tag") or not isinstance(o["id"], str) or \
                re.fullmatch(hexid, o["id"]) is None or not isinstance(o["bytes"], str) or \
                re.fullmatch("(?:[0-9a-f]{2})*", o["bytes"]) is None or o["id"] in kinds:
            raise Setup("--fixture holds an object entry off its form")
        data = bytes.fromhex(o["bytes"])
        if hashlib.new(fmt, b"%s %d\0" % (o["type"].encode(), len(data)) + data).hexdigest() != o["id"]:
            raise Setup("--fixture's object %s: its bytes do not hash to its id (V25)" % o["id"])
        kinds[o["id"]], data_of[o["id"]] = o["type"], data

    ends = {}   # each tag's end, learnt once, so no chain is followed twice and no count of tags ends the run

    def peeled(oid):   # a tag followed as Git.peel follows it, each tag by hold_header, to an object of another
        chain, first = [], oid   # kind; a commit reached is read by hold_header too, as Git.peel reads it
        while oid not in ends:
            if oid in chain:
                raise Setup("tag %s names a chain of tags that comes back to tag %s" % (first, oid))
            chain.append(oid)
            target, named = hold_header(data_of[oid], "tag", width, oid, kinds.get)
            if named == "commit":
                hold_header(data_of[target], "commit", width, target, kinds.get, data_of.get)
            if named != "tag":
                ends[oid] = target
                break
            oid = target
        end = ends[oid]
        for t in chain:
            ends[t] = end
        return end

    for o in doc["objects"]:
        g, t = o["git"], o["type"]
        if g is not None and (t == "commit" and (not isinstance(g, dict) or set(g) != {"tree", "parents"} or
                                                 not isinstance(g["parents"], list)) or
                              t == "tag" and (not isinstance(g, dict) or set(g) != {"peeled"})):
            raise Setup("--fixture's object %s: git's recorded reading is off its form" % o["id"])
        try:
            if t == "commit":
                c = hold_header(data_of[o["id"]], "commit", width, o["id"], kinds.get, data_of.get)
                tool = {"tree": c.tree, "parents": list(c.parents)}
            else:
                tool = {"peeled": peeled(o["id"])}
        except Setup:
            tool = None
        if g is None:
            k = "both_refuse" if tool is None else "reads_what_git_refuses"
        elif tool is None:
            k = "git_reads_tool_stops"
        else:
            k = "same_reading" if tool == g else "reads_otherwise"
        counts[k] += 1
        by_kind[t][k] += 1
        if k in ("reads_otherwise", "reads_what_git_refuses"):
            refused.append({"code": k, "at": o["id"],
                            "why": "the %s: the tool reads %s; git's recorded reading: %s"
                                   % (t, canonical(tool).decode().replace("\n", "").replace(" ", ""),
                                      "it refuses the object" if g is None else
                                      canonical(g).decode().replace("\n", "").replace(" ", ""))})
    return dict(counts, objects=len(doc["objects"]), by_kind=by_kind,
                refused=sorted(refused, key=lambda f: (f["code"], f["at"])))


def quiet(fd: int):
    """THE OUTPUT: a standard stream that could not be written is pointed at the null device, so nothing the interpreter
    still holds for it is written at the run's end (whose failure would be the interpreter's own exit, 120)."""
    try:
        nul = os.open(os.devnull, os.O_WRONLY)
        os.dup2(nul, fd)
        os.close(nul)
    except OSError:
        pass


OUTPUT_SECONDS = 30   # THE RUN's OWN TIME BOUND on what it writes to one standard stream
PIPE_PIECE = getattr(select, "PIPE_BUF", 512)   # a write a pipe that is ready takes whole


def emit(fd: int, text: str, stops: bool = False) -> bool:
    """THE OUTPUT: the text written WHOLE to the stream `fd` (1 standard output, 2 standard error) by the operating
    system's own writes, nothing held in a buffer of the interpreter's: True once every byte is written; False
    where a write fails (a full disk, a pipe whose reader has closed), the stream then quieted (quiet). A SLOW
    READER IS WAITED FOR, A READER THAT NEVER READS IS NOT: each piece (at most PIPE_PIECE bytes) is written when the
    stream is ready, waited for by `select`. THE BOUND IS ON A READER THAT TAKES NOTHING: the time runs from the
    first piece and AGAIN FROM EVERY BYTE THE STREAM TAKES, so a slow reader that keeps taking is waited on to the
    end of the text, however long that is; a stream that takes no byte for OUTPUT_SECONDS is False, as a failed
    write is, so the run ends exit 2 by its own time bound and never hangs. A
    stream left non-blocking by the parent was set blocking at the start (guarded); one that still answers EAGAIN
    is waited for in the same bound. With `stops` (the lines before the placing) a stop taken while a piece
    waits ends the wait at once and is acted on (stop_check); the setup lines never ask it."""
    data = text.encode("ascii", "backslashreplace")
    end = time.monotonic() + OUTPUT_SECONDS
    try:
        while data:
            left = end - time.monotonic()
            if left <= 0:
                quiet(fd)
                return False
            if stops:
                stop_check()
            try:
                ready = select.select(wake_fds() if stops else [], [fd], [], left)[1]
            except (ValueError, InterruptedError):
                ready = [fd]
            if stops:
                stop_check()   # a stop wakes the wait (the wakeup pipe) and is acted on here
            if not ready:
                continue
            try:
                took = os.write(fd, data[:PIPE_PIECE])
            except BlockingIOError:
                time.sleep(0.01)
                continue
            if took > 0:   # the reader took bytes, so it has not stopped: the bound starts again from now
                data = data[took:]
                end = time.monotonic() + OUTPUT_SECONDS
    except OSError:
        quiet(fd)
        return False
    return True


def say_setup(text: str):
    """ONE setup line on standard error. Where standard error itself cannot be written the run is a SILENT exit 2:
    nothing at --out (THE OUTPUT)."""
    emit(2, "contributed_admit: setup error: %s\n" % text)


def print_lines(lines: list):
    """THE OUTPUT: THE LINES ARE WRITTEN AND FLUSHED BEFORE THE REPORT IS PLACED. A failure to write standard
    output is a setup refusal (one line on standard error, exit 2) and no report is placed at --out."""
    stop_check()   # a stop taken before the lines are written: none is written, exit 2
    if not emit(1, "".join(ln + "\n" for ln in lines), stops=True):
        raise Setup("standard output could not be written (a full disk, a closed pipe, or a reader that took "
                    "nothing for %d s, the run's own time bound): the lines were not all printed, so no report is "
                    "placed at --out" % OUTPUT_SECONDS)


class Parser(argparse.ArgumentParser):
    """An argument off the form is the tool's own one setup line, exit 2, never the parser's usage text."""

    def error(self, message):
        raise Setup("the arguments: %s" % shown(message))


REV_FLAGS = ("--base", "--head", "--range")


def main(argv=None) -> int:
    words = sys.argv[1:] if argv is None else list(argv)
    for i, w in enumerate(words[:-1]):   # V24 a: a revision given as a separate word beginning with a hyphen
        if w in REV_FLAGS and words[i + 1].startswith("-"):
            raise Setup("%s is given %s, a separate word beginning with a hyphen: no revision of this tool's form "
                        "(V24 a); nothing is touched" % (w, shown(words[i + 1])))
    ap = Parser(prog="contributed_admit.py", allow_abbrev=False,
                                 description="the decider for an outside hand's pull request")
    sub = ap.add_subparsers(dest="mode", required=True)
    a = sub.add_parser("admit", allow_abbrev=False)
    a.add_argument("--repo", required=True)
    a.add_argument("--base", required=True)
    a.add_argument("--head", required=True)
    a.add_argument("--out", required=True)
    u = sub.add_parser("authored", allow_abbrev=False)
    u.add_argument("--repo", required=True)
    u.add_argument("--range", required=True, dest="span")
    u.add_argument("--identity", required=True)
    u.add_argument("--out", required=True)
    w = sub.add_parser("whose", allow_abbrev=False)
    w.add_argument("--repo", required=True)
    wg = w.add_mutually_exclusive_group(required=True)   # one commit, or the walk from the line's top commit
    wg.add_argument("--commit")
    wg.add_argument("--walk")
    wg.add_argument("--list", action="store_true")   # D3 (5): the ids on standard input, each answered, no stop
    w.add_argument("--identity", required=True)
    h = sub.add_parser("headers", allow_abbrev=False)
    h.add_argument("--fixture", required=True)
    h.add_argument("--sha256", required=True)
    h.add_argument("--out", required=True)
    sub.add_parser("remake", allow_abbrev=False)
    args = ap.parse_args(words)
    if args.mode == "remake":
        emit(2, "contributed_admit: remake is revision 2 of this tool's block and is not built\n")
        return 2
    if args.mode == "headers":
        return run_headers(args)
    try:
        # FIRST, nothing touched where any fails: every argument's text (V24 a: the revisions, before any object is
        # read) and every path (THE OUTPUT CLASS)
        if args.mode == "admit":
            revs = ((args.base, "--base"), (args.head, "--head"))
        else:
            if args.mode == "whose" and not args.list:
                flag, given = ("--walk", args.walk) if args.walk is not None else ("--commit", args.commit)
                if rev_form(given, flag) != "id":
                    # `whose` takes ONE commit by a full id; a ref's name is not taken (nothing is resolved)
                    raise Setup("%s %s is no full object id: `whose` takes one commit by its full id (40 or 64 hex "
                                "digits, either letter case); nothing is touched" % (flag, shown(given)))
            if isinstance(args.identity, str) and args.identity != args.identity.strip(" \t"):
                # V18 AS REVISED AT 08:39:42Z: the identity is given bare; V18's trimming is of a commit's name
                #   field, never of this argument, which is not trimmed into a match
                raise Setup("--identity has a space or a tab at an end: the identity is given bare (V18 trims a "
                            "commit's name field, never this argument); judged before the store is read")
            if not is_text_line(args.identity):
                raise Setup("--identity is not one line of printable ASCII")
            if "<" in args.identity or ">" in args.identity:   # THE IDENTITY IS ONE TEXT: nothing is parsed out of it
                raise Setup("--identity holds `<` or `>`: the identity is one text, a name or an address, held "
                            "whole against each line's name and its address; judged before the store is read, "
                            "nothing is touched")
            if args.mode == "whose":
                return run_whose(args)
            ends = args.span.split("..")
            if len(ends) != 2 or not all(ends) or "..." in args.span:
                raise Setup("--range is not BASE..HEAD")
            revs = ((ends[0], "--range base"), (ends[1], "--range head"))
        for rev, what in revs:
            rev_form(rev, what)
        out = Out(args.out, args.repo)
        #   every argument and path held; nothing stands at --out, and nothing is written there before the end
        where = temp_folder()
        home = git = None
        try:   # The temporary home is made INSIDE the guard that removes it, so no stop falls between them (and
            #   no stop raises anywhere but at the tool's own checks, none falls inside its making either)
            home = tempfile.TemporaryDirectory(prefix="contributed-admit-home-", dir=where)
            git = Git(args.repo, home.name)
            code = run_mode(args, git, revs, out)
        except BaseException:   # before the placing: what the run made is removed, nothing is placed
            for undo in ((git.close if git is not None else None), (home.cleanup if home is not None else None)):
                try:
                    if undo is not None:
                        undo()
                except BaseException:
                    pass
            raise
        return after_placing(code, git, home)
    except Setup as e:
        if stop_taken() and not HOLDING:   # a git call the interruption ended: said as the interruption
            raise KeyboardInterrupt
        say_setup(str(e))
        return 2


REFUSED_WORD = "refused by rule"   # D2's ONE CLOSED WORD for a commit a rule of the tool's own stops (W2's fourth)
BOUND_MARK = "COMMIT_BOUND"   # the rule's mark for a commit object over the bound (V28; its size is the store's)


def whose(git, oid: str, identity: bytes) -> list:
    """`whose --commit`: ONE commit, by its full id, answered by whose_one, THE ONE CODE PATH of every form. It reads
    no object but that commit (no tree, no parent, no object a header line names) and writes nothing but its
    print."""
    return whose_one(git, oid, identity)[0]


def whose_one(git, oid: str, identity: bytes, named_by=None, flag="--commit"):
    """THE ONE CODE PATH of `whose` (the merge block's D2 and D3 (1), (5)), for `--commit`, for each commit of `--walk`
    and for each id of `--list`, and THE ONE PLACE A LINE IS ANSWERED in all three (whose_line gives the word): the
    commit `oid` read raw, hashed (V25) and bounded (COMMIT_BOUND, V28) by Git.header_object, held by parse_commit
    (V26 a, b, d, f) through Learnt. Gives (the print's lines, the parsed commit or None, the stop):
      - EVERY `author` line and EVERY `committer` line the commit holds, in the commit's order, as `KIND WORD` (one
        of three words), then `parents N`, the count of the commit's `parent` lines; the stop is "the identity's on
        a line" where any line's word is the identity's (W2: it CARRIES the identity), else None;
      - a commit whose bytes were read and hashed and which V26 (a), (b), (d) or (f) stops, or whose size the store
        gives over COMMIT_BOUND, is ANSWERED (exit 0) by ONE line, `refused by rule (MARK)`, the rule's mark, and NO
        parent count (its header is not trusted for one); the commit is None and the stop is "refused by rule".
    An id the store does not give, bytes that do not hash, a chain over CHAIN_BOUND, a read git cannot make inside
    GIT_LIMIT and an object that is no commit are each a setup refusal, exit 2, NO ANSWER (D2), as before.
    `named_by`: the commit whose first parent `oid` is, in a walk (said in the line where it is no commit)."""
    if len(oid) != 2 * git.width:
        raise Setup("%s %s is no full object id of this store's format (%s) (V24 a)" % (flag, shown(oid), git.fmt))
    oid = oid.lower()   # V26 (a): either letter case, lowered before any use
    try:
        kind, learnt = git.header_object(oid)
    except Stop as e:
        over = getattr(e, "over", None)
        if over is None or over.kind != "commit":   # a tag, a tree or a blob over the bound: no commit, NO ANSWER
            raise
        # W2's fourth answer: a commit over the commit object's bound, its size the store's (the same in every store)
        #   THE ANSWER RESTS ON THE STORE's HEADER, UNHASHED, and its line says so (the object is not read, V28)
        return ["%s (%s): it rests on the store's header, unhashed: a commit of %d bytes, over the bound of %d; "
                "the object is not read" % (REFUSED_WORD, BOUND_MARK, over.size, COMMIT_BOUND)], None, REFUSED_WORD
    if kind != "commit":
        # UNDER THE SUB-COMMAND, AS REVISED AT 17:36:10Z: its argument is a commit's id; the object was read and
        #   hashed (V25) above before its kind is said here, and nothing is peeled (V24 b's peel is admit's and
        #   authored's): a tag, a tree or a blob is exit 2, one line, NO ANSWER
        raise Setup("object %s%s is not a commit (it is a %s): `whose` reads one commit by its id and peels nothing, "
                    "NO ANSWER" % (oid, "" if named_by is None else ", the first parent of commit %s," % named_by,
                                   shown(kind)))
    try:
        c = learnt.header()   # V26: the commit's shape
    except RuleStop as e:   # read and hashed, and a rule of the tool's own about its bytes stops it: answered
        return ["%s (%s)" % (REFUSED_WORD, e.mark)], None, REFUSED_WORD
    words = [(k, whose_line(identity, x)) for k, x in zip(c.keys, c.idents)]
    lines = ["%s %s" % kw for kw in words] + ["parents %d" % len(c.parents)]
    return lines, c, ("the identity's on a line" if any(w == IDENTITY_WORD for _, w in words) else None)


def whose_walk(git, start: str, identity: bytes):
    """`whose --walk` (the merge block's D3): from `start`, each commit answered by whose_one (the one code path) and
    its block printed and flushed; the walk STOPS AFTER THE FIRST COMMIT THAT CARRIES THE IDENTITY ON ANY LINE OR IS
    REFUSED BY RULE (D3 (2), W2), and reads nothing below it; it ends at a commit of no parent; else the next id is
    the FIRST `parent` line of the commit just read and hashed (Commit.parents[0], parse_commit's reading of its own
    bytes), and no git call but the object read supplies it. What was learnt of each commit is dropped (Git.forget)
    before the next is read but the memo of chain sums, kept and bounded at MEMO_FIGURE ids: the run holds one
    commit and that figure, never a count of them (term 3 with V30)."""
    if len(start) != 2 * git.width:
        raise Setup("--walk %s is no full object id of this store's format (%s) (V24 a)" % (shown(start), git.fmt))
    oid, above = start.lower(), None
    git.objects().figure = MEMO_FIGURE   # the walk's memo of chain sums: kept across commits, bounded (forget)
    while True:
        lines, c, stop = whose_one(git, oid, identity, above, "--walk")
        if stop is not None:   # D3 (2): the identity on ANY line, or refused by rule
            end = ["stopped after %s: %s; nothing below it is read" % (oid, stop)]
        elif not c.parents:
            end = ["ended at %s: it names no parent (the root)" % oid]
        else:
            end = []
        print_lines(["commit %s" % oid] + lines + end)   # streamed: printed and flushed as it is answered
        if end:
            return
        above, oid = oid, c.parents[0]   # term (4): the first `parent` line of the commit just hashed
        git.forget()   # term (3): nothing of the commit answered is kept but the bounded memo of chain sums


LIST_LINE_BOUND = 130   # `whose --list`: one input line is at most a 64-digit id and its line feed; longer is off form


def whose_list(git, identity: bytes, src):
    """`whose --list` (the merge block's D3 (5)): the ids on standard input, one full id to a line, each answered RAW
    by whose_one (the one code path, as `--commit` answers it), IN ORDER, WITH NO STOP: one block per id, `commit
    <id>` then the one-commit form's lines. Streamed: each line is read, answered, printed and flushed before the
    next is read, and what was learnt of the commit is dropped (Git.forget) as the walk drops it, the memo of chain
    sums bounded at MEMO_FIGURE: the run holds no count of ids. A line off its form (no full id, an empty line, a
    line past LIST_LINE_BOUND) ends the run 2 at that line; so does any id whose_one gives NO ANSWER for, the blocks
    before it then NO ANSWER as the walk's are (a job reads the exit first)."""
    git.objects().figure = MEMO_FIGURE
    n = 0
    while True:
        ln = src.readline(LIST_LINE_BOUND)
        if not ln:
            return
        n += 1
        if not ln.endswith(b"\n"):
            raise Setup("--list: input line %d %s: each id is one line ended by a line feed, at most %d bytes"
                        % (n, "is longer than its bound" if len(ln) >= LIST_LINE_BOUND else "has no line feed",
                           LIST_LINE_BOUND))
        given = ln[:-1].decode("ascii", "replace")
        if rev_form(given, "--list line %d" % n) != "id":
            raise Setup("--list: input line %d %s is no full object id: each line is one commit by its full id; "
                        "nothing is resolved" % (n, shown(given)))
        lines, _, _ = whose_one(git, given, identity, None, "--list line %d:" % n)
        print_lines(["commit %s" % given.lower()] + lines)
        git.forget()


def run_whose(args) -> int:
    """`whose` on one store: the same setup as `authored` (the store held by V20 before any object is read), then
    the form's print, exit 0; nothing is written at any path."""
    where = temp_folder()
    home = git = None
    try:
        home = tempfile.TemporaryDirectory(prefix="contributed-admit-home-", dir=where)
        git = Git(args.repo, home.name)
        git.hold_store()
        who = args.identity.encode("utf-8", "surrogateescape")
        if args.walk is not None:
            whose_walk(git, args.walk, who)
        elif args.list:
            whose_list(git, who, sys.stdin.buffer)
        else:
            print_lines(whose(git, args.commit, who))
    except BaseException:
        for undo in ((git.close if git is not None else None), (home.cleanup if home is not None else None)):
            try:
                if undo is not None:
                    undo()
            except BaseException:
                pass
        raise
    return after_placing(0, git, home)


def after_placing(code: int, git, home) -> int:
    """AFTER THE REPORT IS PLACED THE EXIT IS THE VERDICT's OWN (0 where it admits, 1 where it refuses) and nothing
    after changes it: the four stops are blocked (Out.write), the run's own time bound is void, and a fault in
    closing git or removing the temporary home is ONE line on the second stream naming what was left behind, the
    exit unchanged."""
    left = []
    try:
        git.close()
    except BaseException as e:
        left.append("git's object reads, not closed cleanly (%s)" % type(e).__name__)
    try:
        home.cleanup()
    except BaseException as e:
        left.append("the tool's temporary home %s (%s)" % (shown(home.name), type(e).__name__))
    if left:
        emit(2, "contributed_admit: the report is placed and the answer stands (exit %d); left behind: %s\n"
             % (code, "; ".join(left)))
    return code


def temp_folder() -> str:
    """the folder the tool's empty home is made in is the one TMPDIR names, and it must be a
    real folder; a TMPDIR naming no folder is a setup refusal, exit 2, so the home never falls to another folder
    the interpreter would choose (the host's shared temporary folder). Where TMPDIR is not set the interpreter's
    own choice stands, and that is said here."""
    t = os.environ.get("TMPDIR")
    if t is None:
        return tempfile.gettempdir()
    try:
        st = os.stat(t)
    except OSError:
        raise Setup("TMPDIR %s names no folder; the tool's empty home is made nowhere else" % shown(t))
    if not t or not stat.S_ISDIR(st.st_mode):
        raise Setup("TMPDIR %s names no folder; the tool's empty home is made nowhere else" % shown(t))
    return t


def run_headers(args) -> int:
    """`headers`: the recorded differential (THE DIFFERENTIAL KEPT), under THE OUTPUT CLASS: exit 2, with nothing
    at `--out` touched and none written, for an argument off its form, `--sha256` not 64 lower-case hex, `--out` the
    fixture itself or ANYTHING standing at `--out`, a fixture naming no file, unreadable, over its bound, off its
    sum, off its form, or an object off its id; exit 0 or 1 writes this run's report."""
    try:
        if re.fullmatch("[0-9a-f]{64}", args.sha256) is None:
            raise Setup("--sha256 is not 64 lower-case hex")
        fx = os.path.abspath(args.fixture)
        if os.path.abspath(args.out) == fx:
            raise Setup("--out is --fixture: it names an input this run reads; nothing is touched")
        out = Out(args.out, fx)
        if not os.path.lexists(args.fixture):   # L3: a fixture path naming no file is refused before anything is
            raise Setup("--fixture %s names no file; nothing is touched" % shown(args.fixture))   # read
        doc, got = read_fixture(args.fixture, args.sha256)
        res = differential(doc)
        report = dict(res, schema=HEADERS_SCHEMA, fixture_sha256=got, git_release=doc["git_release"],
                      object_format=doc["object_format"])
        lines = ["DIFFERENTIAL %d objects (%d commits, %d tags), git's reading recorded by %s; fixture sha256 %s"
                 % (res["objects"], sum(res["by_kind"]["commit"].values()), sum(res["by_kind"]["tag"].values()),
                    shown(doc["git_release"]), got),
                 "  both read the same: %d" % res["same_reading"],
                 "  both refuse: %d" % res["both_refuse"],
                 "  git reads and the tool stops: %d" % res["git_reads_tool_stops"],
                 "  the tool reads what git reads otherwise: %d" % res["reads_otherwise"],
                 "  the tool reads what git refuses: %d" % res["reads_what_git_refuses"]]
        lines += ["  %ss: %s" % (k, ", ".join("%s %d" % (c, res["by_kind"][k][c]) for c in CLASSES))
                  for k in ("commit", "tag")]
        lines += [line(f) for f in res["refused"]]
        print_lines(lines)   # THE OUTPUT: the lines first, then the report
        global VERDICT
        VERDICT = 1 if res["refused"] else 0
        out.write(report)
    except Setup as e:
        say_setup(str(e))
        return 2
    return 1 if res["refused"] else 0


def run_mode(args, git, revs, out) -> int:
    """One sub-command on one store; a setup error is raised to main, which prints it and exits 2."""
    git.hold_store()   # V20: before any object is read; V25: the object format read once
    resolved = [git.resolve(rev, what) + (what,) for rev, what in revs]   # no object read yet (THE OUTPUT CLASS)
    peeled = []
    for x in resolved:   # the base first: admit's head is held with its top tree's bound set (V25 with L4)
        bound = (git.tree_size(git.top_tree(peeled[0][0])) or 0) + ROOT_ENTRY_WIDEST + git.width \
            if args.mode == "admit" and peeled else None
        peeled.append(git.peel(*x, tree_bound=bound))
    (base, base_name, base_named), (head, head_name, head_named) = peeled
    names = {"base_ref": None if base_name is None else {"name": base_name, "id": base_named},
             "head_ref": None if head_name is None else {"name": head_name, "id": head_named},
             "object_format": git.fmt}
    #   V24 (a): the report states each ref name beside the id it resolved to (null where an id was given; a tag is
    #   peeled, by its raw objects, to the commit the id fields name); V25: the store's object format
    if args.mode == "admit":
        ids, refused = admit(git, base, head)
        doc = dict(names, schema=REPORT_SCHEMA, base=base, head=head, ids=ids, refused=refused, admit=not refused)
        lines = [line(f) for f in refused] if refused else ["ADMIT %d %s" % (len(ids), " ".join(ids))]
    else:
        judged, refused = authored(git, base, head, args.identity)
        doc = dict(names, schema=AUTHORED_SCHEMA, range="%s..%s" % (base, head), identity=args.identity,
                   commits=judged, refused=refused, red=bool(refused))
        lines = [line(f) for f in refused] if refused else \
            ["GREEN %d commits, %d of the identity" % (len(judged), sum(j["judged"] for j in judged))]
    print_lines(lines)   # THE OUTPUT: every line written and flushed BEFORE the report is placed
    global VERDICT
    VERDICT = 1 if refused else 0   # the exit once the report is placed: nothing after changes it
    out.write(doc)
    return VERDICT


def hold_descriptors() -> set:
    """THE OUTPUT PARAGRAPH: DESCRIPTORS 0, 1 AND 2 ARE HELD OPEN ON THE NULL DEVICE BEFORE ANY PIPE IS MADE. Each of
    the three that is closed at the start is opened on the null device at its own number, so no pipe the tool makes
    later (git's) can take the number of a standard stream, and no line can be written into git's pipe. Gives the
    set of the streams found closed."""
    closed = set()
    for fd in (0, 1, 2):
        try:
            os.fstat(fd)
        except OSError:
            closed.add(fd)
            try:
                nul = os.open(os.devnull, os.O_RDWR)
                if nul != fd:
                    os.dup2(nul, fd)
                    os.close(nul)
            except OSError:
                pass
    return closed


FLAGS = ("--repo", "--base", "--head", "--range", "--identity", "--out", "--fixture", "--sha256", "--commit",
         "--walk")


def words_held(words: list):
    """`-h` or `--help` with anything more than the mode is the tool's one setup line (exit 2, nothing judged,
    nothing at --out), and so is any flag given twice (the parser would take the last silently)."""
    if any(w in ("-h", "--help") for w in words) and len([w for w in words if w not in ("-h", "--help")]) > 1:
        raise Setup("-h is given with a command line: the help is given alone (`contributed_admit.py MODE -h`); "
                    "nothing is judged and nothing is touched")
    seen = set()
    for w in words:
        f = w.split("=", 1)[0] if w.startswith("--") else None
        if f in FLAGS:
            if f in seen:
                raise Setup("%s is given twice: each flag is given once; nothing is judged and nothing is touched" % f)
            seen.add(f)


INTERRUPTED = None   # the name of the first stop taken, or None
HOLDING = False   # set as the part file is made: from then on a stop is held, never raised
PLACED = False   # set once the report is placed at --out: the exit is then the verdict's own
VERDICT = None   # that exit: 0 where it admits, 1 where it refuses
STOPS = tuple(getattr(signal, n) for n in ("SIGINT", "SIGTERM", "SIGHUP", "SIGQUIT") if hasattr(signal, n))


def interrupted_line() -> str:
    return ("an interruption (%s) ended the run before its answer: NO ANSWER, nothing at --out is this run's"
            % (INTERRUPTED or "SIGINT"))


def named(signum) -> str:
    try:
        return signal.Signals(signum).name
    except ValueError:
        return "signal %d" % signum


def interrupted(signum, frame):
    """THE OUTPUT: THE HANDLER RECORDS THE STOP AND RAISES NOTHING. SIGINT, SIGTERM, SIGHUP or SIGQUIT taken
    before the placing ends the run as an interruption, named as one (never as memory), exit 2, nothing placed and
    what the run made removed; but the handler itself only records the first stop's name. The interpreter may run a
    handler inside a callback of its own (a weak reference's, its import machinery's), where an exception raised
    would be printed by the interpreter and DROPPED; so no exception is ever raised here. The stop is acted on by
    the tool's own code: `stop_check` at each question to the store and each wait on a pipe (the wakeup pipe, which
    the interpreter's C-level handler writes at the moment of the signal, wakes every wait), and ONCE MORE in
    Out.write after the four stops are blocked and before the part file is made, where the wakeup pipe is read so
    that a stop delivered at any moment before the block is seen: such a run ends 2 and places nothing."""
    global INTERRUPTED
    if INTERRUPTED is None:
        INTERRUPTED = named(signum)


WAKE = None   # (read end, write end) of the wakeup pipe the interpreter writes each taken signal's number into


def hold_wakeup():
    """the wakeup pipe, made once by the guard before any handler of its own is set: both ends non-blocking,
    neither inherited by git; the interpreter's C-level handler writes one byte into it at each stop taken."""
    global WAKE
    try:
        r, w = os.pipe()
        os.set_blocking(r, False)
        os.set_blocking(w, False)
        signal.set_wakeup_fd(w, warn_on_full_buffer=False)
        WAKE = (r, w)
    except (OSError, ValueError):
        WAKE = None


def stop_taken() -> bool:
    """whether a stop was taken in this run, by the handler's record or by a byte in the wakeup pipe (a stop
    whose C-level handler ran but whose handler of this text has not run yet)."""
    global INTERRUPTED
    if WAKE is not None:
        try:
            got = os.read(WAKE[0], 64)
        except (BlockingIOError, InterruptedError):
            got = b""
        except OSError:
            got = b""
        if got and INTERRUPTED is None:
            INTERRUPTED = named(got[0])
    return INTERRUPTED is not None


def stop_check():
    """a stop taken before the placing is acted on HERE, in the tool's own code and never inside a callback of
    the interpreter's: KeyboardInterrupt, which main answers by removing what the run made and the guard by the
    interruption's one line, exit 2. Once the part file is being made (HOLDING) nothing is raised: the four stops
    are blocked then and none is taken."""
    if not HOLDING and stop_taken():
        raise KeyboardInterrupt


def wake_fds() -> list:
    """The wakeup pipe's read end, added to every wait on a pipe so that a stop ends the wait at once."""
    return [WAKE[0]] if WAKE is not None and not HOLDING else []


def hold_stops():
    """The four stops blocked for the rest of the process (never unblocked): a stop sent now is held pending and
    the process leaves by its own exit (leave), so it is never taken."""
    try:
        signal.pthread_sigmask(signal.SIG_BLOCK, STOPS)
    except (OSError, ValueError, AttributeError):
        pass


def guarded(argv=None) -> int:
    """NO ERROR OF THE INTERPRETER's OWN REACHES THE READER: every operating-system error the run meets, and any
    other error of the interpreter's own, is ONE setup line on standard error and exit 2, never a traceback and
    never the exit of a refusal. Nothing is at --out then: the report is written only at a run's end.
    WHICH EXITS LIE ON WHICH SIDE (THE OUTPUT). Exit 0 and 1: every line was written to standard
    output and flushed, THEN this run's report was placed at --out. Exit 2: a setup refusal, one line on standard
    error, and NOTHING at --out; on the first side (an argument, a path, --out, TMPDIR, before the store is read)
    nothing is touched; on the second (an absent object, V20 d; an object off its hash, V25; a tree or header this
    tool cannot read; a standard output that could not be written: a full disk or a closed pipe) the store has been
    read and still no report is placed. A standard error that cannot be written makes the same exit 2 silent. The
    interpreter's own exit (120, a failed flush at its end) is never this tool's: every stream is written by the
    operating system's own writes, and one that fails is pointed at the null device.
    AFTER THE REPORT IS PLACED (Out.write, after_placing, leave): the four stops are blocked from the making of the
    part file to the process's end, the exit is the verdict's own, a later fault is one line on the second stream
    naming what was left behind, and the run leaves by the operating system's exit with no teardown of the
    interpreter's. WHAT NO LINE OF THE TOOL CAN HOLD. A signal before the tool's first line ends the run by the
    signal with nothing at --out, which is NO ANSWER. A kill that cannot be blocked may fall after the placing and
    leave this run's report beside an exit that is not 0."""
    closed = hold_descriptors()   # FIRST, before any pipe is made
    hold_wakeup()   # the wakeup pipe before the guard's handlers, so no stop is taken unseen
    for sig in STOPS:   # THE OUTPUT: each of the four stops is held as an interruption from here on: one line, exit 2
        try:
            signal.signal(sig, interrupted)
        except (OSError, ValueError):
            pass
    for fd in (0, 1, 2):   # the three descriptors it holds are set BLOCKING; no other is changed
        try:
            if not os.get_blocking(fd):
                os.set_blocking(fd, True)
        except OSError:
            pass
    if 1 in closed:   # a standard output closed at the start: found now and refused (silent where 2 is closed too)
        say_setup("standard output is closed at the start: the lines could not be printed, so nothing is judged "
                  "and nothing is placed at --out")
        return 2
    try:
        words_held(sys.argv[1:] if argv is None else list(argv))
        code = main(argv)
    except Setup as e:   # raised before the parser (V24 a's hyphen word) or by it (Parser.error)
        say_setup(interrupted_line() if stop_taken() and not HOLDING else str(e))
        code = 2
    except SystemExit:   # THE OUTPUT: the parser's own help (-h) or usage ends 2: NO ROAD TO EXIT 0 LEAVES NO REPORT
        code = 2
    except KeyboardInterrupt:   # THE OUTPUT: a stop is named as an interruption, exit 2, nothing at --out
        hold_stops()
        say_setup(interrupted_line())
        code = 2
    except (Exception, RecursionError, MemoryError) as e:
        if PLACED:   # AFTER THE PLACING: one line naming what was left, the exit the verdict's own
            emit(2, "contributed_admit: the report is placed and the answer stands (exit %d); after it, an error "
                    "(%s) left the run's closing undone\n" % (VERDICT, type(e).__name__))
            code = VERDICT
        elif isinstance(e, OSError):
            say_setup(interrupted_line() if stop_taken() and not HOLDING else
                      "an operating-system error (%s): %s" % (type(e).__name__, shown(str(e))))
            code = 2
        else:
            say_setup("an error of the tool's own (%s): %s; nothing at --out is this run's"
                      % (type(e).__name__, shown(str(e))))
            code = 2
    hold_stops()   # THE ANSWER IS GIVEN: no stop is taken from here to the process's end
    for fd, stream in ((1, sys.stdout), (2, sys.stderr)):   # THE OUTPUT: what the interpreter itself still holds (the
        try:                                                 # parser's help text) written now, never at its end
            if stream is not None:
                stream.flush()
        except (OSError, ValueError):
            quiet(fd)
            if not PLACED:   # after the placing nothing changes the verdict's exit
                code = 2
    return code


def leave(argv=None):
    """THE RUN LEAVES BY ITS OWN EXIT: the answer given, the four stops blocked, the process ends at once by the
    operating system's own exit, so no teardown of the interpreter's runs after the answer: it prints nothing and
    cannot be ended by one of the four. A first stop that falls in guarded's own last steps, before the placing, is
    the interruption's one line, exit 2."""
    try:
        code = guarded(argv)
    except KeyboardInterrupt:
        hold_stops()
        say_setup(interrupted_line())
        code = 2
    hold_stops()
    posix._exit(code)


if __name__ == "__main__":
    leave()
