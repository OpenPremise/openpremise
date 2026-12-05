# M-PASSPORT-JWT-AUTHENTICATE: a Lean model of passport-jwt's `JwtStrategy.prototype.authenticate`

File: `grammar/PassportJwtAuthenticate.lean` (module `grammar.PassportJwtAuthenticate`, namespace
`Assure.PassportJwtAuthenticate`, no imports: core only). Library and release: `CITATION.json` (npm `passport-jwt`
4.0.1, the registry tarball, the cited files `package/lib/strategy.js` and `package/lib/helpers/assign.js`).
Proposed row: `ROWS.json`.

Surface: passport-jwt's strategy method JwtStrategy.prototype.authenticate (lib/strategy.js) on a request, for a strategy as its constructor returns it: the one call of the extractor given as the option jwtFromRequest, the truth test of its value, the stored key lookup (the key given as secretOrKey, or the caller's secretOrKeyProvider), the call of JwtStrategy.JwtVerifier with the value, the key and the options object the constructor gathered, and the call of the caller's verify callback with the payload, each exit by the strategy action it ends in (fail, error or success) or by the exception that leaves the method; with the constructor's lines that store what reaches verification: which of the options audience, issuer, algorithms, ignoreExpiration and jsonWebTokenOptions the verifier is handed, and whether the request is passed to verify.

The statement is of this release's text and of a call of the constructor followed by one call of the method on an
object whose prototype is the strategy that call returned; no other call is stated.

## The statement

A line or a range of the release given with no file named is of `lib/strategy.js`; a file of the release named without the archive's top directory is the member of that path under `package/`; ranges are 1-based and inclusive.

0. The statement speaks of a call new JwtStrategy(options, verify) of the constructor that the package's strategy module, as loaded, defines under the name JwtStrategy, a call that returns, followed by one call of the member authenticate, with a request and a second argument, on an object whose prototype is the object the constructor's call returned. The strategy, wherever this statement says it, is the object the constructor's call returned, the receiver is the object the method's call is made on, options and verify are the two arguments of the constructor's call, and the call, where no other is named, is the method's call. The constructor's lines assign to the strategy's member _jwtFromRequest the value they read from the member jwtFromRequest of options, to _verify the argument verify, to _passReqToCallback the value they read from the member passReqToCallback, to _secretOrKeyProvider the value they read from the member secretOrKeyProvider or, where the value they read from secretOrKey is truthy, the function of their own that clause 2 describes, and to _verifOpts the object that clause 1 describes; the extractor, verify, the stored key lookup and the options object of the clauses below are the values so assigned. Each assignment that the constructor's lines make to a member of the strategy stores the value written, and each read they make of _secretOrKeyProvider gives the value last written; the read of authenticate on the receiver gives the function that the strategy module's lines put under that name on the prototype of JwtStrategy; each read that the method's lines make of a member of the receiver raises nothing; and each such read of _jwtFromRequest, _secretOrKeyProvider, _verifOpts, _passReqToCallback and _verify gives the value that the constructor's lines last assigned to the strategy's member of that name. The argument options is a plain object in which jwtFromRequest is a function, and the argument verify is a function; either secretOrKey is a non-empty string and secretOrKeyProvider is absent or falsy, or secretOrKey is absent or falsy and secretOrKeyProvider is a function; jsonWebTokenOptions is absent, falsy, or a plain object whose own keys are strings, none of them __proto__, and whose values are each a string, an array of strings, a boolean or a non-negative integer number; audience, issuer and algorithms are each undefined or a value of those kinds; and ignoreExpiration, passReqToCallback, the request and the method's second argument are any values. A string, wherever this statement says one, is a JavaScript primitive string, read as its sequence of UTF-16 code units; a plain object is an object as an object literal makes one, whose members are data members and whose prototype is the interpreter's Object.prototype; and an array of strings is an array as an array literal makes one, holding strings alone. Every read that the cited lines make of one member of options gives one value, the read of secretOrKey that the function of clause 2 makes at its call among them. Of ignoreExpiration the constructor's lines keep the truth value alone; of passReqToCallback, which they assign as it is, the method's lines test the truth value alone; and the method's lines hand the request on, read no member of it, and do not read the method's second argument. From the loading of the strategy module to the call's end, which is the return of the strategy action the call ends in or the exception that leaves the method, the names the cited lines read are bound as follows, each replaced by nobody: JwtStrategy and assign, the function of the package's helper module, are what the package's own lines bound, and Error, TypeError, Object, its member prototype, the member hasOwnProperty of that prototype, the member call read on that function, the arguments object and the helper module's module object are the interpreter's own, each as the interpreter made it, Object.prototype holding no member but those the interpreter gave it. The parameters stand at these places: the extractor, the caller's provider, which is the stored key lookup where secretOrKey is absent or falsy, and verify are the functions the strategy holds under the members the constructor's lines assigned, as the method's lines read and call them on the receiver; the verifier is whatever stands at the member JwtVerifier of JwtStrategy when the method's lines read it there; the strategy actions fail, error and success are whatever stands at the members of those names of the receiver when the method's lines read them; and the callback of the stored key lookup and that of the verifier are the functions of the method's lines that each is handed as its last argument, as verified is the function of those lines that verify is handed as its last. At each place the statement speaks of whatever stands there during the call, through its answers alone, on these conditions: it is read and called as the cited lines read and call it; the extractor returns null, undefined or a string, or throws; the caller's provider either calls its callback once, with a truthy error, or with a falsy error and a key that is a string, and does not throw, or throws out of the call the method's lines make of it without calling it; the verifier is a function that calls its callback once and does not throw; verify either calls verified once and does not throw, or throws out of the call the method's lines make of it without calling verified; each strategy action is a function that returns; the extractor, the caller's provider, the verifier, verify and the strategy actions call no strategy action themselves; and nothing that stands at a place changes options, the options object of clause 1, a value either of them holds or a name this clause fixes. A falsy value is one the interpreter's truth test reads as false (false, 0, -0, 0n, NaN, the empty string, null and undefined), and every other value is truthy. Clauses 1 and 2 say what the constructor's call stored; clauses 3 to 12 stand in the order the call runs, clauses 9 to 11 and clause 12 being the two branches on what verify does, and each of clauses 4 to 12 speaks only of a call that no earlier clause has ended. From the start of the constructor's call to the call's end, code that changes options, the options object of clause 1, a value either of them holds or a name this clause fixes, code that runs between the two calls included, is left out, whatever it changes. Each sentence of this clause that says something is so of a call it names, of the process those calls are made in, or of an answer one of them is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of a call of the constructor, and the one call of authenticate that follows it, of which each is so, and says nothing of any other. (lib/strategy.js 28-28; lib/strategy.js 33-42; lib/strategy.js 48-48; lib/strategy.js 53-53; lib/strategy.js 58-68; lib/strategy.js 90-132; lib/helpers/assign.js 4-24.)

