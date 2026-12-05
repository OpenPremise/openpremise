# Run your own checker

Run the shell blocks in order in one shell from the checkout root. Each run creates a fresh directory for its profile pins and verdicts. The samples use local files and need no account.

The sample-shipped PostgreSQL profile (`pg-declared`) defines `40` obligations. On its two collector-written samples, `3` obligations decide when `--premise-floor` is omitted or set to `general`, and `0` decide under `strict`. Every other built-in profile follows the same workflow.

## 1. Build

You need Rust `1.99.1` and Python `3.14`. `rustup` reads [rust-toolchain.toml](/rust-toolchain.toml) automatically.

```sh
cargo build --locked --offline --release -p assure-kernel
```

The kernel has zero external crate dependencies and builds completely offline at `target/release/assure-kernel`.

## 2. Lay the pinned profile folder

```sh
work="$(mktemp -d)"
python3.14 -I -B tools/profile_folder.py lay --repo "$PWD" --profile pg-declared --served yes --out "$work/pinned-pg"
```

`pinned-pg/` now contains every OpenPremise artifact the evaluation reads: fact types (`kinds`), rules, vocabulary (`words`), claims table, roster, footing prints for every premise the table references, and `MANIFEST.json` pinning the SHA-256 of each file. Lay this folder once per repository commit and keep the final printed manifest SHA-256 alongside your verdicts so you can always trace which exact rules produced an answer.

## 3. Run on a bundle

A `pg-declared` input consists of a catalog snapshot, a side file, and a declaration. Two collector-written sample bundles with declarations live in [kernel/samples/pg-declared/collected/](/kernel/samples/pg-declared/collected/).

```sh
mkdir "$work/out-pg"
target/release/assure-kernel check --profile pg-declared \
    --snapshot kernel/samples/pg-declared/collected/administrators-only/bundle/raw/catalog_snapshot.json \
    --declaration kernel/samples/pg-declared/collected/administrators-only/declaration.json \
    --side-file kernel/samples/pg-declared/collected/administrators-only/bundle/COLLECTION-SIDECAR.json \
    --pinned "$work/pinned-pg" --out "$work/out-pg/claims.json"
```

Exit codes:

- **Exit 0:** Verdict written (four files in `out-pg/`).
- **Exit 3:** Declaration refused (one refusal document at `--out`, nothing else, and `check: ended: declaration_refused` on stderr).
- **Exit 2:** Input or setup stop (one error line on stderr; nothing written).
- **Exit 70 or 101:** Internal kernel fault (no verdict).

## 3b. Python profiles (Flask and Django)

The tracked [Django application snapshot and declaration](/kernel/cases/check-python-django/rank-moved-under-key/) contain the `webapp` fixture with Django 5.2.7. Its AST was recorded by CPython **3.14.8**. This example applies the current profile to that snapshot. It needs Python 3.14 for the tools and uses the production profile pins throughout.

```sh
sample=kernel/cases/check-python-django/rank-moved-under-key
python3.14 -IB tools/profile_folder.py lay --repo "$PWD" --profile python/django --served yes --out "$work/pinned-py"
mkdir "$work/out-py"
target/release/assure-kernel check --profile python/django --pinned "$work/pinned-py" \
    --snapshot "$sample/snapshot.json" --declaration "$sample/declaration.json" \
    --premise-floor general --out "$work/out-py/claims.json"
python3.14 -IB tools/read_verdict.py --out "$work/out-py" --claim IDENT-1
```

Expect eleven `not_established` results. The sample provides no interpreter discovery record. For a fresh Flask or Django capture, run `tools/py_ast_snapshot.py` with CPython **3.14.8 exactly**, then use `tools/looked_record.py` on the same unchanged application and pass its output to `check --looked`.

`tools/looked_record.py` writes `assure-core.looked/v1` over the repository root (`.`), each `app_roots` entry in `declaration.json`, and `**` (every depth for `Dockerfile`, `Dockerfile.*`, and `Containerfile`). For `.` and each app root it inspects immediate entries; for container files it walks the checkout while skipping top-level `.git`. An `absent` mark records a completed search that found no matching file. A missing or non-directory root, an incomplete walk, or any mismatch with a listed snapshot path yields `not_looked_for` for that kind. With `--snapshot`, `sent` requires a readable regular file paired with a string `content_b64` entry at the same path (validating path membership and field presence; use a clean, unmodified checkout across both commands). When the checker accepts `looked.json` as complete for interpreter discovery and the claim otherwise meets its premises and release rules, `--premise-floor general` allows `holds_on_assumed_interpreter` or `disproven_on_assumed_interpreter` when no interpreter version is explicitly declared. Under `--premise-floor strict`, a missing interpreter declaration leaves the claim `not_established`. On Enterprise: include interpreter release evidence in the snapshot and run with `--premise-floor strict`.

