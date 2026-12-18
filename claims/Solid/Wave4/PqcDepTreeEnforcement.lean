-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.Verdict78

namespace MC78.Deps
open Verdict

inductive Crypto where
  | fips | hybrid | nonCrypto | classical | unknown
  deriving DecidableEq

-- One observed resolution per node, including depth, identity and location.
-- Unknown reachability or an unresolved version invalidates the pin.
structure Node where
  path : String
  line : Nat
  pkg : String
  version : String
  via : List String
  pinned : Bool
  crypto : Crypto

def acceptable (n : Node) : Prop :=
  n.pinned = true ∧ (n.crypto = .fips ∨ n.crypto = .hybrid ∨ n.crypto = .nonCrypto)

def classify (n : Node) : Verdict :=
  if n.pinned then
    match n.crypto with
    | .fips | .hybrid | .nonCrypto => yes
    | .classical => no
    | .unknown => pending
  else pending

def check := inventory classify

theorem allowed (n : Node) : classify n = yes ↔ acceptable n := by
  unfold classify acceptable
  cases n.pinned <;> cases n.crypto <;> simp

theorem classical (n : Node) :
    classify n = no ↔ n.pinned = true ∧ n.crypto = .classical := by
  unfold classify
  cases n.pinned <;> cases n.crypto <;> simp

theorem holds (xs : List Node) :
    check xs = yes ↔ xs ≠ [] ∧ ∀ n ∈ xs, acceptable n := by
  simp only [check, inventory_yes, allowed]

-- The witness retains its path and parent chain. No depth cutoff.
theorem disproven (xs : List Node) :
    check xs = no ↔ ∃ n ∈ xs, n.pinned = true ∧ n.crypto = .classical := by
  simp only [check, inventory_no, classical]

theorem certified {intended : Node → Prop} {scope xs : List Node}
    (reading : A7 intended acceptable) (coverage : A8 scope xs) :
    check xs = yes ↔ scope ≠ [] ∧ ∀ n ∈ scope, intended n :=
  (holds xs).trans (transfer reading coverage)

#print axioms allowed
#print axioms classical
#print axioms holds
#print axioms disproven
#print axioms certified

end MC78.Deps
