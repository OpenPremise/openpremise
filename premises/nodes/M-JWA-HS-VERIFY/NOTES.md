# M-JWA-HS-VERIFY: a Lean model of the HMAC verifier of jwa

File: `grammar/JwaHsVerify.lean` (module `grammar.JwaHsVerify`, namespace `Assure.JwaHsVerify`, no imports: core
only). Library and releases: `CITATION.json` (npm `jwa` 2.0.1 and 1.4.2, each its own registry tarball, the cited
file `package/index.js` inside it). Proposed rows: `ROWS.json`.

Surface: what `verify(thing, signature, key)` returns and what it throws, where `verify` is the function that the
HMAC verifier factory `createHmacVerifier(bits)` returns, which is the `verify` property of the object the package's
exported function `jwa(algorithm)` returns for a name of its HS family. The two releases' `package/index.js` differ in
one line, the name pattern of the exported function (line 256: at 1.4.2 the pattern ends with the `i` flag; at 2.0.1 it has no flag), which no clause cites; every
cited range was compared byte for byte between the two files and is the same text, so both releases carry the same
line ranges, each with its own file sha256.

Words. Bytes are a value for which `Buffer.isBuffer` answers true (a Node.js `Buffer`); a text is a primitive string,
read as its UTF-16 code units. The source names the third parameter `secret` and its check `checkIsSecretKey`; these
notes say the key and the key check. The template is `MSG_INVALID_SECRET`, set at line 7 to `secret must be a string or buffer`; the
appended text is what line 14 appends to `MSG_INVALID_SECRET`, `or a KeyObject` (line 13 appends to another
template, `MSG_INVALID_VERIFIER_KEY`, set at line 8, which no clause cites); the compared literal is the text of line 80, `secret`.

## The statement

Clause 0 sets the scope; the others are in the order the source runs them. Each clause ends with its ranges in
`package/index.js`, the same at 2.0.1 and at 1.4.2.

0. The statement speaks of a call `verify(thing, signature, key)` of the function that `createHmacVerifier(bits)` returns, where `key` stands for the third parameter, which the source names `secret`, and `bits` is one of the texts `256`, `384` and `512`. Two facts of the environment are fixed when the file is loaded: whether `typeof crypto.createPublicKey` is `'function'`, which is the key-object flag and an input of the statement, and that the `crypto` module has a property named `timingSafeEqual`, which the statement assumes. `thing` is bytes (a value for which `Buffer.isBuffer` is true), a text (a primitive string, read as its UTF-16 code units) or any other value. `signature` is a text. The key is of one of five kinds, told apart in this order: bytes; a text; a value that is neither and whose `typeof` is not `'object'`; null; or another object, of which two facts are read, whether its `type` property is strictly equal to the text `secret`, and whether the `typeof` of its `export` property is `'function'`. Which kind a value is, is what `Buffer.isBuffer` and `typeof` answer for it, and the statement takes it that `Buffer.isBuffer` returns for the key and for `thing` and that each of the two property reads of another object returns. What `JSON.stringify` returns, a text or the value undefined, or throws, what the HMAC chain returns or throws, the bytes `Buffer.from` builds for a text and what `crypto.timingSafeEqual` returns are taken as given, as is that `util.format` returns a template that holds no percent sign unchanged. No cited line holds a `try` statement, so whatever one of these calls throws leaves `verify`. `Buffer.from` gives one text one answer at both of its calls. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (2.0.1 and 1.4.2: 152-157, 11-11, 138-138, 1-4.)

1. `verify` first builds the HMAC signer for `bits` and calls it with `thing` and the key, and the signer first runs the key check `checkIsSecretKey`, which a key that is bytes or a text passes whatever its content and whatever the flag. (2.0.1 and 1.4.2: 154-154, 127-129, 63-70.)

2. For a key of any other kind with the flag false, the key check throws a `TypeError` whose message is the template as first set, `secret must be a string or buffer`, to which nothing is appended while the flag is false, whatever `thing` and `signature` are. (2.0.1 and 1.4.2: 72-74, 7-7, 11-15, 111-115.)

3. With the flag true, a key that is neither bytes nor a text and whose `typeof` is not `'object'` makes the key check throw a `TypeError` whose message is the template `secret must be a string or buffer` with the text `or a KeyObject` appended directly after it, an append made once when the file is loaded and only when the flag is true. (2.0.1 and 1.4.2: 76-78, 7-7, 11-15, 111-115.)

