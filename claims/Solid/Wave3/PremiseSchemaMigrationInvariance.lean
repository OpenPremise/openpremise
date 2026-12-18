-- SPDX-License-Identifier: Apache-2.0
namespace MC71.PremiseSchemaMigrationInvariance

structure Row where
  from_version : Nat
  to_version : Nat
  required_keys : Nat
  legacy_present : Nat
  mapped_keys : Nat
  distinct_targets : Nat
  retained_keys : Nat
  changed_values : Nat
  missing_new : Nat
  legacy_digest : Nat
  migrated_digest : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.from_version) ∧
  (r.from_version < r.to_version) ∧
  (0 < r.required_keys) ∧
  (r.legacy_present = r.required_keys) ∧
  (r.mapped_keys = r.required_keys) ∧
  (r.distinct_targets = r.mapped_keys) ∧
  (r.retained_keys = r.required_keys) ∧
  (r.changed_values = 0) ∧
  (r.missing_new = 0) ∧
  (r.legacy_digest = r.migrated_digest)

def accepts (r : Row) : Bool :=
  decide (0 < r.from_version) &&
  decide (r.from_version < r.to_version) &&
  decide (0 < r.required_keys) &&
  decide (r.legacy_present = r.required_keys) &&
  decide (r.mapped_keys = r.required_keys) &&
  decide (r.distinct_targets = r.mapped_keys) &&
  decide (r.retained_keys = r.required_keys) &&
  decide (r.changed_values = 0) &&
  decide (r.missing_new = 0) &&
  decide (r.legacy_digest = r.migrated_digest)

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

theorem consequence (r : Row) (h : Valid r) : 0 < r.distinct_targets ∧ r.distinct_targets = r.retained_keys ∧ r.legacy_present = r.retained_keys := by
  unfold Valid at h
  omega

end MC71.PremiseSchemaMigrationInvariance
