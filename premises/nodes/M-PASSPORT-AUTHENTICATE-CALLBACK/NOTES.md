# M-PASSPORT-AUTHENTICATE-CALLBACK: a Lean model of passport's `authenticate` middleware with a callback

The model is `grammar/PassportAuthenticateCallback.lean`, namespace `Assure.PassportAuthenticateCallback`, which
imports nothing. Its surface is the middleware that `passport.authenticate(name, callback)` and
`passport.authenticate(name, options, callback)` return in passport 0.7.0 (`lib/middleware/authenticate.js`,
reached through `Authenticator.prototype.authenticate` in `lib/authenticator.js`), called once as
`middleware(req, res, next)` with a function for the callback: which strategy of the chain decides, what each of
the five actions a strategy may call (`success`, `fail`, `redirect`, `pass`, `error`) does to the chain, and what
reaches the callback, `next` or the response at the end.

The release is 0.7.0, pinned by its registry tarball (sha256
`f69294d05ec9e1ccad27dde98ef81e7240f321d61a4916d804e76750855267b5`, with the registry's sha512 integrity string beside
it in CITATION.json). Every cited file is a member of that tarball under its top directory `package/`:

| file | sha256 | lines |
| --- | --- | --- |
| `package/lib/middleware/authenticate.js` | `f4be28c135be975a64a82c550d9ea9830669db6c0a62471d1db17e8c8df31950` | 381 |
| `package/lib/authenticator.js` | `4528d758a1ead9d1c5cadb0d688404fe4d24ef9d4c495c26dd5bac41da5279f8` | 486 |
| `package/lib/framework/connect.js` | `04d67958d26ccfa6646fb0c7cd64c3c8b2dbf2551e01117e168688446670dcd0` | 22 |
| `package/lib/strategies/session.js` | `e3815b3a1d599ffcdfa033b98994d218dc8ec2d4e7f89c27948ce7f8b0907bbe` | 131 |
| `package/lib/index.js` | `92d4e1d825efa6cea3b89f80a0c14fde19c7c3bebe36c0718568f5bea4ec40c6` | 24 |

## The statement

Clause 0 sets the scope; clauses 1 to 11 stand in the order the two calls run them. Each clause's citations, for
release 0.7.0, follow it (a range with no file named is of `package/lib/middleware/authenticate.js`).

