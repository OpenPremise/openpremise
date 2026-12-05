import grammar.PyJsonValue

/-! The bytes step of M-PY-JSON's loads agreement, and the agreement itself. `detect_encoding` reads every document
json.rs's reader accepts as `utf-8`: such a document is well-formed UTF-8 (so it has no `FE` or `FF` byte), does
not start with U+FEFF, and has no NUL among its first two code points; `loads_parseWith`, `loads_parse` and
`loads_parseUnique` then follow from `loads_parseWith_utf8`. -/

namespace Assure.PyJson

open Assure.K1Json

/-! ### The codec on the byte patterns `detect_encoding` looks at -/

theorem decodeSP_nul (r : List Nat) (cs : List Nat) (h : decodeSP (0 :: r) = some cs) : ∃ t, cs = 0 :: t := by
  cases hr : decodeSP r with
  | none => rw [decodeSP.eq_def] at h; simp [hr] at h
  | some t =>
    rw [decodeSP.eq_def] at h
    simp [hr] at h
    exact ⟨t, h.symm⟩

theorem decodeSP_second_nul (b0 : Nat) (r : List Nat) (cs : List Nat) (h : decodeSP (b0 :: 0 :: r) = some cs) :
    ∃ t, cs = b0 :: 0 :: t := by
  have hc : isCont 0 = false := by simp [isCont]
  by_cases h0 : b0 < 0x80
  · cases hr : decodeSP (0 :: r) with
    | none => rw [decodeSP.eq_def] at h; simp [h0, hr] at h
    | some t =>
      rw [decodeSP.eq_def] at h
      simp [h0, hr] at h
      obtain ⟨t', rfl⟩ := decodeSP_nul r t hr
      exact ⟨t', h.symm⟩
  · exfalso
    rw [decodeSP.eq_def] at h
    simp only [h0, ite_false] at h
    rcases r with _ | ⟨b2, _ | ⟨b3, r⟩⟩ <;> split at h <;> (try split at h) <;> simp_all

theorem decodeSP_fe (r : List Nat) : decodeSP (0xFE :: r) = none := by
  rw [decodeSP.eq_def]; simp

theorem decodeSP_ff (r : List Nat) : decodeSP (0xFF :: r) = none := by
  rw [decodeSP.eq_def]; simp

theorem decodeSP_bom (r : List Nat) (cs : List Nat) (h : decodeSP (0xEF :: 0xBB :: 0xBF :: r) = some cs) :
    ∃ t, cs = 0xFEFF :: t := by
  cases hr : decodeSP r with
  | none => rw [decodeSP.eq_def] at h; simp [isCont, hr] at h
  | some t =>
    rw [decodeSP.eq_def] at h
    simp [isCont, hr] at h
    exact ⟨t, h.symm⟩

