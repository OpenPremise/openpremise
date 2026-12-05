import grammar.Ops
import grammar.OpsCover

/-! A gap's extent, read once: the gap as data and the test of a kind-wide gap over a document's facts, a model of
`kind_wide` of kernel/src/eval/lookup.rs, the one function the lookup's withholding and the row's cover ask of a gap's
extent. It stands beside the cover's model (grammar/OpsCover.lean), whose gap test is defined from the gaps and whose
runs are handed it; no Lean file models the lookup's withholding, so the test is here for both readers.

A gap withholds a kind at an extent and may name one fact. It is KIND-WIDE unless its extent is the word `fact` and the
fact it names is of a shape read with care: exactly one fact of the document has the id, that fact is of the withheld
kind, and it is not known, or it is known and holds a null on at least one value. In every other case the gap is
kind-wide: an extent wider than one fact; no id named; an id no fact of the document has, or two have; a fact of
another kind; a known fact with every value written.

What is not transcribed: that the gap's kind declares exactly one reference to the withheld fact and that the gap's
value on it is a text. A gap of which either fails is one that names no id here (`names = none`), and is kind-wide.
"A null on at least one value" is weaker than "a null on the value the gap's field names": the kinds form gives the
field's name no place, so the test cannot ask it. "Not known" is every status but known (absent or uncertain).

The cover reads of a gap that is not kind-wide the fact it names (`namedFact`) and, for each field of a row's key,
whether that fact as written holds null on it (`keyNull`: the operator's own read of the field finds no value); a key
field that is one the withholding writes (`withheldFields`) never meets the test, whatever `keyNull` reads; of an
answer, whether it is not known and the same null test (`factView`). The tie of lookup.rs's and run.rs's bytes to this
model is not stated. -/

namespace Assure.Ops.Cover

open Assure.Vocab

/-- The extent of one fact, as the word a gap carries. -/
def factExtent : String := "fact"

/-- A gap as data: the kind it withholds, its extent, and the id of the fact it names, or none. -/
structure Gap where
  withholds : String
  extent : String
  names : Option String
  deriving DecidableEq, Repr

/-- The named fact is of a shape read with care: the gap names an id, exactly one fact of the document has it, that
fact is of the withheld kind, and it is not known or holds a null on at least one value. -/
def namedWithCare (doc : List Fact) (g : Gap) : Bool :=
  match g.names with
  | none => false
  | some id =>
    match doc.filter (fun x => x.id == id) with
    | [f] => f.kind == g.withholds && (f.status != .known || f.values.any (fun p => p.2 == Value.null))
    | _ => false

/-- A gap is kind-wide unless its extent is one fact and the fact it names is of a shape read with care. -/
def kindWide (doc : List Fact) (g : Gap) : Bool :=
  !(g.extent == factExtent && namedWithCare doc g)


/-- The fact a gap names, where it names an id that exactly one fact of the document has. -/
def namedFact (doc : List Fact) (g : Gap) : Option Fact :=
  match g.names with
  | none => none
  | some id =>
    match doc.filter (fun x => x.id == id) with
    | [f] => some f
    | _ => none

/-- A fact holds null on a field as written: the operator's read of the field (`Fact.getV`, the read a key's
capture makes) finds no value. -/
def keyNull (f : Fact) (k : String) : Bool := (f.getV k).isNone

/-- The gap as the cover reads it, over a document: the kind it withholds, whether it is kind-wide, and the null test of
the fact it names (where it names none, every field reads null: the careful side). -/
def Gap.toCover (doc : List Fact) (g : Gap) : CGap :=
  ⟨g.withholds, kindWide doc g, fun k => match namedFact doc g with
    | some f => keyNull f k
    | none => true⟩

/-- How the cut reads an answer of the run: not known is every status but known; null as `keyNull`. -/
def factView : AView Fact := ⟨fun a => a.status != .known, keyNull⟩

/-- The gap test of a row over a document and its gaps, given the reached kinds and the answers it reads. -/
def docGapCovers (doc : List Fact) (gaps : List Gap) (reached : List String) (read : List Fact) (r : CRow) : Bool :=
  gapCovers factView (gaps.map (Gap.toCover doc)) reached read r

/-- The run with the withholding over a document and its gaps; each row's answers are facts. -/
def runDoc (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool) (answers : CRow → List Fact)
    (rows : List CRow) : List (Option (List Fact)) :=
  runGW factView (gaps.map (Gap.toCover doc)) withheld answers rows


