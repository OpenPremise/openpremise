# Requirements for `ci/tools/contributed_admit.py`

Specification of the program (`ci/tools/contributed_admit.py`) that decides whether an outside
contributor's pull request is add-only premise data of the closed form (`contributed/<ID>/`),
checks commits of the merging identity on pushes (`authored`), classifies commit authorship
(`whose`), runs the recorded header differential (`headers`), and reserves the unimplemented
`remake` sub-command.

**Workflow status:** the three entry workflows (`contributed-merge.yml`, `contributed-landed.yml`,
and `contributed-authored.yml`) are inactive in the public cut.

**Diagnostic labels:** where a rule below carries a short label (`G-c`, `V9`, `V11`, `V16`, `V17`,
`V18`, `V20`, `V24`, `V25`, `V26`, `V27`, `V27b`, `V28`, `V29`, `V31`, `V32`, `V33`, `V34`, `V35`), that
label matches the diagnostic identifier printed at runtime by `ci/tools/contributed_admit.py` or
by the inactive contribution workflows.

## 0. WHY

The root says entry is open and a contributed premise carries nothing until the tree makes its footing again. So what
an outside contributor sends is DATA THAT CARRIES NOTHING, in a root no premise tool opens. Whether a pull request is only
that is a question a program can decide whole, without manual review to admit the shape.

## 1. WHAT A CONTRIBUTOR SENDS

- THE ROOT is `contributed/`, a top-level path. A CONTRIBUTION is one folder `contributed/<ID>/`, ID the
    premise's id (64 lower-case hex), holding exactly these regular files, mode 100644, and no other entry:
      ROW.json      required    the premise as a ledger row would hold it
      CITES.json    required    the closed list of cites
      RECORD.json   required    the contributor's own record of its read
      READ.txt      required    the contributor's primary read
      SECOND.txt    optional    an optional supplementary read; it carries no extra weight here
    ANY SIXTH NAME is refused by name (`file_name`): test cases cover `requirements.json`, `CLAIMS-TABLE-X.json`, and
    another unexpected name. Any future widening of the five names must be compared against gate-recognized filenames across the tree.
- CANONICAL BYTES: every JSON file's bytes are exactly the canonical form: keys sorted, one space of indent, one line feed at the
    end, ASCII, no key twice at any depth. A text file is printable ASCII and line feeds, ending in one line feed (a
    READ.txt of one line feed is left as the tool has it).
