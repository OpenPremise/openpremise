import profiles.MysqlDeclaredConnRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/mysql-declared/conn
(profiles/MysqlDeclaredConnRules.lean, forty-two rows): statements over the term alone, each decided by the kernel,
in the form of profiles/PgDeclaredSuperuserLoad.lean. It holds four lines: every row passes the row's own checks
(`rows_valid`); every row is of the fourteenth operator and carries its cap (`rows_each`); the rows as the
scheduler's model takes them (`placed`); and the scheduler's model runs the forty-two rows in the rule file's own
order (`scheduled`). No other line of that file is cited by the entry of profiles/ModelWordEntryMysqlConn.lean, so
none stands here.

NOT ESTABLISHED HERE: that the term is what the evaluator's load decodes from the group's four files (the print's
check holds the Lean file's bytes to the printing program's print, and no more); that an evaluator's scheduler is
the scheduler's model of grammar/E1Sched.lean, or that an evaluator's run is the model's; and anything of what a
word means. -/

namespace Assure.MysqlDeclaredConnLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.MysqlDeclaredConnRules

/-- Every row of the term passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row of the term is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows of the term as the scheduler's model takes them: each with its place in the rule file and no cells. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs the forty-two rows in the rule file's order. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 42) := by decide +kernel

end Assure.MysqlDeclaredConnLoad
