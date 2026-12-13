namespace LhActionsPrPinsModel

/-- Projected fields in the bounded actions-pr-pins source grammar. -/
structure UnitFields where
  trigger : String
  permission : String
  revision : String
  persist : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.trigger = "pull_request") ∧
  (x.permission = "read") ∧
  (x.revision = "@11bd71901bbe5b1630ceea73d27597364c9af683" ∨ x.revision = "@3df4ab11eba7bda6032a0b82a6bb43b11571feac") ∧
  (x.persist = "false")

def accepts (x : UnitFields) : Bool :=
  (decide (x.trigger = "pull_request")) &&
  (decide (x.permission = "read")) &&
  (decide (x.revision = "@11bd71901bbe5b1630ceea73d27597364c9af683") || decide (x.revision = "@3df4ab11eba7bda6032a0b82a6bb43b11571feac")) &&
  (decide (x.persist = "false"))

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

end LhActionsPrPinsModel

namespace LhActionsPrPinsModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_trigger (x : Input) (h : compliant x = true) :
    x.trigger = "pull_request" :=
  ((compliant_iff x).mp h).1

theorem requires_permission (x : Input) (h : compliant x = true) :
    x.permission = "read" :=
  ((compliant_iff x).mp h).2.1

theorem requires_revision (x : Input) (h : compliant x = true) :
    x.revision = "@11bd71901bbe5b1630ceea73d27597364c9af683" ∨ x.revision = "@3df4ab11eba7bda6032a0b82a6bb43b11571feac" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_persist (x : Input) (h : compliant x = true) :
    x.persist = "false" :=
  ((compliant_iff x).mp h).2.2.2

end LhActionsPrPinsModel.Check
