import grammar.PyJsonDumps

/-! The loads half of M-PY-JSON: where CPython 3.14.8's `json.loads` of bytes (the model `loads`) is wider than
json.rs's reader, and where it is narrower, each as a theorem over all inputs; and the conformance examples. The
agreement `loads_parse` on what json.rs accepts is open: NOTES.md states it and its two lemmas. -/

namespace Assure.PyJson

open Assure.K1Json

/-! ### Wider: an object with a duplicate key keeps the last value (json.rs's `parse_unique` refuses it) -/

/-- **`dictSet_last`**: setting a key twice leaves the second value, in the first one's place. -/
theorem dictSet_last (m : List (List Nat × PyValue)) (k : List Nat) (v w : PyValue) :
    dictSet (dictSet m k v) k w = dictSet m k w := by
  induction m with
  | nil => simp [dictSet]
  | cons p m ih =>
    obtain ⟨k', v'⟩ := p
    by_cases hk : k' = k
    · subst hk; simp [dictSet]
    · simp [dictSet, hk, ih]

/-- **`dictSet_keys`**: a set never adds a second entry for a key, so a decoded dict has distinct keys. -/
theorem dictSet_keys (m : List (List Nat × PyValue)) (k : List Nat) (v : PyValue) :
    (dictSet m k v).map Prod.fst = if k ∈ m.map Prod.fst then m.map Prod.fst else m.map Prod.fst ++ [k] := by
  induction m with
  | nil => simp [dictSet]
  | cons p m ih =>
    obtain ⟨k', v'⟩ := p
    by_cases hk : k' = k
    · subst hk; simp [dictSet]
    · simp only [dictSet, hk, ite_false, List.map_cons, ih, List.mem_cons]
      by_cases hm : k ∈ m.map Prod.fst
      · simp [hm]
      · simp [hm, Ne.symm hk]

