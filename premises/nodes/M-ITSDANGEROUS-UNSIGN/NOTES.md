# M-ITSDANGEROUS-UNSIGN: a Lean model of itsdangerous 2.2.0 `Signer.unsign`

File: `grammar/ItsdangerousUnsign.lean` (module `grammar.ItsdangerousUnsign`, namespace
`Assure.ItsdangerousUnsign`), imports nothing beyond `Init`. Sources and lines: `CITATION.json` (the release's
sdist, `src/itsdangerous/signer.py`, `encoding.py` and `exc.py`). The row is in `ROWS.json` and in the ledger, `premises/PREMISES.json`.

## The surface

One call `unsign(signed_value)` on an instance of the class `Signer` and of no subclass, as the constructor returns it
when it is given the keys, the salt, the separator and the derivation name and is left to the defaults the release's
lines give for its digest and its algorithm, with nothing assigned on it since. The scope clause, C0, goes on in these
words: "and, of such calls, only about one whose argument is of the interpreter's own type `str` or `bytes` and of no
subclass, on an instance whose separator, salt and every base key are of the type `bytes` and of no subclass and whose
derivation name is of the type `str` and of no subclass and holds no surrogate code point (U+D800 to U+DFFF). By those
lines, on such an instance the digest of clauses 3b and 3c is the interpreter's SHA-1, `hashlib.sha1`, and the HMAC of
clause 3d and the MAC of clause 3a are the interpreter's HMAC, `hmac.new`, with that digest. Only a call made in a
process in which those two return, for the arguments the release's lines give them, is spoken of. Only a call in
which, of the functions it asks outside the release's lines, each of these five, the interpreter's UTF-8 encoder, the
URL-safe decoder of clause 3, the digest of clauses 3b and 3c, the HMAC of clause 3d and the MAC of clause 3a, gives
one input one answer at each of its calls is spoken of. Of those calls the clauses are about one whose outcome is
fixed by that argument, that instance, the release's bytes and the interpreter's release, and by nothing else." And
it ends: "Of a call whose outcome anything else fixes, the clauses say nothing."
The instance's data are `sep` (bytes; not empty as the constructor returns it), the
key list (`secret_keys`, oldest first, possibly empty; each element is called a base key here), `salt` and the
derivation name `key_derivation` (a text; an absent name has become `django-concat`). In the Lean, `sep`, `salt`
and `keys` are those attributes, `keys` in the constructor's order, and `name` is the derivation name.

## The statement

The clauses are in `CITATION.json` (`statement`), each with its citations. In short:

- C0. The subject: one call of `Signer.unsign` on an instance of the class `Signer` and of no subclass, as the
  constructor returns it when it is given the keys, the salt, the separator and the derivation name and is left
  to the defaults the release's lines give for its digest and its algorithm, with nothing assigned on it since;
  whose argument, separator, salt, base keys and derivation name are of the interpreter's own types and of no
  subclass, the name
  holding no surrogate code point; made in a process in which the interpreter's SHA-1 and HMAC return for the
  arguments the release's lines give them; in which the encoder, the decoder, the digest, the HMAC and the MAC
  each give one input one answer at each of their calls; and whose outcome is fixed by that argument, that
  instance, the
  release's bytes and the interpreter's release, and by nothing else. Bytes are taken as they are; a text is
  encoded in strict UTF-8, and an encoder error ends the call.
- C1. No separator in the bytes: refused (`BadSignature` raised), with no payload.
- C2. Otherwise the split at the last occurrence of the separator (`IsLastSplit`).
- C3. The signature text is padded with `=` to the least multiple of four not below its length and decoded; a
  decoder error refuses.
- C3a. Empty key list: refused. Non-empty with a known name: accepted exactly when some base key's derived key
  gives a MAC of the value equal to the decoded signature; otherwise refused.
- C3b to C3e. The derived key under `concat`, `django-concat`, `hmac` and `none`.
- C4. Any other name (exact comparison) raises `TypeError` once the decoder has returned and the key list is
  non-empty.
- C5. Accepted returns the value; a refusal after the split is a `BadSignature` that carries the value as payload.

### Notes on the statement

- C0 names the call the clauses are about, so the row's sentence names it too. It cites the lines where the call
  looks `verify_signature`, `derive_key` and the algorithm's comparison up on the instance (signer.py 253 and
  237-239), the comparison itself (signer.py 24-28), and the lines by which an instance made with the
  constructor's own defaults holds the release's SHA-1 digest and an `HMACAlgorithm` over it (signer.py 40-45,
  56-64, 120, 129-137 and 165-173).
- The outcomes carry the library's own classes. A refusal is `BadSignature` raised: C1 and C5 name it at the two
  lines that raise it (signer.py 249 and 256). The error of C4 is the `TypeError` of signer.py 213. The error of C0
  is whatever the encoder raises; nothing in `unsign` catches it.
- The literals `=`, `concat`, `django-concat`, `hmac`, `none` and `signer` stand between backticks in the clause
  texts. `none` in C3e and C4 is the four-letter text. An absent name is another thing: before any call
  the constructor has replaced it with the class's default, `django-concat` for `Signer` (signer.py 127 and
  160-161).
- C3: `base64_decode` leaves a bytes signature text as it is (encoding.py 32; inside `unsign` the signature text is
  always bytes), appends `-len % 4` bytes `=` (encoding.py 33: none when the length is already a multiple of four),
  and hands the padded text to the decoder (encoding.py 36).
- The docstrings at signer.py 90-93 and 122-124 name three derivations, but the code at 210-211 accepts a fourth,
  `none`; the code wins, and C3e is a clause.
