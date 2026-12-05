# M-COOKIESIG-UNSIGN: a Lean model of cookie-signature 1.2.2 `unsign`

File: `grammar/CookieSigUnsign.lean` (module `grammar.CookieSigUnsign`, namespace `Assure.CookieSigUnsign`, no
imports: core only). Library and release: `CITATION.json` (npm `cookie-signature` 1.2.2, its registry tarball, the
cited file `package/index.js`, sha256 `6e749929d9d289d7ee635eeff67cbdf6f11c2859bc867f576b164a1fe54e6cb4`, 47
lines). Proposed row: `ROWS.json`.

## The surface

When the exported function `unsign(input, key)` of the package's one module `index.js` returns a text, when it
returns the boolean false, and what it throws otherwise: the two argument tests and their order, the cut of the
input at its last full stop, the signing of the cut text again through `sign`, the test that two byte counts are
equal, and the comparison. The source names the key argument `secret` (line 36). This node speaks of release 1.2.2
alone.

`package.json` (sha256 `c07dac3271d2ab772ac105f714c3f44bea5180a9a40bf95c2db8d6cb29bb28be`) names `index.js` as the
entry file (line 4), no dependency (line 13) and Node.js 6.6.0 or later (lines 14-16); no clause is written from it.

## The statement

A text is a JavaScript primitive string, read as the sequence of its UTF-16 code units; the full stop is the code
unit 46 and `=` is the code unit 61. Clause 0 sets the scope; the tests run in the order of the clauses. The lines
are those of `package/index.js` in the 1.2.2 tarball.

0. The statement speaks of a call `unsign(input, key)` of the function that the package's one module assigns to its
   exports under that name, in a program where each thing the code reads at the call, itself or through the
   `String.prototype` methods it calls, is as the package's module or Node.js defined it, replaced neither before the
   module was loaded nor since. These are `exports.sign`; `crypto.createHmac` and `crypto.timingSafeEqual`, with the
   `update` of the object `createHmac` returns and the `digest` of what `update` returns; the globals `Buffer` and
   `TypeError`, with `Buffer.from` and the `length` its results inherit; the `String.prototype` methods `lastIndexOf`,
   `slice` and `replace`; and what `replace` reads of the regular expression of the strip
   (`RegExp.prototype[Symbol.replace]`, `exec` and the flag properties). What the HMAC chain, `Buffer.from` and
   `crypto.timingSafeEqual` read inside Node.js is not in this list: it is part of what each is taken to answer. A
   recording function that stands in the place of one of the things listed, calls it with the receiver and the
   arguments it was given and hands back what it returned or threw, is no replacement in this sense. The first
   argument is of any kind. The key argument is absent (null or undefined, which an argument not passed is) or present
   (any other value; an object for which the language lets `null ==` hold although it is neither null nor undefined is
   outside the statement), and the package's own code tests nothing else about it. The call of `exports.sign` is read
   as the body of `sign`: its own two argument tests cannot fail there, since the cut text is a text and the key
   argument has passed the same test. What the HMAC chain `crypto.createHmac('sha256',
   key).update(text).digest('base64')` answers for a present key and a text (a digest text, or a throw), the bytes
   `Buffer.from` returns for a text, and what `crypto.timingSafeEqual` answers for two byte sequences of equal count
   (true or false) are taken as given. `Buffer.from` gives one text one answer at both of its calls. Each sentence of
   this clause that says something is so of the call, of the process the call is made in, or of an answer the call is
   given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which
   each is so, and says nothing of any other call. (5, 16-24 and 36-47.)
1. When `typeof input` is not `'string'`, `unsign` throws a `TypeError` with the message "Signed cookie string must
   be provided." and the key argument is not read. (37.)
2. Otherwise, when the key argument is null or undefined, `unsign` throws a `TypeError` with the message "Secret
   key must be provided.", and none of the HMAC chain, `Buffer.from` and `crypto.timingSafeEqual` has been called.
   (38.)
3. Otherwise the cut text is `input.slice(0, input.lastIndexOf('.'))`: the code units of the input before its last
   full stop, or, when the input holds no full stop, the input without its last code unit, which for the empty
   input is the empty text. (39.)
