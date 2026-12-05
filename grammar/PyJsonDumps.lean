import grammar.PyJson

/-! The dumps half of M-PY-JSON: on the K1 value domain, CPython 3.14.8's
`json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')` (the model `dumps`) is
K1's `canonical`, byte for byte. -/

namespace Assure.PyJson

open Assure.K1Json

/-! ### Key order: Python's str `<` on code points is Lean's `String` `<` -/

theorem char_lt_iff (a b : Char) : a.toNat < b.toNat ↔ a < b := Iff.rfl

theorem char_le_iff (a b : Char) : a.toNat ≤ b.toNat ↔ a ≤ b := Iff.rfl

theorem map_toNat_lt (l₁ l₂ : List Char) : l₁.map Char.toNat < l₂.map Char.toNat ↔ l₁ < l₂ := by
  induction l₁ generalizing l₂ with
  | nil => cases l₂ <;> simp
  | cons a l₁ ih =>
    cases l₂ with
    | nil => simp
    | cons b l₂ =>
      simp only [List.map_cons, List.cons_lt_cons_iff, ih, Char.toNat_inj, char_lt_iff]

theorem pyText_lt (a b : String) : pyText a < pyText b ↔ a < b := map_toNat_lt a.toList b.toList

/-! ### Strings: `write_escaped_unicode` is json.rs's `escChar` -/

/-- `hexDigit` and `hexD` agree on a hex digit. A bounded lemma: sixteen closed cases, each by `rfl`. -/
theorem hexDigit_toNat (n : Nat) (hn : n < 16) : (hexDigit n).toNat = hexD n := by
  match n, hn with
  | 0, _ => rfl | 1, _ => rfl | 2, _ => rfl | 3, _ => rfl | 4, _ => rfl | 5, _ => rfl | 6, _ => rfl
  | 7, _ => rfl | 8, _ => rfl | 9, _ => rfl | 10, _ => rfl | 11, _ => rfl | 12, _ => rfl | 13, _ => rfl
  | 14, _ => rfl | 15, _ => rfl
  | n + 16, h => omega

theorem pyEsc_toNat (c : Char) : pyEsc c.toNat = (escChar c).map Char.toNat := by
  have h16 : c.toNat < 0x20 → c.toNat / 16 < 16 := fun h => by omega
  simp only [escChar, pyEsc, ← Char.toNat_inj]
  have e1 : '"'.toNat = 34 := rfl
  have e2 : '\\'.toNat = 92 := rfl
  have e3 : '\n'.toNat = 10 := rfl
  have e4 : '\r'.toNat = 13 := rfl
  have e5 : '\t'.toNat = 9 := rfl
  have e6 : '\x08'.toNat = 8 := rfl
  have e7 : '\x0c'.toNat = 12 := rfl
  rw [e1, e2, e3, e4, e5, e6, e7]
  by_cases h1 : c.toNat = 34; · simp [h1]
  by_cases h2 : c.toNat = 92; · simp [h2]
  by_cases h3 : c.toNat = 10; · simp [h3]
  by_cases h4 : c.toNat = 13; · simp [h4]
  by_cases h5 : c.toNat = 9; · simp [h5]
  by_cases h6 : c.toNat = 8; · simp [h6]
  by_cases h7 : c.toNat = 12; · simp [h7]
  by_cases h8 : c.toNat < 32
  · simp [h1, h2, h3, h4, h5, h6, h7, h8, hexDigit_toNat _ (h16 h8), hexDigit_toNat _ (Nat.mod_lt _ (by decide))]
  · simp [h1, h2, h3, h4, h5, h6, h7, h8]

theorem pyEncStr_pyText (s : String) : pyEncStr (pyText s) = (writeStr s).map Char.toNat := by
  simp only [pyEncStr, pyText, writeStr, List.map_cons, List.map_append, List.flatMap_map, List.map_flatMap]
  simp [pyEsc_toNat]

/-! ### Integers: `int.__repr__` of `int(text)` is the text -/