- ROW.json, keys exactly, as the ledger's own library rows hold them: `id` (ID); `artefact` {`kind` "external",
    `path` null, `sha` (the archive's sha256)}; `statement` (one line of printable ASCII, 1 to 65,536 bytes, not all
    spaces); `scope` (one of THE SCOPES, below); `source` (one line of printable ASCII, 1 to 16,384 bytes: where the statement is taken from, in the
    contributor's words); `status` "premised"; `proof` null. NO `alias` and NO `limit_items`: those are the tree's
    to give. THE ID IS THE CONTENT KEY, recomputed by the decider as the tree gate computes it: the sha256 of the
    canonical JSON (sorted keys, separators `,` and `:`, UTF-8) of {"pin": artefact.sha, "statement": statement}.
    THE PyPI PACKAGE NAME has no bound of its own: its registry publishes no length for a name, and ROW.json's own
    bound already bounds it.
- THE SCOPES, a closed list, each a regular expression held to the whole text (a scope off every form is `keys`, at
    ROW.json and at CITES.json, each with one line naming the form it is off):
    `library/<registry>/<package>`, registry one of pypi, npm, crates, go, nuget, and the package of that registry's
    own name form: npm names of the registry's present form only and at most 214 characters; crates at most 64; a
    NuGet id parts of letters, digits and `_` joined by single `.` or `-`, at most 100 characters (NuGet's own
    bound); a Go module path a lower-case host holding a full stop, then elements of letters, digits, `_`, `-` and
    `.`, none empty and none beginning or ending with a full stop (so none is `.` or `..`), no `~` and no `+`
    (PyPI and Go publish no length, and ROW.json's own bound bounds them);
    `library/maven/<group>/<artifact>`, a group of dot-joined parts of letters, digits, `_` and `-`, and an artifact
    of letters, digits, `_`, `-` and `.` that neither begins nor ends with a full stop;
    exactly `library/cpython/cpython`, the standard library;
    `os/<distro>/<package>`, distro one of alpine, almalinux, amazonlinux, arch, centos, debian, fedora, opensuse,
    rhel, rocky, ubuntu, and the package of that family's own name form (Debian policy 5.6.1's for debian and
    ubuntu: lower case, at least two characters; the RPM form for the RPM distributions; abuild's for alpine;
    pacman's for arch);
    `kernel/linux/<release>`, a kernel.org release: two to four whole numbers joined by full stops, each of at most
    nine digits with no leading zero (`6.6`, `6.6.12`; four for the 2.6 series); no other scope under `kernel/` is admitted (the
    ledger's own `kernel/...` scopes are the tree's, never a contributor's);
    `runtime/<name>/<release>`, name one of bun, cpython, deno, dotnet, erlang-otp, go, node, openjdk, php, pypy,
    ruby, rust, and a final release of one to four such whole numbers.
    No part of a scope names a file the tool opens: a scope is data the row carries.
- CITES.json: `schema` "openpremise.contributed-cites/v1"; `premise` (ID); `scope`; `archive` {`name` (exactly
    `[A-Za-z0-9][A-Za-z0-9._+-]{0,254}`: the archive check joins it into an address, so no slash, space or mark of
    an address may stand in it; AND where the scope is `library/cpython/cpython`, exactly `Python-<release>.tar.xz`
    or `Python-<release>.tgz`, <release> three whole numbers joined by full stops, none with a leading zero: a
    final release's source archive; a pre-release is `keys`; where the scope is `library/go/<module>`, the module
    proxy's own name, `v<major>.<minor>.<patch>[-<pre-release>][+incompatible].zip`; where the scope is
    `kernel/linux/<release>`, exactly `linux-<release>.tar.xz` or `linux-<release>.tar.gz` OF THE SCOPE's OWN
    RELEASE; each else `keys`), `sha256`}; `cites`, a list, not empty, sorted BY THE
    CLAUSE's NUMBER and, among the cites of one clause, BY THE TOOL's WHOLE ORDER (the member; then a cite with
    no `lines` before one with them; then the lines; then the sha256), so that one set of cites has one form
    of bytes; none twice, each exactly {`clause` (`C` and a whole number from 1, no leading zero), `member`
    (the archive member's stored name: printable ASCII, relative, no empty or `..` part, no backslash), `sha256`,
    `lines` ([first, last], 1 <= first <= last, or null)}.
- RECORD.json, keys exactly: `schema` "openpremise.contributed-read/v1"; `premise` (ID); `release` (digits and
    full stops, beginning and ending with a digit, no two full stops together); `clauses` (a whole number from 1 to
    64); `read` {`path` "READ.txt", `sha256`}; `second` (null, or {`path` "SECOND.txt", `sha256`}); `not_established`,
    a list, not empty, of {`what`, `work`}, each one line of printable ASCII OF AT LEAST ONE CHARACTER (an item with
    either of no characters is `keys`).
- CROSS-FILE AGREEMENT: the three ids are ID; ROW's scope is CITES' scope; ROW's `artefact.sha` is CITES'
    `archive.sha256` (the archive's name stands in CITES alone); under the scope `library/cpython/cpython` RECORD's `release` is the three numbers of the
    archive's name; under `kernel/linux/<release>` and `runtime/<name>/<release>` RECORD's `release` is the scope's
    own release; every clause C1 to C<clauses> has at least one cite and no cite names a clause beyond;
    `read.sha256` is the sha256 of READ.txt's bytes, and `second`'s of SECOND.txt's. `second` AND THE FOLDER AGREE
    BOTH WAYS: a SECOND.txt standing where `second` is null, and a `second` naming a SECOND.txt that does not stand,
    are each `files_disagree`.
- SIZE AND COUNT BOUNDS, each a validation of an external input stated in the tool's text with its reason: ROW.json 196,608
    bytes (the statement's and the source's bounds doubled for a quote or a backslash written escaped, with room);
    RECORD.json 16,384; CITES.json, READ.txt and SECOND.txt 262,144 bytes each (the cites file's bytes are its one
    bound); AT MOST 8 CONTRIBUTIONS (ids) in one pull request; the added root's walk, V11.
- WHOLE NUMBERS in CITES.json and RECORD.json (a clause's number, both numbers of `lines`, `clauses`) are written
    with AT MOST NINE DIGITS, no sign, no leading zero; else `keys`. No integer is parsed before its text is held to
    that form, so no input can raise the parser's own error. A JSON NUMBER with a leading zero (`clauses`, a number
    of `lines`) is not valid JSON and is `bytes_form`, by the refusal-code order of section 2; a clause written `C01`
    is a JSON string off CITES.json's clause form and is `keys`. A number written with an exponent (`2E0`) or a
    fraction (`2.0`) is valid JSON and is off this form: `keys`. `bytes_form` stays for non-JSON or non-canonical bytes.

## 2. THE DECIDER, `admit`

- THE TOOL: `ci/tools/contributed_admit.py admit --repo DIR --base COMMIT --head COMMIT --out REPORT.json`, the
    standard library only. It reads the two commits' trees and blobs BY OBJECT; it checks out nothing, runs no file
    of the head, follows no link and opens no path outside the repository's store.
- EXITS AND REPORT: ADMIT (exit 0) only where every rule holds; else REFUSE (exit 1), one line for each fault, sorted, each
    `REFUSED <code> <path or id>: <why>`; a setup refusal (no such commit, a store it cannot read, and each setup failure this specification names) is exit 2. The report is {schema, base, head, ids (sorted),
    refused [{code, at, why}], admit (a boolean)}. A fault is said once. Section 11 rules the report's place and the
    exits; section 7 what is NO ANSWER.
- THE REFUSALS, a closed list of THIRTEEN, each covered by acceptance test cases for its refusal path:
      empty               no path differs between base and head: nothing is contributed, and nothing is admitted
      changed_outside     a path outside `contributed/` differs between base and head in any way
      not_added           a path under `contributed/` that the base holds is changed, deleted, renamed or re-moded
      entry_kind          an added entry that is no regular file of mode 100644 (a link, a submodule, an executable)
      folder_name         an added path not of the form contributed/<64 hex>/<file>, or deeper
      file_name           a file whose name is none of the five
      file_missing        a contribution without one of the four required files
      bytes_form          a file off canonical bytes, or over its size/walk bound
      keys                a JSON file whose keys or a value's form are off ROW.json, CITES.json, or RECORD.json rules
      id_key              ROW's id is not the recomputed content key, or is not the folder's name
      id_in_ledger        the id is a row of the base's premises/PREMISES.json
      files_disagree      cross-file agreement fails, the place named
      too_many            more than 8 contributions
    A fault is reported under the FIRST rule of this list that it breaks; the test suite fixes that order. WHAT A LINE NAMES:
    `file_missing` names the path the missing file would have; `too_many` and `empty` name `contributed/`; every
    other code names the path at fault, or the id where the fault is of a whole contribution. ROW.json standing as a
    folder is `folder_name` alone.
- WHAT IT DOES NOT JUDGE, said in its opening text: that the statement is true, that the cites say what the read
    says (separate footing verification holds that), that the archive exists (the archive check fetches it), or any
    word of the text against the tree's closed names (the standing repository gates judge those over the same head).
- RESERVED SUB-COMMAND (`remake`): the CLI reserves `remake` for a future mode admitting automated premise-footing
    updates. It is not implemented and always exits 2 without writing a report.
V17. AN EMPTY TREE UNDER THE ROOT. An entry under the root that names an empty tree is `entry_kind`, one line,
    wherever it sits and whatever its name, except as said next: git writes no such entry. FOR `admit` ONE ANSWER FOR "NOTHING IS
    CONTRIBUTED": a head whose whole change adds no path (the top tree gaining the root's entry naming the empty
    tree and nothing else; the root holding one entry naming the empty tree and nothing else) is `empty`, the first refusal code; this holds whatever the base's root already holds: an added
    entry naming the empty tree, and nothing else added, changed or deleted, is `empty`. `entry_kind` is for an empty tree BESIDE other
    ADDED paths, AND beside a changed or deleted held path, where it stands with that path's `not_added`; an empty
    tree alone inside a new folder is `empty` (the same alone inside a HELD folder: `empty` at `contributed/`, not
    `not_added`; and alone inside a new folder whose name tree validation would refuse: `empty`, which comes BEFORE the name
    check, so the name is never judged). FOR `authored`'s WALK the top tree's entry of
    the root's name naming the empty tree is a walk line of its own, RED at its place, `authored_outside` as every refusal of `authored`'s walk is, on an
    undo as on any other commit; the undo test cannot silence it. An exact undo of the root's last landing REMOVES
    the root's entry. Test cases: an empty tree alone (`empty`) and beside a valid contribution (`entry_kind`); that undo
    with the entry kept (RED), with it removed (GREEN), each beside its control.

## 3. READING THE STORE

V20. THE STORE IS READ AS IT STANDS, and no read of it reaches a network, another store, or a substitute object.
    NO ONE WRITES THE STORE WHILE THE TOOL RUNS: a fetch, a repack or any other writer during a run makes it a
    store this rule does not describe, and (f) says how the tool holds that. (f)'s THREE HOLDS (the copies counted
    before the first question about an id; an id with no counted copy that git answers is NO ANSWER; the pack
    folder's listing held equal across each read of bytes) ARE WHAT THE TOOL MUST DO ABOUT A WRITER, AND NO RULE ASKS
    MORE ABOUT A WRITER (every other term that ends 2 stands as it is, the chain walk's backstop among them; an implementation may hold more on the safe side, such as holding the listing equal at each subsequent index read or a further count before a read of bytes, and never less). A writer's
    effect that NONE OF THE THREE meets (a pack arriving between the count and git's first look that brings no
    id the run asks without a counted copy; an alternates file written after this term's check of it; an index
    rewritten in place with its size and time kept) is OUTSIDE THIS RULE: the tool's answer is then of a store
    this specification does not describe, and keeping writers out is the caller's responsibility. NOTHING ELSE IS LIFTED BY THAT:
    every other term that ends 2 (V25's hash; (d); section 6's backstop) still ends 2 where it meets a
    writer's effect; outside the rule is only what passes all of them. (The merging workflows' stores are isolated per run and nothing writes them during a call.)
    Before any object is read the tool refuses, as a SETUP refusal with exit 2 and one line naming the cause, a store
    where any of these holds:
    (a) it has a promisor remote, or `extensions.partialclone` set;
    (b) it has an alternates file (objects/info/alternates), or the environment names alternate object folders;
    (c) it has a grafts file or a shallow file: the store would answer a parent question with other parents than the
        commit objects hold; a workflow that needs a shallow store says so and the walk's bound is ruled instead;
        the tool never reads through one silently;
    (d) AN ASKED OBJECT THAT IS ABSENT is exit 2 naming the id (and where it is a parent, the commit that names it),
        never a refusal of the contribution and never a fetch. (d) is of an ASKED object: sections 4 and 5 say
        which objects are never asked. GIT's OWN EMPTY TREE IS NEVER ABSENT: the tree of no entries is answered by
        git whether or not a file or a pack entry holds it, and git itself writes commits that name it and writes no
        file for it. That answer is no fetch, no other store and no substitute: the tool hashes the zero bytes it
        was given as a tree and holds the result to the id it asked (V25). So an asked empty tree is read as held,
        and every rule then applies to it as to any tree. THE EXCEPTION IS THIS ONE OBJECT AND IS MADE BY THE HASH,
        never by a list of ids in the code: any other id git answers without the store holding its bytes is still
        exit 2. The tool's text says this in one sentence;
    (e) THE STORE IS ONE REAL FOLDER: `--repo` is not a folder holding the repository itself (a `.git` FILE that
        points elsewhere is refused), or the store holds a `commondir` file; the store's `objects` folder, its
        `pack` or its `info` folder is a link, or any entry beneath `objects` is a link or is neither a regular
        file nor a folder;
    (f) EVERY OBJECT THE RUN READS STANDS IN ONE COPY (for example: one id twice in one pack's index, a
        delta naming its base by place; a copy git could not inflate and silently replaced by another; a commit in
        two packs answered by which pack git looked in first). An object of which the run asks git ANY QUESTION, its
        header as much as its bytes (THE COPIES ARE COUNTED BEFORE THE FIRST QUESTION PUT TO git ABOUT AN ID, so
        no answer is made from a header of a copy git chose), or any object
        of the chain git rebuilds it through, that stands in MORE THAN ONE COPY in the store (twice in one pack's
        index; in two packs; loose and packed) is NO ANSWER: exit 2, one line naming the object and its copies,
        never a refusal of the contribution and never an answer. The copies are counted from what the tool reads of
        the store itself (the loose path and every pack's index, each index read whole, an id met twice in one
        index counted twice); git is asked nothing for it. AN ID WITH NO COUNTED COPY THAT git ANSWERS (other than
        the empty tree, which is answered by its hash) IS NO ANSWER TOO: a copy came that the count did not
        see. And the pack folder's listing is held equal before and after each read of bytes; a difference is
        NO ANSWER. An index with no pack beside it counts as a copy, and an index the tool cannot read makes
        the count fail: each is NO ANSWER, the safe side, as built. WHY A RULE OF THE STORE's SHAPE AND NOT A CLEVERER
        READ: every question the tool puts to git is by id, and where an id has two copies git chooses, by an
        order no rule of this specification can fix. A store made by one fetch into an empty folder, or packed whole,
        holds each object once; a store fetched in several steps may not, and is NO ANSWER until it is packed
        whole. The merging workflows' stores are loose and populated by one fetch, so they do not meet this case.
    AND FOR EVERY git CALL THE TOOL MAKES: lazy fetching shut off (where the host's git does not know the variable,
    (a) is the hold, and the tool's text says so); replace objects off; no prompt; no configuration read from
    outside the store that could name a program or a remote; the commit-graph off (V24 (c)); the bounds of section 6
    on what git keeps and maps; and the environment names no object folder of its own and no alternate object
    folders: the variables that do are UNSET BY THE TOOL, not trusted to be absent.
    Test cases: a partial clone (the store's packs counted before and after the run: equal, and exit 2); a store with an
    alternates file; one with a replace ref that swaps an admitted tree (the tool reads the true object); a shallow
    store; an absent object; a linked `objects` folder; a linked `pack` folder; one loose object that is a link; a
    `.git` file in place of the folder; a `commondir` file; the environment naming an alternate folder that holds
    the admitted tree's twin; a store with no file for the empty tree and two commits git wrote on it (GREEN);
    main's own entry outside the root naming it (ADMIT); the control, another absent tree (exit 2). THE ASSERTION THAT
    THE RUN WROTE NOTHING INTO THE STORE (a listing before and after) stands in every test case. The workflow's
    own fetch of a whole store is right and is its own: the second hold, not the first.
V24. THE TOOL ASKS GIT NO QUESTION WHOSE ANSWER A DERIVED FILE OF THE STORE CAN GIVE.
    (a) A REVISION IS ONE OF TWO THINGS AND THE TOOL DECIDES WHICH BY THE TEXT ALONE, before any call:
        - a full object id: exactly as many hex characters as the store's object format has (40 or 64), OF EITHER
          LETTER CASE, LOWERED BEFORE ANY USE (as V26 (a) rules an id in a header);
        - a ref's FULL name: it begins `refs/`, is a well-formed ref name, is NOT A SYMBOLIC REF (read by one call
          that says whether that exact name is symbolic, made BEFORE the call that gives its id; the tool follows
          no ref to another name; a symbolic ref is refused whatever it points to), and is confirmed by ONE call
          that reads NO OBJECT AND NO FILE NAMED BY THE CALLER's TEXT (git opens the pack folder and stats a loose
          path, and the tool's text says so), which gives its id; the report states the name and the id. A REF NAME IS RESOLVED ONCE; everything after
          uses the id.
        Anything else is a setup refusal, exit 2, before any object is read: a short id, a bare branch name, HEAD, a
        path of the store, a name with any ancestry, range, peel or path operator (`~`, `^`, `@`, `:`, `..`). The
        tool hands no caller's text to a resolver that reads a file of the store by that text. `authored`'s --range is
        split at its one `..` first, and each side is then a revision of this term.
    (b) EVERY PARENT, ANCESTRY AND REACHABILITY RELATION THE TOOL USES IS READ BY THE TOOL FROM RAW COMMIT OBJECTS,
        each held by V25: `authored`'s range (the commits reachable from the head and not from the base) and a tag
        peeled to its commit. The tool runs no git command that walks history or
        answers from an index of it, and no rev-parse of anything but (a)'s ref name. (`admit` ASKS NO RELATION of the base
        to the head: it compares the two commits' trees, and admits where the base is a sibling of the head as where
        it is an ancestor. What holds the built commit to main's tip: the merging workflow builds it directly on main's tip (section 13), and the
        second `admit` call compares its tree with the tip's; `admit` itself holds no parent line. `admit` still reads
        the head's parents for their kind, V26 (g).)
    (c) FOR EVERY git CALL: the commit-graph off (`core.commitGraph=false`), beside V20's terms; the second hold,
        (b) being the first.
    A store that HOLDS a commit-graph, a multi-pack index or bitmaps is not refused: they are never asked.
    Test cases: the forged commit-graph with the base as `h~2` (exit 2 at (a)), as an id (judged against the true parent)
    and as a ref name; a revision with each operator; a store with a commit-graph chain folder; a tag that names a
    tag; `info/refs`, `logs/HEAD`, `HEAD`, a bare `main`, a 39-character hex, a 40-character hex in a 64-character
    store, a forged info/refs beside a true ref (each exit 2 at (a), or judged against the true ref); an upper-case base id
    (taken); a symbolic ref to `info/refs`, to
    `logs/HEAD`, to another true ref (each refused), and the true ref beside them (judged).
V25. THE TOOL HASHES WHAT IT READS. For every object the tool READS, of any kind and through any git call, it
    computes git's own object id over (type, size, bytes) and holds it to the id it asked for; a difference is a
    setup refusal, exit 2, naming the id, and nothing of that object is used. So "the object" is the bytes the id
    names, whatever file or pack holds them. The store's object format is read once and stated in the report; a
    format the tool does not hash is exit 2. A NAMED OBJECT IS HASHED BEFORE ITS KIND IS BELIEVED: the kind check of
    the object a header line names reads the object, bounded by V28's sizes, and holds its bytes to its id; a forged one is exit 2 by this term; a TREE
    over its bound is refused unread by V28; a COMMIT over the commit object's bound ends 2 (section 5).
    WHAT IS NOT READ IS NOT HASHED: an object no rule uses is not read (section 4), so a file there holding another
    object's bytes is not the run's matter, in `admit` and in `authored` alike; V25 is unchanged for every object a
    rule reads, the root's own trees and the ledger among them. TWO CLASSES HAVE THEIR KIND TAKEN WITH NO HASH: section
    4's (a tree of a range commit that no commit of the identity needs) and section 10's (a commit over its bound,
    in the sub-command alone).
    NOT ESTABLISHED, one sentence of the tool's text: that no two byte strings share an id under the store's hash.
    Test cases: a loose object overwritten with another object's stream, in both modes, for a tree, a commit and a blob;
    an object whose header states another size; over a sound store every test case reads as before; a
    damaged blob of main that no rule uses, beside a contribution the rule admits (ADMIT, the same with and without
    the limit); the same shape in `authored` (GREEN).

## 4. READING TREES

- RAW TREE OBJECTS: the decider reads the raw tree objects of the two commits (each tree it walks, by the store's own object read),
    never a listing folded by path.
- OUTSIDE THE ROOT: the head's top tree is held entry by entry to the base's: its entries unique and in git's
    order, and every entry other than `contributed` byte-equal to the base's (the mode's text as written, the name,
    the object id). Anything else is `changed_outside` at that name: a changed, added or removed entry, an entry
    named twice, a name that holds a slash, an added empty tree, a mode written another way.
    AN ENTRY EQUAL TO ITS TWIN IS ASKED NOTHING, AT ANY DEPTH, THE ROOT's OWN PAIR INCLUDED, in `admit` and in
    `authored` alike: where an entry's object id equals its twin's at that path, the store is asked nothing of that
    object: not its bytes, not its size, not its header's kind. Its kind is what its mode's text says, on each
    side; equal ids make all beneath equal. Where the two entries' mode texts differ, the ENTRY differs and gets
    the line the rule gives a changed mode, from the two entries as written; the equal id is still not asked.
    THE KIND READ FROM A MODE's TEXT IS A FACT OF THAT ENTRY IN THAT PAIR, never of the object, and is not kept as
    the object's kind: a later pair whose ids differ is asked of the store as if nothing had gone before, so no
    answer depends on the order of the run's reads. WHY: an object equal to its twin is main's own and not this
    change's; a question put to it can only turn the rule's answer into NO ANSWER on a store damaged somewhere
    the change did not touch.
    "ASKED NOTHING" IS OF TREE ENTRIES. A commit's own `tree` LINE is another thing: its kind is asked of the store
    for every commit the tool reads (V26 (g)), whether or not its id equals its twin's, and `admit` reads the base's
    top tree, main's own, before it compares the two.
    WHAT THIS DOES NOT BAR: an object a rule of this specification needs is read as that rule says, through whatever equal
    entries lead to it (the base's ledger, section 12).
    AN ENTRY OUTSIDE THE ROOT THAT DIFFERS FROM ITS TWIN IS REFUSED UNREAD: the line comes from the two entries as
    written, exit 1, and its object is NOT ASKED, whether it stands in the store or not.
    Test cases: a top-level blob of main whose loose file is removed, beside a contribution the rule admits (ADMIT);
    README.md changed at the top, its new blob absent (exit 1, `changed_outside README.md`, the same as with the
    blob present); a pair equal in id and in mode text, its object's file removed (the rule's answer); the root's
    tree file removed with a change outside; a held folder under an id-equal root removed; the two top trees one id
    with the root absent; the root written 040000 with its twin's id, in `admit` and in `authored` (each the rule's
    answer, exit 1 with its code, never exit 2); order-independence cases where tree refusals are
    run directly and after a commit that changes only a file outside the root, the two outputs byte-equal.
- THE ROOT ITSELF: `contributed` is one entry of mode exactly 40000; anything else is `entry_kind` at
    `contributed` (of the entry's MODE alone). Under it, an entry the base holds is byte-equal to the base's
    (mode, name, object id), else `not_added` at that path: a file added to a contribution the base holds is
    `not_added` at the file's path, NOT `file_missing`.
- INSIDE AN ADDED CONTRIBUTION: every entry name unique; no name empty, `.`, `..`, `.git` or holding a slash; a
    folder entry's mode exactly 40000 and a file entry's exactly 100644 AS WRITTEN IN THE RAW TREE; else
    `entry_kind` at that path. The order of the thirteen codes does not move. AND OF ANY ENTRY THE TOOL JUDGES UNDER
    THE ROOT, and of the `contributed` entry itself (an entry outside the root that differs is refused unread as
    `changed_outside`, its object not asked): an entry naming an object of an unknown type is `entry_kind`, a line,
    never a setup error; a mode is read by its VALUE as git reads it (leading zeros), so a submodule entry in any
    spelling is never asked of the store and takes the refusal the rule names at its place.
- RAW TOP-LEVEL COMPARISON IN `authored`: `authored` judges top-level entries raw, just as `admit` does: any top-level entry but the one named exactly
    `contributed` that differs from a parent's is outside the root, whatever its name holds. No path is made by
    joining names and tested by its beginning; the undo test compares whole-name tuples, never joined paths.
- THE TOP TREE's ORDER: `contributed` standing out of git's order in the top tree is `changed_outside` at that
    name; `entry_kind contributed` is of the `contributed` entry's MODE alone. A head whose top tree does not parse is a setup error, exit 2.
- TREE WELL-FORMEDNESS: EVERY TREE OBJECT THE TOOL OPENS AT OR UNDER THE ROOT IS HELD WHOLE OR REFUSED, by ONE function that `admit`
    and `authored` both call: (a) its entries are strictly ascending in git's own order (names compared as bytes, a
    tree's name taken with "/" after it); (b) no two entries have the same name bytes; (c) no name is empty, `.`,
    `..`, `.git` in any ASCII letter case, or holds a slash; (d) every entry's kind is one of the closed list.
    Every opened tree is held in ALL its entries, kept ones included. In `authored` a refusal is
    `authored_outside`; in `admit` its standing code (the name and order rules above are instances of this rule
    and keep their codes; `.GIT` or a tree of the head's under the root out of git's order is `entry_kind` in `admit`). (d) speaks of trees the tool OPENS; it does not reach an
    unopened equal twin. The check of duplicate names is linear in the tree's size.
V16. V11's BOUND COUNTS WHAT THE CHANGE ADDS: the entries of the head's trees under the root that are not equal
    (name, kind, object id) to the base's entry of that name at that place. The comparison is a merge of two held
    trees, so a BASE tree that fails tree well-formedness is a setup refusal, exit 2: main's own object is wrong and no contribution
    is blamed. Reading the root's own tree is linear in main's size AND BOUNDED BY NOTHING OF V28's: it is the tree's object, not
    a contributor's, and the tool's text says so. MAIN's OWN OBJECTS that `admit` reads (the base's top tree, its
    root tree, the tree of `premises` and the ledger) have no bound of this specification but the chain bound and the
    tool's own limit on git (section 6): V28's sentence is of what THE CHANGE brings.
- MODE DETERMINES ENTRY KIND: every walk reads an entry's kind from its mode and never from the type of the object it names; an entry whose
    mode and object type disagree is an entry of the wrong kind where it stands. ONE function decides "may I go
    below this entry" for all the walks.
V11. THE ADDED ROOT's WALK IS BOUNDED: the walk under an added `contributed/` counts every added entry it visits
    across the whole root (V16), a tree named twice counted twice, and stops at 4,096 in all. Past that the report
    holds ONE line under the root and no other: `REFUSED bytes_form contributed/`, saying the added root names more
    than 4,096 entries, giving the count and "added", or saying it is more than the bound where the walk stops before the count is whole (the head's root tree is
    read entry by entry against the base's, stopping at the first entry past the bound; tree well-formedness is then evaluated
    on what was read, and the bound's refusal is the one emitted where both would apply; the tool's text states that
    order). A line for a tree refused unread never gives a count it did not take. THE REASON, stated in the tool's text: a root
    that can be admitted names at most eight folders of at most five files; trees that reuse subtrees many times
    make a small upload ask for an unbounded walk and report; `bytes_form` applies as a size/walk bound. A name
    past the bound is judged while the entry streams and the printed name is bounded; a line feed in a printed name
    is escaped and the report's own member holds the place apart; the root entry's line names its object; an entry
    refused by its name is read once, bounded, and the tool's text does not claim it is never read. The tool's text
    records elapsed seconds and peak memory on a 128 MiB entry name: because such a tree exceeds
    V28's bound and is refused unread, that measurement shows the unread refusal's seconds and peak memory
    (`REFUSED bytes_form contributed/`, exit 1, naming the count and byte bounds without giving an untaken count).
V27. A TEXT CUT AT A BOUND IS NEVER COMPARED, KEYED OR COUNTED AS IF IT WERE WHOLE. Every name and every mode is
    hashed WHOLE as it streams; two entries are equal only where their kind, the whole name's digest and the whole
    mode's digest are equal; a mode longer than any git writes stops the run. Any truncated value is used solely
    for diagnostic printing, never for comparison, keying, or counting.
V27b. BACKSTOP FOR UNDESCRIBED TOP-TREE CHANGES: a commit of the identity whose top tree id differs from its parent's
    and for which the walk yields NO line is RED, naming the commit. A change the diff walker cannot describe is
    never treated as a change that did not happen.
V28. NO OBJECT IS READ WHOSE SIZE IS OVER ITS BOUND, AND THE SIZE IS ASKED OF THE STORE BEFORE A BYTE IS READ.
    (a) for a tree outside the root an object over its bound is refused unread, `changed_outside` at that tree's
        place; inside the root, the root's own refusal. The bounds: the top tree at most the base's top tree's size
        plus one entry of the root's name WITH A MODE OF SIX DIGITS (V31: so the root written as a file, a
        link, a submodule, or with mode 040000 written with a leading zero is read and refused as
        `entry_kind contributed`, on a main that holds no root as on one that does; a top tree wider than that is
        refused unread, `changed_outside /`); THE HEAD's root tree at most the BASE's root tree's size plus V11's
        figure times the longest admitted entry (what the change may add, preserving V16 and supporting 4,096 held
        contributions); any other tree
        the change adds under the root V11's figure times the longest admitted entry; IN `admit`, A HELD FOLDER's
        TREE THAT THE CHANGE ALTERS (a file added inside a held contribution, `not_added`) its base twin's size plus
        the same figure. PAST THAT SIZE it is refused unread: ONE line, `bytes_form contributed/`, and no path
        inside it is named. WITHIN IT each path the change alters or adds inside the held folder is its own
        `not_added` line, and an added file's bytes are never judged (in `authored` the measure and the
        code are those of "MAIN's OWN, AND THE TWO KINDS OF TREE" below); a blob its form's bound. (The tool's
        figure for "V11's figure times the longest admitted entry" is 421,888 bytes, 4,096 times 103.)
    (b) a tree whose id equals its twin's is never opened and asked nothing; outside the root a differing id is
        the refusal by itself: that entry's name IS the first differing path, one line from the two ids alone,
        nothing below it read, in `admit` and in `authored`.
    (c) the verdict never depends on the machine's memory: a refusal of this class is exit 1 with its code, the same
        on a small machine and a large one.
    WHICH REFUSAL COMES FIRST: a forged index handing a larger tree is refused unread (exit 1) where the same
    forgery at the same size is exit 2: two refusals, neither an admission; the tool's text says which comes first
    and why (the size is judged before the bytes).
    Test cases: one entry named a million times in the top tree; a blob in the root whose header gives a size over its
    bound; the root written as a file, link, submodule, or mode `040000` on a base with no root, each `entry_kind`; a mode of seven digits, refused unread; 150
    added trees under one top-level folder outside the root (one line, bounded memory, the same under a limit).
V29. THE WALK UNDER THE ROOT KEEPS NOTHING PAST ITS BOUND. The count of V11 is summed WHILE each tree is streamed,
    and the walk stops at the first entry past it. THE SUM, over the head's trees read under the root, of
    THE BYTES EACH HOLDS BEYOND ITS TWIN (a tree with no twin counts whole; the head's root tree counts by its size
    less the base's root tree's; main's own trees count nothing, V16), is bounded in one run
    by V11's figure times the longest admitted entry, no new number; trees that sum to more are a
    refusal before the second is read whole: one line, `bytes_form contributed/`, exit 1, the same under any memory
    limit. This sum, so counted, holds of every walk the tool makes, inside the root or outside. Test case: 120 added folders, each a
    distinct tree inside the one-tree bound, run with a small address limit and without; the two answers equal.
MAIN's OWN, AND THE TWO KINDS OF TREE IN `authored`'s RANGE. Main's own is the range's base and what stands below
    it, and nothing else; a named landing BELOW the base is main's own. A tree of a commit IN THE RANGE is one of two
    kinds. (1) OPENED, because a commit of the identity needs it (the identity's own, a parent, a named landing, a
    named landing's parent): it is the pusher's until main's run has passed it, whoever its author; its size is
    asked first and it is refused unread over its bound, by the measure the tool holds for the identity's own trees
    (V28 (a) against the base's tree at that path). Over the bound, the identity's commit that needed the tree is
    RED, `authored_outside` at that tree's place (`/` for a top tree), exit 1, the same under any memory limit.
    (2) NEVER OPENED: every other tree of the range. Of these ONE CLASS HAS ITS KIND ASKED WITH NO HASH: the tree of
    a range commit that no commit of the identity needs; the tool asks the store's header for its kind and reads
    nothing of it; its kind is the header's word, unhashed, since no byte of it is used, and its size is judged by
    no bound; a header that says it is no tree is refused as at any commit. (A tree whose id equals its twin's is
    not of this class: it is asked nothing.) So a push by another author that widens the top tree reads no tree
    and is GREEN, and an identity's commit that changes nothing on another author's wide tree is GREEN, the same with
    a limit and without. The gate's range is one push, where the built commit and the undo each stand on the base,
    so no normal range meets the bound of (1) at a parent. Test cases: the wide tree with an identity's commit of equal
    top tree (GREEN); the same with one folder added under the root (RED at `/`); each with and without a limit, the outputs
    equal; a commit of the identity whose `tree` line and whose parent's both name one blob (V26 (g): exit 2, the
    same under a memory limit); a commit of another author whose `tree` line names a blob (the same).
WHAT `admit` READS OF main: under `premises/` the tool reads the ledger's ids and nothing else. THE READ OF AN OBJECT
    NO RULE USES IS DROPPED: the tool reads an object only where a rule of this specification needs its bytes, its size or
    its kind. Fewer reads of the store are fewer ways to NO ANSWER, and a damaged file the rule never looks at is
    not the contribution's matter.
TEST CASES OF THIS SECTION (its `authored` cases stand under G-c and V33): a head tree naming a top-level folder twice with a changed
    file under the first; a top-level name holding a slash; a contribution holding one file name twice, the first a
    link out of the root; a mode 100664; an added empty tree outside the root; a file added to a contribution the
    base holds (`not_added`); a ROW.json of 196,609 bytes (`bytes_form`) and one of a statement of 65,536 quotes
    (admitted for its size); a clause of ten digits and a line number of ten digits (`keys`); the many-times-named
    trees (one line, `bytes_form`, in bounded memory); a top-level entry whose name begins with the root's name and
    a slash (`authored_outside`; `changed_outside` by `admit`); `contributed` out of order (`changed_outside`);
    id-equal twin order-independence cases (the twin asked 0 times); an
    added entry named `<held>/ROW.json` beside a held folder, in both modes; a file and a folder of one name; two
    entries out of order; `.GIT`; each of these inside a held folder and directly under the root; a base whose root
    tree is out of order (exit 2); a base holding 4,096 contributions with one added (ADMIT) and with 4,097 added
    entries (one line, the count, "added"); an identity's commit that renames a long-named file, turns a long-mode
    file into a link, or renames a long-named folder (each RED); a top-tree-differing commit caught by the backstop; two different long names (not one
    name written twice).

## 5. READING COMMITS AND TAGS

V9. `authored` AND THE SUB-COMMAND READ THE RAW COMMIT OBJECT (the store's own object read), its `author` and
    `committer` lines byte for byte, never git's formatted fields: a commit's own `encoding` header changes what a
    formatted read gives back and can empty a name. A commit with any `encoding` header is judged on its raw bytes
    like any other.
V26. THE TOOL READS A COMMIT's AND A TAG's HEADER AS GIT READS IT, OR IT STOPS; IT NEVER PASSES A LINE OVER.
    (a) AN ID IN A HEADER is hex digits OF EITHER LETTER CASE, of the store's own id length, LOWERED BEFORE ANY USE:
        a commit's `tree` and each `parent`; a tag's `object`. The object is then asked and held under the lowered id.
    (b) NO HEADER LINE IS PASSED OVER. In the header (the bytes before the first empty line) every line that begins
        `tree ` or `parent ` (a commit) or `object ` (a tag) is TAKEN by (a) in the place git takes it, or the whole
        object is a SETUP REFUSAL, exit 2, naming the object and the line's number: an id of another length or with
        a byte that is no hex digit; a second `tree` line; a `parent` line after the first line that is neither; no
        `tree` line first. A range walk that meets such a commit stops the run; it does not go round it.
    (c) THE TWO SIDES OF A RUN. A commit git walks is walked by the tool, OR THE TOOL STOPS AND NAMES IT; it never
        reads it otherwise (so `authored` is never GREEN over a range smaller than git's); and a contribution the
        rule admits is not refused for the letter case of an id in the head's or the base's header.
    (d) A COMMIT HAS GIT's WRITTEN SHAPE OR IT STOPS THE RUN. The header is, in this order and nothing between: ONE
        `tree` line; zero or more `parent` lines; ONE `author` line; ONE `committer` line; then any further header
        lines; then the empty line that ends the header. EVERY one of these lines is ended by a line feed inside the
        object. A commit object that lacks any of them, or ends before the empty line, is a setup refusal, exit 2,
        naming the object and what is missing. WHICH REPEATED LINE STOPS THE READ: a SECOND `author` line, or a
        `committer` line before the author's, breaks the order: exit 2. A FURTHER `committer` LINE AFTER THE FIRST
        is one of the further header lines: the commit is READ, and the identity's test (section 8) is made on
        EVERY author and committer line it holds.
    (e) A TAG LIKEWISE: ONE `object` line, ONE `type` line, ONE `tag` line, each ended by a line feed, in that order,
        then any further header lines and the empty line; and the `type` line names the kind of the object the tool
        finds and hashes at the `object` id (a commit; or a tag, for a tag of a tag). Else exit 2 naming the tag. A
        tag object shorter than git's reader takes is refused, the tag named.
    (f) NO CONTROL BYTE IN A HEADER: a byte below 0x20 other than the line feeds that end its lines, anywhere in a
        commit's or a tag's header (the identity lines among them: a NUL, a tab, a carriage return), is a setup
        refusal naming the object and the line. It is stricter than git BY CHOICE, and the tool's text names three
        near-misses: git keeps a tab inside an identity's name; it writes a signed tag's message, tabs and all, into
        a merge's header; an identity git writes in ISO-2022-JP carries the escape byte (the refusal's line says to
        commit again with an identity in UTF-8). ITS TERM: every commit of main was in `authored`'s
        range at its own head's round (the guard runs over base..head on every head before it can land), so such a
        commit is refused AT ITS OWN HEAD's ROUND and can never stand below a base (tested beside the test that the
        merging workflow writes its own commits programmatically); one found below a base is escalated to
        repository maintainers by its id; history is not rewritten and (f) is not loosened.
    (g) THE KIND IS PART OF THE SHAPE: every header line that names an object names one of the kind git asks there
        (a `tree` line a tree; each `parent` a commit OF GIT's WRITTEN SHAPE, the parent's own header held by the
        same one function (d) to (g); a tag's `object` the kind its `type` says), held by ONE function both words
        call. The kind check hashes before it believes (V25), with the one class of section 4 excepted.
    NOT ESTABLISHED, one sentence of the tool's text: that git takes no other spelling of a header id than hex of
    either case. The test cases below are the forms exercised; any further spelling found later is a member of this class.
    Test cases: a history b, m, c with c's parent in upper case, and in mixed case (`authored`: REFUSED authored_outside
    at m); a merge by another author whose second parent is upper case (the same); the head's `tree` id in upper case,
    the head's `parent` in upper case, and the base such a commit, each over a contribution the rule admits
    (ADMIT); a tag whose `object` id is upper case (peeled, judged as its commit); a `parent` line of 39 hex digits,
    one with a letter outside hex, a second `tree` line, a `parent` line after the author line (each exit 2, the
    object named, nothing written); each of the first three in a store of the longer id; a range with a git-written
    commit whose author name holds a tab (exit 2, the commit and the byte named); the ISO-2022-JP identity; a parent
    of kind commit that git cannot parse, in both words; the author line twice (exit 2 in `authored`); the
    identity's two lines and a further committer line of another author (read; the identity's); the same with the
    further line the identity's too (read; the identity's).
THE COMMIT OBJECT's BOUND: a commit object is read whole only where the store gives its size at or under 1,048,576
    bytes, the figure the tree's own gates take as the largest text file of a record; over it `admit` and `authored`
    end 2 with a line that says THE SIZE and the bound, never a line about the commit's shape. A commit that large
    reaches main only by a repository maintainer through main's ordinary path; that it would then end at 2 every later round whose range or whose named landing reaches it, in
    `authored` at 2 is known and said in the tool's text. No refusal code is made of it.
THE HEADER DIFFERENTIAL (`headers` sub-command): a recorded fixture of 2,204 random commit and tag objects (including
    commits with unparseable parents), each paired with git 2.43.0's own reading, is held by its sha256 in the
    repository. The `headers --fixture DIFFERENTIAL.json --sha256 HEX --out REPORT.json` sub-command and its test
    suite check every object in that fixture and assert that the tool's reading equals git's recorded reading or stops,
    with zero cases of "the tool reads what git reads otherwise" and zero cases of "the tool reads what git refuses".
    Independent differential checks may repeat the same test with a fresh seed of at least 10,000 objects (tags included).
LEFT AS THE TOOL HAS THEM: a bare run of hex letters shorter than an id is no ref name; the temporary home folder
    outside the store, said in the tool's text; a TMPDIR that names no folder is a setup line, exit 2; the over-long
    kept name in `authored` is as the tool's text says.

## 6. BOUNDS, MEMORY AND TIME

- SINGLE-READ OBJECT MEMOIZATION: an object known once by its id is never read again in a run. One blob named by many entries is read and hashed
    once; a commit named by many parent lines is held once. THE MEMO HOLDS WHAT WAS LEARNT, NEVER BYTES: ONE memo by
    id, of what was learnt of an object at its one read: its kind, its size, that its bytes hashed to its id, that
    it was held (its header and its kind check), a tree's parsed entries (counted under V29), a file's judgement
    under the form asked of it. An object's BYTES are held only from its read to the end of the one use that asked
    them; where a later use would need an object's content, the first read learns what that use asks. A memo of a
    computation over two objects may be keyed by the pair; each object it needs comes through the one memo. WHAT THE
    MEMO NEVER HOLDS is a kind taken from a mode's text (that is a fact of an entry in a pair, not of an object).
    Test cases: one blob of 256 KiB under 14,547 names, timing measured on the runner; a commit of 4,000 parent lines
    inside a stated time; four repeated-object cases across `admit` and `authored` where no id is asked for its contents twice.
WHAT THE RUN HOLDS AT ONCE: one object's bytes (each under its own bound) and what it has learnt, and no more, and
    what git holds on its behalf under the terms below. No sum is added for blobs and no refusal is made for size
    where the rule admits: a commit the rule calls GREEN is GREEN at any size of its files inside their bounds. THE
    TOOL's TEXT STATES ITS PEAK MEMORY AND TIME AS FIGURES, measured with the environment and load named, and re-measured
    whenever the implementation changes: for `admit` one figure, on the worst contribution it admits and the worst it refuses inside the
    bounds; for `authored` one figure and the bytes it keeps for each commit of the range, with the range length at
    which that reaches the limit the text names. Past that length the run ends 2, which is NO ANSWER, and the text
    says so; the text claims of `authored` "under any memory limit" nothing beyond this. Test cases, each run with no
    limit and under the limit the text names, the two outputs equal byte for byte: 680 added folders of distinct
    files at their bounds (`too_many`, exit 1); an identity's commit of one folder naming 1,100 distinct files at
    the largest form's bound (GREEN); 300 commits of another author, each with a distinct top tree of about a
    megabyte (GREEN).
THE CHAIN TERM: WHAT GIT MUST INFLATE TO HAND AN OBJECT OVER.
    (1) THE CHAIN SUM. Before the tool takes an object's bytes it has, for that object, the sizes of EVERY object
        git rebuilds it through: the asked object, its delta base, that base's base, down to an object stored whole.
        Their SUM is at most THE CHAIN BOUND or the run ends 2, NO ANSWER, with a true line naming the asked id, the
        count of objects in the chain, the sum and the bound. An object stored whole is a chain of one.
        A HEADER's QUESTION HAS NO DEPTH TERM (a stop on the count of a chain's links must not be
        reached under a header where the memo holds no sum of that chain, lest read order turn an
        answer into NO ANSWER). Where the run asks git only an object's header, the chain is walked for (f)'s
        count of copies and that walk HAS NO STOP ON ITS COUNT OF LINKS: it ends where a link is met twice, and where
        another term of this specification ends the run (a link in more than one copy, (f); an object the store does not
        give); the sum, the bound and any stop the implementation keeps on the count of links are terms of A READ OF BYTES
        and are judged there, on every path alike, whether or not the memo holds a sum. FOR A READ OF BYTES an
        implementation may end its walk at the first link past its depth, with the line it would give after the whole
        walk, so long as it does so on every path alike (a walk carried to the end of a
        chain it will refuse otherwise grows as the square of the chain).
    (2) THE CHAIN BOUND IS A FIXED NUMBER OF THIS SPECIFICATION: 67,108,864 bytes. It is fixed, not measured, and it is stated in
        the tool's text. THIS SPECIFICATION HOLDS THE IMPLEMENTATION TO THIS: the bound is at most one quarter of the limit the tool's
        text names for its own run; if that limit is ever lowered so that this fails, the bound is lowered with it
        in the same change, alongside an update to this specification. Measured observations (the largest chain sum at which
        the limited and unlimited outputs are equal in the test environment) are stated beside the
        bound for reference and turn nothing. Every file a valid contribution holds is far under it by this specification's own bounds, and main's
        own objects the tool reads are under it as main stands, so
        no valid contribution meets it; a store packed to
        strain git ends 2 with the chain line.
    (3) ONE PROCESS. The chain's sizes and the object's bytes are asked of THE SAME git process, the chain first, so
        the copy whose chain was summed is the copy that is read, also where an object stands in more than one pack,
        or packed and loose.
    (4) WHAT GIT KEEPS BETWEEN READS. For every git call the tool passes, on its own command line beside V20's and
        V24 (c)'s settings, a bound on git's delta base cache, at a value its text states, at most the chain bound.
        THE CLAIM IS TESTED DIRECTLY, not assumed from the setting (two separate chains, each under the bound, output the same with
        and without the limit, with peak memory recorded beside). Starting a fresh git process after a read whose chain summed past a
        stated figure is an acceptable way of meeting this. If an implementation cannot make the test equal by the
        setting, it takes the sum of (1) ACROSS the reads of the run instead, says which it did in the tool's text,
        and shows the row so.
    (5) NEVER an admission, NEVER a refusal code: the contribution may be valid and the store's packing is what
        stops the read; the line says so, so a contributor or workflow can act on it.
    WHAT IS CLAIMED, and no more: for every covered test case, the limited and the unlimited run output the same. This
    specification does not claim it for every store that could be made; it claims the run never ADMITS or REFUSES
    differently under the limit, and where it cannot answer it says NO ANSWER with a true line.
    Test cases: a chain of three, each object under the bound, the sum over it (exit 2 both ways); the same
    chain with the sum under the bound (ADMIT both ways); two separate chains each under the bound; an object in two
    packs and its twin, each ending the same with and without the limit, the peak showing the over-bound base was
    NOT inflated; a sum exactly at the bound and one byte over; an admitted blob of 24 bytes stored as a delta on a
    base of 300 MiB and its `authored` twin (both end 2 with the chain line, with no limit and under it); the same
    blob stored whole (ADMIT, both); a chain of three with the over-size object at its foot.
