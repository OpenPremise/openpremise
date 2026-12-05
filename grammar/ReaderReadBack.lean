import grammar.ReaderClaim

/-! THE READ-BACK of a kind's own sentence: from a kind and a text's bytes, the claim the text states, or none. It
sets nothing aside: it takes every filling of every sentence of the kind that matches the text byte for byte (each
place's text split at the join text), keeps a filling only where the claim it gives is `Printable` and that same
sentence filled from it is the text, and gives the claim where every kept claim is, by `ClaimEq`, the first; else
none. So it is a list of successes, and the theorems WHOLE, its lemma and UNIQUE are read off that list.

What this file does NOT establish: ROUND TRIP (grammar/ReaderRoundTrip.lean), nor that `matchParts` finds every
filling (grammar/ReaderComplete.lean): WHOLE and UNIQUE do not rest on either. -/

namespace Assure.Reader

/-- Every way a text is cut in two, the first piece growing from the empty text to the whole. -/
def splits : Bytes → List (Bytes × Bytes)
  | [] => [([], [])]
  | b :: r => ([], b :: r) :: (splits r).map fun xy => (b :: xy.1, xy.2)

/-- Every way the parts match the whole text: each a list of each place's parameter and the text it holds. -/
def matchParts : List Part → Bytes → List (List (Nat × Bytes))
  | [], t => if t.isEmpty then [[]] else []
  | .text f :: ps, t => if f.isPrefixOf t then matchParts ps (t.drop f.length) else []
  | .place i :: ps, t => (splits t).flatMap fun xy => (matchParts ps xy.2).map fun g => (i, xy.1) :: g

/-- A place's text cut at each join text: `comma` where a comma was read and is held back, `acc` the value so far,
backwards. -/
def splitGo : Bool → Bytes → Bytes → List Bytes
  | false, acc, [] => [acc.reverse]
  | true, acc, [] => [(44 :: acc).reverse]
  | false, acc, b :: r => if b = 44 then splitGo true acc r else splitGo false (b :: acc) r
  | true, acc, b :: r =>
    if b = 32 then acc.reverse :: splitGo false [] r
    else if b = 44 then splitGo true (44 :: acc) r
    else splitGo false (b :: 44 :: acc) r

/-- A place's values: its text cut at each join text. -/
def splitJoin (seg : Bytes) : List Bytes := splitGo false [] seg

/-- The claim a filling gives: for each parameter of the kind, in its order, that has a place in the filling, the
member of its place's values. -/
def claimOf (k : Kind) (g : List (Nat × Bytes)) : Claim :=
  (List.range k.params.length).filterMap fun i => (g.lookup i).map fun seg => (i, splitJoin seg)

/-- Whether a claim a filling of sentence `s` gave COUNTS for the text `t`: it is printable, the sentence's places
are exactly its parameters, and the sentence filled from it is the text byte for byte. -/
def countsIn (k : Kind) (s : Sentence) (t : Bytes) (c : Claim) : Bool :=
  decide (Printable k c) && k.fits s c && fill s c == t

/-- The claims that count for a text: over every sentence of the kind in order, every filling that matches. -/
def readings (k : Kind) (t : Bytes) : List Claim :=
  k.sentences.flatMap fun s => ((matchParts s.parts t).map (claimOf k)).filter (countsIn k s t)

/-- THE READ-BACK: the first claim that counts, where every claim that counts is equal to it by `ClaimEq`; none where
no claim counts or two that count differ. -/
def readBack (k : Kind) (t : Bytes) : Option Claim :=
  match readings k t with
  | [] => none
  | c :: cs => if cs.all (fun d => decide (ClaimEq c d)) then some c else none

/-- `Parsed k t c`: the text `t` is read back to the claim `c`. -/
def Parsed (k : Kind) (t : Bytes) (c : Claim) : Prop := readBack k t = some c

/-- A claim that counts is printable, fits a sentence of the kind, and that sentence filled from it is the text. -/
theorem mem_readings (k : Kind) (t : Bytes) (c : Claim) (h : c ∈ readings k t) :
    Printable k c ∧ ∃ s ∈ k.sentences, k.fits s c = true ∧ t = fill s c := by
  simp only [readings, List.mem_flatMap, List.mem_filter, List.mem_map] at h
  obtain ⟨s, hs, _, hc⟩ := h
  simp only [countsIn, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hc
  exact ⟨hc.1.1, s, hs, hc.1.2, hc.2.symm⟩

/-- A claim the read-back gives is the first claim that counts. -/
theorem readBack_mem (k : Kind) (t : Bytes) (c : Claim) (h : readBack k t = some c) : c ∈ readings k t := by
  unfold readBack at h
  split at h
  · simp at h
  · rename_i c' cs hr
    split at h
    · simp only [Option.some.injEq] at h
      subst h
      simp [hr]
    · simp at h

/-- WHOLE: where the read-back of a text gives claim `c`, `c` is printable and the text is, byte for byte, a sentence
of the kind whose places are exactly `c`'s parameters, each filled with its values joined by the join text; were it
false, a shown "read as" could state a claim other than the one checked. -/
theorem readBack_whole (k : Kind) (t : Bytes) (c : Claim) (h : Parsed k t c) :
    Printable k c ∧ ∃ s ∈ k.sentences, k.fits s c = true ∧ t = fill s c :=
  mem_readings k t c (readBack_mem k t c h)

/-- A parameter among a claim's members has its member found by `lookup`. -/
theorem lookup_of_mem (c : Claim) (i : Nat) (h : i ∈ c.map Prod.fst) :
    ∃ vs, c.lookup i = some vs ∧ (i, vs) ∈ c := by
  induction c with
  | nil => simp at h
  | cons m c ih =>
    obtain ⟨j, ws⟩ := m
    by_cases hij : i = j
    · subst hij
      exact ⟨ws, by simp [List.lookup], by simp⟩
    · have h' : i ∈ c.map Prod.fst := by
        simp only [List.map_cons, List.mem_cons] at h
        rcases h with h | h
        · exact absurd h hij
        · exact h
      obtain ⟨vs, h1, h2⟩ := ih h'
      have hne : (i == j) = false := by simp [hij]
      exact ⟨vs, by simp [List.lookup, hne, h1], List.mem_cons_of_mem _ h2⟩

/-- A place of parameter `i` among a sentence's parts puts `i` among the sentence's places, where `i` is below the
count of parameters. -/
theorem mem_places (s : Sentence) (n i : Nat) (pre post : List Part) (hs : s.parts = pre ++ Part.place i :: post)
    (hi : i < n) : i ∈ s.places n := by
  simp only [Sentence.places, List.mem_filter, List.mem_range, Sentence.has, hs]
  refine ⟨hi, ?_⟩
  simp [List.any_append, Part.isPlace]

/-- THE LEMMA BETWEEN THE FIXED PARTS: where the read-back gives claim `c` from a kind the load allows, the text is a
sentence of the kind filled from `c`, and at each place of parameter `i` of that sentence, between the parts before
it and the parts after it, stands exactly `c`'s member of `i`, one value or more joined by the join text, each value
satisfying `i`'s pattern; were it false, the names an eye reads in that place could differ from the claim's values. -/
theorem readBack_between (k : Kind) (hk : Loadable k) (t : Bytes) (c : Claim) (h : Parsed k t c) :
    ∃ s ∈ k.sentences, t = fill s c ∧
      ∀ pre post i, s.parts = pre ++ Part.place i :: post →
        ∃ vs, (i, vs) ∈ c ∧ vs ≠ [] ∧ (∀ v ∈ vs, (k.pat i).ok v = true) ∧
          t = fillParts c pre ++ joinVals vs ++ fillParts c post := by
  obtain ⟨hp, s, hs, hfit, ht⟩ := readBack_whole k t c h
  refine ⟨s, hs, ht, ?_⟩
  intro pre post i hparts
  have hi : i < k.params.length := by
    apply (hk.2 s hs).1 i
    simp [hparts, Part.placeIdx]
  have hin : i ∈ c.map Prod.fst := by
    have hfit' : s.places k.params.length = c.map Prod.fst := by simpa [Kind.fits] using hfit
    rw [← hfit']
    exact mem_places s _ i pre post hparts hi
  obtain ⟨vs, hl, hm⟩ := lookup_of_mem c i hin
  have hmem := hp.1 (i, vs) hm
  refine ⟨vs, hm, hmem.1, fun v hv => (hmem.2.2 v hv).1, ?_⟩
  rw [ht, fill, hparts, fillParts_append]
  simp [fillParts, fillPart, hl, List.append_assoc]

/-- Each member of a claim stands in it with its own values. -/
theorem claimEq_refl (c : Claim) : ClaimEq c c := by
  have hm : ∀ m ∈ c, memberIn c m = true := by
    intro m hm
    simp only [memberIn, List.any_eq_true, Bool.and_eq_true, beq_iff_eq]
    exact ⟨m, hm, rfl, by simp [sameSet]⟩
  exact ⟨List.all_eq_true.2 hm, List.all_eq_true.2 hm⟩

/-- UNIQUE: where the read-back gives claim `c`, every claim that counts for the text, from any filling of any sentence
of the kind, is `ClaimEq` to `c` (the same parameters, the same values as sets), so one text states one claim; were
it false, one line could be read as two different claims. -/
theorem readBack_unique (k : Kind) (t : Bytes) (c : Claim) (h : Parsed k t c) :
    ∀ d ∈ readings k t, ClaimEq c d := by
  unfold Parsed readBack at h
  split at h
  · simp at h
  · rename_i c' cs hr
    split at h
    · rename_i hall
      simp only [Option.some.injEq] at h
      subst h
      intro d hd
      rw [hr, List.mem_cons] at hd
      rcases hd with rfl | hd
      · exact claimEq_refl _
      · have := List.all_eq_true.1 hall d hd
        simpa using this
    · simp at h

/-- UNIQUE's other half: where the read-back gives none, no claim counts for the text, or two that count differ. -/
theorem readBack_none (k : Kind) (t : Bytes) (h : readBack k t = none) :
    readings k t = [] ∨ ∃ c ∈ readings k t, ∃ d ∈ readings k t, ¬ ClaimEq c d := by
  unfold readBack at h
  split at h
  · rename_i hr
    exact Or.inl hr
  · rename_i c cs hr
    split at h
    · simp at h
    · rename_i hall
      right
      simp only [List.all_eq_true, decide_eq_true_eq] at hall
      have hex : ∃ d ∈ cs, ¬ ClaimEq c d := by
        refine Classical.byContradiction fun hno => hall fun x hx => Classical.byContradiction fun hx' => ?_
        exact hno ⟨x, hx, hx'⟩
      obtain ⟨d, hd, hne⟩ := hex
      exact ⟨c, by simp [hr], d, by simp [hr, hd], hne⟩

end Assure.Reader
