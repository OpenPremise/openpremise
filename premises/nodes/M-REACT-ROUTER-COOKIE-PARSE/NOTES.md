# M-REACT-ROUTER-COOKIE-PARSE: a Lean model of react-router's cookie parse, the accepting side

File: `grammar/ReactRouterCookieParse.lean` (module `grammar.ReactRouterCookieParse`, namespace
`Assure.ReactRouterCookieParse`, no imports: core only). Library and release: `CITATION.json` (npm `react-router`
7.18.4, its registry tarball, the cited file `package/dist/development/index.js`, the file `package.json` names as
`main` at its line 22). Proposed row: `ROWS.json`.

Surface: what `parse(cookieHeader, parseOptions)` of a cookie object, as `createCookie(name, options)` returns it,
resolves to and when it rejects: the header test, the cookie package's parse read at the cookie's name, the unsigned
path when the cookie's key list is empty, and, when it is not, the keys tried in array order through the module's
`unsign`, with its split at the last dot, the key import, the base64 decode of the hash and the MAC check. The key
list is the array `secrets` that `createCookie` destructures from the cookie's options at line 393, the empty array
when the options leave it out. Outside this statement, each with its Not established item below:
`createCookieSessionStorage` and its `getSession` (1832-1840), which call this function; `serialize` (424-433) with
its signing by `encodeCookieValue` (439-445) and `sign` (352-361); the data decoder `decodeData` (461-467) with its
helpers.

## The statement

A string is its UTF-16 code units. Every range is of `package/dist/development/index.js`, sha256
`724a71450929676706453baafdba17c8383f3e571b3693f1949b634543f71c86`, 2570 lines, at 7.18.4. In CITATION.json each
clause's text is the sentence alone, without the back-ticks, and its ranges are its citations.

0. The statement speaks of a call `parse(cookieHeader, parseOptions)` on a cookie object as `createCookie(name,
   options)` returns it, whose options leave out the key list that createCookie destructures from them, so that it is
   the empty array, or give it as an array of strings with no hole, as an array literal of strings makes one (its
   prototype the runtime's `Array.prototype`, and no property of its own beside its elements and its length), which
   nothing changes during the call; `cookieHeader` is undefined, null or a string; `parseOptions` is undefined, null
   or a plain object, as an object literal makes one, whose own properties are data properties. A string here is a
   primitive string value and no String object. The cookie's options other than the key list, with the defaults
   createCookie gives `path` and `sameSite`, and `parseOptions` reach the call only merged as the second argument of
   the cookie package's parse; the cookie's name is a string, is not handed to that parse, and is read by parse
   itself, in the `in` test and the member read on the object that parse returns; each is fixed for the call. The
   string methods and the array iteration that the cited lines use are the ones the runtime defines, replaced by
   nobody. What the cookie package's parse gives at the cookie's name, the bytes the text encoder returns for a text,
   whether the key import of a byte string returns, what `atob` returns for a text and what the MAC check answers are
   taken as given; what the data decoder returns for a text is not stated, and the outcome names the text. The text
   encoder, the key import, atob and the MAC check each give one input one answer at each of their calls in a call of
   parse, the MAC check's input being the key's bytes, the signature's bytes and the data's bytes. Clauses 1 to 10
   stand in the order the call runs them, and each of clauses 2 to 10 speaks only of a call that no earlier clause has
   ended; clauses 7 to 9 speak of each key that clause 6 tries, in turn, and clause 10 of the call after the last key.
   Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an
   answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks
   only of calls of which each is so, and says nothing of any other call. (392-405, 409, 411-413 and 446-448.)
1. When the header is falsy, which for the kinds of clause 0 is undefined, null or the empty string, parse resolves
   to null and calls nothing. (409-410.)
2. Otherwise parse calls the cookie package's parse once, on the header and on the cookie's options other than the
   key list, with their defaults, merged with `parseOptions`, and an exception it raises rejects parse with that
   exception. (393-397 and 411.)
3. When the cookie's name is not in the object that call returns, by the `in` test, parse resolves to null. (412
   and 420-422.)
4. When the name is in that object and its member there is not a string, or is the empty string, parse resolves to
   the empty string. (412-414 and 417-419.)
