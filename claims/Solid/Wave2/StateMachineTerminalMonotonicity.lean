-- SPDX-License-Identifier: Apache-2.0
namespace StateMachineTerminalMonotonicity

structure Row where
  prior : Nat
  nextState : Nat

def Valid (r : Row) : Prop :=
  (r.prior ≤ 2) ∧
  (1 ≤ r.prior) ∧
  (r.nextState ≤ 6) ∧
  ((r.prior = 1 ∧ (r.nextState = 2 ∨ r.nextState = 6)) ∨ (2 ≤ r.prior ∧ 3 ≤ r.nextState))

def accepts (r : Row) : Bool :=
  decide (r.prior ≤ 2) &&
  decide (1 ≤ r.prior) &&
  decide (r.nextState ≤ 6) &&
  decide ((r.prior = 1 ∧ (r.nextState = 2 ∨ r.nextState = 6)) ∨ (2 ≤ r.prior ∧ 3 ≤ r.nextState))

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

theorem consequence (r : Row) (h : Valid r) : 3 ≤ r.prior → False := by
  intro terminal
  exact Nat.not_le_of_gt (Nat.lt_of_lt_of_le (by decide : 2 < 3) terminal) h.1

end StateMachineTerminalMonotonicity
