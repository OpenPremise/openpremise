import profiles.PgDeclaredSu24WitnessFacts

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds what both documents' seen proofs
share (profiles/PgDeclaredSu24WitnessSeenA.lean and profiles/PgDeclaredSu24WitnessSeenB.lean): that a list of
facts is seen as itself (`seen_self`), that two seen documents joined are a seen document (`seen_append`), and
that the rows see the first group's facts as written with the fills (`seen_first`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-- Each pair of a list of facts zipped with itself is one fact twice. -/
theorem zip_self_eq : ∀ {fs : List Fact} {p : Fact × Fact}, p ∈ fs.zip fs → p.2 = p.1
  | [], _, h => absurd h List.not_mem_nil
  | f :: fs, p, h => by
    rcases List.mem_cons.1 h with rfl | h'
    · rfl
    · exact zip_self_eq h'

/-- A list of facts is a document the rows see as written, with no fill on any fact. -/
theorem seen_self (fs : List Fact) : SeenDocument fs fs :=
  ⟨rfl, fun p hp => ⟨[], by rw [zip_self_eq hp, List.append_nil]⟩⟩

/-- Two documents the rows see as written, joined in their order, are a document the rows see as the two written
documents joined. -/
theorem seen_append {w1 d1 w2 d2 : List Fact} (h1 : SeenDocument w1 d1) (h2 : SeenDocument w2 d2) :
    SeenDocument (w1 ++ w2) (d1 ++ d2) := by
  refine ⟨by rw [List.length_append, List.length_append, h1.1, h2.1], fun p hp => ?_⟩
  rw [List.zip_append h1.1] at hp
  rcases List.mem_append.1 hp with hp | hp
  · exact h1.2 p hp
  · exact h2.2 p hp

/-- The first group's facts as the rows see them are the first group's facts as written, with the fills. -/
theorem seen_first : SeenDocument firstWritten firstSeen :=
  seen_of_check (by decide +kernel) (by decide +kernel)

end Assure.PgDeclaredSu24.Witness
