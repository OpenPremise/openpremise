# M-GOOGLE-AUTH-JWT-WINDOW: google-auth's time window on a decoded payload

File: `grammar/GoogleAuthJwtWindow.lean` (module `grammar.GoogleAuthJwtWindow`, namespace
`Assure.GoogleAuthJwtWindow`, no imports: core only). Library and release: `CITATION.json` (PyPI `google-auth`
2.62.0, its sdist `google_auth-2.62.0.tar.gz`; the cited files are `google_auth-2.62.0/google/auth/jwt.py` and
`google_auth-2.62.0/google/auth/exceptions.py`). Proposed row: `ROWS.json`.

Surface: the time window of `google.auth.jwt.decode`, that is, when the module-private function
`_verify_iat_and_exp(payload, clock_skew_in_seconds=0)` of `google/auth/jwt.py`, which `decode` calls on the
decoded payload, returns and what it raises otherwise. The function is private to its module: the statement is of
this release's text and of a direct call.

## The statement

Line numbers are of `google/auth/jwt.py` (sha256 `6af19826ff615c8fff17f2351763ba067c2d9d8d032cb0d865c5455131638f2f`,
913 lines) unless `exceptions.py` (sha256 `f2811e07fd548ab248c81a209504690858c239cc5c4da2ebe84a41aebc63784b`, 108
lines) is named. The clause texts are those of `CITATION.json`; the lines are its citations.

0. The statement speaks of a call `_verify_iat_and_exp(payload, clock_skew_in_seconds)` in the module as imported.
   The decoded payload is a dict as the standard library's JSON parser returns one for an object, so its keys are str
   and each value is a dict, a list, a str, an int, a float, a bool or None. Only the members "iat" and "exp" are
   read, and each is taken by its kind: absent; an int that is not a bool; a bool; or a value that is not a number,
   which is a str, None, a list or a dict. `clock_skew_in_seconds` is of class exactly `int`, so it is no bool, and
   is 0 when the caller leaves it out. The clock's one reading, an int of whole seconds, is taken as given. A float
   claim is outside the statement, and so is a call in which the reading, the issued-at claim, or the expiry claim
   plus the skew, is an int of more digits than the interpreter's limit for writing an int as decimal text.
   `MalformedError` and `InvalidValue` are the library's classes of those names, each a subclass of `ValueError` and
   of `DefaultCredentialsError`, itself a subclass of `GoogleAuthError`, whose constructor passes its positional
   arguments on unchanged, so the text of each exception is its message; the `TypeError` of clauses 5 and 7 is the
   interpreter's own and is a subclass of none of them. Clause 1 comes first; clauses 2, 3 and 5 to 9 stand in the
   order the call runs its tests, and each of them speaks only of a call in which the reading returned and that no
   earlier one of them has ended; clause 4 says how the arithmetic of clauses 6 and 8 counts a claim. Each sentence
   of this clause that says something is so of the call, of the process the call is made in, or of an answer the call
   is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of
   which each is so, and says nothing of any other call. (191-191; exceptions.py 18-28, 44-45, 79-80, 91-92.)
1. The first action is one reading of the clock, `_helpers.datetime_to_secs(_helpers.utcnow())`, a call that passes
   `utcnow` no argument, taken before either claim is looked at and used unchanged by both comparisons. (204-204,
   218-218, 230-230.)
2. When the key "iat" is not in the decoded payload, `MalformedError` is raised with the message
   `Token does not contain required claim {}` formatted with that key, that is
   `Token does not contain required claim iat`, whatever the expiry claim, the skew and the reading are. (207-211;
   exceptions.py 79-80.)
3. Otherwise, when the key "exp" is not in the decoded payload, `MalformedError` is raised with the message
   `Token does not contain required claim {}` formatted with that key, that is
   `Token does not contain required claim exp`, whatever kind the issued-at claim is. (207-211; exceptions.py 79-80.)
4. In the subtraction of clause 6 and the addition of clause 8, an int claim counts as itself and a bool claim counts
   as 1 for True and 0 for False, which is how the interpreter's `-` and `+` read a bool beside an int, so the
   difference and the sum are ints and the two comparisons read those. (217-218, 229-230.)
5. With both keys present, when the issued-at claim is not a number, the subtraction `iat - clock_skew_in_seconds`
   raises `TypeError`, and that exception leaves the function before the expiry claim is read. (214-217.)
