import profiles.ModelWordScheduled
import profiles.ModelWordEntryDjangoSecondFactor
import profiles.PythonDjangoSecondFactorLoad

/-! The line that the run of the entry `djangoSecondFactorEntry` (profiles/ModelWordEntryDjangoSecondFactor.lean) is
the scheduler model's schedule of its one printed term, profiles/PythonDjangoSecondFactorRules.lean
(`djangoSecondFactorEntry_scheduled`, of `Scheduled` in profiles/ModelWordScheduled.lean). The place is the one place
in the term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its id, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem djangoSecondFactorEntry_placedOf :
    placedOf PythonDjangoSecondFactorRules.rules = PythonDjangoSecondFactorLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the one place in order. -/
theorem djangoSecondFactorEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonDjangoSecondFactorLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 1 := by
  cases h : E1Sched.scheduleRows PythonDjangoSecondFactorLoad.placed with
  | error e =>
    have hs := PythonDjangoSecondFactorLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 1) := hs
    cases hs'
  | ok out =>
    have hs := PythonDjangoSecondFactorLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 1) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the one place in the term's own
order. -/
theorem djangoSecondFactorEntry_scheduled : Scheduled PythonDjangoSecondFactorRules.rules djangoSecondFactorEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := djangoSecondFactorEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonDjangoSecondFactorRules.rules) = .ok out := by
    rw [djangoSecondFactorEntry_placedOf]
    exact hout
  have hrun : djangoSecondFactorEntry.run = (List.range 1).filterMap (fun i => PythonDjangoSecondFactorRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 1, out, hout', hplaces, hrun⟩

end Assure.ModelWord
