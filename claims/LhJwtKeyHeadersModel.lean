namespace LhJwtKeyHeadersModel

/-- Projected fields in the bounded jwt-key-headers source grammar. -/
structure UnitFields where
  algorithm : String
  keyId : String
  remoteKey : String
  embeddedKey : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.algorithm = "RS256") ∧
  (x.keyId = "signing-01" ∨ x.keyId = "signing-02") ∧
  (x.remoteKey = "") ∧
  (x.embeddedKey = "")

def accepts (x : UnitFields) : Bool :=
  (decide (x.algorithm = "RS256")) &&
  (decide (x.keyId = "signing-01") || decide (x.keyId = "signing-02")) &&
  (decide (x.remoteKey = "")) &&
  (decide (x.embeddedKey = ""))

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

end LhJwtKeyHeadersModel

namespace LhJwtKeyHeadersModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_algorithm (x : Input) (h : compliant x = true) :
    x.algorithm = "RS256" :=
  ((compliant_iff x).mp h).1

theorem requires_keyId (x : Input) (h : compliant x = true) :
    x.keyId = "signing-01" ∨ x.keyId = "signing-02" :=
  ((compliant_iff x).mp h).2.1

theorem requires_remoteKey (x : Input) (h : compliant x = true) :
    x.remoteKey = "" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_embeddedKey (x : Input) (h : compliant x = true) :
    x.embeddedKey = "" :=
  ((compliant_iff x).mp h).2.2.2

end LhJwtKeyHeadersModel.Check
