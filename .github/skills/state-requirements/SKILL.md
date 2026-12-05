---
name: state-requirements
description: Turn what a team wants to guarantee about a system into plain requirement sentences an OpenPremise profile can evaluate, mapping each sentence to the input facts it needs and whether a rule exists today. Use before running an evaluation or when asked what OpenPremise can evaluate for a codebase or deployment.
---

# State requirements the engine can evaluate

An OpenPremise requirement is one plain sentence a reviewer can agree or disagree with without reading source code, evaluating to `holds`, `not_established`, or `disproven`. Under `--premise-floor general`, eligible decisions may return an assumption-qualified word naming an interpreter assumption (release and file evidence) and/or code assumptions (locations and `On Enterprise: ...` actions). Under `--premise-floor strict`, any claim requiring an assumption returns `not_established` with its reason, work, and code-item actions. What your system does is a requirement to establish; what an external library, server, or tool does is a pinned **premise** (repository assumptions never enter the premise ledger).

## Steps

1. **Write one plain sentence per requirement.** One subject, one property, no compound "and" clauses. Good: "Every role holding the superuser attribute is a declared administrator." Too broad: "The database is secure."

2. **Inspect the obligations a profile already defines:**

   ```sh
   python3.14 -I -B -c "
   import json
   t = json.load(open('kernel/profiles/pg-declared/CLAIMS-TABLE.json'))
   for line in t['lines']:
       print(line['obligation_id'], 'rule:', line['answer_rule'], 'premises:', len(line['premise_ids']))"
   ```

   An obligation with `rule: None` is named in the profile but not yet ruled.

3. **List the input facts the profile extracts:**

   ```sh
   python3.14 -I -B -c "
   import json
   k = json.load(open('kernel/profiles/pg-declared/superuser/KINDS.maker.json'))
   for kind in k['kinds']:
       print(kind['id'], [o['name'] for o in kind['operands']])"
   ```

   Each fact kind represents one input row type, and its operands are everything a rule can read from it.

4. **Classify each requirement sentence into one of four buckets:**

   | Category | When it applies | Next step |
   |---|---|---|
   | Has a rule | The profile already includes a rule for this obligation. | Run the profile and report the outcome at the target floor, including any assumptions or missing evidence. |
   | Named, unruled | The obligation ID exists in `CLAIMS-TABLE.json` with `answer_rule: null`. | Use the `add-a-rule` skill if step 3's existing fact kinds provide all needed data. |
   | Needs new facts | No existing fact kind exposes what the sentence needs. | Specify the missing fact and source input; adding a built-in fact kind requires a kernel maker (or an external collector via `build-a-pack` / `build-a-profile`). |
   | External premise | The sentence describes behaviour of a pinned library, runtime, or server. | Use the `add-a-premise` skill. (Unread patterns in the target repository itself belong in `CLAIMS-TABLE.json` `assumed_shapes`, not the premise ledger.) |

5. **Write the disproving input row for every sentence.** Describe the single concrete input row that makes the sentence false. If no concrete counterexample exists, refine the sentence until it is testable.

## Done looks like

A concise mapping table listing: the requirement sentence, its obligation ID (or "none yet"), required fact kinds and operands, its category from step 4, the input row that disproves it, and any external premises it depends on.

## Today's reach

One sample-shipped profile (`pg-declared`) evaluates a PostgreSQL server's catalog alongside a declaration of its administrators and applications: `40` obligations (`27` ruled, `13` unruled), with `3` deciding on the two collected samples at `--premise-floor general` (`SU-1`, `SU-2`, `SU-3`; byte-identical when `--premise-floor` is omitted) and `0` at `--premise-floor strict`. Nine additional built-in profiles live in `kernel/profiles/` (`pg-observed`, `mysql-declared`, `http-observed`, `python/django`, `python/flask`, `python/fastapi`, `python/stdlib-http`, `javascript/express`, and `javascript/nextjs` — `10` built-in profiles in total), without sample bundles beside `pg-declared`. Run `python3.14 -I -B tools/coverage_counts.py --repo "$PWD"` for exact live counts across all profiles.
