namespace LhDockerIsolationModel

/-- Projected fields in the bounded docker-isolation source grammar. -/
structure UnitFields where
  image : String
  privileged : String
  pidMode : String
  dropCapabilities : String
  readOnly : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.image = "reports:1" ∨ x.image = "reports:2") ∧
  (x.privileged = "false") ∧
  (x.pidMode = "") ∧
  (x.dropCapabilities = "[\"ALL\"]") ∧
  (x.readOnly = "true")

def accepts (x : UnitFields) : Bool :=
  (decide (x.image = "reports:1") || decide (x.image = "reports:2")) &&
  (decide (x.privileged = "false")) &&
  (decide (x.pidMode = "")) &&
  (decide (x.dropCapabilities = "[\"ALL\"]")) &&
  (decide (x.readOnly = "true"))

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

end LhDockerIsolationModel

namespace LhDockerIsolationModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_image (x : Input) (h : compliant x = true) :
    x.image = "reports:1" ∨ x.image = "reports:2" :=
  ((compliant_iff x).mp h).1

theorem requires_privileged (x : Input) (h : compliant x = true) :
    x.privileged = "false" :=
  ((compliant_iff x).mp h).2.1

theorem requires_pidMode (x : Input) (h : compliant x = true) :
    x.pidMode = "" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_dropCapabilities (x : Input) (h : compliant x = true) :
    x.dropCapabilities = "[\"ALL\"]" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_readOnly (x : Input) (h : compliant x = true) :
    x.readOnly = "true" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhDockerIsolationModel.Check
