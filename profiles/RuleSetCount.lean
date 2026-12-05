import profiles.RuleSetEmpty

/-! ZERO-KEY COUNT LOOKUPS IN THE MODEL's RUN: a zero-key count record (`WordCount`, read alongside `zeroCounts` from
declared `Lookup.count` entries), what is decided of a zero-key count against the kinds' declarations, gap kinds and
run (`WordCount.DeclaredIn`), the document-refusal predicate (`CountsOk`: `CountsOnce` and `CountBoundsOk`), and the
widened check and word (`checkRunFilledK`, `factsWordK`) with their soundness theorems (`factsWordK_word_sound`,
`factsWordK_holds_sound`, `factsWordK_fails_sound`). At no counts (`counts = []`), `CountsOk` is trivially true
(`CountsOk_nil`), `checkRunFilledK` is `checkRunFilledE` (`checkRunFilledK_nil`), and `factsWordK` is `factsWordE`
(`factsWordK_nil`).

WHAT THE COMMENTS ARE. A comment of this file that describes the Rust is a description held by the paths, lines and
sums it names and is no proof, and no theorem of this file is about that code unless its statement says so. A citation
is a path, a colon and lines; a file named without its folder is under kernel/src/eval. The lines are those of the
files whose bytes have these sums:
  kernel/src/eval/lookup.rs  sha256 1aa822ed1b0b42dcdc659688d3651f6ae9ebd0c7fa58a245c3dc8a24a8cda480
  kernel/src/eval/run.rs     sha256 906614b281df5e651ce89008432546a92c9fdad1fadbbba053faaaaad0b395c2
  kernel/src/eval/ops.rs     sha256 202143c1ac515421f8e293626fa643150ffb334c4eab8869248b105f5bf43d7d
  kernel/src/json.rs         sha256 7ce4e7191e77c706ce186a8c8547dc290d6f4ec403a165f884cf185856144ccb

WHAT IS MODELLED. In the evaluator's read of a count lookup (`lookup.rs:48-51, 64, 746-754, 1007-1069, 1351-1401`):
- A count's name is an integer operand of its asking kind (not a note, no `copy_of`, lookup.rs:598-603, 746-754),
  written by the maker itself on every valid fact of that kind. In `lookup::fill_at`, `count` never pushes onto the
  asker clone `asker.values` (lookup.rs:1062-1064), and in `run::with_fills`, every fill is appended after the fact's
  own values (run.rs:470-478) while `ops::fact_value` reads the FIRST matching name (ops.rs:37-39). Thus on every
  valid written document (where every fact of a declared kind carries its declared operands), no row reads a count's
  appended fill (lookup.rs:64); rows test the maker's own written integer operand.
- A zero-key count's effect on an evaluation is therefore the document-refusal check `CountsOk` before rows run:
  1. `CountsOnce` (lookup.rs:1013-1032): for both the asking kind and the counted kind, no two facts of the document
     agree on every identity operand of the kind (any two facts of a kind with no identity operand fail it).
  2. `CountBelowZero` (lookup.rs:1034-1047): on ANY fact of the asking kind (known or not), an integer value under the
     count's name is non-negative (`0 ≤ n`; `kernel/src/json.rs:249` normalizes `-0` to `0` before `lookup.rs`).
  3. `CountOverNotKnown` / `CountMayAgree` (lookup.rs:1095-1111, 1360-1382, for `key = []`): on every KNOWN fact of the
     asking kind whose count operand holds an integer `n`, every fact of the counted kind in the document is known
     (with `key = []`, `met.may` holds exactly the non-known facts of `inKind`; tested before `if !withheld`).
  4. `CountOverGap` / `CountAboveBound` (lookup.rs:1205-1207, 1383-1391, for `key = []`): on every KNOWN fact of the
     asking kind whose count operand holds an integer `n`, unless the counted kind declares a non-source listing
     (`inListed = true`) AND a kind-wide gap withholds it (`withholding gaps c.inKind doc ≠ []`), no kind-wide gap
     withholds `inKind` and `n` does not exceed the number of known facts of `inKind` in the document.
  A non-known asker with a non-negative integer, or a known asker whose count operand is null or absent, is not refused
  at items 3 and 4 (lookup.rs:1361-1363, 1367). For `key = []`, `CountNeverNull` (lookup.rs:824-828) is vacuous because
  `may_null` starts `false` and the key loop is empty.

