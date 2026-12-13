namespace LhTlsClientVerifyModel

/-- Projected fields in the bounded tls-client-verify source grammar. -/
structure UnitFields where
  checkHostname : String
  verifyMode : String
  hostname : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.checkHostname = "True") ∧
  (x.verifyMode = "CERT_REQUIRED") ∧
  (x.hostname = "\"api.example\"" ∨ x.hostname = "\"admin.example\"")

def accepts (x : UnitFields) : Bool :=
  (decide (x.checkHostname = "True")) &&
  (decide (x.verifyMode = "CERT_REQUIRED")) &&
  (decide (x.hostname = "\"api.example\"") || decide (x.hostname = "\"admin.example\""))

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

end LhTlsClientVerifyModel

namespace LhTlsClientVerifyModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_checkHostname (x : Input) (h : compliant x = true) :
    x.checkHostname = "True" :=
  ((compliant_iff x).mp h).1

theorem requires_verifyMode (x : Input) (h : compliant x = true) :
    x.verifyMode = "CERT_REQUIRED" :=
  ((compliant_iff x).mp h).2.1

theorem requires_hostname (x : Input) (h : compliant x = true) :
    x.hostname = "\"api.example\"" ∨ x.hostname = "\"admin.example\"" :=
  ((compliant_iff x).mp h).2.2

end LhTlsClientVerifyModel.Check
