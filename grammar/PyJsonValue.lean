import grammar.PyJsonNumber

/-! The value step of M-PY-JSON's loads agreement: a fuel-indexed simulation of json.rs's reader by
`scan_once_unicode`, over the three mutual functions at once. The two readers spend one unit of fuel per call and
call each other in the same places, so the same fuel serves both; `decodeText_parseChars` and
`loads_parseWith_utf8` are its corollaries on whole documents. -/
namespace Assure.PyJson
open Assure.K1Json

theorem isPyWs_toNat (c : Char) : isPyWs c.toNat = isWs c := by
  rw [Bool.eq_iff_iff]
  simp only [isPyWs, isWs, Bool.or_eq_true, beq_iff_eq, ← Char.toNat_inj]
  simp

theorem pws_map (l : List Char) : pws (l.map Char.toNat) = (ws l).map Char.toNat := by
  induction l with
  | nil => rfl
  | cons c r ih =>
    simp only [List.map_cons, pws, ws, isPyWs_toNat]
    split <;> simp [ih]

theorem isPrefixOf_map (w l : List Char) : (w.map Char.toNat).isPrefixOf (l.map Char.toNat) = w.isPrefixOf l := by
  induction w generalizing l with
  | nil => simp
  | cons a w ih =>
    cases l with
    | nil => simp
    | cons b l =>
      simp only [List.map_cons, List.isPrefixOf_cons_cons, ih]
      have : (a.toNat == b.toNat) = (a == b) := by
        rw [Bool.eq_iff_iff]; simp [Char.toNat_inj]
      rw [this]

theorem word_isPrefixOf (w : String) (l : List Char) :
    (word w).isPrefixOf (l.map Char.toNat) = w.toList.isPrefixOf l := isPrefixOf_map _ _

theorem word_null : word "null" = [0x6E, 0x75, 0x6C, 0x6C] := by simp [word]
theorem word_true : word "true" = [0x74, 0x72, 0x75, 0x65] := by simp [word]
theorem word_false : word "false" = [0x66, 0x61, 0x6C, 0x73, 0x65] := by simp [word]
theorem word_nan : word "NaN" = [0x4E, 0x61, 0x4E] := by simp [word]
theorem word_inf : word "Infinity" = [0x49, 0x6E, 0x66, 0x69, 0x6E, 0x69, 0x74, 0x79] := by simp [word]
theorem word_ninf : word "-Infinity" = [0x2D, 0x49, 0x6E, 0x66, 0x69, 0x6E, 0x69, 0x74, 0x79] := by simp [word]

theorem embedList_append (a : List Value) (v : Value) : embedList (a ++ [v]) = embedList a ++ [embed v] := by
  induction a with
  | nil => simp [embedList]
  | cons x xs ih => simp [embedList, ih]

