import profiles.PythonFlaskIdentityRules
import profiles.PythonFlaskSigningKeyRules
import grammar.E1Sched

namespace Assure.PythonFlaskSigningKeyLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonFlaskSigningKeyRules

/-- The existing identity group shares the Flask claims table. -/
def identityAnswerKind : String := "flaska.obligation"

theorem identity_emission : PythonFlaskIdentityRules.rule2.row.emit = identityAnswerKind := by decide

/-- The answer kind named by the IDENT-8 claim. The vocabulary row binds this
    constant to the profile, and the theorem below binds it to the generated rules. -/
def answerKind : String := "flaska.ident8_obligation"

theorem emissions : rules.map (fun r => r.row.emit) = ["flaska.q_ident8", answerKind] := by decide

theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some [0, 1] := by decide +kernel

end Assure.PythonFlaskSigningKeyLoad