WHAT `WordCount.DeclaredIn` DOES NOT HOLD TO `lookup.rs:730-754` AND `1205-1207`, and the consequences:
1. `WordCount.inListed` is a `Bool` field on `WordCount` not held by `WordCount.DeclaredIn` itself; on an `Entry`,
   `CountLines.listed` (profiles/ModelWordEntry.lean) holds `w.inListed = decide (w.inKind ∈ e.listedKinds)`, where
   an opted-in entry binds `e.listedKinds` to the `listedKinds : List String` printed by tools/profile_rules_lean.py
   via profiles/RULE-TERMS-WIDE.json (`listing != source` from `KINDS.maker.json`). Consequence if an entry left
   `e.listedKinds` unbound: setting `inListed = true` for a `Listing::Source` kind skips `CountOverGap` and
   `CountAboveBound` under a kind-wide gap where the kernel refuses the document (refusal -> word); setting
   `inListed = false` for a non-source kind refuses a document under a kind-wide gap where the kernel admits it
   (word -> refusal). In the current table, `pgDeclaredRlsEntry` carries one zero-key count with `listedKinds` bound by
   `rfl` (`pgDeclaredRlsEntry_listedKinds_eq_rules`), and all sixteen other entries carry no count
   (`entries_counts_of_ne_rls`, profiles/ModelWordTable.lean).
2. `writer` and gap-kind flags: `c.asker ≠ r.row.emit`, `c.inKind ≠ r.row.emit`, and `g.kind ≠ c.asker`/`c.inKind` read
   only the handed `rules` and hand-typed `gaps`, so `DeclaredIn` does not hold `OnEmitted`, `IntoEmitted`,
   `OnGapKind`, or `IntoGapKind` (lookup.rs:730-745) for an evaluator-written kind that no row of `rules` emits or a
   gap kind omitted from hand-typed `gaps`. Consequence: the kernel's load refuses the vocabulary list while the model
   still runs and can decide a word.
3. `CountsOnce` compares rendered texts via `Fact.getV`, as `CopiesOnce` does, where `lookup.rs:997-999, 1027` compares
   values via `same_identity`.
4. Only zero-key counts (`key = []`) are modelled; any count with a non-empty key is refused by `Lookup.Carried`
   (profiles/RuleSetCopy.lean).

NOT ESTABLISHED HERE: that an evaluator's run agrees with `CountsOk` or `factsWordK`; that a `WordCount.inListed`
passed directly to `CountsOk` or `factsWordK` outside `Entry.listedKinds`/`CountLines.listed` equals `listing != source`
in `KINDS.maker.json`; and everything profiles/RuleSetCopy.lean, profiles/FactsWordCopies.lean and
profiles/RuleSetEmpty.lean name as not established. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## Zero-key count declarations -/

/-- A ZERO-KEY COUNT THE MODEL CARRIES: the asking kind, the count's name (an integer operand of the asking kind), the
counted kind (`inKind`), and whether `inKind` declares a non-source listing (`inListed`, corresponding to
`k.listing != Listing::Source` in `listed_withheld` at kernel/src/eval/lookup.rs:1205-1207). -/
structure WordCount where
  asker : String
  name : String
  inKind : String
  inListed : Bool
  deriving DecidableEq, Repr

/-- The zero-key counts of a list of lookups, in declared order: every other lookup (including any keyed count) is left
out. -/
def zeroCounts (ls : List Lookup) : List Count :=
  ls.filterMap fun
    | .count c => if c.key.isEmpty then some c else none
    | _ => none

