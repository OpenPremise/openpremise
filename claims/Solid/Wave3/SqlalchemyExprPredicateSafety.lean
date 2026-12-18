-- SPDX-License-Identifier: Apache-2.0
namespace MC71.SqlalchemyExprPredicateSafety

structure Row where
  expression : Nat
  executed_expression : Nat
  predicate_count : Nat
  parameterized_count : Nat
  placeholders : Nat
  bindings : Nat
  matched_slots : Nat
  interpolated : Nat
  raw_fragments : Nat
  bind_step : Nat
  execute_step : Nat
  bound_revision : Nat
  executed_revision : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.expression) ∧
  (r.expression = r.executed_expression) ∧
  (r.predicate_count > 0) ∧
  (r.parameterized_count = r.predicate_count) ∧
  (0 < r.placeholders) ∧
  (r.bindings = r.placeholders) ∧
  (r.matched_slots = r.placeholders) ∧
  (r.interpolated = 0) ∧
  (r.raw_fragments = 0) ∧
  (0 < r.bind_step) ∧
  (r.bind_step < r.execute_step) ∧
  (r.bound_revision = r.executed_revision)

def accepts (r : Row) : Bool :=
  decide (0 < r.expression) &&
  decide (r.expression = r.executed_expression) &&
  decide (r.predicate_count > 0) &&
  decide (r.parameterized_count = r.predicate_count) &&
  decide (0 < r.placeholders) &&
  decide (r.bindings = r.placeholders) &&
  decide (r.matched_slots = r.placeholders) &&
  decide (r.interpolated = 0) &&
  decide (r.raw_fragments = 0) &&
  decide (0 < r.bind_step) &&
  decide (r.bind_step < r.execute_step) &&
  decide (r.bound_revision = r.executed_revision)

theorem reflects (r : Row) : accepts r = true ↔ Valid r := by
  simp [accepts, Valid, and_assoc]

def check (obs : State) (_other : State) : Option Bool :=
  obs.map accepts

theorem holds (r : Row) (s : State) :
    check (some r) s = some true ↔ Valid r := by
  simp [check, reflects]

theorem refutes (r : Row) (s : State) :
    check (some r) s = some false ↔ ¬ Valid r := by
  simp [check, ← Bool.not_eq_true, reflects]

theorem unresolved (s : State) : check none s = none := by rfl

theorem isolated (r s t : State) : check r s = check r t := by rfl

def batch (rs : List Row) : Bool :=
  !rs.isEmpty && rs.all accepts

theorem batch_correct (rs : List Row) :
    batch rs = true ↔ rs ≠ [] ∧ ∀ r ∈ rs, Valid r := by
  simp [batch, reflects]

theorem consequence (r : Row) (h : Valid r) : 0 < r.bindings ∧ r.matched_slots = r.bindings ∧ r.raw_fragments + r.interpolated = 0 := by
  unfold Valid at h
  omega

end MC71.SqlalchemyExprPredicateSafety
