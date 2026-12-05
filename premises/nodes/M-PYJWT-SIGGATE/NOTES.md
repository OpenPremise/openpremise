# M-PYJWT-SIGGATE: PyJWT's signature gate

File: `grammar/PyJwtSigGate.lean` (module `grammar.PyJwtSigGate`, namespace `Assure.PyJwtSigGate`), importing
nothing beyond `Init`. Library: PyJWT on PyPI, release 2.15.1, the registry's sdist, sha256
`4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8` (artefact URL and registry digest in
`CITATION.json`). Surface: how `PyJWS.decode_complete` (`jwt/api_jws.py`), with signature verification on, decides a
signature is valid, and the direct call `PyJWS._verify_signature`. This is one of three parts of the decode path
(parsing of the signed value, the signature gate, claim validation); the other two are their own nodes and are not in
the tree at this base.

## Scope of the statement

Clause 0 is the scope: the call the statement speaks of, of one of two methods, and what it is handed; the names the
cited lines read, replaced by nobody; the places the parameters stand at, with the conditions on what stands there;
what each clause speaks of; and that the tests run in the order of the clauses. It is part of the statement, and so of
the proposed row. Two readings of the model go with it: a tuple is read as the list of its elements, and a text is the
list of its code points, so a name holding a lone surrogate is carried.

## The statement (release 2.15.1; line ranges 1-based and inclusive)

Cited paths are relative to the sdist's single top-level directory, `pyjwt-2.15.1/`: `jwt/api_jws.py` is the member
`pyjwt-2.15.1/jwt/api_jws.py`.

