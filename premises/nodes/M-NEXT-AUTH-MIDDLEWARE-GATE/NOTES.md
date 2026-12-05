# M-NEXT-AUTH-MIDDLEWARE-GATE: a Lean model of next-auth's middleware gate, the inline form

File: `grammar/NextAuthMiddlewareGate.lean` (module `grammar.NextAuthMiddlewareGate`, namespace
`Assure.NextAuthMiddlewareGate`, no imports: core only). Library and release: `CITATION.json` (npm `next-auth`
5.0.0-beta.32, its registry tarball, the cited files `package/lib/index.js`, `package/lib/env.js` and
`package/index.js`). Proposed row: `ROWS.json`.

Surface: what the function `auth` that `NextAuth(config)` returns does when it is called with a request, the
inline form `auth(request, event)`. That call runs `handleAuth` of `lib/index.js` with no handler, and `handleAuth`
calls `parseSessionResponse`. Both are private to their module: the statement is of this release's text, reached
through the public `auth` with a request. The gate callback is the config's member `callbacks.authorized`, which
`handleAuth` reads at line 147 and calls at line 148.

## The statement

The clauses, as CITATION.json holds them, with their cited ranges. A range with no file named is of
`package/lib/index.js`; every release cites the same files (one release).

0. The statement speaks of a call `auth(request, event)` of the function `auth` that `NextAuth(config)` returns for a
   config that is an object and not a function, where `request` is an object of the `next` package's class
   `NextRequest` itself and of no subclass, whose own members are exactly those its construction from a URL text, with
   no configuration of Next.js, gave it, and is an instance of the platform's `Request`, so that the call takes the
   inline branch and `handleAuth` runs with no handler, and `event` is passed along with the request and read on no
   path this statement speaks of. The `next` package's `NextResponse.next` is a function, so its optional call is
   made. Neither of the two URL variables `reqWithEnvURL` reads is set to a non-empty text in the process's
   environment, so the request is used as given. The request's URL is an origin, `http://` and a host name, followed
   by its path, with no query and no fragment; `handleAuth`'s own lines hand the request's headers to the session call
   and read them at no other place. From the start of the call to its return `request` is that object with exactly
   those own members, and each read of `nextUrl` that the cited lines make gives the URL object as the `next` package
   made it for the URL the request was built from, its path and its `href` those of that URL; a gate callback that
   changes the request it is handed, or the object a read of `nextUrl` gave, is left out, whatever it changes. No read
   that the cited lines of `handleAuth` and of the same-action test make of the config's members `callbacks`, `pages`
   and `basePath`, or of the member `authorized` of what `callbacks` gives, raises. The two reads those lines make of
   `callbacks` give one value; where that value is undefined or null the gate callback is absent, and otherwise the
   two reads of its member `authorized` give one value, the gate callback, which is undefined (it is then absent),
   another value that is not truthy, or a function. The one read of `pages` that those lines make in a call gives
   undefined, null, or a value on which the read of `signIn` does not raise and gives undefined, null or a text and
   whose own enumerable members' values `Object.values` lists without raising; the read of `basePath` gives a text
   when the sign-in page is computed. A `Response` the gate callback answers with is one the platform's `Response`
   constructor builds a response from when the final response is built: its status is one the constructor takes, its
   body is not yet read and not locked, and it carries no set-cookie value of its own; the reads the cited lines make
   on it, of `headers`, of `get` on what `headers` gives, and of `body`, are the platform's own accessors and method
   for it. What the session call answers, what the parse of the response's body answers, what the gate callback
   answers and what the URL parse answers are taken as given. The session call is the call
   `getSession(request.headers, config)` that `handleAuth` makes, and what it answers is what that call's promise
   fulfils or rejects with; the parse of the response's body is the call `response.json()` that `parseSessionResponse`
   makes on the session call's response when it is ok, and what it answers is what that call's promise fulfils or
   rejects with; what the gate callback answers is what the call `config.callbacks.authorized({ request, auth })`
   throws, or otherwise what awaiting the value it returns gives or rejects with; and what the URL parse answers is
   whether the call `new URL(redirect)` on the Location text returns or throws. From the loading of the module to the
   return of the call, each built-in name the cited lines read is bound as the platform binds it, each method those
   lines call on a text, an array, a set or a header list, and `Object.values`, is the platform's own, and the classes
   `NextRequest` and `NextResponse` are as the `next` package made them. Clauses 1 to 9 stand in the order the call
   runs them, each speaking only of a call that no earlier one of them has ended, and clause 10 speaks of every
   response the call returns. Each sentence of this clause that says something is so of the call, of the process the
   call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a
   condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (49, 103,
   108-114, 142-143, 144, 148, 150, 159 and 181; `lib/env.js` 5-8 and 36-37; `index.js` 101 and 129-134.)
