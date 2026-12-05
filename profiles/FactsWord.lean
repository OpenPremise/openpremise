import profiles.FactsFileNames

/-! The word a model's run answers over a run's facts file, made general in the rule set.
profiles/PgDeclaredSu1Word.lean computes that word for the first profile's rule set and one requirement. Here the
rule set, its member lookups, its kinds' declarations, the gap kinds, the cap, the answer kind and the
requirement's id are arguments of every definition and every theorem that speaks of a rule set's run or its word
over a document or a facts file; `answeredWords` and `wordOfRun` take an answer kind, an id, a run and decided words
alone, and `filter_eq_singleton` is of any list of texts. The field names `obligation` and `word`, the
status `known`, the text `neither` and the pair's words `holds` and `fails` are the answer's own vocabulary and stand
in this file; every other thing, the general word's decided words included, is an argument. The file changes
nothing in any other file.

WHAT IS COMPUTED, from the bytes of a facts file alone: the written document they write (profiles/FactsFile.lean,
`writtenOfFacts?`); the model's own run of the handed rule set over it (profiles/RuleSetCheck.lean, `modelRun`),
taken at the handed gap kinds and cap and at the withheld kinds the document's gap facts name (`modelRunAt`); and
the word that run answers the handed requirement with, among the decided words handed in (`AnswersFor`,
`answeredWords`, `wordOfDocAmong`, `factsWordAmong`), and at the pair `holds` and `fails` (`wordOfDoc`,
`factsWord`).

THE WORD is read against a list of DECIDED WORDS handed in (`decided`: a profile's holds words and disproven words,
profiles/ModelWordProfiles.lean), a required argument of `wordOfDocAmong` and `factsWordAmong`. It is the one decided
word the model's run answers, where exactly one member of the list, counted as the list holds it, is answered;
`neither` in every other case (so `neither` where a word the list holds twice is answered; and where no member is
answered, or more than one). The rule stands in one function of a run, `wordOfRun`. With `decided` the list
`["holds", "fails"]`, the word is the word of three texts that `wordOfDoc` and `factsWord` give (`wordOfDocAmong_pair`,
`factsWordAmong_pair`): `holds` where the run answers `holds` and not `fails`, `fails` where it answers `fails` and
not `holds`, `neither` otherwise. `wordOfDoc`, `factsWord` and the theorems stated on them speak of the pair `holds`
and `fails` alone, and are tied to the general word by the two lemmas `wordOfDocAmong_pair` and
`factsWordAmong_pair`; the list-general statement is `factsWord_word_sound`, stated on `factsWordAmong`. No word is
given where `writtenOfFacts?` gives no document: for a byte string that does not parse, or that is not, byte for
byte, the facts file of a readable document (profiles/FactsFile.lean, `WrittenReadable`) that is valid for the
handed kinds and meets the document's condition, or whose reading back errs (that file trusts the reading for
nothing).

WHAT THE THEOREM SAYS (`factsWord_word_sound`). For every rule set, member lookups, kinds' declarations, gap kinds,
cap, answer kind, requirement's id and list of decided words, every byte string whose word by `factsWordAmong` is a
text `w` other than `neither`, and EVERY readable written document whose facts file the string is: the check of
profiles/RuleSetCheck.lean (`checkRunFilled`) is true of that document and the model's own run of it at every list
of gap kinds, every cap and every list of withheld kinds; `w` is a member of the decided words; the model's run of
that document at the handed gap kinds and cap answers the requirement with `w`; and that run answers it with no
other decided word. Its converse over a document (`word_of_answersFor_one`) holds where the decided words hold no
repeat: where the run answers exactly one decided word, the word is that one. `factsWord_holds_sound` and
`factsWord_fails_sound` say, of `factsWord`, what it says at `["holds", "fails"]` for the words `holds` and `fails`.
A byte string that has a word is the facts file of such a document (`factsWordAmong_written`, and
`factsWord_written` at the pair), and of one alone (profiles/FactsFileNames.lean, `factsFile_names_one`).

