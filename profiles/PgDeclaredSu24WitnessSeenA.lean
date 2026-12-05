import profiles.PgDeclaredSu24WitnessFacts
import profiles.PgDeclaredSu24WitnessSeen

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds, of the first document, that the
rows see it as written with the fills (`seenA`), and that the run over it is the joined composition's, in the
shape `RunIs` says (`runIsA`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-- The first document the rows see is the first document as written, with the fills. -/
theorem seenA : SeenDocument writtenA docA :=
  seen_append seen_first (seen_self (caseFacts rowsA))

/-- The run over the first document is the joined composition's, in the shape `RunIs` says. -/
theorem runIsA : RunIs joinedRun docA runA :=
  ⟨[], writtenA, seenA, rfl⟩

end Assure.PgDeclaredSu24.Witness