5. When the member is a non-empty string and the key list is empty, parse resolves to what the data decoder returns
   for the whole member, and before the data decoder is called no split, encoding, key import, base64 decode or MAC
   check is made. (393, 414-416, 446-447 and 456.)
6. When the member is a non-empty string and the key list is not empty, the keys are tried one at a time in array
   order, and for each the member is split at its last dot into the value before that dot and the hash after it,
   or, where the member holds no dot, into the member less its last code unit and the whole member. (362-365,
   415-416 and 446-449.)
7. For each key tried, the value is encoded by the module's text encoder, then the key is encoded and its bytes are
   imported as a raw HMAC SHA-256 key, and when the import raises or rejects, parse rejects with that exception and
   no later key is tried. (351, 366-367, 376-382 and 449.)
8. When the import returns, the hash is decoded by the global `atob`, and when that raises the key fails and the
   next key is tried. (368-369, 372-374 and 448-453.)
9. When `atob` returns, the MAC check `crypto.subtle.verify` is asked on the imported key, on the code units of
   `atob`'s answer each taken modulo 256 as the signature's bytes, and on the encoded value, and when it answers true
   parse resolves to what the data decoder returns for the value and no later key is tried, while an answer of
   false or an exception makes the key fail and the next key is tried. (369-374, 383-389 and 448-453.)
10. When every key of the list has failed, parse resolves to null. (448-454.)

### How the statement was held against the cited lines

Each of the eleven clauses was read against lines 347-467 of the cited file. No clause's text holds a line number:
clause 0 says "the key list that createCookie destructures from them", "the defaults createCookie gives" and "the
`in` test and the member read", and the lines stand in its citations (392-405 and 411-413). Points checked against
the bytes:

- 6: `cookie.lastIndexOf(".")` is minus one where there is no dot, so `cookie.slice(0, -1)` is the member less its
  last code unit and `cookie.slice(0)` the whole member (363-365).
- 7: `encoder.encode(value)` (366) runs before `createKey` (367, encoding the key at 378), and the await at 367
  stands before the `try` of 368, so an import that raises or rejects is not caught by the handler of 372-374 and
  leaves `decodeCookieValue` and `parse` (415) as a rejection.
- 9: `byteStringToUint8Array` stores `charCodeAt(i)` into a `Uint8Array` (386), which keeps it modulo 256; the
  return `valid ? value : false` (371) is read by `unsignedValue !== false` (450), so an accepted empty value (a
  member whose dot is its first code unit) is decoded, not skipped.
- 2: the merge `{ ...options, ...parseOptions }` (411) is built before the cookie package's parse is called.
- The production build's lines 347-467 were compared with `cmp` and are byte-identical to the development build's.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from dist/development/index.js 392-405, 409-409, 411-413, 446-448 of the pinned 7.18.4 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call parse(cookieHeader, parseOptions) on a cookie object as createCookie(name, options) returns it," | condition, explicit | index.js 409-409 names the method; 392-405 the maker |
| 1, second part | "whose options leave out the key list that createCookie destructures from them, so that it is the empty array," | condition, what the maker was handed; that a key list left out is the empty array is shown by index.js 392-405 |  |
| 1, third part | "which nothing changes during the call;" | condition, the process |  |
| 1, fourth part | "cookieHeader is undefined, null or a string;" | condition, what the call is handed, as is parseOptions |  |
| 2 | "A string here is a primitive string value and no String object." | definition |  |
| 3, first part | "The cookie's options other than the key list, with the defaults createCookie gives path and sameSite," | shown | index.js 392-405, 411-413 |
| 3, second part | "the cookie's name is a string, is not handed to that parse, and is read by parse itself," | shown, where the name is read and that it is not handed on; that the name is a string is a condition, what the maker was handed | index.js 411-413 |
| 3, third part | "each is fixed for the call." | condition, the process |  |
| 4 | "The string methods and the array iteration that the cited lines use are the ones the runtime defines, replaced by nobody." | condition, the process |  |
| 5 | "What the cookie package's parse gives at the cookie's name," | treatment |  |
| 6 | "The text encoder, the key import, atob and the MAC check each give one input one answer" | condition |  |
| 7 | "Clauses 1 to 10 stand in the order the call runs them," | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types. A string, a key and a header are `List Nat` (UTF-16 code units); a byte string is `List Nat` (bytes). The
  dot is the natural 46. An undefined or null header is `none`, a string header `some` of its code units. The key
  list is `List (List Nat)`, `[]` where the options leave it out.
