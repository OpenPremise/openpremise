import grammar.OpsLookup
import profiles.RuleSetCopy

/-! THE WITHHELD TEXT AT A KEY, decided over planted documents: a lookup's key reads the text the collector writes
where it withholds a value (`isWithheldText`, grammar/OpsLookup.lean) as it reads null. Each plant is a theorem on
literal facts, decided, beside its plain twin: the same document with a name where the withheld text stood.

THE RULE IN ONE SENTENCE. Where a lookup's key is the withheld text on the asker's side, the lookup's answer is not
known. Where it is the withheld text on a fact looked in, that fact may agree: the lookup answers some only where a
fact whose keys are all known agrees, and otherwise is not known; it never answers none past a fact it could not read.

WHY A COPY IS STRICT AND A MEMBERSHIP IS NOT. A copy takes a value from the fact it meets, and one fact too many
changes whose value it is: so a fact met with the withheld text at the key field leaves the copy null, even beside a
fact that reads the literal (`plant_copy_two`). A membership takes only its some word: one fact whose keys are all
known and all agree answers that by itself, and the withheld fact could only be one more member
(`plant_d_withheld`). That difference is why the two are not alike here, and they are not to be made alike.

THE TWO-PAIR CASE. A fact that holds the withheld text on one pair of a key and a known, different value on another
pair differs on that other pair: the pair that differs is read first by the meeting (a fact with a pair that reads
differ is neither met as agreeing nor as one that may agree), so such a fact is not met, and where no other fact of
the kind stands the word is the none word (`plant_m_withheld`). On meaning that fact cannot agree, and the none word
is true of it. It is the word the definitions give, unchanged, and it is decided here so that it is a decision and not
an accident.

THE WIDENED SET (`withheldTrimSet`, grammar/OpsLookup.lean): Unicode's White_Space property and the four ASCII
separators U+001C to U+001F (29 code points). A no-break space (U+00A0), U+001C, U+001F and a tab are in the set, so
a text beginning with any of them and then the marker reads withheld (`plant_n_agree`, `plant_n_differ`,
`plant_fs_withheld`, `plant_us_withheld`, `plant_t_withheld`). A zero-width space (U+200B) is outside the set, so a
text beginning with it and then the marker is an ordinary text: it agrees with the same text and differs from a name
(`plant_z_agree`, `plant_z_differ`). -/

namespace Assure.WithheldKeyPlants

open Assure.Vocab Assure.Ops Assure.RuleSet

/-! ## The test on texts -/

/-- The collector's marker for a value withheld whole. -/
def wkMark : String := "<withheld: structured value>"

/-- THE TEST'S OWN PLANTS: the two whole-value markers (one with no colon), the other beginning, the marker with ASCII
white space on both ends, and the marker preceded by no-break space (U+00A0), U+001C and U+001F read withheld; a
zero-width space (U+200B, outside `withheldTrimSet`) before the marker, a name, the word alone without its angle
bracket and the empty text read ordinary. If this were false, the test would not be the one the collector's texts and
the widened set call for. -/
theorem withheld_test :
    isWithheldText wkMark = true ∧ isWithheldText "<withheld option>" = true ∧
      isWithheldText "[collect_pg: withheld]" = true ∧ isWithheldText "<withheld>" = true ∧
      isWithheldText (" \t\n\r" ++ wkMark ++ " \t\n\r") = true ∧
      isWithheldText ("\u00A0" ++ wkMark) = true ∧
      isWithheldText ("\u001C" ++ wkMark) = true ∧
      isWithheldText ("\u001F" ++ wkMark) = true ∧
      isWithheldText ("\u200B" ++ wkMark) = false ∧
      isWithheldText "key1" = false ∧ isWithheldText "withheld" = false ∧ isWithheldText "" = false := by decide

/-! ## Planted documents of a membership -/

/-- A planted known fact of a kind with values handed in. -/
def wkFact (id kind : String) (values : List (String × Value)) : Fact :=
  ⟨id, kind, .known, none, none, [], "wk", values⟩

/-- A membership of one pair: the asker's `cve` against the `cve` of a fact of `wk.in`. -/
def wkOne : Membership := ⟨"wk_listed", "wk.in", [(.operand "cve", "cve")], "listed", "unlisted"⟩

/-- A membership of two pairs: `cve` and `ver`. -/
def wkTwo : Membership :=
  ⟨"wk_listed", "wk.in", [(.operand "cve", "cve"), (.operand "ver", "ver")], "listed", "unlisted"⟩

/-- The asker whose `cve` is the text handed in. -/
def wkAsk (cve : String) : Fact := wkFact "a1" "wk.ask" [("cve", .str cve)]

/-- A fact looked in whose `cve` is the text handed in. -/
def wkIn (id cve : String) : Fact := wkFact id "wk.in" [("cve", .str cve)]

/-- A membership's word over a document whose first fact is the asker, at no gap kind and the cap 64. -/
def wkWord (m : Membership) (doc : List Fact) (f : Fact) : Value := m.word [] 64 doc f