theorem insert_true_false (m m' : List (String × Value)) (k : String) (v : Value)
    (h : K1Json.insert true m k v = some m') : K1Json.insert false m k v = some m' := by
  induction m generalizing m' with
  | nil => simpa [K1Json.insert] using h
  | cons p m ih =>
    obtain ⟨k', v'⟩ := p
    by_cases hk : k' = k
    · subst hk; simp [K1Json.insert] at h
    · simp only [K1Json.insert, hk, ite_false] at h ⊢
      cases hi : K1Json.insert true m k v with
      | none => rw [hi] at h; simp at h
      | some m'' => rw [hi] at h; rw [ih m'' hi]; exact h


/-- A character json.rs's reader did not take as `{`, `[` or `"`. -/
theorem not_open (c : Char) (h1 : ¬ c = '{') (h2 : ¬ c = '[') (h3 : ¬ c = '"') :
    ¬ c.toNat = 0x7B ∧ ¬ c.toNat = 0x5B ∧ ¬ c.toNat = 0x22 :=
  ⟨toNat_ne h1, toNat_ne h2, toNat_ne h3⟩

/-- json.rs's array loop when `]` does not close an empty array: the element, then `,` or `]`. -/
theorem elements_step (md : Mode) (f d : Nat) (a : List Value) (b : Bool) (l : List Char)
    (hne : b = true → ∀ r, ws l ≠ ']' :: r) :
    elements md (f + 1) d a b l = match value md f (d + 1) l with
      | .error e => .error e
      | .ok (v, r) =>
        match ws r with
        | ',' :: r => elements md f d (a ++ [v]) false r
        | ']' :: r => .ok (.arr (a ++ [v]), r)
        | _ => .error .notJson := by
  cases b
  · simp only [elements]; rfl
  · cases hws : ws l with
    | nil => simp only [elements, hws]; rfl
    | cons c r =>
      by_cases hc : c = ']'
      · subst hc; exact absurd hws (hne rfl r)
      · simp only [elements, hws]
        split
        · next heq => exact absurd (List.cons.inj heq).1 hc
        · rfl

/-- `_parse_array_unicode` when `]` does not close an empty array: the element, then `,` or `]`. -/
theorem pelements_step (cfg : Cfg) (f d : Nat) (a : List PyValue) (b : Bool) (l : List Nat)
    (hne : b = true → ∀ r, l ≠ 0x5D :: r) :
    pelements cfg (f + 1) d a b l = match pvalue cfg f (d + 1) l with
      | .error e => .error e
      | .ok (v, r) =>
        match pws r with
        | 0x2C :: r => pelements cfg f d (a ++ [v]) false (pws r)
        | 0x5D :: r => .ok (.list (a ++ [v]), r)
        | _ => .error .jsonDecode := by
  cases b
  · simp only [pelements]; rfl
  · cases l with
    | nil => simp only [pelements]; rfl
    | cons c r =>
      by_cases hc : c = 0x5D
      · subst hc; exact absurd rfl (hne rfl r)
      · simp only [pelements]
        split
        · next heq => exact absurd (List.cons.inj heq).1 hc
        · rfl

/-- **`pvalue_value`**: the scanner simulation. For every fuel, depth and text, where json.rs's reader (in a mode
whose nesting limit is within CPython's recursion limit, or with CPython's limit past MAX_DEPTH) returns a value and a
rest, `scan_once_unicode` at the same fuel and depth, on the same code points after whitespace, returns the embedded
value and the same rest; and the same for the object and array loops. -/
theorem pvalue_value (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit) (f : Nat) :
    (∀ d l v r, value md f d l = .ok (v, r) →
      pvalue cfg f d (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat)) ∧
    (∀ d m b l v r, members md f d m b l = .ok (v, r) →
      pmembers cfg f d (embedObj m) b (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat)) ∧
    (∀ d a b l v r, elements md f d a b l = .ok (v, r) →
      pelements cfg f d (embedList a) b (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat)) := by
  induction f with
  | zero => exact ⟨fun _ _ _ _ h => by simp [value] at h, fun _ _ _ _ _ _ h => by simp [members] at h,
      fun _ _ _ _ _ _ h => by simp [elements] at h⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l v r h => ?_, fun d m b l v r h => ?_, fun d a b l v r h => ?_⟩
    · -- `value`
      unfold value at h
      rw [pws_map]
      split at h
      · simp at h
      next hdep =>
      split at h
      · simp at h
      next c r' hws =>
      rw [hws]
      simp only [List.map_cons]
      split at h
      · simp at h
      next hnest =>
      split at h
      · -- `{`
        next hc =>
        subst hc
        have hd : d < cfg.limit := by
          simp only [maxDepth] at hdep hcfg ⊢
          simp only [true_or, true_and, ge_iff_le, Nat.not_le] at hnest
          omega
        have hd' : ¬ cfg.limit ≤ d := by omega
        have := h2 _ _ _ _ _ _ h
        simp only [embedObj, pws_map] at this
        simp [pvalue, hd', pws_map, this]
      next hc1 =>
      split at h
      · -- `[`
        next hc =>
        subst hc
        have hd : d < cfg.limit := by
          simp only [maxDepth] at hdep hcfg ⊢
          simp only [or_true, true_and, ge_iff_le, Nat.not_le] at hnest
          omega
        have hd' : ¬ cfg.limit ≤ d := by omega
        have := h3 _ _ _ _ _ _ h
        simp only [embedList, pws_map] at this
        simp [pvalue, hd', pws_map, this]
      next hc2 =>
      split at h
      · -- `"`
        next hc =>
        subst hc
        split at h
        · simp at h
        next s r'' hs =>
        simp only [Except.ok.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        have := pstr_strBody [] r' s r'' hs
        simp only [List.map_nil] at this
        simp [pvalue, this, embed]
      next hc3 =>
      obtain ⟨n1, n2, n3⟩ := not_open c hc1 hc2 hc3
      split at h
      · -- `t`
        next hc =>
        subst hc
        unfold literal at h
        split at h
        · next hp =>
          simp only [Except.ok.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          have hp' := (word_isPrefixOf "true" ('t' :: r')).trans (by rw [hp])
          simp only [word_true, List.map_cons] at hp'
          simp at hp'
          simp [pvalue, word_null, word_true, hp', embed, List.map_drop]
        · simp at h
      next hct =>
      split at h
      · -- `f`
        next hc =>
        subst hc
        unfold literal at h
        split at h
        · next hp =>
          simp only [Except.ok.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          have hp' := (word_isPrefixOf "false" ('f' :: r')).trans (by rw [hp])
          simp only [word_false, List.map_cons] at hp'
          simp at hp'
          simp [pvalue, word_null, word_true, word_false, hp', embed, List.map_drop]
        · simp at h
      next hcf =>
      split at h
      · -- `n`
        next hc =>
        subst hc
        unfold literal at h
        split at h
        · next hp =>
          simp only [Except.ok.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          have hp' := (word_isPrefixOf "null" ('n' :: r')).trans (by rw [hp])
          simp only [word_null, List.map_cons] at hp'
          simp at hp'
          simp [pvalue, word_null, hp', embed, List.map_drop]
        · simp at h
      next hcn =>
      split at h
      · simp at h
      next hcNI =>
      split at h
      · simp at h
      next hnI =>
      split at h
      · -- a number
        next hc =>
        have hc' : c.toNat = 0x2D ∨ (0x30 ≤ c.toNat ∧ c.toNat ≤ 0x39) := by
          rcases hc with hc | hc
          · subst hc; left; rfl
          · right
            have := isDig_toNat c
            rw [hc] at this
            simpa [isDig] using this.symm
        have hnum : c.toNat = 0x2D ∨ isDig c.toNat = true := by
          rcases hc' with hc' | hc'
          · exact Or.inl hc'
          · right; simp [isDig]; omega
        have hpn := pnum_number (c :: r') v r h
        simp only [List.map_cons] at hpn
        have e1 : ¬ (110 = c.toNat) := by omega
        have e2 : ¬ (116 = c.toNat) := by omega
        have e3 : ¬ (102 = c.toNat) := by omega
        have e4 : ¬ (78 = c.toNat) := by omega
        have e5 : ¬ (73 = c.toNat) := by omega
        have e6 : ¬ ([45, 73, 110, 102, 105, 110, 105, 116, 121] <+: c.toNat :: r'.map Char.toNat) := by
          intro hpre
          obtain ⟨hc45, hpre⟩ := List.cons_prefix_cons.mp hpre
          have hcm : c = '-' := Char.toNat_inj.mp hc45.symm
          cases r' with
          | nil => simp at hpre
          | cons x xs =>
            have hx : x.toNat = 73 := (List.cons_prefix_cons.mp hpre).1.symm
            have hx' : x = 'I' := Char.toNat_inj.mp hx
            subst hx'
            exact hnI ⟨hcm, rfl⟩
        simp [pvalue, n1, n2, n3, word_null, word_true, word_false, word_nan, word_inf, word_ninf, e1, e2, e3, e4, e5,
          e6, hnum, hpn]
      · simp at h
    · -- `members`
      unfold members at h
      rw [pws_map]
      split at h
      · -- `}`
        next r' hws =>
        rw [hws]
        split at h
        · next hb =>
          subst hb
          simp only [Except.ok.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          simp [pmembers, embed, embedObj]
        · simp at h
      · -- `"`
        next r' hws =>
        rw [hws]
        split at h
        · simp at h
        next key r1 hs =>
        have hs' := pstr_strBody [] r' key r1 hs
        simp only [List.map_nil] at hs'
        split at h
        · next r2 hcolon =>
          split at h
          · simp at h
          next v' r3 hv =>
          have hv' := h1 _ _ _ _ hv
          rw [pws_map] at hv'
          split at h
          · simp at h
          next m' hins =>
          have hins' : K1Json.insert false m key v' = some m' := by
            cases hu : md.unique
            · rw [hu] at hins; exact hins
            · rw [hu] at hins; exact insert_true_false _ _ _ _ hins
          have hset := dictSet_insert m key v' m' hins'
          split at h
          · -- `,`
            next r4 hcomma =>
            have hrec := h2 _ _ _ _ _ _ h
            rw [pws_map] at hrec
            simp [pmembers, hs', pws_map, hcolon, hv', hset, hcomma, hrec]
          · -- `}`
            next r4 hclose =>
            simp only [Except.ok.injEq, Prod.mk.injEq] at h
            obtain ⟨rfl, rfl⟩ := h
            simp [pmembers, hs', pws_map, hcolon, hv', hset, hclose, embed]
          · simp at h
        · simp at h
      · simp at h
    · -- `elements`
      by_cases hfst : b = true ∧ ∃ r', ws l = ']' :: r'
      · obtain ⟨rfl, r', hws⟩ := hfst
        unfold elements at h
        rw [hws] at h
        simp only [Except.ok.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        rw [pws_map, hws]
        simp [pelements, embed, embedList]
      · rw [elements_step md f d a b l (fun hb r' hr => hfst ⟨hb, r', hr⟩)] at h
        rw [pws_map, pelements_step cfg f d (embedList a) b _ (fun hb r' hr => ?_)]
        · split at h
          · simp at h
          next v' r1 hv =>
          have hv' := h1 _ _ _ _ hv
          rw [pws_map] at hv'
          rw [hv']
          split at h
          · -- `,`
            next r2 hcomma =>
            have hrec := h3 _ _ _ _ _ _ h
            rw [pws_map, embedList_append] at hrec
            simp only [pws_map, hcomma, List.map_cons, Char.reduceToNat]
            exact hrec
          · -- `]`
            next r2 hclose =>
            simp only [Except.ok.injEq, Prod.mk.injEq] at h
            obtain ⟨rfl, rfl⟩ := h
            simp only [pws_map, hclose, embed, embedList_append, List.map_cons, Char.reduceToNat]
          · simp at h
        · apply hfst
          refine ⟨hb, ?_⟩
          cases hws : ws l with
          | nil => rw [hws] at hr; simp at hr
          | cons c2 r2 =>
            rw [hws] at hr
            simp only [List.map_cons, List.cons.injEq] at hr
            exact ⟨r2, by rw [Char.toNat_inj.mp (hr.1.trans rfl : c2.toNat = ']'.toNat)]⟩

/-- **`decodeText_parseChars`**: on code points json.rs's `parse_with` reads (after its UTF-8 check) to a value,
`JSONDecoder.decode` returns the embedded value, when the reader's nesting limit is within CPython's recursion
limit or that limit is past MAX_DEPTH. -/
theorem decodeText_parseChars (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit)
    (cs : List Char) (v : Value) (h : parseChars md cs = .ok v) :
    decodeText cfg (cs.map Char.toNat) = .ok (embed v) := by
  unfold parseChars at h
  split at h
  · simp at h
  next v' r hv =>
  split at h
  · next hws =>
    simp only [Except.ok.injEq] at h
    subst h
    have := (pvalue_value md cfg hcfg _).1 _ _ _ _ hv
    unfold decodeText
    rw [List.length_map, this]
    simp [pws_map, hws]
  · simp at h

/-- **`loads_parseWith_utf8`**: on bytes `detect_encoding` reads as `utf-8`, where json.rs's reader (in any mode
whose nesting limit is within CPython's recursion limit, or with that limit past MAX_DEPTH) gives a value,
`json.loads` gives the embedded value. -/
theorem loads_parseWith_utf8 (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit)
    (d : ByteArray) (v : Value) (h : parseWith md d = .ok v)
    (he : detectEncoding (d.toList.map UInt8.toNat) = .utf8) : loads cfg d = .ok (embed v) := by
  unfold parseWith at h
  split at h
  · simp at h
  next s hs =>
  unfold loads
  rw [decodeBytes_utf8 d s hs he]
  exact decodeText_parseChars md cfg hcfg s.toList v h

end Assure.PyJson