1. The options object handed to the verifier is a new object whose own keys are each own enumerable key of `jsonWebTokenOptions` (an empty object where that option is falsy) other than `audience`, `issuer`, `algorithms` and `ignoreExpiration`, with its value and in its order, and those four keys, holding the values of the top-level options `audience`, `issuer` and `algorithms`, undefined where absent, and the truth value of the top-level `ignoreExpiration`, whatever `jsonWebTokenOptions` holds under those four names. (lib/strategy.js 59-68; lib/helpers/assign.js 4-24.)

2. Where `secretOrKey` is given, the stored key lookup calls its callback once, with null and that string, and calls nothing else, and otherwise the stored key lookup is the caller's `secretOrKeyProvider`. (lib/strategy.js 33-42.)

3. The first step is one call of the stored extractor with the request, and an exception from it leaves `authenticate` as it was thrown, before any other call. (lib/strategy.js 93-93.)

4. When the extracted value is falsy (null, undefined or the empty string), `fail` is called once with a new `Error` whose message is "No auth token", and the method returns without calling the key lookup, the verifier or `verify`. (lib/strategy.js 95-97.)

5. Otherwise the stored key lookup is called with the request and the extracted value, and an exception from the caller's `secretOrKeyProvider` that leaves it before it calls back leaves `authenticate` as it was thrown. (lib/strategy.js 99-99.)

6. When the lookup calls back with a truthy error, `fail` is called once with that error. (lib/strategy.js 99-101.)

7. Otherwise `JwtStrategy.JwtVerifier` is called with the extracted value, the key the lookup called back with and the options object of clause 1, and when it calls back with a truthy error, `fail` is called once with that error. (lib/strategy.js 102-106.)

8. Otherwise `verify` is called with the request, the payload the verifier called back with and the function `verified` when `passReqToCallback` was truthy at construction, and with the payload and `verified` alone when it was falsy. (lib/strategy.js 58-58; lib/strategy.js 119-124.)

9. When `verify` calls `verified` with a truthy error, `error` is called once with that error. (lib/strategy.js 109-111.)

10. Otherwise, when the user it passes is falsy, `fail` is called once with the info it passes, undefined where it passes none. (lib/strategy.js 112-113.)

11. Otherwise `success` is called once with the user and the info it passes. (lib/strategy.js 114-116.)

12. When `verify` throws without calling `verified`, `error` is called once with the value it threw, which does not leave the method. (lib/strategy.js 119-119; lib/strategy.js 125-127.)

### What was held against the cited lines

Clause texts carry no line numbers; the ranges live in `citations`, one entry per range. Each clause was read
against these lines of the release (ranges 1-based and inclusive):

