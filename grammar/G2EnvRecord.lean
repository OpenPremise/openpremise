import grammar.G2Env

/-! M-G2-ENV, the data files: a row reader from M-K1-JSON's `Value` to G2.lean's constants. `readSchedule` reads
grammar/G2/SCHEDULE.json (each step's `id`, live when its `reads` names `profile`, the legend's rule) and
`readRecipe` reads a mode of grammar/G2/MODES.json (build: the schedule's step of each id; the other modes: each id
in the mode's `source`). `RecordGoal` states that the Lean JSON reader of the two files' bytes yields G2's `schedule`
and `recipe`. It is a statement about pinned bytes, so no theorem here proves it of the files by evaluation:
`recordCheck_sound` proves, for every pair of byte strings, that the Boolean check the gate entry
(grammar/G2EnvRun.lean) computes implies `RecordGoal`, and the gate's run over the pinned bytes is the evidence. -/

namespace Assure.G2EnvRecord

open Assure.K1Json (Value parseUnique ParseError)
open Assure.G2 (Mode Source Step)
open Assure.G2Env (getKey)

/-- A JSON string's text. -/
def str? : Value → Option String
  | .str s => some s
  | _ => none

/-- A JSON array's entries. -/
def arr? : Value → Option (List Value)
  | .arr a => some a
  | _ => none

/-- A SCHEDULE.json step: its `id`, reading the live profile when its `reads` names `profile`. -/
def readScheduleStep (v : Value) : Option Step := do
  let id ← (getKey "id" v).bind str?
  let rs ← (getKey "reads" v).bind arr?
  let names ← rs.mapM str?
  pure ⟨id, if "profile" ∈ names then .liveProfile else .storedEnvelope⟩

/-- SCHEDULE.json's `steps`, in order. -/
def readSchedule (v : Value) : Option (List Step) := do
  let steps ← (getKey "steps" v).bind arr?
  steps.mapM readScheduleStep

/-- A mode's name in MODES.json. -/
def modeName : Mode → String
  | .build => "build"
  | .attachRequirements => "attach_requirements"
  | .replay => "replay"
  | .degrade => "degrade"

/-- A MODES.json `source`. -/
def readSource : String → Option Source
  | "live_profile" => some .liveProfile
  | "stored_envelope" => some .storedEnvelope
  | _ => none

/-- A mode's `steps` in MODES.json (the first entry whose `mode` is its name): in build, the schedule's step of each
id; in the other modes, each id in the mode's `source`. -/
def readRecipe (sched : List Step) (modes : Value) (m : Mode) : Option (List Step) := do
  let ms ← (getKey "modes" modes).bind arr?
  let entry ← ms.find? fun e => (getKey "mode" e).bind str? == some (modeName m)
  let ids ← ((getKey "steps" entry).bind arr?).bind (·.mapM str?)
  match m with
  | .build => ids.mapM fun i => sched.find? (·.name == i)
  | _ =>
    let src ← ((getKey "source" entry).bind str?).bind readSource
    pure (ids.map fun i => ⟨i, src⟩)

/-- The Lean JSON reader (parse_unique) of the two files' bytes yields G2.lean's `schedule` and every `recipe`. -/
def RecordGoal (modesBytes schedBytes : ByteArray) : Prop :=
  ∃ mv sv, parseUnique modesBytes = .ok mv ∧ parseUnique schedBytes = .ok sv ∧
    readSchedule sv = some Assure.G2.schedule ∧ ∀ m, readRecipe Assure.G2.schedule mv m = some (Assure.G2.recipe m)

/-- The four modes. -/
def modes : List Mode := [.build, .attachRequirements, .replay, .degrade]

theorem mem_modes (m : Mode) : m ∈ modes := by
  cases m <;> simp [modes]

/-- The gate entry's check. -/
def recordCheck (modesBytes schedBytes : ByteArray) : Bool :=
  match parseUnique modesBytes, parseUnique schedBytes with
  | .ok mv, .ok sv =>
    decide (readSchedule sv = some Assure.G2.schedule) &&
      modes.all fun m => decide (readRecipe Assure.G2.schedule mv m = some (Assure.G2.recipe m))
  | _, _ => false

/-- For every pair of byte strings, a `true` check is `RecordGoal`. -/
theorem recordCheck_sound (modesBytes schedBytes : ByteArray) (h : recordCheck modesBytes schedBytes = true) :
    RecordGoal modesBytes schedBytes := by
  unfold recordCheck at h
  split at h
  · rename_i mv sv hm hs
    simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
    exact ⟨mv, sv, hm, hs, h.1, fun m => h.2 m (mem_modes m)⟩
  · exact absurd h (by simp)

end Assure.G2EnvRecord
