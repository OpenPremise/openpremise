-- SPDX-License-Identifier: Apache-2.0
namespace MC71.AccountLedgerChainDominance

structure Row where
  account : Nat
  checked_receiver : Nat
  write_receiver : Nat
  guard_step : Nat
  write_step : Nat
  write_paths : Nat
  guarded_paths : Nat
  guard_epoch : Nat
  write_epoch : Nat
  bypasses : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.account) ∧
  (r.account = r.checked_receiver) ∧
  (r.checked_receiver = r.write_receiver) ∧
  (0 < r.guard_step) ∧
  (r.guard_step < r.write_step) ∧
  (0 < r.write_paths) ∧
  (r.guarded_paths = r.write_paths) ∧
  (r.guard_epoch = r.write_epoch) ∧
  (r.bypasses = 0)

def accepts (r : Row) : Bool :=
  decide (0 < r.account) &&
  decide (r.account = r.checked_receiver) &&
  decide (r.checked_receiver = r.write_receiver) &&
  decide (0 < r.guard_step) &&
  decide (r.guard_step < r.write_step) &&
  decide (0 < r.write_paths) &&
  decide (r.guarded_paths = r.write_paths) &&
  decide (r.guard_epoch = r.write_epoch) &&
  decide (r.bypasses = 0)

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

theorem consequence (r : Row) (h : Valid r) : r.account = r.write_receiver ∧ 2 ≤ r.write_step ∧ 0 < r.guarded_paths := by
  unfold Valid at h
  omega

end MC71.AccountLedgerChainDominance
