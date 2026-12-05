# Requirements: premises/nodes

This folder holds detailed engineering notes for foundational premise models ([M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md) and [M-UTF8/NOTES.md](M-UTF8/NOTES.md)). The 16 documentary requirements below summarize the Lean model properties tracked in [premises/nodes/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

## Lean JSON Model (`M-K1-JSON`, `10` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `premises/nodes/m-k1-json-utf8-frame` | Refuses `notUtf8` if and only if the input bytes are not well-formed UTF-8. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-nesting` | Successful `parseUnique` respects the declaration container-nesting bound. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-distinct-keys` | Every successful parse yields objects with distinct keys; ordinary `parse` never refuses `duplicateKey`. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-ordered-writer` | The ordered writer preserves object key order; the canonical writer sorts entries by key. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-fuel` | Increasing reader fuel above the stated bound never changes the top-level parse result. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-canonical-roundtrip` | On `Domain` values, parsing canonical bytes returns the original value. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-canonical-injective` | Canonical encoding is injective on `Domain` values. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-ordered-roundtrip` | On `Readable maxDepth` values, parsing ordered bytes returns the original value. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-first-refusal` | The Lean reader agrees with its fuel-free first-failing-test characterization and UTF-8 frame. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |
| `premises/nodes/m-k1-json-compiled-entry` | The compiled JSON gate selects `parse` or `parseUnique`, prints ordered output on success, and exits with typed error codes on refusal. | [M-K1-JSON/NOTES.md](M-K1-JSON/NOTES.md), [K1Json.lean](/grammar/K1Json.lean) |

## Lean UTF-8 Model (`M-UTF8`, `6` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `premises/nodes/m-utf8-scalar-encoding` | Scalar encoding and K1 continuation-byte ranges define the exact same encoded character. | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |
| `premises/nodes/m-utf8-validator` | Lean UTF-8 validation returns `true` if and only if a `ByteArray` is `WellFormed`. | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |
| `premises/nodes/m-utf8-decoded-characters` | Successful `String.fromUTF8?` yields scalar characters whose encoding reproduces the exact input bytes. | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |
| `premises/nodes/m-utf8-unique-scalar-sequence` | Well-formed UTF-8 bytes determine one unique scalar list that re-encodes to them. | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |
| `premises/nodes/m-utf8-maximal-subpart-report` | The Lean error scanner accepts well-formed bytes or returns the unique maximal-subpart error (`IsReport`). | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |
| `premises/nodes/m-utf8-error-bridge` | `utf8ErrorMatches` holds if and only if the reported position and length satisfy `IsReport` for every invalid `ByteArray`. | [M-UTF8/NOTES.md](M-UTF8/NOTES.md), [K1Texts.lean](/grammar/K1Texts.lean) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
