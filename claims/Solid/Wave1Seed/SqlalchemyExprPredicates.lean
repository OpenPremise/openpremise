-- SPDX-License-Identifier: Apache-2.0
namespace sqlalchemy_expr_predicates

structure Claim where
  leftOwner : Nat
  leftColumn : Nat
  rightOwner : Nat
  rightColumn : Nat

structure Observed where
  leftOwner : Nat
  leftColumn : Nat
  rightOwner : Nat
  rightColumn : Nat
  whereNode : Nat
  comparisonNode : Nat
  equals : Nat
  rhsColumn : Nat
  positive : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.rhsColumn = 1 ∧
  o.positive = 1 ∧
  o.equals = 1 ∧
  o.comparisonNode = o.whereNode ∧
  o.leftOwner = c.leftOwner ∧
  o.leftColumn = c.leftColumn ∧
  o.rightOwner = c.rightOwner ∧
  o.rightColumn = c.rightColumn

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.rhsColumn = 1) &&
  decide (o.positive = 1) &&
  decide (o.equals = 1) &&
  decide (o.comparisonNode = o.whereNode) &&
  decide (o.leftOwner = c.leftOwner) &&
  decide (o.leftColumn = c.leftColumn) &&
  decide (o.rightOwner = c.rightOwner) &&
  decide (o.rightColumn = c.rightColumn)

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

end sqlalchemy_expr_predicates
