-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.Verdict78

namespace MC78.Source
open Verdict

inductive Status where
  | fips | hybrid | symmetric | classical | unknown
  deriving DecidableEq

structure Call where
  path : String
  line : Nat
  status : Status

def acceptable (c : Call) : Prop :=
  c.status = .fips ∨ c.status = .hybrid ∨ c.status = .symmetric

def classify (c : Call) : Verdict :=
  match c.status with
  | .fips | .hybrid | .symmetric => yes
  | .classical => no
  | .unknown => pending

def check := inventory classify

theorem allowed (c : Call) : classify c = yes ↔ acceptable c := by
  cases c with
  | mk path line s => cases s <;> simp [classify, acceptable]

theorem classical (c : Call) : classify c = no ↔ c.status = .classical := by
  cases c with
  | mk path line s => cases s <;> simp [classify]

theorem holds (xs : List Call) :
    check xs = yes ↔ xs ≠ [] ∧ ∀ c ∈ xs, acceptable c := by
  simp only [check, inventory_yes, allowed]

theorem disproven (xs : List Call) :
    check xs = no ↔ ∃ c ∈ xs, c.status = .classical := by
  simp only [check, inventory_no, classical]

theorem certified {intended : Call → Prop} {scope xs : List Call}
    (reading : A7 intended acceptable) (coverage : A8 scope xs) :
    check xs = yes ↔ scope ≠ [] ∧ ∀ c ∈ scope, intended c :=
  (holds xs).trans (transfer reading coverage)

#print axioms allowed
#print axioms classical
#print axioms holds
#print axioms disproven
#print axioms certified

end MC78.Source
