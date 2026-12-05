# Reading the repository

This page explains what each top-level folder holds and what the short labels inside proofs, tests, and evidence mean. Many internal identifiers are referenced by Lean proofs, premise content keys, or pinned records, so their spelling stays fixed; this page puts the plain meaning beside each one. For getting started, see [README.md](/README.md).

## Top-level folders

| Path | What it holds | Start at |
|---|---|---|
| `kernel/` | The Rust evaluation engine (zero external crate dependencies). It runs the evaluation; everything else is data it reads. | [kernel/README.md](/kernel/README.md) |
| `kernel/profiles/` | The ten built-in profiles. Each folder holds its rules, fact types (`kinds`), vocabulary (`words`), and claims table. | a profile's `PROFILE.json` |
| `kernel/samples/` | Synthetic sample inputs ready for a quick local run. | [RUN-YOUR-OWN-CHECKER.md](/kernel/RUN-YOUR-OWN-CHECKER.md) |
| `kernel/cases/` | Test case folders: synthetic applications or inputs paired with expected facts and answers, one obligation or behaviour each. | the case folder's `README.md` |
| `grammar/` | Lean 4 models and theorems that formalise the engine's grammar and readers. | [grammar/README.md](/grammar/README.md) |
| `profiles/` | Profile-specific Lean models, rule terms, and proofs. | [profiles/README.md](/profiles/README.md) |
| `claims/` | The Lean definition of a verdict and its outcome words. | [claims/Verdict.lean](/claims/Verdict.lean) |
| `premises/` | The premise ledger (`PREMISES.json`), evidence records (`footings/`), shared limit items, blueprint summary, and minimum floor (`FLOOR.json`). | [premises/README.md](/premises/README.md) |
| `packs/` | Data-only `.oppack` obligation packs, their Lean rule terms, and paired specification cases. | the pack folder |
| `contributed/` | Standalone external premise contributions validated by the Open-Cut Entry Door. | [CONTRIBUTING.md](/.github/CONTRIBUTING.md) |
| `oracle/` | Comparison harness that diffs new outputs against pinned reference outputs. | [oracle/README.md](/oracle/README.md) |
| `tools/` | Helper programs that prepare checker inputs and format outputs (such as `py_ast_snapshot.py`, `profile_folder.py`, `oppack.py`, and `read_verdict.py`). | each script's docstring |
| `ci/` | Validation gates, specification row suites, and pinned test fixtures. | [ci/README.md](/ci/README.md) |

## Short names used in proofs, tests, and evidence

| Name | Where | What it means |
|---|---|---|
| `k1`, `k2`, `k3` | `kernel/src/` | The three-stage Python/FastAPI pipeline: input ingestion and parsing (`k1`), name binding (`k2`), and FastAPI route composition (`k3`). |
| `ho`, `my`, `pd`, `po` | `kernel/src/` | Fact-maker prefixes for four profiles: observed HTTP (`ho`), declared MySQL (`my`), declared PostgreSQL (`pd`), and observed PostgreSQL (`po`). |
| `h7` | `grammar/h7/`, `grammar/H7Lexical.lean` | Python lexical name resolution: tracks whether a value at a call site came from a designated guard or verifier in a synchronous Python subset. |
| `kernel_pd_rls` | `ci/spec/` | Declared PostgreSQL row-level security specification cases. Sibling `kernel_pd_*` suites cover other `pg-declared` obligations. |
| `shape-own-kind` | `kernel/cases/` | Python code-assumption test cases that distinguish gaps in a shape maker's own fact kinds from unrelated upstream gaps. |
| `genesis` | footing records | Single-hand evidence grade (`"grade": "genesis"`): a footing produced by its author alone. Accepted under `--premise-floor general` when `premises/FLOOR.json` sets `"genesis": "open"`, and refused under `"genesis": "refused"` or `--premise-floor strict`. |

Short labels such as `H4`, `R2`, or `E3` are local to the file or suite they appear in and can mean different things in different places (`H4` is an allocation-counter lemma in `grammar/H7Lexical.lean`, and a different label in JavaScript reader rows). Always read such labels alongside their enclosing file.

## Requirement manifests

Each folder that makes formal promises carries a `requirements.md` and a `requirements.json`. The complete index is in [ci/tools/REQUIREMENT-MANIFEST-INDEX.md](/ci/tools/REQUIREMENT-MANIFEST-INDEX.md).
