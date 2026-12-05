# M-PYOPENSSL-VERIFY-CERTIFICATE: a Lean model of pyOpenSSL `X509StoreContext(...).verify_certificate()`

File: `grammar/PyopensslVerifyCertificate.lean` (module `grammar.PyopensslVerifyCertificate`, namespace
`Assure.PyopensslVerifyCertificate`, no imports: core only). Library and releases: `CITATION.json` (PyPI `pyopenssl`,
import name `OpenSSL`, releases 26.4.0 and 25.3.0, each its own sdist; the cited file is
`pyopenssl-<release>/src/OpenSSL/crypto.py`). Proposed rows: `ROWS.json`, one per release, every row premised.

Surface: what the expression `X509StoreContext(store, certificate, chain).verify_certificate()` of `OpenSSL.crypto` does: the constructor's check of the untrusted chain and the stack it builds from it, the one question `verify_certificate` puts to OpenSSL's path validation, and the rule by which that answer becomes a return of None or an `X509StoreContextError` with its message and its list of errors.

The cited functions are the same text in the two releases at different lines: 26.4.0 lines 1456-1600 and 25.3.0
lines 1882-2026 of `src/OpenSSL/crypto.py` are the same bytes (compared with `diff` on the unpacked sdists), as are
26.4.0 1489-1527 and 25.3.0 1915-1953. So each release carries its own citations, at its own lines, of its own
file's sha256 (26.4.0 `3917cbd0336a0440680742eef261d7eb7e13d02cc1c19e460a926f75e8e4ecbf`, 1950 lines; 25.3.0
`2b16d7022b52243310a59d1db03db9a2c9ef830aab590de6d5830ae6e2f31215`, 2450 lines).

## The statement

Lines are given as 26.4.0; 25.3.0, all of `src/OpenSSL/crypto.py`.

0. The statement speaks of the expression `X509StoreContext(store, certificate, chain).verify_certificate()`, a construction followed by one call of `verify_certificate` on the object the constructor returned, with nothing done to the object or to the store between them. `store` is an instance of `X509Store` as its constructor returns it, whatever certificates, revocation lists, flags or time have been put in it before the construction; `certificate` is an instance of `X509` as the library's own functions make one; `chain` is None or an object of class exactly `list`, each element of which is an instance of `X509`, a subclass included, or an object of any other class; of `certificate` and of each element of `chain` that is an instance of `X509`, each read that the cited lines make of its `_x509` member returns the object that the library's own function that made it set there, and raises nothing, and the read of `_store` on `store` returns the object its constructor set, and raises nothing. The model names the store and each certificate by a number the case gives it. What OpenSSL's path validation answers, the store context's error code and error depth after it, and the error string for a code are taken as given. The two reads of the error code that the method makes on one store context give one answer. Every allocation and reference call of the cited lines succeeds: the new stack, each reference and push, the new store context and its initialisation. A push puts its certificate after those pushed before it, so that the stack holds the certificates pushed, in the order of the pushes. Where the validation's answer is 0 or below, the error string is a text that decodes as UTF-8, and the copy of the store context's current certificate is made and wrapped without an exception. `TypeError` is the interpreter's own; `X509StoreContextError` is the module's class of that name, a subclass of `Exception` and of no other class of the module, whose constructor passes the message on unchanged, so the text of the exception is its message. Clauses 1 to 3 are the constructor's and clauses 4 to 6 the call's, in the order they run, and each of clauses 3 to 6 speaks only of an expression that no earlier clause has ended. Each sentence of this clause that says something is so of an evaluation of the expression, of the process that evaluation is made in, or of an answer that evaluation is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of evaluations of which each is so, and says nothing of any other evaluation. (781-781, 1300-1302, 1456-1470, 1473-1473, 1489-1497, 1514-1514, 1515-1515, 1522-1522, 1523-1525, 1538-1542, 1550-1552, 1564-1566, 1568-1571; 1199-1199, 1726-1728, 1882-1896, 1899-1899, 1915-1923, 1940-1940, 1941-1941, 1948-1948, 1949-1951, 1964-1968, 1976-1978, 1990-1992, 1994-1997.)

1. The constructor keeps the store and the certificate, and when `chain` is None or of length zero the stack it keeps is NULL. (1489-1497, 1511-1512; 1915-1923, 1937-1938.)

2. Otherwise, at the first element of `chain`, in its order, that is no instance of `X509`, the constructor raises `TypeError` with the message "One of the elements is not an X509 instance", so that the expression ends there and nothing is validated. (1518-1527; 1944-1953.)

