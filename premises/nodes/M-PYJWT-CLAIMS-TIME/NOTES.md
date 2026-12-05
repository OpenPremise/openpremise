# M-PYJWT-CLAIMS-TIME: PyJWT's time checks on a decoded payload

The model of the time checks that `jwt.decode` and `jwt.decode_complete` make on a decoded payload through the
private method `PyJWT._validate_claims`: the one reading of the clock, the three gated calls for the issued-at,
not-before and expiry claims in the source's order, and the three helpers `_validate_iat`, `_validate_nbf` and
`_validate_exp` with their conversions and their comparisons. Release 2.15.1 of PyJWT (registry name `PyJWT`), and no
other.

- Lean: `grammar/PyJwtClaimsTime.lean`, module `grammar.PyJwtClaimsTime`, namespace `Assure.PyJwtClaimsTime`. It
  imports nothing.
- Artefact: the sdist `pyjwt-2.15.1.tar.gz`, sha256 `4f259e80cdfb6b3fc18a7de51fd1ef9ec79652f25019bae68975ca2468a34df8`,
  the digest the registry states for it. Cited files inside it: `pyjwt-2.15.1/jwt/api_jwt.py` (595 lines, sha256
  `a2af9f3593c8cf9133163cb0b5b08223281b8292d5db5665309bc23c212cac76`) and `pyjwt-2.15.1/jwt/exceptions.py` (113 lines,
  sha256 `3540f48760343221d5e94f933edfc0af4a6b9c01f1c892748ba2c7216cddf154`).
- `_validate_claims` and the three helpers are private methods. The statement is of this release's text and of a
  direct call of `_validate_claims`; how and when `decode_complete` reaches it is not established (see Limits).
- Proposal folder: `CITATION.json` (schema `assure-core.model-citation/v3`, every conformance field empty, `validated_releases`
  empty), `ROWS.json` (one premised row for 2.15.1, no edge) and this file.

## The statement (release 2.15.1; line ranges 1-based and inclusive)

A line number or a range with no file named is of `pyjwt-2.15.1/jwt/api_jwt.py`; `exceptions.py` is
`pyjwt-2.15.1/jwt/exceptions.py`.