1. The first action is the session call, `getSession(request.headers, config)`, made once, and where it rejects,
   the call rejects with the same reason and nothing after the session call runs. (144.)
2. When the session call's response is ok, its body is parsed once by `response.json()`, and where that parse
   rejects, the call rejects with the same reason. (145 and 46-50.)
3. The session value is null when the response is not ok, whatever its body holds, its body then not being parsed,
   and is otherwise the value the body parsed to, null included. (145 and 46-50.)
4. When the config's gate callback is absent or not truthy, it is not called and the response is the one
   `NextResponse.next()` returns, whatever the session value is. (146-147, 150, 163 and 171.)
5. Otherwise the gate callback is called once, with one argument, an object whose member `request` is the request
   and whose member `auth` is the session value, and where the call throws or what it returns rejects, the call
   rejects with the same reason. (147-148.)
6. When the awaited answer is an instance of the platform's `Response` whose Location header is present and not
   empty, that text is parsed by the URL constructor with no base, and where the parse throws, the call rejects
   with the same reason. (151-159.)
7. When the awaited answer is an instance of `Response` and clause 6 has not ended the call, its Location header
   being absent, empty, or a text the parse returned for, that answer is the response, whatever the same-action
   test says, since the value that test leads to is not read again. (151-162 and 187-202.)
8. When the awaited answer is no instance of `Response` and is truthy, the response is the one
   `NextResponse.next()` returns. (150, 163 and 171.)
9. When the awaited answer is no instance of `Response` and is not truthy, the sign-in page is `pages.signIn` where
   that is neither undefined nor null and otherwise the base path followed by `/signin`; when the request's path
   equals that page as a text the response is the one `NextResponse.next()` returns, and otherwise it is the one
   `NextResponse.redirect` returns for the request's URL with its path set to that page and its query parameter
   `callbackUrl` set to the request's `href`. (150 and 171-180.)
10. The call resolves to a new `Response` built from the body and the fields of the response the earlier clauses
    chose, with each set-cookie value of the session call's response appended, in their order. (181-185.)

### What was held against the cited lines

Each clause was read against the lines its citations name in CITATION.json (a range with no file named is of
`package/lib/index.js`): clause 0, 49, 103, 108-114, 142-143, 144, 148, 150, 159 and 181, `lib/env.js` 5-8 and
36-37, `index.js` 101 and 129-134; clause 1, 144; clauses 2 and 3, 145 and 46-50; clause 4, 146-147, 150, 163 and
171; clause 5, 147-148; clause 6, 151-159; clause 7, 151-162 and 187-202; clause 8, 150, 163 and 171; clause 9, 150
and 171-180; clause 10, 181-185. No clause text holds a line number; the lines are in the citations.

- Clause 0, `event`: line 112 reads `args[1]` into `ev` and line 113 passes it inside `[req, ev]`; inside
  `handleAuth` it is read only at line 168, in the branch `else if (userMiddlewareOrRoute)` that begins at line
  163, which a call with no handler does not take. Clause 0 says it is passed along and read on no path the
  statement speaks of.
- Clause 0, the words for lines: "the inline branch" is the branch of the test `args[0] instanceof Request` at line
  108; "its optional call" is `NextResponse.next?.()` at line 150; "when the sign-in page is computed" is line 172;
  "when the final response is built" is line 181.
- Clause 0, the four calls whose answers are taken as given: `getSession(request.headers, config)` at line 144,
  `response.json()` at line 49, `config.callbacks.authorized({ request, auth })` at line 148 and `new URL(redirect)`
  at line 159.
- Clause 1: line 144 awaits the session call, so where it rejects no later line of `handleAuth` runs.
- Clause 7: `isSameAuthAction` is called at line 159 and its answer leads to the assignment `authorized = true` at
  line 160; on that path no later line reads `authorized`, since lines 163 and 171 are `else` branches of the test
  at line 151.

Held against the bytes: line 150's optional call `NextResponse.next?.()` comes before the test at 151,
so it is made on every path that reaches it (clauses 4, 8, 9); line 158's `redirect &&` is the truth test of a
header value, so an empty Location is not parsed (clauses 6, 7); line 172's `??` keeps a configured page that is
neither undefined nor null and otherwise builds `${config.basePath}/signin` (clause 9); `lib/env.js` 36 writes the
default base path when it is falsy, before `initAuth` is called (`index.js` 129 and 134; clause 0); `lib/env.js`
6-8 return the request unchanged when the URL variable read is empty or absent (clause 0).

