# Requirements: premises

This folder holds the single premise ledger ([PREMISES.json](PREMISES.json)), footing records ([footings/](footings/)), and the active floor policy ([FLOOR.json](FLOOR.json)). The two foundational toolchain requirements below are tracked in [premises/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

| Requirement ID | Plain-English Requirement | Carrier & Primary Sites |
|---|---|---|
| `premises/p-toolchain` | Lean `4.35.0` (with `lean_check` at its pinned SHA) decides every Lean proof; `cargo` builds `assure-kernel` offline with an empty `CARGO_HOME`. | `P-TOOLCHAIN`, [PREMISES.json](PREMISES.json) |
| `premises/p-rust-utf8-error` | On invalid UTF-8 bytes, Rust `1.99.1`'s `std::str::from_utf8` reports the same `valid_up_to` and `error_len` (or `None` at EOF) as CPython `3.14.8`'s UTF-8 decoder (`utf8ErrorMatches`). | `P-RUST-UTF8-ERROR`, [PREMISES.json](PREMISES.json), [K1Texts.lean](/grammar/K1Texts.lean) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
