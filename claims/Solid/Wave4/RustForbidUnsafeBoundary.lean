-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.Verdict78

namespace MC78.Rust
open Verdict

-- A known crate contributes one effective root event. A concrete root
-- without the required attribute contributes missingForbid. A missing
-- inventory is distinct from evidence that a concrete root lacks forbid.
inductive Kind where
  | forbid | deny | allow | missingForbid
  | block | function | implementation | traitDecl | foreign | deref | unknown
  deriving DecidableEq

structure Event where
  path : String
  line : Nat
  kind : Kind

def classify (e : Event) : Verdict :=
  match e.kind with
  | .forbid => yes
  | .unknown => pending
  | _ => no

def acceptable (e : Event) := e.kind = Kind.forbid

def check := inventory classify

theorem allowed (e : Event) : classify e = yes ↔ acceptable e := by
  unfold classify acceptable
  cases e.kind <;> simp

theorem forbidden (e : Event) :
    classify e = no ↔ e.kind ≠ .forbid ∧ e.kind ≠ .unknown := by
  unfold classify
  cases e.kind <;> simp

theorem holds (xs : List Event) :
    check xs = yes ↔ xs ≠ [] ∧ ∀ e ∈ xs, acceptable e := by
  simp only [check, inventory_yes, allowed]

theorem disproven (xs : List Event) :
    check xs = no ↔ ∃ e ∈ xs, e.kind ≠ .forbid ∧ e.kind ≠ .unknown := by
  simp only [check, inventory_no, forbidden]

theorem certified {intended : Event → Prop} {scope xs : List Event}
    (reading : A7 intended acceptable) (coverage : A8 scope xs) :
    check xs = yes ↔ scope ≠ [] ∧ ∀ e ∈ scope, intended e :=
  (holds xs).trans (transfer reading coverage)

#print axioms allowed
#print axioms forbidden
#print axioms holds
#print axioms disproven
#print axioms certified

end MC78.Rust
