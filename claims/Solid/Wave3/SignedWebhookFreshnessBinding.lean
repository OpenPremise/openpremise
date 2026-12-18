-- SPDX-License-Identifier: Apache-2.0
namespace MC71.SignedWebhookFreshnessBinding

structure Row where
  signed_body : Nat
  effect_body : Nat
  signed_time : Nat
  checked_time : Nat
  now : Nat
  max_age : Nat
  signature_ok : Nat
  verify_step : Nat
  effect_step : Nat
  effect_paths : Nat
  fresh_paths : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.signed_body) ∧
  (r.signed_body = r.effect_body) ∧
  (r.signed_time = r.checked_time) ∧
  (r.signed_time ≤ r.now) ∧
  (r.now ≤ r.signed_time + r.max_age) ∧
  (r.signature_ok = 1) ∧
  (0 < r.verify_step) ∧
  (r.verify_step < r.effect_step) ∧
  (0 < r.effect_paths) ∧
  (r.fresh_paths = r.effect_paths)

def accepts (r : Row) : Bool :=
  decide (0 < r.signed_body) &&
  decide (r.signed_body = r.effect_body) &&
  decide (r.signed_time = r.checked_time) &&
  decide (r.signed_time ≤ r.now) &&
  decide (r.now ≤ r.signed_time + r.max_age) &&
  decide (r.signature_ok = 1) &&
  decide (0 < r.verify_step) &&
  decide (r.verify_step < r.effect_step) &&
  decide (0 < r.effect_paths) &&
  decide (r.fresh_paths = r.effect_paths)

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

theorem consequence (r : Row) (h : Valid r) : r.now - r.checked_time ≤ r.max_age ∧ r.checked_time ≤ r.now ∧ 0 < r.fresh_paths := by
  unfold Valid at h
  omega

end MC71.SignedWebhookFreshnessBinding