6. Otherwise, when `now < iat - clock_skew_in_seconds`, the reading being strictly less than the issued-at claim
   minus the skew, `InvalidValue` is raised with the message
   `Token used too early, {} < {}. Check that your computer's clock is set correctly.` formatted with the reading and
   then the claim as given, not the claim minus the skew; a reading equal to that difference passes. (217-223;
   exceptions.py 91-92.)
7. Otherwise, when the expiry claim is not a number, the addition `exp + clock_skew_in_seconds` raises `TypeError`,
   and that exception leaves the function. (226-229.)
8. Otherwise, when `exp + clock_skew_in_seconds < now`, the expiry claim plus the skew being strictly less than the
   reading, `InvalidValue` is raised with the message `Token expired, {} < {}` formatted with that sum and then the
   reading; a reading equal to the sum passes. (229-231; exceptions.py 91-92.)
9. Otherwise the function ends and returns None. (230-231.)

### Where the statement differs from the draft

The draft agreed with the bytes on every behaviour; nothing in the behaviour was corrected. The changes are of
wording only:

- Clauses 2, 3, 6 and 8: "the message built at line N" is replaced by the message's format string quoted exactly as
  its source line gives it (lines 210, 220, 231), with the values it is formatted with, in order.
- Clause 0: the class at `exceptions.py` line 44 is named, `DefaultCredentialsError`, between the two raised classes
  and `GoogleAuthError` (lines 79 and 91 name it as their first base); the draft named only the outer class. "Passes
  the message on unchanged" is written as "passes its positional arguments on unchanged", which is what line 22 does.
- Every line number is moved out of the clause texts into the citations; no clause text names a line, file or
  release.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from google/auth/jwt.py 191-191, 204-204, 207-211, 214-223 and 226-231 and google/auth/exceptions.py 18-28, 44-45, 79-80 and 91-92 of the pinned 2.62.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `_verify_iat_and_exp(payload, clock_skew_in_seconds)` in the module as imported." | condition, explicit, the module as imported included | jwt.py 191-191 is the function's head |
