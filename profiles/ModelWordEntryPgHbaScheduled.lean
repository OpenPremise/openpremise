import profiles.ModelWordScheduled
import profiles.PgDeclaredHbaLoad
import profiles.ModelWordEntryPgHba

/-! The scheduled line of the entry `pgDeclaredHbaEntry` (profiles/ModelWordEntryPgHba.lean): its run is the scheduler
model's schedule of the printed rule set of profiles/PgDeclaredHostAccessRules.lean (`Scheduled`,
profiles/ModelWordScheduled.lean), at the seventy-two places `PgDeclaredHbaLoad.runPlaces`. Its first half is the
theorem `scheduled` of profiles/PgDeclaredHbaLoad.lean, and nothing of the scheduler's model is decided again here; its
second half is by reduction.

AN ENTRY SAYS ONLY that the word program's word for its ids is the model's word on a run's facts.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, so that an evaluator's run is the model's; that the
term is what the evaluator's load decodes; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem pgDeclaredHba_placedOf_rules :
    placedOf PgDeclaredHostAccessRules.rules = PgDeclaredHbaLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with rows
whose places are `PgDeclaredHbaLoad.runPlaces`. -/
theorem pgDeclaredHba_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredHbaLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = PgDeclaredHbaLoad.runPlaces := by
  cases h : E1Sched.scheduleRows PgDeclaredHbaLoad.placed with
  | error _ =>
    have hs := PgDeclaredHbaLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some PgDeclaredHbaLoad.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredHbaLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some PgDeclaredHbaLoad.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's run is the scheduler model's schedule of the printed rule set of
profiles/PgDeclaredHostAccessRules.lean. -/
theorem pgDeclaredHbaEntry_scheduled :
    Scheduled PgDeclaredHostAccessRules.rules pgDeclaredHbaEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgDeclaredHba_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredHostAccessRules.rules) = .ok out := by
    rw [pgDeclaredHba_placedOf_rules]
    exact hout
  have hrun : pgDeclaredHbaEntry.run =
      PgDeclaredHbaLoad.runPlaces.filterMap (fun i => PgDeclaredHostAccessRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨PgDeclaredHbaLoad.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