4. With the flag true, a null key passes the `typeof` test, and the read of its `type` property then throws the engine's own `TypeError`, whose message is not in the release file. (2.0.1 and 1.4.2: 76-76, 80-80.)

5. With the flag true, another object whose `type` property is not strictly equal to the text `secret` makes the key check throw the `TypeError` of clause 3. (2.0.1 and 1.4.2: 80-82, 7-7, 11-15, 111-115.)

6. With the flag true, another object whose `type` is strictly equal to the text `secret` makes the key check throw the `TypeError` of clause 3 when the `typeof` of its `export` property is not `'function'`, and passes the key check otherwise. (2.0.1 and 1.4.2: 84-87, 7-7, 11-15, 111-115.)

7. After the key check has passed, `thing` is kept as it is when it is bytes or a text, and is otherwise replaced by what `JSON.stringify` returns for it. (2.0.1 and 1.4.2: 130-130, 117-125.)

8. When `JSON.stringify` throws, what it threw leaves `verify` and the HMAC chain is not called. (2.0.1 and 1.4.2: 123-123, 130-130.)

9. The HMAC chain is then called as `crypto.createHmac('sha' + bits, secret)` with the key exactly as given, then `update` with the value of clause 7, the value undefined included, then `digest('base64')`, in that order, and what the first of the three to throw throws leaves `verify` with the later ones not called. (2.0.1 and 1.4.2: 131-132.)

10. When the chain returns a text, the computed text is that text with every code unit 61 (`=`) removed, then every code unit 43 (`+`) replaced by 45 (`-`), then every code unit 47 (`/`) replaced by 95 (`_`), every other code unit kept and the order unchanged. (2.0.1 and 1.4.2: 133-133, 89-94.)

11. `verify` then builds `Buffer.from(signature)` and after it `Buffer.from` of the computed text, each with no encoding argument, and returns false without calling `crypto.timingSafeEqual` when the byte counts of the two differ. (2.0.1 and 1.4.2: 155-155, 138-141.)

12. When the two byte counts are equal, `verify` returns what `crypto.timingSafeEqual` returns for the two byte sequences, the signature's first. (2.0.1 and 1.4.2: 143-143, 155-155.)

### How the clauses word the source

- Every clause's text holds no line number; the line numbers are its citations. Each clause quotes the source's own
  words for the template, the appended text and the compared literal: the template `secret must be a string or buffer`
  (clauses 2 and 3), the appended text `or a KeyObject` (clause 3, appended with no space between, as line 14 writes
  it) and the literal `secret` (clauses 0, 5 and 6).
- Clause 0 says that the source names the third parameter `secret`; clause 1 names the key check `checkIsSecretKey`;
  clause 9 writes the chain's first call with the source's own argument name, `crypto.createHmac('sha' + bits, secret)`.
- Clause 6 names the test it follows, "whose `type` is strictly equal to the text `secret`", in place of pointing back
  at the test of clause 5 by its number; the meaning is the same.
- Three clauses spell out what a reader of the cited lines alone might pass over. Clause 0 says that a text is "read
  as its UTF-16 code units", as the paragraph Words above says; no cited line states it. Clause 2 says that the
  template is the one "to which nothing is appended while the flag is false", and clause 3 that the append is "an
  append made once when the file is loaded and only when the flag is true": these two put into words what lines 11-15
  do.
