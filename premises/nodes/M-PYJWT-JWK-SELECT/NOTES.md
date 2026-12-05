# M-PYJWT-JWK-SELECT: PyJWT's key-set client, the choice of a key by its key id

File: `grammar/PyJwtJwkSelect.lean` (module `grammar.PyJwtJwkSelect`, namespace `Assure.PyJwtJwkSelect`, no
imports: core only). Library and release: `CITATION.json` (PyPI `PyJWT` 2.15.1, its own sdist; the cited files are
`pyjwt-2.15.1/jwt/jwks_client.py`, `pyjwt-2.15.1/jwt/api_jwk.py` and `pyjwt-2.15.1/jwt/exceptions.py`). Proposed
rows: `ROWS.json`.

Surface: the choice of a key by its key id in `PyJWKClient.get_signing_key`, with the filter of
`get_signing_keys`, the match of `match_kid`, the cooldown test and the one forced read: which key the method
returns for a key id and what it raises otherwise.

## The statement

The clauses are `CITATION.json`'s `statement`, C0 to C11, and the row's `statement` in `ROWS.json` is the same text.
Clause 0 sets the scope; clauses 1 to 11 stand in the order a run takes them. Clauses 2, 4 and 6 end in no exit of
their own: each states a step later clauses rest on (the filter, the match, the cooldown test). Lines below are of
`jwt/jwks_client.py` unless another file is named; in `CITATION.json` each range is one citation entry.

| clause | what it says | cited lines |
|---|---|---|
| C0 | scope: one run of the method's body on a constructed instance; the two parameters; the kinds of the inputs; the exact comparison of the cooldown test | 35-46, 113, 117-128, 130-139, 141-145, 263, 277, 282-287, 290; `api_jwk.py` 19-137 |
| C1 | the first read, and its raise leaving the call | 277-278, 234, 247 |
| C2 | the filter: use None or `sig`, key id that counts as true | 248, 250-256, 261; `api_jwk.py` 123-137 |
| C3 | first filtered list empty: `PyJWKClientError` | 278, 248, 258-259; `exceptions.py` 1-6, 96-97 |
| C4 | the match: first key whose id equals `kid` | 315-316, 326-333; `api_jwk.py` 123-129 |
| C5 | a match in the first read's list is returned | 279, 281, 298; `api_jwk.py` 19-137 |
| C6 | the cooldown test, and when it reads the clock | 281-287 |
| C7 | cooling down: `PyJWKClientError`, no forced read | 288, 293-296; `exceptions.py` 1-6, 96-97 |
| C8 | the forced read, and its raise leaving the call | 288-289, 234, 247 |
| C9 | forced filtered list empty: `PyJWKClientError` | 289, 248, 258-259; `exceptions.py` 1-6, 96-97 |
| C10 | a match in the forced read's list is returned | 291, 293, 298; `api_jwk.py` 19-137 |
| C11 | no match after the forced read: `PyJWKClientError` | 291, 293-296; `exceptions.py` 1-6, 96-97 |

The two messages, exactly as their source lines give them: line 259, `"The JWKS endpoint did not contain any
signing keys"`; lines 294-296, `f'Unable to find a signing key that matches: "{kid}"'`.

### How the clauses word the source

