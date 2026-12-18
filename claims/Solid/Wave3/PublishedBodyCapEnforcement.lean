-- SPDX-License-Identifier: Apache-2.0
namespace MC71.PublishedBodyCapEnforcement

structure Row where
  checked_object : Nat
  published_object : Nat
  checked_revision : Nat
  published_revision : Nat
  checked_bytes : Nat
  published_bytes : Nat
  cap_bytes : Nat
  appended_bytes : Nat
  check_step : Nat
  publish_step : Nat
  publish_paths : Nat
  checked_paths : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.checked_object) ∧
  (r.checked_object = r.published_object) ∧
  (r.checked_revision = r.published_revision) ∧
  (r.checked_bytes = r.published_bytes) ∧
  (r.published_bytes ≤ r.cap_bytes) ∧
  (r.appended_bytes = 0) ∧
  (0 < r.check_step) ∧
  (r.check_step < r.publish_step) ∧
  (0 < r.publish_paths) ∧
  (r.checked_paths = r.publish_paths)

def accepts (r : Row) : Bool :=
  decide (0 < r.checked_object) &&
  decide (r.checked_object = r.published_object) &&
  decide (r.checked_revision = r.published_revision) &&
  decide (r.checked_bytes = r.published_bytes) &&
  decide (r.published_bytes ≤ r.cap_bytes) &&
  decide (r.appended_bytes = 0) &&
  decide (0 < r.check_step) &&
  decide (r.check_step < r.publish_step) &&
  decide (0 < r.publish_paths) &&
  decide (r.checked_paths = r.publish_paths)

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

theorem consequence (r : Row) (h : Valid r) : r.checked_bytes + r.appended_bytes ≤ r.cap_bytes ∧ 0 < r.checked_paths := by
  unfold Valid at h
  omega

end MC71.PublishedBodyCapEnforcement