IF `factsWord_word_sound` WERE FALSE, there would be a rule set, member lookups, kinds' declarations, gap kinds, a
cap, an answer kind, a requirement's id and a list of decided words, a byte string whose word by `factsWordAmong` at
them is a text `w` other than `neither`, and a readable written document whose facts file the string is, such that
`w` is no decided word, or the model's run of the rule set over that document at the handed gap kinds and cap does
not answer the requirement with `w`, or answers it with another decided word as well, or the check of
profiles/RuleSetCheck.lean is false of that document and the model's run of it at some list of gap kinds, some cap
and some list of withheld kinds.

THE VALUES HANDED TO THE MODEL'S RUN. The gap kinds and the cap are arguments, and the list of withheld kinds is
computed from the document (profiles/FactsFile.lean, `withheldOf`). The word is read from the run at those three.
The check's truth is given at every value of each.

NOT ESTABLISHED HERE: THAT THE WORD MEANS ANY REQUIREMENT's SENTENCE. That is a theorem of each requirement, about
its own rule set and its makers' facts, and this file holds none: a word here says what the model's run
answers, and nothing of a customer's system. Also not established here: that the evaluator's run is the model's (no
run of the evaluator is read, and nothing is said of one); that a program built from these definitions computes
them (a program's output is evidence and no theorem); and everything profiles/FactsFile.lean names as not
established. -/

namespace Assure.RuleSet

open Assure.Ops

/-- A RUN ANSWERS A REQUIREMENT WITH A WORD, for an answer kind and a requirement's id handed in: one fact of the
run is of that kind, is known, reads the id under `obligation` and the word under `word`. The first profile's
`Answers run w` (profiles/PgDeclaredSu1.lean) is this at the kind `pda.obligation` and the id `SU-1`: the two
unfold to one proposition. -/
def AnswersFor (kind req : String) (run : List Fact) (w : String) : Prop :=
  ∃ o ∈ run, o.kind = kind ∧ o.status = .known ∧ o.getV "obligation" = some req ∧ o.getV "word" = some w

/-- Whether a run answers a requirement with a word is decided from the run. -/
instance instDecidableAnswersFor (kind req : String) (run : List Fact) (w : String) :
    Decidable (AnswersFor kind req run w) :=
  inferInstanceAs (Decidable (∃ o ∈ run, o.kind = kind ∧ o.status = .known ∧
    o.getV "obligation" = some req ∧ o.getV "word" = some w))

/-- THE MODEL'S OWN RUN of a written document, for a rule set, its member lookups, gap kinds and a cap handed in:
the model's run (profiles/RuleSetCheck.lean, `modelRun`) at those four and at the withheld kinds the document's gap
facts name (profiles/FactsFile.lean, `withheldOf`). -/
def modelRunAt (rules : List EachRule) (members : List Member) (gaps : List GapKind) (cap : Nat)
    (written : List Fact) : List Fact :=
  modelRun rules gaps members cap (withheldOf gaps written) written

/-- THE WORD THE MODEL ANSWERS over a written document, for an answer kind and a requirement's id handed in:
`holds` where the model's run answers `holds` and does not answer `fails`; `fails` where it answers `fails` and
does not answer `holds`; `neither` in every other case. -/
def wordOfDoc (rules : List EachRule) (members : List Member) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) : String :=
  if AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" then "holds"
  else if AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" then "fails"
  else "neither"