- C0: `package/lib/strategy.js` 28-28; `package/lib/strategy.js` 33-42; `package/lib/strategy.js` 48-48; `package/lib/strategy.js` 53-53; `package/lib/strategy.js` 58-68; `package/lib/strategy.js` 90-132; `package/lib/helpers/assign.js` 4-24.
- C1: `package/lib/strategy.js` 59-68; `package/lib/helpers/assign.js` 4-24.
- C2: `package/lib/strategy.js` 33-42.
- C3: `package/lib/strategy.js` 93-93.
- C4: `package/lib/strategy.js` 95-97.
- C5: `package/lib/strategy.js` 99-99.
- C6: `package/lib/strategy.js` 99-101.
- C7: `package/lib/strategy.js` 102-106.
- C8: `package/lib/strategy.js` 58-58; `package/lib/strategy.js` 119-124.
- C9: `package/lib/strategy.js` 109-111.
- C10: `package/lib/strategy.js` 112-113.
- C11: `package/lib/strategy.js` 114-116.
- C12: `package/lib/strategy.js` 119-119; `package/lib/strategy.js` 125-127.

Clauses 3 and 5 say that an exception leaves `authenticate` as it was thrown: lines 93 and 99 stand inside no
`try`, so the value thrown at either is the value that leaves the method. The control flow of lines 93, 95-97,
99-101, 104-106, 109-116 and 119-127 and the copy `assign` at `lib/helpers/assign.js` 4-24 (bound to that name at
`lib/strategy.js` line 5) are those the clauses state.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of a call the clause names, of the process those calls are made in, or of an answer one of them is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer one of those calls is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the calls run them is shown by the clauses' own cited lines together. The lines were read from lib/strategy.js 1-139 and lib/helpers/assign.js 1-24 of the pinned 4.0.1 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call new JwtStrategy(options, verify) of the constructor" | condition, explicit: the two calls the statement speaks of, the first a call that returns; the constructor's head is at strategy.js 28-28 and the method is strategy.js 90-132 |  |
| 2 | "The strategy, wherever this statement says it, is the object the constructor's call returned," | definition |  |
| 3 | "The constructor's lines assign to the strategy's member _jwtFromRequest" | shown, that the extractor, verify, the stored key lookup and the options object of the clauses are the values so assigned is a definition | strategy.js 33-42, 48-48, 53-53, 58-68 and assign.js 4-24 |
| 4 | "Each assignment that the constructor's lines make to a member of the strategy stores the value written," | condition, what the calls are handed, and the process: the receiver and the strategy, as the reads at strategy.js 33-42 and 90-132 find them |  |
| 5 | "The argument options is a plain object in which jwtFromRequest is a function," | condition, what the calls are handed |  |
| 6 | "A string, wherever this statement says one, is a JavaScript primitive string," | definition |  |
| 7 | "Every read that the cited lines make of one member of options gives one value," | condition, what an answer is; the reads are at strategy.js 33-42, 53-53 and 58-68 |  |
| 8 | "Of ignoreExpiration the constructor's lines keep the truth value alone;" | shown | strategy.js 58-68, 90-132 |
| 9 | "From the loading of the strategy module to the call's end," | condition, the process, and the interpreter's own; what the call's end is, is a definition |  |
| 10 | "The parameters stand at these places:" | shown, that these are the places the parameters stand at is a definition | strategy.js 33-42, 48-48, 53-53, 93-93, 96-96, 99-101, 104-106, 109-117, 119-127 |
| 11 | "At each place the statement speaks of whatever stands there during the call, through its answers alone, on these conditions:" | condition, explicit: what an answer is; the reads and calls are at strategy.js 93-93, 95-97, 99-101, 104-106, 109-117 and 119-127 |  |
| 12 | "A falsy value is one the interpreter's truth test reads as false" | definition, the interpreter's own |  |
| 13 | "Clauses 1 and 2 say what the constructor's call stored;" | treatment |  |
| 14 | "From the start of the constructor's call to the call's end, code that changes options," | condition, the process, explicit in what it leaves out |  |
| 15 | "Each sentence of this clause that says something is so of a call it names," | treatment |  |

## The model

- Types: `Val`, `KeySource`, `Options`, `VerifOpts`, `Pulled`, `KeyAns`, `Checked`, `Verdict`, `Outcome`, and the structures `Params` and `Asks`. A string is
  a `List Nat` of UTF-16 code units; a value the method hands on unchanged (the request, an error, a payload, a
  user, an info, a thrown value) is a `Nat` that names it.
- `fourNames` and `gather` are clause 1 as data and as a function; `keyAnswer` is clause 2 as a function.
- The program `authenticate` follows lines 93-127 in their order: the extractor's answer, the falsy test, the key
  lookup, its error, the verifier on `gather opts`, its error, `verify` with the request where `passReqToCallback` is
  true, and its four answers. `Outcome.raised` stands for two exits (clauses 3 and 5), `Outcome.failed` for three
  (clauses 6, 7 and 10), `Outcome.errored` for two (clauses 9 and 12), `noJwt` and `succeeded` for one each.