C0. The statement speaks of a call, in CPython, on an instance of class exactly PyJWS, of one of two methods the class defines under these names: decode_complete or _verify_signature. The call, wherever this statement says it, is that call, which a caller makes, and never the call of _verify_signature that the lines of decode_complete themselves make. The instance's own dictionary holds none of the names decode_complete, _verify_signature and get_algorithm_by_name, and its options is of class exactly dict with texts as keys. The algorithm list is None or of class exactly list or tuple, each member a text, and a text, wherever this statement says one, is a str of class exactly str; options passed to the call are None or of class exactly dict with texts as keys; each value that the instance's options or the options passed hold under verify_signature or enforce_minimum_key_length is of class exactly bool; the key is of class exactly PyJWK, as its constructor left it and with a text as its algorithm_name, or an object of which each isinstance test the cited lines make returns false; and the signed value, the detached payload, the signing input and the signature are any objects. Where the method is decode_complete, the call has no extra keyword argument, and its merged options (the instance's options, overlaid by the options passed when any are passed) have a true verify_signature: clause 1 speaks of every such call, and clauses 2 to 7 speak of such a call that clause 1 does not refuse, whose signed value loads and for which the header checks and the detached-payload steps raise nothing, so that _verify_signature is called with a header that is a JSON object. Where the method is _verify_signature, the header is a JSON object, and clauses 2 to 7 speak of the call. A JSON object, wherever this statement says one, is a dict of class exactly dict whose keys are texts and whose values JSON can produce. From the import of the package to the return of the call, the names that the cited lines of the two methods and of get_algorithm_by_name read, warnings apart, are bound as follows, each replaced by nobody: decode_complete, _verify_signature and get_algorithm_by_name of the class PyJWS, the class PyJWK, DecodeError, InvalidAlgorithmError, InvalidKeyError, InvalidSignatureError, InvalidTokenError, InsecureKeyLengthWarning, RemovedInPyjwt3Warning, has_crypto and requires_cryptography are what the package's own lines bound, and isinstance, list, tuple, KeyError, NotImplementedError and the methods of dict, list, tuple, str and bytes that those lines call are the interpreter's. The parameters stand at these places: the loader and the header check are self._load and self._validate_headers as decode_complete calls them; the registry is the instance's _algorithms, which get_algorithm_by_name subscripts once with the header's alg; the chosen object is the registry's answer or, with a PyJWK key, the key's Algorithm, and its prepare_key, check_key_length and verify are read on it where the cited lines call them; and warnings.warn is as those lines evaluate it. A PyJWK key's algorithm_name, Algorithm and key are what its constructor's lines set. At each place the statement speaks of whatever stands there during the call, through its answers alone, on these conditions: it is read and called as the cited lines read and call it; the loader returns a tuple of four values or raises, the header among them being a JSON object; the header check returns or raises; the registry's subscript returns an object, or raises an exception that is not an instance of NotImplementedError; prepare_key returns or raises; check_key_length and verify each return a value whose truth test returns; warnings.warn returns; and none changes the instance, the options, the list, the header, the key or a name this clause fixes. The tests run in the order of the clauses, clauses 3 and 4 being the two branches on the key. From the start of the call to its return, code that changes the instance, the options, the list, the header, the key, one of those names or what stands at one of the places, another thread's included, is left out, whatever it changes. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call.
   Cited (2.15.1): `jwt/api_jws.py` 222-230; `jwt/api_jws.py` 231-238; `jwt/api_jws.py` 239-245; `jwt/api_jws.py` 247-250; `jwt/api_jws.py` 252-275; `jwt/api_jws.py` 277-285; `jwt/api_jws.py` 376-377; `jwt/api_jws.py` 397-446; `jwt/api_jws.py` 102-121; `jwt/api_jwk.py` 19-20; `jwt/api_jwk.py` 73-87.

C1. When the merged options' verify_signature is true, PyJWS.decode_complete raises DecodeError with the message 'It is required that you pass in a value for the "algorithms" argument when calling decode().' when the algorithm list is None or empty and the key is not a PyJWK; it does so before the signed value is read, and PyJWS._verify_signature makes no such check.
   Cited (2.15.1): `jwt/api_jws.py` 239-245; `jwt/api_jws.py` 247-250; `jwt/api_jws.py` 252-252; `jwt/api_jws.py` 277-285; `jwt/api_jws.py` 397-446; `jwt/exceptions.py` 15-18.

C2. In PyJWS._verify_signature, when the algorithm list is None and the key is a PyJWK, the list becomes the one-element list of the key's algorithm name; a header with no alg member is refused with InvalidAlgorithmError 'Algorithm not specified'; a falsy alg of any JSON type, the empty text included, is refused, and when the list is not None an alg for which the list's membership test fails is refused, both with InvalidAlgorithmError 'The specified alg value is not allowed'. When the list is still None no membership test is made, which clause 1 rules out through decode_complete, so it happens only in a direct call with a key that is not a PyJWK. With a PyJWK and an empty list the list is not replaced, and every alg is refused here.
   Cited (2.15.1): `jwt/api_jws.py` 376-377; `jwt/api_jws.py` 397-416; `jwt/exceptions.py` 65-68.

C3. With a PyJWK key, a header alg that does not equal the key's algorithm name is refused with InvalidAlgorithmError naming both, which, since clause 2 has refused it when no list was passed, is reached only with a passed list that holds the header's alg; otherwise the algorithm object the key took from the default table when it was built prepares the key's own material and is the object of clauses 5 to 7, and the instance's registry is not consulted.
   Cited (2.15.1): `jwt/api_jws.py` 418-430; `jwt/api_jwk.py` 19-20; `jwt/api_jwk.py` 73-87; `jwt/algorithms.py` 142-173.

C4. With any other key, the instance's registry is looked up with the header's alg and the entry found is the object of clauses 5 to 7. An exception from the lookup that is an instance of KeyError becomes NotImplementedError, which is refused with InvalidAlgorithmError 'Algorithm not supported'; any other exception from the lookup propagates.
   Cited (2.15.1): `jwt/api_jws.py` 431-436; `jwt/api_jws.py` 102-121.

C5. The chosen object's prepare_key is called once, on the PyJWK's key material or on the key itself, after the object is chosen and before the key-length check; no handler surrounds the call, so whatever it raises propagates.
   Cited (2.15.1): `jwt/api_jws.py` 429-430; `jwt/api_jws.py` 436-436.

C6. The chosen object's check_key_length is called on the prepared key, and a true return value is the key-length message. With a message, enforce_minimum_key_length is read from the effective options, a missing value reading false: when it reads true, InvalidKeyError is raised with the message; otherwise warnings.warn is called with the message and the category InsecureKeyLengthWarning, a subclass of UserWarning, and when that call returns, verification goes on. The effective options are the merged options through decode_complete; in a direct call they are the options passed, read alone and not merged with the instance's, or the instance's options when none are passed. At construction the instance's options are the defaults, in which enforce_minimum_key_length is false, overlaid by the options the instance was built with.
   Cited (2.15.1): `jwt/api_jws.py` 406-406; `jwt/api_jws.py` 438-443; `jwt/api_jws.py` 58-60; `jwt/api_jws.py` 239-245; `jwt/api_jws.py` 277-285; `jwt/api_jws.py` 54-56; `jwt/exceptions.py` 59-62; `jwt/warnings.py` 7-11.

C7. A call that clauses 1 to 6 have not ended returns exactly when the chosen object's verify returns a true value on the signing input, the prepared key and the signature; otherwise InvalidSignatureError, a subclass of DecodeError, is raised with 'Signature verification failed'.
   Cited (2.15.1): `jwt/api_jws.py` 445-446; `jwt/api_jws.py` 287-291; `jwt/exceptions.py` 15-25.

- `jwt/api_jws.py` sha256 `80e83b3a4089f6a19692bb5b2f56784edc3bd65bf74043bad7a230f9c5bdcf12`
- `jwt/exceptions.py` sha256 `3540f48760343221d5e94f933edfc0af4a6b9c01f1c892748ba2c7216cddf154`
- `jwt/api_jwk.py` sha256 `ed5a1f0f48e3a56b92fc94707af7772bc932fb90181440cea1c6c6c4d51e6c47`
- `jwt/algorithms.py` sha256 `31e174916a77d17f4ed9dbcd3b869e9264a146aaf8d97f02d9b43bf828fe0441`
- `jwt/warnings.py` sha256 `8904ef3fe34f0d003eb6e84f86389f124611a8c520b5ef7d88e3cc25cfc32c99`

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from jwt/api_jws.py 42-62, 102-121, 216-291, 376-377 and 397-446 and jwt/api_jwk.py 19-20 and 73-87 of the pinned 2.15.1 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call, in CPython, on an instance of class exactly PyJWS," | condition, explicit: the call the statement speaks of, and the instance it is made on; the two methods' heads are at api_jws.py 222-230 and 397-405 |  |
| 2 | "The call, wherever this statement says it, is that call, which a caller makes," | definition, the call the lines of decode_complete make is at api_jws.py 277-285 |  |
| 3 | "The instance's own dictionary holds none of the names decode_complete, _verify_signature and get_algorithm_by_name," | condition, what the call is handed |  |
| 4 | "The algorithm list is None or of class exactly list or tuple, each member a text," | condition, what the call is handed; what a text means is a definition; the isinstance tests are at api_jws.py 247-247, 408-408 and 418-418 |  |
| 5, first part | "Where the method is decode_complete, the call has no extra keyword argument," | condition, explicit: what the call is handed; the merge of the options is at api_jws.py 239-245 |  |
| 5, last part | "clause 1 speaks of every such call," | condition, explicit: which calls each clause speaks of; that the signed value loads, and that the header checks and the detached-payload steps raise nothing, is what answers are (api_jws.py 252-275); that _verify_signature is then called is shown by api_jws.py 277-285 |  |
| 6 | "Where the method is _verify_signature, the header is a JSON object," | condition, what the call is handed |  |
| 7 | "A JSON object, wherever this statement says one, is a dict of class exactly dict" | definition |  |
| 8 | "From the import of the package to the return of the call, the names that the cited lines of the two methods and of get_algorithm_by_name read," | condition, the process; the lines are api_jws.py 222-230, 231-238, 239-245, 247-250, 252-275, 277-285, 287-291, 397-446 and 102-121 |  |
| 9 | "The parameters stand at these places:" | shown, that these are the places the parameters stand at is a definition | api_jws.py 252-252, 254-254, 102-121, 418-430, 431-436, 438-443, 445-446 |
| 10 | "A PyJWK key's algorithm_name, Algorithm and key are what its constructor's lines set." | shown, the reads of them are at api_jws.py 408-409, 424-427 and 429-430 | api_jwk.py 73-87 |
| 11 | "At each place the statement speaks of whatever stands there during the call, through its answers alone, on these conditions:" | condition, explicit: what an answer is; the reads and calls are at api_jws.py 252-252, 254-254, 102-121, 429-430, 436-436, 438-443 and 445-446 |  |
| 12 | "The tests run in the order of the clauses," | treatment |  |
| 13 | "From the start of the call to its return, code that changes the instance," | condition, the process, explicit in what it leaves out |  |
| 14 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## What the statement says against the cited lines

- Clause 0 puts the scope in the statement. A call with extra keyword arguments is outside it: lines 231-238 call
  `warnings.warn` (category `RemovedInPyjwt3Warning`) before the options are merged. The list is None or a list or
  tuple of text: on a plain string, line 415's `in` is a substring test. Clauses 2 to 7 speak of a call that reaches
  line 277 (the signed value loads and lines 252-275 raise nothing) and of a direct call, each with a header that is a
  JSON object (lines 376-377 for a loaded value). The method's head is at lines 222-230. The call is the caller's own;
  the call of `_verify_signature` at lines 277-285 is the lines' own. The names the cited lines read are the package's
  and the interpreter's, replaced by nobody. The parameters stand at places (lines 252 and 254; line 115, reached from
  line 433; lines 429, 430, 436, 438 and 445; line 443), and the statement speaks of whatever stands at each through
  its answers alone, on the conditions the clause lists. A PyJWK key's `algorithm_name`, `Algorithm` and `key` are set
  at jwt/api_jwk.py lines 73, 76 and 83.
- Clause 1 quotes the message, and says the check precedes the reading of the signed value (line 252 is cited for
  that). That `_verify_signature` makes no such check is a reading of the whole function (lines 397-446).
- Clause 2's last sentence: with a `PyJWK` and an empty list (which passes clause 1, since the key is a `PyJWK`),
  line 408 tests `algorithms is None`, not falsiness, so the empty list is kept and line 415 refuses every
  algorithm. A case with a `PyJWK` and an empty list reaches it.
- Clause 3 says the refusal's message names both algorithms (lines 425-428, an f-string) rather than quoting it, and
  cites the default table (`jwt/algorithms.py` 142-173) and the `PyJWK` constructor's binding (`jwt/api_jwk.py` 73-87).
- Clause 4 does not say what the registry holds. At construction (lines 39-56; the registry at lines 44-52) it is the
  default table (`jwt/algorithms.py` 142-173), whole when the instance was built with no list (line 46 tests
  `algorithms is not None`) and otherwise narrowed to that list's names. The model takes the registry's answer as the
  observed parameter `registered`, so no case's agreement can test that sentence: it is a Not established item and no
  part of the clause. The clause says nothing of the registry after `register_algorithm` or
  `unregister_algorithm` either. It does not say which message the
  `NotImplementedError` carries: lines 117-121 give it one message for the twelve names that need the cryptography
  package when that package is absent and another otherwise, line 434 catches the one class, and the outcome is
  "Algorithm not supported" either way. No case could tell the two messages apart, so that is a Not established item
  and no part of the clause.
- Clause 5 says on what preparation is called: the `PyJWK`'s key material (line 430) or the key itself (line 436).
- Clause 6 names every source of the effective options (line 406): through `decode_complete` the merged options
  (lines 239-245, passed as `options=merged_options` by the call at 277-285); in a direct call the options passed,
  read alone, or the instance's options when none are passed. At construction the instance's options are the defaults
  overlaid by the options it was built with (lines 54-56 and 58-60), and a missing value reads false (the `.get`
  default at line 440). It names `InsecureKeyLengthWarning` as a subclass of `UserWarning` (`jwt/warnings.py` 7-11).
- Clause 7 names `InvalidSignatureError` as a subclass of `DecodeError` (`jwt/exceptions.py` 15-25). Through
  `decode_complete` the call returns at lines 287-291.
- No line number, file name or release is in a clause's text; they are in the citations.

An exception from the registry's subscript that is an instance of both KeyError and NotImplementedError is caught at jwt/api_jws.py line 116 as a KeyError, and the call is refused; clause 0's condition on the subscript leaves such a call outside the statement.

## The model

Types: `HeaderAlg` (`missing`, `falsy`, `text name`, `other`), `KeyKind` (`jwk name`,
`other`), `PrepResult` (`prepared`, `refused`, `raised`), `Params`, `Outcome` (`preconditionRefused`,
`algNotSpecified`, `algNotAllowed`, `algNotKeys`, `algNotSupported`, `lookupRaised`, `prepRefused`, `prepRaised`,
`keyLengthRefused`, `signatureRefused warned`, `passes warned`). Every inductive derives `Repr` and `DecidableEq`.

Parameters (`Params`), each indexed by algorithm name and standing for this call's key, signing input and signature:

- `registered n`: the instance registry's lookup returned an entry for the text `n` (clause 4);
- `otherLookupRaises`: the lookup for a header algorithm that is not text raised another exception rather than a
  `KeyError` (clause 4);
- `prep n`: the chosen object's `prepare_key` returned, raised `InvalidKeyError`, or raised another exception
  (clause 5);
- `lengthMsg n`: its `check_key_length` returned a true value (clause 6);
- `verify n`: its `verify` returned a true value (clause 7).

For a `PyJWK` the object is the key's own, on the key's material, read at the key's name (equal to the header's text
by then); for another key it is the registry's entry, on the key. The key-length check and the verifier are read only
where preparation returned. No theorem assumes a property of a parameter.

The Prop (written from the clauses):

- `Listed allow key l` (clause 2): `l` is the list line 415 tests: the passed list, or the one-element list of a
  `PyJWK`'s name when none was passed.
- `AlgPasses allow key alg` (clause 2): a non-empty text that is an element of every listed list, or a truthy
  non-text with no listed list.
- `Chooses P key alg n` (clauses 3 and 4): the `PyJWK`'s own object when the header's algorithm is the text of its
  name, or the registry's entry for the header's text.
- `Tail P strict n` (clauses 5 to 7): the relation of preparation, the key-length policy and the verifier to the
  outcome.
- `VerifySignature P allow key alg strict` (clauses 2 to 7): six constructors. Five are the exits before an object
  is chosen (`algNotSpecified`, `algNotAllowed`, `algNotKeys`, `algNotSupported`, `lookupRaised`), each with its own
  test and the passing of the earlier tests. The sixth, `chosen`, carries the passing of the earlier tests, the
  choice (`Chooses`) and a case of `Tail`: the five exits after the object is chosen (`prepRefused`, `prepRaised`,
  `keyLengthRefused`, `signatureRefused`, `passes`) are the five constructors of `Tail`, reached through `chosen`.
- `Precondition allow key` (clause 1) holds exactly when clause 1 refuses the call: the list is None or empty and
  the key is not a `PyJWK`. A call that goes on to clauses 2 to 7 has `¬ Precondition allow key`, which is how
  `gate_cases` and `gate_passes` read.
- `Gate P allow key alg strict` (clause 1, then clauses 2 to 7).

The program (written from the source's control flow): `algorithmsAt408` (lines 408-409), `refusedAt415` (line 415,
with membership as `List.contains`), `chooseAndVerify` (lines 418-436 and the lookup at 114-121),
`prepareAndVerify` and `afterPrepare` (lines 430/436 and 438-446), `verifySignature` (lines 406-446) and `gate` (line
247 then the call at 277-285).

## Theorems (all in `Assure.PyJwtSigGate`; the binders `(P : Params) (allow : Option (List (List Nat)))
(key : KeyKind) (alg : HeaderAlg) (strict : Bool)` come from one `variable` line, each theorem taking those it
mentions)

The join is `gate_iff`; `verifySignature_iff` is the join for the direct call. None carries a hypothesis on the
input, so no theorem relating `inDomain` to a hypothesis is needed. Every theorem's axioms are within propext and
Quot.sound (read with `#print axioms`; the file holds no such command).

