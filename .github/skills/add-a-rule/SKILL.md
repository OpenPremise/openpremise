---
name: add-a-rule
description: Add one rule row to an existing OpenPremise profile so it derives a new answer from facts the profile already produces, along with the vocabulary declarations and synthetic test cases. Use when an obligation is named but undecided, or an evaluation rule is missing, and the required input facts already exist.
---

# Add a rule row and its cases to a profile

A rule is pure data: one row inside a profile group's `RULES.json`. It reads facts of declared kinds and emits an answer of a declared kind with zero Rust code changes. Use `kernel/profiles/pg-declared/superuser/` as the worked example.

## Before you start

- Confirm the profile already produces the input facts you need (see the `state-requirements` skill, step 3). If not, you need a new fact kind and maker first.
- Write your synthetic test cases before writing the rule: one input that should fail/trigger the rule and one that should pass. Use synthetic inputs only.
- Format every group JSON file with `json.dumps(doc, indent=1) + "\n"`, except `CLAIMS-TABLE.json`, which uses `indent=2`. Verify that re-writing an unchanged file reproduces identical bytes before making edits.

## Steps

1. **Copy the nearest existing row.** In `RULES.json`, find a row that reads the same fact kind and emits the same answer kind. Append a copy to the list with a new `rule_id` and a `source_order` one greater than the current maximum.

2. **Define the decision table.** In `parameters.table.rows`, rows execute in `rank` order: each row's `when` list matches fact operands and assigns `reason_ref` as the emitted word. The final fallback row has an empty `when` list.

3. **Assign a unique stamp.** `parameters.stamp.entries` writes literal fields (such as a `check` name) that distinguish your answer from sibling rules. Pick a new literal value.

4. **Declare the new literal in two places.** Add it to the operand's `words` list in `KINDS.answers.json`, and add it to the same kind's `stamp` literals in `WORDS.json`. Any undeclared word is refused. Never add assumption-qualified claim words (`holds_on_assumed_interpreter`, `disproven_on_assumed_interpreter`, `holds_on_assumed_code`, `disproven_on_assumed_code`) to `WORDS.json` — `assure-kernel claims` emits those automatically.

5. **Update the fold rule.** If a fold rule aggregates your answer kind, add your new rule and its complete stamp to `parameters.expects` in rule-set order. Skipping this causes an explicit kernel refusal:
   `refused: row N (...), column parameters: the expected list is not every row that emits the relation's kind, each with its whole stamp, in the rule set's order`.

6. **Refresh the manifest and lay the pinned folder.**

   ```sh
   rm kernel/profiles/pg-declared/PROFILE.json
   python3.14 -I -B tools/profile_folder.py manifest --repo "$PWD" --profile pg-declared \
       --out "$PWD/kernel/profiles/pg-declared/PROFILE.json"
   rm -rf pinned
   python3.14 -I -B tools/profile_folder.py lay --repo "$PWD" --profile pg-declared --served yes --out "$PWD/pinned"
   ```

7. **Run both your new cases and existing samples.** Confirm every existing sample preserves its previous verdict unless your new rule intentionally changes it and you can explain why:

   ```sh
   mkdir out
   target/release/assure-kernel check --profile pg-declared --snapshot CASE/snapshot.json \
       --declaration CASE/declaration.json --side-file CASE/sidecar.json --pinned pinned --out out/claims.json
   python3.14 -I -B tools/read_verdict.py --out out --claim SU-1
   ```

8. **Save your test cases** alongside existing samples in `kernel/samples/<profile>/` and document each case's expected verdict in that folder's `README.md`.

## Wiring a newly decided obligation

A rule feeding an existing fold updates that obligation immediately. To wire an unruled obligation, populate `answer_kind`, `answer_rule`, and required `premise_ids` (each with a footing meeting the floor) on its line in `CLAIMS-TABLE.json`.

If a profile emits code-assumption shape words for patterns the reader does not inspect directly (note: any direct contradiction the reader can see must run first and withhold or fail rather than becoming an assumption), emit only shape words declared in `CLAIMS-TABLE.json` `assumed_shapes` (where each class defines `kind` — `subject` or `surroundings` — its plain sentence, and its `On Enterprise: ...` closer). On Free and Pro (`--premise-floor general`), a bearing shape fact turns an otherwise supported decision into `holds_on_assumed_code` or `disproven_on_assumed_code` (or accompanies an interpreter-assumed word) with `subject` items before `surroundings`, locations, and `On Enterprise: ...` actions attached. Under `--premise-floor strict`, code alone yields `not_established` (`reason: assumed_code_not_read`, with code actions in `work`), while an unstated interpreter release takes precedence (`reason: interpreter_not_stated`, with `work` asking for the release and each code item carrying its own `On Enterprise: ...` action).

## Done looks like

The kernel loads the updated rule set cleanly, your negative and positive cases match the verdicts written beforehand, existing samples stay unchanged, and the diff contains only the rule row, two vocabulary entries, updated fold `expects`, refreshed manifest, and test cases.

## What this does not establish

The kernel validates rule syntax and vocabulary only — not whether the rule faithfully captures the plain-English requirement. Human review and a matching Lean statement are required for that.
