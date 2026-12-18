-- SPDX-License-Identifier: Apache-2.0
namespace payment_chain_closure

structure Claim where
  owner : Nat
  dispatcher : Nat
  ownedAst : Nat
  closure : List Nat
  digests : List Nat

structure Observed where
  owner : Nat
  dispatchers : List Nat
  ownedAst : Nat
  closure : List Nat
  digests : List Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.ownedAst = c.ownedAst ∧
  o.owner = c.owner ∧
  o.dispatchers = [c.dispatcher]

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.ownedAst = c.ownedAst) &&
  decide (o.owner = c.owner) &&
  decide (o.dispatchers = [c.dispatcher])

theorem reflects (c : Claim) (o : Observed) :
    accepts c o = true ↔ Valid c o := by
  simp [accepts, Valid, and_assoc]

def check (c : Claim) (obs : Option Observed) (_sibling : Nat) : Option Bool :=
  match obs with
  | none => none
  | some o => if accepts c o then
        if o.closure = c.closure ∧ o.digests = c.digests then some true else none
      else some false

theorem holds (c : Claim) (o : Observed) (s : Nat) :
    check c (some o) s = some true ↔ Valid c o ∧ o.closure = c.closure ∧ o.digests = c.digests := by
  by_cases h : Valid c o <;> simp [check, reflects, h]

theorem refutes (c : Claim) (o : Observed) (s : Nat) :
    check c (some o) s = some false ↔ ¬ Valid c o := by
  by_cases h : Valid c o <;> simp [check, reflects, h]

theorem drift (c : Claim) (o : Observed) (s : Nat) :
    check c (some o) s = none ↔ Valid c o ∧ ¬ (o.closure = c.closure ∧ o.digests = c.digests) := by
  by_cases h : Valid c o <;> simp [check, reflects, h]

theorem unresolved (c : Claim) (s : Nat) :
    check c none s = none := by
  rfl

theorem isolated (c : Claim) (o : Option Observed) (s t : Nat) :
    check c o s = check c o t := by
  rfl

end payment_chain_closure
