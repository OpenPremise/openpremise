import grammar.K1Json

/-! A model of the CPython 3.14.8 text operations K1's spec leans on, stated from CPython's documentation and source,
and K1Spec's definitions proved against it.

The model is the CPython 3.14.8 release (Doc/library/stdtypes.rst and the C sources it documents): the line-boundary
set of `str.splitlines` (stdtypes.rst, `str.splitlines` table; `_PyUnicode_IsLinebreak`, Objects/unicodectype.c, and
the scan of Objects/stringlib/split.h `splitlines`, "\r\n" read as one boundary) and `splitlines(keepends=True)`;
`list[a:b]` with step 1 (`PySlice_Unpack`, `_PyEval_SliceIndex` and `PySlice_AdjustIndices`, Objects/sliceobject.c
and Python/ceval.c; `list_subscript` and `list_slice`, Objects/listobject.c), for every integer bound; `str` order
(`PyUnicode_Compare`/`unicode_compare`, Objects/unicodeobject.c: code point by code point, a proper prefix first);
`repr()` of None, bool, int, str, list and dict and `type(v).__name__` (`unicode_repr`, Objects/unicodeobject.c;
`long_to_decimal_string`, Objects/longobject.c; `bool_repr`, Objects/boolobject.c; `none_repr`, Objects/object.c;
`list_repr`, Objects/listobject.c; `dict_repr`, Objects/dictobject.c); and `bytes.decode('utf-8', 'replace')`
(`unicode_decode_utf8`, Objects/unicodeobject.c, with the 'replace' handler: one U+FFFD per maximal subpart,
Unicode §3.9) over M-UTF8 (`Assure.Utf8`). No K1Spec function is used in a definition here; the theorems prove
K1Spec's `splitLines`, `pySlice`, string order, `pyRepr`, `pyTypeName` and `textOf` against the model.

A Lean `String` is a CPython `str` with no lone surrogate (a `Char` is a Unicode scalar value). -/

namespace Assure.PyText

/-! ## `str.splitlines(keepends=True)` -/

/-- **The line-boundary set** (stdtypes.rst, `str.splitlines`'s table; `_PyUnicode_IsLinebreak`,
Objects/unicodectype.c, generated from the Unicode database: bidirectional class B, or category Zl/Zp, plus "\x0b"
and "\x0c"): "\n", "\r", "\x0b", "\x0c", "\x1c", "\x1d", "\x1e", U+0085, U+2028, U+2029, as code points. -/
def lineBoundaries : List Nat := [0x0A, 0x0B, 0x0C, 0x0D, 0x1C, 0x1D, 0x1E, 0x85, 0x2028, 0x2029]

/-- A character is a line boundary. -/
def isLinebreak (c : Char) : Bool := lineBoundaries.contains c.toNat

/-- Put characters in front of the first line (a new line when there is none and the characters are not empty). -/
def prependLine (p : List Char) : List (List Char) → List (List Char)
  | [] => if p.isEmpty then [] else [p]
  | l :: ls => (p ++ l) :: ls

/-- **`splitlines(keepends=True)` over the characters** (Objects/stringlib/split.h `splitlines`): each line is the
characters up to and including the next boundary, "\r" followed by "\n" being one boundary; the text after the last
boundary, when not empty, is the last line. -/
def linesOf : List Char → List (List Char)
  | [] => []
  | '\r' :: '\n' :: rest => ['\r', '\n'] :: linesOf rest
  | c :: rest => if isLinebreak c then [c] :: linesOf rest else prependLine [c] (linesOf rest)

/-- **`s.splitlines(keepends=True)`**. -/
def splitlines (s : String) : List String := (linesOf s.toList).map String.ofList

/-! ## `xs[a:b]` -/

/-- `PY_SSIZE_T_MAX` and `PY_SSIZE_T_MIN` on a 64-bit build: 2^63 - 1 and -2^63. -/
def ssizeMax : Int := 2 ^ 63 - 1
def ssizeMin : Int := -2 ^ 63

/-- `_PyEval_SliceIndex` (Python/ceval.c): an int bound out of `Py_ssize_t` range is clamped to it. -/
def sliceIndex (x : Int) : Int := if x < ssizeMin then ssizeMin else if ssizeMax < x then ssizeMax else x

/-- `PySlice_AdjustIndices` (Objects/sliceobject.c) on one bound, step 1: a negative bound has the length added and
is then 0 if still negative; a bound at or past the length is the length. -/
def adjustIndex (len x : Int) : Int :=
  if x < 0 then (if x + len < 0 then 0 else x + len) else if len ≤ x then len else x

/-- `PySlice_AdjustIndices`' result for step 1: `(stop - start - 1) / 1 + 1` items, none when `stop < start`. -/
def sliceLength (start stop : Int) : Int := if stop < start then 0 else (stop - start - 1) / 1 + 1

/-- The items `start .. start + k - 1` (`list_slice`, Objects/listobject.c, copies `a->ob_item[start .. stop)`). -/
def items {α : Type} (l : List α) (start k : Nat) : List α := (List.range k).filterMap (fun i => l[start + i]?)

/-- `l[a:b]` from the adjusted bounds, with the bounds as `PySlice_Unpack` reads them (`unpack`: `_PyEval_SliceIndex`
or not). -/
def sliceWith {α : Type} (unpack : Int → Int) (l : List α) (a b : Int) : List α :=
  let n : Int := l.length
  let start := adjustIndex n (unpack a)
  let stop := adjustIndex n (unpack b)
  items l start.toNat (sliceLength start stop).toNat

/-- **`l[a:b]`** (`list_subscript`, Objects/listobject.c, step 1), for every pair of int bounds. -/
def slice {α : Type} (l : List α) (a b : Int) : List α := sliceWith sliceIndex l a b

/-! ### The proofs: K1Spec's `splitLines` and `pySlice` -/

theorem isLinebreak_eq (c : Char) : (c == '\r' || K1Spec.isLineBreak c) = isLinebreak c := by
  have key : ∀ d : Char, (c == d) = (c.toNat == d.toNat) := by
    intro d
    cases h : (c == d) <;> cases h' : (c.toNat == d.toNat) <;> simp_all [Char.toNat_inj]
  simp only [K1Spec.isLineBreak, isLinebreak, lineBoundaries, key]
  simp only [List.contains_cons, List.contains_nil, Bool.or_false]
  have h1 : ('\r'.toNat, '\n'.toNat, '\x0b'.toNat, '\x0c'.toNat, '\x1c'.toNat, '\x1d'.toNat, '\x1e'.toNat,
      '\x85'.toNat, '\u2028'.toNat, '\u2029'.toNat) =
      (0x0D, 0x0A, 0x0B, 0x0C, 0x1C, 0x1D, 0x1E, 0x85, 0x2028, 0x2029) :=
    rfl
  simp only [Prod.mk.injEq] at h1
  obtain ⟨e1, e2, e3, e4, e5, e6, e7, e8, e9, e10⟩ := h1
  rw [e1, e2, e3, e4, e5, e6, e7, e8, e9, e10, Bool.eq_iff_iff]
  simp only [Bool.or_eq_true, beq_iff_eq]
  constructor <;> intro h <;> omega

theorem prependLine_nil (ls : List (List Char)) : prependLine [] ls = ls := by
  cases ls <;> rfl

