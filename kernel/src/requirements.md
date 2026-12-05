# Requirements: kernel/src

This folder contains the Rust source modules of `assure-kernel`. The 12 documentary requirements below record the K1 encoding, hashing, base64, and strict JSON-parsing boundaries tracked in [kernel/src/requirements.json](requirements.json) and [premises/PREMISES.json](/premises/PREMISES.json). Open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

## K1 Primitive Premises (`4` requirements)

| Requirement ID | Plain-English Requirement | Carrier & Primary Sites |
|---|---|---|
| `kernel/src/p-k1-encode` | At K1 call sites under `kernel/src/k1/`, `json::canonical`, `json::ordered`, `json::py_dumps_sorted`, `sha256::hex`, and `base64::decode` match CPython 3.14.8 / FIPS 180-4 / RFC 4648 behavior (open debt: call-site completeness and pin-nesting bound). | `P-K1-ENCODE`, [PREMISES.json](/premises/PREMISES.json), [json.rs](json.rs) |
| `kernel/src/p-k1-json` | `kernel/src/json.rs` (`parse`, `parse_unique`, `ParseError::reason`, `get`, `as_str`, `truthy`, `is_node`) computes the same results as the Lean model in `grammar/K1Json.lean` and `K1Ingest`/`K1Parse`/`K1Spans`. | `P-K1-JSON`, [PREMISES.json](/premises/PREMISES.json), [json.rs](json.rs), [K1Json.lean](/grammar/K1Json.lean) |
| `kernel/src/p-k1-sha256` | `kernel/src/sha256.rs` (`digest`, `hex`) computes FIPS 180-4 SHA-256 as 64 lowercase hex digits. | `P-K1-SHA256`, [PREMISES.json](/premises/PREMISES.json), [sha256.rs](sha256.rs) |
| `kernel/src/p-k1-base64` | `kernel/src/base64.rs` (`decode`) returns exact bytes for padded standard-alphabet RFC 4648 strings and `None` for any other input. | `P-K1-BASE64`, [PREMISES.json](/premises/PREMISES.json), [base64.rs](base64.rs) |

## Strict JSON Parser Refusal Rules (`7` requirements)

| Requirement ID | Plain-English Requirement | Primary Site |
|---|---|---|
| `kernel/src/json-refuse-not-utf8` | Refuses non-UTF-8 byte inputs before parsing any JSON value. | [json.rs](json.rs) |
| `kernel/src/json-refuse-syntax` | Refuses malformed JSON syntax, including trailing non-whitespace after the single top-level value. | [json.rs](json.rs) |
| `kernel/src/json-refuse-float` | Refuses fractions, exponents, and NaN/Infinity float tokens (the K1 reader carries integers only). | [json.rs](json.rs) |
| `kernel/src/json-refuse-surrogate` | Refuses lone or invalidly paired UTF-16 surrogate escapes in JSON strings. | [json.rs](json.rs) |
| `kernel/src/json-refuse-depth` | Refuses recursion deeper than `MAX_DEPTH` (`65,536`) and declaration containers beyond `parse_unique` nesting `256`. | [json.rs](json.rs) |
| `kernel/src/json-refuse-duplicate` | In `parse_unique`, refuses duplicate object keys after reading the value; ordinary `parse` keeps first key position with last value. | [json.rs](json.rs) |
| `kernel/src/json-refuse-integer-digits` | Refuses integers with more than `4,300` digits (excluding the sign). | [json.rs](json.rs) |

## Private Pack Provenance (`1` requirement)

| Requirement ID | Plain-English Requirement | Primary Site |
|---|---|---|
| `kernel/src/claims-pack-provenance` | `kernel/src/claims.rs` accepts an optional 3-key `pack` provenance object (`origin: "private_pack"`, `pack_id`, lowercase 64-hex `pack_sha256`) on `PACK.<pack_id>.*` lines with `theorem: null`, non-empty `unproved`, and `authority: null`, copies it verbatim onto decided and `not_established` claims without altering decision logic, forbids `PACK.` on lines without `pack`, and omits `pack` on native claims. | [claims.rs](claims.rs) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
