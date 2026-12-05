import grammar.K1Json

/-! The fuel of the JSON model's reader (`grammar.K1Json`): every call consumes input. -/

namespace Assure.K1Json

theorem ws_length (l : List Char) : (ws l).length ≤ l.length := by
  induction l with
  | nil => simp [ws]
  | cons c r ih => unfold ws; split <;> simp <;> omega

theorem strBody_length (acc l : List Char) : ∀ s r, strBody acc l = .ok (s, r) → r.length < l.length := by
  fun_induction strBody acc l <;> intro s' r' h <;> (try simp only [strBody] at h) <;> simp_all <;> omega

theorem number_length (l : List Char) (v : Value) (r : List Char) (h : number l = .ok (v, r)) :
    r.length < l.length := by
  have hn : ∀ neg ds rest, numberTail neg ds rest = .ok (v, r) → r = rest := by
    intro neg ds rest h; unfold numberTail at h; split at h
    · simp at h
    · split at h
      · simp at h
      · simp at h; exact h.2.symm
  have hd : ∀ (b : Bool), (if b then l.drop 1 else l).length ≤ l.length := by intro b; split <;> simp
  dsimp only [number] at h
  split at h
  · rename_i r' heq; have := hd (decide (l.head? = some '-')); rw [heq] at this; rw [hn _ _ _ h]; simp at this; omega
  · rename_i c r' _ heq; have := hd (decide (l.head? = some '-')); rw [heq] at this
    split at h
    · rename_i hc
      rw [hn _ _ _ h]
      have h1 : isDigit c = true := by
        simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by simp [Char.le_def]) hc.1, hc.2⟩
      simp [h1]
      have := (List.dropWhile_suffix isDigit (l := r')).length_le
      simp at *; omega
    · simp at h
  · simp at h

theorem literal_length (w : List Char) (hw : w ≠ []) (x v : Value) (l r : List Char)
    (h : literal w x l = .ok (v, r)) : r.length < l.length := by
  unfold literal at h
  split at h
  · rename_i hp
    simp at h; obtain ⟨_, rfl⟩ := h
    have := List.IsPrefix.length_le (List.isPrefixOf_iff_prefix.mp hp)
    cases w with
    | nil => exact absurd rfl hw
    | cons a w => simp only [List.length_drop, List.length_cons] at *; omega
  · simp at h

theorem ws_cons_length {l r : List Char} {c : Char} (h : ws l = c :: r) : r.length < l.length := by
  have := ws_length l; rw [h] at this; simp at this; omega

/-- Every value, object or array the reader returns was read from at least one character. -/
theorem reader_consumes (md : Mode) (f : Nat) :
    (∀ d l v r, value md f d l = .ok (v, r) → r.length < l.length) ∧
    (∀ d m b l v r, members md f d m b l = .ok (v, r) → r.length < l.length) ∧
    (∀ d a b l v r, elements md f d a b l = .ok (v, r) → r.length < l.length) := by
  induction f with
  | zero => exact ⟨fun _ _ _ _ h => by simp [value] at h, fun _ _ _ _ _ _ h => by simp [members] at h,
      fun _ _ _ _ _ _ h => by simp [elements] at h⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l v r h => ?_, fun d m b l v r h => ?_, fun d a b l v r h => ?_⟩
    · unfold value at h
      repeat' split at h
      all_goals (try (simp at h; done))
      all_goals (
        (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨-, rfl⟩ := h))
        (try ((try have := ws_cons_length h); (try have := strBody_length _ _ _ _ h); (try have := h1 _ _ _ _ h); (try have := h2 _ _ _ _ _ _ h); (try have := h3 _ _ _ _ _ _ h); (try have := literal_length _ (by simp) _ _ _ _ h); (try have := number_length _ _ _ h)))
        (try ((try have := ws_cons_length ‹ws l = _ :: _›); (try have := strBody_length _ _ _ _ ‹ws l = _ :: _›); (try have := h1 _ _ _ _ ‹ws l = _ :: _›); (try have := h2 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := h3 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws l = _ :: _›); (try have := number_length _ _ _ ‹ws l = _ :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ':' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ':' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ':' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ':' :: _›); (try have := number_length _ _ _ ‹ws _ = ':' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ',' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ',' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ',' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ',' :: _›); (try have := number_length _ _ _ ‹ws _ = ',' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = '}' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = '}' :: _›); (try have := h1 _ _ _ _ ‹ws _ = '}' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = '}' :: _›); (try have := number_length _ _ _ ‹ws _ = '}' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ']' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ']' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ']' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ']' :: _›); (try have := number_length _ _ _ ‹ws _ = ']' :: _›)))
        (try ((try have := ws_cons_length ‹strBody _ _ = _›); (try have := strBody_length _ _ _ _ ‹strBody _ _ = _›); (try have := h1 _ _ _ _ ‹strBody _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹strBody _ _ = _›); (try have := number_length _ _ _ ‹strBody _ _ = _›)))
        (try ((try have := ws_cons_length ‹value _ _ _ _ = _›); (try have := strBody_length _ _ _ _ ‹value _ _ _ _ = _›); (try have := h1 _ _ _ _ ‹value _ _ _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹value _ _ _ _ = _›); (try have := number_length _ _ _ ‹value _ _ _ _ = _›)))
        (try simp only [List.length_cons] at *); omega)
    · unfold members at h
      repeat' split at h
      all_goals (try (simp at h; done))
      all_goals (
        (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨-, rfl⟩ := h))
        (try ((try have := ws_cons_length h); (try have := strBody_length _ _ _ _ h); (try have := h1 _ _ _ _ h); (try have := h2 _ _ _ _ _ _ h); (try have := h3 _ _ _ _ _ _ h); (try have := literal_length _ (by simp) _ _ _ _ h); (try have := number_length _ _ _ h)))
        (try ((try have := ws_cons_length ‹ws l = _ :: _›); (try have := strBody_length _ _ _ _ ‹ws l = _ :: _›); (try have := h1 _ _ _ _ ‹ws l = _ :: _›); (try have := h2 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := h3 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws l = _ :: _›); (try have := number_length _ _ _ ‹ws l = _ :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ':' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ':' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ':' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ':' :: _›); (try have := number_length _ _ _ ‹ws _ = ':' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ',' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ',' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ',' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ',' :: _›); (try have := number_length _ _ _ ‹ws _ = ',' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = '}' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = '}' :: _›); (try have := h1 _ _ _ _ ‹ws _ = '}' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = '}' :: _›); (try have := number_length _ _ _ ‹ws _ = '}' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ']' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ']' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ']' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ']' :: _›); (try have := number_length _ _ _ ‹ws _ = ']' :: _›)))
        (try ((try have := ws_cons_length ‹strBody _ _ = _›); (try have := strBody_length _ _ _ _ ‹strBody _ _ = _›); (try have := h1 _ _ _ _ ‹strBody _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹strBody _ _ = _›); (try have := number_length _ _ _ ‹strBody _ _ = _›)))
        (try ((try have := ws_cons_length ‹value _ _ _ _ = _›); (try have := strBody_length _ _ _ _ ‹value _ _ _ _ = _›); (try have := h1 _ _ _ _ ‹value _ _ _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹value _ _ _ _ = _›); (try have := number_length _ _ _ ‹value _ _ _ _ = _›)))
        (try simp only [List.length_cons] at *); omega)
    · unfold elements at h
      repeat' split at h
      all_goals (try (simp at h; done))
      all_goals (
        (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨-, rfl⟩ := h))
        (try ((try have := ws_cons_length h); (try have := strBody_length _ _ _ _ h); (try have := h1 _ _ _ _ h); (try have := h2 _ _ _ _ _ _ h); (try have := h3 _ _ _ _ _ _ h); (try have := literal_length _ (by simp) _ _ _ _ h); (try have := number_length _ _ _ h)))
        (try ((try have := ws_cons_length ‹ws l = _ :: _›); (try have := strBody_length _ _ _ _ ‹ws l = _ :: _›); (try have := h1 _ _ _ _ ‹ws l = _ :: _›); (try have := h2 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := h3 _ _ _ _ _ _ ‹ws l = _ :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws l = _ :: _›); (try have := number_length _ _ _ ‹ws l = _ :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ':' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ':' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ':' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ':' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ':' :: _›); (try have := number_length _ _ _ ‹ws _ = ':' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ',' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ',' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ',' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ',' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ',' :: _›); (try have := number_length _ _ _ ‹ws _ = ',' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = '}' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = '}' :: _›); (try have := h1 _ _ _ _ ‹ws _ = '}' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = '}' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = '}' :: _›); (try have := number_length _ _ _ ‹ws _ = '}' :: _›)))
        (try ((try have := ws_cons_length ‹ws _ = ']' :: _›); (try have := strBody_length _ _ _ _ ‹ws _ = ']' :: _›); (try have := h1 _ _ _ _ ‹ws _ = ']' :: _›); (try have := h2 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := h3 _ _ _ _ _ _ ‹ws _ = ']' :: _›); (try have := literal_length _ (by simp) _ _ _ _ ‹ws _ = ']' :: _›); (try have := number_length _ _ _ ‹ws _ = ']' :: _›)))
        (try ((try have := ws_cons_length ‹strBody _ _ = _›); (try have := strBody_length _ _ _ _ ‹strBody _ _ = _›); (try have := h1 _ _ _ _ ‹strBody _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹strBody _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹strBody _ _ = _›); (try have := number_length _ _ _ ‹strBody _ _ = _›)))
        (try ((try have := ws_cons_length ‹value _ _ _ _ = _›); (try have := strBody_length _ _ _ _ ‹value _ _ _ _ = _›); (try have := h1 _ _ _ _ ‹value _ _ _ _ = _›); (try have := h2 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := h3 _ _ _ _ _ _ ‹value _ _ _ _ = _›); (try have := literal_length _ (by simp) _ _ _ _ ‹value _ _ _ _ = _›); (try have := number_length _ _ _ ‹value _ _ _ _ = _›)))
        (try simp only [List.length_cons] at *); omega)

