namespace LhPostgresTenantRlsModel

/-- Projected fields in the bounded postgres-tenant-rls source grammar. -/
structure UnitFields where
  rlsMode : String
  ownerMode : String
  combination : String
  readFilter : String
  writeFilter : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.rlsMode = "ENABLE") ∧
  (x.ownerMode = "FORCE") ∧
  (x.combination = "RESTRICTIVE") ∧
  (x.readFilter = "tenant_id = current_setting('app.tenant')::uuid" ∨ x.readFilter = "tenant_id = current_setting('app.tenant', true)::uuid") ∧
  (x.writeFilter = "tenant_id = current_setting('app.tenant')::uuid" ∨ x.writeFilter = "tenant_id = current_setting('app.tenant', true)::uuid")

def accepts (x : UnitFields) : Bool :=
  (decide (x.rlsMode = "ENABLE")) &&
  (decide (x.ownerMode = "FORCE")) &&
  (decide (x.combination = "RESTRICTIVE")) &&
  (decide (x.readFilter = "tenant_id = current_setting('app.tenant')::uuid") || decide (x.readFilter = "tenant_id = current_setting('app.tenant', true)::uuid")) &&
  (decide (x.writeFilter = "tenant_id = current_setting('app.tenant')::uuid") || decide (x.writeFilter = "tenant_id = current_setting('app.tenant', true)::uuid"))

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

end LhPostgresTenantRlsModel

namespace LhPostgresTenantRlsModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_rlsMode (x : Input) (h : compliant x = true) :
    x.rlsMode = "ENABLE" :=
  ((compliant_iff x).mp h).1

theorem requires_ownerMode (x : Input) (h : compliant x = true) :
    x.ownerMode = "FORCE" :=
  ((compliant_iff x).mp h).2.1

theorem requires_combination (x : Input) (h : compliant x = true) :
    x.combination = "RESTRICTIVE" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_readFilter (x : Input) (h : compliant x = true) :
    x.readFilter = "tenant_id = current_setting('app.tenant')::uuid" ∨ x.readFilter = "tenant_id = current_setting('app.tenant', true)::uuid" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_writeFilter (x : Input) (h : compliant x = true) :
    x.writeFilter = "tenant_id = current_setting('app.tenant')::uuid" ∨ x.writeFilter = "tenant_id = current_setting('app.tenant', true)::uuid" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhPostgresTenantRlsModel.Check
