# M-FERNET-DECRYPT: a Lean model of cryptography 50.0.2 `Fernet.decrypt`, the accepting side of one key

File: `grammar/FernetDecrypt.lean` (module `grammar.FernetDecrypt`, namespace `Assure.FernetDecrypt`), importing
`grammar.PyHmac` (M-PY-HMAC) and `grammar.Base64` (M-B64) and nothing else. Library and release:
`CITATION.json` (PyPI `cryptography` 50.0.2, its sdist, sha256
`7b46165bb56eb4704e2eaaf86f3c940d19154535d9b0ca7d6d590b04060e00d5`; every cited file is named below the sdist's top
directory `cryptography-50.0.2/`). Proposed row: `ROWS.json` (one row, `P-LIB-FERNET-DECRYPT-50-0-2`, premised, with
no edge).

## The surface

When `Fernet.decrypt(token, ttl)` (`src/cryptography/fernet.py`) returns and what it raises otherwise: the kind test
and the decoding in `Fernet._get_unverified_token_data`, the version byte and the length, the one reading of the
clock, the two time tests and the HMAC check in `Fernet._decrypt_data` and `Fernet._verify_signature`, and, after
that check, the four calls `decryptor.update(ciphertext)`, `decryptor.finalize()`, `unpadder.update(plaintext_padded)`
and `unpadder.finalize()`: their order, what is joined to what, and which raise becomes `InvalidToken`. The two time
tests run before the HMAC check.

## The statement

The clauses, as in `CITATION.json`, with their ranges (all at 50.0.2; every file is below `cryptography-50.0.2/`):

- C0. The statement speaks of a call of the method `Fernet.decrypt`, `decrypt(token, ttl)`, on an instance of the class `Fernet` and of no subclass, as its constructor returns it from a `key` argument of class exactly `bytes` whose RFC 4648 decoding, with `-` and `_` read as `+` and `/`, is 32 bytes, so that `self._signing_key` is the first 16 of them; `backend` is ignored. From the start of the call to its return, that instance's own dictionary holds exactly what its constructor's own lines put there, the names `_signing_key`, `_encryption_key` and `_aes`, and the class `Fernet` and the class `object` it inherits from are as the release's own lines and the language made them, so that `decrypt`, `_get_unverified_token_data`, `_verify_signature` and `_decrypt_data` are what the lines of the class `Fernet` bind to those names. `token` is an instance of `str`, an instance of `bytes`, or an object of another class, and `ttl` is None or an int of class exactly `int`, each from the start of the call to its return. What the decoder answers for `token`, the clock's one reading and what each of the four calls of clauses 10a to 10d answers are taken as given: the decoder's answer is what `base64.urlsafe_b64decode` gives when `Fernet._get_unverified_token_data` calls it with `token`, and where it returns, it returns an object of class exactly `bytes`; the clock's one reading is what `time.time` returns when `Fernet.decrypt` calls it with no argument; the answers of the four calls are what `decryptor.update`, `decryptor.finalize`, `unpadder.update` and `unpadder.finalize` give when `Fernet._decrypt_data` calls them, each `update` answering with an object of class exactly `bytes`, and each `finalize` with an object of class exactly `bytes` or with a raise of an instance of `ValueError`; the float the clock returns is neither an infinity nor a NaN; HMAC-SHA256 is the RFC 2104 construction over SHA-256 with a block of 64 bytes, as the tree's `Assure.PyHmac.hmacSha256` states it. Every exit that raises `InvalidToken` raises it with no argument, so neither its class nor its arguments tell one of them from another. From the loading of the module to the return of the call, the names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them, and the objects so bound, and the language's own methods those lines call on a value, are each as those lines and the language made them, but `base64.urlsafe_b64decode` and `time.time`, whose answers are taken as given above; every read those methods make of the decoded data, of `token` and of `ttl` gives what the language gives for an object of its class. Clauses 1 to 10d stand in the order the call runs them, and each of clauses 2 to 10d speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (`src/cryptography/fernet.py` 21-22; `src/cryptography/fernet.py` 25-25; `src/cryptography/fernet.py` 32-32; `src/cryptography/fernet.py` 33-51; `src/cryptography/fernet.py` 86-92; `src/cryptography/fernet.py` 110-111; `src/cryptography/fernet.py` 116-116; `src/cryptography/fernet.py` 129-129; `src/cryptography/fernet.py` 137-142; `src/cryptography/fernet.py` 157-157; `src/cryptography/fernet.py` 159-159; `src/cryptography/fernet.py` 164-164; `src/cryptography/fernet.py` 166-166)
- C1. When `token` is no instance of `str` or `bytes`, `TypeError` is raised with the message "token must be bytes or str" before anything else is done. (`src/cryptography/fernet.py` 87-87; `src/cryptography/fernet.py` 111-113)
- C2. Otherwise `token` is decoded by `base64.urlsafe_b64decode(token)`; when that call raises an instance of `TypeError` or `binascii.Error`, a subclass included, `InvalidToken` is raised, and an exception of any other class leaves `decrypt` unchanged. (`src/cryptography/fernet.py` 115-118)
- C3. When the decoded data is empty or its first byte is not 0x80, `InvalidToken` is raised. (`src/cryptography/fernet.py` 120-121)
- C4. When the decoded data is shorter than 9 bytes, `InvalidToken` is raised. (`src/cryptography/fernet.py` 123-124)
- C5. Otherwise the timestamp is the unsigned big-endian integer of the data's bytes 1 to 8, `int.from_bytes(data[1:9], byteorder="big")`. (`src/cryptography/fernet.py` 126-127)
- C6. When `ttl` is None the clock is not read, and otherwise it is read once, after clauses 1 to 5 have passed, as `int(time.time())`, the float the interpreter's `time.time` returns truncated toward zero. (`src/cryptography/fernet.py` 88-92)
- C7. When `ttl` is not None and `timestamp + ttl < current_time`, `InvalidToken` is raised, whatever the data's HMAC. (`src/cryptography/fernet.py` 143-146)
- C8. Otherwise, when `ttl` is not None and `current_time + _MAX_CLOCK_SKEW < timestamp`, with `_MAX_CLOCK_SKEW` equal to 60, `InvalidToken` is raised, whatever the data's HMAC. (`src/cryptography/fernet.py` 25-25; `src/cryptography/fernet.py` 148-149)
- C9. Otherwise, unless the data's last 32 bytes, `data[-32:]` (the whole data where it is shorter), equal HMAC-SHA256 under `self._signing_key` of the data before them, `memoryview(data)[:-32]` (empty where the data is shorter than 32 bytes), `InvalidToken` is raised, `HMAC.verify` raising `InvalidSignature` for a tag that differs in length or in bytes. (`src/cryptography/fernet.py` 15-15; `src/cryptography/fernet.py` 18-18; `src/cryptography/fernet.py` 29-29; `src/cryptography/fernet.py` 49-49; `src/cryptography/fernet.py` 129-135; `src/cryptography/fernet.py` 151-151; `src/cryptography/hazmat/primitives/hmac.py` 12-12; `src/rust/src/backend/hmac.rs` 102-111; `src/rust/cryptography-crypto/src/constant_time.rs` 6-12; `src/rust/src/exceptions.rs` 34-34; `src/cryptography/exceptions.py` 39-40)
- C10a. Otherwise `decryptor.update(ciphertext)` is called once, on the object that `Cipher(self._aes, modes.CBC(iv)).decryptor()` returns, with the ciphertext `mv[25:-32]`, where `mv = memoryview(data)`, and the bytes it returns are `plaintext_padded`. (`src/cryptography/fernet.py` 153-157)
- C10b. Then, only after that `update` has returned, `decryptor.finalize()` is called once, with no argument; when it raises an instance of `ValueError`, a subclass included, `InvalidToken` is raised, and otherwise the bytes it returns are joined after those of clause 10a, `plaintext_padded += decryptor.finalize()`. (`src/cryptography/fernet.py` 158-161)
- C10c. Then, only after `decryptor.finalize()` has returned, `unpadder.update(plaintext_padded)` is called once, on the object that `_PKCS7_128.unpadder()` returns, with the joined bytes of clauses 10a and 10b, and the bytes it returns are `unpadded`. (`src/cryptography/fernet.py` 28-28; `src/cryptography/fernet.py` 162-164)
- C10d. Then, only after that `update` has returned, `unpadder.finalize()` is called once, with no argument; when it raises an instance of `ValueError`, a subclass included, `InvalidToken` is raised, and otherwise `decrypt` returns the bytes of clause 10c with the bytes it returns joined after them, `unpadded += unpadder.finalize()`. (`src/cryptography/fernet.py` 165-169)