0. The statement speaks of one part of a call _validate_claims(payload, options, audience, issuer, subject, leeway) on a PyJWT instance: the clock's reading and the three time checks that follow it. That part begins when the call that checks the required claims has returned, and it ends either with an exception raised in one of the three helpers, which nothing in _validate_claims catches, or by reaching the issuer check, the step that follows the expiry check. In the function's order of steps this part stands fourth: after the leeway conversion, the audience type test and the required claims, and before the issuer, audience, subject and id checks. The payload is a dict as the standard library's JSON parser returns one for an object, so its keys are str and each value is of one of seven kinds: a dict, a list, a str, an int, a float, a bool or None. Only its members "iat", "nbf" and "exp" are read, and each is taken by its kind: absent; an int that is not a bool; or a present value of another kind. options is a dict holding the keys "verify_iat", "verify_nbf" and "verify_exp"; each of the three flags is a value of one of the same seven kinds and is read by its truth value. leeway is an int that is not a bool, and is 0 when the caller leaves it out. The clock's one reading is a finite float; it is taken as given, as the exact rational that float stands for, p/d with d at least 1. What int answers for a present value that is not an int is taken as given too, and the statement speaks only of calls in which each such answer is an int returned or an instance of ValueError, TypeError or OverflowError raised, a subclass included. The statement also speaks only of calls in which int gives one value one answer at each of its calls. The statement also speaks only of calls in which the two float sums the helpers compute, the reading plus the leeway and the reading minus the leeway, are exact: each, as the interpreter computes it in floats, has the value of the exact sum or difference of the reading and the leeway. The interpreter compares an int with a float by their exact values, so each comparison below is one of an integer n with a rational, and n against p/d plus or minus the leeway is n times d against p plus or minus the leeway times d. InvalidIssuedAtError, ImmatureSignatureError, DecodeError and ExpiredSignatureError are the library's classes of those names, each a direct subclass of the library's base class for a failed decode, InvalidTokenError, which is a subclass of PyJWTError and through it of Exception, and none of the other three is a subclass of DecodeError. Clauses 1 to 3 speak of every call inside this part; clauses 4 to 10 stand in the order the call runs its tests, and each of them speaks only of a call that no earlier one of them has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (12-22, 384-424, 478-478, 482-482, 493-493, 496-496, 507-507, 512-512; exceptions.py 1-6, 9-12, 15-18, 28-31, 47-50, 53-56)
1. The clock is read once, by datetime.now(tz=timezone.utc).timestamp(), in which now is passed the one argument tz, the constant timezone.utc, the UTC time zone, and timestamp is passed none, before the first of the three gates tests for its key and whether or not any check will run, and that one reading is handed unchanged to every check that runs. (8-8, 401-401, 404-404, 407-407, 410-410, 470-475, 485-490, 499-504)
2. The three checks stand in the order issued-at, not-before, expiry, with nothing between them, and each is reached only where no earlier one has raised and then runs exactly when its key ("iat", "nbf", "exp") is in the payload and its flag (options["verify_iat"], options["verify_nbf"], options["verify_exp"]) is true, so that a claim whose check does not run is neither converted nor compared and refuses nothing. (403-410)
3. A check that runs first converts its claim by int, and the conversion of an int that is not a bool is that int itself. (477-477, 492-492, 506-506)
4. When the issued-at check runs and the conversion raises an instance of ValueError, TypeError or OverflowError, InvalidIssuedAtError is raised with the message "Issued At claim (iat) must be an integer." (476-481; exceptions.py 47-50)
5. Otherwise, when the issued-at check runs and the converted integer is greater than the reading plus the leeway, ImmatureSignatureError is raised with the message "The token is not yet valid (iat)", and an integer equal to that sum passes. (482-483; exceptions.py 53-56)
6. Otherwise, when the not-before check runs and the conversion raises an instance of ValueError, TypeError or OverflowError, DecodeError is raised with the message "Not Before claim (nbf) must be an integer." (491-494; exceptions.py 15-18)
7. Otherwise, when the not-before check runs and the converted integer is greater than the reading plus the leeway, ImmatureSignatureError is raised with the message "The token is not yet valid (nbf)", and an integer equal to that sum passes. (496-497; exceptions.py 53-56)
8. Otherwise, when the expiry check runs and the conversion raises an instance of ValueError, TypeError or OverflowError, DecodeError is raised with the message "Expiration Time claim (exp) must be an integer." (505-510; exceptions.py 15-18)
9. Otherwise, when the expiry check runs and the converted integer is less than or equal to the reading minus the leeway, ExpiredSignatureError is raised with the message "Signature has expired", so that an integer equal to that difference is refused. (512-513; exceptions.py 28-31)
10. Otherwise no exception is raised and control reaches the issuer check, the step that follows the expiry check. (403-412)

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from jwt/api_jwt.py 10-23, 382-426, 470-514 and jwt/exceptions.py 1-57 of the pinned 2.15.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of one part of a call _validate_claims(payload, options, audience, issuer, subject, leeway) on a PyJWT instance:" | condition, explicit | api_jwt.py 384-424 name the method |
| 2 | "That part begins when the call that checks the required claims has returned," | treatment, where the part spoken of begins and ends |  |
| 2, a phrase | "which nothing in _validate_claims catches, or by reaching the issuer check," | shown | api_jwt.py 384-424 |
| 3 | "In the function's order of steps this part stands fourth:" | shown | api_jwt.py 384-424 |
| 4 | "The payload is a dict as the standard library's JSON parser returns one for an object," | condition, what the call is handed; that such a dict has str keys and values of those seven kinds is the standard library's own |  |
| 5, first part | "Only its members "iat", "nbf" and "exp" are read," | shown | api_jwt.py 403-410, 477-477, 492-492, 506-506 |
| 5, second part | "and each is taken by its kind: absent; an int that is not a bool;" | treatment, the three kinds leave no payload out |  |
| 5, third part | "options is a dict holding the keys "verify_iat", "verify_nbf" and "verify_exp";" | condition, what the call is handed; that each flag is read by its truth value is shown by api_jwt.py 403-410 |  |
| 5, fourth part | "leeway is an int that is not a bool," | condition, what the call is handed; that it is 0 when the caller leaves it out is shown by api_jwt.py 384-424 |  |
| 6, first half | "The clock's one reading is a finite float;" | condition, what an answer is; that the clock is read once is shown by api_jwt.py 401-401 |  |
| 6, second half | "it is taken as given, as the exact rational that float stands for," | treatment |  |
| 7, first half | "What int answers for a present value that is not an int is taken as given too," | treatment |  |
| 7, second half | "and the statement speaks only of calls in which each such answer is an int returned" | condition, explicit, what an answer is |  |
| 8 | "The statement also speaks only of calls in which int gives one value one answer at each of its calls." | condition, explicit |  |
| 9 | "The statement also speaks only of calls in which the two float sums the helpers compute," | condition, explicit, the interpreter's own arithmetic |  |
| 10 | "The interpreter compares an int with a float by their exact values," | condition, the interpreter's own; what the sentence draws from it is arithmetic |  |
| 11 | "InvalidIssuedAtError, ImmatureSignatureError, DecodeError and ExpiredSignatureError are the library's classes of those names," | shown | api_jwt.py 12-22; exceptions.py 1-6, 9-12, 15-18, 28-31, 47-50, 53-56 |
| 12 | "Clauses 1 to 3 speak of every call inside this part;" | treatment |  |
| 13 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## What changed against the draft, and why

