-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.Verdict78

namespace MC78.Migration
open Verdict

-- Canonical route keys and normalized policy values, sorted by key.
-- A8 requires uniqueness, faithful bindings and exhaustive inventories.
structure Policy where
  method : String
  route : String
  auth : String
  tenant : String
  pqc : String
  deriving DecidableEq

structure Pair where
  python : List Policy
  rust : List Policy
  complete : Bool

def ready (p : Pair) : Prop :=
  p.complete = true ∧ p.python ≠ [] ∧ p.rust ≠ []

def equivalent (p : Pair) : Prop :=
  ready p ∧ p.python = p.rust

instance (p : Pair) : Decidable (ready p) := by
  unfold ready
  infer_instance

def check (p : Pair) : Verdict :=
  if ready p then
    if p.python = p.rust then yes else no
  else pending

theorem holds (p : Pair) :
    check p = yes ↔ equivalent p := by
  by_cases h : ready p <;> by_cases e : p.python = p.rust <;> simp [check, equivalent, h, e]

theorem disproven (p : Pair) :
    check p = no ↔ ready p ∧ p.python ≠ p.rust := by
  by_cases h : ready p <;> by_cases e : p.python = p.rust <;> simp [check, h, e]

theorem preserved (p : Pair) (h : check p = yes) :
    ∀ row, row ∈ p.python ↔ row ∈ p.rust := by
  intro row
  rw [((holds p).mp h).2]

theorem certified {intended : Pair → Prop} {scope observed : Pair}
    (reading : A7 intended equivalent) (coverage : A8 [scope] [observed]) :
    check observed = yes ↔ intended scope := by
  have e : scope = observed := by simpa [A8] using coverage
  rw [holds, e, reading observed]

#print axioms holds
#print axioms disproven
#print axioms preserved
#print axioms certified

end MC78.Migration