```lean
theorem refusedAt415_eq_false_iff (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (h0 : alg ≠ HeaderAlg.missing) :
    refusedAt415 (algorithmsAt408 allow key) alg = false ↔ AlgPasses allow key alg

theorem prepareAndVerify_iff (P : Params) (strict : Bool) (n : List Nat) (o : Outcome) :
    prepareAndVerify P strict n = o ↔ Tail P strict n o

theorem verifySignature_present (h0 : alg ≠ HeaderAlg.missing) :
    verifySignature P allow key alg strict =
      if refusedAt415 (algorithmsAt408 allow key) alg then Outcome.algNotAllowed
      else chooseAndVerify P key alg strict

theorem verifySignature_iff (o : Outcome) :
    verifySignature P allow key alg strict = o ↔ VerifySignature P allow key alg strict o

theorem gate_cases :
    (Precondition allow key ∧ gate P allow key alg strict = Outcome.preconditionRefused) ∨
    (¬ Precondition allow key ∧ gate P allow key alg strict = verifySignature P allow key alg strict)

theorem gate_iff (o : Outcome) :
    gate P allow key alg strict = o ↔ Gate P allow key alg strict o

theorem gate_eq_verifySignature
    (h : (∃ m, key = KeyKind.jwk m) ∨ (∃ a l, allow = some (a :: l))) :
    gate P allow key alg strict = verifySignature P allow key alg strict

theorem gate_precondition (h : allow = none ∨ allow = some []) :
    gate P allow KeyKind.other alg strict = Outcome.preconditionRefused

theorem verifySignature_ne_precondition :
    verifySignature P allow key alg strict ≠ Outcome.preconditionRefused

theorem gate_passes (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ¬ Precondition allow key ∧ ∃ n, AlgPasses allow key alg ∧ Chooses P key alg n ∧
      Tail P strict n (Outcome.passes w)

theorem allowlist_sound (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ∃ n, alg = HeaderAlg.text n ∧ n ≠ [] ∧
      ((∃ l, allow = some l ∧ n ∈ l) ∨ (allow = none ∧ key = KeyKind.jwk n))

theorem jwk_binding (m : List Nat) (w : Bool)
    (h : gate P allow (KeyKind.jwk m) alg strict = Outcome.passes w) :
    alg = HeaderAlg.text m

theorem pass_implies_verify (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ∃ n, alg = HeaderAlg.text n ∧ P.prep n = PrepResult.prepared ∧ P.verify n = true

theorem warning_only_nonstrict
    (h : gate P allow key alg strict = Outcome.passes true ∨
         gate P allow key alg strict = Outcome.signatureRefused true) :
    strict = false ∧ ∃ n, alg = HeaderAlg.text n ∧ P.prep n = PrepResult.prepared ∧ P.lengthMsg n = true

```

Open goals: none. Every theorem listed above is in the file and closed.

## Interface for the conformance run