3. Otherwise the constructor makes a new stack and pushes onto it the certificate of each element of `chain`, in the order of `chain`, a certificate that occurs twice being pushed twice, and that stack is the one it keeps. (1489-1497, 1514-1516, 1518-1527; 1915-1923, 1940-1942, 1944-1953.)

4. `verify_certificate` calls `_verify_certificate`, which makes a new store context, initialises it with the store, the certificate and the stack the constructor kept, and asks `X509_verify_cert` once on it. (1590-1600, 1555-1573; 2016-2026, 1981-1999.)

5. When that answer is 0 or below, `X509StoreContextError` is raised out of `verify_certificate`, whose message is the error string for the store context's error code, decoded as UTF-8, and whose `errors` is the list of that error code, the store context's error depth and that message, in this order. (1574-1575, 1529-1553, 1456-1470; 2000-2001, 1955-1979, 1882-1896.)

6. When that answer is above 0, `verify_certificate` returns None. (1574-1574, 1577-1577, 1590-1600; 2000-2000, 2003-2003, 2016-2026.)

### Where the statement differs from the draft

- Every clause was checked against the cited bytes of both releases; no clause's behaviour was changed. The line
  ranges the draft's sentences carried in parentheses moved to the citations, so no clause text names a line, a
  file or a release.
- Clause 5: the draft said `X509StoreContextError` is raised; the raise is at `_verify_certificate` (26.4.0 line
  1575) and reaches the caller through `verify_certificate`, which neither catches it nor returns first (1590-1600).
  The clause now says it is raised out of `verify_certificate`, so that the outcome is the expression's.
- Read against the bytes, and kept in clause 0 rather than added as a clause: before the `TypeError` of clause 2,
  the constructor has already made the new stack (1514-1516) and taken a reference to and pushed each earlier
  certificate (1522-1525); clause 0's assumption that every allocation, reference and push succeeds covers these,
  and they change nothing the expression returns. The message is read from the first read of the error code
  (1540) and the first member of `errors` from the second (1544): the model reads the code once (see the item on
  the second read).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of an evaluation of the expression, of the process that evaluation is made in, or of an answer that evaluation is given, which no cited line shows; by the clause's last sentence the statement speaks only of evaluations of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer that evaluation is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the evaluation runs them is shown by the clauses' own cited lines together. The lines were read from src/OpenSSL/crypto.py 781-781, 1300-1302, 1456-1470, 1473-1473, 1489-1497, 1499-1527, 1529-1553 and 1555-1600 of the pinned 26.4.0 archive; the lines given are that release's, and each range the node cites of it is cited at the like range of 25.3.0, where it is the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of the expression `X509StoreContext(store, certificate, chain).verify_certificate()`," | condition, explicit: one construction, one call on the object it returned, and nothing done to the object or to the store between them | crypto.py 1473-1473 names the class; 1489-1497 is the constructor; 1590-1600 the method |
| 2, first part | "`store` is an instance of `X509Store` as its constructor returns it," | condition, what the evaluation is handed; of the class of an element of `chain` it leaves no evaluation out | crypto.py 1300-1302 is the store's constructor; 781-781 names the class `X509` |
| 2, last part | "of `certificate` and of each element of `chain` that is an instance of `X509`," | condition, what an answer is: what a read of a member returns; the reads are at crypto.py 1522-1522 and 1523-1525 for an element and 1568-1571 for `certificate` and `store` |  |
| 3 | "The model names the store and each certificate by a number the case gives it." | treatment |  |
| 4 | "What OpenSSL's path validation answers, the store context's error code and error depth after it," | treatment |  |
| 5 | "The two reads of the error code that the method makes on one store context give one answer." | condition, what an answer is; that the reads of the code on one store context are two is shown by crypto.py 1540-1540 and 1544-1544 |  |
| 6 | "Every allocation and reference call of the cited lines succeeds:" | condition, what an answer is; the calls, each with the test of its answer, are at crypto.py 1514-1515, 1522-1522, 1523-1525, 1564-1565 and 1568-1571 |  |
| 7 | "A push puts its certificate after those pushed before it," | condition, the process: what the OpenSSL function the lines call at crypto.py 1523-1523 does to the stack |  |
| 8 | "Where the validation's answer is 0 or below, the error string is a text that decodes as UTF-8," | condition, what an answer is; the decoding is at crypto.py 1538-1542, the copy and its wrapping at 1550-1552 |  |
| 9, first part | "`TypeError` is the interpreter's own; `X509StoreContextError` is the module's class of that name," | condition, the process: that the name raised at crypto.py 1520-1520 is bound to the interpreter's own class, and that the name called at 1553-1553 is bound to the class the module defines at 1456-1470 |  |
| 9, second part | "a subclass of `Exception` and of no other class of the module, whose constructor passes the message on unchanged," | shown | crypto.py 1456-1470 |
| 9, last part | "so the text of the exception is its message." | condition, the interpreter's own: what `Exception` makes of the one argument handed it at crypto.py 1468-1468 |  |
| 10 | "Clauses 1 to 3 are the constructor's and clauses 4 to 6 the call's, in the order they run," | treatment |  |
| 11 | "Each sentence of this clause that says something is so of an evaluation of the expression," | treatment |  |

