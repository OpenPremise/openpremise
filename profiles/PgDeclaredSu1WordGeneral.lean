import profiles.PgDeclaredSu1Word
import profiles.FactsWord

/-! The first profile's word of a facts file IS the general word at the first profile's own constants: declared
PostgreSQL, the requirement SU-1. For every byte string, `su1FactsWord` (profiles/PgDeclaredSu1Word.lean) gives what
`factsWord` (profiles/FactsWord.lean) gives at the printed rule set, its member lookups, the kinds of the group's
two kinds files, the gap kinds and the cap that file fixes, the answer kind `pda.obligation` and the requirement's
id `SU-1` (`su1FactsWord_eq_factsWord`).

NOTHING OF profiles/PgDeclaredSu1Word.lean CHANGES. Its definitions stand as they are, and its two theorems
(`su1_stored_where_word_holds`, `su1_not_stored_where_word_fails`) stay as they are. This file adds one theorem and
the steps toward it.

THE ROUTE. The two functions read the written document from the bytes by one function at the same arguments
(profiles/FactsFile.lean, `writtenOfFacts?`), and over that document the two words are one text
(`su1WordOfDoc_eq_wordOfDoc`). The first profile's reading of an answer over its run of the model unfolds to the
general reading over the general run at these constants (`su1Answers_iff_answersFor`). Each word is an `if` over
those propositions, and the two files decide the same propositions by two decisions; so the equation of the two
words is shown by cases on the two propositions, and by no computation of either decision.

WHAT FOLLOWS. A byte string's word by the first profile's function is the text its word by the general function at
these constants is. So what profiles/FactsWord.lean proves of the general word at these constants is proved of the
first profile's word, and what profiles/PgDeclaredSu1Word.lean proves of the first profile's word is proved of the
general word at these constants.

NOT ESTABLISHED HERE: everything profiles/PgDeclaredSu1Word.lean and profiles/FactsWord.lean name as not
established. -/

namespace Assure.PgDeclaredSu1

open Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-- The first profile's reading of an answer over its run of the model is the general reading, at the answer kind
`pda.obligation` and the requirement's id `SU-1`, over the general run at the first profile's rule set, member
lookups, gap kinds and cap: the two propositions unfold to one. -/
theorem su1Answers_iff_answersFor (written : List Fact) (w : String) :
    Answers (su1ModelRun written) w ↔
      AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) w := by
  first
    | exact Iff.rfl
    | exact ⟨fun ⟨o, ho, hk, hs, hr, hw⟩ => ⟨o, ho, hk, hs, hr, hw⟩,
        fun ⟨o, ho, hk, hs, hr, hw⟩ => ⟨o, ho, hk, hs, hr, hw⟩⟩

/-- The first profile's run of the model answers one word and does not answer another exactly where the general
run at the first profile's constants answers the one and does not answer the other. -/
theorem su1Answers_pair_iff (written : List Fact) (w v : String) :
    (Answers (su1ModelRun written) w ∧ ¬ Answers (su1ModelRun written) v) ↔
      (AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) w ∧
        ¬ AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) v) :=
  ⟨fun h => ⟨(su1Answers_iff_answersFor written w).mp h.1,
      fun g => h.2 ((su1Answers_iff_answersFor written v).mpr g)⟩,
    fun h => ⟨(su1Answers_iff_answersFor written w).mpr h.1,
      fun g => h.2 ((su1Answers_iff_answersFor written v).mp g)⟩⟩

/-- Where the first profile's run of the model neither answers `holds` without `fails` nor answers `fails` without
`holds`, the first profile's word over the document is `neither`. -/
theorem su1WordOfDoc_neither {written : List Fact}
    (h1 : ¬ (Answers (su1ModelRun written) "holds" ∧ ¬ Answers (su1ModelRun written) "fails"))
    (h2 : ¬ (Answers (su1ModelRun written) "fails" ∧ ¬ Answers (su1ModelRun written) "holds")) :
    su1WordOfDoc written = "neither" := by
  unfold su1WordOfDoc
  split
  · rename_i hc
    exact absurd hc h1
  · first
    | rfl
    | (split
       · rename_i hc
         exact absurd hc h2
       · rfl)

/-- Where the general run at the first profile's constants neither answers `holds` without `fails` nor answers
`fails` without `holds`, the general word over the document at those constants is `neither`. -/
theorem su1GeneralWord_neither {written : List Fact}
    (h1 : ¬ (AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) "holds" ∧
      ¬ AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) "fails"))
    (h2 : ¬ (AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) "fails" ∧
      ¬ AnswersFor "pda.obligation" "SU-1" (modelRunAt rules members gapKinds lookupCap written) "holds")) :
    wordOfDoc rules members gapKinds lookupCap "pda.obligation" "SU-1" written = "neither" := by
  unfold wordOfDoc
  split
  · rename_i hc
    exact absurd hc h1
  · first
    | rfl
    | (split
       · rename_i hc
         exact absurd hc h2
       · rfl)

/-- Over every written document, the first profile's word is the general word at the first profile's constants.
By cases on the two propositions the words are read from: where the run answers `holds` without `fails` both words
are `holds`; where it answers `fails` without `holds` both are `fails`; in every other case both are `neither`. -/
theorem su1WordOfDoc_eq_wordOfDoc (written : List Fact) :
    su1WordOfDoc written = wordOfDoc rules members gapKinds lookupCap "pda.obligation" "SU-1" written := by
  by_cases h1 : Answers (su1ModelRun written) "holds" ∧ ¬ Answers (su1ModelRun written) "fails"
  · have g : wordOfDoc rules members gapKinds lookupCap "pda.obligation" "SU-1" written = "holds" :=
      word_holds_of_answersFor ((su1Answers_pair_iff written "holds" "fails").mp h1)
    exact (word_holds_of_answers h1).trans g.symm
  · by_cases h2 : Answers (su1ModelRun written) "fails" ∧ ¬ Answers (su1ModelRun written) "holds"
    · have g : wordOfDoc rules members gapKinds lookupCap "pda.obligation" "SU-1" written = "fails" :=
        word_fails_of_answersFor ((su1Answers_pair_iff written "fails" "holds").mp h2)
      exact (word_fails_of_answers h2).trans g.symm
    · have g : wordOfDoc rules members gapKinds lookupCap "pda.obligation" "SU-1" written = "neither" :=
        su1GeneralWord_neither (fun c => h1 ((su1Answers_pair_iff written "holds" "fails").mpr c))
          (fun c => h2 ((su1Answers_pair_iff written "fails" "holds").mpr c))
      exact (su1WordOfDoc_neither h1 h2).trans g.symm

/-- THE FIRST PROFILE'S FUNCTION IS THE GENERAL ONE AT ITS OWN CONSTANTS: for every byte string, the word
`su1FactsWord` gives is the word `factsWord` gives at the printed rule set, its member lookups, the kinds of the
group's two kinds files, the first profile's gap kinds and cap, the answer kind `pda.obligation` and the
requirement's id `SU-1`; and where one gives no word the other gives none. -/
theorem su1FactsWord_eq_factsWord (factsBytes : ByteArray) :
    su1FactsWord factsBytes =
      factsWord rules members (makerKinds ++ answerKinds) gapKinds lookupCap "pda.obligation" "SU-1"
        factsBytes := by
  unfold su1FactsWord factsWord
  cases writtenOfFacts? rules members (makerKinds ++ answerKinds) factsBytes with
  | none => rfl
  | some written => exact congrArg some (su1WordOfDoc_eq_wordOfDoc written)

end Assure.PgDeclaredSu1
