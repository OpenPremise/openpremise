namespace LhNginxProxyFramingModel

/-- Projected fields in the bounded nginx-proxy-framing source grammar. -/
structure UnitFields where
  buffering : String
  connectionHeader : String
  transferEncoding : String
  contentLengthLine : String
  upstream : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.buffering = "on") ∧
  (x.connectionHeader = "") ∧
  (x.transferEncoding = "") ∧
  (x.contentLengthLine = "") ∧
  (x.upstream = "http://reports" ∨ x.upstream = "http://reports_backup")

def accepts (x : UnitFields) : Bool :=
  (decide (x.buffering = "on")) &&
  (decide (x.connectionHeader = "")) &&
  (decide (x.transferEncoding = "")) &&
  (decide (x.contentLengthLine = "")) &&
  (decide (x.upstream = "http://reports") || decide (x.upstream = "http://reports_backup"))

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

end LhNginxProxyFramingModel

namespace LhNginxProxyFramingModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_buffering (x : Input) (h : compliant x = true) :
    x.buffering = "on" :=
  ((compliant_iff x).mp h).1

theorem requires_connectionHeader (x : Input) (h : compliant x = true) :
    x.connectionHeader = "" :=
  ((compliant_iff x).mp h).2.1

theorem requires_transferEncoding (x : Input) (h : compliant x = true) :
    x.transferEncoding = "" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_contentLengthLine (x : Input) (h : compliant x = true) :
    x.contentLengthLine = "" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_upstream (x : Input) (h : compliant x = true) :
    x.upstream = "http://reports" ∨ x.upstream = "http://reports_backup" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhNginxProxyFramingModel.Check