- Each clause was read against the cited bytes of both releases and agrees with them.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 1-160 of the pinned 2.0.1 archive; the lines given are that release's, and for each of them the node's citations give the like range of 1.4.2, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `verify(thing, signature, key)` of the function that `createHmacVerifier(bits)` returns," | condition, explicit | index.js 152-157 name the function |
| 1, a phrase | "where `key` stands for the third parameter, which the source names `secret`," | definition, the source's name for it is shown by index.js 152-157 |  |
| 1, last part | "and `bits` is one of the texts `256`, `384` and `512`." | condition, what the call is handed |  |
| 2, first part | "Two facts of the environment are fixed when the file is loaded:" | shown | index.js 11-11, 138-138 |
| 2, second part | "whether `typeof crypto.createPublicKey` is `'function'`, which is the key-object flag and an input of the statement," | treatment, an input of the statement |  |
| 2, third part | "and that the `crypto` module has a property named `timingSafeEqual`, which the statement assumes." | condition, explicit, the process |  |
| 3 | "`thing` is bytes (a value for which `Buffer.isBuffer` is true), a text" | condition, what the call is handed; it leaves no call out; its brackets say what bytes and a text are |  |
| 4 | "`signature` is a text." | condition, what the call is handed |  |
| 5, first part | "The key is of one of five kinds, told apart in this order:" | condition, what the call is handed; it leaves no call out; the order of the tests is shown by index.js 63-70, 72-74, 76-78, 80-82, 84-87 |  |
| 5, second part | "or another object, of which two facts are read," | shown | index.js 80-82, 84-87 |
| 6, first half | "Which kind a value is, is what `Buffer.isBuffer` and `typeof` answer for it," | definition |  |
| 6, second half | "and the statement takes it that `Buffer.isBuffer` returns for the key and for `thing`" | condition, explicit: each of them returns |  |
| 7 | "What `JSON.stringify` returns, a text or the value undefined, or throws," | treatment, taken as given; that what it returns is a text or the value undefined is a condition, what an answer is |  |
| 7, last part | "as is that `util.format` returns a template that holds no percent sign unchanged." | condition, what an answer is; the runtime's own |  |
| 8, first half | "No cited line holds a `try` statement," | shown, by a read of every cited line | index.js 1-4, 7-7, 11-15, 63-70, 72-74, 76-78, 80-82, 84-87, 89-94, 111-115, 117-125, 127-129, 130-130, 131-132, 133-133, 138-141, 143-143, 152-157 |
| 8, second half | "so whatever one of these calls throws leaves `verify`." | condition, the runtime's own |  |
| 9 | "`Buffer.from` gives one text one answer at both of its calls." | condition |  |
| 10 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types (as the Lean file declares them): `Bits` (the three sizes), `Thing` (bytes, a text, or another value by an
index), `Key` (bytes or a text by an index, `nonObject`, `null`, or `object typeMatches exportIsFunction id`), `Json`,
`Msg`, `Chain`, `Params` (the four parameters as total functions), `Asks` (the same, each answer an `Option`) and
`Outcome`. Bytes are `List UInt8`, a text `List Nat`; the byte count of a Buffer is the length of its list.

- The Prop, `Verifies`, is an inductive relation on outcomes with one constructor per exit (clauses 2, 3, 4, 5, 6, 8,
  9, 11 and 12), each carrying its own test and the passing of every earlier test. It is written from the clauses with
  three relations of its own: `KeyLetThrough` (clauses 1 and 6: the keys the key check lets through), `Normalised`
  (clause 7: by the kind of `thing` and the answer of `P.stringify`) and `UrlRel` (clause 10: one constructor per kind
  of code unit, a 61 dropped, a 43 written as 45, a 47 written as 95, any other kept). It uses none of `Key.passes`,
  `normalise`, `urlForm` and the program's `keyCheck`.
- The program, `verify`, follows the source's control flow: `keyCheck` runs the key check as the body of `checkIsSecretKey` does at lines 64-86 (bytes, a
  text, the flag, the `typeof` test, the read of `type`, the `export` test), then `normalise`, then the chain, then
  `urlForm` (the three `replace` calls of `fromBase64`, lines 91-93), then the two `Buffer.from` calls, the test of the two lengths and the
  comparison. It does not call `Key.passes`.
- `verifyAsked` is the same program over `Asks`: it reads `Q.stringify i` only when the key check has passed and
  `thing` is `Thing.other i`; `Q.hmac bits key m` only when normalisation gave `m`; `Q.bufText signature` and after it
  `Q.bufText (urlForm t)` only when the chain answered `Chain.text t`; and `Q.equal` on the two answers only when their
  lengths are equal. Where an answer it reads is `none`, it returns `none`.
- The entry point `verifyRun` reads each table with `ask` (the first row whose key equals the question; no row, `none`;
  no default) and calls `verifyAsked`. It decodes nothing: its arguments are the asked program's own kinds. Every
  definition it reaches (`verifyAsked`, `keyCheck`, `normaliseAsked`, `urlForm` through `List.filter` and `List.map`,
  `ask`, and the derived equality of `Bits`, `Key` and `Msg`) is by structural recursion or has no recursion. The four
  table lookups also reach core's own decidable equality of naturals, of `UInt8`, of lists and of pairs, which the
  file does not define; and the test that the two answers' lengths differ reaches core's `List.length` and its
  decidable equality of naturals.