### What was held against the cited lines

Each clause was read against the ranges that follow it above: clause 0 against the class `InvalidToken` (21-22),
`_MAX_CLOCK_SKEW` (25), the line `class Fernet:` (32), the constructor (33-51), `Fernet.decrypt` (86-92), the
`@staticmethod` and `def` lines of `Fernet._get_unverified_token_data` (110-111), the decoder's call (116), the `def`
line of `Fernet._verify_signature` (129), the `def` lines of `Fernet._decrypt_data` (137-142) and the four calls
`decryptor.update(ciphertext)` (157), `decryptor.finalize()` (159), `unpadder.update(plaintext_padded)` (164) and
`unpadder.finalize()` (166); clauses 1 to 10d against their own ranges. The ranges 32, 110-111, 116, 129, 137-142,
157, 159, 164 and 166 under clause 0 hold: the class line, which names no base, so that `Fernet` inherits from
`object` alone; the lines that bind `_get_unverified_token_data` on the class as a `staticmethod`; the call
`base64.urlsafe_b64decode(token)`; the line that binds `_verify_signature`; the lines that bind `_decrypt_data` with
its parameters `data`, `timestamp` and `time_info`; and the four calls whose answers clause 0 takes as given. The
lines of the class `Fernet` bind `decrypt` at line 86, and the constructor's lines 49-51 put `_signing_key`,
`_encryption_key` and `_aes` on the instance and no other name. The cited lines 6-12 of
`src/rust/cryptography-crypto/src/constant_time.rs` hold the length test of `bytes_eq` and its call of
`openssl::memcmp::eq` on two slices of one length; clause 9 says that a tag differing in length or in bytes is refused.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/cryptography/fernet.py 15-15, 18-18, 21-22, 25-25, 28-29, 32-51, 86-92, 110-113, 115-118, 120-121, 123-124, 126-127, 129-135, 137-146, 148-149, 151-151, 153-162 and 164-169, src/cryptography/hazmat/primitives/hmac.py 12-12, src/rust/src/backend/hmac.rs 102-111, src/rust/cryptography-crypto/src/constant_time.rs 6-12, src/rust/src/exceptions.rs 34-34 and src/cryptography/exceptions.py 39-40 of the pinned 50.0.2 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call of the method `Fernet.decrypt`, `decrypt(token, ttl)`, on an instance of the class `Fernet` and of no subclass," | condition, explicit: what the call is handed, the instance and the key it was made from | fernet.py 32-32 names the class; 33-51 is the constructor; 86-92 the method |
| 1, second part | "so that `self._signing_key` is the first 16 of them;" | shown, for the lines; it follows from them together with this sentence's condition on the key's decoding | fernet.py 33-51 |
| 1, last part | "`backend` is ignored." | shown | fernet.py 33-51 |
| 2, first part | "From the start of the call to its return, that instance's own dictionary holds exactly what its constructor's own lines put there," | condition, the process; what the constructor's lines put there is shown by fernet.py 33-51 |  |
| 2, last part | "so that `decrypt`, `_get_unverified_token_data`, `_verify_signature` and `_decrypt_data` are what the lines of the class `Fernet` bind to those names." | shown, for the bindings the lines make; that the instance reaches them follows from those lines together with this sentence's condition | fernet.py 86-92, 110-111, 129-129, 137-142 |
| 3 | "`token` is an instance of `str`, an instance of `bytes`, or an object of another class," | condition, what the call is handed; of the class of `token` it leaves no call out |  |
| 4, first part | "What the decoder answers for `token`, the clock's one reading and what each of the four calls of clauses 10a to 10d answers are taken as given:" | treatment, that the call reads the clock once is shown by fernet.py 86-92 |  |
| 4, second part | "the decoder's answer is what `base64.urlsafe_b64decode` gives when `Fernet._get_unverified_token_data` calls it with `token`," | definition, the call is at fernet.py 116-116; that where it returns it returns an object of class exactly `bytes` is a condition on what an answer is |  |
| 4, third part | "the clock's one reading is what `time.time` returns when `Fernet.decrypt` calls it with no argument;" | definition, the call is at fernet.py 86-92 |  |
| 4, fourth part | "the answers of the four calls are what `decryptor.update`, `decryptor.finalize`, `unpadder.update` and `unpadder.finalize` give when `Fernet._decrypt_data` calls them," | definition, the calls are at fernet.py 157-157, 159-159, 164-164 and 166-166; the classes of what they answer or raise are a condition on what an answer is |  |
| 4, fifth part | "the float the clock returns is neither" | condition, what an answer is: of the clock's reading |  |
| 4, last part | "HMAC-SHA256 is the RFC 2104 construction over SHA-256 with a block of 64 bytes," | definition |  |
| 5 | "Every exit that raises `InvalidToken` raises it with no argument," | shown | fernet.py 21-22, 115-118, 120-121, 123-124, 129-135, 143-146, 148-149, 158-161, 165-169 |
| 6 | "From the loading of the module to the return of the call, the names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them," | condition, the process, and the interpreter's own |  |
| 7 | "Clauses 1 to 10d stand in the order the call runs them," | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types: `Tok` (the kind of `token`), `Dec` (the decoder's answer), `Final` (a `finalize` call's answer),
  `Params` (the six parameters, total), `Asks` (the same, each answer an option), `Outcome`.
