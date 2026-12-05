# Requirements: kernel

This folder holds the deterministic Rust evaluation kernel (`assure-kernel`), its built-in profile definitions, vocabularies, sentence templates, and sample inputs. Every claim below is tracked in [kernel/requirements.json](requirements.json) (the authoritative machine-readable manifest); open debts and inherited gaps live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

## 1. K1 Ingest, Parse, Spans & Output (`24` claims)

K1 reads a repository snapshot, declaration, and parser pins into deterministic ingest rows, AST parse records, source line spans, and canonical JSON artifacts, backed by Lean models in [grammar/](/grammar/README.md).

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/k1` | Reports file rows, refusals, parsed ASTs, gaps, and span SHA-256 digests deterministically for snapshots produced by `tools/py_ast_snapshot.py` (excluding `declaration.json` from the file map); gives no reading outside its domain. | [k1/mod.rs](src/k1/mod.rs), [requirements.json](requirements.json) |
| `kernel/k1-refusal-order` | Emits ingest refusals in refusal-table slot order: declaration and digest refusals before every file refusal. | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-ingest-before-parse` | Emits every ingest refusal before every parse or parser-pin refusal. | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-parse-split` | Total parse refusals plus parse gaps equal parser-pin refusals (if any) or parse failures otherwise. | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-declared-paths` | Every declared path is drawn from the candidate source files. | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-refusal-slots` | No two refusal rules share an emission order slot. | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-listing-order` | Ingest refusals and their order do not depend on input file listing order (when paths are distinct). | [K1Spec.lean](/grammar/K1Spec.lean) |
| `kernel/k1-ingest` | Evaluates declaration, digest, and per-file ingest rules deterministically over snapshots in domain. | [k1/ingest.rs](src/k1/ingest.rs) |
| `kernel/k1-ingest-refusals` | Lean transcription of K1 ingest matches `K1Spec.ingestRefusals` on path-ordered inputs in domain. | [K1Ingest.lean](/grammar/K1Ingest.lean) |
| `kernel/k1-ingest-domain` | Lean ingest transcription returns a reading if and only if the input is in domain. | [K1Ingest.lean](/grammar/K1Ingest.lean) |
| `kernel/k1-parse` | Refuses invalid or empty parser pins up front; otherwise parses declared-root candidates and routes failures to refusals or gaps. | [k1/parse.rs](src/k1/parse.rs) |
| `kernel/k1-parse-refusals` | Lean transcription of K1 parse matches `K1Spec` parse refusals and gaps on distinct path-ordered ingest rows. | [K1Parse.lean](/grammar/K1Parse.lean) |
| `kernel/k1-parse-domain` | Lean parse transcription returns a reading if and only if the input is in domain. | [K1Parse.lean](/grammar/K1Parse.lean) |
| `kernel/k1-output` | Serializes K1 rows, refusals, gaps, and spans into the canonical output artifact. | [k1/mod.rs](src/k1/mod.rs) |
| `kernel/k1-output-artifact` | Lean transcription of K1 output matches `K1Spec` artifact bytes for identical hash and encoding functions. | [K1Output.lean](/grammar/K1Output.lean) |
| `kernel/k1-output-domain` | Lean output transcription returns a reading if and only if the input is in domain. | [K1Output.lean](/grammar/K1Output.lean) |
| `kernel/k1-spans` | Computes SHA-256 digests over CPython 3.14.8 line spans for every parsed file in domain. | [k1/spans.rs](src/k1/spans.rs) |
| `kernel/k1-spans-agree` | Lean span transcription matches `K1Spec` spans when no line number equals `i64::MIN`. | [K1Spans.lean](/grammar/K1Spans.lean) |
| `kernel/k1-spans-domain` | Lean span transcription returns a reading if and only if the tree and file are in domain. | [K1Spans.lean](/grammar/K1Spans.lean) |
| `kernel/k1-texts` | Emits exact refusal message strings for `assure.py-ast-snapshot/v1` inputs in domain. | [k1/ingest.rs](src/k1/ingest.rs), [k1/parse.rs](src/k1/parse.rs) |
| `kernel/k1-texts-agree` | Lean text-carrying transcription matches Rust refusal strings given `P-RUST-UTF8-ERROR`. | [K1Texts.lean](/grammar/K1Texts.lean) |
| `kernel/k1-texts-domain` | Lean text-carrying ingest and parse transcriptions return exactly on inputs in both domains. | [K1Texts.lean](/grammar/K1Texts.lean) |
| `kernel/k1-composed` | End-to-end K1 pipeline composes ingest, parse, spans, texts, and output deterministically. | [k1/mod.rs](src/k1/mod.rs) |
| `kernel/k1-agree` | Composed Lean K1 transcription agrees with `K1Spec` end-to-end under `P-RUST-UTF8-ERROR` and non-`i64::MIN` line numbers. | [K1Texts.lean](/grammar/K1Texts.lean) |

