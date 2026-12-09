# Input roads

A pack says what facts its rules read (`inputs` in `OPPACK.json`) and which collector makes them (`built_makers` in `KINDS.json`). It does not say which files of a repository the collector reads, or in what form. An input road says that, as data, so a program that binds repositories to packs can find a stack's files without carrying its own table of file names, patterns and byte forms.

A stack has at most one road, at `kernel/roads/<stack>.json` (schema `openpremise.input-road/v1`). It sits beside the kernel and not inside `packs/<stack>/`, because a pack stack folder holds only `.oppack` folders and `tools/oppack.py check` refuses any other entry there. A road is added in a change of its own, after the stack's first pack has landed: the contribution gate (`tools/oppack.py check --base ... --pack <stack>/<name>`) accepts edits inside the pack's folder only. Until then `tools/input_road.py check` lists the stack as having no road; that is not a fault, and the release kit is built without it.

## What a road holds

- `stack`, `profile`: the pack stack and the profile its packs serve.
- `fact_kinds`: the fact kinds the stack's collector makes; equal to the union of the `inputs` of the stack's packs.
- `collector`: `name` and `sha256` (equal to the collector every pack of the stack pins for each of its inputs), and how the facts are made:
  - `facts`: `kernel_subcommand` when the kernel makes the facts, or `facts_file` when the named collector writes a facts file that the kernel's check reads.
  - `program`: for `facts_file`, the path in this tree of the collector program, whose bytes have the pinned sha256, or null when the program is not in the tree. Null for `kernel_subcommand`. For `collector_not_written`, the sha256 the packs pin is the digest of the document that binds the stack's fact kinds, not of a program; the road can name a program only after the packs pin that program's bytes.
  - `argv`: the argument template. For the kernel it is exactly `pqc-check --kind {kind} --pinned {pinned} --out {out}`. For a collector program it places `{program}` and `{out}` (and may place `{kind}`); null when no program is named.
  - `stdin`: `raw` (one file's bytes) or `framed-roles` (for each role in sorted order, the role name and then the file's bytes, each preceded by its length as a 4-byte big-endian number).
  - `snapshot`: the syntax tool a kind needs, by path and sha256, with its argument template (for the kernel, exactly `--python {python} --snapshot {snapshot}`), or null.
- `units`: per kind, the `select` list (a file is taken when any selector matches; a kind with an empty list is never selected by `resolve`, and a caller must name the kind for a file itself), its `role` name in a frame, its size cap `max_bytes`, its `companions` (sibling files added under their own role) and whether it needs the syntax tool.
- `groups`: kinds whose unit is several files of one folder: the `roles` (file names), the `triggers` (a file of one of these names forms the unit) and the size cap.
- `limits.max_roles`: the most roles one unit may carry.
- `not_derivable`: null, or one word from a closed list saying why the tree's own data cannot state the road: `observed_service_not_repository_files`, `file_roles_not_stated_in_tree`, or `collector_not_written`. Such a road states no unit, no group and no role limit. Its `collector` is null, or names the collector the packs pin (`name`, `sha256`, `facts: facts_file`, every other member null).

Obligations are not listed; they are read from the packs. A second pack that reads the same fact kinds needs no change to the stack's road. A pack that reads a further fact kind adds it to `fact_kinds`.

A selector's conditions all have to hold: `names` (exact file names), `exclude_names`, `name_prefixes` and `suffixes` are compared with the file name in lower case; `all_of` lists patterns that must all be found in the text, and `none_of` lists groups of patterns of which no group may be found whole. Group triggers and role names keep their case.

Patterns are Python regular expressions read without regard to case, at most 512 characters each, and the work of matching them is bounded by their form. A pattern uses only literals, character classes, groups, alternation and repeats; no repeat holds another repeat, and a bounded repeat repeats at most 64 times. A repeat without an upper bound repeats one character class, and either it is atomic (`(?>\s+)`) and directly follows literal characters it cannot match, or it cannot match a line feed (`.*`, a line-scanning repeat). A pattern holds at most one line-scanning repeat, and no atomic repeat that can match a line feed comes after it.

Every other choice the matcher can make is counted, and the count may not pass 64. Parts in sequence multiply their counts; an alternation adds the counts of its alternatives; a bounded repeat from m to n times adds its part's count raised to each power from m to n, so `?` on one character counts 2 and `{m,n}` on one character counts n-m+1; an atomic group that is not one repeated class counts as its contents. So `(?:a|aa){1,5}c` (count 62) holds, and `(?:a|aa){1,6}c` (count 126) and seven `a?` in a row (count 128) are refused. From one place in the text the matcher follows at most 64 ways, and each way scans at most one line with the line-scanning repeat.

A pattern with a line-scanning repeat runs over a file only when the file's lines longer than 2,048 characters are short enough in total: the squares of their lengths may add up to at most 2^28, which is one line of 16,384 characters. Past that, the file is listed under `undecided` with reason `line_over_bound` for each kind such a pattern decides (today `python`, `pyjwt` and `pycrypto`), and the other kinds are still decided. So the work of one pattern on one file is at most a factor fixed by the pattern times the file's length times 2,048, plus the same factor times 2^28. A consumer that treats each undecided file as a refusal refuses such a file; Assure's own selection reads it however long its lines are.

## One worked example

`kernel/roads/pqc-mysql.json` declares one group:

```json
{"kind": "mysql", "roles": ["my.cnf", "openssl.cnf", "client.dsn"], "triggers": ["my.cnf"], "max_bytes": 1048576}
```

