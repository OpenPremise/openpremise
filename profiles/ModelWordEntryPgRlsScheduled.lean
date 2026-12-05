import profiles.ModelWordScheduled
import profiles.PgDeclaredRlsLoad
import profiles.ModelWordEntryPgRls

/-! The scheduled line of the entry `pgDeclaredRlsEntry` (profiles/ModelWordEntryPgRls.lean): its run is the scheduler
model's schedule of the printed rule set of profiles/PgDeclaredRowSecurityRules.lean (`Scheduled`,
profiles/ModelWordScheduled.lean), at the thirty-nine places `PgDeclaredRlsLoad.runPlaces`. Its first half is the
theorem `scheduled` of profiles/PgDeclaredRlsLoad.lean, and nothing of the scheduler's model is decided again here; its
second half is by reduction.

AN ENTRY SAYS ONLY that the word program's word for its ids is the model's word on a run's facts.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, so that an evaluator's run is the model's; that the
term is what the evaluator's load decodes; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem pgDeclaredRls_placedOf_rules :
    placedOf PgDeclaredRowSecurityRules.rules = PgDeclaredRlsLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with rows
whose places are `PgDeclaredRlsLoad.runPlaces`. -/
theorem pgDeclaredRls_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredRlsLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = PgDeclaredRlsLoad.runPlaces := by
  cases h : E1Sched.scheduleRows PgDeclaredRlsLoad.placed with
  | error _ =>
    have hs := PgDeclaredRlsLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some PgDeclaredRlsLoad.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredRlsLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some PgDeclaredRlsLoad.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's run is the scheduler model's schedule of the printed rule set of
profiles/PgDeclaredRowSecurityRules.lean. -/
theorem pgDeclaredRlsEntry_scheduled :
    Scheduled PgDeclaredRowSecurityRules.rules pgDeclaredRlsEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgDeclaredRls_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredRowSecurityRules.rules) = .ok out := by
    rw [pgDeclaredRls_placedOf_rules]
    exact hout
  have hrun : pgDeclaredRlsEntry.run =
      PgDeclaredRlsLoad.runPlaces.filterMap (fun i => PgDeclaredRowSecurityRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨PgDeclaredRlsLoad.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