The draft was read against the bytes of both cited files at their stated sha256. Every cited range holds the text
the draft says it holds: the clock's reading at 401, the gates at 403-404, 406-407 and 409-410 with only a blank line
between them, the issuer check at 412-413, the three handlers each naming `ValueError`, `TypeError` and
`OverflowError` (478, 493, 507), the comparisons `iat > (now + leeway)`, `nbf > (now + leeway)` and
`exp <= (now - leeway)` (482, 496, 512), the default `leeway: float | timedelta = 0` in the signature (391), and the four classes in
`exceptions.py` each a direct subclass of `InvalidTokenError` (line 9), itself a subclass of `PyJWTError` (line 1). No
clause's meaning was changed. The changes are of wording only:

- Clauses 5 and 7 quote the two messages the source gives, "The token is not yet valid (iat)" and
  "The token is not yet valid (nbf)", in place of the draft's reference to their lines.
- Clause 0 names the class `InvalidTokenError` in place of the draft's reference to the line and file that define it.
- No clause text holds a line number or a file name: the draft's closing parentheses are the citations, one entry per
  range, with a single line N written `N-N`. Code names are written without backquotes in CITATION.json.
- Clauses 4, 6 and 8 end with the quoted message, the message's own final full stop being the sentence's.

## The model

Types, as the Lean file declares them. `Claim` is a claim by its Python kind: `absent` (the key is not in the
payload), `Claim.int n` (an int that is not a bool) and `other i` (a present value of another kind, carried only by
the number the case gives it). `Conv` is the conversion's answer for such a value: `Conv.int n` (it returned the int
n) or `refused` (it raised `ValueError`, `TypeError` or `OverflowError`, a subclass included). `Reading` is the
clock's reading as the integer ratio `num`/`den` of the float. `Params` holds the two parameters as total functions
(`now : Reading`, `conv : Nat → Conv`); `Asks` holds them as answers that may be absent. `Outcome` has one
constructor per exit.

- The Prop, `ValidatesTime P iat nbf exp vIat vNbf vExp leeway : Outcome → Prop`, is written from the clauses, one
  case per exit, each carrying its own test and the passing of every earlier check, with the clause numbers beside
  each case. It is built from `Converts` (clause 3 with the conversion's answer) and four small Props:
  `CheckRuns` (clause 2: the claim is present and the flag is true), `CheckRefusesConv` (clauses 4, 6, 8),
  `CheckMeets` (clauses 5, 7, 9: the check runs, the claim converts to n and the test holds of n) and `CheckPasses`
  (the check does not run, or its claim converts to an integer for which the test is false). The two tests are
  clause 0's on integers: n is greater than the reading plus the leeway when `num + leeway * den < n * den`, and n is
  at most the reading minus the leeway when `n * den ≤ num - leeway * den`. Every case that compares reads the same
  `P.now` (clause 1).
- The program, `validateTime`, is written from lines 401-410 and the helpers' text: a function `check` for one gated
  call (match on the claim's kind, then the flag; an int claim is itself, another value is `P.conv` at its number;
  a refused conversion gives the helper's first refusal; otherwise a `Bool` comparison by cross-multiplication gives
  the second refusal or the pass), and three such calls in the source's order, the first refusal ending the call.
  It does not use `Converts` or the Prop.
- The two tests are the clauses' comparisons only for a denominator of at least 1, which a float's own integer ratio
  has and which `readingInForm` holds of every recorded reading. No definition and no theorem assumes the denominator
  positive: each holds for every `Reading`.
- The three thresholds: the issued-at claim against the reading plus the leeway (clause 5), the not-before claim
  against the same sum (clause 7), and the expiry claim against the reading minus the leeway (clause 9). The count of
  the cases that sit on a bound of the domain is written with the case list, in a later commit.

## The two parameters

- The clock (`Params.now`, `Asks.now`). Its type and form: the reading is a finite float, which line 401 makes by
  `timestamp()` from the aware instant in UTC that it asks the clock for, and the model takes it as that float's own
  integer ratio, an integer numerator over a natural denominator; a stand-in for the clock answers in that type and
  form, and a case on the real clock shows it. Its count: the function reads the clock once in a call, at line 401,
  before the first gate, and the model takes that one reading, so a case records one reading and no answer is given
  by occurrence; the call passes the clock one constant argument, so the question has no key and the reading is an
  option and no keyed table. Its form: `readingInForm` holds a recorded reading whose denominator is a power of two
  from 1 to 2 to the 53 and for which each of the two exact sums with the leeway, written over that denominator, has
  a numerator between minus and plus 2 to the 53; under that form the reading, the leeway and both sums are values a
  binary64 float holds exactly, so the two float sums are exact wherever the interpreter's floats are binary64 and its
  conversion of an int to a float and its float sums are correctly rounded; the form is sufficient and not
  necessary. The kernel evaluates it on each case's recorded reading and leeway, and a case that fails it is outside
  the environment in which agreement with the library is claimed and is no agreement; a case on the real clock, whose
  reading nobody chose, can be one; the run's own check that each sum was exact is a second record beside it. The
  join and every named theorem hold for every `Reading` and every leeway and carry no hypothesis on them, so no
  theorem names `readingInForm` and it has no theorem of its own to prove. Set or observed: in every case but those
  on the real clock a run sets the reading, and the Limits item on the stand-in says that it is set and not observed;
  the count of such cases is the run's to record.
- The conversion (`Params.conv`, `Asks.conv`): what the interpreter's builtin `int` (called at lines 477, 492 and
  506) answers for a present value that is not an int, asked by the value's number and only where that claim's check
  runs. The model that would close it is named in its Limits item.