- **C0.** The statement speaks of a call authenticate(name, callback) or authenticate(name, options, callback), made on an Authenticator, of the method that the package's authenticator module defines under the name authenticate on the prototype of its constructor, followed by one call middleware(req, res, next) of the function that call returns. The first of those two calls is the factory call and the second is the middleware call; the middleware is the function the factory call returns; an attempt is one call that the middleware's lines make of their inner function attempt, with a position of the chain; and the run is the time from the start of the middleware call to its end or, where it is later, to the end of the last call of a function that the middleware's own lines define. The Authenticator is the object the package's main module exports, or an object made by new from the constructor that module exports under the names Passport and Authenticator and from no subclass of it; from the return of its constructor to the end of the run, the members use, authenticate and _strategy, read on it, are the functions that the authenticator module's lines define on the constructor's prototype, its member _framework is as last assigned while the constructor ran, which is the object the package's framework module's function returned, whose member authenticate is the function the package's middleware module exports, its member _strategies is the object the constructor's lines made, which this statement calls the registry, and its member _sm, which the middleware's lines read and hand to the request, is a data member as the lines of init, which the constructor calls, assigned it. The first argument, name, is a string or an array of strings; a string, wherever this statement says one, is a JavaScript primitive string, taken by its code points; and an array of strings is an array as an array literal makes one, whose length and members are the same at every moment from the factory call to the end of the run, each position below its length holding an own data member that is a string. The factory call has two arguments, name and callback, or three, name, options and callback; callback is a function; options, where it is given, is an object that is no function; and the options, wherever this statement says them, are that object where it is given and otherwise the empty object the factory's lines put in its place. The middleware call has three arguments: req, the request, a plain object, which is an extensible object as an object literal makes one, whose own members are writable data members and whose prototype is the interpreter's object prototype; res, the response, an object; and next, a function. From the loading of the package's modules to the end of the run, the names the cited lines read from their own modules and from the interpreter's built-in names are bound as the package's own lines and the interpreter bind them, each replaced by nobody; the functions so bound are as those lines and the interpreter made them, Array with its member isArray, Object with its member create and Error among them, as are the methods push and map that the lines call on their own list of failures, and every read the middleware's lines make of a member of the object bound to IncomingMessageExt raises nothing; and the interpreter's object prototype, array prototype and string prototype each hold the members the interpreter gave them, as the interpreter made them, and no other. From the start of the run to its end, the registry's own members are these data members and no other: under the name session, the session strategy that the lines of init, which the constructor calls, registered; and, under each name with which use(name, strategy) was called on the Authenticator after its constructor returned and before the middleware call, the strategy handed to the last such call with that name, which is the registered strategy under that name. Each such call of use had two arguments, a name that is a string and is not empty and a strategy that is an object; no such name and no name of the chain is session; and no such name and no name of the chain is the name of a member the registry inherits from the interpreter's object prototype, of which constructor is one. What is supplied from outside the cited lines stands at these places: the callback and next, which the cited lines call as functions; in an attempt at a name under which the registry holds a registered strategy, the strategy of the attempt, which is the object the lines make with that registered strategy as its prototype, on which they assign five functions of their own, the actions, as its members success, fail, redirect, pass and error, and whose member authenticate, the method, they then read and call as a method of that object with the request and the options; and the response, on which the lines of the action redirect assign the member statusCode, read the member setHeader twice and the member end once, and call what each of those three reads gives as a method of the response. At each place the statement speaks of whatever stands there during the run, through its answers alone, on these conditions: it is read and called as the cited lines read and call it; the making of the strategy of an attempt and the five assignments on it raise nothing and leave it holding the five actions as its own members under those five names; the read of the method raises nothing and gives a function, and the call of the method returns; in each attempt that makes a strategy, exactly one of its five actions is called, exactly once, on the turn of the method's call or on a later one, and that is the call clauses 4 to 8 speak of where they say that it calls an action; where the run makes more than one attempt with one registered strategy, each of them is answered by the same action with the same values; the assignment of statusCode raises nothing and leaves the response holding the assigned value as its member statusCode; each of the three reads on the response raises nothing and gives a function, and each of the two calls of setHeader returns; and no code that stands at a place, nor any code it sets going, assigns or removes a member of the registry, changes an array given as name, or rebinds or changes a name, a function or a prototype this clause fixes. Each value handed to an action is undefined, null, a boolean, a number that is an integer other than minus zero, a string, or an object that is no function; an argument an action is not handed is taken as undefined; and an object is taken by its identity. Where a clause says that the callback, next or end is called or is not called, or that a header is set, it speaks of the calls the cited lines themselves make at those places, a header being set by a call of setHeader with the header's name and its value; what the code standing at the callback, at next or at a member of the response does when it is called is not stated. Clauses 1 to 11 stand in the order the two calls run them: clause 1 speaks of the factory call's reading of name and of the first attempt, clauses 2 to 8 speak of one attempt at the position the chain has reached, and each of clauses 9 to 11 speaks of the end of a chain whose every attempt that made a strategy called fail. Code that, in the time for which this clause fixes it, rebinds or changes a name, a function or a prototype this clause fixes, a member of the Authenticator this clause names, an array given as name or the members of the registry, a call of use during the run among it, is left out, whatever it changes and on whatever turn it runs. Each sentence of this clause that says something is so of a call it names, of the process those calls are made in, or of an answer one of them is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of a factory call, and the one middleware call that follows it, of which each is so, and says nothing of any other. (70-75; 94-94; 95-102; 378-379; `package/lib/authenticator.js` 12-21; `package/lib/authenticator.js` 33-37; `package/lib/authenticator.js` 57-66; `package/lib/authenticator.js` 98-101; `package/lib/authenticator.js` 171-173; `package/lib/framework/connect.js` 4-5; `package/lib/framework/connect.js` 16-22; `package/lib/strategies/session.js` 56-56; `package/lib/index.js` 2-2; `package/lib/index.js` 11-11; `package/lib/index.js` 16-17)
- **C1.** The chain is `name` as given when it is an array and the array of `name` alone otherwise, the flag `multi` being true exactly in the first case, and the first attempt is at position 0 with no failure recorded. (77-77; 89-92; 105-105; 379-379)
- **C2.** When the chain holds no name at the position reached, or holds there the empty string, which is the one string the interpreter reads as false so that `!layer` is true, the chain ends and clause 9, 10 or 11 decides with the failures recorded so far, and names after that position are never tried. (180-183)
- **C3.** Otherwise, when the registry holds no strategy under the name, `next` is called with one argument, an `Error` whose message is `Unknown authentication strategy "` followed by the name and then by `"`, the callback is not called, and the failures recorded so far are dropped. (188-193; `package/lib/authenticator.js` 478-480)
- **C4.** Otherwise the strategy is an object whose prototype is the one registered by the last `use` under that name, its `authenticate` method is called with `req` and the options, and when it calls `success(user, info)` the callback is called with exactly the three arguments null, `user` and `info`, whatever `user` is. (192-192; 195-195; 220-223; 378-378; `package/lib/authenticator.js` 57-66; `package/lib/authenticator.js` 478-480)
- **C5.** When it calls `fail(challenge, status)`, one failure is recorded, whose challenge is undefined and whose status is the given challenge when `typeof challenge` is `number`, and which holds the two given values otherwise, and the next attempt starts at the next position. (305-315)
- **C6.** When it calls `redirect(url, status)`, the response's `statusCode` is set to `status` when it is none of undefined, null, false, 0 and the empty string and to 302 otherwise, the headers `Location` and `Content-Length` are set to `url` and to the string `0` in that order, `end` is called with no argument, and neither the callback nor `next` is called. (327-343)
- **C7.** When it calls `pass()`, `next` is called with no argument and the callback is not called. (354-356)
- **C8.** When it calls `error(err)`, the callback is called with exactly one argument, `err`, and `next` is not called. (368-374)
- **C9.** At the end of a chain from a name that was no array, with a failure recorded, of which such a chain holds exactly one, the callback is called with exactly the four arguments null, false, the first recorded failure's challenge and its status. (107-110)
- **C10.** At the end of a chain from a name that was no array, with no failure recorded, which happens exactly when that name is the empty string, reading the challenge of the missing first failure throws a `TypeError` out of the middleware call and neither the callback nor `next` is called. (107-110; 180-183)
- **C11.** At the end of a chain from an array, the callback is called with exactly the four arguments null, false, the array of the recorded challenges and the array of the recorded statuses, each in the order the failures were recorded, both empty when none was. (107-108; 111-114)