| 2 | "The decoded payload is a dict as the standard library's JSON parser returns one for an object," | condition, what the call is handed |  |
| 3, first part | "Only the members "iat" and "exp" are read," | shown, for the lines the node cites of the function | jwt.py 207-211, 214-217, 226-229 |
| 3, last part | "and each is taken by its kind: absent; an int that is not a bool; a bool;" | treatment |  |
| 4 | "`clock_skew_in_seconds` is of class exactly `int`, so it is no bool," | condition, what the call is handed; that it is 0 when the caller leaves it out is shown by jwt.py 191-191 |  |
| 5 | "The clock's one reading, an int of whole seconds, is taken as given." | treatment, that the call reads the clock once is shown by jwt.py 204-204 |  |
| 6 | "A float claim is outside the statement," | condition, explicit |  |
| 7, first part | "`MalformedError` and `InvalidValue` are the library's classes of those names," | condition, the process: that the names the lines raise at jwt.py 209-209, 219-219 and 231-231 are bound to the classes that exceptions.py 79-80 and 91-92 define |  |
| 7, second part | "each a subclass of `ValueError` and of `DefaultCredentialsError`, itself a subclass of `GoogleAuthError`," | shown | exceptions.py 18-28, 44-45, 79-80, 91-92 |
| 7, third part | "so the text of each exception is its message;" | condition, the interpreter's own: what `Exception` makes of the one argument handed on at exceptions.py 21-22 |  |
| 7, last part | "the `TypeError` of clauses 5 and 7 is the interpreter's own and is a subclass of none of them." | condition, the interpreter's own: it is raised by the interpreter at the arithmetic of jwt.py 217-217 and 229-229, by no name of the module |  |
| 8, first part | "Clause 1 comes first; clauses 2, 3 and 5 to 9 stand in the order the call runs its tests," | treatment |  |
| 8, second part | "and each of them speaks only of a call in which the reading returned and that no earlier one of them has ended;" | condition, explicit: the reading returned |  |
| 8, last part | "clause 4 says how the arithmetic of clauses 6 and 8 counts a claim." | treatment |  |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Num`, `Claim`, `Key`, `Params`, `Asks`, `Outcome`: the types. A claim is taken by its
  Python kind; an int claim, the skew, the reading and every sum and difference of them are `Int`.
- `Num.val`: clause 4 as a function, read by the program.
- `verifyIatAndExp`: the program, written from lines 204-231 in their order. `firstAbsent` is the loop of lines
  207-211 over the keys in the order iat, exp (`claimAt` gives the member the membership test reads); then the
  issued-at claim's kind and the subtraction (`earliest`, line 217), the first comparison (line 218); then the expiry
  claim's kind and the addition (`latest`, line 229), the second comparison (line 230); then the return.
- `Reads`: clause 4 in its own words, a relation with three constructors, for the Prop.
- `VerifiesIatAndExp`: the Prop, an inductive relation on outcomes with one constructor per exit (`iatMissing`,
  `expMissing`, `iatNotNumber`, `tooEarly`, `expNotNumber`, `expired`, `returned`), each carrying its own test and
  the passing of every earlier test, in the statement's order; clause 1's one reading is the same `P.now` in every
  constructor that holds a comparison (`tooEarly`, `expNotNumber`, `expired`, `returned`), with clause 1's number
  beside it in `tooEarly`, `expired` and `returned`.
- `verifyIatAndExpAsked`: the program over a reading that may be absent, one match on `Q.now`, read first.
- `ask`: the table lookup. This node has no table: its one parameter is asked one
  question, which has no key, so the entry point takes the answer as an option in place of a table, `some n` being
  the one recorded row and `none` that row removed. Nothing in this node calls `ask`.
- `verifyIatAndExpRun`: the entry point. Its arguments are the model's tagged kinds (`Claim`, holding `Num`), an
  `Int` skew and `Option Int` for the reading. They are not plain data (lists of naturals, naturals, booleans,
  options, pairs): the entry point decodes nothing and takes the tagged kinds and integers directly.
- `inDomain` and `readingInRange`: below.

Every definition the entry point reaches (`verifyIatAndExpAsked`, `verifyIatAndExp`, `firstAbsent`, `claimAt`,
`Num.val`) is by structural recursion or by no recursion at all.

### The parameter

The one parameter is the clock's reading, `Params.now`, the value line 204 computes. The two helpers that compute it
and the standard-library calls they make are inside it (Not established, first item).

- Its type and form. The reading is an int of whole seconds, the model's `Int`, which the two helpers make from the
  aware `datetime.datetime` in UTC that line 122 of `google/auth/_helpers.py` asks the clock for; a stand-in for the
  clock answers in that type and form, and a case on the real clock shows it.
- Its count. The function reads the clock once in a call, at line 204, and the model takes that one reading, so a
  case records one reading and no answer is given by occurrence.
- Its bound. `readingInRange` holds a recorded reading between minus and plus 2 to the 63, the bound the claims and
  the skew have, which lies far inside the limit clause 0 names; the kernel evaluates it on each case's recorded
  reading, and a case whose reading fails it is outside the environment in which agreement is claimed and is no
  agreement; the join and every named theorem hold for every integer reading and carry no hypothesis on it, so no
  theorem names `readingInRange` and it has no theorem of its own to prove.
- Set or observed. In every case but those on the real clock a run sets the reading, and the Not established item on
  the stand-in says that it is set and not observed; the count of such cases is the run's to record.

## Outcomes as the caller of the real function observes them

By exact class and message, never by subclass:

- `Outcome.missing Key.iat` / `Outcome.missing Key.exp`: exactly `MalformedError` with the message
  `Token does not contain required claim iat` / `Token does not contain required claim exp` (line 210).
- `Outcome.tooEarly now iat`: exactly `InvalidValue` with the message of lines 220-222,
  `Token used too early, <now> < <iat>. Check that your computer's clock is set correctly.`; the fields are the
  message's two values in its order: the reading as an int in decimal, then the claim as given (a `Num.int n` in
  decimal, a `Num.bool b` as the interpreter writes it, True or False).
- `Outcome.expired latest now`: exactly `InvalidValue` with the message of line 231, `Token expired, <latest> <
  <now>`; the fields are the sum `exp + clock_skew_in_seconds` and then the reading, each an int in decimal. The two
  `InvalidValue` outcomes are told apart by the message form.
- `Outcome.arithmeticRaised Key.iat` / `Outcome.arithmeticRaised Key.exp`: exactly `TypeError`, raised at line 217
  (the subtraction on the issued-at claim) / at line 229 (the addition on the expiry claim), told apart by the line
  the exception was raised at, which the run records.
