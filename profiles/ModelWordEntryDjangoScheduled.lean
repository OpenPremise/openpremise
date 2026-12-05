import profiles.ModelWordScheduled
import profiles.ModelWordEntryDjango
import profiles.PythonDjangoIdentityLoad

/-! The line that the run of the entry `djangoEntry` (profiles/ModelWordEntryDjango.lean) is the scheduler
model's schedule of its one printed term, profiles/PythonDjangoIdentityRules.lean (`djangoEntry_scheduled`, of the
definition `Scheduled` of profiles/ModelWordScheduled.lean), proved as that file proves `su1Entry_scheduled`: its
first half is the theorem `scheduled` of profiles/PythonDjangoIdentityLoad.lean as that file proves it, and nothing of
the scheduler's model is decided again here; its second half is by reduction. The places are the six places in the
term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its ids, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem djangoEntry_placedOf :
    placedOf PythonDjangoIdentityRules.rules = PythonDjangoIdentityLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the six places in order. -/
theorem djangoEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonDjangoIdentityLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 6 := by
  cases h : E1Sched.scheduleRows PythonDjangoIdentityLoad.placed with
  | error e =>
    have hs := PythonDjangoIdentityLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 6) := hs
    cases hs'
  | ok out =>
    have hs := PythonDjangoIdentityLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 6) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the six places in the term's own
order. -/
theorem djangoEntry_scheduled : Scheduled PythonDjangoIdentityRules.rules djangoEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := djangoEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonDjangoIdentityRules.rules) = .ok out := by
    rw [djangoEntry_placedOf]
    exact hout
  have hrun : djangoEntry.run = (List.range 6).filterMap (fun i => PythonDjangoIdentityRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 6, out, hout', hplaces, hrun⟩

end Assure.ModelWord