- Helpers: `urlChar` and `keyBytes` (the key's decoding, through `Assure.Base64.decode`),
  `signingKey` (clause 9, `key[:16]`), `beNat` (clause 5, a fold), `secsOfBits` (clause 6, `int()` of a float by its
  64 bits), `TimePasses` (clauses 7 and 8).
- The Prop, `Decrypts P key tok ttl : Outcome → Prop`, an inductive relation with eleven constructors, one per exit:
  `kind` (C1), `refused` and `raised` (C2), `version` (C3), `short` (C4), `expired` (C5, C6, C7), `future` (C5, C6,
  C8), `untagged` (C9), `decFail` (C10a, C10b), `unpFail` (C10a to C10d) and `returned` (C10a to C10d). Each carries
  its own test and the passing of every earlier test. It writes the slices as list operations in the statement's
  words: the timestamp `beNat ((data.drop 1).take 8)`, the tag `data.drop (data.length - 32)`, the message
  `data.take (data.length - 32)`, the ciphertext `(data.take (data.length - 32)).drop 25`; natural subtraction gives
  Python's slices at every length. By a program over the Prop's text with the comments removed, of the
  file's own definitions it names `signingKey`, `beNat` and `TimePasses`, of the file's types `Tok`, `Dec`, `Final`, `Params` and `Outcome`,
  and of the tree's other modules `Assure.PyHmac.hmacSha256`; the list operations it writes are the prover's own.
- The program, `decrypt P key tok ttl : Outcome`, which follows the control flow of lines 86-92, 110-127 and 129-169:
  `isTextOrBytes` (line 112), the decoder's answer (115-118), `parseData` (120-127: the empty data, the first byte,
  the length, then the timestamp), `ttl` turned into `time_info` with the clock's reading (88-91), `decryptData` (the
  two time tests, 143-149) and `verifyThen` (151-169: `tagOk` with the program's own slices `tagOf`, `msgOf` and
  `ctOf`, the last written as `mv[25:-32]` reads, `(data.drop 25).take (data.length - 32 - 25)`, then the four calls
  in their order). The program's ciphertext and the Prop's are shown equal by the lemma `ctOf_eq`
  (`List.drop_take`). Neither the Prop nor the program names the iv.
- `decryptAsked` is the same control flow over `Asks`: it reads `Q.dec tok` after the kind test, `Q.now` only where
  `ttl` is `some` and the parse passed, once, before either time test, `Q.decUpdate` on the ciphertext only where
  the tag is equal, `Q.decFinal` only after that answer, `Q.unpUpdate` on the joined bytes only where `Q.decFinal`
  gave bytes, `Q.unpFinal` only after that answer, and gives `none` where an answer it reads is `none`.
- The entry point `decryptRun` takes, argument by argument as its signature writes them: `key : List UInt8`, the
  key's bytes; `tok : Tok`, the token as bytes (`Tok.bytes` of a `List UInt8`), as code points (`Tok.str` of a
  `List Nat`) or as another object (`Tok.other`); `ttl : Option Int`; `dec : List (Tok × Dec)`, the decoder's table;
  `now : Option Nat`, the clock's answer as the 64 bits of a float, decoded by `secsOfBits` and nothing else;
  `decUpdate : List (List UInt8 × List UInt8)`, the table of `decryptor.update`, each row an argument's bytes and the
  returned bytes; `decFinal : Option Final`, the answer of `decryptor.finalize`, an option with no key;
  `unpUpdate : List (List UInt8 × List UInt8)`, the table of `unpadder.update`, rows of the same form;
  `unpFinal : Option Final`, the answer of `unpadder.finalize`. It returns an `Option Outcome`. The key and both
  `update` tables are bytes as `List UInt8`. Tables are read by `ask` (the first row whose key equals the question; no
  row, `none`; no default).
