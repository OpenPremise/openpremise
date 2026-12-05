import grammar.K1Texts

/-! A model of UTF-8 stated from the standards, and K1's decode-error definitions proved against it.

The model is RFC 3629 (November 2003) and The Unicode Standard, Version 16.0.0, chapter 3: a Unicode scalar value
(§3.9 D76: 0..0xD7FF or 0xE000..0x10FFFF), its UTF-8 bit distribution (§3.9 Table 3-6; RFC 3629 §3), a well-formed
code unit sequence as the concatenation of the encodings of a list of scalar values (§3.9 D92 and D85; RFC 3629 §4),
a well-formed prefix of one character (§3.9 D93b's "initial subsequence of a well-formed code unit sequence"), and
the first error's maximal subpart (§3.9 D93b, "U+FFFD Substitution of Maximal Subparts"): its start, its length, or
the end of data. Nothing here is computed from Table 3-7's ranges; the theorems prove that K1Spec's `contRanges`
(Table 3-7) and its scan, and core's `ByteArray.validateUTF8` and `String.fromUTF8?`, compute this model on every
byte list. -/

namespace Assure.Utf8

open Assure.K1Texts

/-- §3.9 D76, a Unicode scalar value: a code point that is not a surrogate (0xD800..0xDFFF), at most 0x10FFFF. -/
def IsScalar (c : Nat) : Prop := c < 0x110000 ∧ (c < 0xD800 ∨ 0xDFFF < c)

/-- §3.9 Table 3-6 (RFC 3629 §3), the bytes of one code point's UTF-8 form, by the bit distribution: 7, 11, 16 or 21
bits, the lead byte 0xxxxxxx, 110xxxxx, 1110xxxx or 11110xxx and each continuation byte 10xxxxxx. -/
def encode (c : Nat) : List Nat :=
  if c < 0x80 then [c]
  else if c < 0x800 then [0xC0 + c / 64, 0x80 + c % 64]
  else if c < 0x10000 then [0xE0 + c / 4096, 0x80 + c / 64 % 64, 0x80 + c % 64]
  else [0xF0 + c / 262144, 0x80 + c / 4096 % 64, 0x80 + c / 64 % 64, 0x80 + c % 64]

/-- §3.9 D85a/D92, the bytes are one well-formed code unit sequence: the UTF-8 form of one scalar value. -/
def EncodesChar (s : List UInt8) : Prop := ∃ c, IsScalar c ∧ s.map UInt8.toNat = encode c

/-- §3.9 D92 (RFC 3629 §4, `UTF8-octets = *( UTF8-char )`), the bytes are well-formed UTF-8: the concatenation of
the UTF-8 forms of a list of scalar values. -/
def WellFormed (l : List UInt8) : Prop :=
  ∃ cs : List Nat, (∀ c ∈ cs, IsScalar c) ∧ l.map UInt8.toNat = (cs.map encode).flatten

/-- §3.9 D93b, a non-empty initial subsequence of one well-formed code unit sequence. -/
def IsCharPrefix (s : List UInt8) : Prop := s ≠ [] ∧ ∃ t, EncodesChar (s ++ t)

/-- The first offset where no well-formed prefix extends: the bytes before `p` are well-formed and no longer prefix
is. On ill-formed bytes this is where the first maximal subpart starts (Rust's `valid_up_to`). -/
def IsErrorStart (l : List UInt8) (p : Nat) : Prop :=
  p ≤ l.length ∧ WellFormed (l.take p) ∧ ∀ q, p < q → q ≤ l.length → ¬ WellFormed (l.take q)

/-- **The first error's report** (§3.9 D93b, "U+FFFD Substitution of Maximal Subparts"), on ill-formed bytes: the
start `p` (`IsErrorStart`), and `none` when the bytes from `p` to the end of data are an initial subsequence of one
well-formed sequence (the data ends inside a character), otherwise `some k` with `k` the length of the maximal
subpart from `p`: the longest initial subsequence of a well-formed sequence there, or 1 when there is none. -/
def IsReport (l : List UInt8) (p : Nat) (len : Option Nat) : Prop :=
  ¬ WellFormed l ∧ IsErrorStart l p ∧
  match len with
  | none => IsCharPrefix (l.drop p)
  | some k => ¬ IsCharPrefix (l.drop p) ∧ 1 ≤ k ∧ (k = 1 ∨ IsCharPrefix ((l.drop p).take k)) ∧
      ∀ j, k < j → j ≤ (l.drop p).length → ¬ IsCharPrefix ((l.drop p).take j)

/-! ## One character: Table 3-6's forms are Table 3-7's sequences -/

theorem encode_cases (c : Nat) (hc : IsScalar c) :
    (c < 0x80 ∧ encode c = [c]) ∨
    (0x80 ≤ c ∧ c < 0x800 ∧ encode c = [0xC0 + c / 64, 0x80 + c % 64]) ∨
    (0x800 ≤ c ∧ c < 0x10000 ∧ encode c = [0xE0 + c / 4096, 0x80 + c / 64 % 64, 0x80 + c % 64]) ∨
    (0x10000 ≤ c ∧ c < 0x110000 ∧
      encode c = [0xF0 + c / 262144, 0x80 + c / 4096 % 64, 0x80 + c / 64 % 64, 0x80 + c % 64]) := by
  unfold encode
  unfold IsScalar at hc
  repeat' split
  all_goals simp
  all_goals omega

theorem encode_ne_nil (c : Nat) : encode c ≠ [] := by
  unfold encode; repeat' split
  all_goals simp

/-- **One character**: the bytes are the UTF-8 form of a scalar value exactly when Table 3-7 (K1Spec's `contRanges`
for the lead byte) admits them, with exactly as many continuation bytes as it lists. -/
theorem encodesChar_iff (w : UInt8) (xs : List UInt8) :
    EncodesChar (w :: xs) ↔
      ∃ rs, K1Spec.contRanges w.toNat = some rs ∧ xs.length = rs.length ∧ contOk rs xs = true := by
  have hw := w.toNat_lt
  constructor
  · rintro ⟨c, hc, he⟩
    rcases encode_cases c hc with ⟨h1, h2⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩
    all_goals first | rw [h2] at he | rw [h3] at he
    all_goals unfold IsScalar at hc
    all_goals rcases xs with _ | ⟨x, _ | ⟨y, _ | ⟨z, _ | ⟨u, xs⟩⟩⟩⟩
    all_goals try simp only [List.map_cons, List.map_nil, List.cons.injEq, reduceCtorEq, and_false,
      and_true] at he
    all_goals rcases cr_spec w.toNat with ⟨hr, hcr⟩ | ⟨hr, hcr⟩ | ⟨hr, hcr⟩ | ⟨hr, hcr⟩ | ⟨hr, hcr⟩ | ⟨hr, hcr⟩ |
      ⟨hr, hcr⟩ | ⟨hr, hcr⟩ | ⟨hr, hcr⟩
    all_goals first | omega | refine ⟨_, hcr, rfl, ?_⟩
    all_goals simp only [contOk, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq]
    all_goals omega
  · rintro ⟨rs, hcr, hl, hok⟩
    rcases cr_spec w.toNat with ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ |
      ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩
    all_goals rw [hc] at hcr
    all_goals simp only [reduceCtorEq, Option.some.injEq] at hcr
    all_goals subst hcr
    all_goals rcases xs with _ | ⟨x, _ | ⟨y, _ | ⟨z, _ | ⟨u, xs⟩⟩⟩⟩
    all_goals try simp at hl
    all_goals simp only [contOk, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq] at hok
    all_goals first
      | (refine ⟨w.toNat, ⟨by omega, by omega⟩, ?_⟩
         simp [encode, hr]; done)
      | (refine ⟨(w.toNat - 0xC0) * 64 + (x.toNat - 0x80), ⟨by omega, by omega⟩, ?_⟩
         simp only [encode, List.map]
         repeat' split
         all_goals first | omega | (simp only [List.cons.injEq, and_true]; omega)
         done)
      | (refine ⟨(w.toNat - 0xE0) * 4096 + (x.toNat - 0x80) * 64 + (y.toNat - 0x80), ⟨by omega, by omega⟩, ?_⟩
         simp only [encode, List.map]
         repeat' split
         all_goals first | omega | (simp only [List.cons.injEq, and_true]; omega)
         done)
      | (refine ⟨(w.toNat - 0xF0) * 262144 + (x.toNat - 0x80) * 4096 + (y.toNat - 0x80) * 64 + (z.toNat - 0x80),
           ⟨by omega, by omega⟩, ?_⟩
         simp only [encode, List.map]
         repeat' split
         all_goals first | omega | (simp only [List.cons.injEq, and_true]; omega)
         done)

/-! ## Well-formed bytes are K1Spec's scan without an error, and core's `validateUTF8` -/

theorem contOk_append (rs : List (Nat × Nat)) (xs ys : List UInt8) (h : xs.length = rs.length) :
    contOk rs (xs ++ ys) = contOk rs xs := by
  induction rs generalizing xs with
  | nil => cases xs with
    | nil => simp [contOk]
    | cons _ _ => simp at h
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases xs with
    | nil => simp at h
    | cons x xs => simp only [List.cons_append, contOk]; rw [ih xs (by simpa using h)]

theorem contOk_len (rs : List (Nat × Nat)) (l : List UInt8) (h : contOk rs l = true) : rs.length ≤ l.length := by
  induction rs generalizing l with
  | nil => simp
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [contOk] at h
    | cons x xs =>
      simp only [contOk, Bool.and_eq_true] at h
      have := ih xs h.2; simp; omega

theorem contOk_take (rs : List (Nat × Nat)) (l : List UInt8) (h : contOk rs l = true) :
    contOk rs (l.take rs.length) = true := by
  have hl := contOk_len rs l h
  rw [← contOk_append rs (l.take rs.length) (l.drop rs.length) (by simp; omega), List.take_append_drop]
  exact h

theorem wellFormed_nil : WellFormed [] := ⟨[], by simp, rfl⟩

/-- **Unique decoding, one step**: well-formed bytes start with a Table 3-7 sequence (its length fixed by the lead
byte) and continue well-formed; the decomposition of D92 is the greedy one. -/
theorem wellFormed_cons (w : UInt8) (rest : List UInt8) :
    WellFormed (w :: rest) ↔ ∃ rs, K1Spec.contRanges w.toNat = some rs ∧ contOk rs rest = true ∧
      WellFormed (rest.drop rs.length) := by
  constructor
  · rintro ⟨cs, hcs, he⟩
    cases cs with
    | nil => simp at he
    | cons c cs =>
      have he' : List.map UInt8.toNat (w :: rest) = encode c ++ (cs.map encode).flatten := by rw [he]; simp
      obtain ⟨l₁, l₂, hl, h1, h2⟩ := List.map_eq_append_iff.1 he'
      cases l₁ with
      | nil => exact absurd (by simpa using h1.symm) (encode_ne_nil c)
      | cons w' xs =>
        simp only [List.cons_append, List.cons.injEq] at hl
        obtain ⟨rfl, rfl⟩ := hl
        obtain ⟨rs, hcr, hlen, hok⟩ := (encodesChar_iff _ xs).1 ⟨c, hcs c (by simp), h1⟩
        refine ⟨rs, hcr, by rw [contOk_append rs xs l₂ hlen]; exact hok, ?_⟩
        rw [← hlen, List.drop_left]
        exact ⟨cs, fun c' hc' => hcs c' (by simp [hc']), h2⟩
  · rintro ⟨rs, hcr, hok, cs, hcs, he⟩
    have hl := contOk_len rs rest hok
    obtain ⟨c, hc, hce⟩ :=
      (encodesChar_iff w (rest.take rs.length)).2 ⟨rs, hcr, by simp; omega, contOk_take rs rest hok⟩
    refine ⟨c :: cs, ?_, ?_⟩
    · intro c' hc'
      simp only [List.mem_cons] at hc'
      rcases hc' with rfl | hc'
      · exact hc
      · exact hcs c' hc'
    · rw [← List.take_append_drop rs.length rest, ← List.cons_append, List.map_append, hce, he]
      simp

