namespace LhS3TlsOnlyModel

/-- Projected fields in the bounded s3-tls-only source grammar. -/
structure UnitFields where
  effect : String
  principal : String
  action : String
  resources : String
  transportFlag : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.effect = "Deny") ∧
  (x.principal = "\"*\"") ∧
  (x.action = "s3:*" ∨ x.action = "*") ∧
  (x.resources = "[\"arn:aws:s3:::reports\",\"arn:aws:s3:::reports/*\"]" ∨ x.resources = "[\"arn:aws:s3:::reports/*\",\"arn:aws:s3:::reports\"]") ∧
  (x.transportFlag = "false")

def accepts (x : UnitFields) : Bool :=
  (decide (x.effect = "Deny")) &&
  (decide (x.principal = "\"*\"")) &&
  (decide (x.action = "s3:*") || decide (x.action = "*")) &&
  (decide (x.resources = "[\"arn:aws:s3:::reports\",\"arn:aws:s3:::reports/*\"]") || decide (x.resources = "[\"arn:aws:s3:::reports/*\",\"arn:aws:s3:::reports\"]")) &&
  (decide (x.transportFlag = "false"))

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

end LhS3TlsOnlyModel

namespace LhS3TlsOnlyModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_effect (x : Input) (h : compliant x = true) :
    x.effect = "Deny" :=
  ((compliant_iff x).mp h).1

theorem requires_principal (x : Input) (h : compliant x = true) :
    x.principal = "\"*\"" :=
  ((compliant_iff x).mp h).2.1

theorem requires_action (x : Input) (h : compliant x = true) :
    x.action = "s3:*" ∨ x.action = "*" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_resources (x : Input) (h : compliant x = true) :
    x.resources = "[\"arn:aws:s3:::reports\",\"arn:aws:s3:::reports/*\"]" ∨ x.resources = "[\"arn:aws:s3:::reports/*\",\"arn:aws:s3:::reports\"]" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_transportFlag (x : Input) (h : compliant x = true) :
    x.transportFlag = "false" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhS3TlsOnlyModel.Check
