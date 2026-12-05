# M-K1-JSON: a Lean model of K1's JSON reader and writer over UTF-8 bytes

File: `grammar/K1Json.lean` (module `grammar.K1Json`, namespace `Assure.K1Json`), importing `grammar.Utf8` (M-UTF8).
Sources and releases: `CITATION.json` (kernel/src/json.rs at b5087c42; RFC 8259; M-UTF8). Status: **partial**.
`fuel_enough`, `parse_canonical`, `canonical_injective` and `refusal_exact` are proved, but `refusal_exact` is the
fuel-free, first-failing-test characterisation of the reader with the UTF-8 byte frame, not an independent statement
of json.rs's refusal set: its `InGrammar` and `FirstFail` are stated through `Reads`, whose leaves call the model's
own `strBody`, `number` and `literal`. The independent RFC 8259 grammar and K1's restrictions are now stated
(grammar/K1JsonRfc.lean, `Rfc.Rfc8259Text`, `Rfc.Restrictions`), their leaves proved, and the equivalence
`Rfc.RefinementGoal` is open (see "The RFC 8259 grammar unit" and "Open").

## The model (stated from json.rs)

- `Value` (json.rs `Value`), `ParseError` (json.rs `ParseError`, seven constructors), `ParseError.reason` (the seven
  texts of `ParseError::reason`, character for character). json.rs's `Syntax` is the constructor `notJson` (its reason
  is "not valid JSON"): `syntax` is a token lean_check refuses in any certificate file.
- `maxDepth = 65536` (MAX_DEPTH = 1 << 16), `declarationMaxNesting = 256`, `maxIntDigits = 4300`, `usizeMax = 2^64-1`.
- `parseWith md d`: `String.fromUTF8? d`, `none` refused as `notUtf8` (json.rs `std::str::from_utf8(..).map_err(NotUtf8)`),
  else `parseChars md` over the decoded characters: one `value` at depth 0, then only whitespace, else `notJson`.
  `parse = parseWith ⟨false, usizeMax⟩`, `parseUnique = parseWith ⟨true, 256⟩` (json.rs `parse`, `parse_unique`).
- `value`, `members`, `elements` (mutual): json.rs `Parser::value`, `object`, `array`, in json.rs's order of tests:
  depth > MAX_DEPTH → `depth`; after whitespace, a container at depth ≥ nesting → `depth`; `{`, `[`, `"`, the three
  literals; `N`/`I`/`-I` → `float`; `-` or a digit → `number`; else `notJson`. Objects insert with `insert`: an equal
  key is refused (`duplicateKey`, unique mode) or keeps its place with the new value; the value is read before the
  check, as in json.rs.
- `number`/`numberTail`: `-`? then `0` or `[1-9][0-9]*`; a following `.`, `e`, `E` → `float` (checked first); more
  than 4300 digits (sign excluded) → `intDigits`; `-0` read as `0`.
- `strBody`: json.rs `Parser::string`: the short escapes, `\uXXXX` (`hexQuad`, any case), a high surrogate followed
  by `\u` and a low surrogate joined, a high surrogate not followed by `\u` → `surrogate`, followed by `\u` with bad
  hex → `notJson`, a lone low surrogate → `surrogate`, a raw control character or end of input → `notJson`.
- Writer: `escChar`/`writeStr` (json.rs `write_str`: `\" \\ \n \r \t \b \f`, `\u00xx` lowercase for the other
  controls, everything else literal), `write` (separators `,` and `:`), `sortRec` (every object's entries sorted by
  key with the stable `List.mergeSort` on `String`'s `≤`, code point order = UTF-8 byte order, json.rs's
  `sort_by(a.0.cmp(&b.0))`), `canonical v = toBytes (write (sortRec v))`, `ordered v = toBytes (write v)`, `toBytes`
  the UTF-8 encoding (`String.toUTF8`).

Two modelling choices, both part of the Rust-semantics child, not of this file:
1. The model reads decoded characters, not byte indices. Every byte json.rs tests is ASCII and no UTF-8 lead or
   continuation byte is ASCII (RFC 3629 §3), so on well-formed bytes each test at a character boundary is the same
   test on the character and each run json.rs copies is whole characters.
2. The mutual reader carries fuel `3 * length + 3` (`parseChars`); each call either consumes a character or is one
   of at most two consecutive calls that do not (`members` from `value`, `value` from `elements`), so the fuel never
   binds. That is `fuel_enough`, now proved (grammar/K1JsonFuel.lean).

No lakefile change: `AssureCore`'s `globs = ["grammar.+", ...]` builds `grammar.K1Json` as it builds the other
grammar files (and `grammar.Utf8`); `roots` list only the Layout modules.

## Theorems (proved; each quantified over every input it names)

- `parseWith_notUtf8_iff (md d)`: `parseWith md d = .error .notUtf8 ↔ ¬ Assure.Utf8.WellFormed d.toList` (through
  `Assure.Utf8.fromUTF8?_isSome_iff`).
- `parseWith_ok_wellFormed (md d v)`: `parseWith md d = .ok v → Assure.Utf8.WellFormed d.toList`.
- `reader_err (md f)`: at every fuel, depth and character list, an error from `value`/`members`/`elements` satisfies
  `ReaderErr md e := e ≠ .notUtf8 ∧ (md.unique = false → e ≠ .duplicateKey)`; `parseChars_err (md cs e)` the same for
  `parseChars`. Component lemmas: `strBody_err` (only `notJson` or `surrogate`), `number_err` (only `notJson`, `float`,
  `intDigits`), `literal_err` (only `notJson`), `insert_unique_false`.
- `parse_ne_duplicateKey (d)`: `parse d ≠ .error .duplicateKey`.
- `reason_injective (a b)`: `a.reason = b.reason → a = b`.
- `parseUnique_nest (d v)`: `parseUnique d = .ok v → NestLe declarationMaxNesting v` (containers nest at most 256
  deep; `NestLe` is the inductive nesting bound). From `reader_nest (md f)`: a value read at depth `d` satisfies
  `NestLe (md.nesting - d)`; `parseChars_nest (md cs v)`.
- `parseWith_keysDistinct (md d v)`: `parseWith md d = .ok v → KeysDistinct v` (every object, at every level, has
  pairwise distinct keys; both modes). From `reader_keys (md f)`, `insert_nodup`, `insert_keys`, `insert_all`.
- `sortEntries_sorted (m)`: `(sortEntries m).Pairwise (fun a b => a.1 ≤ b.1)`; `sortEntries_perm (m)`:
  `(sortEntries m).Perm m`; `canonical_obj (m)`: `canonical (.obj m) = toBytes ('{' :: (writeEntries (sortEntries
  (sortObj m)) ++ ['}']))`; `sortObj_keys (m)`: `(sortObj m).map Prod.fst = m.map Prod.fst`. Together: canonical
  writes each object's own entries, once each, in key order.