/-- **The three tests.** A gap is not kind-wide exactly where its extent is one fact, it names an id, exactly one
fact of the document has that id, that fact is of the withheld kind, and it is not known or holds a null value. -/
theorem kindWide_false_iff (doc : List Fact) (g : Gap) :
    kindWide doc g = false ↔
      g.extent = factExtent ∧ ∃ id f, g.names = some id ∧ doc.filter (fun x => x.id == id) = [f] ∧
        f.kind = g.withholds ∧ (f.status ≠ .known ∨ ∃ p ∈ f.values, p.2 = Value.null) := by
  unfold kindWide namedWithCare
  constructor
  · intro h
    simp only [Bool.not_eq_false', Bool.and_eq_true, beq_iff_eq] at h
    obtain ⟨he, hn⟩ := h
    refine ⟨he, ?_⟩
    split at hn
    · cases hn
    · rename_i id hid
      split at hn
      · rename_i f hf
        simp only [Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true, bne_iff_ne, ne_eq, List.any_eq_true] at hn
        exact ⟨id, f, hid, hf, hn.1, hn.2⟩
      · cases hn
  · rintro ⟨he, id, f, hid, hf, hk, hs⟩
    simp only [hid, hf, he, beq_self_eq_true, Bool.true_and, Bool.not_eq_false', Bool.and_eq_true, beq_iff_eq,
      Bool.or_eq_true, bne_iff_ne, ne_eq, List.any_eq_true]
    exact ⟨hk, hs⟩

/-- A gap at an extent wider than one fact is kind-wide. -/
theorem kindWide_of_wider (doc : List Fact) (g : Gap) (h : g.extent ≠ factExtent) : kindWide doc g = true := by
  cases hk : kindWide doc g with
  | true => rfl
  | false => exact absurd ((kindWide_false_iff doc g).mp hk).1 h

/-- A gap that names no id is kind-wide. -/
theorem kindWide_of_no_name (doc : List Fact) (g : Gap) (h : g.names = none) : kindWide doc g = true := by
  cases hk : kindWide doc g with
  | true => rfl
  | false =>
    obtain ⟨-, id, f, hid, -⟩ := (kindWide_false_iff doc g).mp hk
    rw [h] at hid
    cases hid

/-- A gap that is not kind-wide names a fact of the document, of the withheld kind. -/
theorem namedFact_of_not_kindWide (doc : List Fact) (g : Gap) (h : kindWide doc g = false) :
    ∃ f, namedFact doc g = some f ∧ f.kind = g.withholds := by
  obtain ⟨-, id, f, hid, hf, hk, -⟩ := (kindWide_false_iff doc g).mp h
  exact ⟨f, by simp [namedFact, hid, hf], hk⟩

/-- **R2 (a) to (c) over the document**: a gap leaves a row exactly where it is not kind-wide (S1), the row is of the
fourteenth operator and reads the withheld kind as its relation and through no binding, and no field of the row's key
is one the withholding writes (`withheldFields`) or null on the named fact as written. -/
theorem doc_leaves_iff (doc : List Fact) (g : Gap) (r : CRow) :
    (g.toCover doc).leaves r = true ↔
      kindWide doc g = false ∧ r.op = 14 ∧ r.rel = g.withholds ∧ g.withholds ∉ r.binds ∧
        ∃ f, namedFact doc g = some f ∧ ∀ k ∈ r.key, k ∉ withheldFields ∧ keyNull f k = false := by
  constructor
  · intro h
    simp only [CGap.leaves, Gap.toCover, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
      Bool.not_eq_eq_eq_not, Bool.not_true] at h
    obtain ⟨⟨⟨⟨hk, hop⟩, hrel⟩, hb⟩, hkey⟩ := h
    obtain ⟨f, hf, -⟩ := namedFact_of_not_kindWide doc g hk
    refine ⟨hk, hop, hrel, by simpa using hb, f, hf, fun k hk' => ?_⟩
    have := hkey k hk'
    simpa [hf] using this
  · rintro ⟨hk, hop, hrel, hb, f, hf, hkey⟩
    simp only [CGap.leaves, Gap.toCover, hk, hop, hrel, hf, Bool.not_false, Bool.true_and, beq_self_eq_true,
      Bool.and_eq_true, Bool.not_eq_true', List.all_eq_true]
    exact ⟨by simpa using hb, fun k hk' => by simp [hkey k hk']⟩

/-- **R2 (c) over the document, failed**: a gap whose named fact holds null on a field of the row's key covers the
row (the row reads the withheld kind). -/
theorem doc_key_null_covered (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool)
    (answers : CRow → List Fact) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : Gap) (hg : g ∈ gaps)
    (hr : g.withholds ∈ rows[i].reads) (f : Fact) (hf : namedFact doc g = some f) (k : String)
    (hk : k ∈ rows[i].key) (hn : keyNull f k = true) :
    (runDoc doc gaps withheld answers rows)[i]? = some none := by
  apply not_r2_covered factView (gaps.map (Gap.toCover doc)) withheld answers rows i hi (g.toCover doc)
    (List.mem_map_of_mem hg) (by simpa [CGap.reaches, Gap.toCover] using hr)
  cases hl : (g.toCover doc).leaves rows[i] with
  | false => rfl
  | true =>
    obtain ⟨-, -, -, -, f', hf', hkey⟩ := (doc_leaves_iff doc g rows[i]).mp hl
    rw [hf] at hf'
    cases hf'
    rw [(hkey k hk).2] at hn
    cases hn