## The interface for the conformance run

- `validateTimeAsked Q iat nbf exp vIat vNbf vExp leeway : Option Outcome` reads `Q.now` once and first, before it
  looks at any claim or flag (clause 1): where `Q.now` is `none` the result is `none` on every input. It then makes
  the three checks as the program does through `checkAsked`, which reads `Q.conv i` only for a claim `Claim.other i`
  whose flag is true, at the point where the program converts that claim, and gives `none` where that answer is
  absent.
- `validateTimeRun iat nbf exp vIat vNbf vExp leeway (now : Option Reading) (conv : List (Nat × Conv))` is the entry
  point: `validateTimeAsked` with `now` as the reading and `ask conv` as the conversion. `ask` is the first row whose
  key equals the question, and `none` with no row; there is no default. The reading is an option, a table of at most
  one row whose question has no key (the cited line passes the clock one constant argument); the equation for that
  row removed is the call with `none`, which `validateTimeRun_none` shows is `none`.
- Where the entry point's signature differs from plain data (lists of naturals, naturals, booleans, options, pairs
  and lists of them): it takes each claim as this node's `Claim`, the leeway as `Int` (it can be below zero), the
  reading as `Option Reading` and the conversion's rows in this node's `Conv`, and it decodes nothing, so the kind
  and the number of each claim are the case's.
- Every definition the entry point reaches (`validateTimeRun`, `validateTimeAsked`, `checkAsked`, `ask`) is
  non-recursive or, for `ask`, structurally recursive on the list. No `partial`, no well-founded recursion.

### From the library's outcome to a constructor (by exact class and message, never by subclass)

| Outcome | the library's observed outcome |
|---|---|
| `iatNotInt` | exactly `InvalidIssuedAtError` with the message "Issued At claim (iat) must be an integer." |
| `iatNotYet` | exactly `ImmatureSignatureError` with the message "The token is not yet valid (iat)" |
| `nbfNotInt` | exactly `DecodeError`, not a subclass of it, with the message "Not Before claim (nbf) must be an integer." |
| `nbfNotYet` | exactly `ImmatureSignatureError` with the message "The token is not yet valid (nbf)" |
| `expNotInt` | exactly `DecodeError`, not a subclass of it, with the message "Expiration Time claim (exp) must be an integer." |
| `expired` | exactly `ExpiredSignatureError` with the message "Signature has expired" |
| `passed` | no exception from the time checks: `_validate_claims` returns None with every later check switched off |

Only the outcome of the call is read by exact class. A recorded conversion is classed as the handlers class it, by
instance, a subclass included: `Conv.int n` where `int` returned the int n, `Conv.refused` where it raised an instance
of `ValueError`, `TypeError` or `OverflowError`; a conversion that raised any other class has no row.