## The model

- `Elem`: one element of the chain by its Python kind, `cert n` for an instance of `X509` (a subclass included, as
  the instance test at 1519 reads it) with the number the case gives its certificate, and `other` for any other
  object. It is the one type of the model's own that the entry point takes, as an argument's kind; a table's key
  holds none: it is the plain triple `Nat × Nat × Option (List Nat)` (store's number, certificate's number, stack).
- `Params`: the four parameters as total functions: `verify` (what `X509_verify_cert` returns on the context
  initialised with the key), `code` and `depth` (what `X509_STORE_CTX_get_error` and
  `X509_STORE_CTX_get_error_depth` return on that context after it), and `text` (the error string for a code,
  decoded, as code points). `Asks` gives each as an `Option`. `Params` and `Asks` hold functions and derive nothing.
- `Outcome`: `chainRejected` (clause 2), `refused code depth message` (clause 5), `accepted` (clause 6).
- `Stack`: clauses 1 and 3 as a relation from the chain argument to the stack the constructor keeps.
- `VerifiesCertificate` (the Prop): an inductive relation on outcomes with one constructor per exit, in the order
  of the statement: an element of another class in the chain (clause 2, stated with list membership); a stack by
  `Stack` and an answer of 0 or below (clauses 1, 3, 4, 5), whose code is the one code both the message and the
  list carry; a stack by `Stack` and an answer above 0 (clauses 1, 3, 4, 6).
- `verifyCertificate` (the program), written from the source's control flow: `buildStack` (the NULL test of
  1511-1512, a match with no call of itself, then `pushAll`, the loop of 1518-1527 with its instance test, by
  structural recursion over the list), then the one validation on the key, the test `ret <= 0` of 1574, and on a refusal the error code, the
  error string for it and the error depth, in the order of 1538-1545. The Prop does not call `buildStack`.
- `verifyCertificateAsked`: the same control flow over `Asks`. It reads `Q.verify` once, on the key of clause 4,
  only where the constructor returned; then, only where that answer is 0 or below, `Q.code` on the same key,
  `Q.text` on the code it gave and `Q.depth` on the same key, in that order. An absent answer at any read gives
  `none`. On a chain with an element of another class it reads nothing.
- `ask`, the table lookup (first row whose key equals the question; no row, `none`; no default), and the entry
  point `verifyCertificateRun`, which is `verifyCertificateAsked` on the four tables read by `ask`. It decodes
  nothing. Every definition it reaches (`verifyCertificateAsked`, `buildStack`, `pushAll`, `ask`) is by
  structural recursion or by none; no well-founded recursion anywhere in the file.
- `inDomain`, as given: a chain, where given, has at most 8 elements; nothing else is bounded.

## Outcomes as the caller of the real expression observes them

By exact class, never by subclass:

- `chainRejected` is exactly `TypeError` with the message "One of the elements is not an X509 instance", raised
  by the constructor before `verify_certificate` is called.
- `refused c d m` is exactly `X509StoreContextError`, whose `errors` is the list `[c, d, m']` with `m'` the text
  whose code points are `m`, and whose own text (`str` of the exception, its only argument) is that same `m'`.