- The lines that bind the statement's nouns to the instance are cited under the clause that uses each: the key
  list (signer.py 67-73, 138-143) and the digest and the algorithm (40-45, 54, 120, 165-173) under C3a, the
  separator and its check (144-151) under C1, the salt (153-158) under C3b, the default name (127, 160-163) under
  C4.

The order in which the source walks the key list (newest first, stopping at the first match, signer.py 236-240)
is not a clause: no outcome shows it. It is a fact about the program (`verifyLoop` over `keys.reverse`), and it
decides which parameter answers a run consults.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows. In this clause each condition is said by a sentence that itself restricts the clauses to calls of which it is so, and the clause has no closing sentence that does so for the others. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts, or by one row that says the footing of each half. The lines were read from src/itsdangerous/signer.py 1-16, 20-66, 100-213, 225-257 and src/itsdangerous/encoding.py 9-18 of the pinned 2.2.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The clauses are about one call of `Signer.unsign` on an instance of the class `Signer` and of no subclass," | condition, explicit | signer.py 244-246 name the method; 129-137 the constructor |
| 1, second part | "and, of such calls, only about one whose argument is of the interpreter's own type `str` or `bytes` and of no subclass," | condition, explicit, what the call is handed and what the instance holds |  |
| 2 | "By those lines, on such an instance the digest of clauses 3b and 3c is the interpreter's SHA-1," | shown, for the two names the lines reach, `hashlib.sha1` and `hmac.new`; that what stands at those names is the interpreter's own no line shows: it follows from those lines together with sentence 5's restriction, a call where anything else stands there being one the clause does not speak of | signer.py 40-45, 56-64, 120-120, 165-173, 206-209 |
| 3 | "Only a call made in a process in which those two return," | condition, explicit |  |
| 4 | "Only a call in which, of the functions it asks outside the release's lines, each of these five," | condition, explicit |  |
| 5 | "Of those calls the clauses are about one whose outcome is fixed by that argument, that instance," | condition, explicit |  |
| 6, first part | "A bytes input to that call is taken as it is;" | shown, that the name `want_bytes` in the method's first line is the function of encoding.py 11-17 follows from the signer module's import of it, a line the node does not cite, together with sentence 5's restriction | encoding.py 11-17; signer.py 244-246 |
| 6, second part | "a text input is encoded by the interpreter's UTF-8 encoder in strict mode," | shown, for the call the lines make and its two default arguments; that the encoder is the interpreter's own follows from those lines together with sentence 1's restriction of the argument to the type `str` and no subclass; the name `want_bytes`, as in the first part | encoding.py 11-17; signer.py 244-246 |
| 6, third part | "and if the encoder raises, the call ends in the encoder's exception, neither acceptance nor refusal." | shown, no line between the encoder's call and the end of `unsign` catches an exception; that an exception no line catches leaves the call is the interpreter's own; "neither acceptance nor refusal" is how the statement names that outcome; the name `want_bytes`, as in the first part | encoding.py 11-17; signer.py 244-246 |
| 7 | "The clauses below are over the resulting bytes." | treatment |  |
| 8 | "Of a call whose outcome anything else fixes, the clauses say nothing." | condition, explicit |  |

## The model

Shared definitions (used by both the Prop and the program, transcribed from the cited lines):

- `Derivation.ofName`: exactly `concat`, `django-concat`, `hmac`, `none` map to `concat`, `djangoConcat`,
  `hmac`, `identity`; every other string (another letter case, the empty string) maps to `unknown`.
- `deriveKey dig hmacSalt d salt skey`: `concat` gives `dig (salt ++ skey)`; `djangoConcat` gives
  `dig (salt ++ signerWord ++ skey)`; `hmac` gives `hmacSalt skey salt`; `identity` gives `skey`; `unknown` gives
  `none`.
- `padSig s = s ++ List.replicate ((4 - s.length % 4) % 4) padByte`.
- `signerWord = [115, 105, 103, 110, 101, 114]` (the six bytes `signer`) and `padByte = 61` (the byte `=`). Both
  are `list(b'signer')` and `list(b'=')` as Python's standard library computes them. The example byte lists below were computed the same way
  (`list(b'xbaabab')`, `list(b'xaaab')`), and their expected splits with `bytes.rsplit`.

Both the Prop and the program read these tables, so the join `unsign_iff` compares them with nothing. They are
hand transcriptions of signer.py 200-213 and encoding.py 33. Three theorems state them apart from their
definitions, with the names and the bytes written out, so that a wrong name, byte or pad count in a table fails a
theorem: `padSig_spec`, `Derivation.ofName_spec` and `deriveKey_spec` (their statements are under Theorems below).

The Prop (written from the clauses, the clause number beside each case):

- `IsLastSplit sep v pre sig := v = pre ++ sep ++ sig ∧ ¬ sep <:+: sep.tail ++ sig` (C2).
- `Accepts dig hmacSalt mac d salt keys v m := ∃ k, k ∈ keys ∧ ∃ key, deriveKey dig hmacSalt d salt k = some key
  ∧ mac key v = m` (C3a).
- `AfterSplit dec dig hmacSalt mac name salt keys v s o` (C3 to C5): `dec (padSig s) = none ∧ o = refused v`, or
  `dec (padSig s) = some m` and one of: `keys = [] ∧ o = refused v`; `keys ≠ [] ∧ ofName name = unknown ∧
  o = derivationError`; `keys ≠ [] ∧ ofName name ≠ unknown` and (`Accepts … ∧ o = accepted v` or
  `¬ Accepts … ∧ o = refused v`).
