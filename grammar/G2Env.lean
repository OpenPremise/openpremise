import grammar.G2
import grammar.K1Json

/-! M-G2-ENV: an envelope model for the G2 mode recipes (grammar/G2.lean, grammar/G2/MODES.json,
grammar/G2/SCHEDULE.json). An envelope is a map from its fields to optional JSON values (`none` is an absent field;
values are M-K1-JSON's `Assure.K1Json.Value`) plus the record of written steps that `Assure.G2.Envelope.written`
keeps. Every step carries its read set (`reads`, per mode: SCHEDULE.json `reads` in build, MODES.json `step_reads`
or `own_steps[].reads` elsewhere) and its write set (`writes`: SCHEDULE.json or `own_steps[].writes`) as data, and
`apply` is derived from the two sets: the step sees only its read set (`view`), changes only its write set, and its
results on the write set are whatever the step's helper computes (`Impl`, any functions at all), except where
MODES.json states the result: `degrade.readings` (MODES.json degrade `own_steps`, 1876-1878), `degrade.warnings`
(1901-1905) and the snapshot parts of `completion` (`in_place_of`, 1911-1913 and 1959-1961). `replay.unchanged`
writes nothing (MODES.json replay `own_steps[0].writes` is empty), so its `apply` is the identity. A step whose
MODES.json `guard` or `when` holds runs; otherwise the envelope is carried. The theorems are quantified over every
`Impl`, envelope, argument map and live profile. -/

namespace Assure.G2Env

open Assure.K1Json (Value)
open Assure.G2 (Mode Source)

/-- The envelope's fields: MODES.json build `dirty` plus `requirements`, with a field a recipe writes in part split
into its parts (policy into its four keys; bias, bounds, checker and input into the written key and the rest;
completion into the snapshot's `collected_at` and `loaded_state`, `policy_passes` and the rest). -/
inductive Field where
  | schema | checkId | profile | profileVersion | profileSha256 | checkerEntrySha256 | checkerRest | engine
  | inputFiles | inputRest | outcome | charged | readings | rows | counts | machinesRefused | a0 | machines
  | vocabulary | policyFailOn | policyAllowPartial | policyExit | policyReason | scopeNotes | notObservedLines
  | observedFacts | declaration | scopeObserved | boundsCoverage | boundsRest | notEstablished
  | biasProveUnproven | biasRest | undecidedByCause | warnings | colour | snapCollectedAt | snapLoadedState
  | completionPolicyPasses | completionRest | why | consequences | obligationWords | machineWords | flags
  | requirements
  deriving DecidableEq, Repr

/-- The MODES.json names a field part answers to: its own dotted name and every enclosing name. -/
def Field.names : Field → List String
  | .schema => ["schema"] | .checkId => ["check_id"] | .profile => ["profile"]
  | .profileVersion => ["profile_version"] | .profileSha256 => ["profile_sha256"]
  | .checkerEntrySha256 => ["checker.entry_sha256", "checker"] | .checkerRest => ["checker"]
  | .engine => ["engine"] | .inputFiles => ["input.files", "input"] | .inputRest => ["input"]
  | .outcome => ["outcome"] | .charged => ["charged"] | .readings => ["readings"] | .rows => ["rows"]
  | .counts => ["counts"] | .machinesRefused => ["machines_refused"] | .a0 => ["a0"] | .machines => ["machines"]
  | .vocabulary => ["vocabulary"] | .policyFailOn => ["policy.fail_on", "policy"]
  | .policyAllowPartial => ["policy.allow_partial", "policy"] | .policyExit => ["policy.exit", "policy"]
  | .policyReason => ["policy.reason", "policy"] | .scopeNotes => ["scope_notes"]
  | .notObservedLines => ["not_observed_lines"] | .observedFacts => ["observed_facts"]
  | .declaration => ["declaration"] | .scopeObserved => ["scope_observed"]
  | .boundsCoverage => ["bounds.coverage", "bounds"] | .boundsRest => ["bounds"]
  | .notEstablished => ["not_established"] | .biasProveUnproven => ["bias.prove_unproven", "bias"]
  | .biasRest => ["bias"] | .undecidedByCause => ["undecided_by_cause"] | .warnings => ["warnings"]
  | .colour => ["colour"]
  | .snapCollectedAt => ["completion.snapshot.collected_at", "completion.snapshot", "completion"]
  | .snapLoadedState => ["completion.snapshot.loaded_state", "completion.snapshot", "completion"]
  | .completionPolicyPasses => ["completion.policy_passes", "completion"] | .completionRest => ["completion"]
  | .why => ["why"] | .consequences => ["consequences"] | .obligationWords => ["obligation_words"]
  | .machineWords => ["machine_words"] | .flags => ["flags"] | .requirements => ["requirements"]

/-- The `arg:<name>` reads of SCHEDULE.json and MODES.json: build's arguments and each mode entry's own. -/
inductive Arg where
  | checkId | engine | manifest | settings | notObserved | confirmLeaves | machineLeaves | failOn | allowPartial
  | collectedAt | loaded | result | resultReadings | resultMachines | resultRows | resultA0 | resultScopeObserved
  | resultCheckerVersion | resultCounts | resultCheckerEntrySha256 | rows | extra
  deriving DecidableEq, Repr

/-- What a step may read (SCHEDULE.json `legend`): an envelope field (`envelope.profile` is `.field .profile`, the
stored profile id string), an argument, or the live profile (`profile`). -/
inductive Src where
  | field (f : Field)
  | arg (a : Arg)
  | live
  deriving DecidableEq, Repr

/-- The live profile: G2's `Profile` (id and statuses) and every other attribute a step may read. -/
structure Live where
  id : String
  statuses : List String
  attrs : String → Option Value

/-- The live profile as G2.lean sees it. -/
def Live.toG2 (p : Live) : Assure.G2.Profile := ⟨p.id, p.statuses⟩

/-- A mode entry's arguments. -/
abbrev Args := Arg → Option Value

/-- An envelope: each field's value (`none`: absent) and, latest first, the steps written into it with the profile
id each read (`Assure.G2.Envelope.written`). -/
structure Env where
  val : Field → Option Value
  log : List (String × String)

/-- What a step sees: the envelope, the arguments and the live profile, each cut down to a read set. -/
structure View where
  field : Field → Option Value
  arg : Arg → Option Value
  live : Option Live

/-- The view through read set `rs`. -/
def view (rs : List Src) (p : Live) (a : Args) (e : Env) : View where
  field f := if Src.field f ∈ rs then e.val f else none
  arg x := if Src.arg x ∈ rs then a x else none
  live := if Src.live ∈ rs then some p else none

/-- The steps: SCHEDULE.json's 22 (in its order) and the modes' own steps (MODES.json `own_steps`). -/
inductive StepId where
  | bindReadings | failOnWords | machines | rows | outcome | scopeObserved | frame | bounds | notEstablished
  | bias | strictUnobservable | httpActions | pgObservedNeeds | withoutProviderManaged | withBecause | undecided
  | warnings | decide | completion | whyConsequences | words | flags
  | attachRequirements | attachPolicyPasses | replayUnchanged | replayPolicyFailOn
  | degradeRows | degradeCounts | degradeReadings | degradeMachinesRefused | degradeBias | degradeNotEstablished
  | degradeWarnings | degradeBounds | degradeWhy
  deriving DecidableEq, Repr

/-- The step's id in SCHEDULE.json or MODES.json. -/
def StepId.name : StepId → String
  | .bindReadings => "bind_readings" | .failOnWords => "fail_on_words" | .machines => "machines"
  | .rows => "rows" | .outcome => "outcome" | .scopeObserved => "scope_observed" | .frame => "frame"
  | .bounds => "bounds" | .notEstablished => "not_established" | .bias => "bias"
  | .strictUnobservable => "strict_unobservable" | .httpActions => "http_actions"
  | .pgObservedNeeds => "pg_observed_needs" | .withoutProviderManaged => "without_provider_managed"
  | .withBecause => "with_because" | .undecided => "undecided" | .warnings => "warnings"
  | .decide => "decide" | .completion => "completion" | .whyConsequences => "why_consequences"
  | .words => "words" | .flags => "flags"
  | .attachRequirements => "attach_requirements.requirements"
  | .attachPolicyPasses => "attach_requirements.policy_passes" | .replayUnchanged => "replay.unchanged"
  | .replayPolicyFailOn => "replay.policy_fail_on" | .degradeRows => "degrade.rows"
  | .degradeCounts => "degrade.counts" | .degradeReadings => "degrade.readings"
  | .degradeMachinesRefused => "degrade.machines_refused" | .degradeBias => "degrade.bias"
  | .degradeNotEstablished => "degrade.not_established" | .degradeWarnings => "degrade.warnings"
  | .degradeBounds => "degrade.bounds" | .degradeWhy => "degrade.why"

section sets
open Field

private def fsrc (fs : List Field) : List Src := fs.map Src.field
private def policyAll : List Field := [policyFailOn, policyAllowPartial, policyExit, policyReason]
private def biasAll : List Field := [biasProveUnproven, biasRest]
private def boundsAll : List Field := [boundsCoverage, boundsRest]
private def snapshot : List Field := [snapCollectedAt, snapLoadedState]
private def completionAll : List Field := [snapCollectedAt, snapLoadedState, completionPolicyPasses, completionRest]

/-- Each step's write set (SCHEDULE.json `writes`, MODES.json `own_steps[].writes`), as field parts: a whole field
is all of its parts. `replay.unchanged` writes nothing. -/
def writes : StepId → List Field
  | .bindReadings => [readings]
  | .failOnWords => [policyFailOn, policyAllowPartial]
  | .machines => [machines]
  | .rows => [rows]
  | .outcome => [outcome]
  | .scopeObserved => [scopeObserved]
  | .frame => [schema, checkId, profile, profileVersion, profileSha256, checkerRest, checkerEntrySha256, engine,
      inputFiles, inputRest, outcome, charged, readings, rows, counts, machinesRefused, a0, machines, vocabulary]
      ++ policyAll ++ [scopeNotes, notObservedLines, observedFacts, declaration]
  | .bounds => boundsAll
  | .notEstablished => [notEstablished]
  | .bias => biasAll
  | .strictUnobservable => [notEstablished]
  | .httpActions => [notEstablished]
  | .pgObservedNeeds => [notEstablished]
  | .withoutProviderManaged => [notEstablished]
  | .withBecause => [notEstablished]
  | .undecided => [undecidedByCause]
  | .warnings => [warnings]
  | .decide => [colour, policyExit, policyReason]
  | .completion => completionAll
  | .whyConsequences => [why, consequences]
  | .words => [obligationWords, machineWords]
  | .flags => [flags]
  | .attachRequirements => [requirements]
  | .attachPolicyPasses => [completionPolicyPasses]
  | .replayUnchanged => []
  | .replayPolicyFailOn => [policyFailOn]
  | .degradeRows => [rows]
  | .degradeCounts => [counts]
  | .degradeReadings => [readings]
  | .degradeMachinesRefused => [machinesRefused]
  | .degradeBias => [biasProveUnproven]
  | .degradeNotEstablished => [notEstablished]
  | .degradeWarnings => [warnings]
  | .degradeBounds => [boundsCoverage]
  | .degradeWhy => [why]

/-- `decide`'s reads in every mode (SCHEDULE.json and each mode's `step_reads`). -/
private def decideReads : List Src := fsrc ([rows, machines, scopeObserved] ++ policyAll ++ biasAll)

/-- Each step's read set in a mode: SCHEDULE.json `reads` in build; MODES.json `step_reads` (schedule steps) and
`own_steps[].reads` in the other modes. A step a mode does not run reads nothing there. -/
def reads : Mode → StepId → List Src
  | .build, .bindReadings => [.live, .arg .resultReadings, .arg .manifest]
  | .build, .failOnWords => [.live, .arg .failOn, .arg .allowPartial]
  | .build, .machines => [.live, .arg .resultMachines, .arg .resultRows, .arg .resultA0]
  | .build, .rows => [.live, .field readings, .arg .resultRows, .arg .machineLeaves]
  | .build, .outcome => [.live, .field rows, .field machines]
  | .build, .scopeObserved => [.live, .arg .resultScopeObserved, .arg .resultReadings, .arg .resultA0]
  | .build, .frame => [.live] ++ fsrc [readings, rows, machines, outcome, policyFailOn, policyAllowPartial] ++
      [.arg .checkId, .arg .engine, .arg .manifest, .arg .settings, .arg .notObserved, .arg .confirmLeaves,
       .arg .resultCheckerVersion, .arg .resultCounts, .arg .resultA0, .arg .resultCheckerEntrySha256, .arg .result]
  | .build, .bounds => [.live] ++ fsrc [readings, machines, scopeObserved]
  | .build, .notEstablished => [.live] ++ fsrc [rows, readings, machines] ++ [.arg .manifest]
  | .build, .bias => [.live] ++ fsrc [rows, machines]
  | .build, .strictUnobservable => [.live] ++ fsrc ([notEstablished] ++ biasAll ++ [rows, machines, policyFailOn])
  | .build, .httpActions => [.live, .field notEstablished]
  | .build, .pgObservedNeeds => [.live, .field notEstablished]
  | .build, .withoutProviderManaged => [.live] ++ fsrc [notEstablished, readings]
  | .build, .withBecause => [.live] ++ fsrc [notEstablished, rows, readings, machines]
  | .build, .undecided => fsrc [notEstablished, profile]
  | .build, .warnings => [.live] ++ fsrc [rows, readings] ++ [.arg .result, .arg .manifest]
  | .build, .decide => decideReads
  | .build, .completion => fsrc [vocabulary, machines, rows, scopeObserved, notEstablished, policyExit] ++
      [.arg .collectedAt, .arg .loaded]
  | .build, .whyConsequences => [.live] ++ fsrc [rows, readings, machines]
  | .build, .words => [.live, .field rows]
  | .build, .flags => []
  | .attachRequirements, .attachRequirements => [.arg .rows] ++ fsrc [rows, profile]
  | .attachRequirements, .decide => decideReads
  | .attachRequirements, .attachPolicyPasses => fsrc (completionAll ++ [policyExit])
  | .replay, .replayUnchanged => fsrc [schema, policyFailOn] ++ [.arg .failOn]
  | .replay, .replayPolicyFailOn => fsrc policyAll ++ [.arg .failOn]
  | .replay, .notEstablished =>
      fsrc [rows, readings, vocabulary, machines, profile, inputFiles, obligationWords, notEstablished]
  | .replay, .strictUnobservable => fsrc ([notEstablished] ++ biasAll ++ [rows, machines, vocabulary]) ++
      [.arg .failOn]
  | .replay, .httpActions => fsrc [notEstablished, profile]
  | .replay, .pgObservedNeeds => fsrc [notEstablished, profile]
  | .replay, .withoutProviderManaged => fsrc [notEstablished, readings, profile]
  | .replay, .withBecause => fsrc [notEstablished, rows, readings, profile, machines]
  | .replay, .undecided => fsrc [notEstablished, profile]
  | .replay, .decide => decideReads
  | .replay, .completion => fsrc ([vocabulary, machines, rows, scopeObserved, notEstablished, policyExit] ++ snapshot)
  | .degrade, .degradeRows => fsrc [rows, readings] ++ [.arg .extra]
  | .degrade, .degradeCounts => fsrc [rows, counts]
  | .degrade, .degradeReadings => [.field readings, .arg .extra]
  | .degrade, .machines => fsrc [machines, vocabulary, rows, a0] ++ [.arg .extra]
  | .degrade, .outcome => fsrc [vocabulary, rows, machines]
  | .degrade, .degradeMachinesRefused => fsrc ([rows, machines] ++ policyAll)
  | .degrade, .degradeBias => fsrc (biasAll ++ [rows, machines])
  | .degrade, .degradeNotEstablished => [.field notEstablished, .arg .extra]
  | .degrade, .undecided => fsrc [notEstablished, profile]
  | .degrade, .degradeWarnings => fsrc [profile, rows, readings, warnings] ++ [.arg .extra]
  | .degrade, .degradeBounds => fsrc (boundsAll ++ [machines])
  | .degrade, .decide => decideReads
  | .degrade, .completion => fsrc ([vocabulary, machines, rows, scopeObserved, notEstablished, policyExit] ++ snapshot)
  | .degrade, .degradeWhy => [.field why, .arg .extra]
  | _, _ => []

/-- MODES.json's guards and `when` conditions, each a test of its read set. -/
inductive Guard where
  | attachRows | attachColour | attachCompletion | replayShape | degradeBias | warningsList | boundsDict | whyList
  deriving DecidableEq, Repr

/-- What each guard reads (MODES.json `guard.when`, `own_steps[].when`). -/
def guardReads : Guard → List Src
  | .attachRows => [.arg .rows]
  | .attachColour => fsrc ([colour] ++ policyAll)
  | .attachCompletion => fsrc completionAll
  | .replayShape => fsrc (biasAll ++ [notEstablished])
  | .degradeBias => fsrc biasAll
  | .warningsList => [.field warnings]
  | .boundsDict => fsrc boundsAll
  | .whyList => [.field why]

/-- The guards a step runs under in a mode (MODES.json `guard.steps`, `own_steps[].when`). -/
def guards : Mode → StepId → List Guard
  | .attachRequirements, .attachRequirements => [.attachRows]
  | .attachRequirements, .decide => [.attachColour]
  | .attachRequirements, .attachPolicyPasses => [.attachColour, .attachCompletion]
  | .replay, .notEstablished | .replay, .strictUnobservable | .replay, .httpActions
  | .replay, .pgObservedNeeds | .replay, .withoutProviderManaged | .replay, .withBecause
  | .replay, .undecided => [.replayShape]
  | .degrade, .degradeBias | .degrade, .degradeNotEstablished | .degrade, .undecided => [.degradeBias]
  | .degrade, .degradeWarnings => [.degradeBias, .warningsList]
  | .degrade, .degradeBounds => [.degradeBias, .boundsDict]
  | .degrade, .degradeWhy => [.whyList]
  | _, _ => []

end sets

/-- MODES.json `steps` per mode, in run order. -/
def recipe : Mode → List StepId
  | .build => [.bindReadings, .failOnWords, .machines, .rows, .outcome, .scopeObserved, .frame, .bounds,
      .notEstablished, .bias, .strictUnobservable, .httpActions, .pgObservedNeeds, .withoutProviderManaged,
      .withBecause, .undecided, .warnings, .decide, .completion, .whyConsequences, .words, .flags]
  | .attachRequirements => [.attachRequirements, .decide, .attachPolicyPasses]
  | .replay => [.replayUnchanged, .replayPolicyFailOn, .notEstablished, .strictUnobservable, .httpActions,
      .pgObservedNeeds, .withoutProviderManaged, .withBecause, .undecided, .decide, .completion]
  | .degrade => [.degradeRows, .degradeCounts, .degradeReadings, .machines, .outcome, .degradeMachinesRefused,
      .degradeBias, .degradeNotEstablished, .undecided, .degradeWarnings, .degradeBounds, .decide, .completion,
      .degradeWhy]

/-! ### What MODES.json states of a step's result -/

/-- An object's entries' value at a key (the first entry with that key). -/
def lookupKey (k : String) : List (String × Value) → Option Value
  | [] => none
  | (k', x) :: rest => if k' = k then some x else lookupKey k rest

/-- A JSON object's value at a key (the first entry with that key). -/
def getKey (k : String) : Value → Option Value
  | .obj m => lookupKey k m
  | _ => none

/-- `degrade.readings` (1876-1878): each key of `ks` present in the readings object set to null, every other key
carried. -/
def nullKeys (ks : List String) : Value → Value
  | .obj m => .obj (m.map fun kv => (kv.1, if kv.1 ∈ ks then .null else kv.2))
  | v => v

/-- The machine names of the `extra` argument (a JSON array of strings). -/
def extraNames : Option Value → List String
  | some (.arr xs) => xs.filterMap fun | .str s => some s | _ => none
  | _ => []

/-- A list field's entries (`warnings` is a list; anything else has none). -/
def entries : Option Value → List Value
  | some (.arr ws) => ws
  | _ => []

/-- A warning's `kind` and `machine` keys. -/
def kindOf (w : Value) : Option Value := getKey "kind" w
def machineOf (w : Value) : Option Value := getKey "machine" w

/-- The stored warnings `degrade.warnings` carries (1903-1905): every `declared_ignored` entry
(kept_declared_ignored, 1643) and every `dynamic_registration` entry whose machine is not in `extra`. -/
def kept (ex : List String) (w : Value) : Bool :=
  match kindOf w with
  | some (.str "declared_ignored") => true
  | some (.str "dynamic_registration") =>
    match machineOf w with
    | some (.str mch) => !(ex.contains mch)
    | _ => true
  | _ => false

/-- A model instance: whatever each step's helper computes from its view (the old core's helpers are not stated
here), what each guard decides, and the early return's two tests (1937-1939). -/
structure Impl where
  out : Mode → StepId → View → Field → Option Value
  guard : Guard → View → Bool
  isVerdict : Option Value → Bool
  sameFailOn : Option Value → Option Value → Bool
  /-- endpoint_warnings and limit_warnings over the rows that remain (1901-1902). -/
  fresh : View → List Value

/-- A step's result on a field of its write set: the helper's, except where MODES.json states it. -/
def Impl.step (I : Impl) (m : Mode) (i : StepId) (v : View) (f : Field) : Option Value :=
  match i, f with
  | .degradeReadings, _ => (v.field .readings).map (nullKeys (extraNames (v.arg .extra)))
  | .degradeWarnings, _ =>
    some (.arr (I.fresh v ++ (entries (v.field .warnings)).filter (kept (extraNames (v.arg .extra)))))
  | .completion, .snapCollectedAt => if m = .build then v.arg .collectedAt else v.field .snapCollectedAt
  | .completion, .snapLoadedState => if m = .build then v.arg .loaded else v.field .snapLoadedState
  | _, _ => I.out m i v f

/-- The envelope's own profile id string (`envelope.profile`; empty when absent or not a string). -/
def profStr (e : Env) : String :=
  match e.val .profile with
  | some (.str s) => s
  | _ => ""

/-- The profile id a step's write records: the live profile's when it reads the live profile, else the envelope's. -/
def tag (m : Mode) (i : StepId) (p : Live) (e : Env) : String :=
  if Src.live ∈ reads m i then p.id else profStr e

/-- One step, derived from its sets: it sees `view (reads m i)`, writes its write set and nothing else, and records
itself only when its write set is not empty. -/
def apply (I : Impl) (m : Mode) (p : Live) (a : Args) (i : StepId) (e : Env) : Env where
  val f := if f ∈ writes i then I.step m i (view (reads m i) p a e) f else e.val f
  log := if writes i = [] then e.log else (i.name, tag m i p e) :: e.log

/-- A step's guards all hold, each on its own read set. -/
def enabled (I : Impl) (m : Mode) (p : Live) (a : Args) (i : StepId) (e : Env) : Bool :=
  (guards m i).all fun g => I.guard g (view (guardReads g) p a e)

/-- A step in a run: applied when enabled, else the envelope is carried. -/
def stepRun (I : Impl) (m : Mode) (p : Live) (a : Args) (e : Env) (i : StepId) : Env :=
  if enabled I m p a i e then apply I m p a i e else e

/-- Steps in run order. -/
def run (I : Impl) (m : Mode) (p : Live) (a : Args) (steps : List StepId) (e : Env) : Env :=
  steps.foldl (stepRun I m p a) e

/-- replay's early return (1937-1939): the stored envelope is not a verdict, or its policy already carries this
fail-on; it reads `replay.unchanged`'s read set only. -/
def stops (I : Impl) (p : Live) (a : Args) (e : Env) : Bool :=
  let v := view (reads .replay .replayUnchanged) p a e
  !I.isVerdict (v.field .schema) || I.sameFailOn (v.field .policyFailOn) (v.arg .failOn)

/-- A mode's run from the stored envelope; replay returns the stored envelope itself on its early return. -/
def runMode (I : Impl) (m : Mode) (p : Live) (a : Args) (e : Env) : Env :=
  match m with
  | .replay => if stops I p a e then e else run I .replay p a (recipe .replay) e
  | m => run I m p a (recipe m) e

/-! ### The frame: a run changes only what its steps write -/

theorem apply_val_of_not_mem {I : Impl} {m p a i e} {f : Field} (h : f ∉ writes i) :
    (apply I m p a i e).val f = e.val f := by
  simp [apply, h]

theorem stepRun_val_of_not_mem {I : Impl} {m p a i e} {f : Field} (h : f ∉ writes i) :
    (stepRun I m p a e i).val f = e.val f := by
  unfold stepRun; split
  · exact apply_val_of_not_mem h
  · rfl

theorem run_val_of_not_mem {I : Impl} {m p a} {f : Field} :
    ∀ (steps : List StepId) (e : Env), (∀ i ∈ steps, f ∉ writes i) → (run I m p a steps e).val f = e.val f
  | [], _, _ => rfl
  | i :: rest, e, h => by
    simp only [run, List.foldl_cons]
    rw [show List.foldl (stepRun I m p a) (stepRun I m p a e i) rest = run I m p a rest (stepRun I m p a e i)
      from rfl, run_val_of_not_mem rest _ (fun j hj => h j (List.mem_cons_of_mem _ hj))]
    exact stepRun_val_of_not_mem (h i List.mem_cons_self)

theorem run_append (I : Impl) (m p a) (l₁ l₂ : List StepId) (e : Env) :
    run I m p a (l₁ ++ l₂) e = run I m p a l₂ (run I m p a l₁ e) := by
  simp [run, List.foldl_append]

theorem run_single (I : Impl) (m p a) (i : StepId) (x : Env) : run I m p a [i] x = stepRun I m p a x i := rfl

/-- The value of a field after `pre ++ [i] ++ post`, when `post` does not write it. -/
theorem run_val_split {I : Impl} {m p a} {pre post : List StepId} {i : StepId} {f : Field} {e : Env}
    (hpost : ∀ j ∈ post, f ∉ writes j) :
    (run I m p a (pre ++ [i] ++ post) e).val f = (stepRun I m p a (run I m p a pre e) i).val f := by
  rw [run_append, run_append, run_val_of_not_mem post _ hpost, run_single]

theorem stepRun_unguarded {I : Impl} {m p a} {i : StepId} {x : Env} (h : guards m i = []) :
    stepRun I m p a x i = apply I m p a i x := by
  simp [stepRun, enabled, h]

theorem apply_val_of_mem {I : Impl} {m p a i e} {f : Field} (h : f ∈ writes i) :
    (apply I m p a i e).val f = I.step m i (view (reads m i) p a e) f := by
  simp [apply, h]

theorem view_field_of_mem {rs : List Src} {p a e} {f : Field} (h : Src.field f ∈ rs) :
    (view rs p a e).field f = e.val f := by
  simp [view, h]

theorem view_arg_of_mem {rs : List Src} {p a e} {x : Arg} (h : Src.arg x ∈ rs) : (view rs p a e).arg x = a x := by
  simp [view, h]

theorem step_degradeReadings (I : Impl) (m : Mode) (v : View) (f : Field) :
    I.step m .degradeReadings v f = (v.field .readings).map (nullKeys (extraNames (v.arg .extra))) := rfl

theorem step_degradeWarnings (I : Impl) (m : Mode) (v : View) (f : Field) :
    I.step m .degradeWarnings v f =
      some (.arr (I.fresh v ++ (entries (v.field .warnings)).filter (kept (extraNames (v.arg .extra))))) := rfl

theorem step_completion_collectedAt (I : Impl) (m : Mode) (v : View) (h : m ≠ .build) :
    I.step m .completion v .snapCollectedAt = v.field .snapCollectedAt := by
  simp [Impl.step, h]

theorem step_completion_loadedState (I : Impl) (m : Mode) (v : View) (h : m ≠ .build) :
    I.step m .completion v .snapLoadedState = v.field .snapLoadedState := by
  simp [Impl.step, h]

/-- `replay.unchanged` writes nothing, so its step is the identity on every envelope, under any live profile,
arguments and model instance. -/
theorem apply_replayUnchanged (I : Impl) (m : Mode) (p : Live) (a : Args) (e : Env) :
    apply I m p a .replayUnchanged e = e := by
  cases e; simp [apply, writes]

/-! ### Agreement: two runs that see the same read sets -/

/-- Two (live profile, arguments, envelope) triples agree on a read set. -/
def Agree (A : List Src) (p₁ : Live) (a₁ : Args) (e₁ : Env) (p₂ : Live) (a₂ : Args) (e₂ : Env) : Prop :=
  (∀ f, Src.field f ∈ A → e₁.val f = e₂.val f) ∧ (∀ x, Src.arg x ∈ A → a₁ x = a₂ x) ∧ (Src.live ∈ A → p₁ = p₂)

theorem view_eq_of_agree {A rs : List Src} {p₁ a₁ e₁ p₂ a₂ e₂} (hs : ∀ s ∈ rs, s ∈ A)
    (h : Agree A p₁ a₁ e₁ p₂ a₂ e₂) : view rs p₁ a₁ e₁ = view rs p₂ a₂ e₂ := by
  obtain ⟨hf, ha, hl⟩ := h
  simp only [view, View.mk.injEq]
  refine ⟨funext fun f => ?_, funext fun x => ?_, ?_⟩
  · by_cases hm : Src.field f ∈ rs
    · simp [hm, hf f (hs _ hm)]
    · simp [hm]
  · by_cases hm : Src.arg x ∈ rs
    · simp [hm, ha x (hs _ hm)]
    · simp [hm]
  · by_cases hm : Src.live ∈ rs
    · simp [hm, hl (hs _ hm)]
    · simp [hm]

/-- What a run keeps for two pairs: they agree on `A`, and on every field they either agree or both still hold
their stored values. -/
def Keeps (A : List Src) (p₁ : Live) (a₁ : Args) (s₁ x₁ : Env) (p₂ : Live) (a₂ : Args) (s₂ x₂ : Env) : Prop :=
  Agree A p₁ a₁ x₁ p₂ a₂ x₂ ∧ ∀ f, x₁.val f = x₂.val f ∨ (x₁.val f = s₁.val f ∧ x₂.val f = s₂.val f)

theorem all_congr_mem {α : Type} {l : List α} {f g : α → Bool} (h : ∀ x ∈ l, f x = g x) : l.all f = l.all g := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.all_cons, h x List.mem_cons_self, ih (fun y hy => h y (List.mem_cons_of_mem _ hy))]

