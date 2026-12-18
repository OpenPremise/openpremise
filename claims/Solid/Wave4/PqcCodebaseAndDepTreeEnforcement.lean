-- SPDX-License-Identifier: Apache-2.0
import claims.Solid.Wave4.PqcCodebaseEnforcement
import claims.Solid.Wave4.PqcDepTreeEnforcement

namespace MC78.Combined
open Verdict

def check (cs : List Source.Call) (ds : List Deps.Node) : Verdict :=
  both (Source.check cs) (Deps.check ds)

theorem holds (cs : List Source.Call) (ds : List Deps.Node) :
    check cs ds = yes ↔
    (cs ≠ [] ∧ ∀ c ∈ cs, Source.acceptable c) ∧
    (ds ≠ [] ∧ ∀ d ∈ ds, Deps.acceptable d) := by
  rw [check, both_yes, Source.holds, Deps.holds]

theorem disproven (cs : List Source.Call) (ds : List Deps.Node) :
    check cs ds = no ↔
    (∃ c ∈ cs, c.status = .classical) ∨
    (∃ d ∈ ds, d.pinned = true ∧ d.crypto = .classical) := by
  rw [check, both_no, Source.disproven, Deps.disproven]

theorem certified {sc cs : List Source.Call} {sd ds : List Deps.Node}
    {p : Source.Call → Prop} {q : Deps.Node → Prop}
    (sourceReading : A7 p Source.acceptable) (sourceCoverage : A8 sc cs)
    (depReading : A7 q Deps.acceptable) (depCoverage : A8 sd ds) :
    check cs ds = yes ↔
    (sc ≠ [] ∧ ∀ c ∈ sc, p c) ∧ (sd ≠ [] ∧ ∀ d ∈ sd, q d) := by
  rw [check, both_yes, Source.certified sourceReading sourceCoverage,
    Deps.certified depReading depCoverage]

theorem unresolved (cs : List Source.Call) (ds : List Deps.Node) :
    check cs ds = pending ↔
    ¬ (Source.check cs = yes ∧ Deps.check ds = yes) ∧
    ¬ (Source.check cs = no ∨ Deps.check ds = no) := by
  simp only [incomplete, check, ne_eq, both_yes, both_no]

#print axioms holds
#print axioms disproven
#print axioms certified
#print axioms unresolved

end MC78.Combined
