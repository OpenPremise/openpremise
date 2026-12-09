# Contributing to OpenPremise

Build the kernel and run the sample evaluation in the [README](/README.md). When reporting an unexpected result, include the profile name, the smallest input you can share, and the outcome you expected. For a rule change, include a case that should hold and one that should fail or remain open.

To add a pack, follow the [pack guide](/.github/skills/build-a-pack/SKILL.md). Report suspected vulnerabilities through the private reporting form or by email. The [security policy](/SECURITY.md) lists both contacts.

The four highest-value contributions are adding a **premise**, a **pack**, a **profile**, or a **theorem**. The first three are data and require no change to the kernel's Rust code unless you build a profile directly into the kernel so its own fact makers extract facts from source files (step 2 under **How to add a profile**).

Before you start, read [requirements.md](/requirements.md), sections P and G. They define the rules every contribution must satisfy.

## What you never have to reveal

A **premise** describes something pinned outside your repository: a library release, an interpreter, a server, or a tool. It never describes your own application. To submit one, you provide the library's name, its release, the public archive you read it from, and the statement — never a path, line, symbol, or byte from your private repository.

By contrast, a **repository assumption** (an unstated interpreter release in `assumed`, or a code pattern the reader does not inspect directly in `assumed_code`, sorted with `subject` before `surroundings` and carrying its plain sentence, bearing locations, and `On Enterprise: ...` closer) describes the repository being evaluated. It is not a library premise, adds no footing, lowers no premise debt, and is never submitted under `contributed/<ID>/` or added to `premises/PREMISES.json`.

## How to add a premise

Before preparing a submission, note how contributed premises stand today:

- Under root requirement P7, a contributor's footing has no effect until this repository's own gate rebuilds it.
- Validate add-only premise data locally with the [admission requirements](/ci/tools/contributed_admit.requirements.md). The public workflows do not merge or rebuild contributed premises.
- The `remake` step that rebuilds a contribution and writes it to the ledger (`ci/tools/contributed_admit.py remake`) is not built yet.

The entry tool ([ci/tools/contributed_admit.py](/ci/tools/contributed_admit.py)) accepts only add-only folders under `contributed/<ID>/` and refuses any edit outside `contributed/`, including edits to `premises/PREMISES.json` or `premises/footings/`. See [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md) (sections 1 to 3) for the exact specification of every file, key, bound, sort order, and store rule.

