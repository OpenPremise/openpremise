# M-PY-JSON: a Lean model of CPython 3.14.8's json.loads of bytes and canonical json.dumps on the K1 value domain

Files: `grammar/PyJson.lean` (the model), `grammar/PyJsonDumps.lean` (the dumps half), `grammar/PyJsonLoads.lean`
(where loads is wider and where it is narrower, and the conformance examples), `grammar/PyJsonDecode.lean`,
`grammar/PyJsonString.lean` and `grammar/PyJsonNumber.lean` (the bytes, string and number steps of the loads
agreement), `grammar/PyJsonValue.lean` (the scanner simulation, `pvalue_value`) and `grammar/PyJsonAgree.lean`
(`detect_parse` and the agreement `loads_parse`, `loads_parseUnique`).
Module names `grammar.PyJson`, `grammar.PyJsonDumps`, `grammar.PyJsonLoads`, `grammar.PyJsonDecode`,
`grammar.PyJsonString`, `grammar.PyJsonNumber`, `grammar.PyJsonValue`, `grammar.PyJsonAgree`; namespace
`Assure.PyJson`. They import M-K1-JSON (`grammar.K1JsonRound`)
and through it M-UTF8. The lakefile is unchanged: its `AssureCore` lib's `globs = ["grammar.+", ...]` already
covers every grammar module. M-UTF8 and M-K1-JSON were added the same way. Sources and releases: `CITATION.json`.

Status: **complete for the plan's children.** The dumps half (P-K1-ENCODE's cross-language child) is closed:
`dumps_canonical`. The loads half is closed: `loads_parseUnique` (every byte string `parse_unique` reads, on a host
whose recursion limit is at least 256) and `loads_parse` (every byte string `parse` reads, when the recursion limit
is past json.rs's MAX_DEPTH), with `loads_parse_limit` for the real host limit (json.rs's reader run with that limit
as its nesting limit), each built on `pvalue_value` and `detect_parse`; and every case where loads is wider or
narrower than json.rs is its own theorem. Not modelled, and stated as such: `float.__repr__` and the UTF-16/32 codecs.
One hypothesis the earlier notes planned for `loads_parse`, a bound on the returned value's nesting (`NestLe`), is
not sufficient and was replaced; the counterexample is in grammar/PyJsonAgree.lean and under "The agreement" below.

## The model (stated from CPython 3.14.8's documentation and Lib/json, Modules/_json.c)

- `PyValue`: None, bool, int (`Int`), float (kept as the matched text; `float(text)` is not evaluated), str (a
  `List Nat` of code points, so lone surrogates can be held), list, dict (insertion order). `PyErr`:
  `unicodeDecode`, `jsonDecode` (any JSONDecodeError message), `intDigits` (ValueError past 4300 digits),
  `recursion`, `otherEncoding` (UTF-16/32 text, decoded by codecs this model does not state), `unicodeEncode`,
  `floatRepr` (dumps of a float, not modelled).
- `detectEncoding`: `json.detect_encoding`, clause by clause (UTF-32 marks, UTF-16 marks, the UTF-8 mark, then the
  NUL patterns of the first four or two bytes).
- `decodeSP`: the `utf-8` codec with `surrogatepass`. It is RFC 3629 decoding, plus `ED A0..BF 80..BF` read as the
  surrogate it spells. `decodeBytes`: `utf-8` and `utf-8-sig` (mark dropped) go through `decodeSP`. The other
  encodings give `otherEncoding`.
- `pws`: `WHITESPACE`. `pstr`: `scanstring_unicode`, strict. The `hp` argument is a high surrogate escape that is
  waiting to see whether a low one follows. `_json.c` reads the second `\uXXXX` ahead and backs off when it is not
  a low surrogate, and `pstr` reads the same characters to the same code points. One difference: `_json.c` only reads
  ahead when `end + 6 < len`, so a pair right at the end of an unterminated string is left unjoined. That string has
  no closing quote, so it is refused either way, and acceptance is the same.
- `pnum`/`pnumTail`: `_match_number_unicode`: `-?(0|[1-9][0-9]*)`, then an optional `.digits` and an optional
  `[eE][-+]?digits` (an `e` with no digit after it is not part of the number). With either, the result is a float.
  Otherwise it is `int(text)`, which refuses more than 4300 digits.
