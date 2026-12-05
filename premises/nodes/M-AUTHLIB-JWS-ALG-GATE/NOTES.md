# M-AUTHLIB-JWS-ALG-GATE: Authlib's compact signature reader, the algorithm and key gate

File: `grammar/AuthlibJwsAlgGate.lean` (module `grammar.AuthlibJwsAlgGate`, namespace `Assure.AuthlibJwsAlgGate`), importing nothing beyond `Init`. Library: Authlib on PyPI (the `Name:` line of each sdist's `PKG-INFO`), releases 1.9.1 and 1.7.2, each the registry's sdist:

- 1.9.1: `authlib-1.9.1.tar.gz`, sha256 `5c7d9848f47cac340f060f76ae0bc09b59f5c8e89cc1bb032d4370a0c55b5974`, kind sdist.
- 1.7.2: `authlib-1.7.2.tar.gz`, sha256 `2cea25fefcd4e7173bdf1372c0afc265c8034b23a8cd5dcb6a9164b826c64231`, kind sdist.

Surface: JsonWebSignature.deserialize_compact in authlib/jose/rfc7515/jws.py, the algorithm and key gate: from the object it will return to the method's end, the call of _prepare_algorithm_key (the alg member test, the registry test, the allow-list or deprecated test, the key argument, the key preparation) and the return or the refusal on the verifier's answer.

## Scope of the statement

Clause 0 is the scope: the call the statement speaks of, the point inside `deserialize_compact` from which it speaks (the object to return is built; everything before it has passed), what the gate reads of the header, the kinds of the allow-list and of the key argument, and the four functions taken as given. Two readings go with it: a `str` is the list of its code points, and a key or a prepared key is a number that stands for an object the model never looks inside.

## The statement (line ranges 1-based and inclusive)

A citation's file is the member's full name inside the sdist, its top directory included: `authlib-1.9.1/` for 1.9.1 and `authlib-1.7.2/` for 1.7.2. `authlib/jose/rfc7515/models.py`, `authlib/jose/errors.py` and `authlib/common/errors.py` are the same bytes in both releases; `authlib/jose/rfc7515/jws.py` differs between them, and its cited lines are the same text at the line numbers given for each release.

C0. The statement speaks of a call deserialize_compact(s, key, decode) on a JsonWebSignature as its constructor
   returns it, from the point where the method has built the object it will return to the method's end: the size
   limit, the split, the decoding of the header, of the payload and of the signature, the critical-header test and,
   where the decode argument is a value that is true, its call on the payload have all passed, and the header, the
   payload, the signing input, the decoded signature and that object, a JWSObject holding the header and the payload,
   are taken as given. The header is the JWSHeader the method builds from the decoded protected header, a subclass of
   dict whose membership test and subscript are dict's own, and the gate itself reads only its member "alg": the
   member is absent, or it is a str, or it is a list or a dict, each as the standard library's json.loads, called with
   a JSON document and no other argument, builds one. The class's registry is the dict the class body makes. The
   allow-list is what the constructor stored from its algorithms argument: None, a list of class exactly list whose
   elements are each a str of class exactly str, or one such str. A str is read as the list of its code points. The
   key argument is taken by what the interpreter's callable answers for it. What the class's registry holds for a
   name, what a callable key argument does when it is called, what the algorithm's prepare_key does with a key and
   what its verify does with the signing input, the signature and a prepared key are taken as given, with one
   condition on the algorithm the registry holds for a name: it has a deprecated attribute whose truth value can be
   taken and prepare_key and verify attributes that can be called, and the value its verify returns has a truth value
   that can be taken. The registry holds the same for a name at the membership test and at the subscript that follows
   it. A key and a prepared key are any objects: the statement names each by a number and says nothing of what it
   holds. MissingAlgorithmError, UnsupportedAlgorithmError and BadSignatureError are the classes of those names that
   the module defining JsonWebSignature imports from authlib.jose.errors, each a subclass of the JoseError defined
   there, whose base AuthlibBaseError is imported there from authlib.common.errors, and JWSHeader and JWSObject are
   the classes the module defining JsonWebSignature imports from its package's models module. The tests run in the
   order of the clauses: each of clauses 2 to 11 speaks of a call that no earlier clause has ended, and the key
   argument, prepare_key and verify are called only as clauses 7, 8 and 9 say. Each sentence of this clause that says
   something is so of the call, of the process the call is made in, or of an answer the call is given, and that the
   cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and
   says nothing of any other call. Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 111-115;
   `authlib/jose/rfc7515/models.py` 69-79; `authlib/jose/rfc7515/jws.py` 104-104; `authlib/jose/rfc7515/models.py`
   36-66; `authlib/jose/rfc7515/jws.py` 40-40; `authlib/jose/rfc7515/jws.py` 42-44; `authlib/jose/rfc7515/jws.py` 5-5;
   `authlib/jose/rfc7515/jws.py` 9-10; `authlib/jose/rfc7515/jws.py` 15-16; `authlib/jose/errors.py` 1-1;
   `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 12-12; `authlib/jose/errors.py` 16-16;
   `authlib/jose/errors.py` 20-20. Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 113-117;
   `authlib/jose/rfc7515/models.py` 69-79; `authlib/jose/rfc7515/jws.py` 106-106; `authlib/jose/rfc7515/models.py`
   36-66; `authlib/jose/rfc7515/jws.py` 40-40; `authlib/jose/rfc7515/jws.py` 42-44; `authlib/jose/rfc7515/jws.py` 5-5;
   `authlib/jose/rfc7515/jws.py` 9-10; `authlib/jose/rfc7515/jws.py` 15-16; `authlib/jose/errors.py` 1-1;
   `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 12-12; `authlib/jose/errors.py` 16-16;
   `authlib/jose/errors.py` 20-20.

C1. When the key "alg" is not in the header, MissingAlgorithmError is raised with the message "missing_algorithm: ", whatever the allow-list and the key argument are.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 261-262; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 12-13; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 260-261; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 12-13; `authlib/common/errors.py` 4-23.

C2. With the member "alg" present and a list or a dict, the registry test alg not in self.ALGORITHMS_REGISTRY raises TypeError before it looks anything up, because the interpreter cannot hash such a value, and that exception leaves deserialize_compact, whatever the registry holds and whatever the allow-list and the key argument are.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 264-265; `authlib/jose/rfc7515/jws.py` 40-40.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 263-264; `authlib/jose/rfc7515/jws.py` 40-40.

C3. With the member "alg" present and a str, when it is not a key of the class's registry, UnsupportedAlgorithmError is raised with the message "unsupported_algorithm: ".
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 264-266; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 263-265; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.

C4. With the member "alg" a str that is a key of the registry and the allow-list None, when the deprecated attribute of the registry's algorithm for that key is a value that is true, UnsupportedAlgorithmError is raised with the message "unsupported_algorithm: ".
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 268-271; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 267-270; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.

C5. With the member "alg" a str that is a key of the registry and the allow-list a list, when no element of the list is equal to the member, UnsupportedAlgorithmError is raised with the message "unsupported_algorithm: ", and the deprecated attribute is not read.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 268-269; `authlib/jose/rfc7515/jws.py` 272-273; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 267-268; `authlib/jose/rfc7515/jws.py` 271-272; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.

C6. With the member "alg" a str that is a key of the registry and the allow-list one str, the test alg not in self._algorithms is the interpreter's substring test, so when the member does not occur in that str as a contiguous run of code points, UnsupportedAlgorithmError is raised with the message "unsupported_algorithm: ", while a member that is only a part of that str passes, and the deprecated attribute is not read.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 268-269; `authlib/jose/rfc7515/jws.py` 272-273; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 267-268; `authlib/jose/rfc7515/jws.py` 271-272; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 16-17; `authlib/common/errors.py` 4-23.

C7. With the tests of clauses 1 to 6 passed, a key argument that is not callable is itself the key and is not called, and a callable one is called once with the header and the payload, its return value being the key and an exception that call raises leaving deserialize_compact as that exception.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 275-276.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 274-275.

C8. With the tests of clauses 1 to 6 passed and a key in hand, the prepare_key method of the registry's algorithm is called once on that key, and an exception it raises leaves deserialize_compact as that exception.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 277-277.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 276-276.

C9. With the tests of clauses 1 to 6 passed, a key in hand and its prepared key returned, _prepare_algorithm_key returns the algorithm and the prepared key, the algorithm's verify is called once on the signing input, the decoded signature and the prepared key, and an exception it raises leaves deserialize_compact as that exception.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 278-278; `authlib/jose/rfc7515/jws.py` 112-113.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 277-277; `authlib/jose/rfc7515/jws.py` 114-115.

C10. When, after the tests of clauses 1 to 6, the key of clause 7 and the prepared key of clause 8, verify returns a value that is false, BadSignatureError is raised with the message "bad_signature: " and, as its result, the object built before the gate.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 113-113; `authlib/jose/rfc7515/jws.py` 115-115; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 20-25; `authlib/common/errors.py` 4-23.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 115-115; `authlib/jose/rfc7515/jws.py` 117-117; `authlib/jose/errors.py` 4-5; `authlib/jose/errors.py` 20-25; `authlib/common/errors.py` 4-23.

C11. When, after the tests of clauses 1 to 6, the key of clause 7 and the prepared key of clause 8, verify returns a value that is true, the call returns the object built before the gate.
   Cited (1.9.1): `authlib/jose/rfc7515/jws.py` 113-114.
   Cited (1.7.2): `authlib/jose/rfc7515/jws.py` 115-116.

File digests (both releases unless noted): `authlib/jose/rfc7515/jws.py` `6cb440905720000548c1fbefcc65f973ddad39e81db32f65c65b219ad5c3485b` (1.9.1, 353 lines) and `89b282aa8c555a3b91c8dba6cad898f0a474af6d50c8e9d23ba3aa468369b6d7` (1.7.2, 352 lines); `authlib/jose/rfc7515/models.py` `8fe4d79e743692d2de64bd0301acfceaad50cd8237d83f61bb2cae8768d29a3a`; `authlib/jose/errors.py` `34adec01ec302d367a79a352e1055ca6775fde82f60b24abc2c17dc624d60eab`; `authlib/common/errors.py` `2f8fc20c243b334f25ae7335ed0256acb5e821ea9ab73453e967059e8e052ad1`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from authlib/jose/rfc7515/jws.py 1-16, 38-46, 100-116, 258-280, rfc7515/models.py 34-80 and jose/errors.py 1-21 of the pinned 1.9.1 archive; the lines given are that release's, and for each of them the node's citations give the like range of 1.7.2, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call deserialize_compact(s, key, decode) on a JsonWebSignature as its constructor returns it," | condition, explicit | jws.py 111-115 are the part of the method spoken of; 42-44 the constructor |
| 1, second part | "the size limit, the split, the decoding of the header, of the payload and of the signature," | condition, the steps before the gate have passed |  |
| 1, third part | "and the header, the payload, the signing input, the decoded signature and that object," | treatment |  |
| 2, first part | "The header is the JWSHeader the method builds from the decoded protected header," | shown | jws.py 104-104; models.py 36-66 |
| 2, second part | "and the gate itself reads only its member "alg":" | shown | jws.py 261-262, 264-266, 268-271, 272-273, 275-276, 277-277, 278-278 |
| 2, third part | "the member is absent, or it is a str, or it is a list or a dict, each as the standard library's json.loads, called with a JSON document and no other argument, builds one." | condition, what the call is handed; the release decodes the header by that function called so, before the point the statement speaks from (deserialize_compact calls _extract_header at jws.py 102, which hands on to authlib/jose/util.py, whose line 16 calls json_loads, which authlib/common/encoding.py 32-33 define as json.loads called with the text alone; those two members are the same bytes in 1.9.1 and 1.7.2, and none of these lines is cited) |  |
| 3 | "The class's registry is the dict the class body makes." | condition, the process: that the name the gate reads holds that dict at the call; that the class body makes the dict is shown by jws.py 40-40 |  |
| 4, first half | "The allow-list is what the constructor stored from its algorithms argument:" | shown | jws.py 42-44 |
| 4, second half | "None, a list of class exactly list whose elements are each a str of class exactly str, or one such str." | condition, what the call is handed |  |
| 5 | "A str is read as the list of its code points." | definition |  |
| 6 | "The key argument is taken by what the interpreter's callable answers for it." | treatment |  |
| 7, first part | "What the class's registry holds for a name, what a callable key argument does when it is called," | treatment |  |
| 7, second part | "with one condition on the algorithm the registry holds for a name:" | condition, explicit |  |
| 8 | "The registry holds the same for a name at the membership test and at the subscript that follows it." | condition |  |
| 9, first half | "A key and a prepared key are any objects:" | condition, it leaves no call out |  |
| 9, second half | "the statement names each by a number and says nothing of what it holds." | treatment |  |
| 10 | "MissingAlgorithmError, UnsupportedAlgorithmError and BadSignatureError are the classes of those names" | shown | jws.py 5-5, 9-10, 15-16; jose/errors.py 1-1, 4-5, 12-12, 16-16, 20-20 |
| 11, first part | "The tests run in the order of the clauses:" | treatment |  |
| 11, second part | "and the key argument, prepare_key and verify are called only as clauses 7, 8 and 9 say." | shown | jws.py 111-115, 275-276, 277-277 |
| 12 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## What the statement says against the cited lines, and what changed from the draft

The clauses were read against the bytes of both sdists. The draft's meaning stands in every clause; the changes are of form:

- Every clause's text lost its parenthesised line ranges and file names, which now live in the citations, one entry per range and release. Clause 0's text names the `JWSObject` and says that it holds the header and the payload (`models.py` 69-79), and says that `JWSHeader`'s membership test and subscript are `dict`'s own (`models.py` 36-66 define `__init__` and `from_dict` only), where the draft gave these as citations only.
- The cited text of `jws.py` was compared range by range between the releases by the folder's generator: each range at 1.9.1 equals its range at 1.7.2 byte for byte. The offsets are those the draft gives: the same numbers for the imports (5, 9-10, 15-16), the registry (40) and the constructor (42-44); two lines later in 1.7.2 inside `deserialize_compact` (104/106, 111-115/113-117); one line earlier in 1.7.2 inside `_prepare_algorithm_key` (260-278/259-277).
- The messages of clauses 1, 3 to 6 and 10 are `f"{self.error}: {self.description}"` (`common/errors.py` 22) with the class's `error` (`errors.py` 13, 17, 21) and the empty `description` of `common/errors.py` 10, which no class here sets; `BadSignatureError` calls `super().__init__()` with no argument and keeps its one argument as `result` (`errors.py` 23-25).
- `occursIn` is written as the draft gives it. It agrees with clause 6 and with the interpreter's `str.__contains__`: the empty text occurs in every text, and a text occurs in another exactly when it is a contiguous run of its code points (`occursIn_iff`). The interpreter's answers for the draft's three illustrations were recomputed (see Tools); no `example` is in the Lean file.

## The model

Types, as signed: `AlgMember` (absent, unhashable, text), `AllowList` (unset, list, text), `KeyArg` (callable, value), the answers `Registered`, `Resolved`, `Prepared`, `Verified`, the parameters `Params` (total) and `Asks` (each answer an `Option`), and `Outcome` with eight constructors. Every inductive type derives `Repr` and `DecidableEq`.

- The Prop, `Gates P alg allow key : Outcome → Prop`, is a definition: a disjunction of eleven cases, one per exit, each marked by its clause number in a comment. Each case carries its own test and the passing of every earlier one. Clause 5's test is membership of the name in the list (`name ∉ l`), clause 6's the absence of two texts s and u with the allow-list equal to `s ++ name ++ u`; the passing of clauses 4 to 6 is `LetsThrough` (stated with `∈` and the same existential, never with `occursIn` or `List.contains`), and the key in hand is `KeyInHand` (the argument's own number, or the number `P.resolve` returned for a callable argument). The Prop reads `P.resolve` only for a callable argument, `P.prepare` at the name and the key in hand, `P.verify` at the name and the prepared key, and the registry's flag only under `unset`.
- The program, `gate`, follows `_prepare_algorithm_key` and the last three lines of `deserialize_compact` in three pieces: `gate` (the member test, the registry test and `allowTest`, which is `!d` for None, `l.contains name` for a list and `occursIn name t` for one text), `gateKey` (the key argument) and `gateKeyed` (the preparation, the verifier and the answer). It has a result on every branch; the join carries no hypothesis.
- `gateAsked` is cut the same way (`gateKeyAsked`, `gateKeyedAsked`), reads the same answers in the same order and returns `none` at the first absent answer it reads.
- Every definition of this file that the entry point reaches (`gateRun`, `ask`, `gateAsked`, `gateKeyAsked`, `gateKeyedAsked`, `allowTest`, `occursIn`) is by structural recursion or none; no `partial`, no measure. Beneath them it uses the core library's `List.contains`, `List.isEmpty` and `List.isPrefixOf`, which `allowTest` and `occursIn` call, and the core library's equality for naturals, lists and pairs: `ask` compares keys by it (a key is a name, or a pair of a name and a number), and so do `List.contains` and `List.isPrefixOf`.

## Theorems

All in `Assure.AuthlibJwsAlgGate`, all closed, none an open goal. The ones after `gate_of_gates` are stated under `variable (P : Params) (Q : Asks) (alg : AlgMember) (allow : AllowList) (key : KeyArg)`, each taking the variables it names. Axioms: `propext` and `Quot.sound` at most. Named for the acceptance: `occursIn_iff`, `gate_iff` (the join), `gateAsked_sound`, `gateAsked_total`, `ask_mem`, `gateRun_sound`, `no_name_asks_nothing`, `value_key_asks_no_callable`, `refused_asks_no_key`, `list_accepted_mem`, `accepted_iff`, `refused_whatever_key`, `text_accepted_occurs`, and the three stretch names `key_raised_asks_no_more`, `prepare_raised_asks_no_verifier` and `allow_list_accepts`. The others are helpers.

```lean
theorem occursIn_infix (a t : List Nat) : occursIn a t = true ↔ a <:+: t

theorem occursIn_iff (a t : List Nat) : occursIn a t = true ↔ ∃ s u, t = s ++ a ++ u

theorem letsThrough_iff (allow : AllowList) (name : List Nat) (d : Bool) :
    allowTest allow name d = true ↔ LetsThrough allow name d

theorem gates_of_gate (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) :
    Gates P alg allow key (gate P alg allow key)

theorem gate_of_gates (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) (o : Outcome)
    (h : Gates P alg allow key o) : gate P alg allow key = o

theorem gate_iff (o : Outcome) : gate P alg allow key = o ↔ Gates P alg allow key o

theorem gateKeyedAsked_sound (name : List Nat) (k : Nat) (o : Outcome)
    (h : gateKeyedAsked Q name k = some o) (hA : Agrees Q P) : gateKeyed P name k = o

theorem gateKeyAsked_sound (name : List Nat) (o : Outcome)
    (h : gateKeyAsked Q name key = some o) (hA : Agrees Q P) : gateKey P name key = o

theorem gateAsked_sound (o : Outcome) (h : gateAsked Q alg allow key = some o)
    (hA : Agrees Q P) : gate P alg allow key = o

theorem gateKeyedAsked_total (name : List Nat) (k : Nat) :
    gateKeyedAsked P.asks name k = some (gateKeyed P name k)

theorem gateKeyAsked_total (name : List Nat) :
    gateKeyAsked P.asks name key = some (gateKey P name key)

theorem gateAsked_total :
    gateAsked P.asks alg allow key = some (gate P alg allow key)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem gateRun_sound (registry : List (List Nat × Registered)) (resolve : Option Resolved)
    (prepare : List ((List Nat × Nat) × Prepared)) (verify : List ((List Nat × Nat) × Verified))
    (o : Outcome) (h : gateRun alg allow key registry resolve prepare verify = some o)
    (hC : Covers registry resolve prepare verify P) : gate P alg allow key = o

theorem no_name_asks_nothing :
    gateAsked Q AlgMember.absent allow key = some Outcome.missingAlgorithm ∧
    gateAsked Q AlgMember.unhashable allow key = some Outcome.unhashableMember

theorem value_key_asks_no_callable (k : Nat) (r : Option Resolved) :
    gateAsked { registry := Q.registry, resolve := r, prepare := Q.prepare, verify := Q.verify } alg allow
      (KeyArg.value k) = gateAsked Q alg allow (KeyArg.value k)

theorem gateKey_not_refused (name : List Nat) :
    gateKey P name key ≠ Outcome.missingAlgorithm ∧ gateKey P name key ≠ Outcome.unhashableMember ∧
    gateKey P name key ≠ Outcome.unsupportedAlgorithm

theorem refused_asks_no_key (o : Outcome)
    (ho : o = Outcome.missingAlgorithm ∨ o = Outcome.unhashableMember ∨ o = Outcome.unsupportedAlgorithm)
    (h : gate P alg allow key = o) :
    gateAsked { registry := fun n => some (P.registry n), resolve := none, prepare := fun _ _ => none,
                verify := fun _ _ => none } alg allow key = some o

theorem allowTest_iff (name : List Nat) (d : Bool) :
    allowTest allow name d = true ↔
    ((allow = AllowList.unset → d = false) ∧ (∀ l, allow = AllowList.list l → name ∈ l) ∧
      (∀ t, allow = AllowList.text t → ∃ s u, t = s ++ name ++ u))

theorem gateKey_accepted (name : List Nat) :
    gateKey P name key = Outcome.accepted ↔
    ∃ k p, ((key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k) ∧
      P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy

theorem accepted_iff :
    gate P alg allow key = Outcome.accepted ↔
    ∃ name d k p, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧
      (allow = AllowList.unset → d = false) ∧ (∀ l, allow = AllowList.list l → name ∈ l) ∧
      (∀ t, allow = AllowList.text t → ∃ s u, t = s ++ name ++ u) ∧
      ((key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k) ∧
      P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy

theorem refused_whatever_key :
    (alg = AlgMember.absent → gate P alg allow key = Outcome.missingAlgorithm) ∧
    (alg = AlgMember.unhashable → gate P alg allow key = Outcome.unhashableMember) ∧
    (∀ name, alg = AlgMember.text name → P.registry name = Registered.absent →
      gate P alg allow key = Outcome.unsupportedAlgorithm) ∧
    (∀ name d, alg = AlgMember.text name → P.registry name = Registered.present d →
      ((allow = AllowList.unset ∧ d = true) ∨ (∃ l, allow = AllowList.list l ∧ ¬ name ∈ l) ∨
       (∃ t, allow = AllowList.text t ∧ ¬ ∃ s u, t = s ++ name ++ u)) →
      gate P alg allow key = Outcome.unsupportedAlgorithm)

theorem list_accepted_mem (l : List (List Nat))
    (h : gate P alg (AllowList.list l) key = Outcome.accepted) :
    ∃ name, alg = AlgMember.text name ∧ name ∈ l

theorem text_accepted_occurs (t : List Nat)
    (h : gate P alg (AllowList.text t) key = Outcome.accepted) :
    ∃ name s u, alg = AlgMember.text name ∧ t = s ++ name ++ u

theorem key_raised_asks_no_more (h : gate P alg allow key = Outcome.keyRaised) :
    gateAsked { registry := fun n => some (P.registry n), resolve := some P.resolve, prepare := fun _ _ => none,
                verify := fun _ _ => none } alg allow key = some Outcome.keyRaised

theorem prepare_raised_asks_no_verifier (h : gate P alg allow key = Outcome.prepareRaised) :
    gateAsked { registry := fun n => some (P.registry n), resolve := some P.resolve,
                prepare := fun n k => some (P.prepare n k), verify := fun _ _ => none } alg allow key =
      some Outcome.prepareRaised

theorem allow_list_accepts (name : List Nat) (d : Bool) (k p : Nat)
    (hr : P.registry name = Registered.present d)
    (hl : (∃ l, allow = AllowList.list l ∧ name ∈ l) ∨ (∃ s u, allow = AllowList.text (s ++ name ++ u)))
    (hk : (key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k)
    (hp : P.prepare name k = Prepared.key p) (hv : P.verify name p = Verified.truthy) :
    gate P (AlgMember.text name) allow key = Outcome.accepted
```

## Interface for the conformance run

The entry point is `gateRun alg allow key registry resolve prepare verify`: the member, the allow-list and the key argument as the model's kinds; the registry's table keyed by the name; the callable's one answer as an option (`none` is an answer not recorded); the tables of the preparation and of the verifier keyed by the pair of the name and the key's number, or the prepared key's number. Each table is read by `ask`: the first row whose key equals the question, and no row is no answer. `gateRun_sound` says that where `gateRun` returns `some o`, `gate P alg allow key = o` for every `P` that gives each row's answer (`Covers`).

The map from the library's observed outcome to a constructor, read in this order. First the recorded calls: an exception that leaves `deserialize_compact` from inside a recorded call is that call's constructor, whatever its class and message: `keyRaised` for the key callable, `prepareRaised` for `prepare_key` and `verifyRaised` for `verify`, so that a `MissingAlgorithmError`, an `UnsupportedAlgorithmError`, a `BadSignatureError` or a `TypeError` raised inside one of those calls is not read by its class. Only an exception that left no recorded call is read by its exact class, never by subclass, and by its message, which is `str` of the exception:

- `missingAlgorithm`: class exactly `MissingAlgorithmError`, message "missing_algorithm: ", raised by `_prepare_algorithm_key` itself;
- `unhashableMember`: class exactly `TypeError` whose traceback ends at the registry test in `_prepare_algorithm_key` (`jws.py` line 265 in 1.9.1, 264 in 1.7.2), which the run records;
- `unsupportedAlgorithm`: class exactly `UnsupportedAlgorithmError`, message "unsupported_algorithm: ", raised by `_prepare_algorithm_key` itself. Its three raise statements for that class (266, 271 and 273 in 1.9.1; 265, 270 and 272 in 1.7.2) give one class, one message and no field of their own, so a caller cannot tell them apart by those; the traceback's line, which does differ, is no part of the observed outcome, and the run tells the three apart by the rows it recorded;
- `badSignature`: class exactly `BadSignatureError`, message "bad_signature: ", raised by `deserialize_compact` itself, whose `result` is the object built before the gate;
- `accepted`: the returned `JWSObject`.

No constructor carries a part of that object.

## The domain

`inDomain alg allow key`, written as given: a text member of at most 64 code points; a list allow-list of at most 32 elements, each of at most 64 code points; a text allow-list of at most 256 code points; every code point below 1114112; a key number of a value key argument at most 15. The absent and unhashable members, None and a callable key argument are not bounded. It reads the input alone; the recorded tables are observations and are not read. The join has no hypothesis on the input, so no theorem ties the domain to it. Each conjunct has its limit below.

## Tools

Values recomputed on the host with the standard library of `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` (`python3.14 -VV`), never by importing the library: `sys.maxunicode + 1` is 1114112; for the draft's illustrations of clause 6, the interpreter gives `'ES256' in 'ES256K'` true, `'ES256K' in 'ES256'` false, `'' in ''` true, and `'ES256' in ['ES256K']` false. The fifteen registered names were read as text from `authlib/jose/rfc7518/jws_algs.py` (the list at the end of the file and the `name` lines of the classes) and `authlib/jose/rfc8037/jws_eddsa.py` line 8: the longest has 6 code points and the fifteen written one after another have 75; the ready-made object's list at `authlib/jose/__init__.py` 55-72 has 14 names. These names are a list transcribed by hand from source text: they enter no definition and no theorem.

## Limits

The four parameters are the first four items; each names the model that would close it.

- Not established: The registry: which names the class's registry holds when the call runs, and with which truth value of deprecated; it is one dict on the class, shared by every instance and changed by every call of register_algorithm, and nothing here says that after the package's import it holds the fifteen names the library registers with only "none" marked. Work that would establish it: A node for the registrations, from authlib/jose/__init__.py 39-40, authlib/jose/rfc7518/__init__.py 14-16, the list in authlib/jose/rfc7518/jws_algs.py and authlib/jose/rfc8037/jws_eddsa.py 27-28, as a table composed with this node by a theorem that puts it in this parameter's place.
- Not established: The key callable: what a callable key argument returns for a header and a payload, and when it raises; the callable that the decode method of the class defined at line 20 of authlib/jose/rfc7519/jwt.py builds, which for a set of keys looks one up by the header's "kid" member, is one such. Work that would establish it: A model of that method and of the callable it builds, composed with this one.
- Not established: The key preparation: for which keys each algorithm's prepare_key returns and for which it raises, and with which class; for one key its answers can differ between the two releases, as for the empty bytes under an HS name, which authlib/jose/rfc7518/oct_key.py refuses at lines 69-70 in 1.9.1 and has no such test for in 1.7.2. Work that would establish it: A node for each key class's import, with its own citations for each release.
- Not established: The verifier: that verify returns a true value exactly when the signature is the algorithm's signature of the signing input under the prepared key, and when it raises instead of returning. Work that would establish it: For the name HS256, a node for that algorithm's verify over the tree's HMAC model, M-PY-HMAC in grammar/PyHmac.lean, and its SHA-256 model, M-SHA256 in grammar/Sha256.lean, composed with this one; for the names HS384 and HS512, a model of SHA-384 and of SHA-512, neither of which the tree holds, and the HMAC over each; a cited reading of the cryptography release a run imports, or a drawn case set, for the others.
- Not established: The keys: a key and a prepared key are carried as numbers, so the theorems speak of the key number a callable returned and of the prepared key number the preparation returned, and of nothing a key holds. Work that would establish it: A node for each key class's import, with the key objects as data.
- Not established: An "alg" member that is a number, a bool or null (a type restriction of AlgMember): the registry test hashes it and compares it with the registry's keys, so that it is refused like an unknown name unless the registry holds a key equal to it, which is a question about the registry that the model's parameter, asked by name, cannot be put. Work that would establish it: An input kind for each, with the interpreter's hashing and equality of it stated and the registry's answer keyed by it, and cases.
- Not established: The text of the TypeError of clause 2, which the interpreter builds from the member's type: the model keeps one kind for a list and a dict and does not carry the text. Work that would establish it: The two as kinds of their own, with the interpreter's text for each as data.
- Not established: An allow-list of another kind (a type restriction of AllowList): a tuple, a set, a frozenset or a dict, each with its own membership test; an iterator or a generator, which the test uses up, so that a later call finds less in it; an object with no membership test for a str, for which TypeError leaves the call at the allow-list test; and a list with an element that is not a str. Work that would establish it: An input kind for each, with the interpreter's membership test on it stated, and cases.
- Not established: An instance of a subclass of str, or an object with its own __eq__, __hash__ or __contains__, as the member, as a key of the registry, as the allow-list or as one of its elements. Work that would establish it: A scope clause and cases.
- Not established: An algorithm object outside the condition of clause 0: one with no deprecated attribute, or one whose truth value raises; one with no prepare_key or no verify, or with one that cannot be called, for which AttributeError or TypeError leaves the call at that line with no call made; and a verify whose returned value raises when its truth value is taken. Work that would establish it: An answer shape for each, and cases with an algorithm the case registers.
- Not established: The empty name: the registrations the package makes on import register no empty name, so with the registry as the import leaves it an empty member is refused by clause 3 and no call reaches clause 6 with one; the model answers as the interpreter's test does, the empty str occurring in every str. Work that would establish it: A case that registers an algorithm under the empty name through register_algorithm.
- Not established: The deprecated truth value in the registry's answer where the library does not read it (clauses 5 and 6): the answer type carries the flag for every name the registry holds, and the model does not use it there. Work that would establish it: An answer that carries the flag only where the library read it; the named theorems hold for either value.
- Not established: Everything before the gate: the size limit, the split at the dots, the base64url decoding of the header, of the payload and of the signature, the JSON decoding of the header and the test that it is an object, the critical-header test, and the call of the decode argument on the payload where that argument is a value that is true; so nothing here says for which compact signed values the gate is reached, nor that the header, the payload, the signing input and the signature it works with are those of the value. That a JSON string, array and object reach the gate as a str, a list and a dict is the parsing's (authlib/jose/util.py 9-22 and authlib/common/encoding.py 32-33, which no clause cites), and nothing here shows it. Work that would establish it: A model of each of those steps of deserialize_compact, with its own statement and run, composed with this one.
- Not established: The object returned by clause 11 and carried by the refusal of clause 10: the outcome holds nothing of its header or its payload. Work that would establish it: A model of the steps before the gate, with the object as data.
- Not established: What the key callable and the verifier are handed, how often each outside function is called, and which exception leaves: the model's answers of the callable and of the verifier are keyed by no header, payload, signing input or signature, a function's answer does not count its calls, and the three raised outcomes hold no exception, so no theorem says that the callable is called with the header and the payload, that verify is called with the signing input and the decoded signature in that order, that each of the three is called once and not more, or that the exception which leaves is the very one the call raised, with its class and message. Work that would establish it: Recorders that keep each call's arguments and count the calls, and a comparison by identity of the exception that left with the one the call raised; the arguments as data need a model of the steps before the gate.
- Not established: The other paths to this gate and to its method: the three other callers of _prepare_algorithm_key (serialize_compact, serialize_json and _validate_json_jws, the reader of the JSON serialization, which does something else with the verifier's answer); deserialize, which hands a value on to deserialize_compact; the decode method of the class defined at line 20 of authlib/jose/rfc7519/jwt.py, which chooses deserialize_compact by the count of dots; and the encrypted path, which has gates of its own. Work that would establish it: A model of each, with its own statement and run.
- Not established: An instance changed after construction or made by a subclass: _algorithms set again, ALGORITHMS_REGISTRY replaced by another object on the class, on a subclass or on the instance, _prepare_algorithm_key replaced. Work that would establish it: A scope clause and cases for a subclass.
- Not established: How a run can observe the parameters: the registry's answer for a name can be had only by a lookup of the run's own in the class's registry, beside the library's; and no argument of the constructor or of the call carries prepare_key or verify, so a run can record them only by replacing those two attributes on the algorithm object the registry holds, which changes nothing only if the library reads them there. Work that would establish it: Recording from the interpreter's own call events.
- Not established: A member of more than 64 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in every name the library registers, the longest of which has 6 code points. Work that would establish it: A run and a kernel replay with longer members.
- Not established: A list allow-list of more than 32 elements: the theorems hold at every count, and the bound is where agreement with the library is claimed; it takes in the list of 14 names that the package's own ready-made object is built with at lines 55-72 of authlib/jose/__init__.py. Work that would establish it: A run and a kernel replay with longer lists.
- Not established: A list allow-list with an element of more than 64 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the member's bound, so an element equal to any member inside the domain is inside it too. Work that would establish it: A run and a kernel replay with longer elements.
- Not established: A str allow-list of more than 256 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in the fifteen registered names written one after another, which come to 75 code points. Work that would establish it: A run and a kernel replay with longer texts.
- Not established: A key argument that is not callable whose key number is above 15: the number is the key's place in the case's list of keys, so the bound is a list of sixteen keys; the number of the key a callable returns is recorded with the callable's answer, is no input, and is not bounded here. Work that would establish it: A run with longer key lists.
- Not established: A list of naturals that holds a number of 1114112 or more, as a member, an element or a str allow-list: it is the code points of no str, and the model treats it as it does any list. Work that would establish it: None is needed, since no str holds such a code point.
- Not established: A registry that holds one thing for a name at the membership test and another at the subscript that follows it: clause 0 leaves it out, the model's parameter being one function of the name, which the entry point reads from one table. Work that would establish it: A parameter for each of the two reads, or a scope clause and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
