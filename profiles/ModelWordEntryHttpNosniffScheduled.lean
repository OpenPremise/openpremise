import profiles.ModelWordScheduled
import profiles.HttpObservedNosniffLoad
import profiles.ModelWordEntryHttpNosniff

/-! The line that the nosniff entry's `run` (profiles/ModelWordEntryHttpNosniff.lean, `httpNosniffEntry`) is the
scheduler model's schedule of its printed term, in the form of `su1Entry_scheduled`
(profiles/ModelWordScheduled.lean, whose definition `Scheduled` it uses): the term is the printed rule set of
profiles/HttpObservedNosniffRules.lean, and the places are the seven places in the term's own order. Its first half
is the theorem `scheduled` of profiles/HttpObservedNosniffLoad.lean as that file proves it, and nothing of the
scheduler's model is decided again here; its second half is by reduction.

WHAT AN ENTRY SAYS: only that the table's program's word for its ids is the model's word on the facts; this line
says only that the entry's run is the scheduler model's order of its term.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, or that an evaluator's run is the model's; that
the term is what the evaluator's load decodes; anything of a run or of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the nosniff term, the rows as placed by `placedOf` are the rows as profiles/HttpObservedNosniffLoad.lean
places them. -/
theorem placedOf_httpNosniff : placedOf HttpObservedNosniffRules.rules = HttpObservedNosniffLoad.placed := by
  rfl

/-- What the theorem `scheduled` of profiles/HttpObservedNosniffLoad.lean says, with the model's answer named: the
scheduler's model answers that file's placed rows with rows whose places are the seven places in order. -/
theorem httpNosniff_load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows HttpObservedNosniffLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 7 := by
  cases h : E1Sched.scheduleRows HttpObservedNosniffLoad.placed with
  | error e =>
    have hs := HttpObservedNosniffLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 7) := hs
    cases hs'
  | ok out =>
    have hs := HttpObservedNosniffLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 7) := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- THE LINE OF THE NOSNIFF ENTRY: its `run` is the scheduler model's schedule of the printed rule set of
profiles/HttpObservedNosniffRules.lean, at the seven places in the term's own order. -/
theorem httpNosniffEntry_scheduled : Scheduled HttpObservedNosniffRules.rules httpNosniffEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := httpNosniff_load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf HttpObservedNosniffRules.rules) = .ok out := by
    rw [placedOf_httpNosniff]
    exact hout
  have hrun : httpNosniffEntry.run = (List.range 7).filterMap (fun i => HttpObservedNosniffRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 7, out, hout', hplaces, hrun⟩

end Assure.ModelWord
