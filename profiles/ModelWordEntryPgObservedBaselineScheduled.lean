import profiles.ModelWordScheduled
import profiles.PgObservedBaselineLoad
import profiles.ModelWordEntryPgObservedBaseline

/-! The line that the run of observed PostgreSQL's baseline entry (profiles/ModelWordEntryPgObservedBaseline.lean,
`pgObservedBaselineEntry`) is the scheduler model's schedule of its one printed term
(profiles/PgObservedBaselineRules.lean), proved as profiles/ModelWordEntryStdlibHttpScheduled.lean proves
`stdlibHttpEntry_scheduled`: its first half is the theorem `scheduled` of profiles/PgObservedBaselineLoad.lean as that
file proves it, and nothing of the scheduler's model is decided again here. Its second half is that a list of rows is
its own rows at the places from 0 to its length (`pgObservedBaseline_rows_at_range`, proved of every list, as a
reduction over this many rows stops at the elaborator's recursion bound) with the term's length
(`pgObservedBaseline_rules_length`, decided by the kernel). The places are the one hundred and seventy-three places
in the term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its ids, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- A list of rows is its own rows at the places from 0 to its length, in that order. -/
theorem pgObservedBaseline_rows_at_range :
    ∀ (l : List EachRule), (List.range l.length).filterMap (fun i => l[i]?) = l
  | [] => rfl
  | a :: t => by
    rw [List.length_cons, List.range_succ_eq_map, List.filterMap_cons, List.filterMap_map]
    have ih := pgObservedBaseline_rows_at_range t
    have hf : ((fun i => (a :: t)[i]?) ∘ Nat.succ) = (fun i => t[i]?) := by
      funext i
      rfl
    rw [hf, ih]
    rfl

/-- Observed PostgreSQL's baseline term has one hundred and seventy-three rows. -/
theorem pgObservedBaseline_rules_length : PgObservedBaselineRules.rules.length = 173 := by decide +kernel

/-- At observed PostgreSQL's baseline term, the rows as `placedOf` places them are the load file's placed rows. -/
theorem placedOf_pgObservedBaseline : placedOf PgObservedBaselineRules.rules = PgObservedBaselineLoad.placed := by
  rfl

/-- The load file's `scheduled` with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the one hundred and seventy-three places in order. -/
theorem pgObservedBaseline_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgObservedBaselineLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 173 := by
  cases h : E1Sched.scheduleRows PgObservedBaselineLoad.placed with
  | error e =>
    have hs := PgObservedBaselineLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 173) := hs
    cases hs'
  | ok out =>
    have hs := PgObservedBaselineLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 173) := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of observed PostgreSQL's baseline term, at the one hundred and
seventy-three places in the term's own order. -/
theorem pgObservedBaselineEntry_scheduled :
    Scheduled PgObservedBaselineRules.rules pgObservedBaselineEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := pgObservedBaseline_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgObservedBaselineRules.rules) = .ok out := by
    rw [placedOf_pgObservedBaseline]
    exact hout
  have hrun : pgObservedBaselineEntry.run =
      (List.range 173).filterMap (fun i => PgObservedBaselineRules.rules[i]?) := by
    rw [← pgObservedBaseline_rules_length]
    exact (pgObservedBaseline_rows_at_range PgObservedBaselineRules.rules).symm
  unfold Scheduled
  exact ⟨List.range 173, out, hout', hplaces, hrun⟩

end Assure.ModelWord
