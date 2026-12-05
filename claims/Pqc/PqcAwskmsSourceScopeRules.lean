import claims.OppackSources.PqcAwskmsSourceScopeRules
import claims.Pqc.PqcSourceScopeModel


namespace PqcSourceScope

open Assure.Ops Assure.RuleSet

set_option maxRecDepth 16384
set_option maxHeartbeats 3000000

theorem awskms_sound (id site producer : String) (p c n : Bool) :
    words Assure.PqcAwskmsSourceScopeRules.rule0 [summary "pqc.awskms_summary" id site producer p c n] =
      [some (meaning p c n)] := by
  cases p <;> cases c <;> cases n <;> rfl

theorem awskms_holds_iff (id site producer : String) (p c n : Bool) :
    words Assure.PqcAwskmsSourceScopeRules.rule0 [summary "pqc.awskms_summary" id site producer p c n] =
      [some (.str "holds")] ↔ (p = false ∧ c = true ∧ n = true) := by
  rw [awskms_sound]
  cases p <;> cases c <;> cases n <;> simp [meaning]

end PqcSourceScope
