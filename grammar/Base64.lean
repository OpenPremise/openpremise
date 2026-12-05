/-! A model of base64 stated from RFC 4648 (October 2006) section 4, and its canonical decode.

The model is §4's "Base 64 Encoding": the 65-character subset, Table 1 (the value of each of the 64 alphabet
characters), the 24-bit input group read as four concatenated 6-bit groups, most significant first, and the three
final-quantum cases (a 24-bit quantum gives four characters and no padding; an 8-bit one two characters and `==`; a
16-bit one three characters and `=`), with the unused low bits of the final quantum set to zero ("Zero bits are added
(on the right)"). `encode` is that encoding. `decode` accepts exactly the strings `encode` writes: length a multiple
of 4, alphabet characters only, `=` only as the last one or two characters, and the unused low bits of a padded final
group zero (§3.5, "Canonical Encoding": the pad bits MUST be set to zero by conforming encoders; a decoder MAY reject
an encoding whose pad bits are not zero, and this one does). The theorems prove, over every byte list and every
string, that `decode` inverts `encode` and that `decode` returns bytes only for a string `encode` writes. -/

namespace Assure.Base64

/-- RFC 4648 §4 Table 1, "The Base 64 Alphabet": the character for each value 0..63, in value order. -/
def alphabet : List Char :=
  ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V',
   'W', 'X', 'Y', 'Z', 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r',
   's', 't', 'u', 'v', 'w', 'x', 'y', 'z', '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '+', '/']

/-- §4, the pad character: "the '=' character is used to signify a special processing function (pad)". -/
def pad : Char := '='

theorem alphabet_length : alphabet.length = 64 := by simp [alphabet]

/-- §4 Table 1, the character that encodes a 6-bit value (taken mod 64, so every value has one). -/
def sym (v : Nat) : Char := alphabet[v % 64]'(by rw [alphabet_length]; exact Nat.mod_lt _ (by omega))

/-- §4 Table 1 read backwards: the value of an alphabet character, none for any other character (`=` included). -/
def val (c : Char) : Option Nat := if c ∈ alphabet then some (alphabet.idxOf c) else none

/-- §4, the 24-bit group of three bytes, "formed by concatenating 3 8-bit input groups" (first byte most
significant). -/
def group (a b c : Nat) : Nat := a * 65536 + b * 256 + c

/-- §4, the encoding: each 24-bit group as four 6-bit groups, each "used as an index into an array of 64 printable
characters"; a final 8-bit quantum as two characters and `==`, a final 16-bit quantum as three characters and `=`,
the missing low bits zero. -/
def encodeChars : List UInt8 → List Char
  | [] => []
  | [a] => [sym (group a.toNat 0 0 / 262144 % 64), sym (group a.toNat 0 0 / 4096 % 64), pad, pad]
  | [a, b] =>
    [sym (group a.toNat b.toNat 0 / 262144 % 64), sym (group a.toNat b.toNat 0 / 4096 % 64),
      sym (group a.toNat b.toNat 0 / 64 % 64), pad]
  | a :: b :: c :: rest =>
    [sym (group a.toNat b.toNat c.toNat / 262144 % 64), sym (group a.toNat b.toNat c.toNat / 4096 % 64),
      sym (group a.toNat b.toNat c.toNat / 64 % 64), sym (group a.toNat b.toNat c.toNat % 64)] ++ encodeChars rest

/-- §4, the base64 encoding of a byte list. -/
def encode (bs : List UInt8) : String := String.ofList (encodeChars bs)

/-- The three bytes of four 6-bit values (§4, the 24-bit group read back). -/
def bytes3 (v1 v2 v3 v4 : Nat) : List UInt8 :=
  let n := v1 * 262144 + v2 * 4096 + v3 * 64 + v4
  [UInt8.ofNat (n / 65536 % 256), UInt8.ofNat (n / 256 % 256), UInt8.ofNat (n % 256)]

/-- The final group: four alphabet characters, or two and `==` with the low 4 bits of the second value zero, or three
and `=` with the low 2 bits of the third value zero (§4's final-quantum cases with §3.5's zero pad bits). -/
def decodeLast (c1 c2 c3 c4 : Char) : Option (List UInt8) :=
  match val c1, val c2 with
  | some v1, some v2 =>
    if c3 = pad then
      if c4 = pad ∧ v2 % 16 = 0 then some [UInt8.ofNat (v1 * 4 + v2 / 16)] else none
    else
      match val c3 with
      | some v3 =>
        if c4 = pad then
          if v3 % 4 = 0 then some [UInt8.ofNat (v1 * 4 + v2 / 16), UInt8.ofNat (v2 % 16 * 16 + v3 / 4)] else none
        else
          match val c4 with
          | some v4 => some (bytes3 v1 v2 v3 v4)
          | none => none
      | none => none
  | _, _ => none

/-- The canonical decode of a character list: groups of four, every group but the last four alphabet characters,
the last as `decodeLast` reads it; none for a length not a multiple of 4. -/
def decodeChars : List Char → Option (List UInt8)
  | [] => some []
  | c1 :: c2 :: c3 :: c4 :: rest =>
    if rest = [] then decodeLast c1 c2 c3 c4
    else
      match val c1, val c2, val c3, val c4, decodeChars rest with
      | some v1, some v2, some v3, some v4, some r => some (bytes3 v1 v2 v3 v4 ++ r)
      | _, _, _, _, _ => none
  | _ => none

/-- RFC 4648 §4 padded standard base64, canonical: the bytes a string encodes, none for any other string. -/
def decode (s : String) : Option (List UInt8) := decodeChars s.toList

/-! ## Table 1 -/

/-- The bounded fact that Table 1's 64 characters are distinct, checked by evaluation on the closed table. -/
theorem alphabet_nodup : alphabet.Nodup := by decide

theorem val_sym (v : Nat) : val (sym v) = some (v % 64) := by
  have hl : v % 64 < alphabet.length := by rw [alphabet_length]; exact Nat.mod_lt _ (by omega)
  simp only [val, sym, List.getElem_mem, ↓reduceIte]
  rw [List.Nodup.idxOf_getElem alphabet_nodup _ hl]

theorem val_some {c : Char} {v : Nat} (h : val c = some v) : v < 64 ∧ sym v = c := by
  unfold val at h
  split at h
  · rename_i hm
    cases h
    have hlt : alphabet.idxOf c < alphabet.length := List.idxOf_lt_length_iff.mpr hm
    rw [alphabet_length] at hlt
    refine ⟨hlt, ?_⟩
    simp only [sym, Nat.mod_eq_of_lt hlt]
    exact List.getElem_idxOf (by rw [alphabet_length]; exact hlt)
  · cases h

theorem val_pad : val pad = none := by
  simp only [val, ite_eq_right_iff, reduceCtorEq, imp_false]
  decide

theorem sym_ne_pad (v : Nat) : sym v ≠ pad := by
  intro h
  have := val_sym v
  rw [h, val_pad] at this
  cases this

theorem sym_mem (v : Nat) : sym v ∈ alphabet := List.getElem_mem _

/-! ## The round trip -/

theorem ofNat_eq {k : Nat} {a : UInt8} (h : k = a.toNat) : UInt8.ofNat k = a := by
  rw [h]; exact UInt8.ofNat_toNat

theorem bytes3_group (a b c : UInt8) :
    bytes3 (group a.toNat b.toNat c.toNat / 262144 % 64) (group a.toNat b.toNat c.toNat / 4096 % 64)
      (group a.toNat b.toNat c.toNat / 64 % 64) (group a.toNat b.toNat c.toNat % 64) = [a, b, c] := by
  have ha := UInt8.toNat_lt a
  have hb := UInt8.toNat_lt b
  have hc := UInt8.toNat_lt c
  simp only [bytes3, group, List.cons.injEq, and_true]
  refine ⟨ofNat_eq ?_, ofNat_eq ?_, ofNat_eq ?_⟩ <;> omega

theorem decodeChars_last (c1 c2 c3 c4 : Char) : decodeChars [c1, c2, c3, c4] = decodeLast c1 c2 c3 c4 := by
  simp only [decodeChars, ↓reduceIte]

theorem decodeChars_cons4 {c1 c2 c3 c4 : Char} {v1 v2 v3 v4 : Nat} {rest : List Char} {r : List UInt8}
    (h1 : val c1 = some v1) (h2 : val c2 = some v2) (h3 : val c3 = some v3) (h4 : val c4 = some v4)
    (hr : rest ≠ []) (hd : decodeChars rest = some r) :
    decodeChars (c1 :: c2 :: c3 :: c4 :: rest) = some (bytes3 v1 v2 v3 v4 ++ r) := by
  simp only [decodeChars, hr, ↓reduceIte, h1, h2, h3, h4, hd]

theorem decodeLast_two {c1 c2 : Char} {v1 v2 : Nat} (h1 : val c1 = some v1) (h2 : val c2 = some v2)
    (h : v2 % 16 = 0) : decodeLast c1 c2 pad pad = some [UInt8.ofNat (v1 * 4 + v2 / 16)] := by
  simp only [decodeLast, h1, h2, ↓reduceIte, true_and, h]

theorem decodeLast_three {c1 c2 c3 : Char} {v1 v2 v3 : Nat} (h1 : val c1 = some v1) (h2 : val c2 = some v2)
    (h3 : val c3 = some v3) (hp : c3 ≠ pad) (h : v3 % 4 = 0) :
    decodeLast c1 c2 c3 pad = some [UInt8.ofNat (v1 * 4 + v2 / 16), UInt8.ofNat (v2 % 16 * 16 + v3 / 4)] := by
  simp only [decodeLast, h1, h2, h3, hp, ↓reduceIte, h]

theorem decodeLast_four {c1 c2 c3 c4 : Char} {v1 v2 v3 v4 : Nat} (h1 : val c1 = some v1) (h2 : val c2 = some v2)
    (h3 : val c3 = some v3) (h4 : val c4 = some v4) (hp3 : c3 ≠ pad) (hp4 : c4 ≠ pad) :
    decodeLast c1 c2 c3 c4 = some (bytes3 v1 v2 v3 v4) := by
  simp only [decodeLast, h1, h2, h3, h4, hp3, hp4, ↓reduceIte]

theorem decodeChars_encodeChars (bs : List UInt8) : decodeChars (encodeChars bs) = some bs := by
  induction bs using encodeChars.induct with
  | case1 => rfl
  | case2 a =>
    have ha := UInt8.toNat_lt a
    rw [encodeChars, decodeChars_last, decodeLast_two (val_sym _) (val_sym _) (by simp only [group]; omega)]
    exact congrArg (fun x => some [x]) (ofNat_eq (by simp only [group]; omega))
  | case3 a b =>
    have ha := UInt8.toNat_lt a
    have hb := UInt8.toNat_lt b
    rw [encodeChars, decodeChars_last,
      decodeLast_three (val_sym _) (val_sym _) (val_sym _) (sym_ne_pad _) (by simp only [group]; omega)]
    simp only [Option.some.injEq, List.cons.injEq, and_true]
    exact ⟨ofNat_eq (by simp only [group]; omega), ofNat_eq (by simp only [group]; omega)⟩
  | case4 a b c rest ih =>
    rw [encodeChars, List.cons_append, List.cons_append, List.cons_append, List.cons_append, List.nil_append]
    by_cases hr : encodeChars rest = []
    · have hr' : rest = [] := by
        cases rest with
        | nil => rfl
        | cons x xs =>
          cases xs with
          | nil => simp [encodeChars] at hr
          | cons y ys => cases ys <;> simp [encodeChars] at hr
      subst hr'
      rw [hr, decodeChars_last,
        decodeLast_four (val_sym _) (val_sym _) (val_sym _) (val_sym _) (sym_ne_pad _) (sym_ne_pad _),
        Nat.mod_mod, Nat.mod_mod, Nat.mod_mod, Nat.mod_mod, bytes3_group]
    · rw [decodeChars_cons4 (val_sym _) (val_sym _) (val_sym _) (val_sym _) hr ih,
        Nat.mod_mod, Nat.mod_mod, Nat.mod_mod, Nat.mod_mod, bytes3_group]
      rfl

/-- Theorem 1: `decode` inverts `encode` on every byte list. -/
theorem decode_encode (bs : List UInt8) : decode (encode bs) = some bs := by
  simp only [decode, encode, String.toList_ofList, decodeChars_encodeChars]

/-! ## Decode returns bytes only for a canonical string -/

theorem decodeLast_some {c1 c2 c3 c4 : Char} {bs : List UInt8} (h : decodeLast c1 c2 c3 c4 = some bs) :
    [c1, c2, c3, c4] = encodeChars bs := by
  unfold decodeLast at h
  split at h
  · rename_i v1 v2 h1 h2
    obtain ⟨hv1, hs1⟩ := val_some h1
    obtain ⟨hv2, hs2⟩ := val_some h2
    split at h
    · rename_i h3
      split at h
      · rename_i h4
        obtain ⟨h4, h16⟩ := h4
        cases h
        simp only [encodeChars, group, List.cons.injEq, and_true]
        refine ⟨?_, ?_, h3, h4⟩
        · rw [← hs1]; congr 1; simp only [UInt8.toNat_ofNat']; omega
        · rw [← hs2]; congr 1; simp only [UInt8.toNat_ofNat']; omega
      · cases h
    · rename_i h3
      split at h
      · rename_i v3 hv3'
        obtain ⟨hv3, hs3⟩ := val_some hv3'
        split at h
        · rename_i h4
          split at h
          · rename_i h44
            cases h
            simp only [encodeChars, group, List.cons.injEq, and_true]
            refine ⟨?_, ?_, ?_, h4⟩
            · rw [← hs1]; congr 1; simp only [UInt8.toNat_ofNat']; omega
            · rw [← hs2]; congr 1; simp only [UInt8.toNat_ofNat']; omega
            · rw [← hs3]; congr 1; simp only [UInt8.toNat_ofNat']; omega
          · cases h
        · rename_i h4
          split at h
          · rename_i v4 hv4'
            obtain ⟨hv4, hs4⟩ := val_some hv4'
            cases h
            simp only [bytes3, encodeChars, group, List.cons.injEq, and_true, List.append_nil]
            refine ⟨?_, ?_, ?_, ?_⟩
            · rw [← hs1]; congr 1; simp only [UInt8.toNat_ofNat']; omega
            · rw [← hs2]; congr 1; simp only [UInt8.toNat_ofNat']; omega
            · rw [← hs3]; congr 1; simp only [UInt8.toNat_ofNat']; omega
            · rw [← hs4]; congr 1; simp only [UInt8.toNat_ofNat']; omega
          · cases h
      · cases h
  · cases h

theorem encodeChars_bytes3_append {c1 c2 c3 c4 : Char} {v1 v2 v3 v4 : Nat} (h1 : val c1 = some v1)
    (h2 : val c2 = some v2) (h3 : val c3 = some v3) (h4 : val c4 = some v4) (r : List UInt8) :
    encodeChars (bytes3 v1 v2 v3 v4 ++ r) = [c1, c2, c3, c4] ++ encodeChars r := by
  obtain ⟨hv1, hs1⟩ := val_some h1
  obtain ⟨hv2, hs2⟩ := val_some h2
  obtain ⟨hv3, hs3⟩ := val_some h3
  obtain ⟨hv4, hs4⟩ := val_some h4
  simp only [bytes3, List.cons_append, List.nil_append, encodeChars, group, List.cons.injEq, and_true]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [← hs1]; congr 1; simp only [UInt8.toNat_ofNat']; omega
  · rw [← hs2]; congr 1; simp only [UInt8.toNat_ofNat']; omega
  · rw [← hs3]; congr 1; simp only [UInt8.toNat_ofNat']; omega
  · rw [← hs4]; congr 1; simp only [UInt8.toNat_ofNat']; omega

theorem decodeChars_some {cs : List Char} {bs : List UInt8} (h : decodeChars cs = some bs) :
    cs = encodeChars bs := by
  induction cs using decodeChars.induct generalizing bs with
  | case1 => simp only [decodeChars, Option.some.injEq] at h; subst h; rfl
  | case2 c1 c2 c3 c4 =>
    simp only [decodeChars, ↓reduceIte] at h
    exact decodeLast_some h
  | case3 c1 c2 c3 c4 rest hr v1 v2 v3 v4 r hrest h4 h3 h2 h1 ih =>
    simp only [decodeChars, hr, ↓reduceIte, h1, h2, h3, h4, hrest, Option.some.injEq] at h
    subst h
    rw [encodeChars_bytes3_append h1 h2 h3 h4, ← ih hrest]
    rfl
  | case4 c1 c2 c3 c4 rest hr _ _ =>
    simp only [decodeChars, hr, ↓reduceIte] at h
    cases h
  | case5 t hne1 hne2 =>
    rcases t with _ | ⟨x1, _ | ⟨x2, _ | ⟨x3, _ | ⟨x4, rest⟩⟩⟩⟩
    · exact (hne1 rfl).elim
    · simp [decodeChars] at h
    · simp [decodeChars] at h
    · simp [decodeChars] at h
    · exact (hne2 x1 x2 x3 x4 rest rfl).elim

/-- Theorem 2: a string `decode` accepts is the encoding of the bytes it returns. -/
theorem encode_of_decode {s : String} {bs : List UInt8} (h : decode s = some bs) : s = encode bs := by
  have := decodeChars_some h
  rw [encode, ← this, String.ofList_toList]

/-- Theorems 1 and 2 together: `decode s = some bs` exactly when `s` is `encode bs`. -/
theorem decode_eq_some_iff (s : String) (bs : List UInt8) : decode s = some bs ↔ s = encode bs :=
  ⟨encode_of_decode, fun h => h ▸ decode_encode bs⟩

/-- `decode` refuses every string that is not the encoding of some byte list. -/
theorem decode_eq_none_iff (s : String) : decode s = none ↔ ∀ bs, s ≠ encode bs := by
  constructor
  · intro h bs he
    rw [he, decode_encode] at h
    cases h
  · intro h
    cases hd : decode s with
    | none => rfl
    | some bs => exact absurd (encode_of_decode hd) (h bs)

/-! ## Non-zero pad bits are refused

§3.5: a final group whose unused low bits are not zero is not canonical. Wherever it ends a string, `decode` refuses
it, whatever precedes it. -/

theorem decodeLast_pad2 {c1 c2 : Char} {v2 : Nat} (h2 : val c2 = some v2) (hb : v2 % 16 ≠ 0) :
    decodeLast c1 c2 pad pad = none := by
  unfold decodeLast
  split <;> simp_all

theorem decodeLast_pad1 {c1 c2 c3 : Char} {v3 : Nat} (h3 : val c3 = some v3) (hb : v3 % 4 ≠ 0) :
    decodeLast c1 c2 c3 pad = none := by
  unfold decodeLast
  have h3p : c3 ≠ pad := fun h => by rw [h, val_pad] at h3; cases h3
  split <;> simp_all

theorem decodeChars_append_none {c1 c2 c3 c4 : Char} (h : decodeLast c1 c2 c3 c4 = none) :
    ∀ cs : List Char, decodeChars (cs ++ [c1, c2, c3, c4]) = none
  | [] => by simpa [decodeChars] using h
  | [_] => by simp [decodeChars]
  | [_, _] => by simp [decodeChars]
  | [_, _, _] => by simp [decodeChars]
  | x1 :: x2 :: x3 :: x4 :: rest => by
    have ih := decodeChars_append_none h rest
    simp only [List.cons_append, decodeChars, List.append_eq_nil_iff, reduceCtorEq, and_false, ↓reduceIte, ih]
    split <;> simp_all

/-- A string ending in two characters and `==` whose second character's low 4 bits are not zero is refused. -/
theorem decode_pad2_refuses (cs : List Char) (c1 c2 : Char) (v2 : Nat) (h2 : val c2 = some v2)
    (hb : v2 % 16 ≠ 0) : decode (String.ofList (cs ++ [c1, c2, pad, pad])) = none := by
  rw [decode, String.toList_ofList]
  exact decodeChars_append_none (decodeLast_pad2 h2 hb) cs

/-- A string ending in three characters and `=` whose third character's low 2 bits are not zero is refused. -/
theorem decode_pad1_refuses (cs : List Char) (c1 c2 c3 : Char) (v3 : Nat) (h3 : val c3 = some v3)
    (hb : v3 % 4 ≠ 0) : decode (String.ofList (cs ++ [c1, c2, c3, pad])) = none := by
  rw [decode, String.toList_ofList]
  exact decodeChars_append_none (decodeLast_pad1 h3 hb) cs

/-! ## The permissive decode (§3.5's pad bits ignored)

The same reading with the pad-bit checks left out: §4's decoding where a non-zero pad bit is dropped rather than
refused (§3.5 allows a decoder that does not reject it). It agrees with `decode` wherever `decode` returns bytes, and
it also reads the non-canonical final groups. -/

/-- `decodeLast` without §3.5's zero pad bits. -/
def decodeLastLax (c1 c2 c3 c4 : Char) : Option (List UInt8) :=
  match val c1, val c2 with
  | some v1, some v2 =>
    if c3 = pad then
      if c4 = pad then some [UInt8.ofNat (v1 * 4 + v2 / 16)] else none
    else
      match val c3 with
      | some v3 =>
        if c4 = pad then some [UInt8.ofNat (v1 * 4 + v2 / 16), UInt8.ofNat (v2 % 16 * 16 + v3 / 4)]
        else
          match val c4 with
          | some v4 => some (bytes3 v1 v2 v3 v4)
          | none => none
      | none => none
  | _, _ => none

/-- `decodeChars` with `decodeLastLax` for the final group. -/
def decodeCharsLax : List Char → Option (List UInt8)
  | [] => some []
  | c1 :: c2 :: c3 :: c4 :: rest =>
    if rest = [] then decodeLastLax c1 c2 c3 c4
    else
      match val c1, val c2, val c3, val c4, decodeCharsLax rest with
      | some v1, some v2, some v3, some v4, some r => some (bytes3 v1 v2 v3 v4 ++ r)
      | _, _, _, _, _ => none
  | _ => none

/-- The permissive decode of a string. -/
def decodeLax (s : String) : Option (List UInt8) := decodeCharsLax s.toList

theorem decodeLastLax_of_decodeLast {c1 c2 c3 c4 : Char} {bs : List UInt8}
    (h : decodeLast c1 c2 c3 c4 = some bs) : decodeLastLax c1 c2 c3 c4 = some bs := by
  unfold decodeLast at h
  unfold decodeLastLax
  split at h
  · split at h
    · rename_i h3
      rw [ite_eq_left h3]
      split at h
      · rename_i h4
        rw [ite_eq_left h4.1]
        exact h
      · cases h
    · rename_i h3
      rw [ite_eq_right h3]
      split at h
      · split at h
        · rename_i h4
          rw [ite_eq_left h4]
          split at h
          · exact h
          · cases h
        · rename_i h4
          rw [ite_eq_right h4]
          exact h
      · cases h
  · cases h

theorem decodeCharsLax_of_decodeChars {cs : List Char} {bs : List UInt8} (h : decodeChars cs = some bs) :
    decodeCharsLax cs = some bs := by
  induction cs using decodeChars.induct generalizing bs with
  | case1 => simpa [decodeChars, decodeCharsLax] using h
  | case2 c1 c2 c3 c4 =>
    simp only [decodeChars, ↓reduceIte] at h
    simpa [decodeCharsLax] using decodeLastLax_of_decodeLast h
  | case3 c1 c2 c3 c4 rest hr v1 v2 v3 v4 r hrest h4 h3 h2 h1 ih =>
    simp only [decodeChars, hr, ↓reduceIte, h1, h2, h3, h4, hrest, Option.some.injEq] at h
    simp only [decodeCharsLax, hr, ↓reduceIte, h1, h2, h3, h4, ih hrest, h]
  | case4 c1 c2 c3 c4 rest hr _ _ =>
    simp only [decodeChars, hr, ↓reduceIte] at h
    cases h
  | case5 t hne1 hne2 =>
    rcases t with _ | ⟨x1, _ | ⟨x2, _ | ⟨x3, _ | ⟨x4, rest⟩⟩⟩⟩
    · exact (hne1 rfl).elim
    · simp [decodeChars] at h
    · simp [decodeChars] at h
    · simp [decodeChars] at h
    · exact (hne2 x1 x2 x3 x4 rest rfl).elim

/-- Wherever `decode` returns bytes, the permissive decode returns the same bytes. -/
theorem decodeLax_of_decode {s : String} {bs : List UInt8} (h : decode s = some bs) : decodeLax s = some bs :=
  decodeCharsLax_of_decodeChars h

/-! ## The shape of the encoding -/

theorem encodeChars_length (bs : List UInt8) : (encodeChars bs).length = 4 * ((bs.length + 2) / 3) := by
  induction bs using encodeChars.induct with
  | case1 => rfl
  | case2 a => simp [encodeChars]
  | case3 a b => simp [encodeChars]
  | case4 a b c rest ih =>
    simp only [encodeChars, List.length_append, List.length_cons, List.length_nil, ih]
    omega

/-- Theorem 3, length: four characters for every started 3-byte group. -/
theorem encode_length (bs : List UInt8) : (encode bs).length = 4 * ((bs.length + 2) / 3) := by
  rw [encode, String.length_ofList, encodeChars_length]

theorem encodeChars_mem (bs : List UInt8) : ∀ c ∈ encodeChars bs, c ∈ alphabet ∨ c = pad := by
  induction bs using encodeChars.induct with
  | case1 => simp [encodeChars]
  | case2 a => simp only [encodeChars]; simp [sym_mem]
  | case3 a b => simp only [encodeChars]; simp [sym_mem]
  | case4 a b c rest ih =>
    simp only [encodeChars, List.mem_append]
    intro x hx
    rcases hx with hx | hx
    · simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
      rcases hx with rfl | rfl | rfl | rfl <;> exact Or.inl (sym_mem _)
    · exact ih x hx

/-- Theorem 3, characters: every character of an encoding is in Table 1 or is `=`. -/
theorem encode_mem (bs : List UInt8) : ∀ c ∈ (encode bs).toList, c ∈ alphabet ∨ c = pad := by
  rw [encode, String.toList_ofList]
  exact encodeChars_mem bs

/-! ## What kernel/src/base64.rs's `decode` would have to satisfy

`pub fn decode(s: &str) -> Option<Vec<u8>>`. Given a denotation of that function as a Lean function from the
string's text to the returned bytes (`None` as `none`, the `Vec<u8>`'s elements in order), being this model is the
following statement. It is a definition only: no Rust semantics is modelled here. -/

/-- `rustDecode` (the meaning of base64.rs's `decode` under a semantics of Rust) is this model's `decode` on every
string. -/
def RustDecodeIsModel (rustDecode : String → Option (List UInt8)) : Prop := ∀ s : String, rustDecode s = decode s

/-- The permissive counterpart: `rustDecode` is `decodeLax` on every string (the statement a decoder that ignores
§3.5's pad bits would meet instead). -/
def RustDecodeIsLaxModel (rustDecode : String → Option (List UInt8)) : Prop :=
  ∀ s : String, rustDecode s = decodeLax s

/-! ## Conformance (evidence, not certificates)

Each `example` evaluates the model on one closed input. RFC 4648 §10's test vectors, then bytes whose encodings
CPython 3.14.8's `base64.b64encode` printed. -/

example : encode [] = "" := by rfl
example : encode [102] = "Zg==" := by rfl
example : encode [102, 111] = "Zm8=" := by rfl
example : encode [102, 111, 111] = "Zm9v" := by rfl
example : encode [102, 111, 111, 98] = "Zm9vYg==" := by rfl
example : encode [102, 111, 111, 98, 97] = "Zm9vYmE=" := by rfl
example : encode [102, 111, 111, 98, 97, 114] = "Zm9vYmFy" := by rfl

example : encode [0] = "AA==" := by rfl
example : encode [255] = "/w==" := by rfl
example : encode [0, 0] = "AAA=" := by rfl
example : encode [255, 255] = "//8=" := by rfl
example : encode [0, 0, 0] = "AAAA" := by rfl
example : encode [255, 255, 255] = "////" := by rfl
example : encode [20, 251, 156, 3, 217, 126] = "FPucA9l+" := by rfl
example : encode [251, 255] = "+/8=" := by rfl
example : encode [65, 10] = "QQo=" := by rfl

example : decode "Zm9vYmFy" = some [102, 111, 111, 98, 97, 114] := by rfl
example : decode "Zm8=" = some [102, 111] := by rfl
example : decode "Zg==" = some [102] := by rfl
example : decode "" = some [] := by rfl

-- §3.5 non-canonical final groups (CPython 3.14.8's `binascii.a2b_base64(strict_mode=True)` reads both, as `A` and
-- `fo`): refused by `decode`, read by `decodeLax`.
example : decode "QR==" = none := by rfl
example : decodeLax "QR==" = some [65] := by rfl
example : decode "Zm9=" = none := by rfl
example : decodeLax "Zm9=" = some [102, 111] := by rfl

-- Refusals: a length not a multiple of 4, `=` before the final group or as a group's first two characters, a
-- character outside Table 1 (the URL-safe `-` and `_`, white space).
example : decode "Zg=" = none := by rfl
example : decode "Zg==Zg==" = none := by rfl
example : decode "Z===" = none := by rfl
example : decode "====" = none := by rfl
example : decode "-_8=" = none := by rfl
example : decode "Zm9v\n" = none := by rfl
example : decode "Zm 9" = none := by rfl

end Assure.Base64