- `ordered_obj (m)`: `ordered (.obj m) = toBytes ('{' :: (writeEntries m ++ ['}']))` (ordered keeps the value's key
  order; `writeEntries` writes the list front to back by its definition).
- `toBytes_wellFormed (cs)`: `Assure.Utf8.WellFormed (toBytes cs).toList` (both writers emit well-formed UTF-8).
- String round trip: `strBody_escChar (c acc r)`: `strBody acc (escChar c ++ r) = strBody (c :: acc) r`;
  `strBody_writeStr_tail (cs acc r)`: `strBody acc (cs.flatMap escChar ++ '"' :: r) = .ok (String.ofList
  (acc.reverse ++ cs), r)`; `strBody_writeStr (s r)`: `strBody [] ((writeStr s).tail ++ r) = .ok (s, r)`;
  `value_writeStr (md f d s r)`: `d ≤ maxDepth → value md (f + 1) d (writeStr s ++ r) = .ok (.str s, r)` (a written
  string reads back as that string, at any fuel, depth within MAX_DEPTH, mode and continuation); `writeStr_inj (s t)`:
  `writeStr s = writeStr t → s = t`.

Bounded steps, named as the brief asks: `reason_injective` is a case split over the 7 × 7 constructor pairs; in the
off-diagonal cases `simp` decides the inequality of two distinct string literals. That is evaluation of closed
string constants inside a lemma over all inputs, not the basis of a closed-constant theorem. `hexVal_hexDigit (k hk)`:
`k < 16 → hexVal (hexDigit k) = some k` is a case split over the sixteen digits, each a closed `rfl`; it is used
only inside `strBody_escChar` for the `\u00xx` escape of a control character, because `hexDigit` builds its
character with `Char.ofNat`, whose evaluation on a literal is the shortest proof. No `decide`,
`native_decide` or `rfl` over a closed constant is the basis of any theorem; `decide_eq_true_eq` is a simp lemma over
`decide` of a hypothesis. No conformance `example`s were added in the time (RFC 8259 §13's two examples contain
floats in the second; the first, the "Image" object, is integers only and is the natural first example).

## Theorems added in the fuel and round-trip unit (proved, route (a), each over every input it names)

Files: `grammar/K1JsonFuel.lean` (module `grammar.K1JsonFuel`, imports `grammar.K1Json`) and `grammar/K1JsonRound.lean`
(module `grammar.K1JsonRound`, imports `grammar.K1JsonFuel`). Both are built by `AssureCore`'s `globs = ["grammar.+", ...]`
as the other grammar files are; the lakefile is unchanged (its `roots` list only the Layout modules).

1. **`fuel_enough`** (closed): `theorem fuel_enough (md : Mode) (cs : List Char) (f : Nat) (h : 3 * cs.length + 3 ≤ f) :
   value md f 0 cs = value md (3 * cs.length + 3) 0 cs`. The fuel `parseChars` gives never binds: past it, no fuel
   changes the reader's result (accept or refusal, and which refusal). From:
   - `reader_consumes (md f)`: every `value`/`members`/`elements` success leaves a strictly shorter rest
     (`r.length < l.length`), with `ws_length`, `ws_cons_length`, `strBody_length`, `number_length`, `literal_length`;
   - `reader_fuel (md f)`: `3 * l.length + 1 ≤ f → value md (f + 1) d l = value md f d l`, the same for `members`, and
     for `elements` with `3 * l.length + 2 ≤ f`;
   - `value_fuel_stable (md d l f f')`: `3 * l.length + 1 ≤ f → f ≤ f' → value md f' d l = value md f d l`.
2. **`parse_canonical`** (closed): `theorem parse_canonical (v : Value) (h : Domain v) : parse (canonical v) = .ok v`,
   `Domain v := Readable maxDepth v ∧ KeysSorted v`. `Readable k v` (inductive): containers nest at most `k` deep, every
   object's keys pairwise distinct (`(m.map Prod.fst).Nodup`), every `int` text an `IntText` (`0`, or `-`? then
   `[1-9][0-9]*`, at most 4300 digits: exactly the texts json.rs's `number` returns). `KeysSorted v` (inductive): every
   object's entries `Pairwise (·.1 ≤ ·.1)`. Also proved:
   - `parse_ordered (v) (h : Readable maxDepth v) : parse (ordered v) = .ok v` (any key order);
   - `parseWith_ordered (md k v) (h : Readable k v) (hk : k ≤ maxDepth) (hn : k ≤ md.nesting) :
     parseWith md (ordered v) = .ok v` (both modes; for `parseUnique`, `k ≤ 256`);
   - `readable_readsBack (md k v) (h : Readable k v) : ∀ d, d + k ≤ maxDepth → d + k ≤ md.nesting → ReadsBack md d v`,
     `ReadsBack md d v := ∀ f r, Follow r → 3 * (write v ++ r).length + 1 ≤ f → value md f d (write v ++ r) = .ok (v, r)`
     (`Follow r`: `r` empty or starting with `,` `]` `}`), from `elements_loop`, `members_loop`, `value_int`,
     `number_intText`, `digits_split`, `insert_fresh` (a fresh key is appended), `write_head`, `digit_facts`,
     `follow_elemsRest`, `follow_entriesRest`, `ws_head`, and the earlier `value_writeStr`;
   - `fromUTF8?_toBytes (cs) : String.fromUTF8? (toBytes cs) = some (String.ofList cs)` (via M-UTF8's
     `fromUTF8?_spec` and `toBytes_wellFormed`);
   - `sortRec_id (v) (h : KeysSorted v) : sortRec v = v` (with `sortList_id`, `sortObj_id`, `List.mergeSort_of_pairwise`).
3. **`canonical_injective`** (closed): `theorem canonical_injective (v w : Value) (hv : Domain v) (hw : Domain w)
   (h : canonical v = canonical w) : v = w` (a corollary of `parse_canonical`).
4. **`refusal_exact`**: NOT closed in that unit (split in the refusal unit, closed in the exact unit, below).

Bounded steps, named: `maxDepth_le_usizeMax : maxDepth ≤ usizeMax` is `simp [maxDepth, usizeMax]` on two numerals
(65536 ≤ 2^64 - 1), a closed arithmetic fact about the two limits, not the basis of a theorem about inputs. Several
lemmas close a case by `simp` deciding an equality or order between two character literals (e.g. `'[' = '{'`,
`'0' ≤ '1'` through `Char.le_def`, `digit_facts`' `c ≠ ']'` after `c` is substituted by a literal in a refuted case),
and `simp [write]` computes `"null".toList` etc. into character lists in `write_head` and `readable_readsBack`'s
literal cases; these are evaluations of closed character/string constants inside lemmas over all inputs. The `rfl`s in
`reader_fuel` close goals whose two sides are the same open term after the fuel has been rewritten (no closed-constant
reduction); `parse_canonical`'s `canonical v = ordered (sortRec v) := rfl` is the definition of `canonical` over a
variable `v`. No `decide`, `native_decide`, or kernel reduction over a closed constant is the basis of any theorem.