/-- `Nat.digitChar` on a decimal digit. A bounded lemma: ten closed cases, each by `rfl`. -/
theorem digitChar_toNat (d : Nat) (hd : d < 10) : (Nat.digitChar d).toNat = 48 + d := by
  match d, hd with
  | 0, _ => rfl | 1, _ => rfl | 2, _ => rfl | 3, _ => rfl | 4, _ => rfl | 5, _ => rfl | 6, _ => rfl
  | 7, _ => rfl | 8, _ => rfl | 9, _ => rfl
  | n + 10, h => omega

theorem digitsVal_snoc (l : List Nat) (d : Nat) : digitsVal (l ++ [d]) = digitsVal l * 10 + (d - 0x30) := by
  simp [digitsVal, List.foldl_append]

theorem digit_char (x : Char) (hx : isDigit x = true) :
    x.toNat - 0x30 < 10 ∧ Nat.digitChar (x.toNat - 0x30) = x := by
  simp only [isDigit, decide_eq_true_eq] at hx
  have h1 : 48 ≤ x.toNat := (char_le_iff '0' x).mpr hx.1
  have h2 : x.toNat ≤ 57 := (char_le_iff x '9').mpr hx.2
  refine ⟨by omega, ?_⟩
  apply Char.toNat_inj.mp
  rw [digitChar_toNat _ (by omega)]
  omega

/-- One more digit: `toDigits` of `10 * n + d` is `toDigits n` then the digit, for `n > 0`. -/
theorem toDigits_snoc (c : Char) (hc1 : '1' ≤ c) (p : List Char) (t : List Char) (hpt : p = c :: t)
    (hp : Nat.toDigits 10 (digitsVal (p.map Char.toNat)) = p) (x : Char) (hx : isDigit x = true) :
    Nat.toDigits 10 (digitsVal ((p ++ [x]).map Char.toNat)) = p ++ [x] := by
  obtain ⟨hlt, heq⟩ := digit_char x hx
  rw [List.map_append, List.map_cons, List.map_nil, digitsVal_snoc]
  have hpos : 0 < digitsVal (p.map Char.toNat) := by
    apply Nat.pos_of_ne_zero
    intro h0
    rw [h0, Nat.toDigits_zero, hpt] at hp
    have : c = '0' := (List.cons.inj hp).1.symm
    subst this
    exact absurd hc1 (by decide)
  rw [Nat.mul_comm, ← Nat.toDigits_append_toDigits (by decide) hpos hlt, hp, Nat.toDigits_of_lt_base hlt, heq]

theorem toDigits_digitsVal_gen (c : Char) (hc1 : '1' ≤ c) :
    ∀ ds : List Char, (∀ x ∈ ds, isDigit x = true) → ∀ t : List Char,
      Nat.toDigits 10 (digitsVal ((c :: t).map Char.toNat)) = c :: t →
      Nat.toDigits 10 (digitsVal ((c :: t ++ ds).map Char.toNat)) = c :: t ++ ds := by
  intro ds
  induction ds with
  | nil => intro _ t h; simpa using h
  | cons x ds ih =>
    intro hds t h
    have h1 := toDigits_snoc c hc1 (c :: t) t rfl h x (hds x (by simp))
    have h2 := ih (fun y hy => hds y (by simp [hy])) (t ++ [x]) (by simpa using h1)
    simpa using h2