/-- **`detect_of_decodeSP`**: bytes the codec reads to code points with no leading NUL, no leading U+FEFF and no
NUL second are read by `detect_encoding` as `utf-8`. -/
theorem detect_of_decodeSP (bs cs : List Nat) (hd : decodeSP bs = some cs) (h0 : ∀ t, cs ≠ 0 :: t)
    (hb : ∀ t, cs ≠ 0xFEFF :: t) (h1 : ∀ c t, cs ≠ c :: 0 :: t) : detectEncoding bs = .utf8 := by
  rcases bs with _ | ⟨b0, _ | ⟨b1, _ | ⟨b2, _ | ⟨b3, r⟩⟩⟩⟩
  · simp [detectEncoding]
  · simp [detectEncoding]
  · simp only [detectEncoding, List.take_succ_cons, List.take_nil, List.cons.injEq, and_true, reduceCtorEq,
      and_false, or_self, ite_false]
    split
    · next hA =>
      exfalso
      rcases hA with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · rw [decodeSP_fe] at hd; simp at hd
      · rw [decodeSP_ff] at hd; simp at hd
    · split
      · next hz => subst hz; obtain ⟨t, rfl⟩ := decodeSP_nul _ _ hd; exact absurd rfl (h0 t)
      · split
        · next hz => subst hz; obtain ⟨t, rfl⟩ := decodeSP_second_nul _ _ _ hd; exact absurd rfl (h1 b0 t)
        · rfl
  · simp only [detectEncoding, List.take_succ_cons, List.take_nil, List.take_zero, List.cons.injEq, and_true, reduceCtorEq,
      and_false, or_self, ite_false]
    split
    · next hA =>
      exfalso
      rcases hA with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · rw [decodeSP_fe] at hd; simp at hd
      · rw [decodeSP_ff] at hd; simp at hd
    · split
      · next hC =>
        exfalso
        obtain ⟨rfl, rfl, rfl⟩ := hC
        obtain ⟨t, rfl⟩ := decodeSP_bom _ _ hd
        exact hb t rfl
      · rfl
  · simp only [detectEncoding, List.take_succ_cons, List.take_zero, List.cons.injEq, and_true]
    split
    · next hA =>
      exfalso
      rcases hA with ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩
      · obtain ⟨t, rfl⟩ := decodeSP_nul _ _ hd; exact h0 t rfl
      · rw [decodeSP_ff] at hd; simp at hd
    · split
      · next hB =>
        exfalso
        rcases hB with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · rw [decodeSP_fe] at hd; simp at hd
        · rw [decodeSP_ff] at hd; simp at hd
      · split
        · next hC =>
          exfalso
          obtain ⟨rfl, rfl, rfl⟩ := hC
          obtain ⟨t, rfl⟩ := decodeSP_bom _ _ hd
          exact hb t rfl
        · split
          · next hz => subst hz; obtain ⟨t, rfl⟩ := decodeSP_nul _ _ hd; exact absurd rfl (h0 t)
          · split
            · next hz => subst hz; obtain ⟨t, rfl⟩ := decodeSP_second_nul _ _ _ hd; exact absurd rfl (h1 b0 t)
            · rfl

/-! ### The reader on a NUL or a U+FEFF: neither is whitespace nor starts a value -/

theorem isDigit_nul : isDigit '\x00' = false := by simp [isDigit, ← char_le_iff]
theorem isDigit_bom : isDigit '\uFEFF' = false := by simp [isDigit, ← char_le_iff]

/-- json.rs's reader refuses text whose first non-whitespace character is NUL. -/
theorem value_ws_nul (md : Mode) (f d : Nat) (l t : List Char) (hws : ws l = '\x00' :: t) (v : Value)
    (r : List Char) : value md f d l ≠ .ok (v, r) := by
  cases f with
  | zero => simp [value]
  | succ f =>
    intro h
    unfold value at h
    rw [hws] at h
    by_cases hd : d > maxDepth <;> simp [hd, isDigit_nul] at h

/-- json.rs's reader refuses text whose first non-whitespace character is U+FEFF. -/
theorem value_ws_bom (md : Mode) (f d : Nat) (l t : List Char) (hws : ws l = '\uFEFF' :: t) (v : Value)
    (r : List Char) : value md f d l ≠ .ok (v, r) := by
  cases f with
  | zero => simp [value]
  | succ f =>
    intro h
    unfold value at h
    rw [hws] at h
    by_cases hd : d > maxDepth <;> simp [hd, isDigit_bom] at h

theorem ws_nul (t : List Char) : ws ('\x00' :: t) = '\x00' :: t := by simp [ws, isWs]

theorem members_nul (md : Mode) (f d : Nat) (m : List (String × Value)) (b : Bool) (t : List Char) (v : Value)
    (r : List Char) : members md f d m b ('\x00' :: t) ≠ .ok (v, r) := by
  cases f with
  | zero => simp [members]
  | succ f => intro h; unfold members at h; rw [ws_nul] at h; simp at h

theorem elements_nul (md : Mode) (f d : Nat) (a : List Value) (b : Bool) (t : List Char) (v : Value)
    (r : List Char) : elements md f d a b ('\x00' :: t) ≠ .ok (v, r) := by
  cases f with
  | zero => simp [elements]
  | succ f =>
    intro h
    unfold elements at h
    rw [ws_nul] at h
    have := value_ws_nul md f (d + 1) ('\x00' :: t) t (ws_nul t)
    cases b <;> simp at h <;> split at h <;> simp_all