In a repository holding `db/my.cnf` and `db/client.dsn`, the road forms one unit of kind `mysql` whose roles are `my.cnf` and `client.dsn`. The kernel reads it with `assure-kernel pqc-check --kind mysql --pinned <laid pqc/mysql> --out <dir>/claims.json`, the two files framed on standard input, and writes `facts.json` with one fact of kind `pqm.bundle`, the fact kind the stack's packs read.

## What a consumer does

No released consumer reads the roads yet. A program that binds repositories to packs changes once to read them; after that, a new stack or a new pack reading the same fact kinds needs no change of its own.

1. Verify the roads and `tools/input_road.py` like any other member of the release kit (`tools/oppack.py kit-build` lists the roads that exist, and every program a road names, in `RELEASE-KIT.json`). `kit-build` needs `tools/input_road.py` in the tree it builds from, so it refuses a tree from before the roads were added.
2. Run `python3 -I -B tools/input_road.py resolve --repo <kit> --tree <repository>` and take its units: stack, kind, files with roles, and the sha256 of the exact bytes to hand the collector. The tool marks a unit and does not refuse it: refuse a unit marked `over_cap` (do not cut it down) and a unit marked `incomplete` (a file it would carry was left unread; the mark names the file and why). Read `skipped` (files left unread: links, files over the size bound, files that are not UTF-8, `.git` folders, and entries that are neither files nor folders) and `undecided` (files whose selection could not be decided, with the reason); treat each as a refusal or decide it yourself.
3. Run the collector the road names on each unit and hand the facts to the kernel's check for the stack's packs. For a kernel road that needs the laid profile of the stack (the `{pinned}` folder). For a `facts_file` road it needs the collector program, which the kit carries when the road names it in the tree.
4. Run `catalog` and `check` on a source checkout. A release kit carries the roads and this tool but not the packs or the kernel source, and both verbs stop there. `tools/input_road.py catalog --repo <checkout>` says per stack and per pack whether a consumer can bind it, with one reason word: `kernel_collects`, `collector_in_tree`, `collector_not_in_tree`, `no_selector`, `no_road`, a `not_derivable` word, or the word of a check fault.

`tools/input_road.py check --repo <checkout>` ties each road to the tree: the packs' collector pins and inputs; for a collector that has the kernel's identity, the kind table, fact kinds, byte forms, syntax-tool use, role names, size caps, role limit, argument templates and collector identity read from `kernel/src/pqc_collect.rs`; for a collector program, its bytes.

## What it does not cover

- Whether a file is the one the deployed system uses. A road selects files by name and text; it can pick a file nothing loads, and miss one built at run time. `tools/tests/test_input_road.py` lists the regression fixtures whose file the selectors do not pick for the case's kind.
- Kinds with no selector (`go-tls`, `go-keygen`, `java`, `java-yml`, `k8s`, `aws-edge-cfn-json`, `aws-edge-cfn-yaml`): `resolve` never forms them, and a consumer needs its own rule for which file is one.
- Inputs that are not repository files, and collectors not yet written. The roads of `http-observed` (responses observed from a running service) and `pg-declared` (the tree names no rule for which file fills which of the kernel's flags) are `not_derivable`.
- Which files a consumer may read at all: secret files, size of the whole repository and private folders are the consumer's own policy.
- `tools/pqc_check.py` keeps its own tables; `tools/tests/test_input_road.py` holds them equal to the roads.

### Python harvest roads

The `lh-path-jail` and `lh-sqlite-wal` roads select UTF-8 `.py` files
mentioning `posixpath` and `sqlite3`, respectively. Each file is a raw source
unit. The collector uses its byte digest as the site identity. It parses the
whole unit as Python syntax without importing or running it. Unsupported
syntax, unresolved values, and out-of-scope source shapes yield an
`unknown` fact, which the decision pack reads as `not_established` unless
another unit disproves the obligation.

The path unit has a direct `posixpath` import, two consecutive assignments
normalizing literal root and candidate strings, an assignment to the root
prefix, then an assignment comparing the candidate to the root or testing for
the prefix and rejecting a first remaining component of `..`. Each input
string is bounded to 48 printable ASCII characters. The decision uses POSIX
lexical normalization and assumes the standard-library import binds
`posixpath`. Filesystem state, resolved paths, and file opens are outside the
claim.

The SQLite unit has direct `sqlite3` and `tempfile` imports, a
`TemporaryDirectory` block containing two connections to its fresh
`model.db` with `autocommit=True`, a checked `journal_mode=WAL` setup, and
one initially empty `kv(k, v)` table with integer keys and values. The
collector reads 1–24 literal SQL statements between setup and connection
cleanup. It supports deferred reader transactions, immediate writer
transactions, commits and writer rollbacks, point selects consumed with
`fetchall()`, writer inserts or replacements, and writer deletes. A schedule
must contain at least one reader read, use keys 1–3 and values 0–999, and close
transactions before closing the connections. The decision assumes standard
library imports and successful operations on the modeled SQLite build. It
compares the reader's values against the latest committed values in that
schedule. Durability, checkpoint behavior, concurrent processes, and
dynamically constructed SQL are outside the claim.

Both forms allow consistent names for imported modules and local bindings.
The SQLite schedule also allows ASCII case and whitespace variation in the
supported SQL. The tests in `tools/tests/test_harvest_collectors.py` show
complete source units for the two readers.

A release kit contains the harvest roads and their collector. Lay each
external harvest profile with `tools/stage_oppacks.py --repo <disposable-checkout>`
followed by `tools/profile_folder.py lay --repo <disposable-checkout> --profile
<lh/profile> --served yes --out <pinned-directory>`. Combine the harvested
JSON facts into one list, retaining one copy of identical rows with the same
ID. Hand the list to `assure-kernel check --profile <lh/profile> --pinned <pinned-directory>
--facts-file <facts.json> --out <claims.json>`.