## Theorems added in the refusal unit: `refusal_exact`, split (proved, route (a), each over every input it names)

File: `grammar/K1JsonRefuse.lean` (module `grammar.K1JsonRefuse`, imports `grammar.K1JsonRound`), built by
`AssureCore`'s `globs = ["grammar.+", ...]` as the other grammar files are; the lakefile is unchanged.

The byte level (the frame):
- **`refusal_exact_reader (md d)`**: `((∃ v, parseWith md d = .ok v) ↔ ∃ s, String.fromUTF8? d = some s ∧ ∃ v,
  parseChars md s.toList = .ok v) ∧ (∀ e, parseWith md d = .error e ↔ (e = .notUtf8 ∧ ¬ Utf8.WellFormed d.toList) ∨
  ∃ s, String.fromUTF8? d = some s ∧ parseChars md s.toList = .error e ∧ ReaderErr md e)`. This is `refusal_exact`'s
  statement with `InGrammar md cs` read as `∃ v, parseChars md cs = .ok v` and `FirstFail md cs e` as `parseChars md
  cs = .error e ∧ ReaderErr md e`. It does NOT by itself imply `refusal_exact` with grammar-level `InGrammar` and
  `FirstFail`; it reduces `refusal_exact` to the two character-level equivalences named under "Open".
- `parseChars_fuel (md cs f) (h : 3 * cs.length + 3 ≤ f)`: `parseChars md cs` is the top value read at any fuel `f`
  past the bound, then the trailing-whitespace check (from `fuel_enough`).