## 2. Closed Vocabulary (`K0-R`, `7` claims)

The core fact-kind, capability, and status enumerations are closed and mirrored between Rust JSON tables and Lean inductives.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/k0-r` | Every fact kind in [FACT-KINDS.json](vocab/FACT-KINDS.json) and capability in [CAPS.json](vocab/CAPS.json) agrees with the Lean vocabulary rows. | [vocab/](vocab/), [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-fact-kinds-closed` | `FactKind.all` in `grammar/VocabK0R.lean` lists exactly 35 elements. | [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-fact-kinds-total` | Every constructor of `FactKind` belongs to `FactKind.all`. | [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-caps-closed` | `Cap.all` in `grammar/VocabK0R.lean` lists exactly 9 elements. | [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-caps-total` | Every constructor of `Cap` belongs to `Cap.all`. | [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-caps-positive` | Every capability in `Cap.all` has `Cap.value >= 1`. | [VocabK0R.lean](/grammar/VocabK0R.lean) |
| `kernel/k0r-status-three` | `Assure.Vocab.Status` has exactly three values: `known`, `absent`, or `uncertain`. | [Vocab.lean](/grammar/Vocab.lean) |

## 3. Proposer Drafters (`G1a`, `6` claims)

Framework declaration drafters read their schema constants, word tables, pointer dialects, and repair rules as pure data.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/g1a` | Each proposer drafter's schema constants, word tables, pointer dialect, and repairs are stored as data. | [proposers/](/grammar/proposers/) |
| `kernel/g1a-pointer-escape` | Pointer token decoding reverses RFC 6901 escaping in canonical order. | [G1.lean](/grammar/G1.lean) |
| `kernel/g1a-delete-rebases` | Deleting a declaration list item removes its own entry and shifts later `sources` and `confirm` indices down by one. | [G1.lean](/grammar/G1.lean) |
| `kernel/g1a-fastapi-data` | FastAPI proposer data tables live under `grammar/proposers/fastapi/`. | [fastapi/](/grammar/proposers/fastapi/) |
| `kernel/g1a-django-data` | Django proposer data tables live under `grammar/proposers/django/`. | [django/](/grammar/proposers/django/) |
| `kernel/g1a-flask-data` | Flask proposer data tables live under `grammar/proposers/flask/`. | [flask/](/grammar/proposers/flask/) |

## 4. Envelope Modes & Replay (`G2`, `4` claims)

Envelope construction separates live builds, requirement attachment, stored replay, and machine degradation over one projection schedule.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/g2` | The envelope builder's four modes (`build`, `attach-requirements`, stored replay, degrade) run as separate recipes over one schedule. | [G2.lean](/grammar/G2.lean) |
| `kernel/g2-replay-independent` | Stored fail-on replay never reloads the live profile; two different live profiles yield the same envelope from identical stored inputs. | [G2.lean](/grammar/G2.lean) |
| `kernel/g2-replay-stored-fields` | Replay reads stored vocabulary, machines, rows, readings, profile ID, input files, words, bias, and snapshot without filling absent fields. | [G2.lean](/grammar/G2.lean) |
| `kernel/g2-degrade-preserves` | Machine degradation nulls only affected machines' readings while preserving unaffected readings and surviving registrations. | [G2.lean](/grammar/G2.lean) |

## 5. Rule Engine, Scheduling & Typed Values (`E1`, `25` claims)

The E1 evaluator loads declarative rule tables, orders rules deterministically by stratum, evaluates operators `O01`–`O14`, and enforces closed-domain certificates and typed value semantics.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/e1` | Loads profile rule rows, schedules them by stratum, and evaluates operators `O01`–`O14` over facts (admitting `O14` only when well-formed). | [eval/](src/eval/) |
| `kernel/e1-row-refused-before-eval` | Any row violating `ROW-SCHEMA.json` refuses the entire profile load before evaluation, naming the row and constraint. | [E1Sched.lean](/grammar/E1Sched.lean) |
| `kernel/e1-schedule-order` | Valid rows run in `STRATA.json` rank order, then priority, then `source_order`, with producer rows before readers within a stratum. | [E1Sched.lean](/grammar/E1Sched.lean) |
| `kernel/e1-cycle-is-load-refusal` | Cyclic dependencies among rows in a stratum refuse load (for non-served-claim loads). | [E1Sched.lean](/grammar/E1Sched.lean) |
| `kernel/e1-closure-placement-refusal` | A row requiring coverage placed in a stratum earlier than the closure stratum is refused at load time. | [E1Sched.lean](/grammar/E1Sched.lean) |
| `kernel/e1-stable-order-keeps-ties` | `STABLE_ORDER` preserves relative input order for facts with equal key tuples. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-bounded-reach-truncation-is-not-empty` | A depth-truncated `BOUNDED_REACH` walk never reports complete and keeps a non-empty frontier. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-evaluator` | Evaluates base operators over the six fixed fact fields (`id`, `kind`, `status`, `reason`, `certificate`, `producer`) deterministically. | [eval/ops.rs](src/eval/ops.rs) |
| `kernel/e1-aggregate-exact-needs-closure` | Exact `AGGREGATE` answers requiring closure (`count`, `exists false`, `all true`) require the domain closure certificate. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-choose-unique-needs-closed-domain` | `CHOOSE` emits a unique row only when backed by the domain closure certificate. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-anti-join-unknown-without-certificate` | Without a domain closure certificate, `CLOSED_ANTI_JOIN` marks every fact `uncertain`, never `absent`. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-deterministic` | Every E1 operator and gated closure operator is a pure function of its inputs. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values` | Extends E1 evaluation to typed fact values, `member`/`cmp` predicates, and user-declared operand fields. | [eval/](src/eval/) |
| `kernel/e1-values-render-injective` | Distinct values of the same declared operand type (`string`, `integer`, `boolean`, `kind`, `reference`) render to distinct strings. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-yes-within-type` | Admitted facts whose operand values pass a predicate match the operand's declared type. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-gap-null` | Gap facts admitted by the entry carry null for missing typed operands. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-known-not-null` | Known facts admitted by the entry carry non-null values for required typed operands. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-copy-is-count` | Copying an operand across valid admitted facts preserves exact multiplicity. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-get-fixed` | `Fact.getV` agrees with `Fact.get` on the six fixed fact field names. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-holds-total` | Every predicate evaluates totally to `yes`, `no`, or `unknown` on every fact. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-holds-value-operand` | Literal or `member` predicates on non-fixed operand names return `unknown` exactly when the fact's operand value is absent/null. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-cmp-int-order` | Integer `cmp` predicates compare canonical decimal integer operands by exact mathematical order. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-type-unknown` | Type predicates evaluate to `unknown` on every fact in the base value model. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-gap-test-unknown` | Value predicates on admitted gap facts evaluate to `unknown` rather than falsely deciding. | [Ops.lean](/grammar/Ops.lean) |
| `kernel/e1-values-operators-write` | `IDENTITY_JOIN` writes each output fact with left operand values followed by right operand values. | [Ops.lean](/grammar/Ops.lean) |

## 6. Grouped Decisions, Lookups & Word Folds (`35` claims)

Grouped decision rows (`decide-each`), vocabulary lookups, and obligation word folds compose per-group evidence fail-closed under group caps and missing-entry guards.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/decide-each` | Open requirement: Rust evaluator groups facts per key and evaluates ordered decision tables for each group. | [eval/](src/eval/) |
| `kernel/decide-each-decide-rows-is-firing-row` | `ORDERED_DECIDE`'s first-match search selects the first table row whose firing is not `no`. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-grouping-fixed` | Re-grouping on a key matches `GROUP_SET` under the same duplicates policy when key values are non-null. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-groups-empty-key` | An empty key yields exactly one group covering the whole relation (even over zero facts). | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-groups-no-facts` | A non-empty key with no stamp fields produces zero groups over an empty relation. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-groups-no-stamp` | Without stamp fields over a non-empty relation, groups equal `GROUP_SET`'s key partition. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-groups-stamp` | With stamp fields, each outer key group splits into one inner group per distinct stamp value. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-is-compose` | Grouped decisions without `word`/`missing` key collisions compose identically to grouping followed by per-group decision. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-known-rests-on-known` | A known grouped answer rests only on known member facts of the declared kind. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-writes-no-new-value` | Every operand written by a grouped decision comes from its admitted member facts or declared literals. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-answer-id-form` | Each grouped answer ID follows `<rule_id>:<letter>:<first_member_id>` (or empty-group suffix). | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-known-needs-expected` | A grouped answer is `known` only when every agreeing expected entry is matched. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-unmatched-names-missing` | Unmatched expected entries in a non-null key group are named explicitly in `missing`. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-over-cap` | Exceeding the group cap writes exactly one `uncertain` (`bound_exceeded`) fact instead of truncating silently. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-no-breach-from-null` | Whenever a grouped answer is `known`, no predicate of the firing row read a null operand. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-domain-figures` | Fold domain counts partition cleanly into non-no-case known, no-case known, and unknown/gap members. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-answer-carries-bound-stamp` | Every grouped answer preserves the stamp of any over-cap fact in its group. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/decide-each-bound-in-evidence` | Every group member (including any over-cap fact) is listed in the answer's evidence. | [OpsEach.lean](/grammar/OpsEach.lean) |
| `kernel/lookup-member` | Open requirement: Rust evaluator supports vocabulary-declared membership lookups keyed on values. | [eval/](src/eval/) |
| `kernel/lookup-copy-count` | Open requirement: Rust evaluator supports vocabulary-declared copy and count lookups keyed on values. | [eval/](src/eval/) |
| `kernel/words-readings` | Open requirement: Rust evaluator load reads extended `WORDS.json` reading mappings. | [eval/](src/eval/) |
| `kernel/decide-each-three-readings` | Outcome readings consist of exactly three distinct words: `holds`, `disproven`, and `not established`. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-order-table-rows-test-word-alone` | Each row generated by `orderTable` tests only the single literal predicate on `word`. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-order-table-admits` | Every table produced by `orderTable` satisfies `EachTableAdmits`. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-order-table-names-every-word` | `orderTable` rows cover every word of the order except the no-case word, preserving order. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-fold-reads-as-combine` | Past null-key and expected-entry guards, folding a known group yields the same reading as combining its words. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-fold-all-no-case` | A valid group whose known members all carry the no-case word folds to the no-case reading. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-first-row-beside-bound` | In an `orderTable` group containing an over-cap fact without `word`, only the first row can fire if matched. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-known-beside-bound-not-holds` | Under an admitted order, a group containing an over-cap fact cannot falsely decide `holds`. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-whole-given-known-beside-bound` | Whole-obligation fold stability holds when capped answers sit beside a bound fact. | [OpsFold.lean](/grammar/OpsFold.lean) |
| `kernel/decide-each-part-fold-reads` | Partial-table (`partTable`) fold reads identically to combining member words past guards. | [OpsFoldPart.lean](/grammar/OpsFoldPart.lean) |
| `kernel/decide-each-part-fold-beside-gap` | Under `partTable`, a group with a member lacking `word` is known only via the table's first row. | [OpsFoldPart.lean](/grammar/OpsFoldPart.lean) |
| `kernel/decide-each-part-no-case-only-from-known` | Under `partTable`, a no-case outcome arises only from known non-no-case-absent members. | [OpsFoldPart.lean](/grammar/OpsFoldPart.lean) |
| `kernel/decide-each-two-steps-holds-only` | Under an admitted order where no-case is not `holds`, a two-step fold reads `holds` only when all required parts hold. | [OpsFoldPart.lean](/grammar/OpsFoldPart.lean) |
| `kernel/decide-each-two-steps-all-no-case` | A two-step `partTable` fold over all-no-case known members yields no-case. | [OpsFoldPart.lean](/grammar/OpsFoldPart.lean) |

## 7. Python Snapshot Readers (`K2`, `K3`, `rfa-ctl`, `7` claims)

Static Python readers resolve re-exports, guard bindings, and direct-denial control flow fail-closed on bounded AST snapshots.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/k2` | Resolves Python module imports and re-exports deterministically from CPython 3.14.8 snapshots. | [k2/](src/k2/) |
| `kernel/k2-gap-path-depth` | `gapPath` resolves re-export chains up to 8 hops and refuses chains beyond the bound. | [K2.lean](/grammar/K2.lean) |
| `kernel/k2-module-bindings-star` | `moduleBindings` returns `none` whenever any reachable star import is present. | [K2.lean](/grammar/K2.lean) |
| `kernel/k3` | Produces deterministic guard-binding artifacts from snapshots and string-ID declarations. | [k3/](src/k3/) |
| `kernel/rfa-ctl` | Evaluates direct-denial control-flow properties for each Python file in a snapshot. | [rfa_ctl/](src/rfa_ctl/) |
| `kernel/rfa-ctl-no-finally-rule` | Not established yet: direct-denial Lean model returns `false` on a `try` with non-empty `finally` (no Lean file landed yet). | [requirements.json](requirements.json) |
| `kernel/rfa-ctl-handlers-end-raise` | Not established yet: direct-denial Lean model returns `false` when an exception handler fails to terminate in `raise` (no Lean file landed yet). | [requirements.json](requirements.json) |

## 8. Declaration Schema Validation (`decl-check`, `8` claims)

The declaration validator runs declarative schema rows against JSON declarations and returns a unique, bounded, totally ordered refusal list.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/decl-check-sound` | Every emitted refusal comes from a real keyword hit of some row in the schema list. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-complete` | Every reachable keyword hit of every schema row produces a refusal. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-nil-iff` | Returns zero refusals if and only if no schema row hits anywhere in the declaration. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-sorted` | Emits refusals in the deterministic order of `ordered`. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-copy-bounded` | Member-name copies in refusals are capped at 64 UTF-8 bytes. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-order-total` | `refusalLe` is a total order over all emitted refusal records. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-order-antisymm` | `refusalLe` is antisymmetric on well-formed rows and unique-key declarations. | [DeclCheck.lean](/grammar/DeclCheck.lean) |
| `kernel/decl-check-one-order` | Well-formed schema rows over unique-key declarations yield one unique sorted refusal list. | [DeclCheck.lean](/grammar/DeclCheck.lean) |

## 9. Sequence Reader & Claims Footing Rules (`6` claims)

The claims writer enforces premise coverage, lapse detection, genesis labelling, and premise floors before emitting `holds` or `disproven`.

| Claim ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `kernel/sequence` | Opens `part-000000.json` sequentially without directory listing, bounded by caps and pins files. | [sequence/](src/sequence/) |
| `kernel/claims-premise-inside-footing` | Emits `holds` or `disproven` only when every listed premise is covered by its footing for the target release. | [claims.rs](src/claims.rs) |
| `kernel/claims-footing-lapses` | Refuses `holds` or `disproven` whenever any pinned `under` item's bytes or digest changed since footing. | [claims.rs](src/claims.rs) |
| `kernel/claims-unfooted-not-established` | Any obligation turned by release slot, `under` item, or footing rule emits `not_established` with reason and work. | [claims.rs](src/claims.rs) |
| `kernel/claims-genesis-label` | Any `holds` or `disproven` resting on a `meets-genesis` premise carries the genesis-grade label and raise work up front. | [claims.rs](src/claims.rs) |
| `kernel/claims-premises-meet-floor` | Emits `holds` or `disproven` only when every listed premise meets the active premise floor (`general` or `strict`). | [claims.rs](src/claims.rs) |