- `accepted` is the returned None.
- Any other exception (the module's `Error` from a failed allocation, reference or push; an exception from the
  error string's decoding or from the copy of the current certificate) has no constructor: such a case is
  reported and is not counted as agreement (Not established below).

The map from a call to the entry point's arguments: `chain` None is `none`, a list is `some` of its elements in
order, an instance of `X509` (a subclass included) is `Elem.cert` of its number and any other object `Elem.other`;
the store and the certificate are their numbers; a recorded initialisation (`X509_STORE_CTX_init`) is the key
`(store, cert, stack)`, with `stack` `none` for the NULL stack and `some` of the numbers of the certificates it
holds in order. The error string's answer is the code points of the decoded text.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

Section variables: `(P : Params) (Q : Asks) (store cert : Nat) (chain : Option (List Elem))`. Every theorem below
is in the Lean file and closed; none is an open goal.

```lean
theorem verifyCertificate_iff (o : Outcome) :
    verifyCertificate P store cert chain = o ↔ VerifiesCertificate P store cert chain o

theorem verifyCertificateAsked_sound (o : Outcome) (h : verifyCertificateAsked Q store cert chain = some o)
    (hA : Agrees Q P) : verifyCertificate P store cert chain = o

theorem verifyCertificateAsked_total :
    verifyCertificateAsked P.asks store cert chain = some (verifyCertificate P store cert chain)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem verifyCertificateRun_sound (verify : List ((Nat × Nat × Option (List Nat)) × Int))
    (code : List ((Nat × Nat × Option (List Nat)) × Int))
    (depth : List ((Nat × Nat × Option (List Nat)) × Int)) (text : List (Int × List Nat)) (o : Outcome)
    (h : verifyCertificateRun store cert chain verify code depth text = some o)
    (hC : Covers verify code depth text P) : verifyCertificate P store cert chain = o

theorem accepted_iff :
    verifyCertificate P store cert chain = Outcome.accepted ↔
    ∃ s, Stack chain s ∧ 0 < P.verify ⟨store, cert, s⟩

theorem chainRejected_iff :
    verifyCertificate P store cert chain = Outcome.chainRejected ↔
    ∃ l, chain = some l ∧ Elem.other ∈ l

theorem refused_iff (c d : Int) (m : List Nat) :
    verifyCertificate P store cert chain = Outcome.refused c d m ↔
    ∃ s, Stack chain s ∧ P.verify ⟨store, cert, s⟩ ≤ 0 ∧ c = P.code ⟨store, cert, s⟩ ∧
      d = P.depth ⟨store, cert, s⟩ ∧ m = P.text (P.code ⟨store, cert, s⟩)

theorem construction_verifies_nothing (l : List Elem) (ho : Elem.other ∈ l) :
    verifyCertificateAsked Q store cert (some l) = some Outcome.chainRejected

theorem validation_asked (s : Option (List Nat)) (hs : Stack chain s) (hq : Q.verify ⟨store, cert, s⟩ = none) :
    verifyCertificateAsked Q store cert chain = none

theorem empty_chain_eq_none :
    verifyCertificate P store cert (some []) = verifyCertificate P store cert none

theorem accepted_by_verify_alone (P' : Params) (h : P'.verify = P.verify) :
    (verifyCertificate P' store cert chain = Outcome.accepted ↔
     verifyCertificate P store cert chain = Outcome.accepted)
```

Helpers, not among the acceptance names: `pushAll_eq_none_iff`, `pushAll_eq_some_iff`, `buildStack_eq_none_iff`
(the stack function fails exactly when `Elem.other` is a member) and `buildStack_eq_some_iff` (it gives `some s`
exactly when `Stack chain s`). The join goes from the Prop to the program through the last two.
`accepted_iff` is proved through the join; `chainRejected_iff` on the program with `buildStack_eq_none_iff`,
and `refused_iff` on the program with `buildStack_eq_some_iff`. Under `theorems` in CITATION.json: prop, function, join, domain, asked, asked_sound, asked_total, entry,
entry_sound. The other theorem names, each in the namespace: `ask_mem`, `accepted_iff`, `chainRejected_iff`,
`refused_iff`, `construction_verifies_nothing`, `validation_asked`, `empty_chain_eq_none`, `accepted_by_verify_alone`.

No `example` and no constant: the file holds no value computed by a tool, so no tool produced one.

## Parameters (each a Not established item below)

- `verify`: `X509_verify_cert` (26.4.0 line 1573; 25.3.0 line 1999), asked once and only where the constructor
  returned.
- `code`: `X509_STORE_CTX_get_error` (1540 and 1544; 1966 and 1970), asked only where the answer is 0 or below;
  the library reads it twice and the model once.
- `depth`: `X509_STORE_CTX_get_error_depth` (1545; 1971), asked only there, once.
- `text`: `X509_verify_cert_error_string` with `_ffi.string` and the UTF-8 decoding (1538-1542; 1964-1968), asked
  only there, once, for the code of the first read.

No theorem assumes a property of a parameter. All four are keyed tables in the run; none is a clock or a random
source the cited lines read.

## The domain

`Assure.PyopensslVerifyCertificate.inDomain`: a chain, where given, has at most 8 elements. The join carries no
hypothesis on the input, so the domain has no theorem of its own. Its one conjunct has its item below (a chain
above 8 elements). Thresholds inside it: the validation's answer against 0 (0 and 1), and the chain's length
against 0 (None and the empty list against a chain of one certificate); the bound itself is met by a chain of 8
elements. The input types that cannot hold what the real constructor accepts (a `chain` of another class, a
`store` or `certificate` of another class) have their items below and no conjunct.

## Not established

- Not established: The validation: what `X509_verify_cert` decides for a store, a certificate and an untrusted stack: chain building, signatures, validity periods, basic constraints, revocation lists and the store's flags, in OpenSSL's C code inside the compiled binding of the `cryptography` distribution, which is not among the inputs (the parameter `verify`, read at 26.4.0 line 1573, 25.3.0 line 1999). Work that would establish it: a model of X.509 path validation as the OpenSSL release bundled in the pinned `cryptography` wheel performs it, read from that release's source, with a theorem that puts its function in this parameter's place.
- Not established: The error code and the error depth: what the store context holds after a validation that answered 0 or below (the parameters `code` and `depth`, read at 26.4.0 lines 1540, 1544 and 1545, 25.3.0 lines 1966, 1970 and 1971). Work that would establish it: the same model of path validation, extended with the error state it leaves.
- Not established: The error string: which text the OpenSSL release gives for each code, that the pointer it returns is not NULL, and that the text decodes as UTF-8; clause 0 takes the last two as given, and a case in which either failed ends in another exception than clause 5's, is reported and is not counted as agreement (the parameter `text`, at 26.4.0 lines 1538-1542, 25.3.0 lines 1964-1968). Work that would establish it: that release's table of strings for the codes, as data the kernel reads, with a gate that reads it against the bytes.
- Not established: The second read of the error code: the library reads it twice, once for the message and once for the first member of `errors`, and the model reads it once; a case in which the two reads were answered differently is void (26.4.0 lines 1540 and 1544, 25.3.0 lines 1966 and 1970). Work that would establish it: a statement from the model of path validation that the error state does not change between the reads.
- Not established: The validation's answer below 0: which answers below 0 the OpenSSL release gives, and for what, is not read, its code not being among the inputs; every parameter is recorded and never set, so a case holds such an answer only where the validation gives one, and no listed class is known to reach one; clause 5 holds of it in the model as of 0. Work that would establish it: a read of the pinned OpenSSL's validation for its answers below 0, and a case that reaches one.
- Not established: The validation's answer above 1: clause 6 and the model accept every answer above 0, and no listed class is known to reach an answer above 0 other than 1, so the cases hold clause 6 at 1 alone. Work that would establish it: the same read, for its answers above 0.
- Not established: The stack's order: that a push puts its certificate after those already in the stack is OpenSSL's, and clause 0 takes it as given; the run reads what the stack holds at the initialisation through the binding's own reads (`sk_X509_num` and `sk_X509_value`, named at 26.4.0 lines 1506-1507, 25.3.0 lines 1932-1933) and not from the pushes it recorded, so a stack in another order than the pushes gives a key the model does not ask, and the case does not agree. Work that would establish it: the pinned OpenSSL's stack code read, or the model of path validation taking the pushes as its argument.
- Not established: The exception's `certificate`: a copy of the store context's current certificate, which the model does not carry; the three calls that make and wrap the copy (26.4.0 lines 1550-1552 and `X509._from_raw_x509_ptr` at 794-800, which makes no test of the pointer it is given; 25.3.0 lines 1976-1978 and 1212-1218) run after the reads of the code and the depth and before the raise, clause 0 takes them to return, and a case in which one of them raised is reported and is not counted as agreement. Work that would establish it: a parameter for the current certificate, with certificates named by their DER bytes, and a field on the outcome.
- Not established: An allocation or reference call of the cited lines that fails: the new stack, a reference, a push, the new store context or its initialisation, each of which raises the module's `Error` (26.4.0 line 106, 25.3.0 line 116), a failed push through `_raise_current_error` (26.4.0 line 112, 25.3.0 line 122, built from `exception_from_error_queue` of `src/OpenSSL/_util.py`, 26.4.0 lines 36-59, 25.3.0 lines 39-62) and each of the others through `_openssl_assert` (26.4.0 line 113, 25.3.0 line 123, built from `make_assert`, 26.4.0 lines 62-75, 25.3.0 lines 65-78); clause 0 leaves them out, the run records each such answer, and a case in which one failed is reported and is not counted as agreement. Work that would establish it: a parameter for each with its own outcome, and cases in which the binding is made to fail.
- Not established: A `chain` that is neither None nor of class exactly `list`: a tuple or another sequence, and an instance of a subclass of `list`, whose length and iteration are its own, each of which the constructor takes, and an object with no length, which raises at the length test; the model's input type holds an option of a list. Work that would establish it: an input kind for each and cases.
- Not established: A `store` that is no instance of `X509Store` or a `certificate` that is no instance of `X509`: the constructor does not test them, and the call raises when it reads their pointers; the model's input type holds a number for each. Work that would establish it: an input kind for each and cases.
- Not established: An element of `chain` or a `certificate` that is an instance of `X509` with no certificate of its own, or whose certificate was replaced. Work that would establish it: a scope clause and cases.
- Not established: A store changed after the construction, `set_store`, a second call of `verify_certificate`, and `get_verified_chain`, which shares `_verify_certificate`. Work that would establish it: a node for each.
- Not established: The host's clock and the store's content: where the store has no time set, the validation compares validity periods with the host's clock, inside the parameter, and the key names the store and the certificates by the case's numbers and carries neither what the store holds nor the time; so the validation's answer is a function of its key within one case only, a table is one case's, and a row recorded in one case says nothing of an equal key in another; the answer is recorded and never set. Work that would establish it: the model of path validation with the time as its argument.
- Not established: A host name: the lines cited initialise the context with the store, the certificate and the stack, and the question the model asks holds no host name; that the validation then makes no host-name comparison is OpenSSL's. Work that would establish it: a later node on the absence of a host-name check, with a read of the pinned OpenSSL's host-check entry points.
- Not established: That the run observes the four parameters by putting a recording object in the place of the module's name `_lib` (bound at 26.4.0 lines 41-43, 25.3.0 lines 47-49), no argument of the constructor or of the call carrying any of them, which changes nothing only if the library reads that name where the run replaced it. Work that would establish it: recording from the interpreter's own call events.
- Not established: The interpreter's and the binding layer's own rules, which the clauses lean on and no cited line carries: that the length test and the loop read a `list` as its elements in order, that the instance test is true of an instance of `X509` or of a subclass and of nothing else, that the binding hands a C integer back as an int which `<= 0` and `> 0` compare as integers, that the read of the error string gives its bytes up to the first zero byte, and that decoding as UTF-8 gives the text or raises; the cited lines carry the operators and the calls, and their meaning is the interpreter's and `cffi`'s at the releases the run names. Work that would establish it: a cited reading of the interpreter's and of `cffi`'s source for these, or a model of them.
- Not established: A process in which a name the cited lines read at each call was replaced after import, other than the run's one replacement: the module's `X509`, `_ffi`, `_openssl_assert`, `_raise_current_error` or `X509StoreContextError`, or a method of `X509StoreContext`, a subclass of it that defines one included. Work that would establish it: a scope clause and cases.
- Not established: The `cryptography` release beside each release: the two releases' own metadata allow ranges of `cryptography` that do not meet, so the two runs have different `cryptography` releases, each with the OpenSSL it bundles, and each run's answers and error strings are that environment's alone. Work that would establish it: a run for each `cryptography` release a release's metadata allows, each recorded.
- Not established: That the installed bytes are the sdist's: the run imports the cited files from the unpacked sdist, and a wheel of the same release is not compared. Work that would establish it: the wheels pinned and their `src/OpenSSL` files compared by sha256.
- Not established: A chain above 8 elements: the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in the chains a caller hands for a certificate and its intermediates and keeps each case's tables small. Work that would establish it: a run and a kernel replay with longer chains.
- Not established: An element of `chain`, a `certificate` or a `store` whose class answers a read of its `_x509` or `_store` member otherwise than with the object set there when it was made (an instance of a subclass that defines the member as a property or answers attribute reads itself), or whose member was assigned again after it was made: the reads at 26.4.0 lines 1522, 1523 and 1569 (25.3.0 lines 1948, 1949 and 1995) may then return different objects or raise; clause 0 leaves such an evaluation out, and the model names each certificate and the store by one number. Work that would establish it: an input kind for such an object, with what each read answers, and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Conformance

Not yet run: every conformance field in CITATION.json is empty and `validated_releases` is `[]`. The case list and
the run's record are later commits by another author.
