-- SPDX-License-Identifier: Apache-2.0
namespace zod_result_discriminants

structure Claim where
  schema : Nat
  inputId : Nat
  success : Nat

structure Observed where
  schema : Nat
  inputId : Nat
  parseId : Nat
  resultId : Nat
  success : Nat

def Valid (c : Claim) (o : Observed) : Prop :=
  o.schema = c.schema ∧
  o.inputId = c.inputId ∧
  o.success = c.success ∧
  o.resultId = o.parseId

def accepts (c : Claim) (o : Observed) : Bool :=
  decide (o.schema = c.schema) &&
  decide (o.inputId = c.inputId) &&
  decide (o.success = c.success) &&
  decide (o.resultId = o.parseId)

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

end zod_result_discriminants