- `UnsignsBytes … b o` (C1, C2): `¬ sep <:+: b ∧ o = noSeparator`, or `∃ v s, IsLastSplit sep b v s ∧
  AfterSplit … v s o`.
- `Unsigns utf8 dec dig hmacSalt mac name salt sep keys inp o` (C0): for `Input.bytes b`, `UnsignsBytes … b o`;
  for `Input.text cps`, `utf8 cps = none ∧ o = encodeError` or `∃ b, utf8 cps = some b ∧ UnsignsBytes … b o`.
  The order of the key list does not appear in the Prop.

The program (written from signer.py 244-256 and 227-242, separately from the Prop):

- `occurs sep b`: bytes containment (signer.py 248), by recursion on `b` with `List.isPrefixOf`.
- `splitLast sep v`: recursion on `v` from the left that prefers the tail's split and otherwise tests whether the
  separator is a prefix (signer.py 251, `rsplit(sep, 1)`).
- `verifyLoop`: the loop of signer.py 236-242 over a list of base keys: derive (an unknown name is `none`, the
  error), compare, stop at the first match.
- `verifySignature`: pad and decode (a decoder error is `some false`), then `verifyLoop` over `keys.reverse`.
- `afterSplit`, `unsignBytes`, `unsign`: signer.py 253-256, 248-251, 246.

Parameters (arguments of `Unsigns` and `unsign`, in this order): `utf8` the text encoder (`none` when it
raises; `str.encode` strict UTF-8, encoding.py 15); `dec` the standard library's `urlsafe_b64decode` applied to
the padded signature text (`none` when it raises; signer.py 231 catches every `Exception`); `dig x` the digest
`digest_method(x).digest()` (signer.py 201, 204); `hmacSalt skey salt` the HMAC keyed by the base key over the
salt (signer.py 207-209); `mac key value` the MAC `algorithm.get_signature(key, value)` (signer.py 28, 62-64).
For `sign` only: `enc`, the library's `base64_encode` (encoding.py 20-25), taken whole. Three interpreter
operations are read into the model as definitions: bytes containment as `occurs` (contiguous occurrence),
`rsplit(sep, 1)` as `splitLast`, `hmac.compare_digest` as equality of two byte lists. Each is a Not established
item below. No theorem assumes any property of a parameter, except `unsign_sign`, whose hypothesis on `dec` is
written in its statement.

## The interface for the conformance run

```lean
def unsignTable
    (utf8T : List (List Nat × Option (List UInt8))) (utf8D : Option (List UInt8))
    (decT : List (List UInt8 × Option (List UInt8))) (decD : Option (List UInt8))
    (digT : List (List UInt8 × List UInt8)) (digD : List UInt8)
    (hmacSaltT : List ((List UInt8 × List UInt8) × List UInt8)) (hmacSaltD : List UInt8)
    (macT : List ((List UInt8 × List UInt8) × List UInt8)) (macD : List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8) : Outcome
```

`unsign` with each parameter read from its association list by `List.lookup`, falling back to the default beside
it. The keys of the tables:

- `utf8T`: the code-point list of the text input.
- `decT`: the padded signature text, the argument of `urlsafe_b64decode` (encoding.py 36, after the pad at line
  33); the value is `none` when it raises.
- `digT`: the digest's whole input (`salt + secret_key` at signer.py 201, `salt + b"signer" + secret_key` at 204).
- `hmacSaltT`: the pair (base key, salt).
- `macT`: the pair (derived key, value).

The input is `Input.text cps` when `text = some cps` and `Input.bytes bytes` otherwise. Because the program walks
`keys.reverse` and stops at the first match, it consults only the answers the real call asked for. `macD` must
differ from every decoded signature in the case's `decT`: a missed MAC entry would otherwise read as a match.

Outcome mapping from the real library:

- a returned bytes value `v`: `Outcome.accepted v`;
- `BadSignature` whose `payload is None`: `Outcome.noSeparator`;
- `BadSignature` with a bytes payload `p` (the empty bytes included): `Outcome.refused p`;
- the `TypeError` of signer.py 213 (`Unknown key derivation method`): `Outcome.derivationError`;
- the encoder's exception at signer.py 246 (`UnicodeEncodeError`): `Outcome.encodeError`.

The file's own recursive definitions (`splitLast`, `occurs`, `verifyLoop`, and `occursIn`, which `unsignTable`
does not reach) each call themselves on the tail of a matched list, and the file uses no `partial`,
`termination_by` or `decreasing_by`. Beyond them `unsignTable`
reaches these core definitions: `List.isPrefixOf`, `List.isEmpty`, `List.reverse`, `List.drop`, `List.length`,
`List.replicate`, `List.append`, `List.lookup` and `Option.getD`; `%` and `-` on naturals (in `padSig`); equality
of a `String` with four literals (in `Derivation.ofName`); and equality tests on lists, pairs, `UInt8` and `Nat`
(in the lookups, the prefix test and the MAC comparison). How the kernel reduces these is a Not established item
below; the run's kernel replay closed every equation of the 132 cases.

## The case list and the run

`CASES.json` holds 132 cases: each case's inputs and, beside them, its author's labels (`class`, and `clauses`, the
clause sides the author expects of it), and 62 carried signature texts with their inputs. No outcome is named from a
label: the run checks the carried signature texts before any case and lists the cases whose observed sides differ
from their labels, over the ten clauses whose side it tells (C0, C1, C3, C3a to C3e, C4 and C5), and none did. It
tells no side of C2: the label of the 114 cases that carry one is compared with nothing. Where the cut fell in those
cases is tested by the replay's equations alone: in each the decoder's one recorded key is the text after the last
separator, padded; 110 of them hold a miss equation on that row, and the four refusals with an empty key list hold
none.

