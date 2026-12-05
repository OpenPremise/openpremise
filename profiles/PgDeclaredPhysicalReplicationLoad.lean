import profiles.PgDeclaredPhysicalReplicationRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/pg-declared/physical-replication
(profiles/PgDeclaredPhysicalReplicationRules.lean): statements over the term alone, each decided by the kernel, in the
form of profiles/PgDeclaredSuperuserLoad.lean. Every row passes the row's own checks (`rows_valid`); every row is of
the fourteenth operator and carries its cap (`rows_each`); and the scheduler's model (grammar/E1Sched.lean,
`scheduleRows`), handed the rows each at its place (`placed`), runs the four rows in the rule file's own order
(`scheduled`).

NOT ESTABLISHED HERE: that an evaluator's scheduler is the scheduler's model, so that an evaluator's run is the
model's; that the term is what the evaluator's load decodes from the group's four files (the print's check holds the
Lean file's bytes to the printing program's print, and no more); and anything of what a word means. -/

namespace Assure.PgDeclaredPhysicalReplicationLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredPhysicalReplicationRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows as the scheduler's model takes them, each with its place in the rule file and no cells. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The scheduler's model schedules the four rows in the order the rule file writes them, places 0 to 3. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 4) := by decide +kernel

end Assure.PgDeclaredPhysicalReplicationLoad
