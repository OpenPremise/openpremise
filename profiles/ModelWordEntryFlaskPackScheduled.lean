import profiles.ModelWordScheduled
import profiles.ModelWordEntryFlaskPack

/-! Each Flask release entry runs its printed terms at the scheduler's computed positions. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

private theorem scheduledInOrder (terms : List EachRule)
    (hs : E1Sched.scheduleRows (placedOf terms) = .ok (placedOf terms))
    (hp : (placedOf terms).map (fun r => r.pos) = List.range terms.length)
    (hr : terms = (List.range terms.length).filterMap (fun i => terms[i]?)) :
    Scheduled terms terms :=
  ⟨List.range terms.length, placedOf terms, hs, hp, hr⟩

set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

theorem flaskRoleGuardEntry_scheduled : Scheduled PythonFlaskRoleGuardRules.rules flaskRoleGuardEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskSecondFactorEntry_scheduled : Scheduled PythonFlaskSecondFactorRules.rules flaskSecondFactorEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskSignOutEntry_scheduled : Scheduled PythonFlaskSignOutRules.rules flaskSignOutEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskElevationEntry_scheduled : Scheduled PythonFlaskElevationRules.rules flaskElevationEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskBearerTokenEntry_scheduled : Scheduled PythonFlaskBearerTokenRules.rules flaskBearerTokenEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskPrincipalReadEntry_scheduled : Scheduled PythonFlaskPrincipalReadRules.rules flaskPrincipalReadEntry.run :=
  scheduledInOrder _ rfl rfl rfl

theorem flaskSigningKeyEntry_scheduled : Scheduled PythonFlaskSigningKeyRules.rules flaskSigningKeyEntry.run :=
  scheduledInOrder _ rfl rfl rfl

end Assure.ModelWord
