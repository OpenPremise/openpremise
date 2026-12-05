# What the open repository does not do yet

This page lists what the open repository does not run, decide, or prove today, alongside the concrete work needed to close each gap. Read it before relying on any result from this repository.

"The open repository" means everything published here: the Rust kernel, Lean models, premise ledger, profiles, helper tools, and validation gates that run without any private service.

## What an evaluation decides

- **One sample-shipped profile, three obligations deciding on its samples.** `pg-declared` defines `40` obligations (`27` with a rule, `13` without). When you omit `--premise-floor` or pass `--premise-floor general` (the general evidence floor), `3` obligations decide on the two collector-written samples: `SU-1` returns `holds` on `collected/administrators-only` and `disproven` on `collected/extra-superuser`, while `SU-2` and `SU-3` return `holds` on both. At `--premise-floor strict`, `0` of `40` decide on any sample (`SU-1`, `SU-2`, and `SU-3` return `not_established` with reason `premise_unfooted`). On the two hand-written samples, `0` decide at any floor. The other `37` obligations return `not_established` on both collected samples: `13` have no rule (`unit_not_built`) and `24` have rules that do not decide on those samples' inputs (`list_withheld`, `no_case`, `answer_word: missing_premise`, or `answer_word: not_evaluated`).
  *Work:* add a rule and footed premises for each of the `13` unbuilt obligations, supply complete inputs and footings for the `24` ruled obligations that stay undecided on the samples, and add independent second-hand reads for single-hand genesis footings.

- **Five PostgreSQL releases for `SU-1`.** `SU-1` rests on `3` premises. Two are supported by run evidence at PostgreSQL `14.24`, `15.19`, `16.15`, `17.12`, and `18.7` (carried across `59` further releases), and the third (`P-PG-SU-ROLE-LIST-WIDTH`) rests on a single-hand source read (`grade: "genesis"`) at those five releases alone. Of that read's `23` clauses, `18` are agreed across independent readers at all five releases and `5` remain single-hand (`F3` and `C4` at every release, `F4` at `14.24`, `17.12`, and `18.7`, `F7` at `14.24`, and `CONCLUSION` at `18.7`). `SU-1` can therefore decide at those five releases when genesis-grade footings are admitted (no `--premise-floor` or `--premise-floor general`); at `--premise-floor strict` it returns `not_established` (`premise_unfooted`). On any other release `SU-1` returns `not_established` — for example at `16.14`, `SU-1` returns `not_established` (`reason: premise_unfooted`, work `a footing at this release`), while `SU-2` and `SU-3` still hold (`counts`: `2` holds, `38` not established) because their footings cover `16.14`. A declaration stating `major: 13` (such as `13.22`) is refused (`exit 3`, `check: ended: declaration_refused`).
  *Work:* complete independent second-hand reads for `F3` and `C4` at all five releases, `F4` at `14.24`, `17.12`, and `18.7`, `F7` at `14.24`, and `CONCLUSION` at `18.7`; and produce footings for any additional releases you run.

- **No collected bundle at `17.12` or `18.7`.** That `SU-1` holds for a bundle at `17.12` or `18.7` is inferred from the claims table and footing release lists; no evaluation has been run against an actual bundle from either release because both collected samples are `16.15`.
  *Work:* capture bundles written by the published collector at `17.12` and `18.7` and evaluate each.

- **One supported collector.** `SU-1` returns `holds` or `disproven` only when the bundle's side file names the published collector by the exact SHA-256 a premise covers. A bundle naming no collector or a different collector returns `not_established` (demonstrated by the two hand-written samples).
  *Work:* add a footing for your collector, or collect with the footed collector.

- **`SU-1` covers the stored attribute only.** It reads what the server's roles view reports for each role. A role that inherits superuser rights through membership in another role is outside `SU-1`.
  *Work:* add a separate membership obligation with a footed server premise.

- **One sample-shipped profile alongside nine further built profiles.** Nine additional profile folders live in [kernel/profiles/](/kernel/profiles/) alongside `pg-declared` (`10` profiles built into `assure-kernel check` in total), without sample bundles in `kernel/samples/`:
  - Non-application profiles: `pg-observed` (`72` obligations / `39` ruled, `40/40` premises footed), `mysql-declared` (`50` / `3`, `3/3` footed), `http-observed` (`16` / `9`, `9/10` footed).
  - Python profiles: `python/stdlib-http` (`11` / `1` `IDENT-1`, `18/19` footed, `6` tables; `1` genesis-dependent rule `fold.ident-1`), `python/django` (`11` / `11` ruled, `355/355` footed, `8` tables), `python/fastapi` (`11` / `1` `IDENT-1`, `7/7` footed, `4` tables), `python/flask` (`8` / `8` ruled, `25/27` footed, `15` tables). Each Python profile's `HEAD.json` names interpreter `3.14.8` and its pinned tables, and `python/stdlib-http` lays and runs to an answer (`exit 0`).
  - JavaScript profiles: `javascript/express` (`1` / `1` `EXPRESS-AUTH-1`, `2/2` footed) and `javascript/nextjs` (`1` / `1` `NEXTJS-AUTH-1`, `1/1` footed).
  - Beyond those ten folders, [grammar/](/grammar/) and [premises/nodes/](/premises/nodes/) hold Lean models and node records for further libraries that do not have a profile folder yet.
  *Work:* add remaining rules, footed premises, and sample bundles for the nine additional profiles, and build profiles for uncovered stacks; see [CONTRIBUTING.md](/.github/CONTRIBUTING.md).

