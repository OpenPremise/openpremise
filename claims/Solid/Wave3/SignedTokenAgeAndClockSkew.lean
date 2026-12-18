-- SPDX-License-Identifier: Apache-2.0
namespace MC71.SignedTokenAgeAndClockSkew

structure Row where
  signed_token : Nat
  verified_token : Nat
  signature_ok : Nat
  issued_at : Nat
  expires_at : Nat
  now : Nat
  skew : Nat
  max_age : Nat
  skew_limit : Nat
  age_limit : Nat
  verify_step : Nat
  use_step : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.signed_token) ∧
  (r.signed_token = r.verified_token) ∧
  (r.signature_ok = 1) ∧
  (r.issued_at < r.expires_at) ∧
  (r.now < r.expires_at) ∧
  (r.issued_at ≤ r.now + r.skew) ∧
  (r.now ≤ r.issued_at + r.max_age) ∧
  (r.skew ≤ r.skew_limit) ∧
  (r.max_age ≤ r.age_limit) ∧
  (0 < r.verify_step) ∧
  (r.verify_step < r.use_step)

def accepts (r : Row) : Bool :=
  decide (0 < r.signed_token) &&
  decide (r.signed_token = r.verified_token) &&
  decide (r.signature_ok = 1) &&
  decide (r.issued_at < r.expires_at) &&
  decide (r.now < r.expires_at) &&
  decide (r.issued_at ≤ r.now + r.skew) &&
  decide (r.now ≤ r.issued_at + r.max_age) &&
  decide (r.skew ≤ r.skew_limit) &&
  decide (r.max_age ≤ r.age_limit) &&
  decide (0 < r.verify_step) &&
  decide (r.verify_step < r.use_step)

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

theorem consequence (r : Row) (h : Valid r) : r.now - r.issued_at ≤ r.age_limit ∧ r.issued_at - r.now ≤ r.skew_limit ∧ 0 < r.expires_at - r.now := by
  unfold Valid at h
  omega

end MC71.SignedTokenAgeAndClockSkew