WHAT GIT ITSELF MAY HOLD, WHICHEVER COPY IT READS. IN ADDITION TO THE CHAIN TERM, which stays as the line a
    contributor can act on:
    (1) THE TOOL STARTS ITS git PROCESS UNDER AN ADDRESS LIMIT OF THE TOOL's OWN, a figure stated in its text, at
        most HALF the limit the text names for the run. It is set by the tool on the child it starts, the same
        whether or not the caller limits the tool. ON DARWIN ALONE (macOS), whose kernel refuses an address limit
        far above the tool's figure (measured on Darwin 24, arm64: RLIMIT_AS and RLIMIT_DATA refused with EINVAL
        at every figure tried from 2**27 bytes up to 2**36, 64 GiB), the child holds that refusal and git runs without
        (1), bounded by (2), the chain term and the tool's bounded reads of git's answers; on every other platform
        a refusal of (1) ends the run 2 as before. So a contributor on macOS runs the tool as it ships; the
        gate's own runs, on Linux, keep (1) whole.
    (2) THE TOOL BOUNDS git's MAPPING OF PACKS by settings on its own command line for every git call: the window
        and the total git may map, each a stated figure.
    (3) A READ git CANNOT MAKE INSIDE (1) ENDS THE RUN 2, NO ANSWER, with a true line that says git's own read
        stopped and at which object the tool had asked; NEVER an admission and never a refusal code. Because (1) is
        the tool's own and not the caller's, the run with a limit and the run without print the same.
    WHAT IS CLAIMED: for the test cases, equal outputs; and for any store, that git never holds more than (1) on the tool's
    behalf, so no copy git chooses can make the limited and the unlimited run differ in ADMIT or REFUSE.
    Test cases: a damaged newer copy and a sound older one on a base over the bound, with its `authored` twin and its tree
    twin (exit 2 both ways, the same line); a 270 MB unrelated blob in the same pack (the same both ways, whichever
    it is, printed); every row of the chain term again under (1) and (2), unchanged.