/-- Whether a declaration's operand of a name may be a count's operand: the first operand of the declaration that bears
the name is of type integer, is no note, and declares no `copy_of` (kernel/src/eval/lookup.rs:747-751,
`CountOperand`); false where no operand bears the name. -/
def countOperand (k : KindDecl) (n : String) : Bool :=
  match k.operands.find? (fun o => o.name == n) with
  | some o => o.type == .integer && o.sort != .note && o.copy_of.isNone
  | none => false

/-- WHAT IS DECIDED OF A ZERO-KEY COUNT against the kinds' declarations, gap kinds and run (each kind read at its first
declaration): both `c.asker` and `c.inKind` are declared in `decls`, `c.name` is a count operand of `c.asker`
(`countOperand`) and none of the seven `reservedNames`, no row of `rules` emits `c.asker` or `c.inKind`, and no gap
kind in `gaps` is `c.asker` or `c.inKind` (matching kernel/src/eval/lookup.rs:601, 730-754 modulo non-emitted evaluator
kinds and omitted gap kinds). -/
def WordCount.DeclaredIn (decls : List KindDecl) (gaps : List GapKind) (rules : List EachRule) (c : WordCount) :
    Prop :=
  (match decls.find? (fun d => d.kind == c.asker), decls.find? (fun d => d.kind == c.inKind) with
    | some askDecl, some _ => countOperand askDecl c.name
    | _, _ => false) = true ∧
    c.name ∉ reservedNames ∧
    (∀ r ∈ rules, c.asker ≠ r.row.emit ∧ c.inKind ≠ r.row.emit) ∧
    (∀ g ∈ gaps, g.kind ≠ c.asker ∧ g.kind ≠ c.inKind)

/-- Whether a zero-key count is declared against the kinds, gaps and run is decided from them. -/
instance instDecidableWordCountDeclaredIn (decls : List KindDecl) (gaps : List GapKind) (rules : List EachRule)
    (c : WordCount) : Decidable (c.DeclaredIn decls gaps rules) :=
  inferInstanceAs (Decidable (
    (match decls.find? (fun d => d.kind == c.asker), decls.find? (fun d => d.kind == c.inKind) with
      | some askDecl, some _ => countOperand askDecl c.name
      | _, _ => false) = true ∧
      c.name ∉ reservedNames ∧
      (∀ r ∈ rules, c.asker ≠ r.row.emit ∧ c.inKind ≠ r.row.emit) ∧
      (∀ g ∈ gaps, g.kind ≠ c.asker ∧ g.kind ≠ c.inKind)))

/-! ## The document-refusal predicate for zero-key counts -/

/-- THE READ's REFUSAL OF TWO FACTS, for zero-key counts: for every count, of its asking kind and of its counted kind,
no two facts of the document read the same text on every identity operand of the kind (parallel to `CopiesOnce` and
kernel/src/eval/lookup.rs:1013-1032). Of a kind with no identity operand any two facts fail it. -/
def CountsOnce (decls : List KindDecl) (counts : List WordCount) (doc : List Fact) : Prop :=
  ∀ c ∈ counts, ∀ kind ∈ [c.asker, c.inKind], (doc.filter (fun f => f.kind == kind)).Pairwise
    (fun f g => ¬ ∀ o ∈ identityOf decls kind, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)

/-- Whether a document meets `CountsOnce` is decided from its terms. -/
instance instDecidableCountsOnce (decls : List KindDecl) (counts : List WordCount) (doc : List Fact) :
    Decidable (CountsOnce decls counts doc) :=
  inferInstanceAs (Decidable (∀ c ∈ counts, ∀ kind ∈ [c.asker, c.inKind],
    (doc.filter (fun f => f.kind == kind)).Pairwise
      (fun f g => ¬ ∀ o ∈ identityOf decls kind, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)))

/-- With no counts, `CountsOnce` holds of every document. -/
theorem CountsOnce_nil (decls : List KindDecl) (doc : List Fact) : CountsOnce decls [] doc :=
  fun _ hc => absurd hc List.not_mem_nil

