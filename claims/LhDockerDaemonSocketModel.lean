namespace LhDockerDaemonSocketModel

/-- Projected fields in the bounded docker-daemon-socket source grammar. -/
structure UnitFields where
  listeners : String
  noNewPrivileges : String
  liveRestore : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.listeners = "[\"unix:///var/run/docker.sock\"]" ∨ x.listeners = "[\"unix:///run/docker.sock\"]") ∧
  (x.noNewPrivileges = "true") ∧
  (x.liveRestore = "true")

def accepts (x : UnitFields) : Bool :=
  (decide (x.listeners = "[\"unix:///var/run/docker.sock\"]") || decide (x.listeners = "[\"unix:///run/docker.sock\"]")) &&
  (decide (x.noNewPrivileges = "true")) &&
  (decide (x.liveRestore = "true"))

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

end LhDockerDaemonSocketModel

namespace LhDockerDaemonSocketModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_listeners (x : Input) (h : compliant x = true) :
    x.listeners = "[\"unix:///var/run/docker.sock\"]" ∨ x.listeners = "[\"unix:///run/docker.sock\"]" :=
  ((compliant_iff x).mp h).1

theorem requires_noNewPrivileges (x : Input) (h : compliant x = true) :
    x.noNewPrivileges = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_liveRestore (x : Input) (h : compliant x = true) :
    x.liveRestore = "true" :=
  ((compliant_iff x).mp h).2.2

end LhDockerDaemonSocketModel.Check