- `parseWith_of_value_error (md d s hs f hf e h)`: `String.fromUTF8? d = some s → 3 * s.toList.length + 3 ≤ f →
  value md f 0 s.toList = .error e → parseWith md d = .error e` (the first refusal of the top value is the document's).
- `parseWith_of_clause (md d s hs e) (h : ∀ f, value md (f + 1) 0 s.toList = .error e) : parseWith md d = .error e`.
- `parseWith_trailing (md d s hs f hf v r h) (hr : ws r ≠ [])`: the top value read with rest `r` and `ws r ≠ []` →
  `parseWith md d = .error .notJson`.
- `parseWith_ok_value (md d s hs f hf v)`: `parseWith md d = .ok v ↔ ∃ r, value md f 0 s.toList = .ok (v, r) ∧ ws r = []`.

json.rs's refusal set, clause by clause (each at every fuel `f + 1`, depth `d`, mode and input; `hd : d ≤ maxDepth`
where json.rs's depth test has passed):
- not UTF-8: `parseWith_notUtf8_iff` (earlier unit; M-UTF8).
- depth: `value_depth_max (h : maxDepth < d) : value md (f + 1) d l = .error .depth`; `value_depth_nesting (hd)
  (hl : ws l = c :: r) (hc : c = '{' ∨ c = '[') (hn : md.nesting ≤ d) : value md (f + 1) d l = .error .depth`.
- float: `value_float_word (hd) (hl : ws l = c :: r) (hc : c = 'N' ∨ c = 'I') : value md (f + 1) d l = .error .float`;
  `value_float_negInf (hd) (hl : ws l = '-' :: 'I' :: r) : ... = .error .float`; `numberTail_float (h : rest.head? =
  some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E') : numberTail neg ds rest = .error .float`;
  `number_float (neg c ds rest) (hc1 : '1' ≤ c) (hc9 : c ≤ '9') (hds : ∀ x ∈ ds, isDigit x = true) (hf : rest.head?
  is '.', 'e' or 'E') : number ((if neg then ['-'] else []) ++ c :: ds ++ rest) = .error .float`;
  `number_zero_float (neg rest hf) : number ((if neg then ['-'] else []) ++ '0' :: rest) = .error .float`.
- more than 4300 digits: `numberTail_intDigits (hf : not '.', 'e', 'E') (hl : maxIntDigits < ds.length) : numberTail
  neg ds rest = .error .intDigits`; `number_intDigits (neg c ds rest hc1 hc9 hds) (hr : ∀ x, rest.head? = some x →
  isDigit x = false) (hf) (hl : maxIntDigits < ds.length + 1) : number ((if neg then ['-'] else []) ++ c :: ds ++
  rest) = .error .intDigits`, through `number_run`: over a sign, a digit run and a non-digit follower, `number (...) =
  numberTail neg (c :: ds) rest`.
- lone surrogate: `strBody_lowSurrogate (hq : hexQuad a b c d = some n) (hn : 0xDC00 ≤ n ∧ n < 0xE000) : strBody acc
  ('\\' :: 'u' :: a :: b :: c :: d :: r) = .error .surrogate`; `strBody_highAlone (hq) (hn : 0xD800 ≤ n ∧ n < 0xDC00)
  (hr : ∀ t, r ≠ '\\' :: 'u' :: t) : strBody acc ('\\' :: 'u' :: a :: b :: c :: d :: r) = .error .surrogate`;
  `strBody_highBadLow (hq hn) (hq' : hexQuad e f g h = some lo) (hlo : ¬ (0xDC00 ≤ lo ∧ lo < 0xE000)) : strBody acc
  ('\\' :: 'u' :: a :: b :: c :: d :: '\\' :: 'u' :: e :: f :: g :: h :: r) = .error .surrogate`.
- not JSON: `strBody_end (acc) : strBody acc [] = .error .notJson`; `strBody_control (hc : c.toNat < 0x20) : strBody
  acc (c :: r) = .error .notJson`; `value_empty (hd) (hl : ws l = []) : value md (f + 1) d l = .error .notJson`;
  `parseWith_trailing`.
- duplicate key: `insert_none_iff (u m k v) : insert u m k v = none ↔ u = true ∧ k ∈ m.map Prod.fst` (refused exactly
  on a repeated key, only under `parse_unique`); `members_duplicateKey (hl : ws l = '"' :: r) (hs : strBody [] r = .ok
  (key, r1)) (hc : ws r1 = ':' :: r2) (hv : value md f (d + 1) r2 = .ok (v, r3)) (hu : md.unique = true) (hk : key ∈
  m.map Prod.fst) : members md (f + 1) d m b l = .error .duplicateKey` (the value is read before the check, json.rs's
  order); `parse_ne_duplicateKey` (earlier unit) for `parse`.
- propagation (json.rs's `?`: the first inner refusal is the container's): `value_number (hd hl) (hc : c = '-' ∨
  isDigit c = true) (hI : ¬ (c = '-' ∧ r.head? = some 'I')) : value md (f + 1) d l = number (c :: r)`;
  `value_string_error (hd) (hl : ws l = '"' :: r) (h : strBody [] r = .error e) : value md (f + 1) d l = .error e`;
  `value_object` / `value_array (hd) (hn : d < md.nesting) (hl : ws l = '{' :: r)` (resp. `'['`) : `value md (f + 1)
  d l = members md f d [] true r` (resp. `elements`); `members_key_error`, `members_value_error`,
  `elements_value_error (hb : ∀ r, b = true → ws l ≠ ']' :: r) (hv : value md f (d + 1) l = .error e) : elements md
  (f + 1) d a b l = .error e`.

The same clauses on whole byte strings (the top value; each over every `d : ByteArray` with `String.fromUTF8? d = some
s`): `parseWith_float_word` (`ws s.toList = c :: r`, `c = 'N' ∨ c = 'I'` → `parseWith md d = .error .float`),
`parseWith_float_negInf` (`ws s.toList = '-' :: 'I' :: r` → `.error .float`), `parseWith_intDigits` (`ws s.toList =
(if neg then ['-'] else []) ++ c :: ds ++ rest` with `number_intDigits`' side conditions → `.error .intDigits`),
`parseWith_lowSurrogate` (`ws s.toList = '"' :: '\\' :: 'u' :: a :: b :: c :: e :: r`, `hexQuad a b c e = some n`,
`0xDC00 ≤ n ∧ n < 0xE000` → `.error .surrogate`).

The nesting limit on whole inputs: `value_nest_depth (md rest) (hn : md.nesting ≤ maxDepth) : ∀ k d f, d + k =
md.nesting → 2 * k + 1 ≤ f → value md f d (List.replicate k '[' ++ '[' :: rest) = .error .depth` (by induction on
`k`, through `value_array` and `elements_value_error`); `parseWith_nest_depth (md d s hs hn rest) (hl : s.toList =
List.replicate md.nesting '[' ++ '[' :: rest) : parseWith md d = .error .depth`; `parseUnique_nest_depth (d s hs rest)
(hl : s.toList = List.replicate declarationMaxNesting '[' ++ '[' :: rest) : parseUnique d = .error .depth` (257
opening brackets, whatever follows). `declarationMaxNesting_le_maxDepth : declarationMaxNesting ≤ maxDepth` is `simp`
on two numerals (256 ≤ 65536), a closed fact about the two limits named as a bounded step, as `maxDepth_le_usizeMax`
was; it is not the basis of a theorem about inputs.

Bounded steps in this file, named: `simp` decides equalities and orders between two character literals after a
variable is substituted by a literal in a refuted case (`'N' = '{'`, `'1' ≤ c` with `c := '-'` through `Char.le_def`,
`'"'.toNat < 0x20`); `decide_true` / `decide_false` are simp lemmas over `decide` of a proposition a hypothesis has
already settled; `parseChars_fuel`'s closing `rfl` equates two `match` terms over the same open `value md (3 *
cs.length + 3) 0 cs` (the statement's match and `parseChars`' own), and `strBody_highAlone`'s `rfl` closes `.error
.surrogate = .error .surrogate` after a split. No `decide`, `native_decide`, or kernel reduction over a closed constant
is the basis of any theorem.

## Theorems added in the exact unit: `refusal_exact` closed (proved, route (a), each over every input it names)

File: `grammar/K1JsonExact.lean` (module `grammar.K1JsonExact`, imports `grammar.K1JsonRefuse`), built by
`AssureCore`'s `globs = ["grammar.+", ...]` as the other grammar files are; the lakefile is unchanged.

Definitions (fuel-free, stated from json.rs `Parser::value`, `object`, `array`, `parse_with`; RFC 8259 §2, §4, §5):
- `Call`: `value d l` (`Parser::value` at depth `d`), `members d m first l` (`Parser::object` after `{`, entries read
  so far, whether `}` may close the empty object), `elements d a first l` (`Parser::array` after `[`).
  `Outcome := Except ParseError (Value × List Char)`.
- `scalar c r`: `Parser::value`'s branches at a first character that opens no container (string, `true`, `false`,
  `null`, `N`/`I`/`-I` float, `-` or digit number, else not JSON), the same tests as `value`'s in the same order.
- `Reads md : Call → Outcome → Prop` (inductive, no fuel), one constructor per branch in json.rs's order of tests:
  `deep` (depth > MAX_DEPTH → depth), `empty` (end of input → notJson), `nest` (container at the nesting limit →
  depth), `obj`, `arr` (the container's reading is the value's), `leaf` (`scalar`); for objects `close` (`{}`),
  `closeLate` (`}` after `,` → notJson), `keyErr`, `noColon`, `memberErr`, `dup` (insert refused → duplicateKey, the
  value read first), `next` (`,`), `last` (`}`), `badSep`, `noKey`; for arrays `arrEmpty` (`[]`), `elemErr`,
  `elemNext`, `elemLast`, `elemBadSep`. Each premise is a test on characters or on the reading of a shorter call.
- `InGrammar md cs` (inductive): `Reads md (.value 0 cs) (.ok (v, r))` and `ws r = []` (RFC 8259 §2 `JSON-text = ws
  value ws`, restricted as json.rs reads it).
- `FirstFail md cs e` (inductive): `value`: `Reads md (.value 0 cs) (.error e)`; `trailing`: `Reads md (.value 0 cs)
  (.ok (v, r))`, `ws r ≠ []`, `e = notJson`.

Theorems:
- `value_succ (md f d l)`: `value md (f + 1) d l` is the depth test, then the whitespace match, the nesting test,
  `{`, `[`, else `scalar c r` (the definition unfolded once over open variables).
- **`reads_complete (md n)`**: `(∀ d l, 3 * l.length + 1 ≤ n → Reads md (.value d l) (value md n d l)) ∧ (∀ d m b l,
  3 * l.length + 1 ≤ n → Reads md (.members d m b l) (members md n d m b l)) ∧ (∀ d a b l, 3 * l.length + 2 ≤ n →
  Reads md (.elements d a b l) (elements md n d a b l))` (by induction on `n`, with `ws_cons_length`,
  `strBody_length`, `reader_consumes` for the shorter calls).
- **`reads_sound (md c o) (h : Reads md c o)`**: `∃ N, ∀ n, N ≤ n → runCall md n c = o` (by induction on the reading;
  `runCall` is `value`/`members`/`elements` on the call; uses `elements.eq_2`/`eq_3`, the equation lemmas Lean
  generates for `elements`).
- `reads_value_iff (md d l o)`: `Reads md (.value d l) o ↔ value md (3 * l.length + 1) d l = o` (with
  `value_fuel_stable`). Hence `Reads` is functional: each call has exactly one outcome.
- `parseChars_bound (md cs)`: `parseChars md cs` is the match of `value md (3 * cs.length + 1) 0 cs` (from
  `value_fuel_stable`).
- **`inGrammar_iff (md cs)`**: `(∃ v, parseChars md cs = .ok v) ↔ InGrammar md cs` (closed).
- **`firstFail_iff (md cs e)`**: `(parseChars md cs = .error e ∧ ReaderErr md e) ↔ FirstFail md cs e` (closed).
- **`refusal_exact (md d)`** (closed), the statement unchanged from the earlier notes:
  `((∃ v, parseWith md d = .ok v) ↔ ∃ s, String.fromUTF8? d = some s ∧ InGrammar md s.toList) ∧ (∀ e, parseWith md d
  = .error e ↔ (e = .notUtf8 ∧ ¬ Utf8.WellFormed d.toList) ∨ ∃ s, String.fromUTF8? d = some s ∧ FirstFail md s.toList
  e)`, proved as `refusal_exact_reader md d` rewritten (`simp only`) by `inGrammar_iff` and `firstFail_iff`.

Bounded steps in this file, named: `value_succ`'s `rw [value]; rfl` equates `value`'s second equation with the same
term with `scalar` folded, over open `md f d l` (definitional unfolding of a definition, no closed constant);
`rw [if_pos rfl]` decides `'{' = '{'` (`'[' = '['`) by reflexivity after `c` is substituted by the literal;
`simp at hn` / `by simp` decide `'{' = '['`, `'[' = '{'` between two character literals; the `rfl`s in the
`all_goals split <;> first | rfl | ...` closers and the two `try rfl`s close `.error e = .error e` or two `match`
terms over the same open `value` application (no closed-constant reduction). No `decide`, `native_decide`, or kernel
reduction over a closed constant is the basis of any theorem.

## The RFC 8259 grammar unit (an independent grammar; route (b) stated and its leaves proved, route (a) taken)

The review finding: `refusal_exact` characterises the reader by its own branches. `InGrammar` and `FirstFail` are
defined through `Reads`, whose leaves call `strBody`, `number` and `literal`, the same functions the reader runs; it
proves fuel elimination, determinism, first-failing-test order and the UTF-8 byte frame, but if those leaf functions
accepted or refused the wrong strings it would still hold. It does not state json.rs's refusal set independently.

File: `grammar/K1JsonRfc.lean` (module `grammar.K1JsonRfc`, namespace `Assure.K1Json.Rfc`, imports
`grammar.K1JsonExact`), built by `AssureCore`'s `globs = ["grammar.+", ...]`; the lakefile is unchanged.

Definitions, from RFC 8259 (December 2017) alone; nothing here calls `strBody`, `number`, `literal`, `ws` or `hexVal`:
- §2: `WsChar`, `WsRun` (`ws = *( %x20 / %x09 / %x0A / %x0D )`); `TextTree cs t` (`JSON-text = ws value ws` with the
  value's tree); **`Rfc8259Text cs := ∃ t, TextTree cs t`**.
- §3: `JValue` (mutual with `JElems`, `JMembers`): `true`, `false`, `null`, number, string, array, object, each with
  the characters it spans and its `Tree` (`null`, `bool`, `num neg i f e`, `str units`, `arr`, `obj`).
- §4/§5: `JMembers` (`member = string name-separator value`, whitespace and `value-separator`s), `JElems`;
  `begin-*`/`end-*`'s whitespace by `WsRun`; the empty array/object by `arrEmpty`/`objEmpty`.
- §6: `Dig`, `Dig19`, `Digits`, `IntPart` (`int = zero / ( digit1-9 *DIGIT )`), `FracPart` (`frac`, optional),
  `ExpPart` (`exp = e [ minus / plus ] 1*DIGIT`, optional), `Num cs neg i f e`.
- §7: `Unescaped` (`%x20-21 / %x23-5B / %x5D-10FFFF`: the control-character rule), `hexDigitValue` (`HEXDIG`),
  `SUnit` (a literal character or a `\uXXXX` code unit), `SChar` (one unescaped character or one of the nine escape
  forms), `SBody` (`*char`), `Decode` (units to scalar values: a non-surrogate unit, or a high-low pair, the
  twelve-character sequence; a lone surrogate has no reading).
- K1's narrowing: `Ok md d t` (inductive over the tree at depth `d`): every value `d ≤ maxDepth`; arrays/objects
  `d < md.nesting`; numbers `f = []`, `e = []` (no fraction, no exponent) and `i.length ≤ 4300`; strings and keys
  `Decode`-able (no lone surrogate escape); in the unique mode the decoded keys `Nodup` (`DecodeKeys`).
  **`Restrictions md cs := ∃ t, TextTree cs t ∧ Ok md 0 t`** (existential so neither direction of the goal needs a
  grammar-unambiguity lemma; §2-§7's grammar is unambiguous, so this is the text's one tree).
- **`RefinementGoal md := ∀ cs, InGrammar md cs ↔ Rfc8259Text cs ∧ Restrictions md cs`** (a `def`, open).

Theorems (proved, each over every input it names):
- `isWs_iff (c)`: `isWs c = true ↔ WsChar c`.
- `ws_split (l)`: `∃ w, WsRun w ∧ l = w ++ ws l ∧ ∀ c r, ws l = c :: r → ¬ WsChar c`.
- `ws_append (w l) (hw : WsRun w)`: `ws (w ++ l) = ws l`.
- `ws_eq_nil_iff (l)`: `ws l = [] ↔ WsRun l`.
- `literal_ok_iff (w v v' l r)`: `literal w v l = .ok (v', r) ↔ v' = v ∧ l = w ++ r`.
- `isDigit_iff (c)`: `isDigit c = true ↔ Dig c`; `digits_takeWhile (l)`: `Digits (l.takeWhile isDigit)`.
- **`number_ok_rfc (l r v) (h : number l = .ok (v, r))`**: `∃ n neg i, l = n ++ r ∧ Num n neg i [] [] ∧ i.length ≤
  maxIntDigits ∧ r.head? ≠ some '.' ∧ r.head? ≠ some 'e' ∧ r.head? ≠ some 'E'`.
- `hexVal_eq (c)`: `hexVal c = hexDigitValue c`; `hexQuad_schar (a b c d n) (h : hexQuad a b c d = some n)`:
  `SChar ['\\', 'u', a, b, c, d] (.cu n)`; `sbody_cons`.
- **`strBody_ok_rfc (acc l)`**: `∀ s r, strBody acc l = .ok (s, r) → ∃ b us cs, l = b ++ '"' :: r ∧ SBody b us ∧
  Decode us cs ∧ s = String.ofList (acc.reverse ++ cs)` (by `fun_induction strBody`; the pair case through
  `Decode.pair`, the `\uXXXX` case through `Decode.bmp`, the plain case through `Unescaped`).
- **`scalar_ok_rfc (md d) (hd : d ≤ maxDepth) (c r0 r v) (h : scalar c r0 = .ok (v, r))`**: `∃ x t, c :: r0 = x ++ r
  ∧ JValue x t ∧ Ok md d t` (every non-container value the reader accepts is an RFC 8259 §3 value meeting K1's
  restrictions at its depth).
- **`number_intDigits_rfc (l) (h : number l = .error .intDigits)`**: `∃ n neg i r, l = n ++ r ∧ Num n neg i [] [] ∧
  maxIntDigits < i.length` (the `intDigits` refusal is the digit restriction failing on a grammatical §6 integer).
- `hexDigitValue_lt`, `hexQuad_of`, `validCp_pair`, `validCp_bmp`, `digits_split_rfc`, `ne_of_toNat_ne` (helpers).
- **`strBody_of_rfc (us cs) (hd : Decode us cs)`**: `∀ b acc r, SBody b us → strBody acc (b ++ '"' :: r) = .ok
  (String.ofList (acc.reverse ++ cs), r)` (the converse of `strBody_ok_rfc`: json.rs's `string` reads every §7 body
  with no lone surrogate, as its §7 reading; with `strBody_ok_rfc`, `strBody` accepts exactly the §7 bodies whose units
  `Decode`, and returns their reading).
- **`number_of_rfc (n r neg i) (hn : Num n neg i [] []) (hi : i.length ≤ maxIntDigits) (hr : ∀ c, r.head? = some c →
  ¬ Dig c ∧ c ≠ '.' ∧ c ≠ 'e' ∧ c ≠ 'E')`**: `∃ s, number (n ++ r) = .ok (.int s, r)` (the converse of
  `number_ok_rfc`).
- **`scalar_of_rfc (md d x t) (hx : JValue x t) (ht : Ok md d t) (hna : ∀ a, t ≠ .arr a) (hno : ∀ m, t ≠ .obj m) (r)
  (hr : as above)`**: `∃ c r0 v, x ++ r = c :: r0 ∧ scalar c r0 = .ok (v, r)` (the converse of `scalar_ok_rfc`: on
  non-container values, reader acceptance = RFC 8259 grammar ∩ Restrictions, both directions, over all inputs).

Conformance `example`s (evidence, not certificates; closed derivations, `decide` on `Dig19`/`Digits` of literal
characters): RFC 8259 §13's small texts `42` and `true` are `Rfc8259Text`; `42` meets `Restrictions` in the unique
mode; `1.5` is `Rfc8259Text` (§6 allows a fraction; `Ok.num` requires `f = []`, so K1 narrows it away). The string
text `"Hello world!"` and the §13 "Image" object were not added in the time.

Bounded steps in this file, named: `lit_true`, `lit_false`, `lit_null` (`"true".toList = ['t', 'r', 'u', 'e']` and
the other two) are `decide` on `String.toList` of one closed literal each; they are used only inside `scalar_of_rfc`
to read the reader's `literal "true".toList` as §3's character list (the grammar spells the literal names as
characters so that it does not depend on `String`), and nothing about inputs rests on them. `hexVal_eq` closes its digit case by `rfl` (the two definitions' `'0'` branch is
the same open term `c.toNat - 48`) and its letter cases by `simp; omega` from `'a' ≤ c` (`97 ≤ c.toNat`);
`number_intDigits_rfc`'s zero case refutes `4300 < 1` by `simp [maxIntDigits]` on two numerals; `Char.le_trans (by
decide)` decides `'0' ≤ '1'` between two character literals. No `decide`, `native_decide` or `rfl` over a closed
constant is the basis of any theorem.

How the FirstFail classes relate to the conjuncts (what is proved, what is the reading):
- `notUtf8`: neither conjunct; the byte frame (`parseWith_notUtf8_iff`, M-UTF8).
- `intDigits`: the text is grammatical so far and `Restrictions` fails (digit count): `number_intDigits_rfc`.
- `float`: on `1.5`, `1e3`, the grammar holds and `Restrictions` fails (`Ok.num` needs `f = e = []`); on `1.`, `NaN`,
  `Infinity`, `-Infinity`, json.rs reports `float` where `Rfc8259Text` fails (those are not RFC 8259 numbers). The
  clause theorems (`number_float`, `number_zero_float`, `value_float_word`, `value_float_negInf`) pin the class; the
  conjunct relation is not yet a theorem.
- `surrogate`: a lone `\uD800`-`\uDFFF` escape is grammatical (§7 `SChar.hex`) and `Restrictions` fails (`Decode`
  has no reading); a high surrogate followed by `\u` and bad hex is `notJson` (grammar fails). Not yet a theorem.
- `depth`: grammatical, `Restrictions` fails (`Ok` needs `d ≤ maxDepth` and `d < md.nesting`). Not yet a theorem.
- `duplicateKey`: grammatical (§4 names SHOULD be unique), `Restrictions` fails in the unique mode (`Nodup` of the
  decoded keys). Not yet a theorem.
- `notJson`: `Rfc8259Text` fails (raw control character, end of input, missing separator, trailing text). Not yet a
  theorem.

## Open (named exactly)

- RefinementGoal and InGrammar speak about acceptance only; the value the reader produces is pinned only on canonical
  spellings (parse_canonical); a theorem relating a text's Tree to the produced Value (decoded escapes, `-0` as "0",
  the position and value a duplicate key keeps) is not stated.

- **The model step "reader = RFC 8259 grammar ∩ Restrictions"**: the remaining Lean goal is
  `theorem refinement (md : Mode) : Rfc.RefinementGoal md`, i.e.
  `∀ cs, InGrammar md cs ↔ Rfc.Rfc8259Text cs ∧ Rfc.Restrictions md cs`. Its leaves are closed in both directions
  (`Rfc.scalar_ok_rfc`/`Rfc.scalar_of_rfc`, `Rfc.strBody_ok_rfc`/`Rfc.strBody_of_rfc`,
  `Rfc.number_ok_rfc`/`Rfc.number_of_rfc`, `Rfc.literal_ok_iff`, `Rfc.ws_split`, `Rfc.ws_append`, `Rfc.ws_eq_nil_iff`). What remains:
  (→) induction on `Reads` (constructors `obj`, `arr`, `next`, `last`, `elemNext`, `elemLast`, `close`, `arrEmpty`,
  `leaf`) building `JValue`/`JMembers`/`JElems` and `Ok`, with the unique-mode invariant that `insert true m k v =
  some m'` appends a fresh key (so the decoded keys are `Nodup`; `insert_none_iff` and `insert_fresh` are the inputs);
  (←) induction on `JValue` (mutual with `JElems`/`JMembers`), using the converse leaves now proved
  (`strBody_of_rfc`, `number_of_rfc`, `scalar_of_rfc`, `ws_append`), with `Ok`'s depth and nesting facts for
  `Reads.obj`/`Reads.arr`, the follower of a value inside a container being `ws`, `,`, `]` or `}` (never a digit,
  `.`, `e`, `E`), and in the unique mode `insert_none_iff` refuted by the decoded keys' `Nodup`; and the FirstFail-class relation above for `float`, `surrogate`, `depth`, `duplicateKey`, `notJson`.
- Until that closes, the claim is restated (route (a)): `refusal_exact` is the fuel-free, first-failing-test
  characterisation of json.rs's reader with the UTF-8 byte frame. What pins the refusal classes is `reader_err` (the
  reader's errors are within `ReaderErr`) and the clause theorems in grammar/K1JsonRefuse.lean (`value_depth_max`,
  `value_depth_nesting`, `value_float_word`, `value_float_negInf`, `number_float`, `number_zero_float`,
  `number_intDigits`, `strBody_lowSurrogate`, `strBody_highAlone`, `strBody_highBadLow`, `strBody_end`,
  `strBody_control`, `value_empty`, `parseWith_trailing`, `insert_none_iff`, `members_duplicateKey`); what pins
  acceptance of canonical forms is `parse_canonical`. The same restatement is in grammar/K1JsonExact.lean's header.
