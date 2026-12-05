import grammar.K1JsonRound

/-! A model of CPython 3.14.8's `json.loads` of bytes and of
`json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')`, stated from the
CPython 3.14.8 documentation (Library Reference §json, "Basic Usage", "Encoders and Decoders") and its source:
Lib/json/__init__.py (`loads`, `detect_encoding`), Lib/json/decoder.py (`JSONDecoder.decode`, `raw_decode`,
`WHITESPACE`), Lib/json/scanner.py (`NUMBER_RE`), Lib/json/encoder.py (`ESCAPE_DCT`, `JSONEncoder.encode`,
`iterencode`), and the C accelerator the default decoder and encoder use, Modules/_json.c (`scanstring_unicode`,
`_parse_object_unicode`, `_parse_array_unicode`, `scan_once_unicode`, `_match_number_unicode`,
`encoder_listencode_obj`, `encoder_listencode_dict`, `write_escaped_unicode`), and Objects/unicodeobject.c with
Python/codecs.c for the `utf-8` codec and its `surrogatepass` handler (Library Reference §codecs "Error Handlers").

A Python `str` is a sequence of code points, lone surrogates included, so the model's text is `List Nat`. The
value domain is `PyValue`; a float is kept as the text the scanner matched (`float(text)` is not evaluated here: no
value K1 reads or writes is a float, and dumps of a float is outside the model). The decoder's errors are kept
by kind, not by message or position. -/

namespace Assure.PyJson

open Assure.K1Json

/-! ## The value domain -/

