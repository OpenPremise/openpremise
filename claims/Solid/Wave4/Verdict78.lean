-- SPDX-License-Identifier: Apache-2.0
namespace MC78

inductive Verdict where
  | yes | no | pending
  deriving DecidableEq, Repr

open Verdict

def both : Verdict → Verdict → Verdict
  | no, _ | _, no => no
  | yes, yes => yes
  | _, _ => pending

theorem both_yes (x y : Verdict) :
    both x y = yes ↔ x = yes ∧ y = yes := by
  cases x <;> cases y <;> simp [both]

theorem both_no (x y : Verdict) :
    both x y = no ↔ x = no ∨ y = no := by
  cases x <;> cases y <;> simp [both]

theorem incomplete (x : Verdict) :
    x = pending ↔ x ≠ yes ∧ x ≠ no := by
  cases x <;> simp

variable {α : Type}

def scan (classify : α → Verdict) : List α → Verdict
  | [] => yes
  | x :: xs => both (classify x) (scan classify xs)

theorem scan_yes (c : α → Verdict) (xs : List α) :
    scan c xs = yes ↔ ∀ x ∈ xs, c x = yes := by
  induction xs with
  | nil => simp [scan]
  | cons x xs ih => simp [scan, both_yes, ih]

theorem scan_no (c : α → Verdict) (xs : List α) :
    scan c xs = no ↔ ∃ x ∈ xs, c x = no := by
  induction xs with
  | nil => simp [scan]
  | cons x xs ih => simp [scan, both_no, ih]

-- A missing inventory cannot supply a universal certificate.
def inventory (c : α → Verdict) (xs : List α) : Verdict :=
  if xs.isEmpty then pending else scan c xs

theorem inventory_yes (c : α → Verdict) (xs : List α) :
    inventory c xs = yes ↔ xs ≠ [] ∧ ∀ x ∈ xs, c x = yes := by
  cases xs <;> simp [inventory, scan_yes]

theorem inventory_no (c : α → Verdict) (xs : List α) :
    inventory c xs = no ↔ ∃ x ∈ xs, c x = no := by
  cases xs <;> simp [inventory, scan_no]

-- The intended predicate must agree with the policy reading (A7).
-- The declared scope and its observed projection must coincide (A8).
-- Neither obligation is discharged by the checker.
def A7 (intended policy : α → Prop) := ∀ x, intended x ↔ policy x
def A8 (declared observed : List α) := declared = observed

theorem transfer {intended policy : α → Prop} {declared observed : List α}
    (reading : A7 intended policy) (coverage : A8 declared observed) :
    (observed ≠ [] ∧ ∀ x ∈ observed, policy x) ↔
    (declared ≠ [] ∧ ∀ x ∈ declared, intended x) := by
  unfold A7 at reading
  unfold A8 at coverage
  simp only [coverage, reading]

#print axioms both_yes
#print axioms both_no
#print axioms incomplete
#print axioms scan_yes
#print axioms scan_no
#print axioms inventory_yes
#print axioms inventory_no
#print axioms transfer

end MC78
