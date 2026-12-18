-- SPDX-License-Identifier: Apache-2.0
namespace MC71.ThreadedCallIdentityBinding

structure Row where
  expected_symbol : Nat
  bound_symbol : Nat
  invoked_symbol : Nat
  bound_receiver : Nat
  call_receiver : Nat
  candidates : Nat
  bind_step : Nat
  decision_step : Nat
  bind_epoch : Nat
  call_epoch : Nat
  rebindings : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.expected_symbol) ∧
  (r.expected_symbol = r.bound_symbol) ∧
  (r.bound_symbol = r.invoked_symbol) ∧
  (0 < r.bound_receiver) ∧
  (r.bound_receiver = r.call_receiver) ∧
  (r.candidates = 1) ∧
  (0 < r.bind_step) ∧
  (r.bind_step < r.decision_step) ∧
  (r.bind_epoch = r.call_epoch) ∧
  (r.rebindings = 0)

def accepts (r : Row) : Bool :=
  decide (0 < r.expected_symbol) &&
  decide (r.expected_symbol = r.bound_symbol) &&
  decide (r.bound_symbol = r.invoked_symbol) &&
  decide (0 < r.bound_receiver) &&
  decide (r.bound_receiver = r.call_receiver) &&
  decide (r.candidates = 1) &&
  decide (0 < r.bind_step) &&
  decide (r.bind_step < r.decision_step) &&
  decide (r.bind_epoch = r.call_epoch) &&
  decide (r.rebindings = 0)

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

theorem consequence (r : Row) (h : Valid r) : r.invoked_symbol = r.expected_symbol ∧ r.invoked_symbol ≠ 0 ∧ 2 ≤ r.decision_step := by
  unfold Valid at h
  omega

end MC71.ThreadedCallIdentityBinding