`CONFORMANCE-220.json` is the record of one run and `OBSERVED-220.json` holds what that run observed.
`CONFORMANCE.json` names both by sha256, beside the sha256 each had as the run wrote it. They are in this folder as
the run wrote them but for one substitution, which `CONFORMANCE.json` states: two absolute paths of folders on the
machine the run was made on are written `<job>` and `<python>`, in the four entries of `sys_path` in each file. The
run was made once, of release 2.2.0, on the interpreter the record names (CPython 3.14.8, started isolated and
without the site module, with no module loaded from outside its standard library and the package), over the case
list and the Lean file as the tree holds them: the record names each by its sha256. The replay file, its map and
Lean's output are not in the tree; `CONFORMANCE.json` gives the sha256 of each. This record takes the place of the
record of an earlier run, which was made over the case list's earlier bytes.

What the run did. Each case was run twice, on two instances built from the case's keys, salt, separator and
derivation name. The plain run comes first: an instance left to the constructor's own defaults for the digest and
the algorithm, with nothing put in any callable's place, and one call of `Signer.unsign` on it. That is an instance
and a call the scope clause speaks of. The recorded run follows: an instance whose constructor was given a recording
digest and a recording algorithm, with three names of the release's two modules replaced for the span of the call;
the scope clause leaves that instance out, and its tables are what the model is replayed on. The record is written
only where each case's plain outcome is its recorded outcome, and the 132 were equal. Lean's kernel then checked each
case's equations: one on the outcome, one on the domain, and the miss equations described next. All 132 cases agree
and all are inside the domain; 85 of them end in a raise of the library (62 a `BadSignature`, 15 a `TypeError`, 8 a
`UnicodeEncodeError`) and 47 return. Each of the domain's seven bounds on a size or a code point has a case sitting on it. A
planted equation that must fail is in the replay file and outside the counts; Lean's output holds one error, that
equation's.

What agreement shows. The model reads the five outside functions from the run's tables, and a lookup that finds no row
answers a default the replay chooses. The defaults are chosen case by case against the case's outcome, so that one
missed lookup cannot end where the case ends. For each recorded row the replay also holds one more equation, with that
row taken out, which closes only if the outcome changes: 307 such equations close. A row the run recorded twice with
one answer is one row here: in the case `c3a-same-key-twice-refused` the digest's row and the MAC's row were each so
recorded, so the observed file holds 337 rows and the replay counts 335. Each of the 37 cases refused on a mismatch
has a second outcome equation under other defaults, so that a missed decoder together with a missed MAC cannot end in
the refusal either. A case agrees only if all its equations close. For 28 recorded rows in 8 cases no default can make
a miss count, and no equation is written for them; a limit below says which and why.

What the folder does not say. `CITATION.json` lists no validated release, and its conformance values for release
2.2.0 are empty. Nothing in this folder says more of the record than this section and the Not established items
below.

## The domain

`inDomain name salt sep keys text bytes` is the conjunction of nine tests. Each is listed here as it stands in the
Lean file, in the file's order, beside the item of the Not established section below that goes with it (the item
is named by its first words):

- `!sep.isEmpty`: the separator is not empty. Item: "An empty separator."
- `decide (sep.length ≤ 16)`: the separator is at most 16 bytes. Item: "Inputs above the size bounds of
  `inDomain`".
- `!occursIn sep alphabet`: the separator does not occur in the alphabet as a contiguous run. Item: "A separator
  that occurs as a contiguous run in the alphabet".
- `decide (salt.length ≤ 256)`: the salt is at most 256 bytes. Item: "Inputs above the size bounds of `inDomain`".
- `decide (keys.length ≤ 8)`: there are at most 8 base keys. Item: "Inputs above the size bounds of `inDomain`".
- `keys.all (fun k => decide (k.length ≤ 256))`: each base key is at most 256 bytes. Item: "Inputs above the size
  bounds of `inDomain`".
- `decide (bytes.length ≤ 2048)`: the `bytes` argument is at most 2048 bytes. Item: "Inputs above the size bounds
  of `inDomain`".
- `decide ((text.getD []).length ≤ 2048)`: the `text` argument, when given, is at most 2048 code points. Item:
  "Inputs above the size bounds of `inDomain`".
- `(text.getD []).all (fun c => decide (c < 1114112))`: each number of the `text` argument, when given, is below
  1114112. Item: "A `text` argument that holds a number of 1114112 or above."

Two things the list above does not show. The first test is implied by the third (`occursIn [] l` is true for every
list), so an empty separator is outside the domain by both and falls under both items. And the tests on `bytes` and
on `text` are made together whichever of the two the call uses: an input whose unused argument is above its bound
is outside the domain, though it stands for the same call as the input with that argument empty; a case gives the
unused argument as empty.

The surface's thresholds inside these bounds, which a case list has to straddle: the separator in the input's
bytes absent, once, and more than once; a text input the encoder takes against one it refuses; the length of the
signature text modulo four; a decoder that returns against one that raises; the key list empty, of one base key,
and of several; a signature that matches under some base key against under none; a derivation name that is one of
the four against any other; and where an unknown name is an error against where it is not.

The name is not bounded. `inDomain` reads the input alone. `inDomain_sep` shows that it implies `sep ≠ []`,
the one hypothesis the join `unsign_iff` carries on the input. `splitLast_iff` carries the same one, and
`accept_perm` carries it beside its permutation hypothesis. `unsign_sign` and `isLastSplit_greatest` carry
hypotheses of their own, written in their statements; the domain does not imply those.