- The Prop `Authenticates` is an inductive relation with one constructor per exit (ten), each carrying its exit's
  own test and every earlier test. It states clauses 1, 2 and 8 through four helper relations declared before it,
  and calls neither `gather`, `keyAnswer` nor the `if` on `passReqToCallback`:
  - `KeptKeys` (clause 1's other keys; constructors `nil`, `keep` for a key outside the four names, `drop` for a key
    among them) and `Gathers opts v` (`KeptKeys` of the `jwtOptions` list, the empty list where it is `none`, and
    `v.rest`, with the four equalities of `audience`, `issuer`, `algorithms` and `ignoreExpiration`);
  - `KeyFrom P opts req s` (clause 2; `given` and `provider`);
  - `VerifyArg opts req` (clause 8; `passed` and `alone`).
  Each holds exactly when its argument is what the program computes: `keptKeys_iff`, `gathers_iff`, `keyFrom_iff`,
  `verifyArg_iff`.
- `keyAsked`, `authenticateAsked`, `Agrees`, `Params.asks`, `ask`, `authenticateRun` and `Covers` are the program
  over answers that may be absent, its two relations to `Params`, the table lookup and the entry point.
- The definitions the entry point `authenticateRun` reaches through other definitions of the file, in the file's
  order: `fourNames`, `gather`, `keyAsked`, `authenticateAsked`, `ask`, `authenticateRun`. Of these, `ask` calls
  itself on the tail of the list it matches, and none of the other five calls itself. `ask` takes an equality test for its key type (Lean line 491), and the entry point hands it a table whose key type holds `VerifOpts` (Lean lines 509 and 511). The file writes no `instance`: the test for `VerifOpts` is the one the `deriving DecidableEq` of Lean line 45 asks for, and `VerifOpts` holds `Val` (Lean lines 40 to 43), whose test the `deriving DecidableEq` of Lean line 19 asks for. Neither test is written in the file's text, the list above holds neither, and the text does not show whether either calls itself. The file holds `partial`,
  `termination_by`, `decreasing_by` and `let rec` 0 times each.
- Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
  `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable
  stands, or where a term `rfl` proves an equation in which no variable stands. A line whose goal or hypothesis holds
  a variable is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a
  hypothesis is read by that hypothesis. The lines by that rule are 8, in 2 of the file's 18 theorems (line numbers
  are those of `grammar/PassportJwtAuthenticate.lean`): in `keptKeys_iff`, 225 (`rfl` closes the goal `[] =
  List.filter (fun kv => !fourNames.contains kv.fst) []`); in `authenticate_iff`, 315, 321, 327, 335, 344, 353 and 362
  (a term `rfl` proves `[] = []`, in a case whose hypotheses cannot all hold). That is eight lines of the file's 655.
  Of the two theorems, `authenticate_iff` is named in the theorems block of `CITATION.json` and `keptKeys_iff` is not;
  the proofs that name `keptKeys_iff` are those of `gathers_iff`, and the proofs that name `authenticate_iff` are
  those of `noJwt_iff`, `succeeds_iff` and `raised_iff`. Beside the list, a goal in which no variable stands closed
  otherwise: line 226 (`exact` closes `KeptKeys [] (List.filter (fun kv => !fourNames.contains kv.fst) [])` by the
  constructor `KeptKeys.nil` and names no hypothesis). Not listed: of the 75 lines that hold a tactic step of the five
  words (`simp` on 41, `rfl` on 9, `cases` on 29, four lines holding two of the words; no line holds a tactic `decide`
  or `omega`), the other 74, each of which closes only goals or hypotheses in which a variable stands, is read by a
  hypothesis that holds one, or closes nothing (`simp` on 41, of which 13 close nothing, line 468, a `simp only` at a
  hypothesis and the goal, among them; `rfl` on 8; `cases` on 28, of which 3 close nothing; three lines holding two of
  the words); and of the 11 lines that hold a term `rfl`, the other 4 (260, 298, 302 and 576), each of which proves an
  equation in which a variable stands. The list was made from one listing of the file's proof steps by the checker
  itself (Lean 4.35.0), held against the rule by a program; neither the listing nor the program is a file of the tree.
  Not established: that the list is whole. Work that would establish it: the listing and the program that holds it
  kept in the tree under the tree's own gate, or a second read of the file against the rule.
- Parameters (each one Not established item below): the extractor `extract` (stored at line 53), the caller's
  provider `lookup` (stored at line 33), the verifier `verifier` (`JwtStrategy.JwtVerifier`, line 83; by default
  `lib/verify_jwt.js` 1-5), and the caller's `verify` (stored at line 48). The theorems whose hypotheses speak of a
  parameter's answers: `keyAsked_sound` and `authenticateAsked_sound` (`Agrees Q P`), `authenticateRun_sound`
  (`Covers` of the four tables and `P`) and `noJwt_asked` (the extractor's answer in `Q`); no other theorem takes a
  hypothesis on a parameter.

### The entry point and plain data

`authenticateRun` takes the strategy's options as the file's own `Options` (holding `KeySource`, `Val` and
`Option` of lists), the request's name, and the four tables keyed by naturals, lists of naturals, options, pairs and
the file's `VerifOpts`, with answers of the file's kinds `Pulled`, `KeyAns`, `Checked` and `Verdict`. It decodes
nothing. This differs from plain data alone (lists of naturals, naturals, booleans, options, pairs and lists of
them): these small inductive kinds and structures of the file stand in its signature.

The map from a call to the entry point's arguments:

- `key` is `KeySource.given` of the code units of `secretOrKey` where it is given, and `KeySource.provider`
  otherwise;
- `jwtOptions` is `none` where `jsonWebTokenOptions` is absent or falsy, and otherwise its own keys in the order
  `Object.keys` gives them, each name by its code units and each value by its kind (a string `Val.str`, an array of
  strings `Val.strs`, a boolean `Val.bool`, a non-negative integer number `Val.num`);
- `audience`, `issuer` and `algorithms` are `none` where the option is undefined and `some` of the value by its
  kind otherwise;
- `ignoreExpiration` and `passReqToCallback` are the truth values of those options;
- the last argument before the tables is the request's name.

The tables: the extractor keyed by the request, the provider by the request and the extracted value, the verifier
by the value, the key and the options object in the normal form `VerifOpts`, `verify` by the request where it was
passed (`none` where it was not) and the payload.

### The map from the library's observed outcome to a constructor

By the actions recorded, never by a subclass:

- `raised e`: the call threw the value named e and called no action;
- `noJwt`: one call of `fail` and no other action, with one argument whose class is exactly `Error`, whose message
  is exactly "No auth token", and which is no value of any table;
- `failed a`: one call of `fail` and no other action, with the value named a as its one argument;
- `errored e`: one call of `error` and no other action, with the value named e;
- `succeeded u i`: one call of `success` and no other action, with the values named u and i.

Any other record (two actions, none, an action and a throw, `pass` or `redirect`) has no constructor and is a
disagreement.

### The domain

`inDomain` (with `protoName`, `unitsOk`, `valOk`, `optOk`, `namesOk`) is the file's domain. It reads the
options alone; it does not read the request's name, and no value of it is excluded; it does not read the tables.
The join carries no hypothesis on the input, so the domain has no theorem of its own. Its conjuncts each have a Not
established item below. The thresholds the surface has inside the domain are the truth tests: the extracted value
empty and of one code unit (clause 4); a callback's error falsy and truthy for the provider (clause 6), the verifier
(clause 7) and `verify` (clause 9); the user falsy and truthy (clauses 10 and 11); `passReqToCallback` falsy and
truthy (clause 8). The bounds are a given key of one code unit, the code unit 65535, and the number 2 to the 53.

### Constants and the tool that produced them

The code units of `fourNames` (`audience`, `issuer`, `algorithms`, `ignoreExpiration`) and of `protoName`
(`__proto__`) are those CPython gives, version line `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`,
when each name is encoded as UTF-16 little-endian and every second byte is taken; they equal the lists in the Lean
file. The bound 9007199254740992 equals 2 to the 53 by the same interpreter. The Lean file holds no table taken
from a data file, and it holds `example` 0 times.

The Lean text holds no double quote as a character.

## The theorems

Each is in the namespace `Assure.PassportJwtAuthenticate`, under `variable (P : Params) (Q : Asks) (opts : Options)
(req : Nat)` where those names occur. Every one closed; axioms reported by Lean are at most `propext` and
`Quot.sound`.


```lean
theorem authenticate_iff (r : Outcome) :
    authenticate P opts req = r ↔ Authenticates P opts req r
```

```lean
theorem authenticateAsked_sound (r : Outcome) (h : authenticateAsked Q opts req = some r)
    (hA : Agrees Q P) : authenticate P opts req = r
```

```lean
theorem authenticateAsked_total :
    authenticateAsked P.asks opts req = some (authenticate P opts req)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem authenticateRun_sound (extract : List (Nat × Pulled)) (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) (r : Outcome)
    (h : authenticateRun opts req extract lookup verifier verify = some r)
    (hC : Covers extract lookup verifier verify P) : authenticate P opts req = r
```

```lean
theorem authenticateRun_first (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) :
    authenticateRun opts req [] lookup verifier verify = none
```

```lean
theorem noJwt_iff :
    authenticate P opts req = Outcome.noJwt ↔ P.extract req = Pulled.absent ∨ P.extract req = Pulled.text []
