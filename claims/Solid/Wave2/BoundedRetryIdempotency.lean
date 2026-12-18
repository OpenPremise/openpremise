-- SPDX-License-Identifier: Apache-2.0
namespace BoundedRetryIdempotency

structure Row where
  transport : Nat
  key : Nat
  verified : Nat
  originalKey : Nat
  retries : Nat
  attempt : Nat
  deadline : Nat
  ceiling : Nat

def Valid (r : Row) : Prop :=
  (r.verified = 1) ∧
  (r.transport = 1 ∨ r.transport = 2) ∧
  (0 < r.key) ∧
  (r.key = r.originalKey) ∧
  (0 < r.attempt) ∧
  (r.attempt ≤ r.retries) ∧
  (r.retries ≤ 3) ∧
  (0 < r.deadline) ∧
  (r.deadline ≤ r.ceiling)

def accepts (r : Row) : Bool :=
  decide (r.verified = 1) &&
  decide (r.transport = 1 ∨ r.transport = 2) &&
  decide (0 < r.key) &&
  decide (r.key = r.originalKey) &&
  decide (0 < r.attempt) &&
  decide (r.attempt ≤ r.retries) &&
  decide (r.retries ≤ 3) &&
  decide (0 < r.deadline) &&
  decide (r.deadline ≤ r.ceiling)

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

theorem consequence (r : Row) (h : Valid r) : r.attempt ≤ 3 ∧ 0 < r.ceiling := by
  rcases h with ⟨_, _, _, _, _, a, b, c, d⟩
  exact ⟨Nat.le_trans a b, Nat.lt_of_lt_of_le c d⟩

end BoundedRetryIdempotency
