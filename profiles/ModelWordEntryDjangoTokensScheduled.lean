import profiles.ModelWordScheduled
import profiles.ModelWordEntryDjangoTokens
import profiles.PythonDjangoTokenRulesLoad

/-! The line that the run of the entry `djangoTokensEntry` (profiles/ModelWordEntryDjangoTokens.lean) is the
scheduler model's schedule of its one printed term, profiles/PythonDjangoTokenRulesRules.lean
(`djangoTokensEntry_scheduled`, of `Scheduled` in profiles/ModelWordScheduled.lean). The places are the two places
in the term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its ids, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem djangoTokensEntry_placedOf :
    placedOf PythonDjangoTokenRulesRules.rules = PythonDjangoTokenRulesLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the two places in order. -/
theorem djangoTokensEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonDjangoTokenRulesLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 2 := by
  cases h : E1Sched.scheduleRows PythonDjangoTokenRulesLoad.placed with
  | error e =>
    have hs := PythonDjangoTokenRulesLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 2) := hs
    cases hs'
  | ok out =>
    have hs := PythonDjangoTokenRulesLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 2) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the two places in the term's own
order. -/
theorem djangoTokensEntry_scheduled : Scheduled PythonDjangoTokenRulesRules.rules djangoTokensEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := djangoTokensEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonDjangoTokenRulesRules.rules) = .ok out := by
    rw [djangoTokensEntry_placedOf]
    exact hout
  have hrun : djangoTokensEntry.run = (List.range 2).filterMap (fun i => PythonDjangoTokenRulesRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 2, out, hout', hplaces, hrun⟩

end Assure.ModelWord
