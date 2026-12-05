import profiles.PythonStdlibHttpIdentityRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/python/stdlib-http/identity
(profiles/PythonStdlibHttpIdentityRules.lean): statements over the term alone, each decided by the kernel, in the form
of profiles/PgDeclaredSuperuserLoad.lean. They are what this tree can say in Lean of the term as a rule set the
evaluator would load; they are no tie of the term to the evaluator's decoding of the group's four files.

WHAT IS DECIDED HERE: every row passes the row's own checks (`rows_valid`); every row is of the fourteenth operator
and carries its cap (`rows_each`); and the scheduler's model runs the 27 rows, each at its place in the rule file
(`placed`), in the rule file's own order (`scheduled`). That last holds the term to the scheduler's model, not to
the evaluator's own schedule.

NOT ESTABLISHED HERE OR BY THE PRINT'S CHECK: that the term is what the evaluator's load decodes from the same four
files (the check holds the Lean file's bytes to the printing program's print; that the print means the evaluator's
decoding is the program's reading, a tool's reading with no footing yet); that an evaluator's scheduler is the
scheduler's model; and anything of what a word means. -/

namespace Assure.PythonStdlibHttpIdentityLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonStdlibHttpIdentityRules

/-- Every row of the standard library's identity term passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row of the standard library's identity term is of the fourteenth operator, and its cap column is the cap its
answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows of the standard library's identity term as the scheduler's model takes them: each with its place in the
rule file. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- THE RULE FILE'S ORDER IS THE RUN'S ORDER: the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) schedules
the 27 rows of the standard library's identity term in the order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 27) := by decide +kernel

end Assure.PythonStdlibHttpIdentityLoad
