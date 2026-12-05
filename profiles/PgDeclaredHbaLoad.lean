import profiles.PgDeclaredHostAccessRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/pg-declared/host-access
(profiles/PgDeclaredHostAccessRules.lean): statements over the term alone, each decided by the kernel, in the form of
profiles/PgDeclaredTlsLoad.lean and profiles/PgDeclaredRlsLoad.lean. Every row passes the row's own checks
(`rows_valid`); every row is of the fourteenth operator and carries its cap (`rows_each`); and the scheduler's model
(grammar/E1Sched.lean, `scheduleRows`), handed the seventy-two rows each at its place (`placed`), runs the twenty-four
priority-0 rows (`0..23`), then the forty-two priority-1 part-fold rows (`24..30`, `32..38`, `40..46`, `48..54`,
`56..62`, `64..70`), then the six priority-2 obligation-fold rows (`31`, `39`, `47`, `55`, `63`, `71`), in source order
within each priority (`runPlaces`, `scheduled`).

NOT ESTABLISHED HERE: that an evaluator's scheduler is the scheduler's model, so that an evaluator's run is the
model's; that the term is what the evaluator's load decodes from the group's four files (the print's check holds the
Lean file's bytes to the printing program's print, and no more); and anything of what a word means. -/

namespace Assure.PgDeclaredHbaLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredHostAccessRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide +kernel

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide +kernel

/-- The rows as the scheduler's model takes them, each with its place in the rule file and no cells. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The seventy-two places in the order the scheduler's model runs them: priority 0 (`0..23`), then priority 1 part
folds (`24..30`, `32..38`, `40..46`, `48..54`, `56..62`, `64..70`), then priority 2 obligation folds (`31`, `39`, `47`,
`55`, `63`, `71`). -/
def runPlaces : List Nat :=
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23,
   24, 25, 26, 27, 28, 29, 30,
   32, 33, 34, 35, 36, 37, 38,
   40, 41, 42, 43, 44, 45, 46,
   48, 49, 50, 51, 52, 53, 54,
   56, 57, 58, 59, 60, 61, 62,
   64, 65, 66, 67, 68, 69, 70,
   31, 39, 47, 55, 63, 71]

/-- The scheduler's model schedules the seventy-two rows at `runPlaces`. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some runPlaces := by decide +kernel

end Assure.PgDeclaredHbaLoad