- The §13 "Image" object and the `"Hello world!"` string as conformance examples.

## What the compiled run trusts

The theorems are kernel-checked (lean_check: axioms within propext, Quot.sound, Classical.choice). The gate entry
`grammar/K1JsonRun.lean` runs the same definitions compiled, so between the kernel-checked theorems and the gate's
output it trusts the **Lean 4.35.0 compiler and runtime (the pinned archive, /opt/lean-4.35.0, `lean-toolchain`
leanprover/lean4:v4.35.0)**: code generation for the in-tree definitions, and the core library's compiled
implementations the definitions reach, which in core carry `@[extern]`/`@[csimp]` replacements (e.g. `String.toList`
`lean_string_data`, `String.ofList` `lean_string_mk`, `String.decEq` `lean_string_dec_eq`, `List.mergeSort` by
`mergeSortTR₂`, `String.toUTF8`, `String.fromUTF8?`, `ByteArray`), plus `IO.FS.readBinFile` and stdout. No
definition in the tree that the theorems speak about carries `@[implemented_by]`, `@[extern]` or `unsafe`:

    grep -rln "implemented_by\|@\[extern\|unsafe" grammar/      → no output, exit 1
    grep -rn "implemented_by\|@\[extern\|unsafe" grammar/K1Json.lean grammar/K1JsonFuel.lean grammar/K1JsonRound.lean grammar/K1JsonRefuse.lean grammar/K1JsonExact.lean grammar/Utf8.lean grammar/K1JsonRun.lean      → no output, exit 1

