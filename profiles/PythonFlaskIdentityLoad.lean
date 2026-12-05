import profiles.PythonFlaskIdentityRules
import grammar.E1Sched

/-! The printed Flask identity rows pass the model's row checks. Each row uses the
fourteenth operator with its printed cap. The scheduler returns all three places in order. -/

namespace Assure.PythonFlaskIdentityLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonFlaskIdentityRules

/-- Every row of the Flask identity term passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row of the Flask identity term is of the fourteenth operator, and its cap column is the cap its answers are
read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows of the Flask identity term as the scheduler's model takes them: each with its place in the rule file. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- THE RULE FILE'S ORDER IS THE RUN'S ORDER: the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) schedules
the 3 rows of the Flask identity term in the order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 3) := by decide +kernel

end Assure.PythonFlaskIdentityLoad