### From a call to the entry point's arguments (by exact type, never by `isinstance`, under which a bool is an int)

- A key not in the payload is `Claim.absent`; a value whose type is exactly `int` is `Claim.int n`; any other present
  value, a bool included, is `Claim.other i` with the number the case gives it, two claims carrying the same number
  exactly where they hold the same value of the same kind.
- Each flag is the truth value of its option, computed with the interpreter's truth test.
- The leeway is the integer passed as `leeway`, and 0 where the call leaves it out (the default is the signature's,
  and the model does not carry it).
- The reading is `some` of the recorded reading, as its own integer ratio; the table holds the recorded conversions.

## The domain

`inDomain iat nbf exp vIat vNbf vExp leeway : Bool` (named as `theorems.domain`): an int claim lies between minus and
plus 2 to the 63; the number given to a claim of another kind is at most 2; the leeway lies between minus and plus 2
to the 53; an absent claim and the three flags are not bounded. It reads the input alone. Agreement is claimed for
an input inside it only in a call whose two float sums are exact (clause 0), which is a condition on the reading and
the leeway together and so is no conjunct. The join carries no hypothesis on the input, so the domain has no
theorem of its own. Each conjunct has its Limits item (the three claim bounds and the leeway bound), and the form held
of the reading has one too.

`readingInForm (now : Option Reading) (leeway : Int) : Bool`, the environment: the reading's denominator is a power of
two from 1 to 2 to the 53 (at least 1, and it divides 2 to the 53), and each of the two exact sums with the leeway,
written over that denominator, has a numerator between minus and plus 2 to the 53; with no reading, true. No theorem
names it; `CITATION.json` has no key for it under `theorems`.

## Theorems

All in `Assure.PyJwtClaimsTime`, under the namespace's `variable (P : Params) (Q : Asks) (iat nbf exp : Claim)
(vIat vNbf vExp : Bool) (leeway : Int)`. Each holds for every input it quantifies over; no theorem has `decide`,
`rfl` or kernel evaluation over a closed constant as its basis. Inside the proof of `validateTime_iff`, `by decide`
closes 18 side conditions, each that two named constructors of `Outcome` differ. Axioms:
at most `propext` and `Quot.sound`. Every theorem the Lean file declares is closed, `first_refusal_wins` and
`conversion_read_only_where_checked` included; no goal is open.

- `validateTime_iff`. The join: the program computes the Prop, for every input and every outcome.

```lean
theorem validateTime_iff (o : Outcome) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o ↔ ValidatesTime P iat nbf exp vIat vNbf vExp leeway o
```

- `validateTimeAsked_sound`. Where the asked program gives an outcome, the program gives it on every P that agrees with Q.

```lean
theorem validateTimeAsked_sound (o : Outcome)
    (h : validateTimeAsked Q iat nbf exp vIat vNbf vExp leeway = some o) (hA : Agrees Q P) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o
```

- `validateTimeAsked_total`. On the answers a total P gives, the asked program is `some` of the program.

```lean
theorem validateTimeAsked_total :
    validateTimeAsked P.asks iat nbf exp vIat vNbf vExp leeway =
    some (validateTime P iat nbf exp vIat vNbf vExp leeway)
```

- `ask_mem`. A helper for `validateTimeRun_sound`: an answer the table gives is one of its rows.

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

- `validateTimeRun_sound`. The same as soundness, on the entry point and its tables.

```lean
theorem validateTimeRun_sound (now : Option Reading) (conv : List (Nat × Conv)) (o : Outcome)
    (h : validateTimeRun iat nbf exp vIat vNbf vExp leeway now conv = some o) (hC : Covers now conv P) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o
```

- `validateTimeRun_none`. Clause 1 on the entry point: with no reading there is no outcome, on every input and every table.

```lean
theorem validateTimeRun_none (conv : List (Nat × Conv)) :
    validateTimeRun iat nbf exp vIat vNbf vExp leeway none conv = none
```

- `unchecked_passes`. A payload with none of the three claims passes whatever the flags; with the three flags off every payload passes.

```lean
theorem unchecked_passes :
    validateTime P Claim.absent Claim.absent Claim.absent vIat vNbf vExp leeway = Outcome.passed ∧
    validateTime P iat nbf exp false false false leeway = Outcome.passed
