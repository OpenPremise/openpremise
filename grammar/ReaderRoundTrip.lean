import grammar.ReaderSegments

/-! ROUND TRIP (`round_trip`), over every kind the load holds that is `Clear`: the read-back of the sentence `print`
prints for a claim is that claim; and for every sentence of the kind (`fill_round_trip`). `Clear` is a decidable
condition on a kind's sentences, which `kinds-check` reports and the load does not refuse on (a kind that is not
`Clear` is loaded and read, since WHOLE, the lemma between the fixed parts and UNIQUE do not ask it): the same
pattern for every parameter; the kind's END (the longest text every sentence's last fixed part ends with) taken
off, each sentence's parts are separated (grammar/ReaderSegments.lean); and two sentences of one shape so taken are
one. Two claims that count for one text then fill one list of segments (`readings_eq`), so they are one claim.

What this file does NOT establish: that every sentences file a kernel takes is `Clear`; `kinds-check` reports it
for each kind. -/

namespace Assure.Reader

/-- The longest common end of two texts. -/
def commonEnd (a b : Bytes) : Bytes :=
  let rec go : Bytes → Bytes → Bytes
    | x :: xs, y :: ys => if x = y then x :: go xs ys else []
    | _, _ => []
  (go a.reverse b.reverse).reverse

/-- A sentence's last fixed text: its last part where that is a fixed text, else the empty text. -/
def Sentence.lastText (s : Sentence) : Bytes :=
  match s.parts.getLast? with
  | some (.text f) => f
  | _ => []

/-- THE KIND's END: the longest text every sentence of the kind ends with inside its last fixed part. -/
def Kind.endText (k : Kind) : Bytes :=
  match k.sentences with
  | [] => []
  | s :: ss => ss.foldl (fun e s' => commonEnd e s'.lastText) s.lastText

/-- A sentence's parts with the text `e` taken off the end of its last fixed part (the part dropped where nothing
of it is left); none where its last part is no fixed text ending in `e`. -/
def stripEnd (e : Bytes) (ps : List Part) : Option (List Part) :=
  if e = [] then some ps else
  match ps.getLast? with
  | some (.text f) =>
    if e.isSuffixOf f then
      some (ps.dropLast ++ (if f.length = e.length then [] else [.text (f.take (f.length - e.length))]))
    else none
  | _ => none

/-- A part with its parameter's index forgotten: the shape of a sentence. -/
def Part.shape : Part → Part
  | .text f => .text f
  | .place _ => .place 0

/-- Whether a text's first byte is one the run predicate refuses. -/
def headOffB (P : UInt8 → Bool) : Bytes → Bool
  | b :: _ => !P b
  | [] => false

/-- Whether a text's last byte is one the run predicate refuses. -/
def lastOffB (P : UInt8 → Bool) (f : Bytes) : Bool :=
  match f.getLast? with
  | some b => !P b
  | none => false

/-- Whether parts are SEPARATED over the run predicate `P` and the fixed words `fw`: texts and places alternate, each
text not empty with every word a fixed word, a text before a place ending and a text after a place beginning in a
refused byte, and a text between two places not the join text. -/
def shapeOK (P : UInt8 → Bool) (fw : Bytes → Bool) : List Part → Bool
  | [] => true
  | [.text f] => !f.isEmpty && (words P f).all fw
  | .text f :: rest@(.place _ :: _) => !f.isEmpty && (words P f).all fw && lastOffB P f && shapeOK P fw rest
  | .text _ :: .text _ :: _ => false
  | [.place _] => true
  | .place _ :: rest@(.text f :: r) => headOffB P f && (r.isEmpty || f != joinText) && shapeOK P fw rest
  | .place _ :: .place _ :: _ => false

/-- The parts the uniqueness argument reads of a sentence: its parts with the kind's end taken off. -/
def Kind.strip (k : Kind) (s : Sentence) : List Part := (stripEnd k.endText s.parts).getD s.parts