/-- A value `json.loads` returns with the default hooks: None, bool, int, float (its matched text), str, list,
dict (insertion order, as CPython's dict keeps it). -/
inductive PyValue where
  | none
  | bool (b : Bool)
  | int (n : Int)
  | float (text : List Nat)
  | str (s : List Nat)
  | list (a : List PyValue)
  | dict (m : List (List Nat × PyValue))
deriving Inhabited

/-- Why the model's `loads` or `dumps` stops. -/
inductive PyErr where
  /-- `UnicodeDecodeError` from `bytes.decode(enc, 'surrogatepass')`. -/
  | unicodeDecode
  /-- `json.JSONDecodeError` (any message). -/
  | jsonDecode
  /-- `ValueError` from `int(text)` past `sys.get_int_max_str_digits()` (4300 by default). -/
  | intDigits
  /-- `RecursionError`: nesting past the interpreter's recursion limit (`limit` in `Cfg`, host dependent). -/
  | recursion
  /-- The text was decoded with a UTF-16 or UTF-32 codec; those codecs are not modelled here. -/
  | otherEncoding
  /-- `UnicodeEncodeError` from `str.encode('utf-8')` on a lone surrogate. -/
  | unicodeEncode
  /-- dumps of a float: `float.__repr__` is not modelled. -/
  | floatRepr
deriving DecidableEq, Repr

/-! ## Bytes to text: `detect_encoding` and the `utf-8` codec with `surrogatepass` -/

/-- Lib/json/__init__.py `detect_encoding`'s result. -/
inductive Encoding where
  | utf32 | utf16 | utf8sig | utf16be | utf32be | utf16le | utf32le | utf8
deriving DecidableEq, Repr

/-- Lib/json/__init__.py `detect_encoding`, clause by clause (BOM_UTF32_BE/LE, BOM_UTF16_BE/LE, BOM_UTF8, then the
NUL-byte patterns of the first four, or two, bytes). -/
def detectEncoding (b : List Nat) : Encoding :=
  if b.take 4 = [0x00, 0x00, 0xFE, 0xFF] ∨ b.take 4 = [0xFF, 0xFE, 0x00, 0x00] then .utf32
  else if b.take 2 = [0xFE, 0xFF] ∨ b.take 2 = [0xFF, 0xFE] then .utf16
  else if b.take 3 = [0xEF, 0xBB, 0xBF] then .utf8sig
  else match b with
    | b0 :: b1 :: b2 :: b3 :: _ =>
      if b0 = 0 then (if b1 ≠ 0 then .utf16be else .utf32be)
      else if b1 = 0 then (if b2 ≠ 0 ∨ b3 ≠ 0 then .utf16le else .utf32le)
      else .utf8
    | [b0, b1] => if b0 = 0 then .utf16be else if b1 = 0 then .utf16le else .utf8
    | _ => .utf8

def isCont (b : Nat) : Bool := decide (0x80 ≤ b ∧ b < 0xC0)

/-- The `utf-8` codec (RFC 3629 §4, as Objects/unicodeobject.c decodes it) with the `surrogatepass` handler
(Python/codecs.c): a three-byte sequence `ED A0..BF 80..BF`, which strict UTF-8 refuses, is read as the surrogate
code point it spells. Every other ill-formed sequence is a `UnicodeDecodeError`. -/
def decodeSP : List Nat → Option (List Nat)
  | [] => some []
  | b0 :: r =>
    if b0 < 0x80 then (decodeSP r).map (b0 :: ·)
    else if 0xC2 ≤ b0 ∧ b0 < 0xE0 then
      match r with
      | b1 :: r => if isCont b1 then (decodeSP r).map (((b0 - 0xC0) * 64 + (b1 - 0x80)) :: ·) else none
      | _ => none
    else if 0xE0 ≤ b0 ∧ b0 < 0xF0 then
      match r with
      | b1 :: b2 :: r =>
        if isCont b1 ∧ isCont b2 ∧ (b0 = 0xE0 → 0xA0 ≤ b1) then
          (decodeSP r).map ((((b0 - 0xE0) * 64 + (b1 - 0x80)) * 64 + (b2 - 0x80)) :: ·)
        else none
      | _ => none
    else if 0xF0 ≤ b0 ∧ b0 < 0xF5 then
      match r with
      | b1 :: b2 :: b3 :: r =>
        if isCont b1 ∧ isCont b2 ∧ isCont b3 ∧ (b0 = 0xF0 → 0x90 ≤ b1) ∧ (b0 = 0xF4 → b1 < 0x90) then
          (decodeSP r).map (((((b0 - 0xF0) * 64 + (b1 - 0x80)) * 64 + (b2 - 0x80)) * 64 + (b3 - 0x80)) :: ·)
        else none
      | _ => none
    else none

/-- Lib/json/__init__.py `loads` on bytes: `s.decode(detect_encoding(s), 'surrogatepass')`. `utf-8-sig` drops a
leading BOM and then decodes as `utf-8`. (On `str` input `loads` refuses a leading U+FEFF; on bytes it does not
look, because `utf-8-sig` has removed it.) -/
def decodeBytes (b : List Nat) : Except PyErr (List Nat) :=
  match detectEncoding b with
  | .utf8 => match decodeSP b with | some s => .ok s | none => .error .unicodeDecode
  | .utf8sig => match decodeSP (b.drop 3) with | some s => .ok s | none => .error .unicodeDecode
  | _ => .error .otherEncoding

/-! ## The scanner (Modules/_json.c, strict=True, default hooks) -/

/-- Lib/json/decoder.py `WHITESPACE = r'[ \t\n\r]*'`. -/
def isPyWs (c : Nat) : Bool := c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D

def pws : List Nat → List Nat
  | [] => []
  | c :: r => if isPyWs c then pws r else c :: r

def isDig (c : Nat) : Bool := decide (0x30 ≤ c ∧ c ≤ 0x39)

/-- One hexadecimal digit of `scanstring_unicode`'s `\uXXXX` loop (0-9, a-f, A-F). -/
def hexV (c : Nat) : Option Nat :=
  if 0x30 ≤ c ∧ c ≤ 0x39 then some (c - 0x30)
  else if 0x61 ≤ c ∧ c ≤ 0x66 then some (c - 0x57)
  else if 0x41 ≤ c ∧ c ≤ 0x46 then some (c - 0x37)
  else none

def hex4 (a b c d : Nat) : Option Nat := do
  let a ← hexV a
  let b ← hexV b
  let c ← hexV c
  let d ← hexV d
  pure (((a * 16 + b) * 16 + c) * 16 + d)

/-- A pending high surrogate escape, once the next character is not a `\uXXXX` low surrogate: kept as itself. -/
def flush (acc : List Nat) : Option Nat → List Nat
  | some h => h :: acc
  | none => acc

/-- `scanstring_unicode` after the opening quote, strict: a control character (< 0x20) is "Invalid control
character"; the short escapes `\" \\ \/ \b \f \n \r \t`; `\uXXXX` with four hex digits ("Invalid \uXXXX escape"
otherwise). A high surrogate escape directly followed by a `\uXXXX` low surrogate escape is joined into one code
point; any other surrogate escape is kept as that (lone) code point. `hp` is a high surrogate escape just read,
still waiting to see whether a low one follows: _json.c reads that second escape ahead and backs off when it is not
a low surrogate, which reads the same characters to the same code points. -/
def pstr (acc : List Nat) (hp : Option Nat) : List Nat → Except PyErr (List Nat × List Nat)
  | [] => .error .jsonDecode
  | c :: r =>
    if c = 0x22 then .ok ((flush acc hp).reverse, r)
    else if c = 0x5C then
      match r with
      | 0x22 :: r => pstr (0x22 :: flush acc hp) none r
      | 0x5C :: r => pstr (0x5C :: flush acc hp) none r
      | 0x2F :: r => pstr (0x2F :: flush acc hp) none r
      | 0x62 :: r => pstr (0x08 :: flush acc hp) none r
      | 0x66 :: r => pstr (0x0C :: flush acc hp) none r
      | 0x6E :: r => pstr (0x0A :: flush acc hp) none r
      | 0x72 :: r => pstr (0x0D :: flush acc hp) none r
      | 0x74 :: r => pstr (0x09 :: flush acc hp) none r
      | 0x75 :: a :: b :: c :: d :: r =>
        match hex4 a b c d with
        | none => .error .jsonDecode
        | some u =>
          match hp with
          | some h =>
            if 0xDC00 ≤ u ∧ u < 0xE000 then pstr ((0x10000 + (h - 0xD800) * 1024 + (u - 0xDC00)) :: acc) none r
            else if 0xD800 ≤ u ∧ u < 0xDC00 then pstr (h :: acc) (some u) r
            else pstr (u :: h :: acc) none r
          | none =>
            if 0xD800 ≤ u ∧ u < 0xDC00 then pstr acc (some u) r else pstr (u :: acc) none r
      | _ => .error .jsonDecode
    else if c < 0x20 then .error .jsonDecode
    else pstr (c :: flush acc hp) none r