- `Member` (`absent`, `text s`, `other`, `raised`), `Verdict` (`valid`, `invalid`, `raised`) and `Outcome`
  (`resolvedNull`, `resolvedEmpty`, `decoded text`, `parseRaised`, `importRaised`) derive `Repr` and
  `DecidableEq`. `Params` and `Asks` hold functions and derive nothing.
- `IsSplit c v h` (clause 6) is, as the file declares it: `(c = v ++ 46 :: h ∧ 46 ∉ h) ∨ (46 ∉ c ∧ v = c.dropLast ∧
  h = c)`. The Prop uses it and calls no function that computes the split.
- The Prop, `Parses`, is an inductive relation with header and key list as indices, one constructor per exit before
  the key loop (`falsy`, clause 1; `parseRaised`, clause 2; `absent`, clause 3; `notText`, clause 4; `unsigned`,
  clause 5) and `keyed` (clauses 6 to 10) handing the member to the walk. Two helper relations: `KeyStep P c k r`
  (what one key does: `importRaised`, clause 7; `atobRaised`, clause 8; `rejected`, clause 9, an answer that is not
  `Verdict.valid`; `accepted`, clause 9), each constructor carrying `IsSplit` for the member, its index `none` where
  the key fails; and `Walk P c ks o` (`done`, clause 10; `raised`, clause 7; `accepted`, clause 9; `next`, clauses 8
  and 9). Each constructor's doc comment names its clause.
- The program, `parse`, follows lines 409-456: the header test (patterns `none` and `some []`), the cookie
  package's parse (`P.member` on the header), the name test and the member test (patterns on `Member`, with
  `Member.text []` before `Member.text (x :: xs)`), the length test (patterns `[]` and `k :: ks` on the key list),
  then `walk` over the keys, which for each key computes the split (`splitAt`) and calls `keyTry`: the value's
  encoding, the key's encoding, the import of the key's bytes, `atob` of the hash, the MAC check on the key's bytes,
  `s.map (· % 256)` and the value's bytes, and the truth test. `splitAt` finds the last dot with `lastDot`,
  which calls itself on the tail of the list (the tail's last dot, where it has one, is the list's), and uses
  `List.dropLast` where there is none.
- `parseAsked` is the same control flow over `Asks`. Per key, `keyTryAsked` reads `Q.utf8` on the value, `Q.utf8`
  on the key, `Q.importOk` on the key's bytes, `Q.atob` on the hash only where the import returned, and `Q.verify`
  only where `atob` returned; where an answer it reads is `none` it returns `none`. With an empty key list it reads
  `Q.member` alone (theorem `unsigned_asks_member_only`).
- The entry point is `parseRun`, over `ask`. It takes the header and the keys as code units, the tables with
  `Member` and `Verdict` as answers, and the MAC check's table keyed by the triple of key bytes, signature bytes and
  data bytes, and decodes nothing. Beside lists of naturals, booleans, options and pairs, its tables hold this
  node's own small inductive kinds `Member` and `Verdict` as answers.
- Of the definitions of this file that the entry point reaches, three call themselves, each on the tail of the list
  it matches: `ask`, `lastDot` and `walkAsked` (on the key list); `splitAt`, `keyTryAsked` and `parseAsked` do not
  call themselves. `walk` calls itself on the tail of the key list and `keyTry` does not call itself; the entry
  point reaches neither. The entry point also reaches definitions of Lean's core library: `List.dropLast` (from
  `splitAt`), `List.map` (from `keyTryAsked`, as from `keyTry`), the remainder on naturals (in `· % 256`), the
  equality test of naturals that `lastDot` makes against 46 (from `splitAt`), and the equality tests of naturals, of
  lists and of pairs that `ask` makes on its keys. How the core library defines them is not shown here.
  No `partial`, no `termination_by`, no `decreasing_by`.

### Parameters

Each is a parameter of both the Prop and the program, and one Not established item below.