THE CHAIN WALK IS LINEAR. Under its object memo the tool keeps, by id, each object's CHAIN SUM once learnt: an integer,
    never bytes. In `admit` and `authored` each object is asked its size and base ONCE IN A git PROCESS: the kept
    sum is of the copy that process reads (term (3)), so a fresh git process starts with no kept sum; the same holds of the sub-command's
    walk form, whose "at most twice" is then of one git process.
    A KEPT SUM IS A FACT OF A COPY, NOT OF AN ID, INSIDE ONE git PROCESS TOO (a base that
    stands whole in one pack and as a delta in another must not be summed as the first and rebuilt through the second).
    THE REQUIREMENT: before the tool takes an object's
    bytes, the chain it has summed is the chain git rebuilds that object through, in that process at that moment;
    where it cannot hold a kept sum to the copy git is about to read, it does not use the kept sum and asks the
    chain again. The implementation may hold the sum to the base the store names for the copy just read or key the memo
    by an object and its base together; test cases exercise a multi-pack store in all three modes ending 2
    with a true chain line naming the object whose chain it is, equal answers between one-commit and many-commit forms,
    and order-independent answers equal to a fresh process. If an implementation cannot
    make read orders agree with a memo of sums, THE MEMO OF SUMS GOES and each object's chain is asked afresh: the
    bound comes before the walk's speed, and "linear" becomes a figure the tool states, not a claim of this specification.
    SINCE V20 (f), an object the run reads has one copy or the run has ended 2, so a kept sum is the sum of the
    only copy; the check that the base git reports for the copy just read is the base that was summed STAYS, as a
    backstop that should never fire, and where it fires the run ends 2 naming both. The tool states its
    time on a one-chain store of the largest count V11 admits, beside its other figures, with peak memory recorded.
    Test cases: one chain of 1,000, 2,000 and 4,000 small blobs: the same
    outputs as loose, elapsed seconds recorded, growing no faster than the count.
