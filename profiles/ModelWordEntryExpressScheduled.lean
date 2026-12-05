import profiles.ModelWordScheduled
import profiles.ModelWordEntryExpress

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet Assure.JavascriptExpressGuardRules

theorem express_rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

theorem express_rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The schedule model places and runs the actual O14 row at position zero. -/
theorem expressEntry_scheduled : Scheduled rules expressEntry.run := by
  have h : (match E1Sched.scheduleRows (placedOf rules) with
      | .ok out => some (out.map (fun r => r.pos))
      | .error _ => none) = some [0] := by decide +kernel
  unfold Scheduled
  cases he : E1Sched.scheduleRows (placedOf rules) with
  | error e => rw [he] at h; cases h
  | ok out =>
    rw [he] at h
    first
      | exact ⟨[0], out, rfl, Option.some.inj h, rfl⟩
      | exact ⟨[0], out, he, Option.some.inj h, rfl⟩

end Assure.ModelWord