- `pvalue`/`pmembers`/`pelements` (mutual, fuel-bounded like M-K1-JSON's reader): `scan_once_unicode`,
  `_parse_object_unicode` and `_parse_array_unicode`, with whitespace skipped where `_json.c` skips it. `dictSet` is
  `PyDict_SetItem`: a repeated key keeps its first place and takes the last value. `Cfg.limit` is the recursion
  limit as `Py_EnterRecursiveCall` meets it on `{` and `[`. It depends on the host, because 3.14 measures the C stack.
- `decodeText`: `JSONDecoder.decode` (whitespace, one value, whitespace, end). `loads cfg b`:
  `decodeBytes` then `decodeText`.
- Encoder: `pyEsc`/`pyEncStr` (`write_escaped_unicode` with ensure_ascii=False). `pyKeyLe`: `list.sort` on items
  with distinct keys, using str `<`. `psort` sorts every level first, which gives the same output as the encoder
  sorting each dict's items as it writes them, because sorting does not change the values. `pdump` writes items in
  order with `,` and `:`. `intRepr` is `int.__repr__`. `encodeUtf8` is `str.encode('utf-8')`, strict.
  `dumps v = pdump (psort v)` then `encodeUtf8`.
- `embed : K1Json.Value → PyValue`: null→None, bool, `int s`→`int(s)` (`intOfText`), `str s`→its code points
  (`pyText`), arrays and objects entrywise.

## Theorems (proved; each quantified over every input it names; axioms within propext, Quot.sound, Classical.choice)

The dumps half (grammar/PyJsonDumps.lean):
- **`dumps_canonical (v : Value) (h : Domain v) : dumps (embed v) = .ok (canonical v)`**. On the K1 value domain
  (`Assure.K1Json.Domain`), CPython 3.14.8's `json.dumps(v, sort_keys=True, separators=(',', ':'),
  ensure_ascii=False).encode('utf-8')` is json.rs's `canonical`, byte for byte.
  It is built from these lemmas:
  - `pyText_lt (a b : String) : pyText a < pyText b ↔ a < b`: Python's str order is Lean's `String` order (and
    `map_toNat_lt`, `char_lt_iff`, `char_le_iff`).
  - `pyEsc_toNat (c : Char) : pyEsc c.toNat = (escChar c).map Char.toNat`, and
    `pyEncStr_pyText (s : String) : pyEncStr (pyText s) = (writeStr s).map Char.toNat`.
  - `toDigits_digitsVal`: for `'1' ≤ c ≤ '9'` and digits `ds`,
    `Nat.toDigits 10 (digitsVal ((c :: ds).map Char.toNat)) = c :: ds` (with `toDigits_snoc`,
    `toDigits_digitsVal_gen`, `digitsVal_snoc`, `digit_char`).
  - `intRepr_intOfText (s : String) (hs : IntText s) : intRepr (intOfText s) = .ok (s.toList.map Char.toNat)`:
    `int.__repr__(int(s))` is `s` for every `int` text json.rs returns.
  - `psort_embed (v : Value) (h : KeysSorted v) : psort (embed v) = embed v`.
  - `pdump_embed (k : Nat) (v : Value) (h : Readable k v) : pdump (embed v) = .ok ((write v).map Char.toNat)`.
  - `encodeUtf8_chars (cs : List Char) : encodeUtf8 (cs.map Char.toNat) = .ok (toBytes cs)`.

The loads half (grammar/PyJsonLoads.lean). Where CPython is **wider** than json.rs:
- `dictSet_last m k v w : dictSet (dictSet m k v) k w = dictSet m k w`: for a repeated key, the last value wins
  (`parse_unique` refuses as `duplicateKey`).
- `dictSet_keys m k v`: a set adds a key only when it is new, so a decoded dict has distinct keys.
- `dictSet_insert m k v m' (h : K1Json.insert false m k v = some m') : dictSet (embedObj m) (pyText k) (embed v) =
  embedObj m'`: CPython's dict set is the same as json.rs's non-unique insertion (`parse`), read through `embed`.
- `pnumTail_frac neg ds d r (hd : isDig d = true) : ∃ t r', pnumTail neg ds (0x2E :: d :: r) = .ok (.float t, r')`:
  a number with a fraction is a float (json.rs: `float`).
- `pvalue_nan cfg f d r : pvalue cfg (f + 1) d (word "NaN" ++ r) = .ok (.float (word "NaN"), r)`: json.rs gives
  `float`.
