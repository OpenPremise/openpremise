import profiles.HttpObservedNosniffRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/http-observed/nosniff
(profiles/HttpObservedNosniffRules.lean): statements over the term alone, each decided by the kernel, in the form
of profiles/PgDeclaredSuperuserLoad.lean. It holds four lines: every row passes the row's own checks
(`rows_valid`); every row is of the fourteenth operator and carries its cap (`rows_each`); the rows as the
scheduler's model takes them (`placed`); and the scheduler's model runs the seven rows in the rule file's order,
the places 0 to 6 (`scheduled`).

NOT ESTABLISHED HERE: that the term is what the evaluator's load decodes from the group's files; that an
evaluator's run of the rows is the model's, or that its scheduler is the scheduler's model; anything of what a word
of the group's requirement means. -/

namespace Assure.HttpObservedNosniffLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.HttpObservedNosniffRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows as the scheduler's model takes them: each with its place in the rule file. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- THE RULE FILE'S ORDER IS THE RUN'S ORDER: the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) schedules
the seven rows in the order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 7) := by decide +kernel

end Assure.HttpObservedNosniffLoad
