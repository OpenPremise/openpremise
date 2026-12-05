# M-JOSE-CLAIMS-WINDOW: jose's time window on a verified payload

File: `grammar/JoseClaimsWindow.lean` (module `grammar.JoseClaimsWindow`, namespace `Assure.JoseClaimsWindow`, no
imports: core only). Library and releases: `CITATION.json` (npm `jose` 5.10.0 and 6.2.12, each its own registry
tarball). Proposed rows: `ROWS.json`, one per release, each `premised`, none with a refinement edge.

Surface: the time window of `jwtVerify`. Once the signature has verified, `jwtVerify` calls the claims-set
validator; this node states when that validator returns the payload and what it raises otherwise, on a payload that
is a plain JSON object and with every option of the validator but `clockTolerance` and `currentDate` left
undefined: the test of the clock tolerance option's type, the one reading of the clock, the three tests that a time
claim present ("iat", "nbf", "exp") is a number, and the two comparisons against the reading.

The two releases are different texts: 5.10.0 is read in its Node CJS build (`package/dist/node/cjs/lib/jwt_claims_set.js`,
the module's default export), 6.2.12 in its one WebCrypto build (`package/dist/webapi/lib/jwt_claims_set.js`, the
export `validateClaimsSet`). The statement is the behaviour they share inside the domain; each release has its own
citations and the statement's text is the same for both.

The validator is a module of the library's own and not a name the package's entry exports at either release
(neither `package/dist/node/cjs/index.js` nor `package/dist/webapi/index.js` names it): the statement is of these
releases' text and of a direct call of that module, and `jwtVerify` is the public function through which it is
reached.

## The statement

Ranges are given as 5.10.0; 6.2.12. A range with no file named is of that release's `jwt_claims_set.js`. In
CITATION.json and ROWS.json each file is written with its top directory `package/`.

0. The statement speaks of a call `validator(protectedHeader, encodedPayload, options)` of the claims-set validator as
   its module exports it, the module and the export that each release's citations name. `encodedPayload` is a
   `Uint8Array`, as the runtime's own constructor makes one, that holds the UTF-8 bytes of the JSON text of an object,
   so the parsed payload is a plain object as `JSON.parse` returns one and each member's value is a number, a string, a
   boolean, null, an array or an object; `protectedHeader` is a plain object; `options` is left out or undefined, where
   the signature's default makes it an empty object, or is a plain object whose members are data members, in which
   `typ`, `requiredClaims`, `issuer`, `subject`, `audience` and the maximum-age option `maxTokenAge` are each
   undefined, so the tests before the tolerance pass and are not stated. The clock tolerance option, `clockTolerance`,
   is undefined, an integer of type number, or of a type that is none of string, number and undefined; `currentDate` is
   undefined or a `Date` whose time value is a finite number, so the tests that the cited lines make of the tolerance
   and of the reading before any claim is looked at pass and are not stated; a `Date` here is an object the runtime's
   own `Date` constructor made, with no member of its own and its prototype the runtime's `Date.prototype`. A number, a
   string and a boolean are primitive values. Only the members "iat", "nbf" and "exp" of the payload are read, each
   taken by its kind: absent; of type number and an integer; or present and not of type number, which is a string, a
   boolean, null, an array or an object. The clock's one reading, an integer of whole seconds, is taken as given. A
   number claim and a number tolerance are each at most 2 to the 52 in magnitude and the reading is at most
   8640000000000 in magnitude, as every reading of a `Date` is, so each number, the sum of clause 5 and the difference
   of clause 7 are integers a double holds exactly, and plus, minus, greater and at most in clauses 5 and 7 are the
   integers' own. `JWTClaimValidationFailed` and `JWTExpired` are the library's classes of those names, neither a
   subclass of the other, each carrying its message and the fields `claim` and `reason`; the `TypeError` of clause 1 is
   the interpreter's own. Clauses 1 to 8 stand in the order the call runs them, and each of clauses 2 to 8 speaks only
   of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of
   the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves
   show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call.
   (18-59, `dist/node/cjs/util/errors.js` 4-12, 14-26 and 28-40; 22-26, 53-69, 79 and 80, `dist/webapi/util/errors.js`
   1-7, 8-17 and 18-27.)
