-- SPDX-License-Identifier: Apache-2.0
namespace PaymentChainConservation

structure Row where
  opening : Nat
  hold : Nat
  available : Nat
  outcome : Nat
  cost : Nat
  debit : Nat
  debits : Nat
  refund : Nat
  closing : Nat

def Valid (r : Row) : Prop :=
  (r.closing = r.available + r.refund) ∧
  (0 < r.hold) ∧
  (r.opening = r.available + r.hold) ∧
  (r.refund + r.debit = r.hold) ∧
  ((r.outcome = 1 ∧ r.debits = 1 ∧ 0 < r.cost ∧ 5 * r.debit = 6 * r.cost) ∨ ((r.outcome = 2 ∨ r.outcome = 3) ∧ r.debits = 0 ∧ r.debit = 0))

def accepts (r : Row) : Bool :=
  decide (r.closing = r.available + r.refund) &&
  decide (0 < r.hold) &&
  decide (r.opening = r.available + r.hold) &&
  decide (r.refund + r.debit = r.hold) &&
  decide ((r.outcome = 1 ∧ r.debits = 1 ∧ 0 < r.cost ∧ 5 * r.debit = 6 * r.cost) ∨ ((r.outcome = 2 ∨ r.outcome = 3) ∧ r.debits = 0 ∧ r.debit = 0))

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

theorem consequence (r : Row) (h : Valid r) : r.closing + r.debit = r.opening := by
  rcases h with ⟨a, _, b, c, _⟩
  rw [a, Nat.add_assoc, c, b]

end PaymentChainConservation
