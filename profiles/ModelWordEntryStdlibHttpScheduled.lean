import profiles.PythonStdlibHttpSelectedEntryLoad
import profiles.ModelWordScheduled
import profiles.ModelWordEntryStdlibHttp
import profiles.PythonStdlibHttpIdentityLoad

/-! The line that the run of the entry `stdlibHttpEntry` (profiles/ModelWordEntryStdlibHttp.lean) is the scheduler
model's schedule of its one printed term, profiles/PythonStdlibHttpIdentityRules.lean (`stdlibHttpEntry_scheduled`, of
the definition `Scheduled` of profiles/ModelWordScheduled.lean), proved as that file proves `su1Entry_scheduled`: its
first half is the theorem `scheduled` of profiles/PythonStdlibHttpIdentityLoad.lean as that file proves it, and nothing
of the scheduler's model is decided again here; its second half is by reduction. The places are the twenty-seven places
in the term's own order.

WHAT AN ENTRY SAYS: only that the word program's word for its ids, from a run's facts file, is the model's word on
those facts. NOT ESTABLISHED HERE: that an evaluator's scheduler, or an evaluator's run, is the model's; that the
term is what the evaluator's load decodes; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- At the printed term, the rows as `placedOf` places them are the rows as the load file places them. -/
theorem stdlibHttpEntry_placedOf :
    placedOf PythonStdlibHttpIdentityRules.rules = PythonStdlibHttpIdentityLoad.placed := by
  rfl

/-- The load file's `scheduled`, with the model's answer named: the scheduler's model answers the placed rows with
rows whose places are the twenty-seven places in order. -/
theorem stdlibHttpEntry_load_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PythonStdlibHttpIdentityLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 27 := by
  cases h : E1Sched.scheduleRows PythonStdlibHttpIdentityLoad.placed with
  | error e =>
    have hs := PythonStdlibHttpIdentityLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 27) := hs
    cases hs'
  | ok out =>
    have hs := PythonStdlibHttpIdentityLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 27) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- The entry's `run` is the scheduler model's schedule of the printed term, at the twenty-seven places in the term's
own order. -/
theorem stdlibHttpEntry_scheduled : Scheduled PythonStdlibHttpIdentityRules.rules stdlibHttpEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := stdlibHttpEntry_load_out
  have hout' : E1Sched.scheduleRows (placedOf PythonStdlibHttpIdentityRules.rules) = .ok out := by
    rw [stdlibHttpEntry_placedOf]
    exact hout
  have hrun : stdlibHttpEntry.run = (List.range 27).filterMap (fun i => PythonStdlibHttpIdentityRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 27, out, hout', hplaces, hrun⟩

/-- The alternate missing-header reader for the same stdlib key runs its one
selected-entry rule at the position returned by the scheduler. -/
theorem stdlibSelectedEntry_scheduled :
    Scheduled PythonStdlibHttpSelectedEntryRules.rules stdlibSelectedEntry.run := by
  have h := PythonStdlibHttpSelectedEntryLoad.scheduled
  cases hs : E1Sched.scheduleRows PythonStdlibHttpSelectedEntryLoad.placed with
  | error e =>
    rw [hs] at h
    cases h
  | ok out =>
    rw [hs] at h
    exact ⟨[0], out, hs, Option.some.inj h, rfl⟩

end Assure.ModelWord