/-- When the second character is NUL, what the reader can return is a one-character number, with the NUL in the
rest. -/
theorem value_second_nul (md : Mode) (f d : Nat) (c : Char) (t : List Char) (v : Value) (r : List Char)
    (h : value md f d (c :: '\x00' :: t) = .ok (v, r)) : r = '\x00' :: t := by
  cases f with
  | zero => simp [value] at h
  | succ f =>
    by_cases hw : isWs c = true
    · exact absurd h (value_ws_nul md (f + 1) d _ t (by simp only [ws, hw, ite_true]; exact ws_nul t) v r)
    unfold value at h
    simp only [ws, hw, Bool.false_eq_true, ite_false] at h
    split at h
    · simp at h
    split at h
    · simp at h
    split at h
    · exact absurd h (members_nul _ _ _ _ _ _ _ _)
    split at h
    · exact absurd h (elements_nul _ _ _ _ _ _ _ _)
    split at h
    · unfold strBody at h; simp at h
    split at h
    · next hc => subst hc; simp [literal] at h
    split at h
    · next hc => subst hc; simp [literal] at h
    split at h
    · next hc => subst hc; simp [literal] at h
    split at h
    · simp at h
    split at h
    · simp at h
    split at h
    · next hc =>
      unfold number at h
      rcases hc with hc | hc
      · subst hc; simp at h
      · have hcm : ¬ c = '-' := by rintro rfl; simp [isDigit] at hc
        simp only [List.head?_cons, Option.some.injEq, hcm, decide_false, Bool.false_eq_true, ite_false] at h
        split at h
        · next r' heq =>
          obtain ⟨rfl, rfl⟩ := List.cons.inj heq
          simp [numberTail, maxIntDigits] at h
          exact h.2.symm
        · next c' r' _ heq =>
          obtain ⟨rfl, rfl⟩ := List.cons.inj heq
          split at h
          · next h19 =>
            have hd0 : isDigit '\x00' = false := by simp [isDigit]
            simp only [List.takeWhile_cons, hc, ite_true, hd0, Bool.false_eq_true, ite_false, List.dropWhile_cons,
              numberTail, List.head?_cons, Option.some.injEq, List.length_singleton, maxIntDigits] at h
            simp at h
            exact h.2.symm
          · simp at h
        · next heq => simp at heq
    · simp at h

/-- **`parseChars_heads`**: a document json.rs's reader accepts does not start with NUL or U+FEFF and has no NUL
second. -/
theorem parseChars_heads (md : Mode) (cs : List Char) (v : Value) (h : parseChars md cs = .ok v) :
    (∀ t, cs ≠ '\x00' :: t) ∧ (∀ t, cs ≠ '\uFEFF' :: t) ∧ (∀ c t, cs ≠ c :: '\x00' :: t) := by
  unfold parseChars at h
  split at h
  · simp at h
  next v' r hv =>
  split at h
  · next hws =>
    refine ⟨fun t ht => ?_, fun t ht => ?_, fun c t ht => ?_⟩
    · subst ht; exact value_ws_nul md _ 0 _ t (ws_nul t) v' r hv
    · subst ht; exact value_ws_bom md _ 0 _ t (by simp [ws, isWs]) v' r hv
    · subst ht
      have := value_second_nul md _ 0 c t v' r hv
      subst this
      rw [ws_nul] at hws
      simp at hws
  · simp at h

/-! ### The agreement -/

theorem decodeSP_of_fromUTF8 (d : ByteArray) (s : String) (h : String.fromUTF8? d = some s) :
    decodeSP (d.toList.map UInt8.toNat) = some (s.toList.map Char.toNat) := by
  obtain ⟨hsc, hfl⟩ := Utf8.fromUTF8?_chars d s h
  rw [← hfl, decodeSP_flatten _ hsc]

