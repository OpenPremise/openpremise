import profiles.ModelWordScheduled
import profiles.PgDeclaredPrivilegesLoad
import profiles.ModelWordEntryPgPrivileges

/-! The scheduled line of the entry `pgPrivilegesEntry` (profiles/ModelWordEntryPgPrivileges.lean): its run is the
scheduler model's schedule of the printed rule set of profiles/PgDeclaredPrivilegesRules.lean (`Scheduled`,
profiles/ModelWordScheduled.lean), at the seven places in the term's own order. Its first half is the theorem
`scheduled` of profiles/PgDeclaredPrivilegesLoad.lean, and nothing of the scheduler's model is decided again here; its
second half is by reduction. It is proved as `su1Entry_scheduled` is.

AN ENTRY SAYS ONLY that the word program's word for its ids is the model's word on a run's facts.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, so that an evaluator's run is the model's; that the
term is what the evaluator's load decodes; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem pgPrivileges_placedOf_rules :
    placedOf PgDeclaredPrivilegesRules.rules = PgDeclaredPrivilegesLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with rows
whose places are the seven places in order. -/
theorem pgPrivileges_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredPrivilegesLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 7 := by
  cases h : E1Sched.scheduleRows PgDeclaredPrivilegesLoad.placed with
  | error e =>
    have hs := PgDeclaredPrivilegesLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 7) := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredPrivilegesLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 7) := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's run is the scheduler model's schedule of the printed rule set of
profiles/PgDeclaredPrivilegesRules.lean. -/
theorem pgPrivilegesEntry_scheduled :
    Scheduled PgDeclaredPrivilegesRules.rules pgPrivilegesEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgPrivileges_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredPrivilegesRules.rules) = .ok out := by
    rw [pgPrivileges_placedOf_rules]
    exact hout
  have hrun : pgPrivilegesEntry.run =
      (List.range 7).filterMap (fun i => PgDeclaredPrivilegesRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 7, out, hout', hplaces, hrun⟩

end Assure.ModelWord
