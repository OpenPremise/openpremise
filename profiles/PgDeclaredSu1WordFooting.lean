import profiles.PgDeclaredSu1Witness
import profiles.PgDeclaredSu1Word

/-! Six small documents over which the word the first profile's model answers is PROVED: three in which the one
superuser is the declared administrator, where the word is `holds`, and the same three with one more role, a
superuser that no list declares, where the word is `fails`.

They are cases for profiles/ModelWordMain.lean called with the id `SU-1`, or profiles/PgDeclaredSu1WordMain.lean.
Every decided word the first program returns for that id agrees with `su1FactsWord` by
profiles/ModelWordTable.lean's `modelWord_su1`. WHAT IS PROVED HERE is the word the model answers over each of the
six DOCUMENTS (profiles/PgDeclaredSu1Word.lean, `su1WordOfDoc`). `su1FactsWord` reads a facts FILE, and no theorem
here says what that function gives for the six documents'
facts files (profiles/FactsFile.lean, `factsFileBytes`): a run of the built program over those six files that
writes these six words is evidence beside these theorems, and is no theorem. The documents are the witness's own
(profiles/PgDeclaredSu1Witness.lean) with further roles: `footingDoc 0 false` has its first document's facts and
`footingDoc 0 true` its second's.

HOW EACH IS PROVED. One truth value of the document is decided by evaluation inside Lean and checked by its kernel:
"the model's run answers the one word and does not answer the other" (`answers_of_bool`). The word then follows by
profiles/PgDeclaredSu1Word.lean's `word_holds_of_answers` and `word_fails_of_answers`.

NOT ESTABLISHED HERE: that the bytes a program reads are the facts file of one of these documents; that a facts
file of one of them gets a word (the function gives a word only where its own re-print of what it read equals the
bytes, and no theorem says that every facts file of a good document gets one: profiles/FactsFile.lean); and anything
of a larger document than these six. -/

namespace Assure.PgDeclaredSu1.WordFooting

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules Assure.PgDeclaredSuperuserCut
open Assure.PgDeclaredSu1 Assure.PgDeclaredSu1.Witness

/-- The name of the `i`-th further role. -/
def footingName (i : Nat) : String := "r" ++ toString i

/-- A document in the witness's own form with `n` further roles, none a superuser and none declared; with
`undeclared`, the witness's third role as well, a superuser that no list declares. The further roles' ids are
made-up texts, not the sums a maker writes: of the six, only the two with no further role are documents a maker
could write. -/
def footingDoc (n : Nat) (undeclared : Bool) : List Fact :=
  [adminFact, appFact, releaseFact, roleFact shaPostgres "postgres" true true, roleFact shaApp "app" false false]
    ++ (if undeclared then [roleFact shaRogue "rogue" true false] else [])
    ++ (List.range n).map (fun i => roleFact ("id" ++ toString i) (footingName i) false false) ++ rosterFacts
    ++ [roleNameFact shaPostgres "postgres" 8, roleNameFact shaApp "app" 3]
    ++ (if undeclared then [roleNameFact shaRogue "rogue" 5] else [])
    ++ (List.range n).map
        (fun i => roleNameFact ("id" ++ toString i) (footingName i) (Int.ofNat (footingName i).length))
    ++ declNameFacts ++ [roleListFact]

/-- Where the truth value "the model's run answers `yes` and does not answer `no`" is true, the run answers `yes`
and does not answer `no`. -/
theorem answers_of_bool {written : List Fact} {yes no : String}
    (h : (decide (Answers (su1ModelRun written) yes) && !decide (Answers (su1ModelRun written) no)) = true) :
    Answers (su1ModelRun written) yes ∧ ¬ Answers (su1ModelRun written) no := by
  simpa using h

/-- Two roles, the declared administrator the one superuser: the word is `holds`. -/
theorem word_holds_2 : su1WordOfDoc (footingDoc 0 false) = "holds" :=
  word_holds_of_answers (answers_of_bool (by decide_cbv))

/-- The same with a superuser that no list declares: the word is `fails`. -/
theorem word_fails_2 : su1WordOfDoc (footingDoc 0 true) = "fails" :=
  word_fails_of_answers (answers_of_bool (by decide_cbv))

/-- Four roles, the declared administrator the one superuser: the word is `holds`. -/
theorem word_holds_4 : su1WordOfDoc (footingDoc 2 false) = "holds" :=
  word_holds_of_answers (answers_of_bool (by decide_cbv))

/-- The same with a superuser that no list declares: the word is `fails`. -/
theorem word_fails_4 : su1WordOfDoc (footingDoc 2 true) = "fails" :=
  word_fails_of_answers (answers_of_bool (by decide_cbv))

/-- Six roles, the declared administrator the one superuser: the word is `holds`. -/
theorem word_holds_6 : su1WordOfDoc (footingDoc 4 false) = "holds" :=
  word_holds_of_answers (answers_of_bool (by decide_cbv))

/-- The same with a superuser that no list declares: the word is `fails`. -/
theorem word_fails_6 : su1WordOfDoc (footingDoc 4 true) = "fails" :=
  word_fails_of_answers (answers_of_bool (by decide_cbv))

end Assure.PgDeclaredSu1.WordFooting
