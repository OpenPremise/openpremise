# M-PY-TEXT: a Lean model of the CPython 3.14.8 text operations K1's spec leans on

File: `grammar/PyText.lean` (module `grammar.PyText`, namespace `Assure.PyText`), importing `grammar.K1Json` (and
through it M-UTF8, `grammar.Utf8`, and `grammar.K1Spec`). Sources and release: `CITATION.json` (CPython 3.14.8:
Doc/library/stdtypes.rst, Objects/unicodectype.c, Objects/stringlib/split.h, Python/ceval.c, Objects/sliceobject.c,
Objects/listobject.c, Objects/unicodeobject.c, Objects/longobject.c, Doc/library/codecs.rst; M-UTF8). Status:
**complete** for the three children of P-PY-TEXT-SEMANTICS the plan gives this model; the open parts are the pins and
the domain edges named under "Open".

## The model (stated from CPython, no K1Spec function in any definition)

- **Line boundaries**: `lineBoundaries` (the code points 0x0A, 0x0B, 0x0C, 0x0D, 0x1C, 0x1D, 0x1E, 0x85, 0x2028,
  0x2029: stdtypes.rst's table, `_PyUnicode_IsLinebreak`), `isLinebreak`.
- **`splitlines(keepends=True)`**: `linesOf` (split.h's scan: a line runs to and includes the next boundary, "\r\n" one
  boundary, a non-empty tail is the last line), `splitlines : String → List String`.
- **Slicing**: `ssizeMax`/`ssizeMin` (64-bit `Py_ssize_t`), `sliceIndex` (`_PyEval_SliceIndex`'s clamp),
  `adjustIndex` and `sliceLength` (`PySlice_AdjustIndices`, step 1), `items` (`list_slice`'s copy, element by element),
  `sliceWith unpack`, `slice = sliceWith sliceIndex` (`list_subscript`).
- **Order**: `compareCodes` (`unicode_compare` on code points), `strCompare`.
- **repr and type name**: `PyVal` (none, bool, int as an `Int`, str, list, dict as its items in insertion order: the
  values json.loads makes with no float), `escAscii`/`escape`/`quoteOf`/`strRepr` (`unicode_repr`; the Unicode
  database's `Py_UNICODE_ISPRINTABLE` is the parameter `printable`, consulted only above 0x7F), `hexDigits`/`hexd`/
  `hexN` (`Py_hexdigits`), `intRepr` (`long_to_decimal_string`), `repr` (with `reprList`, `reprDict`), `typeName`.
- **The value domain**: `Ascii v` (every str and dict key ASCII). `toVal : PyVal → K1Spec.Val` maps an int to its
  decimal text `intRepr i` (the text `int.__repr__` and json.dumps both write; `intRepr_eq_toString`: it is Lean's
  `toString`). K1Spec's `Val` and `Assure.K1Json.Value` have the same six constructors: `valToValue` and `valueToVal`
  are mutually inverse (`valueToVal_valToValue`, `valToValue_valueToVal`), so every statement over `Val` is one over
  json.rs's `Value`.
- **`bytes.decode('utf-8', 'replace')`**: `DecodeReplace : List UInt8 → List Char → Prop` (front to back: one
  character's UTF-8 form, M-UTF8's `encode`, or a first error whose M-UTF8 report `IsReport l 0 len` is at offset 0,
  replaced by one U+FFFD and skipped to the end of its maximal subpart), `Decodes d s`. It is a function of the bytes:
  every byte list has exactly one decode (`decodeReplace_function`).

## Per premise

### P-PY-TEXT-SEMANTICS (id 9d870868114050bd7b26a728ec2cbbc8f1a5f1fff0f627df49feb2356e3a2761 at this base; the plan names its predecessor 84e7a032...)

The plan's four children; this model discharges the Lean half of children 2, 3 and 4 (child 1, the decode error, is
M-UTF8's and is not restated here).

- **Child 2, splitLines/pySlice** — discharged by:
  - `Assure.PyText.splitLines_eq : ∀ s : String, K1Spec.splitLines s = (splitlines s).map String.toList`
  - `Assure.PyText.lineBreak_set : ∀ c : Char, (c == '\r' || K1Spec.isLineBreak c) = true ↔ c.toNat ∈ lineBoundaries`
  - `Assure.PyText.pySlice_eq_adjusted : ∀ (l : List α) (a b : Int), K1Spec.pySlice l a b = sliceWith id l a b`
  - `Assure.PyText.pySlice_eq : ∀ (l : List α) (a b : Int), (l.length : Int) ≤ ssizeMax → K1Spec.pySlice l a b = slice l a b`
  - `Assure.PyText.pySlice_eq_i64 : ∀ (l : List α) (a b : Int), (ssizeMin ≤ a ∧ a ≤ ssizeMax) → (ssizeMin ≤ b ∧ b ≤ ssizeMax) → K1Spec.pySlice l a b = slice l a b`

  `pySlice_eq` is the wider case (every `Int` bound, every list CPython can hold: `PY_SSIZE_T_MAX` items at most);
  `pySlice_eq_i64` is the plan's i64 case, on every list. A Lean list longer than `PY_SSIZE_T_MAX` with an int bound
  past it is the one place the clamp matters; CPython cannot build such a list.
  Statement a later `refined_by` claim would cite: "K1Spec.splitLines s = (Assure.PyText.splitlines s).map
  String.toList for every s, and K1Spec.pySlice l a b = Assure.PyText.slice l a b for every list l with at most
  PY_SSIZE_T_MAX items and all integers a, b (Assure.PyText.splitLines_eq, Assure.PyText.pySlice_eq,
  Assure.PyText.pySlice_eq_i64)".

- **Child 3, order** — discharged by:
  - `Assure.PyText.lt_iff_strCompare : ∀ s t : String, s < t ↔ strCompare s t = .lt`
  - `Assure.PyText.le_iff_strCompare : ∀ s t : String, s ≤ t ↔ strCompare s t ≠ .gt`
  - `Assure.PyText.strCompare_utf8 : ∀ s t : String, strCompare s t = compareCodes (s.toUTF8.toList.map UInt8.toNat) (t.toUTF8.toList.map UInt8.toNat)`
  - `Assure.PyText.compareCodes_encodeAll : ∀ cs cs' : List Nat, (∀ c ∈ cs, Utf8.IsScalar c) → (∀ c ∈ cs', Utf8.IsScalar c) → compareCodes (cs.map Utf8.encode).flatten (cs'.map Utf8.encode).flatten = compareCodes cs cs'`

  K1Spec's sorts (`insertByPath`, `insertArt`) decide `String`'s `≤`, K1Spec's `targetLT` uses `String`'s `<`, and
  K1Json's `keyLe` decides `≤`: `le_iff_strCompare` and `lt_iff_strCompare` are those orders. **The base does not carry
  the UTF-8 byte-order half the plan calls proved** (P-K1-STRING-ORDER-UTF8, "grammar/K1Prims.lean"): no
  grammar/K1Prims.lean exists at 8b2966f1, and neither grammar/Utf8.lean nor grammar/K1Json*.lean has an order
  theorem. It is proved here over `Assure.Utf8.encode` as `compareCodes_encodeAll` (and, on strings, `strCompare_utf8`).
  Statement to cite: "Lean's String order (K1Spec's and K1Json's) is Assure.PyText.strCompare, code point order, and
  that equals the order of the strings' UTF-8 bytes (Assure.PyText.lt_iff_strCompare, le_iff_strCompare,
  strCompare_utf8)".

- **Child 4, pyRepr/pyTypeName/textOf** — discharged by:
  - `Assure.PyText.pyReprV_toVal : ∀ (printable : Nat → Bool) (v : PyVal), Ascii v → K1Spec.pyReprV (toVal v) = repr printable v`
  - `Assure.PyText.pyRepr_eq : ∀ (printable : Nat → Bool) (v : Option PyVal), (∀ x, v = some x → Ascii x) → K1Spec.pyRepr (v.map toVal) = repr printable (v.getD .none)`
  - `Assure.PyText.pyStrRepr_eq : ∀ (printable : Nat → Bool) (s : String), (∀ c ∈ s.toList, c.toNat < 0x80) → K1Spec.pyStrRepr s = strRepr printable s`
  - `Assure.PyText.pyTypeName_eq : ∀ v : PyVal, K1Spec.pyTypeName (toVal v) = typeName v`
  - `Assure.PyText.textOf_eq : ∀ d : ByteArray, Utf8.WellFormed d.toList → Decodes d (K1Spec.textOf d) ∧ ∀ s, Decodes d s → s = K1Spec.textOf d`
  - `Assure.PyText.textOf_illFormed : ∀ d : ByteArray, ¬ Utf8.WellFormed d.toList → K1Spec.textOf d = "" ∧ ∀ s, Decodes d s → '�' ∈ s.toList`
  - `Assure.PyText.textOf_illFormed_differs : ∀ d : ByteArray, ¬ Utf8.WellFormed d.toList → ∃ s, Decodes d s ∧ '�' ∈ s.toList ∧ s ≠ K1Spec.textOf d`
  - `Assure.PyText.decodeReplace_function : ∀ l : List UInt8, ∃ out, DecodeReplace l out ∧ ∀ o, DecodeReplace l o → o = out`
    (from `decodeReplace_total` and `decodeReplace_unique`): the model's decode is a function of the bytes.

  Statement to cite: "On every json.loads value with every str ASCII and no float (Assure.PyText.PyVal with Ascii),
  K1Spec.pyRepr and pyTypeName are Assure.PyText.repr and typeName (for every printable predicate), and on every
  well-formed UTF-8 byte array K1Spec.textOf is the unique Assure.PyText.Decodes result
  (Assure.PyText.pyReprV_toVal, pyRepr_eq, pyTypeName_eq, textOf_eq)".

### P-K1-OUTPUT-TRANSCRIPTION (K1Spec functions it uses)

The K1Spec functions the output transcription reads (`splitLines`, `pySlice`, `textOf` in `spans`/`spanRow`;
`pyRepr`, `pyTypeName` in the refusal texts; the path and target orders) now each equal a CPython-stated function by
the theorems above. Nothing of the Rust side (M-RUST-SEM) is touched; this premise's open children are unchanged.

## Findings (where K1Spec and CPython differ)

- **Outside the ASCII domain, `repr` differs**: `pyStrRepr_nonAscii_differs : ∀ printable, printable 0x85 = false →
  K1Spec.pyStrRepr "\u0085" ≠ strRepr printable "\u0085"`. CPython 3.14.8 takes the escape: `repr('\x85')` is
  `'\x85'` (python3.14 run below), while K1Spec writes the character itself. The premise's domain is "every string
  ASCII", so this is a domain edge, not a contradiction of the premise; a K1 input whose declaration holds a
  non-printable non-ASCII character reaches it.
- **On ill-formed UTF-8, `textOf` is ""**, while `bytes.decode('utf-8', 'replace')` holds a U+FFFD
  (`textOf_illFormed`, `textOf_illFormed_differs`: on every ill-formed byte array the two differ; CPython: `b"a\xffb".decode("utf-8", "replace")` is `'a�b'`). K1's spans are taken only of
  parsed files, which ingest accepts as UTF-8, so the premise states the valid case only.

## Bounded checks (decide)

- `hexd_eq_hexDigit : ∀ n, n < 16 → hexd n = K1Spec.hexDigit n` is `decide` over the sixteen digits: it compares two
  closed digit tables (`Py_hexdigits` and K1Spec's arithmetic form), which is all the lemma states. It is used inside
  `hexN_two` and so `escape_ascii`.
- The conformance `example`s at the end of grammar/PyText.lean are closed `decide`/term checks: evidence, not
  certificates.

## Conformance evidence (python3.14, 3.14.8)

Generated by running python3.14 (3.14.8, `sys.version` "3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]") on
the same inputs; every `example` in the file's Conformance section is one of these runs:

```
'a\r\nb\rc\n\nd'.splitlines(keepends=True)        -> ['a\r\n', 'b\r', 'c\n', '\n', 'd']
'x\r'.splitlines(True), ''.splitlines(True)       -> ['x\r'] []
'a\x1cb\u2028c\x85\r\r\n'.splitlines(True)        -> ['a\x1c', 'b\u2028', 'c\x85', '\r', '\r\n']
l=[0..4]: l[-100:3] l[2:100] l[-2:-1] l[3:1] l[-2**63:2**63-1] l[2**70:-2**70]
                                                  -> [0, 1, 2] [2, 3, 4] [3] [] [0, 1, 2, 3, 4] []
repr({"k":[None,{}],"j":"v"}) repr("a'b") repr('a\'"b') repr("\t\n\r\x00\x7f\\") repr(-12) repr(True) repr([1,"x",[]])
                                                  -> {'k': [None, {}], 'j': 'v'} "a'b" 'a\'"b' '\t\n\r\x00\x7f\\' -12 True [1, 'x', []]
repr('\x85')                                      -> '\x85'
'\uffff' < '\U00010000', 'ab' < 'abc', 'b' < 'ab' -> True True False
b"a\xffb".decode("utf-8","replace"), bytes([0xE1,0x80,0x41]).decode("utf-8","replace")
                                                  -> 'a�b' '�A'
```

The line-boundary set was checked exhaustively: every scalar value c with `len(('a'+chr(c)+'b').splitlines()) == 2`
is exactly `lineBoundaries` (0xa 0xb 0xc 0xd 0x1c 0x1d 0x1e 0x85 0x2028 0x2029).

A differential run (outside the tree; Lean evaluating the model in a scratch file, compared with python3.14):
300 random strings over the boundaries, tab, space, U+2028, U+2029 and é under `splitlines`; 428 ASCII strings
(300 random and the 128 single characters) under `strRepr`; 200 random pairs of bounds (small and ±2^64) on a
seven-item list under `slice`: 928 results, 0 mismatches.

## Open

- The pins: that CPython 3.14.8 implements the cited functions as stated (PIN-CPYTHON-3.14.8). The source text was
  not fetched in this unit (no network on the host); the file and function names are cited from the release.
- `Py_UNICODE_ISPRINTABLE` above 0x7F is a parameter (`printable`), not modelled; every theorem on the ASCII domain
  holds for every such predicate.
- M-PY-JSON: that json.loads's values on K1's inputs are `PyVal` values with `toVal` the `K1Spec.Val` the spec reads.