/-- THE KIND's CONDITION for ROUND TRIP, decided and reported by `kinds-check` (the load reads a kind that is not
`Clear` all the same): every parameter has the same pattern; every
sentence ends with the kind's end, and with it taken off its parts are separated (over the bytes that pattern
allows, every word of a fixed text a word of the kind's own fixed text); and two sentences of one shape, so taken,
are one. THE PATTERN IT IS DECIDED OVER is `k.pat 0`, the first parameter's. For a kind with no parameter the
pattern list is empty and `Kind.pat` gives the fallback past its end, so `Clear` of such a kind IS DECIDED OVER THE
FALLBACK, although no load assigns the fallback to a parameter; such a kind with two sentences may therefore be
reported not `Clear` by `kinds-check` although both sentences read back. No value is ever judged by the fallback,
since a kind with no parameter has no place. For a later unit: `Clear` of a concrete kind does not reduce by
`decide` (nor `decide +kernel`), since
`shapeOK` is compiled by well-founded recursion and is irreducible; the reviewer obtained `Clear` of the tree's SU-1
by a proof that unfolds `shapeOK` by `simp`, four cases, with no compiled decision procedure. -/
def Clear (k : Kind) : Prop :=
  (∀ q ∈ k.pats, q = k.pat 0) ∧
  (∀ s ∈ k.sentences, (stripEnd k.endText s.parts).isSome = true ∧
    shapeOK (k.pat 0).allows (k.ownWord (k.pat 0)) (k.strip s) = true) ∧
  ∀ s ∈ k.sentences, ∀ s' ∈ k.sentences, (k.strip s).map Part.shape = (k.strip s').map Part.shape →
    k.strip s = k.strip s'

/-- `Clear` is decided. -/
instance (k : Kind) : Decidable (Clear k) := by unfold Clear; infer_instance

/-- Taking the end off keeps the filled text but for that end. -/
theorem stripEnd_fill (e : Bytes) (ps qs : List Part) (c : Claim) (h : stripEnd e ps = some qs) :
    fillParts c ps = fillParts c qs ++ e := by
  unfold stripEnd at h
  by_cases he : e = []
  · simp [he] at h
    subst h
    simp [he]
  · simp only [he, ite_false] at h
    split at h
    · rename_i f hl
      split at h
      · rename_i hs
        simp only [Option.some.injEq] at h
        subst h
        obtain ⟨u, rfl⟩ := (List.isSuffixOf_iff_suffix.1 hs)
        obtain ⟨ys, rfl⟩ := List.getLast?_eq_some_iff.1 hl
        by_cases hu : u = []
        · subst hu
          simp [fillParts, fillPart]
        · simp [fillParts, fillPart, hu]
      · simp at h
    · simp at h

/-- Taking the end off keeps every place. -/
theorem stripEnd_place (e : Bytes) (ps qs : List Part) (h : stripEnd e ps = some qs) (i : Nat) :
    Part.place i ∈ qs ↔ Part.place i ∈ ps := by
  unfold stripEnd at h
  by_cases he : e = []
  · simp [he] at h
    subst h
    exact Iff.rfl
  · simp only [he, ite_false] at h
    split at h
    · rename_i f hl
      split at h
      · simp only [Option.some.injEq] at h
        subst h
        obtain ⟨ys, rfl⟩ := List.getLast?_eq_some_iff.1 hl
        split <;> simp
      · simp at h
    · simp at h

/-- A list of parts filled from a claim, as segments: each fixed text, and each place's values. -/
def segsOf (c : Claim) (ps : List Part) : List Seg :=
  ps.map fun p => match p with
    | .text f => .txt f
    | .place i => .vals ((c.lookup i).getD [])

/-- The segments' bytes are the parts filled. -/
theorem render_segsOf (c : Claim) (ps : List Part) : render (segsOf c ps) = fillParts c ps := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    cases p <;> simp_all [render, segsOf, fillParts, fillPart, Seg.render]

/-- A text whose last byte the decided check calls refused ends in a refused byte. -/
theorem lastOff_of (P : UInt8 → Bool) (f : Bytes) (h : lastOffB P f = true) : LastOff P f := by
  unfold lastOffB at h
  split at h
  · rename_i b hb
    obtain ⟨ys, rfl⟩ := List.getLast?_eq_some_iff.1 hb
    exact ⟨ys, b, rfl, by simpa using h⟩
  · simp at h

/-- A text whose first byte the decided check calls refused begins with a refused byte. -/
theorem headOff_of (P : UInt8 → Bool) (f : Bytes) (h : headOffB P f = true) : HeadOff P f := by
  cases f with
  | nil => simp [headOffB] at h
  | cons b r => exact ⟨b, r, rfl, by simpa [headOffB] using h⟩