- `inDomain` reads the input alone and stands last in the file.

The file uses no double quote at all, so no character is written by code point.

## Theorems

All closed, with no hypothesis on the input for the join. Axioms: at most `propext` and `Quot.sound` for every theorem
of the file; of the twelve in the block that follows, `verify_iff` alone uses `Quot.sound`.

```lean
-- binders of every theorem below that names them:
variable (P : Params) (Q : Asks) (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key)

theorem verify_iff (o : Outcome) :
    verify P keyObjects bits thing signature key = o ↔ Verifies P keyObjects bits thing signature key o

theorem verifyAsked_sound (o : Outcome) (h : verifyAsked Q keyObjects bits thing signature key = some o)
    (hA : Agrees Q P) : verify P keyObjects bits thing signature key = o

theorem verifyAsked_total :
    verifyAsked P.asks keyObjects bits thing signature key = some (verify P keyObjects bits thing signature key)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem verifyRun_sound (stringify : List (Nat × Json)) (hmac : List ((Bits × Key × Msg) × Chain))
    (bufText : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) (o : Outcome)
    (h : verifyRun keyObjects bits thing signature key stringify hmac bufText equal = some o)
    (hC : Covers stringify hmac bufText equal P) : verify P keyObjects bits thing signature key = o

theorem refused_key_first (h : key.passes keyObjects = false) :
    verify P keyObjects bits thing signature key =
      (if keyObjects then (if key = Key.null then Outcome.nullKeyThrew else Outcome.refusedExtended)
       else Outcome.refusedBase)

theorem refused_key_not_asked (h : key.passes keyObjects = false) :
    verifyAsked { stringify := fun _ => none, hmac := fun _ _ _ => none, bufText := fun _ => none,
                  equal := fun _ _ => none } keyObjects bits thing signature key =
      some (if keyObjects then (if key = Key.null then Outcome.nullKeyThrew else Outcome.refusedExtended)
            else Outcome.refusedBase)

theorem count_differs_not_asked (m : Msg) (t : List Nat) (hk : key.passes keyObjects = true)
    (hm : normalise P thing = some m) (hh : P.hmac bits key m = Chain.text t)
    (hne : (P.bufText signature).length ≠ (P.bufText (urlForm t)).length) :
    verifyAsked { P.asks with equal := fun _ _ => none } keyObjects bits thing signature key
      = some (Outcome.returned false)

theorem true_only_on_urlForm
    (hinj : ∀ u, P.bufText signature = P.bufText u → signature = u)
    (heq : ∀ a b, P.equal a b = true → a = b)
    (h : verify P keyObjects bits thing signature key = Outcome.returned true) :
    key.passes keyObjects = true ∧
    ∃ m t, normalise P thing = some m ∧ P.hmac bits key m = Chain.text t ∧ signature = urlForm t

theorem stringify_threw_not_asked (i : Nat) (hk : key.passes keyObjects = true) (hs : P.stringify i = Json.threw) :
    verifyAsked { P.asks with hmac := fun _ _ _ => none, bufText := fun _ => none, equal := fun _ _ => none }
      keyObjects bits (Thing.other i) signature key = some Outcome.stringifyThrew

theorem chain_threw_not_asked (m : Msg) (hk : key.passes keyObjects = true) (hm : normalise P thing = some m)
    (hh : P.hmac bits key m = Chain.threw) :
    verifyAsked { P.asks with bufText := fun _ => none, equal := fun _ _ => none } keyObjects bits thing signature key
      = some Outcome.chainThrew

theorem genuine_accepted (m : Msg) (t : List Nat) (hk : key.passes keyObjects = true)
    (hm : normalise P thing = some m) (hh : P.hmac bits key m = Chain.text t)
    (hrefl : ∀ a, P.equal a a = true) :
    verify P keyObjects bits thing (urlForm t) key = Outcome.returned true
```