Each clause was read against the bytes of the cited lines of release 2.15.1 (file sha256s in `CITATION.json`).
The filter's test in `_get_signing_keys_from_jwk_set`
(`jwk_set_key.public_key_use in ["sig", None] and jwk_set_key.key_id`, 255), the match in `match_kid`
(`key.key_id == kid` with `break`, 328-331), the order of the three operands of the cooldown test (283-286), the
forced read and the stamp's write (289-290), both messages, the constructor's defaults (38, 40, 45) and the class
of `PyJWKClientError` (`exceptions.py` 96-97, 1-6) are as the clauses state them. One point of form: each clause's
line ranges stand in the citations, so that no clause text holds a line number, a file name or a release.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the run, of the process the run is made in, or of an answer the run is given, which no cited line shows; by the clause's last sentence the statement speaks only of runs of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the run is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the run runs them is shown by the clauses' own cited lines together. The lines were read from jwt/jwks_client.py 35-46, 113-113, 117-128, 130-139, 141-145, 226-300 and jwt/api_jwk.py 19-150 of the pinned 2.15.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of one run of the body of `get_signing_key(kid)`, made by a single caller," | condition, explicit, its process conditions included | jwks_client.py 263-263 names the method; 35-46 the constructor |
| 2, first part | "With `cache_keys` false, the default, every call `get_signing_key(kid)` on the instance is such a run;" | shown, what the constructor does with `cache_keys`, false and true | jwks_client.py 35-46, 141-145 |
| 2, last part | "and the statement speaks only of a run that wrapper makes." | condition, explicit |  |
| 3 | "`kid`, the key id sought, is None or a text, the empty text included." | condition, what the run is handed |  |
| 4, first part | "The key-set read is the instance's `get_jwk_set(refresh)`:" | definition |  |
| 4, second part | "it is asked first with `refresh` false and at most once more with `refresh` true, the forced read," | shown | jwks_client.py 277-278, 288-289, 234-234, 247-247 |
| 4, third part | "and each answer is taken as given: it raised, or it returned a key set." | treatment, the two outcomes leave no answer out |  |
| 5 | "Of a returned set the statement reads only the list of its keys in the set's order and, of each key, two values," | treatment, what the statement reads of an answer; that each value is one the JSON parser returns is a condition, what an answer holds; that None also stands for a member the key's data lacks is shown by api_jwk.py 123-137 |  |
| 6 | "The state the cooldown test reads is taken as it stands at the moment of the test, after the first read has returned:" | treatment, taken as it stands; what the constructor leaves in each of the three is shown by jwks_client.py 35-46, 113-113, 117-128, 130-139, and what the test reads by 282-287 |  |
| 7, first part | "The clock is `time.monotonic()`, called with no argument," | shown | jwks_client.py 282-287 |
| 7, second part | "and its one reading at the cooldown test is taken as given:" | treatment, that the reading is a float of class exactly `float`, as the sentence says of it, is a condition, what an answer is |  |
| 8 | "A stamp that is not None is a float of that class whose value is an integer," | condition, the process: what the instance holds |  |
| 9 | "The statement speaks only of a run in which, where the cooldown test subtracts," | condition, explicit |  |
| 10 | "The interpreter compares a float with an int by their exact values," | condition, the interpreter's own; what the sentence draws from it is arithmetic |  |
| 11 | "A text counts as true exactly when it is not empty, None counts as false," | condition, the interpreter's own; that the key's class defines neither a truth value nor a length of its own is shown by api_jwk.py 19-137, the class whole |  |
| 12, first part | "The method's own lines write the stamp at one place:" | shown, the one place; that there is no other is by a read of every line of the method | jwks_client.py 290-290 |
| 12, second part | "the statement carries neither that reading nor the stamp a run leaves behind." | treatment |  |
| 13 | "Clauses 1 to 11 stand in the order the run takes them," | treatment |  |
| 14 | "Each sentence of this clause that says something is so of the run," | treatment |  |

## The model

- Inputs: the key id sought `kid : Option (List Nat)` (None, or a text by its code points); `cacheOn : Bool`
  (the instance's `jwk_set_cache` is not None); `stamp : Option Int` (`_last_successful_fetch`: None, or a float
  whose value is that integer); `cooldown : Int` (`cooldown_duration`, an int).
- Kinds: `Use` (`unset`, `sig`, `other`), `KeyId` (`falsy`, `text s`, `other`), `Key` (its use and its key id),
  `ReadAnswer` (`raised`, `keys ks`), `Reading` (`num`, `den`: the clock's float as its own integer ratio), and
  `Outcome` (`readRaised forced`, `noSigningKeys`, `found forced pos`, `notFound`). Each derives `Repr` and
  `DecidableEq`. A position counts from 0 in the list of keys the read returned, so keys the filter drops count.
- Parameters (`Params`): `read : Bool → ReadAnswer`, the read's answer for each value of `refresh` (false the
  first read, true the forced read), and `now : Reading`, the clock's reading at the cooldown test. `Asks` holds
  the same with each answer an `Option`.