- `member`: the cookie package's parse, called as `_cookie.parse` at line 411 (a dependency outside the tarball; `package.json` line 122 gives
  its range), read at the cookie's name by the tests of 412-414. Asked once, with the header as its key.
- `utf8`: the text encoder's `encode` (`encoder`, the module's `TextEncoder` of line 351, called at 366 for the value
  and at 378 for the key).
- `importOk`: `crypto.subtle.importKey` at 376-382, on the encoded key: true where its promise resolved.
- `atob`: the global `atob` at 369, on the hash: `none` where it raised, else its answer's code units.
- `verify`: `crypto.subtle.verify` at 370, on the key's bytes, the signature's bytes and the data's bytes.

The data decoder `decodeData` (461-467, called at 451 and 456) is no parameter: no exit and no test of this statement reads its
answer, and `Outcome.decoded` carries the text it is called with.

### The library's outcome, and the call, against the model

By what the call settled to and the calls the run recorded, never from the parameters' tables alone:

- `resolvedNull`: a promise resolved to null with no call of the data decoder.
- `resolvedEmpty`: a promise resolved to the empty string with no call of the data decoder.
- `decoded t`: a promise resolved to the value the data decoder returned, the decoder having been called once in the
  call, with the argument whose code units are t.
- `parseRaised`: a promise rejected with the very exception object the cookie package's parse raised.
- `importRaised`: a promise rejected with the very exception object, or the very rejection reason, that the key
  import gave.

From a call to the entry point's arguments: an undefined or a null `cookieHeader` is `none`, a string `some` of its
code units; the key list is the array's members in order, each by its code units, and `[]` where the options leave it
out; each table holds the recorded rows, classed as the cited lines class them: the cookie package's answer by the
`in` test and the `typeof` test of lines 412 and 414 at the cookie's name (`absent`, `text`, `other`; `raised` for a
raise); the import by whether its promise resolved; `atob` by whether it returned; the MAC check by its promise
resolving to true (`valid`), to false (`invalid`), or rejecting (`raised`).

### Thresholds and bounds

Thresholds: the header against falsy (the empty string, and one code unit); the member against the empty string (the
empty string, and one code unit); the key list against empty (no key, and one key). The domain, `inDomain`, has five
conjuncts, each with its own Not established item below: the header's length (at most 2048 code units), the
header's code units (below 65536), the count of keys (at most 8), each key's length (at most 256 code units) and
each key's code units (below 65536). No join carries a hypothesis on the input, so the domain has no theorem of its
own, and no join carries a hypothesis about a parameter.

### Constants

The constants 46 (the code point of the dot), 256 (the modulus of a `Uint8Array` store) and 65536 (one past the
largest UTF-16 code unit) were recomputed with CPython's standard library, `python3.14 -I -c "print(ord('.'), 2**8,
2**16)"`, version line `Python 3.14.8`, which printed `46 256 65536`. No table was transcribed by hand from a data
file. The Lean file holds no `example`.

## The theorems

Every theorem below is in the Lean file and closed; none rests on `decide`, `rfl` or an evaluation over a closed
constant. Four proof lines close one side fact about literals by `simp`, that two constructors of `Verdict` differ:
lines 366 and 367 (in `keyTry_keyStep`), 382 (in `keyStep_keyTry`) and 734 (in `walk_later`); none of those three
theorems is named in the theorems block of `CITATION.json`. Axioms: `propext` at most (`parseAsked_total` and `append_keys` use none). The statements, as the file holds them, under

    variable (P : Params) (Q : Asks) (header : Option (List Nat)) (keys : List (List Nat))

- `parse_iff`: the join.

```lean
theorem parse_iff (o : Outcome) : parse P header keys = o ↔ Parses P header keys o
```
- `parseAsked_sound`: the asked program is sound.

```lean
theorem parseAsked_sound (o : Outcome) (h : parseAsked Q header keys = some o) (hA : Agrees Q P) :
    parse P header keys = o
```
- `parseAsked_total`: the asked program is total on total answers.