1. The tolerance is the option itself where it is of type number and 0 where it is undefined, and where its type is
   none of string, number and undefined, `TypeError` is raised with the message "Invalid clockTolerance option type"
   before the clock is read and before any claim is looked at. (60-73; 70-78.)
2. Then the clock is read once, as `Math.floor` of the time value of `currentDate`, or of a `new Date()` where
   `currentDate` is undefined, divided by 1000, before any claim is looked at, and that one reading is used unchanged
   by the comparisons of clauses 5 and 7. (74-75, 83 and 91, `dist/node/cjs/lib/epoch.js` 3; 4, 80, 81 and 84.)
3. When the member "iat" is present and not of type number, `JWTClaimValidationFailed` is raised with the message
   `"iat" claim must be a number`, the claim "iat" and the reason "invalid", whatever the other two claims are; an
   "iat" of type number passes and is not read again. (76-78; 42-49 and 80.)
4. Otherwise, when the member "nbf" is present and not of type number, `JWTClaimValidationFailed` is raised with the
   message `"nbf" claim must be a number`, the claim "nbf" and the reason "invalid", whatever the expiry claim is.
   (79-82; 42-49 and 80.)
5. Otherwise, when "nbf" is a number strictly greater than the reading plus the tolerance,
   `JWTClaimValidationFailed` is raised with the message `"nbf" claim timestamp check failed`, the claim "nbf" and
   the reason "check_failed", whatever the expiry claim is; a claim equal to that sum passes. (83-86; 81-82.)
6. Otherwise, when the member "exp" is present and not of type number, `JWTClaimValidationFailed` is raised with the
   message `"exp" claim must be a number`, the claim "exp" and the reason "invalid". (87-90; 42-49 and 83.)
7. Otherwise, when "exp" is a number at most the reading minus the tolerance, `JWTExpired` is raised with the
   message `"exp" claim timestamp check failed`, the claim "exp" and the reason "check_failed"; a claim one above
   that difference passes. (91-94; 84-85.)
8. Otherwise the maximum-age block is skipped, its option being undefined, and the call returns the parsed payload
   object. (95 and 105; 86 and 93.)

### What was held against the cited lines

