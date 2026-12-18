-- SPDX-License-Identifier: Apache-2.0
namespace OrmWriteTenantScoping

structure Row where
  operation : Nat
  column : Nat
  expectedColumn : Nat
  owner : Nat
  bound : Nat
  explicitScope : Nat
  equality : Nat
  allRows : Nat
  rawSql : Nat

def Valid (r : Row) : Prop :=
  (r.rawSql = 0) ∧
  (1 ≤ r.operation ∧ r.operation ≤ 3) ∧
  (r.expectedColumn = 1 ∨ r.expectedColumn = 2) ∧
  (r.column = r.expectedColumn) ∧
  (0 < r.owner) ∧
  (r.owner = r.bound) ∧
  (r.explicitScope = 1) ∧
  (r.equality = 1) ∧
  (r.allRows = 1)

def accepts (r : Row) : Bool :=
  decide (r.rawSql = 0) &&
  decide (1 ≤ r.operation ∧ r.operation ≤ 3) &&
  decide (r.expectedColumn = 1 ∨ r.expectedColumn = 2) &&
  decide (r.column = r.expectedColumn) &&
  decide (0 < r.owner) &&
  decide (r.owner = r.bound) &&
  decide (r.explicitScope = 1) &&
  decide (r.equality = 1) &&
  decide (r.allRows = 1)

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

theorem consequence (r : Row) (h : Valid r) : r.bound ≠ 0 ∧ (r.column = 1 ∨ r.column = 2) := by
  rcases h with ⟨_, _, a, b, c, d, _⟩
  exact ⟨d ▸ Nat.ne_of_gt c, b.symm ▸ a⟩

end OrmWriteTenantScoping
