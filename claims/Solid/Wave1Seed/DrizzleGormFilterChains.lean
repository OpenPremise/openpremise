-- SPDX-License-Identifier: Apache-2.0
namespace drizzle_gorm_filter_chains

structure Claim where
  operation : Nat
  field : Nat
  argument : Nat

structure Observed where
  operation : Nat
  field : Nat
  argument : Nat
  chainId : Nat
  filterId : Nat
  terminalId : Nat
  hasWhere : Nat
  equals : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.hasWhere = 1 ∧
  o.equals = 1 ∧
  o.chainId = o.filterId ∧
  o.chainId = o.terminalId ∧
  o.operation = c.operation ∧
  o.field = c.field ∧
  o.argument = c.argument

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.hasWhere = 1) &&
  decide (o.equals = 1) &&
  decide (o.chainId = o.filterId) &&
  decide (o.chainId = o.terminalId) &&
  decide (o.operation = c.operation) &&
  decide (o.field = c.field) &&
  decide (o.argument = c.argument)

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

end drizzle_gorm_filter_chains
