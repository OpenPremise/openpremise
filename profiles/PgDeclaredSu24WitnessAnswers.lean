import profiles.PgDeclaredSu24WitnessAlone
import profiles.PgDeclaredSu24WitnessRun

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds the answers of the run over the
first document: SU-2, SU-3 and SU-4 each `holds` (`answersA`). Each is decided by the kernel over the
requirement's written-out form (profiles/PgDeclaredSu24WitnessRun.lean) with the case rows' answers taken one
answer a fact (profiles/PgDeclaredSu24WitnessAlone.lean), and an answer found in a form is the run's
(`answers_of_form`, which the second document's answers use too). The answers over the second document stand
in profiles/PgDeclaredSu24Witness.lean. -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-! ## The answers -/

/-- An answer found in a list of facts each of which is a fact of a run is an answer of the run. -/
theorem answers_of_form {ob w : String} {form run : List Fact} (hin : ∀ o ∈ form, o ∈ run)
    (h : Answers ob form w) : Answers ob run w := by
  obtain ⟨o, ho, hrest⟩ := h
  exact ⟨o, hin o ho, hrest⟩

/-- SU-2's written-out form over the first system's membership rows holds the answer `holds`. -/
theorem form2A : Answers "SU-2" (su2Form rowsA) "holds" := by
  unfold su2Form Answers
  rw [(case_alone rowsA).1]
  decide +kernel

/-- SU-3's written-out form over the first system's membership rows holds the answer `holds`. -/
theorem form3A : Answers "SU-3" (su3Form rowsA) "holds" := by
  unfold su3Form Answers
  rw [(case_alone rowsA).2.1]
  decide +kernel

/-- SU-4's written-out form over the first system's membership rows holds the answer `holds`. -/
theorem form4A : Answers "SU-4" (su4Form rowsA) "holds" := by
  unfold su4Form Answers
  rw [(case_alone rowsA).2.2.1, (case_alone rowsA).2.2.2]
  decide +kernel

/-- The run over the first document answers SU-2, SU-3 and SU-4 each `holds`. -/
theorem answersA : Answers "SU-2" runA "holds" ∧ Answers "SU-3" runA "holds" ∧ Answers "SU-4" runA "holds" := by
  unfold runA docA
  exact ⟨answers_of_form (su2_in_run rowsA writtenA) form2A, answers_of_form (su3_in_run rowsA writtenA) form3A,
    answers_of_form (su4_in_run rowsA writtenA) form4A⟩

end Assure.PgDeclaredSu24.Witness
