-- SPDX-License-Identifier: Apache-2.0
namespace django_flask_url_mounts

structure Claim where
  framework : Nat
  pathParts : List Nat
  namespaceId : Nat
  endpoint : Nat
  defaultValue : Nat

structure Observed where
  framework : Nat
  outerParts : List Nat
  innerParts : List Nat
  localParts : List Nat
  namespaceId : Nat
  endpoint : Nat
  mountId : Nat
  defaultMount : Nat
  inherited : Nat
  override : Nat
  hasOverride : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.outerParts ++ o.innerParts ++ o.localParts = c.pathParts ∧
  o.framework = c.framework ∧
  o.namespaceId = c.namespaceId ∧
  o.endpoint = c.endpoint ∧
  o.defaultMount = o.mountId ∧
  (if o.hasOverride = 1 then o.override else o.inherited) = c.defaultValue

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.outerParts ++ o.innerParts ++ o.localParts = c.pathParts) &&
  decide (o.framework = c.framework) &&
  decide (o.namespaceId = c.namespaceId) &&
  decide (o.endpoint = c.endpoint) &&
  decide (o.defaultMount = o.mountId) &&
  decide ((if o.hasOverride = 1 then o.override else o.inherited) = c.defaultValue)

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

end django_flask_url_mounts