- `Outcome.returned`: the call returned None.

From a call to the entry point's arguments, by exact type and never by `isinstance` (under which a bool is an int):
a key not in the payload is `Claim.absent`; a value whose type is exactly `int` is `Claim.num (Num.int n)`; exactly
`bool`, `Claim.num (Num.bool b)`; a str, None, a list or a dict, `Claim.other`; the skew is the integer passed as
`clock_skew_in_seconds`, and 0 where the call leaves it out (the default is the signature's, line 191, and the model
does not carry it); the last argument is `some` of the recorded reading.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

With `variable (P : Params) (Q : Asks) (iat exp : Claim) (skew : Int)`, in the namespace
`Assure.GoogleAuthJwtWindow`. All closed; none is left open.

```lean
theorem reads_iff (v : Num) (n : Int) : Reads v n ↔ n = v.val

theorem verifyIatAndExp_iff (o : Outcome) :
    verifyIatAndExp P iat exp skew = o ↔ VerifiesIatAndExp P iat exp skew o

theorem verifyIatAndExpAsked_sound (o : Outcome) (h : verifyIatAndExpAsked Q iat exp skew = some o)
    (hA : Agrees Q P) : verifyIatAndExp P iat exp skew = o

theorem verifyIatAndExpAsked_total :
    verifyIatAndExpAsked P.asks iat exp skew = some (verifyIatAndExp P iat exp skew)

theorem verifyIatAndExpRun_sound (now : Option Int) (o : Outcome)
    (h : verifyIatAndExpRun iat exp skew now = some o) (hC : Covers now P) :
    verifyIatAndExp P iat exp skew = o

theorem verifyIatAndExpRun_none : verifyIatAndExpRun iat exp skew none = none

theorem returns_iff :
    verifyIatAndExp P iat exp skew = Outcome.returned ↔
    ∃ i e, iat = Claim.num i ∧ exp = Claim.num e ∧ i.val - skew ≤ P.now ∧ P.now ≤ e.val + skew

theorem missing_iff (k : Key) :
    verifyIatAndExp P iat exp skew = Outcome.missing k ↔
    (k = Key.iat ∧ iat = Claim.absent) ∨ (k = Key.exp ∧ iat ≠ Claim.absent ∧ exp = Claim.absent)

theorem widen_skew (d : Int) (hd : 0 ≤ d) (h : verifyIatAndExp P iat exp skew = Outcome.returned) :
    verifyIatAndExp P iat exp (skew + d) = Outcome.returned

theorem arithmeticRaised_iff (k : Key) :
    verifyIatAndExp P iat exp skew = Outcome.arithmeticRaised k ↔
    (k = Key.iat ∧ iat = Claim.other ∧ exp ≠ Claim.absent) ∨
    (k = Key.exp ∧ exp = Claim.other ∧ ∃ i, iat = Claim.num i ∧ i.val - skew ≤ P.now)
```

What they say. The join holds for every reading, both claims of every kind and every integer skew, with no
hypothesis. `verifyIatAndExpRun_none`: with no reading there is no outcome on any input, a missing claim included,
which is clause 1's order on the entry point. `returns_iff`: the call returns exactly when both claims are numbers
and iat − skew ≤ now ≤ exp + skew, a bool claim counting as 1 or 0. `missing_iff`: a missing claim is refused
whatever the reading, the skew and the other claim's kind are, the issued-at claim before the expiry claim.
`widen_skew`: adding a non-negative amount to the skew never turns a return into a refusal. `arithmeticRaised_iff`
(the stretch): exactly when `TypeError` leaves the function, and for which claim. `reads_iff` is a helper: the
Prop's `Reads` and the program's `Num.val` agree.

Pointers: `theorems` in `CITATION.json` names the Prop, the function, the join, the domain, the asked program, its
soundness and totality, the entry point and its soundness. The other names are those listed above:
`verifyIatAndExpRun_none`, `returns_iff`, `missing_iff`, `widen_skew`, `arithmeticRaised_iff`, and the helper
`reads_iff`. `readingInRange` is the second named predicate, over the recorded reading;
no theorem names it.

## The domain

