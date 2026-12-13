namespace LhAwsIamReadModel

/-- Projected fields in the bounded aws-iam-read source grammar. -/
structure UnitFields where
  action : String
  resource : String
  statementId : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.action = "s3:GetObject" ∨ x.action = "s3:GetObjectVersion") ∧
  (x.resource = "arn:aws:s3:::reports/summary.csv" ∨ x.resource = "arn:aws:s3:::reports/totals.csv") ∧
  (x.statementId = "ReadReports" ∨ x.statementId = "ReportReader")

def accepts (x : UnitFields) : Bool :=
  (decide (x.action = "s3:GetObject") || decide (x.action = "s3:GetObjectVersion")) &&
  (decide (x.resource = "arn:aws:s3:::reports/summary.csv") || decide (x.resource = "arn:aws:s3:::reports/totals.csv")) &&
  (decide (x.statementId = "ReadReports") || decide (x.statementId = "ReportReader"))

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

end LhAwsIamReadModel

namespace LhAwsIamReadModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_action (x : Input) (h : compliant x = true) :
    x.action = "s3:GetObject" ∨ x.action = "s3:GetObjectVersion" :=
  ((compliant_iff x).mp h).1

theorem requires_resource (x : Input) (h : compliant x = true) :
    x.resource = "arn:aws:s3:::reports/summary.csv" ∨ x.resource = "arn:aws:s3:::reports/totals.csv" :=
  ((compliant_iff x).mp h).2.1

theorem requires_statementId (x : Input) (h : compliant x = true) :
    x.statementId = "ReadReports" ∨ x.statementId = "ReportReader" :=
  ((compliant_iff x).mp h).2.2

end LhAwsIamReadModel.Check
