import grammar.PyJsonString

/-! The number step of M-PY-JSON's loads agreement: on every number json.rs's reader accepts,
`_match_number_unicode` (`pnum`) returns `int(text)` of the same text and the same rest. -/

namespace Assure.PyJson

open Assure.K1Json

theorem isDig_toNat (c : Char) : isDig c.toNat = isDigit c := by
  simp only [isDig, isDigit, ← char_le_iff]
  rfl

theorem isDig_comp : (isDig ∘ Char.toNat) = isDigit := funext isDig_toNat

/-- `int(text)` of json.rs's int text: the sign, then the digits' value. -/
theorem intOfText_digits (neg : Bool) (ds : List Char) (hd : ∀ x ∈ ds, isDigit x = true) (hne : ds ≠ []) :
    intOfText (if neg ∧ ds = ['0'] then "0" else String.ofList ((if neg then ['-'] else []) ++ ds)) =
      (if neg then -(digitsVal (ds.map Char.toNat) : Int) else (digitsVal (ds.map Char.toNat) : Int)) := by
  obtain ⟨x, xs, rfl⟩ : ∃ x xs, ds = x :: xs := by
    cases ds with
    | nil => exact absurd rfl hne
    | cons x xs => exact ⟨x, xs, rfl⟩
  have hx : x.toNat ≠ 0x2D := by
    have h := hd x (by simp)
    rw [← isDig_toNat] at h
    simp only [isDig, decide_eq_true_eq] at h
    omega
  by_cases h0 : neg = true ∧ x :: xs = ['0']
  · obtain ⟨hn, he⟩ := h0
    subst hn
    simp only [List.cons.injEq] at he
    obtain ⟨rfl, rfl⟩ := he
    rfl
  · rw [ite_eq_right h0]
    cases neg with
    | true =>
      simp only [intOfText, ite_true, String.toList_ofList, List.cons_append, List.nil_append, List.map_cons]
      rfl
    | false =>
      simp only [intOfText, String.toList_ofList, List.nil_append, List.map_cons, Bool.false_eq_true, ite_false]
      split
      · next h => simp at h; exact absurd h.1 hx
      · rfl

theorem numberTail_pnumTail (neg : Bool) (ds rest : List Char) (v : Value) (r : List Char)
    (hd : ∀ x ∈ ds, isDigit x = true) (hne : ds ≠ []) (h : numberTail neg ds rest = .ok (v, r)) :
    pnumTail neg (ds.map Char.toNat) (rest.map Char.toNat) = .ok (embed v, r.map Char.toNat) := by
  unfold numberTail at h
  by_cases hf : rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E'
  · rw [ite_eq_left hf] at h; cases h
  rw [ite_eq_right hf] at h
  by_cases hl : ds.length > maxIntDigits
  · rw [ite_eq_left hl] at h; cases h
  rw [ite_eq_right hl] at h
  simp only [Except.ok.injEq, Prod.mk.injEq] at h
  obtain ⟨rfl, rfl⟩ := h
  have hfrac : ∀ d r', rest.map Char.toNat ≠ 0x2E :: d :: r' := by
    intro d r' he
    cases rest with
    | nil => simp at he
    | cons y ys =>
      simp only [List.map_cons, List.cons.injEq] at he
      have : y = '.' := Char.toNat_inj.mp he.1
      exact hf (Or.inl (by simp [this]))
  have hexp : ∀ e r', rest.map Char.toNat = e :: r' → ¬ (e = 0x65 ∨ e = 0x45) := by
    intro e r' he hc
    cases rest with
    | nil => simp at he
    | cons y ys =>
      simp only [List.map_cons, List.cons.injEq] at he
      rcases hc with hc | hc
      · have : y = 'e' := Char.toNat_inj.mp (he.1.trans hc)
        exact hf (Or.inr (Or.inl (by simp [this])))
      · have : y = 'E' := Char.toNat_inj.mp (he.1.trans hc)
        exact hf (Or.inr (Or.inr (by simp [this])))
  simp only [maxIntDigits] at hl
  unfold pnumTail
  have hlen : ¬ (ds.map Char.toNat).length > 4300 := by simpa using hl
  have hint := intOfText_digits neg ds hd hne
  have hl4 : ¬ 4300 < ds.length := by omega
  simp only [embed]
  rw [hint]
  cases hm : rest.map Char.toNat with
  | nil =>
    cases neg <;> simp [hl4]
  | cons x xs =>
    have h1 : ∀ d r', ¬ (x = 46 ∧ xs = d :: r') := fun d r' ⟨e1, e2⟩ => hfrac d r' (by rw [hm, e1, e2])
    have h2 : ¬ (x = 101 ∨ x = 69) := hexp x xs hm
    have h2a : x ≠ 101 := fun e => h2 (Or.inl e)
    have h2b : x ≠ 69 := fun e => h2 (Or.inr e)
    rcases xs with _ | ⟨d, r'⟩
    · cases neg <;> simp [h2a, h2b, hl4]
    · have h3 : x ≠ 46 := fun e => h1 d r' ⟨e, rfl⟩
      cases neg <;> simp [h2a, h2b, hl4]

