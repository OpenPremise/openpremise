# M-JSONWEBTOKEN-VERIFY-ALG: a Lean model of the key and algorithm decision of jsonwebtoken `verify`

Library: npm `jsonwebtoken`, releases 9.0.3 and 9.0.2, each pinned by its registry tarball (CITATION.json gives each
artefact's URL, sha256 and the registry's integrity string). Lean: `grammar/JsonwebtokenVerifyAlg.lean`, namespace
`Assure.JsonwebtokenVerifyAlg`, importing nothing.

Surface: the function `verify.js` exports at line 21 (exposed as `verify` by `index.js` line 3), called with no
callback, from the point where the call hands the caller's key to the function at line 101 up to the step at line
154: the three tests of signature presence against key presence, the conversion of the key to a `KeyObject` by
`createPublicKey` and then `createSecretKey`, the default allow-list chosen from the key when `options.algorithms`
counts as false, the allow-list test, and the test of the key's `type` against the family of the header's `alg`.

## The statement

The clauses, C0 to C12, are in CITATION.json, each with its citations; ROWS.json carries them joined in order.
Every cited file has the same bytes in both releases (`package/verify.js` fa01db29...0b85, 263 lines;
`package/lib/JsonWebTokenError.js` 35fdb68d...3428, 14 lines; `package/lib/psSupported.js` 422fd617...1b21, 3 lines;
`package/index.js` aae460b3...7de, 8 lines; full digests in CITATION.json), checked by sha256 on both unpacked
tarballs, so each release's citations name the same files, sha256 and lines, and the two rows of ROWS.json differ
only in the release, the alias, the artefact's sha and the id computed from it.

### The clauses against the cited lines

Of the cited lines of `verify.js`: the messages of lines 109, 113, 117, 127, 145, 149 and 151 are the ones the clauses
quote, the order of the tests is the order of lines 106-152, the lists of lines 11-19 are the ones clause 7 names,
`Buffer.from` stands inside the `try` of line 124, and no handler stands around lines 101-152. In `citations` a single
line N is written `N-N`, and file names carry the tarball's top directory `package/`.

Two facts of the bytes that no clause states, since no input reaches them:

- Line 133 reads `secretOrPublicKey.type`, which raises on a null or undefined key. No input reaches that read: with
  no caller's list, clause 4 has refused an unsigned JWT, and clause 3 has refused a signed one, whose key that
  stands as null counts as false. So the Prop has no case for it (the helper `ListFor` has no constructor for a
  null key with no caller's list), and the program, which must be total, gives `keyTypeReadRaised` there
  (`listOf` gives `none` and `afterKey` maps it so). The join holds over every input because that branch is
  unreachable after the three tests; its proof shows this in the one place it arises.
- Line 148 tests `startsWith('HS')` and then, as an `else if`, line 150 tests the other three prefixes. With an 'HS'
  `alg` and a key of `type` 'secret', the first condition is false and the second is evaluated; its prefix test is
  false for an 'HS' name, so the call goes on. The program follows that control flow (`typeTests` falls through to
  `secondTest`); the Prop's clause 10 case carries the passing of clause 9 as `¬ ([72, 83] <+: alg ∧ i.kind ≠ KType.sym)`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from verify.js 1-9, 11-19, 21-25, 27-29, 32-32, 34-43, 67-67, 85-85, 96-98, 101-101, 106-106, 108-110, 112-114, 116-118, 120-130, 132-142, 144-146, 148-152 and 154-154, index.js 3-3, lib/JsonWebTokenError.js 1-14 and lib/psSupported.js 1-3 of the pinned 9.0.3 archive, comment-only and blank lines apart; the lines given are that release's, and each range the node cites of it is cited at the same lines of 9.0.2, where it is the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `verify(jwtString, secretOrPublicKey, options)` of the function the package exports as `verify`," | condition, explicit: what the call is handed, the process (the module loaded with the flag true), and how far the call has come | index.js 3-3 is the export; verify.js 21-25 opens the function; psSupported.js 1-3 and verify.js 1-9 load the flag |
| 1, a phrase | "the internal `getSecret` calls the function `verify` handed it with no error and the caller's value," | shown, for a key that is not a function, which this sentence asks | verify.js 96-98, 101-101 |
| 1, last part | "and the decision is that function's body up to the test of `options.allowInvalidAsymmetricKeyTypes`." | definition |  |
| 2 | "With no callback `done` is the function that throws the error it is handed," | shown, that this is what raised means in those clauses is a definition | verify.js 34-43 |
| 3 | "`options` is the copy `verify` makes with `Object.assign` of the caller's `options`," | shown | verify.js 21-25, 27-29, 32-32 |
| 4 | "The copy is a new object whose prototype is `Object.prototype`, which holds no property named `algorithms`," | condition, the process: that `Object.prototype` holds no property of that name; that the copy is a new plain object whose members are own data properties is shown by verify.js 32-32 together with the platform's own `Object.assign`, which sentence 14 holds |  |
| 5 | "That value, as the copy first holds it, either counts as false or is an array of strings:" | condition, what the call is handed |  |
| 6, first part | "Each read of the header's `alg` gives one primitive string, the same at every read of the decision;" | condition, what an answer is; the reads are at verify.js 144-144, 148-149 and 150-151 |  |
| 6, last part | "and strings are compared as sequences of UTF-16 code units." | condition, the runtime's own, as the language defines it |  |
| 7, first part | "The key is taken by its kind: null or undefined;" | treatment |  |
| 7, second part | "a value for which the test `instanceof KeyObject` of line 120 is true, of which only `type` and `asymmetricKeyType` are read," | shown, for the lines of the decision | verify.js 120-130, 132-142, 148-149, 150-151 |
| 7, third part | "each read of `type` giving one of 'secret', 'public' and 'private' and each read of `asymmetricKeyType` giving one value," | condition, what an answer is |  |
| 7, last part | "or any other value, of which its truth value is read before the key-making calls and which is passed to them," | shown, the kinds by which such a value is then taken are a treatment; that a `Buffer` is the platform's and that nothing changes it during the call is a condition on what the call is handed | verify.js 108-110, 112-114, 120-130 |
| 8 | "The test of line 120 runs no code of the caller, which leaves out a key with a proxy on its prototype chain." | condition, explicit: what the call is handed; the test is at verify.js 120-120 |  |
| 9 | "What `createPublicKey` and `createSecretKey` answer for each value they are passed is taken as given:" | treatment |  |
| 10 | "What `Buffer.from` answers for each string it is passed is taken as given too:" | treatment |  |
| 11 | "These are the three parameter places:" | definition, the bindings and the read are at verify.js 9-9 and 120-125 |  |
| 12, first part | "At each the statement speaks of whatever callable stands there, through its answers alone, on these conditions:" | treatment |  |
| 12, a phrase | "the cited lines call each at most once in a call;" | shown | verify.js 120-130 |
| 12, last part | "a key-making callable throws or returns a value of the `KeyObject` kind above;" | condition, explicit: what an answer is |  |
| 13, first part | "`JsonWebTokenError` is the library's class of that name;" | shown, the binding of line 1 and the module it loads; that the class is still what those lines made is sentence 14's condition | verify.js 1-9, JsonWebTokenError.js 1-14 |
| 13, last part | "the `TypeError` of clause 11 is the language's own." | condition, the runtime's own: it is raised by the engine at the reads of verify.js 148-148 and 150-150, by no name of the module |  |
| 14 | "From the loading of the module to the end of the decision, `KeyObject`, with what the test of line 120 reads from it," | condition, the process |  |
| 15 | "From the copy of line 32 to the end of the decision the caller's array and the key are as this clause says;" | condition, the process, explicit in what it leaves out |  |
| 16 | "Clauses 2 to 10 and clause 12 stand in the order the call runs its tests," | treatment |  |
| 17 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types, as the code units of UTF-16 strings, lists of naturals. `options.algorithms` is
`Option (List (List Nat))`, `none` for a value that counts as false. `Key` is `nullish`, `keyObject` with the two
properties lines 133-150 read, or `material` with the value the key-making calls are passed (`Material.str` of code
units, `Material.buf` of bytes, `Material.other` of a truth value). `KeyAt` is the key as it stands after line 130.

- The program (`verifyAlg`), from the control flow of lines 106-152: the three tests on `hasSig`, `key.truthy` and
  `algs`; `makeKey`, lines 120-130 (the key as it stands for `nullish` and `keyObject`; for `material m`, `P.pub m`,
  and where that gives `Made.threw`, for a string `P.enc u` and then `P.sym` of `Material.symArg` of the bytes, and
  for any other value `P.sym m`; `none` where line 127 refuses); `listOf`, lines 132-142 (the caller's list, or the
  default list from the key's `kind` and `asym` in the order of lines 133-141); `afterKey`, the membership test of
  line 144 with `List.contains`; `typeTests` and `secondTest`, lines 148-152, each prefix tested first and the key's
  `type` read only when the prefix holds, a read on `KeyAt.nullish` giving `keyTypeReadRaised`. `afterKey`, which
  reads no parameter, is shared by the program and `verifyAlgAsked`.
- The Prop (`VerifiesAlg`), an inductive relation with one constructor per exit, written from the clauses, each
  carrying its own test and the passing of every earlier one, with the clause numbers in its doc comments and
  comments. Its helpers state the key's truth value (`KeyTrue`, one constructor for each kind that counts as true),
  the key that stands after line 130 (`KeyMade`, clauses 5 and 6, one constructor per case) and the list clause 8
  reads (`ListFor`, clause 7, the caller's list and the four branches, each branch carrying the failure of the
  branches above it). The Prop states membership as `alg ∈ l` and the prefixes as `[72, 83] <+: alg` and
  `[82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg`; it calls neither `Key.truthy`, `List.contains` nor
  `List.isPrefixOf`.
- Parameters (`Params`): `pub`, `createPublicKey` by the value line 122 passes it; `sym`, `createSecretKey` by the
  value line 125 passes it; `enc`, `Buffer.from` at line 125 by the string's code units. Each is a Not established
  item below. No theorem assumes a property of any of them.
- The interface for the run: `verifyAlgAsked` over `Asks` (each parameter an `Option` of its answer), following the
  program's control flow and reading `Q.pub m`, `Q.enc u` and `Q.sym` exactly where the program reads `P.pub`,
  `P.enc` and `P.sym`, with the same value; a `none` gives `none`; a `nullish` or `keyObject` key, and every call
  clauses 2 to 4 end, reads no answer. `ask` reads a table: the first row whose key equals the question, no row no
  answer, no default. The entry point `verifyAlgRun` takes the flag, the key, the caller's list, the `alg` and three
  tables, `pub` and `sym` keyed by `Material` and `enc` keyed by code units, and calls `verifyAlgAsked` through
  `ask`. Its signature takes the unit's own tagged kinds (`Key`, `Material`, `Made`, `Built`) and lists of bytes and
  decodes nothing; that is where it differs from a signature of plain data alone.
- Every definition of this file that the entry point reaches is non-recursive or, for `ask`, by structural recursion
  on the table, and no definition of this file uses well-founded recursion. The entry point also reaches the core
  library's `List.contains`, `List.isPrefixOf` and equality on lists and on the tables' keys; how those recurse is a
  Not established item below. The file holds no double-quote character at all.

Constants. The code units of `hsAlgs`, `rsaAlgs`, `ecAlgs`, `pubAlgs` (from the names as `verify.js` lines 11-19
write them, with the three PS names appended under `PS_SUPPORTED`) and of `noneAlg` (the name as line 117 writes it),
and of the prefixes 'HS', 'RS', 'PS' and 'ES', were recomputed with the interpreter `Python 3.14.8 (main,
Oct  1 2026, 15:42:08) [GCC 13.3.0]`, as the UTF-16LE code units of each name by its standard library
(`str.encode('utf-16-le')`), and agree with the Lean text. They are transcribed by hand from the source text: no gate
has read them against the bytes, and they gain no ledger edge until one does.

## Outcomes as the caller of the real function observes them (by exact class and message, never by subclass)

- `signatureRequired`: exactly `JsonWebTokenError` with the message `jwt signature is required` (line 109).
- `keyRequired`: exactly `JsonWebTokenError` with the message `secret or public key must be provided` (line 113).
- `noneNotListed`: exactly `JsonWebTokenError` with the message
  `please specify "none" in "algorithms" to verify unsigned tokens` (line 117).
- `invalidKeyMaterial`: exactly `JsonWebTokenError` with the message `secretOrPublicKey is not valid key material`
  (line 127).
- `invalidAlgorithm`: exactly `JsonWebTokenError` with the message `invalid algorithm` (line 145).
- `symmetricRequired`: exactly `JsonWebTokenError` whose message is that of line 149,
  `secretOrPublicKey must be a symmetric key when using ${header.alg}`, with the header's `alg` in its place.
- `asymmetricRequired`: exactly `JsonWebTokenError` whose message is that of line 151,
  `secretOrPublicKey must be an asymmetric key when using ${header.alg}`, with the header's `alg` in its place.
- `keyTypeReadRaised`: exactly `TypeError` raised at line 148 or line 150 of `verify.js`, read from the exception's
  first stack frame.
- `checked k`: the throw of the driver's sentinel by its recorder in the place of `jws.verify`, whose one recorded
  call had the header's `alg` as its second argument and as its third a value that `k` describes: null or undefined
  for `KeyAt.nullish`, and for `KeyAt.obj i` a `KeyObject` whose `type` and `asymmetricKeyType` `i` gives.

`JsonWebTokenError` (lib/JsonWebTokenError.js 1-14) has `name` 'JsonWebTokenError', the `message` it was given, and a
prototype built from `Error.prototype`.

## From a call to the entry point's arguments

- `hasSig`: whether the third dot-separated part of the JWT the case passes, trimmed, is not empty.
- `key`: `Key.nullish` for null and undefined; `Key.keyObject` for an instance of `KeyObject`, with its `type` and
  `asymmetricKeyType` (`Asym.unset` for undefined, `Asym.other` for any kind but 'rsa', 'rsa-pss' and 'ec');
  `Key.material` for anything else, with `Material.str` of the string's code units for a string, `Material.buf` of
  its bytes for a `Buffer`, and `Material.other` with the value's truth value for any other value.
- `algs`: read from the copy the function makes of `options`, so from the caller's own enumerable member
  `algorithms`: `none` where that counts as false or is not there, and `some` of each member's code units in order
  for an array.
- `alg`: the header's `alg` as code units.
- `pub` and `sym`: the tables of the two key-making calls, each with one row for each recorded call, keyed by the
  call's recorded argument mapped as the key is (a `Buffer` as `Material.buf` of its bytes), with the recorded answer
  mapped as the key's properties are (`Made.made`), `Made.threw` for a throw of any class, and the empty table where
  the call was not made.
- `enc`: the `Buffer.from` table, with one row for each string that a recorded call of line 125's form (exactly one
  argument) was passed, keyed by that string's code units, with `Built.bytes` of the returned `Buffer`'s bytes or
  `Built.threw` for a throw of any class, and the empty table where no such call was recorded; a recorded call of
  another form makes no row.
- The record shows for each case that each row's key is the value the case's input gives that call: the `Material`
  of the key for `createPublicKey`; the key's code units for `Buffer.from`; and for `createSecretKey` the key's own
  `Material` for a key that is no string and, for a string, its `Material.symArg` of the bytes the case's
  `Buffer.from` row answered.

## The domain

`inDomain` is written as given: every code unit of the header's `alg`, of each member of a caller's list, and of a
key that is a string is below 65536. It reads the input alone and never the model. The join carries no hypothesis on
the input, so the domain has no theorem of its own; each of its three conjuncts has a Not established item below. The
tables are observations, not inputs, and the domain does not read them.

## Theorems (each over every input it names; axioms at most propext and Quot.sound)

All closed; none is left as an open goal. `verifyAlg_iff` is the join; `verifyAlgAsked_sound`, `verifyAlgAsked_total` and `verifyAlgRun_sound` are the interface; `checked_listed`, `checked_keyType`, `unsigned_checked` and `none_needs_list` (the stretch) are the named behaviour theorems, each proved from the join by `cases` on the Prop. Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a hypothesis is read by that hypothesis. The lines by that rule are 41, in 8 of the file's 18 theorems and lemmas (line numbers are those of `grammar/JsonwebtokenVerifyAlg.lean`): in `keyTrue_iff`, 410 (a term `rfl` proves `[] = []`), 413 (`rfl` closes `(Key.material (Material.other true)).truthy = true`) and 416, 422 and 427 (`simp` closes a hypothesis that a key which counts as false counts as true); in `pass_iff`, 538 (`simp` closes two goals between truth values); in `afterKey_spec`, 563, 580 and 600 (`rfl` closes `false = false`); in `verifyAlg_iff`, 616 and 635 (`simp` closes `¬false = true`), 658 (`simp` closes `¬Key.nullish.truthy = true`), 621, 624, 633, 638 and 642 (a term `rfl` proves an equation between truth values, and at 621 also `none = none`), and 668, 675, 714, 727, 745, 751 and 762 (`rfl` closes `false = false`); in `verifyAlgAsked_total`, 877, 879 and 881 (`rfl` closes an equation of one outcome with itself); in `checked_listed`, 927, 928, 929 and 930 (a term `rfl` proves `none = none`); in `unsigned_checked`, 948 (`cases` closes the hypothesis `false = true`), 951 (`rfl` closes `false = false`) and 955, 956, 957 and 958 (a term `rfl` proves `none = none`); in `none_needs_list`, 968, 969, 970 and 971 (`simp` closes the hypothesis that `noneAlg` is a member of one of the four default lists). Beside the list, a goal in which no variable stands closed by a term outside the five words: line 428 (`exact KeyTrue.other`, a constructor), line 410 (the `exact` that holds the listed `rfl`, with a hypothesis `[] ≠ []`) and line 658 (the `exact` that holds the listed `simp`, with a hypothesis that the null key counts as true); eleven more `exact` lines close such a goal by a hypothesis in which a variable stands and are read by it (564, 581, 601, 669, 676, 715, 728, 746, 752, 763 and 952). Not listed: of the 208 lines that hold a step of the five words (`simp` 124, `rfl` 24, `cases` 60; no line holds `decide` or `omega`), the other 181, each of which closes only goals or hypotheses in which a variable stands, is read by a hypothesis that holds one, or closes nothing (`simp` 113, of which 48 close nothing; `rfl` 9; `cases` 59, of which 4 close nothing); and the 10 lines of `simpa`, which reads its context. The list was made from one listing of the file's proof steps by the checker itself (Lean 4.35.0), held against the rule by a program; neither the listing nor the program is a file of the tree. Not established: that the list is whole. Work that would establish it: the listing and the program that holds it kept in the tree under the tree's own gate, or a second read of the file against the rule.

```lean
theorem verifyAlg_iff (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (o : Outcome) :
    verifyAlg P hasSig key algs alg = o ↔ VerifiesAlg P hasSig key algs alg o

theorem verifyAlgAsked_sound (P : Params) (Q : Asks) (hasSig : Bool) (key : Key)
    (algs : Option (List (List Nat))) (alg : List Nat) (o : Outcome)
    (h : verifyAlgAsked Q hasSig key algs alg = some o) (hA : Agrees Q P) : verifyAlg P hasSig key algs alg = o

theorem verifyAlgAsked_total (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) : verifyAlgAsked P.asks hasSig key algs alg = some (verifyAlg P hasSig key algs alg)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem verifyAlgRun_sound (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (pub sym : List (Material × Made)) (enc : List (List Nat × Built)) (o : Outcome)
    (h : verifyAlgRun hasSig key algs alg pub sym enc = some o) (hC : Covers pub sym enc P) :
    verifyAlg P hasSig key algs alg = o

theorem checked_listed (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    (∃ l, algs = some l ∧ alg ∈ l) ∨
    (algs = none ∧ ∃ i, k = KeyAt.obj i ∧
      ((i.kind = KType.sym ∧ alg ∈ hsAlgs) ∨
       (i.kind ≠ KType.sym ∧ (i.asym = Asym.rsa ∨ i.asym = Asym.rsaPss) ∧ alg ∈ rsaAlgs) ∨
       (i.kind ≠ KType.sym ∧ i.asym = Asym.ec ∧ alg ∈ ecAlgs) ∨
       (i.kind ≠ KType.sym ∧ i.asym ≠ Asym.rsa ∧ i.asym ≠ Asym.rsaPss ∧ i.asym ≠ Asym.ec ∧
         alg ∈ pubAlgs)))

theorem checked_keyType (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    ([72, 83] <+: alg → ∃ i, k = KeyAt.obj i ∧ i.kind = KType.sym) ∧
    ([82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg → ∃ i, k = KeyAt.obj i ∧ i.kind = KType.pub)

theorem unsigned_checked (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (hs : hasSig = false)
    (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    key.truthy = false ∧ ∃ l, algs = some l ∧ alg ∈ l

theorem none_needs_list (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (h : algs = none) (k : KeyAt) : verifyAlg P hasSig key algs noneAlg ≠ Outcome.checked k
```

Lemmas the proofs use, in the same file: `keyTrue_iff`, `keyMade_iff`, `listFor_iff`, `pubPrefix_iff`, `hs_not_pub`, `pass_iff`, `afterKey_spec`, `makeKeyAsked_sound`, `makeKeyAsked_total`.

Open goals: none.

## Not established

- Not established: createPublicKey (the parameter pub): for which values Node's crypto returns a KeyObject and with which type and asymmetricKeyType (a PEM or DER public key, a PEM private key, from which it makes the public half, a certificate, a JWK object), and for which it throws. The model takes its answer for each value as given. Work that would establish it: A model of Node's parse of key material into a key object, written from a cited reading of its key-object source at a fixed Node release, with cases on each supported major.
- Not established: Buffer.from on the string line 125 passes it (the parameter enc): the UTF-8 encoding of a string, a string holding an unpaired surrogate included, which the model does not compute; it asks a third table, keyed by the string's code units, for the bytes Buffer.from returned or its throw, and keys the createSecretKey table by those bytes. Work that would establish it: A model of the bytes Buffer.from gives for a string, written from a cited reading of Node's Buffer source at a fixed Node release, with cases on each supported major.
- Not established: A throw of Buffer.from on a string: clause 6 says what follows it from the lines alone (line 125 stands inside the try of line 124, so the catch of line 126 takes the throw and line 127 refuses), the model carries it as Built.threw, and no listed case reaches it, since the answers are recorded and never set and no class names a string for which the call throws. Work that would establish it: A string for which Buffer.from throws on the run's Node, as a case of class 6; or a cited reading of Node's Buffer.from at a fixed release showing that it returns for every string, after which that half leaves clause 6.
- Not established: createSecretKey (the parameter sym): for which values Node's crypto returns a KeyObject and for which it throws, an empty buffer and a number among them. The model takes its answer for each value as given. Work that would establish it: A model of Node's construction of a symmetric key object from bytes, written from a cited reading of Node's key-object source at the same fixed release, and cases.
- Not established: The key's kind: the model takes a value for which instanceof KeyObject at line 120 is true to be a key object Node made, whose type is one of 'secret', 'public' and 'private', the three KType holds, which is Node's rule and no cited line's; a KeyObject of another realm, for which the test is false, and an object made to pass the test with another type, or with a type whose read raises, are not stated. Work that would establish it: A cited reading of Node's KeyObject class at a fixed release, a scope clause and cases for such values.
- Not established: A key that is neither a string nor a Buffer (a number, a plain object, an array, another typed array): the model's input type carries it by its truth value alone, so the tables of the two key-making calls key such a value by that, and two such values with one truth value are one question to the model where the library passes each as it stands. Work that would establish it: An input kind for each such value, with its contents as data.
- Not established: A key string with a code unit at or above 65536 (the domain's third conjunct): no string holds one, and the model's list of naturals can. Work that would establish it: None for a string; the conjunct keeps such keys out of the domain.
- Not established: hasSignature: the model takes it as given as a Bool; the split of line 67 and the language's trim, whose set of white-space characters is the language's, are not stated. Work that would establish it: An input of the JWT's third part as code units, with trim's set as data.
- Not established: A call that ends before line 101: the option tests at verify.js 45-55, the JWT's shape tests and its decode at 59-83 (decode.js 3-30 and its delegate jws.decode), and a secretOrPublicKey that is a function, refused at 88-91 without a callback. Lines 22-99 and decode.js decide whether a call reaches line 101; no clause is written from them except where clauses 0, 1 and 11 read lines 22-25, 27-29, 32, 34-43, 67, 85 and 96-98 (clause 1 reads line 67 and clause 11 reads lines 96-98). Work that would establish it: A node for verify.js 21-99, with jws.decode as its parameter.
- Not established: The callback form: a fourth argument that counts as true, or a function passed as options and taken as the callback at 22-25; the caller's getSecret at 88-94 and its error at 102-104; and that there done, set at 36-37, hands each refusal to the callback where the synchronous form throws it. Work that would establish it: A node for the callback form.
- Not established: What follows line 152: validateAsymmetricKey at 154-160 with lib/validateAsymmetricKey.js 1-66, jws.verify at 162-172, and the claims at 174-261. Work that would establish it: Further nodes for those lines, each taking this node's outcome checked as its input.
- Not established: The outcome checked in a call that leaves allowInvalidAsymmetricKeyTypes out or passes false: no line from 101 to 152 reads the option, and the run observes the going-on only where the option is true, since with it false validateAsymmetricKey stands between line 152 and the recorder and may end the call first. Work that would establish it: A node for lines 154-160 with cases that start from this outcome, or a recorder in the place of that module's export, put there before verify.js is loaded.
- Not established: Which jws and jwa releases an install of each release resolves: 9.0.3 declares jws ^4.0.1 and 9.0.2 declares jws ^3.2.2 (each package.json, line 39), so the decode that decides whether a call reaches line 101 may differ although every cited file is the same. Work that would establish it: Pin the resolved releases and state jws.decode per pair.
- Not established: A process with PS_SUPPORTED false, in which RSA_KEY_ALGS and PUB_KEY_ALGS hold only RS256, RS384 and RS512: lib/psSupported.js asks semver.satisfies whether process.version lies in the range '^6.12.0 || >=8.0.0', and each release's package.json declares Node '>=12' (line 62 in 9.0.3, line 63 in 9.0.2) and semver ^7.5.4 (line 48); what satisfies answers for a version, one with a pre-release part included, is not read here, which is why the run records the value. Work that would establish it: A pinned semver release with a cited reading of satisfies, a run in a process where the value is false, and a list of each kind as data.
- Not established: A header alg that is not a string (absent, a number, an object): line 144's indexOf compares it by strict equality, and line 148 calls startsWith on it; the model's input type holds a string only. Work that would establish it: An input kind for it and cases.
- Not established: An options.algorithms that counts as true and is not an array of strings: a string, whose indexOf finds a substring, so that the list 'HS256,RS256' holds the alg 'S256'; an object with no indexOf, on which line 144 raises TypeError; an array holding a value that is not a string. The model's input type holds a list of strings only. Work that would establish it: An input kind for each and cases.
- Not established: A header alg with a code unit at or above 65536 (the domain's first conjunct): no string holds one, and the model's list of naturals can. Work that would establish it: None for a string; the conjunct keeps such inputs out of the domain.
- Not established: A member of options.algorithms with a code unit at or above 65536 (the domain's second conjunct): no string holds one, and the model's list of naturals can. Work that would establish it: None for a string; the conjunct keeps such lists out of the domain.
- Not established: The language's own rules, which the clauses lean on and no cited line carries: which values count as false, that Object.assign copies the own enumerable members of the caller's options and no inherited one, that != null is false exactly for null and undefined, that indexOf on an array of strings compares by strict equality of code units, that startsWith and the expression /^(?:RS|PS|ES)/ test a prefix of code units, that includes at line 135 compares by its own equality, and that reading a property of null or undefined raises TypeError. Work that would establish it: A cited reading of the ECMAScript specification at the edition the run's Node implements, or a model of these operations.
- Not established: Which of the two tests raised the TypeError of clause 11: the outcome keyTypeReadRaised does not carry it, so no equation of the replay shows it; the run reads the line from the exception's first stack frame, whose text is the runtime's, and records it beside the case. Work that would establish it: The test as a field of the outcome, or one constructor for each.
- Not established: That the run observes the two key-making calls by putting recorders in their place on the crypto module before the library is loaded, Buffer.from by putting a recorder in the place of the property from of the global Buffer for the window of each call of verify, and the step after line 152 by putting a recorder in the place of verify on the module the library's name jws reads, which changes nothing only if the library reads them where the run replaced them. Work that would establish it: Recording from the runtime's own call events.
- Not established: The window of the Buffer.from recorder: it stands for the whole call of verify, which also runs lines 22-99 (with decode and its delegate jws.decode) and, through their recorders, the two real key-making functions; a call with exactly one argument made by any of these is not told apart from line 125's own, and its string makes a row as line 125's would. Work that would establish it: A recorder that reads the calling line from the stack, as the run reads it for clause 11, or recording from the runtime's own call events.
- Not established: The exit of clause 12 as the run reads it: with the recorder in the place of jws.verify and allowInvalidAsymmetricKeyTypes true, every call that goes on throws the driver's sentinel whichever key it goes on with, so the key of the outcome checked is read from the recorder's call record (its third argument, and the alg from its second) and not from what the call returns or throws; agreement on that exit is agreement with that reading of the library's inside at the release the case ran on. Work that would establish it: Nodes for lines 154-172, whose own outcomes show which key went on.
- Not established: An options.algorithms array of another make: a proxy, an object with another prototype than Array.prototype, an array with an own indexOf, with an index below its length that is absent or an accessor, or holding a String object; and a caller's options with an own member named __proto__, through which the copy of line 32 gains another prototype. Clause 0 leaves each out; line 144 calls the value's own indexOf, which then reads what the caller put there. Work that would establish it: A statement over the reads indexOf makes of such a value, with cases.
- Not established: A key on which the test of line 120 runs code of the caller (a proxy on its prototype chain), and a value that passes the test and whose type or asymmetricKeyType gives another value at a later read of the decision. Clause 0 leaves each out; lines 133, 148 and 150 read type and lines 135 and 137 read asymmetricKeyType, each anew. Work that would establish it: A statement of the decision over each read, with cases.
- Not established: A callable at a parameter place (the createPublicKey or the createSecretKey line 9 bound, or the property from of the global Buffer) that answers with another kind of value than clause 0 lists or that changes an object clause 0 fixes; a platform method of clause 0's list replaced; and code that changes the caller's array or the key while the decision runs. Clause 0 leaves each out, whatever it changes. Work that would establish it: A statement of the decision over the state at each of its steps, with cases.
- Not established: Which core definitions the entry point reaches beyond this file's own, List.contains, List.isPrefixOf and equality on lists and on the tables' keys among them, and how each recurses: no listing of them is in this folder. Work that would establish it: The checker's own listing of what verifyAlgRun reaches, with each definition's form of recursion.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Conformance

Not run. The case list and the run's record are later commits; every conformance field in CITATION.json is empty and `validated_releases` is empty.
