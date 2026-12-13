namespace LhAzureStorageGuardModel

/-- Projected fields in the bounded azure-storage-guard source grammar. -/
structure UnitFields where
  publicBlob : String
  sharedKey : String
  httpsOnly : String
  minimumTls : String
  networkDefault : String
  networkBypass : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.publicBlob = "false") ∧
  (x.sharedKey = "false") ∧
  (x.httpsOnly = "true") ∧
  (x.minimumTls = "TLS1_2") ∧
  (x.networkDefault = "Deny") ∧
  (x.networkBypass = "None" ∨ x.networkBypass = "Logging")

def accepts (x : UnitFields) : Bool :=
  (decide (x.publicBlob = "false")) &&
  (decide (x.sharedKey = "false")) &&
  (decide (x.httpsOnly = "true")) &&
  (decide (x.minimumTls = "TLS1_2")) &&
  (decide (x.networkDefault = "Deny")) &&
  (decide (x.networkBypass = "None") || decide (x.networkBypass = "Logging"))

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

end LhAzureStorageGuardModel

namespace LhAzureStorageGuardModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_publicBlob (x : Input) (h : compliant x = true) :
    x.publicBlob = "false" :=
  ((compliant_iff x).mp h).1

theorem requires_sharedKey (x : Input) (h : compliant x = true) :
    x.sharedKey = "false" :=
  ((compliant_iff x).mp h).2.1

theorem requires_httpsOnly (x : Input) (h : compliant x = true) :
    x.httpsOnly = "true" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_minimumTls (x : Input) (h : compliant x = true) :
    x.minimumTls = "TLS1_2" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_networkDefault (x : Input) (h : compliant x = true) :
    x.networkDefault = "Deny" :=
  ((compliant_iff x).mp h).2.2.2.2.1

theorem requires_networkBypass (x : Input) (h : compliant x = true) :
    x.networkBypass = "None" ∨ x.networkBypass = "Logging" :=
  ((compliant_iff x).mp h).2.2.2.2.2

end LhAzureStorageGuardModel.Check