/-- P-a: THE ASKER's KEY IS THE WITHHELD TEXT, and the fact looked in holds the withheld text at the same key: null.
If this were false, two withheld texts would be read as one name and the some word given on them. -/
theorem plant_a_withheld : wkWord wkOne [wkAsk wkMark, wkIn "g1" wkMark] (wkAsk wkMark) = .null := by decide

/-- P-a's plain twin: one name on both sides: the some word. If this were false, the plant above would be null for
another cause than the withheld text. -/
theorem plant_a_twin : wkWord wkOne [wkAsk "key1", wkIn "g1" "key1"] (wkAsk "key1") = .str "listed" := by
  decide

/-- P-a, the asker's side alone: `leftNull` is true where the asker's key is the withheld text, and false for a name.
If this were false, an asker whose key could not be read would be asked of the facts. -/
theorem plant_a_leftNull : wkOne.leftNull (wkAsk wkMark) = true ∧ wkOne.leftNull (wkAsk "key1") = false := by
  decide

/-- P-b: THE ASKER's KEY IS A NAME, no fact agrees, and one fact holds the withheld text at the key: null. If this
were false, the none word would say that no fact agrees while one fact could not be read. -/
theorem plant_b_withheld :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" wkMark] (wkAsk "key1") = .null := by decide

/-- P-b's plain twin: that fact holds another name: the none word. If this were false, the plant above would be null
for another cause than the withheld text. -/
theorem plant_b_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" "key3"] (wkAsk "key1") = .str "unlisted" := by
  decide

/-- P-d: ONE KNOWN FACT AGREES ON EVERY PAIR and another holds the withheld text at the key: the some word. If this
were false, a fact that could not be read would take away an agreement another fact shows by itself. -/
theorem plant_d_withheld :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key1", wkIn "g2" wkMark] (wkAsk "key1") = .str "listed" := by
  decide

/-- P-d's plain twin: the other fact holds another name: the same some word. If this were false, the some word of the
plant above would rest on the withheld text. -/
theorem plant_d_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key1", wkIn "g2" "key3"] (wkAsk "key1") = .str "listed" := by
  decide

/-- The asker of the two-pair key: `cve` key1, `ver` 1. -/
def wkAskTwo : Fact := wkFact "a1" "wk.ask" [("cve", .str "key1"), ("ver", .str "1")]

/-- P-m: A KEY OF TWO PAIRS; the one fact of the kind holds the withheld text on `cve` and a known, different value
on `ver`: the none word, and not null. The pair `ver` reads differ, so the fact is neither one that agrees nor one
that may agree, and nothing is met. If this were false, a fact that differs on a known pair would be read as one that
may agree for its other pair alone, and the word would be null where on meaning the fact cannot agree. -/
theorem plant_m_withheld :
    wkWord wkTwo [wkAskTwo, wkFact "g1" "wk.in" [("cve", .str wkMark), ("ver", .str "2")]] wkAskTwo =
      .str "unlisted" := by decide

/-- P-m's plain twin: a name where the withheld text stood, on `cve` the asker's own: the same none word. If this were
false, the none word of the plant above would rest on the withheld text. -/
theorem plant_m_twin :
    wkWord wkTwo [wkAskTwo, wkFact "g1" "wk.in" [("cve", .str "key1"), ("ver", .str "2")]] wkAskTwo =
      .str "unlisted" := by decide

/-- The text of a no-break space (U+00A0) and then the marker. -/
def wkNbsp : String := "\u00A0" ++ wkMark

/-- P-n, NO-BREAK SPACE ON BOTH SIDES: U+00A0 is in `withheldTrimSet` (Unicode White_Space), so `wkNbsp` reads
withheld and the membership answers null rather than the some word. If this were false, U+00A0 would not be taken off
the text's end. -/
theorem plant_n_agree : wkWord wkOne [wkAsk wkNbsp, wkIn "g1" wkNbsp] (wkAsk wkNbsp) = .null := by decide

/-- P-n, NO-BREAK SPACE AGAINST A NAME: `wkNbsp` reads withheld on the fact looked in, so it may agree and the
membership answers null rather than the none word. If this were false, U+00A0 would not be taken off the text's
end. -/
theorem plant_n_differ :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" wkNbsp] (wkAsk "key1") = .null := by decide

/-- P-n's plain twin: ordinary names in place of `wkNbsp` answer the some word and the none word. If this were false,
the two null answers above would rest on another cause than `wkNbsp`. -/
theorem plant_n_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key1"] (wkAsk "key1") = .str "listed" ∧
      wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" "key3"] (wkAsk "key1") = .str "unlisted" := by decide

/-- The text of a zero-width space (U+200B, outside `withheldTrimSet`) and then the marker. -/
def wkZwsp : String := "\u200B" ++ wkMark

/-- P-z, THE PLANTED FAULT OF THE WIDENED SET: U+200B (zero-width space) is outside `withheldTrimSet`, so `wkZwsp` is
an ordinary text; against a fact holding the same text it reads agree and the membership answers its some word. If
this were false, the set the test trims would reach beyond Unicode White_Space and U+001C to U+001F. -/
theorem plant_z_agree : wkWord wkOne [wkAsk wkZwsp, wkIn "g1" wkZwsp] (wkAsk wkZwsp) = .str "listed" := by decide