4. `crypto.createHmac` is then called once with the text `sha256` and the key argument as received, then, where it
   returned, `update` once on the object it returned with the cut text and no second argument, then, where that
   returned, `digest` once on what `update` returned with the text `base64`, and a throw from any of the three
   leaves `unsign` as that throw. (40 and 19-22.)
5. When the chain returns a digest text, the expected text is the cut text, then one full stop, then the digest
   text without its whole trailing run of `=`, no other code unit of it being removed or changed. (40 and 19-23.)
6. `Buffer.from` is called on the expected text and then on the input, and when the two results hold different
   counts of bytes `unsign` returns the boolean false and `crypto.timingSafeEqual` is not called. (41-46.)
7. Otherwise `crypto.timingSafeEqual` is called with the expected text's bytes first and the input's bytes second,
   and when it answers false `unsign` returns the boolean false. (43-46.)
8. Otherwise `unsign` returns the cut text, which may be the empty text. (43-46.)

In CITATION.json each clause's text is the sentence alone; its lines are the citations, one entry per range.

### Where the statement differs from the draft it was written from

The draft was checked against the bytes of `package/index.js` and agrees with them; no clause was moved to Not
established and none was split. The changes are these:

- Clause 2: the draft named the message by its line; the clause now quotes it as written at line 38, `Secret key
  must be provided.`, the same text `sign` throws at line 18.
- Clauses 0 to 8: the line numbers in brackets after each draft sentence are out of the clause texts in
  CITATION.json and ROWS.json and stand in the citations.
