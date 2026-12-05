import profiles.ModelWordScheduled
import profiles.ModelWordEntryPgSearchPath

/-! The entry's run is the model scheduler's order of both complete printed groups. -/

namespace Assure.ModelWord

open Assure.PgDeclaredSearchPathJoinedLoad

private def scheduledPlaces : Option (List Nat) :=
  match E1Sched.scheduleRows (placedOf joinedTerms) with
  | .ok rows => some (rows.map (fun r => r.pos))
  | .error _ => none

private theorem scheduled_places : scheduledPlaces = some runPlaces := by
  decide +kernel

theorem sdEntry_scheduled : Scheduled joinedTerms sdEntry.run := by
  have hplaces := scheduled_places
  unfold scheduledPlaces at hplaces
  cases h : E1Sched.scheduleRows (placedOf joinedTerms) with
  | error _ =>
    rw [h] at hplaces
    cases hplaces
  | ok out =>
    rw [h] at hplaces
    refine ⟨runPlaces, out, ?_, Option.some.inj hplaces, rfl⟩
    first | exact h | rfl

end Assure.ModelWord