ON THE SUB-COMMAND's WALK FORM (section 10), THE MEMO OF CHAIN SUMS IS KEPT ACROSS THE COMMITS OF A WALK AND IS
    BOUNDED BY A FIGURE OF THIS SPECIFICATION: 65,536 ids, the oldest learnt dropped first. So THE MEMO has a figure that is not the count
    of commits; the walk's whole memory is MEASURED and stated, not bounded by this specification. AN OBJECT IS ASKED ITS INFO AT MOST TWICE WHILE THE MEMO HOLDS IT; the memo is
    not widened to hold a commit's own size and kind, and everything else the walk learnt of a commit is not kept
    from one commit to the next, BUT ONE THING: (f)'s count of an id's copies, which is kept WITH THE MEMO, under
    the memo's own figure and drop order: the count's entry goes whenever the id's kept sum goes (the drop, a
    fresh git process, the fallback above where the memo of sums goes), and the id is counted again BEFORE it
    is asked again. In admit and authored the count is kept with the memo, which is never longer than one git
    process (both are emptied where a fresh git process starts); on the list form it is
    taken at each answer, at least once before that answer's first question (an id given twice is counted at each
    of its two answers; an implementation may count again before reading bytes). A COUNT WHOSE ID HAS NO KEPT SUM (an id counted
    and never summed) is held on the same terms: it never outlives a git process, on the walk and list forms it
    goes when the commit or the answer that asked it is left, and the id is counted again before it is asked again. It has no separate cap of its own and is documented
    with the tool's per-run state. (The memo itself is not widened: a wider memo is one more thing kept between commits for an order-of-reads fault to
    live in). A WALK THAT LEARNS MORE IDS THAN THE FIGURE asks the dropped ones again, and its questions stay linear
    in the count of commits. The tool's text states the figure, its measured time on a one-chain line at the largest
    count it tried, and its measured memory past the figure (it creeps: the two measures taken are stated beside the
    memo's figure, so "bounded by a figure that is not the count" is shown and not only said). Test cases: a one-chain
    packed line of 2,000 commits, the walk's questions to git counted and linear in the count, the count of
    questions per id printed, none over two; a memo at its figure, an id dropped and asked again, the answer
    unchanged.

## 7. NO ANSWER

OF `admit`: NO ANSWER is every ending that is neither ADMITTED (exit 0 with its report) nor REFUSED (exit 1 with its
report). It is said in the tool's own text, and it is never a refusal and never an admission. OF `authored`: exit 0 is
GREEN, exit 1 is RED with its lines, exit 2 is its NO ANSWER, as its text says; ITS CODES ARE A CLOSED LIST OF FIVE:
`identity_form`, `authored_outside`, `undo_form`, `identity_parents`, `bytes_form`. OF THE SUB-COMMAND:
section 10 says which endings answer and which are exit 2.
THE FLOOR. Below the address space the Python interpreter needs to compile the tool (roughly 24 to 28 MB as measured,
    depending on the platform; these figures are illustrative and claim no fixed edge) no line of the tool runs: the
    exit is NOT 0, whatever it is (1, 2, or the interpreter's own abort; 134 was observed under a 16,000 KiB limit),
    nothing is written at --out and no ADMIT line is printed. No wrapper file is added to close it (a floor of this
    kind stands under any entrypoint). The merging workflow stops on it as NO ANSWER. Test cases: at two limits
    inside that window, a non-zero exit, nothing at --out, and no ADMIT line.
WHAT NO LINE OF THE TOOL CAN HOLD, said in its text as two sentences: a signal before the tool's first line ends the
    run by the signal with nothing at --out (an interrupt there leaves the interpreter's own trace; no answer is
    given); a kill that cannot be blocked may fall after the placing and leave this run's report beside an exit that
    is not 0. The merging workflow reads the exit AND whether this run's report stands (exit 1 with no report is NO
    ANSWER, never REFUSED), so neither lands anything and no contributor is told "refused"
    for a floor; it gives --out a path that does not exist before the call.
THE STORE's OWN ENDS ARE NO ANSWER TOO, in `admit` and `authored` each exit 2 with a true line (the sub-command
    ANSWERS the two marked * by section 10): an asked object absent (V20 (d)); bytes that do
    not hash (V25); a commit off git's written shape (V26) *; a tag off it; a commit object over its bound *; a chain sum over
    the chain bound; a read git cannot make inside the tool's limit; a range past the length the text names.