(lean_check also refuses those tokens in every tree file before Lean runs.) Both greps re-run in the exact unit
(grammar/K1JsonExact.lean added): no output, exit 1. The gate entry's behaviour is unchanged by this unit
(`grammar/K1JsonRun.lean` imports `grammar.K1Json` only).

## Pinned data files: how a gate runs this proved reader (route (a), no closed-constant theorem)

Not `parse <include_bytes> = <constant>` by `decide`/`rfl`/kernel reduction. Instead the gate compiles the same
module and runs it on the file's bytes: the entry `def main (args : List String) : IO UInt32` in
`grammar/K1JsonRun.lean` (importing `grammar.K1Json` only), run as `lean --run grammar/K1JsonRun.lean (parse|unique)
<file>` with
LEAN_PATH at the lean_check build directory, reads `IO.FS.readBinFile <file>`, applies `Assure.K1Json.parseUnique`
(or `parse`, as the Rust caller does), and prints either `REFUSED <reason>` (`ParseError.reason`) or the `ordered`
bytes of the value, exit 0/2. The gate then compares that output with the Lean constant's own `ordered` rendering
(the row reader's image of `K1Texts.table`, M-K1-JSON + the row reader of P-K1-REFUSALS-TABLE's child 2) and records
the file sha256, the module sha256 and both outputs. The theorems above then hold of the value the gate saw, because
the gate ran the very definitions they quantify over. Files, in the plan's order: kernel/vocab/K1-REFUSALS.json
(sha 361f1d38…) first, then FACT-KINDS.json, CAPS.json/STATUS.json/REASONS.json,
MODES.json and SCHEDULE.json (P-G2-OLDCORE-MODES RECORD, with M-G2-ENV), ROW-SCHEMA.json (E1 schema).
The entry is added (its own commit). Evidence from this unit, not a certificate: run with `unique` over all nine
kernel/vocab/*.json files (CAPS, FACT-KINDS, K1-REFUSALS, OPERATORS, REASONS, ROW-SCHEMA, STATUS, STRATA, TYPES) it
exits 0 and its output is byte-identical to CPython 3.14.8's `json.dumps(json.load(f), ensure_ascii=False,
separators=(',', ':'))`; on planted bytes it reports `{"a":1,"a":2}` → `{"a":2}` under parse and the duplicate-key
reason under unique, `[1.5]` → float, `"\ud800"` → lone surrogate, `FF` → not UTF-8, 257 nested arrays → accepted
under parse and "nested too deep" under unique, each with exit 2 on refusal. What the gate still needs: the Lean
row readers (Value → K1Texts.table, VocabK0R's tables, G2's constants) and a ci/ gate that runs this entry and
compares, which is outside this unit's change set (no ci/).

## Per premise

### P-K1-JSON (d9d54ec55d55b8616b12b63ff9e604a8e364af89c0a51ef99449a283c489309a)
- The ids in this file's headings are the ledger's (premises/PREMISES.json) at the commit this change lands on;
  the id each premise had when this account was written is recorded in that premise's `source` field.
- Discharges (with `refusal_exact`, closed in the exact unit) the proof child "The Lean JSON model has the properties P-K1-INGEST/PARSE-TRANSCRIPTION use:
  its refusal set ... and ParseError::reason texts": the reason texts are `ParseError.reason` (distinct,
  `reason_injective`); not UTF-8 exactly as M-UTF8 says (`parseWith_notUtf8_iff`); the error set (`reader_err`,
  `parse_ne_duplicateKey`); nesting 256 (`parseUnique_nest`).
- Now also: `fuel_enough` (the reader's fuel never binds, so every refusal above is the grammar's, not the bound's).
- Refusal unit: `refusal_exact_reader` (the byte-level frame of `refusal_exact`) and each clause of the refusal set
  as its own theorem: `value_depth_max`, `value_depth_nesting` (depth); `value_float_word`, `value_float_negInf`,
  `numberTail_float`, `number_float`, `number_zero_float` (float); `numberTail_intDigits`, `number_intDigits`
  (more than 4300 digits); `strBody_lowSurrogate`, `strBody_highAlone`, `strBody_highBadLow` (lone surrogate);
  `strBody_end`, `strBody_control`, `value_empty`, `parseWith_trailing` (not JSON); `insert_none_iff`,
  `members_duplicateKey` (duplicate key, unique mode only); the propagation lemmas; and on byte strings
  `parseWith_float_word`, `parseWith_float_negInf`, `parseWith_intDigits`, `parseWith_lowSurrogate`, and the nesting
  limit `value_nest_depth`, `parseWith_nest_depth`, `parseUnique_nest_depth`.
- Exact unit: `refusal_exact` (closed), through `inGrammar_iff`, `firstFail_iff`, `reads_complete`, `reads_sound`,
  `reads_value_iff` (grammar/K1JsonExact.lean).
- Open: the Rust = model child (M-RUST-SEM).
- Statement a later `refined_by` would cite: "For every byte string d, `Assure.K1Json.parseWith md d` reports
  `notUtf8` exactly when d is not well-formed UTF-8 (`parseWith_notUtf8_iff`); every other refusal is one of notJson,
  float, surrogate, depth, intDigits, or duplicateKey only under parse_unique (`parseChars_err`); the seven reasons
  are json.rs's texts and distinct (`reason_injective`); every accepted value has distinct keys
  (`parseWith_keysDistinct`) and under parse_unique nests at most 256 deep (`parseUnique_nest`); the reader's fuel
  never binds (`fuel_enough`); on every byte string, acceptance is UTF-8 plus a read of the characters and a refusal
  is `notUtf8` exactly on ill-formed bytes or the characters' refusal (`refusal_exact_reader`); and each json.rs test
  reports its own refusal: past MAX_DEPTH or a container at the nesting limit `depth` (`value_depth_max`,
  `value_depth_nesting`; 257 opening brackets under parse_unique, `parseUnique_nest_depth`), `NaN`/`Infinity`/`-Infinity`/a fraction or exponent `float` (`value_float_word`,
  `value_float_negInf`, `number_float`, `number_zero_float`), more than 4300 digits `intDigits` (`number_intDigits`),
  a lone surrogate escape `surrogate` (`strBody_lowSurrogate`, `strBody_highAlone`, `strBody_highBadLow`), a raw
  control character, end of input or trailing text `notJson` (`strBody_control`, `strBody_end`, `parseWith_trailing`),
  a repeated key under parse_unique `duplicateKey` exactly (`insert_none_iff`, `members_duplicateKey`), with the
  first inner refusal the document's (`parseWith_of_clause` and the propagation lemmas); and, as the reader's
  fuel-free first-failing-test characterisation (`refusal_exact`, not an independent grammar): a byte string is
  accepted if and only if it is UTF-8 and its characters are `InGrammar`, and refused with `e` if and only if
  `e = notUtf8` on ill-formed bytes or `e` is `FirstFail`'s, the first of json.rs's tests (the `Reads` constructors)
  that fails on its characters; on non-container values the reader accepts exactly the RFC 8259 §3 values within K1's
  restrictions (`Rfc.scalar_ok_rfc`, `Rfc.scalar_of_rfc`; strings `Rfc.strBody_ok_rfc`, `Rfc.strBody_of_rfc`), and an `intDigits` refusal is a grammatical §6 integer of more than 4300 digits
  (`Rfc.number_intDigits_rfc`)."
- Open for this premise: `Rfc.RefinementGoal md` (reader = RFC 8259 grammar ∩ Restrictions); a later `refined_by`
  may cite it only once a theorem `∀ md, Rfc.RefinementGoal md` is in the tree.

### P-K1-REFUSALS-TABLE (b5df330a21ac2c753d91cb0b3a53a4e7eae6d188861d23bb990f78fac737a93f)
- Discharges: nothing whole. Child 1's ruling-5 shape (a theorem naming the bytes and the reader) is replaced, per
  route (a), by the gate run of the proved reader above; the reader it runs is this model.
- Open: the gate that runs the entry (`grammar/K1JsonRun.lean`, added), the Lean row reader over `Value` to `K1Texts.table`, and Table::load
  = row reader (M-RUST-SEM).
- Statement: "The gate runs `Assure.K1Json.parse` (the module whose theorems are listed in NOTES.md) over the bytes of
  kernel/vocab/K1-REFUSALS.json at sha 361f1d38… and its output equals the row reader's rendering of K1Texts.table."

### P-K1-DECODE (32f2b49d17e40fdb09663d01e6da2e08f08fb71809e7c95aca8376c27ada9b8f)
- Discharges: nothing whole; for the subset-agreement child (M-K1-JSON + M-PY-JSON + M-UTF8) the reader-side facts
  are `parseWith_ok_wellFormed`, `parseWith_keysDistinct` (the dict's last-value-first-place behaviour is `insert
  false`), `parse_ne_duplicateKey`, and the refusal clauses (`reader_err`).
- Open: M-PY-JSON, the agreement theorem, the table clause (gate run, as above), Rust = model.
- Statement: "The Lean reader `Assure.K1Json.parse` accepts only well-formed UTF-8, never refuses a duplicate key and
  returns objects with distinct keys (`parseWith_ok_wellFormed`, `parse_ne_duplicateKey`, `parseWith_keysDistinct`)."

### P-K1-ENCODE (39530bc27064da90d1306235fb87161455b2cffa92a8b5ee59270e35b9b1e504)
- Discharges: the round-trip/injectivity part of the writer child: `parse_canonical`, `canonical_injective`,
  `parse_ordered`, `parseWith_ordered`, with the writer facts `sortEntries_sorted`, `sortEntries_perm`,
  `canonical_obj`, `ordered_obj`, `toBytes_wellFormed`.
- Open: M-PY-JSON's dumps model and the equality writer = json.dumps, Rust = model (M-RUST-SEM).
- Statement a later `refined_by` would cite: "For every value v in `Assure.K1Json.Domain` (nesting within MAX_DEPTH,
  distinct keys, json.rs's int texts, objects in key order) `Assure.K1Json.parse (Assure.K1Json.canonical v) = .ok v`
  (`parse_canonical`), so `canonical` is injective on the domain (`canonical_injective`); every `Readable maxDepth`
  value reads back from `ordered` (`parse_ordered`); `canonical` writes each object's entries once each in code point
  key order and both writers emit well-formed UTF-8 (`sortEntries_sorted`, `sortEntries_perm`, `canonical_obj`,
  `ordered_obj`, `toBytes_wellFormed`)."

### P-G2-OLDCORE-MODES (RECORD) (d87181eea5b1ea7a0ef42d73ef6ca97d0efcd2360f799e7950d569a2c4bc2a5b)
- Discharges: nothing yet; RECORD is the gate run over MODES.json and SCHEDULE.json compared with G2's constants,
  with M-G2-ENV for the envelope reading. Open: M-G2-ENV, the entry.

### P-E1-ROW-READER-SCHEDULER-R2 (schema) (a18c17f7853705765478eaa62c7880853c955eb8236a8afb89c92ef943b2a236)
- Discharges: nothing yet; the schema child is the gate run over ROW-SCHEMA.json compared with M-E1-SCHED's column
  checks. Open: M-E1-SCHED, the entry.
