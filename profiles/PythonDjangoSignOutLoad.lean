import profiles.PythonDjangoIdentityRules
import profiles.PythonDjangoSignOutRules
import grammar.E1Sched

namespace Assure.PythonDjangoSignOutLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonDjangoSignOutRules

/-- The answer kind named by the IDENT-4 claim. The vocabulary row binds this
    constant to the profile, and the theorem below binds it to the generated rules. -/
def answerKind : String := "djangoa.signout_obligation"

theorem emissions : rules.map (fun r => r.row.emit) = ["djangoa.q_signout", answerKind] := by decide

theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some [0, 1] := by decide +kernel

end Assure.PythonDjangoSignOutLoad
