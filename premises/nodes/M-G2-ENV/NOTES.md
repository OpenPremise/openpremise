# M-G2-ENV: an envelope model for the G2 mode recipes

Files: `grammar/G2Env.lean` (module `grammar.G2Env`, namespace `Assure.G2Env`), `grammar/G2EnvRecord.lean`
(`grammar.G2EnvRecord`, `Assure.G2EnvRecord`) and the gate entry `grammar/G2EnvRun.lean`. They import
`grammar.G2` (left byte-identical) and `grammar.K1Json` (M-K1-JSON). Sources and releases: `CITATION.json`. Every
read set, write set, guard and recipe was transcribed from grammar/G2/SCHEDULE.json and grammar/G2/MODES.json at the
sha256 there. Status: **complete** for the four targets, with two literal forms refuted by witness and replaced by
their exact theorems (see "Targets"). The data-file statement `RecordGoal` is a `checked` gate by design, not a
theorem.

## The model

- `Field`: every envelope field MODES.json build `dirty` names, plus `requirements`. A field that a recipe writes only
  in part is split into parts: policy into `fail_on`, `allow_partial`, `exit` and `reason`; `bias` into
  `prove_unproven` and the rest; `bounds` into `coverage` and the rest; `checker` into `entry_sha256` and the rest;
  `input` into `files` and the rest; `completion` into the snapshot's `collected_at` and `loaded_state`,
  `policy_passes` and the rest. `Field.names` gives the MODES.json names a part answers to: its dotted name and each
  enclosing name.
