import profiles.FactsWord
import profiles.RuleSetCopy
import profiles.FactsFileWithheld
import profiles.GapAdmission

/-! The production facts-file reader (`admittedCopyWord`) admits the full written document against
the handed declarations before projecting its gaps. A decided word agrees with the positional
reference and with the original run with copies. The latter is preserved below as `factsWordC`.

WHAT IS COMPUTED: the model's own run with copies of a written document, at the handed gap kinds and cap and at the
withheld kinds the document's gap facts name (`modelRunAtC`); and the word of a facts file among the decided words
handed in (`factsWordC`): none where the bytes give no written document (profiles/FactsFile.lean, `writtenOfFacts?`)
or where that document fails the read's refusal for copies (`CopiesOnce`, the kernel's refusal of the document);
else the word of profiles/FactsWord.lean's one function of a run (`wordOfRun`) over the run with copies. NO SECOND
WORD FUNCTION IS WRITTEN: the rule "the one decided word the run answers, else `neither`" stands in `wordOfRun`
alone, and `wordOfDocAmong` is the same function over the run without copies.

AT NO COPIES the widened word is the general word (`factsWordC_nil`), as the run is (`modelRunAtC_nil`).

WHAT THE THEOREM SAYS (`factsWordC_word_sound`): `factsWord_word_sound` of profiles/FactsWord.lean with the check
`checkRunFilledC` and the run `modelRunAtC`: for every byte string whose widened word is a text `w` other than
`neither`, and every readable written document whose facts file the string is, the check with copies is true of that
document and the model's run with copies of it at every list of gap kinds, every cap and every list of withheld
kinds; `w` is a decided word; the model's run with copies at the handed gap kinds and cap answers the requirement
with `w`; and it answers it with no other decided word. `factsWordC_holds_sound` and `factsWordC_fails_sound` are
its cases at the words `holds` and `fails`.

NOT ESTABLISHED HERE: that the model's fill of a copy agrees with the kernel's (profiles/RuleSetCopy.lean, its list
of what is not held), and everything profiles/FactsWord.lean names as not established. -/

namespace Assure.RuleSet

open Assure.Ops

/-- THE MODEL'S OWN RUN WITH COPIES of a written document: the model's run with copies (`modelRunC`) at the handed
gap kinds and cap and at the withheld kinds the document's gap facts name (profiles/FactsFile.lean, `withheldOf`). -/
def modelRunAtC (rules : List EachRule) (members : List Member) (copies : List WordCopy) (gaps : List GapKind)
    (cap : Nat) (written : List Fact) : List Fact :=
  modelRunC rules gaps members copies cap (withheldOf gaps written) written

/-- AT NO COPIES THE MODEL'S OWN RUN IS THE TREE'S: with no copy, `modelRunAtC` is `modelRunAt`; if this were false,
an entry with no copy would answer over another run than before. -/
theorem modelRunAtC_nil (rules : List EachRule) (members : List Member) (gaps : List GapKind) (cap : Nat)
    (written : List Fact) :
    modelRunAtC rules members [] gaps cap written = modelRunAt rules members gaps cap written := by
  unfold modelRunAtC modelRunAt
  exact modelRunC_nil rules gaps members cap (withheldOf gaps written) written

/-- THE WIDENED WORD OF A FACTS FILE among the decided words handed in (a required, last argument): the word of a run
(`wordOfRun`) over the model's own run with copies of the written document the bytes write; none where the bytes
give no written document, or where that document fails the read's refusal for copies (`CopiesOnce`). -/
def factsWordC (rules : List EachRule) (members : List Member) (copies : List WordCopy) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray) (decided : List String) :
    Option String :=
  match writtenOfFacts? rules members decls factsBytes with
  | some written =>
    if CopiesOnce decls copies written
    then some (wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided) else none
  | none => none

/-- AT NO COPIES THE WIDENED WORD IS THE GENERAL WORD: with no copy, `factsWordC` is `factsWordAmong` at the same
decided words; if this were false, an entry with no copy would have another word than before, and a standing id's
record could move. -/
theorem factsWordC_nil (rules : List EachRule) (members : List Member) (decls : List KindDecl) (gaps : List GapKind)
    (cap : Nat) (kind req : String) (factsBytes : ByteArray) (decided : List String) :
    factsWordC rules members [] decls gaps cap kind req factsBytes decided =
      factsWordAmong rules members decls gaps cap kind req factsBytes decided := by
  have hc : ∀ written : List Fact, CopiesOnce decls [] written := fun _ c hc => absurd hc List.not_mem_nil
  unfold factsWordC factsWordAmong
  cases writtenOfFacts? rules members decls factsBytes with
  | none => rfl
  | some written =>
    show (if CopiesOnce decls [] written then
        some (wordOfRun kind req (modelRunAtC rules members [] gaps cap written) decided) else none) =
      some (wordOfDocAmong rules members gaps cap kind req written decided)
    simp only [hc written, ↓reduceIte, modelRunAtC_nil]
    rfl