Every clause was read against the bytes of both cited files: the order of the tests (tolerance type, reading, "iat"
kind, "nbf" kind, "nbf" comparison, "exp" kind, "exp" comparison, return) is the order of 5.10.0 lines 60-105 and of
6.2.12 lines 70-93. At 6.2.12 the kinds of "iat" and "nbf" are both tested on line 80, before the "nbf" comparison of
line 81, which is the same order of exits. A clause's text holds no file name, release or line number: clause 0 says
"the module and the export that each release's citations name" and names the maximum-age option by its name
`maxTokenAge` (5.10.0 line 34, 6.2.12 line 64). The nine clauses, 0 to 8, stand in the order the call runs them.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from dist/node/cjs/lib/jwt_claims_set.js 18-95 and 105-105, dist/node/cjs/util/errors.js 4-12, 14-26 and 28-40 and dist/node/cjs/lib/epoch.js 3-3 of the pinned 5.10.0 archive; the lines the table gives are that release's. Each row was also held against the lines the node cites of 6.2.12, another layout of the same tests, read from dist/webapi/lib/jwt_claims_set.js lines 1 to 8, 20 to 27 and 40 to 94 and dist/webapi/util/errors.js lines 1 to 109 of the pinned 6.2.12 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `validator(protectedHeader, encodedPayload, options)` of the claims-set validator as its module exports it," | condition, explicit | jwt_claims_set.js 18-18 is the function's head |
| 2, first part | "`encodedPayload` is a `Uint8Array`, as the runtime's own constructor makes one," | condition, what the call is handed |  |
| 2, second part | "so the parsed payload is a plain object as `JSON.parse` returns one" | condition, what an answer is, of the decode and the parse the lines call at jwt_claims_set.js 19-24; the parse is the runtime's own |  |
| 2, third part | "`protectedHeader` is a plain object; `options` is left out or undefined," | condition, what the call is handed; that the default makes a left-out `options` an empty object is shown by jwt_claims_set.js 18-18 |  |
| 2, last part | "so the tests before the tolerance pass and are not stated." | treatment, that they pass is shown by jwt_claims_set.js 25-59 together with this sentence's restriction of the options, given that the library's object test called at 25-25 answers true of the parsed payload, which is an answer the call is given |  |
| 3, first part | "The clock tolerance option, `clockTolerance`, is undefined, an integer of type number," | condition, what the call is handed |  |
| 3, second part | "so the tests that the cited lines make of the tolerance and of the reading before any claim is looked at pass and are not stated;" | treatment, the tests are those 6.2.12 makes, by the lines the node cites of that release under this clause; 5.10.0 makes none; that they pass follows from those lines together with this sentence's restriction and the runtime's own `Date` |  |
| 3, last part | "a `Date` here is an object the runtime's own `Date` constructor made," | definition |  |
| 4 | "A number, a string and a boolean are primitive values." | definition |  |
| 5, first part | "Only the members "iat", "nbf" and "exp" of the payload are read," | shown, for the calls this clause allows, in which the front's reads of other members are not reached (jwt_claims_set.js 18-59) and the maximum-age branch is not entered (95-95) | jwt_claims_set.js 76-78, 79-82, 83-86, 87-90, 91-94 |
| 5, last part | "each taken by its kind: absent; of type number and an integer;" | condition, what the call is handed: the kinds this clause allows a member |  |
| 6 | "The clock's one reading, an integer of whole seconds, is taken as given." | treatment, that the call makes one reading of the clock, floored to whole seconds, is shown by jwt_claims_set.js 74-75 and epoch.js 3-3 |  |
| 7 | "A number claim and a number tolerance are each at most 2 to the 52 in magnitude" | condition, what the call is handed (the magnitudes of a number claim and of a number tolerance); the runtime's own (the range of a `Date`'s reading, the doubles' arithmetic); what the sentence draws from them is arithmetic |  |
| 8, first part | "`JWTClaimValidationFailed` and `JWTExpired` are the library's classes of those names," | condition, the process: that the names the lines throw are bound to the classes the errors module defines at errors.js 14-26 and 28-40 |  |
| 8, second part | "neither a subclass of the other, each carrying its message and the fields `claim` and `reason`;" | shown | errors.js 4-12, 14-26, 28-40 |
| 8, last part | "the `TypeError` of clause 1 is the interpreter's own." | condition, the runtime's own: that the global name the lines throw at jwt_claims_set.js 72-72 is the engine's class |  |
| 9 | "Clauses 1 to 8 stand in the order the call runs them," | treatment |  |
| 10 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Claim`, `Tol`, `Key`, `Params`, `Asks`, `Outcome`: as given; `Params` and `Asks` hold one value each, the reading.
- `Tol.val` (clause 1 as a function): an undefined option is `some 0`, a number `some n`, another type `none`.
- The program `claimsWindow`, written from the source's control flow: the tolerance by `Tol.val`, the kind of "iat",
  the kind of "nbf" and its comparison `n > P.now + t` (the cited lines of 5.10.0 write `payload.nbf > now +
  tolerance`; those of 6.2.12 write the same comparison over local names), then the helper `expStep`: the kind of
  "exp", its comparison `e ≤ P.now - t` (5.10.0: `payload.exp <= now - tolerance`), the return. `expStep` is called
  from the two branches where "nbf" passed.
- The Prop `ClaimsWindow`, an inductive relation on outcomes written from the clauses, one constructor per exit, each
  carrying its own test and the passing of every earlier test, the clause number in each constructor's doc comment:
  `tolRefused` (1), `iatNotNumber` (3), `nbfNotNumber` (4), `nbfLate` (5), `expNotNumber` (6), `expPast` (7), `passes`
  (8). It states clause 1 through its own relation `TolReads : Tol → Int → Prop` (an undefined option reads as 0; a
  number reads as itself) and never calls `Tol.val`. `NbfPasses P t nbf` is "nbf absent, or a number at most the
  reading plus the tolerance". Clause 2's first half, that one reading serves both comparisons, is the same `P.now` in
  `nbfLate`, `expPast` and `passes`, and in `expNotNumber` through the helper `NbfPasses`; it is marked in the doc
  comments of `nbfLate` and `expPast`. Its second half, that the reading is taken after clause 1 and before any claim,
  is carried by `claimsWindowAsked` (the comment beside its read of `Q.now`), `claimsWindowRun_none` and
  `claimsWindowRun_other`.
- `inDomain` and `readingInRange` exactly as given, with their doc comments.

### The interface for the run

- `claimsWindowAsked Q iat nbf exp tol`: one match on `tol.val`, then one match on `Q.now`: a refused tolerance is
  `some Outcome.badTolerance` and reads no reading; past it, `none` gives `none` on every input, and `some n` gives
  `some (claimsWindow { now := n } iat nbf exp tol)`. The exits are not written a second time.
- `claimsWindowRun iat nbf exp tol now := claimsWindowAsked { now := now } iat nbf exp tol`. This node has no table:
  its one parameter is asked one question with no key, so the entry point takes the answer as an option in place of
  a table, `some n` being the one recorded row and `none` that row removed: the form of a parameter carried as an
  option. `ask` is written as given,
  with its doc comment; nothing in this node calls it, and `claimsWindowRun_sound` follows from
  `claimsWindowAsked_sound` with no lemma about a lookup.
- Where the entry point differs from a list of plain data: it takes this unit's own tagged kinds (`Claim` for each
  claim, `Tol` for the tolerance) and an `Option Int` reading, and decodes nothing. Those inductive kinds derive
  `Repr` and `DecidableEq`.
- The entry point `claimsWindowRun` reaches three other definitions of the file by name (`claimsWindowAsked`,
  `claimsWindow`, `expStep`) and `Tol.val` through the field notation `tol.val`. None of the five calls itself, and
  the file holds no `partial`, `termination_by` or `decreasing_by`.

### From the library's outcome to a constructor (by exact class, message, `claim` and `reason`, never by subclass)

- `badTolerance`: exactly `TypeError` with the message "Invalid clockTolerance option type".
- `invalid k`: exactly `JWTClaimValidationFailed` with the message `"<k>" claim must be a number` for the claim `k`
  names (iat, nbf or exp), `claim` that claim and `reason` "invalid".
- `notYet`: exactly `JWTClaimValidationFailed` with the message `"nbf" claim timestamp check failed`, `claim` "nbf"
  and `reason` "check_failed".
- `expired`: exactly `JWTExpired` with the message `"exp" claim timestamp check failed`, `claim` "exp" and `reason`
  "check_failed".
- `returned`: the returned object, equal by value to the parsed payload.

Any other outcome (another class, another message, another field value) maps to no constructor and is a
disagreement.

### From a call to the entry point's arguments (by `typeof`, never by truth value)

- A member not in the payload is `Claim.absent`; a member of type number whose value is an integer is `Claim.num n`
  (minus zero is `Claim.num 0`); a member of any other type is `Claim.other`.
- A `clockTolerance` left out or undefined, as in a call with `options` left out, is `Tol.absent`; of type number,
  `Tol.num n`; of a type that is none of string, number and undefined, `Tol.other`.
- The last argument is `some` of the recorded reading, or `none` where clause 1 refused and no reading was taken.

### The reading

The node holds no case and no run. Where this section and the two before it speak of a case, a record or a run,
they say what one would hold.

- Its type and form. The reading is `Math.floor` of a `Date`'s time value, a number, divided by 1000: an integer of
  whole seconds, the model's `Int`; the stand-in for the clock is a `Date`, the type `new Date()` gives, and a case on
  the real clock shows it.
- Its count. The validator reads the clock once in a call whose tolerance clause 1 accepts (5.10.0 line 75, 6.2.12
  line 80) and not at all otherwise, and the model takes that one reading, so a case records at most one reading and
  no answer is given by occurrence.
- Its bound. `readingInRange` holds a recorded reading between minus and plus 8640000000000, the whole seconds of
  the largest time value a `Date` holds, so every reading a `Date` can give is inside it and the cases sit on both
  ends. The kernel evaluates it on each case's recorded reading, and a case whose reading fails it is outside the
  environment in which agreement is claimed and is no agreement. The join and every named theorem hold for every
  integer reading and carry no hypothesis on it, so no theorem names `readingInRange` and it has no theorem of its
  own to prove. The `theorems` block of CITATION.json has no key for such a second predicate, so it lists none for
  it.
- Set or observed. In every case but those on the real clock and those clause 1 refuses, a run sets the reading
  through `currentDate`, and the Not established item on the set reading says that it is set and not observed.

### The domain

`inDomain iat nbf exp tol` (named as `theorems.domain`): each number claim and a number tolerance lie between minus
and plus 2 to the 52; an absent claim, a claim that is not a number, an undefined tolerance and a tolerance of
another type are not bounded. It reads the input alone. The join carries no hypothesis on the input, so the domain
has no theorem of its own. Four conjuncts, four Not established items (iat, nbf, exp, tolerance), plus one for the
reading's bound, which `readingInRange` holds.

Thresholds inside the bounds: the not-before claim against the reading plus the tolerance (clause 5: equal passes,
one above refuses), and the expiry claim against the reading minus the tolerance (clause 7: equal refuses, one above
passes).

### Constants

2 to the 52 (4503599627370496), 2 to the 53 (9007199254740992) and 8640000000000 (8.64 times 10 to the 15
milliseconds divided by 1000) were recomputed with the host's interpreter, `Python 3.14.8 (main, Oct  1 2026,
15:42:08) [GCC 13.3.0]`, standard library only, which also confirmed that 2 to the 52 plus 8640000000000 is below 2
to the 53. No other constant or example value enters the node. No table is transcribed by hand from a data file.

## The theorems (all closed; axioms at most `propext` and `Quot.sound`)

Eight proof lines close a side goal by `simp`, that two constructors of `Claim` differ: lines 232, 233, 237, 239, 242,
243, 247 and 249, all in `claimsWindow_holds`, which is one half of the join and is not named in the theorems block of
`CITATION.json`. The word `decide` stands in the file only inside `inDomain` and `readingInRange`, where it turns a
comparison with a bound into a `Bool`. The file declares no instance and no attribute.

Under `variable (P : Params) (Q : Asks) (iat nbf exp : Claim) (tol : Tol)`:

```lean
theorem claimsWindow_iff (o : Outcome) :
    claimsWindow P iat nbf exp tol = o ↔ ClaimsWindow P iat nbf exp tol o