```

```lean
theorem noJwt_asked (h : Q.extract req = some Pulled.absent ∨ Q.extract req = some (Pulled.text [])) :
    authenticateAsked Q opts req = some Outcome.noJwt
```

```lean
theorem succeeds_iff (u i : Nat) :
    authenticate P opts req = Outcome.succeeded u i ↔
    ∃ s k p, P.extract req = Pulled.text s ∧ s ≠ [] ∧ keyAnswer P opts req s = KeyAns.key k ∧
      P.verifier (s, k, gather opts) = Checked.decoded p ∧
      P.verify ((if opts.passReqToCallback then some req else none), p) = Verdict.user u i
```

```lean
theorem given_key_ignores_provider (k : List Nat) (f : Nat × List Nat → KeyAns)
    (h : opts.key = KeySource.given k) :
    authenticate { P with lookup := f } opts req = authenticate P opts req
```

```lean
theorem jwtOptions_four_never_reach (l1 l2 : List (List Nat × Val)) (n : List Nat) (v : Val)
    (hn : n ∈ fourNames) :
    authenticate P { opts with jwtOptions := some (l1 ++ (n, v) :: l2) } req =
    authenticate P { opts with jwtOptions := some (l1 ++ l2) } req
```

```lean
theorem raised_iff (e : Nat) :
    authenticate P opts req = Outcome.raised e ↔
    P.extract req = Pulled.raised e ∨
    ∃ s, P.extract req = Pulled.text s ∧ s ≠ [] ∧ opts.key = KeySource.provider ∧
      P.lookup (req, s) = KeyAns.raised e
```

```lean
theorem keptKeys_iff (l r : List (List Nat × Val)) :
    KeptKeys l r ↔ r = l.filter (fun kv => !(fourNames.contains kv.1))
```

```lean
theorem gathers_iff (opts : Options) (v : VerifOpts) : Gathers opts v ↔ v = gather opts
```

```lean
theorem keyFrom_iff (P : Params) (opts : Options) (req : Nat) (s : List Nat) (a : KeyAns) :
    KeyFrom P opts req s a ↔ a = keyAnswer P opts req s
```

```lean
theorem verifyArg_iff (opts : Options) (req : Nat) (a : Option Nat) :
    VerifyArg opts req a ↔ a = (if opts.passReqToCallback then some req else none)
```

```lean
theorem keyAsked_sound (s : List Nat) (a : KeyAns) (h : keyAsked Q opts req s = some a)
    (hA : Agrees Q P) : keyAnswer P opts req s = a
```

```lean
theorem keyAsked_total (s : List Nat) :
    keyAsked P.asks opts req s = some (keyAnswer P opts req s)
