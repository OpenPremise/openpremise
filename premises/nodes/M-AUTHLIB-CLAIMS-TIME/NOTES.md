# M-AUTHLIB-CLAIMS-TIME: a Lean model of the three time checks of Authlib's `JWTClaims.validate`

File: `grammar/AuthlibClaimsTime.lean` (module `grammar.AuthlibClaimsTime`, namespace `Assure.AuthlibClaimsTime`, no
imports: core only). Library and release: `CITATION.json` (PyPI `Authlib` 1.9.1, its sdist; every cited file is
named below the sdist's one top directory `authlib-1.9.1/`). Proposed row: `ROWS.json`.

Surface: the three time checks, expiry, not-before and issued-at, that `JWTClaims.validate` of the module
`authlib.jose.rfc7519.claims` makes on the payload's claims: the default for `now`, the order of `validate_exp`,
`validate_nbf` and `validate_iat`, the helper `_validate_numeric_time`, and the three comparisons with the leeway.
The class is the one defined in `authlib/jose/rfc7519/claims.py`; the class of the same name in
`authlib/oauth2/claims.py` runs none of these lines and is not modelled (Not established, below). Importing the
`authlib.jose` module emits the library's warning that it is deprecated (`authlib/jose/__init__.py` lines 34-36).

## The statement

Clause 0 sets the scope; the tests run in the order of the clauses. Lines are those of
`authlib-1.9.1/authlib/jose/rfc7519/claims.py` (sha256 `9d797c8843489e1dd70394252f79b52ec0904164f944b39544556158aea91f00`)
unless another file is named; `errors.py` is `authlib-1.9.1/authlib/jose/errors.py` (sha256
`34adec01ec302d367a79a352e1055ca6775fde82f60b24abc2c17dc624d60eab`) and `common/errors.py` is
`authlib-1.9.1/authlib/common/errors.py` (sha256 `2f8fc20c243b334f25ae7335ed0256acb5e821ea9ab73453e967059e8e052ad1`).
The clause texts are exactly those of `CITATION.json`; the parenthesis after each gives its ranges.

0. The statement speaks of a call `validate(now, leeway)` on the payload's claims: an object of class exactly `JWTClaims`, the class of that name in the module `authlib.jose.rfc7519.claims`, which is a dict, as its constructor returns it for a payload that is a dict as the standard library's JSON parser returns one for an object, so its keys are str and each value is a dict, a list, a str, an int, a float, a bool or None. Of that call it speaks of the default for `now` and of the three time checks with their helper, and of nothing else. The call runs, in this order: the pass over the options for essential claims; the default for `now`; the issuer, subject and audience checks; the three time checks; the id check; the pass over the option keys that are not registered claim names. The statement takes it that the essential pass and the issuer, subject and audience checks returned, and it ends where the third time check returns. The time checks read no option, and of the payload's claims they read only the members "exp", "nbf" and "iat", each of which is taken by its kind as the dict holds it when the first time check begins: absent; an int that is not a bool; a bool; or a value of another kind that is not a float, which is a str, None, a list or a dict. `now` is None, as it is when the caller leaves it out, or of class exactly `int`, so it is no bool. `leeway` is of class exactly `int`, so it is no bool, and is 0 when the caller leaves it out. A float claim is outside the statement. The clock's one reading is taken as given: it is the int that `int` makes of the float the clock call answers, which is the float's whole part, the part below one second being dropped, toward zero. A call in which the clock call raises, or answers a float that `int` does not convert, has no reading and is outside the statement. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (claims.py 9-9, 40-41, 88-109, 165-179, 181-195, 197-211.)

1. When `now` is None `validate` reads the clock once in its own lines, calling `time.time` with no argument and taking `int` of its answer, after the essential pass and before the issuer, subject and audience checks, so before the first of the three time checks runs, and that reading is the instant of every comparison below; when `now` is not None, zero included, the clock is not read and the instant is `now` as given. (claims.py 1-1, 93-103.)

2. The three time checks run in the order `validate_exp`, `validate_nbf`, `validate_iat`, each given that instant and the leeway, with no handler around them, so an exception one of them raises leaves `validate` and the checks after it do not run. (claims.py 91-103.)

3. The helper `_validate_numeric_time` returns True for an int that is not a bool and False for a bool, a str, None, a list and a dict, so of the kinds of clause 0 an int claim counts as a numeric time and a bool claim and a claim of another kind do not. (claims.py 226-227.)

4. In a call that has reached the time checks, when the key "exp" is in the payload's claims and its value does not count as a numeric time, `InvalidClaimError`, a direct subclass of `JoseError` with the error code "invalid_claim", is raised with the claim name "exp", which is its `claim_name` and stands in its description "Invalid claim 'exp'", whatever the other two claims, the instant and the leeway are. (claims.py 4-4, 174-177; errors.py 1-1, 4-5, 88-94; common/errors.py 4-23.)

5. In a call that has reached the time checks, with the expiry claim present and an int, when `exp < (now - leeway)` holds, the claim being strictly less than the instant minus the leeway as exact integers, `ExpiredTokenError`, a direct subclass of `JoseError` with the error code "expired_token", is raised with no argument, so with the description that class carries, "The token is expired"; a claim equal to that difference is not refused. (claims.py 3-3, 178-179; errors.py 1-1, 4-5, 113-115; common/errors.py 4-23.)

6. With the expiry check passed, its claim being absent or an int not less than the instant minus the leeway, when the key "nbf" is in the payload's claims and its value does not count as a numeric time, `InvalidClaimError` is raised with the claim name "nbf", in the form clause 4 gives. (claims.py 4-4, 190-193; errors.py 88-94.)

7. With the expiry check passed and the not-before claim present and an int, when `nbf > (now + leeway)` holds, the claim being strictly greater than the instant plus the leeway as exact integers, `InvalidTokenError`, a direct subclass of `JoseError` with the error code "invalid_token", is raised with no argument, so with the description that class carries, "The token is not valid yet"; a claim equal to that sum is not refused. (claims.py 5-5, 194-195; errors.py 1-1, 4-5, 118-120; common/errors.py 4-23.)

8. With the expiry and not-before checks passed, each of the two claims being absent or an int its comparison did not refuse, when the key "iat" is in the payload's claims and its value does not count as a numeric time, `InvalidClaimError` is raised with the claim name "iat", in the form clause 4 gives. (claims.py 4-4, 204-207; errors.py 88-94.)

9. With the expiry and not-before checks passed and the issued-at claim present and an int, when `iat > (now + leeway)` holds, the claim being strictly greater than the instant plus the leeway as exact integers, `InvalidTokenError`, the class of clause 7, is raised with the description "The token is not valid as it was issued in the future", which the base class's constructor keeps in place of the class's own; a claim equal to that sum is not refused. (claims.py 5-5, 208-211; errors.py 1-1, 4-5, 118-120; common/errors.py 4-23.)

10. With all three checks passed, each of the three claims being absent or an int its comparison did not refuse, no exception leaves the time checks, each of which holds no statement after its two tests, and the call goes on to the id check. (claims.py 104-104, 165-179, 181-195, 197-211, 213-213.)

### How the statement was held against the cited lines

- The clauses quote the two classes raised by the comparisons, their error codes and the three descriptions as the
  source gives them: `ExpiredTokenError` (errors.py line
  113), error code "expired_token" (line 114), description "The token is expired" (line 115); `InvalidTokenError`
  (line 118), error code "invalid_token" (line 119), description "The token is not valid yet" (line 120); and the
  description given at line 210 of claims.py, "The token is not valid as it was issued in the future".
- Clause 4 gives the error code of `InvalidClaimError`, "invalid_claim" (errors.py line 89, inside the cited range
  88-94), and quotes the description that line 93 builds for the claim name "exp", `Invalid claim 'exp'`.
- Clauses 5, 7 and 9 name no line in their text; each comparison's line is in that clause's citations.
- Each of the eleven clauses was read against its cited lines, and each cited file hashes to the sha256 above.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from authlib/jose/rfc7519/claims.py 1-9, 38-42, 86-110, 163-213 of the pinned 1.9.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `validate(now, leeway)` on the payload's claims:" | condition, explicit | claims.py 91-109 name the method; 88-89 and 9-9 the class; 40-41 the constructor |
| 2 | "Of that call it speaks of the default for `now` and of the three time checks" | treatment |  |
| 3 | "The call runs, in this order: the pass over the options for essential claims;" | shown | claims.py 91-109 |
| 4, first half | "The statement takes it that the essential pass and the issuer, subject and audience checks returned," | condition |  |
| 4, second half | "and it ends where the third time check returns." | treatment |  |
| 5, first half | "The time checks read no option, and of the payload's claims they read only the members" | shown | claims.py 165-179, 181-195, 197-211 |
| 5, second half | "each of which is taken by its kind as the dict holds it when the first time check begins:" | condition, what the call is handed |  |
| 6 | "`now` is None, as it is when the caller leaves it out, or of class exactly `int`," | condition, what the call is handed |  |
| 6, a phrase | "as it is when the caller leaves it out, or of class exactly" | shown | claims.py 91-91 |
| 7 | "`leeway` is of class exactly `int`, so it is no bool," | condition, what the call is handed |  |
| 7, a phrase | "and is 0 when the caller leaves it out." | shown | claims.py 91-91 |
| 8 | "A float claim is outside the statement." | condition, explicit |  |
| 9, first part | "The clock's one reading is taken as given:" | treatment |  |
| 9, second part | "it is the int that `int` makes of the float the clock call answers," | shown | claims.py 95-96 |
| 9, third part | "which is the float's whole part, the part below one second being dropped, toward zero." | condition, the interpreter's own conversion |  |
| 10 | "A call in which the clock call raises, or answers a float that `int` does not convert," | condition, explicit |  |
| 11 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types: `Claim` (`absent`, `int n`, `bool`, `other`), `Params` (the clock's one reading, an `Int`), `Asks` (the reading
as an `Option Int`), `Outcome` (seven constructors, one per exit). Each of these four types derives `Repr` and
`DecidableEq`; the relation `ReadsInstant` derives neither.

- The Prop, `ValidatesTime P exp nbf iat now leeway o`, is a `def`: there is an instant `t` with `ReadsInstant P now t`
  (clause 1 in the statement's words: a small inductive relation, `given n` for a given `now`, `read` for `now` none
  and the clock's reading) and `o` is one of seven exits, each carrying its own test and the passing of every earlier
  check. Its helpers are `NotNumeric` (clause 3: a bool or a claim of another kind), `ExpPassed` (an absent claim or
  an int not below `t - leeway`) and `LaterPassed` (an absent claim or an int not above `t + leeway`). It calls
  neither `instant` nor `checkTimes`.
- The program, `checkTimes t exp nbf iat leeway`, follows the three method bodies in their order: for each claim its
  presence, its kind and its comparison, the expiry check written as `e < t - leeway`, the not-before check as
  `n > t + leeway` and the issued-at check as `i > t + leeway`, as the source writes them; then the pass. A bool claim and a claim of another kind are two cases
  with the same outcome. `validateTime P ... = checkTimes (instant P now) ...` is lines 95-96 and 101-103.
- `validateTimeAsked` reads `Q.clock` once and only when `now` is none; with `now` given it reads nothing.
- The entry point `validateTimeRun exp nbf iat now leeway clock` is `validateTimeAsked { clock := clock } ...`. The
  node's one parameter is asked one question with no key, so its table holds at most one row, and the entry point
  takes it as an option in place of a list of rows: `some r` is the one recorded row and `none` is no row, as in every
  case whose `now` is given and in the row-removed equation of a case whose `now` is None. `ask` is written all the
  same, with its doc comment; nothing in this node calls it, and `validateTimeRun_sound` follows from
  `validateTimeAsked_sound` with no lemma about a lookup. Where this differs from the plain data of the shared
  interface (lists of naturals, naturals, booleans, options, pairs and lists), the entry point takes this unit's own
  tagged kind `Claim` and integers (`Int`, each of which may be below zero) and decodes nothing.
- Every definition the entry point reaches (`validateTimeRun`, `validateTimeAsked`, `checkTimes`) is non-recursive:
  no `partial`, no well-founded recursion. `ask` is structural recursion on the list.
- No double quote appears in the Lean file at all, so no character literal for it is needed.

Other names in the file, besides those under `theorems` in `CITATION.json`: `Claim`, `Params`, `Asks`, `Outcome`,
`instant`, `ReadsInstant`, `NotNumeric`, `ExpPassed`, `LaterPassed`, `checkTimes`, `Agrees`, `Params.asks`, `ask`,
`Covers`, `Outcome.thenCheck`, `readsInstant_iff`, `validateTimeRun_unread`, `validateTimeRun_given`, `passes_iff`,
`absent_passes`, `boundaries`, `first_refusal_wins`.

## Theorems (all closed; each over every input it quantifies, with the variables
`(P : Params) (Q : Asks) (exp nbf iat : Claim) (now : Option Int) (leeway : Int)`)

```lean
theorem readsInstant_iff (t : Int) : ReadsInstant P now t ↔ t = instant P now

theorem validateTime_iff (o : Outcome) :
    validateTime P exp nbf iat now leeway = o ↔ ValidatesTime P exp nbf iat now leeway o

theorem validateTimeAsked_sound (o : Outcome) (h : validateTimeAsked Q exp nbf iat now leeway = some o)
    (hA : Agrees Q P) : validateTime P exp nbf iat now leeway = o

theorem validateTimeAsked_total :
    validateTimeAsked P.asks exp nbf iat now leeway = some (validateTime P exp nbf iat now leeway)

theorem validateTimeRun_sound (clock : Option Int) (o : Outcome)
    (h : validateTimeRun exp nbf iat now leeway clock = some o) (hC : Covers clock P) :
    validateTime P exp nbf iat now leeway = o

theorem validateTimeRun_unread : validateTimeRun exp nbf iat none leeway none = none

theorem validateTimeRun_given (n : Int) (clock : Option Int) :
    validateTimeRun exp nbf iat (some n) leeway clock = some (validateTime P exp nbf iat (some n) leeway)

theorem passes_iff :
    validateTime P exp nbf iat now leeway = Outcome.passed ↔
    (exp = Claim.absent ∨ ∃ e, exp = Claim.int e ∧ instant P now - leeway ≤ e) ∧
    (nbf = Claim.absent ∨ ∃ n, nbf = Claim.int n ∧ n ≤ instant P now + leeway) ∧
    (iat = Claim.absent ∨ ∃ i, iat = Claim.int i ∧ i ≤ instant P now + leeway)

theorem absent_passes :
    validateTime P Claim.absent Claim.absent Claim.absent now leeway = Outcome.passed

theorem boundaries :
    validateTime P (Claim.int (instant P now - leeway)) (Claim.int (instant P now + leeway))
      (Claim.int (instant P now + leeway)) now leeway = Outcome.passed ∧
    validateTime P (Claim.int (instant P now - leeway - 1)) nbf iat now leeway = Outcome.expired ∧
    validateTime P Claim.absent (Claim.int (instant P now + leeway + 1)) iat now leeway = Outcome.notYetValid ∧
    validateTime P Claim.absent Claim.absent (Claim.int (instant P now + leeway + 1)) now leeway =
      Outcome.issuedInFuture

theorem first_refusal_wins :
    validateTime P exp nbf iat now leeway =
    (validateTime P exp Claim.absent Claim.absent now leeway).thenCheck
      ((validateTime P Claim.absent nbf Claim.absent now leeway).thenCheck
        (validateTime P Claim.absent Claim.absent iat now leeway))
```

Open goals: none. The join carries no hypothesis on the input, so `inDomain` has no theorem of its own. No theorem
bounds the clock's reading, which is any `Int`. Two assume that the parameter agrees with the recorded reading:
`validateTimeAsked_sound` (`hA : Agrees Q P`) and `validateTimeRun_sound` (`hC : Covers clock P`); no other theorem
carries a hypothesis on the parameter.

## The map from the library to the model

Observed outcome to constructor, by exact class and description, never by subclass:

- `expInvalid`, `nbfInvalid`, `iatInvalid`: exactly `InvalidClaimError` (errors.py line 88), raised at claims.py
  lines 177, 193 and 207, told apart by `claim_name`, which is "exp", "nbf" or "iat"; its description is
  `Invalid claim '<name>'` (errors.py line 93). An `InvalidClaimError` raised by the essential pass, at claims.py line
  60, is not an outcome of this node, which is why the raising line is part of the map.
- `expired`: exactly `ExpiredTokenError` (errors.py line 113), raised at claims.py line 179, with the description
  "The token is expired".
- `notYetValid`: exactly `InvalidTokenError` (errors.py line 118), raised at claims.py line 195, with the class's own
  description "The token is not valid yet" (errors.py line 120).
- `issuedInFuture`: exactly `InvalidTokenError`, raised by the statement at claims.py lines 209-211, whose innermost
  traceback entry the interpreter reports at its first line, 209, with the description "The token is not valid as
  it was issued in the future" (claims.py line 210).
- `passed`: the returned None of a call on an object built with no options.
- The text of each exception is its error code, a colon, a space and its description, as common/errors.py line 22
  builds it: "invalid_claim: ...", "expired_token: The token is expired", "invalid_token: ...".

A call to the entry point's arguments, by exact type and never by `isinstance`, under which a bool is an int:

- a key not in the payload is `Claim.absent`; a value whose type is exactly `int` is `Claim.int` of it; exactly
  `bool`, `Claim.bool`; a str, None, a list or a dict, `Claim.other`; a float has no constructor and is outside the
  statement;
- a `now` left out or None is `none`, and an int `now` is `some` of it;
- the leeway is the integer passed, and 0 where the call leaves it out (the default is the signature's at claims.py
  line 91, and no Lean term carries it);
- the last argument, `clock`, is `some` of the recorded reading where `now` is None, and `none` where `now` is given.

## The reading

- Its type and form: the clock call answers a float, and the reading is the int that `int` makes of it at claims.py
  line 96, the model's `Int`; a stand-in for the clock answers a float, a run's record gives both the float and the
  int, and a case on the real clock shows both.
- Its count: `validate` reads the clock once at most in a call, at line 96, and only when `now` is None, and the
  model takes that one reading, as an option; a case records one reading or none, no answer is given by occurrence,
  and a case whose record counts two reads is void.
- Its bound: none; the join and every named theorem hold for every integer reading and none bounds it (the two
  named above assume only that the parameter agrees with the recorded reading), and the statement's scope leaves out no reading that `int` gives, so there is no second predicate over the
  observed reading and no case on a bound of the reading.
- Set or observed: in every case with `now` None but those on the real clock a run sets the reading, and the Not
  established item on the stand-in says that it is set and not observed; the count of such cases is the run's to
  record, and none is written here.

## The domain

`inDomain exp nbf iat now leeway` (in `theorems.domain`) bounds each int claim, a given `now` and the leeway between
minus and plus 2 to the 63 inclusive, and bounds nothing else; it does not read the clock's reading. The literal
9223372036854775808 is 2 to the 63, recomputed with CPython's own integer arithmetic (`python3.14`, version line
`3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, the expression `2**63`). It has six conjuncts, one for
each of the three claims, one for a given `now` and two for the leeway; each of those five inputs has its Not
established item below. The inputs the real entry point accepts and the Lean types cannot hold (a float claim, a
`now` or a leeway not of class exactly `int`, a payload that is not a dict from the standard JSON parser) each have
an item below too.

No example over fixed inputs is in the Lean file, and no constant other than 2 to the 63 was computed.

## The parameter

The clock's one reading (`Params.clock`): the int that `int` makes of the float `time.time()` answers. It has no
model in the tree; its item is the first below.

## Not established

- Not established: The clock: that `time.time()` returns and answers a float, that `int` of that float, which drops the part below one second toward zero, is the system's time in whole seconds, and that the conversion does not raise; the standard-library calls are not modelled, and a call in which one of them raises is outside the statement. Work that would establish it: A model of the interpreter's clock and of `int` on a float; until then a run can only record the reading.
- Not established: A float claim: a time claim the statement takes is absent, an int that is not a bool, a bool, or a str, None, a list or a dict, and a claim that is a float is outside the statement. Work that would establish it: An input kind for a float, and cases.
- Not established: A `now` that is neither None nor of class exactly `int` (a bool, another subclass of int, a float, or a value of another class): the model's input holds an integer or nothing, and what the subtraction at line 178, the additions at lines 194 and 208 and the three comparisons do with a bool, which the interpreter's arithmetic reads as 1 or 0, with another subclass of int, which may carry operators of its own, or with another class, a `TypeError` or an `OverflowError` among it, is not stated. Work that would establish it: An input kind for it with the interpreter's arithmetic stated, and cases.
- Not established: A `leeway` whose class is not exactly `int` (a bool, another subclass of int, or a value of another class): the model's input holds an integer, and the same arithmetic with a bool, which the interpreter reads as 1 or 0, with another subclass of int or with another class is not stated. Work that would establish it: An input kind for it, and cases.
- Not established: A payload that is not a dict as the standard JSON parser returns one: a mapping holding a value of a class that parser does not return, a subclass of int or of float included, which the helper counts as a numeric time and which is compared by its own operators. Work that would establish it: A scope clause and cases for such a payload.
- Not established: An object of a subclass of `JWTClaims`, among them one that replaces `validate`, one of the three methods, or the dict's own membership test or subscript, which the time checks call, and a process in which the module's `time`, its `_validate_numeric_time` or one of the classes imported at lines 3-5 was replaced after import, other than the one stand-in a run's record names: each is read by name at every call. Work that would establish it: A scope clause and cases.
- Not established: The other class named `JWTClaims` in this release, at line 66 of `authlib/oauth2/claims.py`, and its subclasses, the package's own OpenID Connect and OAuth 2 claims classes among them (`authlib/oidc/core/claims.py` lines 10 and 40; `authlib/oauth2/rfc9068/claims.py` lines 4 and 18): its `validate` at lines 70-76 hands the time checks to the `joserfc` distribution and runs none of the lines cited here, so this statement says nothing of it; outside the `authlib/jose` directory no module of the package imports the class modelled here, and importing the `authlib.jose` module emits the library's warning that it is deprecated (`authlib/jose/__init__.py` lines 34-36). Work that would establish it: A node for that class and for the checks of the distribution it calls, at the release a run pins.
- Not established: The rest of `validate` on an object built with options: the essential pass at line 93 runs before the default for `now` and can raise first, an "exp", "nbf" or "iat" named essential being refused there when it is absent or false in the interpreter's sense, a claim of 0 included; the issuer, subject and audience checks at 98-100 run before the time checks and can raise first; the id check and the pass over the other option keys run after them. The three time checks read no option. This statement says nothing of what those steps do, and that on an object built with no options each of them returns without a test is read from lines 43, 55, 63-65, 107 and 143-146 and stated by no clause; a function named under an option's `validate` key is called with the claims object by the issuer and subject checks (lines 76-77) and may change the three claims, or read the clock itself, before the time checks run, so the statement takes the three claims as the dict holds them when the first time check begins and counts the clock reads of the lines of `validate` alone. Work that would establish it: A model of the options protocol, and a model of `validate` as a whole that composes it with this one.
- Not established: A direct call of `validate_exp`, `validate_nbf` or `validate_iat`, each a public method that takes `now` and `leeway` with no default: the default of clause 1 is `validate`'s alone, and this statement speaks of the three methods only as `validate` calls them. Work that would establish it: A clause for the direct call, and cases.
- Not established: Whether and when `validate` is called: `decode` (`authlib/jose/rfc7519/jwt.py` lines 80-114) returns the payload's claims without calling it, so no time claim is tested unless the caller calls it. Work that would establish it: A model of `decode` and of what a caller does with the claims it returns.
- Not established: Any release of the package but 1.9.1: the statement is of release 1.9.1 alone. Work that would establish it: A node for that release, with its own cases.
- Not established: That a reading a run sets is the reading the library takes: where a run fixes the instant of a case with `now` None it does so through a stand-in for the clock, which it puts in the place of the name `time` that line 96 reads, so in every case with `now` None but those it runs on the real clock the reading is set and not observed; its record gives the float the stand-in answered and the int that `int` makes of that float in the run's own conversion, which is the library's reading only if the library reads the clock there and converts it so; an outcome shows which instant the library used only where a claim stands on a threshold or one second past it. Work that would establish it: Recording from the interpreter's own call events.
- Not established: A call in which the clock is read more than once: `validate` reads it once at most in its own lines and the model takes one reading. Work that would establish it: A stand-in that answers by occurrence, each read its own row, and a model that takes each.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: An expiry int claim below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed 64-bit integer holds and, at 2 to the 63 itself, one count past them. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: A not-before int claim below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed 64-bit integer holds and, at 2 to the 63 itself, one count past them. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: An issued-at int claim below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed 64-bit integer holds and, at 2 to the 63 itself, one count past them. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: A given `now` below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it is the bound the three claims have, so an instant equal to any claim inside the domain is inside it too. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: A leeway below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it is the bound the three claims and a given `now` have, and a leeway on it, with a given `now` on its own bound, gives a sum of 2 to the 64 and a difference of minus 2 to the 64, past what a signed 64-bit integer holds. Work that would establish it: A run and a kernel replay with larger integers.