Lines 95-102 of `lib/middleware/authenticate.js` (members set on `req`, and `passport._sm` copied onto it) run on
every call before the first attempt and decide nothing in this scope; clause 0 cites them for the request and the read
of `passport._sm` (see the Not established item on what the call does to `req`). The `require` of `http` at line 4 is
used only after line 117, outside this scope.

### What was held against the cited lines

Each clause was read against the lines its citations name, all of `package/lib/middleware/authenticate.js` but
where another file is named.

- Clause 2 was read against lines 180-183: at line 183 `!layer` is true for the empty string, the one string the
  interpreter reads as false, and that ends the chain.
- Clause 3 was read against lines 188-193 and lines 478-480 of `lib/authenticator.js`: the clause quotes the
  message as line 193 builds it, `Unknown authentication strategy "` followed by the name and then by `"`.
- Clause 8 was read against lines 368-374: line 368 opens the function the middleware sets as the strategy's
  `error` action and line 374 closes it; line 370 returns the callback's call, so line 373, the call of `next`
  with the error, is not reached when a callback is given.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of a call the clause names, of the process those calls are made in, or of an answer one of them is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer one of those calls is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the two calls run them is shown by the clauses' own cited lines together. The lines were read from lib/middleware/authenticate.js 1-10 and 70-381, lib/authenticator.js 1-75, 96-102, 165-175 and 470-486, lib/framework/connect.js 1-22, lib/index.js 1-22 and lib/strategies/session.js 40-62 of the pinned 0.7.0 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call authenticate(name," | condition, explicit: the two calls the statement speaks of; their heads are at authenticator.js 171-173 and authenticate.js 70-75 and 94-94 |  |
| 2 | "The first of those two calls is the factory call and the second is the middleware call;" | definition, an attempt opens at authenticate.js 180-183, and the lines call it at 305-315 and 378-379 |  |
| 3 | "The Authenticator is the object the package's main module exports," | condition, what the factory call is made on, and the process; the making is at index.js 2-2, 11-11 and 16-17, authenticator.js 12-21, 33-37, 57-66, 98-101, 171-173 and 478-480 and connect.js 4-5 and 16-22; the read of _sm is at authenticate.js 95-102 |  |
| 4 | "The first argument, name, is a string or an array of strings;" | condition, what the factory call is handed; what a string means is a definition; the reads are at authenticate.js 89-92, 180-183 and 188-193 and authenticator.js 478-480 |  |
| 5 | "The factory call has two arguments, name and callback," | condition, what the factory call is handed; what the options mean is a definition; the lines that put an empty object in their place are authenticate.js 70-75 |  |
| 6 | "The middleware call has three arguments: req," | condition, what the middleware call is handed; what a plain object means is a definition; the reads and assignments on the request are at authenticate.js 95-102 |  |
| 7 | "From the loading of the package's modules to the end of the run," | condition, the process, and the interpreter's own |  |
| 8 | "From the start of the run to its end," | condition, the process; the registering lines are authenticator.js 33-37 and 57-66 and session.js 56-56 |  |
| 9 | "Each such call of use had two arguments," | condition, what the calls of use were handed; that constructor is such a name is the interpreter's own |  |
| 10 | "What is supplied from outside the cited lines stands at these places:" | shown, that these are the places is a definition | authenticate.js 70-75, 107-110, 111-114, 188-193, 195-195, 220-223, 305-315, 327-343, 354-356, 368-374 and 378-379 and authenticator.js 478-480 |
| 11 | "At each place the statement speaks of whatever stands there during the run," | condition, explicit: what an answer is |  |
| 12 | "Each value handed to an action is undefined," | condition, what an answer is; that a missing argument is taken as undefined and that an object is taken by its identity are treatments |  |
| 13 | "Where a clause says that the callback," | treatment, what it is for a header to be set is a definition |  |
| 14 | "Clauses 1 to 11 stand in the order the two calls run them:" | treatment |  |
| 15 | "Code that, in the time for which this clause fixes it," | condition, the process, explicit in what it leaves out |  |
| 16 | "Each sentence of this clause that says something is so of a call it names," | treatment |  |