**1. Pin and read the release without executing it.** Locate the public source archive and its published SHA-256 for an admitted scope (`library/<pypi|npm|crates>/<package>`, or `library/cpython/cpython` for Python's standard library). Inspect the archive in memory (`tarfile` or `zipfile`) without extracting, installing, importing, or running it. Record each member's stored path, SHA-256, and line range supporting each clause.

**2. Write the statement and compute `<ID>`.** Write what the release does as clauses `C1.` through `Cn.` (`1` to `64` clauses) on one line of printable ASCII, naming one surface, its inputs, its output, its error behaviour, and what the statement does not cover. A premise applies only to the release it was footed at. Compute `<ID>` as the SHA-256 of the UTF-8 bytes of `{"pin": <archive sha256>, "statement": <statement>}` with sorted keys and `,` / `:` separators (no spaces). Changing any character of the statement changes `<ID>`.

**3. Create `contributed/<ID>/`.** Add one folder `contributed/<ID>/` (`<ID>` is 64 lowercase hex digits) containing regular files only (git mode `100644`). Write every JSON file in canonical bytes (`json.dumps(obj, sort_keys=True, indent=1, ensure_ascii=True) + "\n"`, no duplicate keys at any depth), and every text file as printable ASCII ending in a single line feed:

| File | Required | Contents |
|---|---|---|
| `ROW.json` | yes | Exactly the seven keys `id` (`<ID>`), `artefact` (`{"kind": "external", "path": null, "sha": <archive sha256>}`), `statement`, `scope` (`library/<registry>/<package>` for `pypi`, `npm`, or `crates`, or `library/cpython/cpython`), `source` (one line of printable ASCII), `status` (`"premised"`), and `proof` (`null`). Omit `alias` and `limit_items` (those belong to the repository ledger). |
| `CITES.json` | yes | `schema` (`"openpremise.contributed-cites/v1"`), `premise` (`<ID>`), `scope`, `archive` (`{"name": ..., "sha256": ...}`), and `cites`: a non-empty list covering every clause `C1` through `C<clauses>` and no clause beyond, sorted by clause number, member, lines (`null` before `[first, last]`), and SHA-256. |
| `RECORD.json` | yes | `schema` (`"openpremise.contributed-read/v1"`), `premise` (`<ID>`), `release`, `clauses` (`1` to `64`), `read` (`{"path": "READ.txt", "sha256": ...}`), `second` (`null`, or `{"path": "SECOND.txt", "sha256": ...}`), and `not_established` (a non-empty list of `{what, work}`, each one non-empty line of printable ASCII). |
| `READ.txt` | yes | Primary read of the archive: for each clause, the archive member, its SHA-256, and the line range. |
| `SECOND.txt` | no | Optional supplementary read in the same format. If present, `RECORD.json` must pin its SHA-256 under `second`; if absent, `second` must be `null`. It carries no extra weight at entry. |

One pull request may add at most `8` `contributed/<ID>/` folders. See [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md), section 1, for archive-name patterns, size bounds, and cross-file rules.

**4. Validate locally.** Commit `contributed/<ID>/` on your branch and run `admit` from the repository root, writing the report to a new directory outside the checkout:

```sh
BASE_SHA="$(git merge-base HEAD refs/remotes/origin/main)"
HEAD_SHA="$(git rev-parse HEAD)"
report_dir="$(mktemp -d)"
python3.14 -I -S -B ci/tools/contributed_admit.py admit \
    --repo "$PWD" --base "$BASE_SHA" --head "$HEAD_SHA" \
    --out "$report_dir/admit-report.json"
```

Pass full 40-character hex commit IDs (for example from `git rev-parse refs/heads/main` and `git rev-parse HEAD`) or full non-symbolic ref names beginning with `refs/` (such as `refs/heads/main` and `refs/heads/<branch>`). Short IDs, bare branch names (`main`), and `HEAD` exit `2` as setup errors (section 3 of [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md)). The `--out` path must lie outside `--repo` in an existing writable directory and must not already exist: the tool never writes inside the repository it reads and never overwrites a file. The local git store must hold one copy of each requested object (run `git repack -ad` if a multi-fetch store exits `2`). The tool runs on both Linux and macOS: on Linux it applies `RLIMIT_AS` to every git subprocess; on macOS (which does not enforce `RLIMIT_AS`) it records that OS refusal while keeping every other bound active.

Exit codes and report format:

- **Exit 0 (admitted):** stdout prints `ADMIT <count> <id ...>` and `admit-report.json` contains `"admit": true`, `"ids"`, `"refused": []`, `"base"`, `"head"`, `"base_ref"`, `"head_ref"`, `"object_format"`, and `"schema": "assure-core.contributed-admit/v1"`.
- **Exit 1 (refused):** stdout prints one sorted line per fault (`REFUSED <code> <path or id>: <why>`) and `admit-report.json` contains `"admit": false` with the same entries in `"refused"`.
- **Exit 2 (setup error):** nothing written to `--out`; one line on stderr names the setup fault.

#### Common refusals

All thirteen refusal codes and their order (`empty`, `changed_outside`, `not_added`, `entry_kind`, `folder_name`, `file_name`, `file_missing`, `bytes_form`, `keys`, `id_key`, `id_in_ledger`, `files_disagree`, `too_many`) are defined in [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md), section 2. Four refusals first-time contributors most often hit, quoted verbatim from the tool:

- Editing a file outside `contributed/` (such as `premises/PREMISES.json` or `premises/footings/`):
  `REFUSED changed_outside premises: an entry outside contributed/ is changed`
- Writing non-canonical JSON (such as two-space indent or unsorted keys):
  `REFUSED bytes_form contributed/8154922807ab4299761e1b2f7a6058026d3a9880a2256ca0eff53688dfd0de4c/ROW.json: the bytes are not the canonical form (keys sorted, one space of indent, ASCII, one final line feed)`
- Adding ledger-only keys (`alias` or `limit_items`) to `ROW.json`:
  `REFUSED keys contributed/8154922807ab4299761e1b2f7a6058026d3a9880a2256ca0eff53688dfd0de4c/ROW.json: keys are not exactly id, artefact, statement, scope, source, status, proof`
- Changing `statement` or `artefact.sha` without recomputing `<ID>`:
  `REFUSED id_key contributed/8154922807ab4299761e1b2f7a6058026d3a9880a2256ca0eff53688dfd0de4c/ROW.json: the id is not the content key of the artefact's sha and the statement`

**5. Open a pull request** containing only `contributed/<ID>/`.

### How the repository stores and reads a premise

This section explains how admitted premises are stored inside the repository and how to inspect them — contributors do **not** edit these files directly in a premise PR.

- **The ledger:** [premises/PREMISES.json](/premises/PREMISES.json) holds one row per premise (`id`, `alias`, `artefact`, `statement`, `scope`, `source`, `status`, `proof`, and optionally `limit_items`, where each item stands inline or as a `{"shared": "<id>"}` pointer into [premises/SHARED-LIMITS.json](/premises/SHARED-LIMITS.json)). For example, `P-LIB-ITSDANGEROUS-UNSIGN-2-2-0` currently has no footing (`why`: `no-record`), while `P-LIB-CPYTHON-IMPORT-FILE-ENDINGS-OF-THE-DEFAULT-FINDERS-3-14-8` (`0cac6f974e00e48c6a12e1cb69ceee5795fde29072f8d297a4d9d27d4fcbd9dc`) carries a two-hand read footing (`why`: `meets`).
- **Footing records:** [premises/footings/](/premises/footings/) holds one JSON record `premises/footings/<id>.json` beside a folder `premises/footings/<id>/` containing either a read (`READ.txt`, plus `SECOND.txt` for a two-hand read) or a run (`CASE.txt` and `RESULT.txt`). Both external (`releases`/`sources`) and in-tree (`pinned`) records support single-hand `"grade": "genesis"` footings carrying the required second-reading debt (`IN_TREE_DEBT` for in-tree `run`/`read` records). The complete schema is documented at the top of [ci/tools/premise_footings.py](/ci/tools/premise_footings.py).
- **Validating and printing footings:**

```sh
python3.14 -I -B ci/tools/premise_footings.py check --repo "$PWD"
```

This validates every footing record's schema, digests, and counts; at this commit it exits `0` and prints `premise_footings check: 798 records, 0 faults`.

To inspect whether a ledger premise meets the current floor, pass its ID in a JSON list:

```sh
echo '["0cac6f974e00e48c6a12e1cb69ceee5795fde29072f8d297a4d9d27d4fcbd9dc"]' > ids.json
python3.14 -I -B ci/tools/premise_footings.py print --repo "$PWD" --ids ids.json --out print.json
```

`print.json` reports `meets_floor` and `why` (`meets`, `meets-genesis`, `genesis-refused`, `no-record`, and other status codes). This is the exact print format `assure-kernel` consumes.

### What the floor asks

[premises/FLOOR.json](/premises/FLOOR.json) sets the minimum footing required for a premise to support a `holds`. At this commit it requires a read or better (`"kind": "read"`), with the second read performed by another model or a person (`"read_second_hand": "another-model-or-a-person"`), and sets `"genesis": "open"`. Under root requirements P7 and P12, an author-only footing carries no weight outside genesis grade while `premises/FLOOR.json` sets `"genesis": "open"`: every `holds` resting on a genesis footing labels itself up front and lists the work needed to raise it. Under `"genesis": "refused"` or `--premise-floor strict`, genesis footings are withheld (`genesis-refused`). A contributor's footing counts only after this repository's own gate rebuilds it. A premise below the floor may remain in the ledger, but any requirement resting on it evaluates to `not_established`, naming the premise and the required work.

### What is enforced by program, and what is not

For a contribution under `contributed/<ID>/`, `contributed_admit.py admit` enforces by program that the pull request changes nothing outside `contributed/`, modifies no existing entry, uses only regular files in canonical form, computes `<ID>` correctly, stays absent from the base ledger, and keeps cross-file fields consistent. It does not judge whether the statement is true, whether the citations match `READ.txt`, or whether the external archive exists (section 2 of [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md)).

For the repository's own ledger and footings, `premise_footings.py` enforces each record's schema, digests, file counts, and floor eligibility against `premises/FLOOR.json`. It does not re-download external archives to judge whether cited lines match the statement; independent second readers and review provide that safeguard.

## How to add a pack

A **pack** packages one obligation as self-contained data under `packs/<stack>/<name>.oppack/`: its fact types (`kinds`), rules, claims line, vocabulary (`words`), generated Lean rule term, and two witnesses. `tools/oppack.py` compiles the pack into its target profile, so a pull request adding one touches that folder alone. Packs can target any of the ten built-in profiles or a new external stack whose facts come from your own collector (`collected` makers, run via `assure-kernel check --profile <word> --facts-file F`).

A pack stack may also have an input road, `kernel/roads/<stack>.json` ([tools/INPUT-ROAD.md](/tools/INPUT-ROAD.md)). It says which repository files the stack's collector reads or one word saying why the tree cannot state it: the inputs are observed from a running service, the tree names no rule for which file fills which input, or the collector is not written. A pack that reads the fact kinds its stack already reads needs no change to it. A road is a change of its own, made after the stack's first pack has landed, since the contribution check accepts edits inside the pack's folder only; until then `python3.14 -I -B tools/input_road.py check --repo "$PWD"` lists the stack as having no road.

Follow [.github/skills/build-a-pack/SKILL.md](/.github/skills/build-a-pack/SKILL.md) for the folder layout, naming rules, witness contract, and step-by-step instructions. [.github/skills/build-a-pack/PROFILES.json](/.github/skills/build-a-pack/PROFILES.json) lists every supported profile, its rule word, maker lines and kinds, taken IDs, and allowed witness flags. Validate all packs and lay every touched profile with one command:

```sh
python3.14 -I -B tools/oppack.py check --repo "$PWD"
```

## How to add a profile

There are three ways to build a profile:

1. **Standalone data profile (no Rust changes):** Your own collector writes facts, and `assure-kernel eval` and `assure-kernel claims` evaluate them. See the complete working example in [kernel/samples/own-profile/](/kernel/samples/own-profile/) and the walkthrough in [.github/skills/build-a-profile/SKILL.md](/.github/skills/build-a-profile/SKILL.md).
2. **Pack with `collected` makers (**How to add a pack**):** Runs through `assure-kernel check`, repository CI gates, and pack witnesses.
3. **Built-in profile:** Fact makers live directly in `kernel/src/` and extract facts inside the Rust binary.

A profile gives the kernel everything needed to evaluate one class of system. The reference example is [kernel/profiles/pg-declared/](/kernel/profiles/pg-declared/). A served profile consists of five parts:

1. **Kinds.** Fact and answer schemas in `KINDS.maker.json` and `KINDS.answers.json`. Every operand and type is declared; undeclared facts cannot reach a rule.
2. **Makers.** Small functions (in `kernel/src/` for built-in profiles, or in your own collector for `collected` profiles) that turn raw inputs into facts. A maker decides nothing: it records observed data and emits explicit gaps for anything it could not read.
3. **Rules and a claims table.** `RULES.json` derives answers from facts. `CLAIMS-TABLE.json` lists obligations in order along with each obligation's answer kind, rule, and required premises. Unruled obligations return `not_established`, which is a valid starting point.
   A profile may also declare a closed list of recognised code-assumption patterns (`assumed_shapes`). Under `--premise-floor general`, an otherwise supported decision depending on code alone returns a code-qualified word (`holds_on_assumed_code` / `disproven_on_assumed_code`); if an interpreter assumption also applies, the interpreter-qualified word stands and both conditions are listed. Each code item lists its locations and `On Enterprise: ...` action. Under `--premise-floor strict`, code alone returns `assumed_code_not_read`, an unstated interpreter release takes precedence with `interpreter_not_stated`, and any below-floor library footing returns `premise_unfooted`.
4. **Footed premises.** Every premise referenced by `CLAIMS-TABLE.json` lives in `premises/PREMISES.json` with a footing meeting the floor for the releases served.
5. **Cases.** Synthetic inputs with expected answers written before the code that reads them.

`HEAD.json` lists the profile's vocabulary files. `tools/profile_folder.py manifest` writes `PROFILE.json` (digests of every file in the profile), and `tools/profile_folder.py lay` assembles the flat pinned folder read by `assure-kernel check`.

Start small: one obligation with one rule, footed premises, and test cases is a complete served profile.

## How to add a theorem

The repository's first requirement asks that every `holds` cite a replayable Lean theorem in this repository. Today, served `holds` claims carry `basis: "judgement"` and `0` ledger premises are proved. Adding a theorem changes both.

Use `pg-declared` as your reference: statement [profiles/PgDeclaredSu1.lean](/profiles/PgDeclaredSu1.lean), proof [profiles/PgDeclaredSu1Proof.lean](/profiles/PgDeclaredSu1Proof.lean) (`statement_served`, `su1_reading_true`), witness [profiles/PgDeclaredSu1Witness.lean](/profiles/PgDeclaredSu1Witness.lean), and the multi-obligation statement [profiles/PgDeclaredSu24.lean](/profiles/PgDeclaredSu24.lean) (see its sections `WHICH HYPOTHESES CARRY PART OF A SENTENCE` and `NOT ESTABLISHED HERE`).

**1. Pick a target.** Three items wait for theorems:

- A manifest requirement in any `requirements.json` (index at [ci/tools/REQUIREMENT-MANIFEST-INDEX.md](/ci/tools/REQUIREMENT-MANIFEST-INDEX.md)).
- A ledger premise in `premises/PREMISES.json` (all rows currently read `status: "premised"`, `proof: null`).
- A claims-table line whose `theorem` field is `null` (its `unproved` and `work` fields state what remains).

Open gaps and debts are tracked in [ci/tools/GAPS.md](/ci/tools/GAPS.md) and [LIMITS.md](/.github/LIMITS.md).

**2. Write the statement before the proof.** Express what must hold in the model's own types before referencing rule terms. Include a plain-language header stating:

- the requirement's sentence and its formal proposition;
- the system types;
- the closed list of hypotheses (each labelled as a ledger premise by ID, an input condition, or a step marked `NOT PROVED` with its work);
- what the statement does not establish, with the work for each item;
- one sentence describing what would be false if the theorem were false.

Map each hypothesis directly to the phrase of the requirement sentence it carries.

**3. Follow the Lean gate rules.** Read the opening docstring of `ci/tools/lean_check.py` before writing proofs:

- **Location:** `.lean` files may live only under `grammar/`, `profiles/`, `premises/`, or `claims/`. Modifying `lean_lib` in `lakefile.toml` is refused.
- **Imports:** Each import line must be `import <Name>` naming `Init` or a local repository module. `Lean`, `Std`, `Lake`, and external imports are refused.
- **Disallowed tokens:** Refused before Lean runs: `sorry`, `admit`, `native_decide`, `unsafe`, `axiom`/`opaque` outside `premises/`, `#eval`, `macro`, `syntax`, `notation`, `prelude`, `initialize`, `include_str`, `skipKernelTC`, and any compile-time execution command.
- **Options and attributes:** `set_option` may name only `linter.unusedSimpArgs`, `maxHeartbeats`, or `maxRecDepth`. No attributes are permitted.
- **Axioms:** Propositions may depend only on `propext`, `Quot.sound`, and `Classical.choice` (`native_decide` fails `axioms_outside`). `Premises.*` axioms require `premises/MANIFEST.json` with `c2_guards: true` (absent from this repository, so none is admitted).
- **Time and memory:** Each file's compile and axiom pass has a 300-second limit on one thread with an 8 MiB stack on hosted runners (`lean_not_finished`). Split expensive kernel decisions or prove them algebraically so files stay well within budget.
- **Zero warnings:** `lake build --wfail` builds the entire tree on the pinned `lean-toolchain`; any warning fails CI.

Validate locally with Lean 4.35.0:

```sh
lake build --wfail
python3.14 -I -B ci/tools/lean_check.py --root "$PWD" --lean "$(elan which lean)" --out lean-report.json
```

Both commands disable implicit binders (`autoImplicit` and `relaxedAutoImplicit` off), so every variable needs an explicit binder. `lean-report.json` reports `pass` or refusal codes, each constant's axioms, and `statements` (the SHA-256 of `lean 4.35.0|Expr.dbgToString|` followed by Lean's printed statement).