theorem claimsWindowAsked_sound (o : Outcome) (h : claimsWindowAsked Q iat nbf exp tol = some o)
    (hA : Agrees Q P) : claimsWindow P iat nbf exp tol = o

theorem claimsWindowAsked_total :
    claimsWindowAsked P.asks iat nbf exp tol = some (claimsWindow P iat nbf exp tol)

theorem claimsWindowRun_sound (now : Option Int) (o : Outcome)
    (h : claimsWindowRun iat nbf exp tol now = some o) (hC : Covers now P) :
    claimsWindow P iat nbf exp tol = o

theorem claimsWindowRun_none (h : tol ≠ Tol.other) : claimsWindowRun iat nbf exp tol none = none

theorem claimsWindowRun_other (now : Option Int) :
    claimsWindowRun iat nbf exp Tol.other now = some Outcome.badTolerance

theorem returns_iff :
    claimsWindow P iat nbf exp tol = Outcome.returned ↔
    ∃ t, (tol = Tol.absent ∧ t = 0 ∨ tol = Tol.num t) ∧ iat ≠ Claim.other ∧
      (nbf = Claim.absent ∨ ∃ n, nbf = Claim.num n ∧ n ≤ P.now + t) ∧
      (exp = Claim.absent ∨ ∃ e, exp = Claim.num e ∧ P.now - t < e)

