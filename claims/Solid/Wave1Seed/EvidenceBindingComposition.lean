-- SPDX-License-Identifier: Apache-2.0
namespace evidence_binding_composition

structure Claim where
  grade : Nat
  inputDigest : Nat
  premises : List Nat
  refusals : List Nat
  witness : Nat

structure Observed where
  grade : Nat
  inputDigest : Nat
  premises : List Nat
  firstRefusals : List Nat
  nextRefusals : List Nat
  witness : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  (∀ p ∈ o.premises, p ∈ c.premises) ∧
  (∀ p ∈ c.premises, p ∈ o.premises) ∧
  o.grade = c.grade ∧
  o.inputDigest = c.inputDigest ∧
  o.firstRefusals ++ o.nextRefusals = c.refusals ∧
  o.witness = c.witness

def accepts (c : Claim) (o : Observed) : Bool :=
  (o.premises.all fun p => c.premises.contains p) &&
  (c.premises.all fun p => o.premises.contains p) &&
  decide (o.grade = c.grade) &&
  decide (o.inputDigest = c.inputDigest) &&
  decide (o.firstRefusals ++ o.nextRefusals = c.refusals) &&
  decide (o.witness = c.witness)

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

end evidence_binding_composition