/-- **R2 (c) over the document, revision 7**: a row whose key holds `status`, `reason` or `certificate` and that reads
a kind a gap withholds writes no answer, whatever the gap names and whatever the named fact holds there. -/
theorem doc_withheld_field_covered (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool)
    (answers : CRow → List Fact) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : Gap) (hg : g ∈ gaps)
    (hr : g.withholds ∈ rows[i].reads) (k : String) (hk : k ∈ rows[i].key) (hw : k ∈ withheldFields) :
    (runDoc doc gaps withheld answers rows)[i]? = some none :=
  withheld_field_key_covered factView (gaps.map (Gap.toCover doc)) withheld answers rows i hi (g.toCover doc)
    (List.mem_map_of_mem hg) (by simpa [CGap.reaches, Gap.toCover] using hr) k hk hw

/-- The gap test over a document holds of a row exactly where some gap withholds a kind it reads and does not leave
it, or it reads a reached kind and the cut does not hold of it. -/
theorem docGapCovers_iff (doc : List Fact) (gaps : List Gap) (reached : List String) (read : List Fact) (r : CRow) :
    docGapCovers doc gaps reached read r = true ↔
      (∃ g ∈ gaps, g.withholds ∈ r.reads ∧ (g.toCover doc).leaves r = false) ∨
        (readsAny r reached = true ∧ chainCut factView read r = false) := by
  unfold docGapCovers gapCovers gapsCover
  simp only [Bool.or_eq_true, List.any_eq_true, List.mem_map, Bool.and_eq_true, Bool.not_eq_true']
  constructor
  · rintro (⟨c, ⟨g, hg, rfl⟩, hc⟩ | h)
    · simp only [CGap.covers, Bool.and_eq_true, Bool.not_eq_true'] at hc
      exact Or.inl ⟨g, hg, by simpa [CGap.reaches, Gap.toCover] using hc.1, hc.2⟩
    · exact Or.inr h
  · rintro (⟨g, hg, hr, hl⟩ | h)
    · refine Or.inl ⟨g.toCover doc, ⟨g, hg, rfl⟩, ?_⟩
      unfold CGap.covers
      rw [hl]
      simpa [CGap.reaches, Gap.toCover] using hr
    · exact Or.inr h

/-- **A row R2 leaves uncovered runs**, over a document: a row every gap that withholds a kind it reads leaves, that
reads the emit kind of no earlier row and is not withheld, runs. -/
theorem doc_r2_row_runs (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool) (answers : CRow → List Fact)
    (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hl : ∀ g ∈ gaps, g.withholds ∈ rows[i].reads → (g.toCover doc).leaves rows[i] = true)
    (he : ∀ (j : Nat) (hj : j < rows.length), j < i → rows[j].emit ∉ rows[i].reads)
    (hw : withheld rows[i] = false) :
    (runDoc doc gaps withheld answers rows)[i]? = some (some (answers rows[i])) := by
  apply r2_row_runs_fresh factView (gaps.map (Gap.toCover doc)) withheld answers rows i hi _ he hw
  intro c hc hr
  obtain ⟨g, hg, rfl⟩ := List.mem_map.mp hc
  exact hl g hg (by simpa [CGap.reaches, Gap.toCover] using hr)

/-- **A row of the twelfth operator is covered as before**, over a document: such a row that reads a kind a gap
withholds writes no answer, whatever the gap's extent and whatever it names. -/
theorem doc_byAnyFact_gap_no_answer (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool)
    (answers : CRow → List Fact) (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hop : rows[i].byAnyFact = true) (g : Gap) (hg : g ∈ gaps) (hr : g.withholds ∈ rows[i].reads) :
    (runDoc doc gaps withheld answers rows)[i]? = some none :=
  byAnyFact_gap_no_answer factView (gaps.map (Gap.toCover doc)) withheld answers rows i hi hop (g.toCover doc)
    (List.mem_map_of_mem hg) (by simpa [CGap.reaches, Gap.toCover] using hr)

/-- A row that reads a kind a gap at a wider extent withholds writes no answer. -/
theorem doc_wider_gap_no_answer (doc : List Fact) (gaps : List Gap) (withheld : CRow → Bool)
    (answers : CRow → List Fact) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : Gap) (hg : g ∈ gaps)
    (hx : g.extent ≠ factExtent) (hr : g.withholds ∈ rows[i].reads) :
    (runDoc doc gaps withheld answers rows)[i]? = some none :=
  kindWide_gap_no_answer factView (gaps.map (Gap.toCover doc)) withheld answers rows i hi (g.toCover doc)
    (List.mem_map_of_mem hg) (kindWide_of_wider doc g hx) (by simpa [CGap.reaches, Gap.toCover] using hr)

end Assure.Ops.Cover