## The model

Types, as the Lean file writes them: `Val` (undefined, null, a boolean, an integer number, a string by its code
points, an object by identity), `Val.truthy` (the truth value `||` reads), `Action` (the one action a registered
strategy's method calls, with its values), `Name` (`single` for a string, `many` for an array), `Outcome`, and
`strategyFor` (the action of the last `use` under a name, `none` where no `use` named it). A string is `List Nat`, a
number `Int`; the model's `reg` is the list of the case's `use(name, strategy)` calls in order, each a name and the
action its strategy calls.

The program follows the control flow of the cited lines:

- `recordFail c s` is the record line 313 pushes after lines 306-309: `(Val.undef, Val.num n)` for a challenge
  `Val.num n`, `(c, s)` otherwise.
- `endChain multi failures` is `allFailed` with a callback (lines 107-116): `failedAll` of the two mapped lists
  when `multi`; otherwise `threw` with no failure and `failedOne` of the first failure's two values with one or
  more, the first being all that line 110 reads.
- `attempt reg multi names failures` is `attempt(i)` (lines 180-379); it calls itself on the tail of the list of
  names it matches, the failures an accumulator appended at the end: no name left, or the empty name, ends the chain; then
  `strategyFor`; then the action. The redirect status is `s` where `s.truthy` and `Val.num 302` otherwise.
- `authenticate reg name` is the cast of lines 89-92 then the first attempt (line 379) with no failure.

The Prop states the registry in its own words and does not call `strategyFor`:

- `Registered reg n a`: there are `pre` and `post` with `reg = pre ++ (n, a) :: post` and no entry of `post`
  named `n` (clause 4). `Unknown reg n`: no entry of `reg` is named `n` (clause 3).
- `Falsy`: five constructors, undefined, null, false, 0 and the empty string (clause 6). It does not call
  `Val.truthy`; the lemma `falsy_iff` proves `Falsy v ↔ v.truthy = false`.
- `Recorded c s r`: two constructors, a number challenge and any other challenge (clause 5).
- `Ends multi failures o`: one constructor each for clauses 9, 10 and 11. The constructor of clause 9 takes any
  failure list that is not empty and reads its first failure, as line 110 reads `failures[0]`.
- `Chain reg multi names failures o`: two constructors for clause 2 (no name left; the empty name at the head),
  one each for clauses 3, 4, 7 and 8, two for clause 6 (status kept; status replaced by 302), and one that
  carries a `fail` on to the rest of the chain (clause 5); each constructor of clauses 3 to 8 carries its own
  test and that the name is not empty.
- `Authenticates reg name o`: a single name is `Chain reg false [n] [] o`, an array `Chain reg true ns [] o`
  (clause 1).

Clause 2's test is `n = []` in the Prop and in the program alike.

The file's declarations stand in this order: the types with `Val.truthy` and `strategyFor`; the program
(`recordFail`, `endChain`, `attempt`, `authenticate`); the Prop's helpers and `Authenticates`; twelve lemmas, nine of the join and one each
of `threw_iff`, `all_fail_many` and `redirected_truthy`; `authenticate_iff`; `ask` and `authenticateRun`; `authenticateRun_sound`, `threw_iff`,
`halts_at_first`, `all_fail_many` and `redirected_truthy`; then `nameOk`, `Val.ok`, `Action.ok` and `inDomain`.

## Parameters

None in the Lean. What stands at clause 0's places (the callback, `next`, the strategy of an attempt, the response)
enters as the case's own inputs, through the answers clause 0 names, and the registry read is the library's property
read on the registry object, which clause 0 and the domain keep to names the object does not inherit. So this node has
no asked program: CITATION.json leaves out `asked`, `asked_sound` and `asked_total`, and the entry point is `some` of
the program. The function `ask` (the first row whose key equals the question; no row, `none`) is in the Lean file and
nothing in the node calls it.

The entry point `authenticateRun : List (List Nat × Action) → Name → Option Outcome` takes this node's own `Name`,
`Action` and `Val` and decodes nothing.

The list of called names this node holds, for the frame of the exported function that makes the middleware
(lines 70-92), for the middleware's own frame, for `attempt`, for `allFailed` and for each action:
`Array.isArray`, the library's own inner functions `attempt` and `allFailed`, the registry read `_strategy`,
`Object.create`, the strategy's `authenticate`, `push` and `map` on the failure list with the two functions
given to `map` at lines 112-113, `Error`, the callback, `next`, and the methods `setHeader` and `end` of `res`.

## Outcomes: what the real middleware does for each constructor

- `unknownStrategy n`: `next` called once with one argument, an object of class exactly `Error` whose message is
  `Unknown authentication strategy "` followed by the name n and then by `"`; the callback and `end` not called.
- `succeeded u i`: the callback called once with exactly three arguments, null, u and i, an object compared by
  identity.
- `redirected s u`: `statusCode` equal to s, `setHeader` called twice, with `Location` and u and then with
  `Content-Length` and the string `0`, `end` called once with no argument, and neither the callback nor `next`
  called.
- `passed`: `next` called once with no argument.
- `errored e`: the callback called once with exactly one argument, e.
- `failedOne c s`: the callback called once with exactly four arguments, null, false, c and s.
- `failedAll cs ss`: the callback called once with exactly four arguments, null, false and two arrays whose
  members are cs and ss in order.
- `threw`: a `TypeError` thrown out of the middleware call, with nothing else called.

An undefined argument counts as given where the callback's `arguments.length` counts it: the counts above are
those the cited calls pass.

The map from a call to the entry point's arguments: a string name is `Name.single` of its code points, an array
`Name.many` of its members; each `use` call in order is one entry of the registry, its strategy's action written
as the `Action` constructor of the action it calls with the values it passes, a value left out being `Val.undef`;
an object of the case is `Val.obj k`, the k-th object the case made.

## Theorems (each over every input it names; the axioms are at most propext, Quot.sound, Classical.choice)

With `variable (reg : List (List Nat × Action)) (name : Name)`:

```lean
theorem authenticate_iff (o : Outcome) :
    authenticate reg name = o ↔ Authenticates reg name o

theorem authenticateRun_sound (o : Outcome) (h : authenticateRun reg name = some o) :
    authenticate reg name = o

theorem threw_iff : authenticate reg name = Outcome.threw ↔ name = Name.single []

theorem halts_at_first (l : List Nat) (rest : List (List Nat)) (a : Action) (hl : l ≠ [])
    (ha : strategyFor reg l = some a) (hf : ∀ c s, a ≠ Action.fail c s) :
    authenticate reg (Name.many (l :: rest)) = authenticate reg (Name.many [l])

theorem all_fail_many (ns : List (List Nat))
    (h : ∀ l ∈ ns, l ≠ [] ∧ ∃ c s, strategyFor reg l = some (Action.fail c s)) :
    ∃ cs ss, authenticate reg (Name.many ns) = Outcome.failedAll cs ss ∧
      cs.length = ns.length ∧ ss.length = ns.length

theorem redirected_truthy (s u : Val) (h : authenticate reg name = Outcome.redirected s u) :
    s.truthy = true
```

The join carries no hypothesis on the input. Twelve lemmas stand in the file between `Authenticates` and `authenticate_iff`, each with its full
statement. The proof of `authenticate_iff` names `attempt_chain` and `chain_attempt`, and the proofs of those two name,
between them, `strategyFor_none_iff`, `strategyFor_some_iff`, `falsy_iff`, `recordFail_recorded`, `recorded_eq`,
`endChain_ends` and `ends_eq`: nine of the twelve. The other three, `attempt_many_not_threw`, `attempt_all_fail` and
`attempt_redirected_truthy`, are named by the proofs of `threw_iff`, `all_fail_many` and `redirected_truthy`, one each, and
by the proof of no other theorem of the file. The twelve:
`strategyFor_none_iff` (`strategyFor reg n = none ↔ Unknown reg n`), `strategyFor_some_iff`
(`strategyFor reg n = some a ↔ Registered reg n a`), `falsy_iff`, `recordFail_recorded`, `recorded_eq`,
`endChain_ends`, `ends_eq`, `attempt_chain` (the program's outcome is a `Chain` outcome, for every failure list),
`chain_attempt` (a `Chain` outcome is the program's, by induction on the derivation),
`attempt_many_not_threw`, `attempt_all_fail` (with any failures recorded, the lengths are the recorded count plus
the names left) and `attempt_redirected_truthy`. The file holds no `example`. No goal is open: every theorem
above has its proof in the file.

Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
`omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands,
or where a term `rfl` proves an equation in which no variable stands. A line whose goal or hypothesis holds a variable
is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a hypothesis is
read by that hypothesis. The lines by that rule are 7, in 6 of the file's 18 theorems (line numbers are those of
`grammar/PassportAuthenticateCallback.lean`): in `falsy_iff`, 257 (`simp` closes five goals in which no variable
stands, each the truth value of one literal value); in `recordFail_recorded`, 279 (`simp` closes a goal whose only
name its own quantifier binds: the undefined value is no number), 280 (`simp` closes a goal whose only name its own
quantifier binds: the null value is no number); in `ends_eq`, 303 (`simp` closes `endChain false [] = Outcome.threw`,
one of the three goals that line's case split leaves); in `chain_attempt`, 349 (`rfl` closes `true = true`); in
`attempt_many_not_threw`, 373 (`simp` closes `Outcome.passed ≠ Outcome.threw`); in `threw_iff`, 468 (`simp` closes
`¬Outcome.passed = Outcome.threw`). That is seven lines of the file's 530. Of those theorems, the theorems block of
`CITATION.json` names none and does not name `falsy_iff`, `recordFail_recorded`, `ends_eq`, `chain_attempt`,
`attempt_many_not_threw` and `threw_iff`; the proofs that name `falsy_iff` are those of `attempt_chain` and
`chain_attempt`; the proofs that name `recordFail_recorded` are those of `attempt_chain`; the proofs that name
`ends_eq` are those of `chain_attempt`; the proofs that name `chain_attempt` are those of `authenticate_iff`; the
proofs that name `attempt_many_not_threw` are those of `threw_iff`; the proofs that name `threw_iff` are those of no
other theorem of the file. Beside the list, a goal in which no variable stands closed otherwise: lines 260, 261, 265,
269, 273 and 298 (`exact` with a constructor, naming no hypothesis, in `endChain_ends` and `falsy_iff`) and line 328
(`exact` closes the goal `False` from the hypothesis `false = true`, in which no variable stands, in `attempt_chain`).
Not listed: of the 98 lines that hold a tactic step of the five words (`simp` on 78, `rfl` on 4, `cases` on 19,
`omega` on 2, five lines holding two of the words; no line holds a tactic `decide`), the other 91, each of which
closes only goals or hypotheses in which a variable stands, is read by a hypothesis that holds one, or closes nothing
(`simp` on 72, of which 31 close nothing; `rfl` on 3; `cases` on 17, of which 1 closes nothing; `omega` on 2; three
lines holding two of the words), lines 207 and 221 among them, where `simp` at a hypothesis in which a variable stands
closes the goal `False`; and the 3 lines that hold a term `rfl`, each of which proves an equation in which a variable
stands. The list was made from one listing of the file's proof steps by the checker itself (Lean 4.35.0), held against
the rule by a program; neither the listing nor the program is a file of the tree. Not established: that the list is
whole. Work that would establish it: the listing and the program that holds it kept in the tree under the tree's own
gate, or a second read of the file against the rule.

The definitions the entry point `authenticateRun` reaches through other definitions of the file, in the file's
order: `Val.truthy`, `strategyFor`, `recordFail`, `endChain`, `attempt`, `authenticate`. `strategyFor` calls itself
on the tail of the list it matches, and `attempt` calls itself on the tail of the list of names it matches;
`Val.truthy`, `recordFail`, `endChain`, `authenticate` and `authenticateRun` do not call themselves. With its
comments removed the file holds `partial`, `termination_by`, `decreasing_by` and `let rec` 0 times each.

## The domain

`inDomain reg name` reads the input alone: at most 16 registrations, each under a name
of `nameOk` with an action of `Action.ok`; the first argument one name, or an array of at most 16 names, each
the empty string or a name of `nameOk`. `nameOk`: one to 32 code points, each a lowercase ASCII letter, a digit or
the hyphen, not `session` and not `constructor`. `Val.ok`: a number between minus and plus 2 to the 53 less one;
a string of at most 256 code points, none above 1114111 and none a surrogate. The join carries no hypothesis on
the input, so the domain has no theorem of its own. Each conjunct has its Not established item below.

The constants agree with what the standard library of `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC
13.3.0]` gives: the code points of `session` (115, 101, 115, 115, 105, 111, 110) and of
`constructor` (99, 111, 110, 115, 116, 114, 117, 99, 116, 111, 114) with `ord`; 2 to the 53 less one
(9007199254740991); the code points of `a`, `z`, `0`, `9` and the hyphen (97, 122, 48, 57, 45); 1114111, and the
surrogate range 55296 to 57343 with its neighbours 55295 and 57344. The file holds no table from a data file.

Thresholds of the statement, each a pair of values on the two sides of a test of the cited lines: a `redirect`
status read as false against one read as true (0 and 1, the empty string and a string of one code point); a
`fail` challenge whose `typeof` is `number` against one whose `typeof` is not (0 and the string `0`); a name that
is the empty string against one of one code point; the end of the chain at its last name and one past it. Bounds
of the domain, each an edge of `inDomain`: 16 registrations, 16 names in a chain, a name of 32 code points, a
number at plus and at minus 2 to the 53 less one, a string of 256 code points, and the code points 1114111, 55295
and 57344. The node holds no case.

## Not established

- Not established: A name that is a strategy object, or an array holding one: line 189 of lib/middleware/authenticate.js then uses the object itself and the registry is not read. Work that would establish it: An input kind for a strategy object and cases.
- Not established: A name that is neither a string nor an array of strings (undefined, a number, an object, an array holding such a value): the model's input type Name holds strings only. Work that would establish it: An input kind for each and cases.
- Not established: A factory call without a callback, or with a callback the interpreter reads as false (undefined, null, false, 0, the empty string): success and the end of the chain then do the work of lines 225-292 and 118-177 of lib/middleware/authenticate.js, and error calls next with the error at line 373, none of which this statement states. Work that would establish it: The later nodes for the success path and the failure path, with this node's chain composed into them.
- Not established: A callback that the interpreter reads as true and that is no function (an object, a number other than 0, a string that is not empty): the tests at lines 108, 221 and 369 take it for a callback, and the call of it at line 110, 114, 222 or 370 is then the interpreter's call of a value that is no function, for which the model has no outcome. Work that would establish it: An outcome for that call, and cases.
- Not established: A function given in the place of options with a third argument after it: lines 71-74 of lib/middleware/authenticate.js make that function the callback, and the third argument is never read. Work that would establish it: A scope clause and cases.
- Not established: A strategy whose authenticate method calls no action, calls two or more, calls one twice, or throws: the model takes exactly one action per attempt. Work that would establish it: An outcome for each, and cases.
- Not established: A strategy that calls fail from inside a later attempt's turn, or any action after the middleware's outcome: the chain's attempts share one failure list, and each attempt's fail starts the attempt after its own position, whatever the chain has done since. Work that would establish it: A model of the turns and cases.
- Not established: A strategy whose authenticate method does not call the same action with the same values each time it is called (one that counts its calls, or reads the request), where a chain tries its name twice or the case registers it under two names: the model's registry holds one action for a registration. Work that would establish it: An input kind that gives a strategy's action by call, and cases.
- Not established: A registry reached otherwise than by calls of use(name, strategy) made before the middleware is called: a strategy removed by unuse (lib/authenticator.js 82-85), one registered by the one-argument use(strategy) under its own name member (lib/authenticator.js 58-61), or a registration or a removal made while the chain runs, which line 192 of lib/middleware/authenticate.js would read at the next attempt. Work that would establish it: Input kinds for these changes of the registry, and cases.
- Not established: A number that is not an integer of the interpreter's numbers (a fraction, NaN, minus zero, the infinities), a BigInt, a symbol and a function given to an action: the model's values, of its type Val, hold none of them; typeof of a BigInt is not number and minus zero and NaN are read as false at line 339. Work that would establish it: Input kinds for each, with the interpreter's typeof and truth value stated, and cases.
- Not established: req, res and next of other kinds: a res that is the interpreter's own http.ServerResponse, whose setHeader and end make checks of their own on the header values and the status code, which no cited line carries and this statement does not state; a req that is not a plain object. Work that would establish it: A statement of that class's checks, and cases.
- Not established: What the middleware call does to req: lines 95-102 of lib/middleware/authenticate.js set login, logIn, logout, logOut, isAuthenticated, isUnauthenticated and _sessionManager on every call; the model has no field for req. Work that would establish it: A field for the request's members on every outcome, and cases.
- Not established: The text of the TypeError of clause 10, which the interpreter builds: the model says only that one is thrown. Work that would establish it: The interpreter's text as data, at a pinned release.
- Not established: The object identity of the Error of clause 3 and of what reaches next: the model carries the name the message is built from. Work that would establish it: None needed beyond the outcome unknownStrategy, which is read by class and message.
- Not established: An Authenticator whose framework was replaced by framework(fw) (lib/authenticator.js 98-101), whose _strategy or _strategies was replaced, or a process in which String.prototype or Object.prototype gained a member named authenticate or a member under a name the case uses. Work that would establish it: A scope clause and cases.
- Not established: authorize, which reaches the same middleware through lib/authenticator.js 203-209 with its own framework member and options: the statement is of authenticate alone. Work that would establish it: A node for it.
- Not established: The interpreter's own rules, which clauses 0 to 11 state or lean on and no cited line carries: Array.isArray, typeof, the truth value ! and || read, Object.create, the property read of the registry object and its inherited members, the order of a call's arguments, and the TypeError of a property read on undefined; the cited lines carry the operators and the calls, and their meaning is the interpreter's; the library's own metadata allows Node.js 0.4.0 and later (package.json lines 50-52), and this node pins no release of the interpreter. Work that would establish it: A cited reading of that interpreter's source for these rules, or a model of them; for another interpreter release, the same reading of its source.
- Not established: That the middleware call names no function beyond the list of called names the node's notes give: this node has no parameter and holds no record of calls. Work that would establish it: The calls of a recorded execution, compared with that list; a name off it becomes a parameter.
- Not established: A registry of more than 16 registrations, a name registered twice counting twice (the conjunct reg.length <= 16 of inDomain): the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: Cases with larger registries, checked by the kernel.
- Not established: A strategy registered under the empty name (the conjunct n /= [] of nameOk on a registered name): use refuses it with an Error at lib/authenticator.js line 62, so no registry that clause 0 speaks of holds one. Work that would establish it: None for a registry built by use; a registry object changed some other way falls under the item on a replaced registry.
- Not established: A registered or chained name of more than 32 code points, or holding a code point other than a lowercase ASCII letter, a digit or the hyphen (the length and letter conjuncts of nameOk): the theorems hold for every list of naturals; the bound keeps every name off the members the registry object inherits, all of which but one hold an uppercase letter or an underscore. Work that would establish it: A statement of the registry object's inherited members, and cases with wider names.
- Not established: The name session, in the registry or in a chain (a conjunct of nameOk): the constructor registers the library's own session strategy under it (lib/authenticator.js 35, lib/strategies/session.js 56), whose method reads the request's session and is not one of the case's, so a chain that holds the name reaches that strategy unless the case registered one of its own under it, which line 64 of lib/authenticator.js lets it do; the domain leaves the name out whole, in the registry too. Work that would establish it: A node for that strategy, composed with this one, and cases in which the case's own strategy takes its place.
- Not established: The name constructor (a conjunct of nameOk): the registry object inherits a member of that name, a function, so the registry read finds a value where no use stored one and the call of its authenticate at line 378 of lib/middleware/authenticate.js throws. Work that would establish it: An outcome for the inherited members, and cases.
- Not established: A chain of more than 16 names (the conjunct ns.length <= 16 of inDomain): the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: Cases with longer chains, checked by the kernel.
- Not established: A number below minus 2 to the 53 plus one or above 2 to the 53 less one (the number conjuncts of Val.ok): beyond those two the interpreter's numbers no longer hold every integer, so the model's Int and the value the strategy passes could part. Work that would establish it: An input kind for the interpreter's numbers.
- Not established: A string of more than 256 code points, or holding a code point above 1114111 or a surrogate (55296 to 57343) (the string conjuncts of Val.ok): the model's code points and the interpreter's string units part on a lone surrogate, and the length bound is where agreement is claimed. Work that would establish it: A model of strings as the interpreter's units, and cases.
- Not established: Agreement of the release with the model on any input: the node lists no case and records no run. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: A call that clause 0 leaves out by its sentences on the Authenticator, on what the two calls are handed, on the names, on the registry, on the places and on other code: an Authenticator of a subclass, or one whose members the clause names were assigned after its constructor returned; a name that is a String object, or an array that is no array literal's array, has a position below its length with no own member, or changes during the run; a request that is no plain object; a registered strategy on which one of the five assignments raises or makes no own member, or whose method's read raises or gives no function; an attempt in which no action, or more than one, is called; a response on which the assignment of `statusCode` does not take, a read raises or `setHeader` raises; a name the clause fixes bound otherwise than the package's own lines and the interpreter bind it, or a prototype it fixes holding another member; and code that changes any of these during the run. Work that would establish it: A node whose clause 0 takes such a call, stated by the reads and the calls the cited lines make.

## Conformance

The node holds no case list and no run record: every conformance field in CITATION.json is empty or 0 and
`validated_releases` is `[]`.