/-- One more unit of fuel changes nothing once the fuel exceeds three per character: `value` and `members` need
`3 * length + 1`, `elements` (which hands its own input to `value`) one more. -/
theorem reader_fuel (md : Mode) (f : Nat) :
    (∀ d l, 3 * l.length + 1 ≤ f → value md (f + 1) d l = value md f d l) ∧
    (∀ d m b l, 3 * l.length + 1 ≤ f → members md (f + 1) d m b l = members md f d m b l) ∧
    (∀ d a b l, 3 * l.length + 2 ≤ f → elements md (f + 1) d a b l = elements md f d a b l) := by
  induction f with
  | zero => exact ⟨fun _ _ h => by omega, fun _ _ _ _ h => by omega, fun _ _ _ _ h => by omega⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l hf => ?_, fun d m b l hf => ?_, fun d a b l hf => ?_⟩
    · rw [value.eq_2 md d l (f + 1), value.eq_2 md d l f]
      by_cases hd : d > maxDepth
      · rw [ite_eq_left hd, ite_eq_left hd]
      rw [ite_eq_right hd, ite_eq_right hd]
      cases hw : ws l with
      | nil => rfl
      | cons c r =>
        have := ws_cons_length hw
        simp only []
        rw [h2 _ _ _ _ (by omega), h3 _ _ _ _ (by omega)]
    · rw [members.eq_2 md d m b l (f + 1), members.eq_2 md d m b l f]
      split
      · rfl
      · rename_i r1 hw
        have l1 := ws_cons_length hw
        split
        · rfl
        · rename_i key r2 hs
          have l2 := strBody_length _ _ _ _ hs
          split
          · rename_i r3 hw2
            have l3 := ws_cons_length hw2
            rw [h1 _ _ (by omega)]
            split
            · rfl
            · rename_i v r4 hv
              have l4 := (reader_consumes md f).1 _ _ _ _ hv
              split
              · rfl
              · split
                · rename_i r5 hw3
                  have l5 := ws_cons_length hw3
                  rw [h2 _ _ _ _ (by omega)]
                · rfl
                · rfl
          · rfl
      · rfl
    · unfold elements
      split
      · rfl
      · rw [h1 _ _ (by omega)]
        split
        · rfl
        · rename_i v r4 hv
          have l4 := (reader_consumes md f).1 _ _ _ _ hv
          split
          · rename_i r5 hw3
            have l5 := ws_cons_length hw3
            rw [h3 _ _ _ _ (by omega)]
          · rfl
          · rfl