theorem expired_iff :
    claimsWindow P iat nbf exp tol = Outcome.expired ↔
    ∃ t e, (tol = Tol.absent ∧ t = 0 ∨ tol = Tol.num t) ∧ iat ≠ Claim.other ∧
      (nbf = Claim.absent ∨ ∃ n, nbf = Claim.num n ∧ n ≤ P.now + t) ∧
      exp = Claim.num e ∧ e ≤ P.now - t

theorem absent_tolerance :
    claimsWindow P iat nbf exp Tol.absent = claimsWindow P iat nbf exp (Tol.num 0)

theorem widen_tolerance (t d : Int) (hd : 0 ≤ d)
    (h : claimsWindow P iat nbf exp (Tol.num t) = Outcome.returned) :
    claimsWindow P iat nbf exp (Tol.num (t + d)) = Outcome.returned

theorem invalid_iff (k : Key) :
    claimsWindow P iat nbf exp tol = Outcome.invalid k ↔
    tol ≠ Tol.other ∧
    ((k = Key.iat ∧ iat = Claim.other) ∨ (k = Key.nbf ∧ iat ≠ Claim.other ∧ nbf = Claim.other) ∨
     (k = Key.exp ∧ iat ≠ Claim.other ∧
       (nbf = Claim.absent ∨ ∃ n t, tol.val = some t ∧ nbf = Claim.num n ∧ n ≤ P.now + t) ∧
       exp = Claim.other))