- The Not established items: each holds the words of the draft's item, with these words added: in the item on the
  HMAC chain, the parameter's name `mac`; in the item on what the chain throws, the bracket naming `Mac.threw` and
  `Outcome.macThrew`; in the item on `Buffer.from`, the bracket naming `hinj`; in the item on the first argument's
  kinds, the name `InputArg.notText`; and in the three items of the domain, the brackets saying which conjunct each
  is (the domain's first, second and third).
- Two changes of form: the lead-in to the statement gains one sentence saying which file the lines are of, and
  CITATION.json writes each Not established item with a capital first letter where it begins with a letter.

Readings of the bytes that the clauses rest on: the cut at line 39 is `input.slice(0, input.lastIndexOf('.'))`, so
an input with no full stop gives `slice(0, -1)`, the input without its last code unit (clause 3); the strip at line
23 is `.replace(/\=+$/, '')`, a regular expression with no flag, so `$` is the end of the text alone and the whole
trailing run of `=` goes (clause 5); the test at line 44 is `expectedBuffer.length === inputBuffer.length`, joined to
the comparison at line 45 by `&&`, so the comparison is not called on unequal counts (clause 6); the conditional at
line 46 returns `tentativeValue`, the cut text, or `false` (clauses 7 and 8).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 1-47 of the pinned 1.2.2 archive, which is the whole file.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `unsign(input, key)` of the function that the package's one module assigns to its exports under that name," | condition, explicit, its process condition included | index.js 36-47 name the function |
| 2 | "These are `exports.sign`; `crypto.createHmac` and `crypto.timingSafeEqual`," | shown, the list is whole, for what the file's lines read, by a read of every line of the file that is code | index.js 5-5, 16-24, 36-47 |
| 2, its last item | "and what `replace` reads of the regular expression of the strip" | condition, the runtime's own |  |
| 3 | "What the HMAC chain, `Buffer.from` and `crypto.timingSafeEqual` read inside Node.js is not in this list:" | treatment |  |
| 4 | "A recording function that stands in the place of one of the things listed," | definition |  |
| 5 | "The first argument is of any kind." | condition, it leaves no call out |  |
| 6, first half | "The key argument is absent (null or undefined, which an argument not passed is) or present" | condition, explicit in its exclusion |  |
| 6, second half | "and the package's own code tests nothing else about it." | shown | index.js 16-24, 36-47 |
| 7, first half | "The call of `exports.sign` is read as the body of `sign`:" | treatment |  |
| 7, second half | "its own two argument tests cannot fail there, since the cut text is a text and the key argument has passed the same test." | shown | index.js 16-24, 36-47 |
| 8 | "What the HMAC chain `crypto.createHmac('sha256', key).update(text).digest('base64')` answers for a present key and a text" | treatment |  |
| 8, its brackets | "(a digest text, or a throw), the bytes `Buffer.from` returns for a text," | condition, what each answer is: a digest text or a throw; bytes; true or false |  |
| 9 | "`Buffer.from` gives one text one answer at both of its calls." | condition |  |
| 10 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types as the signatures give them: a text is `List Nat` (its UTF-16 code units), bytes are `List UInt8`, a present
  key is a `Nat` the case chooses. `InputArg` (`text units`, `notText`), `KeyArg` (`absent`, `present index`), `Mac`
  (`digest text`, `threw`) and `Outcome` (`inputTypeError`, `keyTypeError`, `macThrew`, `refused`, `returned value`),
  each deriving `Repr` and `DecidableEq`. No `String` appears in the model.
- Parameters, `Params`: `mac` (the HMAC chain of lines 19-22 for a present key's index and a text, a digest text or
  a throw), `bytes` (`Buffer.from` on a text) and `equal` (`crypto.timingSafeEqual` on two byte sequences of equal
  count). Each is one Not established item below. No theorem assumes a property of a parameter silently: the two
  halves of the comparison's correctness are hypotheses `heq` and `hrefl`, and the conversion's injectivity at the
  input is the hypothesis `hinj`.
- Clauses 3 and 5 as relations: `IsCut units v` and `IsStripped d s`, each with the body the Lean file gives it.
- The cut and the strip as list work, each one pass by structural recursion: `beforeLastDot` (the prefix before
  the last 46, `none` where the list holds none: the answer for the tail decides, and the head is looked at only
  where the tail holds no 46), `cut` (a match on `beforeLastDot`, with `List.dropLast` of the input on `none`), and
  `strip` (the answer for the tail decides; only where it is empty, the tail being all 61s, is the head looked at).
  `cut_iff` rests on four facts about `beforeLastDot` (`beforeLastDot_none_not_mem`, `beforeLastDot_not_mem`,
  `beforeLastDot_some`, `beforeLastDot_append`); `strip_iff` on `strip_decomp`, `strip_no_trail`, `strip_snoc`,
  `strip_replicate` and `strip_self`. The one-pass `cut_iff` closed, so no membership test at each step is used.
- The Prop, `Unsigns P input key : Outcome → Prop`, an inductive family with the outcome as its index and one
  constructor for each exit, each with its clause numbers in its doc comment: `notText` (clause 1), `keyAbsent`
  (clauses 1-2), `chainThrew` (1-4), `countDiffers` (1-6), `compareFalse` (1-7) and `accepted` (1-8). Each carries
  its exit's own test and the passing of every earlier test: the kind of the first argument, the kind of the key,
  the cut by `IsCut`, the chain's answer for the key's index and the cut text, the strip by `IsStripped`, the
  expected text `v ++ 46 :: s`, the two byte counts, and the comparison with the expected text's bytes first. The
  two exits that return the boolean false are two constructors with the one outcome `refused`.
- The program, `unsign`, written from lines 37-46 in their order with lines 19-23 of `sign` in the place of the call
  of `exports.sign` at line 40: the kind of the first argument, the kind of the key, `cut`, the chain, `strip` and
  the joining (`cut units ++ 46 :: strip d`), the two `Buffer.from` answers, the count test, then the comparison,
  written as a nested conditional so that the comparison is read only on equal counts, as the `&&` at line 44 gives
  it.
- The double quote appears nowhere in the Lean file; the model needs no quote character.

## The interface for the conformance run

- `unsignAsked Q input key : Option Outcome` follows `unsign`'s control flow and reads the same parameters in the
  same order: nothing for an input that is not a text and nothing for an absent key; then `Q.mac k (cut units)`;
  after a digest text, `Q.bytes` on the expected text and then `Q.bytes` on the input, both before the count test;
  then `Q.equal` on the two byte sequences, the expected text's first, only where the two counts are equal. Where a
  parameter it reads gives `none`, it returns `none`. Where the expected text is the input itself the two reads of
  `Q.bytes` are one question, and a table holds it as one row.
- `ask` (the first row whose key equals the question; no row, `none`; no default), `unsignRun` and `Covers` are
  defined in the Lean file with the signatures and bodies it gives them; `ask_mem` is the lookup lemma for
  `unsignRun_sound`.
- The entry point `unsignRun` takes `InputArg`, `KeyArg` and the `Mac` answers of its first table as they stand, and
  bytes as `List UInt8`; it decodes nothing. Its argument types go beyond plain data (lists of naturals, naturals,
  booleans, options, pairs and lists of them) in that three of them are the node's own small inductive kinds, each
  plain data under another name: `InputArg` an option of a list of naturals, `KeyArg` an option of a natural, `Mac`
  an option of a list of naturals.
- Every definition the entry point reaches is by structural recursion or is not recursive: `unsignRun`, `unsignAsked`
  and `cut`, which are not recursive; `ask`, `beforeLastDot` and `strip`, each by structural recursion on the tail of
  its list argument; and core's `List.dropLast`, `List.length`, list append (`++`) and the decidable equality of
  naturals, of bytes, of lists and of pairs; none uses `partial`, `termination_by` or `decreasing_by`.

### The library's observed outcome and its constructor

By what is thrown or returned, never by a constructor alone:

- `inputTypeError`: a thrown value whose constructor is exactly `TypeError` and whose message is exactly "Signed
  cookie string must be provided." (line 37).
- `keyTypeError`: a thrown value whose constructor is exactly `TypeError` and whose message is exactly "Secret key
  must be provided." (line 38), thrown with no recorded function called.
- `macThrew`: the very value the recorded chain (`crypto.createHmac`, the `update` of what it returned, or the
  `digest` of what that returned) threw, leaving `unsign` unchanged, whatever its constructor and message. Node.js's
  own refusal of a key may also be a `TypeError`, so the two are told apart by the call the throw came from, which
  the run records.
- `refused`: the returned boolean false, from clause 6 or from clause 7, which the run tells apart only by whether the
  comparison was recorded as called.
- `returned v`: a returned primitive string whose code units are v, the empty string included, which is
  `returned []` and never `refused`.

An observation that is none of these (a thrown value that is neither of the two `TypeError`s nor the value the
recorded chain threw; a returned value that is neither the boolean false nor a primitive string) has no
constructor: the run reports the case as it was observed and forces it into none.

## The domain

`inDomain input key`, defined in the Lean file with its doc comment and named as `theorems.domain` in CITATION.json:
a text is at most 4096 code units, each below 65536; a present key's index is below 256; an input that is not a text
and an absent key are not bounded. It reads the input alone. The join carries no hypothesis on the input, so no
theorem from the domain is owed. Its three conjuncts have their three Not established items below. Thresholds of the
surface inside the bounds: the two byte counts equal, the input one byte short and one byte long; a full stop present
and absent; the comparison true and false. The length of the digest text's trailing run of `=` is a threshold of
clause 5 that a chain which is what its name says never straddles (the item on the digest text's shape).

## Constants and the tool that recomputed them

The code units 46 (the full stop) and 61 (`=`), the bound 65536 (two to the sixteenth) and the fact that the full
stop is one UTF-16 code unit were recomputed with CPython's standard library (`ord`, `str.encode` with
`utf-16-le`, integer power), under the interpreter whose version line is `Python 3.14.8`. 46 and 61 are the code
units of the two characters the cited file writes, the full stop in quotes at lines 19 and 39 and `=` inside the
regular expression of line 23; the file writes neither number, and it holds no literal for the bound. No table is
transcribed by hand from a data file; the model holds no digest and no example value.

## Theorems (each over every input and parameters it names; axioms at most propext and Quot.sound)

In the file, `variable (P : Params) (Q : Asks) (input : InputArg) (key : KeyArg)` stands before the join, so each
theorem after it takes those of the four it mentions as explicit arguments, in that order, before its own.

```lean
theorem cut_iff (units v : List Nat) : cut units = v ↔ IsCut units v

theorem strip_iff (d s : List Nat) : strip d = s ↔ IsStripped d s

theorem unsign_iff (P : Params) (input : InputArg) (key : KeyArg) (o : Outcome) :
    unsign P input key = o ↔ Unsigns P input key o

theorem unsignAsked_sound (P : Params) (Q : Asks) (input : InputArg) (key : KeyArg) (o : Outcome)
    (h : unsignAsked Q input key = some o) (hA : Agrees Q P) : unsign P input key = o

theorem unsignAsked_total (P : Params) (input : InputArg) (key : KeyArg) :
    unsignAsked P.asks input key = some (unsign P input key)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem unsignRun_sound (P : Params) (input : InputArg) (key : KeyArg) (mac : List ((Nat × List Nat) × Mac))
    (bytes : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) (o : Outcome)
    (h : unsignRun input key mac bytes equal = some o) (hC : Covers mac bytes equal P) :
    unsign P input key = o

theorem returned_is_cut (P : Params) (input : InputArg) (key : KeyArg) (v : List Nat)
    (h : unsign P input key = Outcome.returned v) :
    ∃ units, input = InputArg.text units ∧ IsCut units v

theorem count_mismatch_refused (Q : Asks) (units v d s : List Nat) (k : Nat) (e b : List UInt8)
    (hv : IsCut units v) (hm : Q.mac k v = some (Mac.digest d)) (hs : IsStripped d s)
    (he : Q.bytes (v ++ 46 :: s) = some e) (hb : Q.bytes units = some b) (hne : e.length ≠ b.length) :
    unsignAsked { Q with equal := fun _ _ => none } (InputArg.text units) (KeyArg.present k)
      = some Outcome.refused

theorem accepted_bytes_signed (P : Params) (key : KeyArg) (units v : List Nat)
    (heq : ∀ x y, x.length = y.length → P.equal x y = true → x = y)
    (h : unsign P (InputArg.text units) key = Outcome.returned v) :
    ∃ k d s, key = KeyArg.present k ∧ P.mac k v = Mac.digest d ∧ IsStripped d s ∧
      P.bytes (v ++ 46 :: s) = P.bytes units

theorem accepted_is_signed (P : Params) (key : KeyArg) (units v : List Nat)
    (hinj : ∀ t, P.bytes t = P.bytes units → t = units)
    (heq : ∀ x y, x.length = y.length → P.equal x y = true → x = y)
    (h : unsign P (InputArg.text units) key = Outcome.returned v) :
    ∃ k d s, key = KeyArg.present k ∧ P.mac k v = Mac.digest d ∧ IsStripped d s ∧ units = v ++ 46 :: s

theorem signed_is_accepted (P : Params) (v d s : List Nat) (k : Nat) (hm : P.mac k v = Mac.digest d)
    (hs : IsStripped d s) (hdot : 46 ∉ s) (hrefl : ∀ x, P.equal x x = true) :
    unsign P (InputArg.text (v ++ 46 :: s)) (KeyArg.present k) = Outcome.returned v
```

The helper lemmas beside them (`beforeLastDot_none_not_mem`, `beforeLastDot_not_mem`, `beforeLastDot_some`,
`beforeLastDot_append`, `strip_decomp`, `strip_no_trail`, `strip_snoc`, `strip_replicate`, `strip_self`) serve
`cut_iff` and `strip_iff`. Every theorem listed above closed, the stretch theorem `signed_is_accepted` included;
no open goal remains. `count_mismatch_refused` is the claim that the comparison is not asked when the counts
differ: it holds with a comparison that answers nothing. In CITATION.json `theorems` lists the prop, the function,
the join, the domain and the five names of the run's interface; the other theorem names are the ones above.

## Not established

Each item is also in CITATION.json, as `what` and `work`, each there with its first letter a capital where the item
begins with a letter.

- Not established: the HMAC chain: that it computes HMAC-SHA256 of the text's bytes under the key and writes the 32
  bytes of the result in padded base64, which encoding `update` gives a text passed with no encoding argument (a
  text that holds a lone surrogate included) and whether a process-wide setting of the release can change it, and
  which values it takes as a key; the model's one parameter `mac` stands for the three calls as clause 4 writes them
  and carries neither the text `sha256` nor the text `base64`, which no theorem reads and only the run's record of
  the calls' arguments shows. Work that would establish it: an HMAC node over the tree's SHA-256 model, with the
  tree's base64 model and a node for the text encoding, composed with this one by a theorem that puts their
  function in this parameter's place, the two texts then being that function's algorithm and encoding; the key
  kinds read from a pinned Node.js release.
- Not established: what the chain throws: the model says that the throw leaves `unsign` (`Mac.threw`,
  `Outcome.macThrew`) and carries neither its constructor nor its message, which are Node.js's and may be a
  `TypeError` like the function's own two. Work that would establish it: an answer shape for each refusal, read from
  a pinned Node.js release, and cases for each kind of key.
- Not established: `Buffer.from`: that it returns the UTF-8 bytes of a text, and what it returns for a text that
  holds a lone surrogate, which the cut of clause 3 makes from a well-formed input that holds no full stop and ends
  in a surrogate pair; if it returns the UTF-8 bytes of a well-formed text and writes a lone surrogate as the three
  UTF-8 bytes of the code point 65533, then among JavaScript texts no other text has the bytes of an input that is
  well-formed UTF-16 and holds no code unit 65533, and another text has the bytes of an input that holds a lone
  surrogate or the code unit 65533; the first hypothesis of `accepted_is_signed` (`hinj`) ranges over every list of
  naturals, a list that is no JavaScript text included, of which `Buffer.from` says nothing, so on that condition
  it holds for an input of the first kind exactly where the model's `bytes` gives no such list the input's bytes,
  and it fails for an input of the second kind, of which `accepted_is_signed` says nothing and
  `accepted_bytes_signed` still speaks. Work that would establish it: a node for the conversion over the tree's
  UTF-8 model, with its rule for a lone surrogate and for a natural of 65536 or more stated; the first hypothesis of
  `accepted_is_signed` is then a theorem for exactly the inputs it holds on.
- Not established: `crypto.timingSafeEqual`: that it answers true exactly when the two sequences are equal, of which
  `accepted_bytes_signed` and `accepted_is_signed` assume one half (true only on equal sequences, `heq`) and
  `signed_is_accepted` the other (true on a sequence and itself, `hrefl`), and anything about the time it takes,
  which is no returned value. Work that would establish it: a cited reading of the comparison in a pinned Node.js
  release, or a premise on that release with a drawn case set.
- Not established: a throw from `Buffer.from` or from `crypto.timingSafeEqual`: the types of the two parameters hold
  none, and no input in the domain is known to make either throw. Work that would establish it: an answer shape and
  a clause for each, if a pinned release shows one.
- Not established: the key argument: the model does not look inside a key; a present key is an index the case
  chooses, which only names it in the chain's table, so the statement says nothing of a key's kind or of two keys
  that are equal as values. Work that would establish it: a kind for the key argument, carrying its bytes where it
  has them, with the chain's reading of each kind.
- Not established: an object for which the language lets `null ==` hold although it is neither null nor undefined:
  clause 0 puts it outside the statement, since the test at line 38 holds of it and the function throws there for
  a value that is neither null nor undefined. Work that would establish it: the absent kind stated by the test
  itself, and a case where a release offers such an object.
- Not established: the first argument's kinds other than a text: one input kind, `InputArg.notText`, stands for all
  of them, as the test at line 37 tells none apart. Work that would establish it: cases over the kinds; the statement
  needs no more.
- Not established: the digest text's shape: a 32-byte digest in padded base64 is 44 characters ending in one `=`, so
  if the chain is what its name says no recorded case reaches the strip on a run of another length, a digest text
  that holds a full stop, or `signed_is_accepted` with its hypothesis `hdot` false. Work that would establish it:
  the HMAC node and the tree's base64 model named in the item on the HMAC chain, by which every digest text is 43
  characters of the base64 alphabet and one `=`, so that a run of another length and a full stop cannot arise;
  recording alone does not close it, and the theorems speak of every digest text.
- Not established: the engine: `typeof`, the loose equality with null, `if` and `throw` with a `TypeError` built
  from a message, `lastIndexOf` and `slice` with a negative end on a primitive string, the joining of texts,
  `replace` with the regular expression of the strip, the `length` of a `Buffer.from` result, the strict equality of
  two counts, the `&&` that leaves its right side uncalled, the conditional that returns one of two values, and the
  order in which the statements, the declarations and the calls of a chain run, with a throw inside a call leaving
  the function that made the call (the cited lines hold no `try`), are read as the language's definition gives
  them; the definition is not among the inputs, so every clause is the package's text read through it, and these in
  particular are a reading of that definition and not of the package's text: that a text is the sequence of its
  UTF-16 code units, that a first argument which passes the test of clause 1 is a text, that what clauses 1 and 2
  throw is a `TypeError` whose message is the text written, the two kinds of key argument in clause 0 and that the
  two tests of `sign` cannot fail there, the part of clause 3 after its colon, the order of the clauses and of the
  calls in clauses 4 and 6 and that a throw from the chain leaves `unsign`, the joining and the strip of clause 5,
  the count test of clause 6 with the comparison left uncalled, and which of the two values clauses 6 to 8 return.
  Work that would establish it: a cited reading of the definition for each; the cases listed for clauses 1 to 8
  show the run's release on those cases.
- Not established: release 1.0.7 and every release other than 1.2.2: the acceptance at 1.0.7 is a different
  statement. Work that would establish it: a node of its own for 1.0.7, not in the tree at this base; for any other
  release, a pin and a comparison of its `index.js`.
- Not established: `sign` called by itself, with its own two `TypeError`s. Work that would establish it: a node of
  its own, not in the tree at this base.
- Not established: a program in which something the code reads at the call was replaced, before the module is
  loaded or after, other than by a recording function as clause 0 describes one: `exports.sign`;
  `crypto.createHmac` or `crypto.timingSafeEqual`, the `update` of the object `createHmac` returns or the `digest`
  of what `update` returns; the global `Buffer` or `TypeError`, `Buffer.from` or the `length` its results inherit;
  a `String.prototype` method the code calls (`lastIndexOf`, `slice`, `replace`); or what `replace` reads of the
  regular expression (`RegExp.prototype[Symbol.replace]`, `exec`, the flag properties): the code reads each of them
  at the call. Work that would establish it: a scope clause and cases.
- Not established: the Node.js release: none is among the inputs; the clauses are written from the package's own
  text, read as the language's definition gives its operators, statements and built-in methods (the engine item),
  and every parameter's answers are those of the one release the run is made on, which the run records by its own
  version line; a release older than the range `package.json` declares may lack a function the code calls. Work
  that would establish it: the run's release pinned by the digest of its publisher's file and named in the
  record's toolchain line, and a run for each release line in the declared range.
- Not established: what callers do around the call: a prefix they take off, URL decoding, a list of keys tried in
  turn, each of which belongs to the calling package. Work that would establish it: a node for each calling
  package's use of `unsign`, at that package's pinned release.
- Not established: that the cases are observed with recording functions in the place of `exports.sign`, of
  `crypto.createHmac` (with the `update` of the object it returns and the `digest` of what `update` returns), of
  `Buffer.from` and of `crypto.timingSafeEqual`: the function reads each of the four at the call, so a recorder sees
  every call the function makes, but that a call passed through a recorder answers and throws as the call without
  it is not shown. Work that would establish it: recording from the engine's own call events.
- Not established: calls of the recorded `Buffer.from` that the package does not make: Node.js's own code may reach
  the recorder, as a `createHmac` that turns a text key into bytes through `Buffer.from` would; the run tells such a
  call from the package's two by the recorded call that was running when it was made, not by the call site, lists
  it in the record and keeps it as no row. Work that would establish it: recording from the engine's own call
  events.
- Not established: a text above 4096 code units (the domain's first conjunct): the theorems hold at every length
  and the package's code sets no limit on a text's length; the bound is where agreement with the library is
  claimed, and the reason for 4096 is that the package's `package.json` describes it as signing cookies (line 5) and
  RFC 6265 (section 6.1) says a general-use user agent should provide at least 4096 bytes for each cookie, counted as
  the sum of the lengths of its name, value and attributes, so every signed value whose UTF-8 bytes fit a cookie of
  that size is inside the bound, a text having no more code units than UTF-8 bytes; above it lie texts so long that
  the engine cannot build the expected text or its bytes, for which the joining or `Buffer.from` throws before the
  count test, an exit the model does not have. Work that would establish it: a run and a kernel replay at larger
  sizes, and an outcome for the engine's limit on a text's length.
- Not established: a list holding a natural of 65536 or more (the domain's second conjunct): it is the code units of
  no JavaScript text and no call can be given it; the model's text type is wider than the texts. Work that would
  establish it: a type of code units below 65536, which removes the conjunct.
- Not established: a key index of 256 or more (the domain's third conjunct): the index only names a key in a case's
  table and no theorem reads its size; a case list needs one name for each key it uses, and 256 are more than the
  conformance classes call for. Work that would establish it: a longer case list, if one names more keys.
- Not established: A `Buffer.from` that gives one text two answers at its two calls: clause 0 leaves it out, the
  model's parameter being one function of the text, which the entry point reads from one table. Work that would
  establish it: A parameter for each of the two calls, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

The conformance fields of CITATION.json are empty and `validated_releases` is empty: the case list and the run's
record are later commits.