- `pstr_lone_low`: a low surrogate escape is kept, lone:
  `hex4 a b c d = some u → 0xDC00 ≤ u < 0xE000 →
  pstr acc none (0x5C :: 0x75 :: a :: b :: c :: d :: r) = pstr (u :: acc) none r`.
- `pstr_lone_high`: a high surrogate escape before the closing quote is kept, lone:
  `pstr acc none (\ u a b c d " :: r) = .ok ((u :: acc).reverse, r)`.
- `pstr_pair`: a high escape then a low escape is joined into one code point, as json.rs joins it.
- `pstr_quote acc hp r : pstr acc hp (0x22 :: r) = .ok ((flush acc hp).reverse, r)`.
- `decodeSP_surrogate b1 b2 r` (`A0 ≤ b1 < C0`, `80 ≤ b2 < C0`): `ED b1 b2` decodes to the surrogate. Strict UTF-8,
  M-UTF8's `WellFormed`, and so `parse`'s `notUtf8`, refuse these bytes.
- `detect_bom r : detectEncoding (EF BB BF :: r) = .utf8sig`, and `loads_bom r`: the mark is dropped. json.rs's bare
  `parse` reads U+FEFF and refuses with `notJson`. kernel/src/k1's declaration read strips the mark before
  `parse_unique` (`without_bom`).
- `detect_nul b1 b2 b3 r`: four or more bytes starting with NUL are never decoded as UTF-8.
Where CPython is **narrower**:
- `pvalue_recursion cfg f d c r (hc : c = '{' ∨ c = '[') (hd : cfg.limit ≤ d) :
  pvalue cfg (f + 1) d (c :: r) = .error .recursion`. Measured on this host (python3.14 3.14.8, binary search):
  `json.loads('[' * n + ']' * n)` succeeds for n = 57962 and raises RecursionError for n = 57963; for `{"a":` the
  limit is the same. json.rs's `parse` nests to MAX_DEPTH = 65536, so `parse` accepts documents `loads` refuses.
  `parse_unique` stops at 256, far below that. `sys.getrecursionlimit()` is 1000 but does not bind here.
- dumps of a str holding a lone surrogate is a `UnicodeEncodeError` (`encodeUtf8`). No K1 string can hold one.

Steps of the loads agreement, proved (grammar/PyJsonDecode.lean, PyJsonString.lean, PyJsonNumber.lean):
- `decodeSP_encode (c : Nat) (hc : Utf8.IsScalar c) (rest : List Nat) :
  decodeSP (Utf8.encode c ++ rest) = (decodeSP rest).map (c :: ·)`. The `utf-8`/`surrogatepass` codec reads one
  scalar value's RFC 3629 form (M-UTF8's `encode`) back to that value. `decodeSP_flatten` extends it to a list.
- **`decodeBytes_utf8 (d : ByteArray) (s : String) (h : String.fromUTF8? d = some s)
  (he : detectEncoding (d.toList.map UInt8.toNat) = .utf8) : decodeBytes (d.toList.map UInt8.toNat) = .ok (pyText s)`**.
  On bytes json.rs's `from_utf8` accepts and `detect_encoding` reads as `utf-8`, loads decodes the same code points.
  It goes through M-UTF8's `fromUTF8?_chars`.
- **`pstr_strBody (acc l : List Char) (s : String) (r : List Char) (h : strBody acc l = .ok (s, r)) :
  pstr (acc.map Char.toNat) none (l.map Char.toNat) = .ok (pyText s, r.map Char.toNat)`**. Every string body
  json.rs's reader accepts, `scanstring_unicode` reads to the same code points and the same rest. The proof is by
  `strBody`'s functional induction, all 23 cases, with `hex4_toNat`, `hexV_toNat`, `ofNat_toNat_valid`, `toNat_ne`.
- **`pnum_number (l : List Char) (v : Value) (r : List Char) (h : number l = .ok (v, r)) :
  pnum (l.map Char.toNat) = .ok (embed v, r.map Char.toNat)`**. Every number json.rs's reader accepts,
  `_match_number_unicode` reads to `int(text)` of the same digits and the same rest. It uses
  `numberTail_pnumTail` (json.rs's float refusal leaves CPython's int branch), `intOfText_digits` (`-0` is 0 on
  both sides), `isDig_toNat` and `takeWhile_all`.

