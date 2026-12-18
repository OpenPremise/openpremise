-- SPDX-License-Identifier: Apache-2.0
namespace RegistrationCompletenessGuard

structure Row where
  mount : Nat
  prefixId : Nat
  effectivePrefix : Nat
  endpoint : Nat
  registered : Nat
  auth : Nat
  inheritedAuth : Nat
  scopeId : Nat
  inheritedScope : Nat
  declared : Nat
  visited : Nat
  copies : Nat
  afterExit : Nat
  protectedExit : Nat

def Valid (r : Row) : Prop :=
  (r.auth = r.inheritedAuth) ∧
  (1 ≤ r.mount ∧ r.mount ≤ 3) ∧
  (0 < r.prefixId) ∧
  (r.prefixId = r.effectivePrefix) ∧
  (0 < r.endpoint) ∧
  (r.endpoint = r.registered) ∧
  (0 < r.auth) ∧
  (0 < r.scopeId) ∧
  (r.scopeId = r.inheritedScope) ∧
  (0 < r.declared) ∧
  (r.declared = r.visited) ∧
  (r.copies = 1) ∧
  (r.afterExit ≤ 1) ∧
  (r.protectedExit ≤ 1) ∧
  (r.afterExit = 0 ∨ r.protectedExit = 1)

def accepts (r : Row) : Bool :=
  decide (r.auth = r.inheritedAuth) &&
  decide (1 ≤ r.mount ∧ r.mount ≤ 3) &&
  decide (0 < r.prefixId) &&
  decide (r.prefixId = r.effectivePrefix) &&
  decide (0 < r.endpoint) &&
  decide (r.endpoint = r.registered) &&
  decide (0 < r.auth) &&
  decide (0 < r.scopeId) &&
  decide (r.scopeId = r.inheritedScope) &&
  decide (0 < r.declared) &&
  decide (r.declared = r.visited) &&
  decide (r.copies = 1) &&
  decide (r.afterExit ≤ 1) &&
  decide (r.protectedExit ≤ 1) &&
  decide (r.afterExit = 0 ∨ r.protectedExit = 1)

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

theorem consequence (r : Row) (h : Valid r) : r.inheritedAuth ≠ 0 ∧ r.inheritedScope ≠ 0 := by
  rcases h with ⟨a, _, _, _, _, _, b, c, d, _⟩
  exact ⟨a ▸ Nat.ne_of_gt b, d ▸ Nat.ne_of_gt c⟩

end RegistrationCompletenessGuard