/-- K1Spec's scan (with fuel for every byte) finds no error exactly on well-formed bytes. -/
theorem decodeScan_none_iff (f : Nat) : ∀ (l : List UInt8) (p : Nat), l.length ≤ f →
    (K1Spec.decodeScan f l p = none ↔ WellFormed l) := by
  induction f with
  | zero =>
    intro l p hl
    cases l with
    | nil => simp [K1Spec.decodeScan, wellFormed_nil]
    | cons _ _ => simp at hl
  | succ f ih =>
    intro l p hl
    cases l with
    | nil => simp [K1Spec.decodeScan, wellFormed_nil]
    | cons b bs =>
      rw [wellFormed_cons]
      simp only [K1Spec.decodeScan]
      cases hc : K1Spec.contRanges b.toNat with
      | none => simp
      | some rs =>
        cases hm : K1Spec.contMatch rs bs 1 with
        | ok rest =>
          have hok := (contMatch_ok_iff rs bs 1).1 ⟨rest, hm⟩
          have hr := contMatch_ok rs bs 1 rest hm
          simp only [hm, Option.some.injEq, exists_eq_left', hok, true_and]
          rw [← hr]
          exact ih rest _ (by rw [hr]; simp at hl ⊢; omega)
        | short =>
          have : contOk rs bs = false := by
            cases h : contOk rs bs with
            | false => rfl
            | true => obtain ⟨r, hr⟩ := (contMatch_ok_iff rs bs 1).2 h; rw [hm] at hr; cases hr
          simp [hm, this]
        | bad i =>
          have : contOk rs bs = false := by
            cases h : contOk rs bs with
            | false => rfl
            | true => obtain ⟨r, hr⟩ := (contMatch_ok_iff rs bs 1).2 h; rw [hm] at hr; cases hr
          simp [hm, this]

theorem toList_length (d : ByteArray) : d.toList.length = d.size := by
  rw [toList_eq_data]; simp

/-- **K1Spec's decode error is absent exactly on the model's well-formed bytes.** -/
theorem utf8DecodeError_none_iff (d : ByteArray) : K1Spec.utf8DecodeError d = none ↔ WellFormed d.toList :=
  decodeScan_none_iff d.size d.toList 0 (Nat.le_of_eq (toList_length d))

/-- **`ByteArray.validateUTF8` decides the model**: core's validity check accepts exactly the well-formed UTF-8 of
§3.9 D92 / RFC 3629 §4. -/
theorem validateUTF8_iff (d : ByteArray) : d.validateUTF8 = true ↔ WellFormed d.toList := by
  have h := utf8DecodeError_isSome_iff d
  rw [← utf8DecodeError_none_iff]
  cases hs : K1Spec.utf8DecodeError d with
  | none =>
    rw [hs, Option.isSome_none] at h
    cases hv : d.validateUTF8
    · rw [hv] at h; cases h
    · simp
  | some e =>
    rw [hs, Option.isSome_some] at h
    cases hv : d.validateUTF8
    · simp
    · rw [hv] at h; cases h

/-- **`String.fromUTF8?` is the model's acceptance, decoding to the bytes**: it returns a string exactly on
well-formed bytes, and that string's UTF-8 form is the bytes themselves. -/
theorem fromUTF8?_isSome_iff (d : ByteArray) : (String.fromUTF8? d).isSome ↔ WellFormed d.toList := by
  rw [← validateUTF8_iff, ByteArray.validateUTF8_eq_true_iff]
  unfold String.fromUTF8?
  split <;> simp_all

theorem fromUTF8?_toUTF8 (d : ByteArray) (s : String) (h : String.fromUTF8? d = some s) : s.toUTF8 = d := by
  unfold String.fromUTF8? at h
  split at h
  · simp only [Option.some.injEq] at h; subst h; rfl
  · simp at h

/-! ## The first error's report: K1Spec's scan computes §3.9's maximal subpart -/

theorem take_len_add (s l : List UInt8) (i : Nat) : (s ++ l).take (s.length + i) = s ++ l.take i := by
  induction s with
  | nil => simp
  | cons x s ih => rw [List.length_cons, Nat.add_right_comm, List.cons_append, List.take_succ_cons, ih]; rfl

theorem drop_len_add (s l : List UInt8) (i : Nat) : (s ++ l).drop (s.length + i) = l.drop i := by
  induction s with
  | nil => simp
  | cons x s ih => rw [List.length_cons, Nat.add_right_comm, List.cons_append, List.drop_succ_cons, ih]

theorem encodesChar_ne_nil (s : List UInt8) (h : EncodesChar s) : s ≠ [] := by
  rintro rfl
  obtain ⟨c, _, he⟩ := h
  exact encode_ne_nil c (by simpa using he.symm)

/-- After one character, the rest decides well-formedness (unique decoding). -/
theorem wellFormed_char_append (s m : List UInt8) (hs : EncodesChar s) : WellFormed (s ++ m) ↔ WellFormed m := by
  cases s with
  | nil => exact absurd rfl (encodesChar_ne_nil _ hs)
  | cons w xs =>
    obtain ⟨rs, hcr, hlen, hok⟩ := (encodesChar_iff w xs).1 hs
    rw [List.cons_append, wellFormed_cons]
    constructor
    · rintro ⟨rs', hcr', _, hwf⟩
      rw [hcr] at hcr'
      simp only [Option.some.injEq] at hcr'
      subst hcr'
      rwa [← hlen, List.drop_left] at hwf
    · intro hm
      refine ⟨rs, hcr, by rw [contOk_append rs xs m hlen]; exact hok, ?_⟩
      rwa [← hlen, List.drop_left]

theorem contOk_take_take (rs : List (Nat × Nat)) (l : List UInt8) (h : contOk rs l = true) (m : Nat) :
    contOk (rs.take m) (l.take m) = true := by
  induction rs generalizing l m with
  | nil => simp [contOk]
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [contOk] at h
    | cons x xs =>
      cases m with
      | zero => simp [contOk]
      | succ m =>
        simp only [contOk, Bool.and_eq_true] at h
        simp only [List.take_succ_cons, contOk, Bool.and_eq_true]
        exact ⟨h.1, ih xs h.2 m⟩

/-- The low end of each range, as bytes: a completion of a prefix to a whole sequence. -/
def lows (rs : List (Nat × Nat)) : List UInt8 := rs.map (fun r => UInt8.ofNat r.1)

theorem contOk_lows (rs : List (Nat × Nat)) (h : ∀ r ∈ rs, r.1 ≤ r.2 ∧ r.1 < 256) : contOk rs (lows rs) = true := by
  induction rs with
  | nil => simp [contOk]
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    have h0 := h (lo, hi) (by simp)
    have ih' := ih (fun r hr => h r (by simp [hr]))
    have hv : (UInt8.ofNat lo).toNat = lo := UInt8.toNat_ofNat_of_lt' (by simp [UInt8.size]; omega)
    simp only [lows, List.map_cons, contOk, Bool.and_eq_true, decide_eq_true_eq] at ih' ⊢
    exact ⟨by rw [hv]; exact ⟨Nat.le_refl _, h0.1⟩, ih'⟩

theorem contOk_complete (rs : List (Nat × Nat)) (xs : List UInt8) (hl : xs.length ≤ rs.length)
    (h : contOk (rs.take xs.length) xs = true) (hr : ∀ r ∈ rs, r.1 ≤ r.2 ∧ r.1 < 256) :
    contOk rs (xs ++ lows (rs.drop xs.length)) = true := by
  induction xs generalizing rs with
  | nil => simpa using contOk_lows rs hr
  | cons x xs ih =>
    cases rs with
    | nil => simp at hl
    | cons r rs =>
      obtain ⟨lo, hi⟩ := r
      simp only [List.length_cons, List.take_succ_cons, contOk, Bool.and_eq_true] at h
      simp only [List.cons_append, List.length_cons, List.drop_succ_cons, contOk, Bool.and_eq_true]
      exact ⟨h.1, ih rs (by simp at hl; omega) h.2 (fun r' hr' => hr r' (by simp [hr']))⟩

