-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.Verdict78

namespace MC78.Closure
open Verdict

-- Each declaration and every reachable edge incurs a separate obligation.
-- A floating source or unresolved edge cannot supply an exact lock binding.
structure Obligation where
  path : String
  line : Nat
  parent : String
  packageName : String
  resolved : Bool
  immutable : Bool
  compatible : Bool

def closed (d : Obligation) : Prop :=
  d.resolved = true ∧ d.immutable = true ∧ d.compatible = true

def classify (d : Obligation) : Verdict :=
  if d.resolved && d.immutable && d.compatible then yes else pending

def check := inventory classify

theorem allowed (d : Obligation) : classify d = yes ↔ closed d := by
  simp [classify, closed, and_assoc]

theorem holds (xs : List Obligation) :
    check xs = yes ↔ xs ≠ [] ∧ ∀ d ∈ xs, closed d := by
  simp only [check, inventory_yes, allowed]

theorem unresolved (xs : List Obligation) :
    check xs = pending ↔ xs = [] ∨ ∃ d ∈ xs, ¬ closed d := by
  have never (d : Obligation) : classify d ≠ no := by
    unfold classify
    split <;> simp
  have noRefutation : check xs ≠ no := by
    simp [check, inventory_no, never]
  rw [incomplete, and_iff_left noRefutation, ne_eq, holds]
  cases xs with
  | nil => simp
  | cons head tail => by_cases h : closed head <;> simp [h]

theorem certified {intended : Obligation → Prop} {scope xs : List Obligation}
    (reading : A7 intended closed) (coverage : A8 scope xs) :
    check xs = yes ↔ scope ≠ [] ∧ ∀ d ∈ scope, intended d :=
  (holds xs).trans (transfer reading coverage)

#print axioms allowed
#print axioms holds
#print axioms unresolved
#print axioms certified

end MC78.Closure