`gateRun` (a call through `PyJWS.decode_complete` with verification on) and `verifySignatureRun` (a direct call to
`_verify_signature`) take: `allow : Option (List (List Nat))` (none for None; a tuple is sent as the list of its
elements), `jwk : Option (List Nat)` (`some name` for a `PyJWK`, `none` for any other key), `algCode : Nat` (0
missing, 1 a falsy value that is not a text, 2 a text with the code points `algText`, any other value a truthy
non-text; a text is always code 2, the empty text included), `algText`, `strict` (the truth of
`enforce_minimum_key_length` in the effective options), and one finite table with a default per parameter:
`registered`/`registeredElse`, `otherLookupRaises`, `prep`/`prepElse` (codes: 0 prepared, 1 refused, any other
value raised), `lengthMsg`/`lengthMsgElse`, `verify`/`verifyElse`. A table answers with the first pair whose name
equals the name asked, and with its default otherwise (`lookupTable`). Each entry point decodes its arguments
(`decodeKey`, `decodeAlg`, `decodePrep`, `tableParams`) and calls `gate` or `verifySignature`; no theorem is asked
of the decoding. Every definition an entry point reaches is by structural recursion or none (`lookupTable` is
structural on the table; `List.contains`, `List.isEmpty` are core's).

The map from the library's observed outcome to a constructor, by exact class and message, never by subclass:

- `preconditionRefused`: exactly `DecodeError` with the message of clause 1 (the class is also the one parsing of the
  signed value raises, and `InvalidSignatureError` is a subclass of it, so class alone does not decide);
- `algNotSpecified`, `algNotAllowed`, `algNotKeys`, `algNotSupported`: exactly `InvalidAlgorithmError`, told apart by
  the messages "Algorithm not specified", "The specified alg value is not allowed", the one beginning "Token
  algorithm" (lines 425-428), and "Algorithm not supported"; the exception's cause is not read, so the two
  messages the `NotImplementedError` behind `algNotSupported` can carry (lines 117-121) are not told apart;
- `lookupRaised`: an exception of any other class out of the registry lookup (line 433), which the run records with
  the `otherLookupRaises` answer;
- `prepRefused`: `InvalidKeyError` raised by `prepare_key`; `prepRaised`: an exception of any other class raised by
  `prepare_key`, recorded with the `prep` answer;
- `keyLengthRefused`: exactly `InvalidKeyError` whose message is the string `check_key_length` returned;
- `signatureRefused warned`: exactly `InvalidSignatureError` with "Signature verification failed";
- `passes warned`: the call returned;
- `warned`: whether a call to `warnings.warn` with the category `InsecureKeyLengthWarning` was recorded.

## The case list and the runs

The run recorded here was made by the node's own driver, with recorders at parameter places alone: on the instance
each case builds, `_algorithms` is replaced by a dict subclass holding the same entries whose subscript records and
calls the real one, and on each algorithm object `prepare_key`, `check_key_length` and `verify` are set to recorders
that call the real ones. Each case ran with every warning let through and kept, and 16 of the 222 recorded one. No
function of the release that the cited lines name was replaced, so no recorded call stands outside clause 0 on
account of a replaced name. Each figure below is a figure of that run. `CITATION.json` lists no validated release
and its conformance values are empty, since the run was not made by the tree's own footing job.

`CASES.json` holds 222 cases, inputs only. `CONFORMANCE.json` names the run's record and its observed tables; both
are in this folder as the run wrote them, with the one substitution that file states. The run was made once, on a
host, at the commit that added the case list; the Lean file and the case list are the same bytes there as here.
For each case it made one real call at release 2.15.1 and had Lean's kernel check the case's equations: one on the
outcome, one on the domain, and the miss equations described next. In that run all 222 cases agree and all are inside
the domain. A planted equation that must fail is in the replay file and outside the counts.

What agreement shows. The model reads four outside functions from the run's tables, and a name with no row answers
a default the replay sets per case to the opposite of the recorded answer. For each recorded row the replay also
holds one more equation, with that row taken out, which closes only if the outcome changes: all 426 close, over
148 cases; the other 74 cases recorded no row. A case agrees only if all its equations close.

What the list reaches. Nine cases sit at the domain's bounds on the algorithm list and on the header's text: a list
of 64 names (four cases), a name or a header text of 256 code points (four), the code point 1114111 (two); one case
is at two of them. No case reaches the bound on the key's name; the limit on a PyJWK as its constructor leaves it
says why.

What the record tells. The driver compares a case's labels with what its record shows for sixteen of the list's
twenty-four sides. The other eight it cannot tell from a record. 44 cases carry only such labels, and they are the
44 cases the library refused at clause 2: which of that clause's two tests refused them rests on the case list's
label, while the outcome is observed and checked by the kernel like any other. The algorithm list, the key's kind
and name and the strict flag of each equation are read from the call the case describes; a limit says what that
leaves open.

This is the list's second conformance run. The first agreed on all 222 cases and is not what this node rests on:
its replay held no miss equations, and the case list then said of itself that it was written before any run, which
was false, since it had been dry-run on a Mac against a hand-written stand-in for the library's side, with no call of the library. The list is committed anew with a sentence that is true of it. A Mac run is an illustration
and no evidence.

## The domain

The domain is `inDomain`, written with its doc comment, and named as `theorems.domain` in `CITATION.json`. It reads
the input alone; no theorem takes it as a hypothesis. Its bounds: 64 names in the list, 256 code points per name,
code points below 1114112. The surface's thresholds inside those bounds, for the cases to straddle: an algorithm
list of no names against a list of one name (clause 1's test of the list), and a header text of no code points
against a text of one code point (clause 2's truth test of the header's alg). The header's text is bounded whatever
the header's code is, though the model reads the text only when the code says the value is a text; a case gives an
empty text otherwise. The surface's other thresholds, which a case list also has to straddle: a listed name against
a name one code point off; a `PyJWK`'s name equal to the header's against different; a registry that holds the name
against one that lacks it; key preparation that returns, refuses or raises; an HMAC key one byte below the digest
size against exactly the digest size; the strict option on against off; and the verifier's yes against its no.

Its conjuncts as they stand in the Lean file, each beside the item under Limits that goes with it (an item is named
here by its opening words):

- `decide ((allow.getD []).length ≤ 64)`: the algorithm list, where present, holds at most 64 names. A size bound.
  Item: "Inputs outside inDomain by the size of the list".
- `(allow.getD []).all (fun n => decide (n.length ≤ 256) && n.all (fun c => decide (c < 1114112)))`: each name in
  the list holds at most 256 numbers, each below 1114112. The length half is a size bound, with the item "Inputs
  outside inDomain by the size of a text"; the other half keeps a name to code points, with the item "Inputs outside
  inDomain by a number that is not a code point".
- `decide ((jwk.getD []).length ≤ 256)`: the key's name, where the key is a `PyJWK`, holds at most 256 numbers. A
  size bound. Item: "Inputs outside inDomain by the size of a text".
- `(jwk.getD []).all (fun c => decide (c < 1114112))`: each number of the key's name is below 1114112. Item: "Inputs
  outside inDomain by a number that is not a code point".
- `decide (algText.length ≤ 256)`: the header's text holds at most 256 numbers. A size bound. Item: "Inputs outside
  inDomain by the size of a text".
- `algText.all (fun c => decide (c < 1114112))`: each number of the header's text is below 1114112. Item: "Inputs
  outside inDomain by a number that is not a code point".

No conjunct reads `_algCode` or `_strict`. The item "Inputs inside inDomain that stand for no call with a PyJWK as
its constructor leaves it" stays an item and has no conjunct: an exact conjunct needs a model of the `PyJWK`
constructor, which is that item's work.

## Tools

- The bound 1114112 is `0x110000`, one past the largest code point (`sys.maxunicode + 1`); no module of the package
  was imported.
- No example over fixed inputs is in the Lean file, and no constant was copied from the package's tests. No table was
  transcribed by hand from a data file. The Lean file's eight double quotes stand in four doc comments, on the
  `Outcome` constructors `algNotSpecified`, `algNotAllowed`, `algNotSupported` and `signatureRefused`; none is in a
  character literal, a string or a guillemet name.
- Each file sha256 value in `CITATION.json` and `ROWS.json` is the sha256 of the file's bytes inside the pinned
  sdist; the line ranges were counted on the same bytes, split on the line feed.

## Limits

- Not established: The HS256 verifier: that it is HMAC with SHA-256; the HS384 and HS512 verifiers (the same with SHA-384 and SHA-512); that the interpreter's comparison of the two MACs is byte equality. Here each verifier is the parameter verify. Work that would establish it: A model of HMAC over the tree's SHA-256 model (the HMAC model is not in the tree at this base), and a cited reading or a run showing that the interpreter's OpenSSL computes the same function; the same for SHA-384 and SHA-512.
- Not established: The none class's key preparation and verifier (jwt/algorithms.py 290-297 and 302-303) and the key-length check it inherits from the base class (jwt/algorithms.py 276-281), parameters here: prep, verify and lengthMsg at that name. That no signed value passes under none is pass_implies_verify with the hypothesis that the verifier's answer at that name is false. That no key-length message, and so no warning, arises under none is not proved here either: it is the answer of lengthMsg at that name. Work that would establish it: A model of those lines, a later node of this library, which discharges the hypothesis and fixes the key-length check's answer at that name.
- Not established: HMAC key preparation and its key-length check, which are the library's own Python at jwt/algorithms.py 346-440 and 482-491; parameters prep and lengthMsg here. Work that would establish it: A model of those lines and of the jwt/utils.py functions they call, a later node of this library.
- Not established: The interpreter's own operators on the gate's data: the truth test of the header's value and of the list, membership on a list or tuple of text, inequality of two texts, and the dict subscript of the registry with a key that is not a text (a KeyError, or another exception: the parameter otherLookupRaises). The model reads membership as some element being equal code point for code point, and a value that is not text as an element of no list of text. Work that would establish it: A cited reading of the pinned interpreter's list membership, text comparison, and dict lookup and hashing, or a drawn case set.
- Not established: An allow-list that is not a list or tuple of text: a plain string (tested by substring), a set, a mapping, elements that are not text. The Lean input type holds the list only as a list of texts; the run may observe such lists, the model does not state them. Work that would establish it: A list type in the model carrying those values and their membership tests, with cases for each.
- Not established: Inputs the real entry points accept and the Lean input type cannot hold: in a direct call to _verify_signature, a header that is not a dict (the header's subscript stands inside a handler for KeyError only, so another exception from it leaves by an exit no outcome carries), a header that is a dict holding an alg value JSON cannot produce (an object with its own truth test or equality), a PyJWK whose algorithm_name was replaced by a value that is not text, options whose enforce_minimum_key_length value has a truth test that raises; options that are not a mapping, in a direct call or through decode_complete, where an exception leaves by an exit no outcome carries; the key itself is held only as PyJWK or not. Work that would establish it: A header, key and options type wide enough to carry such values, with the interpreter's subscript, attribute lookup, truth test and equality on them as parameters, and cases that construct them.
- Not established: What the interpreter does with the call to warnings.warn: shown, suppressed, or raised as an exception, in which case the call leaves at the warning by an exit no outcome carries. Work that would establish it: That call's answer as a parameter, and a run under a warnings filter that raises.
- Not established: A call to PyJWS.decode_complete with extra keyword arguments, which the Lean input type cannot hold. Before the options are merged and before clause 1's test, the function then calls warnings.warn with the category RemovedInPyjwt3Warning, a subclass of DeprecationWarning (jwt/api_jws.py 231-238, jwt/warnings.py 1-4); under a warnings filter that raises, the call leaves there by an exit no outcome carries. Work that would establish it: An input saying that extra keyword arguments were passed, that call's answer as a parameter, and a run under a warnings filter that raises.
- Not established: An algorithm object whose check_key_length or verify raises; a registry that holds a name that is not text; and which names the instance's registry holds, at construction (jwt/api_jws.py 44-52) and after register_algorithm and unregister_algorithm (jwt/api_jws.py 62-92). The registry's answer for a text name is the parameter registered here, so no case's agreement can test what the registry holds. What the registry holds at construction is read from jwt/api_jws.py 44-52 and tested by no case: it is the default table (jwt/algorithms.py 142-173), whole when the instance was built with no algorithm list and otherwise narrowed to the names in that list. Work that would establish it: A third answer on those parameters and a registered test algorithm in the run; a model of the constructor (lines 39-56) and of lines 62-92 that gives the registry's names from the instance's construction and the calls made on it.
- Not established: The message of the NotImplementedError that the lookup's KeyError becomes (jwt/api_jws.py 116-121): it names the cryptography package for the twelve names that need it when that package is absent (jwt/algorithms.py 126-139, and the flag set at line 110 or 123), and is 'Algorithm not supported' otherwise. The exception survives only as the cause of the InvalidAlgorithmError; both messages end in the one outcome algNotSupported, and no case can tell them apart. Work that would establish it: An outcome field carrying the cause's message, read by the outcome map, with a case on each side.
- Not established: That the package's jwt.decode and jwt.decode_complete, which are PyJWT methods (jwt/api_jwt.py, sha256 a2af9f3593c8cf9133163cb0b5b08223281b8292d5db5665309bc23c212cac76, lines 176-287 and 305-382), hand the caller's key, algorithm list and strict option to PyJWS.decode_complete unchanged, and what turns verification on there (lines 242-266). Work that would establish it: A passthrough clause with its citation, or the claim-validation node (not in the tree at this base).
- Not established: Everything that exists only when the cryptography package is importable: twelve further registry names and their RSA, elliptic-curve and EdDSA verifiers, PyJWK for those key types, and the HMAC key preparation's refusal of DER keys. Work that would establish it: A run with that package, which is compiled: the registry's own platform wheel, pinned.
- Not established: Parsing of the signed value and claim validation, and so every call in which jwt/api_jws.py lines 252-275 raise; and a call with signature verification off, in which the gate is not run. Work that would establish it: Each its own node of this library: the parsing node and the claim-validation node (not in the tree at this base).
- Not established: Inputs outside inDomain by the size of the list: an algorithm list above 64 names. The theorems hold at every size; the bound is where agreement with the library is claimed, and its reason is the cost of evaluating the case in the kernel. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Inputs outside inDomain by the size of a text: a name in the algorithm list, the key's name or the header's text above 256 code points. The theorems hold at every size; the bound is where agreement with the library is claimed, and its reason is the cost of evaluating the case in the kernel. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Inputs outside inDomain by a number that is not a code point: a name in the algorithm list, the key's name or the header's text holding a number of 1114112 or above, which stands for no text. Each such test only keeps the Lean type to values that stand for a real input, a number that is a code point: it is a whole conjunct for the key's name and for the header's text, and one half of the conjunct on the list's names, whose other half is the 256 bound. Work that would establish it: None: no real input is excluded.
- Not established: Inputs inside inDomain that stand for no call with a PyJWK as its constructor leaves it. The constructor finishes only with a name of the default table whose algorithm object built the key material (jwt/api_jwk.py 73-87), and the Lean key type holds any text as the name. The empty text, a name outside the default table, and none, whose class builds no key material (jwt/algorithms.py 309-311), are such names. Such an input stands for a real call only where the key did not leave PyJWK's own constructor unchanged: its algorithm_name was replaced afterwards, or a subclass set it. The case list has no such key: its 40 PyJWK cases carry three names of the default table, each of five code points, so no case reaches the domain's bound on the key's name. Work that would establish it: A model of the PyJWK constructor, which an exact conjunct of the domain needs to hold the key's name to the names a constructed PyJWK can carry; or cases that replace the attribute after construction or set it in a subclass.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: An instance whose options were assigned or changed in place after construction, and an instance of a subclass of PyJWS that overrides the constructor or the default options: clause 6 says what the instance's options are at construction only. Work that would establish it: A sentence of the statement on such an instance's options, with cases that assign them.
- Not established: That three inputs of each case's equation are what the library used. The algorithm list, whether the key is a PyJWK and its name, and the strict flag are read from the call the case describes; they are not observed in the library. The run's driver compares the PyJWK's name with the key it built and re-reads the header's code and text, and it does not compare the strict flag with the options the library merged. So agreement on clause 6's sentences on where the effective options come from rests on the case generator's reading of the call; 21 of the 222 cases have the flag true. Work that would establish it: A driver that records the options the library merged and the list it tested on each call, and stops when either differs from the case's.
- Not established: That the model asks a table no question the library did not ask, where the answer would not change the outcome. The entry points read four outside functions from the run's tables, and a name with no row answers a default the replay sets per case to the opposite of the recorded answer. For each recorded row the replay holds one more equation, with the row taken out, that closes only if the outcome changes: all 426 close, over 148 cases, so every recorded answer is shown to be asked for. The other 74 cases recorded no row. What no equation can show is a question beyond the recorded ones whose answer leaves the outcome as it is. Work that would establish it: An entry point in which a miss is its own answer, one the library never gives, so that no equation can close on it.
- Not established: How the run records what the functions outside the cited lines answer: the travelling driver puts a recording object in the place of each such function and, where a function cannot be replaced, records one call up or by its own call after the library returned. A replaced object can change the path the library takes, so each table holds the answers on the path the driver's objects gave. In this unit's run the recording objects are set on the instance after the constructor returns, since the constructor takes no such object as an argument: the driver replaces the instance's registry by a dict subclass that holds the same entries and notes each lookup, and it assigns to each algorithm object in that registry, and to a PyJWK's own algorithm object, a `prepare_key`, a `check_key_length` and a `verify` that call the object's own. No module-level name is replaced. So each call the run observed was made on an instance whose registry and algorithm objects were changed after construction; the statement takes the registry's answer, key preparation, the key-length message and the verifier as parameters and says nothing of how the instance came to hold them. Work that would establish it: Observation from the interpreter's own call and return events, with nothing put in a callable's place, under a call description that the base's own harness runs.
- Not established: A call that clause 0 leaves out by its sentences on the instance, on what the call is handed, on the names, on the places and on other code: an instance, an algorithm list, options or a header of a subclass of the class named; options whose keys are not texts, or whose verify_signature or enforce_minimum_key_length is not a bool; a key of a subclass of PyJWK, or a key that is no PyJWK and of which an isinstance test does not return false; a name the clause fixes bound otherwise than the package's own lines and the interpreter bind it; a loader that returns something other than a tuple of four values; an answer of check_key_length or verify whose truth test raises; and a callable at a place, or other code, that changes what the clause fixes. Work that would establish it: A node whose clause 0 takes such a call, stated by the reads and the calls the cited lines make.
- Not established: That every recorded call of the run stands inside the conditions clause 0 puts on what the call is handed and on the places, shown by a program over the recorded cases and not only read from the account of the run in these notes. Work that would establish it: A program that holds each case's inputs and recorded answers against each condition of clause 0, or the tree's own footing job on this statement.
- Not established: A registry whose own subscript raises an instance of NotImplementedError, an instance of a subclass of it among them: by the cited lines the handler for KeyError at jwt/api_jws.py line 116 does not catch it and the handler at line 434 does, so the call is refused with InvalidAlgorithmError; clause 0 leaves such a call out, and the model's lookup has no answer for it. Work that would establish it: An answer of that kind in the model's lookup, with its outcome, and cases.