- The statement's notions, as the Lean file defines them: `Key.Kept` (C2), `Key.Matches` (C4), `FirstMatch`, `NoMatch`,
  `Cooling` (C6), `FirstMisses`, `ForcesRead` (C8's condition).
- The Prop, `Selects P kid cacheOn stamp cooldown : Outcome → Prop`, is an inductive relation with one constructor
  per exit of the source, eight in all, each carrying its exit's own test and every earlier test passed, its clause
  numbers in its doc comment: `firstRaised` (C1), `firstEmpty` (C2, C3), `firstFound` (C2, C4, C5), `cooled`
  (C6, C7), `forcedRaised` (C8), `forcedEmpty` (C9), `forcedFound` (C10), `forcedMiss` (C11). The four after the
  forced read each carry `ForcesRead`. It calls nothing of the program.
- The program, `selectKey`, follows `get_signing_key` (lines 277-298) with `get_signing_keys` and
  `_get_signing_keys_from_jwk_set` (247-261) and `match_kid` (326-333) where the source calls them: the first
  read's answer; the filter `filterPos`, a `Bool` test `keepB` of each key's use and key id that keeps each kept key
  with its position; the empty test; the match `matchPos`, a `Bool` test `kidEqB` of each filtered key's id
  against the sought one that stops at the first hit; the cooldown test `coolB` as a `Bool`, by clause 0's
  comparison on integers, `now.num - s * now.den < cooldown * now.den`; then `afterForced` on the forced read's
  answer (the filter, the empty test, the match and the error again). The three results of one read's list are
  the helper type `ListResult` (`noneKept`, `hit pos`, `miss`), computed by `scan`, which the program and the
  asked program share. The program uses none of the seven notions. Every definition is by structural recursion
  or none: no `partial`, no `termination_by`, no `decreasing_by`.
- The cooldown test as written is clause 6's comparison only for a denominator of at least 1, which a float's own
  integer ratio has and so every recorded reading has: for `den` at least 1, `num/den - s < cooldown` exactly when
  `num - s * den < cooldown * den`. For `den = 0` the program still gives an outcome, and every theorem holds there
  too. Where the stamp is a number, no agreement is claimed for such a reading (`nowInScope` refuses it there);
  where the stamp is None, `nowInScope` holds at every reading, a denominator of 0 included, and the program's
  cooldown test does not read the reading.
- Three lemmas tie `scan` to the statement: `scan_noneKept_iff` (to `∀ k, k ∈ ks → ¬ k.Kept`), `scan_hit_iff` (to
  `FirstMatch kid ks i`, by `matchPos_some_iff`, stated for a list walked from a starting position `n` and proved
  by induction with `n` generalised) and `scan_miss_iff` (to `(∃ k, k ∈ ks ∧ k.Kept) ∧ NoMatch kid ks`).
- No double quote appears anywhere in the Lean file; no character literal is used. No `set_option` is used.

## Theorems

All in `Assure.PyJwtJwkSelect`. The file declares `variable (P : Params) (Q : Asks) (kid : Option (List Nat))
(cacheOn : Bool) (stamp : Option Int) (cooldown : Int)` after the fourteen lemmas `keepB_iff` to `not_coolB`,
which take their arguments by their own binders, and before every other theorem; each theorem after it takes, explicitly and in
that order, those of them its statement names. No theorem assumes `inDomain` or `nowInScope`, or bounds the cache
flag, the stamp, the cooldown duration, the reading or a read's list. Every one is closed; there is no open goal.

### `selectKey_iff`

The join: the program computes the Prop, for every input and every outcome.

```lean
theorem selectKey_iff (o : Outcome) :
    selectKey P kid cacheOn stamp cooldown = o ↔ Selects P kid cacheOn stamp cooldown o
```

### `selectKeyAsked_sound`

Where the asked program gives `some o`, the program gives `o` on every `P` that agrees with `Q`.

```lean
theorem selectKeyAsked_sound (o : Outcome) (h : selectKeyAsked Q kid cacheOn stamp cooldown = some o)
    (hA : Agrees Q P) : selectKey P kid cacheOn stamp cooldown = o
```

### `selectKeyAsked_total`

On the answers of a total `P`, the asked program gives `some` of the program.

```lean
theorem selectKeyAsked_total :
    selectKeyAsked P.asks kid cacheOn stamp cooldown = some (selectKey P kid cacheOn stamp cooldown)
```

### `selectKeyRun_sound`

The same on the entry point: where it gives `some o` on the tables, the program gives `o` on every `P` that covers them.

```lean
theorem selectKeyRun_sound (read : List (Bool × ReadAnswer)) (now : Option Reading) (o : Outcome)
    (h : selectKeyRun kid cacheOn stamp cooldown read now = some o) (hC : Covers read now P) :
    selectKey P kid cacheOn stamp cooldown = o
```

### `found_iff`

A key is returned from the first read exactly when its list has a first match there; from the forced read exactly when the forced read is asked and its list has a first match there.

```lean
theorem found_iff (i : Nat) :
    (selectKey P kid cacheOn stamp cooldown = Outcome.found false i ↔
      ∃ ks, P.read false = ReadAnswer.keys ks ∧ FirstMatch kid ks i) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.found true i ↔
      ForcesRead P kid cacheOn stamp cooldown ∧ ∃ ks, P.read true = ReadAnswer.keys ks ∧ FirstMatch kid ks i)
```

### `found_key`

The key returned passes the filter and its key id is the sought text, which is not empty.

```lean
theorem found_key (forced : Bool) (i : Nat)
    (h : selectKey P kid cacheOn stamp cooldown = Outcome.found forced i) :
    ∃ ks u s, P.read forced = ReadAnswer.keys ks ∧ ks[i]? = some { use := u, kid := KeyId.text s } ∧
      u ≠ Use.other ∧ s ≠ [] ∧ kid = some s
```

### `no_key_id_never_found`

A `kid` that is None or the empty text never returns a key.

```lean
theorem no_key_id_never_found (forced : Bool) (i : Nat) (h : kid = none ∨ kid = some []) :
    selectKey P kid cacheOn stamp cooldown ≠ Outcome.found forced i
```

### `forced_read_iff`

The forced read's answer is needed exactly when the forced read is asked, and with it absent the result is unchanged on every other path.

```lean
theorem forced_read_iff :
    (selectKeyAsked P.asksFirstOnly kid cacheOn stamp cooldown = none ↔ ForcesRead P kid cacheOn stamp cooldown) ∧
    (¬ ForcesRead P kid cacheOn stamp cooldown →
      selectKeyAsked P.asksFirstOnly kid cacheOn stamp cooldown = some (selectKey P kid cacheOn stamp cooldown))
```

### `selectKeyAsked_none_iff`

The asked program gives no outcome exactly when an answer it reads is absent.

```lean
theorem selectKeyAsked_none_iff (hA : Agrees Q P) :
    selectKeyAsked Q kid cacheOn stamp cooldown = none ↔
      Q.read false = none ∨
      (FirstMisses P kid ∧ cacheOn = true ∧ (∃ s, stamp = some s) ∧ Q.now = none) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧ Q.read true = none)
```

### `errors_iff`

Which condition each of the four error outcomes stands for.

```lean
theorem errors_iff :
    (selectKey P kid cacheOn stamp cooldown = Outcome.readRaised false ↔ P.read false = ReadAnswer.raised) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.readRaised true ↔
      ForcesRead P kid cacheOn stamp cooldown ∧ P.read true = ReadAnswer.raised) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.noSigningKeys ↔
      (∃ ks, P.read false = ReadAnswer.keys ks ∧ ∀ k, k ∈ ks → ¬ k.Kept) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧
        ∃ ks, P.read true = ReadAnswer.keys ks ∧ ∀ k, k ∈ ks → ¬ k.Kept)) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.notFound ↔
      (FirstMisses P kid ∧ Cooling cacheOn stamp P.now cooldown) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧
        ∃ ks, P.read true = ReadAnswer.keys ks ∧ (∃ k, k ∈ ks ∧ k.Kept) ∧ NoMatch kid ks))
```

### Lemmas

The other theorems of the file serve the ones above: `keepB_iff`, `kidEqB_iff`, `filterPos_nil_iff`, `matchPos_none_iff`, `firstMatch_zero`, `firstMatch_succ`, `matchPos_some_iff`, `scan_noneKept_iff`, `scan_hit_iff`, `scan_miss_iff`, `coolB_iff`, `coolAsked_some`, `coolAsked_sound`, `not_coolB`, `selectKey_first`, `selectKey_forced`, `selectKey_selects`, `selects_selectKey`, `ask_mem`, `firstMatch_key`, `firstMisses_iff`, `forcesRead_iff`. `ask_mem`, the helper for `selectKeyRun_sound`, states:

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

## Interface for the conformance run

- `selectKeyAsked Q kid cacheOn stamp cooldown : Option Outcome` is the program over answers that may be absent.
  It reads `Q.read false` first, on every input; `Q.now` only where the first read returned, its filtered list is
  not empty, no key of it matches, the cache is enabled and the stamp is `some` (through `coolAsked`); and
  `Q.read true` only where the program takes the forced read. Where an answer it reads is `none` the result is
  `none`; it reads nothing the program does not read on that path.
- `selectKeyAsked_sound`, `selectKeyAsked_total` and `selectKeyRun_sound` are closed, as are the further theorem
  `selectKeyAsked_none_iff`, which with soundness fixes the asked program on every input, and `forced_read_iff`.
- The entry point is `selectKeyRun kid cacheOn stamp cooldown read now`, with the signature the Lean file gives it: the read's
  rows as a table `List (Bool × ReadAnswer)` keyed by the value of `refresh` (at most two rows), read with `ask`
  (the first row whose key equals the question; no row, `none`; no default), and the clock's reading as an
  `Option Reading`, a table of at most one row whose question has no key (the call at the cooldown test passes no
  argument): `none` stands for a run whose cooldown test read no clock, and that reading's equation with its row
  removed is the same call with `none`. It decodes nothing.
- Where this differs from plain data (lists of naturals, naturals, booleans, options, pairs and lists of them):
  the read's rows are in this node's own kinds (`ReadAnswer`, `Key`, `Use`, `KeyId`) and the reading is this
  node's `Reading` (an `Int` and a `Nat`), as the entry point's signature names them; the kinds of each key are the case's, classed by the map below.

### From a call to the entry point's arguments

- `kid`: None is `none`; a text is `some` of its code points.
- `cacheOn`: whether the instance's `jwk_set_cache` is not None.
- `stamp`: `none` for a `_last_successful_fetch` of None, and `some n` for one that is a float whose value is the
  integer n, read when the first read has returned.
- `cooldown`: the instance's `cooldown_duration`, an int.
- `now`: `some` of the recorded reading, the integer ratio of the float the cooldown test's call received; `none`
  where the cooldown test read no clock.

### From a recorded read to a row

- A raise of any class is `ReadAnswer.raised`.
- A returned set is `ReadAnswer.keys` of its `keys` list in order, each key classed by its two properties as the
  filter's own tests class them: the use is `Use.unset` where it is None, `Use.sig` where it is a text equal to
  `sig` and `Use.other` otherwise; the key id is `KeyId.text` of its code points where it is a text, the empty text
  included, and otherwise `KeyId.falsy` or `KeyId.other` by its truth value.

### From the library's observed outcome to a constructor

Read by exact class and never by subclass, and no constructor chosen from the recorded tables alone.

- `readRaised false`: the very exception object the recorded first read raised; `readRaised true`: the very object
  the recorded forced read raised. This identity is tested before class and message.
- `noSigningKeys`: exactly `PyJWKClientError`, not a subclass, with the message of line 259.
- `notFound`: exactly `PyJWKClientError` with the message of lines 294-296 for the case's `kid`.
- `found false pos`: a returned object that is the very object at position `pos` of the list the recorded first
  read returned; `found true pos`: the same for the recorded forced read. Each read builds its keys anew in every
  listed case, so one of the two holds and not both.

The two exits behind `noSigningKeys` leave the same class and message, and so do the two behind `notFound`: the
outcome does not tell them apart; the Prop's cases and `errors_iff` do.

## The domain, and the readings in scope

`inDomain kid cacheOn stamp cooldown` (`theorems.domain`): a key id sought that is a text has
at most 256 code points, each at most 1114111; a stamp that is a number lies between minus and plus 2 to the 53;
the cooldown duration lies between 0 and 2 to the 63; the cache flag is not bounded. It reads the input alone. The
join carries no hypothesis on the input, so the domain has no theorem of its own. Each conjunct has its Not
established item below (the stamp's two bounds share one). The read's rows and the clock's reading are
observations, not inputs, and the domain does not read them.

`nowInScope stamp now`, the second named predicate (`theorems` in `CITATION.json` has no key for
it), is the scope clause 0 assumes of the reading. Where the stamp is None or the cooldown test took no reading,
it holds. Otherwise it asks that the reading's denominator is a power of two from 1 to 2 to the 53 (it is at least
1 and divides 2 to the 53), and that the reading less the stamp, counted in units of one over that denominator,
`num - s * den`, lies between minus and plus 2 to the 53. Its reason: that difference is then a value a float holds,
so the library's float subtraction at the cooldown test gives it without rounding, and the interpreter's exact
comparison of a float with an int is then clause 6's comparison. The test of the denominator is sufficient and not
necessary. That the pair is in lowest terms, and that it is the value of the float the library's call received, are
the record's to hold. No theorem takes `nowInScope` as a hypothesis: the theorems hold of the model at every
reading, and agreement with the library is claimed only where the predicate holds.

Four things about the reading:

- Its type and form: the real clock gives a finite float of class exactly `float`, and the model holds it as that
  float's own integer ratio, a `Reading`; the stand-in answers with a float, and one class of cases runs on the
  real clock, whose recorded row shows the form.
- Its count: the cooldown test reads the clock once or not at all, and the stamp's write reads it once more after a
  forced read whose filtered list is not empty; the model takes the cooldown test's reading alone, as an option.
  The Not established list says that the library may take two readings where the model takes one, and that a case
  whose record counts two reads at the cooldown test is void.
- Its bound and the form of its denominator: `nowInScope`, above, with its reason; no theorem takes it as a
  hypothesis.
- Set or observed: in every case but those run on the real clock the reading is set and not observed, and the Not
  established list says so. The count of cases whose reading was set is the run's to give; this folder gives none.

### Thresholds

- The clock's reading minus the stamp against the cooldown duration: one below it (cooling down), equal to it and
  one above it (not cooling down), the comparison being strict.
- The empty text against a text of one code point, as a key's id under the filter (the empty text is dropped, a
  text of one code point is kept) and as the `kid` sought (the empty text matches no key; one code point matches a
  kept key with that id).