/-- `int(text)`'s value printed back by `Nat.toDigits`: the text, for `[1-9][0-9]*`. -/
theorem toDigits_digitsVal (c : Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9') :
    ∀ ds : List Char, (∀ x ∈ ds, isDigit x = true) →
      Nat.toDigits 10 (digitsVal ((c :: ds).map Char.toNat)) = c :: ds := by
  intro ds hds
  have hc : isDigit c = true := by
    simp only [isDigit, decide_eq_true_eq]
    exact ⟨Char.le_trans (by decide) hc1, hc9⟩
  obtain ⟨hlt, heq⟩ := digit_char c hc
  have h0 : Nat.toDigits 10 (digitsVal ([c].map Char.toNat)) = [c] := by
    simp only [List.map_cons, List.map_nil, digitsVal, List.foldl_cons, List.foldl_nil, Nat.zero_mul,
      Nat.zero_add]
    rw [Nat.toDigits_of_lt_base hlt, heq]
  simpa using toDigits_digitsVal_gen c hc1 ds hds [] (by simpa using h0)

theorem toString_int (n : Int) : toString n = n.repr := rfl

theorem intRepr_intOfText (s : String) (hs : IntText s) : intRepr (intOfText s) = .ok (s.toList.map Char.toNat) := by
  rcases hs with h0 | ⟨neg, c, ds, hsl, hc1, hc9, hds, hlen⟩
  all_goals try simp only [maxIntDigits] at hlen
  · simp only [intOfText, h0, intRepr, toString_int]
    rfl
  · have hval := toDigits_digitsVal c hc1 hc9 ds hds
    have hc45 : c.toNat ≠ 0x2D := by
      intro h
      have : c.toNat ≥ 49 := (char_le_iff '1' c).mpr hc1
      omega
    have hlenD : (Nat.toDigits 10 (digitsVal ((c :: ds).map Char.toNat))).length ≤ 4300 := by
      rw [hval]; simp; omega
    cases neg with
    | false =>
      simp only [Bool.false_eq_true, ite_false, List.nil_append] at hsl
      have hm : intOfText s = (digitsVal ((c :: ds).map Char.toNat) : Int) := by
        simp only [intOfText, hsl, List.map_cons]
        split
        · next h => simp at h; exact absurd h.1 hc45
        · rfl
      rw [hm]
      simp only [intRepr, toString_int, Int.repr_eq_ite, Int.natAbs_natCast, Int.toNat_natCast]
      simp only [Int.natCast_nonneg, ite_true]
      rw [show (toString (digitsVal ((c :: ds).map Char.toNat))).length =
        (Nat.toDigits 10 (digitsVal ((c :: ds).map Char.toNat))).length by
          rw [← String.length_toList]; exact congrArg List.length (Nat.toList_repr)]
      rw [ite_eq_right (by omega), Nat.toList_repr, hval, hsl]
    | true =>
      simp only [ite_true, List.cons_append, List.nil_append] at hsl
      have hm : intOfText s = -(digitsVal ((c :: ds).map Char.toNat) : Int) := by
        simp only [intOfText, hsl, List.map_cons]
        rfl
      rw [hm]
      have hpos : 0 < digitsVal ((c :: ds).map Char.toNat) := by
        apply Nat.pos_of_ne_zero
        intro h0
        rw [h0, Nat.toDigits_zero] at hval
        have : c = '0' := (List.cons.inj hval).1.symm
        subst this
        exact absurd hc1 (by decide)
      simp only [intRepr, toString_int, Int.repr_eq_ite, Int.natAbs_neg, Int.natAbs_natCast, Int.neg_neg,
        Int.toNat_natCast]
      rw [show (toString (digitsVal ((c :: ds).map Char.toNat))).length =
        (Nat.toDigits 10 (digitsVal ((c :: ds).map Char.toNat))).length by
          rw [← String.length_toList]; exact congrArg List.length (Nat.toList_repr)]
      rw [ite_eq_right (by omega), ite_eq_right (by omega)]
      simp only [List.map_cons] at hval
      simp [Nat.toList_repr, hsl, hval]

/-! ### Sorting: `sort_keys` leaves a K1 value in key order as it is -/

theorem embedObj_eq (m : List (String × Value)) : embedObj m = m.map (fun p => (pyText p.1, embed p.2)) := by
  induction m with
  | nil => rfl
  | cons p m ih => obtain ⟨k, x⟩ := p; simp [embedObj, ih]

theorem embedList_eq (a : List Value) : embedList a = a.map embed := by
  induction a with
  | nil => rfl
  | cons x a ih => simp [embedList, ih]

theorem psortList_eq (a : List PyValue) : psortList a = a.map psort := by
  induction a with
  | nil => rfl
  | cons x a ih => simp [psortList, ih]

theorem psortObj_eq (m : List (List Nat × PyValue)) : psortObj m = m.map (fun p => (p.1, psort p.2)) := by
  induction m with
  | nil => rfl
  | cons p m ih => obtain ⟨k, x⟩ := p; simp [psortObj, ih]

theorem psort_embed (v : Value) (h : KeysSorted v) : psort (embed v) = embed v := by
  induction h with
  | null => rfl
  | bool b => rfl
  | int s => rfl
  | str s => rfl
  | arr a _ ih =>
    simp only [embed, psort, embedList_eq, psortList_eq, List.map_map]
    congr 1
    exact List.map_congr_left (fun x hx => ih x hx)
  | obj m _ hp ih =>
    simp only [embed, psort, embedObj_eq, psortObj_eq, List.map_map]
    have hm : List.map ((fun p => (p.1, psort p.2)) ∘ fun p => (pyText p.1, embed p.2)) m =
        m.map (fun p => (pyText p.1, embed p.2)) :=
      List.map_congr_left (fun p hp' => by simp [ih p hp'])
    rw [hm]
    congr 1
    apply List.mergeSort_of_pairwise
    rw [List.pairwise_map]
    refine hp.imp (fun {a b} hab => ?_)
    simp only [pyKeyLe, decide_eq_true_eq]
    rw [pyText_lt]
    exact hab