## 8. THE IDENTITY

THE IDENTITY GIVEN TO THE TOOL IS ONE TEXT, GIVEN BARE. `authored` and the sub-command refuse at setup, exit 2, one
    line, before the store is read, any --identity that holds `<` or `>` (such as a bot's `name <address>` form written
    whole) or a space or a tab at either end, or that is EMPTY: the tool does not trim its own argument into a match and parses
    nothing; its text offers no `name <address>`. (V18 trims ASCII whitespace—space, tab, CR, LF—from a commit's own
    author or committer name field, never from the `--identity` argument.)
- IDENTITY MATCHING (THE LOUD SIDE): the one text is held against a line's trimmed NAME (V18) and against its ADDRESS,
    each whole, EITHER being enough, and against the name's BEGINNING as said below. An author or committer line whose
    name is the identity is the identity's, with or without an address; another name that merely begins with the
    identity's letters and no space is not.
- PREFIX MATCH WITH SPACE: a line whose NAME BEGINS WITH THE IDENTITY FOLLOWED BY A SPACE
    is the identity's too. So `author <the identity> x <address>` is THE IDENTITY's, and a commit of it that changes
    a workflow is RED `authored_outside`. On a line with NO address, `author relay-bot 2 1700000000 +0000`, the tool reads the name as
    BOTH `relay-bot` and `relay-bot 2`, and either being the identity makes the line the identity's. Three ways: the name whole; the address whole; the name's beginning followed by a space. They are the strict side, and the one
    predicate serves the leave too (an undo's lines, a named landing's): no hole, since a name whole is as easy to
    write as its beginning.
    THE FOLDED FORM FOLLOWS THE SAME PREFIX RULE: a name that begins with the identity's folded form and a space is
    NOBODY's (`identity_form`), as the bare folded form is. ON A LINE WITH NO ADDRESS the tool's reading of the name
    reaches into the timestamp's first token: the line `author <the identity> 1700000000 +0000` matches
    the identity as given AND an identity given as that text with the first timestamp word after it. That lies on
    the strict side and no real identity ends in a Unix timestamp; this specification records the tool's behavior as implemented.
- THE FOLDED FORM IS ASKED FIRST: a line whose name OR address equals the identity only with ASCII
    letter case folded is NOBODY's, whatever its other field holds, so such a line is never the identity's:
    `author Relay-Bot <relay-bot>` with the identity `relay-bot` is nobody's. Its commit is RED `identity_form` (V32)
    and is never an undo; a walk does not stop at it.