## Constants and tools

The constants in the Lean file were recomputed with the standard library of the pinned interpreter, whose version
line is `Python 3.14.8`, and not with the module this node models: 2 to the 53 is 9007199254740992 and 2 to the 63
is 9223372036854775808 (integer powers), the largest code point is 1114111 (`0x10FFFF`), and the code points of
`sig` are 115, 105, 103 (`ord`). The file holds no example. No table was transcribed by hand from a data file.

## Parameters and the lines that live in them

- The read (`Params.read`): `jwt/jwks_client.py` 190-225 (`get_jwk_set`), 147-188 (`fetch_data`, whose line 187
  writes the stamp) and 227-232 (`_as_jwk_set_payload`, the test that the fetched document is an object);
  `jwt/jwk_set_cache.py` (sha256 `64868576dc64be9b4411f9b9d485c123b4f9f68f136ea4a6055d935fec2a18f4`) 8-47
  (`JWKSetCache`), with a clock read of its own at 45-46 (in `is_expired`); `jwt/api_jwk.py` 140-170 (`PyJWKSet`),
  20-87 (`PyJWK.__init__`, the key's constructor) and 187-196 (`PyJWTSetWithTimestamp`, what the cache stores,
  with a clock read of its own at 190); `jwt/exceptions.py` 82-89 (`PyJWKError`, `MissingCryptographyError`),
  92-93 (`PyJWKSetError`) and 100-101 (`PyJWKClientConnectionError`). Its item is the first of the
  list below. No clause is written from these lines; the clauses cite `jwt/api_jwk.py` 19-137, which holds 20-87,
  only for what the class body lacks (a truth value and a length of its own) and for the two properties `key_id` and
  `public_key_use` at 123-137.