**4. Add a witness for conditional statements.** Supply synthetic inputs showing that every hypothesis can be satisfied for each answer branch so no statement holds vacuously. Write witness inputs by hand and state that they are synthetic; do not invoke a fact maker.

**5. Wire the theorem into the gate.** A theorem takes effect only when bound in one of three places:

- *Manifest entry:* Replace `premises` in `requirements.json` with `certificate` (`file`, `theorem`, `statement_sha256`, `signer`, `toolchain` holding `lean`/`lean_check`/`lake_manifest_sha256`, and `pin` holding the file's SHA-256), plus a matching entry in `requirements.citations.json`. Only entries under `claims` count toward status and debt (`requirements` entries are documentary).
- *Premise proof:* Set `status: "proved"` and `proof` to a matching certificate in `premises/PREMISES.json`, and remove `limit_items` (only `premised` rows carry `limit_items`). The premise ID does not change. The gate refuses vacuous statements mentioning no repository constant (`statement-vacuous`, e.g., `True` or `1 = 1`) and refuses mismatches against a pinned `lean_statement` (`statement-unbound`). A proved row without `lean_statement` reports `proved (statement binding unchecked)`; human review confirms that the Lean statement matches the English sentence.
- *Claims-table line:* Set `theorem` to `{"file": ..., "name": ..., "statement_sha256": ...}`. The kernel copies it onto the claim. `basis` flips to `theorem` only when the line names a theorem, lists nothing in `unproved`, and a matching model-word record agrees on the outcome (`assure-kernel check` does not supply a model-word record yet, so its claims remain `judgement`).

**6. Deepening a premise.** While the tree gate supports `refined_by` (`split` or `implies`) in `assure-core.premise/v1` (and `v2` adds a list of models), the ledger currently holds no refined premises and non-mechanical edges require base-commit records. The direct contribution path today is proving a premise in step 5.

**7. Updating `model-word`.** A theorem covering the model's word for an obligation adds an entry to `profiles/ModelWordTable.lean` and `profiles/ModelWordScheduled.lean` (extending `ids_distinct`, `entries_ok`, and `entries_own`). When rule terms or the model-word program change, rebuild and refresh [ci/lean/MODEL-WORD.json](/ci/lean/MODEL-WORD.json) in a dedicated final commit using `ci/tools/model_word_build.py`. The `model-word` workflow rebuilds on two runners and requires byte-identical output.

**8. Open a pull request.** CI runs each gate from the base commit against your head tree:

| Workflow | What it enforces |
|---|---|
| `rebuild-lean` | Lean gate rules; certificate resolution and statement hashes; premise content keys; requirement citations; footing record schema; K1 Rust closure pins. |
| `rebuild-build` | Zero-warning `lake build --wfail`; offline Rust kernel build. |
| `model-word` | Exact pin match on toolchain archive, terms, and entry; byte-identical model-word binary across two runners. |
| `rebuild-spec` | Printed rule-set terms match their generator; profile manifests match files; claims tables reference only existing ledger IDs. |
| `rebuild-boundary` | No closed path referenced by any import, build include, or literal; boundary manifest intact. |
| `rebuild-clean-history` | No credentials, secrets, IP literals, internal record references, or closed content in commits or commit metadata (paired with a sealed push job on `main`). |

### What is validated by program, and what is not

Enforced by program: every Lean file satisfies allowed words, imports, axioms, and runtime bounds; the repository builds with zero warnings; every certificate resolves to a passing file and exact printed statement; and every proved premise names repository constants and matches any pinned `lean_statement`.

Not enforced by program: whether a Lean theorem faithfully expresses the plain-English requirement (a weaker theorem still compiles) or whether an admitted file executes compile-time code outside the token filter. Human review guards both.

## Coverage

**Served with samples**

| Profile | Obligations | With a rule | Decides on samples (`general` / `strict`) | Footed releases (`SU-1`) |
|---|---|---|---|---|
| `pg-declared` (declared PostgreSQL) | 40 | 27 (`HBA-1` to `HBA-6`, `TLS-1` to `TLS-5`, `REP-1`, `REP-3`, `RLS-1` to `RLS-4`, `SD-1` to `SD-4`, `SU-1` to `SU-4`, `LR-2-APPLY`, `LR-3`) | 3 (`SU-1`, `SU-2`, `SU-3`) / 0 | 14.24, 15.19, 16.15, 17.12, 18.7 |

For how the general and strict premise floors handle interpreter assumptions, code assumptions, and library footings, see step 3 under **How to add a profile** above.

**Built into `assure-kernel check` (no sample bundles yet)**

Nine additional profiles stand in [kernel/profiles/](/kernel/profiles/) (`10` built-in profiles in total):

| Profile | Obligations | With a rule | Status at this commit |
|---|---|---|---|
| `pg-observed` | 72 | 39 | 40 distinct premises, 40/40 with a footing record. |
| `mysql-declared` | 50 | 3 (`CONN-2`, `CONN-4`, `CONN-10`) | 3 distinct premises, 3/3 with a footing record. |
| `http-observed` | 16 | 9 | 10 distinct premises, 9/10 with a footing record. |
| `python/stdlib-http` | 11 | 1 (`IDENT-1`, 19 premises) | `HEAD.json` pins interpreter `3.14.8` and 6 tables; 18/19 premises footed (including in-tree genesis `986ecb45`); runs to `exit 0`. |
| `python/django` | 11 | 11 | `HEAD.json` pins interpreter `3.14.8` and 8 tables; 355/355 premises footed; 33 assumed-code shape classes. |
| `python/fastapi` | 11 | 1 (`IDENT-1`) | `HEAD.json` pins interpreter `3.14.8` and 4 tables; 7/7 premises footed; 3 assumed-code shape classes. |
| `python/flask` | 8 | 8 | `HEAD.json` pins interpreter `3.14.8` and 15 tables; 25/27 premises footed; 42 assumed-code shape classes. |
| `javascript/express` | 1 | 1 (`EXPRESS-AUTH-1`) | 2/2 premises footed; emits `holds_on_assumed_code` (`premise`/`act`) on `external_guard` under `general`. |
| `javascript/nextjs` | 1 | 1 (`NEXTJS-AUTH-1`) | 1/1 premise footed; 5 assumed-code shape classes. |

**Next priorities**

- Add rules and footed premises for the `13` unruled `pg-declared` obligations (`PRIV-1` to `PRIV-6`, `GRANT-OPTION-POLICY`, `REP-2`, `REP-3-CONFIG`, `LR-1`, `LR-1-SCOPE`, `LR-2`, and `LR-4`).
- Complete independent second-hand reads for single-hand genesis footings (including the five clauses of `P-PG-SU-ROLE-LIST-WIDTH`: `F3` and `C4` at all five releases, `F4` at `14.24`/`17.12`/`18.7`, `F7` at `14.24`, and `CONCLUSION` at `18.7`).
- Add a dedicated obligation covering superuser rights inherited through role membership (`SU-1` covers the stored attribute only).

**Open for contribution**

[premises/PREMISES.json](/premises/PREMISES.json) holds library premises for Python (`cpython`, `django`, `flask`, `fastapi`, `asgiref`, `flask-login`, `itsdangerous`, and `starlette`), while [grammar/](/grammar/) and [premises/nodes/](/premises/nodes/) also hold Lean models and node records for further Python, Node, and Go libraries without a profile folder yet (including Werkzeug, Django REST framework, PyJWT, Authlib, oauthlib, Express, cookie-parser, express-session, Passport, jsonwebtoken, jose, jws, jwa, gin, Go `x/crypto`, and `x/oauth2`).

If the stack you need is not here yet, add its first premise — that is how a new stack begins.

## Ground rules

- Never include any customer name, private repository, or private content in a commit.
- Test cases must be synthetic applications you have the right to publish.
- Do not paste long excerpts from third-party library source code; cite file paths, line ranges, and digests instead.
- Every pull request is validated by the gates in `ci/`. Changes to gate tools are reviewed separately from data changes.