/-! ### Writing: the encoder writes json.rs's characters -/

theorem pdump_embed (k : Nat) (v : Value) (h : Readable k v) : pdump (embed v) = .ok ((write v).map Char.toNat) := by
  induction h with
  | null => rfl
  | bool k b => cases b <;> rfl
  | int k s hs => simp only [embed, pdump, write]; exact intRepr_intOfText s hs
  | str k s => simp only [embed, pdump, write]; rw [pyEncStr_pyText]
  | arr k a _ ih =>
    have hel : ∀ b : List Value, (∀ x ∈ b, x ∈ a) →
        pdumpElems (embedList b) = .ok ((writeElems b).map Char.toNat) ∧
        pdumpElemsRest (embedList b) = .ok ((writeElemsRest b).map Char.toNat) := by
      intro b
      induction b with
      | nil => intro _; exact ⟨rfl, rfl⟩
      | cons x b ihb =>
        intro hb
        have hx := ih x (hb x (by simp))
        have hr := (ihb (fun y hy => hb y (by simp [hy]))).2
        simp only [embedList, pdumpElems, pdumpElemsRest, writeElems, writeElemsRest, hx, hr]
        simp
    simp only [embed, pdump, write, (hel a (fun x hx => hx)).1]
    simp
  | obj k m _ _ ih =>
    have hen : ∀ b : List (String × Value), (∀ p ∈ b, p ∈ m) →
        pdumpItems (embedObj b) = .ok ((writeEntries b).map Char.toNat) ∧
        pdumpItemsRest (embedObj b) = .ok ((writeEntriesRest b).map Char.toNat) := by
      intro b
      induction b with
      | nil => intro _; exact ⟨rfl, rfl⟩
      | cons p b ihb =>
        intro hb
        obtain ⟨key, x⟩ := p
        have hx := ih (key, x) (hb _ (by simp))
        have hr := (ihb (fun y hy => hb y (by simp [hy]))).2
        simp only at hx
        simp only [embedObj, pdumpItems, pdumpItemsRest, writeEntries, writeEntriesRest, hx, hr,
          pyEncStr_pyText]
        simp
    simp only [embed, pdump, write, (hen m (fun p hp => hp)).1]
    simp

theorem encodeUtf8_chars (cs : List Char) : encodeUtf8 (cs.map Char.toNat) = .ok (toBytes cs) := by
  have hall : (cs.map Char.toNat).all (fun c => decide (c < 0x110000 ∧ (c < 0xD800 ∨ 0xDFFF < c))) = true := by
    simp only [List.all_map, List.all_eq_true, Function.comp, decide_eq_true_eq]
    intro c _
    have hv := c.valid
    simp only [Char.toNat]
    rcases hv with h | h
    · exact ⟨by omega, Or.inl h⟩
    · exact ⟨by omega, Or.inr (by omega)⟩
  simp only [encodeUtf8, hall, ite_true, List.map_map]
  have hid : (Char.ofNat ∘ Char.toNat) = id := funext Char.ofNat_toNat
  rw [hid, List.map_id]
  rfl

/-- **`dumps_canonical`: on the K1 value domain, CPython 3.14.8's
`json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')` is json.rs's
`canonical`, byte for byte.** -/
theorem dumps_canonical (v : Value) (h : Domain v) : dumps (embed v) = .ok (canonical v) := by
  simp only [dumps, psort_embed v h.2, pdump_embed maxDepth v h.1, canonical, sortRec_id v h.2]
  exact encodeUtf8_chars (write v)

end Assure.PyJson