Cited files (paths inside the tarball, sha256, lines): `package/lib/index.js`
`4b86b6635d818f80103ef2557ae60181b496f0313160cfcd3afebc0a1a13a45b` (202 lines); `package/lib/env.js`
`b05fc5014ed0ed44a67e9b0a129e70f4da8ee9b8065d17fee514313e4f8e8393` (39 lines); `package/index.js`
`eb83d53903c977b9aa5800c6e3665e6e64dee4ad7b51625cf760dd0ed1d18dc1` (145 lines). Read and cited by no clause:
`package/package.json` `7f38b7950178fa3446995ff5f9005ce016d0c1513a9ebef1fce0c5a4f0a2f8cc` (116 lines, counted as
the pieces between line feeds; the file ends with no line feed; its entry module `index.js` at 15-20, `@auth/core` pinned at 0.41.3 at line 80, the `next` range at line 85);
`package/src/lib/index.ts` `1402fc438290e0b96bd8cd00c08f98593797d5add60e0fd53f930b87b62a41d9` (330 lines), the
TypeScript text `lib/index.js` is built from; the clauses cite the built module `lib/index.js`, which `index.js`
imports at its line 71.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from package/lib/index.js 44-51, 100-115, 140-202, package/lib/env.js 5-8, 36-37 and package/index.js 101-101, 129-134 of the pinned 5.0.0-beta.32 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call auth(request, event) of the function auth that NextAuth(config) returns for a config that is an object and not a function," | condition, explicit | lib/index.js 103-103 names the function; package/index.js 101-101, 129-134 its maker |
| 1, second part | "where request is an object of the next package's class NextRequest itself and of no subclass," | condition, what the call is handed |  |
| 1, third part | "so that the call takes the inline branch and handleAuth runs with no handler," | shown | lib/index.js 108-114, 142-143 |
| 1, last part | "and event is passed along with the request and read on no path this statement speaks of." | shown, that it is passed along; that no path the statement speaks of reads it is by a read of every line of handleAuth | lib/index.js 108-114 |
| 2 | "The next package's NextResponse.next is a function, so its optional call is made." | condition, the process; the optional call is lib/index.js 150-150 |  |
| 3 | "Neither of the two URL variables reqWithEnvURL reads is set to a non-empty text in the process's environment," | condition, the process; that the request is then used as given is shown by env.js 5-8 |  |
| 4, first half | "The request's URL is an origin, http:// and a host name, followed by its path," | condition, what the call is handed |  |
| 4, second half | "handleAuth's own lines hand the request's headers to the session call and read them at no other place." | shown, the one place; that there is no other is by a read of every line of handleAuth | lib/index.js 144-144 |
| 5, first part | "From the start of the call to its return request is that object with exactly those own members," | condition, the process |  |
| 5, second part | "a gate callback that changes the request it is handed, or the object a read of nextUrl gave, is left out, whatever it changes." | condition, explicit |  |
| 6 | "No read that the cited lines of handleAuth and of the same-action test make of the config's members callbacks, pages and basePath," | condition, what the caller's object gives: no read of it raises |  |
| 7 | "The two reads those lines make of callbacks give one value;" | condition, what the caller's object gives at its reads, two of callbacks and two of authorized by lib/index.js 147-148; the sentence also says what the gate callback is and when it is absent |  |
| 8 | "The one read of pages that those lines make in a call gives undefined, null," | condition, what the caller's object gives |  |
| 9 | "A Response the gate callback answers with is one the platform's Response constructor builds a response from when the final response is built:" | condition, what an answer is |  |
| 10 | "What the session call answers, what the parse of the response's body answers," | treatment |  |
| 11 | "The session call is the call getSession(request.headers, config) that handleAuth makes," | definition, the four calls are lib/index.js 144-144, 49-49, 148-148 and 159-159 |  |
| 12 | "From the loading of the module to the return of the call, each built-in name the cited lines read is bound as the platform binds it," | condition, the process |  |
| 13 | "Clauses 1 to 9 stand in the order the call runs them," | treatment |  |
| 14 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types. A text is a `List Nat` of its code points; a cookie value is such a text. `Session` is what the session call
answered (`raised`, or `answered ok cookies`); `Sess` the session value (`null`, or `value n`, a label for a value that is not null);
`Body` what the parse answered (`raised`, or `parsed s`); `Verdict` what the gate answered (`raised`;
`response id location`, a `Response` by its label with its Location header, `none` where absent; `other truthy`, any
other value by its truth value). `Params` holds the four parameters as total functions or values; `Asks` holds the
same as options.

- The Prop, `HandlesAuth P hasGate signIn basePath origin pathname : Outcome → Prop`, an inductive relation with one
  constructor per exit shape: `sessionRaised` (clause 1), `bodyRaised` (2), `nextNoGate` (4), `gateRaised` (5),
  `urlRaised` (6), `customNoLocation`, `customEmpty`, `customParsed` (7), `nextTruthy` (8), `nextOnPage` and
  `redirect` (9); each carries its own test and every earlier one, and every response constructor carries the
  session's cookies (10). Two helper relations: `ReadsAuth P cookies : Sess → Prop` (clause 3: `notOk`, a response
  that is not ok gives null; `ok`, an ok response gives the value its body parsed to) and
  `IsSignInPage : Option (List Nat) → List Nat → List Nat → Prop` (clause 9: `configured`, `byDefault`). The Prop
  calls neither `signInPage` nor `handleAuth`.
