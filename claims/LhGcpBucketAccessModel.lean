namespace LhGcpBucketAccessModel

/-- Projected fields in the bounded gcp-bucket-access source grammar. -/
structure UnitFields where
  bucketName : String
  uniformAccess : String
  publicPrevention : String
  versioning : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.bucketName = "reports-main" ∨ x.bucketName = "reports-archive") ∧
  (x.uniformAccess = "true") ∧
  (x.publicPrevention = "enforced") ∧
  (x.versioning = "true")

def accepts (x : UnitFields) : Bool :=
  (decide (x.bucketName = "reports-main") || decide (x.bucketName = "reports-archive")) &&
  (decide (x.uniformAccess = "true")) &&
  (decide (x.publicPrevention = "enforced")) &&
  (decide (x.versioning = "true"))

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

end LhGcpBucketAccessModel

namespace LhGcpBucketAccessModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_bucketName (x : Input) (h : compliant x = true) :
    x.bucketName = "reports-main" ∨ x.bucketName = "reports-archive" :=
  ((compliant_iff x).mp h).1

theorem requires_uniformAccess (x : Input) (h : compliant x = true) :
    x.uniformAccess = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_publicPrevention (x : Input) (h : compliant x = true) :
    x.publicPrevention = "enforced" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_versioning (x : Input) (h : compliant x = true) :
    x.versioning = "true" :=
  ((compliant_iff x).mp h).2.2.2

end LhGcpBucketAccessModel.Check
