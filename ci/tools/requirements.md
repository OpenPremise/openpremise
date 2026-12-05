# Requirements: ci/tools

This folder holds the repository's CI gate scripts — premise closure, tree validation, specification runner, contribution admission, public-wording inspection, and declaration-row validation. The 12 documentary requirements below are tracked in [ci/tools/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](GAPS.md).

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `ci/tools/p-k1-no-outside-impl` | Premise: no module in `kernel/src/main.rs` or `kernel/src/lib.rs` outside `kernel/src/k1/` adds a method or trait impl to a K1 type (`P-K1-NO-OUTSIDE-IMPL`). | [PREMISES.json](/premises/PREMISES.json), [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-root-missing` | Refuses any closure root that names no claim in the head manifests. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-code-unpinned` | Refuses when no reachable git-tree premise pins the exact K1 code directory. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-wide-pin` | Refuses any reachable git-tree premise that pins a strict ancestor of the K1 code directory. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-crate-path` | Refuses unpinned or unclassifiable crate paths, `extern crate` routes, and unsupported macro routes. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-mod` | Refuses unresolved or ambiguous modules and disallowed `#[path]` / dynamic module attributes. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-include` | Refuses source-emitting `include!` and unpinned `include_str!`/`include_bytes!` outside macro definitions. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-root-macro` | Refuses crate-root macro definitions and `macro_use` attributes that could inject code into K1. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-impl` | Refuses outside `impl` headers unless established to target a permitted same-scope local type. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-cargo` | Refuses disallowed Cargo dependency, build-script, workspace, target-path, or configuration routes. | [premise_closure.py](premise_closure.py) |
| `ci/tools/closure-setup` | Refuses malformed or over-nested manifests/TOML, repeated/unknown `CLOSURES` keys, symlinks, non-UTF-8 files, lexical faults, or invalid `--out` targets. | [premise_closure.py](premise_closure.py) |
| `ci/tools/declaration-rows-check` | Any declaration rows file passing `declaration_rows_check.py` (exit `0`) violates none of the validator's named rules. | [declaration_rows_check.py](declaration_rows_check.py) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
