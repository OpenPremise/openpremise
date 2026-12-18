-- SPDX-License-Identifier: Apache-2.0
namespace MC71.OrmWriteTenantIsolation

structure Row where
  operation : Nat
  target : Nat
  predicate_target : Nat
  tenant : Nat
  predicate_tenant : Nat
  write_paths : Nat
  scoped_paths : Nat
  predicate_step : Nat
  write_step : Nat
  bypasses : Nat
  unscoped_raw : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (1 ≤ r.operation ∧ r.operation ≤ 4) ∧
  (0 < r.target) ∧
  (r.predicate_target = r.target) ∧
  (0 < r.tenant) ∧
  (r.predicate_tenant = r.tenant) ∧
  (0 < r.write_paths) ∧
  (r.scoped_paths = r.write_paths) ∧
  (0 < r.predicate_step) ∧
  (r.predicate_step < r.write_step) ∧
  (r.bypasses = 0) ∧
  (r.unscoped_raw = 0)

def accepts (r : Row) : Bool :=
  decide (1 ≤ r.operation ∧ r.operation ≤ 4) &&
  decide (0 < r.target) &&
  decide (r.predicate_target = r.target) &&
  decide (0 < r.tenant) &&
  decide (r.predicate_tenant = r.tenant) &&
  decide (0 < r.write_paths) &&
  decide (r.scoped_paths = r.write_paths) &&
  decide (0 < r.predicate_step) &&
  decide (r.predicate_step < r.write_step) &&
  decide (r.bypasses = 0) &&
  decide (r.unscoped_raw = 0)

theorem reflects (r : Row) : accepts r = true ↔ Valid r := by
  simp [accepts, Valid, and_assoc]

def check (obs : State) (_other : State) : Option Bool :=
  obs.map accepts

theorem holds (r : Row) (s : State) :
    check (some r) s = some true ↔ Valid r := by
  simp [check, reflects]

theorem refutes (r : Row) (s : State) :
    check (some r) s = some false ↔ ¬ Valid r := by
  simp [check, ← Bool.not_eq_true, reflects]

theorem unresolved (s : State) : check none s = none := by rfl

theorem isolated (r s t : State) : check r s = check r t := by rfl

def batch (rs : List Row) : Bool :=
  !rs.isEmpty && rs.all accepts

theorem batch_correct (rs : List Row) :
    batch rs = true ↔ rs ≠ [] ∧ ∀ r ∈ rs, Valid r := by
  simp [batch, reflects]

theorem consequence (r : Row) (h : Valid r) : r.predicate_target ≠ 0 ∧ r.predicate_tenant ≠ 0 ∧ 0 < r.scoped_paths ∧ 2 ≤ r.write_step := by
  unfold Valid at h
  omega

end MC71.OrmWriteTenantIsolation