/-- THE COUNT BOUND ON ONE ASKER FACT (kernel/src/eval/lookup.rs:1034-1047, 1359-1392, for `key = []`): where `f`
carries an integer `n` under `c.name`, `0 ≤ n` (whatever `f`'s status: `CountBelowZero`), and where `f` is known,
every fact of `c.inKind` in `doc` is known (`CountOverNotKnown`, tested before `if !withheld`) and unless
`c.inListed = true` with a kind-wide gap withholding `c.inKind`, no kind-wide gap withholds `c.inKind`
(`CountOverGap`) and `n` is at most the number of known facts of `c.inKind` (`CountAboveBound`). Null or absent
values under `c.name` are not refused. -/
def countFactBound (gaps : List GapKind) (doc : List Fact) (c : WordCount) (f : Fact) : Prop :=
  match f.value? c.name with
  | some (.int n) =>
    0 ≤ n ∧
      (f.status = .known →
        (∀ g ∈ doc, g.kind = c.inKind → g.status = .known) ∧
        (¬ (c.inListed = true ∧ withholding gaps c.inKind doc ≠ []) →
          withholding gaps c.inKind doc = [] ∧
            n ≤ Int.ofNat (doc.filter (fun g => g.kind == c.inKind && g.status == .known)).length))
  | _ => True

/-- Whether a fact meets `countFactBound` is decided by cases on its value under `c.name`. -/
instance instDecidableCountFactBound (gaps : List GapKind) (doc : List Fact) (c : WordCount) (f : Fact) :
    Decidable (countFactBound gaps doc c f) := by
  unfold countFactBound
  cases f.value? c.name with
  | none => exact isTrue trivial
  | some v =>
    cases v with
    | int n =>
      exact inferInstanceAs (Decidable (
        0 ≤ n ∧
          (f.status = .known →
            (∀ g ∈ doc, g.kind = c.inKind → g.status = .known) ∧
            (¬ (c.inListed = true ∧ withholding gaps c.inKind doc ≠ []) →
              withholding gaps c.inKind doc = [] ∧
                n ≤ Int.ofNat (doc.filter (fun g => g.kind == c.inKind && g.status == .known)).length))))
    | str _ => exact isTrue trivial
    | bool _ => exact isTrue trivial
    | null => exact isTrue trivial

/-- THE COUNT BOUNDS OVER A DOCUMENT: every fact of each count's asking kind meets `countFactBound`. -/
def CountBoundsOk (gaps : List GapKind) (counts : List WordCount) (doc : List Fact) : Prop :=
  ∀ c ∈ counts, ∀ f ∈ doc, f.kind = c.asker → countFactBound gaps doc c f

/-- Whether a document meets `CountBoundsOk` is decided from its terms. -/
instance instDecidableCountBoundsOk (gaps : List GapKind) (counts : List WordCount) (doc : List Fact) :
    Decidable (CountBoundsOk gaps counts doc) :=
  inferInstanceAs (Decidable (∀ c ∈ counts, ∀ f ∈ doc, f.kind = c.asker → countFactBound gaps doc c f))

/-- With no counts, `CountBoundsOk` holds of every document. -/
theorem CountBoundsOk_nil (gaps : List GapKind) (doc : List Fact) : CountBoundsOk gaps [] doc :=
  fun _ hc => absurd hc List.not_mem_nil

/-- THE FULL DOCUMENT CONDITION FOR ZERO-KEY COUNTS: `CountsOnce` and `CountBoundsOk`. -/
def CountsOk (decls : List KindDecl) (gaps : List GapKind) (counts : List WordCount) (doc : List Fact) : Prop :=
  CountsOnce decls counts doc ∧ CountBoundsOk gaps counts doc

/-- Whether a document meets `CountsOk` is decided from its terms. -/
instance instDecidableCountsOk (decls : List KindDecl) (gaps : List GapKind) (counts : List WordCount)
    (doc : List Fact) : Decidable (CountsOk decls gaps counts doc) :=
  inferInstanceAs (Decidable (CountsOnce decls counts doc ∧ CountBoundsOk gaps counts doc))

/-- With no counts, `CountsOk` holds of every document at every gap-kind list. -/
theorem CountsOk_nil (decls : List KindDecl) (gaps : List GapKind) (doc : List Fact) :
    CountsOk decls gaps [] doc :=
  ⟨CountsOnce_nil decls doc, CountBoundsOk_nil gaps doc⟩

/-! ## The check and word with zero-key counts -/

/-- THE CHECK WITH COPIES, EMPTY RELATIONS AND ZERO-KEY COUNTS: `checkRunFilledE` with `CountsOk` at the handed
`gaps` as one conjunct more. -/
def checkRunFilledK (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (withheld : List String) (written run : List Fact) : Bool :=
  checkRunFilledE rules members copies empties decls gaps cap withheld written run &&
    decide (CountsOk decls gaps counts written)

/-- AT NO COUNTS THE CHECK IS `checkRunFilledE`. -/
theorem checkRunFilledK_nil (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (withheld : List String)
    (written run : List Fact) :
    checkRunFilledK rules members copies empties [] decls gaps cap withheld written run =
      checkRunFilledE rules members copies empties decls gaps cap withheld written run := by
  unfold checkRunFilledK
  simp [CountsOk_nil]

/-- THE WIDENED WORD OF A FACTS FILE WITH COPIES, EMPTY RELATIONS AND ZERO-KEY COUNTS among the decided words handed
in: `wordOfRun` over `modelRunAtE`; none where the bytes give no written document, where `CopiesOnce` fails, or where
`CountsOk` fails at the handed `gaps`. -/
def factsWordK (rules : List EachRule) (members : List Member) (copies : List WordCopy) (empties : List EmptyDecl)
    (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray) (decided : List String) : Option String :=
  match writtenOfFacts? rules members decls factsBytes with
  | some written =>
    if CopiesOnce decls copies written ∧ CountsOk decls gaps counts written
    then some (wordOfRun kind req (modelRunAtE rules members copies empties gaps cap written) decided) else none
  | none => none

/-- AT NO COUNTS THE WIDENED WORD IS `factsWordE`. -/
theorem factsWordK_nil (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray) (decided : List String) :
    factsWordK rules members copies empties [] decls gaps cap kind req factsBytes decided =
      factsWordE rules members copies empties decls gaps cap kind req factsBytes decided := by
  unfold factsWordK factsWordE
  cases writtenOfFacts? rules members decls factsBytes with
  | none => rfl
  | some _ =>
    simp [CountsOk_nil]

/-- Where `factsWordK` gives a word, the bytes give a written document that meets `CopiesOnce` and `CountsOk`, and the
word is `wordOfRun` over `modelRunAtE`. -/
theorem factsWordK_some {rules : List EachRule} {members : List Member} {copies : List WordCopy}
    {empties : List EmptyDecl} {counts : List WordCount} {decls : List KindDecl} {gaps : List GapKind} {cap : Nat}
    {kind req : String} {factsBytes : ByteArray} {decided : List String} {w : String}
    (h : factsWordK rules members copies empties counts decls gaps cap kind req factsBytes decided = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members decls factsBytes = some written ∧
        CopiesOnce decls copies written ∧ CountsOk decls gaps counts written ∧
        w = wordOfRun kind req (modelRunAtE rules members copies empties gaps cap written) decided := by
  unfold factsWordK at h
  split at h
  · rename_i written hw
    split at h
    · rename_i hc
      exact ⟨written, hw, hc.1, hc.2, (Option.some.inj h).symm⟩
    · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- `factsWordK` answers a decided word or `neither`. -/
theorem factsWordK_words (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (factsBytes : ByteArray) (decided : List String) {v : String}
    (h : factsWordK rules members copies empties counts decls gaps cap kind req factsBytes decided = some v) :
    v ∈ decided ∨ v = "neither" := by
  obtain ⟨_, _, _, _, hv⟩ := factsWordK_some h
  by_cases hn : v = "neither"
  · exact Or.inr hn
  · exact Or.inl (answersFor_of_wordOfRun hv.symm hn).1

/-- THE SOUNDNESS OF THE WIDENED WORD WITH ZERO-KEY COUNTS: for every byte string whose word by `factsWordK` is a text
`w` other than `neither`, and every readable written document whose facts file the string is, `checkRunFilledK` holds
at the handed `gaps` for every cap and withheld list, `checkRunFilledE` holds for every gap-kind list, cap and
withheld list, `w` is a decided word, `modelRunAtE` answers the id with `w`, and it answers it with no other decided
word. -/
theorem factsWordK_word_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (decided : List String) (factsBytes : ByteArray) (w : String)
    (hword : factsWordK rules members copies empties counts decls gaps cap kind req factsBytes decided = some w)
    (hw : w ≠ "neither")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (cap' : Nat) (withheld' : List String),
        checkRunFilledK rules members copies empties counts decls gaps cap' withheld' written
          (modelRunE rules gaps members copies empties cap' withheld' written) = true) ∧
      (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
          checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
            (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      w ∈ decided ∧ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) w ∧
        ∀ v ∈ decided, v ≠ w →
          ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) v := by
  obtain ⟨own, hown, honce, hcounts, hdoc⟩ := factsWordK_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  have hE : ∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
      checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
        (modelRunE rules gaps' members copies empties cap' withheld' written) = true := by
    intro gaps' cap' withheld'
    obtain ⟨hvalid, hcond, _⟩ := (checkRunFilled_iff rules members decls gaps' cap' withheld' written
      (modelRun rules gaps' members cap' withheld' written)).mp (hcheck gaps' cap' withheld')
    unfold checkRunFilledE
    simp [hvalid, hcond, honce]
  refine ⟨fun cap' withheld' => ?_, hE, answersFor_of_wordOfRun hdoc.symm hw⟩
  unfold checkRunFilledK
  simp [hE gaps cap' withheld', hcounts]

/-- `factsWordK_word_sound` at `["holds", "fails"]` and `"holds"`. -/
theorem factsWordK_holds_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (factsBytes : ByteArray)
    (hword : factsWordK rules members copies empties counts decls gaps cap kind req factsBytes ["holds", "fails"] =
      some "holds")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (cap' : Nat) (withheld' : List String),
        checkRunFilledK rules members copies empties counts decls gaps cap' withheld' written
          (modelRunE rules gaps members copies empties cap' withheld' written) = true) ∧
      (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
          checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
            (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "holds" ∧
        ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "fails" := by
  obtain ⟨hK, hE, _, ha, hother⟩ := factsWordK_word_sound rules members copies empties counts decls gaps cap kind req
    ["holds", "fails"] factsBytes "holds" hword (by decide) written hreadable hfile
  exact ⟨hK, hE, ha, hother "fails" (by decide) (by decide)⟩

/-- `factsWordK_word_sound` at `["holds", "fails"]` and `"fails"`. -/
theorem factsWordK_fails_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (counts : List WordCount) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat)
    (kind req : String) (factsBytes : ByteArray)
    (hword : factsWordK rules members copies empties counts decls gaps cap kind req factsBytes ["holds", "fails"] =
      some "fails")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (cap' : Nat) (withheld' : List String),
        checkRunFilledK rules members copies empties counts decls gaps cap' withheld' written
          (modelRunE rules gaps members copies empties cap' withheld' written) = true) ∧
      (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
          checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
            (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "fails" ∧
        ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "holds" := by
  obtain ⟨hK, hE, _, ha, hother⟩ := factsWordK_word_sound rules members copies empties counts decls gaps cap kind req
    ["holds", "fails"] factsBytes "fails" hword (by decide) written hreadable hfile
  exact ⟨hK, hE, ha, hother "holds" (by decide) (by decide)⟩

end Assure.RuleSet
