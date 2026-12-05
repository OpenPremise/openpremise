import profiles.ModelWordScheduled
import profiles.ModelWordEntryFastapi
import profiles.PythonFastapiIdentityLoad

/-! The line that the run of the entry `fastapiEntry` (profiles/ModelWordEntryFastapi.lean) is the scheduler
model's schedule of its one printed term, profiles/PythonFastapiIdentityRules.lean (`fastapiEntry_scheduled`, of the
definition `Scheduled` of profiles/ModelWordScheduled.lean), proved as that file proves `su1Entry_scheduled`: its
first half is the theorem `scheduled` of profiles/PythonFastapiIdentityLoad.lean as that file proves it, and nothing of
the scheduler's model is decided again here; its second half is by reduction. The places are the three places in the
term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its ids, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem fastapiEntry_placedOf :
    placedOf PythonFastapiIdentityRules.rules = PythonFastapiIdentityLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the three places in order. -/
theorem fastapiEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonFastapiIdentityLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 3 := by
  cases h : E1Sched.scheduleRows PythonFastapiIdentityLoad.placed with
  | error e =>
    have hs := PythonFastapiIdentityLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 3) := hs
    cases hs'
  | ok out =>
    have hs := PythonFastapiIdentityLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 3) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the three places in the term's own
order. -/
theorem fastapiEntry_scheduled : Scheduled PythonFastapiIdentityRules.rules fastapiEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := fastapiEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonFastapiIdentityRules.rules) = .ok out := by
    rw [fastapiEntry_placedOf]
    exact hout
  have hrun : fastapiEntry.run = (List.range 3).filterMap (fun i => PythonFastapiIdentityRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 3, out, hout', hplaces, hrun⟩

end Assure.ModelWord
