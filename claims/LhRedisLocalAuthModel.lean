namespace LhRedisLocalAuthModel

/-- Projected fields in the bounded redis-local-auth source grammar. -/
structure UnitFields where
  bindAddress : String
  protectedMode : String
  credential : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.bindAddress = "127.0.0.1" ∨ x.bindAddress = "::1" ∨ x.bindAddress = "127.0.0.1 ::1") ∧
  (x.protectedMode = "yes") ∧
  (x.credential = "EXAMPLE-ONLY-A" ∨ x.credential = "EXAMPLE-ONLY-B")

def accepts (x : UnitFields) : Bool :=
  (decide (x.bindAddress = "127.0.0.1") || decide (x.bindAddress = "::1") || decide (x.bindAddress = "127.0.0.1 ::1")) &&
  (decide (x.protectedMode = "yes")) &&
  (decide (x.credential = "EXAMPLE-ONLY-A") || decide (x.credential = "EXAMPLE-ONLY-B"))

theorem accepts_iff (x : UnitFields) : accepts x = true ↔ required x := by
  simp [accepts, required, and_assoc, or_assoc]

theorem all_units_iff (xs : List UnitFields) :
    xs.all accepts = true ↔ ∀ x ∈ xs, required x := by
  simp [List.all_eq_true, accepts_iff]

theorem failed_unit_blocks (xs : List UnitFields) (x : UnitFields)
    (hx : x ∈ xs) (h : ¬ required x) : xs.all accepts = false := by
  cases hxs : xs.all accepts with
  | false => rfl
  | true => exact False.elim (h ((all_units_iff xs).mp hxs x hx))

end LhRedisLocalAuthModel

namespace LhRedisLocalAuthModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_bindAddress (x : Input) (h : compliant x = true) :
    x.bindAddress = "127.0.0.1" ∨ x.bindAddress = "::1" ∨ x.bindAddress = "127.0.0.1 ::1" :=
  ((compliant_iff x).mp h).1

theorem requires_protectedMode (x : Input) (h : compliant x = true) :
    x.protectedMode = "yes" :=
  ((compliant_iff x).mp h).2.1

theorem requires_credential (x : Input) (h : compliant x = true) :
    x.credential = "EXAMPLE-ONLY-A" ∨ x.credential = "EXAMPLE-ONLY-B" :=
  ((compliant_iff x).mp h).2.2

end LhRedisLocalAuthModel.Check
