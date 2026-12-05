import grammar.ReaderReadBack

/-! THE PRINTED CLAIM COUNTS: for every kind and every printable claim, the claim is among the claims that count for
the text `print` gives (`print_counts`), so the read-back of a printed sentence is never `none` for want of a reading,
and where it gives a claim that claim is `ClaimEq` to the printed one (`print_readBack`). Built from three facts:
`splits` holds every cut of a text, `matchParts` finds the filling a sentence was filled with, and `splitJoin` cuts a
place's joined values back into those values.

What this file does NOT establish: that no OTHER filling of any sentence of the kind counts for the printed text
with another claim; grammar/ReaderRoundTrip.lean shows it for a kind that is `Clear` (`round_trip`). -/

namespace Assure.Reader

/-- Every cut of a text in two pieces is among its `splits`. -/
theorem mem_splits (x y : Bytes) : (x, y) ∈ splits (x ++ y) := by
  induction x with
  | nil =>
    cases y with
    | nil => simp [splits]
    | cons b r => simp [splits]
  | cons b x ih =>
    simp only [List.cons_append, splits, List.mem_cons, List.mem_map]
    exact Or.inr ⟨(x, y), ih, rfl⟩

/-- The filling a claim gives a list of parts: each place's parameter and its values joined. -/
def fillingOf (c : Claim) (ps : List Part) : List (Nat × Bytes) :=
  ps.flatMap fun p => match p with
    | .place i => [(i, joinVals ((c.lookup i).getD []))]
    | .text _ => []

/-- `matchParts` finds the filling the parts were filled with. -/
theorem fillingOf_mem (c : Claim) (ps : List Part) : fillingOf c ps ∈ matchParts ps (fillParts c ps) := by
  induction ps with
  | nil => simp [fillingOf, fillParts, matchParts]
  | cons p ps ih =>
    cases p with
    | text f =>
      simp only [fillParts, List.flatMap_cons, fillPart] at ih ⊢
      simp only [matchParts, List.drop_left]
      simpa [fillingOf] using ih
    | place i =>
      simp only [fillParts, List.flatMap_cons, fillPart] at ih ⊢
      simp only [matchParts, List.mem_flatMap, List.mem_map]
      refine ⟨(joinVals ((c.lookup i).getD []), List.flatMap (fillPart c) ps), mem_splits _ _, ?_⟩
      exact ⟨fillingOf c ps, by simpa [fillParts] using ih, by simp [fillingOf]⟩

