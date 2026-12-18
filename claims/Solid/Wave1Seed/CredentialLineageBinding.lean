-- SPDX-License-Identifier: Apache-2.0
namespace credential_lineage_binding

structure Claim where
  credential : Nat
  keyOrigin : Nat
  expiry : Nat
  signer : Nat
  principal : Nat
  now : Nat

structure Observed where
  credential : Nat
  keyOrigin : Nat
  expiry : Nat
  signer : Nat
  principal : Nat
  verified : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.principal = c.principal ∧
  o.verified = 1 ∧
  o.credential = c.credential ∧
  o.keyOrigin = c.keyOrigin ∧
  o.expiry = c.expiry ∧
  o.signer = c.signer ∧
  c.now < o.expiry

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.principal = c.principal) &&
  decide (o.verified = 1) &&
  decide (o.credential = c.credential) &&
  decide (o.keyOrigin = c.keyOrigin) &&
  decide (o.expiry = c.expiry) &&
  decide (o.signer = c.signer) &&
  decide (c.now < o.expiry)

theorem reflects (c : Claim) (o : Observed) :
    accepts c o = true ↔ Valid c o := by
  simp [accepts, Valid, and_assoc]

def check (c : Claim) (obs : Option Observed) (_sibling : Nat) : Option Bool :=
  match obs with
  | none => none
  | some o => some (accepts c o)

theorem holds (c : Claim) (o : Observed) (s : Nat) :
    check c (some o) s = some true ↔ Valid c o := by
  simp [check, reflects]

theorem refutes (c : Claim) (o : Observed) (s : Nat) :
    check c (some o) s = some false ↔ ¬ Valid c o := by
  simp [check, ← Bool.not_eq_true, reflects]

theorem unresolved (c : Claim) (s : Nat) :
    check c none s = none := by
  rfl

theorem isolated (c : Claim) (o : Option Observed) (s t : Nat) :
    check c o s = check c o t := by
  rfl

end credential_lineage_binding
