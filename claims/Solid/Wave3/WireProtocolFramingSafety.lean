-- SPDX-License-Identifier: Apache-2.0
namespace MC71.WireProtocolFramingSafety

structure Row where
  cl_count : Nat
  te_count : Nat
  invalid_lengths : Nat
  invalid_codings : Nat
  final_chunked : Nat
  declared_bytes : Nat
  body_bytes : Nat
  header_lines : Nat
  crlf_pairs : Nat
  bare_breaks : Nat
  folded_lines : Nat
  bad_fields : Nat
  consumed_bytes : Nat
  frame_bytes : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (r.cl_count + r.te_count ≤ 1) ∧
  (r.invalid_lengths = 0) ∧
  (r.invalid_codings = 0) ∧
  (r.final_chunked = r.te_count) ∧
  ((r.cl_count = 1) ∨ (r.declared_bytes = 0)) ∧
  ((r.te_count = 1) ∨ (r.declared_bytes = r.body_bytes)) ∧
  (r.header_lines ≥ r.cl_count + r.te_count) ∧
  (r.crlf_pairs = r.header_lines + 2) ∧
  (r.bare_breaks = 0) ∧
  (r.folded_lines = 0) ∧
  (r.bad_fields = 0) ∧
  (r.consumed_bytes = r.frame_bytes)

def accepts (r : Row) : Bool :=
  decide (r.cl_count + r.te_count ≤ 1) &&
  decide (r.invalid_lengths = 0) &&
  decide (r.invalid_codings = 0) &&
  decide (r.final_chunked = r.te_count) &&
  decide ((r.cl_count = 1) ∨ (r.declared_bytes = 0)) &&
  decide ((r.te_count = 1) ∨ (r.declared_bytes = r.body_bytes)) &&
  decide (r.header_lines ≥ r.cl_count + r.te_count) &&
  decide (r.crlf_pairs = r.header_lines + 2) &&
  decide (r.bare_breaks = 0) &&
  decide (r.folded_lines = 0) &&
  decide (r.bad_fields = 0) &&
  decide (r.consumed_bytes = r.frame_bytes)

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

theorem consequence (r : Row) (h : Valid r) : (r.te_count > 0 → r.cl_count = 0 ∧ r.final_chunked = 1) ∧ (r.cl_count + r.te_count = 0 → r.body_bytes = 0) := by
  unfold Valid at h
  omega

end MC71.WireProtocolFramingSafety