/-- **`detect_parseWith`**: `detect_encoding` reads every document json.rs's reader accepts, in either mode, as
`utf-8`. -/
theorem detect_parseWith (md : Mode) (d : ByteArray) (v : Value) (h : parseWith md d = .ok v) :
    detectEncoding (d.toList.map UInt8.toNat) = .utf8 := by
  unfold parseWith at h
  split at h
  · simp at h
  next s hs =>
  obtain ⟨h0, hb, h1⟩ := parseChars_heads md s.toList v h
  have hinj : ∀ (l : List Char) (n : Nat) (x : List Nat), l.map Char.toNat = n :: x →
      ∃ c t', l = c :: t' ∧ c.toNat = n ∧ t'.map Char.toNat = x := by
    intro l n x hx
    cases l with
    | nil => simp at hx
    | cons c t' =>
      simp only [List.map_cons, List.cons.injEq] at hx
      exact ⟨c, t', rfl, hx.1, hx.2⟩
  apply detect_of_decodeSP _ _ (decodeSP_of_fromUTF8 d s hs)
  · intro t ht
    obtain ⟨c, t', hl, hc, -⟩ := hinj _ _ _ ht
    have : c = '\x00' := Char.toNat_inj.mp (by rw [hc]; rfl)
    subst this
    exact h0 t' hl
  · intro t ht
    obtain ⟨c, t', hl, hc, -⟩ := hinj _ _ _ ht
    have : c = '\uFEFF' := Char.toNat_inj.mp (by rw [hc]; rfl)
    subst this
    exact hb t' hl
  · intro n t ht
    obtain ⟨c, t', hl, -, ht'⟩ := hinj _ _ _ ht
    obtain ⟨c2, t2, hl2, hc2, -⟩ := hinj _ _ _ ht'
    have : c2 = '\x00' := Char.toNat_inj.mp (by rw [hc2]; rfl)
    subst this
    exact h1 c t2 (by rw [hl, hl2])

/-- **`detect_parse`**: `detect_encoding` reads every document `parse` accepts as `utf-8`. -/
theorem detect_parse (d : ByteArray) (v : Value) (h : parse d = .ok v) :
    detectEncoding (d.toList.map UInt8.toNat) = .utf8 := detect_parseWith _ d v h

/-- **`loads_parseWith`**: on every byte string, where json.rs's reader in mode `md` gives a value, CPython's
`json.loads` gives the embedded value, when the mode's nesting limit is within the recursion limit or the recursion
limit is past MAX_DEPTH. -/
theorem loads_parseWith (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit)
    (d : ByteArray) (v : Value) (h : parseWith md d = .ok v) : loads cfg d = .ok (embed v) :=
  loads_parseWith_utf8 md cfg hcfg d v h (detect_parseWith md d v h)

/-- **`loads_parse`**: on every byte string `parse` reads to a value, `json.loads` with a recursion limit past
json.rs's MAX_DEPTH (65536) gives the embedded value. -/
theorem loads_parse (cfg : Cfg) (hcfg : maxDepth < cfg.limit) (d : ByteArray) (v : Value) (h : parse d = .ok v) :
    loads cfg d = .ok (embed v) :=
  loads_parseWith _ cfg (Or.inr hcfg) d v h

/-- **`loads_parse_limit`**: at any recursion limit, `json.loads` agrees with json.rs's reader run with that limit
as its nesting limit (`parse` is the case `usizeMax`; `loads_parse` needs the limit past MAX_DEPTH because a document
`parse` accepts may nest to 65536, deeper than CPython's host limit). -/
theorem loads_parse_limit (cfg : Cfg) (d : ByteArray) (v : Value) (h : parseWith ⟨false, cfg.limit⟩ d = .ok v) :
    loads cfg d = .ok (embed v) :=
  loads_parseWith _ cfg (Or.inl (Nat.le_refl _)) d v h

/-- **`loads_parseUnique`**: on every byte string `parse_unique` reads to a value, `json.loads` with a recursion
limit of at least DECLARATION_MAX_NESTING (256) gives the embedded value. -/
theorem loads_parseUnique (cfg : Cfg) (hcfg : declarationMaxNesting ≤ cfg.limit) (d : ByteArray) (v : Value)
    (h : parseUnique d = .ok v) : loads cfg d = .ok (embed v) :=
  loads_parseWith _ cfg (Or.inl hcfg) d v h

/-! ### The nesting hypothesis `parse` needs, by example (evidence, not a certificate)

`{"a":[[1]],"a":1}` is read by `parse` to `{"a":1}`, which nests no container inside the object; `json.loads` with
a recursion limit of 1 still raises on the inner `[[`. So a limit on the returned value's nesting (`NestLe`) is not
a sufficient hypothesis for `loads_parse` on `parse`, whose duplicate keys hide the depth the scanner met; the
hypotheses above are on the reader's mode or on the limit itself. -/
example : decodeText ⟨1⟩ (word "{\"a\":[[1]],\"a\":1}") = .error .recursion := by
  simp [decodeText, word, pws, isPyWs, pvalue, pmembers, pstr, flush]

end Assure.PyJson