theorem contOk_prefix (rs : List (Nat × Nat)) (xs t : List UInt8) (h : contOk rs (xs ++ t) = true) :
    contOk (rs.take xs.length) xs = true := by
  have := contOk_take_take rs (xs ++ t) h xs.length
  rwa [List.take_left] at this

theorem contRanges_bounds (n : Nat) (rs : List (Nat × Nat)) (h : K1Spec.contRanges n = some rs) :
    ∀ r ∈ rs, r.1 ≤ r.2 ∧ r.1 < 256 := by
  rcases cr_spec n with ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩ | ⟨_, hc⟩
  all_goals rw [hc] at h
  all_goals simp only [reduceCtorEq, Option.some.injEq] at h
  all_goals subst h
  all_goals simp

/-- **A prefix of one character** (§3.9 D93b) is a lead byte Table 3-7 admits followed by no more continuation
bytes than it lists, each in its range. -/
theorem isCharPrefix_cons (w : UInt8) (xs : List UInt8) :
    IsCharPrefix (w :: xs) ↔
      ∃ rs, K1Spec.contRanges w.toNat = some rs ∧ xs.length ≤ rs.length ∧ contOk (rs.take xs.length) xs = true := by
  constructor
  · rintro ⟨_, t, ht⟩
    rw [List.cons_append] at ht
    obtain ⟨rs, hcr, hlen, hok⟩ := (encodesChar_iff w (xs ++ t)).1 ht
    have hl : xs.length ≤ rs.length := by rw [← hlen]; simp
    exact ⟨rs, hcr, hl, contOk_prefix rs xs t hok⟩
  · rintro ⟨rs, hcr, hl, hok⟩
    refine ⟨by simp, lows (rs.drop xs.length), ?_⟩
    rw [List.cons_append, encodesChar_iff]
    refine ⟨rs, hcr, by simp [lows]; omega, contOk_complete rs xs hl hok (contRanges_bounds _ rs hcr)⟩