`inDomain iat exp skew` (rule 11), read from the input alone: an int claim, issued-at or expiry, and the skew each
lie between minus and plus 2 to the 63 inclusive; an absent claim, a bool claim and a claim that is not a number are
not bounded. Four conjuncts, one for each claim and two for the skew; each of the three inputs has its Not
established item below. The join carries no hypothesis on the input, so the domain has no theorem of its own.
`readingInRange now` bounds the recorded reading by the same constant; the reading is an observation, not an input,
and `inDomain` does not read it. The thresholds of the surface are two: the reading against the issued-at claim
minus the skew (clause 6, a reading equal to the difference passes) and the expiry claim plus the skew against the
reading (clause 8, a reading equal to the sum passes).

The constant 9223372036854775808 (2 to the 63) was recomputed as `2**63` with the host's interpreter, `Python 3.14.8
(main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, standard library only; the same interpreter gave
`sys.get_int_max_str_digits()` as 4300, the default limit named in clause 0 and in the last bounded item. No value
in the Lean file or here is copied from the package's tests. No table is transcribed by hand from a data file.

## Not established

The items of `CITATION.json`'s `not_established`, in order.

- Not established: the clock: that `utcnow` and `datetime_to_secs` return, and that what they return is the
  system's UTC time as an int of whole seconds; neither helper's body nor the standard-library calls below it is
  modelled (`google/auth/_helpers.py`, sha256 `b1561f80c75cfc5e5887704ba3a0ee818e1046b48b254bc1b9d500c0ca3e0ce4`,
  535 lines: `utcnow` at 111-124, with `datetime.datetime.now` and `replace` at 122-123; `datetime_to_secs` at
  147-156, with `utctimetuple` and `calendar.timegm` at 156; read by `jwt.py` line 204). Work that would establish
  it: a model of the standard library's count of whole seconds from a UTC time tuple would establish the conversion;
  the instant is the host's, and a run can only record it.
- Not established: a float claim: the time claims the model counts as numbers are integers (an int, or a bool
  counted as 1 or 0), and a claim that is a float is outside the model. Work that would establish it: an input kind
  for a float, and cases.
- Not established: a `clock_skew_in_seconds` whose class is not exactly `int` (a bool, another subclass of int, a
  float or an object of another class): the model's input holds an integer, and what the subtraction, the addition
  and the two comparisons do with another class is not stated. Work that would establish it: an input kind for it
  with the interpreter's arithmetic stated, and cases.
- Not established: a claim's own kind among the four that are not numbers, and the text of the `TypeError` of
  clauses 5 and 7, which the interpreter builds from the operands' types: the model keeps one kind for a str, None, a
  list and a dict and carries which claim raised. Work that would establish it: the four kinds as input kinds, with
  the interpreter's text for each as data.
- Not established: a payload that is not a dict from the standard JSON parser: a mapping of another class, whose
  membership test and subscript are its own, or a dict holding a value of a class that parser does not return. The
  kind of payload clause 0 speaks of is the one the call at `jwt.py` line 305 hands the function, as `jwt.py` lines
  121-130 (the standard JSON parser on one part of the signed value), 159 and 166-169 (the middle part parsed, and
  refused unless it is a mapping), and 260 and 305 (`decode` passing it on) show; no clause is written from them or
  cites them. Work that would establish it: a scope clause and cases for such a payload.
- Not established: a process in which `_helpers.utcnow`, `_helpers.datetime_to_secs` or the module's `exceptions`
  was replaced after import: the function reads each by name at every call. Work that would establish it: a scope
  clause and cases.
- Not established: when the function is called. `decode` calls it at `jwt.py` line 305 only when its `verify`
  argument counts as true and after its signature test passed. The oauth2 package holds two wrappers named
  `verify_token`: the synchronous one in `google/oauth2/id_token.py` (sha256
  `6bebf75ce4c21199aae8d46085cfef20bdac008ba107bf1bcdadc25294e04e3e`, 422 lines: definition at line 107, the fetch
  of its certificates at line 135, two branches at lines 137-173) and the asynchronous one in
  `google/oauth2/_id_token_async.py` (sha256 `8cae2c594176d938d46317f28528add6af1e41e52fae9328b03be957dd8dbe6e`, 304
  lines: definition at line 97, the fetch at line 121, the call of `decode` at lines 123-128). Each fetches its
  certificates before any call of `decode`, so a call whose fetch raises never reaches the function; where the fetch
  returns, the synchronous one reaches `decode` on one of its two branches only, handing the time claims on the other
  to another distribution (the `jwt` module of PyJWT) with no skew, and the asynchronous one has no such branch and
  calls `decode` next; this statement says nothing of any of them. No clause is written from these lines or cites
  them. Work that would establish it: a model of `decode` and of each wrapper at this release.
- Not established: `decode`'s signature test and its audience test, and every claim other than the two: the function
  reads no other member. Work that would establish it: a model of `decode` at this release.
- Not established: the interpreter's own rules, which clauses 0 and 2 to 8 state or lean on and no cited line
  carries: that `in` and the subscript find a str key of a dict, that `-` and `+` read an int and a bool as clause 4
  says, exactly at every size, and raise `TypeError` for a str, None, a list and a dict beside an int, that `<`
  between two ints is the integers' strict order, that `format` writes a str as itself, an int in decimal and a bool
  as True or False, that the text of an exception built from one argument is that argument's text, and the limit on
  an int's decimal text; the cited lines carry the operators and the calls, their meaning is the interpreter's at the
  release the run names, and the library's own metadata allows Python 3.10 and later (`setup.py` line 114). Work
  that would establish it: a cited reading of that interpreter's source for these types, or a model of them; for
  another interpreter release, the run repeated on it.
- Not established: that a reading a run sets is the reading the library takes: a run can fix the instant only by
  putting a stand-in in the place of the name `datetime` that `utcnow` reads, so in every case but those it runs on
  the real clock the reading is set and not observed, and the reading it records is the one the two helpers give
  under that stand-in in calls of its own, which is the library's only if the library reads the clock there; a
  refusal under clause 6 or clause 8 shows the reading the library took in its message, and no other outcome shows
  it. Work that would establish it: recording from the interpreter's own call events.
- Not established: an issued-at int claim below minus 2 to the 63 or above 2 to the 63: the theorems hold for every
  integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed
  64-bit integer holds and keeps the claim the message of clause 6 writes far inside the interpreter's limit for
  writing an int as text. Work that would establish it: a run and a kernel replay with larger integers.
- Not established: an expiry int claim below minus 2 to the 63 or above 2 to the 63: the theorems hold for every
  integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed
  64-bit integer holds and, with the skew's bound, keeps the sum the message of clause 8 writes far inside the
  interpreter's limit for writing an int as text. Work that would establish it: a run and a kernel replay with larger
  integers.
- Not established: a clock skew below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer,
  and the bound is where agreement with the library is claimed; it is the bound the two claims have, so a skew of
  minus any claim inside the domain is inside it too, and with the expiry claim's bound it keeps the sum the message
  of clause 8 writes far inside the interpreter's limit for writing an int as text. Work that would establish it: a
  run and a kernel replay with larger integers.
- Not established: a reading below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and
  the bound is where agreement with the library is claimed; `readingInRange` holds it over the recorded reading, and
  no conjunct of `inDomain` does, since the reading is an observation and no input; it takes in every count of
  seconds a signed 64-bit integer holds and keeps the reading the messages of clauses 6 and 8 write far inside the
  interpreter's limit for writing an int as text; a reading on the bound cannot be had from the two helpers as
  imported, which make it from a `datetime.datetime`, whose years run from 1 to 9999 (the standard library's
  `datetime.MINYEAR` and `datetime.MAXYEAR`). Work that would establish it: a model of the two helpers and the
  standard-library calls below them, which gives the range of the reading; or a run in which the reading is given
  some other way, and a kernel replay with larger readings.
- Not established: a reading, an issued-at int claim, or a sum of the expiry claim and the skew, of more decimal
  digits than the interpreter's limit for writing an int as text (4300 digits by default): where clause 6 or clause 8
  would refuse with a message that writes such an int (the reading in both messages, the issued-at claim in clause
  6's, the sum in clause 8's), building the message raises `ValueError` and the library's own exception is never
  raised, and the model has no outcome for it; the standard JSON parser under the same limit returns no int of more
  digits, so for a payload it parsed only the sum or the reading can pass the limit, and no input inside `inDomain`
  and no reading inside `readingInRange` comes near it. Work that would establish it: an outcome for the message's
  construction with the limit as a parameter, and cases beyond the limit.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

## Conformance

Not run. Every conformance field of `CITATION.json` is empty and `validated_releases` is empty; the case list and
the run's record are later commits.
