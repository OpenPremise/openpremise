# M-PYJWT-CLAIMS-AUD: a Lean model of PyJWT's audience check on a decoded payload

File: `grammar/PyJwtClaimsAud.lean` (module `grammar.PyJwtClaimsAud`, namespace `Assure.PyJwtClaimsAud`, no
imports: core only). Library and releases: `CITATION.json` (PyPI `PyJWT` 2.15.1 and 2.13.0, each its own sdist; the
cited files `pyjwt-<release>/jwt/api_jwt.py` and `pyjwt-<release>/jwt/exceptions.py`). Proposed rows: `ROWS.json`.

Surface: `_validate_aud(payload, audience, strict=strict)` of the class `PyJWT` (`jwt/api_jwt.py`): when it returns
and which refusal it raises otherwise. The function's text is the same at both releases, line for line: lines
515-563 at 2.15.1 are lines 513-561 at 2.13.0. The import of the two exception classes is lines 12-22 at both, and
`jwt/exceptions.py` is the same file at both (sha256
`3540f48760343221d5e94f933edfc0af4a6b9c01f1c892748ba2c7216cddf154`). Below, a line of `jwt/api_jwt.py` is written
as 2.15.1; 2.13.0, and a line of `jwt/exceptions.py` has the same number at both.

## The statement

The clauses are CITATION.json's `statement`, in order. The cited lines follow each clause, as they stand in
CITATION.json's `citations`.

0. The statement speaks of a call `_validate_aud(payload, audience, strict=strict)` on an instance of the class
   `PyJWT`; the function reads nothing of the instance. The payload is the decoded claims mapping: a dict as the
   standard library's `json.loads`, called with the JSON document and no other argument, returns one for an object, so
   its keys are str and each value is a dict, a list, a str, an int, a float, a bool or None. Only the member aud is
   read, and it is taken by its kind: absent; a str; a list, each item of which is taken as a str or as not a str; or
   a value that is neither a str nor a list, taken as false or as true by the interpreter's truth test. `audience` is
   None, a str of class exactly str, or a list of class exactly list each of whose items is such a str. `strict` is
   True or False, and is False when the caller leaves it out. A str is read as the sequence of its code points; two
   str are equal exactly when they are the same sequence of code points, and a str is in a list exactly when it is
   equal to one of the list's items. `InvalidAudienceError` and `MissingRequiredClaimError` are the library's classes
   of those names, which the module that defines the function imports by name; each is a direct subclass of
   `InvalidTokenError`, which is a subclass of `PyJWTError`, itself a subclass of `Exception`, and neither of the two
   is a subclass of the other. The statement has no parameter: of the library the function calls only those two
   classes, and what it uses of the interpreter (the identity test with None, the dict's membership test and
   subscript, the truth test with `not` and `or`, the builtins `isinstance`, `any` and `all`, the generator expression
   over the items of a list, the list built of one item, the `!=` comparison of two str and the membership test of a
   str in a list) is stated in the clauses for the scope's kinds, as the language defines it. The tests run in the
   order of the clauses. Each sentence of this clause that says something is so of the call, of the process the call
   is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the
   statement speaks only of calls of which each is so, and says nothing of any other call. (`jwt/api_jwt.py` 12-22 and
   515-563; 12-22 and 513-561. `jwt/exceptions.py` 1-6, 9-12, 34-38, 71-73.)
1. The claim counts as missing when the key aud is not in the payload, or when it is there and its value is false
   by the interpreter's truth test, which among the scope's values is so for None, False, an int or a float equal
   to zero, the empty str, the empty list and the empty dict and for no other. (523, 529; 521, 527.)
2. When `audience` is None and the claim is missing, the call returns None, whatever `strict` is. (522-524; 520-522.)
3. When `audience` is None and the claim is not missing, `InvalidAudienceError` is raised with the message
   'Invalid audience', whatever kind the claim's value is and whatever `strict` is. (522-527; 520-525.)
4. Otherwise, when the claim is missing, `MissingRequiredClaimError` is raised with 'aud' as its `claim`, its text
   being `Token is missing the "aud" claim`, whatever the expected audience is, the empty str and the empty list
   included, and whatever `strict` is. (529-532; 527-530. `jwt/exceptions.py` 71-79.)
5. Otherwise, when `strict` is true and `audience` is not a str, which in the scope is a list,
   `InvalidAudienceError` is raised with the message 'Invalid audience (strict)', whatever kind the claim's value
   is. (538-541; 536-539.)