Bounded closed-case steps, named as the brief asks:
- `hexDigit_toNat`: 16 cases, each `rfl` on a closed digit. It lets `hexDigit` (json.rs) and `hexD` (`_json.c`)
  agree on 0..15.
- `digitChar_toNat`: 10 cases, each `rfl`: `Nat.digitChar d` is the character `48 + d`.
- Small `decide`s inside proofs: `'0' ≤ '1'` and `¬ '1' ≤ '0'` (in `toDigits_digitsVal`, `toDigits_snoc` and
  `intRepr_intOfText`), `1 < 10`, and `0 < 16` for `Nat.mod_lt`. Each is a fact about a constant, never the basis of
  a theorem.
- In `pyEsc_toNat`, `'"'.toNat = 34` and the six other escape characters are `rfl` facts about character literals.

Conformance examples (`example`s in grammar/PyJsonLoads.lean, evidence and not certificates). Their outputs come
from running the host's python3.14 (3.14.8):
`json.loads(b'{"a":1,"a":2}') == {'a': 2}`; `json.loads(b'"\\ud800"') == '\ud800'`;
`json.loads(b'"\\ud83d\\ude00"') == '\U0001f600'`; `json.loads(b'"\xed\xa0\x80"') == '\ud800'`;
`json.loads(b'\xef\xbb\xbf[1]') == [1]`; and
`json.dumps({'b':1,'a':[True,None,'xé\n\x01']}, sort_keys=True, separators=(',',':'), ensure_ascii=False)`
`.encode('utf-8') == b'{"a":[true,null,"x\xc3\xa9\\n\\u0001"],"b":1}'` (the example checks the text before encoding).
Also run but not stated in Lean: `json.loads(b'[1.5,NaN]') == [1.5, nan]`, and dumps of `'\ud800'` raises
UnicodeEncodeError.

## The agreement (grammar/PyJsonValue.lean, grammar/PyJsonAgree.lean)

- **`pvalue_value (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit) (f : Nat) :
  (∀ d l v r, value md f d l = .ok (v, r) → pvalue cfg f d (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat)) ∧
  (∀ d m b l v r, members md f d m b l = .ok (v, r) → pmembers cfg f d (embedObj m) b (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat)) ∧
  (∀ d a b l v r, elements md f d a b l = .ok (v, r) → pelements cfg f d (embedList a) b (pws (l.map Char.toNat)) = .ok (embed v, r.map Char.toNat))`**.
  The scanner simulation, by induction on the fuel over the three mutual functions at once. Both readers spend one
  unit of fuel per call and call each other at the same places, so one fuel serves both (`parseChars` and
  `decodeText` both start at `3 * length + 3`). The cases: whitespace (`pws_map`: `pws` on code points is `ws` on
  characters), `{` and `[` (the recursion check: json.rs opens a container at depth `d` only with `d < md.nesting`
  and `d ≤ maxDepth`, so `d < cfg.limit` under `hcfg`), `"` (`pstr_strBody`), the literals (`word_isPrefixOf`:
  `isPrefixOf` commutes with `Char.toNat`, which is injective; json.rs's `t`/`f`/`n` branches are CPython's
  `true`/`false`/`null` prefixes, and the `NaN`/`Infinity`/`-Infinity` prefixes never match a number json.rs
  accepts, because json.rs refuses `N`, `I` and `-I`), numbers (`pnum_number`), object members (`insert_true_false`:
  `insert true` equals `insert false` whenever it succeeds, then `dictSet_insert`), array elements
  (`elements_step`/`pelements_step`: both loops after the empty-array check, stated without a match on the flag).
- **`decodeText_parseChars (md cfg) (hcfg) (cs : List Char) (v : Value) (h : parseChars md cs = .ok v) :
  decodeText cfg (cs.map Char.toNat) = .ok (embed v)`**: whole documents, with the trailing whitespace by `pws_map`.
- **`loads_parseWith_utf8 (md cfg) (hcfg) (d : ByteArray) (v : Value) (h : parseWith md d = .ok v)
  (he : detectEncoding (d.toList.map UInt8.toNat) = .utf8) : loads cfg d = .ok (embed v)`**: bytes, through
  `decodeBytes_utf8`.