/-- A step whose read set and guards' read sets lie in `A` keeps `Keeps A`. -/
theorem stepRun_keeps {I : Impl} {m : Mode} {A : List Src} {p₁ a₁ s₁ x₁ p₂ a₂ s₂ x₂} {i : StepId}
    (hr : ∀ s ∈ reads m i, s ∈ A) (hg : ∀ g ∈ guards m i, ∀ s ∈ guardReads g, s ∈ A)
    (h : Keeps A p₁ a₁ s₁ x₁ p₂ a₂ s₂ x₂) :
    Keeps A p₁ a₁ s₁ (stepRun I m p₁ a₁ x₁ i) p₂ a₂ s₂ (stepRun I m p₂ a₂ x₂ i) := by
  obtain ⟨hA, hk⟩ := h
  have hv : view (reads m i) p₁ a₁ x₁ = view (reads m i) p₂ a₂ x₂ := view_eq_of_agree hr hA
  have hen : enabled I m p₁ a₁ i x₁ = enabled I m p₂ a₂ i x₂ := by
    unfold enabled
    exact all_congr_mem fun g hgm => by rw [view_eq_of_agree (hg g hgm) hA]
  unfold stepRun
  rw [hen]
  split
  · obtain ⟨hf, ha, hl⟩ := hA
    refine ⟨⟨fun f hfA => ?_, ha, hl⟩, fun f => ?_⟩
    · by_cases hw : f ∈ writes i
      · simp [apply, hw, hv]
      · simp [apply, hw, hf f hfA]
    · by_cases hw : f ∈ writes i
      · left; simp [apply, hw, hv]
      · have e₁ : (apply I m p₁ a₁ i x₁).val f = x₁.val f := apply_val_of_not_mem hw
        have e₂ : (apply I m p₂ a₂ i x₂).val f = x₂.val f := apply_val_of_not_mem hw
        rw [e₁, e₂]; exact hk f
  · exact ⟨hA, hk⟩