- The program, `handleAuth`, follows lines 144-185 in their order: the session call, the ok test, the parse, then
  `gateStep` (lines 146-149: the answer is "true" unless the config holds a gate, which is then asked with the
  session value), then `respond` (lines 150-185: the test against `Response`, its Location, the parse of a
  non-empty one, then `truthStep`, the truth test and the page comparison of lines 171-180). `signInPage` is the
  program's reading of the page. Every response carries the session's cookies. `redirect`
  carries the page and `origin ++ pathname`, the request's `href` for a request in the domain.
- The join `handleAuth_iff` is proved from `handleAuth_sat` (the program's outcome satisfies the Prop) and
  `handleAuth_of_sat` (an outcome the Prop holds of is the program's). Under them `handleAuth_of_reads` ties the
  relation of clause 3 to the program and `isSignInPage_iff` ties the relation of clause 9 to the program's reading of
  the page; `readsAuth_iff` is used by `redirect_iff` and `urlRaised_iff` and by no proof under the join.
- `handleAuthAsked` (with `gateStepAsked`, `respondAsked`) is the program over answers that may be absent: it reads
  `Q.session` first and once, `Q.body` only where the response is ok, `Q.gate` only where `hasGate` is true, at the
  session value of clause 3, and `Q.parses` only for a non-empty Location of a `Response`; where an answer it reads
  is `none` it returns `none`. `truthStep` is shared by the program and `respondAsked`: it reads no parameter.
- The entry point `handleAuthRun` takes the flag, the texts, the session call's answer and the parse's answer as
  options (each read at most once and with no key: `some` is the one recorded row and
  `none` that row removed), and the gate and the URL parse as tables read by `ask` (the first row whose key equals
  the question; no row, `none`; no default). It decodes nothing: its arguments are this file's own small kinds
  (`Session`, `Body`, `Sess`, `Verdict`) beside lists of naturals, booleans and options, so it is not an entry point
  over plain data alone: it differs from one in the kinds named.
- The definitions the entry point `handleAuthRun` reaches through other definitions of the file, in the file's
  order: `signInPage`, `truthStep`, `respondAsked`, `gateStepAsked`, `handleAuthAsked` and `ask`. Of these, `ask`
  calls itself on the tail of the list it matches; `signInPage`, `truthStep`, `respondAsked`, `gateStepAsked` and
  `handleAuthAsked` do not call themselves. Outside what the entry point reaches, `hasDoubleSlash` (the domain)
  calls itself on the tail of the list it matches, a list of at least two members. The file, its comments removed,
  holds `partial` 0 times, `termination_by` 0 times, `decreasing_by` 0 times and `let rec` 0 times.
- The domain `inDomain` (with `pathChar`, `hasDoubleSlash`, `pathOk`, `originOk`) reads the input alone.
  The join and every signed theorem carry no hypothesis on the input, so the domain has no theorem of its own. Each
  conjunct has its Not established item below.

The double quote is not used as a character anywhere in the Lean file.

### The theorems (all closed; full statements, in the file's `variable` context
`(P : Params) (Q : Asks) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)`)

```lean
theorem handleAuth_iff (o : Outcome) :
    handleAuth P hasGate signIn basePath origin pathname = o ↔ HandlesAuth P hasGate signIn basePath origin pathname o
theorem handleAuthAsked_sound (o : Outcome) (h : handleAuthAsked Q hasGate signIn basePath origin pathname = some o)
    (hA : Agrees Q P) : handleAuth P hasGate signIn basePath origin pathname = o
theorem handleAuthAsked_total :
    handleAuthAsked P.asks hasGate signIn basePath origin pathname =
      some (handleAuth P hasGate signIn basePath origin pathname)
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
theorem handleAuthRun_sound (session : Option Session) (body : Option Body) (gate : List (Sess × Verdict))
    (parses : List (List Nat × Bool)) (o : Outcome)
    (h : handleAuthRun hasGate signIn basePath origin pathname session body gate parses = some o)
    (hC : Covers session body gate parses P) : handleAuth P hasGate signIn basePath origin pathname = o
theorem handleAuthRun_none (body : Option Body) (gate : List (Sess × Verdict)) (parses : List (List Nat × Bool)) :
    handleAuthRun hasGate signIn basePath origin pathname none body gate parses = none
theorem body_unread_when_not_ok (cs : List (List Nat)) (b : Body) (h : P.session = Session.answered false cs) :
    handleAuth { P with body := b } hasGate signIn basePath origin pathname =
      handleAuth P hasGate signIn basePath origin pathname
theorem not_ok_reads_null (cs : List (List Nat)) (h : P.session = Session.answered false cs) :
    handleAuth P hasGate signIn basePath origin pathname =
      handleAuth { P with session := Session.answered true cs, body := Body.parsed Sess.null }
        hasGate signIn basePath origin pathname
theorem no_gate_passes (ok : Bool) (cs : List (List Nat)) (h : P.session = Session.answered ok cs)
    (hb : P.body ≠ Body.raised ∨ ok = false) :
    handleAuth P false signIn basePath origin pathname = Outcome.next cs
theorem redirect_iff (page callbackUrl : List Nat) (cs : List (List Nat)) :
    handleAuth P hasGate signIn basePath origin pathname = Outcome.redirect page callbackUrl cs ↔
    hasGate = true ∧ ∃ s, ((P.session = Session.answered false cs ∧ s = Sess.null) ∨
      (P.session = Session.answered true cs ∧ P.body = Body.parsed s)) ∧
      P.gate s = Verdict.other false ∧ page = signInPage signIn basePath ∧ pathname ≠ page ∧
      callbackUrl = origin ++ pathname
theorem redirect_not_on_page (page callbackUrl : List Nat) (cs : List (List Nat))
    (h : handleAuth P hasGate signIn basePath origin pathname = Outcome.redirect page callbackUrl cs) :
    pathname ≠ page
theorem cookies_from_session (cs : List (List Nat))
    (h : (handleAuth P hasGate signIn basePath origin pathname).cookies = some cs) :
    ∃ ok, P.session = Session.answered ok cs
theorem urlRaised_iff :
    handleAuth P hasGate signIn basePath origin pathname = Outcome.urlRaised ↔
    hasGate = true ∧ ∃ cs s id l, ((P.session = Session.answered false cs ∧ s = Sess.null) ∨
      (P.session = Session.answered true cs ∧ P.body = Body.parsed s)) ∧
      P.gate s = Verdict.response id (some l) ∧ l ≠ [] ∧ P.parses l = false
```

Helpers, not among the acceptance names: `readsAuth_iff`, `isSignInPage_iff`, `respond_sat`, `gateStep_sat`,
`handleAuth_sat`, `handleAuth_of_reads`, `handleAuth_of_sat`, `respondAsked_sound`, `gateStepAsked_sound`,
`respondAsked_total`, `gateStepAsked_total`. `handleAuthRun_none` closes by `rfl` over variables (the entry point
with no session answer reduces to `none` for every input), not over a closed constant. No open goal.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: line 311 (`rfl`, as one part of a term in angle brackets:
`Sess.null` is itself), in `readsAuth_iff`; lines 364 and 365 (`rfl`, as a term: `false` is `false`, and `true` is
`true`), in `gateStep_sat`; and line 630 (`simp`: `true` is not `false`, set against a hypothesis that it is), in
`no_gate_passes`. That is 4 lines in three theorems. None of the three is named under `theorems` in CITATION.json, and
each states its fact of every input it names. By a program over the file: the join `handleAuth_iff`, which is named
there, rests on `gateStep_sat` through `handleAuth_sat`; the other three theorems named there rest on none of the
three; `readsAuth_iff` is used by `redirect_iff` and `urlRaised_iff`, and no other theorem uses `no_gate_passes`. Not
listed, by the rule, since the goal or hypothesis each closes holds a variable: lines 464, 485, 496 and 510, where
`simp` closes that `none` is not `some o`, for the outcome `o` of the theorem's statement; line 570, where `simp`
closes the hypothesis `ask [] k = some a`; lines 669, 670, 671 and 672, where `simp` closes a hypothesis whose right
side is `some cs`; lines 323, 397, 521, 524, 532, 596, 606, 607, 616 and 617, where `rfl` closes a goal that holds a
variable (596 is the term that proves `handleAuthRun_none`); lines 353, 356 and 644, where a term `rfl` proves that a
term which names a variable is itself; line 314, where `rfl` stands only in a pattern of `rcases`, which substitutes
and closes nothing; and the other lines that hold `simp`, each a `simp only` on a goal or a hypothesis that names a
variable, some closing it and some rewriting it for the tactic after: 344, 347, 355 and 357 in `respond_sat`; 385 to
386 in `handleAuth_of_reads`; 392 to 393, 401, 405, 409, 413, 417, 421, 426 and 431 in `handleAuth_of_sat`; 450 to 451,
455 to 456, 460 to 462, 466 to 467, 469 to 470 and 472 to 473 in `respondAsked_sound`; 480, 483 and 487 in
`gateStepAsked_sound`; 498 to 499, 504 to 505, 508, 512 to 513 and 515 in `handleAuthAsked_sound`; 528 and 530 to 531
in `respondAsked_total`; 539 and 542 in `gateStepAsked_total`; 551, 555, 559 and 561 in `handleAuthAsked_total`; 575
and 578 in `ask_mem`; 604 in `body_unread_when_not_ok`; 614 in `not_ok_reads_null`; 624 and 631 in `no_gate_passes`;
674, 678, 682, 686, 690, 694 and 698 in `cookies_from_session`. No proof line of the file holds `decide`. The list was
made by a read of every proof line of the file, lines 305 to 715, by hand against the rule; no program of the tree
makes it. Not established: that the list is whole. Work that would establish it: a listing by the checker itself, or a
second read of the file against the rule.

## Maps for the conformance run

From the library's observed outcome to a constructor, by what the settled promise carries and never by a subclass
test:

- `sessionRaised`, `bodyRaised`, `gateRaised`, `urlRaised`: a rejection with the very object the recorded session
  call (the wrapped `createActionURL` threw it or the wrapped `Auth` rejected with it), the recorded parse, the gate
  callback or the recorded URL construction threw or rejected with, told apart by that identity. A rejection with
  any other object, the one the `Request` construction at line 11 would throw included, since neither wrapper sees
  it, is an outcome with no constructor and is not counted as agreement.
- `custom id cs`: a resolved `Response` that carries the header the run's gate puts on each `Response` it returns,
  with the label `id`.
- `redirect page cb cs`: a resolved `Response` with a Location header whose URL, parsed by the run, has the
  request's origin, the path `page` and the one query parameter `callbackUrl` whose value is `cb`.
- `next cs`: a resolved `Response` with neither. The map does not rest on the header `x-middleware-next`: no file
  of the tarball names it, and no cited line shows `NextResponse.next()` to set it.
- In each, `cs` is the list the resolved response's `headers.getSetCookie()` gives.

From a call to the entry point's arguments: `hasGate` is the truth value of the config's member `callbacks.authorized`; `signIn` is
`none` for undefined and null, a config with no `pages` member included, and `some` of the text otherwise;
`basePath` is the config's `basePath` as line 172 reads it (after `lib/env.js` 36 has written its default);
`origin` and `pathname` are the two parts of the URL the request was built from. The session row is
`Session.answered` with the response's `ok` and the values its headers' `getSetCookie()` gives, or
`Session.raised`; the parse row is `Body.parsed Sess.null` for null and `Body.parsed (Sess.value n)` for any other
value labelled `n`, or `Body.raised`; a gate row is keyed by the label of the value it was called with (`Sess.null`
for null) and answers `Verdict.response id loc` for an instance of `Response` (`loc` the text of its Location,
`none` where `headers.get` gives null), `Verdict.other b` for any other awaited value of truth value `b`, and
`Verdict.raised` for a throw or a rejection; a URL row is keyed by the Location text and answers whether the
construction returned.

The tests that separate two outcomes: the ok flag (clause 3); the presence of the gate (clause 4); the kind of the gate's answer (clauses 5 to 9); the Location absent, empty and not empty
(clauses 6 and 7); the parse returning or throwing (clause 6); the truth value (clauses 8 and 9); the equality of
the request's path with the sign-in page (clause 9). The node has no numeric threshold. The domain's bounds: a
request path, a configured page and a base path each of 256 characters; the path `/` and
a configured page `/`; a host name of 63 characters and one of one letter.

## Constants and tools

The two constants of the file, the code points of `/signin` (`[47, 115, 105, 103, 110, 105, 110]`) and of
`http://` (`[104, 116, 116, 112, 58, 47, 47]`), are the values `ord` gives over each text under the interpreter
whose version line is `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`. The file holds no table taken
from a data file and no `example`.

## Parameters and limits

The four parameters, each a Not established item below with its lines: the session call (`lib/index.js` 7-35),
the parse of the body `response.json()` (49), the gate callback `config.callbacks.authorized` (148) and the URL
parse of a Location text, `new URL(redirect)` (159).

Inputs the real entry point accepts and the Lean input type cannot hold, each with its item below: a request that
is no instance of `Request`; a `pages.signIn` or `basePath` of another kind; a request URL with a query or a
fragment.

Clauses 1 and 2 stay in the model (`Outcome.sessionRaised`, `Outcome.bodyRaised`) as what the two parameters can
answer; each has its Not established item below.

- Not established: the session call (a parameter; `lib/index.js` 7-35): what `@auth/core` 0.41.3 answers for the
  request's cookie, together with `getSession`'s action URL (`createActionURL`, lines 8-10), its request that carries
  only the incoming cookie header (lines 11-13), and the session callback it hands the dependency (lines 14-34); the
  dependency's bytes are not among this node's inputs. Work that would establish it: a node of `@auth/core`'s session
  action at 0.41.3 from its own registry tarball, composed with this one by a theorem that puts its function in this
  parameter's place; a node for `getSession`'s request and callback.
- Not established: a session call that rejects: clause 1 stays in the model with `Outcome.sessionRaised`, as what the
  session call's parameter can answer, although this node names no input on which the real dependency is known to
  reject rather than answer with a response that is not ok. Work that would establish it: the dependency node's
  statement of when its session action rejects; until then, the run's cases name each candidate it tried and what was
  observed; if the run finds no case that reaches it, clause 1 is written as a Not established item after the run and
  the proposed row's statement leaves it out.
- Not established: the parse of the body (a parameter; `lib/index.js` 49): that `response.json()` resolves to the
  value the body's JSON text writes and rejects on a body that is no JSON text. Work that would establish it: a model
  of the platform's JSON parse over the tree's text model, or a drawn case set.
- Not established: a parse that rejects after an ok response: clause 2 stays in the model with `Body.raised`, as what
  the parse's parameter can answer, although this node names no input on which the real dependency answers ok with a
  body that is no JSON text. Work that would establish it: the dependency node's statement of the bodies its session
  action writes, which closes the clause or shows it is never reached; if the run finds no case that reaches it,
  clause 2 is written as a Not established item after the run and the proposed row's statement leaves it out.
- Not established: the session value: the model carries a label for a value that is not null and not the value. Work
  that would establish it: a JSON value type in the model, and the body as text; until then the run labels the value,
  and the gate's recorded argument is the very object the parse resolved to.
- Not established: the gate callback, `config.callbacks.authorized` (a parameter; `lib/index.js` 148): the caller's
  own function, taken by the kind of its awaited answer; a returned object with a `then` method that is no promise, a
  `Response` of another realm, for which the test at line 151 is false, and a truthy gate member that is not a
  function, whose call throws `TypeError` and which the model reads as a thrown answer although no callback ran. Work
  that would establish it: input kinds and cases for each.
- Not established: the URL parse (a parameter; `lib/index.js` 159): for which texts the platform's `URL` constructor,
  given no base, returns. Work that would establish it: a model of the WHATWG URL parser's acceptance of an absolute
  URL, or a drawn case set over Location texts.
- Not established: the same-action test, `isSameAuthAction` (`lib/index.js` 187-202): where it holds, line 160 assigns
  `true` to the variable `authorized`, and no line after it reads that variable, so the model does not compute the
  test, and clause 7 rests on the reading of lines 160-185 that nothing there reads it. Work that would establish it:
  none beyond the cited lines; a case on each side of the test would show it changes nothing.
- Not established: a `next` package whose `NextResponse.next` is undefined, under which line 150 makes no call and
  line 181 builds a response from no body and no fields. Work that would establish it: the pinned `next` release's
  server text, cited.
- Not established: what `NextResponse.next()` and `NextResponse.redirect` build, and how the `next` package's request
  URL clones, sets its path and its query parameter and writes the result: the `next` package is not among the inputs,
  and the outcome map reads the final response. Work that would establish it: the pinned `next` release's server text,
  cited, or a node of it.
- Not established: the final response (`lib/index.js` 181-185): that the platform's `Response` constructor builds a
  response from another's body and fields and that the append keeps every set-cookie value after the response's own; a
  gate `Response` whose body was already read or is locked, one whose status the constructor refuses (the one
  `Response.error()` returns is such an instance), and one that carries set-cookie values of its own: clause 0 leaves
  each out, the first two because line 181 would then throw, an exit with no clause. Work that would establish it: a
  model of the platform's `Response` constructor and header list, and cases.
- Not established: the other forms of `auth`: with a handler (`lib/index.js` 115-124 and 163-170), with a config that
  is a function (56-101), with no argument (104-106) and for an API route (126-139). Work that would establish it: a
  node for each; the form with a handler is the next one, since its branch at line 163 is taken before the sign-in
  branch whatever the gate's truth value.
- Not established: a request that is no instance of the platform's `Request`, for which the test at line 108 is false
  and the call goes on to line 115 and line 127; the note at line 72 says that test can fail for a `NextRequest`, and
  the `next` package is not among the inputs. The model's input type cannot hold such a request. Work that would
  establish it: the pinned `next` release's request class, cited, and a case that records which branch ran.
- Not established: an environment in which `AUTH_URL` is set to a non-empty text, or in which `AUTH_URL` is not set
  and `NEXTAUTH_URL` is set to a non-empty text, under which `reqWithEnvURL` parses it and builds another request
  (`lib/env.js` 5-12); with `AUTH_URL` set to the empty text line 6 keeps it whatever `NEXTAUTH_URL` holds, and the
  request is used as given. Work that would establish it: a scope clause for it with its URL parse as a parameter, and
  cases.
- Not established: a `pages.signIn` that is neither undefined, null nor a text, and a `basePath` that is no text: line
  172 keeps the first as it is and writes the second into a text, and the model's input holds texts; the model's input
  type cannot hold either. Work that would establish it: input kinds and cases.
- Not established: a config on which a read the cited lines make raises, one whose member `callbacks` or whose gate
  member answers its two reads (lines 147 and 148) with two values, and one whose `pages` value `Object.values` cannot
  list (line 189), as an accessor member or a proxy may: clause 0 leaves each out. Work that would establish it: a
  scope clause and cases.
- Not established: a request of a subclass of `NextRequest`, and a request that holds an own member its construction
  did not give it (a `nextUrl` or a `headers` defined on the instance, say): clause 0 leaves each out; the reads at
  lines 144, 155, 173, 175 and 177 are then the subclass's or the member's. Work that would establish it: a scope
  clause with what each read gives as a parameter, and cases.
- Not established: a gate callback that changes the request it is handed, or the object a read of `nextUrl` gave,
  whatever it changes: line 148 hands the request over before the reads of `nextUrl` at lines 155, 173, 175 and 177, so
  one that sets the path of that object, puts a member of its own on it (a `clone`, say), or defines a member on the
  request during the call, can make a later line read or call something other than what the `next` package made for the
  request's URL; clause 0 leaves it out. Whether a later read of `nextUrl` gives the same object is the `next`
  package's, which is no input of this node. Work that would establish it: the pinned `next` release's request class,
  cited, or a scope clause with what each read of `nextUrl` gives as a parameter, and cases.
- Not established: a gate `Response` on which `headers`, `get` or `body` is not the platform's own, as for a subclass
  that defines one again or an instance given an own member: clause 0 leaves it out. Work that would establish it: an
  input kind and cases.
- Not established: a process in which, between the loading of the module and the return of the call, a built-in name
  the cited lines read was rebound, a method those lines call on a text, an array, a set or a header list, or
  `Object.values`, was replaced, or a class of the `next` package was changed: clause 0 leaves it out. Work that would
  establish it: a parameter for each, or a scope clause and cases.
- Not established: a request URL with a query or a fragment: the model's input is the origin and the path, so the
  redirect's other query parameters, which the clone at line 175 keeps beside `callbackUrl`, are not stated; the
  model's input type cannot hold them. Work that would establish it: the query as an input, with the platform's query
  serialization stated, and cases.
- Not established: that the run observes the session call through a module resolution hook that replaces `@auth/core`
  with a recording wrapper, the parse by replacing `json` on the recorded response object, and the URL parse by
  replacing the platform's URL constructor for the duration of the call, none of them through an argument of the
  library's own constructor or call; the gate is the one observed through an argument, the config. Work that would
  establish it: recording from the platform's own call events.
- Not established: the order in time of the settlements: the model says which outcome the returned promise settles to,
  not after how many turns. Work that would establish it: none in a model.
- Not established: a request path outside `pathOk`: one with a character outside the letters, the digits and `-_~/`, a
  `.` or a percent sign among them, one with an empty segment or a `/` at its end, or one above 256 characters: the
  theorems hold for every text, and the bound is where agreement with the library is claimed; it keeps to paths that
  the platform's URL parser and the `next` package's request URL give back as written, so that the comparison of
  clause 9 reads the path the case wrote. Work that would establish it: a model of the parser's path normalization and
  of the package's trailing-slash handling, and cases.
- Not established: a configured sign-in page outside `pathOk`, the empty text included: the theorems hold for every
  text; the path setter at line 176 writes such a page in another form, so the redirect's path would differ from the
  page the model carries. Work that would establish it: the same model, and cases.
- Not established: a base path outside `pathOk`: the theorems hold for every text; the bound keeps the default page,
  the base path followed by `/signin`, inside the same form. Work that would establish it: the same model, and cases.
- Not established: the base path `/` alone, under which the default page begins with two `/` and holds an empty
  segment: the theorems hold for it; whether the path setter keeps that form is not stated. Work that would establish
  it: the same model, and a case.
- Not established: an origin outside `originOk`: a scheme other than `http`, a port, a host with a dot, a hyphen or an
  upper-case letter, a host whose first character is a digit, which the URL parser can read as an address written in
  numbers, a host above 63 characters: the theorems hold for every text, and the bound keeps the request's `href`
  equal to the origin followed by the path, which the redirect's `callbackUrl` carries. Work that would establish it:
  a model of the URL parser's host and serialization, and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

## Conformance

Every conformance field of CITATION.json is empty and `validated_releases` is empty. No set reading enters this
node: the surface reads no clock of its own.