/-- Separated parts, filled from a claim whose every place holds values, give separated segments. -/
theorem good_segsOf (P : UInt8 → Bool) (fw : Bytes → Bool) (c : Claim) :
    ∀ ps : List Part, shapeOK P fw ps = true →
      (∀ i, Part.place i ∈ ps → ValsOK P (fun w => fw w = true) ((c.lookup i).getD [])) →
      Good P (fun w => fw w = true) (segsOf c ps)
  | [], _, _ => .nil
  | [.text f], h, _ => by
    simp only [shapeOK, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, List.all_eq_true] at h
    exact .txtLast f ⟨h.1, h.2⟩
  | .text f :: .place i :: r, h, hv => by
    simp only [shapeOK, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, List.all_eq_true] at h
    have := good_segsOf P fw c (.place i :: r) h.2 (fun j hj => hv j (List.mem_cons_of_mem _ hj))
    exact .txtVals f _ _ ⟨h.1.1.1, h.1.1.2⟩ (lastOff_of P f h.1.2) this
  | .text _ :: .text _ :: _, h, _ => by simp [shapeOK] at h
  | [.place i], _, hv => .valsLast _ (hv i (by simp))
  | .place i :: .text f :: r, h, hv => by
    simp only [shapeOK, Bool.and_eq_true] at h
    have := good_segsOf P fw c (.text f :: r) h.2 (fun j hj => hv j (List.mem_cons_of_mem _ hj))
    refine .valsTxt _ f _ (hv i (by simp)) (headOff_of P f h.1.1) ?_ this
    rcases Bool.or_eq_true_iff.1 h.1.2 with h0 | h0
    · left
      simp at h0
      simp [h0]
    · right
      simpa using h0
  | .place _ :: .place _ :: _, h, _ => by simp [shapeOK] at h

/-- Equal segments come from parts of one shape. -/
theorem shape_of_segs (c d : Claim) : ∀ (ps qs : List Part), segsOf c ps = segsOf d qs →
    ps.map Part.shape = qs.map Part.shape
  | [], [], _ => rfl
  | [], _ :: _, h => by simp [segsOf] at h
  | _ :: _, [], h => by simp [segsOf] at h
  | p :: ps, q :: qs, h => by
    simp only [segsOf, List.map_cons, List.cons.injEq] at h
    have ih := shape_of_segs c d ps qs h.2
    cases p <;> cases q <;> simp_all [Part.shape]

/-- Equal segments of one list of parts give each place the same values from both claims. -/
theorem vals_of_segs (c d : Claim) : ∀ (ps : List Part), segsOf c ps = segsOf d ps →
    ∀ i, Part.place i ∈ ps → (c.lookup i).getD [] = (d.lookup i).getD []
  | [], _, _, hi => by simp at hi
  | p :: ps, h, i, hi => by
    simp only [segsOf, List.map_cons, List.cons.injEq] at h
    rcases List.mem_cons.1 hi with rfl | hi'
    · simpa using h.1
    · exact vals_of_segs c d ps h.2 i hi'

/-- The kind's pattern of a parameter of a kind the load and the condition hold is the first parameter's. -/
theorem pat_eq (k : Kind) (hc : Clear k) (i : Nat) (hi : i < k.pats.length) : k.pat i = k.pat 0 := by
  apply hc.1
  simp only [Kind.pat, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi, Option.getD_some]
  exact List.getElem_mem hi

/-- No pattern allows the comma. -/
theorem no_comma (p : Pat) : p.allows 44 = false := by
  cases h : p.allows 44
  · rfl
  · exact absurd (by simp [Barred]) (allows_clear p 44 h)

/-- No pattern allows the space. -/
theorem no_space (p : Pat) : p.allows 32 = false := by
  cases h : p.allows 32
  · rfl
  · exact absurd (by simp [Barred]) (allows_clear p 32 h)

