import profiles.ModelWordScheduled
import profiles.PgDeclaredTlsLoad
import profiles.ModelWordEntryPgTls

/-! The scheduled line of the entry `pgDeclaredTlsEntry` (profiles/ModelWordEntryPgTls.lean): its run is the scheduler
model's schedule of the printed rule set of profiles/PgDeclaredTlsRules.lean (`Scheduled`,
profiles/ModelWordScheduled.lean), at the eighty places `PgDeclaredTlsLoad.runPlaces`. Its first half is the theorem
`scheduled` of profiles/PgDeclaredTlsLoad.lean, and nothing of the scheduler's model is decided again here; its second
half is by reduction.

AN ENTRY SAYS ONLY that the word program's word for its ids is the model's word on a run's facts.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, so that an evaluator's run is the model's; that the
term is what the evaluator's load decodes; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem pgDeclaredTls_placedOf_rules :
    placedOf PgDeclaredTlsRules.rules = PgDeclaredTlsLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with rows
whose places are `PgDeclaredTlsLoad.runPlaces`. -/
theorem pgDeclaredTls_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredTlsLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = PgDeclaredTlsLoad.runPlaces := by
  cases h : E1Sched.scheduleRows PgDeclaredTlsLoad.placed with
  | error _ =>
    have hs := PgDeclaredTlsLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some PgDeclaredTlsLoad.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredTlsLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some PgDeclaredTlsLoad.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's run is the scheduler model's schedule of the printed rule set of profiles/PgDeclaredTlsRules.lean. -/
theorem pgDeclaredTlsEntry_scheduled :
    Scheduled PgDeclaredTlsRules.rules pgDeclaredTlsEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgDeclaredTls_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredTlsRules.rules) = .ok out := by
    rw [pgDeclaredTls_placedOf_rules]
    exact hout
  have hrun : pgDeclaredTlsEntry.run =
      PgDeclaredTlsLoad.runPlaces.filterMap (fun i => PgDeclaredTlsRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨PgDeclaredTlsLoad.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
