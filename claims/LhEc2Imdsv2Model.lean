namespace LhEc2Imdsv2Model

/-- Projected fields in the bounded ec2-imdsv2 source grammar. -/
structure UnitFields where
  instanceId : String
  tokens : String
  hops : Nat
  ipv6 : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.instanceId = "i-0123456789abcdef0" ∨ x.instanceId = "i-0123456789abcdef2") ∧
  (x.tokens = "required") ∧
  (1 ≤ x.hops ∧ x.hops ≤ 1) ∧
  (x.ipv6 = "disabled")

def accepts (x : UnitFields) : Bool :=
  (decide (x.instanceId = "i-0123456789abcdef0") || decide (x.instanceId = "i-0123456789abcdef2")) &&
  (decide (x.tokens = "required")) &&
  (decide (1 ≤ x.hops) && decide (x.hops ≤ 1)) &&
  (decide (x.ipv6 = "disabled"))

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

end LhEc2Imdsv2Model

namespace LhEc2Imdsv2Model.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_instanceId (x : Input) (h : compliant x = true) :
    x.instanceId = "i-0123456789abcdef0" ∨ x.instanceId = "i-0123456789abcdef2" :=
  ((compliant_iff x).mp h).1

theorem requires_tokens (x : Input) (h : compliant x = true) :
    x.tokens = "required" :=
  ((compliant_iff x).mp h).2.1

theorem requires_hops (x : Input) (h : compliant x = true) :
    1 ≤ x.hops ∧ x.hops ≤ 1 :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_ipv6 (x : Input) (h : compliant x = true) :
    x.ipv6 = "disabled" :=
  ((compliant_iff x).mp h).2.2.2

end LhEc2Imdsv2Model.Check