- The definitions the entry point reaches through other definitions of the file, in the file's order: `urlChar`,
  `keyBytes`, `signingKey`, `beNat`, `secsOfBits`, `isTextOrBytes`, `parseData`, `tagOf`, `msgOf`, `ctOf`, `tagOk`,
  `verifyThenAsked`, `decryptDataAsked`, `decryptAsked` and `ask` (fifteen). Of these, `ask` calls itself on the tail
  of the list it matches; the other fourteen, and `decryptRun` itself, do not call themselves (`beNat` is a
  `List.foldl`). Their bodies name two definitions imported from the tree, `Assure.Base64.decode` and
  `Assure.PyHmac.hmacSha256`. The file holds no `partial`, no `termination_by`, no `decreasing_by` and no `let rec`.
- The double quote is written nowhere in the Lean file as a character.

## Outcomes and answers: the map from the library

From the library's observed outcome to a constructor, by exact class and never by subclass:

- `Outcome.returned pt`: `decrypt` returned the bytes `pt`;
- `Outcome.invalid`: a raise of exactly `cryptography.fernet.InvalidToken` with no argument (the exits of clauses
  2, 3, 4, 7, 8, 9, 10b and 10d);
- `Outcome.typeError`: a raise of exactly `TypeError` with the one argument "token must be bytes or str";
- `Outcome.decodeRaised`: the very exception object the recorded decoder raised, no instance of `TypeError` or
  `binascii.Error`.

The recorded decoder's answers are classed as the handler `except (TypeError, binascii.Error):` at lines 117-118
classes them, a subclass included: `Dec.refused` for any instance of `TypeError` or `binascii.Error`, `Dec.raised` for
any other raise, `Dec.ok` for returned bytes. A row of `decryptor.update` or of `unpadder.update` is the argument's
bytes and the returned bytes (the argument of `decryptor.update` is a `memoryview`, recorded by its bytes). The
answer of `decryptor.finalize` or of `unpadder.finalize` is `Final.gave` of the returned bytes, or `Final.valueError`
for a raise of any instance of `ValueError`, as the handlers `except ValueError:` at lines 160 and 167 class it.

From a call to the entry point's arguments: an instance of `bytes` is `Tok.bytes` with its bytes, an instance of
`str` is `Tok.str` with its code points, any other object is `Tok.other`; `ttl` None is `none` and an int `l` is
`some l`; the key is the bytes passed to the constructor.

## Parameters

Each is one Not established item below, with its call's line and the lines read for the kind of its answer:

- `dec`: the decoder, `base64.urlsafe_b64decode(token)` at line 116 (the interpreter's `base64` module);
- `now`: the clock, `int(time.time())` at line 91 (the interpreter's `time` module);
- `decUpdate`: `decryptor.update(ciphertext)` at line 157, on the object `Cipher(self._aes, modes.CBC(iv)).decryptor()`
  returns at line 156 (`CipherContext`, `src/rust/src/backend/ciphers.rs` 282-291, 341-349, 674-681;
  `src/cryptography/hazmat/primitives/ciphers/base.py` 78, 128-131; `src/cryptography/hazmat/primitives/ciphers/modes.py`
  39);
- `decFinal`: `decryptor.finalize()` at line 159 (`src/rust/src/backend/ciphers.rs` 373-380 and 231-252);
- `unpUpdate`: `unpadder.update(plaintext_padded)` at line 164, on the object `_PKCS7_128.unpadder()` returns at line
  162 (`PKCS7UnpaddingContext`, `src/rust/src/padding.rs` 160-164 and 176-191;
  `src/cryptography/hazmat/primitives/padding.py` 48-49);
- `unpFinal`: `unpadder.finalize()` at line 166 (`src/rust/src/padding.rs` 193-216).

These ranges were read for the kinds of the answers and are cited by no clause. By a program over each theorem's binders, with the comments removed, ten of the twenty-six theorems take a hypothesis
whose statement names the parameters `P`, the asked parameters `Q`, or the entry point with its tables: `decrypt_ok`
(`hd : P.dec tok = Dec.ok data`); `decrypt_passed` (`hd : P.dec tok = Dec.ok data`, `ht : TimePasses ttl (beNat
((data.drop 1).take 8)) P.now`); `verifyThen_sound` (`hd : P.dec tok = Dec.ok data`, `ht : TimePasses ttl (beNat
((data.drop 1).take 8)) P.now`); `decrypt_complete` (`h : Decrypts P key tok ttl o`); `verifyThenAsked_sound` (`h :
verifyThenAsked Q key data = some o`, `hA : Agrees Q P`); `decryptDataAsked_sound` (`h : decryptDataAsked Q key data
ts ti = some o`, `hA : Agrees Q P`); `decryptAsked_sound` (`h : decryptAsked Q key tok ttl = some o`, `hA : Agrees Q
P`); `decryptRun_sound` (`h : decryptRun key tok ttl dec now decUpdate decFinal unpUpdate unpFinal = some o`, `hC :
Covers dec now decUpdate decFinal unpUpdate unpFinal P`); `stale_refused` (`h : P.dec tok = Dec.ok data`, `hs : (beNat
((data.drop 1).take 8) : Int) + l < P.now`); `untagged_never_decrypted` (`hg : ∀ data, P.dec tok = Dec.ok data →
data.drop (data.length - 32) ≠ Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32))`). A
hypothesis that names `P.dec`, `P.now`, `Agrees` or `Covers` is on what a parameter answers; one stated through
`Decrypts`, `decrypt`, an asked program or the entry point is on what the Prop or a program gives under the
parameters. The other sixteen theorems of the file take none.

## The reading of the clock

- Its type and form: `time.time` returns a float, the entry point takes its 64 bits, and the model's reading is
  `int()` of it, `secsOfBits`.
- Its count: one read, `int(time.time())` at line 91, where clauses 1 to 5 pass and `ttl` is not None, and none
  otherwise; `decryptAsked` reads `Q.now` in exactly that place.
- Its bound: `clockInScope`, a finite float; the library's arithmetic is the interpreter's unbounded integers and no
  message writes the reading, so no digit bound is needed.
- Set or observed: the Not established item on a set reading says what the model leaves open of it.

## The domain and the environment

`inDomain key tok ttl` (named as `theorems.domain`) reads the input alone: the key's strict
decoding, with `-` and `_` read as `+` and `/`, is 32 bytes; a bytes token holds at most 4096 bytes; a str token at
most 4096 code points, each at most 0x10FFFF; a `ttl`, where given, lies between minus and plus 2 to the 63. A token
of another kind is not bounded. No join carries a hypothesis on the input, so the domain has no theorem of its own.

`clockInScope now` is the environment's predicate, over the recorded clock answer alone: `true` where no clock
was read, and otherwise the answer is below 2 to the 64 and `secsOfBits` of it is
`some` (a float that is neither an infinity nor a NaN, so that `int()` of it returns). Its reason: the join's
clock is an `Int`, the reading `int()` gives of a finite float. No theorem takes it as a hypothesis. It has no key
under `theorems` in `CITATION.json`.

Each conjunct of both has its Not established item below.

## Thresholds

- `timestamp + ttl` against the reading: equal to it (passes) and one below it (refused, clause 7);
- the reading plus 60 against the timestamp: equal to it (passes) and one below it (refused, clause 8);
- the length 9 (8 bytes and 9 bytes, each with a `ttl` given: both end `invalid`, and the clock's row is asked at 9
  bytes and not at 8);
- the length 32 of the tag (31 bytes and 32 bytes: a 32-byte data carries a right tag only where it is the HMAC of
  the empty message and begins with 0x80; `decryptor.update` is asked at 32 bytes and not at 31);
- the version byte (0x80 against 0x7f and 0x81);
- the domain's bounds: 4096 bytes, 4096 code points, the code point 0x10FFFF, and a `ttl` of minus and plus 2 to
  the 63.

## Values recomputed with an independent tool

The values below are CPython's own `int()` of a float, with `struct.pack('>d', x)` read back as an unsigned 64-bit
integer, under `python3.14 -VV`: `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC
13.3.0]`. No `example` in the file holds them. Values (float, its bits, `int()`):

- 1762905600.75, bits 4745180970006609920, 1762905600;
- -0.5, bits 13826050856027422720, 0 (truncation toward zero);
- -1234.9, bits 13876517999937690010, -1234;
- 2 to the 62 (4611686018427387904.0), bits 4886405595696988160, 4611686018427387904.

The constants 2 to the 63 (9223372036854775808), 2 to the 64 (18446744073709551616) and 0x10FFFF (1114111) were
recomputed with the same interpreter. The constant 60 is `_MAX_CLOCK_SKEW` at line 25 of
`src/cryptography/fernet.py`. The file holds no table transcribed from a data file.

## Theorems

All in namespace `Assure.FernetDecrypt`, with `variable (P : Params) (Q : Asks) (key : List UInt8) (tok : Tok)
(ttl : Option Int)`. Axioms: propext, Classical.choice and Quot.sound at most (`ask_mem` uses none).

```lean
theorem decrypt_iff (o : Outcome) : decrypt P key tok ttl = o ↔ Decrypts P key tok ttl o

theorem decryptAsked_sound (o : Outcome) (h : decryptAsked Q key tok ttl = some o)
    (hA : Agrees Q P) : decrypt P key tok ttl = o

theorem decryptAsked_total : decryptAsked P.asks key tok ttl = some (decrypt P key tok ttl)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem decryptRun_sound (dec : List (Tok × Dec)) (now : Option Nat)
    (decUpdate : List (List UInt8 × List UInt8)) (decFinal : Option Final)
    (unpUpdate : List (List UInt8 × List UInt8)) (unpFinal : Option Final) (o : Outcome)
    (h : decryptRun key tok ttl dec now decUpdate decFinal unpUpdate unpFinal = some o)
    (hC : Covers dec now decUpdate decFinal unpUpdate unpFinal P) :
    decrypt P key tok ttl = o

theorem returns_iff (pt : List UInt8) :
    decrypt P key tok ttl = Outcome.returned pt ↔
    tok ≠ Tok.other ∧ ∃ data, P.dec tok = Dec.ok data ∧ data.head? = some 0x80 ∧ 9 ≤ data.length ∧
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now ∧
      data.drop (data.length - 32) = Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) ∧
      ∃ f u, P.decFinal = Final.gave f ∧ P.unpFinal = Final.gave u ∧
        pt = P.unpUpdate (P.decUpdate ((data.take (data.length - 32)).drop 25) ++ f) ++ u

theorem stale_refused (data : List UInt8) (l : Int) (h0 : tok ≠ Tok.other) (h : P.dec tok = Dec.ok data)
    (hv : data.head? = some 0x80) (hl : 9 ≤ data.length) (ht : ttl = some l)
    (hs : (beNat ((data.drop 1).take 8) : Int) + l < P.now) :
    decrypt P key tok ttl = Outcome.invalid

theorem untagged_never_decrypted (du uu : List UInt8 → List UInt8) (df uf : Final)
    (hg : ∀ data, P.dec tok = Dec.ok data →
      data.drop (data.length - 32) ≠ Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32))) :
    decrypt { P with decUpdate := du, decFinal := df, unpUpdate := uu, unpFinal := uf } key tok ttl =
      decrypt P key tok ttl

theorem no_clock_without_ttl (n : Int) :
    decrypt { P with now := n } key tok none = decrypt P key tok none
```

`decrypt_iff` carries no hypothesis on the input and is proved from two lemmas, `decrypt_sound` (the program's
outcome satisfies the Prop) and `decrypt_complete` (each constructor of the Prop is the program's outcome).
`decryptAsked_sound`, `decryptAsked_total` and `decryptRun_sound` close. The proof of `decryptRun_sound` names `decryptAsked_sound` and `ask_mem`.
Helper lemmas in the file, not named in `CITATION.json`:
`isTextOrBytes_false`, `isTextOrBytes_true`, `parseData_none`, `parseData_some`, `ctOf_eq`, `tagOk_iff`, `tagOk_false`,
`decrypt_ok`, `decrypt_passed`, `verifyThen_sound`, `decrypt_sound`, `decrypt_complete`, `verifyThenAsked_sound`,
`decryptDataAsked_sound`, `verifyThenAsked_total`, `decryptDataAsked_total`, `verifyThen_untagged`.

Open goals: none. Each of the nine names under `theorems` in `CITATION.json` points at a declaration the file
holds.

- Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
  `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable
  stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a test between
  literals on the way to closing it. A step at a hypothesis is read by that hypothesis. The lines by that rule, six
  lines in five theorems: line 333 in
  `isTextOrBytes_false`, where `cases tok <;> simp [isTextOrBytes]` closes, for the case `Tok.other`, the goal
  `isTextOrBytes Tok.other = false ↔ Tok.other = Tok.other` (by a reading of the proof and by no run; its other two
  goals name the variables `b` and `cs`); line 336 in `isTextOrBytes_true`, the same for the goal
  `isTextOrBytes Tok.other = true ↔ Tok.other ≠ Tok.other` (by a reading of the proof and by no run; its other two
  goals name a variable); line 341 in `parseData_none`, where `simp [parseData]` closes
  `parseData [] = none ↔ [].head? ≠ some 128 ∨ [].length < 9`; lines 584 and 590 in `decryptDataAsked_sound`, where
  `rfl` closes `Outcome.invalid = Outcome.invalid`; line 621 in `decryptAsked_sound`, where `rfl` closes
  `Outcome.invalid = Outcome.invalid`. Of these five theorems one is named in the theorems block of `CITATION.json`,
  `decryptAsked_sound` (as `asked_sound`); `isTextOrBytes_false`, `isTextOrBytes_true`, `parseData_none` and
  `decryptDataAsked_sound` are not. What rests on them: the proof of `decrypt_iff` names `decrypt_sound` and
  `decrypt_complete`, and the proof of each of those two names `isTextOrBytes_false`, `isTextOrBytes_true` and
  `parseData_none`, so `decrypt_iff` rests on lines 333, 336 and 341; `decryptAsked_sound` holds line 621 and its
  proof names `decryptDataAsked_sound`, which holds lines 584 and 590; the proof of `decryptRun_sound` names
  `decryptAsked_sound` and `ask_mem`, so it rests on lines 584, 590 and 621; `decryptAsked_total` rests on none of the
  six: its proof names `decryptDataAsked_total`, whose proof names `verifyThenAsked_total`, whose proof names no
  theorem of the file. Beside the rule: the file holds no goal or hypothesis in which no variable stands closed by
  anything outside the five (by a reading of the proofs and by no run). A statement whose only names are bound by its
  own quantifier holds no variable and would be listed; the file holds none closed by one of the five words. The lines not listed, by class: `rfl` closing a goal that
  holds a variable (481, 508, 551, 564, 568, 572, 609, 613, 634, 640, 644, 647, 648, 668, 672, 673, 677, 752, 762,
  766, 767, 772, 783), since each goal names a variable of the proof's context; a term `rfl` proving that a term
  which names a variable is itself (398, 403, 466, 469, 496, 501, 737); `cases` closing a hypothesis that names a
  variable, or putting one in its place (461, 472, 543, 547, 550, 556, 560, 563, 567, 571, 583, 589, 605, 608, 612,
  620, 627, 633, 687, 693, 710), since each hypothesis names `o`, `l`, `l'`, `k`, `a`, `a'` or `n`; the lines of
  `simp` on a goal or hypothesis that names a variable (345, 347, 353, 358, 359, 361, 362, 366, 369, 374, 379, 391,
  401, 404, 412, 418, 423, 426, 434, 440, 443, 449, 460, 463, 465, 468, 470, 480, 484, 487, 498, 503, 507, 512, 516,
  520, 541, 554, 570, 582, 588, 592, 603, 616, 632, 642, 657, 659, 661, 662, 670, 675, 751, 764, 770, 776, 778; no
  line holds `simpa`); `omega` closing a goal that names a variable (346, 360, 364); a `cases ... with` that only
  opens a split (340, 352, 400, 410, 416, 421, 432, 438, 447, 458, 477, 639, 643, 646, 653, 667, 671, 676, 679, 709,
  735, 761, 765, 771, 774); and the lines of definitions on which `decide` stands, in `inDomain` (313, 315, 316, 320)
  and `clockInScope` (328), which no proof of the file names. The list was made by a read of every proof line of the
  file by hand against the rule; no program of the tree makes it. Not established: that the list is whole. Work that
  would establish it: a listing by the checker itself, or a second read of the file against the rule.

## Not established

- Not established: The decoder (parameter `dec`; its call: `src/cryptography/fernet.py` line 116, `base64.urlsafe_b64decode(token)`, defined in the interpreter's `base64` module): what `base64.urlsafe_b64decode` returns for a text or bytes, and which inputs it refuses: the interpreter's `_bytes_from_decode_data` encodes a `str` as ASCII and raises `ValueError` for a code point above 127, which the handler `except (TypeError, binascii.Error):` at line 117 does not catch, and `binascii.a2b_base64` with `strict_mode=False` drops bytes outside the alphabet and raises `binascii.Error` for bad padding. Work that would establish it: A node for the interpreter's URL-safe decoder over the tree's base64 model (M-B64), with its leniency stated, put in this parameter's place by a theorem.
- Not established: The clock (parameter `now`; its call: `src/cryptography/fernet.py` line 91, `int(time.time())`, defined in the interpreter's `time` module): that `time.time` is the system's time as a float of seconds, and that the reading is the one the library took. Work that would establish it: None in a model; a run can only record it.
- Not established: That the clock's reading is one the run set and not one observed, in every case that reads the clock but those of the one class run on the real clock. Work that would establish it: Further classes on the real clock whose exit is the same at any reading it gives; a reading on a threshold can be had only from a set one.
- Not established: `decryptor.update`, the call at line 157 (parameter `decUpdate`; `src/cryptography/fernet.py`), answered by `update` of the release's class `CipherContext` (`src/rust/src/backend/ciphers.rs` 341-349; the class at 282-291, made by `create_decryption_ctx` at 674-681 through `Cipher.decryptor`, `src/cryptography/hazmat/primitives/ciphers/base.py` 78 and 128-131, for `modes.CBC`, `src/cryptography/hazmat/primitives/ciphers/modes.py` 39): that the bytes it gives are the AES-128-CBC decryption, under the instance's encryption key and the iv, of the whole blocks of the ciphertext. Work that would establish it: The node M-CRYPTOGRAPHY-CBC-DECRYPTOR, whose surface is `update` and `finalize` of the object `Cipher.decryptor` returns for AES-128 in CBC, with AES and CBC stated from FIPS 197 and SP 800-38A, put in this parameter's place by a theorem.
- Not established: `decryptor.finalize`, the call at line 159 (parameter `decFinal`; `src/cryptography/fernet.py`), answered by `finalize` of the same class (`src/rust/src/backend/ciphers.rs` 373-380 and 231-252): that it gives bytes exactly where the ciphertext given to `update` was a whole number of blocks of 16 bytes, and raises `ValueError` otherwise. Work that would establish it: The same node, M-CRYPTOGRAPHY-CBC-DECRYPTOR.
- Not established: `unpadder.update`, the call at line 164 (parameter `unpUpdate`; `src/cryptography/fernet.py`), answered by `update` of the release's class `PKCS7UnpaddingContext` (`src/rust/src/padding.rs` 176-191; the class at 160-164, returned by `PKCS7.unpadder`, `src/cryptography/hazmat/primitives/padding.py` 48-49): that the bytes it gives are every whole block of its argument but the last. Work that would establish it: The node M-CRYPTOGRAPHY-PKCS7-UNPADDER, whose surface is `update` and `finalize` of the object `PKCS7.unpadder` returns, with PKCS7 unpadding stated from the release's text, put in this parameter's place by a theorem.
- Not established: `unpadder.finalize`, the call at line 166 (parameter `unpFinal`; `src/cryptography/fernet.py`), answered by `finalize` of the same class (`src/rust/src/padding.rs` 193-216): that it gives the last block with its PKCS7 padding removed, and raises `ValueError` exactly where what `update` left is not one block of 16 bytes or its padding is bad. Work that would establish it: The same node, M-CRYPTOGRAPHY-PKCS7-UNPADDER.
- Not established: The state behind the four answers, which no question carries: the decryptor is made at line 156 from `self._aes` and `modes.CBC(iv)`, with `iv = data[9:25]` at line 154, and neither the key nor the iv is an argument of `update` or of `finalize`; each `finalize` answers for what its own object's `update` was given; so the model does not state the iv, a model that took another iv would agree in every case, and a row holds for the one object of its own call and for no other. Work that would establish it: The two nodes named above, each with a build step that takes what its object is made from, composed with this one by a theorem; or a further parameter for `Cipher.decryptor`, keyed by the iv of the mode it is called on.
- Not established: A raise of `decryptor.update` or of `unpadder.update`, and a raise of either `finalize` that is no instance of `ValueError`: lines 157 and 164 stand outside the two `try` statements and the handlers at lines 160 and 167 catch `ValueError` alone, so such a raise leaves `decrypt` unchanged; the model has no kind of answer and no outcome for it, and no clause names one. Work that would establish it: A kind of answer for it, and an outcome that names the call and carries its argument, with cases, once an input is known that reaches one; a case of a run in which one is recorded is a disagreement, reported and kept.
- Not established: A call in which `decryptor.finalize` or `unpadder.finalize` is called twice: the cited lines call each once, and each is an option in the model, which holds one answer for it. Work that would establish it: None in a model; a run's count of the calls shows it, and a case whose record shows two calls of one is void, stays in the list and is counted as void.
- Not established: A table that holds one question twice: `ask` gives the first row's answer and refuses nothing, and the file holds no check of a table. The cited lines call the decoder once and each `update` once in a call, so the tables of one call hold one row for a question. Work that would establish it: A check of the tables in a run's own program, or cases.
- Not established: The bytes `decryptor.finalize` returns: the statement joins them after those of `decryptor.update`, `plaintext_padded += decryptor.finalize()`, and says nothing of their value or of what the order of the join at line 159 changes. Work that would establish it: The node M-CRYPTOGRAPHY-CBC-DECRYPTOR, which states what `finalize` returns.
- Not established: That the release's `HMAC`, a Rust class over OpenSSL, computes RFC 2104 HMAC-SHA256 as the tree's `Assure.PyHmac.hmacSha256` states it: the cited lines show the length test and the equality, the equality itself being OpenSSL's, `openssl::memcmp::eq`, which `bytes_eq` of `src/rust/cryptography-crypto/src/constant_time.rs` calls, and the digest itself is OpenSSL's. Work that would establish it: A cited reading of the OpenSSL release the wheel links, or a drawn case set of a stated size over keys and messages.
- Not established: Which `InvalidToken` exit ended a call: the eight exits of clauses 2, 3, 4, 7, 8, 9, 10b and 10d raise the same class with no argument, the record of a raise cannot tell them apart, and the model's outcome is the coarser `invalid`. Work that would establish it: A recorder on the release's own functions, or a further node per exit.
- Not established: The exception that leaves under clause 2's last half: the model says only that it is the decoder's own exception (`decodeRaised`). Work that would establish it: The decoder's node, with each class it raises as an outcome.
- Not established: The context an `InvalidToken` carries: raised inside a handler at lines 118, 135, 161 and 168, it has the caught exception as its `__context__`, and the model has no field for it. Work that would establish it: A field on the outcome and cases.
- Not established: A type restriction of the input: a `token` that is a `bytearray` or a `memoryview`: the test `isinstance(token, (str, bytes))` at line 112 refuses it with `TypeError`, which `Tok.other` holds; a subclass of `str` or of `bytes` whose methods are its own: the model's input type holds its code points or bytes only. Work that would establish it: An input kind for such a subclass and cases.
- Not established: A `ttl` that is neither None nor an int of class exactly `int`: a bool, which the interpreter adds as 0 or 1, a float, or an object whose `+` or `<` is its own or raises; the model's type cannot hold it, and a cited line would run its own code; a type restriction. Work that would establish it: An input kind for it and cases.
- Not established: A `key` argument of a class other than exactly `bytes`: a `str`, a `bytearray`, a `memoryview`, a subclass of `bytes`, or another object the interpreter's decoder takes, which the constructor decodes by the same call, `base64.urlsafe_b64decode(key)`: clause 0 leaves it out. The bytes keys the domain leaves out have their own item below, beside the domain. Work that would establish it: A scope clause and a statement for each.
- Not established: An instance of a subclass of `Fernet`, or one whose own dictionary holds other than what its constructor's own lines put there (an instance whose `_signing_key` or `_aes` was replaced after construction, or that holds its own `_verify_signature` or `_decrypt_data`), or whose class or the class it inherits from was changed after the release's lines made it (a class whose `_get_unverified_token_data` was replaced): clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: A process in which `base64`, `binascii`, `time`, `HMAC`, `InvalidSignature`, `InvalidToken`, `_MAX_CLOCK_SKEW`, `Cipher`, `modes`, `_PKCS7_128` or `_SHA256` was rebound in the module, or the object bound to one of them was changed in place, other than by the run's recorders and stand-ins. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: A decoder answer that is returned and is of a class other than exactly `bytes` (a subclass of `bytes`, a `bytearray` or another object): clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: An answer of `decryptor.update`, `decryptor.finalize`, `unpadder.update` or `unpadder.finalize` that is returned and is of a class other than exactly `bytes`: clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: `Fernet.decrypt_at_time` (94-102), `Fernet.extract_timestamp` (104-108), `MultiFernet.decrypt` (201-213, which reads the clock before it parses `token`), `MultiFernet.decrypt_at_time` (215-229), `MultiFernet.extract_timestamp` (231-240) and `MultiFernet.rotate` (187-199), each of which calls these helpers. Work that would establish it: A node for each, composed with this one.
- Not established: Encryption: nothing here says that a `token` `Fernet.encrypt` writes is accepted. Work that would establish it: A model of `_encrypt_from_parts` and a round-trip theorem with this function.
- Not established: That the run observes the decoder and the clock in the places it names, and the four calls of clauses 10a to 10d by recorders on methods of objects that calls of the release returned, which change nothing only if the library reads each where the run placed it and only if the wrapper handed back in a returned object's place does, in every use lines 156 to 166 make of it, what that object does. Work that would establish it: The nodes M-CRYPTOGRAPHY-CBC-DECRYPTOR and M-CRYPTOGRAPHY-PKCS7-UNPADDER, after which no recorder inside the release is needed.
- Not established: Domain, first conjunct: a key argument whose strict decoding, with `-` and `_` read as `+` and `/`, is not 32 bytes. The constructor refuses every such key that its lenient decoder also refuses, and a key the lenient decoder takes (one with bytes outside the alphabet, or with nonzero pad bits) is outside the domain. Work that would establish it: The constructor's node, with the decoder as its parameter.
- Not established: Domain, second conjunct: a bytes `token` above 4096 bytes. The theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Domain, third conjunct: a string `token` above 4096 code points, as for bytes. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Domain, fourth conjunct: a code point above 0x10FFFF. No `str` holds one. Work that would establish it: None.
- Not established: Domain, fifth conjunct: a `ttl` below minus 2 to the 63 or above 2 to the 63. The theorems hold for every integer, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: Environment (`clockInScope`), first conjunct: a recorded clock answer of 2 to the 64 or above. The record carries a float by the sixteen hex digits of its bits, which hold no value of 2 to the 64 or above. Handed such a number, the entry point reads its low 64 bits through `secsOfBits` and gives an outcome; `clockInScope` leaves it out, and no theorem takes `clockInScope` as a hypothesis. Work that would establish it: None.
- Not established: Environment (`clockInScope`), second conjunct: a clock answer that is an infinity or a NaN. `int()` raises `OverflowError` or `ValueError` at line 91, which leaves `decrypt`, and the model has no outcome for it; a case whose answer fails `clockInScope` is recorded as outside the environment in which agreement is claimed and not as agreement. Work that would establish it: An outcome for that raise and cases with such a stand-in answer.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