6. Otherwise, when `strict` is true and the claim's value is not a str, a list whose one item equals `audience`
   included, `InvalidAudienceError` is raised with the message 'Invalid claim format in token (strict)'. (534,
   538, 544-545; 532, 536, 542-543.)
7. Otherwise, when `strict` is true and `audience` is not equal to the claim's value, `InvalidAudienceError` is
   raised with the message `Audience doesn't match (strict)`. (534, 538, 547-548; 532, 536, 545-546.)
8. Otherwise, when `strict` is true, the call returns None, `audience` and the claim's value being equal str. (534,
   538, 547-550; 532, 536, 545-548.)
9. Otherwise, `strict` being false, when the claim's value is neither a str nor a list, `InvalidAudienceError` is
   raised with the message 'Invalid claim format in token'. (534, 538, 552-555; 532, 536, 550-553.)
10. Otherwise, a str value counting as the list of that one str, when an item of the claim's list is not a str,
    `InvalidAudienceError` is raised with clause 9's message, 'Invalid claim format in token', whether or not
    another item equals an expected audience. (534, 552-553, 556-557; 532, 550-551, 554-555.)
11. Otherwise, a str `audience` counting as the list of that one str, when no item of the expected list is equal to
    an item of the claim's list, which is so for every claim when the expected list is empty,
    `InvalidAudienceError` is raised with the message `Audience doesn't match`. (534, 552-553, 559-563; 532,
    550-551, 557-561.)
12. Otherwise the function ends and the call returns None, some expected audience being equal to an item of the
    claim's list. (534, 552-553, 559-560, 562-563; 532, 550-551, 557-558, 560-561.)

In CITATION.json the clause texts carry no code markup: the names and messages stand there as plain words, each
message in single quotes, and the text of clause 4 holds the two double quotes of the source's own message.

### Where the statement differs from the draft it was written from

The draft was read against the bytes of both sdists (`jwt/api_jwt.py` sha256
`a2af9f3593c8cf9133163cb0b5b08223281b8292d5db5665309bc23c212cac76` at 2.15.1, 595 lines, and
`d32eb431ad3aa00ed264b33ad1d380fa148114525d961cffb3d56918b8d9718f` at 2.13.0, 593 lines). Its control flow, its
order of tests and its line numbers agree with the source; the clause numbers 0 to 12 are kept, none is split and
none moved out. What changed:

- The draft named two messages and one text by a line, in four places ("the message line 545 gives", "the message
  line 555 gives", "the message line 557 gives, which is clause 9's message" and "the one line 79 of
  `jwt/exceptions.py` builds"): clauses 4, 6, 9 and 10 now quote them as the source lines give them: `Invalid claim
  format in token (strict)` (2.15.1 line 545; 2.13.0 line 543), `Invalid claim format in token` (lines 555 and 557;
  553 and 555), and `Token is missing the "{self.claim}" claim` with the claim name aud put in (`jwt/exceptions.py`
  line 79).
- Clause 0 named the base class by its line ("the class defined at line 9 of `jwt/exceptions.py`"): it is
  `InvalidTokenError`, so named.
- The draft's line references inside the clauses are moved to the citations.
- Clause 10 names clause 9's message by quoting it and names no line.
- The draft's sentence "Clause 0 sets the scope; the tests run in the order of the clauses." stood before the
  clauses. Its second half now ends clause 0 as the sentence "The tests run in the order of the clauses.", and its
  first half is not kept, since clause 0 is itself where the scope is set. That sentence is part of each row's
  `statement` in ROWS.json, and so of each row's `id`.
- The draft's sentence "A str is a Python `str`, read as the sequence of its code points." stood before the clauses.
  It now reads, inside clause 0, "A str is read as the sequence of its code points;" and is joined to the sentence
  on equal str: the words "a Python `str`," are dropped, clause 0 having already said that the payload is what the
  standard library's `json.loads` returns.
- In CITATION.json the claim's name aud stands in clauses 0 and 1 without the double quotes the draft put around
  it, and in clause 4 in single quotes; the messages that the draft gave in double quotes (clauses 3, 5, 7 and 11)
  stand in single quotes, as the paragraph before this section says.

No clause states something the source contradicts.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from jwt/api_jwt.py 12-22, 515-563 and jwt/exceptions.py 1-6, 9-12, 34-38, 71-73 of the pinned 2.15.1 archive; the lines given are that release's, and for each of them the node's citations give the like range of 2.13.0, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first half | "The statement speaks of a call _validate_aud(payload, audience, strict=strict) on an instance of the class PyJWT;" | condition, explicit | api_jwt.py 515-563 name the function |
| 1, second half | "the function reads nothing of the instance." | shown | api_jwt.py 515-563 |
| 2 | "The payload is the decoded claims mapping:" | condition, what the call is handed; that such a dict has str keys and values of those seven kinds is the standard library's own |  |
| 3, first part | "Only the member aud is read, and it is taken by its kind:" | shown, that only that member is read; that it is taken by its kind is a treatment, and the kinds named leave no payload out | api_jwt.py 515-563 |
| 3, second part | "audience is None, a str of class exactly str, or a list of class exactly list each of whose items is such a str." | condition, what the call is handed |  |
| 3, third part | "strict is True or False, and is False when the caller leaves it out." | condition, what the call is handed; the default is shown by api_jwt.py 515-563 |  |
| 4, first half | "A str is read as the sequence of its code points;" | definition |  |
| 4, second half | "two str are equal exactly when they are the same sequence of code points," | condition, the interpreter's own, as is membership of a str in a list |  |
| 5 | "InvalidAudienceError and MissingRequiredClaimError are the library's classes of those names," | shown | api_jwt.py 12-22; exceptions.py 1-6, 9-12, 34-38, 71-73 |
| 6, first part | "The statement has no parameter: of the library the function calls only those two classes," | shown | api_jwt.py 515-563 |
| 6, second part | "and what it uses of the interpreter (the identity test with None, the dict's membership test and subscript," | condition, the interpreter's own, as the language defines it |  |
| 7 | "The tests run in the order of the clauses." | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Kinds: `Item` (`text`, `other`), `Claim` (`absent`, `falsy`, `text`, `list`, `other`), `Expected` (`nothing`,
  `text`, `list`), `Outcome` (eight constructors), each deriving `Repr` and `DecidableEq`. A text is `List Nat`, its
  code points. `Claim.missing`, `Claim.items` and `Expected.items` are written as given.
- The Prop: `ValidatesAud audience claim strict : Outcome → Prop`, an inductive with eleven constructors, one per
  exit of the function, each carrying its own test and the passing of the earlier ones, its clause in its doc
  comment: `noneExpectedMissing` (2), `noneExpectedPresent` (3), `expectedMissing` (4), `strictNotText` (5),
  `strictClaimNotText` (6), `strictDiffer` (7), `strictEqual` (8), `claimNotTextNorList` (9), `itemNotText` (10),
  `noneAmong` (11), `someAmong` (12). Three give `passed`, two give `claimFormat`. It does not call
  `Claim.missing`, `Claim.items` or `Expected.items`: clause 1 is stated in its own words by `ClaimIsMissing` (the
  claim is `absent`, `falsy`, `text []` or `list []`), and the two readings as lists by the inductives
  `ClaimReadsAs` and `ExpectedReadsAs`. A text is in a list by `∈` and two texts are equal by `=`.
- The program: `validateAud`, written from lines 522-563 (2.13.0: 520-561) in their order: a match on the expected
  audience for `audience is None` with the claim's truth test inside it, then the missing claim, then
  `strictBranch` (the two `isinstance` tests and `!=`, by `bne` on the lists of code points) when the flag is
  true, else `listBranch` (`Claim.items`, the test that some item is `Item.other` by `List.any`, `Expected.items`,
  and the membership test by `List.all` over the expected texts of `!(vs.contains (Item.text a))`). Its arm for
  `Expected.items` giving `none` inside `listBranch` is not reached, since the program enters `listBranch` only
  with an expected audience that is not `nothing`; it returns `unexpectedClaim`, and no theorem relies on that
  choice.
- The join `validateAud_iff` is proved from `validateAud_sound` (the program's outcome satisfies the Prop) and
  `validateAud_unique` (every outcome the Prop allows is the program's), with helper lemmas tying each helper to
  its own-words form (`missing_iff_prop`, `claim_items_some`, `claim_items_none`, `claim_reads_items`,
  `expected_items_some`, `expected_reads_items`, `strictBranch_sound`, `listBranch_sound`).
- The entry point `validateAudRun` is `some` of the program on the same arguments. It takes the model's own
  kinds and a Bool and decodes nothing; so a case writes
  its arguments as constructor terms of those kinds. The step from a Python value to its kind is the map below,
  which no equation checks.
- Every definition of this file that the entry point reaches is non-recursive: each is built from matches, `if`,
  `bne` written `!=` on two lists of code points, `==` on an `Item` through its derived `DecidableEq`, `!`, and calls
  of core's `List.isEmpty`, `List.any`, `List.all` and `List.contains`, whose own definitions are core's and are not
  read here. `textInDomain`, `itemInDomain` and `inDomain` likewise.
  No `partial`, no `termination_by`, no `decreasing_by`.
- The file holds no double quote at all, as a character or elsewhere.

## Outcomes as the caller observes them (by exact class and message, never by subclass)

- `passed`: the call returns None (2.15.1 line 524, line 550 or the end of the function; 2.13.0 line 522, 548 or
  the end). The three exits cannot be told apart by the caller; a case names the clause it exercises.
- `missingClaim`: exactly `MissingRequiredClaimError` with `claim` equal to 'aud' (line 532; 530). The map reads the
  class and the field `claim`, since its `args` holds the claim's name and not its text; its `str` is
  `Token is missing the "aud" claim`.
- Each of the six others is exactly `InvalidAudienceError`, told apart by its message alone, which is `str` of the
  exception, the one argument it was built with:
  - `Invalid audience`: `unexpectedClaim` (line 527; 525).
  - `Invalid audience (strict)`: `strictExpectedKind` (541; 539).
  - `Invalid claim format in token (strict)`: `strictClaimFormat` (545; 543).
  - `Audience doesn't match (strict)`: `strictMismatch` (548; 546).
  - `Invalid claim format in token`: `claimFormat` (555 and 557; 553 and 555). The two lines raise one class with
    one message; only the traceback's line number differs, which is no part of the observed outcome.
  - `Audience doesn't match`: `mismatch` (563; 561).
- Any other exception, or one of these classes with another message, maps to no constructor and is a disagreement.

## From a Python value to an input kind

- The claim: the key absent is `Claim.absent`; None, False, an int or a float equal to zero and the empty dict are
  `Claim.falsy`; a str is `Claim.text` of its code points, the empty str being `Claim.text []`; a list is
  `Claim.list` of its items in order, each `Item.text` of its code points for a str and `Item.other` for any other
  value, the empty list being `Claim.list []`; True, a number that is not zero and a dict that is not empty are
  `Claim.other`.
- The code points are those of the Python value after parsing (`ord` of each item of the str), not those written in
  the JSON text: an escaped surrogate pair there is one code point of the value, and an escaped lone surrogate is
  one code point.
- `audience`: None is `Expected.nothing`, a str is `Expected.text`, a list of str is `Expected.list`.
- `strict`: True is `true`, False is `false`, and a call that leaves the argument out is `false` (the default is the
  signature's, lines 515-521; 513-519, and the model does not carry it).

## Values recomputed on the host

With CPython `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` and its standard library only (`json`,
`sys`), never PyJWT: `sys.maxunicode` is 1114111, the bound of `textInDomain`. The truth value after `json.loads` of
`null`, `false`, `0`, `0.0`, `-0.0`, the empty str, `[]` and `{}` is False; of `true`, `1`, `-1`, `5e-324`, `NaN`,
a one-letter str, a list of one empty str, a list of one null and a one-member dict it is True, as clause 1 and the
kind map say. `json.loads` of the escaped surrogate pair for U+1F600 gives one code point, 128512, and of the escaped
lone high surrogate `\ud800` one code point, 55296. The bounds 256 and 16 are the domain's choice and are not
recomputed. No table was transcribed by hand from a data file.

## Thresholds (rule 11)

In the model's input: the empty str against a str of one code point and the empty list against a list of one item,
as the claim's value under clause 1's truth test; the empty list of expected audiences against a list of one (clause
11). In the map from a Python value to a kind: a number equal to zero (int 0, float 0.0, float -0.0) against the
nearest that is not (int 1, int -1, float 5e-324); the empty dict against a dict of one member. The domain's
conjuncts that bound a size or a value are four: a text's length (256), a text's code point (1114111), the
expected list's length (16) and the claim list's length (16).

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

With `variable (audience : Expected) (claim : Claim) (strict : Bool)`:

```lean
theorem validateAud_iff (o : Outcome) :
    validateAud audience claim strict = o ↔ ValidatesAud audience claim strict o

theorem validateAudRun_sound (o : Outcome) (h : validateAudRun audience claim strict = some o) :
    validateAud audience claim strict = o

theorem missing_kinds :
    claim.missing = true ↔
    claim = Claim.absent ∨ claim = Claim.falsy ∨ claim = Claim.text [] ∨ claim = Claim.list []

theorem passes_iff :
    validateAud audience claim false = Outcome.passed ↔
    (audience = Expected.nothing ∧ claim.missing = true) ∨
    (claim.missing = false ∧ ∃ wanted values, audience.items = some wanted ∧ claim.items = some values ∧
      (∀ i, i ∈ values → i ≠ Item.other) ∧ ∃ a, a ∈ wanted ∧ Item.text a ∈ values)

theorem passes_strict_iff :
    validateAud audience claim true = Outcome.passed ↔
    (audience = Expected.nothing ∧ claim.missing = true) ∨
    (∃ s, s ≠ [] ∧ audience = Expected.text s ∧ claim = Claim.text s)

theorem missing_iff :
    validateAud audience claim strict = Outcome.missingClaim ↔
    audience ≠ Expected.nothing ∧ claim.missing = true

theorem unexpected_iff :
    validateAud audience claim strict = Outcome.unexpectedClaim ↔
    audience = Expected.nothing ∧ claim.missing = false

theorem strict_refuses_list :
    (∀ xs, validateAud (Expected.list xs) claim true ≠ Outcome.passed) ∧
    (∀ i l, validateAud audience (Claim.list (i :: l)) true ≠ Outcome.passed)

theorem empty_expected_never_passes :
    validateAud (Expected.list []) claim strict ≠ Outcome.passed
```

Helpers proved on the way, each over all its inputs: `missing_iff_prop`, `missing_false_of`, `not_missing_of`,
`claim_items_some`, `claim_items_none`, `claim_reads_items`, `expected_items_some`, `expected_reads_items`,
`strictBranch_sound`, `listBranch_sound`, `validateAud_sound`, `validateAud_unique`.

No parameter. The function calls no function that the model does not state, so there is no `Params`, no `Asks`,
no program over absent answers, and the citation's `theorems` has no `asked`, `asked_sound` or `asked_total`
member. The entry point is never `none`, and a case has no table and no row.

The join carries no hypothesis on the input, so `inDomain` has no theorem of its own. No open goal: every named
theorem, the stretch one included, is proved.

## Not established

Each is an item of CITATION.json's `not_established`, in the same order.

- Not established: an `audience` that is not None, a str or a list of str: another iterable (a tuple, a set, a
  dict, bytes, or a generator, which one call uses up), a list holding an item that is not a str, an instance of a
  subclass of str or of list with methods of its own, or a value that cannot be iterated, for which the membership
  test (`jwt/api_jwt.py` line 562 at 2.15.1, line 560 at 2.13.0) raises the interpreter's `TypeError` when `strict`
  is false and every earlier test has passed; the model's input holds None, one text or a list of texts. Work that
  would establish it: an input kind for each, with the interpreter's iteration and membership stated, and cases.
- Not established: the `TypeError` that `_validate_claims` raises for an `audience` that is not None, a str or an
  iterable (`jwt/api_jwt.py` lines 396-397 at 2.15.1, 394-395 at 2.13.0): it is raised before this function is
  called and is outside it. Work that would establish it: a model of `_validate_claims` of the class `PyJWT` at
  these releases.
- Not established: a payload that is not a dict from `json.loads` called with the document and no other argument:
  a mapping of another class, whose membership test and subscript are its own, or a dict holding a value of a class
  that parser does not return, whose truth test, equality and class are its own. Work that would establish it: a
  scope clause and cases for such a payload.
- Not established: a `strict` that is not a bool: the function reads it by its truth value, and `_validate_claims`
  hands it whatever the options hold; the model's input holds a Bool. Work that would establish it: an input kind
  for it with the truth test of each kind stated, and cases.
- Not established: which value a claim of the false kind, of the other kind, or an item that is not a str is: the
  model keeps one kind for None, False, a zero number and the empty dict, one for True, a number that is not zero
  and a dict that is not empty, and one for every item that is not a str, because the cited lines tell none of them
  apart. Work that would establish it: each value as an input kind of its own, and cases.
- Not established: the interpreter's own rules, which the clauses state and no cited line carries: that the
  identity test with None, the dict's membership test and subscript, the truth test with `not` and `or` (which
  reads its second operand only when the first is false), `isinstance`, `any`, `all` (which is true of no items),
  the generator expression over the items of a list, the list built of one item, the `!=` comparison of two str
  and the membership test of a str in a list do on the scope's kinds what clauses 0 to 12 say; the cited lines
  carry the operators and the calls, the statement gives their meaning as the language defines it, and only the
  cases test it. Work that would establish it: a cited reading of the pinned interpreter's source for each, or a
  drawn case set.
- Not established: the library under an interpreter other than the one a conformance run names: the package
  declares Python 3.9 and later (`pyproject.toml` line 64 at 2.15.1, line 63 at 2.13.0), the cases run on one
  release of CPython, and below Python 3.11, with the `cryptography` distribution absent, the handler at
  `jwt/algorithms.py` lines 112-115 at 2.15.1 (110-113 at 2.13.0) imports the `typing_extensions` distribution, so
  the import is then not of the standard library alone. Work that would establish it: the case list run on each
  interpreter release claimed.
- Not established: a process in which a name the function reads at each use was bound to another object: the
  module's `InvalidAudienceError` or `MissingRequiredClaimError`, or `isinstance`, `any`, `all`, `str` or `list`,
  which the module binds nowhere and so reads from the builtins; or an instance of a subclass of `PyJWT` that
  replaces the method. Work that would establish it: a scope clause and cases.
- Not established: when the function is called: `_validate_claims` calls it only when the options' `verify_aud`
  member is true by the truth test, with `strict` read from the options' `strict_aud` member, and only after its
  own earlier tests have passed (`jwt/api_jwt.py` lines 415-418 at 2.15.1, 413-416 at 2.13.0); one of those is the
  required-claims check (line 399 with 426-433 at 2.15.1, line 397 with 424-431 at 2.13.0), which raises the same
  class with the same `claim` when the options' `require` member names "aud" and the payload's `get` gives None for
  it, so through `decode` a `MissingRequiredClaimError` for "aud" is not always clause 4's and does not show that an
  audience was expected; `decode` and `decode_complete` reach this function through that one call; this statement
  says nothing of them. Work that would establish it: a model of `_validate_claims` and of `decode_complete` of the
  class `PyJWT` at these releases.
- Not established: the other claim tests and the signature test: the function reads no member of the payload but
  "aud". Work that would establish it: a model of each at these releases.
- Not established: what the call leaves behind: the cited lines assign only to the function's own names, the lists
  of clauses 10 and 11 being new lists, so the payload and `audience` are as they were, but no clause says so, the
  outcome records only the return or the raise, and no case reads the two objects after the call. Work that would
  establish it: a clause for it, a field for it in the observed outcome, and cases.
- Not established: that each case's kinds are the ones the map in the node's notes gives for its Python values:
  the entry point takes the kinds, so the step from a parsed value to its kind is taken outside the kernel and no
  equation checks it. Work that would establish it: an entry point over plain data that decodes a parsed JSON value, or a reader
  program that derives each case's kinds from its JSON text.
- Not established: that a conformance run of this node calls `_validate_aud` itself, on an instance `PyJWT()`,
  with a payload each case builds: the function is not public, a public call reaches it only through
  `decode_complete` and `_validate_claims` of the class `PyJWT`, whose own steps such a run does not take, and what
  they hand it is not exercised; the node has no parameter, so such a run records no answer of an outside function
  and no case has a table. Work that would establish it: a model of `_validate_claims` and of `decode_complete` of
  the class `PyJWT` at these releases, and cases through `decode`.
- Not established: a text of more than 256 code points, as a str or as a list's item on either side: the theorems
  hold at every length, and the bound is where agreement with the library is claimed; the cited lines test no
  length, and the one threshold a text's length has in them is that of clause 1's truth test, between no code point
  and one, far inside the bound. Work that would establish it: a run and a kernel replay with longer texts.
- Not established: a list of more than 16 items, as the expected audiences or as the claim: the theorems hold at
  every length, and the bound is where agreement with the library is claimed; the cited lines test no length, and
  the thresholds a list's length has in them are those of clause 1's truth test and of clause 11's empty list of
  expected audiences, each between no item and one, far inside the bound. Work that would establish it: a run and a
  kernel replay with longer lists.
- Not established: a text holding a number above 1114111: it is the code point of no Python str, so no call can be
  given it, and the conjunct keeps such a list of naturals outside the claim. Work that would establish it: none in
  a model, since no str holds such a code point; a type of code points up to 1114111 would remove the conjunct.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

The conformance fields of CITATION.json are empty and `validated_releases` is empty: the case list and the run's
record are later commits.