V32. THE IDENTITY IN ANOTHER FORM IS NOBODY's. A commit whose author or committer name or address EQUALS THE
    IDENTITY's WITH ASCII LETTER CASE FOLDED and is not byte-equal to it is RED, its own line (`identity_form`),
    whatever it changes: no one writes that name in good faith, and GitHub folds the case of a login. It is NOT
    taken as the identity (it gains none of the identity's leave) and not as another author. This rule catches a workflow's own misconfiguration or careless copy, not a holder of the signing key.
EVERY LINE IS TESTED: the test is made on EVERY author line and EVERY committer line a commit holds (V26 (d) allows a
    further committer line), in `authored` and in the sub-command alike, being one code path.
NOT ESTABLISHED BY THIS TOOL, said in its text: who pushed a commit. A raw commit's name is its writer's own say;
    what holds the pusher is the merging workflow's own push mark on what it pushed.
Test cases: the identity with no address (its); another name that begins with the identity's letters and no space (not); a
    value with `<`; a value with `>`; a value with a space at its end (exit 2); the name with two spaces before it,
    in `authored` and in the sub-command (the identity's, the two answers equal); the case-folded form.

## 9. `authored`: the gate on every push to main

G-c. A GATE ON PUSHES TO MAIN: `authored --repo DIR --range BASE..HEAD --identity TEXT` (its companion workflow
    `contributed-authored.yml` is inactive in the public cut). Any commit that is the identity's ON ANY LINE (the door: either line is enough to be held to the
    rule, the wide side, so nobody escapes it by writing one line) and which changes, deletes or adds a path outside
    `contributed/`, or changes or deletes one inside it otherwise than as an undo (V34), is RED. Its
    refusal `authored_outside` names the commit, then the path. It is a check after the fact: it cannot stop a
    push, it makes the fault loud and names the commit. A commit of ANOTHER identity that does the
    same is not this rule's to judge. It leaves an addition's CONTENT to `admit` and holds its tree FORM. It judges
    a commit against its parent: a commit of the identity standing on an older commit than the base and only adding
    inside the root is GREEN here; building only atop main's tip (section 13) prevents such a head in the merging
    workflow, and a separate ancestry check flags non-fast-forward moves of main. (Closing a pull request with a fixed
    comment carrying no contributor text is part of the closed merging workflow's own contract.)
V33. A COMMIT OF THE IDENTITY HAS EXACTLY ONE PARENT. In the range a commit of the identity with no parent, or with
    two or more, is RED (`identity_parents`), whatever its tree holds, UNLESS its message begins with the twenty bytes `contributed: undone `: then it claims
    to be an undo, fails (a), and its one line of this term is `undo_form` at (a). The test is those bytes at the
    message's start and nothing looser. One line of this term either way; RED either way; a walk line of another
    kind at that commit still has its own (V34 silences nothing).
- MERGES BY THE IDENTITY: a merge by the merging identity is the primary case of V33, because a merge could carry
    changes authored by another contributor under the identity's name. Its refusal code is `identity_parents`. Test cases: a parentless commit of the identity holding only the
    root; a commit of the identity with two parents, each of which alone would pass; a merge by the identity whose
    first parent changes a workflow (`identity_parents`).
V34. THE UNDO. A COMMIT OF THE IDENTITY MAY REMOVE PATHS INSIDE THE ROOT ONLY AS AN UNDO.
    WHO IS JUDGED AND WHAT AN UNDO IS ARE TWO QUESTIONS WITH TWO ANSWERS, ON PURPOSE. JUDGED (G-c's door): a commit
    with the identity on either line. AN UNDO: a commit EVERY author and committer line of which is the
    identity's (a further committer line of another author, or any line in the folded form, makes it no undo; a
    further committer line that is also the identity's does not) AND for which ALL FIVE of (a) to
    (e) hold; both lines, because the leave to remove inside the root belongs to the merging workflow
    alone and that workflow writes both: the narrow side, so nobody gains the leave by writing one line. There is ONE
    predicate "is an undo" in the tool, asked at the commit's own judgement and wherever (c) and (d) ask it of
    another commit.
    (a) it has exactly one parent (V33);
    (b) its message is, byte for byte, `contributed: undone <id>` and one line feed, nothing more, <id> the full id
        of a commit in the store's own object format, in lower-case hex (40 characters, or 64 in a store of the
        longer format); a shorter or longer text is not the form and a prefix names nothing. (The ids inside a fixed
        message stay lower-case, read byte for byte: a message is a form written exactly; a revision is a caller's
        argument read as git reads an id, V24 (a).)
    (c) the commit it names is an ancestor of it on its first-parent line, is a commit EVERY author and committer line of which
        is the identity's, has one parent, and is NOT itself an undo (so a named commit with a further committer line
        of another author is NOT the identity's for this clause: an exact undo of it is `undo_form` at (c));
    (d) no commit between the named one and this one, on that line, is an undo that names the same commit (a landing
        is undone once);
    (e) its change against its parent is the removal of EXACTLY the paths the named commit added against ITS parent:
        every one of them, each removed blob the blob the named commit added there (same id, mode 100644), and
        nothing else added, changed or removed, inside the root or outside it. (e) is judged over the ONE WALK's own
        lines for that commit (trees and files), never over files alone.
    TWO DOORS INTO THE ONE TEST: a commit judged under G-c is tested as an undo where it has ONE PARENT and deletes,
    changes or re-modes a path inside the root, OR, whatever its parent count, where its message begins with the twenty bytes `contributed: undone `,
    WHATEVER it adds, removes or leaves. THE TWO IDEAS, SAID ONCE: the MESSAGE (or the removal) decides which
    commits are judged as claims; the FIVE CLAUSES and the two lines decide which of those are undos; `undo_form`
    is the red of a claim that is not one.
    THE LINE: a claim that fails is RED `undo_form`; its line names the commit, then the FIRST path inside the root
    that it deletes, changes or re-modes, or the first path inside the root the walk has a line for, or the root's
    own name where it has none (a cut path printed bounded), then what it fails: that not every line of it is
    the identity's, said after (a) and before (b) to (e) are asked; else the first of (a) to (e).
    THE UNDO TEST SILENCES NOTHING and returns nothing early: a walk line of any other kind at that commit (a tree
    off git's form, an empty tree, a re-moded folder, an entry out of order, a file added outside the root) is RED
    with ITS OWN LINE at its place, as on a commit that is no undo (in `authored` every such line's code is
    `authored_outside`, or `bytes_form` for a bound).
    WHAT IS AND IS NOT AN UNDO, the members: a commit with ONE line the identity's that removes inside the root is
    no undo however exact its removal; it never counts under (c) and never bars under (d). A commit of ANOTHER author
    is never an undo, whatever its message and whatever it removes, and never bars under (d). A commit of the
    identity that carries the undo's message and only ADDS is no undo (it fails (e)): it is RED as a claim; for (c)
    it is a landing with that message, so the exact undo of IT is an undo and GREEN; and it does not bar the exact
    undo of the commit it names. Where another author has already removed what a landing added,
    a later claim of the identity cannot meet (e) and is RED at (e), whether it removes one path more or nothing.
    WHAT THE TOOL READS FOR IT: (a) to (e) of the named commit, and of each commit between that carries the form and
    names the same commit, each under the bounds every walk has (V29); the named commit may stand before the range
    and is read from the store; where the test reaches a clause that must READ the named commit and the
    store does not hold it, or the tool cannot read it, that is exit 2, never a pass. A claim that fails BEFORE
    that read, from what was already read, is RED as its clause says. THE ORDER OF THE CHECKS, as the tool has it: THE PARENT
    COUNT FIRST (a claim with two parents is `undo_form` at (a), the named id never asked); THEN THE LINES (a
    claim not every line of which is the identity's is `undo_form` saying so, the named id never asked); THEN the
    read of the named commit (a claim every line the identity's, one parent, naming an id the store does not hold:
    exit 2). A MERGE BY THE IDENTITY with no claim message that deletes inside the root has ONE line,
    `identity_parents`: the first door is of a one-parent commit, and a commit with no parent, or with two or more, is a claim by
    its message alone. A TWO-PARENT COMMIT OF THE IDENTITY IS WALKED AGAINST NEITHER PARENT:
    it is refused by its count before any tree is read, and its line names no path. A two-parent commit of ANOTHER author is GREEN and no parent's tree is walked for it.
V35. AN UNDO IS NEVER UNDONE: by (c) a commit that names an undo is no undo, and so a claim naming one is RED.
    `authored` holds THIS sentence alone. "What an undo removed comes back only as a new contribution through
    `admit`" is held by the merging workflow's commit-building and pre-push guards (section 13) and by its
    push mark, NOT by `authored`: a commit of the identity that re-adds what an undo removed WITHOUT the
    claim is to `authored` an addition inside the root like any landing, GREEN by G-c; whether it passed the decider
    is not visible to a check after the fact, and the tool's text says so in one sentence.
Test cases for V34 and V35: an exact undo, GREEN; then RED each: an undo naming a commit that is not the identity's; naming
    a commit not on the first-parent line; removing one path more; one path fewer; removing a path whose blob is not
    the one the named commit added; with a second line in its message; with a trailer; with two parents (`undo_form`
    at (a)); naming an undo; a second undo of the same landing; an undo that also adds a file outside the root; a
    claim on a commit that names an undo and re-adds (RED at (c)); on a commit that changes nothing (RED at (e)); on
    a commit that only adds a new folder under the root and names a landing (RED at (e)); the same addition without
    the claim (GREEN); a revert by hand without the claim (GREEN) beside the claimed one (RED); a landing, then its
    exact removal by a commit whose author is the identity and whose committer is not, and the twin the other way
    round (RED at that commit); that removal, a re-adding by hand, then the identity's own exact undo on both lines
    (RED at the first removal; with the first removal's two lines both the identity's, RED at the second undo, (d));
    a landing, an exact removal of it by another author, then a claim of the identity that removes one path more
    (RED, (e)) and one whose change is empty (RED, (e)); GREEN each: the exact undo of a commit of the identity that
    carries an undo's message and only adds; an exact undo with, between it and the commit it names, a commit of
    another author that carries the same message and removes nothing; one exact undo. RED EACH WITH THE OTHER LINE's
    OWN CODE (the undo test silences nothing): four cases placing an undo's removal beside a
    walk line of another kind, each beside its control without the removal. NOT AN UNDO: an exact removal by a
    commit with the identity's two lines and a further committer line of another author.
Test cases for G-c: a commit of the identity that touches a workflow; one that edits an admitted file; one of another
    identity that does the same (not judged); a commit of the identity with an `encoding` header of each of three
    encodings that changes a workflow; a merge and a delete inside the root by such a commit.

## 10. THE SUB-COMMAND `whose`

So that "is the merging identity's" is decided in ONE place, the tool provides a read-only sub-command (`whose`)
for the inactive contribution workflows. This section states the tool's contract for `whose`.
WHAT IT READS AND PRINTS. Given a store, ONE commit id and the identity's one text, it reads that commit RAW (V9; V26
    (a), (b), (d) and (f), which are of the commit's own bytes, and NOT (g), which is of the objects the header
    names and needs reads this sub-command does not make) and prints, for EVERY author line and EVERY committer line
    the commit holds, in the commit's order, the line's kind and one of three words: the identity's; nobody's (V32);
    another's; AND THE COUNT OF THE COMMIT's `parent` LINES, which is how a caller learns that a commit is a merge
    without parsing a header. It is the SAME code path `authored` uses for those lines, tested by a test case that runs
    both on one set of commits and compares their answers for equality. It peels nothing (given the id of a tag, a tree or a
    blob it is exit 2, one line, "not a commit"), reads nothing the header names, and writes nothing but its print.
    An object within the bound is read and hashed (V25) before its kind is said.
EVERY CALL THAT GIVES NO ANSWER STOPS THE CALLING WORKFLOW WITH NO ACT; where a caller asks the
    sub-command of one commit twice, the two calls do not disagree.
THE COMMAND LINES of the three forms (`whose --commit`, `whose --walk`, `whose --list`) are stated in the tool's text.
REFUSED BY RULE IS AN ANSWER. A commit whose bytes it read and hashed and which V26 (a), (b), (d) or (f) stops, or
    whose size the store gives over the commit object's bound, IS ANSWERED, exit 0, by one closed word in place of
    the lines: refused by rule, with the rule's mark AND NO PARENT COUNT (its header is not trusted for one; a walk stops at such a
    commit, so none is needed). WHERE THE RULE IS THE SIZE BOUND, THE ANSWER RESTS ON THE STORE's HEADER, UNHASHED,
    and says so: the object is not read (V28), so its kind and its size are the header's words, as for section 4's
    one class. An id whose header says it is no commit is exit 2: "not a commit", hashed first, where it is read;
    the size line, by the header alone, where it is over the bound.
    `authored` ends 2 on the same commit; the two do not disagree: `authored` must judge it and cannot, the
    sub-command says only that it could not be read by rule. A commit whose header names an absent or misshapen
    parent is exit 2 in `authored` and is ANSWERED by its lines here: `authored` is asked more.
EXIT 2, NO ANSWER: an object the store does not give; bytes that do not hash; a delta chain whose sum is over the
    chain bound; a read git cannot make inside the address limit the tool sets on it; an id that is not a commit.
ITS WALK FORM AND ITS LIST FORM: one process may answer for many commits, on five terms.
    (1) THE SAME PREDICATE AND THE SAME CODE PATH for each commit, each read raw and hashed, tested by running
        the one-commit form and the many-commit forms over one set and asserting equal answers.
    (2) THE WALK FORM STOPS AFTER THE FIRST COMMIT THAT CARRIES THE IDENTITY ON ANY LINE OR IS REFUSED BY RULE, and
        asks WHOSE of no commit below it and reads no header of one. A commit AT OR ABOVE the stop is read as every
        object is read, under the chain term: where git has packed it as a delta, the sizes of its chain's members
        are asked first, and a member of that chain may be an object that stands below the stop in history. That
        question is part of reading the commit above the stop, not a read of the one below; the one-commit form
        asks the same. Where a member of the chain of a commit at or above the stop is absent or does not hash,
        THAT commit cannot be read and the run is NO ANSWER naming it. No size and no byte is asked of an object
        that is on no such chain.
    (3) NO NUMBER: the ids are streamed, and THE MEMO is bounded by this specification's figure (section 6: 65,536 ids,
        at most two questions an object while the memo holds it) and not by the count of commits; the walk's whole
        memory is measured and stated.
    (4) THE NEXT COMMIT's ID IS FOUND BY THE TOOL: the first `parent` line of the raw commit it has just hashed (V24
        (b)); no workflow parses a header, and no call of git that walks history or answers from an index of it supplies
        the walk's line.
    (5) THE LIST FORM: given ids on its input, it answers each raw, in order, with no stop at the identity; it is what
        the merging workflow's merge check asks, and the same code path. An id given twice is answered twice (by a further read; single-read
        memoization is of `admit` and `authored`, and the figure of two questions is the walk form's). Where one id is
        NO ANSWER the form ends 2 there, and the caller takes the whole call as NO ANSWER whatever was printed.
    THE WALK FORM AT THE LINE's END: a commit with no parent that is no stop is answered and the form ends 0; the
    line has no commit that carries the identity.
