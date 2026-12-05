# M-E1-SCHED: a Lean model of E1's row reader and stratum scheduler

Files (namespace `Assure.E1Sched`): `grammar/E1Sched.lean` (the model), `grammar/E1SchedRead.lean` (the reader's
theorems), `grammar/E1SchedOrder.lean` (the scheduler's theorems), `grammar/E1SchedLoad.lean` (the load: reader then
scheduler), `grammar/E1SchedCycle.lean` (the cycle refusal's names, exactly), `grammar/E1SchedPerm.lean` (document
order), `grammar/E1SchedExamples.lean` (examples). Sources and releases: `CITATION.json` (kernel/vocab at 8b2966f1;
Assure.Vocab; M-K1-JSON). Status: **complete** for the five targets (reader, order, refusals, caps, determinism), with
the document-order form of determinism; the open goals below are a strengthening and the two other children, each
stated exactly.

## The model (stated from the vocabulary files)

- `RawRow := List (String × Assure.K1Json.Value)`: a profile row is one object as K1's reader (M-K1-JSON) returns it.
- `Vocabulary` (`factKinds`, `inputs : Op → List String`): the data the column constraints refer to. Of the
  vocabulary, the theorems quantify over this value V alone (the fact kinds and the input names); the row schema, the
  strata, the operator map and the enum maps are fixed constants transcribed from kernel/vocab/*.json, whose agreement
  with those files rests on reading. `Vocabulary.pinned` is FACT-KINDS.json's 35 ids and OPERATORS.json's input names.
- Column constraints in ROW-SCHEMA.json's machine forms: `Pat` (the one pattern shape the schema uses,
  `^h₁…hₙ t{0,m}$`), `Leaf` (pattern, enum, ref STRATA/OPERATORS/FACT-KINDS, range min, kind), `Check` (leaf, items,
  items of fields, min_items, keys_ref of the row's operation, values bounded, unique_within row (name)), `Column`
  (name, kind, checks, nullable, required_when), `colOk` (a null admitted exactly when nullable and required_when does
  not hold; otherwise the kind and every check). `rowSchema` is the 23 columns in the file's order.
- `decode : RawRow → Assure.Vocab.Row` (the existing row type, reused as it stands); `Row` = place, decoded row, cells.
- The reader: `rowChecks V prev raw` lists, in order, the shape checks (each schema column at its index, no further
  key), each column's `colOk` in column order, `validClauses` (`Row.valid`'s clauses that do not place the row in a
  stratum, each with the column it names), and rule_id unique within its profile; `readRow` refuses at the first
  failing check (`firstFail`), `readRows V rs` reads every row in document order or refuses the first failing row.
- The scheduler: `placed` (Row.valid's placement clauses: a closure-stratum operator, and coverage_required true, at
  the closure stratum or later); the key `keyLt`/`keyLe` (STRATA rank, priority, source_order, then the place);
  `sortRows` (insertion sort by `keyLe`); `edge a b` (same stratum, other place, `b.input_kind` holds `a.emit`);
  `ready rem x` (no edge into `x` from a row left, no row left in an earlier stratum); `kahn` (the first ready row in
  key order runs next; stuck rows are refused by `cycleRows`, the rows of the earliest stratum left that reach a row at
  their own place, named in rule_id then place order); `scheduleRows` (placement in input order first, then `kahn`).
- `load V rs`: `readRows`, then `scheduleRows` over what it read.

Modelling choices, each settled from the Rust where a sentence left it open (the Rust is not proved here; that is the
open child): integers are compared as the numbers their decimal text denotes (`intVal`, `-0` is `0`); `ready` includes
"no row left of an earlier stratum", so one pass over all rows runs the strata one by one as schedule.rs's `within`
does, and a stuck stratum stops the load with its own rows named (argued, not proved: that equation is part of the
open Rust child); the shape refusal at the first index whose key differs names the key found there when it is no
schema column, and the schema's column otherwise (rows.rs's three cases: not a column, out of order, missing); the
placement refusal is checked over all rows, in input order, before ordering (schedule.rs's first loop). Bindings and
selector cells decode to their name / field lists and `parameters` to its keys with each value's text; every cell is
also carried as read (`Row.cells`). The document's own refusals (not UTF-8, not JSON, a repeated key, not a list,
an item not an object) are M-K1-JSON's reader and rows.rs's first lines, outside this model: `readRows` takes the
rows as objects.

## Theorems (proved; no sorry, no axiom beyond propext / Quot.sound / Classical.choice)

Theorem 1, reader soundness and completeness (P-E1-ROW-READER-SCHEDULER-R2, first clause):
- `readRows_ok_iff (V rs rows)`: `readRows V rs = .ok rows ↔ (∀ i (h : i < rs.length), Passes V ((rs.take
  i).map decode) rs[i]) ∧ rows = decodeFrom 0 rs`, where `Passes V prev raw := ∀ p ∈ rowChecks V prev raw, p.2 =
  true`.
- `readRows_error_iff (V rs e)`: `readRows V rs = .error e ↔ ∃ i, ∃ (h : i < rs.length), ∃ c, e = .row i c ∧ (∀ j
  (hj : j < i), Passes V ((rs.take j).map decode) rs[j]) ∧ firstFail (rowChecks V ((rs.take i).map decode) rs[i]) =
  some c`; with `firstFail_some_iff (l c)`: `firstFail l = some c ↔ ∃ l₁ l₂, l = l₁ ++ (c, false) :: l₂ ∧ ∀ p ∈ l₁,
  p.2 = true` (the refusal is the first failing row's first failing check).
- `passes_columns`: a passing row meets every column (`∀ col ∈ rowSchema, colOk V raw col = true`) and every
  `validClauses` clause; `valid_iff (r)`: `r.valid = true ↔ (∀ c ∈ validClauses, c.2 r = true) ∧ placed r = true`.
- Reading before scheduling: `load_ok_iff (V rs out)`: `load V rs = .ok out ↔ ∃ rows, readRows V rs = .ok rows ∧
  scheduleRows rows = .ok out`; `load_read_error`: a reader refusal is the load's refusal; `load_valid`: `load V rs =
  .ok out → ∀ r ∈ out, (∀ col ∈ rowSchema, colOk V r.cells col = true) ∧ r.v.valid = true`.
- `readRows_pos`: `readRows V rs = .ok rows → rows.map (·.pos) = List.range rs.length ∧ (rows.map (·.pos)).Nodup`;
  `readRows_mem` (a read row is its document row decoded at its place, and passed).

Theorem 2, the order:
- `schedule_perm`: `scheduleRows rows = .ok out → out.Perm rows`.
- `schedule_rank_sorted`: `scheduleRows rows = .ok out → out.Pairwise (fun a b => a.rank ≤ b.rank)`.
- `schedule_edge_forward`: `scheduleRows rows = .ok out → ∀ pre b post, out = pre ++ b :: post → ∀ a ∈ post, edge a
  b = false`; `schedule_edges_pairwise`: `out.Pairwise (fun a b => edge b a = false)` (every edge points forward).
- `schedule_key_order`: `scheduleRows rows = .ok out → ∀ pre x post, out = pre ++ x :: post → ∀ y ∈ post, keyLt y x
  = true → ∃ z ∈ x :: post, edge z y = true` (out of key order only where a row not yet run, of the later row's
  stratum, emits a kind it reads); `schedule_key_order_free`: with no such edge, key order holds.
- `scheduleRows_ok`, `kahn_ok`, `Greedy`: the run order is greedy (each row ready when it runs, each smaller-key row
  after it then waiting).

Theorem 3, the refusals:
- `schedule_phase_iff (rows p c)`: `scheduleRows rows = .error (.row p c) ↔ c = "phase" ∧ ∃ pre r post, rows = pre
  ++ r :: post ∧ placed r.v = false ∧ (∀ q ∈ pre, placed q.v = true) ∧ r.pos = p`.
- `placed_false_iff (r)`: `placed r = false ↔ (r.operation.closureStratum = true ∨ r.coverage_required = true) ∧
  r.phase.rank < Stratum.closure.rank` (the placement refusal has two cases, a closure-stratum operator and
  coverage_required true, each before the closure stratum; the premise's last refusal clause states the second of
  them, and its first clause, a failed check of Row.valid, contains both; schedule.rs checks the operator case
  first); `schedule_refuses_coverage`: `(∃ r ∈ rows,
  r.v.coverage_required = true ∧ r.v.phase.rank < Stratum.closure.rank) → ∃ p, scheduleRows rows = .error (.row p
  "phase")`.
- `schedule_cycle_sound`: `scheduleRows rows = .error (.cycle ns) → ∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id)
  ∧ ∃ w, w.pos = v.pos ∧ Relation.TransGen (Step rows) v w`, `Step l a b := a ∈ l ∧ b ∈ l ∧ edge a b = true`;
  `schedule_cycle_sound_nodup`: with distinct places, `Relation.TransGen (Step rows) v v`.
- `schedule_cycle_nonempty (rows ns hnd h)`: `(rows.map (·.pos)).Nodup → scheduleRows rows = .error (.cycle ns) →
  ns ≠ []`; `schedule_cycle_complete (rows ns hnd h)`: with distinct places, `∀ v ∈ rows, Relation.TransGen (Step
  rows) v v → (∀ w ∈ rows, Relation.TransGen (Step rows) w w → v.rank ≤ w.rank) → (v.pos, v.v.rule_id) ∈ ns` (every
  row on a cycle in the earliest stratum holding one is named); at the load, where places are distinct by
  `readRows_pos`, `load_cycle_exact (V rs ns)`: `load V rs = .error (.cycle ns) → ∃ rows, readRows V rs = .ok rows ∧
  ns ≠ [] ∧ (∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id) ∧ Relation.TransGen (Step rows) v v) ∧ (∀ v ∈ rows,
  Relation.TransGen (Step rows) v v → (∀ w ∈ rows, Relation.TransGen (Step rows) w w → v.rank ≤ w.rank) → (v.pos,
  v.v.rule_id) ∈ ns)`. From `reachIn_saturates` (within as many steps as rows, the search is closed),
  `onCycle_complete`, `stuck_cycle` (a stuck run holds a cycle in its earliest stratum), `kahn_cycle_complete`.
- `schedule_refuses_iff (rows)`: `(∀ out, scheduleRows rows ≠ .ok out) ↔ (∃ r ∈ rows, placed r.v = false) ∨ ∃ c,
  Relation.TransGen (Step rows) c c` (from `schedule_refuses`, `schedule_acyclic`, `schedule_complete`,
  `exists_ready`, `exists_cycle`).

Theorem 4, caps: `schedule_caps`: `scheduleRows rows = .ok out → ∀ r ∈ out, r ∈ rows`; `schedule_caps_perm`: the
(place, cap) pairs are a permutation; `load_caps`: `load V rs = .ok out → ∀ r ∈ out, ∃ i, ∃ (hi : i < rs.length),
r.pos = i ∧ r.cells = rs[i] ∧ r.v.cap = optNat (cell rs[i] "cap")`.

Theorem 5, determinism, in two forms:
- Over the read rows: `schedule_perm_invariant`: `rows₁.Perm rows₂ → (rows₁.map (·.pos)).Nodup → (∀ r ∈ rows₁,
  placed r.v = true) → scheduleRows rows₁ = scheduleRows rows₂` (same run order or same refusal); `load_schedule_perm`
  for a load's rows. Any order of the list of read rows (each keeping its place) schedules the same; with an unplaced
  row both orders refuse at `phase`, naming the first unplaced row in the order given.
- Over the document: `readRows_perm_ok (V hp)`: `rs₁.Perm rs₂ → ((∃ o, readRows V rs₁ = .ok o) ↔ (∃ o, readRows V
  rs₂ = .ok o))` (from `readRows_ok_exists_iff`: reading succeeds exactly when every row passes its own
  `localChecks` and `(rs.map decode).Pairwise (fun a b => sameKey a b = false)`); and `load_perm_cells (V hp h₁ h₂
  hk)`: `rs₁.Perm rs₂ → load V rs₁ = .ok out₁ → load V rs₂ = .ok out₂ → (rs₁.map decode).Pairwise (fun a b =>
  (a.phase.rank, a.priority, a.source_order) ≠ (b.phase.rank, b.priority, b.source_order)) → out₁.map (·.cells) =
  out₂.map (·.cells)`. Exactly which document orders give the same schedule: every order, when no two rows tie on
  (rank, priority, source_order); a tie is broken by the place, i.e. by document order (source_order is part of the
  key, so rows that carry distinct source_order values never tie within a stratum and priority). From `greedy_unique`
  (two greedy run orders of the same rows with a total key are equal) and `greedy_map` (a relabelling of places that
  keeps edges, ranks and the key keeps a run order greedy). And `load_perm_ok (V hp)`: `rs₁.Perm rs₂ → ((∃ o, load
  V rs₁ = .ok o) ↔ (∃ o, load V rs₂ = .ok o))` (whether a profile loads is order-free: `exists_relabel`,
  `cycle_transfer`).

Bounded steps: none in a theorem. `valid_iff` case-splits three Bool/Option atoms and
closes each case by `simp` propositional normalisation; `keyLe_*` and `keyLt_rank` are `omega` over the key fields.
The examples (`grammar/E1SchedExamples.lean`) are `decide +kernel` over closed rows: evidence, not certificates.

## Conformance examples

ROW-SCHEMA.json and STRATA.json publish no test vectors. `grammar/E1SchedExamples.lean` holds 18 examples written from
the files' own sentences: a valid row; rank, then priority, then source_order; an edge running a writer before a
reader of lower priority; no edge across strata; a cycle named in rule_id order without the row that only waits on it;
coverage_required before the closure stratum refused at `phase`, and the same row at closure loaded; a null domain
under coverage_required refused at `domain`; the first failing row and column (`rule_id` before `phase`, `priority`,
`emit`); a missing column (`scope`); a key that is no column (named itself); a duplicate rule_id; O08 without and with
its cap (carried as 4); and five rows given to the scheduler directly, two at one place, where the cycle refusal
leaves a row on a cycle unnamed (why `schedule_cycle_complete` assumes distinct places).

## The transcription (the `checked` kind)

`rowSchema`, `stratumOf`, `opOf`, `opInputs`, `questionOf`, `reasonOf`, `scopeOf` and `Vocabulary.pinned` are
transcriptions of kernel/vocab/*.json. No theorem rests on evaluating them (of the vocabulary, the theorems quantify
over the value V alone, the fact kinds and the input names; the row schema, the strata, the operator map and the enum
maps are fixed constants inside them, transcribed from kernel/vocab/*.json, whose agreement with those files rests on
reading), so their agreement with the files is a `checked` relation, a gate. Read in this unit by an
ad-hoc script (column names and order, nullable, required_when, the four patterns the schema uses, the string enums,
STRATA ids in rank order, operator ids and input names, the 35 FACT-KINDS ids): all agree. That script is not the
gate. Proposed gate row (the vocab_agree pattern, a new row kind since vocab_agree reads only inductive constructors and
structure fields): `row-schema/e1sched-columns`, json kernel/vocab/ROW-SCHEMA.json select `["columns","*","name"]`,
lean grammar/E1Sched.lean decl `rowSchema` kind `list-of-structure-literals` field `name`, order exact; with sibling
rows for nullable / required_when / constraint, `strata/e1sched-ids` (decl `stratumOf`, match-arm string literals,
order exact against STRATA.json `strata[*].id`), `operators/e1sched-ids` and `operators/e1sched-inputs` (decls `opOf`,
`opInputs`), and `fact-kinds/e1sched-pinned` (decl `Vocabulary.pinned`). The patterns' `Pat` encodings are a manual
read (four patterns), named here so the gate's constraint row covers them.

## Premises served

P-E1-ROW-READER-SCHEDULER-R2 (depth behaviour). Offered for the plan's proof child: a Lean model of the row reader
and the stratum scheduler, each claim of the premise (the load's refusal of a row failing a column constraint or a
check of Row.valid, the order, the cycle and placement refusals, the caps) a Lean theorem over all row lists.
Theorems: `readRows_ok_iff`,
`readRows_error_iff`, `load_ok_iff`, `load_valid`, `schedule_perm`, `schedule_rank_sorted`, `schedule_edges_pairwise`,
`schedule_key_order`, `schedule_phase_iff`, `schedule_refuses_iff`, `load_cycle_exact`, `schedule_caps`, `load_caps`,
`schedule_perm_invariant`, `load_perm_ok`, `load_perm_cells`. Statement a later `refined_by` claim would cite:
"Assure.E1Sched (grammar/E1Sched*.lean): load V rs reads every row before scheduling (load_ok_iff) and refuses the
first row failing a ROW-SCHEMA.json column constraint or Row.valid at its first failing column (readRows_error_iff,
readRows_ok_iff, load_valid); the schedule is a permutation of the read rows (schedule_perm) in STRATA rank order
(schedule_rank_sorted), every intra-stratum emit→read edge forward (schedule_edges_pairwise), out of (rank, priority,
source_order, place) order only where such an edge requires (schedule_key_order); it refuses exactly a row placed
before the closure stratum against its operator or coverage_required, at phase, the first in input order
(schedule_phase_iff), or an intra-stratum emit→read cycle (schedule_refuses_iff), naming at least one row, only rows
on a cycle, and every row on a cycle in the earliest stratum holding one (load_cycle_exact); caps carry unchanged
(schedule_caps, load_caps); and the schedule is the same for every order of the read rows (schedule_perm_invariant),
whether a profile loads does not depend on its rows' order (load_perm_ok), and with no tie on (rank, priority,
source_order) every order of its rows runs them in the same order (load_perm_cells). Each is a Lean theorem over every
vocabulary and row list." Remaining: the `checked-relation` child (ROW-SCHEMA.json = `rowSchema`: the gate row above)
and the `open` child (rows.rs/schedule.rs = this model under M-RUST-SEM).

P-E1-EVAL-CONFORMS (depth module). Child it serves: the first, `open` child ("ops.rs and gate.rs ... over the scheduler
model's order"): `scheduleRows` / `load` is now that order, a Lean definition with the theorems above. That child stays
open (it needs M-RUST-SEM and the operator equations); what it can now cite: "the scheduler model's order is
Assure.E1Sched.load (grammar/E1SchedLoad.lean), a permutation of the read rows with the properties of
schedule_rank_sorted, schedule_edges_pairwise, schedule_key_order and schedule_caps."

## Open (each a full Lean statement, not proved here)

1. The cycle refusal's non-emptiness without distinct places, not known to hold or fail (proved with
   `(rows.map (·.pos)).Nodup`, which every load's rows meet, so `load_cycle_exact` has no such hypothesis):
   `theorem schedule_cycle_nonempty' (rows : List Row) (ns : List (Nat × String)) (h : scheduleRows rows = .error
   (.cycle ns)) : ns ≠ []`.
   Completeness without distinct places is false in the model, not open: `reachIn` tells rows apart by place, and the
   last example of grammar/E1SchedExamples.lean (`samePlaceNames`) gives five rows, two at one place, where a row on a
   cycle in the only stratum goes unnamed. So `schedule_cycle_complete`'s hypothesis is necessary.
2. The transcription gate (the `checked` child) and the Rust conformance (the `open` child), as above.
3. A difference between the model and kernel/src/eval/rows.rs that no theorem here covers: the model starts from a
   list of objects (`readRows V rs`, `rs : List RawRow`). The three document-level refusals in rows.rs's `read` (a
   document that does not parse or repeats a key, under json::parse_unique; a document that is not a list; a row
   that is not an object) are outside the model, and the last of these names a row with no column.
4. A difference between the model and kernel/src/eval/rows.rs that no theorem here covers: the model's
   `validClauses` holds ten clauses, where rows.rs checks four itself (coverage_required, cap, and the two question
   clauses), its comment at lines 313 to 316 names five that it leaves to the column constraints (rule_id, profile,
   schema_version and input_kind, and the cap of at least 1 as the cap column's range), and a sixth (a domain present
   when coverage_required is true) is carried by the domain column's `required_when`. No theorem here says the column
   checks imply those six.
