---
name: decompile-tests
description: Convert eligible access-control and configuration property tests into plain OpenPremise requirement sentences, map them to built-in obligations or private .oppack rules with witnesses and Proof.lean, and preserve non-expressible runtime tests honestly.
---

# Decompile eligible tests into OpenPremise rules

A test suite mixes structural properties (who may reach a route, which database or transport settings must hold) with runtime behaviour (timing, UI rendering, stateful workflows). This skill scans a suite, reports the pre-spend count of eligible property tests, converts only those expressible properties into OpenPremise rules and witnesses, and keeps every runtime-only test alongside them — never promising to replace an entire test suite.

## 1. Scan and inventory the suite

1. Read test files, fixtures, and parameter tables; record each test ID and file location.
2. Split compound assertions into single-property candidates (one subject, one observable property).
3. Count eligible structural/access/configuration properties versus runtime-only or external-premise items before starting rule generation.

| Source test | Candidate sentence or exclusion | Bucket | Facts / operands | Obligation or pack | Witnesses |
|---|---|---|---|---|---|

## 2. Classify each candidate

| Bucket | When it applies | Next step |
|---|---|---|
| Eligible system property | The assertion states a structural, access-control, or configuration property this repository must satisfy. | Write one plain sentence and map it to a profile obligation or private pack. |
| External premise | The assertion relies on behaviour of a pinned library, runtime, server, or tool. | Use [add-a-premise](/.github/skills/add-a-premise/SKILL.md). Repository assumptions belong in `CLAIMS-TABLE.json` `assumed_shapes`, never the premise ledger. |
| Runtime-only or non-expressible | The assertion depends on timing, scheduling, rendered pixels, ambient process state, or another observation the current fact model lacks. | Keep the runtime test as-is, record the missing observation, and do not invent a tautological rule. |

For each eligible sentence, write the single concrete input row that disproves it. If no concrete counterexample exists, refine the sentence or keep it as a runtime-only test.

## 3. Reuse built-in profiles before emitting a private pack

Print the pinned profile catalog (or read `PROFILES.json` from a sealed release kit):

```sh
python3.14 -I -B tools/oppack.py profiles --repo .
```

1. **Ruled built-in obligation:** reuse it whenever its rule, fact kinds, operands, and falsifier match.
2. **Named, unruled obligation (`answer_rule: null`):** use [add-a-rule](/.github/skills/add-a-rule/SKILL.md) only when extending the built-in profile directly.
3. **No built-in rule fits:** emit a private `<slug>.oppack` directory following [build-a-pack](/.github/skills/build-a-pack/SKILL.md) with isolated private identifiers (`obligation_id: PACK.<slug>.<id>`, `rule_id: pack.<slug>.<rule>`, `answer_kind: <prefix>.pack_<slug_underscored>_<name>`, `group: pack-<slug>`), `theorem: null`, non-empty `unproved`, and `authority: null`.

## 4. Write positive and negative witnesses

Create both polarities for every expressible property:

| Witness | Required content | Expected outcome |
|---|---|---|
| Positive | Minimal concrete input bundle satisfying the property (with pinned kit premise IDs). | `holds` (subject to target floor and assumptions). |
| Negative | Concrete input bundle violating the property, derived from the operands. | `disproven`. |

Set `formal: "none yet"` on every witness. A source test passing at runtime does not establish a formal theorem.

## 5. Validate Proof.lean and lay against a sealed release kit

Generate `Proof.lean` directly from the pack's `CLAIMS.json` (`rules`), `KINDS.json`, and `WORDS.json` via `tools/profile_rules_lean.py` (never hand-edit it), then set `PACK_DIR` to the pack, `LEAN_LIB` to its compiled Lean library, `KIT_DIR` to the sealed kit, and `PROFILE` to the profile name. Run from the checkout root.

```sh
work="$(mktemp -d)"
python3.14 -I -B tools/oppack.py lean-check --pack "${PACK_DIR:?set PACK_DIR}" --lean-lib "${LEAN_LIB:?set LEAN_LIB}" --out "$work/report.json"
python3.14 -I -B tools/oppack.py lay-kit --kit "${KIT_DIR:?set KIT_DIR}" --profile "${PROFILE:?set PROFILE}" --served yes --pack-dir "$PACK_DIR" --out "$work/pinned" --seal "$work/seal.json"
```

For each witness, run its `check` arguments with the native kernel, passing the laid folder to `--pinned`, a fresh output path and its specified input files. Stop at the first refusal and preserve every command's output.

## Formal boundary

`tools/oppack.py lean-check` establishes Lean 4.35.0 `-DwarningAsError=true` compilation with standard axioms only (`propext`, `Classical.choice`, `Quot.sound`) and exact byte equality between `Proof.lean` and the pack's rule table. It does **not** establish that the rule captures natural-language intent or runtime equivalence between the test, the implementation, and the model. Keep `formal: "none yet"` on witnesses until a qualified theorem connects the claim to the model.

## Done looks like

- A pre-spend scan summary (eligible property tests, external premises, and retained runtime-only tests).
- One-sentence functional properties with concrete falsifiers and reused or private `PACK.<slug>.*` mappings.
- Positive and negative witnesses with truthful `formal: "none yet"` status.
- Generated `Proof.lean`, `lean-check` report, `lay-kit` pinned folder and seal, and `assure-kernel check --pinned` output.