theorem prependLine_append (p q : List Char) (hq : q ≠ []) (ls : List (List Char)) :
    prependLine (p ++ q) ls = prependLine p (prependLine q ls) := by
  cases ls with
  | nil => cases q with
    | nil => exact absurd rfl hq
    | cons _ _ => simp [prependLine]
  | cons l ls => simp [prependLine]

theorem splitLinesAux_eq (s : List Char) : ∀ cur : List Char,
    K1Spec.splitLinesAux s cur = prependLine cur.reverse (linesOf s) := by
  induction s using linesOf.induct with
  | case1 => intro cur; cases cur <;> simp [K1Spec.splitLinesAux, linesOf, prependLine]
  | case2 rest ih =>
    intro cur
    rw [K1Spec.splitLinesAux.eq_2, linesOf.eq_2, ih, List.reverse_nil, prependLine_nil]
    simp [prependLine]
  | case3 c rest hne hb ih =>
    intro cur
    rw [K1Spec.splitLinesAux.eq_3 _ _ _ hne, linesOf.eq_3 _ _ hne, isLinebreak_eq]
    simp only [hb, ↓reduceIte, ih, List.reverse_nil, prependLine_nil]
    simp [prependLine]
  | case4 c rest hne hb ih =>
    intro cur
    rw [K1Spec.splitLinesAux.eq_3 _ _ _ hne, linesOf.eq_3 _ _ hne, isLinebreak_eq]
    simp only [Bool.not_eq_true] at hb
    simp only [hb, Bool.false_eq_true, ↓reduceIte, ih]
    rw [List.reverse_cons, prependLine_append _ _ (List.cons_ne_nil c [])]

/-- **K1Spec's `splitLines` is `str.splitlines(keepends=True)`** over CPython's line-boundary set, for every string:
the same lines, as character lists. -/
theorem splitLines_eq (s : String) : K1Spec.splitLines s = (splitlines s).map String.toList := by
  unfold K1Spec.splitLines splitlines
  rw [splitLinesAux_eq, List.reverse_nil, prependLine_nil, List.map_map]
  conv => lhs; rw [← List.map_id (linesOf s.toList)]
  apply List.map_congr_left
  intro l _
  simp [String.toList_ofList]

/-- K1Spec's boundary test, "\r" or `isLineBreak`, is the documented line-boundary set. -/
theorem lineBreak_set (c : Char) : (c == '\r' || K1Spec.isLineBreak c) = true ↔ c.toNat ∈ lineBoundaries := by
  rw [isLinebreak_eq, isLinebreak, List.contains_iff_mem]

theorem items_eq {α : Type} (l : List α) (start : Nat) : ∀ k, items l start k = (l.drop start).take k := by
  intro k
  induction k with
  | zero => simp [items]
  | succ k ih =>
    unfold items at ih ⊢
    rw [List.range_succ, List.filterMap_append, ih, List.take_add_one, List.getElem?_drop]
    simp only [List.filterMap_cons, List.filterMap_nil]
    cases l[start + k]? <;> rfl

/-- **K1Spec's `pySlice` is `l[a:b]` by `PySlice_AdjustIndices`** for every list and every pair of integer bounds,
with the bounds taken as they are (no `Py_ssize_t` clamp). -/
theorem pySlice_eq_adjusted {α : Type} (l : List α) (a b : Int) : K1Spec.pySlice l a b = sliceWith id l a b := by
  unfold K1Spec.pySlice sliceWith
  rw [items_eq]
  simp only [id, adjustIndex, sliceLength, Int.ediv_one]
  congr 2
  · repeat' split
    all_goals omega
  · repeat' split
    all_goals omega

/-- The `Py_ssize_t` clamp changes no slice of a list CPython can hold (at most `PY_SSIZE_T_MAX` items). -/
theorem sliceWith_sliceIndex {α : Type} (l : List α) (a b : Int) (hl : (l.length : Int) ≤ ssizeMax) :
    sliceWith sliceIndex l a b = sliceWith id l a b := by
  unfold sliceWith
  have h : ∀ x : Int, adjustIndex l.length (sliceIndex x) = adjustIndex l.length x := by
    intro x
    simp only [adjustIndex, sliceIndex, ssizeMin, ssizeMax] at hl ⊢
    repeat' split
    all_goals omega
  simp only [h, id]

/-- **K1Spec's `pySlice` is CPython's `l[a:b]`** for every list CPython can hold and every pair of integer bounds. -/
theorem pySlice_eq {α : Type} (l : List α) (a b : Int) (hl : (l.length : Int) ≤ ssizeMax) :
    K1Spec.pySlice l a b = slice l a b := by
  rw [pySlice_eq_adjusted, slice, sliceWith_sliceIndex l a b hl]

/-- `_PyEval_SliceIndex` is the identity on a signed 64-bit bound. -/
theorem sliceIndex_i64 (x : Int) (h1 : ssizeMin ≤ x) (h2 : x ≤ ssizeMax) : sliceIndex x = x := by
  unfold sliceIndex
  split
  · omega
  · split <;> omega

/-- **For every signed 64-bit pair of bounds**, K1Spec's `pySlice` is CPython's `l[a:b]` on every list. -/
theorem pySlice_eq_i64 {α : Type} (l : List α) (a b : Int) (ha : ssizeMin ≤ a ∧ a ≤ ssizeMax)
    (hb : ssizeMin ≤ b ∧ b ≤ ssizeMax) :
    K1Spec.pySlice l a b = slice l a b := by
  rw [pySlice_eq_adjusted, slice, sliceWith, sliceWith, sliceIndex_i64 a ha.1 ha.2, sliceIndex_i64 b hb.1 hb.2]
  rfl

/-! ## `repr()` and `type(v).__name__` of the values `json.loads` makes

`json.loads` (no float in K1's domain) makes None, bool, int, str, list and dict (Doc/library/json.rst,
"Encoders and Decoders", the conversion table); a dict keeps its keys in insertion order (Doc/library/stdtypes.rst,
"Mapping Types — dict"). -/

/-- A value `json.loads` makes, with no float: a dict as its items in insertion order. -/
inductive PyVal where
  | none
  | bool (b : Bool)
  | int (i : Int)
  | str (s : String)
  | list (a : List PyVal)
  | dict (m : List (String × PyVal))

