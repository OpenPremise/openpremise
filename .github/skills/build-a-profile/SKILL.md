---
name: build-a-profile
description: Build a new OpenPremise profile as pure data for a system the kernel has no built-in profile for: fact types, an external collector, rule rows, vocabulary words, and a claims table evaluated with `assure-kernel eval` and `assure-kernel claims`. Use when you want deterministic evaluation of a custom system or framework without modifying Rust code.
---

# Build a profile of your own

A profile does not need to be compiled into the Rust kernel. `assure-kernel eval` accepts a facts document from any collector in any language, and `assure-kernel claims` produces the verdict. A complete standalone profile is five JSON files plus a collector. Start from the working example in [kernel/samples/own-profile/](/kernel/samples/own-profile/).

## Steps

1. **Write the requirement and two test cases first.** Express the requirement as one plain sentence, then write two synthetic inputs: one where it holds and one where it is disproven.

2. **Declare input fact types (`KINDS.facts.json`).** Define one kind per input row type under a short custom prefix. Each operand specifies `name`, `type`, whether it may be `null`, and `sort` (`identity` to uniquely identify the row, or `value` for the observed property).

3. **Write the collector.** Read your target system and emit a JSON list of facts, each shaped as `{"certificate": null, "evidence": [], "id", "kind", "producer", "reason": null, "status": "known", "values"}`. Compute `id` as `<kind>:<sha256 of compact JSON list of identity operand values>` (keeping length within your vocabulary file's `max_id_length`). Record unread values as `null` and make no compliance decisions in the collector.

4. **Declare answer types (`KINDS.answers.json`).** Define one answer kind for per-row evaluations and one for the folded obligation result, each declaring a `word` operand with its allowed vocabulary values.

5. **Write rule rows (`RULES.json`).** Add one rule row per input fact kind (evaluating table rows in `rank` order) and one fold row combining row answers into the obligation outcome (`expects` must list every feeding rule and its full stamp). Follow the two rows in the sample profile.

6. **Write `WORDS.json` and `CLAIMS-TABLE.json`.** Each `CLAIMS-TABLE.json` line names one obligation, its `answer_kind`, `answer_rule`, required `premise_ids`, `release` slot (`null` until release-scoped), `theorem` (`null` until proved), non-empty `unproved` list (`{what, work}`, printable ASCII), and `work`. Table-level fields include `under`, `no_case`, and `stated`. Copy the sample's exact schema: malformed tables are refused. Any line whose `disproven` rests on no premise must explain why in `disproven_rests_on_nothing` (an empty string is refused with `claims: refused: table_malformed`).

   If your reader encounters code shapes it does not inspect directly, `CLAIMS-TABLE.json` may declare an optional `assumed_shapes` object:
   - Outer `kind`: the input fact kind carrying `shape`, `path`, `line`, and `on`.
   - `classes`: unique definitions, each with `class`, inner `kind` (`subject` for code the claim is about, or `surroundings` for other code that could change the answer), non-empty `shapes`, plain `sentence`, and `closer` in `On Enterprise: ...` form (no duplicate class, sentence, closer, or shape across classes).
   - Never add `holds_on_assumed_interpreter`, `disproven_on_assumed_interpreter`, `holds_on_assumed_code`, or `disproven_on_assumed_code` to `WORDS.json` — `assure-kernel claims` emits those qualified words automatically.
   - Always resolve any contradiction your reader can see directly before emitting an assumption. Under `--premise-floor general`, an otherwise supported decision gets its qualified word; under `--premise-floor strict`, code alone gives `assumed_code_not_read`, while an unstated interpreter release with code items gives `interpreter_not_stated` (keeping the `On Enterprise: ...` actions on each code item).

7. **Run the pipeline** (collect -> footings print -> `eval` -> `claims` -> read verdict), following `kernel/samples/own-profile/run.sh`:

   ```sh
   sh kernel/samples/own-profile/run.sh all-tls out-a
   ```

8. **Inspect both cases** with `tools/read_verdict.py`. Confirm the positive case returns `holds`, the negative case returns `disproven`, and both trace down to the deciding input fact. If your table declares `assumed_shapes`, test an assumed-shape case at both `--premise-floor general` (`holds_on_assumed_code` / `disproven_on_assumed_code` with `Code assumptions:`, `Locations:`, and `On Enterprise: ...`) and `--premise-floor strict` (`not_established`, `Code assumptions (not admitted):`, and `reason: assumed_code_not_read`).

## Handling refusals

Every refusal prints its reason and the offending field or row on standard error, writing no output files. Fix the reported schema or vocabulary mismatch and re-run.

## Done looks like

Both synthetic cases match the outcomes you wrote first, the derivation chain reaches the deciding fact, and repeated runs produce byte-identical outputs.

## What remains to graduate the profile

- **Premises.** State every assumption about an external library, runtime, or server as a ledger premise (see the `add-a-premise` skill) and cite its ID in `CLAIMS-TABLE.json`. (Repository code assumptions under `assumed_shapes` belong to the target repository, never to `premises/PREMISES.json`.)
- **Collector accuracy.** Nothing in the kernel validates that an external collector accurately read your target system. Disclose that limit in `unproved` until the collector itself is independently validated.
- **Lean formalisation.** Add Lean definitions for each kind and prove the rule's statement so verdicts can graduate from `basis: "judgement"` to replayable theorems.
