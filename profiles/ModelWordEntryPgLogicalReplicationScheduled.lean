import profiles.ModelWordScheduled
import profiles.PgDeclaredLogicalReplicationLoad
import profiles.ModelWordEntryPgLogicalReplication

/-! The scheduled line of the entry `pgLogicalReplicationEntry` (profiles/ModelWordEntryPgLogicalReplication.lean):
its run is the scheduler model's schedule of the printed rule set of profiles/PgDeclaredLogicalReplicationRules.lean
(`Scheduled`, profiles/ModelWordScheduled.lean), at the six places in the term's own order. Its first half is the
theorem `scheduled` of profiles/PgDeclaredLogicalReplicationLoad.lean, and nothing of the scheduler's model is decided
again here; its second half is by reduction. It is proved as `su1Entry_scheduled` is.

AN ENTRY SAYS ONLY that the word program's word for its ids is the model's word on a run's facts.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, so that an evaluator's run is the model's; that the
term is what the evaluator's load decodes; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem pgLogicalReplication_placedOf_rules :
    placedOf PgDeclaredLogicalReplicationRules.rules = PgDeclaredLogicalReplicationLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with rows
whose places are the six places in order. -/
theorem pgLogicalReplication_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredLogicalReplicationLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 6 := by
  cases h : E1Sched.scheduleRows PgDeclaredLogicalReplicationLoad.placed with
  | error e =>
    have hs := PgDeclaredLogicalReplicationLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 6) := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredLogicalReplicationLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 6) := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's run is the scheduler model's schedule of the printed rule set of
profiles/PgDeclaredLogicalReplicationRules.lean. -/
theorem pgLogicalReplicationEntry_scheduled :
    Scheduled PgDeclaredLogicalReplicationRules.rules pgLogicalReplicationEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgLogicalReplication_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredLogicalReplicationRules.rules) = .ok out := by
    rw [pgLogicalReplication_placedOf_rules]
    exact hout
  have hrun : pgLogicalReplicationEntry.run =
      (List.range 6).filterMap (fun i => PgDeclaredLogicalReplicationRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 6, out, hout', hplaces, hrun⟩

end Assure.ModelWord
