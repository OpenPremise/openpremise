import profiles.ModelWordScheduled
import profiles.MysqlDeclaredConnLoad
import profiles.ModelWordEntryMysqlConn

/-! The line that the run of declared MySQL's connection entry (profiles/ModelWordEntryMysqlConn.lean,
`mysqlConnEntry`) is the scheduler model's schedule of its one printed term (profiles/MysqlDeclaredConnRules.lean),
proved as profiles/ModelWordScheduled.lean proves `su1Entry_scheduled`: its first half is the theorem `scheduled`
of profiles/MysqlDeclaredConnLoad.lean as that file proves it, and nothing of the scheduler's model is decided again
here; its second half is by reduction. The places are the forty-two places in the term's own order.

WHAT AN ENTRY SAYS: only that the program's word for these ids is the model's word on the facts; this file adds
that the entry's run is the order the scheduler's model gives its rows.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, or that an evaluator's run is the model's; that
the term is what the evaluator's load decodes; that the entry stands in the table or in `entryTerms` (neither list
names it); and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At declared MySQL's connection term, the rows as `placedOf` places them are the load file's placed rows. -/
theorem placedOf_mysqlConn : placedOf MysqlDeclaredConnRules.rules = MysqlDeclaredConnLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the forty-two places in order. -/
theorem mysqlConn_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows MysqlDeclaredConnLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 42 := by
  cases h : E1Sched.scheduleRows MysqlDeclaredConnLoad.placed with
  | error e =>
    have hs := MysqlDeclaredConnLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 42) := hs
    cases hs'
  | ok out =>
    have hs := MysqlDeclaredConnLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 42) := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of declared MySQL's connection term, at the forty-two
places in the term's own order. -/
theorem mysqlConnEntry_scheduled : Scheduled MysqlDeclaredConnRules.rules mysqlConnEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := mysqlConn_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf MysqlDeclaredConnRules.rules) = .ok out := by
    rw [placedOf_mysqlConn]
    exact hout
  have hrun : mysqlConnEntry.run = (List.range 42).filterMap (fun i => MysqlDeclaredConnRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 42, out, hout', hplaces, hrun⟩

end Assure.ModelWord
