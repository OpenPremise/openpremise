-- SPDX-License-Identifier: Apache-2.0
namespace JwtAlgorithmAndExpiryPolicy

structure Row where
  algorithm : Nat
  pinned : Nat
  keyFamily : Nat
  signature : Nat
  expVerified : Nat
  expires : Nat
  now : Nat
  issuer : Nat
  expectedIssuer : Nat
  audience : Nat
  expectedAudience : Nat

def Valid (r : Row) : Prop :=
  (r.signature = 1) ∧
  (1 ≤ r.pinned ∧ r.pinned ≤ 3) ∧
  (r.algorithm = r.pinned) ∧
  (r.keyFamily = r.pinned) ∧
  (r.expVerified = 1) ∧
  (r.now < r.expires) ∧
  (0 < r.issuer) ∧
  (r.issuer = r.expectedIssuer) ∧
  (0 < r.audience) ∧
  (r.audience = r.expectedAudience)

def accepts (r : Row) : Bool :=
  decide (r.signature = 1) &&
  decide (1 ≤ r.pinned ∧ r.pinned ≤ 3) &&
  decide (r.algorithm = r.pinned) &&
  decide (r.keyFamily = r.pinned) &&
  decide (r.expVerified = 1) &&
  decide (r.now < r.expires) &&
  decide (0 < r.issuer) &&
  decide (r.issuer = r.expectedIssuer) &&
  decide (0 < r.audience) &&
  decide (r.audience = r.expectedAudience)

theorem reflects (r : Row) : accepts r = true ↔ Valid r := by
  simp [accepts, Valid, and_assoc]

def check (obs : Option Row) (_other : Option Row) : Option Bool :=
  obs.map accepts

theorem holds (r : Row) (s : Option Row) :
    check (some r) s = some true ↔ Valid r := by
  simp [check, reflects]

theorem refutes (r : Row) (s : Option Row) :
    check (some r) s = some false ↔ ¬ Valid r := by
  simp [check, ← Bool.not_eq_true, reflects]

theorem unresolved (s : Option Row) : check none s = none := by rfl

theorem isolated (r s t : Option Row) : check r s = check r t := by rfl

def batch (rs : List Row) : Bool :=
  !rs.isEmpty && rs.all accepts

theorem batch_correct (rs : List Row) :
    batch rs = true ↔ rs ≠ [] ∧ ∀ r ∈ rs, Valid r := by
  simp [batch, reflects]

theorem consequence (r : Row) (h : Valid r) : r.algorithm = r.keyFamily ∧ r.algorithm ≠ 0 := by
  rcases h with ⟨_, ⟨a, _⟩, b, c, _⟩
  exact ⟨b.trans c.symm, b.symm ▸ Nat.ne_of_gt a⟩

end JwtAlgorithmAndExpiryPolicy
