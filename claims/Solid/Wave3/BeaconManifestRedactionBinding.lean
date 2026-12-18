-- SPDX-License-Identifier: Apache-2.0
namespace MC71.BeaconManifestRedactionBinding

structure Row where
  manifest : Nat
  redacted_manifest : Nat
  comment_manifest : Nat
  result_id : Nat
  comment_result : Nat
  uploaded_result : Nat
  redaction_ok : Nat
  leaked_bytes : Nat
  redact_step : Nat
  upload_step : Nat
  comment_step : Nat

abbrev State := Option Row

def Valid (r : Row) : Prop :=
  (0 < r.manifest) ∧
  (r.manifest = r.redacted_manifest) ∧
  (r.manifest = r.comment_manifest) ∧
  (0 < r.result_id) ∧
  (r.comment_result = r.result_id) ∧
  (r.uploaded_result = r.result_id) ∧
  (r.redaction_ok = 1) ∧
  (r.leaked_bytes = 0) ∧
  (0 < r.redact_step) ∧
  (r.redact_step < r.upload_step) ∧
  (r.redact_step < r.comment_step)

def accepts (r : Row) : Bool :=
  decide (0 < r.manifest) &&
  decide (r.manifest = r.redacted_manifest) &&
  decide (r.manifest = r.comment_manifest) &&
  decide (0 < r.result_id) &&
  decide (r.comment_result = r.result_id) &&
  decide (r.uploaded_result = r.result_id) &&
  decide (r.redaction_ok = 1) &&
  decide (r.leaked_bytes = 0) &&
  decide (0 < r.redact_step) &&
  decide (r.redact_step < r.upload_step) &&
  decide (r.redact_step < r.comment_step)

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

theorem consequence (r : Row) (h : Valid r) : r.comment_result = r.uploaded_result ∧ r.redacted_manifest = r.comment_manifest ∧ 0 < r.uploaded_result := by
  unfold Valid at h
  omega

end MC71.BeaconManifestRedactionBinding
