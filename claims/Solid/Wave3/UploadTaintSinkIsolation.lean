-- SPDX-License-Identifier: Apache-2.0
namespace MC71.UploadTaintSinkIsolation

structure Row where
  sink_kind : Nat
  upload : Nat
  tracked_source : Nat
  alias_count : Nat
  traced_aliases : Nat
  sink_paths : Nat
  isolated_paths : Nat
  tainted_bytes : Nat
  unscrubbed_copies : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (1 ≤ r.sink_kind ∧ r.sink_kind ≤ 2) ∧
  (0 < r.upload) ∧
  (r.upload = r.tracked_source) ∧
  (0 < r.alias_count) ∧
  (r.alias_count = r.traced_aliases) ∧
  (0 < r.sink_paths) ∧
  (r.isolated_paths = r.sink_paths) ∧
  (r.tainted_bytes = 0) ∧
  (r.unscrubbed_copies = 0)

def accepts (r : Row) : Bool :=
  decide (1 ≤ r.sink_kind ∧ r.sink_kind ≤ 2) &&
  decide (0 < r.upload) &&
  decide (r.upload = r.tracked_source) &&
  decide (0 < r.alias_count) &&
  decide (r.alias_count = r.traced_aliases) &&
  decide (0 < r.sink_paths) &&
  decide (r.isolated_paths = r.sink_paths) &&
  decide (r.tainted_bytes = 0) &&
  decide (r.unscrubbed_copies = 0)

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

theorem consequence (r : Row) (h : Valid r) : 0 < r.traced_aliases ∧ 0 < r.isolated_paths ∧ r.tainted_bytes + r.unscrubbed_copies = 0 := by
  unfold Valid at h
  omega

end MC71.UploadTaintSinkIsolation