```lean
theorem parseAsked_total : parseAsked P.asks header keys = some (parse P header keys)
```
- `ask_mem`: a helper for parseRun_sound: an answer the table gives is one of its rows.

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```
- `parseRun_sound`: the entry point is sound.

```lean
theorem parseRun_sound (member : List (List Nat × Member)) (utf8 : List (List Nat × List Nat))
    (importOk : List (List Nat × Bool)) (atob : List (List Nat × Option (List Nat)))
    (verify : List ((List Nat × List Nat × List Nat) × Verdict)) (o : Outcome)
    (h : parseRun header keys member utf8 importOk atob verify = some o)
    (hC : Covers member utf8 importOk atob verify P) : parse P header keys = o
```
- `unsigned_decodes`: with an empty key list a non-empty string member is decoded whole.

```lean
theorem unsigned_decodes (hd c : List Nat) (hne : hd ≠ []) (hm : P.member hd = Member.text c) (hc : c ≠ []) :
    parse P (some hd) [] = Outcome.decoded c
```
- `keyed_decoded_has_valid_key`: with a non-empty key list a decoded text is the value of the split under a key of the list whose import returned and whose MAC check answered true.

```lean
theorem keyed_decoded_has_valid_key (hd t : List Nat) (hk : keys ≠ [])
    (h : parse P (some hd) keys = Outcome.decoded t) :
    ∃ c k h' s, P.member hd = Member.text c ∧ k ∈ keys ∧ IsSplit c t h' ∧ P.importOk (P.utf8 k) = true ∧
      P.atob h' = some s ∧ P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 t) = Verdict.valid
```
- `first_key_accepts`: a key at the head of the list that accepts decides, whatever keys follow it.

```lean
theorem first_key_accepts (hd c k v h s : List Nat) (ks : List (List Nat)) (hne : hd ≠ [])
    (hm : P.member hd = Member.text c) (hc : c ≠ []) (hs : IsSplit c v h) (hi : P.importOk (P.utf8 k) = true)
    (ha : P.atob h = some s) (hv : P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid) :
    parse P (some hd) (k :: ks) = Outcome.decoded v