```

Helper lemmas in the file: `tolReads_iff (tol : Tol) (t : Int) : TolReads tol t ↔ tol.val = some t`,
`tolReads_other (t : Int) : ¬ TolReads Tol.other t`, `claimsWindow_holds` (the program's outcome satisfies the
relation) and `claimsWindow_of_holds` (the relation determines the program's outcome); the join is the two together.
No theorem rests on an `example` or on evaluating a closed constant. Open goals: none.

The parameter, the clock's one reading, is a parameter of both the Prop and the program (`P.now`); no theorem
assumes any property of it.

## Not established

Each item is in CITATION.json's `not_established`, where each file is named by its full path inside the tarball.

- Not established: the clock: that the reading is `Math.floor` of the time value of `currentDate` or of `new Date()`
  divided by 1000, and that the time value of `new Date()` is the system's time in milliseconds since 1970; neither
  the interpreter's `Date` nor the division and the floor are modelled (the reading's expression: 5.10.0
  `dist/node/cjs/lib/jwt_claims_set.js` 74-75 with `dist/node/cjs/lib/epoch.js` 3; 6.2.12
  `dist/webapi/lib/jwt_claims_set.js` 4 and 80). Work that would establish it: a model of the time value and of the
  double division and floor, which would establish the reading from a given `Date`; the instant of `new Date()` is
  the host's, and a run can only record it.
- Not established: a number claim that is not an integer, or that is beyond 2 to the 53 in magnitude, where the parsed
  double may differ from the integer the text writes: the model's input holds an integer, and the interpreter's double
  comparison and arithmetic with a fraction are not stated. Work that would establish it: an input kind for a double
  with the interpreter's arithmetic and comparison stated, and cases.
- Not established: a `clockTolerance` that is a string, which each release reads through its own time-span parser
  (5.10.0 `dist/node/cjs/lib/secs.js`; 6.2.12 lines 15-21), or a number that is not an integer: the model's input holds
  an integer or no value. Work that would establish it: a node for the time-span parser of each release, composed with
  this one; an input kind for a double, and cases.
- Not established: a `currentDate` that is neither undefined nor a `Date` whose time value is a finite number: the
  model's reading is an integer, and the statement says nothing of such a call. Work that would establish it: an input
  kind for each, with a clause per release, and cases.
- Not established: the options this statement keeps undefined: `typ`, `requiredClaims`, `issuer`, `subject` and
  `audience`, whose tests come before the tolerance (5.10.0: 28-59; 6.2.12: 61-69), and the maximum-age option, whose
  presence test comes before the tolerance and whose two age tests come after the expiry test (5.10.0: 34-48 and
  95-104; 6.2.12: 64-68 and 86-92). Work that would establish it: the node of the claims-set validator's identity
  tests, and the node of its age tests, each composed with this one.
- Not established: a payload that is not a plain object, or bytes that are not the UTF-8 text of JSON: the validator
  raises `JWTInvalid` (5.10.0: 19-27; 6.2.12: 54-60, whose decoder is fatal on a malformed sequence) and the model
  has no outcome for it. Work that would establish it: a model of the UTF-8 decoder and of `JSON.parse` at the pinned
  Node.js release, and an outcome for the refusal.
- Not established: an `options` that is neither undefined nor a plain object whose members are data members (null,
  a value that is no object, an object with an accessor or an inherited member of an option's name), and a
  `protectedHeader` that is not a plain object: the model's input has no kind for either, and what the validator
  does with one is not stated; the validator reads its first option at 5.10.0 line 28 and at 6.2.12 line 61, and
  with every option of clause 0 undefined it does not read `protectedHeader`. Work that would establish it: an input
  kind for each, with a clause and cases.
- Not established: an `encodedPayload` that is not a `Uint8Array` of the runtime's own constructor, or a `currentDate`
  that is an object of a subclass of `Date` or carries a member of its own (a `getTime` among them): clause 0 leaves
  each out, since a cited line then runs code that is not the runtime's. Work that would establish it: a scope clause
  and cases.
- Not established: a process in which `Object.prototype` has gained a member named "iat", "nbf" or "exp" or by the name
  of an option the validator reads, or in which a global the cited lines read by name (`JSON.parse`, `Math.floor` and
  `Date` among them) was replaced by a function that answers otherwise, or in which the method `getTime` of the
  runtime's `Date.prototype` was replaced: the validator reads each claim and each option through its object, a member
  the object lacks being read from the prototype, and each global by name at every call, so that the kind absent of
  clause 0 is a member that reads as undefined (5.10.0: 21, 61, 75, 76, 79 and 87, `dist/node/cjs/lib/epoch.js` 3;
  6.2.12: 4, 23, 43, 56, 70 and 80). Work that would establish it: a scope clause and cases.
- Not established: when the validator is called: `jwtVerify` calls it only after the compact form has parsed, the
  header has been accepted and the signature has verified, and after the unencoded-payload refusal (5.10.0
  `dist/node/cjs/jwt/verify.js` line 12, after `compactVerify` at 8 and the refusal at 9-11, file sha256
  e9ea2b5711ff7307d78adccc69a96f1745b6569ac1716fa77f36c60729d8e8ad; 6.2.12 `dist/webapi/jwt/verify.js` line 8, after
  `verifyCompact` at 5 and the refusal at 6-7, file sha256
  e015a18744717762a1f138d0f0a88a40d3b660bc46f76ddf8309b32987175bef); no clause is written from these lines or cites
  them, and this statement says nothing of that path or of the object `jwtVerify` returns. Work that would establish
  it: a node for the signed-value gate of each release, composed with this one.
- Not established: the payload object itself: the model's outcomes carry no payload, and the run compares the
  returned object and each exception's `payload` field with the parsed text by value. Work that would establish it:
  a field on the outcome and a model of the parse.
- Not established: the interpreter's own rules, which clauses 0 to 8 state or lean on and no cited line carries: that
  `typeof` gives "number" for a number and another text for a string, a boolean, null, an array and an object; that
  a member absent from the payload reads as undefined; that `JSON.parse` returns the double nearest the decimal text
  of a number; that `+`, `-`, `>` and `<=` on doubles that are integers of magnitude at most 2 to the 53, with a
  result of that magnitude, are the integers' own; that a member of `options` read twice gives the same value both
  times, as 5.10.0 reads the tolerance at line 61 and again at line 63 or 66, which holds of a data member of a plain
  object; the cited lines carry the operators, their meaning is the interpreter's at the release the run names, and
  neither release's `package.json` names the Node.js releases it runs on. Work that would establish it: a cited
  reading of ECMA-262 for these operations, or a model of them; for another Node.js release, the run repeated on it.
- Not established: the other builds of 5.10.0 (`dist/node/esm`, `dist/browser`): no line of them is cited, and the
  statement is of the cited files alone. Work that would establish it: a diff of each cited file against its twins
  after the import lines, recorded by sha256.
- Not established: that a reading a run sets is the reading the library takes: the run sets the reading through
  `currentDate`, so in every case but those it runs on the real clock the reading is set and not observed, and the
  reading the record gives is the driver's own `Math.floor` of the time value of the `Date` it passed, divided by
  1000, since the reading's expression of 6.2.12 is private to its module; no outcome shows the reading the library
  took. Work that would establish it: recording from the interpreter's own call events.
- Not established: an "iat" number claim below minus 2 to the 52 or above 2 to the 52: the theorems hold for every
  integer, and the bound is where agreement with the library is claimed; clause 3 reads only the claim's type, and
  the bound is the one the other claims have. Work that would establish it: a run and a kernel replay with larger
  integers, below 2 to the 53.
- Not established: an "nbf" number claim below minus 2 to the 52 or above 2 to the 52: the theorems hold for every
  integer, and the bound is where agreement with the library is claimed; it keeps the claim a double the parse gives
  exactly, and every count of seconds a `Date` holds lies inside it. Work that would establish it: a run and a kernel
  replay with larger integers, below 2 to the 53.
- Not established: an "exp" number claim below minus 2 to the 52 or above 2 to the 52: the theorems hold for every
  integer, and the bound is where agreement with the library is claimed; it keeps the claim a double the parse gives
  exactly, and every count of seconds a `Date` holds lies inside it. Work that would establish it: a run and a kernel
  replay with larger integers, below 2 to the 53.
- Not established: a tolerance below minus 2 to the 52 or above 2 to the 52: the theorems hold for every integer,
  and the bound is where agreement with the library is claimed; with the reading's bound it keeps the sum of clause 5
  and the difference of clause 7 below 2 to the 53, where the double arithmetic is exact. Work that would establish
  it: a model of the double arithmetic with rounding, and cases beyond the bound.
- Not established: a reading below minus 8640000000000 or above 8640000000000: the theorems hold for every integer,
  and the bound is where agreement with the library is claimed; `readingInRange` holds it over the recorded reading,
  and no conjunct of `inDomain` does, since the reading is an observation and no input; no `Date` gives a reading
  beyond it, since a `Date`'s time value lies within 8.64 times 10 to the 15 milliseconds of 1970. Work that would
  establish it: none for a reading a `Date` gives; for another source of the reading, a model of the double
  arithmetic with rounding and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

The input types the Lean cannot hold, each among the items above: a claim that is a number but not an integer (the
second item), a tolerance that is a string or a non-integer number (the third), a `currentDate` other than undefined or
a finite `Date` (the fourth), the other options defined (the fifth), a payload that is not a plain JSON object (the
sixth), an `options` or `protectedHeader` of another kind (the seventh) and an `encodedPayload` or a `currentDate` of
another class (the eighth).

## Conformance

Every `conformance` field in CITATION.json is empty and `validated_releases` is `[]`.
