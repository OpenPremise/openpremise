namespace LhEgressIpv4Model

/-- Projected fields in the bounded egress-ipv4 source grammar. -/
structure UnitFields where
  destination : String
  scheme : String
  port : Nat
  redirects : Nat

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.destination = "192.0.2.34" ∨ x.destination = "192.0.2.35") ∧
  (x.scheme = "https") ∧
  (x.port = 443) ∧
  (x.redirects ≤ 0)

def accepts (x : UnitFields) : Bool :=
  (decide (x.destination = "192.0.2.34") || decide (x.destination = "192.0.2.35")) &&
  (decide (x.scheme = "https")) &&
  (decide (x.port = 443)) &&
  (decide (x.redirects ≤ 0))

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

end LhEgressIpv4Model

namespace LhEgressIpv4Model.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_destination (x : Input) (h : compliant x = true) :
    x.destination = "192.0.2.34" ∨ x.destination = "192.0.2.35" :=
  ((compliant_iff x).mp h).1

theorem requires_scheme (x : Input) (h : compliant x = true) :
    x.scheme = "https" :=
  ((compliant_iff x).mp h).2.1

theorem requires_port (x : Input) (h : compliant x = true) :
    x.port = 443 :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_redirects (x : Input) (h : compliant x = true) :
    x.redirects ≤ 0 :=
  ((compliant_iff x).mp h).2.2.2

end LhEgressIpv4Model.Check