```
- `later_key_accepts`: a later key that accepts decides when every key before it was imported and its MAC check did not answer true (an older key after a rotation).

```lean
theorem later_key_accepts (hd c k v h s : List Nat) (pre ks : List (List Nat)) (hne : hd ≠ [])
    (hm : P.member hd = Member.text c) (hc : c ≠ []) (hs : IsSplit c v h) (ha : P.atob h = some s)
    (hpre : ∀ k', k' ∈ pre → P.importOk (P.utf8 k') = true ∧
      P.verify (P.utf8 k') (s.map (· % 256)) (P.utf8 v) ≠ Verdict.valid)
    (hi : P.importOk (P.utf8 k) = true)
    (hv : P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid) :
    parse P (some hd) (pre ++ k :: ks) = Outcome.decoded v
```
- `append_keys`: keys appended after a non-empty list change no outcome other than null.

```lean
theorem append_keys (more : List (List Nat)) (hk : keys ≠ []) (h : parse P header keys ≠ Outcome.resolvedNull) :
    parse P header (keys ++ more) = parse P header keys
```
- `unsigned_asks_member_only`: stretch: with an empty key list the asked program reads the cookie package parse alone.

```lean
theorem unsigned_asks_member_only (Q' : Asks) (hq : Q'.member = Q.member) :
    parseAsked Q' header [] = parseAsked Q header []
```
Helper lemmas in the file, not among the names the acceptance is read by: `lastDot_none`, `lastDot_of_not_mem`,
`lastDot_some`, `lastDot_append`, `splitAt_isSplit` (the split gives `IsSplit`), `splitAt_of_isSplit`,
`isSplit_unique` (`IsSplit c v h` holds of one pair at most), `keyTry_keyStep`, `keyStep_keyTry`, `walk_Walk`,
`Walk_walk`, `parse_Parses`, `Parses_parse`, `keyTryAsked_sound`, `walkAsked_sound`, `keyTryAsked_total`,
`walkAsked_total`, `keyTry_decoded`, `walk_decoded`, `walk_later`, `walk_append`.

## Open goals

None: every theorem listed above is closed in the Lean file, the stretch theorem included.

## Limits

- Not established: The cookie package's parse (a parameter, _cookie.parse called at line 411; the package is a dependency outside the tarball, whose range package.json gives at its line 122): which names its result holds, how it treats a name given twice, how it decodes a value, whether its result inherits a member the in test of line 412 finds, and that what it returns is an object, on which that test and the member read of line 413 do not raise: the model has no outcome for a raise there. Work that would establish it: Pin the release of the cookie package that the range at package.json line 122 resolves to, with the artefact tool, and a node for its parse, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: The text encoder (a parameter, its encode called at lines 366 and 378 on encoder, the module's TextEncoder of line 351): that encode writes the UTF-8 of the code units, a code unit of a surrogate that is not one of a pair as the bytes of U+FFFD, and that it returns for every text: the parameter's type holds no raise, so the model has no outcome for an encoder that raises at line 366, outside the try block, or at line 378, where the call would reject as it does when the import raises. Work that would establish it: The tree's M-UTF8 node carried from scalar values to UTF-16 code units with that replacement, composed in this parameter's place.
- Not established: The key import (a parameter, crypto.subtle.importKey at lines 376-382): for which byte strings the runtime's import of a raw HMAC SHA-256 key returns and for which it raises or rejects, the empty string among them; clause 7 stays, as clause 2 does, with importRaised, whether or not the pinned runtime's import raises for any byte string, because the await of line 367 stands outside the try block. Work that would establish it: A cited reading of the pinned Node.js release's import, or a drawn case set over key lengths.
- Not established: atob (a parameter, the global atob called at line 369): the runtime's forgiving base64 decode, with its rules for ASCII white space, padding and a length of one modulo four. Work that would establish it: A node for that decode over the tree's M-B64 model, composed in this parameter's place.
- Not established: The MAC check (a parameter, crypto.subtle.verify called at line 370): that it answers true exactly when the signature's bytes are the HMAC SHA-256 of the data's bytes under the key's bytes, and when it raises. Work that would establish it: An HMAC node over the tree's M-SHA256 model for this runtime's check, composed in this parameter's place; the tree's M-PY-HMAC is of another runtime.
- Not established: A MAC check that raises or rejects: the model carries that answer, Verdict.raised, and clause 9 gives it the exit an answer of false has; what the runtime's check raises on is the runtime's and unread, and the cited lines hand it a key the import returned and two byte arrays. Work that would establish it: A cited reading of the pinned Node.js release's check, or cases on a runtime whose check is replaced by one that raises.
- Not established: The data decoder decodeData (lines 461-467, called at lines 451 and 456): the model carries the text the decoder is called with and not the value it returns, and nothing here says which texts decode to an object, to null or to the empty object its handler at 464-466 returns. Work that would establish it: A node for 461-467 with myEscape at 468-487, over models of atob, decodeURIComponent and JSON.parse.
- Not established: The rows the model does not ask: the data decoder's own call of atob at 463 is recorded in the atob table, and the model does not ask it, except where the decoder's text is also the hash that the model asks atob for (a member whose value and hash are one text), where the table holds one row for the question and the model asks it. Work that would establish it: The node for the data decoder, which asks it.
- Not established: The three exits that resolve to null (clauses 1, 3 and 10) share one constructor, as the library's value does: the record tells them apart only by the calls it saw, and the theorems by their hypotheses. Work that would establish it: None in the outcome.
- Not established: Clause 2: when the cookie package's parse raises is that package's, which is not among the inputs and is unread. One way a caller can make it raise is a decode function among parseOptions that raises, which line 411 hands to that parse merged into its second argument; whether that exception leaves the parse, and so reaches clause 2, is the package's too. The clause stays, with Member.raised, because the parameter has to answer for every exception line 411 does not catch. Work that would establish it: The cookie package's node, which states when its parse raises, and cases where it can.
- Not established: A member that is present and not a string: which values the cookie package's result holds is that package's and unread, so a case reaches clause 4's first half only as the pinned package allows, where its result inherits a member that is not a string at the cookie's name, which the in test of line 412 finds, or where it stores as it is the answer of a decode function that the options merged at line 411 hand it. Work that would establish it: The cookie package's node.
- Not established: A header that is neither undefined, null nor a string, such as a number or an object: the model's input type holds an absent header or code units (a type restriction of the entry point). Work that would establish it: An input kind for it and cases.
- Not established: A key list with a hole or a member that is not a string; an options value of the key list that is not an array, or that is an instance of a subclass of Array, a proxy, or an array with a property of its own beside its elements and its length (an iterator of its own among them); and a key list that the caller changes during the call: lines 447-448 read the caller's own array's length and walk it by its own iterator at each step, across the awaits of 449 (a type restriction of the entry point, whose key list is a list of code-unit lists). Work that would establish it: Input kinds for them and cases.
- Not established: The cookie's name, its other options and parseOptions: the model does not carry them; the options and parseOptions reach the call only merged as the second argument of the cookie package's parse, and the name only in the in test and the member read of lines 412-413, for which the member parameter answers; a name that is not a string (a symbol, a number, or an object whose conversion to a property key raises at 412) is outside the statement; so is a parseOptions that is neither undefined, null nor a plain object of data properties (one with an accessor property, a proxy, a string), since the merge at 411 reads its own properties: a getter that raises there raises before that parse is called, and the model has no outcome for either raise. Work that would establish it: An input for the name and the options, and an outcome for each raise.
- Not established: A cookie object that createCookie did not build, which isCookie at 436-438 accepts by its shape. Work that would establish it: A scope clause and cases for such an object.
- Not established: The other builds: only dist/development/index.js was read line by line; lines 347-467 of dist/production/index.js (sha256 7f7edc89e660fd688dfab2bcabf29ebaf08103be4da56a8b1be1e1ec956d6ab4) are byte-identical to them; the ES module build, which the module-sync condition at package.json line 33 serves to require on a runtime that reads that condition, and the react-server builds were not read. Work that would establish it: A normalised comparison of these blocks across the shipped builds.
- Not established: Releases other than 7.18.4, among them 6.30.6 and 7.18.2. Work that would establish it: Pin each and compare the cited text.
- Not established: Signing: serialize signs with the first key alone and writes the hash with its padding taken off; nothing here says that a value it writes is accepted. Work that would establish it: A model of the signing side and a round-trip theorem with this function.
- Not established: createCookieSessionStorage, its getSession, which maps every falsy outcome of this function to an empty session, and the warning on a cookie with no key. Work that would establish it: A node for each.
- Not established: That the run observes the five parameters by putting recording functions in their place after the library is loaded, and the data decoder by a breakpoint of the runtime's inspector, which changes nothing only if the library reads each name where the run replaced it and a pause changes nothing. Work that would establish it: Recording from the runtime's own call events.
- Not established: That the run maps the key object the MAC check is handed back to the bytes it was imported from, by the identity of the object the import returned. Work that would establish it: The same recording from the runtime's own call events.
- Not established: The language's own operations on the cited lines (lastIndexOf and the two slices of lines 363-365, the falsy test of line 410, the typeof and empty tests of line 414, and the store into a Uint8Array in byteStringToUint8Array at line 386, taken modulo 256) are read as the language defines them: the model defines them itself (lastDot and splitAt, the patterns of parse, and the map of the code units modulo 256), and that it does so rightly is not established beyond the listed cases. Work that would establish it: A model of those operations of the language over UTF-16 code units with a proof that the model's functions compute them, or cases on each side of each.
- Not established: A process in which a string method the cited lines call (lastIndexOf, slice, charCodeAt), the array's iterator or the Uint8Array constructor was replaced: the model defines those operations as the language does and has no parameter for them. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: A header above 2048 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the bound the node M-ITSDANGEROUS-UNSIGN gives its text input. Work that would establish it: A run and a kernel replay with longer headers.
- Not established: A key list above 8 keys: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer lists.
- Not established: A key above 256 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer keys.
- Not established: A code unit of 65536 or above in the header: no text of the runtime holds one, and the model's Nat can; the domain refuses it. Work that would establish it: None for a text of the runtime.
- Not established: A code unit of 65536 or above in a key: no text of the runtime holds one, and the model's Nat can; the domain refuses it. Work that would establish it: None for a text of the runtime.
- Not established: A text encoder, a key import, an atob or a MAC check that gives one input two answers at two of its calls: clause 0 leaves it out, each of the model's four parameters being one function of its input, which the entry point reads from one table. Work that would establish it: A parameter for each call in its order, or a scope clause and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

The conformance fields of CITATION.json are empty and `validated_releases` is empty.