theorem run_keeps {I : Impl} {m : Mode} {A : List Src} {p₁ a₁ s₁ p₂ a₂ s₂} :
    ∀ (steps : List StepId) (x₁ x₂ : Env),
      (∀ i ∈ steps, (∀ s ∈ reads m i, s ∈ A) ∧ ∀ g ∈ guards m i, ∀ s ∈ guardReads g, s ∈ A) →
      Keeps A p₁ a₁ s₁ x₁ p₂ a₂ s₂ x₂ →
      Keeps A p₁ a₁ s₁ (run I m p₁ a₁ steps x₁) p₂ a₂ s₂ (run I m p₂ a₂ steps x₂)
  | [], _, _, _, h => h
  | i :: rest, x₁, x₂, hs, h => by
    have hi := hs i List.mem_cons_self
    exact run_keeps rest _ _ (fun j hj => hs j (List.mem_cons_of_mem _ hj)) (stepRun_keeps hi.1 hi.2 h)

/-! ### Live-profile independence -/

theorem view_live_irrel {rs : List Src} (h : Src.live ∉ rs) (p q : Live) (a : Args) (e : Env) :
    view rs p a e = view rs q a e := by
  simp [view, h]

theorem run_live_irrel {I : Impl} {m : Mode} (p q : Live) (a : Args) :
    ∀ (steps : List StepId) (e : Env),
      (∀ i ∈ steps, Src.live ∉ reads m i ∧ ∀ g ∈ guards m i, Src.live ∉ guardReads g) →
      run I m p a steps e = run I m q a steps e
  | [], _, _ => rfl
  | i :: rest, e, h => by
    have hi := h i List.mem_cons_self
    have hs : stepRun I m p a e i = stepRun I m q a e i := by
      have hen : enabled I m p a i e = enabled I m q a i e := by
        unfold enabled
        exact all_congr_mem fun g hg => by rw [view_live_irrel (hi.2 g hg)]
      unfold stepRun
      rw [hen]
      split
      · simp [apply, tag, hi.1, view_live_irrel hi.1 p q]
      · rfl
    simp only [run, List.foldl_cons, hs]
    exact run_live_irrel p q a rest _ (fun j hj => h j (List.mem_cons_of_mem _ hj))

