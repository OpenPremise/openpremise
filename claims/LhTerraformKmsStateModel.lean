namespace LhTerraformKmsStateModel

/-- Projected fields in the bounded terraform-kms-state source grammar. -/
structure UnitFields where
  objectKey : String
  encrypt : String
  kmsKey : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.objectKey = "prod/main.tfstate" ∨ x.objectKey = "staging/main.tfstate") ∧
  (x.encrypt = "true") ∧
  (x.kmsKey = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111")

def accepts (x : UnitFields) : Bool :=
  (decide (x.objectKey = "prod/main.tfstate") || decide (x.objectKey = "staging/main.tfstate")) &&
  (decide (x.encrypt = "true")) &&
  (decide (x.kmsKey = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111"))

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

end LhTerraformKmsStateModel

namespace LhTerraformKmsStateModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_objectKey (x : Input) (h : compliant x = true) :
    x.objectKey = "prod/main.tfstate" ∨ x.objectKey = "staging/main.tfstate" :=
  ((compliant_iff x).mp h).1

theorem requires_encrypt (x : Input) (h : compliant x = true) :
    x.encrypt = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_kmsKey (x : Input) (h : compliant x = true) :
    x.kmsKey = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-1111-1111-111111111111" :=
  ((compliant_iff x).mp h).2.2

end LhTerraformKmsStateModel.Check
