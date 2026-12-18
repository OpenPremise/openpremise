-- SPDX-License-Identifier: Apache-2.0
namespace nestjs_controller_scopes

structure Claim where
  pathParts : List Nat
  method : Nat
  classGuard : Nat
  methodGuard : Nat
  admin : Nat

structure Observed where
  prefixParts : List Nat
  localParts : List Nat
  method : Nat
  classGuard : Nat
  methodGuard : Nat
  admin : Nat
  metadataMethod : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.classGuard = c.classGuard ∧
  o.methodGuard = c.methodGuard ∧
  o.prefixParts ++ o.localParts = c.pathParts ∧
  o.method = c.method ∧
  o.admin = c.admin ∧
  o.metadataMethod = o.method

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.classGuard = c.classGuard) &&
  decide (o.methodGuard = c.methodGuard) &&
  decide (o.prefixParts ++ o.localParts = c.pathParts) &&
  decide (o.method = c.method) &&
  decide (o.admin = c.admin) &&
  decide (o.metadataMethod = o.method)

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

end nestjs_controller_scopes
