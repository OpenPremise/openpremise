import profiles.ModelWordScheduled
import profiles.ModelWordEntryFlask
import profiles.PythonFlaskIdentityLoad

/-! The Flask entry's run follows the scheduler result for the three printed identity rows. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem flaskEntry_placedOf :
    placedOf PythonFlaskIdentityRules.rules = PythonFlaskIdentityLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the three places in order. -/
theorem flaskEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonFlaskIdentityLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 3 := by
  cases h : E1Sched.scheduleRows PythonFlaskIdentityLoad.placed with
  | error e =>
    have hs := PythonFlaskIdentityLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 3) := hs
    cases hs'
  | ok out =>
    have hs := PythonFlaskIdentityLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 3) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the three places in the term's own
order. -/
theorem flaskEntry_scheduled : Scheduled PythonFlaskIdentityRules.rules flaskEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := flaskEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonFlaskIdentityRules.rules) = .ok out := by
    rw [flaskEntry_placedOf]
    exact hout
  have hrun : flaskEntry.run = (List.range 3).filterMap (fun i => PythonFlaskIdentityRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 3, out, hout', hplaces, hrun⟩

end Assure.ModelWord