theorem contMatch_short (rs : List (Nat × Nat)) (l : List UInt8) (i : Nat) (h : K1Spec.contMatch rs l i = .short) :
    l.length < rs.length ∧ contOk (rs.take l.length) l = true := by
  induction rs generalizing l i with
  | nil => simp [K1Spec.contMatch] at h
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [contOk]
    | cons x xs =>
      simp only [K1Spec.contMatch] at h
      split at h
      · next hx =>
        have := ih xs (i + 1) h
        simp only [List.length_cons, List.take_succ_cons, contOk, Bool.and_eq_true, decide_eq_true_eq]
        exact ⟨by omega, hx, this.2⟩
      · cases h

theorem contMatch_bad (rs : List (Nat × Nat)) (l : List UInt8) (i k : Nat) (h : K1Spec.contMatch rs l i = .bad k) :
    ∃ n, k = i + n ∧ n < l.length ∧ n < rs.length ∧ contOk (rs.take n) (l.take n) = true ∧
      ∀ m, n < m → contOk (rs.take m) (l.take m) = false := by
  induction rs generalizing l i with
  | nil => simp [K1Spec.contMatch] at h
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [K1Spec.contMatch] at h
    | cons x xs =>
      simp only [K1Spec.contMatch] at h
      split at h
      · next hx =>
        obtain ⟨n, hk, h1, h2, h3, h4⟩ := ih xs (i + 1) h
        refine ⟨n + 1, by omega, by simp; omega, by simp; omega, ?_, ?_⟩
        · simp only [List.take_succ_cons, contOk, Bool.and_eq_true, decide_eq_true_eq]; exact ⟨hx, h3⟩
        · intro m hm
          obtain ⟨m, rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, by omega⟩
          simp only [List.take_succ_cons, contOk, Bool.and_eq_false_iff]
          exact Or.inr (h4 m (by omega))
      · next hx =>
        simp only [K1Spec.ContMatch.bad.injEq] at h
        subst h
        refine ⟨0, by omega, by simp, by simp, by simp [contOk], ?_⟩
        intro m hm
        obtain ⟨m, rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, by omega⟩
        simp only [List.take_succ_cons, contOk, Bool.and_eq_false_iff, decide_eq_false_iff_not]
        exact Or.inl hx

theorem take_cons_pos (w : UInt8) (bs : List UInt8) (q : Nat) (hq : 0 < q) :
    (w :: bs).take q = w :: bs.take (q - 1) := by
  obtain ⟨q, rfl⟩ : ∃ q', q = q' + 1 := ⟨q - 1, by omega⟩
  simp

theorem wellFormed_cons_contOk (w : UInt8) (ys : List UInt8) (rs : List (Nat × Nat))
    (hc : K1Spec.contRanges w.toNat = some rs) (h : WellFormed (w :: ys)) : contOk rs ys = true := by
  obtain ⟨rs', hc', hok, _⟩ := (wellFormed_cons w ys).1 h
  rw [hc] at hc'
  simp only [Option.some.injEq] at hc'
  subst hc'
  exact hok

