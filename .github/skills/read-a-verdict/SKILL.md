---
name: read-a-verdict
description: Read the documents written by `assure-kernel check`, explain each claim's outcome word alongside its premises and derivation chain, and state the exact work needed to turn `not_established` into a decided outcome. Use after an evaluation finishes or when someone asks why a requirement holds, is disproven, or is not established.
---

# Read a verdict

## When to use

An evaluation has written `claims.json`, `answer.json`, `facts.json`, and `names.json` to an output folder, and you want a clear summary of what was decided and what to do next.

## Steps

1. Print the full summary:

   ```sh
   python3.14 -I -B tools/read_verdict.py --out OUT
   ```

2. Inspect any single obligation with its complete derivation chain (even when undecided):

   ```sh
   python3.14 -I -B tools/read_verdict.py --out OUT --claim SU-1
   ```

3. Report every claim using its exact outcome word. Never soften or strengthen a word, and never flatten an assumption-qualified word into plain `holds` or plain `disproven`:

   - **`holds`**: State `basis`. When `basis` is `judgement`, read out the `unproved` list so the reader knows no Lean theorem is bound yet. Then name every premise it rests on, each footing's kind and covered releases, and the key limits of what the footing does not establish. Whenever a premise prints a `label:` line (for example a genesis-grade footing), state that label first and verbatim — a `holds` is only as strong as its weakest footing, so identify the weakest one explicitly.
   - **`holds_on_assumed_interpreter`** or **`holds_on_assumed_code`**: Read the `assumed:` and/or `Code assumptions:` sections first, before `basis` and premises. Under `Code assumptions:`, `subject` items (the code the claim is about) appear before `surroundings` items (other code that could change the answer); report each item's `What this answer assumes`, `Why this assumption is listed`, `Locations` (`File ..., Line ...`), and its `On Enterprise: ...` action. When both an interpreter assumption and a code assumption apply, the claim carries the interpreter-qualified word and displays `Code assumptions:` directly beneath `assumed:`. Then report `basis`, `unproved`, premises, and footings as for `holds`, noting that repository assumptions are not library premises.
   - **`disproven`**: Read the `decided by` lines directly beneath the claim and point to the corresponding input row — that is what to fix or declare. If the line reads `decided by: not named in these documents`, follow `rests on` down to the fact carrying `fails`.
   - **`disproven_on_assumed_interpreter`** or **`disproven_on_assumed_code`**: Read `assumed:` and/or `Code assumptions:` (assumption text, reason listed, locations, and `On Enterprise: ...` action) first, then report `decided by` as for `disproven`.
   - **`not_established`**: Read `reason` and `work`. If any unresolved code assumptions appear under `Code assumptions (not admitted):`, report each item's location and `On Enterprise: ...` action too (an unstated interpreter release asks for the release in top-level `work` while each code item carries its own action).

4. Act on `not_established`:

   | `reason` | Meaning | Next step (`work`) |
   |---|---|---|
   | `premise_unfooted` | The rule reached a decision, but a required premise lacks a footing for the target release or sits below the requested floor (for example, a genesis footing under `--premise-floor strict`). | Add a footing meeting the requested floor and release for that ledger premise (`contributed/<ID>/` in `add-a-premise` admits only brand-new library premises not yet in `premises/PREMISES.json`, and its ledger-writing step is not built yet). |
   | `assumed_code_not_read` | The claim depends on a code assumption not admitted by the active floor (Enterprise / `--premise-floor strict`; omitting `--premise-floor` defaults to `general`). | Follow each code item's `On Enterprise: ...` action, or run locally with `--premise-floor general` to inspect the conditional result where supported. |
   | `interpreter_not_stated` (or `interpreter_form_not_read`, `interpreter_files_not_looked_at`, `interpreter_files_disagree`, `interpreter_set_excludes_read_releases`) | No pinned interpreter release was stated and either the active floor (`--premise-floor strict`) or repository files did not permit assuming one. | Declare `interpreter_release` in `declaration.json` or resolve the file issue named in `work`. If `Code assumptions (not admitted):` items appear, follow each item's `On Enterprise: ...` action too. |
   | `answer_word` | The rule ran and returned a non-deciding word (`answer_word` names it). | Run with `--claim ID` to trace the originating fact. `representation` usually means a missing input field (such as release info: pass `--side-file` and include `major` in `declaration.json`). |
   | `unit_not_built` | The profile has no rule for this obligation yet. | Add a rule using the `add-a-rule` skill. |

5. State clearly what was not evaluated. Every obligation in the profile's claims table is listed; unruled obligations provide zero evidence of compliance or failure.

## Done looks like

A concise report containing: the active premise floor; separate counts per outcome word (plus the overlapping `assumed_code` count); for each decided claim, its exact word, any repository assumptions (`assumed:` / `Code assumptions:` with locations and `On Enterprise: ...` actions), premises, and footings; for each undecided claim, its `reason`, `work`, and any unadmitted assumptions; and the SHA-256 digests from `names.json` so anyone can reproduce the run.

## Today's reach

One sample-shipped profile (`pg-declared`) defines `40` obligations: `27` with a rule and `13` without. On its two collector-written samples, `3` obligations decide when `--premise-floor` is omitted or set to `general` (`SU-1` holds on `collected/administrators-only` and is disproven on `collected/extra-superuser`; `SU-2` and `SU-3` hold on both), `0` decide at `--premise-floor strict`, and `0` decide on the two hand-written samples. Of the `37` `not_established` claims on the collected samples, `13` return `unit_not_built` and `24` have rules that stay undecided on those samples' inputs.