- `verify_iff` is the join, over every input. Its helper lemmas: `urlForm_cons` (one equation for `urlForm (c :: t)`),
  `urlRel_urlForm` and `urlRel_eq` (the three passes compute the relation of clause 10, both ways), `keyCheck_none_of`,
  `letThrough_of_keyCheck`, `normalise_of`, `normalised_of`, `normalise_none` and `verify_passed`. Three more small
  facts stand in the file: `urlForm_nil : urlForm [] = []`; `urlRel_iff (t u : List Nat) : UrlRel t u ↔ u = urlForm t`;
  and `keyCheck_none_passes (keyObjects : Bool) (key : Key) : keyCheck keyObjects key = none ↔ key.passes keyObjects = true`.
- `verifyAsked_sound` and `verifyAsked_total` tie the asked program to the program, using `normaliseAsked_sound` and
  `normaliseAsked_of`; `ask_mem` (an answer `ask` returns is a row of the table) gives `verifyRun_sound`.
- `refused_key_first`: the outcome for a key the key check does not let through is fixed by the flag and the key
  alone. `refused_key_not_asked`: with all four tables empty such a key still has that outcome, so the key check reads
  no parameter (clauses 1 to 6).
- `true_only_on_urlForm`: under its two written hypotheses on parameters (`Buffer.from` gives no other text the
  signature's bytes; the comparison answers true only on equal sequences), a true answer means the signature is
  exactly the computed text. Its contrapositive: a signature that keeps the padding or the standard alphabet's 43 or 47
  is not accepted wherever it differs as a text from the computed text. The verifier compares texts, not decoded MACs.
- `count_differs_not_asked`: with every comparison answer absent the asked program still answers false where the two
  byte counts differ, and by `verifyAsked_sound` so does the program.
- `stringify_threw_not_asked` (clause 8: the chain, `Buffer.from` and the comparison are not asked),
  `chain_threw_not_asked` (clause 9: `Buffer.from` and the comparison are not asked) and `genuine_accepted` (the
  computed text itself verifies when the comparison answers true on equal sequences; that it is the text the signer
  returns is the signer's node) are the three stretch names, all closed.
- No extra read. Soundness forbids a missing read; four theorems forbid an extra one, each on its own exit. Of them,
  `count_differs_not_asked` and `chain_threw_not_asked` keep `stringify` as P answers it whatever `thing` is, and the
  exit of clause 12 has no such theorem, so no theorem forbids a read of `Q.stringify` for a `thing` that is bytes or a
  text once the key check has passed. The program text reads none (`normaliseAsked` reads `Q.stringify` only for
  `Thing.other`), and the run's row-removed equations are what would show an extra read.

No open goals.

## Parameters

Each is a field of `Params` (total) and of `Asks` (`Option`), and each has a Not established item below:
`stringify` (`JSON.stringify` on the value with this index, asked only after the key check has passed), `hmac` (the
chain `crypto.createHmac`, `update`, `digest('base64')` for a size, a key and a normalised value: its text or a throw
of the first of its calls to throw), `bufText` (`Buffer.from` on a text, asked for the signature and then for the
computed text), `equal` (`crypto.timingSafeEqual` on two byte sequences, asked only when their counts are equal).
`true_only_on_urlForm` and `genuine_accepted` state the properties of parameters they need as hypotheses.

## The map from the library's observation to an outcome

Read in this order, never by a parent class. First the recorded calls: where the value that left `verify` is the very
value a recorded call threw in this call (the same object, or for a primitive the same value), the outcome is
`stringifyThrew` if that call was `JSON.stringify` and `chainThrew` if it was `createHmac`, `update` or `digest`,
whatever its constructor and message. Otherwise, and only in a case in which the package called no recorded function:
a thrown object whose constructor is `TypeError` and whose message is `secret must be a string or buffer` is
`refusedBase`; one whose message is `secret must be a string or buffer` with `or a KeyObject` directly after it is
`refusedExtended`; any other thrown object whose constructor is `TypeError`, in a case whose key is null, is
`nullKeyThrew`, its message recorded as data. A returned value that is exactly true or exactly false is `returned b`.
Any other observation (a value that `Buffer.from` or the comparison threw, a thrown value that fits none of these, a
returned value that is no boolean) is outside the map: no equation is written for the case, and it is reported and is
no agreement.

## The map from a call to the entry point's arguments

By the package's own tests in the package's order, never by `typeof` first. The key: a value for which
`Buffer.isBuffer` is true is `Key.bytes`; else a primitive string is `Key.text`; else a value whose `typeof` is not
`'object'` is `Key.nonObject`; else null is `Key.null`; else `Key.object`, with `typeMatches` the value of the strict
comparison of its `type` with `secret` and `exportIsFunction` whether the `typeof` of its `export` is `'function'`,
each as one read gives it, whatever the flag. `thing`: a value for which `Buffer.isBuffer` is true is `Thing.bytes`
with its bytes; else a primitive string is `Thing.text` with its code units; else `Thing.other`. An index names one
value inside its case only: the same value keeps its index, and two values of one kind that are not the same value
have different indices. The flag is whether `typeof crypto.createPublicKey` was `'function'` when the file was loaded,
and the size is `Bits.b256`, `Bits.b384` or `Bits.b512` by the factory's argument. The signature and every text in a
table are the list of `charCodeAt(i)` over the text's indices, never code points: a character outside the basic plane
is two naturals. A question to the chain is the size, the case's key and `Msg.bytes`, `Msg.text` or `Msg.undefined` by
the same tests on the normalised value, the value undefined being `Msg.undefined`. Where the signature and the
computed text are the same text, `Buffer.from` is asked one question twice and the `bufText` table holds one row for
it.

## The domain and the thresholds

`inDomain` (`theorems.domain`) reads the input alone: a `thing` that is bytes is at most 4096 bytes; one that is a text
is at most 4096 code units, each below 65536; another `thing`'s index is below 256; the signature is at most 4094 code
units, each below 65536; a key's index is below 256. The join carries no hypothesis on the input, so the domain has no
implication theorem. Seven conjuncts bound a size or a value (the bytes' count, the text's length, the text's code
units, the other value's index, the signature's length, the signature's code units, the key's index), each with its
Not established item below; the cases that sit on each bound are the case list's, which is a later commit.

The thresholds of the surface: the equality of the two byte counts of clause 11, and the three code units 61, 43 and 47
of clause 10.

## Example values

Computed with `hmac`, `hashlib` and `base64` of the host's CPython (`python3.14`, release 3.14.8), which are
independent of this package; no JavaScript was run. Invented key `example-key` and value `hello`:

- HMAC-SHA256, base64 (44 code units, one `=`): `qGbge16v32iHQCEbdnsRHrnOPA2gsex38ekgXuRA2/Y=`; its URL-safe form
  (clause 10): `qGbge16v32iHQCEbdnsRHrnOPA2gsex38ekgXuRA2_Y`.
- HMAC-SHA384 (64 code units, no `=`): `DSoEdf4t5w49ScF2FYn7YOr+O/06vgMjUZGFXUe68UFUu3skqxjhmaAg06g1EohQ`; URL-safe:
  `DSoEdf4t5w49ScF2FYn7YOr-O_06vgMjUZGFXUe68UFUu3skqxjhmaAg06g1EohQ`.
- HMAC-SHA512 (88 code units, two `=`):
  `hCbQyC4YIdrP7mM0Wz9db90vFG7CbVVXMsHCbjVLqGsLsU9ms2+/Q9yLXoWVrj41OtVEH5AHETEIjrggtmdDCQ==`; URL-safe:
  `hCbQyC4YIdrP7mM0Wz9db90vFG7CbVVXMsHCbjVLqGsLsU9ms2-_Q9yLXoWVrj41OtVEH5AHETEIjrggtmdDCQ`.

The Lean file holds no example. No table is transcribed by hand from a data file.

## Not established

- Not established: `JSON.stringify` (the parameter `stringify`): for which values it returns a text, for which the value undefined and for which it throws, and what the text is; the kind of the value does not fix the answer, since an object's own `toJSON` is called first. Work that would establish it: A node for the engine's JSON serialisation over a model of JavaScript values, or a drawn case set by kind of value.
- Not established: The HMAC chain (the parameter `hmac`): that the text it returns is the standard base64 text, with padding, of the HMAC of the value's bytes under the key with SHA-256, SHA-384 or SHA-512; how a text key and a text value become bytes; and for which keys and values one of its three calls throws, the value undefined and an object that passes the key check and is no key object of Node.js's among them. Work that would establish it: An HMAC node over the tree's M-SHA256, with nodes for SHA-384 and SHA-512 and the tree's base64 model for the text, composed with this one by a theorem that puts its function in this parameter's place; a cited reading of a pinned Node.js release for the conversions and the refusals.
- Not established: Which of the chain's three calls threw: `chainThrew` is one outcome for all three, though a caller can tell them apart by the value thrown, and the statement names no input for which `digest` throws, so that part of clause 9 is read from the text alone. Work that would establish it: An answer of the chain for each of its calls, with a case for each throw a pinned Node.js release can produce.
- Not established: `Buffer.isBuffer`: for which values it answers true, and that it returns for every key and every `thing`; the kind of a key and of a `thing` is an input of the model, so the test's answer is no parameter, and a value for which the call itself throws (a proxy that refuses to give its prototype is a candidate) has no kind and no place in the model's input types: for such a key the throw leaves `verify` at the key check's first test (`index.js` line 64), before the flag is read, and for such a `thing` at the normalisation (line 118), after the key check has passed and before `JSON.stringify` is called, and the outcome type has no constructor for either. Work that would establish it: A cited reading of a pinned safe-buffer release and of a pinned Node.js release; an input kind and an outcome for the throw, with cases.
- Not established: `Buffer.from` on a text (the parameter `bufText`): that the bytes are the text's UTF-8 encoding, what is written for a surrogate with no partner, and that the call does not throw for a text. Work that would establish it: The tree's M-UTF8 composed here, with a cited reading of a pinned safe-buffer release and of a pinned Node.js release for an unpaired surrogate; `true_only_on_urlForm` writes the one property it needs as a hypothesis.
- Not established: Which `Buffer` the first line of the file binds: the package declares the range `^5.0.1` for the safe-buffer package (`package.json` line 12, the same text in both releases), and no release of that package is among the inputs, so whether `Buffer.isBuffer` and `Buffer.from` are Node.js's own functions or that package's is not read here; the statement takes each as the one the loaded release hands back, and a run speaks for the one safe-buffer release it loads. Work that would establish it: A cited reading of a pinned safe-buffer release beside a pinned Node.js release; a run at another release of the range.
- Not established: `crypto.timingSafeEqual` (the parameter `equal`): that it returns true exactly when the two sequences are equal, that it does not throw for two sequences of equal count, and that its running time does not depend on their content. Work that would establish it: A cited reading of a pinned Node.js release; the timing is outside what a model of the returned value states.
- Not established: The message of each `TypeError` the package builds: the statement gives the template and takes as given that `util.format` returns it unchanged. Work that would establish it: A cited reading of a pinned Node.js release's formatter.
- Not established: The engine's `TypeError` of clause 4: its message is the engine's and the model carries none. Work that would establish it: None in a model; a run can only record it.
- Not established: The engine: `typeof`, strict comparison with a text literal, the read of a property of null, the append to the template when the file is loaded, the building of each error the package throws (`slice` on the arguments, `bind` and `apply` on the formatter, and the global `TypeError` constructor), the joining of the text `sha` with `bits`, the comma expression that orders `update` and `digest`, `replace` with each of the three global patterns, the `in` test for `timingSafeEqual`, the order in which the two arguments of the comparison call are evaluated and the `byteLength` of what `Buffer.from` built are read as the language's definition gives them, and that definition is not among the inputs; so the kinds of clause 0, the class and the message of the errors of clauses 2, 3, 5 and 6, the throw of clause 4, the order of clause 9, the rewriting of clause 10 and the two counts of clause 11 are a reading of the definition and not of the package's text, and a host program that replaces one of these built-ins or its prototype is outside the statement. Work that would establish it: A cited reading of the definition for each.
- Not established: The Node.js release: no file of any Node.js release is among the inputs; what each parameter answers, whether the flag is true and whether the `crypto` module has `timingSafeEqual` belong to the release a run is made on, and no theorem speaks of any release. Work that would establish it: That release pinned by the digest of its publisher's file, with a cited reading of it, and a run on each release line of interest.
- Not established: A `signature` that is not a text (a Buffer, a typed array, an array, another object, a number, null, or the value undefined, which is also what the call gets when the argument is left out): the package makes no test of its kind and first reads it at `index.js` line 155, where it hands it as it is to `Buffer.from`, after the signer's call of line 154 has returned, so the exits of clauses 2 to 6, 8 and 9 are as stated whatever the signature is, and whether `verify` then returns or throws is that call's; the model's signature is a `List Nat`, which holds a text only, so no theorem speaks of such a call; the M-JWS-VERIFY node, proposed beside this one and not in the tree at this base, states that its function hands on the value undefined for a text with fewer than two full stops. Work that would establish it: An input kind for the signature, a parameter for what `Buffer.from` does with a value that is not a text, whose answer is bytes or a throw, an outcome for that throw, and cases, the value undefined among them.
- Not established: The content of a key, and of a `thing` that is neither bytes nor a text: the model names each by an index, so no theorem relates two keys by their bytes. Work that would establish it: Bytes and code units in the key kinds once an HMAC node needs them; the model of JavaScript values named above.
- Not established: An object key whose read of `type` or of `export` throws, or gives another answer at another read (a getter or a proxy that does so): the package reads each at most once (`type` only with the flag true, `export` only after the test of clause 5 has passed), and the model holds two fixed facts; a getter that gives the same answer at every read, as the `type` of a key object that Node.js builds is expected to be, is inside the scope. Work that would establish it: An input kind that carries what each read did.
- Not established: Answers a parameter's type cannot hold: a `JSON.stringify` that returns a value that is neither a text nor undefined, a `digest` call that returns a value that is not a text, a `Buffer.from` that throws for a text, a comparison that returns a value that is not a boolean. Work that would establish it: A cited reading of a pinned Node.js release showing that none occurs, or wider answer types.
- Not established: Clause 10 on a chain text of another shape than standard base64 gives a digest of 32, 48 or 64 bytes (44, 64 or 88 code units of its 64 characters, with one, no or two code units 61 at the end): the theorems cover every text, and a case can hold only a text the real chain gave. Work that would establish it: The HMAC node named above, which would show that the chain gives no other text.
- Not established: An environment whose `crypto` module has no `timingSafeEqual` property: the comparison is then the other function of the conditional (lines 144-150), which loads the buffer-equal-constant-time package at its first call, an exit of `verify` if that fails, and makes no byte-count test of its own. Work that would establish it: A second environment flag, that exit, and that package's function as a parameter or as a node of its own.
- Not established: Which algorithm names reach this verifier and with which `bits`, and that the factory is called with one of the three texts and no other: both are the exported function's name pattern, the one line in which the two releases differ. Work that would establish it: The node for the exported function's choice by name, composed with this one.
- Not established: The signer as an entry point of its own, and the RS, PS, ES and none verifiers of the same file: clauses 1 to 10 are the signer's own steps, read here only as `verify` runs them. Work that would establish it: A model of the signer's entry point and of each other verifier of the file, each with its own statement and run.
- Not established: Callers of this function in other packages. Work that would establish it: A model of each calling function, with its own statement and run, composed with this one on the inputs both domains hold.
- Not established: A `thing` that is bytes above 4096 bytes: the theorems hold at every size, and the bound is where agreement with the library is claimed; it bounds the cost of the kernel's replay of one case, in which the bytes stand in a row of the chain's table, and it is the same figure as for a text. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A `thing` that is a text above 4096 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed; 4096 code units is the longest secured input that the M-JWS-VERIFY node, proposed beside this one and not in the tree at this base, hands this function inside its own domain. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A `thing` that is a text holding a natural of 65536 or more: it is the code units of no JavaScript string. Work that would establish it: None: the Lean type is wider than the texts.
- Not established: A `thing` of another kind with an index of 256 or more: the index is a label inside its case and carries no content, so the bound leaves out no value. Work that would establish it: None: a larger index names no other kind of value.
- Not established: A signature above 4094 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed; 4094 code units is the longest signature that the M-JWS-VERIFY node, proposed beside this one and not in the tree at this base, hands this function inside its own domain, a text of 4096 code units less its two full stops. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A signature holding a natural of 65536 or more: it is the code units of no JavaScript string. Work that would establish it: None: the Lean type is wider than the texts.
- Not established: A key that is bytes, a text or another object with an index of 256 or more: the index only says which key of its kind it is inside its case, so the bound leaves out no kind of key. Work that would establish it: None: a larger index names no other kind of key.
- Not established: A `Buffer.from` that gives one text two answers at its two calls: clause 0 leaves it out, the model's parameter being one function of the text, which the entry point reads from one table. Work that would establish it: A parameter for each of the two calls, or a scope clause and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
