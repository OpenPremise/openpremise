namespace LhK8sPodSecctxModel

/-- Projected fields in the bounded k8s-pod-secctx source grammar. -/
structure UnitFields where
  hostPid : String
  nonRoot : String
  seccomp : String
  imageTag : String
  escalation : String
  readOnly : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.hostPid = "false") ∧
  (x.nonRoot = "true") ∧
  (x.seccomp = "RuntimeDefault") ∧
  (x.imageTag = "v1" ∨ x.imageTag = "v2") ∧
  (x.escalation = "false") ∧
  (x.readOnly = "true")

def accepts (x : UnitFields) : Bool :=
  (decide (x.hostPid = "false")) &&
  (decide (x.nonRoot = "true")) &&
  (decide (x.seccomp = "RuntimeDefault")) &&
  (decide (x.imageTag = "v1") || decide (x.imageTag = "v2")) &&
  (decide (x.escalation = "false")) &&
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

end LhK8sPodSecctxModel

namespace LhK8sPodSecctxModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_hostPid (x : Input) (h : compliant x = true) :
    x.hostPid = "false" :=
  ((compliant_iff x).mp h).1

theorem requires_nonRoot (x : Input) (h : compliant x = true) :
    x.nonRoot = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_seccomp (x : Input) (h : compliant x = true) :
    x.seccomp = "RuntimeDefault" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_imageTag (x : Input) (h : compliant x = true) :
    x.imageTag = "v1" ∨ x.imageTag = "v2" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_escalation (x : Input) (h : compliant x = true) :
    x.escalation = "false" :=
  ((compliant_iff x).mp h).2.2.2.2.1

theorem requires_readOnly (x : Input) (h : compliant x = true) :
    x.readOnly = "true" :=
  ((compliant_iff x).mp h).2.2.2.2.2

end LhK8sPodSecctxModel.Check