/-! ### Replay (P-G2-REPLAY-STORED's model child) -/

/-- The stored fields replay reads (MODES.json replay `reads`, and the schema, policy, not_established and
scope_observed fields its guards, `decide` and `completion` read), as field parts. -/
def replayFields : List Field :=
  [.vocabulary, .machines, .rows, .readings, .profile, .inputFiles, .obligationWords, .biasProveUnproven, .biasRest,
   .snapCollectedAt, .snapLoadedState, .schema, .policyFailOn, .policyAllowPartial, .policyExit, .policyReason,
   .notEstablished, .scopeObserved]

/-- replay's whole read set: `replayFields` and the requested fail-on. -/
def replayReads : List Src := replayFields.map Src.field ++ [.arg .failOn]

/-- MODES.json replay `dirty`. -/
def replayDirty : List String :=
  ["policy.fail_on", "not_established", "undecided_by_cause", "colour", "policy.exit", "policy.reason", "completion"]

/-- Bounded data lemma (`decide` over the replay recipe's eleven steps): every step's read set, and every read set
of its guards, lies in `replayReads`. -/
theorem replay_reads_within :
    ∀ i ∈ recipe .replay, (∀ s ∈ reads .replay i, s ∈ replayReads) ∧
      ∀ g ∈ guards .replay i, ∀ s ∈ guardReads g, s ∈ replayReads := by decide

/-- Bounded data lemma (`decide`): no replay step or guard reads the live profile. -/
theorem replay_reads_no_live :
    ∀ i ∈ recipe .replay, Src.live ∉ reads .replay i ∧ ∀ g ∈ guards .replay i, Src.live ∉ guardReads g := by decide

/-- Bounded data lemma (`decide`): every field part a replay step writes answers to a name in `replayDirty`, and
every name there is written by some replay step. -/
theorem replay_writes_dirty :
    (∀ i ∈ recipe .replay, ∀ f ∈ writes i, ∃ n ∈ f.names, n ∈ replayDirty) ∧
      ∀ n ∈ replayDirty, ∃ i ∈ recipe .replay, ∃ f ∈ writes i, n ∈ f.names := by decide

theorem agree_replayReads {p₁ p₂ : Live} {a₁ a₂ : Args} {e₁ e₂ : Env}
    (hf : ∀ f ∈ replayFields, e₁.val f = e₂.val f) (ha : a₁ .failOn = a₂ .failOn) :
    Agree replayReads p₁ a₁ e₁ p₂ a₂ e₂ := by
  refine ⟨fun f hm => hf f ?_, fun x hm => ?_, fun hm => ?_⟩
  · simpa [replayReads] using hm
  · have : x = .failOn := by simpa [replayReads] using hm
    subst this; exact ha
  · simp [replayReads] at hm

/-- replay's early return is the identity on the envelope (1937-1939): when the stored envelope is not a verdict
or already carries this fail-on, the run returns it as it is. -/
theorem replay_early_return (I : Impl) (p : Live) (a : Args) (e : Env) (h : stops I p a e = true) :
    runMode I .replay p a e = e := by
  simp [runMode, h]

/-- Replay never reads a live profile: under any two live profiles the run gives the same envelope, record of
written steps included. -/
theorem replay_live_independent (I : Impl) (p q : Live) (a : Args) (e : Env) :
    runMode I .replay p a e = runMode I .replay q a e := by
  have hs : stops I p a e = stops I q a e := by
    simp only [stops, view_live_irrel (by decide : Src.live ∉ reads .replay .replayUnchanged) p q]
  simp only [runMode, hs, run_live_irrel (I := I) p q a _ e replay_reads_no_live]

/-- Replay non-interference: two runs whose stored envelopes agree on `replayFields` and whose requested fail-on
is the same, whatever their live profiles, other arguments and other fields, agree on every field of
`replayFields`, and on every other field either agree or each still holds its own stored value. -/
theorem replay_noninterference (I : Impl) (p₁ p₂ : Live) (a₁ a₂ : Args) (e₁ e₂ : Env)
    (hf : ∀ f ∈ replayFields, e₁.val f = e₂.val f) (ha : a₁ .failOn = a₂ .failOn) :
    (∀ f ∈ replayFields, (runMode I .replay p₁ a₁ e₁).val f = (runMode I .replay p₂ a₂ e₂).val f) ∧
    ∀ f, (runMode I .replay p₁ a₁ e₁).val f = (runMode I .replay p₂ a₂ e₂).val f ∨
      ((runMode I .replay p₁ a₁ e₁).val f = e₁.val f ∧ (runMode I .replay p₂ a₂ e₂).val f = e₂.val f) := by
  have hA := agree_replayReads (p₁ := p₁) (p₂ := p₂) hf ha
  have hs : stops I p₁ a₁ e₁ = stops I p₂ a₂ e₂ := by
    unfold stops
    rw [view_eq_of_agree (by decide) hA]
  have hmem : ∀ f, Src.field f ∈ replayReads → f ∈ replayFields := fun f h => by simpa [replayReads] using h
  by_cases hst : stops I p₁ a₁ e₁ = true
  · have hst₂ : stops I p₂ a₂ e₂ = true := by rw [← hs]; exact hst
    rw [replay_early_return I p₁ a₁ e₁ hst, replay_early_return I p₂ a₂ e₂ hst₂]
    exact ⟨hf, fun f => Or.inr ⟨rfl, rfl⟩⟩
  · have hst₂ : ¬ stops I p₂ a₂ e₂ = true := by rw [← hs]; exact hst
    have hr₁ : runMode I .replay p₁ a₁ e₁ = run I .replay p₁ a₁ (recipe .replay) e₁ := by simp [runMode, hst]
    have hr₂ : runMode I .replay p₂ a₂ e₂ = run I .replay p₂ a₂ (recipe .replay) e₂ := by simp [runMode, hst₂]
    rw [hr₁, hr₂]
    have hk := run_keeps (I := I) (m := .replay) (s₁ := e₁) (s₂ := e₂) (recipe .replay) e₁ e₂ replay_reads_within
      ⟨hA, fun f => Or.inr ⟨rfl, rfl⟩⟩
    exact ⟨fun f hfm => hk.1.1 f (by simp [replayReads, hfm]), hk.2⟩

/-- Replay changes no field outside MODES.json replay `dirty`; in particular it never fills an absent field
outside it. -/
theorem replay_frame (I : Impl) (p : Live) (a : Args) (e : Env) (f : Field) (hf : ∀ n ∈ f.names, n ∉ replayDirty) :
    (runMode I .replay p a e).val f = e.val f := by
  simp only [runMode]
  split
  · rfl
  · refine run_val_of_not_mem _ _ fun i hi hw => ?_
    obtain ⟨n, hn, hd⟩ := replay_writes_dirty.1 i hi f hw
    exact hf n hn hd

/-- Replay never fills an absent field outside `dirty`. -/
theorem replay_no_fill (I : Impl) (p : Live) (a : Args) (e : Env) (f : Field)
    (hf : ∀ n ∈ f.names, n ∉ replayDirty) (habs : e.val f = none) : (runMode I .replay p a e).val f = none := by
  rw [replay_frame I p a e f hf, habs]

/-- Steps all guarded by `g` are all skipped while `g` fails, since a skipped step carries the envelope. -/
theorem run_skip {I : Impl} {m : Mode} {p : Live} {a : Args} {g : Guard} :
    ∀ (steps : List StepId) (x : Env), (∀ i ∈ steps, g ∈ guards m i) →
      I.guard g (view (guardReads g) p a x) = false → run I m p a steps x = x
  | [], _, _, _ => rfl
  | i :: rest, x, hs, hg => by
    have hoff : enabled I m p a i x = false := by
      simp only [enabled, List.all_eq_false]
      exact ⟨g, hs i List.mem_cons_self, by simp [hg]⟩
    have hx : stepRun I m p a x i = x := by simp [stepRun, hoff]
    simp only [run, List.foldl_cons, hx]
    exact run_skip rest x (fun j hj => hs j (List.mem_cons_of_mem _ hj)) hg

theorem view_eq_of_val {rs : List Src} {p : Live} {a : Args} {x e : Env}
    (h : ∀ f, Src.field f ∈ rs → x.val f = e.val f) : view rs p a x = view rs p a e := by
  have hf : (fun f => if Src.field f ∈ rs then x.val f else none) =
      (fun f => if Src.field f ∈ rs then e.val f else none) := by
    funext f
    by_cases hm : Src.field f ∈ rs
    · simp [hm, h f hm]
    · simp [hm]
  simp only [view, hf]

/-- When replay's guard (bias is a dict and not_established a list, 1942) fails on the stored envelope, replay
leaves not_established and undecided_by_cause as stored: an absent one stays absent. -/
theorem replay_guard_off (I : Impl) (p : Live) (a : Args) (e : Env)
    (hg : I.guard .replayShape (view (guardReads .replayShape) p a e) = false) :
    (runMode I .replay p a e).val .notEstablished = e.val .notEstablished ∧
    (runMode I .replay p a e).val .undecidedByCause = e.val .undecidedByCause := by
  by_cases hst : stops I p a e = true
  · rw [replay_early_return I p a e hst]; exact ⟨rfl, rfl⟩
  · have hr : runMode I .replay p a e = run I .replay p a (recipe .replay) e := by simp [runMode, hst]
    have hsplit : recipe .replay = [.replayUnchanged, .replayPolicyFailOn] ++ ([.notEstablished,
        .strictUnobservable, .httpActions, .pgObservedNeeds, .withoutProviderManaged, .withBecause, .undecided] ++
        [.decide, .completion]) := rfl
    have hpre : ∀ f, Src.field f ∈ guardReads .replayShape →
        (run I .replay p a [.replayUnchanged, .replayPolicyFailOn] e).val f = e.val f := by
      intro f hf
      exact run_val_of_not_mem _ _ fun i hi hw => by
        simp [guardReads, fsrc, biasAll] at hf
        rcases hf with rfl | rfl | rfl <;> simp at hi <;> rcases hi with rfl | rfl <;> simp [writes] at hw
    have hskip := run_skip (I := I) (m := .replay) (p := p) (a := a) (g := .replayShape) [.notEstablished,
        .strictUnobservable, .httpActions, .pgObservedNeeds, .withoutProviderManaged, .withBecause, .undecided]
        (run I .replay p a [.replayUnchanged, .replayPolicyFailOn] e) (by decide)
        (by rw [view_eq_of_val hpre]; exact hg)
    rw [hr, hsplit, run_append, run_append, hskip]
    constructor
    · rw [run_val_of_not_mem _ _ (by decide), run_val_of_not_mem _ _ (by decide)]
    · rw [run_val_of_not_mem _ _ (by decide), run_val_of_not_mem _ _ (by decide)]

/-! ### Degrade (P-G2-DEGRADE-PRESERVES's model child) -/

/-- MODES.json degrade `dirty`: the 16 fields. -/
def degradeDirty : List String :=
  ["rows", "counts", "readings", "machines", "outcome", "machines_refused", "bias.prove_unproven", "not_established",
   "undecided_by_cause", "warnings", "bounds.coverage", "colour", "policy.exit", "policy.reason", "completion", "why"]

/-- Bounded data lemma (`decide` over the degrade recipe's fourteen steps): every field part a degrade step writes
answers to a name in `degradeDirty`, and every one of the 16 names is written by some degrade step. -/
theorem degrade_writes_dirty :
    (∀ i ∈ recipe .degrade, ∀ f ∈ writes i, ∃ n ∈ f.names, n ∈ degradeDirty) ∧
      ∀ n ∈ degradeDirty, ∃ i ∈ recipe .degrade, ∃ f ∈ writes i, n ∈ f.names := by decide

/-- The degrade frame: degrade changes no field outside the 16 of `degradeDirty`. -/
theorem degrade_frame (I : Impl) (p : Live) (a : Args) (e : Env) (f : Field)
    (hf : ∀ n ∈ f.names, n ∉ degradeDirty) : (runMode I .degrade p a e).val f = e.val f := by
  refine run_val_of_not_mem _ _ fun i hi hw => ?_
  obtain ⟨n, hn, hd⟩ := degrade_writes_dirty.1 i hi f hw
  exact hf n hn hd

theorem degrade_split_readings :
    recipe .degrade = [.degradeRows, .degradeCounts] ++ [.degradeReadings] ++
      [.machines, .outcome, .degradeMachinesRefused, .degradeBias, .degradeNotEstablished, .undecided,
       .degradeWarnings, .degradeBounds, .decide, .completion, .degradeWhy] := rfl

/-- degrade's readings are the stored readings with each machine key of `extra` set to null (1876-1878). -/
theorem degrade_readings (I : Impl) (p : Live) (a : Args) (e : Env) :
    (runMode I .degrade p a e).val .readings = (e.val .readings).map (nullKeys (extraNames (a .extra))) := by
  show (run I .degrade p a (recipe .degrade) e).val .readings = _
  have h0 : (run I .degrade p a [.degradeRows, .degradeCounts] e).val .readings = e.val .readings :=
    run_val_of_not_mem _ _ (by decide)
  rw [degrade_split_readings, run_val_split (by decide), stepRun_unguarded (m := .degrade) (i := .degradeReadings) rfl,
    apply_val_of_mem (by decide), step_degradeReadings,
    view_field_of_mem (by decide : Src.field .readings ∈ reads .degrade .degradeReadings),
    view_arg_of_mem (by decide : Src.arg .extra ∈ reads .degrade .degradeReadings), h0]

theorem degrade_split_warnings :
    recipe .degrade = [.degradeRows, .degradeCounts, .degradeReadings, .machines, .outcome, .degradeMachinesRefused,
      .degradeBias, .degradeNotEstablished, .undecided] ++ [.degradeWarnings] ++
      [.degradeBounds, .decide, .completion, .degradeWhy] := rfl

/-- degrade keeps every stored warning `kept` names (1903-1905). -/
theorem degrade_keeps (I : Impl) (p : Live) (a : Args) (e : Env) (w : Value)
    (hw : w ∈ entries (e.val .warnings)) (hk : kept (extraNames (a .extra)) w = true) :
    w ∈ entries ((runMode I .degrade p a e).val .warnings) := by
  show w ∈ entries ((run I .degrade p a (recipe .degrade) e).val .warnings)
  have h0 : (run I .degrade p a [.degradeRows, .degradeCounts, .degradeReadings, .machines, .outcome,
      .degradeMachinesRefused, .degradeBias, .degradeNotEstablished, .undecided] e).val .warnings = e.val .warnings :=
    run_val_of_not_mem _ _ (by decide)
  rw [degrade_split_warnings, run_val_split (by decide)]
  unfold stepRun
  split
  · rw [apply_val_of_mem (by decide), step_degradeWarnings,
      view_field_of_mem (by decide : Src.field .warnings ∈ reads .degrade .degradeWarnings),
      view_arg_of_mem (by decide : Src.arg .extra ∈ reads .degrade .degradeWarnings), h0]
    simp only [entries, List.mem_append, List.mem_filter]
    exact Or.inr ⟨hw, hk⟩
  · rw [h0]; exact hw

/-- degrade keeps every stored `declared_ignored` warning. -/
theorem degrade_keeps_declared_ignored (I : Impl) (p : Live) (a : Args) (e : Env) (w : Value)
    (hw : w ∈ entries (e.val .warnings)) (hk : kindOf w = some (.str "declared_ignored")) :
    w ∈ entries ((runMode I .degrade p a e).val .warnings) :=
  degrade_keeps I p a e w hw (by simp [kept, hk])

/-- degrade keeps every stored `dynamic_registration` warning of a machine not in `extra`. -/
theorem degrade_keeps_dynamic_registration (I : Impl) (p : Live) (a : Args) (e : Env) (w : Value) (mch : String)
    (hw : w ∈ entries (e.val .warnings)) (hk : kindOf w = some (.str "dynamic_registration"))
    (hm : machineOf w = some (.str mch)) (hx : mch ∉ extraNames (a .extra)) :
    w ∈ entries ((runMode I .degrade p a e).val .warnings) :=
  degrade_keeps I p a e w hw (by simp [kept, hk, hm, hx])

theorem degrade_split_completion :
    recipe .degrade = [.degradeRows, .degradeCounts, .degradeReadings, .machines, .outcome, .degradeMachinesRefused,
      .degradeBias, .degradeNotEstablished, .undecided, .degradeWarnings, .degradeBounds, .decide] ++ [.completion] ++
      [.degradeWhy] := rfl

/-- degrade rebuilds completion from the stored snapshot (1911-1913): the completion step reads the snapshot's
`collected_at` and `loaded_state` and no argument, and the result's snapshot carries the stored two. -/
theorem degrade_completion (I : Impl) (p : Live) (a : Args) (e : Env) :
    (∀ x, Src.arg x ∉ reads .degrade .completion) ∧ Src.field .snapCollectedAt ∈ reads .degrade .completion ∧
    Src.field .snapLoadedState ∈ reads .degrade .completion ∧
    (runMode I .degrade p a e).val .snapCollectedAt = e.val .snapCollectedAt ∧
    (runMode I .degrade p a e).val .snapLoadedState = e.val .snapLoadedState := by
  refine ⟨fun x => by cases x <;> decide, by decide, by decide, ?_, ?_⟩
  · show (run I .degrade p a (recipe .degrade) e).val _ = _
    rw [degrade_split_completion, run_val_split (by decide),
      stepRun_unguarded (m := .degrade) (i := .completion) rfl, apply_val_of_mem (by decide),
      step_completion_collectedAt _ _ _ (by decide),
      view_field_of_mem (by decide : Src.field .snapCollectedAt ∈ reads .degrade .completion)]
    exact run_val_of_not_mem _ _ (by decide)
  · show (run I .degrade p a (recipe .degrade) e).val _ = _
    rw [degrade_split_completion, run_val_split (by decide),
      stepRun_unguarded (m := .degrade) (i := .completion) rfl, apply_val_of_mem (by decide),
      step_completion_loadedState _ _ _ (by decide),
      view_field_of_mem (by decide : Src.field .snapLoadedState ∈ reads .degrade .completion)]
    exact run_val_of_not_mem _ _ (by decide)

theorem lookupKey_nullKeys_of_not_mem {ks : List String} {k : String} (h : k ∉ ks) :
    ∀ m : List (String × Value),
      lookupKey k (m.map fun kv => (kv.1, if kv.1 ∈ ks then .null else kv.2)) = lookupKey k m
  | [] => rfl
  | (k', x) :: rest => by
    by_cases hk : k' = k
    · subst hk; simp [lookupKey, h]
    · simp [lookupKey, hk, lookupKey_nullKeys_of_not_mem h rest]

theorem lookupKey_nullKeys_of_mem {ks : List String} {k : String} (h : k ∈ ks) :
    ∀ m : List (String × Value), lookupKey k m ≠ none →
      lookupKey k (m.map fun kv => (kv.1, if kv.1 ∈ ks then .null else kv.2)) = some .null
  | [], hv => absurd rfl hv
  | (k', x) :: rest, hv => by
    by_cases hk : k' = k
    · subst hk; simp [lookupKey, h]
    · simp only [lookupKey, hk, ↓reduceIte, List.map_cons] at hv ⊢
      exact lookupKey_nullKeys_of_mem h rest hv

theorem getKey_nullKeys_of_not_mem (ks : List String) (k : String) (h : k ∉ ks) (v : Value) :
    getKey k (nullKeys ks v) = getKey k v := by
  cases v with
  | obj m => exact lookupKey_nullKeys_of_not_mem h m
  | _ => rfl

theorem getKey_nullKeys_of_mem (ks : List String) (k : String) (h : k ∈ ks) (v : Value) (hv : getKey k v ≠ none) :
    getKey k (nullKeys ks v) = some .null := by
  cases v with
  | obj m => exact lookupKey_nullKeys_of_mem h m hv
  | _ => exact absurd rfl hv

/-- degrade sets to null exactly the readings of the machines in `extra` that the stored readings carry, and keeps
every other machine's reading. -/
theorem degrade_nulls_only_extra (I : Impl) (p : Live) (a : Args) (e : Env) (k : String) :
    (k ∉ extraNames (a .extra) →
      ((runMode I .degrade p a e).val .readings).bind (getKey k) = (e.val .readings).bind (getKey k)) ∧
    (k ∈ extraNames (a .extra) → (e.val .readings).bind (getKey k) ≠ none →
      ((runMode I .degrade p a e).val .readings).bind (getKey k) = some .null) := by
  rw [degrade_readings]
  constructor
  · intro hk
    cases e.val .readings with
    | none => rfl
    | some v => exact getKey_nullKeys_of_not_mem _ _ hk v
  · intro hk hv
    cases h : e.val .readings with
    | none => rw [h] at hv; exact absurd rfl hv
    | some v =>
      rw [h] at hv
      exact getKey_nullKeys_of_mem _ _ hk v hv

/-- replay rebuilds completion from the stored snapshot too (1959-1961): its snapshot carries the stored two. -/
theorem replay_snapshot (I : Impl) (p : Live) (a : Args) (e : Env) :
    (runMode I .replay p a e).val .snapCollectedAt = e.val .snapCollectedAt ∧
    (runMode I .replay p a e).val .snapLoadedState = e.val .snapLoadedState := by
  by_cases hst : stops I p a e = true
  · rw [replay_early_return I p a e hst]; exact ⟨rfl, rfl⟩
  · have hr : runMode I .replay p a e = run I .replay p a (recipe .replay) e := by simp [runMode, hst]
    have hsplit : recipe .replay = [.replayUnchanged, .replayPolicyFailOn, .notEstablished, .strictUnobservable,
        .httpActions, .pgObservedNeeds, .withoutProviderManaged, .withBecause, .undecided, .decide] ++
        [.completion] ++ [] := rfl
    rw [hr, hsplit]
    constructor
    · rw [run_val_split (by decide), stepRun_unguarded (m := .replay) (i := .completion) rfl,
        apply_val_of_mem (by decide), step_completion_collectedAt _ _ _ (by decide),
        view_field_of_mem (by decide : Src.field .snapCollectedAt ∈ reads .replay .completion)]
      exact run_val_of_not_mem _ _ (by decide)
    · rw [run_val_split (by decide), stepRun_unguarded (m := .replay) (i := .completion) rfl,
        apply_val_of_mem (by decide), step_completion_loadedState _ _ _ (by decide),
        view_field_of_mem (by decide : Src.field .snapLoadedState ∈ reads .replay .completion)]
      exact run_val_of_not_mem _ _ (by decide)

/-! ### Agreement with grammar/G2.lean -/

/-- A step as G2.lean records it in a mode: its id, and the live profile as its source exactly when its read set
names the live profile. -/
def toG2 (m : Mode) (i : StepId) : Assure.G2.Step :=
  ⟨i.name, if Src.live ∈ reads m i then .liveProfile else .storedEnvelope⟩

/-- The projection to G2.lean's envelope: the profile id string and the record of written steps. -/
def proj (e : Env) : Assure.G2.Envelope := ⟨profStr e, e.log⟩

/-- Bounded data lemma (`decide` over the four recipes): this model's recipes are G2.lean's, step for step and
source for source. -/
theorem recipe_toG2 : ∀ m, (recipe m).map (toG2 m) = Assure.G2.recipe m := by
  intro m; cases m <;> decide

theorem writes_ne_nil : ∀ i, i ≠ .replayUnchanged → writes i ≠ [] := by
  intro i; cases i <;> simp [writes, policyAll, biasAll, boundsAll, completionAll]

theorem profile_written_only_by_frame : ∀ i, Field.profile ∈ writes i → i = .frame := by
  intro i; cases i <;> decide

/-- A step that writes something and not the profile id agrees with G2.lean's `Step.apply` under the projection. -/
theorem apply_agrees (I : Impl) (m : Mode) (p : Live) (a : Args) (i : StepId) (e : Env)
    (hw : writes i ≠ []) (hp : Field.profile ∉ writes i) :
    proj (apply I m p a i e) = Assure.G2.Step.apply p.toG2 (toG2 m i) (proj e) := by
  by_cases hl : Src.live ∈ reads m i <;>
    simp [proj, apply, profStr, hw, hp, tag, hl, toG2, Assure.G2.Step.apply, Live.toG2]

/-- Every step other than `replay.unchanged` and `frame` agrees with G2.lean's `Step.apply` under the projection,
in every mode, on every envelope and live profile. -/
theorem apply_agrees_G2 (I : Impl) (m : Mode) (p : Live) (a : Args) (i : StepId) (e : Env)
    (h₁ : i ≠ .replayUnchanged) (h₂ : i ≠ .frame) :
    proj (apply I m p a i e) = Assure.G2.Step.apply p.toG2 (toG2 m i) (proj e) :=
  apply_agrees I m p a i e (writes_ne_nil i h₁) fun h => h₂ (profile_written_only_by_frame i h)

/-- `frame` agrees with G2.lean's `Step.apply` on the record of written steps; its profile id is what `frame`
writes, where G2.lean keeps the old one. -/
theorem apply_frame_written (I : Impl) (m : Mode) (p : Live) (a : Args) (e : Env) :
    (proj (apply I m p a .frame e)).written = (Assure.G2.Step.apply p.toG2 (toG2 m .frame) (proj e)).written := by
  by_cases hl : Src.live ∈ reads m .frame <;>
    simp [proj, apply, writes, tag, hl, toG2, Assure.G2.Step.apply, Live.toG2]

/-- G2.lean's `Step.apply` is never the identity: every step, `replay.unchanged` included, records a write. -/
theorem g2_apply_ne (p : Assure.G2.Profile) (s : Assure.G2.Step) (e : Assure.G2.Envelope) :
    Assure.G2.Step.apply p s e ≠ e := by
  intro h
  have := congrArg (fun x => x.written.length) h
  cases hs : s.source <;> simp [Assure.G2.Step.apply, hs] at this

/-- The side finding as a witness: on the empty envelope, G2.lean's `Step.apply` at replay's first step,
`replay.unchanged`, is not the identity, while this model's is (`apply_replayUnchanged`). -/
theorem g2_replayUnchanged_witness :
    ∃ (p : Assure.G2.Profile) (e : Assure.G2.Envelope) (s : Assure.G2.Step),
      (Assure.G2.recipe .replay).head? = some s ∧ s.name = "replay.unchanged" ∧ Assure.G2.Step.apply p s e ≠ e :=
  ⟨⟨"", []⟩, ⟨"", []⟩, ⟨"replay.unchanged", .storedEnvelope⟩, rfl, rfl, g2_apply_ne _ _ _⟩

/-- With every guard holding, a run of steps other than `replay.unchanged` and `frame` agrees with G2.lean's `run`
under the projection. -/
theorem run_agrees_G2 (I : Impl) (m : Mode) (p : Live) (a : Args) (hI : ∀ g v, I.guard g v = true) :
    ∀ (steps : List StepId) (e : Env), (∀ i ∈ steps, i ≠ .replayUnchanged ∧ i ≠ .frame) →
      proj (run I m p a steps e) = Assure.G2.run p.toG2 (proj e) (steps.map (toG2 m))
  | [], _, _ => rfl
  | i :: rest, e, h => by
    have hi := h i List.mem_cons_self
    have hen : stepRun I m p a e i = apply I m p a i e := by simp [stepRun, enabled, hI]
    simp only [run, List.foldl_cons, List.map_cons, Assure.G2.run] at *
    rw [hen]
    have ih := run_agrees_G2 I m p a hI rest (apply I m p a i e) fun j hj => h j (List.mem_cons_of_mem _ hj)
    simp only [run] at ih
    rw [ih, apply_agrees_G2 I m p a i e hi.1 hi.2]
    rfl

/-- With every guard holding, attach_requirements and degrade agree with G2.lean's runs of the same recipes under
the projection, on every envelope and live profile. -/
theorem runMode_agrees_G2 (I : Impl) (m : Mode) (p : Live) (a : Args) (e : Env) (hI : ∀ g v, I.guard g v = true)
    (hm : m = .attachRequirements ∨ m = .degrade) :
    proj (runMode I m p a e) = Assure.G2.run p.toG2 (proj e) (Assure.G2.recipe m) := by
  rcases hm with rfl | rfl
  · rw [← recipe_toG2]; exact run_agrees_G2 I _ p a hI _ e (by decide)
  · rw [← recipe_toG2]; exact run_agrees_G2 I _ p a hI _ e (by decide)

theorem g2_run_written_length (p : Assure.G2.Profile) :
    ∀ (steps : List Assure.G2.Step) (e : Assure.G2.Envelope),
      (Assure.G2.run p e steps).written.length = steps.length + e.written.length
  | [], _ => by simp [Assure.G2.run]
  | s :: rest, e => by
    have ih := g2_run_written_length p rest (s.apply p e)
    simp only [Assure.G2.run, List.foldl_cons] at ih ⊢
    rw [ih]
    cases hs : s.source <;> simp [Assure.G2.Step.apply, hs] <;> omega

/-- The side finding over whole runs: with every guard holding and no early return, this model's replay agrees with
G2.lean's run of replay's steps after `replay.unchanged`, and G2.lean's run of the whole replay recipe records one
write more, the one `replay.unchanged` should not make. -/
theorem replay_vs_G2 (I : Impl) (p : Live) (a : Args) (e : Env) (hI : ∀ g v, I.guard g v = true)
    (hs : stops I p a e = false) :
    proj (runMode I .replay p a e) = Assure.G2.run p.toG2 (proj e) (Assure.G2.recipe .replay).tail ∧
    (Assure.G2.run p.toG2 (proj e) (Assure.G2.recipe .replay)).written.length =
      (proj (runMode I .replay p a e)).written.length + 1 := by
  have hr : runMode I .replay p a e = run I .replay p a (recipe .replay).tail (stepRun I .replay p a e .replayUnchanged) := by
    simp [runMode, hs, recipe, run]
  have hu : stepRun I .replay p a e .replayUnchanged = e := by
    unfold stepRun; split
    · exact apply_replayUnchanged I _ p a e
    · rfl
  have hmain : proj (runMode I .replay p a e) = Assure.G2.run p.toG2 (proj e) (Assure.G2.recipe .replay).tail := by
    rw [hr, hu, ← recipe_toG2, ← List.map_tail]
    exact run_agrees_G2 I _ p a hI _ e (by decide)
  refine ⟨hmain, ?_⟩
  rw [hmain, g2_run_written_length, g2_run_written_length]
  simp [Assure.G2.recipe]
  omega

/-- A model instance whose every helper writes the string `s` and whose guards all hold; its early return never
fires. -/
def constImpl (s : String) : Impl where
  out _ _ _ _ := some (.str s)
  guard _ _ := true
  isVerdict _ := true
  sameFailOn _ _ := false
  fresh _ := []

/-- The empty envelope. -/
def emptyEnv : Env := ⟨fun _ => none, []⟩

/-- The live profile with id `s`. -/
def liveOf (s : String) : Live := ⟨s, [], fun _ => none⟩

/-- `frame` is the one step besides `replay.unchanged` where the projection disagrees with G2.lean's `Step.apply`:
`frame` writes `profile` (SCHEDULE.json), while G2.lean's step keeps the envelope's profile id. A witness. -/
theorem frame_disagrees_G2 :
    ∃ (I : Impl) (p : Live) (a : Args) (e : Env),
      proj (apply I .build p a .frame e) ≠ Assure.G2.Step.apply p.toG2 (toG2 .build .frame) (proj e) := by
  refine ⟨constImpl "written", liveOf "", fun _ => none, emptyEnv, fun h => ?_⟩
  have := congrArg Assure.G2.Envelope.profile h
  have hl : Src.live ∈ reads .build .frame := by decide
  simp [proj, apply, profStr, writes, constImpl, Impl.step, emptyEnv, toG2, Assure.G2.Step.apply, hl] at this

/-- Replay's result carries the fields it does not write, so two stored envelopes that agree on `replayFields` can
give different results: equality holds on `replayFields` (`replay_noninterference`), not on the whole envelope.
A witness, on the early return. -/
theorem replay_carries_other_fields :
    ∃ (I : Impl) (p : Live) (a : Args) (e₁ e₂ : Env), (∀ f ∈ replayFields, e₁.val f = e₂.val f) ∧
      runMode I .replay p a e₁ ≠ runMode I .replay p a e₂ := by
  let I : Impl := { constImpl "" with isVerdict := fun _ => false }
  let e₂ : Env := ⟨fun f => if f = .flags then some .null else none, []⟩
  refine ⟨I, liveOf "", fun _ => none, emptyEnv, e₂, fun f hf => ?_, fun h => ?_⟩
  · have : f ≠ .flags := by intro hfl; subst hfl; simp [replayFields] at hf
    simp [emptyEnv, e₂, this]
  · rw [replay_early_return I _ _ _ (by simp [stops, I]), replay_early_return I _ _ _ (by simp [stops, I])] at h
    have := congrFun (congrArg Env.val h) .flags
    simp [emptyEnv, e₂] at this

end Assure.G2Env