- **Assumed-code answers cover five profiles.** Four profile claims tables declare closed `assumed_shapes` class lists — `python/django` (`33` shape classes), `python/flask` (`42`), `python/fastapi` (`3`), and `javascript/nextjs` (`5`) — and `javascript/express` (`EXPRESS-AUTH-1`, `kernel/src/claims.rs:4484-4508`) emits `holds_on_assumed_code` (carrying `premise` and `act`) on an `external_guard` answer under the general floor while withholding under `strict`. The other five profiles (`pg-declared`, `pg-observed`, `mysql-declared`, `http-observed`, and `python/stdlib-http`) carry no code assumptions. An eligible general-floor decision (also used when `--premise-floor` is omitted) identifies every repository assumption it uses; `--premise-floor strict` leaves the claim `not_established`. A code assumption item keeps its `On Enterprise: ...` action even when the claim's top-level work asks for the interpreter release.
  *Work:* add a closed shape-class list and reader shape facts for each remaining profile in that profile's own unit.

## What an answer carries

- **No `holds` cites a Lean theorem yet.** A `holds` claim names every premise it rests on (with its footing) and the derivation chain of answers and facts beneath it, but its `basis` reads `judgement`, its `theorem` field is empty, and its `unproved` list states what remains unproved alongside the work needed.
  *Work:* prove and bind a Lean theorem on each claims-table line, together with the evidence connecting the run to the theorem's hypotheses.

- **An unruled obligation returns `unit_not_built`.** Its `work` field is a general reminder: a rule for the requirement, makers for the facts it reads, and footed premises. (A ruled obligation that does not decide emits its specific reason — such as `list_withheld`, `no_case`, `answer_word`, `premise_unfooted`, `interpreter_not_stated`, or `assumed_code_not_read`. When an answer decides on a repository assumption under `--premise-floor general`, it carries `assumed` and/or `assumed_code` with locations and `On Enterprise: ...` closer directly on the claim.)
  *Work:* implement the rule, fact makers, and footed premises for each unbuilt obligation.

- **Claims output names each obligation by ID.** While `kernel/sentences/<profile>.json` holds requirement sentences for all `40` `pg-declared` obligations and `74` built obligations across the other nine profiles (`114` total for the reading-tool stage), `claims.json` itself names obligations by ID without embedding the requirement sentence.
  *Work:* surface or link the pinned sentence alongside each claim entry in `claims.json`.

## What stands under a `holds`

- **Every ledger premise is still `premised` (`0` `proved`).** All `922` rows of [premises/PREMISES.json](/premises/PREMISES.json) carry status `premised` (`0` `proved`). Of the `798` footing records that pass `ci/tools/premise_footings.py check` (`0` faults), `643` are reads and `155` are runs; `599` carry `"grade": "genesis"` (including in-tree pinned genesis footings) and `199` carry non-genesis footings (two-hand reads or non-genesis runs). Under root requirements P7 and P12, a single-hand footing carries no weight except at genesis grade while [premises/FLOOR.json](/premises/FLOOR.json) sets `"genesis": "open"`: every `holds` resting on a genesis footing states that up front and lists the work needed to raise it, while `"genesis": "refused"` or `--premise-floor strict` withholds it. A contributor's footing counts only after this repository's own gate rebuilds it. A row without a footing carries nothing, and a `holds` is only as strong as its weakest footing. A repository assumption (`assumed` or `assumed_code`) describes the repository being evaluated, not an external library: it adds no footing and never enters the `922`-row premise ledger.
  *Work:* add footings for unfooted rows, complete independent second-hand reads/runs for genesis records, and land Lean proofs beneath premises to retire debt row by row.

- **Source reads are not re-fetched automatically by CI.** The footing gate enforces each record's schema, digests, and counts, but does not download the cited external archive to re-read the cited line ranges. Independent second readers and review fill that role today.
  *Work:* add an automated job that fetches each pinned archive and validates cited line ranges against the record.

- **The kernel's first stage rests on a Lean transcription.** Four Lean files transcribe the kernel's ingest, parse, output, and span logic, and the Lean gate validates each against its specification. That each transcription matches the Rust code line for line is a ledger premise rather than a proof, and no open-repository job compares the Lean entry directly against expected bytes.
  *Work:* prove equivalence between the Rust implementation and its Lean transcription, or add expected-byte conformance jobs run in the open repository.

- **Some requirement citations are stale.** Requirements manifests pin line ranges in source files by content hash. When a cited file changes afterward, `ci/tools/citation_check.py --report-stale` flags the stale entries (`244` stale entries across `13` sidecars at this commit), and the Lean workflow does not yet refuse stale citations.
  *Work:* re-read each stale citation against its current file and refresh its pin.

## What you supply

- **A collector.** Nothing in this repository connects to a live server. You supply the input files; [kernel/RUN-YOUR-OWN-CHECKER.md](/kernel/RUN-YOUR-OWN-CHECKER.md) lists the fields each file needs.
- **Storage, accounts, and queueing.** The kernel is a single stateless process per run that writes files and exits.
- **Accuracy of your own collector.** In a data-only profile, the kernel validates fact shapes against declared `kinds` but cannot know whether your collector accurately observed your system.

## What running the gates needs

- **A case-sensitive file system.** Several specification suites create sibling folders whose names differ only by letter case. On a case-insensitive volume (default on macOS and Windows), the row runner stops on the first such case.
  *Work:* run the specification runner on Linux, or point its scratch directory at a case-sensitive volume.
- **Exact pinned toolchains.** Rust `1.99.1`, Lean `4.35.0`, and CPython `3.14`. `tools/py_ast_snapshot.py` refuses to run unless the interpreter is CPython `3.14.8` exactly.