The third test reads two definitions of the same section of the file, `alphabet` and `occursIn`; they and their
theorems are under Theorems below.

In the file, `inDomain` and `inDomain_sep` stand before the section on signing: `sign`, `unsign_sign` and
`isLastSplit_greatest` come after them. Nothing after `inDomain_sep` reads `inDomain`, and it is a hypothesis of
no theorem but `inDomain_sep`.

## Theorems (quantified over every input and every parameter they name, but for two closed facts)

Each statement is the Lean file's text. Two of them have no variable and are closed by `decide` on a closed
constant: `alphabet_spec` (the 65 typed bytes against their description) and `default_sep_admitted` (the library's
default separator is not in the alphabet). Neither is used by the join.

The shared tables, each stated apart from its definition. The pad of C3 is fewer than four bytes 61 (the byte `=`)
and brings the length to a multiple of four:

```lean
theorem padSig_spec (s : List UInt8) :
    ∃ n, n < 4 ∧ padSig s = s ++ List.replicate n 61 ∧ (padSig s).length % 4 = 0
```

Each of the four derivation names is compared exactly, and every other name is `unknown`:

```lean
theorem Derivation.ofName_spec (name : String) :
    (Derivation.ofName name = .concat ↔ name = "concat") ∧
    (Derivation.ofName name = .djangoConcat ↔ name = "django-concat") ∧
    (Derivation.ofName name = .hmac ↔ name = "hmac") ∧
    (Derivation.ofName name = .identity ↔ name = "none") ∧
    (Derivation.ofName name = .unknown ↔
      name ≠ "concat" ∧ name ≠ "django-concat" ∧ name ≠ "hmac" ∧ name ≠ "none")
```

The derived key of C3b to C3e and the unknown name of C4, one equation each, with the six bytes `signer` written
out:

```lean
theorem deriveKey_spec (dig : List UInt8 → List UInt8) (hmacSalt : List UInt8 → List UInt8 → List UInt8)
    (salt skey : List UInt8) :
    deriveKey dig hmacSalt .concat salt skey = some (dig (salt ++ skey)) ∧
    deriveKey dig hmacSalt .djangoConcat salt skey = some (dig (salt ++ [115, 105, 103, 110, 101, 114] ++ skey)) ∧
    deriveKey dig hmacSalt .hmac salt skey = some (hmacSalt skey salt) ∧
    deriveKey dig hmacSalt .identity salt skey = some skey ∧
    deriveKey dig hmacSalt .unknown salt skey = none
```

The split join:

```lean
theorem splitLast_iff (sep v : List UInt8) (hsep : sep ≠ []) :
    (∀ pre sig, splitLast sep v = some (pre, sig) ↔ IsLastSplit sep v pre sig) ∧
    (splitLast sep v = none ↔ ¬ sep <:+: v)
```

The join:

```lean
theorem unsign_iff
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (inp : Input) (o : Outcome) (hsep : sep ≠ []) :
    unsign utf8 dec dig hmacSalt mac name salt sep keys inp = o ↔
      Unsigns utf8 dec dig hmacSalt mac name salt sep keys inp o
```

The outcome does not change under a permutation of the key list, for every derivation name:

```lean
theorem accept_perm
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys keys' : List (List UInt8))
    (inp : Input) (hsep : sep ≠ []) (hperm : keys.Perm keys') :
    unsign utf8 dec dig hmacSalt mac name salt sep keys inp =
      unsign utf8 dec dig hmacSalt mac name salt sep keys' inp
```

The domain implies the join's hypothesis:

```lean
theorem inDomain_sep (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8)
    (h : inDomain name salt sep keys text bytes = true) : sep ≠ []
```

The domain's alphabet test, `!occursIn sep alphabet`, reads two definitions:

- `alphabet`: the 65 bytes written out as numbers: 97 to 122, then 65 to 90, then 48 to 57, then 45, 95, 61.
- `occursIn sep l`: whether `sep` occurs in `l` as a contiguous run, by recursion on `l` with `List.isPrefixOf`.

The alphabet against its description (26 bytes from 97, 26 from 65, 10 from 48, then 45, 95, 61):

```lean
theorem alphabet_spec :
    alphabet = (List.range 26).map (fun i => (97 + i).toUInt8) ++ (List.range 26).map (fun i => (65 + i).toUInt8) ++
      (List.range 10).map (fun i => (48 + i).toUInt8) ++ [45, 95, 61]
```

`occursIn` is contiguous occurrence:

```lean
theorem occursIn_iff (sep l : List UInt8) : occursIn sep l = true ↔ sep <:+: l
```

The one byte 46 (`.`, the default separator, signer.py 133) does not occur in the alphabet:

```lean
theorem default_sep_admitted : occursIn [46] alphabet = false
```

Signing, then unsigning:

```lean
theorem unsign_sign
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (enc dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8)) (value s : List UInt8)
    (hsign : sign enc dig hmacSalt mac name salt sep keys value = some (value ++ sep ++ s))
    (hdec : ∀ m : List UInt8, dec (padSig (enc m)) = some m)
    (hsep : ¬ sep <:+: sep.tail ++ s) :
    unsign utf8 dec dig hmacSalt mac name salt sep keys (Input.bytes (value ++ sep ++ s)) =
      Outcome.accepted value
```

`sign` returns `none` for an empty key list or an unknown name, otherwise `value ++ sep ++ enc (mac key value)`
with `key` derived from the last base key (signer.py 195-196, 215-225). `hsep` also gives `sep ≠ []`, so no
separate hypothesis is needed.