/-- P-z against a name: the fact holding U+200B and the marker differs from the asker's name, and the membership
answers its none word. If this were false, the set the test trims would include U+200B. -/
theorem plant_z_differ :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" wkZwsp] (wkAsk "key1") = .str "unlisted" := by decide

/-- P-z's plain twin: the marker with no character before it: null on both documents. If this were false, the two
plants above would give their words for another cause than U+200B. -/
theorem plant_z_twin :
    wkWord wkOne [wkAsk wkMark, wkIn "g1" wkMark] (wkAsk wkMark) = .null ∧
      wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" wkMark] (wkAsk "key1") = .null := by decide

/-- P-fs: U+001C (file separator, of `withheldTrimSet`) before the marker reads withheld: null. If this were false,
U+001C would not be taken off the text's end. -/
theorem plant_fs_withheld :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" ("\u001C" ++ wkMark)] (wkAsk "key1") = .null := by decide

/-- P-fs's plain twin: that fact holds another name: the none word. If this were false, the plant above would be null
for another cause than the withheld text. -/
theorem plant_fs_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" "key3"] (wkAsk "key1") = .str "unlisted" := by decide

/-- P-us: U+001F (unit separator, of `withheldTrimSet`) before the marker reads withheld: null. If this were false,
U+001F would not be taken off the text's end. -/
theorem plant_us_withheld :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" ("\u001F" ++ wkMark)] (wkAsk "key1") = .null := by decide

/-- P-us's plain twin: that fact holds another name: the none word. If this were false, the plant above would be null
for another cause than the withheld text. -/
theorem plant_us_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" "key3"] (wkAsk "key1") = .str "unlisted" := by decide

/-- P-t: a key value of a tab and then the marker passes the test: the word of P-b, null. If this were false, the
tab, which is of the set, would not be taken off the text's end. -/
theorem plant_t_withheld :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" ("\t" ++ wkMark)] (wkAsk "key1") = .null := by
  decide

/-- P-t's plain twin: that fact holds another name: the none word. If this were false, the plant above would be null
for another cause than the withheld text. -/
theorem plant_t_twin :
    wkWord wkOne [wkAsk "key1", wkIn "g1" "key2", wkIn "g2" "key3"] (wkAsk "key1") = .str "unlisted" := by
  decide

/-! ## Planted documents of a copy -/

/-- The planted copy: of `wk.ask`, under `wk_word`, from `wk.in`, the literal key1 at the key field `cve`, taking
`word`. -/
def wkCopy : WordCopy := ⟨"wk.ask", "wk_word", "wk.in", .literal "key1", "cve", "word"⟩

/-- A fact looked in by the copy: `cve` the text handed in, `word` present. -/
def wkCopyIn (id cve : String) : Fact := wkFact id "wk.in" [("cve", .str cve), ("word", .str "present")]

/-- The copy's asker. -/
def wkCopyAsk : Fact := wkFact "a1" "wk.ask" [("doc", .str "d")]

/-- P-c, THE KEY FIELD ALONE: `WordCopy.differs`, which is `pairOf` against the asker's side, reads a fact whose key
field is the withheld text as not differing, and a fact with another name as differing. If this were false, the copy
would pass over a fact it could not read as one that differs. -/
theorem plant_copy_differs : wkCopy.differs wkCopyAsk (wkCopyIn "g1" wkMark) = false ∧
    wkCopy.differs wkCopyAsk (wkCopyIn "g1" "key2") = true := by decide

/-- P-c: the copy's one fact looked in holds the withheld text at the key field: null. If this were false, a copy would
take a value from a fact whose key it could not read. -/
theorem plant_copy_withheld : wkCopy.value [] 64 [wkCopyAsk, wkCopyIn "g1" wkMark] wkCopyAsk = .null := by decide

/-- P-c's plain twin: the literal at the key field: the value under `take`. If this were false, the plant above would be
null for another cause than the withheld text. -/
theorem plant_copy_twin :
    wkCopy.value [] 64 [wkCopyAsk, wkCopyIn "g1" "key1"] wkCopyAsk = .str "present" := by decide

/-- P-c, TWO FACTS MET: a fact that reads the literal beside one with the withheld text at the key field: null. A copy
takes a value from the fact it meets, and one fact too many changes whose value it is; a membership takes only its
some word, and on the same two facts answers it (`plant_d_withheld`). If this were false, a copy would take the
literal fact's value though another fact might be the one the key names. -/
theorem plant_copy_two :
    wkCopy.value [] 64 [wkCopyAsk, wkCopyIn "g1" "key1", wkCopyIn "g2" wkMark] wkCopyAsk = .null := by decide

/-- P-c's two-fact twin: the other fact holds another name: the literal fact's value. If this were false, the plant
above would be null for another cause than the withheld text. -/
theorem plant_copy_two_twin :
    wkCopy.value [] 64 [wkCopyAsk, wkCopyIn "g1" "key1", wkCopyIn "g2" "key2"] wkCopyAsk = .str "present" := by
  decide

end Assure.WithheldKeyPlants