/-- **`dictSet_insert`**: CPython's dict set is json.rs's non-unique insertion (`insert false`, which `parse` uses),
read through `embed`: the same place, the last value. -/
theorem dictSet_insert (m : List (String × Value)) (k : String) (v : Value) (m' : List (String × Value))
    (h : K1Json.insert false m k v = some m') :
    dictSet (embedObj m) (pyText k) (embed v) = embedObj m' := by
  induction m generalizing m' with
  | nil => simp [K1Json.insert] at h; subst h; rfl
  | cons p m ih =>
    obtain ⟨k', v'⟩ := p
    have hinj : pyText k' = pyText k ↔ k' = k := by
      constructor
      · intro e
        have := congrArg (List.map Char.ofNat) e
        simp only [pyText, List.map_map, Function.comp_def, Char.ofNat_toNat, List.map_id'] at this
        exact String.toList_inj.mp this
      · intro e; rw [e]
    by_cases hk : k' = k
    · subst hk
      simp [K1Json.insert] at h
      subst h
      simp [embedObj, dictSet]
    · simp only [K1Json.insert, hk, ite_false] at h
      cases hi : K1Json.insert false m k v with
      | none => rw [hi] at h; simp at h
      | some m'' =>
        rw [hi] at h
        simp only [Option.map_some, Option.some.injEq] at h
        subst h
        simp only [embedObj, dictSet, (not_congr hinj).mpr hk, ite_false, ih m'' hi]

/-! ### Wider: a number with a fraction or an exponent is a float (json.rs refuses it as `float`) -/

/-- **`pnumTail_frac`**: an integer part then `.` and a digit is read as a float, over every input. -/
theorem pnumTail_frac (neg : Bool) (ds : List Nat) (d : Nat) (r : List Nat) (hd : isDig d = true) :
    ∃ t r', pnumTail neg ds (0x2E :: d :: r) = .ok (.float t, r') := by
  unfold pnumTail
  simp only [hd, ite_true]
  split <;> simp

/-- **`pvalue_nan`**: `NaN`, `Infinity` and `-Infinity` are floats to the scanner (json.rs refuses them as
`float`). -/
theorem pvalue_nan (cfg : Cfg) (f d : Nat) (r : List Nat) :
    pvalue cfg (f + 1) d (word "NaN" ++ r) = .ok (.float (word "NaN"), r) := by
  simp [pvalue, word, List.isPrefixOf]

/-! ### Wider: a lone surrogate, by escape or by bytes -/

/-- **`pstr_lone_low`**: a `\uXXXX` low surrogate escape not after a high one is kept as a lone code point
(json.rs refuses it as `surrogate`). -/
theorem pstr_lone_low (acc : List Nat) (a b c d : Nat) (u : Nat) (r : List Nat) (hq : hex4 a b c d = some u)
    (hu : 0xDC00 ≤ u ∧ u < 0xE000) :
    pstr acc none (0x5C :: 0x75 :: a :: b :: c :: d :: r) = pstr (u :: acc) none r := by
  have h1 : ¬ (0xD800 ≤ u ∧ u < 0xDC00) := by omega
  simp [pstr, hq, h1]

theorem pstr_quote (acc : List Nat) (hp : Option Nat) (r : List Nat) :
    pstr acc hp (0x22 :: r) = .ok ((flush acc hp).reverse, r) := by
  unfold pstr
  simp

/-- **`pstr_lone_high`**: a `\uXXXX` high surrogate escape followed by the closing quote is kept as a lone code
point (json.rs refuses it as `surrogate`). -/
theorem pstr_lone_high (acc : List Nat) (a b c d : Nat) (u : Nat) (r : List Nat) (hq : hex4 a b c d = some u)
    (hu : 0xD800 ≤ u ∧ u < 0xDC00) :
    pstr acc none (0x5C :: 0x75 :: a :: b :: c :: d :: 0x22 :: r) = .ok ((u :: acc).reverse, r) := by
  simp [pstr, hq, hu]
  rw [pstr_quote]
  simp [flush]

/-- **`pstr_pair`**: a high then a low surrogate escape is one code point, as json.rs joins it. -/
theorem pstr_pair (acc : List Nat) (a b c d e f g h : Nat) (hi lo : Nat) (r : List Nat)
    (hq : hex4 a b c d = some hi) (hh : 0xD800 ≤ hi ∧ hi < 0xDC00)
    (hq' : hex4 e f g h = some lo) (hl : 0xDC00 ≤ lo ∧ lo < 0xE000) :
    pstr acc none (0x5C :: 0x75 :: a :: b :: c :: d :: 0x5C :: 0x75 :: e :: f :: g :: h :: r) =
      pstr ((0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00)) :: acc) none r := by
  simp [pstr, hq, hh, hq', hl]

/-- **`decodeSP_surrogate`**: under `surrogatepass` the bytes `ED A0..BF 80..BF` decode to the surrogate they spell
(strict UTF-8, and json.rs's `from_utf8`, refuse them: M-UTF8's `WellFormed` does not hold). -/
theorem decodeSP_surrogate (b1 b2 : Nat) (r : List Nat) (h1 : 0xA0 ≤ b1 ∧ b1 < 0xC0) (h2 : 0x80 ≤ b2 ∧ b2 < 0xC0) :
    decodeSP (0xED :: b1 :: b2 :: r) =
      (decodeSP r).map ((((0xED - 0xE0) * 64 + (b1 - 0x80)) * 64 + (b2 - 0x80)) :: ·) := by
  have c1 : isCont b1 = true := by simp [isCont]; omega
  have c2 : isCont b2 = true := by simp [isCont]; omega
  simp [decodeSP, c1, c2]

/-! ### Wider: a UTF-8 byte order mark, and UTF-16 / UTF-32 text -/

/-- **`detect_bom`**: bytes starting `EF BB BF` are decoded as `utf-8-sig`, which drops the mark (json.rs reads
U+FEFF as a character that is not whitespace and refuses the document as not JSON). -/
theorem detect_bom (r : List Nat) : detectEncoding (0xEF :: 0xBB :: 0xBF :: r) = .utf8sig := by
  simp [detectEncoding]

theorem loads_bom (r : List Nat) :
    decodeBytes (0xEF :: 0xBB :: 0xBF :: r) =
      match decodeSP r with | some s => .ok s | none => .error .unicodeDecode := by
  unfold decodeBytes
  rw [detect_bom]
  rfl

/-- **`detect_nul`**: four or more bytes with a NUL first are never decoded as UTF-8 (`utf-16-be`, `utf-32-be`, or
`utf-32` for the `00 00 FE FF` mark). -/
theorem detect_nul (b1 b2 b3 : Nat) (r : List Nat) :
    detectEncoding (0 :: b1 :: b2 :: b3 :: r) ≠ .utf8 ∧ detectEncoding (0 :: b1 :: b2 :: b3 :: r) ≠ .utf8sig := by
  unfold detectEncoding
  by_cases h1 : b1 = 0
  · subst h1
    by_cases h2 : b2 = 0xFE ∧ b3 = 0xFF
    · obtain ⟨rfl, rfl⟩ := h2; simp
    · simp only [List.take, List.cons.injEq, reduceCtorEq, false_and, and_false, or_false, ite_false]
      split <;> simp
  · simp [h1]

/-! ### Narrower: nesting past the interpreter's recursion limit -/

/-- **`pvalue_recursion`**: a container opened at depth `cfg.limit` or deeper is a `RecursionError`. json.rs's
`parse` allows nesting to MAX_DEPTH (65536); CPython 3.14.8's limit is the C stack's (on the host this model was
checked against, 57962 for `[`: so `parse` accepts documents `loads` refuses). `parse_unique`'s 256 is far below it. -/
theorem pvalue_recursion (cfg : Cfg) (f d : Nat) (c : Nat) (r : List Nat) (hc : c = 0x7B ∨ c = 0x5B)
    (hd : cfg.limit ≤ d) : pvalue cfg (f + 1) d (c :: r) = .error .recursion := by
  simp [pvalue, hc, hd]

/-! ### Conformance examples (evidence, not certificates): CPython 3.14.8 outputs, run on this host -/

-- json.loads(b'{"a":1,"a":2}') == {'a': 2}
example : decodeText ⟨1000⟩ (word "{\"a\":1,\"a\":2}") = .ok (.dict [(word "a", .int 2)]) := by
  simp [decodeText, word, pws, isPyWs, pvalue, pmembers, pstr, flush, pnum, pnumTail, isDig, digitsVal, dictSet,
    List.isPrefixOf]

-- json.loads(b'"\\ud800"') == '\ud800'
example : decodeText ⟨1000⟩ (word "\"\\ud800\"") = .ok (.str [0xD800]) := by
  simp [decodeText, word, pws, isPyWs, pvalue, pstr, flush, hex4, hexV]

-- json.loads(b'"\\ud83d\\ude00"') == '\U0001f600'
example : decodeText ⟨1000⟩ (word "\"\\ud83d\\ude00\"") = .ok (.str [0x1F600]) := by
  simp [decodeText, word, pws, isPyWs, pvalue, pstr, flush, hex4, hexV]

-- json.loads(b'"\xed\xa0\x80"') == '\ud800'
example : decodeBytes [0x22, 0xED, 0xA0, 0x80, 0x22] = .ok [0x22, 0xD800, 0x22] := by
  simp [decodeBytes, detectEncoding, decodeSP, isCont]

-- json.loads(b'\xef\xbb\xbf[1]') == [1]
example : decodeBytes [0xEF, 0xBB, 0xBF, 0x5B, 0x31, 0x5D] = .ok [0x5B, 0x31, 0x5D] := by
  simp [decodeBytes, detectEncoding, decodeSP]

-- json.dumps({'b':1,'a':[True,None,'xé\n\x01']}, sort_keys=True, separators=(',',':'), ensure_ascii=False)
--   .encode('utf-8') == b'{"a":[true,null,"x\xc3\xa9\\n\\u0001"],"b":1}' (here: the text before encoding)
example : pdump (.dict [(word "a", .list [.bool true, .none, .str [0x78, 0xE9, 0x0A, 0x01]]), (word "b", .int 1)]) =
    .ok (word "{\"a\":[true,null,\"xé\\n\\u0001\"],\"b\":1}") := by
  simp [pdump, pdumpItems, pdumpItemsRest, pdumpElems, pdumpElemsRest, word, pyEncStr, pyEsc, hexD, intRepr]
  rfl

end Assure.PyJson