## 4. Read the verdict

```sh
python3.14 -I -B tools/read_verdict.py --out "$work/out-pg"
```

`tools/read_verdict.py` prints summary counts (keeping assumed-interpreter and assumed-code counts separate from plain `holds` and `disproven`, along with the active premise floor), then prints each decided claim:

- outcome word (plus its plain display sentence when code assumptions apply);
- any repository assumptions (`assumed:` for an unstated interpreter release and/or `Code assumptions:` with `subject` items before `surroundings`, showing `Assumption name`, `What the assumption concerns`, `What this answer assumes`, `Evidence level`, `Why this assumption is listed`, `Locations`, and the full `On Enterprise: ...` action);
- for a `disproven` claim, the deciding facts;
- stated bundle facts, every required premise with its footing and limits, and the full derivation chain down to raw snapshot facts.

Example output on the first collected sample (`SU-1` excerpt):

```
profile pg-declared: 40 claims; holds 3, disproven 0, not established 37
release in use: 160015, 2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a

SU-1: holds
  basis: judgement
  not proved: ...
    work: ...
  not proved: ...
    work: ...
  not proved: ...
    work: ...
  stated: {"subject": "collector", "text": "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a"}
  premise 8cae8c96b0b0a5242cb8fadafbc576700a265650222b906d0eecfe9f9cda3fd5
    footing: run at 140024, 150019, 160015, 170012, 180007; meets the floor: True (meets)
    ...
  premise 13d7f7c89e36d8fff85fad38eb7a610494041e1da8710d827248f2b85056869b
    footing: run at 140024, 150019, 160015, 170012, 180007; meets the floor: True (meets)
    ...
  premise 9a16bb6414fb2df9787535243dd03b18f038d0cbf3c381782ab8ed47b0717674
    footing: read at 140024, 150019, 160015, 170012, 180007; meets the floor: True (meets)
    ...
  rests on:
    - pda.obligation  [obligation="SU-1", word="holds"]
      - pda.fold_part  [for="SU-1", part="su1", word="holds"]
        - pda.su1  [area="m7", name="app", obligation="SU-1", word="holds"]
          - pd.role  [... name="app", ... superuser=false]
```

The second value on `release in use` is the collector's SHA-256 reported by the bundle: `claims.json` records every binding text (`server` release and `collector` digest) used to validate premises.

On the second collected sample (`collected/extra-superuser`), `SU-1` returns `disproven` and names the deciding fact directly beneath `basis`:

```
SU-1: disproven
  basis: judgement
  decided by: pd.role  [... name="app", ... superuser=true]
```

That fact points directly to the undeclared superuser role row (`app`) to fix or declare.

When a claim has supporting evidence and depends only on a code assumption, `--premise-floor general` emits `holds_on_assumed_code` or `disproven_on_assumed_code` (if an interpreter assumption also applies, the interpreter-qualified word stands and both conditions appear). Quoted from `assure-kernel claims` (`kernel_claims/assumed-code-holds-general`) and `tools/read_verdict.py`:

```
profile kc-rows: 1 claims; holds 0, disproven 0, holds on assumed interpreter 0, disproven on assumed interpreter 0, holds on assumed code 1, disproven on assumed code 0, not established 0; claims with code assumptions, including claims also listed under another result: 1; premise floor: general
release in use: 14.24

OB-1: holds_on_assumed_code -- Holds if the code assumption below is true.
  Code assumptions:
    - Assumption name: guard_indirect_store
      What the assumption concerns: Other code that could change the answer (surroundings)
      What this answer assumes: No assignment or setattr call at the listed lines through an alias, parameter, subscript, loop variable, call result, or sys.modules replaces the guard this answer rests on.
      Evidence level: assumed
      Why this assumption is listed: The analysis traced this location to a fact or intermediate answer used by the claim. (decider)
      Locations: File app/views.py, Line 12
      On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets.
  basis: judgement
  not proved: No theorem states this line's reading.
    work: A statement of the line's reading and its proof.
  stated: {"subject": "host", "text": "db.example"}
  premise 55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23
    footing: run at 14.24; meets the floor: True (meets)
    does not establish: what the record leaves open
  rests on:
    - kc.answer  [obligation="OB-1", word="holds"]
```

On Enterprise (`--premise-floor strict`), the same input (`kernel_claims/assumed-code-holds-strict`) returns `not_established` with `reason: assumed_code_not_read`, printing `Code assumptions (not admitted):` with `Condition to establish` (omitting `Evidence level`) and placing the `On Enterprise: ...` actions in `work`:

