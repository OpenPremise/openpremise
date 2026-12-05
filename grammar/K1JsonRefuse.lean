import grammar.K1JsonRound

/-! The JSON model's refusal set, clause by clause (`grammar.K1Json`, json.rs `ParseError`).

`refusal_exact_reader` is the byte-level frame of `refusal_exact` (NOTES.md): a document is accepted exactly when it
is UTF-8 (M-UTF8) and its characters are read, and refused with `e` exactly when it is not UTF-8 (`e = notUtf8`) or its
characters are refused with `e`, an error of the reader's set. The clauses below say which refusal each of json.rs's
tests reports, over every input that reaches it: MAX_DEPTH and the nesting limit (`depth`), `NaN`/`Infinity`/a
fraction or exponent (`float`), more than 4300 digits (`intDigits`), a lone surrogate (`surrogate`), a raw control
character, end of input or trailing text (`notJson`), a repeated key under `parse_unique` (`duplicateKey`); and that
the first refusal of an inner value is the refusal of the document (json.rs's `?`). -/

namespace Assure.K1Json

/-! The byte level. -/

/-- **The frame of `refusal_exact`**: on every byte string, acceptance is UTF-8 plus a read of the characters, and a
refusal is `notUtf8` exactly on ill-formed bytes (M-UTF8) or the characters' refusal, which is never `notUtf8` and
under `parse` never `duplicateKey`. -/
theorem refusal_exact_reader (md : Mode) (d : ByteArray) :
    ((∃ v, parseWith md d = .ok v) ↔ ∃ s, String.fromUTF8? d = some s ∧ ∃ v, parseChars md s.toList = .ok v) ∧
    (∀ e, parseWith md d = .error e ↔ (e = .notUtf8 ∧ ¬ Utf8.WellFormed d.toList) ∨
      ∃ s, String.fromUTF8? d = some s ∧ parseChars md s.toList = .error e ∧ ReaderErr md e) := by
  have hwf := Utf8.fromUTF8?_isSome_iff (d := d)
  unfold parseWith
  cases hs : String.fromUTF8? d with
  | none =>
    rw [hs] at hwf
    refine ⟨by simp, fun e => ?_⟩
    simp only [Option.isSome_none, Bool.false_eq_true, false_iff] at hwf
    simp only [Except.error.injEq, reduceCtorEq, false_and, exists_false, or_false]
    constructor
    · intro h; exact ⟨h.symm, hwf⟩
    · intro h; exact h.1.symm
  | some s =>
    rw [hs] at hwf
    simp only [Option.isSome_some, true_iff] at hwf
    refine ⟨by simp, fun e => ?_⟩
    simp only [Option.some.injEq, exists_eq_left', hwf, not_true_eq_false, and_false, false_or]
    constructor
    · intro h; exact ⟨h, parseChars_err md _ _ h⟩
    · intro h; exact h.1

/-- The reader's fuel never binds at the top: past `3 * length + 3`, any fuel decides `parseChars`. -/
theorem parseChars_fuel (md : Mode) (cs : List Char) (f : Nat) (h : 3 * cs.length + 3 ≤ f) :
    parseChars md cs = match value md f 0 cs with
      | .error e => .error e
      | .ok (v, r) => if ws r = [] then .ok v else .error .notJson := by
  unfold parseChars; rw [fuel_enough md cs f h]; rfl

/-- **The first refusal of the top value is the document's** (at any fuel past the bound). -/
theorem parseWith_of_value_error (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (f : Nat) (hf : 3 * s.toList.length + 3 ≤ f) (e : ParseError) (h : value md f 0 s.toList = .error e) :
    parseWith md d = .error e := by
  simp only [parseWith, hs, parseChars_fuel md _ f hf, h]

/-- **Text after the value is refused as not JSON** (json.rs `parse_with`'s trailing check). -/
theorem parseWith_trailing (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (f : Nat) (hf : 3 * s.toList.length + 3 ≤ f) (v : Value) (r : List Char) (h : value md f 0 s.toList = .ok (v, r))
    (hr : ws r ≠ []) : parseWith md d = .error .notJson := by
  simp only [parseWith, hs, parseChars_fuel md _ f hf, h, hr, ite_false]

/-- An accepted document is its top value followed by whitespace only. -/
theorem parseWith_ok_value (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (f : Nat) (hf : 3 * s.toList.length + 3 ≤ f) (v : Value) :
    parseWith md d = .ok v ↔ ∃ r, value md f 0 s.toList = .ok (v, r) ∧ ws r = [] := by
  simp only [parseWith, hs, parseChars_fuel md _ f hf]
  split
  · simp_all
  · rename_i v' r h
    simp only [h, Except.ok.injEq, Prod.mk.injEq]
    split
    · simp only [Except.ok.injEq]; constructor
      · intro e; subst e; exact ⟨r, ⟨rfl, rfl⟩, ‹_›⟩
      · rintro ⟨r', ⟨rfl, rfl⟩, _⟩; rfl
    · simp only [reduceCtorEq, false_iff, not_exists, not_and]
      rintro r' ⟨rfl, rfl⟩ h'; contradiction

/-! The value level: json.rs `Parser::value`'s tests, in its order. -/

/-- **Past MAX_DEPTH, `depth`** (json.rs's first test), whatever the input. -/
theorem value_depth_max (md : Mode) (f d : Nat) (l : List Char) (h : maxDepth < d) :
    value md (f + 1) d l = .error .depth := by
  simp [value, h]

/-- **A container at the nesting limit, `depth`** (json.rs `parse_unique`'s 256; `parse`'s usize::MAX). -/
theorem value_depth_nesting (md : Mode) (f d : Nat) (l r : List Char) (c : Char) (hd : d ≤ maxDepth)
    (hl : ws l = c :: r) (hc : c = '{' ∨ c = '[') (hn : md.nesting ≤ d) :
    value md (f + 1) d l = .error .depth := by
  simp only [value, hl]
  rw [ite_eq_right (by omega), ite_eq_left ⟨hc, hn⟩]

/-- **`NaN`, `Infinity`: `float`** (json.loads reads them; json.rs refuses them as floats). -/
theorem value_float_word (md : Mode) (f d : Nat) (l r : List Char) (c : Char) (hd : d ≤ maxDepth)
    (hl : ws l = c :: r) (hc : c = 'N' ∨ c = 'I') : value md (f + 1) d l = .error .float := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  rcases hc with rfl | rfl <;> simp

/-- **`-Infinity`: `float`.** -/
theorem value_float_negInf (md : Mode) (f d : Nat) (l r : List Char) (hd : d ≤ maxDepth)
    (hl : ws l = '-' :: 'I' :: r) : value md (f + 1) d l = .error .float := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  simp

/-- At a `-` or a digit (and not `-I`), the value is json.rs's `number`. -/
theorem value_number (md : Mode) (f d : Nat) (l r : List Char) (c : Char) (hd : d ≤ maxDepth)
    (hl : ws l = c :: r) (hc : c = '-' ∨ isDigit c = true) (hI : ¬ (c = '-' ∧ r.head? = some 'I')) :
    value md (f + 1) d l = number (c :: r) := by
  have hne : c ≠ '{' ∧ c ≠ '[' ∧ c ≠ '"' ∧ c ≠ 't' ∧ c ≠ 'f' ∧ c ≠ 'n' ∧ c ≠ 'N' ∧ c ≠ 'I' := by
    rcases hc with rfl | hc
    · simp
    · simp only [isDigit, decide_eq_true_eq] at hc
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (intro e; subst e; simp [Char.le_def] at hc)
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ := hne
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  simp [h1, h2, h3, h4, h5, h6, h7, h8, hI, hc]

/-- At a `"`, the value is json.rs's `string`: its refusal is the value's. -/
theorem value_string_error (md : Mode) (f d : Nat) (l r : List Char) (hd : d ≤ maxDepth)
    (hl : ws l = '"' :: r) (e : ParseError) (h : strBody [] r = .error e) :
    value md (f + 1) d l = .error e := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  simp [h]

/-- **Nothing but whitespace where a value must be: `notJson`.** -/
theorem value_empty (md : Mode) (f d : Nat) (l : List Char) (hd : d ≤ maxDepth) (hl : ws l = []) :
    value md (f + 1) d l = .error .notJson := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]

/-! Numbers: json.rs `Parser::number`. -/

/-- **A fraction or an exponent after the integer part: `float`** (checked before the digit limit). -/
theorem numberTail_float (neg : Bool) (ds rest : List Char)
    (h : rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E') :
    numberTail neg ds rest = .error .float := by
  simp [numberTail, h]

/-- **More than 4300 digits: `intDigits`** (when no fraction or exponent follows). -/
theorem numberTail_intDigits (neg : Bool) (ds rest : List Char)
    (h : ¬ (rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E')) (hl : maxIntDigits < ds.length) :
    numberTail neg ds rest = .error .intDigits := by
  simp only [numberTail, h, ite_false, gt_iff_lt, hl, ite_true]

/-- json.rs `number` over a sign, a digit run and what follows it: the run and the rest it hands `numberTail`. -/
theorem number_run (neg : Bool) (c : Char) (ds rest : List Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9')
    (hds : ∀ x ∈ ds, isDigit x = true) (hr : ∀ x, rest.head? = some x → isDigit x = false) :
    number ((if neg then ['-'] else []) ++ c :: ds ++ rest) = numberTail neg (c :: ds) rest := by
  have hcd : isDigit c = true := by
    simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by simp [Char.le_def]) hc1, hc9⟩
  have htw : (c :: (ds ++ rest)).takeWhile isDigit = c :: ds := by
    rw [List.takeWhile_cons_of_pos hcd, (digits_split ds rest hds hr).1]
  have hdw : (c :: (ds ++ rest)).dropWhile isDigit = rest := by
    rw [List.dropWhile_cons_of_pos hcd, (digits_split ds rest hds hr).2]
  have hne : c ≠ '0' := by intro e; subst e; simp [Char.le_def] at hc1
  cases neg with
  | true =>
    show number ('-' :: c :: (ds ++ rest)) = _
    simp only [number, List.head?_cons, decide_true, ite_true, List.drop_one, List.tail_cons]
    rw [ite_eq_left ⟨hc1, hc9⟩, htw, hdw]
  | false =>
    have hm : c ≠ '-' := by intro e; subst e; simp [Char.le_def] at hc1
    show number (c :: (ds ++ rest)) = _
    simp only [number, List.head?_cons, Option.some.injEq, hm, decide_false, Bool.false_eq_true, ite_false]
    rw [ite_eq_left ⟨hc1, hc9⟩, htw, hdw]

/-- **An integer of more than 4300 digits is refused as `intDigits`**, over every sign, digit run and follower that
is neither a digit nor a fraction or exponent. -/
theorem number_intDigits (neg : Bool) (c : Char) (ds rest : List Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9')
    (hds : ∀ x ∈ ds, isDigit x = true) (hr : ∀ x, rest.head? = some x → isDigit x = false)
    (hf : ¬ (rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E'))
    (hl : maxIntDigits < ds.length + 1) :
    number ((if neg then ['-'] else []) ++ c :: ds ++ rest) = .error .intDigits := by
  rw [number_run neg c ds rest hc1 hc9 hds hr]
  exact numberTail_intDigits neg _ rest hf (by simpa using hl)

/-- **A fraction or exponent after a digit run is refused as `float`**, whatever the run's length. -/
theorem number_float (neg : Bool) (c : Char) (ds rest : List Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9')
    (hds : ∀ x ∈ ds, isDigit x = true)
    (hf : rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E') :
    number ((if neg then ['-'] else []) ++ c :: ds ++ rest) = .error .float := by
  have hr : ∀ x, rest.head? = some x → isDigit x = false := by
    intro x hx; rcases hf with h | h | h <;> rw [h] at hx <;> simp at hx <;> subst hx <;> simp [isDigit, Char.le_def]
  rw [number_run neg c ds rest hc1 hc9 hds hr]
  exact numberTail_float neg _ rest hf

/-- **`0` (or `-0`) followed by a fraction or exponent is refused as `float`.** -/
theorem number_zero_float (neg : Bool) (rest : List Char)
    (hf : rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E') :
    number ((if neg then ['-'] else []) ++ '0' :: rest) = .error .float := by
  cases neg <;> simp [number, numberTail_float _ _ _ hf]

/-! Strings: json.rs `Parser::string`. -/

/-- **End of input inside a string: `notJson`.** -/
theorem strBody_end (acc : List Char) : strBody acc [] = .error .notJson := by
  simp [strBody]

/-- **A raw control character inside a string: `notJson`.** -/
theorem strBody_control (acc r : List Char) (c : Char) (hc : c.toNat < 0x20) :
    strBody acc (c :: r) = .error .notJson := by
  have h1 : c ≠ '"' := by intro e; subst e; simp at hc
  have h2 : c ≠ '\\' := by intro e; subst e; simp at hc
  unfold strBody
  simp [h1, h2, hc]

/-- **A lone low surrogate escape: `surrogate`.** -/
theorem strBody_lowSurrogate (acc r : List Char) (a b c d : Char) (n : Nat) (hq : hexQuad a b c d = some n)
    (hn : 0xDC00 ≤ n ∧ n < 0xE000) :
    strBody acc ('\\' :: 'u' :: a :: b :: c :: d :: r) = .error .surrogate := by
  have : ¬ (0xD800 ≤ n ∧ n < 0xDC00) := by omega
  simp only [strBody, hq]
  simp [this, hn]

/-- **A high surrogate escape not followed by `\u`: `surrogate`.** -/
theorem strBody_highAlone (acc r : List Char) (a b c d : Char) (n : Nat) (hq : hexQuad a b c d = some n)
    (hn : 0xD800 ≤ n ∧ n < 0xDC00) (hr : ∀ t, r ≠ '\\' :: 'u' :: t) :
    strBody acc ('\\' :: 'u' :: a :: b :: c :: d :: r) = .error .surrogate := by
  unfold strBody
  simp [hq, hn]
  split
  all_goals first | rfl | exact absurd rfl (hr _)

/-- **A high surrogate escape followed by an escape that is not a low surrogate: `surrogate`.** -/
theorem strBody_highBadLow (acc r : List Char) (a b c d e f g h : Char) (hi lo : Nat)
    (hq : hexQuad a b c d = some hi) (hn : 0xD800 ≤ hi ∧ hi < 0xDC00)
    (hq' : hexQuad e f g h = some lo) (hlo : ¬ (0xDC00 ≤ lo ∧ lo < 0xE000)) :
    strBody acc ('\\' :: 'u' :: a :: b :: c :: d :: '\\' :: 'u' :: e :: f :: g :: h :: r) = .error .surrogate := by
  simp only [strBody, hq, hq']
  simp [hn, hlo]

/-! Objects and arrays: json.rs `Parser::object` and `array`; the first refusal inside is the container's. -/

/-- json.rs's insertion refuses exactly a key already in the object, and only under `parse_unique`. -/
theorem insert_none_iff (u : Bool) (m : List (String × Value)) (k : String) (v : Value) :
    insert u m k v = none ↔ u = true ∧ k ∈ m.map Prod.fst := by
  induction m with
  | nil => simp [insert]
  | cons q m ih =>
    obtain ⟨k', v'⟩ := q
    unfold insert
    by_cases hk : k' = k
    · subst hk; cases u <;> simp
    · rw [ite_eq_right hk]
      cases h' : insert u m k v with
      | none => simp only [Option.map_none, true_iff]; rw [h'] at ih; have := ih.1 rfl; simp_all
      | some m' => rw [h'] at ih; simp only [Option.map_some, reduceCtorEq, false_iff]; intro h2
                   exact absurd (ih.2 ⟨h2.1, by simpa [Ne.symm hk] using h2.2⟩) (by simp)

/-- **A repeated key under `parse_unique`: `duplicateKey`**, after the member's value is read (json.rs's order). -/
theorem members_duplicateKey (md : Mode) (f d : Nat) (m : List (String × Value)) (b : Bool)
    (l r r1 r2 r3 : List Char) (key : String) (v : Value)
    (hl : ws l = '"' :: r) (hs : strBody [] r = .ok (key, r1)) (hc : ws r1 = ':' :: r2)
    (hv : value md f (d + 1) r2 = .ok (v, r3)) (hu : md.unique = true) (hk : key ∈ m.map Prod.fst) :
    members md (f + 1) d m b l = .error .duplicateKey := by
  have hn : insert md.unique m key v = none := (insert_none_iff _ _ _ _).2 ⟨hu, hk⟩
  simp [members, hl, hs, hc, hv, hn]

/-- **A member's value refusal is the object's.** -/
theorem members_value_error (md : Mode) (f d : Nat) (m : List (String × Value)) (b : Bool)
    (l r r1 r2 : List Char) (key : String) (e : ParseError)
    (hl : ws l = '"' :: r) (hs : strBody [] r = .ok (key, r1)) (hc : ws r1 = ':' :: r2)
    (hv : value md f (d + 1) r2 = .error e) :
    members md (f + 1) d m b l = .error e := by
  simp [members, hl, hs, hc, hv]

/-- **A key's string refusal is the object's.** -/
theorem members_key_error (md : Mode) (f d : Nat) (m : List (String × Value)) (b : Bool)
    (l r : List Char) (e : ParseError) (hl : ws l = '"' :: r) (hs : strBody [] r = .error e) :
    members md (f + 1) d m b l = .error e := by
  simp [members, hl, hs]

/-- **An element's refusal is the array's** (where `]` does not close an empty array). -/
theorem elements_value_error (md : Mode) (f d : Nat) (a : List Value) (b : Bool) (l : List Char) (e : ParseError)
    (hb : ∀ r, b = true → ws l ≠ ']' :: r) (hv : value md f (d + 1) l = .error e) :
    elements md (f + 1) d a b l = .error e := by
  unfold elements
  split
  · exfalso; rename_i r h; exact hb r rfl h
  · simp [hv]

/-- An object's refusal is its value's (at `{`, below the limits). -/
theorem value_object (md : Mode) (f d : Nat) (l r : List Char) (hd : d ≤ maxDepth) (hn : d < md.nesting)
    (hl : ws l = '{' :: r) : value md (f + 1) d l = members md f d [] true r := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  simp; omega

/-- An array's refusal is its elements' (at `[`, below the limits). -/
theorem value_array (md : Mode) (f d : Nat) (l r : List Char) (hd : d ≤ maxDepth) (hn : d < md.nesting)
    (hl : ws l = '[' :: r) : value md (f + 1) d l = elements md f d [] true r := by
  simp only [value, hl]
  rw [ite_eq_right (by omega)]
  simp; omega

/-! The byte level again: each clause at the top value is the document's refusal. -/

/-- A refusal the top value makes at every fuel is the document's. -/
theorem parseWith_of_clause (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (e : ParseError) (h : ∀ f, value md (f + 1) 0 s.toList = .error e) : parseWith md d = .error e :=
  parseWith_of_value_error md d s hs (3 * s.toList.length + 2 + 1) (by omega) e (h _)

/-- **A UTF-8 document whose value starts `N` or `I` is refused as `float`.** -/
theorem parseWith_float_word (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (c : Char) (r : List Char) (hl : ws s.toList = c :: r) (hc : c = 'N' ∨ c = 'I') :
    parseWith md d = .error .float :=
  parseWith_of_clause md d s hs _ (fun f => value_float_word md f 0 _ r c (Nat.zero_le _) hl hc)

/-- **A UTF-8 document whose value starts `-I` is refused as `float`.** -/
theorem parseWith_float_negInf (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (r : List Char) (hl : ws s.toList = '-' :: 'I' :: r) : parseWith md d = .error .float :=
  parseWith_of_clause md d s hs _ (fun f => value_float_negInf md f 0 _ r (Nat.zero_le _) hl)

/-- **A UTF-8 document whose value is an integer of more than 4300 digits is refused as `intDigits`.** -/
theorem parseWith_intDigits (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (neg : Bool) (c : Char) (ds rest : List Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9')
    (hds : ∀ x ∈ ds, isDigit x = true) (hr : ∀ x, rest.head? = some x → isDigit x = false)
    (hf : ¬ (rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E'))
    (hlen : maxIntDigits < ds.length + 1)
    (hl : ws s.toList = (if neg then ['-'] else []) ++ c :: ds ++ rest) : parseWith md d = .error .intDigits := by
  have hcd : isDigit c = true := by
    simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by simp [Char.le_def]) hc1, hc9⟩
  have hcm : c ≠ '-' := by intro e; subst e; simp [Char.le_def] at hc1
  have hcI : c ≠ 'I' := by intro e; subst e; simp [Char.le_def] at hc9
  refine parseWith_of_clause md d s hs _ (fun f => ?_)
  cases neg with
  | true =>
    have hl' : ws s.toList = '-' :: (c :: (ds ++ rest)) := by simpa using hl
    rw [value_number md f 0 _ _ '-' (Nat.zero_le _) hl' (Or.inl rfl) (by simp [hcI])]
    have := number_intDigits true c ds rest hc1 hc9 hds hr hf hlen
    simpa using this
  | false =>
    have hl' : ws s.toList = c :: (ds ++ rest) := by simpa using hl
    rw [value_number md f 0 _ _ c (Nat.zero_le _) hl' (Or.inr hcd) (by simp [hcm])]
    have := number_intDigits false c ds rest hc1 hc9 hds hr hf hlen
    simpa using this

/-- **A UTF-8 document whose value is a string opening with a lone low surrogate escape is refused as
`surrogate`.** -/
theorem parseWith_lowSurrogate (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (a b c e : Char) (n : Nat) (r : List Char) (hq : hexQuad a b c e = some n) (hn : 0xDC00 ≤ n ∧ n < 0xE000)
    (hl : ws s.toList = '"' :: '\\' :: 'u' :: a :: b :: c :: e :: r) : parseWith md d = .error .surrogate :=
  parseWith_of_clause md d s hs _ (fun f =>
    value_string_error md f 0 _ _ (Nat.zero_le _) hl _ (strBody_lowSurrogate [] r a b c e n hq hn))

/-! The nesting limit on whole inputs. -/

/-- **One `[` past the nesting limit is refused as `depth`**: `k` more opening brackets read from depth `d` with
`d + k` the limit, then a further `[`, whatever follows. -/
theorem value_nest_depth (md : Mode) (rest : List Char) (hn : md.nesting ≤ maxDepth) :
    ∀ k d f, d + k = md.nesting → 2 * k + 1 ≤ f →
      value md f d (List.replicate k '[' ++ '[' :: rest) = .error .depth := by
  intro k
  induction k with
  | zero =>
    intro d f hk hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    exact value_depth_nesting md g d _ rest '[' (by omega) (by simp [ws, isWs]) (Or.inr rfl) (by omega)
  | succ k ih =>
    intro d f hk hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 2 := ⟨f - 2, by omega⟩
    have hl : ws (List.replicate (k + 1) '[' ++ '[' :: rest) = '[' :: (List.replicate k '[' ++ '[' :: rest) := by
      simp [List.replicate_succ, ws, isWs]
    rw [value_array md (g + 1) d _ _ (by omega) (by omega) hl]
    refine elements_value_error md g d [] true _ .depth (fun r _ h => ?_) (ih (d + 1) g (by omega) (by omega))
    cases k <;> simp [List.replicate_succ, ws, isWs] at h

/-- **A UTF-8 document opening with one `[` more than the nesting limit is refused as `depth`**, whatever follows
(for `parse_unique`, 257 brackets: json.rs's DECLARATION_MAX_NESTING). -/
theorem parseWith_nest_depth (md : Mode) (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s)
    (hn : md.nesting ≤ maxDepth) (rest : List Char)
    (hl : s.toList = List.replicate md.nesting '[' ++ '[' :: rest) : parseWith md d = .error .depth := by
  have hlen : md.nesting + 1 ≤ s.toList.length := by rw [hl]; simp
  refine parseWith_of_value_error md d s hs (3 * s.toList.length + 3) (by omega) _ ?_
  rw [hl]
  exact value_nest_depth md rest hn md.nesting 0 _ (by omega) (by rw [← hl]; omega)

/-- The two limits' order (256 ≤ 65536: `simp` on two numerals, a bounded step NOTES.md names). -/
theorem declarationMaxNesting_le_maxDepth : declarationMaxNesting ≤ maxDepth := by
  simp [declarationMaxNesting, maxDepth]

/-- **`parse_unique` refuses 257 opening brackets as `depth`**, over every UTF-8 document that starts with them. -/
theorem parseUnique_nest_depth (d : ByteArray) (s : String) (hs : String.fromUTF8? d = some s) (rest : List Char)
    (hl : s.toList = List.replicate declarationMaxNesting '[' ++ '[' :: rest) : parseUnique d = .error .depth :=
  parseWith_nest_depth ⟨true, declarationMaxNesting⟩ d s hs declarationMaxNesting_le_maxDepth rest hl

end Assure.K1Json