Test cases: the identity by its name alone; by its address alone; the name with two spaces before the address; the
    case-folded form (nobody's); a tab at the name's end (answered: refused by rule); the author line twice (the
    same); a commit object over its bound (the same); a chain whose sum is over the chain bound (exit 2); the parent
    count of a commit with none, one and two parents; a further committer line of another author; a further committer
    line the identity's; another author; a commit of the identity naming an absent parent (`authored` exit 2; the
    sub-command prints its lines; the tool's sentence quoted beside it); the id of a tag (exit 2); the walk form
    over a commit with the identity as author alone above a landing (it stops THERE); over a PACKED line: the stop
    commit's delta base lies below the stop (answered, the base's size asked once and none of its bytes as a
    commit); that base's object damaged (NO ANSWER naming the commit above); an object below the stop on no chain
    of a commit above it, damaged (answered as with it whole); the list form equal to the one-commit form over one
    set.

## 11. THE OUTPUT

THE TOOL NEVER REPLACES ANYTHING AT --out. Anything standing there is one setup line, exit 2, nothing touched (no
    earlier report is recognised or removed; the caller hands --out a path in a folder it made in that run). `--out`
    that is the same file as an input, by its name or by a hard link, is a setup refusal with nothing touched.
    --out's name and its folder are judged, writable, before the store is read. A RUN REFUSED BEFORE THE STORE IS
    READ TOUCHES NOTHING. AFTER THAT, THE FILE AT `--out` IS THIS RUN's OR THERE IS NONE: the ends at exit 2 after
    the store is first read write none. THE TOOL's TEXT NAMES WHICH EXITS LIE ON WHICH SIDE.
OF `admit`, NO EXIT 0 WITHOUT A REPORT: every exit 0 has written its report whole first. A usage word, a help word (`admit -h`
    ends 2) and an interruption are 2.
AFTER THE REPORT IS PLACED. From the making of the part file to the process's end, SIGINT, SIGTERM, SIGHUP and SIGQUIT
    are blocked. Once the report is placed THE EXIT IS THE VERDICT's OWN (0 where it admits, 1 where it refuses) and
    nothing after changes it. A fault after the placing is one line on the second stream naming what was left
    behind; the exit is unchanged, and no line says nothing at --out is this run's. The run's own time bound stays
    live until the report is placed and is void after. A stop before the placing removes only what the run made and
    places nothing: exit 2, and then its line is true. No line of the interpreter's own follows the answer.
NO ERROR OF THE INTERPRETER's OWN REACHES THE CALLER: every operating-system error is a setup line, exit 2, never a
    traceback; the imports stand inside the guard, so a failure there is one setup line and exit 2.
THE THREE DESCRIPTORS the tool is started with (0, 1, 2) are set to blocking at its start and no other is changed. A
    caller reading stdout/stderr slowly is waited on; a caller that stops reading ends the run by the run's own time bound, exit 2,
    never a hang.
THE EXIT, WITH THIS RUN's REPORT, IS THE ANSWER: the merging workflow never reads the stdout ADMIT line.
Test cases: a file planted at --out (exit 2, the file as before, byte for byte); `--out` naming an input, by its name and by
    a hard link (exit 2; the input's bytes and link count as before); an unwritable folder at --out; TMPDIR naming no folder; an absent object
    and an object that does not hash to its id (exit 2; no file at --out); a slow pipe consumer gets every line; a stopped
    pipe consumer, exit 2; 400 admitted runs each interrupted once: every run is 0 with the report or 2 with none, or one of
    the two deaths section 7 names; the count of each printed.

## 12. THE LEDGER

Under `premises/` the tool reads the ledger's ids and nothing else (`id_in_ledger`). THE BASE's LEDGER IS READ ONLY
WHERE THE RULE NEEDS IT: it is asked of the store only where the root's pair of ids differ, that is, where something
under the root is added or changed and the rule must hold it to the ledger. Where the root's pair is equal, or the
head's top tree is refused unread and so has no pair, the ledger is not asked, and a head that changes only outside
the root is refused `changed_outside` from the top entries alone, the same with the ledger's file present or absent.
It is read with the same no-repeats rule as a contributed file: a key twice in it is a setup refusal, exit 2. Test case: a head that changes only outside the root, with the base's
ledger removed: exit 1, `changed_outside`.

## 13. THE GUARDS BEHIND THE DECIDER

CONTEXT: on a public GitHub repository, branch protection offers no bypass limited to a single path. Any identity
that merges contributions therefore holds a bypass over `main` as a whole, and the limit to `contributed/` is
enforced by this decider. One fault in one program must not write to the kernel or a gate.

CURRENT STATUS: the three entry workflows (`contributed-merge.yml`, `contributed-landed.yml`, and
`contributed-authored.yml`) are inactive in the public cut.

The closed entry design layers four guards around this decider:
- BUILT COMMIT, NEVER MERGED: the merging workflow constructs its commit from `main`'s tree at the base plus the
  admitted blobs at their admitted paths, and nothing else from the pull request head—it never merges, cherry-picks,
  or checks out the contributor's head. A path outside `contributed/` cannot enter a tree constructed that way.
- PRE-PUSH RE-CHECK: before pushing, the merging workflow runs `admit` a second time on `(main's tip, built commit)`
  and requires exit 0 with the report naming the same ids (reading the exit code and JSON report, never stdout text);
  any other result stops the workflow with nothing pushed.
- G-c. POST-PUSH GATE ON MAIN: section 9 (`authored`).
- REPOSITORY ADMINISTRATOR SETTINGS: the merging identity's permissions held to the minimum required for this
  repository alone; its signing key readable only by the workflows of `main` that act as the identity and by no pull
  request run; fork pull-request workflow controls; and explicit recognition that the identity holds a bypass over
  `main` bounded by these guards and by this decider.