```
profile kc-rows: 1 claims; holds 0, disproven 0, holds on assumed interpreter 0, disproven on assumed interpreter 0, holds on assumed code 0, disproven on assumed code 0, not established 1; claims with code assumptions, including claims also listed under another result: 1; premise floor: strict
release in use: 14.24

OB-1: not_established -- Not established. This claim depends on the code assumption below, which this floor does not admit.
  Code assumptions (not admitted):
    - Assumption name: guard_indirect_store
      What the assumption concerns: Other code that could change the answer (surroundings)
      Condition to establish: No assignment or setattr call at the listed lines through an alias, parameter, subscript, loop variable, call result, or sys.modules replaces the guard this answer rests on.
      Why this assumption is listed: The analysis traced this location to a fact or intermediate answer used by the claim. (decider)
      Locations: File app/views.py, Line 12
      On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets.
  reason: assumed_code_not_read
  work: On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets.
  premise 55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23
    footing: run at 14.24; meets the floor: True (meets)
    does not establish: what the record leaves open
```

When a claim depends on both interpreter and code assumptions, `general` emits the interpreter-qualified outcome and shows both conditions; `strict` emits `interpreter_not_stated` (state the interpreter release and follow each code item's `On Enterprise: ...` action). The `assumed_code` count includes that claim at either floor, while outcome totals use its single outcome word. Omitting `--premise-floor` matches `--premise-floor general` (`premise_floor: "general"`).

`tools/read_verdict.py` makes no decisions of its own — every word, reason, work string, and value comes verbatim from the JSON output. Unruled obligations are grouped on one summary line; pass `--claim ID` to inspect any single claim in full. Key fields across the four output documents:

| Document | Field | Meaning |
|---|---|---|
| `claims.json` | `counts` | Counts per outcome word: `claims`, `holds`, `disproven`, `not_established`; on `assure-core.claims/v3` documents, `holds_on_assumed_interpreter` and `disproven_on_assumed_interpreter` separately; and where the table declares `assumed_shapes`, `assumed_code` (claims carrying any code-assumption item regardless of word) plus `holds_on_assumed_code` and `disproven_on_assumed_code` separately. |
| | `premise_floor` | Active evidence floor: `general` (also when `--premise-floor` is omitted) or `strict` (always present on `assure-core.claims/v3`). |
| | `claims[]` | One entry per obligation in profile order: `obligation_id`, `word` (`holds`, `disproven`, `not_established`, or one of the four assumption-qualified words), `premise_ids`; on decided claims, `basis`, `unproved`, and `held_at` (for each premise: release, `by` `run`/`carried`, `from`, `subjects`, and for genesis footings `grade` and `label`); on undecided claims, `reason` (including `interpreter_not_stated` and `assumed_code_not_read` under `strict`) and `work`. |
| | `claims[].assumed` | Interpreter release inferred or searched from repository files: `subject`, `text` (release or `null`), `grade` (`assumed`), `basis`, `files` (`path`, `set`), and optional `not_looked_at` (`kind`, `place`). Rendered as `assumed:` on decided claims and `not assumed:` (without `grade`) on undecided claims. |
| | `claims[].assumed_code` | Non-empty list of bearing code-assumption class items (`subject` before `surroundings`), each with `class`, `kind` (`subject` or `surroundings`), `sentence` (`What this answer assumes` on decided claims / `Condition to establish` on unadmitted claims), `places` (`path`, `line`), `closer` (`On Enterprise: ...` action), `grade` (`assumed`), and `bearing` (`decider`, `no_deciders_written`, `walk_bound`, or `no_fact_reached`; the last three are precautionary). Not a library premise. |
| | `claims[].answer_ref` | ID of the `answer.json` entry that produced the verdict word. |
| | `claims[].counterexample` | On a `disproven` claim (plain or assumed), the deciding facts: `facts` (at most `16`, each with `id`, `kind`, and `values`), `count`, and `cut` (`true` if truncated). `null` on all other claims. |
| | `claims[].fact_ids` | IDs of the facts in `counterexample`, in order (empty on all other claims). |
| | `claims[].counterexample_absent` | On a `disproven` claim whose deciding facts could not be extracted: `no_deciders_written`, `walk_bound`, or `no_fact_reached` (`counterexample` is then `null`). |
| | `premises[]` | Each referenced premise: `meets_floor`, `why`, and `footing` (`kind`, `releases`, `not_established`, plus `grade` for genesis footings). Entries with `why: "meets-genesis"` also carry `label`. |
| | `premises[].limit_items` | Optional ledger-row list of `{not_established, work}` items or `{"shared": "<id>"}` pointers into `shared_limits`. Displayed under decided claims in place of the footing's own list. |
| | `shared_limits` | Present only when referenced by `limit_items` pointers: deduplicated items sorted by `id` (the SHA-256 of compact sorted JSON `{not_established, work}`). |
| | `releases_in_use` | The release(s) and stated subjects evaluated. |
| `answer.json` | `facts[]` | Every input fact and derived answer, with `kind`, `values`, and `evidence` IDs. |
| `facts.json` | | Raw facts extracted from the input bundle before rule evaluation. |
| `names.json` | | SHA-256 digests of `facts.json`, every input file, and every rule and vocabulary file read. |

`tools/read_verdict.py` strictly validates `limit_items`, `shared_limits`, `premise_floor`, assumed counts, `assumed`, and `assumed_code` before printing anything: a plain `holds` or plain `disproven` may never carry `assumed_code`, every shared pointer must resolve, and every `assumed_code` item must match its exact schema. If any invariant fails, the reader exits `2` with nothing printed.

## 5. Wrapping the kernel in a service

Because `assure-kernel` is a single stateless process that opens no network connections, spawns no subprocesses, reads no environment variables or clocks, and never executes its inputs, wrapping it is straightforward:

1. **Lay the pinned folder once** per repository commit and record its manifest SHA-256.
2. **Isolate each request:** write the input files to a fresh temp directory, create an empty output directory, and run `assure-kernel check`. Runs share no state and execute safely in parallel.
3. **Handle exit codes explicitly:** `0` returns the four output documents; `3` returns the declaration refusal document at `--out` (an expected outcome, not a crash); `2` returns the single-line stderr stop message; `70`, `101`, or anything else is an internal fault (never report it as a verdict).
4. **Cache by content digest:** `names.json` plus the pinned manifest SHA-256 uniquely identify the inputs and rules; identical inputs produce byte-identical outputs.
5. **Preserve premises and assumptions:** Always display a `holds` claim with its premises and footings, and keep assumption-qualified outcomes (`holds_on_assumed_interpreter`, `disproven_on_assumed_interpreter`, `holds_on_assumed_code`, `disproven_on_assumed_code`) together with their assumptions, locations, and `On Enterprise: ...` closers — never flatten them to plain `holds` or `disproven`.

## 6. Building a profile of your own

You do not need to modify Rust code to run a custom profile. `check` composes three subcommands (`facts`, `eval`, `claims`), and `eval` accepts a pre-built facts JSON file from any collector in any language:

```sh
sh kernel/samples/own-profile/run.sh all-tls "$work/out-own"
```

[kernel/samples/own-profile/](/kernel/samples/own-profile/) demonstrates a complete custom profile in five JSON files plus a tiny collector (`TLS-ALL: holds` on one sample, `disproven` on the other, tracing directly to the listener row). Its `README.md` explains what remains to graduate a custom profile to full footing and Lean coverage.

## 7. What you supply outside the repository

- **A collector.** Nothing here connects to live servers. For `pg-declared`, the kernel reads:

  | File | Fields read |
  |---|---|
  | `declaration.json` | `schema` (`assure.postgresql.declaration/v1`), `id` (required label, unread by rules), `major`, `administrators`, `applications`. |
  | `snapshot.json` | `collection.server_version_num`, `collection.unreadable_views`, `roles[]` (`rolname`, `rolsuper`, `bootstrap`). |
  | Side file (`COLLECTION-SIDECAR.json`) | `server.major`, `server.server_version`, `server.server_version_num`, `collector.tool`, `collector.tool_sha256`. |

  Optional configuration flags accepted by `pg-declared`: `--access-file`, `--postgresql-conf`, `--postgresql-auto-conf`, `--command-line`, and `--clients-file`.
- **Storage, accounts, queues, and UI.** One stateless process per run is the entire kernel interface.
- **Footings for additional releases.** Premises apply only to covered releases; uncovered releases return `not_established` (`a footing at this release`). See [CONTRIBUTING.md](/.github/CONTRIBUTING.md) to add footings.

## 8. What the hosted service adds

The open-core kernel runs locally without an account or a usage charge. Hosted Assure adds remote checks and CI integration. Billable hosted checks draw on prepaid credit. The PostgreSQL bundles and Django snapshot above can be evaluated directly with the native kernel. The [integrated replay harness](/tools/flask_integrated_replay.py) consumes caller-supplied snapshots, declarations and discovery records for its 19 archived Flask and Django applications. Reproducing a particular hosted result requires its inputs, profile pins and evidence.