/-- CPython's `int(text, 10)` on `-?[0-9]+`: the decimal value. -/
def digitsVal (ds : List Nat) : Nat := ds.foldl (fun n c => n * 10 + (c - 0x30)) 0

/-- `_match_number_unicode` once the integer part `-?(0|[1-9][0-9]*)` has matched (`neg`, `ds`): an optional
`\.[0-9]+`, an optional `[eE][-+]?[0-9]+` (an `e` with no digit after it is not part of the number); with either,
`float(text)`, else `int(text)`, which refuses more than 4300 digits. -/
def pnumTail (neg : Bool) (ds rest : List Nat) : Except PyErr (PyValue × List Nat) :=
  let intText := (if neg then [0x2D] else []) ++ ds
  let (frac, r1) :=
    match rest with
    | 0x2E :: d :: r => if isDig d then (0x2E :: d :: (r.takeWhile isDig), r.dropWhile isDig) else ([], rest)
    | _ => ([], rest)
  let (expo, r2) :=
    match r1 with
    | e :: r =>
      if e = 0x65 ∨ e = 0x45 then
        let (sgn, r') := match r with
          | s :: r'' => if s = 0x2B ∨ s = 0x2D then ([s], r'') else ([], r)
          | [] => ([], r)
        match r' with
        | d :: r'' => if isDig d then (e :: sgn ++ d :: r''.takeWhile isDig, r''.dropWhile isDig) else ([], r1)
        | [] => ([], r1)
      else ([], r1)
    | [] => ([], r1)
  if frac ≠ [] ∨ expo ≠ [] then .ok (.float (intText ++ frac ++ expo), r2)
  else if ds.length > 4300 then .error .intDigits
  else .ok (.int (if neg then -(digitsVal ds : Int) else (digitsVal ds : Int)), rest)

/-- `_match_number_unicode` at a `-` or a digit. -/
def pnum (l : List Nat) : Except PyErr (PyValue × List Nat) :=
  let neg := decide (l.head? = some 0x2D)
  match (if neg then l.drop 1 else l) with
  | 0x30 :: r => pnumTail neg [0x30] r
  | c :: r =>
    if 0x31 ≤ c ∧ c ≤ 0x39 then pnumTail neg ((c :: r).takeWhile isDig) ((c :: r).dropWhile isDig)
    else .error .jsonDecode
  | [] => .error .jsonDecode

def word (w : String) : List Nat := w.toList.map Char.toNat

/-- `PyDict_SetItem` on a str key: an equal key keeps its place and takes the new value (the last one wins). -/
def dictSet : List (List Nat × PyValue) → List Nat → PyValue → List (List Nat × PyValue)
  | [], k, v => [(k, v)]
  | (k', v') :: m, k, v => if k' = k then (k, v) :: m else (k', v') :: dictSet m k v

/-- The interpreter's recursion limit as `scan_once_unicode` meets it (`Py_EnterRecursiveCall` on `{` and `[`):
host dependent in 3.14 (the C stack), so a parameter. -/
structure Cfg where
  limit : Nat

mutual
/-- `scan_once_unicode` at a non-whitespace position (fuel-bounded like K1's reader). -/
def pvalue (cfg : Cfg) : Nat → Nat → List Nat → Except PyErr (PyValue × List Nat)
  | 0, _, _ => .error .jsonDecode
  | f + 1, depth, l =>
    match l with
    | [] => .error .jsonDecode
    | c :: r =>
      if (c = 0x7B ∨ c = 0x5B) ∧ depth ≥ cfg.limit then .error .recursion
      else if c = 0x22 then
        match pstr [] none r with
        | .error e => .error e
        | .ok (s, r) => .ok (.str s, r)
      else if c = 0x7B then pmembers cfg f depth [] true (pws r)
      else if c = 0x5B then pelements cfg f depth [] true (pws r)
      else if (word "null").isPrefixOf l then .ok (.none, l.drop 4)
      else if (word "true").isPrefixOf l then .ok (.bool true, l.drop 4)
      else if (word "false").isPrefixOf l then .ok (.bool false, l.drop 5)
      else if (word "NaN").isPrefixOf l then .ok (.float (word "NaN"), l.drop 3)
      else if (word "Infinity").isPrefixOf l then .ok (.float (word "Infinity"), l.drop 8)
      else if (word "-Infinity").isPrefixOf l then .ok (.float (word "-Infinity"), l.drop 9)
      else if c = 0x2D ∨ isDig c then pnum l
      else .error .jsonDecode

/-- `_parse_object_unicode` at a non-whitespace position after `{` (or after `,` when `first` is false). -/
def pmembers (cfg : Cfg) : Nat → Nat → List (List Nat × PyValue) → Bool → List Nat →
    Except PyErr (PyValue × List Nat)
  | 0, _, _, _, _ => .error .jsonDecode
  | f + 1, depth, m, first, l =>
    match l with
    | 0x7D :: r => if first then .ok (.dict [], r) else .error .jsonDecode
    | 0x22 :: r =>
      match pstr [] none r with
      | .error e => .error e
      | .ok (key, r) =>
        match pws r with
        | 0x3A :: r =>
          match pvalue cfg f (depth + 1) (pws r) with
          | .error e => .error e
          | .ok (v, r) =>
            let m := dictSet m key v
            match pws r with
            | 0x2C :: r => pmembers cfg f depth m false (pws r)
            | 0x7D :: r => .ok (.dict m, r)
            | _ => .error .jsonDecode
        | _ => .error .jsonDecode
    | _ => .error .jsonDecode

/-- `_parse_array_unicode` at a non-whitespace position after `[` (or after `,`). -/
def pelements (cfg : Cfg) : Nat → Nat → List PyValue → Bool → List Nat → Except PyErr (PyValue × List Nat)
  | 0, _, _, _, _ => .error .jsonDecode
  | f + 1, depth, a, first, l =>
    match first, l with
    | true, 0x5D :: r => .ok (.list [], r)
    | _, _ =>
      match pvalue cfg f (depth + 1) l with
      | .error e => .error e
      | .ok (v, r) =>
        match pws r with
        | 0x2C :: r => pelements cfg f depth (a ++ [v]) false (pws r)
        | 0x5D :: r => .ok (.list (a ++ [v]), r)
        | _ => .error .jsonDecode
end

/-- Lib/json/decoder.py `JSONDecoder.decode`: `raw_decode` at `WHITESPACE.match(s, 0).end()`, then only whitespace
("Extra data" otherwise). -/
def decodeText (cfg : Cfg) (s : List Nat) : Except PyErr PyValue :=
  match pvalue cfg (3 * s.length + 3) 0 (pws s) with
  | .error e => .error e
  | .ok (v, r) => if pws r = [] then .ok v else .error .jsonDecode

/-- **The loads model**: `json.loads(b)` for bytes `b`. -/
def loads (cfg : Cfg) (b : ByteArray) : Except PyErr PyValue :=
  match decodeBytes (b.toList.map UInt8.toNat) with
  | .error e => .error e
  | .ok s => decodeText cfg s

/-! ## The encoder (Modules/_json.c `c_make_encoder`, `ensure_ascii=False`, `sort_keys=True`, `(',', ':')`) -/

def hexD (n : Nat) : Nat := if n < 10 then 48 + n else 87 + n

/-- `write_escaped_unicode` (Lib/json/encoder.py `ESCAPE_DCT`): `"` `\` and the short forms of
`\b \f \n \r \t`, every other code point below 0x20 as `\u00xx` (lowercase hex), all else as itself. -/
def pyEsc (c : Nat) : List Nat :=
  if c = 0x22 then [0x5C, 0x22]
  else if c = 0x5C then [0x5C, 0x5C]
  else if c = 0x0A then [0x5C, 0x6E]
  else if c = 0x0D then [0x5C, 0x72]
  else if c = 0x09 then [0x5C, 0x74]
  else if c = 0x08 then [0x5C, 0x62]
  else if c = 0x0C then [0x5C, 0x66]
  else if c < 0x20 then [0x5C, 0x75, 0x30, 0x30, hexD (c / 16), hexD (c % 16)]
  else [c]

def pyEncStr (s : List Nat) : List Nat := 0x22 :: (s.flatMap pyEsc ++ [0x22])

/-- Python's `<` on str: code point order, lexicographic. `list.sort` on `(key, value)` items with distinct keys
compares keys only, and is stable; `mergeSort` with this test is that sort. -/
def pyKeyLe (a b : List Nat × PyValue) : Bool := decide (¬ b.1 < a.1)

/-- `int.__repr__`: decimal, `-` for a negative; more than 4300 digits is a `ValueError`. -/
def intRepr (n : Int) : Except PyErr (List Nat) :=
  let t := (toString n).toList.map Char.toNat
  if (toString n.natAbs).length > 4300 then .error .intDigits else .ok t

mutual
/-- `encoder_listencode_dict`'s `items.sort()` (sort_keys=True), applied at every level. Sorting a dict's items
does not change the items' values, so sorting every level first and then writing in order is the encoder's output. -/
def psort : PyValue → PyValue
  | .list a => .list (psortList a)
  | .dict m => .dict ((psortObj m).mergeSort pyKeyLe)
  | v => v

def psortList : List PyValue → List PyValue
  | [] => []
  | x :: xs => psort x :: psortList xs

def psortObj : List (List Nat × PyValue) → List (List Nat × PyValue)
  | [] => []
  | (k, x) :: m => (k, psort x) :: psortObj m
end

mutual
/-- `encoder_listencode_obj` with `item_separator=','` and `key_separator=':'`, items in the order given. -/
def pdump : PyValue → Except PyErr (List Nat)
  | .none => .ok (word "null")
  | .bool true => .ok (word "true")
  | .bool false => .ok (word "false")
  | .int n => intRepr n
  | .float _ => .error .floatRepr
  | .str s => .ok (pyEncStr s)
  | .list a => match pdumpElems a with
    | .ok b => .ok (0x5B :: (b ++ [0x5D]))
    | .error e => .error e
  | .dict m => match pdumpItems m with
    | .ok b => .ok (0x7B :: (b ++ [0x7D]))
    | .error e => .error e

def pdumpElems : List PyValue → Except PyErr (List Nat)
  | [] => .ok []
  | x :: xs => match pdump x, pdumpElemsRest xs with
    | .ok a, .ok b => .ok (a ++ b)
    | .error e, _ => .error e
    | _, .error e => .error e

def pdumpElemsRest : List PyValue → Except PyErr (List Nat)
  | [] => .ok []
  | x :: xs => match pdump x, pdumpElemsRest xs with
    | .ok a, .ok b => .ok (0x2C :: (a ++ b))
    | .error e, _ => .error e
    | _, .error e => .error e

def pdumpItems : List (List Nat × PyValue) → Except PyErr (List Nat)
  | [] => .ok []
  | (k, x) :: m => match pdump x, pdumpItemsRest m with
    | .ok a, .ok b => .ok (pyEncStr k ++ 0x3A :: (a ++ b))
    | .error e, _ => .error e
    | _, .error e => .error e

def pdumpItemsRest : List (List Nat × PyValue) → Except PyErr (List Nat)
  | [] => .ok []
  | (k, x) :: m => match pdump x, pdumpItemsRest m with
    | .ok a, .ok b => .ok (0x2C :: (pyEncStr k ++ 0x3A :: (a ++ b)))
    | .error e, _ => .error e
    | _, .error e => .error e
end

/-- `str.encode('utf-8')`, strict: a lone surrogate is a `UnicodeEncodeError`. -/
def encodeUtf8 (t : List Nat) : Except PyErr ByteArray :=
  if t.all (fun c => decide (c < 0x110000 ∧ (c < 0xD800 ∨ 0xDFFF < c))) then .ok (String.ofList (t.map Char.ofNat)).toUTF8
  else .error .unicodeEncode

/-- **The dumps model**: `json.dumps(v, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode('utf-8')`. -/
def dumps (v : PyValue) : Except PyErr ByteArray :=
  match pdump (psort v) with
  | .ok t => encodeUtf8 t
  | .error e => .error e

/-! ## K1's values as Python values -/

/-- `int(text)` of a K1 `int`'s text (`-?[0-9]+`). -/
def intOfText (s : String) : Int :=
  match s.toList.map Char.toNat with
  | 0x2D :: ds => -(digitsVal ds : Int)
  | ds => (digitsVal ds : Int)

def pyText (s : String) : List Nat := s.toList.map Char.toNat

mutual
/-- The Python value a K1 value denotes. -/
def embed : Value → PyValue
  | .null => .none
  | .bool b => .bool b
  | .int s => .int (intOfText s)
  | .str s => .str (pyText s)
  | .arr a => .list (embedList a)
  | .obj m => .dict (embedObj m)

def embedList : List Value → List PyValue
  | [] => []
  | x :: xs => embed x :: embedList xs

def embedObj : List (String × Value) → List (List Nat × PyValue)
  | [] => []
  | (k, x) :: m => (pyText k, embed x) :: embedObj m
end

end Assure.PyJson
