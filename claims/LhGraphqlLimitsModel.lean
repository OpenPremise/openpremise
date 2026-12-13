namespace LhGraphqlLimitsModel

/-- Projected fields in the bounded graphql-limits source grammar. -/
structure UnitFields where
  authorization : String
  introspection : String
  depth : Nat
  complexity : Nat

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.authorization = "per-field") ∧
  (x.introspection = "false") ∧
  (1 ≤ x.depth ∧ x.depth ≤ 8) ∧
  (1 ≤ x.complexity ∧ x.complexity ≤ 500)

def accepts (x : UnitFields) : Bool :=
  (decide (x.authorization = "per-field")) &&
  (decide (x.introspection = "false")) &&
  (decide (1 ≤ x.depth) && decide (x.depth ≤ 8)) &&
  (decide (1 ≤ x.complexity) && decide (x.complexity ≤ 500))

theorem accepts_iff (x : UnitFields) : accepts x = true ↔ required x := by
  simp [accepts, required, and_assoc]

theorem all_units_iff (xs : List UnitFields) :
    xs.all accepts = true ↔ ∀ x ∈ xs, required x := by
  simp [List.all_eq_true, accepts_iff]

theorem failed_unit_blocks (xs : List UnitFields) (x : UnitFields)
    (hx : x ∈ xs) (h : ¬ required x) : xs.all accepts = false := by
  cases hxs : xs.all accepts with
  | false => rfl
  | true => exact False.elim (h ((all_units_iff xs).mp hxs x hx))

end LhGraphqlLimitsModel

namespace LhGraphqlLimitsModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_authorization (x : Input) (h : compliant x = true) :
    x.authorization = "per-field" :=
  ((compliant_iff x).mp h).1

theorem requires_introspection (x : Input) (h : compliant x = true) :
    x.introspection = "false" :=
  ((compliant_iff x).mp h).2.1

theorem requires_depth (x : Input) (h : compliant x = true) :
    1 ≤ x.depth ∧ x.depth ≤ 8 :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_complexity (x : Input) (h : compliant x = true) :
    1 ≤ x.complexity ∧ x.complexity ≤ 500 :=
  ((compliant_iff x).mp h).2.2.2

end LhGraphqlLimitsModel.Check