The split of C2 is the occurrence with the greatest start:

```lean
theorem isLastSplit_greatest (sep v pre sig pre' sig' : List UInt8)
    (h : IsLastSplit sep v pre sig) (h' : v = pre' ++ sep ++ sig') :
    pre'.length ≤ pre.length
```

Helper theorems: `occurs_iff`, `verifyLoop_unknown`, `verifyLoop_known`, `accepts_reverse`, `afterSplit_iff`,
`unsignBytes_iff`, `unsignsBytes_congr`. Axioms: `propext`, `Quot.sound`, `Classical.choice` at most. No
hypothesis written in the signatures above is unused, so none was dropped. There are no open goals.

The helper theorems' statements:

```lean
theorem occurs_iff (sep b : List UInt8) : occurs sep b = true ↔ sep <:+: b
```

```lean
theorem verifyLoop_unknown (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (salt v m : List UInt8)
    (ks : List (List UInt8)) (h : ks ≠ []) :
    verifyLoop dig hmacSalt mac .unknown salt v m ks = none
```

```lean
theorem verifyLoop_known (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (d : Derivation) (hd : d ≠ .unknown)
    (salt v m : List UInt8) (ks : List (List UInt8)) :
    ∃ r, verifyLoop dig hmacSalt mac d salt v m ks = some r ∧
      (r = true ↔ Accepts dig hmacSalt mac d salt ks v m)
```

```lean
theorem accepts_reverse (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (d : Derivation)
    (salt : List UInt8) (ks : List (List UInt8)) (v m : List UInt8) :
    Accepts dig hmacSalt mac d salt ks.reverse v m ↔ Accepts dig hmacSalt mac d salt ks v m
```

```lean
theorem afterSplit_iff (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt : List UInt8) (keys : List (List UInt8)) (v s : List UInt8) (o : Outcome) :
    afterSplit dec dig hmacSalt mac name salt keys v s = o ↔
      AfterSplit dec dig hmacSalt mac name salt keys v s o
```

```lean
theorem unsignBytes_iff (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8)) (b : List UInt8) (o : Outcome)
    (hsep : sep ≠ []) :
    unsignBytes dec dig hmacSalt mac name salt sep keys b = o ↔
      UnsignsBytes dec dig hmacSalt mac name salt sep keys b o
```

```lean
theorem unsignsBytes_congr (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys keys' : List (List UInt8)) (b : List UInt8)
    (o : Outcome) (hnil : keys = [] ↔ keys' = []) (hmem : ∀ k, k ∈ keys ↔ k ∈ keys') :
    UnsignsBytes dec dig hmacSalt mac name salt sep keys b o ↔
      UnsignsBytes dec dig hmacSalt mac name salt sep keys' b o
```

