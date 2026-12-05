import profiles.PgDeclaredSu1Checked
import profiles.FactsFileNames

/-! The word the first profile's model answers over a run's facts file: declared PostgreSQL, the requirement SU-1.
From the bytes of a facts file alone: the written document they write (profiles/FactsFile.lean, `writtenOfFacts?`),
the model's own run of the printed rule set over it (profiles/RuleSetCheck.lean, `modelRun`), and the word that run
answers the requirement with, as the statement's own definition reads it (profiles/PgDeclaredSu1.lean, `Answers`).

WHAT THE TWO THEOREMS SAY OF THE WORLD. Where the word of a byte string is `holds`: of EVERY readable written
document (profiles/FactsFile.lean, `WrittenReadable`) whose facts file the string is, under the three hypotheses the
first profile's theorem takes of a customer's system (the roles view's premise, the collector's step, and that
written document's facts true of the snapshot and the declaration), the role catalog's own rows store the superuser
attribute as true for exactly the declared administrators and for no declared application. Where the word is
`fails`: under the same three, that sentence is false of the catalog's own rows. A byte string that has a word is
the facts file of such a document (`su1FactsWord_written`), and of one alone (profiles/FactsFileNames.lean).

NO RUN OF THE EVALUATOR IS READ, and nothing is said of one. The run the theorems lean on is the model's own run of
the written document, of which profiles/RuleSetCheck.lean's check is true by construction once the two conditions
hold of the document. A response's word is the evaluator's; that it is this word is for whoever serves it to hold,
and where the two differ this file gives the response nothing.

THE WORD is one of three texts. `holds`: the model's run answers `holds` and does not answer `fails`. `fails`: it
answers `fails` and does not answer `holds`. `neither`: any other case (no answer, as where a row is over its cap
or a gap covers it; or both words). No word is given for a byte string that is not the facts file of a document
that is valid for its kinds and meets the document's condition.

THE TWO VALUES HANDED TO THE MODEL'S RUN, the gap kinds and the cap, are fixed here as this file reads them from the
kernel (`gapKinds`, `lookupCap`), and the list of withheld kinds is computed from the document (`withheldOf`). The
theorems lean on none of the three: profiles/PgDeclaredSu1Checked.lean's holds for every value of each.

NOT ESTABLISHED HERE: everything profiles/FactsFile.lean and profiles/PgDeclaredSu1Checked.lean name as not
established; that the rule set of this term is the rule file a run was read by; and anything of the evaluator's
run, its order among it. -/

namespace Assure.PgDeclaredSu1

open Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-- The cap of a member lookup, as the kernel fixes it (kernel/src/eval/lookup.rs, `MAX_LOOKUP_IDS`). -/
def lookupCap : Nat := 64

/-- The gap kind of the vocabulary this profile is read with (kernel/vocab/SYN-KINDS.json, `syn.gap`): the operand
that names the withheld kind, the extent, the reference to the withheld fact, and the ground. -/
def gapKinds : List GapKind :=
  [⟨"syn.gap", "withholds_kind", "extent", ["withholds_fact"], some "met_by"⟩]

/-- THE MODEL'S OWN RUN of a written document: the printed rule set, its member lookups, the two values above and
the withheld kinds the document's gap facts name. -/
def su1ModelRun (written : List Fact) : List Fact :=
  modelRun rules gapKinds members lookupCap (withheldOf gapKinds written) written

/-- Whether a run answers the obligation with a word is decided from the run. -/
instance instDecidableAnswers (run : List Fact) (w : String) : Decidable (Answers run w) :=
  inferInstanceAs (Decidable (∃ o ∈ run, o.kind = "pda.obligation" ∧ o.status = .known ∧
    o.getV "obligation" = some "SU-1" ∧ o.getV "word" = some w))

/-- THE WORD THE MODEL ANSWERS over a written document: `holds`, `fails` or `neither`. -/
def su1WordOfDoc (written : List Fact) : String :=
  if Answers (su1ModelRun written) "holds" ∧ ¬ Answers (su1ModelRun written) "fails" then "holds"
  else if Answers (su1ModelRun written) "fails" ∧ ¬ Answers (su1ModelRun written) "holds" then "fails"
  else "neither"

/-- THE WORD OF A FACTS FILE: the word the model answers over the written document the bytes write; none where the
bytes are not the facts file of a document valid for its kinds that meets the document's condition. -/
def su1FactsWord (factsBytes : ByteArray) : Option String :=
  match writtenOfFacts? rules members (makerKinds ++ answerKinds) factsBytes with
  | some written => some (su1WordOfDoc written)
  | none => none

/-- The word `holds` over a document is the model's run answering `holds`. -/
theorem answers_holds_of_word {written : List Fact} (h : su1WordOfDoc written = "holds") :
    Answers (su1ModelRun written) "holds" := by
  unfold su1WordOfDoc at h
  split at h
  · rename_i hc
    exact hc.1
  · split at h
    · exact absurd h (by simp)
    · exact absurd h (by simp)

/-- The word `fails` over a document is the model's run answering `fails`. -/
theorem answers_fails_of_word {written : List Fact} (h : su1WordOfDoc written = "fails") :
    Answers (su1ModelRun written) "fails" := by
  unfold su1WordOfDoc at h
  split at h
  · exact absurd h (by simp)
  · split at h
    · rename_i hc
      exact hc.1
    · exact absurd h (by simp)

/-- Where the model's run answers `holds` and does not answer `fails`, the word over the document is `holds`. -/
theorem word_holds_of_answers {written : List Fact}
    (h : Answers (su1ModelRun written) "holds" ∧ ¬ Answers (su1ModelRun written) "fails") :
    su1WordOfDoc written = "holds" := by
  unfold su1WordOfDoc
  split
  · rfl
  · rename_i hn
    exact absurd h hn

/-- Where the model's run answers `fails` and does not answer `holds`, the word over the document is `fails`. -/
theorem word_fails_of_answers {written : List Fact}
    (h : Answers (su1ModelRun written) "fails" ∧ ¬ Answers (su1ModelRun written) "holds") :
    su1WordOfDoc written = "fails" := by
  unfold su1WordOfDoc
  split
  · rename_i hc
    exact absurd hc.1 h.2
  · first
    | rfl
    | (split
       · rfl
       · rename_i hn
         exact absurd h hn)

/-- A facts file's word is the word of the written document its bytes write. -/
theorem su1FactsWord_some {factsBytes : ByteArray} {w : String} (h : su1FactsWord factsBytes = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members (makerKinds ++ answerKinds) factsBytes = some written ∧
        su1WordOfDoc written = w := by
  unfold su1FactsWord at h
  split at h
  · rename_i written hw
    exact ⟨written, hw, Option.some.inj h⟩
  · exact absurd h (by simp)

/-- THE FIRST PROFILE'S THEOREM WHERE THE WORD IS `holds`: for every server, snapshot and declaration, every byte
string whose word is `holds`, and EVERY readable written document (profiles/FactsFile.lean, `WrittenReadable`) whose
facts file the string is: under the roles view's premise, the collector's step and that document's facts true of the
snapshot and the declaration, the role catalog's own rows store the superuser attribute as true for exactly the
declared administrators and for no declared application. There is one such document (profiles/FactsFileNames.lean,
`factsFile_names_one`), the one the word was computed over. -/
theorem su1_stored_where_word_holds (srv : Server) (snap : Snapshot) (decl : Declaration) (factsBytes : ByteArray)
    (hword : su1FactsWord factsBytes = some "holds") (written : List Fact) (hreadable : WrittenReadable written)
    (hfile : factsBytes = factsFileBytes written) (hview : RoleView srv) (hcol : Collected srv snap)
    (htrue : FactsTrue snap decl written) : Su1Stored srv decl := by
  obtain ⟨own, hown, hdoc⟩ := su1FactsWord_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  exact (su1_reading_true_at_check srv snap decl written (su1ModelRun written) gapKinds lookupCap
    (withheldOf gapKinds written) (hcheck gapKinds lookupCap (withheldOf gapKinds written)) hview hcol htrue).1
    (answers_holds_of_word hdoc)

/-- THE FIRST PROFILE'S THEOREM WHERE THE WORD IS `fails`: for every server, snapshot and declaration, every byte
string whose word is `fails`, and every readable written document whose facts file the string is: under the same
three hypotheses, that sentence is false of the role catalog's own rows. -/
theorem su1_not_stored_where_word_fails (srv : Server) (snap : Snapshot) (decl : Declaration)
    (factsBytes : ByteArray) (hword : su1FactsWord factsBytes = some "fails") (written : List Fact)
    (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) (hview : RoleView srv)
    (hcol : Collected srv snap) (htrue : FactsTrue snap decl written) : ¬ Su1Stored srv decl := by
  obtain ⟨own, hown, hdoc⟩ := su1FactsWord_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  exact (su1_reading_true_at_check srv snap decl written (su1ModelRun written) gapKinds lookupCap
    (withheldOf gapKinds written) (hcheck gapKinds lookupCap (withheldOf gapKinds written)) hview hcol htrue).2
    (answers_fails_of_word hdoc)

/-- A BYTE STRING THAT HAS A WORD IS THE FACTS FILE OF A READABLE DOCUMENT: so the two theorems above speak of some
document, and by profiles/FactsFileNames.lean of exactly one. -/
theorem su1FactsWord_written {factsBytes : ByteArray} {w : String} (h : su1FactsWord factsBytes = some w) :
    ∃ written : List Fact, WrittenReadable written ∧ factsBytes = factsFileBytes written :=
  let ⟨own, hown, _⟩ := su1FactsWord_some h
  let ⟨hbytes, hread, _⟩ := writtenOfFacts?_sound hown
  ⟨own, hread, hbytes⟩

end Assure.PgDeclaredSu1
