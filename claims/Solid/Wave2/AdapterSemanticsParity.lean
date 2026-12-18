-- SPDX-License-Identifier: Apache-2.0
namespace AdapterSemanticsParity

structure Row where
  language : Nat
  expectedSite : Nat
  emittedSite : Nat
  expectedPolarity : Nat
  polarity : Nat
  staticBinding : Nat
  modeled : Nat
  result : Nat
  emitted : Nat

def Valid (r : Row) : Prop :=
  (r.emitted = 1) ∧
  (1 ≤ r.language ∧ r.language ≤ 5) ∧
  (0 < r.expectedSite) ∧
  (r.expectedSite = r.emittedSite) ∧
  (r.expectedPolarity ≤ 1) ∧
  (r.polarity = r.expectedPolarity) ∧
  (r.staticBinding ≤ 1) ∧
  (r.modeled ≤ 1) ∧
  (((r.staticBinding = 0 ∨ r.modeled = 0) ∧ r.result = 3) ∨ (r.staticBinding = 1 ∧ r.modeled = 1 ∧ ((r.polarity = 1 ∧ r.result = 1) ∨ (r.polarity = 0 ∧ r.result = 2))))

def accepts (r : Row) : Bool :=
  decide (r.emitted = 1) &&
  decide (1 ≤ r.language ∧ r.language ≤ 5) &&
  decide (0 < r.expectedSite) &&
  decide (r.expectedSite = r.emittedSite) &&
  decide (r.expectedPolarity ≤ 1) &&
  decide (r.polarity = r.expectedPolarity) &&
  decide (r.staticBinding ≤ 1) &&
  decide (r.modeled ≤ 1) &&
  decide (((r.staticBinding = 0 ∨ r.modeled = 0) ∧ r.result = 3) ∨ (r.staticBinding = 1 ∧ r.modeled = 1 ∧ ((r.polarity = 1 ∧ r.result = 1) ∨ (r.polarity = 0 ∧ r.result = 2))))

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

theorem consequence (r : Row) (h : Valid r) : r.result = 1 → r.staticBinding = 1 ∧ r.modeled = 1 ∧ r.polarity = 1 := by
  intro ok
  rcases h with ⟨_, _, _, _, _, _, _, _, ⟨_, bad⟩ | ⟨a, b, ⟨c, _⟩ | ⟨_, bad⟩⟩⟩
  · simp [ok] at bad
  · exact ⟨a, b, c⟩
  · simp [ok] at bad

end AdapterSemanticsParity