- The clock (`Params.now`): the standard library's `time.monotonic`, reached through the module `time`, imported at
  line 7 of `jwt/jwks_client.py`. Its item is the third of the list below.

## Not established

1. Not established: The read: what `get_jwk_set` does: when it serves the cached set and when it fetches, what the fetch and the parse raise and with which class (`PyJWKClientError`, its subclass for a failed connection, `PyJWKSetError` and `MissingCryptographyError`, neither of which is a subclass of it, and classes that are not the library's own), which members of the fetched document become keys and in which order, and that a returned set holds at least one key, which the model does not assume: for a returned list with no key it gives clause 3's or clause 9's error. Work that would establish it: A node for the read as a state machine over the cache, the fetch and the stamp, and a node for the parse of a key set, each composed with this one by a theorem that puts its function in this parameter's place; neither is in the tree at this base.
2. Not established: The class and the message of the exception that leaves under clauses 1 and 8: the model says only that it is the read's own exception, and which of the two reads raised it. Work that would establish it: The read node's outcomes.
3. Not established: The clock: that `time.monotonic()` returns, that what it returns is a finite float, and that it never runs backwards; the comparison of clause 6 is stated by multiplying each side by the reading's denominator, which is the comparison with the rational only for a denominator of at least 1, as a float's own integer ratio has. Work that would establish it: None in a model; a run can only record it.
4. Not established: A stamp that is not an integer: every stamp the class's own lines write is a reading of the clock (line 187 inside `fetch_data`, and line 290), a float that as a rule has a part below one second, and the model's input holds an integer, so the statement reaches an instance whose stamp the library wrote only where that stamp's value is an integer. Work that would establish it: The stamp carried as the exact rational of its float, as the reading is, with the bound on the difference stated for two denominators, and cases.
5. Not established: A cooldown duration that is a float, which the constructor takes: the comparison of clause 6 is then one of two floats, and the model's input holds an integer. Work that would establish it: An input kind for a float duration, carried as its exact rational, and cases.
6. Not established: A stamp or a cooldown duration of another class: a stamp that is an int; a bool, which the interpreter counts as 0 or 1; a value of a subclass of `float` or of `int`, whose arithmetic and comparison may be its own; or a duration that is a number of another class the constructor's two tests take (a `Fraction`, a `Decimal`); the model's inputs stand for a float stamp whose value is an integer and for an int duration. Work that would establish it: An input kind for each and cases.
7. Not established: Which stamp the first read leaves: `fetch_data` writes the stamp at line 187 whenever a fetch completes, so on an instance whose `fetch_data` is the library's own, whose cache is enabled and whose cache holds only what the instance's own reads stored, the stamp is never None when the cooldown test reads it, and a miss right after the first fetch, with less than the cooldown duration gone, is not followed by a forced read; the model takes the stamp as the case gives it, a stamp of None with the cache enabled included, which is reached only where `fetch_data` is replaced, the attribute is assigned, or the cache was filled from outside the client by a call of its `put`, after which the first read returns without a fetch. Work that would establish it: The read node's statement of the stamp it leaves, composed with this one.
8. Not established: The state a run leaves: the stamp written at line 290 after a forced read whose filtered list is not empty, the clock reading taken for it, and whatever the two reads wrote to the cache and to the stamp; in a run that reads the clock at the cooldown test and again for the stamp's write the library takes two readings and the model one, the cooldown test's; the model has no state after the call, so nothing here says what a later call finds. Work that would establish it: The stamp after the call as a field of the outcome with the reading taken for it as a second parameter, and the read node.
9. Not established: A clock read twice at the cooldown test: the model carries the reading as an option, a table of at most one row, so a case whose record counts two reads of `time.monotonic` at the cooldown test, which are the reads made after the first read returned and before any forced read is asked, is void, stays in the list and is counted as void; the cited lines call it once there, so no listed case is expected to be void. Work that would establish it: The reading as rows by occurrence, for a release whose test reads the clock twice.
10. Not established: The key returned: the model carries the position of the key in the list the read returned and which read that was, not the key object, its key material or its algorithm. Work that would establish it: The node for the parse of a key set, and a node for the calling method that composes the two.
11. Not established: The message texts: the model has one outcome for clause 3's and clause 9's error and one for clause 7's and clause 11's, and carries no text; the second message holds `kid` as the interpreter's formatting writes it. Work that would establish it: The message as a function of the key id in the outcome, with the formatting of a text and of None stated.
12. Not established: A use or a key id that is a value the standard JSON parser does not return: an object whose equality or truth test is its own, which a key set that an application builds from its own dicts can hold, and for which the tests of clauses 2 and 4 may answer otherwise or raise; the model's kinds are for the parser's values. Work that would establish it: An input kind for it and cases.
13. Not established: That a use is the text `sig`, and that a key id of a kind other than a text counts as true or as false: the run's map decides both with the interpreter's own tests and the model takes its answer, so the cases with a use that is another text and with a key id of another kind test the map together with the model and not the model alone. Work that would establish it: The use as its code points in the row, and a kind for each value the parser returns.
14. Not established: A `kid` that is neither None nor of class `str`: a value of a subclass of `str`, whose equality and formatting may be its own; an int, a float or a bool, which equals a key id that is an equal number (1, 1.0 and True are equal); a list or a dict; bytes; or an object whose equality is its own; the model's input holds None or a text. Work that would establish it: An input kind for it and cases.
15. Not established: The interpreter's own rules that the clauses state and no cited line shows: membership in a list of two items, by identity or equality; the truth value of each kind the JSON parser returns; that an object whose class defines neither a truth value nor a length counts as true; that `==` between a text and a value of another kind is false and between two texts compares their code points; that `==` between None and a value that is not None is false; `is not None`; that `and` stops at its first false operand; that the subtraction of two floats gives their exact difference where that difference is the value of a float; that a float is a binary64 value: that its own integer ratio has a power of two as its denominator, that it holds every integer of magnitude at most 2 to the 53, and that it holds every such integer over a power of two up to 2 to the 1074; that `<` between a float and an int compares their exact values; that a `for` over a list takes its items in order and `break` ends it; that `get` on a dict gives the member, or None where there is none; that an exception raised in a call passes through its callers and the `with` block unchanged; and how a text and None are written into the message. Work that would establish it: A model of each operator on these kinds, or the pinned interpreter's own lines cited.
16. Not established: The wrapper that remembers answers: with `cache_keys` true a call `get_signing_key(kid)` on the instance goes to the standard library's `functools.lru_cache` around the method, which may return a remembered key without a run of the body, a key that may be in no current set. Work that would establish it: A later node, on a statement of that standard-library function.
17. Not established: The calling method `get_signing_key_from_jwt` at lines 300-313, which reads the key id from the header of a signed value before any signature is checked and calls this method with it, or with None when the header has no key id. Work that would establish it: A node for it and for the header read, composed with this one.
18. Not established: Direct calls of `get_signing_keys` and of `match_kid`: the clauses state both as `get_signing_key` calls them, and no theorem here is about either alone. Work that would establish it: A statement and cases for each.
19. Not established: Threads: the lock is held for the whole body, both reads included, and the statement is of a single caller. Work that would establish it: A model of the lock and of two interleaved runs.
20. Not established: A subclass or an instance that replaces `get_signing_keys`, `match_kid`, the filter or `get_jwk_set`, and an instance whose `jwk_set_cache`, `cooldown_duration` or `_last_successful_fetch` was assigned after construction, other than by the run's recorders and settings, which have their own item below; a cooldown duration below zero is among these. Work that would establish it: A scope clause and cases for a subclass.
21. Not established: The constructor: its refusals (a URI whose scheme is neither `http` nor `https`, a cooldown duration below zero or not finite, a lifespan not above zero where the set cache is asked for), their class and messages, and what its two tests raise for a duration that is no number or is an int too large for a float; the statement starts at an instance the constructor returned, and no case holds a refused construction. Work that would establish it: A node for the constructor, composed with this one.
22. Not established: Any release of the package but 2.15.1: the statement is written from the lines of 2.15.1 alone. Work that would establish it: That release's own file pinned, its lines cited, and its own statement.
23. Not established: That the run gives the two documents by putting a function in the place of `fetch_data` on the instance, so that no request is made and line 187 never runs; records the read by putting a recording function in the place of `get_jwk_set` on the instance; sets the stamp by assigning the attribute; and sets the clock by putting a stand-in in the place of the module's name `time`: this changes nothing only if the library reads each where the run replaced it. Work that would establish it: Recording from the interpreter's own call events, and a run against a local endpoint.
24. Not established: That the clock's reading is set and not observed: in every case that reads the clock at the cooldown test, but those of the one class run on the real clock, the reading is the float the run gave its stand-in, and no exit of the method shows the reading the library took. Work that would establish it: The call at the cooldown test recorded from the interpreter's own call events, and further cases run on the real clock with the cache enabled, a stamp and a duration with no threshold near the clock's reading.
25. Not established: Key lists longer than those of the listed cases, and key ids longer than theirs: they are recorded answers, which the domain does not bound. Work that would establish it: As for agreement beyond the listed cases, a drawn case set of a stated size that holds longer lists and longer ids.
26. Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
27. Not established: A key id sought of more than 256 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer texts.
28. Not established: A key id sought holding a number above 1114111: it is the code point of no text, and no case can hold it. Work that would establish it: None; the input type is wider than the texts.
29. Not established: A stamp below minus 2 to the 53 or above 2 to the 53: the theorems hold for every integer, and the bound is where agreement with the library is claimed; inside it every integer is the value of a float, so a case can hold every stamp of the domain, and beyond it not every integer is one. Work that would establish it: A run and a kernel replay with larger stamps that are the values of floats.
30. Not established: A cooldown duration below zero: the constructor refuses it and no case can hold it on an instance the constructor built. Work that would establish it: None for such an instance; an instance whose attribute was assigned afterwards falls under the item on replaced attributes.
31. Not established: A cooldown duration above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it lies far below the size at which the constructor's test for a finite duration raises for an int too large for a float. Work that would establish it: A run and a kernel replay with larger integers, and an outcome for the constructor's own raise.
32. Not established: A reading that fails `nowInScope`: one for which the reading less the stamp, counted in units of one over the reading's denominator, lies below minus 2 to the 53 or above 2 to the 53, or one whose denominator is 0, which no float's integer ratio has, or is no power of two up to 2 to the 53, as the denominator of a float below one half in magnitude can be; the theorems hold for every reading, and the predicate is where agreement with the library is claimed, because inside it the float subtraction of the cooldown test is exact; beyond the bound that subtraction may round, the library compares the rounded difference with the duration, and nothing here says on which side of the duration it falls; the test of the denominator is sufficient and not necessary, since for a float whose denominator is a larger power of two the subtraction is exact inside the bound all the same, and no agreement is claimed for such a reading; a case that fails `nowInScope` is recorded as outside the environment in which agreement with the library is claimed and not as agreement. Work that would establish it: The interpreter's float subtraction stated as a function of the reading and the stamp, or the difference taken as a recorded parameter, and cases; for the denominator, the test widened to every power of two a float's own integer ratio can have, and a case with a reading whose denominator is above 2 to the 53.
33. Not established: That a recorded reading is the value of a float: `nowInScope` tests the reading's denominator and the bound on the reading less the stamp, and not that the numerator over the denominator is a value a float holds, so a pair that is no float's value can pass it (2 to the 53 plus 1 over 1, against a stamp of 2 to the 53); the run writes the pair as the integer ratio of the float the library's call received, and the exact subtraction the predicate is there for rests on that. Work that would establish it: The float's form as a further conjunct of `nowInScope`, or the reading carried as the float's 64 bits and decoded in the model.

## Open goals

None: every theorem named in this file is closed in the Lean file, the three further theorems included, and every name under `theorems` in `CITATION.json` points at a declaration the file holds.

## Conformance

Every `conformance` field in `CITATION.json` is empty and `validated_releases` is empty: the case list and the run's
record are later commits by another author.
