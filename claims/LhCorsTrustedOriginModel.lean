namespace LhCorsTrustedOriginModel

/-- Projected fields in the bounded cors-trusted-origin source grammar. -/
structure UnitFields where
  origin : String
  credentials : String
  vary : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.origin = "https://app.example" ∨ x.origin = "https://admin.example") ∧
  (x.credentials = "true") ∧
  (x.vary = "Origin" ∨ x.vary = "Origin, Accept-Encoding")

def accepts (x : UnitFields) : Bool :=
  (decide (x.origin = "https://app.example") || decide (x.origin = "https://admin.example")) &&
  (decide (x.credentials = "true")) &&
  (decide (x.vary = "Origin") || decide (x.vary = "Origin, Accept-Encoding"))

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

end LhCorsTrustedOriginModel

namespace LhCorsTrustedOriginModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_origin (x : Input) (h : compliant x = true) :
    x.origin = "https://app.example" ∨ x.origin = "https://admin.example" :=
  ((compliant_iff x).mp h).1

theorem requires_credentials (x : Input) (h : compliant x = true) :
    x.credentials = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_vary (x : Input) (h : compliant x = true) :
    x.vary = "Origin" ∨ x.vary = "Origin, Accept-Encoding" :=
  ((compliant_iff x).mp h).2.2

end LhCorsTrustedOriginModel.Check
