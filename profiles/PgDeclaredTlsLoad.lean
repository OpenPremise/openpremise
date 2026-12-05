import profiles.PgDeclaredTlsRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/pg-declared/tls
(profiles/PgDeclaredTlsRules.lean): statements over the term alone, each decided by the kernel, in the form of
profiles/PgDeclaredSuperuserLoad.lean and profiles/PgDeclaredPrivilegesLoad.lean. Every row passes the row's own checks
(`rows_valid`); every row is of the fourteenth operator and carries its cap (`rows_each`); and the scheduler's model
(grammar/E1Sched.lean, `scheduleRows`), handed the eighty rows each at its place (`placed`), runs the twenty-two
priority-0 rows (`0..21`), then the fifty-three priority-1 part-fold rows (`22..32`, `34..44`, `46..56`, `58..67`,
`69..78`), then the five priority-2 obligation-fold rows (`33`, `45`, `57`, `68`, `79`), in source order within each
priority (`runPlaces`, `scheduled`).

NOT ESTABLISHED HERE: that an evaluator's scheduler is the scheduler's model, so that an evaluator's run is the
model's; that the term is what the evaluator's load decodes from the group's four files (the print's check holds the
Lean file's bytes to the printing program's print, and no more); and anything of what a word means. -/

namespace Assure.PgDeclaredTlsLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredTlsRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide +kernel

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide +kernel

/-- The rows as the scheduler's model takes them, each with its place in the rule file and no cells. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The eighty places in the order the scheduler's model runs them: priority 0 (`0..21`), then priority 1 part folds
(`22..32`, `34..44`, `46..56`, `58..67`, `69..78`), then priority 2 obligation folds (`33`, `45`, `57`, `68`, `79`). -/
def runPlaces : List Nat :=
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21,
   22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32,
   34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44,
   46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56,
   58, 59, 60, 61, 62, 63, 64, 65, 66, 67,
   69, 70, 71, 72, 73, 74, 75, 76, 77, 78,
   33, 45, 57, 68, 79]

/-- The scheduler's model schedules the eighty rows at `runPlaces`. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some runPlaces := by decide +kernel

end Assure.PgDeclaredTlsLoad
