-- SPDX-License-Identifier: Apache-2.0
namespace CredentialLineageIsolation

structure Row where
  kind : Nat
  issuedDigest : Nat
  presentedDigest : Nat
  revoked : Nat
  expires : Nat
  now : Nat
  owner : Nat
  requested : Nat
  principal : Nat
  resolved : Nat
  utc : Nat

def Valid (r : Row) : Prop :=
  (r.revoked = 0) ∧
  (r.kind = 1 ∨ r.kind = 2) ∧
  (0 < r.issuedDigest) ∧
  (r.issuedDigest = r.presentedDigest) ∧
  (r.now < r.expires) ∧
  (r.utc = 1) ∧
  (0 < r.owner) ∧
  (r.owner = r.requested) ∧
  (0 < r.principal) ∧
  (r.principal = r.resolved)

def accepts (r : Row) : Bool :=
  decide (r.revoked = 0) &&
  decide (r.kind = 1 ∨ r.kind = 2) &&
  decide (0 < r.issuedDigest) &&
  decide (r.issuedDigest = r.presentedDigest) &&
  decide (r.now < r.expires) &&
  decide (r.utc = 1) &&
  decide (0 < r.owner) &&
  decide (r.owner = r.requested) &&
  decide (0 < r.principal) &&
  decide (r.principal = r.resolved)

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

theorem consequence (r : Row) (h : Valid r) : r.requested ≠ 0 ∧ r.now < r.expires := by
  rcases h with ⟨_, _, _, _, t, _, a, b, _⟩
  exact ⟨b ▸ Nat.ne_of_gt a, t⟩

end CredentialLineageIsolation
