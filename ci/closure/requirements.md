# Requirements: ci/closure

This folder holds the K1 premise-closure configuration (`CLOSURES.json`) tying `kernel/k1` to its exact Rust crate root and module tree. The documentary requirement below is tracked in [ci/closure/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

| Requirement ID | Plain-English Requirement | Primary Files |
|---|---|---|
| `ci/closure/k1-boundary-row` | Binds the `kernel/k1` closure gate to code directory `kernel/src/k1`, crate root `kernel/src/main.rs`, and crate directory `kernel`. | [CLOSURES.json](CLOSURES.json), [premise_closure.py](/ci/tools/premise_closure.py) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
