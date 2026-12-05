import profiles.ModelWordScheduled
import profiles.ModelWordEntryDjangoPack

/-! Each Django release entry runs its printed terms at the scheduler's computed positions. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

private theorem djangoScheduledAt (terms run : List EachRule) (places : List Nat)
    (hs : (match E1Sched.scheduleRows (placedOf terms) with
      | .ok out => some (out.map (fun r => r.pos))
      | .error _ => none) = some places)
    (hr : run = places.filterMap (fun i => terms[i]?)) : Scheduled terms run := by
  unfold Scheduled
  cases h : E1Sched.scheduleRows (placedOf terms) with
  | error e =>
    simp [h] at hs
  | ok out =>
    have hp : some (out.map (fun r => r.pos)) = some places := by simpa only [h] using hs
    first
      | exact ⟨places, out, rfl, Option.some.inj hp, hr⟩
      | exact ⟨places, out, h, Option.some.inj hp, hr⟩

theorem djangoRoleGuardEntry_scheduled : Scheduled PythonDjangoRoleGuardRules.rules djangoRoleGuardEntry.run := by
  apply djangoScheduledAt _ _ [0, 1, 2, 3, 4]
  · decide +kernel
  · rfl

theorem djangoSignOutEntry_scheduled : Scheduled PythonDjangoSignOutRules.rules djangoSignOutEntry.run := by
  apply djangoScheduledAt _ _ [0, 1]
  · decide +kernel
  · rfl

theorem djangoElevationEntry_scheduled : Scheduled PythonDjangoElevationRules.rules djangoElevationEntry.run := by
  apply djangoScheduledAt _ _ [0, 1]
  · decide +kernel
  · rfl

theorem djangoPrincipalReadEntry_scheduled : Scheduled PythonDjangoPrincipalReadRules.rules djangoPrincipalReadEntry.run := by
  apply djangoScheduledAt _ _ [0]
  · decide +kernel
  · rfl

theorem djangoChainEntry_scheduled : Scheduled PythonDjangoChainOptRules.rules djangoChainEntry.run := by
  apply djangoScheduledAt _ _ [0, 1, 5, 6, 2, 3, 7, 8, 4, 9]
  · decide +kernel
  · rfl

theorem djangoOptionalEntry_scheduled : Scheduled PythonDjangoChainOptRules.rules djangoOptionalEntry.run := by
  apply djangoScheduledAt _ _ [0, 1, 5, 6, 2, 3, 7, 8, 4, 9]
  · decide +kernel
  · rfl

end Assure.ModelWord