/-- In the filling of a list of parts, a parameter's text is its values joined, where the parts hold its place. -/
theorem lookup_fillingOf (c : Claim) (i : Nat) (ps : List Part) :
    (fillingOf c ps).lookup i = if ps.any (Part.isPlace i) then some (joinVals ((c.lookup i).getD [])) else none := by
  induction ps with
  | nil => simp [fillingOf]
  | cons p ps ih =>
    cases p with
    | text f => simpa [fillingOf, Part.isPlace] using ih
    | place j =>
      by_cases hij : j = i
      · subst hij
        simp [fillingOf, Part.isPlace]
      · have hne : (i == j) = false := by simp; omega
        have hne' : (j == i) = false := by simp; omega
        simp only [fillingOf, List.flatMap_cons, List.cons_append, List.lookup, hne, List.any_cons,
          Part.isPlace, hne', Bool.false_or] at ih ⊢
        simpa [fillingOf] using ih

/-- Cutting a text that holds no comma, then more, carries the text into the value so far. -/
theorem splitGo_noComma (acc v r : Bytes) (hv : ∀ b ∈ v, b ≠ 44) :
    splitGo false acc (v ++ r) = splitGo false (v.reverse ++ acc) r := by
  induction v generalizing acc with
  | nil => simp
  | cons b v ih =>
    have hb : b ≠ 44 := hv b (by simp)
    simp only [List.cons_append, splitGo, hb, ite_false, List.reverse_cons, List.append_assoc]
    exact ih (b :: acc) (fun x hx => hv x (by simp [hx]))

/-- A place's joined values cut back at the join text are those values, where none is empty or holds a comma. -/
theorem splitJoin_joinVals (vs : List Bytes) (hne : vs ≠ []) (hv : ∀ v ∈ vs, ∀ b ∈ v, b ≠ 44) :
    splitJoin (joinVals vs) = vs := by
  have key : ∀ (vs : List Bytes), vs ≠ [] → (∀ v ∈ vs, ∀ b ∈ v, b ≠ 44) →
      splitGo false [] (joinVals vs) = vs := by
    intro vs
    induction vs with
    | nil => intro h; exact absurd rfl h
    | cons v rest ih =>
      intro _ hv'
      cases rest with
      | nil =>
        have := splitGo_noComma [] v [] (hv' v (by simp))
        simp only [List.append_nil] at this
        simp [joinVals, this, splitGo]
      | cons w r =>
        have h1 := splitGo_noComma [] v (joinText ++ joinVals (w :: r)) (hv' v (by simp))
        simp only [joinText, List.cons_append, List.nil_append, List.append_nil] at h1
        simp only [joinVals, joinText, List.cons_append, List.nil_append, List.append_assoc]
        rw [h1]
        simp only [splitGo, ite_true, List.reverse_reverse]
        rw [ih (by simp) (fun x hx => hv' x (by simp [hx]))]
  exact key vs hne hv

/-- A filter of a list, each kept item paired with `f`, is the list's `filterMap` of that pairing. -/
theorem filterMap_pair (l : List Nat) (p : Nat → Bool) (f : Nat → List Bytes) :
    l.filterMap (fun i => if p i then some (i, f i) else none) = (l.filter p).map fun i => (i, f i) := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    by_cases hp : p a
    · simp [hp, ih]
    · simp [hp, ih]

/-- A claim whose parameters stand once each is rebuilt from its parameters by `lookup`. -/
theorem rebuild (c : Claim) (h : (c.map Prod.fst).Nodup) :
    (c.map Prod.fst).map (fun i => (i, (c.lookup i).getD [])) = c := by
  induction c with
  | nil => rfl
  | cons m c ih =>
    obtain ⟨j, vs⟩ := m
    simp only [List.map_cons, List.nodup_cons] at h
    simp only [List.map_cons, List.lookup, beq_self_eq_true, Option.getD_some, List.cons.injEq, true_and]
    conv => rhs; rw [← ih h.2]
    apply List.map_congr_left
    intro i hi
    have hne : (i == j) = false := by
      simp only [beq_eq_false_iff_ne, ne_eq]
      intro hij
      subst hij
      exact h.1 hi
    simp [hne]

/-- The claim the filling of a printable claim's sentence gives is that claim. -/
theorem claimOf_fillingOf (k : Kind) (c : Claim) (s : Sentence) (hp : Printable k c) (hf : k.fits s c = true) :
    claimOf k (fillingOf c s.parts) = c := by
  have hfit : s.places k.params.length = c.map Prod.fst := by simpa [Kind.fits] using hf
  have hstep : ∀ i, ((fillingOf c s.parts).lookup i).map (fun seg => (i, splitJoin seg)) =
      if s.has i then some (i, splitJoin (joinVals ((c.lookup i).getD []))) else none := by
    intro i
    rw [lookup_fillingOf]
    unfold Sentence.has
    split <;> simp
  unfold claimOf
  simp only [hstep]
  rw [filterMap_pair]
  have hnd : (c.map Prod.fst).Nodup := by
    rw [← hfit]
    exact (List.nodup_range).filter _
  have hsame : ∀ i ∈ (List.range k.params.length).filter s.has,
      (i, splitJoin (joinVals ((c.lookup i).getD []))) = (i, (c.lookup i).getD []) := by
    intro i hi
    have hin : i ∈ c.map Prod.fst := by rw [← hfit]; exact hi
    obtain ⟨vs, hl, hm⟩ := lookup_of_mem c i hin
    have hmem := hp.1 (i, vs) hm
    rw [hl, Option.getD_some, splitJoin_joinVals vs hmem.1]
    intro v hv b hb h44
    subst h44
    exact (ok_safe _ v (hmem.2.2 v hv).1).2 44 hb (by simp [Barred])
  rw [List.map_congr_left hsame]
  have hplaces : (List.range k.params.length).filter s.has = c.map Prod.fst := hfit
  rw [hplaces, rebuild c hnd]

/-- THE PRINTED CLAIM COUNTS: for every kind and every claim `print` prints to `t`, the claim is among the claims
that count for `t`; were it false, a printed sentence could fail to be read back to its own claim. -/
theorem print_counts (k : Kind) (c : Claim) (t : Bytes) (h : print k c = some t) : c ∈ readings k t := by
  obtain ⟨hp, s, hs, hf, ht⟩ := print_some k c t h
  simp only [readings, List.mem_flatMap, List.mem_filter, List.mem_map]
  refine ⟨s, hs, ⟨fillingOf c s.parts, by rw [ht]; exact fillingOf_mem c s.parts, claimOf_fillingOf k c s hp hf⟩, ?_⟩
  simp [countsIn, hp, hf, ht]

/-- Where the read-back of a printed sentence gives a claim, that claim is `ClaimEq` to the printed one; were it
false, a printed claim could read back as another. -/
theorem print_readBack (k : Kind) (c d : Claim) (t : Bytes) (h : print k c = some t) (hd : Parsed k t d) :
    ClaimEq d c :=
  readBack_unique k t d hd c (print_counts k c t h)

/-- A FILLED SENTENCE COUNTS: for every kind, every sentence `s` of it and every printable claim `c` whose parameters
are exactly `s`'s places, `c` is among the claims that count for `s` filled from `c`; were it false, a sentence of the
kind filled from a claim, printed or not, could fail to read back to its own claim. -/
theorem fill_counts (k : Kind) (s : Sentence) (hs : s ∈ k.sentences) (c : Claim) (hp : Printable k c)
    (hf : k.fits s c = true) : c ∈ readings k (fill s c) := by
  simp only [readings, List.mem_flatMap, List.mem_filter, List.mem_map]
  refine ⟨s, hs, ⟨fillingOf c s.parts, fillingOf_mem c s.parts, claimOf_fillingOf k c s hp hf⟩, ?_⟩
  simp [countsIn, hp, hf]

/-- UNIQUE OVER EVERY PRINTABLE CLAIM: where the text `t` is read back to `c`, every printable claim `d` that fits a
sentence `s` of the kind with `s` filled from `d` equal to `t` is `ClaimEq` to `c`; were it false, a text could be the
sentence of a printable claim other than the one the reader gives. -/
theorem readBack_unique_printable (k : Kind) (t : Bytes) (c : Claim) (h : Parsed k t c) (d : Claim)
    (hp : Printable k d) (s : Sentence) (hs : s ∈ k.sentences) (hf : k.fits s d = true) (ht : fill s d = t) :
    ClaimEq c d := by
  subst ht
  exact readBack_unique k (fill s d) c h d (fill_counts k s hs d hp hf)

end Assure.Reader
