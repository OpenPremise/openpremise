import claims.OppackSources.PqcPyjwtSourceScopeRules
import claims.Pqc.PqcSourceScopeModel

import claims.Pqc.PqcAwskmsSourceScopeRules
import claims.Pqc.PqcPycryptoSourceScopeRules


namespace PqcSourceScope

open Assure.Ops Assure.RuleSet

set_option maxRecDepth 16384
set_option maxHeartbeats 3000000

theorem pyjwt_sound (id site producer : String) (p c n : Bool) :
    words Assure.PqcPyjwtSourceScopeRules.rule0 [summary "pqc.pyjwt_summary" id site producer p c n] =
      [some (meaning p c n)] := by
  cases p <;> cases c <;> cases n <;> rfl

theorem pyjwt_holds_iff (id site producer : String) (p c n : Bool) :
    words Assure.PqcPyjwtSourceScopeRules.rule0 [summary "pqc.pyjwt_summary" id site producer p c n] =
      [some (.str "holds")] ↔ (p = false ∧ c = true ∧ n = true) := by
  rw [pyjwt_sound]
  cases p <;> cases c <;> cases n <;> simp [meaning]

theorem empty_input :
    words Assure.PqcPyjwtSourceScopeRules.rule0 [] = [some .null] ∧
    words Assure.PqcPycryptoSourceScopeRules.rule0 [] = [some .null] ∧
    words Assure.PqcAwskmsSourceScopeRules.rule0 [] = [some .null] := by
  exact ⟨rfl, rfl, rfl⟩

end PqcSourceScope