/-- `Py_hexdigits` (Python/pystrhex.c's table, "0123456789abcdef"). -/
def hexDigits : List Char := "0123456789abcdef".toList

/-- One lowercase hex digit of a value below 16. -/
def hexd (n : Nat) : Char := hexDigits.getD n '0'

/-- The `k` hex digits of `c`, most significant first (`unicode_repr`'s `\x`, `\u` and `\U` forms). -/
def hexN (k c : Nat) : List Char := (List.range k).reverse.map (fun i => hexd (c / 16 ^ i % 16))

/-- `unicode_repr`'s escape of one code point below 0x80 under quote `q` (Objects/unicodeobject.c): the quote and the
backslash are backslash-escaped, tab, newline and carriage return are `\t`, `\n`, `\r`, any other code below a space
and DEL (0x7f) are `\x` and two hex digits, and the rest are themselves. -/
def escAscii (q c : Nat) : List Char :=
  if c = q ∨ c = 0x5C then ['\\', Char.ofNat c]
  else if c = 0x09 then ['\\', 't'] else if c = 0x0A then ['\\', 'n'] else if c = 0x0D then ['\\', 'r']
  else if c < 0x20 ∨ c = 0x7F then '\\' :: 'x' :: hexN 2 c
  else [Char.ofNat c]

/-- `unicode_repr`'s escape of one code point: below 0x80, `escAscii`; otherwise the character itself when
`Py_UNICODE_ISPRINTABLE` holds (`printable`, the Unicode database's predicate, a parameter of the model), else
`\xhh`, `\uhhhh` or `\Uhhhhhhhh`. -/
def escape (printable : Nat → Bool) (q c : Nat) : List Char :=
  if c < 0x80 then escAscii q c
  else if printable c then [Char.ofNat c]
  else if c ≤ 0xFF then '\\' :: 'x' :: hexN 2 c
  else if c ≤ 0xFFFF then '\\' :: 'u' :: hexN 4 c
  else '\\' :: 'U' :: hexN 8 c

/-- `unicode_repr`'s quote: a single quote, unless the string holds a single quote and no double quote. -/
def quoteOf (s : String) : Nat :=
  if s.toList.any (·.toNat = 0x27) ∧ ¬ s.toList.any (·.toNat = 0x22) then 0x22 else 0x27

/-- **`repr(s)` of a str** (`unicode_repr`): the quote, each code point escaped, the quote. -/
def strRepr (printable : Nat → Bool) (s : String) : String :=
  let q := quoteOf s
  String.ofList (Char.ofNat q :: (s.toList.flatMap (fun c => escape printable q c.toNat)) ++ [Char.ofNat q])

/-- **`repr(i)` of an int** (`long_to_decimal_string`, Objects/longobject.c): a minus sign when negative, then the
decimal digits of the magnitude, most significant first, no leading zero. -/
def intRepr (i : Int) : String :=
  String.ofList ((if i < 0 then ['-'] else []) ++ Nat.toDigits 10 i.natAbs)

mutual
/-- **`repr(v)`**: `none_repr` "None", `bool_repr` "True"/"False", `intRepr`, `strRepr`, `list_repr` (items' reprs
joined by ", " in brackets) and `dict_repr` (each item `repr(k): repr(v)` joined by ", " in braces). -/
def repr (printable : Nat → Bool) : PyVal → String
  | .none => "None"
  | .bool b => if b then "True" else "False"
  | .int i => intRepr i
  | .str s => strRepr printable s
  | .list a => "[" ++ ", ".intercalate (reprList printable a) ++ "]"
  | .dict m => "{" ++ ", ".intercalate (reprDict printable m) ++ "}"

def reprList (printable : Nat → Bool) : List PyVal → List String
  | [] => []
  | x :: xs => repr printable x :: reprList printable xs

def reprDict (printable : Nat → Bool) : List (String × PyVal) → List String
  | [] => []
  | (k, x) :: m => (strRepr printable k ++ ": " ++ repr printable x) :: reprDict printable m
end

/-- **`type(v).__name__`**: `NoneType`, `bool`, `int`, `str`, `list`, `dict`. -/
def typeName : PyVal → String
  | .none => "NoneType"
  | .bool _ => "bool"
  | .int _ => "int"
  | .str _ => "str"
  | .list _ => "list"
  | .dict _ => "dict"

mutual
/-- Every str in the value, and every dict key, is ASCII (every code point below 0x80). -/
def Ascii : PyVal → Prop
  | .str s => ∀ c ∈ s.toList, c.toNat < 0x80
  | .list a => AsciiList a
  | .dict m => AsciiDict m
  | _ => True

def AsciiList : List PyVal → Prop
  | [] => True
  | x :: xs => Ascii x ∧ AsciiList xs

def AsciiDict : List (String × PyVal) → Prop
  | [] => True
  | (k, x) :: m => (∀ c ∈ k.toList, c.toNat < 0x80) ∧ Ascii x ∧ AsciiDict m
end

mutual
/-- **The K1 value of a Python value**: K1Spec's `Val`, an int held as its decimal text (`intRepr`, the text
`int.__repr__` and json.dumps both write). -/
def toVal : PyVal → K1Spec.Val
  | .none => .null
  | .bool b => .bool b
  | .int i => .int (intRepr i)
  | .str s => .str s
  | .list a => .arr (toValList a)
  | .dict m => .obj (toValDict m)

def toValList : List PyVal → List K1Spec.Val
  | [] => []
  | x :: xs => toVal x :: toValList xs

def toValDict : List (String × PyVal) → List (String × K1Spec.Val)
  | [] => []
  | (k, x) :: m => (k, toVal x) :: toValDict m
end

mutual
/-- K1Spec's `Val` and `Assure.K1Json.Value` (json.rs `Value`) have the same six constructors: the bijection. -/
def valToValue : K1Spec.Val → K1Json.Value
  | .null => .null
  | .bool b => .bool b
  | .int d => .int d
  | .str s => .str s
  | .arr a => .arr (valToValueList a)
  | .obj m => .obj (valToValueObj m)

def valToValueList : List K1Spec.Val → List K1Json.Value
  | [] => []
  | x :: xs => valToValue x :: valToValueList xs

def valToValueObj : List (String × K1Spec.Val) → List (String × K1Json.Value)
  | [] => []
  | (k, x) :: m => (k, valToValue x) :: valToValueObj m
end

mutual
def valueToVal : K1Json.Value → K1Spec.Val
  | .null => .null
  | .bool b => .bool b
  | .int d => .int d
  | .str s => .str s
  | .arr a => .arr (valueToValList a)
  | .obj m => .obj (valueToValObj m)

def valueToValList : List K1Json.Value → List K1Spec.Val
  | [] => []
  | x :: xs => valueToVal x :: valueToValList xs

def valueToValObj : List (String × K1Json.Value) → List (String × K1Spec.Val)
  | [] => []
  | (k, x) :: m => (k, valueToVal x) :: valueToValObj m
end

/-! ### The proofs: K1Spec's `pyRepr`, `pyTypeName` -/

mutual
theorem valueToVal_valToValue : ∀ v : K1Spec.Val, valueToVal (valToValue v) = v
  | .null => rfl
  | .bool _ => rfl
  | .int _ => rfl
  | .str _ => rfl
  | .arr a => by simp only [valToValue, valueToVal, valueToValList_valToValueList a]
  | .obj m => by simp only [valToValue, valueToVal, valueToValObj_valToValueObj m]

theorem valueToValList_valToValueList : ∀ a : List K1Spec.Val, valueToValList (valToValueList a) = a
  | [] => rfl
  | x :: xs => by simp only [valToValueList, valueToValList, valueToVal_valToValue x, valueToValList_valToValueList xs]

theorem valueToValObj_valToValueObj : ∀ m : List (String × K1Spec.Val), valueToValObj (valToValueObj m) = m
  | [] => rfl
  | (k, x) :: m => by simp only [valToValueObj, valueToValObj, valueToVal_valToValue x, valueToValObj_valToValueObj m]
end

mutual
theorem valToValue_valueToVal : ∀ v : K1Json.Value, valToValue (valueToVal v) = v
  | .null => rfl
  | .bool _ => rfl
  | .int _ => rfl
  | .str _ => rfl
  | .arr a => by simp only [valueToVal, valToValue, valToValueList_valueToValList a]
  | .obj m => by simp only [valueToVal, valToValue, valToValueObj_valueToValObj m]

theorem valToValueList_valueToValList : ∀ a : List K1Json.Value, valToValueList (valueToValList a) = a
  | [] => rfl
  | x :: xs => by simp only [valueToValList, valToValueList, valToValue_valueToVal x, valToValueList_valueToValList xs]

theorem valToValueObj_valueToValObj : ∀ m : List (String × K1Json.Value), valToValueObj (valueToValObj m) = m
  | [] => rfl
  | (k, x) :: m => by simp only [valueToValObj, valToValueObj, valToValue_valueToVal x, valToValueObj_valueToValObj m]
end

/-- `hexd` is K1Spec's `hexDigit` below 16. A bounded check: sixteen closed cases, the digit table itself. -/
theorem hexd_eq_hexDigit : ∀ n, n < 16 → hexd n = K1Spec.hexDigit n := by decide

theorem hexN_two (c : Nat) : hexN 2 c = K1Spec.hex2 c := by
  simp only [hexN, K1Spec.hex2, List.range_succ, List.range_zero, List.nil_append, List.reverse_cons,
    List.reverse_nil, List.map_cons, List.map_nil, List.singleton_append, Nat.pow_one,
    Nat.pow_zero, Nat.div_one]
  rw [hexd_eq_hexDigit _ (Nat.mod_lt _ (by omega)), hexd_eq_hexDigit _ (Nat.mod_lt _ (by omega))]

theorem char_beq (c d : Char) : (c == d) = decide (c.toNat = d.toNat) := by
  cases h : (c == d) <;> simp_all [Char.toNat_inj]

theorem escape_ascii (printable : Nat → Bool) (q c : Char) (hq : q = '\'' ∨ q = '"') (hc : c.toNat < 0x80) :
    escape printable q.toNat c.toNat = K1Spec.reprChar q c := by
  have e : ('\\'.toNat, '\t'.toNat, '\n'.toNat, '\r'.toNat, '\''.toNat, '"'.toNat) =
      (0x5C, 0x09, 0x0A, 0x0D, 0x27, 0x22) :=
    rfl
  simp only [Prod.mk.injEq] at e
  obtain ⟨e1, e2, e3, e4, e5, e6⟩ := e
  have eqc : ∀ d : Char, c.toNat = d.toNat → c = d := fun d h => Char.toNat_inj.1 h
  simp only [escape, hc, ↓reduceIte, escAscii, K1Spec.reprChar, char_beq, Char.ofNat_toNat, hexN_two]
  rcases hq with rfl | rfl
  all_goals
    by_cases h1 : c.toNat = 0x5C
    · obtain rfl := eqc _ (h1.trans e1.symm); simp
    by_cases h2 : c.toNat = 0x09
    · obtain rfl := eqc _ (h2.trans e2.symm); simp
    by_cases h3 : c.toNat = 0x0A
    · obtain rfl := eqc _ (h3.trans e3.symm); simp
    by_cases h4 : c.toNat = 0x0D
    · obtain rfl := eqc _ (h4.trans e4.symm); simp
    by_cases h5 : c.toNat = 0x27
    · obtain rfl := eqc _ (h5.trans e5.symm); simp
    by_cases h6 : c.toNat = 0x22
    · obtain rfl := eqc _ (h6.trans e6.symm); simp
    simp [e1, e2, e3, e4, e5, e6, h1, h2, h3, h4, h5, h6]

theorem flatMap_congr_mem {α β : Type} (l : List α) (f g : α → List β) (h : ∀ x ∈ l, f x = g x) :
    l.flatMap f = l.flatMap g := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.flatMap_cons]
    rw [h x List.mem_cons_self, ih (fun y hy => h y (List.mem_cons_of_mem x hy))]

theorem contains_char (l : List Char) (d : Char) : l.contains d = l.any (fun c => decide (c.toNat = d.toNat)) := by
  rw [List.contains_eq_any_beq]
  apply List.any_congr rfl
  intro c
  rw [char_beq]
  simp only [decide_eq_decide]
  exact eq_comm

/-- `unicode_repr`'s quote is K1Spec's, as a character and as a code point. -/
theorem quoteOf_eq (s : String) :
    let q := if s.toList.contains '\'' && !s.toList.contains '"' then '"' else '\''
    Char.ofNat (quoteOf s) = q ∧ quoteOf s = q.toNat := by
  intro q
  have e : ('\''.toNat, '"'.toNat) = (0x27, 0x22) := rfl
  simp only [Prod.mk.injEq] at e
  simp only [q, quoteOf, contains_char, e.1, e.2]
  cases h1 : (s.toList.any fun c => decide (c.toNat = 0x27)) <;>
    cases h2 : (s.toList.any fun c => decide (c.toNat = 0x22))
  all_goals (try simp only [Bool.not_true, Bool.not_false, Bool.and_true, Bool.and_false, Bool.false_eq_true,
    ↓reduceIte, not_true, not_false_eq_true, and_true, and_false])
  all_goals exact ⟨trivial, rfl⟩

/-- **K1Spec's `pyStrRepr` is `repr(s)`** on every ASCII str, whatever the Unicode database's printable predicate. -/
theorem pyStrRepr_eq (printable : Nat → Bool) (s : String) (h : ∀ c ∈ s.toList, c.toNat < 0x80) :
    K1Spec.pyStrRepr s = strRepr printable s := by
  obtain ⟨hq1, hq2⟩ := quoteOf_eq s
  unfold K1Spec.pyStrRepr strRepr
  simp only at hq1 hq2 ⊢
  rw [hq1, hq2]
  congr 3
  apply flatMap_congr_mem
  intro c hc
  refine (escape_ascii printable _ c ?_ (h c hc)).symm
  split
  · exact Or.inr rfl
  · exact Or.inl rfl

mutual
/-- **K1Spec's `pyReprV` is `repr(v)`** on every value `json.loads` makes with every str ASCII. -/
theorem pyReprV_toVal (printable : Nat → Bool) : ∀ v : PyVal, Ascii v → K1Spec.pyReprV (toVal v) = repr printable v
  | .none, _ => by simp only [toVal, K1Spec.pyReprV, repr]
  | .bool b, _ => by simp only [toVal, K1Spec.pyReprV, repr]
  | .int i, _ => by simp only [toVal, K1Spec.pyReprV, repr]
  | .str s, h => by
    simp only [toVal, K1Spec.pyReprV, repr]
    exact pyStrRepr_eq printable s h
  | .list a, h => by
    simp only [toVal, K1Spec.pyReprV, repr]
    rw [pyReprL_toValList printable a h]
  | .dict m, h => by
    simp only [toVal, K1Spec.pyReprV, repr]
    rw [pyReprO_toValDict printable m h]

theorem pyReprL_toValList (printable : Nat → Bool) :
    ∀ a : List PyVal, AsciiList a → K1Spec.pyReprL (toValList a) = reprList printable a
  | [], _ => by simp only [toValList, K1Spec.pyReprL, reprList]
  | x :: xs, h => by
    simp only [toValList, K1Spec.pyReprL, reprList]
    rw [pyReprV_toVal printable x h.1, pyReprL_toValList printable xs h.2]

theorem pyReprO_toValDict (printable : Nat → Bool) :
    ∀ m : List (String × PyVal), AsciiDict m → K1Spec.pyReprO (toValDict m) = reprDict printable m
  | [], _ => by simp only [toValDict, K1Spec.pyReprO, reprDict]
  | (k, x) :: m, h => by
    simp only [toValDict, K1Spec.pyReprO, reprDict]
    rw [pyStrRepr_eq printable k h.1, pyReprV_toVal printable x h.2.1, pyReprO_toValDict printable m h.2.2]
end

/-- **K1Spec's `pyRepr` is `repr(d.get(k))`**: an absent key's None, a present one's value. -/
theorem pyRepr_eq (printable : Nat → Bool) (v : Option PyVal) (h : ∀ x, v = some x → Ascii x) :
    K1Spec.pyRepr (v.map toVal) = repr printable (v.getD .none) := by
  cases v with
  | none => simp only [Option.map_none, K1Spec.pyRepr, Option.getD_none, repr]
  | some x => simp only [Option.map_some, K1Spec.pyRepr, Option.getD_some, pyReprV_toVal printable x (h x rfl)]

/-- **K1Spec's `pyTypeName` is `type(v).__name__`** on every value. -/
theorem pyTypeName_eq (v : PyVal) : K1Spec.pyTypeName (toVal v) = typeName v := by
  cases v <;> simp only [toVal, K1Spec.pyTypeName, typeName]

/-- `intRepr` is Lean's `Int.repr` (`toString`): the int text K1Spec's records and json.rs's `Value` carry. -/
theorem intRepr_eq_toString (i : Int) : intRepr i = toString i := by
  show intRepr i = Int.repr i
  cases i with
  | ofNat n => simp [intRepr, Int.repr, Nat.repr]
  | negSucc n =>
    simp only [intRepr, Int.repr, Nat.repr]
    have : Int.negSucc n < 0 := Int.negSucc_lt_zero n
    simp only [this, ↓reduceIte, String.ofList_append, Int.natAbs_negSucc]

/-- **A finding outside the ASCII domain**: on U+0085 (NEXT LINE, category Cc, so not printable in the Unicode
database), CPython's `repr` writes `'\x85'` and K1Spec's `pyStrRepr` writes the character itself. -/
theorem pyStrRepr_nonAscii_differs (printable : Nat → Bool) (hp : printable 0x85 = false) :
    K1Spec.pyStrRepr "\u0085" ≠ strRepr printable "\u0085" := by
  intro h
  have h' := congrArg (fun t => t.toList.length) h
  simp [K1Spec.pyStrRepr, strRepr, escape, hp, K1Spec.reprChar, quoteOf, hexN] at h'

/-! ## `bytes.decode('utf-8', 'replace')` -/

/-- **`bytes.decode('utf-8', 'replace')`** (`unicode_decode_utf8`, Objects/unicodeobject.c, with the 'replace'
error handler, Doc/library/codecs.rst "Error Handlers": U+FFFD for each undecodable part, which CPython's UTF-8
decoder takes to be the maximal subpart of Unicode §3.9 D93b): the bytes decode to the characters when they are,
from the front, the UTF-8 form (M-UTF8's `encode`) of a character followed by bytes that decode to the rest, or a
first error whose report (M-UTF8's `IsReport`) is at offset 0, replaced by one U+FFFD, followed by bytes after its
maximal subpart (the data's end when the data ends inside a character) that decode to the rest. -/
inductive DecodeReplace : List UInt8 → List Char → Prop
  | nil : DecodeReplace [] []
  | char (c : Char) (bs rest : List UInt8) (out : List Char) (hc : bs.map UInt8.toNat = Utf8.encode c.toNat)
      (h : DecodeReplace rest out) : DecodeReplace (bs ++ rest) (c :: out)
  | replace (l : List UInt8) (len : Option Nat) (out : List Char) (hr : Utf8.IsReport l 0 len)
      (h : DecodeReplace (l.drop (len.getD l.length)) out) : DecodeReplace l ('�' :: out)

/-- **The decode of bytes, as a string**: `s` is `bytes.decode('utf-8', 'replace')` of `d`. -/
def Decodes (d : ByteArray) (s : String) : Prop := DecodeReplace d.toList s.toList

theorem decodeReplace_wellFormed {l : List UInt8} {out : List Char} (h : DecodeReplace l out) :
    Utf8.WellFormed l → ((out.map Char.toNat).map Utf8.encode).flatten = l.map UInt8.toNat := by
  induction h with
  | nil => intro _; rfl
  | char c bs rest out hc _ ih =>
    intro hw
    have hr := (Utf8.wellFormed_char_append bs rest ⟨c.toNat, Utf8.char_isScalar c, hc⟩).1 hw
    simp only [List.map_cons, List.flatten_cons, List.map_append, ih hr, hc]
  | replace l len out hr _ _ => intro hw; exact absurd hw hr.1

theorem decodeReplace_noFFFD {l : List UInt8} {out : List Char} (h : DecodeReplace l out) :
    '�' ∉ out → Utf8.WellFormed l := by
  induction h with
  | nil => intro _; exact Utf8.wellFormed_nil
  | char c bs rest out hc _ ih =>
    intro hn
    exact (Utf8.wellFormed_char_append bs rest ⟨c.toNat, Utf8.char_isScalar c, hc⟩).2
      (ih (fun hm => hn (List.mem_cons_of_mem c hm)))
  | replace l len out hr _ _ => intro hn; exact absurd List.mem_cons_self hn

theorem decodeReplace_of_encode (cs : List Char) : ∀ l : List UInt8,
    ((cs.map Char.toNat).map Utf8.encode).flatten = l.map UInt8.toNat → DecodeReplace l cs := by
  induction cs with
  | nil =>
    intro l h
    have : l = [] := by simpa using h.symm
    subst this; exact .nil
  | cons c cs ih =>
    intro l h
    simp only [List.map_cons, List.flatten_cons] at h
    have hk : (l.map UInt8.toNat).take (Utf8.encode c.toNat).length = Utf8.encode c.toNat := by
      rw [← h, List.take_left' rfl]
    have hd : (l.map UInt8.toNat).drop (Utf8.encode c.toNat).length =
        ((cs.map Char.toNat).map Utf8.encode).flatten := by
      rw [← h, List.drop_left' rfl]
    rw [← List.take_append_drop (Utf8.encode c.toNat).length l]
    exact .char c _ _ cs (by rw [List.map_take, hk]) (ih _ (by rw [List.map_drop, hd]))

theorem map_toNat_inj : ∀ a b : List Char, a.map Char.toNat = b.map Char.toNat → a = b
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | x :: xs, y :: ys, h => by
    simp only [List.map_cons, List.cons.injEq] at h
    rw [Char.toNat_inj.1 h.1, map_toNat_inj xs ys h.2]

/-- **K1Spec's `textOf` is `bytes.decode('utf-8', 'replace')` on every well-formed UTF-8 byte array**: it is a
decode, and the only one. -/
theorem textOf_eq (d : ByteArray) (h : Utf8.WellFormed d.toList) :
    Decodes d (K1Spec.textOf d) ∧ ∀ s, Decodes d s → s = K1Spec.textOf d := by
  obtain ⟨s, hs, _⟩ := (Utf8.fromUTF8?_spec d).1 h
  have ht : K1Spec.textOf d = s := by simp [K1Spec.textOf, hs]
  rw [ht]
  obtain ⟨hsc, hse⟩ := Utf8.fromUTF8?_chars d s hs
  refine ⟨decodeReplace_of_encode s.toList d.toList hse, fun t ht' => ?_⟩
  have h1 := decodeReplace_wellFormed ht' h
  have hc' : ∀ c ∈ t.toList.map Char.toNat, Utf8.IsScalar c := by
    intro c hc
    simp only [List.mem_map] at hc
    obtain ⟨ch, _, rfl⟩ := hc
    exact Utf8.char_isScalar ch
  have := Utf8.encodeAll_inj _ _ hc' hsc (h1.trans hse.symm)
  have := map_toNat_inj _ _ this
  rw [← String.ofList_toList (s := t), this, String.ofList_toList]

/-- **On an ill-formed byte array**, K1Spec's `textOf` is the empty string, while every
`bytes.decode('utf-8', 'replace')` of it holds a U+FFFD: the two differ there. -/
theorem textOf_illFormed (d : ByteArray) (h : ¬ Utf8.WellFormed d.toList) :
    K1Spec.textOf d = "" ∧ ∀ s, Decodes d s → '�' ∈ s.toList := by
  refine ⟨?_, fun s hs => ?_⟩
  · simp [K1Spec.textOf, (Utf8.fromUTF8?_spec d).2 h]
  · exact Classical.byContradiction fun hn => h (decodeReplace_noFFFD hs hn)

theorem char_toNat_ofNat (n : Nat) (h : Utf8.IsScalar n) : (Char.ofNat n).toNat = n := by
  unfold Utf8.IsScalar at h
  have hv : n.isValidChar := by unfold Nat.isValidChar; omega
  simp [Char.ofNat, hv, Char.ofNatAux, Char.toNat]

theorem map_toNat_inj_u8 : ∀ a b : List UInt8, a.map UInt8.toNat = b.map UInt8.toNat → a = b
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | x :: xs, y :: ys, h => by
    simp only [List.map_cons, List.cons.injEq] at h
    rw [UInt8.toNat_inj.1 h.1, map_toNat_inj_u8 xs ys h.2]

/-- One character's UTF-8 form at the front is never the start of a first error. -/
theorem not_report_char (c : Char) (bs rest : List UInt8) (hc : bs.map UInt8.toNat = Utf8.encode c.toNat)
    (len : Option Nat) : ¬ Utf8.IsReport (bs ++ rest) 0 len := by
  intro hr
  have hs : Utf8.EncodesChar bs := ⟨c.toNat, Utf8.char_isScalar c, hc⟩
  have hne := Utf8.encodesChar_ne_nil bs hs
  have hw : Utf8.WellFormed bs := by
    have := (Utf8.wellFormed_char_append bs [] hs).2 Utf8.wellFormed_nil
    simpa using this
  apply hr.2.1.2.2 bs.length (by cases bs with | nil => exact absurd rfl hne | cons _ _ => simp) (by simp)
  rw [List.take_left' rfl]
  exact hw

/-- **`DecodeReplace` has at most one result** on every byte list. -/
theorem decodeReplace_unique {l : List UInt8} {o₁ : List Char} (h₁ : DecodeReplace l o₁) :
    ∀ o₂, DecodeReplace l o₂ → o₁ = o₂ := by
  induction h₁ with
  | nil =>
    intro o₂ h₂
    generalize hl : ([] : List UInt8) = l at h₂
    cases h₂ with
    | nil => rfl
    | char c bs rest out hc _ =>
      have : bs = [] := (List.append_eq_nil_iff.1 hl.symm).1
      subst this
      exact absurd (by simpa using hc.symm) (Utf8.encode_ne_nil c.toNat)
    | replace _ len out hr _ => subst hl; exact absurd Utf8.wellFormed_nil hr.1
  | char c bs rest out hc _ ih =>
    intro o₂ h₂
    generalize hl : bs ++ rest = l at h₂
    cases h₂ with
    | nil =>
      exact absurd (List.append_eq_nil_iff.1 hl).1 (Utf8.encodesChar_ne_nil bs ⟨c.toNat, Utf8.char_isScalar c, hc⟩)
    | char c' bs' rest' out' hc' h' =>
      have hm := congrArg (List.map UInt8.toNat) hl
      simp only [List.map_append, hc, hc'] at hm
      obtain ⟨e1, e2⟩ := Utf8.encode_append_inj _ _ (Utf8.char_isScalar c) (Utf8.char_isScalar c') _ _ hm
      have hcc : c = c' := Char.toNat_inj.1 e1
      subst hcc
      rw [map_toNat_inj_u8 _ _ e2] at ih
      rw [ih out' h']
    | replace _ len out' hr _ => subst hl; exact absurd hr (not_report_char c bs rest hc len)
  | replace l len out hr _ ih =>
    intro o₂ h₂
    generalize hl : l = l' at h₂
    cases h₂ with
    | nil => subst hl; exact absurd Utf8.wellFormed_nil hr.1
    | char c bs rest out' hc _ => subst hl; exact absurd hr (not_report_char c bs rest hc len)
    | replace _ len' out' hr' h' =>
      subst hl
      have := (Utf8.report_unique _ _ _ _ _ hr hr').2
      subst this
      rw [ih out' h']

/-- A non-empty well-formed prefix starts with one character's UTF-8 form. -/
theorem first_char (l : List UInt8) (q : Nat) (hq : 0 < q) (hql : q ≤ l.length)
    (hw : Utf8.WellFormed (l.take q)) :
    ∃ c : Char, (l.take (Utf8.encode c.toNat).length).map UInt8.toNat = Utf8.encode c.toNat := by
  obtain ⟨cs, hcs, he⟩ := hw
  cases cs with
  | nil =>
    simp only [List.map_nil, List.flatten_nil, List.map_eq_nil_iff, List.take_eq_nil_iff] at he
    rcases he with h | h
    · omega
    · subst h; simp at hql; omega
  | cons c cs =>
    have hc := hcs c List.mem_cons_self
    refine ⟨Char.ofNat c, ?_⟩
    rw [char_toNat_ofNat c hc]
    simp only [List.map_cons, List.flatten_cons] at he
    have hk : (Utf8.encode c).length ≤ q := by
      have := congrArg List.length he
      simp only [List.length_map, List.length_take, List.length_append] at this
      omega
    have : l.take (Utf8.encode c).length = (l.take q).take (Utf8.encode c).length := by
      rw [List.take_take, Nat.min_eq_left hk]
    rw [this, List.map_take, he, List.take_left' rfl]

/-- **`DecodeReplace` has a result on every byte list**: with `decodeReplace_unique`, `bytes.decode('utf-8',
'replace')` is a function of the bytes. -/
theorem decodeReplace_total (n : Nat) : ∀ l : List UInt8, l.length ≤ n → ∃ out, DecodeReplace l out := by
  induction n with
  | zero =>
    intro l hl
    have : l = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst this
    exact ⟨[], .nil⟩
  | succ n ih =>
    intro l hl
    have charStep : ∀ q, 0 < q → q ≤ l.length → Utf8.WellFormed (l.take q) → ∃ out, DecodeReplace l out := by
      intro q hq hql hw
      obtain ⟨c, hc⟩ := first_char l q hq hql hw
      have hne := Utf8.encode_ne_nil c.toNat
      have hlen : 0 < (Utf8.encode c.toNat).length := by
        cases h : Utf8.encode c.toNat with
        | nil => exact absurd h hne
        | cons _ _ => simp
      obtain ⟨out, ho⟩ := ih (l.drop (Utf8.encode c.toNat).length) (by simp; omega)
      refine ⟨c :: out, ?_⟩
      rw [← List.take_append_drop (Utf8.encode c.toNat).length l]
      exact .char c _ _ out hc ho
    cases hl0 : l with
    | nil => exact ⟨[], .nil⟩
    | cons b bs =>
      rw [← hl0]
      have hpos : 0 < l.length := by rw [hl0]; simp
      cases hs : K1Spec.decodeScan l.length l 0 with
      | none =>
        have hw := (Utf8.decodeScan_none_iff l.length l 0 (Nat.le_refl _)).1 hs
        exact charStep l.length hpos (Nat.le_refl _) (by rw [List.take_length]; exact hw)
      | some e =>
        obtain ⟨q, len, r⟩ := e
        have hr := (Utf8.decodeScan_report l.length l 0 (Nat.le_refl _) q len r hs).2
        simp only [Nat.sub_zero] at hr
        by_cases hq : q = 0
        · subst hq
          have hd : (l.drop (len.getD l.length)).length ≤ n := by
            cases len with
            | none => simp
            | some k =>
              have hk : 1 ≤ k := hr.2.2.2.1
              simp only [Option.getD_some, List.length_drop]
              omega
          obtain ⟨out, ho⟩ := ih _ hd
          exact ⟨'�' :: out, .replace l len out hr ho⟩
        · exact charStep q (by omega) hr.2.1.1 hr.2.1.2.1

/-- **`bytes.decode('utf-8', 'replace')` is a function of the bytes**: every byte list has exactly one decode. -/
theorem decodeReplace_function (l : List UInt8) : ∃ out, DecodeReplace l out ∧ ∀ o, DecodeReplace l o → o = out := by
  obtain ⟨out, h⟩ := decodeReplace_total l.length l (Nat.le_refl _)
  exact ⟨out, h, fun o ho => (decodeReplace_unique h o ho).symm⟩

/-- **On every ill-formed byte array, CPython's decode and K1Spec's `textOf` differ**: the decode exists, holds a
U+FFFD, and is not `textOf`'s "". -/
theorem textOf_illFormed_differs (d : ByteArray) (h : ¬ Utf8.WellFormed d.toList) :
    ∃ s, Decodes d s ∧ '�' ∈ s.toList ∧ s ≠ K1Spec.textOf d := by
  obtain ⟨out, ho⟩ := decodeReplace_total d.toList.length d.toList (Nat.le_refl _)
  have hd : Decodes d (String.ofList out) := by
    unfold Decodes; rw [String.toList_ofList]; exact ho
  have hm := (textOf_illFormed d h).2 _ hd
  refine ⟨String.ofList out, hd, hm, fun he => ?_⟩
  rw [(textOf_illFormed d h).1] at he
  rw [he] at hm
  simp at hm

/-! ## `str` order -/

/-- `unicode_compare` (Objects/unicodeobject.c) over code points: the first differing code point decides; when one
runs out first, it is the lesser. -/
def compareCodes : List Nat → List Nat → Ordering
  | [], [] => .eq
  | [], _ :: _ => .lt
  | _ :: _, [] => .gt
  | a :: as, b :: bs => if a < b then .lt else if b < a then .gt else compareCodes as bs

/-- **`str` comparison** (`PyUnicode_Compare`; `s < t` is `compare s t = .lt`, Doc/reference/expressions.rst
"Value comparisons": strings compare lexicographically by the numerical Unicode code points of their characters). -/
def strCompare (s t : String) : Ordering := compareCodes (s.toList.map Char.toNat) (t.toList.map Char.toNat)

theorem compareCodes_swap : ∀ a b : List Nat, compareCodes b a = (compareCodes a b).swap
  | [], [] => rfl
  | [], _ :: _ => rfl
  | _ :: _, [] => rfl
  | x :: xs, y :: ys => by
    simp only [compareCodes]
    by_cases h1 : x < y
    · have : ¬ y < x := by omega
      simp [h1, this]
    · by_cases h2 : y < x
      · simp [h1, h2]
      · simp only [h1, h2, ↓reduceIte]; exact compareCodes_swap xs ys

theorem compareCodes_self_append : ∀ (e x y : List Nat), compareCodes (e ++ x) (e ++ y) = compareCodes x y
  | [], _, _ => rfl
  | a :: e, x, y => by
    simp only [List.cons_append, compareCodes, Nat.lt_irrefl, ↓reduceIte]
    exact compareCodes_self_append e x y

theorem list_lt_iff : ∀ a b : List Char, a < b ↔ compareCodes (a.map Char.toNat) (b.map Char.toNat) = .lt
  | [], [] => by simp [compareCodes, List.not_lt_nil]
  | [], _ :: _ => by simp [compareCodes, List.nil_lt_cons]
  | _ :: _, [] => by simp [compareCodes, List.not_lt_nil]
  | x :: xs, y :: ys => by
    rw [List.cons_lt_cons_iff, List.map_cons, List.map_cons, compareCodes, list_lt_iff xs ys]
    have hl : x < y ↔ x.toNat < y.toNat := Char.lt_def
    by_cases h1 : x.toNat < y.toNat
    · simp [h1, hl]
    · by_cases h2 : y.toNat < x.toNat
      · have : x ≠ y := fun h => by subst h; omega
        simp [h1, h2, hl, this]
      · have : x = y := Char.toNat_inj.1 (by omega)
        simp [this]

/-- **K1Spec's and K1Json's string order (Lean's `String` `<`) is CPython's `str` order**: code point order, for
every pair of strings. -/
theorem lt_iff_strCompare (s t : String) : s < t ↔ strCompare s t = .lt := by
  rw [String.lt_iff, list_lt_iff]; rfl

/-- **`String`'s `≤`**, which K1Spec's sorts (`insertByPath`, `insertArt`) and K1Json's `keyLe` decide, is
`strCompare s t ≠ .gt`. -/
theorem le_iff_strCompare (s t : String) : s ≤ t ↔ strCompare s t ≠ .gt := by
  show ¬ t < s ↔ _
  rw [lt_iff_strCompare]
  unfold strCompare
  rw [compareCodes_swap]
  cases compareCodes (s.toList.map Char.toNat) (t.toList.map Char.toNat) <;> simp [Ordering.swap]

/-- One code point's UTF-8 form (M-UTF8's `encode`) decides the order against another's, whatever follows. -/
theorem compareCodes_encode (c c' : Nat) (hc : Utf8.IsScalar c) (hc' : Utf8.IsScalar c') (hne : c ≠ c')
    (x y : List Nat) :
    compareCodes (Utf8.encode c ++ x) (Utf8.encode c' ++ y) = if c < c' then .lt else .gt := by
  have h1 := Utf8.encode_cases c hc
  have h2 := Utf8.encode_cases c' hc'
  rcases h1 with ⟨b1, e1⟩ | ⟨a1, b1, e1⟩ | ⟨a1, b1, e1⟩ | ⟨a1, b1, e1⟩ <;>
  rcases h2 with ⟨b2, e2⟩ | ⟨a2, b2, e2⟩ | ⟨a2, b2, e2⟩ | ⟨a2, b2, e2⟩ <;>
  rw [e1, e2] <;> simp only [List.cons_append, List.nil_append, compareCodes] <;>
  repeat' split
  all_goals first | rfl | omega

/-- **Code-point order is UTF-8 byte order** (M-UTF8's `encode`), on every pair of lists of scalar values. -/
theorem compareCodes_encodeAll : ∀ (cs cs' : List Nat), (∀ c ∈ cs, Utf8.IsScalar c) → (∀ c ∈ cs', Utf8.IsScalar c) →
    compareCodes (cs.map Utf8.encode).flatten (cs'.map Utf8.encode).flatten = compareCodes cs cs'
  | [], [], _, _ => rfl
  | [], c' :: _, _, h' => by
    simp only [List.map_cons, List.flatten_cons, List.map_nil, List.flatten_nil, compareCodes]
    cases he : Utf8.encode c' with
    | nil => exact absurd he (Utf8.encode_ne_nil c')
    | cons _ _ => rfl
  | c :: _, [], h, _ => by
    simp only [List.map_cons, List.flatten_cons, List.map_nil, List.flatten_nil, compareCodes]
    cases he : Utf8.encode c with
    | nil => exact absurd he (Utf8.encode_ne_nil c)
    | cons _ _ => rfl
  | c :: cs, c' :: cs', h, h' => by
    simp only [List.map_cons, List.flatten_cons, compareCodes]
    by_cases hcc : c = c'
    · subst hcc
      simp only [compareCodes_self_append, Nat.lt_irrefl, ↓reduceIte]
      exact compareCodes_encodeAll cs cs' (fun x hx => h x (List.mem_cons_of_mem c hx))
        (fun x hx => h' x (List.mem_cons_of_mem c hx))
    · rw [compareCodes_encode c c' (h c List.mem_cons_self) (h' c' List.mem_cons_self) hcc]
      by_cases hl : c < c'
      · simp [hl]
      · have : c' < c := by omega
        simp [hl, this]

/-- A string's UTF-8 bytes are its code points' `encode`s. -/
theorem toUTF8_map (s : String) :
    s.toUTF8.toList.map UInt8.toNat = ((s.toList.map Char.toNat).map Utf8.encode).flatten := by
  rw [String.toUTF8_eq_toByteArray, ← String.utf8Encode_toList, K1Texts.toList_eq_data, List.utf8Encode,
    List.toList_data_toByteArray]
  induction s.toList with
  | nil => simp
  | cons ch cs ih => simp only [List.flatMap_cons, List.map_append, List.map_cons, List.flatten_cons,
      Utf8.utf8EncodeChar_eq, ih]

/-- **CPython's `str` order is the UTF-8 byte order** of the strings, for every pair of strings. -/
theorem strCompare_utf8 (s t : String) :
    strCompare s t = compareCodes (s.toUTF8.toList.map UInt8.toNat) (t.toUTF8.toList.map UInt8.toNat) := by
  rw [toUTF8_map, toUTF8_map, compareCodes_encodeAll]
  · rfl
  all_goals
    intro c hc
    simp only [List.mem_map] at hc
    obtain ⟨ch, _, rfl⟩ := hc
    exact Utf8.char_isScalar ch

/-! ## Conformance: CPython 3.14.8's own behaviour

Each example below was generated by running python3.14 (3.14.8) on the same input; the printed result is in
premises/nodes/M-PY-TEXT/NOTES.md. These are evidence (closed computations), not certificates. -/

/-- `"a\r\nb\rc\n\nd".splitlines(keepends=True)`. -/
example : splitlines "a\r\nb\rc\n\nd" = ["a\r\n", "b\r", "c\n", "\n", "d"] := by decide

/-- `"a\x1cb\u2028c\x85\r\r\n".splitlines(keepends=True)`: a lone "\r", then "\r\n" as one boundary. -/
example : splitlines "a\x1cb\u2028c\u0085\r\r\n" = ["a\x1c", "b\u2028", "c\u0085", "\r", "\r\n"] := by decide

/-- `"x\r".splitlines(keepends=True)` and `"".splitlines(keepends=True)`. -/
example : splitlines "x\r" = ["x\r"] ∧ splitlines "" = [] := by decide

/-- `l[-100:3]`, `l[2:100]`, `l[-2:-1]`, `l[3:1]`, `l[-2**63:2**63-1]`, `l[2**70:-2**70]` on `l = [0, 1, 2, 3, 4]`. -/
example : let l := [0, 1, 2, 3, 4]
    slice l (-100) 3 = [0, 1, 2] ∧ slice l 2 100 = [2, 3, 4] ∧ slice l (-2) (-1) = [3] ∧ slice l 3 1 = [] ∧
      slice l (-2 ^ 63) (2 ^ 63 - 1) = l ∧ slice l (2 ^ 70) (-2 ^ 70) = [] := by decide

/-- `repr({"k": [None, {}], "j": "v"})`, `repr("a'b")`, `repr('a\'"b')`, `repr("\t\n\r\x00\x7f\\")`, `repr(-12)`,
`repr(True)`, `repr([1, "x", []])` (all ASCII, so the printable predicate is never consulted; any one is taken). -/
example : let pr : Nat → Bool := fun _ => true
    repr pr (.dict [("k", .list [.none, .dict []]), ("j", .str "v")]) = "{'k': [None, {}], 'j': 'v'}" ∧
      strRepr pr "a'b" = "\"a'b\"" ∧ strRepr pr "a'\"b" = "'a\\'\"b'" ∧
      strRepr pr "\t\n\r\x00\x7f\\" = "'\\t\\n\\r\\x00\\x7f\\\\'" ∧ repr pr (.int (-12)) = "-12" ∧
      repr pr (.bool true) = "True" ∧ repr pr (.list [.int 1, .str "x", .list []]) = "[1, 'x', []]" := by
  decide

/-- `repr('\x85')`, with a printable predicate that answers the Unicode database's false for U+0085. -/
example : strRepr (fun _ => false) "\u0085" = "'\\x85'" := by decide

/-- `"\uffff" < "\U00010000"`, `"ab" < "abc"`, and not `"b" < "ab"`. -/
example : strCompare "\uFFFF" (String.ofList [Char.ofNat 0x10000]) = .lt ∧ strCompare "ab" "abc" = .lt ∧
    strCompare "b" "ab" = .gt := by
  decide

/-- `b"a\xffb".decode("utf-8", "replace")` is `'a�b'`. -/
example : DecodeReplace [0x61, 0xFF, 0x62] ['a', '�', 'b'] :=
  .char 'a' [0x61] [0xFF, 0x62] _ rfl
    (.replace [0xFF, 0x62] (some 1) _
      (Utf8.decodeScan_report 2 _ 0 (Nat.le_refl _) 0 (some 1) "invalid start byte" rfl).2
      (.char 'b' [0x62] [] [] rfl .nil))

/-- `bytes([0xE1, 0x80, 0x41]).decode("utf-8", "replace")` is `'�A'`: E1 80 is one maximal subpart. -/
example : DecodeReplace [0xE1, 0x80, 0x41] ['�', 'A'] :=
  .replace _ (some 2) _ (Utf8.decodeScan_report 3 _ 0 (Nat.le_refl _) 0 (some 2) "invalid continuation byte" rfl).2
    (.char 'A' [0x41] [] [] rfl .nil)

end Assure.PyText
