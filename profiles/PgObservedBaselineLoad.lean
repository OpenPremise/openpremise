import profiles.PgObservedBaselineRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/pg-observed/baseline
(profiles/PgObservedBaselineRules.lean, one hundred and seventy-three rows): statements over the term alone, each
decided by the kernel, in the form of profiles/PythonStdlibHttpIdentityLoad.lean. It holds five lines: every row
passes the row's own checks (`rows_valid`); every row is of the fourteenth operator and carries its cap
(`rows_each`); the rule ids of the rows hold no repeat (`rule_ids_nodup`); the rows as the scheduler's model takes
them (`placed`); and the scheduler's model runs the rows in the rule file's own order (`scheduled`).

EACH LINE IS SAID OF THE TERM ITSELF and decided by the kernel (`decide +kernel`) over the whole list: plain `decide`
over this many rows stops at the elaborator's recursion bound, and the kernel's own reduction does not. No row of
the term is written here: the lines name the list `rules` of the printed term, so a term printed again from moved
files costs a compile of this file and no rewrite of it.

NOT ESTABLISHED HERE: that the term is what the evaluator's load decodes from the group's four files (the print's
check holds the Lean file's bytes to the printing program's print, and no more); that an evaluator's scheduler is
the scheduler's model of grammar/E1Sched.lean, or that an evaluator's run is the model's; and anything of what a
word means. -/

namespace Assure.PgObservedBaselineLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgObservedBaselineRules

/-- Every row of the term passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide +kernel

/-- Every row of the term is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide +kernel

/-- The rule ids of the term's rows, in the rule file's order, hold no repeat. -/
theorem rule_ids_nodup : (rules.map (fun (r : EachRule) => r.row.rule_id)).Nodup := by decide +kernel

/-- The rows of the term as the scheduler's model takes them: each with its place in the rule file and no cells. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- THE RULE FILE'S ORDER IS THE RUN'S ORDER: the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs the
one hundred and seventy-three rows of the term in the order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 173) := by decide +kernel

end Assure.PgObservedBaselineLoad