- `Arg` (the `arg:<name>` reads), `Src` (a field, an argument, or the live profile), and `Live` (the live profile: G2's
  id and statuses plus any other attribute; `Live.toG2` gives G2's `Profile`).
- `Env`: `val : Field → Option Value` (M-K1-JSON values; `none` is an absent field) and `log`, the record of written
  steps that `Assure.G2.Envelope.written` keeps.
- `StepId`: SCHEDULE.json's 22 steps and the 13 own steps. `writes : StepId → List Field` and
  `reads : Mode → StepId → List Src` are data. Reads come from SCHEDULE.json `reads` in build, and from MODES.json
  `step_reads` and `own_steps[].reads` elsewhere. `guards`/`guardReads` give MODES.json `guard` and `when`. `recipe`
  gives MODES.json `steps`.
- `view rs p a e`: what a step sees, i.e. the envelope, the arguments and the live profile cut down to `rs`.
- `Impl`: one model instance. `out` is whatever each step's helper computes from its view; the old core's helpers are
  not stated. It also holds the guards' tests and the early return's two tests (`isVerdict`, `sameFailOn`).
  `fresh` is endpoint_warnings + limit_warnings. `Impl.step` overrides `out` where MODES.json states a result:
  - `degrade.readings`: `nullKeys` of `extra`;
  - `degrade.warnings`: `fresh` plus the stored entries `kept` names, i.e. every `declared_ignored`, and every
    `dynamic_registration` whose `machine` is not in `extra`;
  - the snapshot parts of `completion`: from the arguments in build, and from the stored snapshot elsewhere
    (`in_place_of`).
- `apply` is derived from the two sets. It sees `view (reads m i)`, changes exactly the fields in `writes i` (to
  `Impl.step`'s values), and records `(name, profile id)` only when `writes i ≠ []`. The profile id is the live
  profile's when the read set names it, else the envelope's. So `replay.unchanged`, whose write set is empty, is the
  identity (`apply_replayUnchanged`).
- `stepRun` applies a step when all its guards hold, else carries the envelope. `run` folds a step list.
  `runMode .replay` returns the stored envelope itself when `stops` holds (the early return); other modes run their
  recipe.
- Modelling assumptions, stated rather than hidden:
  - a warning's kind and machine are its `kind` and `machine` keys;
  - `extra` is a JSON array of machine-name strings;
  - the snapshot is the two parts `collected_at` and `loaded_state` (MODES.json `within` and `in_place_of` name no
    other part).

## Targets

Every theorem below is quantified over every `Impl`, envelope, argument map and live profile it names.

1. **Replay** (P-G2-REPLAY-STORED's model child).
   - `replay_noninterference`: stored envelopes that agree on `replayFields`, with the same requested fail-on,
     give results that agree on `replayFields`. This holds whatever their live profiles, other arguments and other
     fields. On every other field the two results either agree or each still holds its own stored value.
     `replayFields` is the premise's read list as field parts: vocabulary, machines, rows, readings, profile,
     input.files, obligation_words, bias, completion.snapshot, schema, policy, not_established and scope_observed.
   - `replay_live_independent`: whole-envelope equality under any two live profiles, the record of written steps
     included.
   - `replay_reads_no_live`: no replay step or guard reads the live profile.
   - `replay_early_return`: when `stops` holds, the run is the identity on the envelope.
   - `apply_replayUnchanged`: the step itself is the identity in every mode.
   - `replay_frame`: no field outside MODES.json replay `dirty` changes.
   - `replay_no_fill`: an absent field outside `dirty` stays absent.
   - `replay_snapshot`: the stored `collected_at` and `loaded_state` are kept.
   - `replay_guard_off`: when replay's guard fails on the stored envelope, not_established and undecided_by_cause
     stay as stored, and an absent one stays absent. The guard is "bias is a dict and not_established a list" (1942).
     The unguarded `decide` and `completion` still write colour, policy.exit, policy.reason and completion, as
     MODES.json records.
   - The literal "equal results" is false, because the result carries the fields replay does not write:
     `replay_carries_other_fields` is the witness. The equality holds on `replayFields`, and that is the theorem.
2. **Degrade** (P-G2-DEGRADE-PRESERVES's model child).
   - `degrade_frame`: degrade changes no field part none of whose names is in `degradeDirty`, the 16 names.
   - `degrade_writes_dirty`: every field part a degrade step writes answers to one of the 16, and each of the 16 is
     written by some step.
   - `degrade_readings` and `degrade_nulls_only_extra`: a machine key not in `extra` keeps its reading, and a key in
     `extra` that the stored readings carry reads null.
   - `degrade_keeps`, `degrade_keeps_declared_ignored` and `degrade_keeps_dynamic_registration`: every stored
     `declared_ignored` warning, and every stored `dynamic_registration` warning of a machine not in `extra`, is in
     the result. This holds whether or not the warnings step's guards held.
   - `degrade_completion`: the completion step reads the snapshot's two parts and no argument, and the result's
     `collected_at` and `loaded_state` are the stored ones.
3. **Agreement with G2.lean.**
   - `apply_agrees_G2`: for every step other than `replay.unchanged` and `frame`, in every mode, this model's `apply`
     and `Assure.G2.Step.apply` agree under `proj` (profile id string, record of written steps).
   - `apply_agrees`: the general form, for any step that writes something and not `profile`.
   - `apply_frame_written`: `frame` agrees on the record of written steps.
   - `frame_disagrees_G2`: a witness that `frame` does not agree on the profile id. SCHEDULE.json's frame writes
     `profile`, and G2.lean's `Step.apply` keeps the old id. This is a **second side finding**: the brief's "every
     step other than replay.unchanged" holds for every step but `frame`.
   - `recipe_toG2`: the four recipes project to `Assure.G2.recipe`, step for step and source for source.
   - `run_agrees_G2` and `runMode_agrees_G2`: with every guard holding, whole runs of attach_requirements and degrade
     agree with `Assure.G2.run`.
   - The side finding (G2.lean's `Step.apply` gives `replay.unchanged` a write):
     - `g2_apply_ne`: G2.lean's `Step.apply` is never the identity, for any step or envelope.
     - `g2_replayUnchanged_witness`: on the empty envelope, at replay's first step.
     - `replay_vs_G2`: G2.lean's run of the whole replay recipe records one write more than this model's.
4. **The data files.**
   - `Assure.G2EnvRecord.RecordGoal modesBytes schedBytes`: `parseUnique` of both byte strings succeeds,
     `readSchedule` yields `Assure.G2.schedule`, and for every mode `readRecipe` yields `Assure.G2.recipe m`.
   - `recordCheck_sound`, for every pair of byte strings: `recordCheck mb sb = true → RecordGoal mb sb`.
   - The gate entry `grammar/G2EnvRun.lean` computes `recordCheck` on the two files. `RECORD-RUN.txt` records its run
     with the inputs' sha256: on the pinned bytes, `RECORD true` with exit 0. On four planted files (a degrade step
     dropped, replay's source set to live_profile, `profile` added to undecided's reads, a duplicate key), each gives
     `RECORD false` with exit 1.
   - This is **evidence, not a certificate**. `RecordGoal` of the pinned bytes is not proved by evaluation in any
     .lean file. It is the `checked` kind: a gate that runs the proved reader, plus `recordCheck_sound` (proved). It
     trusts the Lean 4.35.0 compiler and runtime, as M-K1-JSON's NOTES say for its gate entry. The proposed row is
     ROWS.json row 3.

## Bounded evaluations (named, with why)

Each is a fact about the finite tables transcribed from the two JSON files. None is the basis of a theorem in
"Targets": those quantify over every instance, envelope and profile, and use these facts only as side conditions.
- `replay_reads_within`, `replay_reads_no_live`, `replay_writes_dirty` and `degrade_writes_dirty` use `decide` over
  the recipe's 11 or 14 steps, their sets and the dirty name lists. They tie the Lean step tables to the Lean
  dirty-name and field lists; they say nothing about MODES.json.
- `recipe_toG2` uses `cases m <;> decide`. It ties this model's tables to G2.lean's closed constants; it is not a
  fact about envelopes.
- `profile_written_only_by_frame` uses `cases i <;> decide` over the 35 steps. `writes_ne_nil` is proved by
  `cases i <;> simp`.
- `degrade_split_readings`, `degrade_split_warnings` and `degrade_split_completion` are `rfl`, and so is the local
  `hsplit` in `replay_snapshot`. Each restates a recipe as a concatenation so that a proof can cut the run at one
  step.
- Inline `by decide` inside proofs settles a membership fact, i.e. whether a field is in a step's read set or write
  set, or a step's guard list is empty, over the same tables.
- `frame_disagrees_G2` and `replay_carries_other_fields` are existential witnesses, and their proofs evaluate the
  witness. They refute a literal form; they establish nothing about every envelope.

## Open (named exactly)

- Old-core conformance, one child per premise, open by ruling 6 (M-OLD-HASHPIN). In open terms: serve/envelope.py's
  apply_fail_on (1929-1962) and refuse_machines (1867-1916) at 668d7a3e3b6b06436abfd831dba606ce0061f5c2 behave as
  this model's `runMode Impl .replay` and `runMode Impl .degrade` for some `Impl`, with their helpers reading only
  the listed read sets. That is the conformance the plan names: hash pins, an off-tree ast read, and replay and
  degrade outputs entering oracle/public.
- `RecordGoal` of the pinned bytes as a Lean theorem: by design it stays a gate (ruling 5). The exact Lean statement
  it would be is
  `Assure.G2EnvRecord.RecordGoal (bytes of grammar/G2/MODES.json at sha256 14ec272a…) (bytes of grammar/G2/SCHEDULE.json at sha256 31ebc581…)`.
- The fix to `Assure.G2.Step.apply` (`replay.unchanged` gives no write) is a later landing of its own. So is the
  question of whether G2.lean's `Envelope.profile` should follow `frame`'s write.
- Not modelled: build's refusal (`fail_on_words` refuses bad_input), `undecided`'s key removal as a separate case
  (any `Impl.out` may return `none`, so it is covered), and the contents of the old-core helpers.
- The six tables `reads`, `writes`, `guards`, `guardReads`, `replayDirty` and `degradeDirty` are transcribed by hand;
  that they agree with MODES.json and SCHEDULE.json rests on reading, and no gate compares them with the JSON bytes.
  The record gate reads SCHEDULE.json's `reads` only to set each step's source (live profile or stored envelope); it
  reads no `writes` and no guards.

## Per premise

### P-G2-REPLAY-STORED (c2b87fde3eb9c8086f281939206e1da5ebed7c073ec560dba08268ec999601db)
- Is offered for the proof child "In the Lean envelope model, the replay recipe's result depends only on the stored fields
  listed and the fail-on …, never loads a profile or fills an absent field, and its early return is the identity on
  the envelope". The theorems are `replay_noninterference`, `replay_live_independent`, `replay_reads_no_live`,
  `replay_frame`, `replay_no_fill`, `replay_guard_off`, `replay_early_return` and `apply_replayUnchanged`. The child's "G2.lean's
  Step.apply is first fixed" is met in this model's own `apply`; G2.lean itself is unchanged (finding:
  `g2_replayUnchanged_witness`, `replay_vs_G2`).
- Open: the old-core conformance child.
- Statement a later `refined_by` would cite: "In Assure.G2Env (grammar/G2Env.lean), for every model instance I, live
  profiles p₁ p₂, arguments a₁ a₂ and stored envelopes e₁ e₂ that agree on replayFields (vocabulary, machines, rows,
  readings, profile, input.files, obligation_words, bias, completion.snapshot, schema, policy, not_established,
  scope_observed) with a₁ fail_on = a₂ fail_on, the replay runs agree on replayFields and on every other field either
  agree or each keep their stored value (replay_noninterference); the replay run is the same under any two live
  profiles (replay_live_independent), no replay step or guard reads the live profile (replay_reads_no_live), no field
  outside MODES.json replay dirty changes and an absent one stays absent (replay_frame, replay_no_fill), and when the
  replay guard fails not_established and undecided_by_cause stay as stored (replay_guard_off); and when the
  stored envelope is not a verdict or already carries this fail-on the run returns it as it is
  (replay_early_return), replay.unchanged's step being the identity (apply_replayUnchanged)."

### P-G2-DEGRADE-PRESERVES (0b6204f25c7af5144f17cd6d115fc77dcbb9eaaed481964343f44247a14f32f2)
- Is offered for the proof child "In the Lean envelope model, the degrade recipe changes only the 16 listed fields, nulls
  only the readings of machines in extra, keeps declared_ignored and other machines' dynamic_registration warnings,
  and rebuilds completion from collected_at and loaded_state". The theorems are `degrade_frame`,
  `degrade_writes_dirty`, `degrade_readings`, `degrade_nulls_only_extra`, `degrade_keeps_declared_ignored`,
  `degrade_keeps_dynamic_registration` and `degrade_completion`.
- Open: the old-core conformance child.
- Statement a later `refined_by` would cite: "In Assure.G2Env (grammar/G2Env.lean), for every model instance I, live
  profile p, arguments a and stored envelope e, the degrade run changes no field outside rows, counts, readings,
  machines, outcome, machines_refused, bias.prove_unproven, not_established, undecided_by_cause, warnings,
  bounds.coverage, colour, policy.exit, policy.reason, completion and why (degrade_frame, degrade_writes_dirty); its
  readings are the stored readings with each key of extra set to null, so a machine not in extra keeps its reading and
  one in extra that the stored readings carry reads null (degrade_readings, degrade_nulls_only_extra); every stored
  declared_ignored warning and every stored dynamic_registration warning of a machine not in extra is in the result
  (degrade_keeps_declared_ignored, degrade_keeps_dynamic_registration); and the completion step reads the stored
  snapshot's collected_at and loaded_state and no argument, and the result keeps both (degrade_completion)."

### P-G2-OLDCORE-MODES (d87181eea5b1ea7a0ef42d73ef6ca97d0efcd2360f799e7950d569a2c4bc2a5b), RECORD child
- Backs, as a `checked` waypoint, the proof child "(RECORD) MODES.json and SCHEDULE.json are G2.lean's mode recipes
  and schedule: … the Lean JSON reader of their pinned bytes yields G2's constants". The pieces are `RecordGoal`, the
  proved `recordCheck_sound`, the gate entry `grammar/G2EnvRun.lean` and the run in RECORD-RUN.txt. The model side
  is `recipe_toG2`: this model's recipes are G2.lean's.
- Open: a ci/ gate that runs the entry and records file, module and output sha256. That is outside this unit (no
  ci/). Also open: the SPANS and modes-are-all children (M-OLD-HASHPIN).
- Statement a later `refined_by` would cite (as `checked`): "The gate runs `Assure.G2EnvRecord.recordCheck`
  (grammar/G2EnvRecord.lean, whose `recordCheck_sound` proves that a true check is `RecordGoal`) over the bytes of
  grammar/G2/MODES.json (sha256 14ec272aada7b8467dd8336835d14228ac407b2de394f21a9f69208562ac7146) and
  grammar/G2/SCHEDULE.json (sha256 31ebc581aa1b34608dc971528cb1b6c187f647473d6ff950e0ba5a4809524de4) and reads
  true: Assure.K1Json.parseUnique of the two files yields values whose row readers give Assure.G2.schedule and
  Assure.G2.recipe m for every mode m."

## Proposed rows

ROWS.json is a proposal only. Every row is `premised`, and none carries a refinement edge or a `refined_by`. Each id
is tree_check's content key over {pin, statement}. The pins are `file` sha256 of grammar/G2Env.lean (rows 1 and 2)
and the `git-tree` of grammar/G2 (row 3).