```

- `boundaries`. With the issued-at and the not-before claim both the int n, both their flags true and the expiry claim absent, where n equals the reading plus the leeway, the call passes; with the issued-at and the not-before claim absent, the expiry flag true and the expiry claim the int n, where n equals the reading minus the leeway, the call is refused as expired. Each equality is written over the reading's denominator: `n * P.now.den = P.now.num + leeway * P.now.den`, and the same with the minus.

```lean
theorem boundaries (n : Int) :
    (n * P.now.den = P.now.num + leeway * P.now.den →
      validateTime P (Claim.int n) (Claim.int n) Claim.absent true true vExp leeway = Outcome.passed) ∧
    (n * P.now.den = P.now.num - leeway * P.now.den →
      validateTime P Claim.absent Claim.absent (Claim.int n) vIat vNbf true leeway = Outcome.expired)
```

- `passes_iff`. The checks pass exactly when each check that runs found an integer on the passing side of its threshold.

```lean
theorem passes_iff :
    validateTime P iat nbf exp vIat vNbf vExp leeway = Outcome.passed ↔
    (iat = Claim.absent ∨ vIat = false ∨
      ∃ n, Converts P iat n ∧ n * P.now.den ≤ P.now.num + leeway * P.now.den) ∧
    (nbf = Claim.absent ∨ vNbf = false ∨
      ∃ n, Converts P nbf n ∧ n * P.now.den ≤ P.now.num + leeway * P.now.den) ∧
    (exp = Claim.absent ∨ vExp = false ∨
      ∃ n, Converts P exp n ∧ P.now.num - leeway * P.now.den < n * P.now.den)
```

- `first_refusal_wins`. The outcome is the first refusal in the order issued-at, not-before, expiry, and the pass
  where no check refuses.

```lean
theorem first_refusal_wins :
    validateTime P iat nbf exp vIat vNbf vExp leeway =
    (validateTime P iat Claim.absent Claim.absent vIat false false leeway).thenCheck
      ((validateTime P Claim.absent nbf Claim.absent false vNbf false leeway).thenCheck
        (validateTime P Claim.absent Claim.absent exp false false vExp leeway))
```

- `conversion_read_only_where_checked`. The asked program reads the conversion for no number but that of a claim of another kind whose flag is on.

```lean
theorem conversion_read_only_where_checked (C : Nat → Option Conv)
    (h : ∀ i, (iat = Claim.other i ∧ vIat = true) ∨ (nbf = Claim.other i ∧ vNbf = true) ∨
      (exp = Claim.other i ∧ vExp = true) → C i = Q.conv i) :
    validateTimeAsked { Q with conv := C } iat nbf exp vIat vNbf vExp leeway =
    validateTimeAsked Q iat nbf exp vIat vNbf vExp leeway