/-- THE WORD OF A FACTS FILE: the word the model answers over the written document the bytes write
(profiles/FactsFile.lean, `writtenOfFacts?`, at the handed rule set, member lookups and kinds' declarations); none
where the bytes give no written document. -/
def factsWord (rules : List EachRule) (members : List Member) (decls : List KindDecl) (gaps : List GapKind)
    (cap : Nat) (kind req : String) (factsBytes : ByteArray) : Option String :=
  match writtenOfFacts? rules members decls factsBytes with
  | some written => some (wordOfDoc rules members gaps cap kind req written)
  | none => none

/-- Where the word over a document is `holds`, the model's run of the document answers the requirement with
`holds` and does not answer it with `fails`. -/
theorem answersFor_holds_of_word {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact}
    (h : wordOfDoc rules members gaps cap kind req written = "holds") :
    AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" := by
  unfold wordOfDoc at h
  split at h
  · rename_i hc
    exact hc
  · split at h
    · exact absurd h (by simp)
    · exact absurd h (by simp)

/-- Where the word over a document is `fails`, the model's run of the document answers the requirement with
`fails` and does not answer it with `holds`. -/
theorem answersFor_fails_of_word {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact}
    (h : wordOfDoc rules members gaps cap kind req written = "fails") :
    AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" := by
  unfold wordOfDoc at h
  split at h
  · exact absurd h (by simp)
  · split at h
    · rename_i hc
      exact hc
    · exact absurd h (by simp)

/-- Where the model's run of a document answers the requirement with `holds` and does not answer it with `fails`,
the word over the document is `holds`. -/
theorem word_holds_of_answersFor {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact}
    (h : AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "fails") :
    wordOfDoc rules members gaps cap kind req written = "holds" := by
  unfold wordOfDoc
  split
  · rfl
  · rename_i hn
    exact absurd h hn

/-- Where the model's run of a document answers the requirement with `fails` and does not answer it with `holds`,
the word over the document is `fails`. -/
theorem word_fails_of_answersFor {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact}
    (h : AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" ∧
      ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "holds") :
    wordOfDoc rules members gaps cap kind req written = "fails" := by
  unfold wordOfDoc
  split
  · rename_i hc
    exact absurd hc.1 h.2
  · first
    | rfl
    | (split
       · rfl
       · rename_i hn
         exact absurd h hn)

/-- A facts file's word is the word of the written document its bytes write: where a byte string has a word, the
bytes give a written document, and the word is the word the model answers over that document. -/
theorem factsWord_some {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {gaps : List GapKind} {cap : Nat} {kind req : String} {factsBytes : ByteArray} {w : String}
    (h : factsWord rules members decls gaps cap kind req factsBytes = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members decls factsBytes = some written ∧
        w = wordOfDoc rules members gaps cap kind req written := by
  unfold factsWord at h
  split at h
  · rename_i written hw
    exact ⟨written, hw, (Option.some.inj h).symm⟩
  · exact absurd h (by simp)

/-- A BYTE STRING THAT HAS A WORD IS THE FACTS FILE OF A READABLE DOCUMENT (profiles/FactsFile.lean,
`WrittenReadable`, `factsFileBytes`): so the two theorems below speak of some document, and by
profiles/FactsFileNames.lean of exactly one. -/
theorem factsWord_written {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {gaps : List GapKind} {cap : Nat} {kind req : String} {factsBytes : ByteArray} {w : String}
    (h : factsWord rules members decls gaps cap kind req factsBytes = some w) :
    ∃ written : List Fact, WrittenReadable written ∧ factsBytes = factsFileBytes written :=
  let ⟨own, hown, _⟩ := factsWord_some h
  let ⟨hbytes, hread, _⟩ := writtenOfFacts?_sound hown
  ⟨own, hread, hbytes⟩

/-- THE THEOREM WHERE THE WORD IS `holds`: for every rule set, member lookups, kinds' declarations, gap kinds, cap,
answer kind and requirement's id, every byte string whose word is `holds`, and EVERY readable written document
(profiles/FactsFile.lean, `WrittenReadable`) whose facts file the string is: the check of
profiles/RuleSetCheck.lean is true of that document and the model's own run of it at every list of gap kinds, every
cap and every list of withheld kinds; the model's run of that document at the handed gap kinds and cap answers the
requirement with `holds`; and that run does not answer it with `fails`. There is one such document
(profiles/FactsFileNames.lean, `factsFile_names_one`), the one the word was computed over. -/
theorem factsWord_holds_sound (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (hword : factsWord rules members decls gaps cap kind req factsBytes = some "holds")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilled rules members decls gaps' cap' withheld' written
          (modelRun rules gaps' members cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" ∧
        ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" := by
  obtain ⟨own, hown, hdoc⟩ := factsWord_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  exact ⟨hcheck, answersFor_holds_of_word hdoc.symm⟩

/-- THE THEOREM WHERE THE WORD IS `fails`: for every rule set, member lookups, kinds' declarations, gap kinds, cap,
answer kind and requirement's id, every byte string whose word is `fails`, and EVERY readable written document
whose facts file the string is: the check of profiles/RuleSetCheck.lean is true of that document and the model's
own run of it at every list of gap kinds, every cap and every list of withheld kinds; the model's run of that
document at the handed gap kinds and cap answers the requirement with `fails`; and that run does not answer it
with `holds`. -/
theorem factsWord_fails_sound (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (hword : factsWord rules members decls gaps cap kind req factsBytes = some "fails")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilled rules members decls gaps' cap' withheld' written
          (modelRun rules gaps' members cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" ∧
        ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" := by
  obtain ⟨own, hown, hdoc⟩ := factsWord_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  exact ⟨hcheck, answersFor_fails_of_word hdoc.symm⟩


/-! ## The word among a profile's decided words -/

/-- The decided words a run answers a requirement with: the members of `decided` it answers, in their order. -/
def answeredWords (kind req : String) (run : List Fact) (decided : List String) : List String :=
  decided.filter (fun (v : String) => decide (AnswersFor kind req run v))

/-- THE WORD A RUN ANSWERS AMONG DECIDED WORDS, for an answer kind, a requirement's id and decided words handed in:
the one decided word the run answers, where exactly one member of the list, counted as the list holds it, is
answered; `neither` in every other case (so `neither` where a word the list holds twice is answered). The rule
stands here alone: the word over a document (`wordOfDocAmong`) and the word over a run with copies
(profiles/FactsWordCopies.lean) are this function over their runs. -/
def wordOfRun (kind req : String) (run : List Fact) (decided : List String) : String :=
  match answeredWords kind req run decided with
  | [w] => w
  | _ => "neither"

/-- THE WORD THE MODEL ANSWERS AMONG DECIDED WORDS over a written document, for an answer kind, a requirement's id
and decided words handed in: the one decided word the model's run answers, where exactly one member of the list,
counted as the list holds it, is answered; `neither` in every other case (so `neither` where a word the list holds
twice is answered). -/
def wordOfDocAmong (rules : List EachRule) (members : List Member) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String) : String :=
  wordOfRun kind req (modelRunAt rules members gaps cap written) decided

/-- THE WORD OF A FACTS FILE AMONG DECIDED WORDS: the word the model answers among the decided words handed in over
the written document the bytes write (profiles/FactsFile.lean, `writtenOfFacts?`, at the handed rule set, member
lookups and kinds' declarations); none where the bytes give no written document. -/
def factsWordAmong (rules : List EachRule) (members : List Member) (decls : List KindDecl) (gaps : List GapKind)
    (cap : Nat) (kind req : String) (factsBytes : ByteArray) (decided : List String) : Option String :=
  match writtenOfFacts? rules members decls factsBytes with
  | some written => some (wordOfDocAmong rules members gaps cap kind req written decided)
  | none => none

/-- THE PAIR'S WORD IS THE GENERAL WORD AT THE PAIR: at the decided words `["holds", "fails"]` the general word over a
document is `wordOfDoc`'s word of three texts; if this were false, the theorems stated on `wordOfDoc` would speak of
another word than the general word at that list. -/
theorem wordOfDocAmong_pair (rules : List EachRule) (members : List Member) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) :
    wordOfDocAmong rules members gaps cap kind req written ["holds", "fails"] =
      wordOfDoc rules members gaps cap kind req written := by
  unfold wordOfDocAmong wordOfRun wordOfDoc answeredWords
  by_cases hh : AnswersFor kind req (modelRunAt rules members gaps cap written) "holds" <;>
    by_cases hf : AnswersFor kind req (modelRunAt rules members gaps cap written) "fails" <;>
    simp [hh, hf]

/-- THE PAIR'S WORD OF A FACTS FILE IS THE GENERAL WORD AT THE PAIR: for every byte string, the general word at the
decided words `["holds", "fails"]` is `factsWord`'s word; if this were false, `factsWord_holds_sound` and
`factsWord_fails_sound` would speak of another word than the general word at that list, and the table's word at an
entry whose decided words are that list would not be the word those theorems speak of. -/
theorem factsWordAmong_pair (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray) :
    factsWordAmong rules members decls gaps cap kind req factsBytes ["holds", "fails"] =
      factsWord rules members decls gaps cap kind req factsBytes := by
  unfold factsWordAmong factsWord
  cases writtenOfFacts? rules members decls factsBytes with
  | none => rfl
  | some written => exact congrArg some (wordOfDocAmong_pair rules members gaps cap kind req written)

/-- WHERE THE WORD IS A DECIDED WORD, IT IS THE ONE ANSWERED: where the word among decided words over a document is a
text `w` other than `neither`, the decided words the run answers are `w` alone; if this were false, a word could be
given where the run answers no decided word or two. -/
theorem answeredWords_of_word {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact} {decided : List String} {w : String}
    (h : wordOfDocAmong rules members gaps cap kind req written decided = w) (hw : w ≠ "neither") :
    answeredWords kind req (modelRunAt rules members gaps cap written) decided = [w] := by
  unfold wordOfDocAmong wordOfRun at h
  split at h
  · rename_i v hv
    subst h
    exact hv
  · exact absurd h.symm hw

/-- THE WORD OVER A DOCUMENT, SOUND: where the word among decided words is a text `w` other than `neither`, `w` is a
decided word, the model's run answers the requirement with `w`, and it answers it with no other decided word; if
this were false, the word could name a decided word the run does not answer, or one of two it answers. -/
theorem answersFor_of_word {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact} {decided : List String} {w : String}
    (h : wordOfDocAmong rules members gaps cap kind req written decided = w) (hw : w ≠ "neither") :
    w ∈ decided ∧ AnswersFor kind req (modelRunAt rules members gaps cap written) w ∧
      ∀ v ∈ decided, v ≠ w → ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) v := by
  have hf := answeredWords_of_word h hw
  have hin : w ∈ answeredWords kind req (modelRunAt rules members gaps cap written) decided := by
    rw [hf]
    exact List.mem_singleton_self w
  obtain ⟨hmem, hdec⟩ := List.mem_filter.mp hin
  refine ⟨hmem, of_decide_eq_true hdec, ?_⟩
  intro v hv hne ha
  have hvin : v ∈ answeredWords kind req (modelRunAt rules members gaps cap written) decided :=
    List.mem_filter.mpr ⟨hv, decide_eq_true ha⟩
  rw [hf] at hvin
  exact hne (List.mem_singleton.mp hvin)

/-- A list with no repeat, filtered by a test true of one member `w` and of no other member, is `w` alone; if this
were false, the converse of the word could not be had from its definition. -/
theorem filter_eq_singleton {p : String → Bool} {w : String} :
    ∀ (l : List String), l.Nodup → w ∈ l → (∀ v ∈ l, p v = true ↔ v = w) → l.filter p = [w]
  | [], _, hw, _ => absurd hw (List.not_mem_nil)
  | a :: t, hnd, hw, hp => by
    obtain ⟨hat, htnd⟩ := List.nodup_cons.mp hnd
    by_cases haw : a = w
    · subst haw
      have hpa : p a = true := (hp a (List.Mem.head _)).mpr rfl
      have hnil : t.filter p = [] := by
        refine List.filter_eq_nil_iff.mpr ?_
        intro v hv hpv
        exact hat (((hp v (List.Mem.tail _ hv)).mp hpv) ▸ hv)
      rw [List.filter_cons_of_pos hpa, hnil]
    · have hpa : ¬ p a = true := fun g => haw ((hp a (List.Mem.head _)).mp g)
      have hwt : w ∈ t := by
        cases hw with
        | head => exact absurd rfl haw
        | tail _ h => exact h
      rw [List.filter_cons_of_neg hpa]
      exact filter_eq_singleton t htnd hwt (fun v hv => hp v (List.Mem.tail _ hv))

/-- THE CONVERSE OF THE WORD: where the decided words hold no repeat, and the model's run answers exactly one of
them, `w`, the word among them over the document is `w`; if this were false, a word function that always says
`neither` would meet the sound theorem. Its one condition is that `decided` holds no repeat: with a word twice the
run's one answer stands twice among the answered words, and the word is `neither`. -/
theorem word_of_answersFor_one {rules : List EachRule} {members : List Member} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {written : List Fact} {decided : List String} {w : String}
    (hnd : decided.Nodup) (hmem : w ∈ decided)
    (ha : AnswersFor kind req (modelRunAt rules members gaps cap written) w)
    (hother : ∀ v ∈ decided, v ≠ w → ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) v) :
    wordOfDocAmong rules members gaps cap kind req written decided = w := by
  have hf : answeredWords kind req (modelRunAt rules members gaps cap written) decided = [w] := by
    refine filter_eq_singleton decided hnd hmem ?_
    intro v hv
    refine ⟨fun g => ?_, fun g => ?_⟩
    · by_cases hvw : v = w
      · exact hvw
      · exact absurd (of_decide_eq_true g) (hother v hv hvw)
    · subst g
      exact decide_eq_true ha
  unfold wordOfDocAmong wordOfRun
  rw [hf]

/-- A facts file's word among decided words is the word among them of the written document its bytes write: where a
byte string has a word, the bytes give a written document, and the word is the word the model answers among the
decided words over that document. -/
theorem factsWordAmong_some {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {gaps : List GapKind} {cap : Nat} {kind req : String} {factsBytes : ByteArray} {decided : List String}
    {w : String} (h : factsWordAmong rules members decls gaps cap kind req factsBytes decided = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members decls factsBytes = some written ∧
        w = wordOfDocAmong rules members gaps cap kind req written decided := by
  unfold factsWordAmong at h
  split at h
  · rename_i written hw
    exact ⟨written, hw, (Option.some.inj h).symm⟩
  · exact absurd h (by simp)

/-- A BYTE STRING THAT HAS A WORD AMONG DECIDED WORDS IS THE FACTS FILE OF A READABLE DOCUMENT (profiles/FactsFile.lean,
`WrittenReadable`, `factsFileBytes`): so the one theorem below speaks of some document, and by
profiles/FactsFileNames.lean of exactly one. -/
theorem factsWordAmong_written {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {gaps : List GapKind} {cap : Nat} {kind req : String} {factsBytes : ByteArray} {decided : List String}
    {w : String} (h : factsWordAmong rules members decls gaps cap kind req factsBytes decided = some w) :
    ∃ written : List Fact, WrittenReadable written ∧ factsBytes = factsFileBytes written :=
  let ⟨own, hown, _⟩ := factsWordAmong_some h
  let ⟨hbytes, hread, _⟩ := writtenOfFacts?_sound hown
  ⟨own, hread, hbytes⟩

/-- THE ONE SOUNDNESS THEOREM OF THE WORD: for every rule set, member lookups, kinds' declarations, gap kinds, cap,
answer kind, requirement's id and decided words, every byte string whose word among the decided words
(`factsWordAmong`) is a text `w` other than `neither`, and EVERY readable written document (profiles/FactsFile.lean,
`WrittenReadable`) whose facts file the string is: the check of profiles/RuleSetCheck.lean is true of that document
and the model's own run of it at every list of gap kinds, every cap and every list of withheld kinds; `w` is a
decided word; the model's run of that document at the handed gap kinds and cap answers the requirement with `w`; and
that run answers it with no other decided word. There is one such document (profiles/FactsFileNames.lean,
`factsFile_names_one`), the one the word was computed over. -/
theorem factsWord_word_sound (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (kind req : String) (decided : List String) (factsBytes : ByteArray)
    (w : String) (hword : factsWordAmong rules members decls gaps cap kind req factsBytes decided = some w)
    (hw : w ≠ "neither")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilled rules members decls gaps' cap' withheld' written
          (modelRun rules gaps' members cap' withheld' written) = true) ∧
      w ∈ decided ∧ AnswersFor kind req (modelRunAt rules members gaps cap written) w ∧
        ∀ v ∈ decided, v ≠ w → ¬ AnswersFor kind req (modelRunAt rules members gaps cap written) v := by
  obtain ⟨own, hown, hdoc⟩ := factsWordAmong_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  exact ⟨hcheck, answersFor_of_word hdoc.symm hw⟩

end Assure.RuleSet