theorem takeWhile_all {α : Type} (p : α → Bool) : ∀ (l : List α), ∀ x ∈ l.takeWhile p, p x = true
  | [], x, hx => by simp at hx
  | y :: ys, x, hx => by
    by_cases hy : p y = true
    · simp only [List.takeWhile_cons, hy, ite_true, List.mem_cons] at hx
      rcases hx with rfl | hx
      · exact hy
      · exact takeWhile_all p ys x hx
    · simp [hy] at hx

/-- **`pnum_number`**: on every number json.rs's reader accepts, `_match_number_unicode` gives `int(text)` of the
same text and the same rest. -/
theorem pnum_number (l : List Char) (v : Value) (r : List Char) (h : number l = .ok (v, r)) :
    pnum (l.map Char.toNat) = .ok (embed v, r.map Char.toNat) := by
  have hneg : decide ((l.map Char.toNat).head? = some 0x2D) = decide (l.head? = some '-') := by
    cases l with
    | nil => rfl
    | cons x xs =>
      have : x.toNat = 0x2D ↔ x = '-' := Char.toNat_inj (d := '-')
      simp [this]
  unfold pnum
  unfold number at h
  simp only [] at h ⊢
  rw [hneg]
  generalize decide (l.head? = some '-') = neg at h ⊢
  have hl : (if neg = true then (l.map Char.toNat).drop 1 else l.map Char.toNat) =
      (if neg = true then l.drop 1 else l).map Char.toNat := by
    cases neg <;> simp
  rw [hl]
  generalize (if neg = true then l.drop 1 else l) = l' at h ⊢
  cases l' with
  | nil => cases h
  | cons c r' =>
    by_cases h0 : c = '0'
    · subst h0
      simp only at h
      exact numberTail_pnumTail neg ['0'] r' v r (by simp; rfl) (by simp) h
    · have h48 : c.toNat ≠ 0x30 := toNat_ne h0
      have h' : (if '1' ≤ c ∧ c ≤ '9' then numberTail neg ((c :: r').takeWhile isDigit)
          ((c :: r').dropWhile isDigit) else .error .notJson) = .ok (v, r) := by
        split at h
        · simp_all
        · rename_i e; obtain ⟨rfl, rfl⟩ := List.cons.inj e; exact h
        · simp_all
      simp only [List.map_cons]
      split
      · next hc' =>
        have hc : '1' ≤ c ∧ c ≤ '9' := ⟨(char_le_iff '1' c).mp hc'.1, (char_le_iff c '9').mp hc'.2⟩
        rw [ite_eq_left hc] at h'
        have hdig : isDigit c = true := by
          simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by decide) hc.1, hc.2⟩
        have ht : (c.toNat :: r'.map Char.toNat).takeWhile isDig = ((c :: r').takeWhile isDigit).map Char.toNat := by
          rw [← List.map_cons, List.takeWhile_map, isDig_comp]
        have hd' : (c.toNat :: r'.map Char.toNat).dropWhile isDig = ((c :: r').dropWhile isDigit).map Char.toNat := by
          rw [← List.map_cons, List.dropWhile_map, isDig_comp]
        rw [ht, hd']
        apply numberTail_pnumTail neg _ _ v r _ _ h'
        · intro x hx; exact takeWhile_all isDigit _ x hx
        · simp [hdig]
      · next hc' =>
        have hc : ¬ ('1' ≤ c ∧ c ≤ '9') := fun hc => hc' ⟨(char_le_iff '1' c).mpr hc.1, (char_le_iff c '9').mpr hc.2⟩
        rw [ite_eq_right hc] at h'
        cases h'

end Assure.PyJson