/-- The segments of a counted claim's sentence, its end taken off, are separated, and fill to the text less the
kind's end. -/
theorem counted_good (k : Kind) (hk : Loadable k) (hc : Clear k) (c : Claim) (s : Sentence) (hs : s ∈ k.sentences)
    (hp : Printable k c) (hf : k.fits s c = true) :
    Good (k.pat 0).allows (fun w => k.ownWord (k.pat 0) w = true) (segsOf c (k.strip s)) ∧
      fill s c = render (segsOf c (k.strip s)) ++ k.endText := by
  obtain ⟨hsome, hshape⟩ := hc.2.1 s hs
  obtain ⟨qs, hq⟩ := Option.isSome_iff_exists.1 hsome
  have hstrip : k.strip s = qs := by simp [Kind.strip, hq]
  rw [hstrip] at hshape ⊢
  refine ⟨good_segsOf _ _ c qs hshape ?_, by rw [render_segsOf, fill, stripEnd_fill _ _ _ c hq]⟩
  intro i hi
  have hi' : Part.place i ∈ s.parts := (stripEnd_place _ _ _ hq i).1 hi
  have hlt : i < k.params.length := (hk.2 s hs).1 i (List.mem_flatMap.2 ⟨_, hi', by simp [Part.placeIdx]⟩)
  have hin : i ∈ c.map Prod.fst := by
    have hfit : s.places k.params.length = c.map Prod.fst := by simpa [Kind.fits] using hf
    rw [← hfit]
    simp only [Sentence.places, List.mem_filter, List.mem_range, Sentence.has, List.any_eq_true]
    exact ⟨hlt, _, hi', by simp [Part.isPlace]⟩
  obtain ⟨vs, hl, hm⟩ := lookup_of_mem c i hin
  have hmem := hp.1 (i, vs) hm
  have hpat : k.pat i = k.pat 0 := pat_eq k hc i (by rw [hk.1]; exact hlt)
  rw [hl, Option.getD_some]
  refine ⟨hmem.1, fun v hv => ?_⟩
  have hok := hmem.2.2 v hv
  simp only at hok
  rw [hpat] at hok
  obtain ⟨hne, hall⟩ := ok_allows _ v hok.1
  exact ⟨hne, hall, by simp [hok.2]⟩

/-- A claim's parameters, where it fits a sentence, are that sentence's places; and the claim is rebuilt from them. -/
theorem claim_rebuilt (k : Kind) (c : Claim) (s : Sentence) (hf : k.fits s c = true) :
    (s.places k.params.length).map (fun i => (i, (c.lookup i).getD [])) = c := by
  have hfit : s.places k.params.length = c.map Prod.fst := by simpa [Kind.fits] using hf
  rw [hfit]
  apply rebuild
  rw [← hfit]
  exact (List.nodup_range).filter _

/-- Two sentences whose parts, the end taken off, are the same have the same places. -/
theorem places_eq (k : Kind) (hc : Clear k) (s s' : Sentence) (hs : s ∈ k.sentences) (hs' : s' ∈ k.sentences)
    (h : k.strip s = k.strip s') (n : Nat) : s.places n = s'.places n := by
  obtain ⟨q1, h1⟩ := Option.isSome_iff_exists.1 (hc.2.1 s hs).1
  obtain ⟨q2, h2⟩ := Option.isSome_iff_exists.1 (hc.2.1 s' hs').1
  have e1 : k.strip s = q1 := by simp [Kind.strip, h1]
  have e2 : k.strip s' = q2 := by simp [Kind.strip, h2]
  have hq : q1 = q2 := by rw [← e1, ← e2, h]
  subst hq
  have hhas : ∀ i, s.has i = s'.has i := by
    intro i
    have a := stripEnd_place _ _ _ h1 i
    have b := stripEnd_place _ _ _ h2 i
    have hiff : Part.place i ∈ s.parts ↔ Part.place i ∈ s'.parts := a.symm.trans b
    have hx : ∀ (t : Sentence), t.has i = true ↔ Part.place i ∈ t.parts := by
      intro t
      simp only [Sentence.has, List.any_eq_true]
      constructor
      · rintro ⟨p, hp, hpi⟩
        cases p with
        | text _ => simp [Part.isPlace] at hpi
        | place j =>
          simp [Part.isPlace] at hpi
          subst hpi
          exact hp
      · intro hm
        exact ⟨_, hm, by simp [Part.isPlace]⟩
    by_cases hm : Part.place i ∈ s.parts
    · rw [(hx s).2 hm, (hx s').2 (hiff.1 hm)]
    · have h5 : s.has i = false := by
        cases h : s.has i
        · rfl
        · exact absurd ((hx s).1 h) hm
      have h6 : s'.has i = false := by
        cases h : s'.has i
        · rfl
        · exact absurd (hiff.2 ((hx s').1 h)) hm
      rw [h5, h6]
  simp only [Sentence.places]
  congr 1
  funext i
  exact hhas i

/-- ONE TEXT, ONE COUNTED CLAIM: for a kind the load holds and that is `Clear`, two claims that count for one text
are the same claim. -/
theorem readings_eq (k : Kind) (hk : Loadable k) (hc : Clear k) (t : Bytes) (c d : Claim)
    (hcm : c ∈ readings k t) (hdm : d ∈ readings k t) : c = d := by
  obtain ⟨hpc, s, hs, hfc, htc⟩ := mem_readings k t c hcm
  obtain ⟨hpd, s', hs', hfd, htd⟩ := mem_readings k t d hdm
  obtain ⟨g1, f1⟩ := counted_good k hk hc c s hs hpc hfc
  obtain ⟨g2, f2⟩ := counted_good k hk hc d s' hs' hpd hfd
  have hr : render (segsOf c (k.strip s)) = render (segsOf d (k.strip s')) := by
    have := htc.symm.trans htd
    rw [f1, f2] at this
    exact List.append_cancel_right this
  have hseg := render_inj _ _ (no_comma _) (no_space _) _ _ g1 g2 hr
  have hshape := shape_of_segs c d _ _ hseg
  have hss := hc.2.2 s hs s' hs' hshape
  rw [← hss] at hseg
  have hv := vals_of_segs c d _ hseg
  have hpl := places_eq k hc s s' hs hs' hss k.params.length
  rw [← claim_rebuilt k c s hfc, ← claim_rebuilt k d s' hfd, ← hpl]
  apply List.map_congr_left
  intro i hi
  have hplace : Part.place i ∈ k.strip s := by
    obtain ⟨q1, h1⟩ := Option.isSome_iff_exists.1 (hc.2.1 s hs).1
    have e1 : k.strip s = q1 := by simp [Kind.strip, h1]
    rw [e1, stripEnd_place _ _ _ h1 i]
    simp only [Sentence.places, List.mem_filter, Sentence.has, List.any_eq_true] at hi
    obtain ⟨_, p, hp, hpi⟩ := hi
    cases p with
    | text _ => simp [Part.isPlace] at hpi
    | place j =>
      simp [Part.isPlace] at hpi
      subst hpi
      exact hp
  rw [hv i hplace]

/-- ROUND TRIP: for every kind the load holds that is `Clear`, and every claim `print` prints, the read-back of the
printed sentence is that claim; were it false, a sentence the kernel printed could read back as no claim or as
another claim. -/
theorem round_trip (k : Kind) (hk : Loadable k) (hc : Clear k) (c : Claim) (t : Bytes) (h : print k c = some t) :
    readBack k t = some c := by
  have hcm := print_counts k c t h
  unfold readBack
  split
  · rename_i hr
    rw [hr] at hcm
    simp at hcm
  · rename_i c' cs hr
    have hc' : c' = c := readings_eq k hk hc t c' c (by rw [hr]; simp) hcm
    subst hc'
    have hall : cs.all (fun d => decide (ClaimEq c' d)) = true := by
      rw [List.all_eq_true]
      intro d hd
      have := readings_eq k hk hc t c' d (by rw [hr]; simp) (by rw [hr]; simp [hd])
      subst this
      simpa using claimEq_refl c'
    simp [hall]

/-- ROUND TRIP FOR EVERY SENTENCE: for every kind the load holds that is `Clear`, every sentence `s` of it and every
printable claim `c` whose parameters are exactly `s`'s places, the read-back of `s` filled from `c` is `c`; were it
false, a sentence of the kind other than the one `print` picks, filled from a claim, could read back as no claim or
as another claim. -/
theorem fill_round_trip (k : Kind) (hk : Loadable k) (hc : Clear k) (s : Sentence) (hs : s ∈ k.sentences)
    (c : Claim) (hp : Printable k c) (hf : k.fits s c = true) : readBack k (fill s c) = some c := by
  have hcm := fill_counts k s hs c hp hf
  unfold readBack
  split
  · rename_i hr
    rw [hr] at hcm
    simp at hcm
  · rename_i c' cs hr
    have hc' : c' = c := readings_eq k hk hc (fill s c) c' c (by rw [hr]; simp) hcm
    subst hc'
    have hall : cs.all (fun d => decide (ClaimEq c' d)) = true := by
      rw [List.all_eq_true]
      intro d hd
      have := readings_eq k hk hc (fill s c') c' d (by rw [hr]; simp) (by rw [hr]; simp [hd])
      subst this
      simpa using claimEq_refl c'
    simp [hall]

end Assure.Reader
