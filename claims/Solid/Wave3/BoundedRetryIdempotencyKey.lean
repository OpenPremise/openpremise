-- SPDX-License-Identifier: Apache-2.0
namespace MC71.BoundedRetryIdempotencyKey

structure Row where
  attempts : Nat
  retry_limit : Nat
  policy_limit : Nat
  retries : Nat
  request_id : Nat
  last_request : Nat
  same_request_attempts : Nat
  mutating : Nat
  keyed_attempts : Nat
  first_key : Nat
  last_key : Nat
  changed_keys : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.attempts) ∧
  (r.attempts ≤ r.retry_limit + 1) ∧
  (r.retry_limit ≤ r.policy_limit) ∧
  (r.retries + 1 = r.attempts) ∧
  (0 < r.request_id) ∧
  (r.last_request = r.request_id) ∧
  (r.same_request_attempts = r.attempts) ∧
  (r.mutating ≤ 1) ∧
  (r.keyed_attempts ≤ r.attempts) ∧
  ((r.mutating = 0) ∨ ((0 < r.first_key) ∧ (r.first_key = r.last_key) ∧ (r.keyed_attempts = r.attempts) ∧ (r.changed_keys = 0)))

def accepts (r : Row) : Bool :=
  decide (0 < r.attempts) &&
  decide (r.attempts ≤ r.retry_limit + 1) &&
  decide (r.retry_limit ≤ r.policy_limit) &&
  decide (r.retries + 1 = r.attempts) &&
  decide (0 < r.request_id) &&
  decide (r.last_request = r.request_id) &&
  decide (r.same_request_attempts = r.attempts) &&
  decide (r.mutating ≤ 1) &&
  decide (r.keyed_attempts ≤ r.attempts) &&
  decide ((r.mutating = 0) ∨ ((0 < r.first_key) ∧ (r.first_key = r.last_key) ∧ (r.keyed_attempts = r.attempts) ∧ (r.changed_keys = 0)))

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

theorem consequence (r : Row) (h : Valid r) : r.retries ≤ r.policy_limit ∧ (r.mutating = 1 → r.last_key ≠ 0 ∧ r.keyed_attempts ≤ r.policy_limit + 1) := by
  unfold Valid at h
  omega

end MC71.BoundedRetryIdempotencyKey