- **`detect_parseWith (md : Mode) (d : ByteArray) (v : Value) (h : parseWith md d = .ok v) :
  detectEncoding (d.toList.map UInt8.toNat) = .utf8`** and its instance **`detect_parse (h : parse d = .ok v)`**.
  Two halves: `detect_of_decodeSP` (bytes the codec reads to code points with no leading NUL, no leading U+FEFF and
  no NUL second are read as `utf-8`: a `FE` or `FF` byte is never decoded, `EF BB BF` decodes to U+FEFF, a leading
  `00` to NUL, and `b0 00` to a NUL second or not at all) and `parseChars_heads` (json.rs's reader accepts no document
  starting with NUL or U+FEFF, neither of which is whitespace or starts a value, and none with a NUL second: after a
  whitespace it is the first character; after `{`, `[`, `"`, a literal's first letter or `-` it is refused; after a
  digit it is the rest, which `parseChars` requires to be whitespace only).
- **`loads_parseWith (md : Mode) (cfg : Cfg) (hcfg : md.nesting ≤ cfg.limit ∨ maxDepth < cfg.limit) (d : ByteArray)
  (v : Value) (h : parseWith md d = .ok v) : loads cfg d = .ok (embed v)`**: the general form.
- **`loads_parse (cfg : Cfg) (hcfg : maxDepth < cfg.limit) (d : ByteArray) (v : Value) (h : parse d = .ok v) :
  loads cfg d = .ok (embed v)`**.
- **`loads_parse_limit (cfg : Cfg) (d : ByteArray) (v : Value) (h : parseWith ⟨false, cfg.limit⟩ d = .ok v) :
  loads cfg d = .ok (embed v)`**: at any recursion limit, loads agrees with json.rs's reader run with that limit as
  its nesting limit; `parse` is the case `usizeMax`.
- **`loads_parseUnique (cfg : Cfg) (hcfg : declarationMaxNesting ≤ cfg.limit) (d : ByteArray) (v : Value)
  (h : parseUnique d = .ok v) : loads cfg d = .ok (embed v)`**.

Why `loads_parse` carries `maxDepth < cfg.limit` and not a bound on the value: `parse` accepts documents nested to
65536 (MAX_DEPTH), deeper than CPython's host limit (57962 measured for `[`), and a duplicate key hides the depth the
scanner met: `{"a":[[1]],"a":1}` is read by `parse` to `{"a":1}`, which nests no container inside the object, yet
`json.loads` with a recursion limit of 1 raises on the inner `[[` (the `example` at the end of PyJsonAgree.lean,
`decodeText ⟨1⟩ … = .error .recursion`). So the planned statement `parse d = .ok v → NestLe cfg.limit v → loads cfg d
= .ok (embed v)` is false; the mode-based statements above are the ones proved. For `parse_unique` the issue does not
arise (nesting ≤ 256 is enforced by the reader itself), and `loads_parseUnique` is unconditional beyond the limit.

Their converses are false because of the wider cases above (a duplicate key, a float, a lone surrogate, a byte order
mark). The converse direction on refusals, "where json.rs refuses and loads gives a value, one of the stated clauses
holds", is not a theorem here; the wider-case theorems are its clause-by-clause evidence.

Bounded closed-case steps in these two files, named as the brief asks: `word_null`, `word_true`, `word_false`,
`word_nan`, `word_inf`, `word_ninf` (`simp [word]` evaluates a literal word's code points), `isDigit_nul`,
`isDigit_bom` (`isDigit` on two character constants), and `rfl`/`simp` on character literals' `toNat` (for
instance `'t'.toNat = 116`) inside `pvalue_value`, `value_second_nul` and `detect_parseWith`. Each is a fact about a
constant inside a proof quantified over its inputs, never the basis of a theorem.

## Open

Nothing of the plan's children for this model is open. Not modelled (stated as `PyErr.floatRepr` and
`PyErr.otherEncoding`): `float.__repr__`, and the UTF-16/32 codecs. K1 values never need them.
## Per premise