```

Helpers, beside the theorems listed above: `check_range`, `check_off`, `check_passes_iff`, `check_refuses_iff`,
`check_meets_iff` (one check against the Prop's pieces), `checkAsked_sound`, `checkAsked_total` and
`checkAsked_congr` (one check in its asked form). `Outcome.thenCheck` is the definition `first_refusal_wins` uses.

## Tools

- Lean 4.35.0 (`Lean (version 4.35.0, x86_64-unknown-linux-gnu, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc,
  Release)`), core only.
- The constants 2 to the 63 (9223372036854775808) and 2 to the 53 (9007199254740992) in `inDomain` and
  `readingInForm` were recomputed with the standard library of CPython 3.14.8 (`Python 3.14.8 (main, Oct  1 2026,
  15:42:08) [GCC 13.3.0]`), which also showed that 2 to the 53 is a float exactly and that the float 0.0 has the
  integer ratio 0/1. The node holds no `example` and no table transcribed by hand. The six messages and the class
  names were read from the cited lines.

## The case list and the runs

Not yet written: the case list, the run and its record are later commits by another author.

## Limits

- Not established: the clock: that datetime.now(tz=timezone.utc).timestamp() returns, that what it returns is the system's time, and that it is a finite float; the comparisons are stated by cross-multiplication with the reading's denominator, which is the comparison with the rational only for a denominator of at least 1, as a float's own integer ratio has and as readingInForm holds of each recorded reading. Work that would establish it: none in a model; a run can only record it.
- Not established: the conversion: what the interpreter's int answers for a present value that is not an int, which is a bool, a float, a str, None, a list or a dict; the model does not look inside such a value, so it says neither which of them convert nor to which integer (a float's truncation, the integer text a str may hold and the interpreter's limit on its digits), nor which of the three classes a refusal raised, nor that int raises no class outside the three for such a value, an exception no handler of the helpers would catch and for which the model has no outcome. Work that would establish it: input kinds for a bool and a float with the conversion stated in a clause, a node for the interpreter's reading of an integer from a str, and cases.
- Not established: float sums that round: a call in which the reading plus the leeway, or the reading minus the leeway, as the interpreter computes it in floats, is not the exact value; the helper then compares the claim with the rounded float, and nothing here says on which side of it a claim between the two values falls; such a call can lie inside inDomain, which reads the input alone and not the reading; readingInForm holds, over the recorded reading and the leeway, a form under which the reading, the leeway and both sums are values a binary64 float holds exactly, the kernel evaluates it on each case, and a case that fails it is outside the environment in which agreement with the library is claimed; that this form makes the interpreter's two sums exact rests on its floats being binary64 values, on its conversion of an int of that size to a float being exact and on its float sum and difference being correctly rounded, which no cited line shows and no kernel equation closes; the run therefore also checks, with the interpreter's arithmetic, that the two sums of each listed case are exact, and records that beside the predicate's answer. Work that would establish it: the interpreter's binary64 addition and its conversion of an int to a float stated as functions of the reading and the leeway, or the two thresholds taken as recorded parameters.
- Not established: a leeway that is not an int is outside the model's domain: a timedelta, which lines 393-394 convert by total_seconds(); a bool; or an object of another class, whose sums with a float are that class's own: the standard library's Fraction gives a float sum and the helpers go on with it, a class that has no arithmetic with a float makes the first sum computed raise TypeError, which no line of the helpers catches, and where no check reaches its comparison no sum is computed and that TypeError is not raised; the model's input holds an integer. Work that would establish it: an input kind for a leeway that is not an integer, and cases.
- Not established: a payload that is not a dict from the standard JSON parser: a mapping of another class, whose membership test and subscript are its own, or a dict holding a value of a class that parser does not return, whose conversion is that class's and may raise a class the handlers do not name. Work that would establish it: a scope clause and cases for such a payload.
- Not established: an options that lacks one of the three keys, for which the subscript options["verify_iat"], options["verify_nbf"] or options["verify_exp"] at line 403, 406 or 409 raises KeyError, and only when that claim's key is in the payload; an options that is not a dict, whose subscript is its own; a flag that is not a value of one of the seven kinds, whose truth test is its own and may raise: the model's input holds three booleans; and how the three flags and the leeway come to be: the defaults, the merge of the caller's options and the arguments of decode. Work that would establish it: a scope clause and cases for such an options and such a flag, and a model of the options merge, composed with this one.
- Not established: the other steps of _validate_claims: the leeway conversion, the audience type test and the required claims before line 401, and the issuer, audience, subject and id checks from line 412 on; the statement says nothing of a call in which a step before line 401 raised, and nothing of what happens once line 412 is reached. Work that would establish it: a model of each of those steps at this release.
- Not established: when _validate_claims is called: decode_complete calls it at line 277, after its call self._jws.decode_complete at line 267 into the signing layer, which tests the signature unless the caller's options switch that test off, and after the parse of the payload by self._decode_payload at line 275, and this statement says nothing of either; no other line of the package calls it, and the statement is of a direct call. Work that would establish it: a model of decode_complete and of the signing layer's call at this release.
- Not established: the payload after the checks: the helpers bind each converted integer to a local name and assign to no member of the payload, but the model carries no payload, so no theorem and no case equation shows that it is left as it was. Work that would establish it: the payload's members as a field of the outcome, or a case check that compares it before and after.
- Not established: what a refusal carries beyond its class and its message: each of the three conversion refusals is raised from None (481, 494, 510), so its cause is None and its context is suppressed, yet the conversion's own exception stays on it as __context__, where a caller can read which of the three classes was raised; the outcome records none of this. Work that would establish it: a field of the outcome and a case check.
- Not established: a subclass or an instance that replaces _validate_claims or one of the three helpers, and a process in which the module's names datetime or timezone, the name int as the module reads it (a module name int, or the builtin replaced), or the name of a class the helpers raise, were replaced after import, other than by the run's own stand-in and recorder: the functions read each by name at every call. Work that would establish it: a scope clause and cases.
- Not established: any release of the package but 2.15.1: the statement is written from the lines of 2.15.1 alone. Work that would establish it: that release's own file pinned, its lines cited, and its own statement.
- Not established: that a reading a run sets is the reading the library takes: a run can fix the instant only by putting a stand-in in the place of the module's name datetime, so in every case but those it runs on the real clock the reading is set and not observed, and in every case the reading it records is the float that timestamp() gives, in a call of the run's own, for the instant the stand-in returned, which is the library's reading only if the library reads the clock through that name and timestamp() gives the run the float it gave the library; no message of the time checks writes the reading, so an outcome shows only on which side of a threshold the library's reading fell; the conversion is recorded by a function put in the place of the name int as the module reads it, which hands on what the interpreter's int returned or raised, and the recorded conversions are the library's only if the library reads int there; a reading on a threshold can be had only from a set reading. Work that would establish it: recording from the interpreter's own call events, and further classes on the real clock whose outcome is the same at any reading it gives.
- Not established: the interpreter's own rules, which clauses 0, 2 and 3 state or lean on and no cited line carries: that in and the subscript find a str key of a dict, that the truth test of a value of each of the seven kinds is the language's, that int returns an int that is not a bool unchanged and raises nothing, and that > and <= between an int and a float compare their exact values; the cited lines carry the calls and the operators, their meaning is the interpreter's at the release the run names, only the listed cases test it, and the package's own metadata allows Python 3.9 and later (requires-python in pyproject.toml, line 64). Work that would establish it: a cited reading of that interpreter's source for these types, or a model of them; for another interpreter release, the run repeated on it.
- Not established: an issued-at claim outside inDomain, which is an int claim below minus 2 to the 63 or above 2 to the 63, or a claim of another kind numbered above 2: the theorems hold for every integer and every number, and the bounds are where agreement with the library is claimed, and there only in a call whose two float sums are exact; the first takes in every count of seconds a signed 64-bit integer holds, and the second is enough because three claims need no more than the numbers 0 to 2. Work that would establish it: a run and a kernel replay with larger integers and numbers.
- Not established: a not-before claim outside inDomain, which is an int claim below minus 2 to the 63 or above 2 to the 63, or a claim of another kind numbered above 2: the theorems hold for every integer and every number, and the bounds are where agreement with the library is claimed, and there only in a call whose two float sums are exact; the first takes in every count of seconds a signed 64-bit integer holds, and the second is enough because three claims need no more than the numbers 0 to 2. Work that would establish it: a run and a kernel replay with larger integers and numbers.
- Not established: an expiry claim outside inDomain, which is an int claim below minus 2 to the 63 or above 2 to the 63, or a claim of another kind numbered above 2: the theorems hold for every integer and every number, and the bounds are where agreement with the library is claimed, and there only in a call whose two float sums are exact; the first takes in every count of seconds a signed 64-bit integer holds, and the second is enough because three claims need no more than the numbers 0 to 2. Work that would establish it: a run and a kernel replay with larger integers and numbers.
- Not established: a leeway below minus 2 to the 53 or above 2 to the 53: the bound is the range in which every int is a float exactly, which keeps the leeway itself from rounding when the interpreter converts it to a float and does not keep its sums with the reading from rounding; inside the bound a call whose float sums round is still outside the statement, as the item on float sums that round says, and at the bound itself both sums are exact only for a reading that is an even whole number of seconds, of which readingInForm holds the reading 0 alone; beyond the bound the interpreter may round the leeway, and for a leeway too large for a float the first sum computed raises OverflowError, which no line of the helpers catches. Work that would establish it: the conversion of an int to a float stated, an outcome for that exception, and cases.
- Not established: a recorded reading and a leeway outside readingInForm: a reading whose denominator is 0, is no power of two or is above 2 to the 53, or a reading and a leeway for which the reading plus the leeway or the reading minus the leeway, written over the reading's denominator, has a numerator below minus 2 to the 53 or above 2 to the 53; the theorems hold for every reading and every leeway, and the form is where agreement with the library is claimed; readingInForm holds it over the recorded reading and the leeway, and no conjunct of inDomain does, since the reading is an observation and no input; it is a form under which the reading, the leeway and both sums are values a binary64 float holds exactly, sufficient for the two float sums to be exact and not necessary, so it leaves out calls the statement speaks of: a float of magnitude below one half can have a denominator above 2 to the 53, and a whole reading whose sum with the leeway lies beyond 2 to the 53 still gives an exact float sum where that sum is a float, as an even whole number of seconds does with a leeway of 2 to the 53. Work that would establish it: the exact condition for a value to be a binary64 float, by its significand and exponent, as the form, with a run and a kernel replay on such readings.
- Not established: a conversion that gives one value two answers at two of its calls: clause 0 leaves it out, the model's parameter being one function of the value, which the entry point reads from one table. Work that would establish it: a parameter for each call in its order, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
