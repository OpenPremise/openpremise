namespace LhS3PublicBlockModel

/-- Projected fields in the bounded s3-public-block source grammar. -/
structure UnitFields where
  bucket : String
  blockPublicAcls : String
  ignorePublicAcls : String
  blockPublicPolicy : String
  restrictPublicBuckets : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.bucket = "reports-main" ∨ x.bucket = "reports-archive") ∧
  (x.blockPublicAcls = "true") ∧
  (x.ignorePublicAcls = "true") ∧
  (x.blockPublicPolicy = "true") ∧
  (x.restrictPublicBuckets = "true")

def accepts (x : UnitFields) : Bool :=
  (decide (x.bucket = "reports-main") || decide (x.bucket = "reports-archive")) &&
  (decide (x.blockPublicAcls = "true")) &&
  (decide (x.ignorePublicAcls = "true")) &&
  (decide (x.blockPublicPolicy = "true")) &&
  (decide (x.restrictPublicBuckets = "true"))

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

end LhS3PublicBlockModel

namespace LhS3PublicBlockModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_bucket (x : Input) (h : compliant x = true) :
    x.bucket = "reports-main" ∨ x.bucket = "reports-archive" :=
  ((compliant_iff x).mp h).1

theorem requires_blockPublicAcls (x : Input) (h : compliant x = true) :
    x.blockPublicAcls = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_ignorePublicAcls (x : Input) (h : compliant x = true) :
    x.ignorePublicAcls = "true" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_blockPublicPolicy (x : Input) (h : compliant x = true) :
    x.blockPublicPolicy = "true" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_restrictPublicBuckets (x : Input) (h : compliant x = true) :
    x.restrictPublicBuckets = "true" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhS3PublicBlockModel.Check