### P-K1-ENCODE (39530bc27064da90d1306235fb87161455b2cffa92a8b5ee59270e35b9b1e504)
The ids in this file's headings are the ledger's (premises/PREMISES.json) at the commit this change lands on; the
id each premise had when this account was written is recorded in that premise's `source` field.
Child discharged: **"P writer model = the dumps model"**, by `Assure.PyJson.dumps_canonical`. Still open: "O
canonical/ordered = writer model" (M-RUST-SEM) and "X CPython dumps" (the CPython 3.14.8 pin: this model's own
bottom). The statement a later `refined_by` claim would cite:
"For every K1 value v with `Assure.K1Json.Domain v`, `Assure.PyJson.dumps (Assure.PyJson.embed v) =
.ok (Assure.K1Json.canonical v)`, where `dumps` is CPython 3.14.8's `json.dumps(·, sort_keys=True,
separators=(',', ':'), ensure_ascii=False).encode('utf-8')` as stated in grammar/PyJson.lean
(theorem `Assure.PyJson.dumps_canonical`, grammar/PyJsonDumps.lean)."

### P-K1-DECODE (32f2b49d17e40fdb09663d01e6da2e08f08fb71809e7c95aca8376c27ada9b8f)
Child "P subset agreement with the json.loads model over all bytes": **discharged** for the agreement direction by
`Assure.PyJson.loads_parseUnique` and `Assure.PyJson.loads_parse` (with `loads_parse_limit` for the measured host
limit), built on `pvalue_value`, `detect_parse`, `decodeBytes_utf8`, `pstr_strBody` and `pnum_number`. The clauses
the child names for the other direction (where the reader refuses and loads gives a value) are each a theorem:
duplicate key (`dictSet_last`, `dictSet_insert`), float (`pnumTail_frac`, `pvalue_nan`), lone surrogate by escape
(`pstr_lone_low`, `pstr_lone_high`) or by bytes (`decodeSP_surrogate`), a byte order mark (`detect_bom`,
`loads_bom`), a NUL in the first bytes or a UTF-16/32 mark (`detect_nul`); the narrower side is `pvalue_recursion`
(host limit 57962 < 65536). The statements a later `refined_by` claim would cite:
"For every byte string d and K1 value v with `Assure.K1Json.parseUnique d = .ok v`, and every `cfg` with
`Assure.K1Json.declarationMaxNesting ≤ cfg.limit`, `Assure.PyJson.loads cfg d = .ok (Assure.PyJson.embed v)`
(theorem `Assure.PyJson.loads_parseUnique`, grammar/PyJsonAgree.lean)."
"For every byte string d and K1 value v with `Assure.K1Json.parse d = .ok v`, and every `cfg` with
`Assure.K1Json.maxDepth < cfg.limit`, `Assure.PyJson.loads cfg d = .ok (Assure.PyJson.embed v)` (theorem
`Assure.PyJson.loads_parse`); and for every `cfg`, `Assure.K1Json.parseWith ⟨false, cfg.limit⟩ d = .ok v` gives the
same (theorem `Assure.PyJson.loads_parse_limit`)."
Still open under that premise: "X CPython loads" (the CPython 3.14.8 pin, this model's bottom) and the Rust side
(json.rs = M-K1-JSON, M-RUST-SEM).

### P-PY-TEXT-SEMANTICS (9d870868114050bd7b26a728ec2cbbc8f1a5f1fff0f627df49feb2356e3a2761)
This model serves the "P+X order" child and the "pyRepr/textOf (M-PY-TEXT, M-PY-JSON)" child.
- For the order child, `pyText_lt : pyText a < pyText b ↔ a < b` proves that CPython's str `<`, as code points, is
  Lean's `String` order (K1Spec's string order) for every pair of strings. That part is discharged by this model, in
  addition to STRING-ORDER-UTF8.
- For pyRepr/textOf, this model gives `PyValue`: the domain of values `json.loads` makes, which pyRepr and
  pyTypeName range over. It does not discharge pyRepr itself, which is M-PY-TEXT's.
Citable now: "Python's str comparison on code point sequences is `String`'s `<` on their characters
(`Assure.PyJson.pyText_lt`)."

### P-K1-YARDSTICK (OLD) (99a84ac5a09ccc282458b82bedebe090d223918b520403c1ebe7a6384b9557ce)
The old core's `canonical()` is CPython's json.dumps with sort_keys=True, separators (',', ':') and
ensure_ascii=False, as UTF-8. On the K1 value domain, `dumps_canonical` proves it equal to json.rs's `canonical`, so
the yardstick's canonical form of a K1 value can be read as `Assure.K1Json.canonical`. What remains open is the
projection: oracle/projections/k1.py and compare.py (M-PY-SUB) and the old-core hash pins (M-OLD-HASHPIN).
