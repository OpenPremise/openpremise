-- SPDX-License-Identifier: Apache-2.0
namespace ConstantTimeMacAndReplay

structure Row where
  algorithm : Nat
  constantTime : Nat
  maxAgeSeconds : Nat
  age : Nat
  future : Nat
  authenticated : Nat

def Valid (r : Row) : Prop :=
  (r.constantTime = 1) ∧
  (r.algorithm = 256 ∨ r.algorithm = 384 ∨ r.algorithm = 512) ∧
  (r.age ≤ r.maxAgeSeconds) ∧
  (r.maxAgeSeconds ≤ 300) ∧
  (r.future = 0) ∧
  (r.authenticated = 1)

def accepts (r : Row) : Bool :=
  decide (r.constantTime = 1) &&
  decide (r.algorithm = 256 ∨ r.algorithm = 384 ∨ r.algorithm = 512) &&
  decide (r.age ≤ r.maxAgeSeconds) &&
  decide (r.maxAgeSeconds ≤ 300) &&
  decide (r.future = 0) &&
  decide (r.authenticated = 1)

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

theorem consequence (r : Row) (h : Valid r) : r.age ≤ 300 := by
  exact Nat.le_trans h.2.2.1 h.2.2.2.1

end ConstantTimeMacAndReplay