/-- A byte that cannot start a sequence: the error is there, and its maximal subpart is that byte. -/
theorem report_badLead (w : UInt8) (bs : List UInt8) (hc : K1Spec.contRanges w.toNat = none) :
    IsReport (w :: bs) 0 (some 1) := by
  have nwf : ∀ ys, ¬ WellFormed (w :: ys) := by
    intro ys h
    obtain ⟨rs, hc', _⟩ := (wellFormed_cons w ys).1 h
    rw [hc] at hc'; cases hc'
  have npf : ∀ ys, ¬ IsCharPrefix (w :: ys) := by
    intro ys h
    obtain ⟨rs, hc', _⟩ := (isCharPrefix_cons w ys).1 h
    rw [hc] at hc'; cases hc'
  refine ⟨nwf bs, ⟨by simp, by simpa using wellFormed_nil, ?_⟩, npf bs, Nat.le_refl _, Or.inl rfl, ?_⟩
  · intro q hq _
    rw [take_cons_pos w bs q hq]
    exact nwf _
  · intro j hj _
    rw [List.drop_zero, take_cons_pos w bs j (by omega)]
    exact npf _

/-- The data ends inside a sequence: the error is at its lead byte and is reported as the end of data. -/
theorem report_short (w : UInt8) (bs : List UInt8) (rs : List (Nat × Nat))
    (hc : K1Spec.contRanges w.toNat = some rs) (hl : bs.length < rs.length)
    (hok : contOk (rs.take bs.length) bs = true) : IsReport (w :: bs) 0 none := by
  have nwf : ∀ q, q ≤ bs.length → ¬ WellFormed (w :: bs.take q) := by
    intro q hq h
    have := contOk_len rs _ (wellFormed_cons_contOk w _ rs hc h)
    simp at this; omega
  refine ⟨?_, ⟨by simp, by simpa using wellFormed_nil, ?_⟩, ?_⟩
  · have := nwf bs.length (Nat.le_refl _); rwa [List.take_length] at this
  · intro q hq hq'
    rw [take_cons_pos w bs q hq]
    exact nwf _ (by simp at hq'; omega)
  · rw [List.drop_zero]
    exact (isCharPrefix_cons w bs).2 ⟨rs, hc, Nat.le_of_lt hl, hok⟩

/-- A continuation byte out of its range after `n` good ones: the error is at the lead byte and its maximal subpart
is the lead byte and those `n` bytes. -/
theorem report_bad (w : UInt8) (bs : List UInt8) (rs : List (Nat × Nat)) (n : Nat)
    (hc : K1Spec.contRanges w.toNat = some rs) (h1 : n < bs.length) (h2 : n < rs.length)
    (h3 : contOk (rs.take n) (bs.take n) = true) (h4 : ∀ m, n < m → contOk (rs.take m) (bs.take m) = false) :
    IsReport (w :: bs) 0 (some (n + 1)) := by
  have nwf : ∀ q, ¬ WellFormed (w :: bs.take q) := by
    intro q h
    have hok := wellFormed_cons_contOk w _ rs hc h
    have hlen := contOk_len rs _ hok
    have := contOk_take_take rs _ hok (n + 1)
    rw [List.take_take, Nat.min_eq_left (by simp at hlen; omega), h4 (n + 1) (by omega)] at this
    cases this
  have npf : ∀ q, n + 1 ≤ q → ¬ IsCharPrefix (w :: bs.take q) := by
    intro q hq h
    obtain ⟨rs', hc', hl, hok⟩ := (isCharPrefix_cons w _).1 h
    rw [hc] at hc'
    simp only [Option.some.injEq] at hc'
    subst hc'
    have := contOk_take_take _ _ hok (n + 1)
    have hlq : n + 1 ≤ (bs.take q).length := by simp; omega
    rw [List.take_take, List.take_take, Nat.min_eq_left hlq, Nat.min_eq_left hq, h4 (n + 1) (by omega)] at this
    cases this
  refine ⟨?_, ⟨by simp, by simpa using wellFormed_nil, ?_⟩, ?_, by omega, Or.inr ?_, ?_⟩
  · have := nwf bs.length; rwa [List.take_length] at this
  · intro q hq _
    rw [take_cons_pos w bs q hq]
    exact nwf _
  · rw [List.drop_zero]
    have := npf bs.length (by omega); rwa [List.take_length] at this
  · rw [List.drop_zero, take_cons_pos w bs (n + 1) (by omega), Nat.add_sub_cancel]
    exact (isCharPrefix_cons w _).2 ⟨rs, hc, by simp; omega, by
      rw [List.length_take, Nat.min_eq_left (by omega)]; exact h3⟩
  · intro j hj hj'
    rw [List.drop_zero, take_cons_pos w bs j (by omega)]
    exact npf _ (by omega)

/-- **A character before the report moves it by the character's length.** -/
theorem report_char_append (s l : List UInt8) (q : Nat) (len : Option Nat) (hs : EncodesChar s)
    (h : IsReport l q len) : IsReport (s ++ l) (s.length + q) len := by
  obtain ⟨hnwf, ⟨hq, hwf, hmax⟩, hlen⟩ := h
  refine ⟨by rwa [wellFormed_char_append s l hs], ⟨by simp; omega, ?_, ?_⟩, ?_⟩
  · rw [take_len_add, wellFormed_char_append s _ hs]; exact hwf
  · intro q' hq' hq''
    obtain ⟨q', rfl⟩ : ∃ r, q' = s.length + r := ⟨q' - s.length, by omega⟩
    rw [take_len_add, wellFormed_char_append s _ hs]
    exact hmax q' (by omega) (by simp at hq''; omega)
  · rw [drop_len_add]; exact hlen

/-- **K1Spec's scan reports the model's first error**: with fuel for every byte, an error the scan reports from
position `p` is at `p` plus the start of the model's report, with the model's length or end of data. -/
theorem decodeScan_report (f : Nat) : ∀ (l : List UInt8) (p : Nat), l.length ≤ f →
    ∀ q len r, K1Spec.decodeScan f l p = some (q, len, r) → p ≤ q ∧ IsReport l (q - p) len := by
  induction f with
  | zero => intro l p _ q len r h; simp [K1Spec.decodeScan] at h
  | succ f ih =>
    intro l p hl q len r h
    cases l with
    | nil => simp [K1Spec.decodeScan] at h
    | cons b bs =>
      simp only [K1Spec.decodeScan] at h
      cases hc : K1Spec.contRanges b.toNat with
      | none =>
        simp only [hc, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl, rfl⟩ := h
        exact ⟨Nat.le_refl _, by simpa using report_badLead b bs hc⟩
      | some rs =>
        simp only [hc] at h
        cases hm : K1Spec.contMatch rs bs 1 with
        | ok rest =>
          simp only [hm] at h
          have hok := (contMatch_ok_iff rs bs 1).1 ⟨rest, hm⟩
          have hr := contMatch_ok rs bs 1 rest hm
          have hlen := contOk_len rs bs hok
          have hrl : rest.length ≤ f := by rw [hr]; simp at hl ⊢; omega
          obtain ⟨hpq, hrep⟩ := ih rest _ hrl q len r h
          have hs : EncodesChar (b :: bs.take rs.length) :=
            (encodesChar_iff b _).2 ⟨rs, hc, by simp; omega, contOk_take rs bs hok⟩
          have := report_char_append _ _ _ _ hs hrep
          rw [List.cons_append, hr, List.take_append_drop] at this
          have hsl : (b :: bs.take rs.length).length = rs.length + 1 := by simp; omega
          rw [hsl] at this
          refine ⟨by omega, ?_⟩
          rw [show q - p = rs.length + 1 + (q - (p + 1 + rs.length)) by omega]
          exact this
        | short =>
          simp only [hm, Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl, rfl⟩ := h
          obtain ⟨h1, h2⟩ := contMatch_short rs bs 1 hm
          exact ⟨Nat.le_refl _, by simpa using report_short b bs rs hc h1 h2⟩
        | bad i =>
          simp only [hm, Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl, rfl⟩ := h
          obtain ⟨n, hk, h1, h2, h3, h4⟩ := contMatch_bad rs bs 1 i hm
          subst hk
          refine ⟨Nat.le_refl _, ?_⟩
          rw [Nat.sub_self, Nat.add_comm]
          exact report_bad b bs rs n hc h1 h2 h3 h4

/-! ## The report is unique, and K1's definitions are it -/

theorem errorStart_unique (l : List UInt8) (p₁ p₂ : Nat) (h₁ : IsErrorStart l p₁) (h₂ : IsErrorStart l p₂) :
    p₁ = p₂ := by
  rcases Nat.lt_trichotomy p₁ p₂ with h | h | h
  · exact absurd h₂.2.1 (h₁.2.2 p₂ h h₂.1)
  · exact h
  · exact absurd h₁.2.1 (h₂.2.2 p₁ h h₁.1)

theorem subpart_le (r : List UInt8) (k₁ k₂ : Nat) (hr : ¬ IsCharPrefix r)
    (h₁ : ∀ j, k₁ < j → j ≤ r.length → ¬ IsCharPrefix (r.take j)) (hk₁ : 1 ≤ k₁)
    (h₂ : k₂ = 1 ∨ IsCharPrefix (r.take k₂)) : k₂ ≤ k₁ := by
  apply Nat.le_of_not_lt
  intro hlt
  rcases h₂ with h₂ | h₂
  · omega
  · by_cases hl : k₂ ≤ r.length
    · exact h₁ k₂ hlt hl h₂
    · rw [List.take_of_length_le (by omega)] at h₂
      exact hr h₂

/-- **The maximal-subpart report is unique**: its start and its length (or end of data) are determined by the bytes. -/
theorem report_unique (l : List UInt8) (p₁ p₂ : Nat) (len₁ len₂ : Option Nat) (h₁ : IsReport l p₁ len₁)
    (h₂ : IsReport l p₂ len₂) : p₁ = p₂ ∧ len₁ = len₂ := by
  have hp := errorStart_unique l p₁ p₂ h₁.2.1 h₂.2.1
  subst hp
  refine ⟨rfl, ?_⟩
  obtain ⟨_, _, e₁⟩ := h₁
  obtain ⟨_, _, e₂⟩ := h₂
  cases len₁ with
  | none =>
    cases len₂ with
    | none => rfl
    | some k => exact absurd e₁ e₂.1
  | some k₁ =>
    cases len₂ with
    | none => exact absurd e₂ e₁.1
    | some k₂ =>
      have a := subpart_le _ k₁ k₂ e₁.1 e₁.2.2.2 e₁.2.1 e₂.2.2.1
      have b := subpart_le _ k₂ k₁ e₂.1 e₂.2.2.2 e₂.2.1 e₁.2.2.1
      rw [Nat.le_antisymm b a]

/-- **K1Spec's `utf8DecodeError` is the model's report**: where it gives an error, the start and the length (none:
end of data) are the maximal-subpart report of the bytes. -/
theorem utf8DecodeError_report (d : ByteArray) (p : Nat) (len : Option Nat) (r : String)
    (h : K1Spec.utf8DecodeError d = some (p, len, r)) : IsReport d.toList p len := by
  have := (decodeScan_report d.size d.toList 0 (Nat.le_of_eq (toList_length d)) p len r h).2
  simpa using this

/-- **Ill-formed bytes have a report**, and it is K1Spec's. -/
theorem report_exists (d : ByteArray) (h : ¬ WellFormed d.toList) :
    ∃ p len r, K1Spec.utf8DecodeError d = some (p, len, r) ∧ IsReport d.toList p len := by
  cases he : K1Spec.utf8DecodeError d with
  | none => exact absurd ((utf8DecodeError_none_iff d).1 he) h
  | some e =>
    obtain ⟨p, len, r⟩ := e
    exact ⟨p, len, r, rfl, utf8DecodeError_report d p len r he⟩

/-- **`utf8ErrorMatches` is the model's report** (P-RUST-UTF8-ERROR's Lean child): a `valid_up_to` / `error_len` pair
meets K1Texts' hypothesis exactly when, on every ByteArray that `validateUTF8` rejects, it is the §3.9
maximal-subpart report of the model. -/
theorem utf8ErrorMatches_iff (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat) :
    utf8ErrorMatches validUpTo errorLen ↔
      ∀ d : ByteArray, d.validateUTF8 = false → IsReport d.toList (validUpTo d) (errorLen d) := by
  constructor
  · intro H d hd
    have h := H d hd
    cases he : K1Spec.utf8DecodeError d with
    | none => simp [he] at h
    | some e =>
      obtain ⟨p, len, r⟩ := e
      simp only [he, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact utf8DecodeError_report d _ _ r he
  · intro H d hd
    have hnwf : ¬ WellFormed d.toList := by rw [← validateUTF8_iff, hd]; simp
    obtain ⟨p, len, r, he, hrep⟩ := report_exists d hnwf
    obtain ⟨rfl, rfl⟩ := report_unique _ _ _ _ _ hrep (H d hd)
    simp [he]

/-- **`utf8DecodeError` decides and reports**: none exactly on well-formed bytes (`validateUTF8`), and otherwise
the unique maximal-subpart report with CPython's reason. -/
theorem utf8DecodeError_spec (d : ByteArray) :
    (K1Spec.utf8DecodeError d = none ↔ d.validateUTF8 = true) ∧
    ∀ p len r, K1Spec.utf8DecodeError d = some (p, len, r) →
      IsReport d.toList p len ∧ ∀ p' len', IsReport d.toList p' len' → p' = p ∧ len' = len :=
  ⟨by rw [utf8DecodeError_none_iff, validateUTF8_iff], fun p len r h =>
    ⟨utf8DecodeError_report d p len r h, fun p' len' h' =>
      report_unique _ _ _ _ _ h' (utf8DecodeError_report d p len r h)⟩⟩

/-! ## Decoding is unique: well-formed bytes decode to one list of scalar values, which re-encodes to them -/

/-- One character's form followed by more bytes fixes the character and the rest (the forms are prefix-free and
the encoding is injective on scalar values). -/
theorem encode_append_inj (c c' : Nat) (hc : IsScalar c) (hc' : IsScalar c') (x y : List Nat)
    (h : encode c ++ x = encode c' ++ y) : c = c' ∧ x = y := by
  rcases encode_cases c hc with ⟨a1, a2⟩ | ⟨a1, a2, a3⟩ | ⟨a1, a2, a3⟩ | ⟨a1, a2, a3⟩
  all_goals rcases encode_cases c' hc' with ⟨b1, b2⟩ | ⟨b1, b2, b3⟩ | ⟨b1, b2, b3⟩ | ⟨b1, b2, b3⟩
  all_goals first | rw [a2] at h | rw [a3] at h
  all_goals first | rw [b2] at h | rw [b3] at h
  all_goals simp only [List.cons_append, List.nil_append, List.cons.injEq] at h
  all_goals unfold IsScalar at hc hc'
  all_goals first | omega | exact ⟨by omega, by simp_all⟩

theorem encodeAll_inj (cs cs' : List Nat) (hc : ∀ c ∈ cs, IsScalar c) (hc' : ∀ c ∈ cs', IsScalar c)
    (h : (cs.map encode).flatten = (cs'.map encode).flatten) : cs = cs' := by
  induction cs generalizing cs' with
  | nil =>
    cases cs' with
    | nil => rfl
    | cons c' cs' =>
      simp only [List.map_nil, List.flatten_nil, List.map_cons, List.flatten_cons] at h
      exact absurd (List.append_eq_nil_iff.1 h.symm).1 (encode_ne_nil c')
  | cons c cs ih =>
    cases cs' with
    | nil =>
      simp only [List.map_nil, List.flatten_nil, List.map_cons, List.flatten_cons] at h
      exact absurd (List.append_eq_nil_iff.1 h).1 (encode_ne_nil c)
    | cons c' cs' =>
      simp only [List.map_cons, List.flatten_cons] at h
      obtain ⟨rfl, hr⟩ := encode_append_inj c c' (hc c (by simp)) (hc' c' (by simp)) _ _ h
      rw [ih cs' (fun x hx => hc x (by simp [hx])) (fun x hx => hc' x (by simp [hx])) hr]

/-- **A well-formed sequence decodes and re-encodes to itself**: bytes are well-formed exactly when exactly one list
of scalar values has them as its UTF-8 form. -/
theorem wellFormed_iff_unique (l : List UInt8) :
    WellFormed l ↔ ∃ cs : List Nat, ((∀ c ∈ cs, IsScalar c) ∧ (cs.map encode).flatten = l.map UInt8.toNat) ∧
      ∀ cs' : List Nat, (∀ c ∈ cs', IsScalar c) ∧ (cs'.map encode).flatten = l.map UInt8.toNat → cs' = cs := by
  constructor
  · rintro ⟨cs, hcs, he⟩
    exact ⟨cs, ⟨hcs, he.symm⟩, fun cs' ⟨h1, h2⟩ => encodeAll_inj cs' cs h1 hcs (by rw [h2, he])⟩
  · rintro ⟨cs, ⟨hcs, he⟩, _⟩
    exact ⟨cs, hcs, he.symm⟩

/-- **`String.fromUTF8?` decodes the model's unique decomposition and re-encodes to the bytes**: on well-formed bytes
it returns a string whose UTF-8 form is the bytes; on ill-formed bytes, none. -/
theorem fromUTF8?_spec (d : ByteArray) :
    (WellFormed d.toList → ∃ s, String.fromUTF8? d = some s ∧ s.toUTF8 = d) ∧
    (¬ WellFormed d.toList → String.fromUTF8? d = none) := by
  constructor
  · intro h
    cases hs : String.fromUTF8? d with
    | none => have := (fromUTF8?_isSome_iff d).2 h; rw [hs] at this; cases this
    | some s => exact ⟨s, rfl, fromUTF8?_toUTF8 d s hs⟩
  · intro h
    cases hs : String.fromUTF8? d with
    | none => rfl
    | some s => exact absurd ((fromUTF8?_isSome_iff d).1 (by rw [hs]; rfl)) h

/-! ## Lean's `Char` encoding is the model's -/

/-- A `Char` is a scalar value (§3.9 D76): Lean's `Char.valid`. -/
theorem char_isScalar (c : Char) : IsScalar c.toNat := by
  have h := c.valid
  simp only [UInt32.isValidChar, Nat.isValidChar] at h
  unfold IsScalar
  simp only [Char.toNat]
  omega

/-- **Core's `String.utf8EncodeChar` is Table 3-6** (`encode`) on the character's value. -/
theorem utf8EncodeChar_eq (c : Char) : (String.utf8EncodeChar c).map UInt8.toNat = encode c.toNat := by
  have hc := char_isScalar c
  unfold IsScalar at hc
  simp only [Char.toNat] at hc
  unfold String.utf8EncodeChar encode
  simp only [Char.toNat]
  repeat' split
  all_goals simp only [List.map_cons, List.map_nil, UInt8.toNat_ofNat', List.cons.injEq, and_true]
  all_goals omega

/-- **`String.fromUTF8?` decodes to the model's scalar values**: on bytes it accepts, the string's characters, as
numbers, are the unique list of scalar values whose UTF-8 form the bytes are. -/
theorem fromUTF8?_chars (d : ByteArray) (s : String) (h : String.fromUTF8? d = some s) :
    (∀ c ∈ s.toList.map Char.toNat, IsScalar c) ∧
      ((s.toList.map Char.toNat).map encode).flatten = d.toList.map UInt8.toNat := by
  have hb := fromUTF8?_toUTF8 d s h
  rw [String.toUTF8_eq_toByteArray, ← String.utf8Encode_toList] at hb
  subst hb
  refine ⟨fun c hc => ?_, ?_⟩
  · simp only [List.mem_map] at hc
    obtain ⟨ch, _, rfl⟩ := hc
    exact char_isScalar ch
  · rw [toList_eq_data, List.utf8Encode, List.toList_data_toByteArray]
    induction s.toList with
    | nil => simp
    | cons ch cs ih => simp only [List.flatMap_cons, List.map_append, List.map_cons, List.flatten_cons,
        utf8EncodeChar_eq, ih]

/-! ## Conformance: the standard's own examples

§3.9 "U+FFFD Substitution of Maximal Subparts", Tables 3-8 to 3-11: each table's bytes, divided into the
well-formed parts kept and the maximal subparts each replaced by one U+FFFD. `substitute` iterates K1Spec's scan,
which `decodeScan_report` proves gives the model's report at each step. These are evidence (closed computations),
not certificates. -/

/-- The bytes as the U+FFFD conversion divides them: `(true, bytes)` a well-formed run kept, `(false, bytes)` one
maximal subpart replaced by U+FFFD; `n` bounds the steps (each consumes at least one byte). -/
def substitute : Nat → List UInt8 → List (Bool × List UInt8)
  | 0, _ => []
  | n + 1, l =>
    match K1Spec.decodeScan l.length l 0 with
    | none => if l = [] then [] else [(true, l)]
    | some (q, len, _) =>
      let k := len.getD (l.length - q)
      (if q = 0 then [] else [(true, l.take q)]) ++ (false, (l.drop q).take k) :: substitute n (l.drop (q + k))

/-- Table 3-8, U+FFFD for non-shortest form sequences: eight U+FFFD, then U+0041. -/
example : substitute 9 [0xC0, 0xAF, 0xE0, 0x80, 0xBF, 0xF0, 0x81, 0x82, 0x41] =
    [(false, [0xC0]), (false, [0xAF]), (false, [0xE0]), (false, [0x80]), (false, [0xBF]), (false, [0xF0]),
      (false, [0x81]), (false, [0x82]), (true, [0x41])] := by rfl

/-- Table 3-9, U+FFFD for ill-formed sequences for surrogates: eight U+FFFD, then U+0041. -/
example : substitute 9 [0xED, 0xA0, 0x80, 0xED, 0xBF, 0xBF, 0xED, 0xAF, 0x41] =
    [(false, [0xED]), (false, [0xA0]), (false, [0x80]), (false, [0xED]), (false, [0xBF]), (false, [0xBF]),
      (false, [0xED]), (false, [0xAF]), (true, [0x41])] := by rfl

/-- Table 3-10, U+FFFD for other ill-formed sequences: five U+FFFD, U+0041, two U+FFFD, U+0042. -/
example : substitute 9 [0xF4, 0x91, 0x92, 0x93, 0xFF, 0x41, 0x80, 0xBF, 0x42] =
    [(false, [0xF4]), (false, [0x91]), (false, [0x92]), (false, [0x93]), (false, [0xFF]), (true, [0x41]),
      (false, [0x80]), (false, [0xBF]), (true, [0x42])] := by rfl

/-- Table 3-11, U+FFFD for truncated sequences: four U+FFFD (E1 80, E2, F0 91 92, F1 BF), then U+0041. -/
example : substitute 9 [0xE1, 0x80, 0xE2, 0xF0, 0x91, 0x92, 0xF1, 0xBF, 0x41] =
    [(false, [0xE1, 0x80]), (false, [0xE2]), (false, [0xF0, 0x91, 0x92]), (false, [0xF1, 0xBF]),
      (true, [0x41])] := by rfl

/-- §3.9's worked example (61 F1 80 80 E1 80 C2 62 80 63 80 BF 64): the first error starts at offset 1 and its
maximal subpart is F1 80 80, as a model report. -/
example : IsReport [0x61, 0xF1, 0x80, 0x80, 0xE1, 0x80, 0xC2, 0x62, 0x80, 0x63, 0x80, 0xBF, 0x64] 1 (some 3) :=
  (decodeScan_report 13 _ 0 (Nat.le_refl _) 1 (some 3) "invalid continuation byte" rfl).2

/-- Table 3-11's first sequence as the data's end (E1 80 with nothing after): a report of end of data at 0. -/
example : IsReport [0xE1, 0x80] 0 none :=
  (decodeScan_report 2 _ 0 (Nat.le_refl _) 0 none "unexpected end of data" rfl).2

/-- RFC 3629 §7's examples are well-formed: "A<NOT IDENTICAL TO><ALPHA>." (41 E2 89 A2 CE 91 2E), Korean
"hangugeo" (ED 95 9C EA B5 AD EC 96 B4), Japanese "nihongo" (E6 97 A5 E6 9C AC E8 AA 9E) and U+233B4 with a BOM
(EF BB BF F0 A3 8E B4). -/
example : WellFormed [0x41, 0xE2, 0x89, 0xA2, 0xCE, 0x91, 0x2E] ∧
    WellFormed [0xED, 0x95, 0x9C, 0xEA, 0xB5, 0xAD, 0xEC, 0x96, 0xB4] ∧
    WellFormed [0xE6, 0x97, 0xA5, 0xE6, 0x9C, 0xAC, 0xE8, 0xAA, 0x9E] ∧
    WellFormed [0xEF, 0xBB, 0xBF, 0xF0, 0xA3, 0x8E, 0xB4] :=
  ⟨(decodeScan_none_iff 7 _ 0 (Nat.le_refl _)).1 rfl, (decodeScan_none_iff 9 _ 0 (Nat.le_refl _)).1 rfl,
    (decodeScan_none_iff 9 _ 0 (Nat.le_refl _)).1 rfl, (decodeScan_none_iff 7 _ 0 (Nat.le_refl _)).1 rfl⟩

/-- The model's own encoding of RFC 3629 §7's code points (U+0041 U+2262 U+0391 U+002E) is the RFC's bytes. -/
example : ([0x41, 0x2262, 0x391, 0x2E].map encode).flatten = [0x41, 0xE2, 0x89, 0xA2, 0xCE, 0x91, 0x2E] := by rfl

end Assure.Utf8
