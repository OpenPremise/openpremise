# Requirements: grammar

This folder holds the Lean 4.35.0 specifications, operator models, vocabulary definitions, and proofs backing `assure-kernel`. The 43 documentary requirements below summarize the model theorems and transcription premises tracked in [grammar/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

## 1. K1 Ingest, Parse, Spans, Texts & Output (`18` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `grammar/k1-refusal-order` | Ingest refusals are emitted in refusal-table slot order (declaration and digest refusals before file refusals). | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-ingest-before-parse` | Every ingest refusal precedes every parse or parser-pin refusal in emission order. | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-parse-split` | Parse refusals plus parse gaps equal parser-pin refusals (when present) or parse failures otherwise. | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-declared-paths` | Every declared path is a member of the candidate source files. | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-refusal-slots` | No two refusal rules share an emission order slot. | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-listing-order` | Ingest refusals and their order are invariant to input file listing order (for distinct paths). | [K1Spec.lean](K1Spec.lean) |
| `grammar/k1-ingest-refusals` | Lean K1 ingest transcription returns `K1Spec.ingestRefusals` on path-ordered inputs in domain. | [K1Ingest.lean](K1Ingest.lean) |
| `grammar/k1-ingest-domain` | Lean K1 ingest transcription returns a reading if and only if the input is in domain. | [K1Ingest.lean](K1Ingest.lean) |
| `grammar/k1-parse-refusals` | Lean K1 parse transcription matches `K1Spec` parse refusals and gaps on distinct path-ordered rows. | [K1Parse.lean](K1Parse.lean) |
| `grammar/k1-parse-domain` | Lean K1 parse transcription returns a reading if and only if the input is in domain. | [K1Parse.lean](K1Parse.lean) |
| `grammar/k1-output-artifact` | Lean K1 output transcription matches `K1Spec` artifact bytes under identical hash and encoding functions. | [K1Output.lean](K1Output.lean) |
| `grammar/k1-output-domain` | Lean K1 output transcription returns a reading if and only if the input is in domain. | [K1Output.lean](K1Output.lean) |
| `grammar/k1-spans-agree` | Lean K1 span transcription agrees with `K1Spec` spans when no line number equals `i64::MIN`. | [K1Spans.lean](K1Spans.lean) |
| `grammar/k1-spans-domain` | Lean K1 span transcription returns a reading if and only if the tree and file are in domain. | [K1Spans.lean](K1Spans.lean) |
| `grammar/k1-texts-agree` | Lean text-carrying transcription agrees with Rust refusal strings under `P-RUST-UTF8-ERROR`. | [K1Texts.lean](K1Texts.lean) |
| `grammar/k1-texts-domain` | Lean text-carrying ingest and parse transcriptions return exactly on inputs in both domains. | [K1Texts.lean](K1Texts.lean) |
| `grammar/k1-agree` | End-to-end Lean K1 transcription agrees with `K1Spec` under `P-RUST-UTF8-ERROR` and non-`i64::MIN` lines. | [K1Texts.lean](K1Texts.lean) |
| `grammar/p-py-text-semantics` | Premise: `K1Spec.splitLines`, `pySlice`, and string ordering match CPython `3.14.8` semantics (`P-PY-TEXT-SEMANTICS`). | [PREMISES.json](/premises/PREMISES.json), [PyText.lean](PyText.lean) |

## 2. Closed Vocabulary (`K0-R`, `6` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `grammar/k0r-fact-kinds-closed` | `FactKind.all` contains exactly 35 elements. | [VocabK0R.lean](VocabK0R.lean) |
| `grammar/k0r-fact-kinds-total` | Every constructor of `FactKind` is in `FactKind.all`. | [VocabK0R.lean](VocabK0R.lean) |
| `grammar/k0r-caps-closed` | `Cap.all` contains exactly 9 elements. | [VocabK0R.lean](VocabK0R.lean) |
| `grammar/k0r-caps-total` | Every constructor of `Cap` is in `Cap.all`. | [VocabK0R.lean](VocabK0R.lean) |
| `grammar/k0r-caps-positive` | Every capability in `Cap.all` has `Cap.value >= 1`. | [VocabK0R.lean](VocabK0R.lean) |
| `grammar/k0r-status-three` | `Assure.Vocab.Status` has exactly three values: `known`, `absent`, and `uncertain`. | [Vocab.lean](Vocab.lean) |

## 3. Proposer Pointers & E1 Operators (`8` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `grammar/g1a-pointer-escape` | Decoding a JSON pointer token reverses RFC 6901 escaping in canonical order. | [G1.lean](G1.lean) |
| `grammar/g1a-delete-rebases` | Deleting a declaration list item removes its own entry and shifts later `sources`/`confirm` indices down by one. | [G1.lean](G1.lean) |
| `grammar/e1-stable-order-keeps-ties` | `STABLE_ORDER` preserves relative input order for equal key tuples. | [Ops.lean](Ops.lean) |
| `grammar/e1-bounded-reach-truncation-is-not-empty` | A depth-truncated `BOUNDED_REACH` walk never reports complete and keeps a non-empty frontier. | [Ops.lean](Ops.lean) |
| `grammar/e1-aggregate-exact-needs-closure` | Exact `AGGREGATE` answers requiring closure (`count`, `exists false`, `all true`) require a closure certificate. | [Ops.lean](Ops.lean) |
| `grammar/e1-choose-unique-needs-closed-domain` | `CHOOSE` emits a unique row only with a domain closure certificate. | [Ops.lean](Ops.lean) |
| `grammar/e1-anti-join-unknown-without-certificate` | Without a closure certificate, `CLOSED_ANTI_JOIN` marks every fact `uncertain`, never `absent`. | [Ops.lean](Ops.lean) |
| `grammar/e1-deterministic` | Every E1 operator and gated closure operator is a deterministic function of its inputs. | [Ops.lean](Ops.lean) |

## 4. Envelope Modes, Replay & Projection Schedule (`G2`, `11` requirements)

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `grammar/g2-replay-independent` | Stored fail-on replay never reloads the live profile; two different live profiles yield the same envelope from identical stored inputs. | [G2.lean](G2.lean) |
| `grammar/g2-replay-stored-fields` | Replay reads stored vocabulary, machines, rows, readings, profile ID, inputs, words, bias, and snapshot without filling absent fields. | [G2.lean](G2.lean) |
| `grammar/g2-degrade-preserves` | Machine degradation nulls only affected machines' readings while preserving unaffected readings and surviving registrations. | [G2.lean](G2.lean) |
| `grammar/g2-p-g2-oldcore-modes` | Transcription premise pinning the reference envelope builder's `build` and mode boundaries (`P-G2-OLDCORE-MODES`). | [PREMISES.json](/premises/PREMISES.json), [G2/MODES.json](G2/MODES.json) |
| `grammar/g2-p-g2-replay-stored` | Transcription premise pinning stored-envelope replay isolation (`P-G2-REPLAY-STORED`). | [PREMISES.json](/premises/PREMISES.json), [G2.lean](G2.lean) |
| `grammar/g2-p-g2-degrade-preserves` | Transcription premise pinning machine-degradation isolation (`P-G2-DEGRADE-PRESERVES`). | [PREMISES.json](/premises/PREMISES.json), [G2.lean](G2.lean) |
| `grammar/g2-mode-build` | The `build` recipe reads `live_profile`, runs its `own_steps` and projections, and mutates only its declared dirty fields. | [G2/MODES.json](G2/MODES.json), [G2Env.lean](G2Env.lean) |
| `grammar/g2-mode-attach-requirements` | The `attach_requirements` recipe reads `stored_envelope`, runs its steps and projections, and mutates only its declared dirty fields. | [G2/MODES.json](G2/MODES.json), [G2Env.lean](G2Env.lean) |
| `grammar/g2-mode-replay` | The `replay` recipe reads `stored_envelope`, runs its steps and projections, and mutates only its declared dirty fields. | [G2/MODES.json](G2/MODES.json), [G2Env.lean](G2Env.lean) |
| `grammar/g2-mode-degrade` | The `degrade` recipe reads `stored_envelope`, runs its steps and projections, and mutates only its declared dirty fields. | [G2/MODES.json](G2/MODES.json), [G2Env.lean](G2Env.lean) |
| `grammar/g2-projection-schedule` | All 22 projections execute in `SCHEDULE.json` order with declared reads/writes; each mode selects from that schedule. | [G2/SCHEDULE.json](G2/SCHEDULE.json), [G2Env.lean](G2Env.lean) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