/-- Where a widened word is given, the bytes give a written document that meets the read's refusal for copies, and
the word is the word of a run over the model's own run with copies of that document. -/
theorem factsWordC_some {rules : List EachRule} {members : List Member} {copies : List WordCopy}
    {decls : List KindDecl} {gaps : List GapKind} {cap : Nat} {kind req : String} {factsBytes : ByteArray}
    {decided : List String} {w : String}
    (h : factsWordC rules members copies decls gaps cap kind req factsBytes decided = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members decls factsBytes = some written ∧ CopiesOnce decls copies written ∧
        w = wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided := by
  unfold factsWordC at h
  split at h
  · rename_i written hw
    split at h
    · rename_i hc
      exact ⟨written, hw, hc, (Option.some.inj h).symm⟩
    · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- WHERE THE WORD OF A RUN IS A DECIDED WORD, IT IS THE ONE ANSWERED: where the word of a run among decided words is a
text `w` other than `neither`, `w` is a decided word, the run answers the requirement with `w`, and it answers it
with no other decided word; if this were false, the word could name a decided word the run does not answer, or one
of two it answers. -/
theorem answersFor_of_wordOfRun {kind req : String} {run : List Fact} {decided : List String} {w : String}
    (h : wordOfRun kind req run decided = w) (hw : w ≠ "neither") :
    w ∈ decided ∧ AnswersFor kind req run w ∧ ∀ v ∈ decided, v ≠ w → ¬ AnswersFor kind req run v := by
  have hf : answeredWords kind req run decided = [w] := by
    unfold wordOfRun at h
    split at h
    · rename_i v hv
      subst h
      exact hv
    · exact absurd h.symm hw
  have hin : w ∈ answeredWords kind req run decided := by
    rw [hf]
    exact List.mem_singleton_self w
  obtain ⟨hmem, hdec⟩ := List.mem_filter.mp hin
  refine ⟨hmem, of_decide_eq_true hdec, ?_⟩
  intro v hv hne ha
  have hvin : v ∈ answeredWords kind req run decided := List.mem_filter.mpr ⟨hv, decide_eq_true ha⟩
  rw [hf] at hvin
  exact hne (List.mem_singleton.mp hvin)

/-- THE WIDENED WORD IS A DECIDED WORD OR `neither`: a word given by `factsWordC` is a member of the decided words
handed in or the text `neither`; if this were false, a word no profile decides would be written. -/
theorem factsWordC_words (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (decided : List String) {v : String}
    (h : factsWordC rules members copies decls gaps cap kind req factsBytes decided = some v) :
    v ∈ decided ∨ v = "neither" := by
  obtain ⟨written, _, _, hv⟩ := factsWordC_some h
  by_cases hn : v = "neither"
  · exact Or.inr hn
  · exact Or.inl (answersFor_of_wordOfRun hv.symm hn).1

/-- THE SOUNDNESS OF THE WIDENED WORD: for every rule set, member lookups, copies, kinds' declarations, gap kinds,
cap, answer kind, requirement's id and decided words, every byte string whose widened word (`factsWordC`) is a text
`w` other than `neither`, and EVERY readable written document (profiles/FactsFile.lean, `WrittenReadable`) whose
facts file the string is: the check with copies (`checkRunFilledC`) is true of that document and the model's run
with copies of it at every list of gap kinds, every cap and every list of withheld kinds; `w` is a decided word; the
model's own run with copies of that document at the handed gap kinds and cap (`modelRunAtC`) answers the
requirement with `w`; and that run answers it with no other decided word. If this were false, a word other than
`neither` could come from a document over which the model's run with the copies filled does not answer it, or
answers another decided word too, or which fails the widened check. -/
theorem factsWordC_word_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String) (decided : List String)
    (factsBytes : ByteArray) (w : String)
    (hword : factsWordC rules members copies decls gaps cap kind req factsBytes decided = some w)
    (hw : w ≠ "neither")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledC rules members copies decls gaps' cap' withheld' written
          (modelRunC rules gaps' members copies cap' withheld' written) = true) ∧
      w ∈ decided ∧ AnswersFor kind req (modelRunAtC rules members copies gaps cap written) w ∧
        ∀ v ∈ decided, v ≠ w → ¬ AnswersFor kind req (modelRunAtC rules members copies gaps cap written) v := by
  obtain ⟨own, hown, honce, hdoc⟩ := factsWordC_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  refine ⟨fun gaps' cap' withheld' => ?_, answersFor_of_wordOfRun hdoc.symm hw⟩
  obtain ⟨hvalid, hcond, _⟩ := (checkRunFilled_iff rules members decls gaps' cap' withheld' written
    (modelRun rules gaps' members cap' withheld' written)).mp (hcheck gaps' cap' withheld')
  unfold checkRunFilledC
  simp [hvalid, hcond, honce]

/-- THE WIDENED WORD WHERE IT IS `holds`: the case of `factsWordC_word_sound` at the decided words `["holds",
"fails"]` and the word `holds`: the check with copies is true at every value of its three, the model's run with
copies answers the requirement with `holds` and does not answer it with `fails`; if this were false, a word `holds`
could come from a document over which the run with copies does not answer `holds`, or answers `fails` too. -/
theorem factsWordC_holds_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (hword : factsWordC rules members copies decls gaps cap kind req factsBytes ["holds", "fails"] = some "holds")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledC rules members copies decls gaps' cap' withheld' written
          (modelRunC rules gaps' members copies cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtC rules members copies gaps cap written) "holds" ∧
        ¬ AnswersFor kind req (modelRunAtC rules members copies gaps cap written) "fails" := by
  obtain ⟨hcheck, _, ha, hother⟩ := factsWordC_word_sound rules members copies decls gaps cap kind req
    ["holds", "fails"] factsBytes "holds" hword (by decide) written hreadable hfile
  exact ⟨hcheck, ha, hother "fails" (by decide) (by decide)⟩

/-- THE WIDENED WORD WHERE IT IS `fails`: the case of `factsWordC_word_sound` at the decided words `["holds",
"fails"]` and the word `fails`: the check with copies is true at every value of its three, the model's run with
copies answers the requirement with `fails` and does not answer it with `holds`; if this were false, a word `fails`
could come from a document over which the run with copies does not answer `fails`, or answers `holds` too. -/
theorem factsWordC_fails_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (hword : factsWordC rules members copies decls gaps cap kind req factsBytes ["holds", "fails"] = some "fails")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledC rules members copies decls gaps' cap' withheld' written
          (modelRunC rules gaps' members copies cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtC rules members copies gaps cap written) "fails" ∧
        ¬ AnswersFor kind req (modelRunAtC rules members copies gaps cap written) "holds" := by
  obtain ⟨hcheck, _, ha, hother⟩ := factsWordC_word_sound rules members copies decls gaps cap kind req
    ["holds", "fails"] factsBytes "fails" hword (by decide) written hreadable hfile
  exact ⟨hcheck, ha, hother "holds" (by decide) (by decide)⟩

/-- Trace of the reference run at the original document's gap extents. Fills are
computed from the original written facts before the first scheduled row. -/
def referenceDocTrace (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (written : List Fact) : List (Bool × List Fact) :=
  referenceTrace rules (GapAdmission.compactGaps files written) written
    (seenByModelC gaps members copies cap written)

private def wordAtTraces (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String) : String :=
  let old := withheldOf gaps written
  let seen := seenByModelC gaps members copies cap written
  let compact := GapAdmission.compactGaps files written
  let chosen := chosenWithheld rules compact old written seen
  let word := fun trace : List (Bool × List Fact) =>
    wordOfRun kind req (written ++ trace.flatMap Prod.snd) decided
  agreeWord (word (composeTrace rules ⟨seen, chosen⟩))
    (word (referenceDocTrace files rules members copies gaps cap written))
    (wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided)

/-- The no-gap case retains the ordinary composed word, including negative words. -/
private theorem wordAtTraces_noGaps (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String)
    (hg : GapAdmission.compactGaps files written = []) (hw : withheldOf gaps written = []) :
    wordAtTraces files rules members copies gaps cap kind req written decided =
      wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided := by
  simp only [wordAtTraces, referenceDocTrace, hg, hw, chosenWithheld_empty_old,
    referenceTrace_noGaps, modelRunAtC, modelRunC, compose_drop_eq_trace, agreeWord_eq_of_all]

/-- Without a written gap both models perform the ordinary run. Skip the two
comparison traces on this frequent path. Full admission is performed by the caller. -/
def admittedDocWord (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String) : String :=
  if GapAdmission.compactGaps files written = [] ∧ withheldOf gaps written = [] then
    wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided
  else wordAtTraces files rules members copies gaps cap kind req written decided

private theorem admittedDocWord_eq (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String) :
    admittedDocWord files rules members copies gaps cap kind req written decided =
      wordAtTraces files rules members copies gaps cap kind req written decided := by
  unfold admittedDocWord
  split
  · rename_i h
    exact (wordAtTraces_noGaps _ _ _ _ _ _ _ _ _ _ h.1 h.2).symm
  · rfl

theorem admittedDocWord_noGaps (files : GapAdmission.Files) (rules : List EachRule)
    (members : List Member) (copies : List WordCopy) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (written : List Fact) (decided : List String)
    (hg : GapAdmission.compactGaps files written = []) (hw : withheldOf gaps written = []) :
    admittedDocWord files rules members copies gaps cap kind req written decided =
      wordOfRun kind req (modelRunAtC rules members copies gaps cap written) decided := by
  simp [admittedDocWord, hg, hw]

/-- A supported byte document passes both the existing document checks and full
gap admission before any gap is projected or any scheduled row is evaluated. -/
def admittedCopyWord (files : GapAdmission.Files) (rules : List EachRule) (members : List Member)
    (copies : List WordCopy) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (bytes : ByteArray) (decided : List String) : Option String :=
  match writtenOfFacts? rules members decls bytes with
  | some written =>
    if files.isEmpty || !GapAdmission.validOperands files written || !GapAdmission.accept files written then none
    else if CopiesOnce decls copies written then
      some (admittedDocWord files rules members copies gaps cap kind req written decided)
    else none
  | none => none

private theorem admittedCopyWord_input {files : GapAdmission.Files} {rules : List EachRule}
    {members : List Member} {copies : List WordCopy} {decls : List KindDecl} {gaps : List GapKind}
    {cap : Nat} {kind req w : String} {bytes : ByteArray} {decided : List String}
    (h : admittedCopyWord files rules members copies decls gaps cap kind req bytes decided = some w) :
    ∃ written, writtenOfFacts? rules members decls bytes = some written ∧
      CopiesOnce decls copies written ∧
      admittedDocWord files rules members copies gaps cap kind req written decided = w := by
  unfold admittedCopyWord at h
  split at h
  · rename_i written hw
    split at h
    · cases h
    · split at h
      · rename_i hc
        exact ⟨written, hw, hc, Option.some.inj h⟩
      · cases h
  · cases h

theorem admittedCopyWord_refused {files : GapAdmission.Files} {rules : List EachRule}
    {members : List Member} {copies : List WordCopy} {decls : List KindDecl} {gaps : List GapKind}
    {cap : Nat} {kind req : String} {d : List Fact} {decided : List String}
    (hr : WrittenReadable d) (ha : GapAdmission.accept files d = false) :
    admittedCopyWord files rules members copies decls gaps cap kind req (factsFileBytes d) decided = none := by
  cases hx : writtenOfFacts? rules members decls (factsFileBytes d) with
  | none => simp [admittedCopyWord, hx]
  | some own =>
    obtain ⟨hb, hr', _⟩ := writtenOfFacts?_sound hx
    have hs := factsFile_names_one hr hr' hb
    subst own
    simp [admittedCopyWord, hx, ha]

theorem admittedCopyWord_decided {files : GapAdmission.Files} {rules : List EachRule}
    {members : List Member} {copies : List WordCopy} {decls : List KindDecl} {gaps : List GapKind}
    {cap : Nat} {kind req w : String} {bytes : ByteArray} {decided : List String}
    (h : admittedCopyWord files rules members copies decls gaps cap kind req bytes decided = some w)
    (hw : w ≠ "neither") :
    factsWordC rules members copies decls gaps cap kind req bytes decided = some w ∧
      ∀ d, WrittenReadable d → bytes = factsFileBytes d →
        w = wordOfRun kind req (d ++ (referenceDocTrace files rules members copies gaps cap d).flatMap Prod.snd) decided := by
  obtain ⟨own, hx, hc, hv⟩ := admittedCopyWord_input h
  rw [admittedDocWord_eq] at hv
  obtain ⟨_, href, hlegacy⟩ := agreeWord_sound hv hw
  refine ⟨by simp [factsWordC, hx, hc, hlegacy], ?_⟩
  intro d hr hfile
  obtain ⟨hb, hr', _⟩ := writtenOfFacts?_sound hx
  have hs := factsFile_names_one hr hr' (hfile.symm.trans hb)
  subst own
  exact href.symm

end Assure.RuleSet