```

The join is `authenticate_iff`. `authenticateAsked_sound`, `authenticateAsked_total` and `authenticateRun_sound`
closed. `authenticateRun_first` is clause 3 on the entry point: with no row for the extractor there is no outcome, on
every input. `ask_mem`, `keptKeys_iff`, `gathers_iff`, `keyFrom_iff`, `verifyArg_iff`, `keyAsked_sound` and
`keyAsked_total` are helpers. `raised_iff`: an exception leaves the method
exactly where the extractor or the caller's provider threw it, so an exception `verify` throws never does.

## Open goals

None.

## Limits


- Not established: The extractor: what the function given as `jwtFromRequest` returns for a request (`lib/strategy.js` line 53 stores it; the parameter `extract`). Work that would establish it: A theorem that puts the function of the tree's node M-PASSPORT-JWT-SCHEME, which states one such function (the extractor that `fromAuthHeaderWithScheme` of `lib/extract_jwt.js` returns), in this parameter's place for a strategy built with it would close it for that extractor; each other extractor of `lib/extract_jwt.js` needs a node of its own.
- Not established: The caller's `secretOrKeyProvider`: what it calls back with, or whether it throws, for a request and an extracted value (`lib/strategy.js` line 33 stores it; the parameter `lookup`). Work that would establish it: None in a model of this library, since the function is the caller's; a run can only record it.
- Not established: The verifier: for which values, keys and options `JwtStrategy.JwtVerifier` (`lib/strategy.js` line 83; by default `lib/verify_jwt.js` lines 1-5, which hand the four arguments to `jwt.verify` of the jsonwebtoken distribution) calls back with an error and for which with a payload; that distribution is not read here, and it is this release's `README.md`, and no cited line, that says the signature, the issuer, the audience, the algorithms and the expiry are verified there; a test of an expiry reads a clock, so the answer for one value, key and options object may differ from one instant to another, and the model's verifier is a function of those three alone (the parameter `verifier`). The distributions the release asks for are named at `package.json` lines 36-37 (jsonwebtoken `^9.0.0`, passport-strategy `^1.0.0`), which no clause cites. Work that would establish it: A model of `jwt.verify` at the release a run names, its clock a parameter of its own, composed into this parameter; until then a recorded answer is the answer at the instant of the case's call.
- Not established: The caller's `verify`: what it calls `verified` with, or whether it throws, for a payload (`lib/strategy.js` line 48 stores it; the parameter `verify`). Work that would establish it: None in a model of this library, since the function is the caller's; a run can only record it.
- Not established: A parameter that acts other than once: an extractor that returns another kind of value (a number, a boolean, an object), which line 95 tests by its truth value alone so that a truthy one is handed to the lookup and the verifier as it is; a lookup or a verifier that never calls back, calls back twice, or throws after calling back; a verifier that throws; a `verify` that calls `verified` twice, never, or throws after calling it (where the exception reaches the catch at lines 125-127 after an action was already called). Work that would establish it: An outcome that is the list of actions called and the exception, an input kind for each answer, and cases.
- Not established: A strategy action that throws: clause 0 takes `fail`, `error` and `success` to be functions that return, and the passport distribution, which attaches the actions, is not read here; an exception from `success`, with `verify` calling `verified` before it returns, is caught at lines 125-127 and reported through `error` after `success`. Work that would establish it: A model of the actions as the passport distribution attaches them, and cases.
- Not established: A key of another kind: a Buffer or a key object given as `secretOrKey`, or a provider that calls back with one or with undefined; the model's key is a string (the type `List Nat`). Work that would establish it: An input kind for the key and cases.
- Not established: A `jwtFromRequest`, a `secretOrKeyProvider` or a `verify` that is truthy and no function: the constructor tests each by its truth value alone (lines 44, 49 and 54) and stores it, and the call at line 93, 99, 121 or 123 then raises the interpreter's own exception for a call of a value that is no function, which leaves the method from line 93 or 99 and is caught at lines 125-127 from line 121 or 123; the model's parameters are functions. Work that would establish it: An input kind for each and cases.
- Not established: An option's value of another kind: null, a RegExp audience or an array holding one, an array holding other than strings, a number that is negative or not an integer, an object, a function, a `jsonWebTokenOptions` own key holding undefined; the model's `Val` holds a string, an array of strings, a boolean or a natural. Work that would establish it: An input kind for each and cases.
- Not established: The options object beyond its normal form: where among its own keys the four names of clause 1 sit, which the normal form `VerifOpts` does not carry (the object holds one of them where `jsonWebTokenOptions` held it, and after the other keys where it did not); agreement on the normal form is agreement on the other keys, their order, each value's kind and content, and the four values. Work that would establish it: A normal form that carries each key's place, and cases.
- Not established: A `jsonWebTokenOptions` that is truthy and no plain object (a string, an array, an object with inherited enumerable keys, getters or symbol keys), where the for-in of `lib/helpers/assign.js` line 15 visits other keys or reads values through code. Work that would establish it: A scope clause and cases.
- Not established: `ignoreExpiration` and `passReqToCallback` of another kind: the model carries their truth values only, which is all lines 67 and 120 read. Work that would establish it: An input kind for each and a case whose truth test is the interpreter's.
- Not established: An options object, or a value inside it, changed after construction: the stored lookup of clause 2 reads `options.secretOrKey` each time it is called (line 40), and the options object of clause 1 holds the arrays of the options by reference. Work that would establish it: A scope clause and cases.
- Not established: The constructor's refusals (lines 37, 45, 50 and 55), and a strategy whose stored functions were replaced, or whose stored options object was changed after construction: line 63 stores one object and line 104 hands that same object to the verifier each time a call reaches it, so a verifier or a caller that writes to it changes what every later call that reaches line 104 hands on. Work that would establish it: A node for the constructor; a scope clause and cases for a replaced attribute and for a changed stored object.
- Not established: The names a run gives the values the method hands on: agreement on a name is agreement on the identity of the value handed on (the same value, by `Object.is`, within a case), and not on its content. Work that would establish it: None for a value the method hands on unchanged; a model of the parameter that makes it, for its content.
- Not established: The method's own `options` argument, which lines 90-132 do not read, and how the passport distribution's middleware calls the method and attaches its actions; the statement is of this release's text and of a call of the constructor followed by one call of the method on an object whose prototype is the strategy. Work that would establish it: A model of that middleware at the release a run names.
- Not established: The method's return value: line 96 returns what `fail` returns, and every other path returns undefined; the outcome records the action called and the exception, not the value the method returns. Work that would establish it: An outcome that carries the returned value, and cases.
- Not established: That a run that observes the verifier by putting a recorder in the place of `JwtStrategy.JwtVerifier` after the module is loaded changes nothing, which holds only if line 104 reads it there; and the extractor, the provider and `verify` through the constructor's own arguments. Work that would establish it: Recording from the interpreter's own call events.
- Not established: The interpreter's own rules, which clauses 0 to 12 state or lean on and no cited line carries: the truth test that clause 0 spells out; that `||` at line 59 gives its right side exactly for a falsy left side, and `!!` at line 67 a value's truth value; that the for-in at `lib/helpers/assign.js` line 15 visits a plain object's own enumerable string keys in the order `Object.keys` gives them; that the assignment at its line 18 makes an own key of the new object for every name but `__proto__`, and keeps a key's place when it sets that key again; that a `try` catches every value thrown inside it and nothing thrown outside it; the cited lines carry the operators and the statements, their meaning is the interpreter's at the Node.js release a run names, and `package.json` names no interpreter release. Work that would establish it: A cited reading of the language standard that interpreter follows, for these operators and statements, or a drawn case set; for another interpreter release, a run repeated on it.
- Not established: A length no call can hold: the domain sets no upper bound on a length, so a given key, an option's name, a string value, an array of strings and the list of `jsonWebTokenOptions` keys may each be of any length, and agreement with the library is claimed at every length; a list longer than the interpreter's longest string stands for no string, so the domain holds inputs no call can hold; the interpreter's limit is in no cited line, and no real input is left out. Work that would establish it: None for a real input; a cited reading of the interpreter's limits at the Node.js release a run names, for a bound on the lists no call can hold.
- Not established: The request's name: the domain does not read it, and no value of it is excluded. Work that would establish it: None.
- Not established: An empty given key (the first conjunct of `inDomain`): `secretOrKey` set to the empty string is falsy, so the constructor stores the caller's provider in its place, or refuses where there is none (lines 35-46); no strategy as its constructor returns it holds `KeySource.given []`. Work that would establish it: None for a strategy as its constructor returns it.
- Not established: Two `jsonWebTokenOptions` keys of one name (the `namesOk` conjunct): an object holds no two own keys of one name, and the list type can. Work that would establish it: None.
- Not established: A `jsonWebTokenOptions` key named `__proto__` (the `namesOk` conjunct): the assignment at `lib/helpers/assign.js` line 18 sets the new object's prototype where the value is an object and does nothing where it is not, so no own key of that name is handed on. Work that would establish it: An outcome for it in the normal form, and cases.
- Not established: A `jsonWebTokenOptions` key whose name is a run of the digits 0 to 9 (the `namesOk` conjunct): the interpreter lists an object's own keys that read as array indices before its other keys, in numeric order, wherever they were written, and the for-in at `lib/helpers/assign.js` line 15 and `Object.keys` both follow that order; so a list holding such a name in another place is the key order of no object, and `gather` keeps the list's order as it is given; which runs of digits read as an index is the interpreter's rule, and the domain leaves out every one. Work that would establish it: The interpreter's order of an object's keys as a condition on the list, and cases.
- Not established: A string holding a number of 65536 or above (the `unitsOk` conjuncts), in a given key, in a `jsonWebTokenOptions` name, or in a value of `jsonWebTokenOptions`, `audience`, `issuer` or `algorithms`: a UTF-16 code unit is below 65536, so such a list stands for no string, and the list type can hold one; the test only keeps the Lean type to values that stand for a real input. Work that would establish it: None: no real input is excluded.
- Not established: A number above 2 to the 53 (the `valOk` conjunct), as a value of `jsonWebTokenOptions`, `audience`, `issuer` or `algorithms`: the interpreter's numbers are 64-bit floats, every natural up to 2 to the 53 is one of them and not every natural above it is, so a larger natural may stand for no number; the theorems hold for every natural, and the bound is where agreement with the library is claimed. Work that would establish it: An input kind that holds a number as the interpreter does, and cases above the bound.
- Not established: Any release of the package but 4.0.1: the statement is written from the lines of 4.0.1 alone. Work that would establish it: That release's own registry tarball pinned, its lines cited, and its own statement, in its own node.
- Not established: Agreement of the release with the model on any input: the node lists no case and records no run. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: A call that clause 0 leaves out by its sentences on the receiver, on what the two calls are handed, on the names, on the places and on other code: a receiver on which a read the method's lines make raises, or on which a read of `_jwtFromRequest`, `_secretOrKeyProvider`, `_verifOpts`, `_passReqToCallback` or `_verify` gives other than the value the constructor's lines last assigned to the strategy's member of that name; an options object that is no plain object, or a member of it that an accessor gives; a name the clause fixes bound otherwise than the package's own lines and the interpreter bind it, or an `Object.prototype` holding a member the interpreter did not give it; an extractor, a provider, a verifier, a `verify` or a strategy action that itself calls a strategy action; a provider or a `verify` that throws later than the call the method's lines make of it; and code that changes the options, the stored options object or a value either holds, between the two calls or during the second. Work that would establish it: A node whose clause 0 takes such a call, stated by the reads and the calls the cited lines make.
