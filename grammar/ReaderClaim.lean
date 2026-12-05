import grammar.ReaderSentences

/-! A CLAIM of a kind: a list of members, each a parameter (by index) and its values, holding only parameters a
sentence has a place for, each with one value or more. `Printable`, the decidable predicate "this claim can be
printed and read back"; `fill`, a sentence with its places filled; `print`, the first sentence of the claim's places
filled with its values; `ClaimEq`, the equality of two claims as the kernel will compare them.

What this file does NOT establish: that `print` gives the bytes the kernel's printer gives (words.rs, `print`); the
agreement run shows it, and no theorem says it. -/

namespace Assure.Reader

/-- A claim: members in order, each a parameter's index and its values in order. -/
abbrev Claim := List (Nat × List Bytes)

/-- An ASCII upper-case letter's lower-case byte; every other byte as it is. -/
def lowerByte (b : UInt8) : UInt8 := if 65 ≤ b.toNat ∧ b.toNat ≤ 90 then b + 32 else b

/-- A text case-folded: each ASCII upper-case letter made lower-case. -/
def fold (v : Bytes) : Bytes := v.map lowerByte

/-- The words of a text over a set of allowed bytes: its maximal runs of them, in order (`acc` the run so far,
backwards). -/
def wordsGo (adm : UInt8 → Bool) : Bytes → Bytes → List Bytes
  | acc, [] => if acc.isEmpty then [] else [acc.reverse]
  | acc, b :: r =>
    if adm b then wordsGo adm (b :: acc) r
    else if acc.isEmpty then wordsGo adm [] r else acc.reverse :: wordsGo adm [] r

/-- The words of a text: its maximal runs of the bytes `adm` allows. -/
def words (adm : UInt8 → Bool) (t : Bytes) : List Bytes := wordsGo adm [] t

/-- Whether a value is, case-folded, a word of the fixed text of some sentence of the kind (words of the runs the
pattern `p` allows). -/
def Kind.ownWord (k : Kind) (p : Pat) (v : Bytes) : Bool :=
  k.sentences.any fun s => s.fixed.any fun f => (words p.allows f).any fun w => fold w == fold v

/-- Whether a sentence's places are exactly the claim's parameters, in the kind's order. -/
def Kind.fits (k : Kind) (s : Sentence) (c : Claim) : Bool := s.places k.params.length == c.map Prod.fst

/-- THE PREDICATE "this claim can be printed and read back": each member holds one value or more, none twice, each
satisfying its parameter's pattern and none, case-folded, a word of the kind's fixed text; and a sentence of the
kind has exactly the claim's parameters as places (so the members stand in the kind's order). -/
def Printable (k : Kind) (c : Claim) : Prop :=
  (∀ m ∈ c, m.2 ≠ [] ∧ m.2.Nodup ∧ ∀ v ∈ m.2, (k.pat m.1).ok v = true ∧ k.ownWord (k.pat m.1) v = false) ∧
  ∃ s ∈ k.sentences, k.fits s c = true

/-- `Printable` is decided. -/
instance (k : Kind) (c : Claim) : Decidable (Printable k c) := by unfold Printable; infer_instance

/-- A place's values joined by the join text. -/
def joinVals : List Bytes → Bytes
  | [] => []
  | [v] => v
  | v :: w :: r => v ++ joinText ++ joinVals (w :: r)

/-- A part filled from a claim: a fixed text as it is, a place with its parameter's values joined. -/
def fillPart (c : Claim) : Part → Bytes
  | .text t => t
  | .place i => joinVals ((c.lookup i).getD [])

/-- Parts filled from a claim, one after another. -/
def fillParts (c : Claim) (ps : List Part) : Bytes := ps.flatMap (fillPart c)

/-- A sentence with each place filled with its parameter's values from the claim, joined by the join text. -/
def fill (s : Sentence) (c : Claim) : Bytes := fillParts c s.parts

/-- PRINT: for a printable claim, the first sentence of the kind whose places are exactly the claim's parameters,
filled from it; none for any other claim. -/
def print (k : Kind) (c : Claim) : Option Bytes :=
  if Printable k c then (k.sentences.find? fun s => k.fits s c).map fun s => fill s c else none

/-- Whether two lists of values hold the same values, as sets. -/
def sameSet (a b : List Bytes) : Bool := a.all (fun v => b.contains v) && b.all (fun v => a.contains v)

/-- Whether a claim holds a member of parameter `m.1` whose values are, as a set, `m.2`. -/
def memberIn (d : Claim) (m : Nat × List Bytes) : Bool := d.any fun m' => m'.1 == m.1 && sameSet m.2 m'.2

/-- THE EQUALITY of two claims as the kernel will compare them: each member of either stands in the other with the
same values as a set (so the same parameters are members, with equal sets of values). -/
def ClaimEq (c d : Claim) : Prop := c.all (memberIn d) = true ∧ d.all (memberIn c) = true

/-- `ClaimEq` is decided. -/
instance (c d : Claim) : Decidable (ClaimEq c d) := by unfold ClaimEq; infer_instance

/-- Filling parts one list after another is filling each list in turn. -/
theorem fillParts_append (c : Claim) (p q : List Part) :
    fillParts c (p ++ q) = fillParts c p ++ fillParts c q := by
  simp [fillParts]

/-- What `print` gives is a sentence of the kind with exactly the claim's places, filled from the claim. -/
theorem print_some (k : Kind) (c : Claim) (t : Bytes) (h : print k c = some t) :
    Printable k c ∧ ∃ s ∈ k.sentences, k.fits s c = true ∧ t = fill s c := by
  unfold print at h
  split at h
  · rename_i hp
    refine ⟨hp, ?_⟩
    cases hf : k.sentences.find? (fun s => k.fits s c) with
    | none => simp [hf] at h
    | some s =>
      simp only [hf, Option.map_some, Option.some.injEq] at h
      exact ⟨s, List.mem_of_find?_eq_some hf, by simpa using List.find?_some hf, h.symm⟩
  · simp at h

end Assure.Reader