/-- Past `3 * length + 1` the reader's result does not depend on the fuel, at every depth and in either mode. -/
theorem value_fuel_stable (md : Mode) (d : Nat) (l : List Char) (f f' : Nat) (hf : 3 * l.length + 1 ≤ f)
    (h : f ≤ f') : value md f' d l = value md f d l := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le h
  induction k with
  | zero => rfl
  | succ k ih => rw [← Nat.add_assoc, (reader_fuel md (f + k)).1 d l (by omega), ih (by omega)]

/-- **`fuel_enough`: the fuel `parseChars` gives the reader never binds.** For every mode, depth, input and fuel at
least `3 * length + 3` the reader returns what it returns at `3 * length + 3`, so `parseChars` is the reader with
unbounded fuel: an input it refuses is refused by the grammar, never by the bound. -/
theorem fuel_enough (md : Mode) (cs : List Char) (f : Nat) (h : 3 * cs.length + 3 ≤ f) :
    value md f 0 cs = value md (3 * cs.length + 3) 0 cs := by
  rw [value_fuel_stable md 0 cs (3 * cs.length + 1) f (by omega) (by omega),
    value_fuel_stable md 0 cs (3 * cs.length + 1) (3 * cs.length + 3) (by omega) (by omega)]

end Assure.K1Json
