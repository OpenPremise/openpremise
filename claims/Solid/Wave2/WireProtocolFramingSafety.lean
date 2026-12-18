-- SPDX-License-Identifier: Apache-2.0
namespace WireProtocolFramingSafety

structure Row where
  hasLength : Nat
  chunked : Nat
  nosniff : Nat
  descriptor : Nat
  noStore : Nat
  cookies : Nat
  permittedCookies : Nat

def Valid (r : Row) : Prop :=
  (r.nosniff = 1) ∧
  (r.hasLength ≤ 1) ∧
  (r.chunked ≤ 1) ∧
  (r.hasLength = 0 ∨ r.chunked = 0) ∧
  (r.descriptor ≤ 1) ∧
  (r.noStore ≤ 1) ∧
  (r.descriptor = 0 ∨ r.noStore = 1) ∧
  (r.cookies ≤ r.permittedCookies)

def accepts (r : Row) : Bool :=
  decide (r.nosniff = 1) &&
  decide (r.hasLength ≤ 1) &&
  decide (r.chunked ≤ 1) &&
  decide (r.hasLength = 0 ∨ r.chunked = 0) &&
  decide (r.descriptor ≤ 1) &&
  decide (r.noStore ≤ 1) &&
  decide (r.descriptor = 0 ∨ r.noStore = 1) &&
  decide (r.cookies ≤ r.permittedCookies)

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

theorem consequence (r : Row) (h : Valid r) : r.chunked = 1 → r.hasLength = 0 := by
  intro transfer
  rcases h with ⟨_, _, _, a | b, _⟩
  · exact a
  · simp [transfer] at b

end WireProtocolFramingSafety