The two `example`s at the end of the Lean file are closed computations of `splitLast` (illustration only; no
theorem depends on them): under the separator `ba`, the bytes `x`, `ba`, `abab` split into `xbaa` and `b` (the
signature text contains the separator); under `aa`, the bytes `x`, `aa`, `ab` split into `xa` and `b`, though
`ab` does not contain `aa` (why `unsign_sign` speaks of the separator's tail).

## Not established

The same items as `CITATION.json` `not_established`, word for word:

- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: What the digest computes (parameter `dig`). By default it is a bare SHA-1: of the salt followed by the base key under `concat`, and of the salt, a fixed word and the base key under `django-concat`, the default name. Work that would establish it: A SHA-1 node.
- Not established: What the HMAC over the salt computes (parameter `hmacSalt`). By default it is HMAC with SHA-1, keyed by the base key, over the salt. Work that would establish it: An HMAC model over the SHA-1 node (proposed under the name M-PY-HMAC; not in the tree at this base).
- Not established: What the MAC computes (parameter `mac`). By default it is HMAC with SHA-1, keyed by the derived key, over the value. Work that would establish it: The same HMAC model over the SHA-1 node (M-PY-HMAC; not in the tree at this base).
- Not established: Which things beyond the four that the scope clause names (the argument, the instance, the release's bytes and the interpreter's release) can fix a call's outcome: the list is not whole. Known: a module-level name that the cited lines read, bound again after import, before the instance is made or after it (the decoder `base64_decode`, the encoder `want_bytes` used on a text argument, the digest comparison `hmac.compare_digest`, and `hashlib` and `hmac` themselves as the signer module names them); the attributes those two modules themselves hold that the lines call (`sha1` of `hashlib`, `new` of `hmac`), bound again before or during the call; the class attribute that gives the default digest (`default_digest_method`, signer.py 120), bound again before the instance is made; an exception for lack of memory or for the depth of the stack; an exception delivered from a signal or set by another thread; a trace, profile, monitoring or audit function. Of a call made after a name or an attribute was so bound the scope clause says nothing, by its sentence on what fixes the outcome: what was bound there is none of the four. Also not established: that the decoder, as imported, raises nothing outside `Exception`; and for which arguments the interpreter's SHA-1 and HMAC return. A call made in a process in which one of those two does not return for the arguments the release's lines give it is outside the scope clause by its own sentence on them: a build without SHA-1 leaves `unsign` by that exception, outside the five outcomes. Work that would establish it: None that closes the list: a use of the premise shows that its own process is none of these, which is the domain as a hypothesis of the claim that uses it. For the two functions, the SHA-1 node, an HMAC node over it and a pin of the interpreter's hash module. For a name or an attribute bound again: one run of each, showing what the release then does.
  When the lines look each of those names up: the class body stores `staticmethod(_lazy_sha1)` as the default digest when it runs (signer.py 120); the constructor puts that default on the instance when the instance is built (165-168) and builds the default algorithm with the same function (170-171, 56-60); `_lazy_sha1` evaluates `hashlib.sha1(string)` at each of its calls (45), which are the askings of the digest during the call; and the lines evaluate `hmac.new(...)` each time they run (63 for the MAC, 207 for the HMAC of the derivation named `hmac`), handing it the instance's digest function. So a binding made at either attribute before the call or during it reaches the call, which is why the list says before or during.
- Not established: That `hmac.compare_digest` on two bytes values is byte equality (read into the model as equality of two byte lists). Work that would establish it: A read of the pinned interpreter's C source.
- Not established: That bytes containment is contiguous occurrence (read into the model as `occurs`, equal to `List.IsInfix` by `occurs_iff`, and a second time in the domain as `occursIn`, equal to it by `occursIn_iff`) and that `rsplit(sep, 1)` cuts at the occurrence with the greatest start (read into the model as `splitLast`). Work that would establish it: A read of the pinned interpreter's bytes search and split source.
- Not established: What the standard library's URL-safe decoder accepts and returns (parameter `dec`), which decides whether two signature texts decode to the same bytes; the answer belongs to an interpreter release. Work that would establish it: A base64url node on top of the base64 node now in the tree, at the interpreter release the run pins.
- Not established: What the text encoder returns and when it raises (parameter `utf8`). Work that would establish it: A model of the interpreter's strict UTF-8 encoder over code points, joined to the tree's UTF-8 node.
- Not established: That the model's `sign` is the library's `Signer.sign`: `sign` has no clause and no conformance case, and `unsign_sign` is a theorem about the model. Work that would establish it: A sign clause with its own cases and entry point.
- Not established: What the library's encoder `base64_encode` returns (parameter `enc`, an argument of `sign` and `unsign_sign` only). No clause and no conformance case reads it. Work that would establish it: A model of the encoder, beside the sign clause.
- Not established: The constructor: the separator check, and how the key list, the salt, the derivation name, the digest and the algorithm reach the instance. The statement starts from the instance's attributes; the join uses only that the separator is non-empty, and the domain also leaves out a separator the check refuses. Work that would establish it: A constructor node; the alphabet string the check searches (`a` to `z`, `A` to `Z`, `0` to `9`, then `-_=`, in that order) is built from the interpreter's `string` module, which the sdist does not carry.
- Not established: Instances the statement leaves out: an instance of any subclass of `Signer`, whatever the subclass defines, the release's own `TimestampSigner` among them (`itsdangerous-2.2.0/src/itsdangerous/timed.py`, sha256 `e91bc332a36e9863317f4f8796969974df4f51042646fad01a994a871ba2bd4b`, line 22; its `unsign` reaches this call through `super().unsign(signed_value)` at its line 89); an instance made by a call of the constructor that gives it a digest or an algorithm (`digest_method` or `algorithm`), or that leaves the salt, the separator or the derivation name to the constructor's defaults; an instance made after the class attribute that gives the default digest (`default_digest_method`, signer.py 120) was bound again; and an instance on which a method name, or an attribute the call reads (`sep`, `salt`, `secret_keys`, `key_derivation`, `digest_method`, `algorithm`), was assigned after construction. The call looks `verify_signature`, `derive_key` and the algorithm's comparison up on the instance and reads those attributes from it, and it walks the instance's own key list as it stands at each step (signer.py 236); a subclass, or a digest or an algorithm of the caller's, can change what any of those is or does with nothing assigned on the instance, so such an instance can accept where clause 3a refuses, or not return. The model has no parameter for the comparison and none for an overridden method. No case of the case list makes, in its plain run, an instance with a digest or an algorithm of the caller's, or with the salt, the separator or the derivation name left to the constructor's defaults. Also left out, by the scope clause's sentence on what fixes the outcome: a call made after a method the call looks up was bound again on a class, after the instance was made: `unsign`, `verify_signature` or `derive_key` on the class `Signer`, or `verify_signature` or `get_signature` on the class of the default algorithm or on the class it extends (signer.py 24-28, 62-64). The class is another object than the instance, and the function bound there is none of the four things the clause names. Work that would establish it: For the release's own timed class: cases on an instance of class exactly `TimestampSigner` that reach this call as its `unsign` does, and a row for them. For an instance made with a digest or an algorithm of the caller's, or with the salt, the separator or the derivation name left to the constructor's defaults: cases whose plain run makes such an instance, and a row for them. For any other subclass: a statement of what it defines. For an instance changed after construction: a statement of the call over the attributes it then holds. For a method bound again on a class: one run of each, showing what the release then does.
- Not established: A separator that occurs as a contiguous run in the alphabet the constructor's check searches (`a`, `ab`, `=` and `-_=` are four). It is outside `inDomain` by the conjunct `!occursIn sep alphabet`, like the empty separator. An input that has it stands for no instance as the constructor returns it: signer.py 146-151 raise when the separator is found in the alphabet, and bytes containment is read as contiguous occurrence (an item above). The conjunct writes the alphabet's 65 bytes out, and `alphabet_spec` ties them to their description (a to z, A to Z, the digits, then `-_=`). That the interpreter's `string.ascii_letters` and `string.digits` are the first 62 of those bytes (encoding.py 42 builds the alphabet from them and the text `-_=`) is read from no pinned file. Work that would establish it: A pin of the lines of the interpreter's `string` module that set `ascii_letters` and `digits`, and the constructor node.
- Not established: Inputs the model's types cannot hold: a `signed_value` that is neither text nor bytes; a derivation name that is not a text, or that holds a lone surrogate; a salt, a separator or a base key that is not bytes (the constructor encodes a text; it keeps a salt other than None, a separator and each element of a key list of any other type as given). Work that would establish it: Wider input types and their cases.
- Not established: An empty separator. It is outside `inDomain` by the conjunct `!sep.isEmpty`; the join `unsign_iff` carries the hypothesis that the separator is not empty, and `inDomain_sep` shows the domain implies it. An input that has it stands for no instance as the constructor returns it: signer.py 146-151 raise when the separator is found in the alphabet. That bytes containment finds an empty bytes value in the alphabet is read from no pinned file. Work that would establish it: A read of the pinned interpreter's bytes search source, and the constructor node.
- Not established: Inputs above the size bounds of `inDomain`, one conjunct for each bound: a separator above 16 bytes; a salt above 256 bytes; more than 8 base keys; a base key above 256 bytes; a `bytes` argument above 2048 bytes; a `text` argument above 2048 code points. The reason for each bound is the cost of evaluating the case in the kernel. The theorems hold at every size; the bounds are where agreement with the library is claimed. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A `text` argument that holds a number of 1114112 or above. It is outside `inDomain` by the conjunct `(text.getD []).all (fun c => decide (c < 1114112))`. The conjunct only keeps the Lean type, a list of naturals, to values that stand for a real input: such a number is not a code point, so a list that holds one stands for no text. Work that would establish it: None: no real input is excluded.
- Not established: That the kernel reduces every core definition `unsignTable` reaches when a case is replayed: `List.length` with `%` and `-` on naturals (in `padSig`), equality of a `String` with four literals (in `Derivation.ofName`), and equality tests on lists, pairs, `UInt8` and `Nat` (in the lookups, the prefix test and the MAC comparison). The same holds of what `inDomain` reaches on each case: `occursIn` over the alphabet's 65 bytes, `List.all`, `Option.getD` and the decision of `≤` and `<` on naturals. The run's kernel replay closed every equation of the 132 cases, so the kernel reduced them on those inputs; nothing in this node shows how it unfolds them, or that it does on another input. Work that would establish it: A read of how the kernel unfolds each definition, or the replay repeated on each new case list.
- Not established: Every release other than 2.2.0, 2.1.2 and 1.1.0 among them. Work that would establish it: Each release's own sdist, its own citations and its own run.
- Not established: That every lookup the model makes on a case is the one the library made, for the rows where no equation can show it. The entry point reads the five outside functions from the run's tables, and a lookup that finds no row answers a default the replay chooses. The replay chooses each case's defaults against that case's outcome and adds, for each recorded row (a row recorded twice with one answer being one row: the digest's row and the MAC's row of the case `c3a-same-key-twice-refused` were), one equation with the row taken out that closes only if the outcome changes: 307 such equations close, and each of the 37 cases refused on a mismatch has a second outcome equation under other defaults. No default can make a miss count for 24 rows in 4 cases accepted by a key other than the newest (the derivation and MAC rows of the keys tried before it: a miss there ends in the same acceptance whatever it answers), nor for the decoder's row in 4 refusals with an empty key list (a raise and a value both end in the refusal). And in 3 accepted cases with more keys than the library tried, that the model asks nothing for the remaining keys is shown by no equation. Work that would establish it: An entry point in which a miss is its own answer, one the library never gives, so that no equation can close on it.
- Not established: How the run records what the functions outside the cited lines answer. Each case is run twice. The plain run puts nothing in any callable's place and records the outcome alone. The recorded run records five tables: the digest and the MAC through the constructor's own `digest_method` and `algorithm` arguments (a function that calls the library's default digest, and an instance of a subclass of the library's `HMACAlgorithm` over that digest whose `get_signature` calls the library's own); the decoder and the salt HMAC through stand-ins for the names `base64` in the encoding module and `hmac` in the signer module; and the text encoder one call up, at the release's own `want_bytes` as the signer module names it, since `str.encode` cannot be replaced. Those three names are put back after the call. The recorded call is also made with every warning let through and kept; none was recorded in any case. A replaced object can change the path the library takes, so each table holds the answers on the path the recorded run's objects gave; that the plain run's functions gave the same answers is shown only by the two outcomes being equal in each of the 132 cases. Work that would establish it: Observation from the interpreter's own call and return events, with nothing put in a callable's place, under a call description that the base's own harness runs.
- Not established: Agreement on a second run. The record is of one run, made once; nothing in this folder shows that a repeated run writes the same record. Work that would establish it: The run repeated, with its record compared with this one file by file.
- Not established: Every interpreter other than the run's (CPython 3.14.8 with OpenSSL 3.0.13). The answers of the five functions the model takes as parameters come from the interpreter's own library (its text encoder, its URL-safe decoder, its SHA-1 and its HMAC), the three operations read into the model as definitions are the interpreter's, and the 132 cases were run on that one. Work that would establish it: The run repeated on each interpreter release for which agreement is claimed.
- Not established: A call in which a function outside the release's lines answers one input two ways: an encoder, a decoder, a digest, an HMAC or a MAC that is asked twice with one input within the call and answers differently. The scope clause leaves such a call out, the model taking each of the five as one function of its input, which the entry point reads from one table. Beside the five the call asks the comparison `hmac.compare_digest` at signer.py 28, once for each key tried; the model reads it as equality of two byte lists, which the item on that comparison holds as not established. In the recorded run one case asks the digest, the MAC and the comparison twice with one input, and each answered alike both times. Work that would establish it: A model in which each outside function is asked by the place of its call, with cases in which two answers differ.
