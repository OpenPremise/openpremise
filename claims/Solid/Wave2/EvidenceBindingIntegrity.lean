-- SPDX-License-Identifier: Apache-2.0
namespace EvidenceBindingIntegrity

structure Row where
  row : Nat
  evidenceRow : Nat
  digest : Nat
  recordDigest : Nat
  recomputed : Nat
  engine : Nat
  evidenceEngine : Nat
  locator : Nat
  records : Nat

def Valid (r : Row) : Prop :=
  (0 < r.locator) ∧
  (r.records = 1) ∧
  (0 < r.row) ∧
  (r.row = r.evidenceRow) ∧
  (0 < r.digest) ∧
  (r.digest = r.recordDigest) ∧
  (r.recordDigest = r.recomputed) ∧
  (0 < r.engine) ∧
  (r.engine = r.evidenceEngine)

def accepts (r : Row) : Bool :=
  decide (0 < r.locator) &&
  decide (r.records = 1) &&
  decide (0 < r.row) &&
  decide (r.row = r.evidenceRow) &&
  decide (0 < r.digest) &&
  decide (r.digest = r.recordDigest) &&
  decide (r.recordDigest = r.recomputed) &&
  decide (0 < r.engine) &&
  decide (r.engine = r.evidenceEngine)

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

theorem consequence (r : Row) (h : Valid r) : r.digest = r.recomputed ∧ r.recomputed ≠ 0 := by
  rcases h with ⟨_, _, _, _, hn, a, b, _⟩
  exact ⟨a.trans b, (a.trans b) ▸ Nat.ne_of_gt hn⟩

end EvidenceBindingIntegrity
