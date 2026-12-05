import profiles.PgDeclaredSu24WitnessFacts
import profiles.PgDeclaredSu24WitnessSeen

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds, of the second document, that the
rows see it as written with the fills (`seenB`), and that the run over it is the joined composition's, in the
shape `RunIs` says (`runIsB`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-- The second document the rows see is the second document as written, with the fills. -/
theorem seenB : SeenDocument writtenB docB :=
  seen_append seen_first (seen_self (caseFacts rowsB))

/-- The run over the second document is the joined composition's, in the shape `RunIs` says. -/
theorem runIsB : RunIs joinedRun docB runB :=
  ⟨[], writtenB, seenB, rfl⟩

end Assure.PgDeclaredSu24.Witness
