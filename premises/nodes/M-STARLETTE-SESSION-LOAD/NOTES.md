# M-STARLETTE-SESSION-LOAD: Starlette `SessionMiddleware`, the request side

File: `grammar/StarletteSessionLoad.lean` (module `grammar.StarletteSessionLoad`, namespace
`Assure.StarletteSessionLoad`), importing nothing beyond core. Library: starlette on PyPI, releases 1.10.0 and
1.3.1, each pinned by its own sdist (`CITATION.json`, `ROWS.json`). Line numbers below are in
`starlette/middleware/sessions.py` at 1.10.0, then at 1.3.1 in brackets; the citations name each file by its path
inside the sdist (`starlette-<release>/starlette/...`), with its sha256 and lines.

## The surface

Which session an incoming request carries (what `scope["session"]` holds) and the flag `initial_session_was_empty`
that the response side reads, for a scope of another type, a lookup that raises, an absent session cookie, a cookie
the signer accepts and a cookie it refuses. The load decision (lines 42-59 [39-56]) and the cited cookie lookup are
byte-identical in both releases; the session class differs between them in its mutators only, and neither release
gives it a constructor of its own, so the load is the dict constructor's in both.

## The statement

The clauses, as `CITATION.json` holds them (its `statement`), with their sources:

- C0. The statement speaks of one call `await middleware(scope, receive, send)` in CPython, up to the point where the
  call hands the scope to the application or an exception leaves it. `middleware` is of class exactly
  `SessionMiddleware`, made by the class's constructor; its `session_cookie` is of class exactly `str` and its
  `max_age` is None or of class exactly `int`, both as the constructor stored them, and its `app` is the caller's
  application, of which nothing is stated but that it is called. `scope` is of class exactly `dict`, and the value
  under its key `type` is of class exactly `str`. What the lookup yields is taken as given: the lines from the making
  of the connection to the encoding of the cookie's string either raise, or find no cookie under the stored name, or
  give the bytes of that cookie's string. From the import of the package to the end of that span,
  `SessionMiddleware.__call__`, `HTTPConnection` with its `cookies` and `headers`, `Headers`, `cookie_parser` and
  `BadSignature`, as the modules' own lines bound them, are the release's and the signer library's, replaced by
  nobody. The five parameters stand at four places: the signer's `unsign` is `self.signer.unsign`, the decoder is
  `b64decode`, the parser is `json.loads`, and the session class, called with no argument or with the parsed value, is
  `Session`, each as the method's lines evaluate it. At each the statement speaks of whatever callable stands there
  during the call, through its answers alone, on these conditions: it is called as the cited lines call it, each
  parameter at most once in a call; `unsign` and the decoder each return a value of class exactly `bytes` or raise;
  the parser returns a value or raises; the session class returns, or, when called with the parsed value, raises; and
  none changes the scope, the middleware or a name this clause fixes. From the start of the call to the end of that
  span, code that changes one of those names, the middleware, the scope or what stands at one of the places, another
  task's or thread's included, is left out, whatever it changes. Each sentence of this clause that says something is
  so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do
  not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any
  other call. (3, 5, 8-9, 12, 16, 29-32, 42-59, 92, 95 [3, 5, 8-9, 12, 16, 28-31, 39-56, 88, 91].)
- C1. A scope whose type is neither `http` nor `websocket` is handed to the application as received, with no
  connection built, no cookie lookup and no session set. (43-45 [40-42].)
- C1a. For an http or websocket scope, an exception raised while the session cookie is looked up or while that
  cookie's string is encoded to UTF-8 leaves the middleware with no session set and the application not called: no
  handler encloses the lookup or the encoding. (47-51 [44-48]; `requests.py` 87-89 [86-88], 47-71 [46-70], 133-137
  [132-136], 150-160 [149-159]; `datastructures.py` 521-538 [505-522], 553-555 [537-539].)
- C2. When the lookup holds no cookie under the stored session cookie name, the session is the session class called
  with no argument and the flag `initial_session_was_empty` is true; the application is then called with that session
  in the scope. (31, 48, 50, 58-59, 92, 95 [30, 45, 47, 55-56, 88, 91], and the lookup lines of C1a.)
- C3. When the lookup holds a cookie under that name, the signer's `unsign` is called on the UTF-8 encoding of that
  cookie's string together with the stored age limit, passed on unchanged. (8, 30, 32, 50, 51, 53 [8, 29, 31, 47, 48,
  50], and the lookup lines of C1a.)
- C4. When the signer returns bytes, the base64 decoder returns bytes for those, the JSON parser returns a value for
  those, and the session class returns a session for that value, that session is the one set and the flag is false;
  the application is then called with it in the scope. (3, 5, 9, 53-55, 92, 95 [3, 5, 9, 50-52, 88, 91].)
- C5. When, of those four calls taken in that order, the first not to return raises the signer library's
  bad-signature error or a subclass of it, the session is the session class called with no argument and the flag is
  true; the application is then called with that session in the scope. (3, 5, 9, 48, 52, 53-54, 56-57, 92, 95 [3, 5,
  9, 45, 49, 50-51, 53-54, 88, 91].)
- C6. When, of those four calls taken in that order, the first not to return raises any other exception, the
  exception leaves the middleware with no session set and the application not called. (3, 5, 9, 52-57 [3, 5, 9,
  49-54].)

Lines 61 and 80 [58 and 76] (the wrapper `send_wrapper` and its one read of the flag) serve the conformance reading
only and go under no clause.

### Wording choices against the source

The clauses follow the control flow of lines 43-59 [40-56]. These are the choices of wording.

- No clause text holds a line number: the lines live in the citations.
- C1 says "no connection built": line 47 [44] constructs `HTTPConnection` only after the scope test returns.
- C1a speaks of the lookup and the encoding. It does not name the connection's construction at 47 [44], though that
  line stands before the `try` as well: its one assertion, at `requests.py` 88 [87], repeats the scope test and, for a
  plain dict scope of plain data, cannot fail after it, and the `scope["headers"]` read (which also stores a list back into the scope) happens later, in the lookup,
  through `datastructures.py` 538 [522]. Beyond that assertion, the constructor's cited lines (`requests.py` 87-89
  [86-88]) and the rest of the class show nothing else a plain dict scope of plain data could fail on there. Checked
  in both pinned `requests.py` files: the class line (81 [80]) names two bases, `Mapping[str, Any]` and
  `Generic[StateT]`, and no metaclass; beside the constructor the class body defines `__getitem__`, `__iter__` and
  `__len__`, sets `__eq__` and `__hash__` to `object`'s, and defines twelve properties and `url_for`; and neither file
  holds `__new__`, `__setattr__`, `__slots__` or the word `metaclass` anywhere. What the two bases bring to the
  construction is the interpreter's and is not in the pinned files, so the construction is left to a Not established
  item ("An exception from the connection's construction ...").
- C3 says "when the lookup holds a cookie under that name" and names `unsign`, so that the clause reads alone in the
  row statement.
- C5 and C6 say "of those four calls taken in that order, the first not to return": the calls are made in sequence at
  53-54 [50-51], a later call is made only when the earlier ones returned, and the answer that decides is the first
  exception. This is what `Loads` encodes.

Clause 5's three later-call cases (the decoder, the parser or the session class raising the bad-signature error) stay
in the statement and in `Loads` though no case can reach them unless one of those three calls raises that error: the
handler at 56 [53] covers those calls and the join needs the constructors (Not established item: "The bad-signature
error raised by the decoder, ..."). Clause 1a keeps its words on the encoding at line 51 [48] though no case can make
it fail unless the cookie lookup finds a string the encoding refuses: that line stands before the `try` at 52 [49],
so a failure there leaves the middleware; the model carries it as the lookup answer `raised`, with no constructor of
its own (Not established item: "An encoding failure of the cookie's string ...").

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from starlette/middleware/sessions.py 3-3, 5-5, 8-9, 12-12, 16-16, 29-32, 42-59, 92-92, 95-95 of the pinned 1.10.0 archive; the lines given are that release's, and for each of them the node's citations give the like range of 1.3.1, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of one call `await middleware(scope, receive, send)` in CPython," | condition, explicit, with where the part spoken of ends | sessions.py 42-59 name the method; 16-16 the class |
| 2 | "`middleware` is of class exactly `SessionMiddleware`, made by the class's constructor;" | condition, what the call is made on; that the constructor stores the cookie's name and the age is shown by sessions.py 29-32 |  |
| 3 | "`scope` is of class exactly `dict`, and the value under its key `type` is of class exactly `str`." | condition, what the call is handed |  |
| 4 | "What the lookup yields is taken as given:" | treatment, its three outcomes leave no call out; the span it names lies in sessions.py 42-59 |  |
| 5 | "From the import of the package to the end of that span, `SessionMiddleware.__call__`, `HTTPConnection` with its `cookies` and `headers`," | condition, the process |  |
| 6 | "The five parameters stand at four places:" | shown | sessions.py 42-59 |
| 7, first part | "At each the statement speaks of whatever callable stands there during the call, through its answers alone, on these conditions:" | treatment |  |
| 7, second part | "it is called as the cited lines call it, each parameter at most once in a call;" | condition, explicit, what each answer is, to the end of the sentence; that the lines call each at most once in a call is shown by sessions.py 42-59 |  |
| 8 | "From the start of the call to the end of that span, code that changes one of those names, the middleware, the scope or what stands at one of the places," | condition, explicit, the process |  |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types: `ScopeType` (`http`, `websocket`, `other`), `Lookup` (`raised`, `absent`, `present data`), `Answer α`
  (`value a`, `refused` for the bad-signature error or a subclass, `raised` for any other exception),
  `SignerResult := Answer (List UInt8)`, `Outcome S` (`passthrough`, `session s initialEmpty`, `error`). Each derives
  `Repr` and `DecidableEq`.
- The model is generic in `A` (the age limit, only passed on), `J` (the parsed JSON value) and `S` (the session),
  with no class constraint on any of them.
- Parameters, each an argument of both the Prop and the program and none described by a clause: `unsign : A → List
  UInt8 → SignerResult` (the timestamp signer built at 30 [29] from the signing key, as a function of the age limit and
  the bytes, read at one clock instant), `b64` (`base64.b64decode` with its default arguments), `json` (`json.loads`
  on bytes), `mk : J → Answer S` (the session class on the parsed value, which is the interpreter's dict constructor)
  and `empty : S` (the session class called with no argument). No theorem assumes a property of any of them.
- The Prop, `Loads unsign b64 json mk empty st maxAge lk o`: an inductive relation of twelve constructors, written
  from the clauses, each clause's number in its doc comment: `other` (C1), `lookupRaised` (C1a), `absent` (C2),
  `accepted` (C3, C4), `signerRefused`, `decoderRefused`, `parserRefused`, `classRefused` (C3, C5), `signerRaised`,
  `decoderRaised`, `parserRaised`, `classRaised` (C3, C6). Every constructor but `other` carries
  `st = ScopeType.http ∨ st = ScopeType.websocket`; every other premise is an equation on one parameter's answer,
  and the lookup's answer is the relation's index. Clause 3 has no constructor of its own: it is the premise on
  `unsign maxAge data` that the constructors of clauses 4, 5 and 6 carry, the signer being asked about exactly the
  lookup's bytes and the stored limit.
- The program, `load`: nested matches in source order, written from lines 43-59 [40-56]: the scope test, the lookup
  answer, then `unsign`, `b64`, `json` and `mk`, each answer told apart as the handler at 56 [53] tells it.
- Independence. At this size both definitions have the same case tree. Independence here is the two forms: a relation
  of equations (`Loads`) and a nest of matches (`load`), with `load_iff` proved by cases on the relation's proof in
  one direction and by naming each parameter's answer (`cases hu : unsign maxAge data`, and so on) in the other.
  Neither definition is stated by unfolding the other.
- The domain, `inDomain scope lk maxAge`: true except for a present cookie whose bytes number more than 4096. It
  reads the input alone and is a hypothesis of no theorem. Every conformance case must lie inside it.

## The domain

The surface's thresholds, which a case list has to straddle: the scope's type http or websocket against any other; the
session cookie's name found against not found; the bad-signature error or a subclass against any other exception;
all four delegated calls returning against one of them raising; an age equal to the limit against one second more;
a limit of zero against no limit; and the domain's own bound, a cookie string of exactly 4096 bytes.

`inDomain`, as the Lean file holds it:

```lean
def inDomain (_scope : Nat) (lk : Option (Option (List UInt8))) (_maxAge : Option Nat) : Bool :=
  match lk with
  | some (some d) => decide (d.length ≤ 4096)
  | _ => true
```

It has one conjunct, listed here beside its Not established item:

- `d.length ≤ 4096`, for a present cookie's bytes `d`: a size bound. Its reason is the cost of evaluating the case in
  the kernel. Its item is "Inputs outside `inDomain`: a session cookie whose encoded string is above 4096 bytes ...",
  whose work is a run and a kernel replay at larger sizes.

The scope number and the age limit carry no conjunct, and a lookup answer of raised or absent is inside the domain.
The conjunct is wider than the real calls: a byte list of at most 4096 bytes that no cookie lookup and encoding gives
is inside the domain (Not established item: "Lookup answers that no call gives ..."), and an exact conjunct needs the
lookup node.

## Theorems (all quantified over every input and every choice of the five parameters)

The statements, as the Lean file holds them:

```lean
variable {A J S : Type}
  (unsign : A → List UInt8 → SignerResult) (b64 : List UInt8 → Answer (List UInt8))
  (json : List UInt8 → Answer J) (mk : J → Answer S) (empty : S)

theorem load_loads (st : ScopeType) (maxAge : A) (lk : Lookup) :
    Loads unsign b64 json mk empty st maxAge lk (load unsign b64 json mk empty st maxAge lk)

theorem loads_load (st : ScopeType) (maxAge : A) (lk : Lookup) (o : Outcome S)
    (h : Loads unsign b64 json mk empty st maxAge lk o) :
    load unsign b64 json mk empty st maxAge lk = o

theorem load_iff (st : ScopeType) (maxAge : A) (lk : Lookup) (o : Outcome S) :
    Loads unsign b64 json mk empty st maxAge lk o ↔ load unsign b64 json mk empty st maxAge lk = o

theorem refused_eq_absent (st : ScopeType) (maxAge : A) (data : List UInt8)
    (h : unsign maxAge data = Answer.refused) :
    load unsign b64 json mk empty st maxAge (Lookup.present data) =
      load unsign b64 json mk empty st maxAge Lookup.absent

theorem flag_false_iff (st : ScopeType) (maxAge : A) (lk : Lookup) (s : S) :
    load unsign b64 json mk empty st maxAge lk = Outcome.session s false ↔
      (st = ScopeType.http ∨ st = ScopeType.websocket) ∧
      ∃ data b d j, lk = Lookup.present data ∧ unsign maxAge data = Answer.value b ∧
        b64 b = Answer.value d ∧ json d = Answer.value j ∧ mk j = Answer.value s

theorem nonempty_needs_accept (st : ScopeType) (maxAge : A) (lk : Lookup) (s : S) (f : Bool)
    (h : load unsign b64 json mk empty st maxAge lk = Outcome.session s f) (hs : s ≠ empty) :
    ∃ data b, lk = Lookup.present data ∧ unsign maxAge data = Answer.value b
```

- `load_iff` is the join; `load_loads` and `loads_load` are its two directions.
- `nonempty_needs_accept` has no converse: an accepted cookie can load the empty session with the flag false (a signed
  empty JSON object gives the session class's empty value with the flag false, by `flag_false_iff` whenever `mk`
  answers `empty`).

The proofs go by cases (on the scope type, the lookup answer, each parameter's answer and the relation's proof),
with `simp only` over `load` and the named answer equations, `rw`, and `rfl` on terms with free variables. Plain
`simp` closes a constructor's scope premise once the scope's case is fixed, eleven times in `load_loads`; that
premise is a side goal of a case. No proof uses `decide`, and no theorem rests on `rfl` or evaluation over a closed
constant. Axioms: `propext` only for the theorems. No open goal.

## The interface for the conformance run

`loadTable scope lk maxAge unsignT unsignD b64T b64D jsonT jsonD mkT mkD empty : Outcome (List UInt8)` is `load` at
`A := Option Nat` and `J := S := List UInt8` (the bytes of a rendering of the value that the harness fixes and that
keeps apart the values its cases need kept apart), applied to its decoded arguments, with no case analysis of the
middleware's behaviour of its own. Its inputs:

- `scope`: 0 http, 1 websocket, any other number a scope of another type (`scopeOf`).
- `lk`: the lookup's answer for the scope together with the encoding at line 51 [48]: `none` an exception left those
  lines, `some none` no cookie under the session cookie's name, `some (some d)` the cookie's string encoded to the
  bytes `d` (`lookupOf`). For a scope of another type the middleware makes no lookup: the answer recorded is the one
  the same scope gives with its type set to http.
- `maxAge`: the stored age limit, `none` for None, `some n` for the natural number `n`.
- Each recorded call is a table with a default (`tableFn`, read with core's `List.lookup` and `Option.getD`): an
  answer is `some (some a)` for a returned value `a`, `some none` for the bad-signature error or a subclass, and `none`
  for any other exception (`answerOf`). `unsignT` is keyed by the age limit and the bytes the signer was called with;
  `b64T` by the bytes the decoder was called with, its value the bytes it returned; `jsonT` by those bytes, its value
  the harness's rendering of the parsed value; `mkT` by that rendering, its value the rendering of the session.
  `empty` is the rendering of the session class called with no argument.

The definitions of this file that the entry point reaches (`load`, `answerOf`, `lookupOf`, `scopeOf`, `tableFn` and
`loadTable` itself) have no recursion, and the file holds no `partial`, `termination_by` or `decreasing_by`. From core
the entry point reaches `List.lookup`, `Option.getD`, the `BEq` instances Lean resolves for the two key types
(`List UInt8` for the decoder's, the parser's and the session class's tables, and `Option Nat × List UInt8` for the
signer's, which brings in equality on the pair, the option, the natural number, the byte list and the byte), and
whatever the match on the literals 0 and 1 in `scopeOf` elaborates to. Which core definitions those are, and how each
is defined, was not printed (Not established item: "Which core definitions the entry point reaches ...").

How each observed outcome maps to a constructor of `Outcome`, as the run reads it:

- `passthrough`: the stub application is called, the scope has no `session` key, and the `send` it receives is the
  caller's own.
- `session s f`: the stub is called; `s` is the rendering of `scope["session"]`, and `f` is the content of the cell
  named `initial_session_was_empty` in the closure of the `send` it receives (the wrapper defined at 61 [58], which
  reads the flag at 80 [76], handed over at 92 [88]), for http and websocket scopes alike.
- `error`: an exception of any class leaves the middleware, the stub is not called, and the scope has no `session`
  key.

These readings take a scope that arrives with no `session` key. A scope that arrives already holding one is a Not
established item ("A scope that arrives already holding a `session` key ...").

The two marks of the loaded session, read by the stub on entry, are recorded beside each case and are outside the
compared outcome.

## The case list and the runs

Every call these runs recorded was made with the sessions module's name `HTTPConnection`, the release's own class,
replaced by a recording subclass of it, beside the recording stand-ins at the four parameter places and a fixed clock
inside the signer's module. Clause 0 speaks of a call in which every cited name is what the modules' own lines bound,
so every recorded call stands outside the statement: each figure below is a figure of those runs, made with that
replacement, and none shows agreement of the model with the release's method called as clause 0 says.
`CITATION.json` lists no validated release and its conformance values are empty; a Not established item says what
would bring a run inside.

`CASES.json` holds 63 cases, inputs only. `CONFORMANCE.json` names each release's record and observed tables; they
are in this folder as the run wrote them, with the one substitution that file states. The run was made once, on a
host, at the commit that added the case list; the Lean file and the case list are the same bytes there as here.
For each release and each case it made one call, with that replacement, and had Lean's kernel check the case's
equations: one on the outcome, one on the domain, and the miss equations described next. In those runs all 63 cases agree at 1.10.0 and at 1.3.1,
and all are inside the domain. Two cases carry a cookie string of exactly 4096 bytes, the domain's bound. A planted
equation that must fail is in each replay file and outside the counts.

What agreement shows. The model reads four outside functions from the run's tables, and a key with no row answers
a default the replay sets per case against the case's outcome. For each recorded row the replay also holds one more
equation, with that row taken out, which closes only if the outcome changes: all 140 close at each release, over
50 cases; the other 13 cases recorded no row. A case agrees only if all its equations close.

What the list does not reach. Clause 5 has cases through the signer only (16 of them). The same error raised by the
decoder, the parser or the session class has no case, and neither has an encoding failure of the cookie's string
(clause 1a). Two limits below say why no case can reach them.

What the record tells. The driver compares a case's labels with the sides its record shows, and no case differs.
Two labels are left out of that comparison as ones a record cannot tell: `C1:http` and `C1:websocket`, which 59 of
the 63 cases carry.

This is the list's second conformance run. The first agreed on all 63 cases at both releases and is not what this
node rests on: its replay held no miss equations, and the case list then said of itself that it was written before
any run, which was false, since it had been dry-run on a Mac against a hand-written stand-in for the library's side, with no call of the library. The list is committed anew with a sentence that is true of it. A Mac run is
an illustration and no evidence.

## Constants and examples

The Lean file holds no example and no constant copied from the package or its tests. The base64 and JSON parameters
are tables the run records; the model computes nothing that would need an independent tool.

## Not established

Each item is in `CITATION.json` (`not_established`) as well.

- Not established: The signer (parameter `unsign`): what the timestamp signer built from the signing key with the
  signer library's defaults accepts, what it refuses, what an age limit of None means, and its reading of the clock; a
  theorem over one `unsign` speaks of one clock instant. Work that would establish it: M-ITSDANGEROUS-UNSIGN, a model
  proposed beside this one and not in the tree at this base, and a model of the signer's timestamp check, not yet
  written.
- Not established: Which itsdangerous and which anyio release run under each Starlette release: both are named unpinned
  or by range, and a run fixes one release of each, named in its record. Work that would establish it: The run repeated
  with each release the declared ranges admit.
- Not established: Which interpreter runs under each release: 1.10.0 declares Python 3.11 or later and 1.3.1 declares
  3.10 or later, and a run fixes one interpreter, named in its record. Work that would establish it: The run repeated
  on each supported interpreter line.
- Not established: The default, non-validating base64 decoder (parameter `b64`, `base64.b64decode` with its default
  arguments). Work that would establish it: A small node on top of M-B64, which models the validating decoder.
- Not established: The JSON parser (parameter `json`, `json.loads` on bytes). Work that would establish it: M-PY-JSON,
  once its value domain is held against what a session cookie carries.
- Not established: The session class called with no argument (parameter `empty`): the model takes its result as given.
  Work that would establish it: The same read or small node as the session class on a parsed value.
- Not established: The session class on a parsed value (parameter `mk`): which JSON values the interpreter's dict
  constructor accepts and what session each gives. Work that would establish it: A read of the pinned interpreter's
  source, or a small node.
- Not established: The cookie lookup and the UTF-8 encoding of the cookie's string: which header and which name=value
  piece win, the Latin-1 decoding, the interpreter's unquoting, and that the bytes are the UTF-8 encoding of the string
  found; the model takes the lookup's answer as an input and carries the bytes, never the string. Work that would
  establish it: A lookup node written from the cited `requests.py` and `datastructures.py` lines with the unquoting as
  its parameter, joined to M-UTF8.
- Not established: The bad-signature error raised by the decoder, the parser or the session class (the three later-call
  constructors of clause 5): the model follows the handler, which covers them, and no case can reach them unless one of
  those three calls raises that error. Work that would establish it: A read of the three functions on each supported
  interpreter showing that none raises that class.
- Not established: An encoding failure of the cookie's string (clause 1a's words on the encoding): the model's lookup
  answer `raised` covers it, and no case can reach it unless the cookie lookup finds a string the encoding refuses.
  Work that would establish it: The lookup node, which bounds the code points a cookie string can hold.
- Not established: An exception from the connection's construction, which stands before the lookup and inside no
  handler: its one assertion repeats the scope test, which has passed by then, so no plain dict scope of plain data
  makes that assertion fail when assertions are on; what the class's two bases bring to the construction is the
  interpreter's and is not in the pinned files. The statement does not speak of it, and the model's lookup answer
  `raised` would cover it. Work that would establish it: The lookup node, started at the connection's construction and
  written from the cited constructor lines, with a read on each supported interpreter of what the class's two bases
  bring to the construction, showing that for a plain dict scope of plain data it cannot raise once the scope test has
  passed.
- Not established: The accessed and modified marks of a session as loaded: they are not in the model, and they rest on
  the dict constructor not calling the session class's own mutators. Work that would establish it: A model of this
  middleware's response side, not yet written, which carries the marks.
- Not established: A scope with no `type` key, which the scope test subscripts: outside the model's input type
  (`ScopeType` holds http, websocket and another type only). Work that would establish it: A fourth scope kind, one
  clause and one case.
- Not established: A scope that arrives already holding a `session` key: the middleware accepts it, and the model's
  input holds of a scope only its type and its lookup answer, so it cannot tell such a scope apart. The outcome
  readings take no session set to mean the key is absent; for such a scope the key is left as it arrived when the scope
  is handed on (clause 1) and when an exception leaves (clauses 1a and 6). Work that would establish it: The readings
  changed to say the key is as it arrived, with one case each for clauses 1, 1a and 6 on a scope that arrives holding
  the key.
- Not established: A scope that is not a plain dict of plain data: a mapping that refuses a write or answers a read
  differently the second time, or a `type` value that is not a str, whose comparison may raise or answer differently.
  The cited lines read the scope's `type` at the scope test and again in the connection's assertion, and write to the
  scope in the lookup and where the session is stored. The model's input holds of a scope only its type and its lookup
  answer, so it cannot tell such a scope apart. Work that would establish it: A case class with such a scope and an
  outcome for a failed write of the session.
- Not established: An age limit that is neither None nor a natural number: the model passes any value on, and the entry
  point's input type (`Option Nat`) holds only those two kinds. Work that would establish it: The entry point widened
  to another age-limit type, with cases for it.
- Not established: Releases 1.7.0 and 1.9.0. Work that would establish it: Their sdists pinned, their cited lines read,
  and the run repeated at each.
- Not established: Inputs outside `inDomain`: a session cookie whose encoded string is above 4096 bytes. The bound's
  reason is the cost of evaluating the case in the kernel. The theorems hold at every size; the bound is where
  agreement with the library is claimed. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Lookup answers that no call gives: `inDomain` holds every byte list of at most 4096 bytes as a
  present cookie's bytes, while the middleware's bytes are only ever what the UTF-8 encoding returns for a string the
  cookie lookup found. A byte list of at most 4096 bytes outside that set is inside the domain and stands for no real
  call: the model gives it an outcome, and no run of the library can reach it or refute it. An exact conjunct needs the
  lookup node (the set of byte lists the lookup can return), which is this item's work. Work that would establish it:
  The lookup node joined to M-UTF8, which would say which byte lists the lookup and the encoding can give; the domain
  could then hold only those.
- Not established: Which core definitions the entry point reaches, and that none is defined by well-founded recursion:
  `List.lookup`, `Option.getD`, the equality instances its table keys resolve to (the keys are byte lists and, for the
  signer's table, a pair of an optional natural number and a byte list), and whatever the match on the literals 0 and 1
  in `scopeOf` elaborates to. `inDomain` reaches `List.length` and the decision of `≤` on natural numbers, also not
  printed. No print of those definitions was made. Work that would establish it: A print of every core definition the
  entry point and `inDomain` reach, each with its definition, under Lean 4.35.0, or the kernel replay of the cases,
  which fails on a definition it cannot unfold.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.
- Not established: That the cookie lookup also writes to the scope: it stores the scope's `headers` back as a list
  (datastructures.py 538 [522]), so the application receives a scope changed in that one value. The model's outcome
  holds the session and the flag only. Work that would establish it: The lookup node, which would state what the lookup
  leaves in the scope.
- Not established: That the model asks a table no question the library did not ask, where the answer would not change
  the outcome. The entry point reads the signer, the decoder, the parser and the session class from the run's tables,
  and a key with no row answers a default the replay sets per case against the case's outcome: the refusing answer
  where the library ended in an error, the raising answer everywhere else. For each recorded row the replay holds one
  more equation, with the row taken out, that closes only if the outcome changes: all 140 close at each release, over
  50 cases, so every recorded answer is shown to be asked for. The other 13 cases recorded no row. What no equation can
  show is a question beyond the recorded ones whose answer leaves the outcome as it is. Work that would establish it:
  An entry point in which a miss is its own answer, one the library never gives, so that no equation can close on it.
- Not established: How the run records what the functions outside the cited lines answer: the travelling driver puts a
  recording object in the place of each such function and, where a function cannot be replaced, records one call up or
  by its own call after the library returned. A replaced object can change the path the library takes, so each table
  holds the answers on the path the driver's objects gave. In this unit's run the signer is recorded through a stand-in
  assigned to the middleware object's `signer` attribute after the constructor returns: the constructor builds the
  signer itself and takes none as an argument, and the stand-in calls the signer it built. The decoder, the parser, the
  session class and the connection class are recorded through stand-ins for those names in the library module's
  globals, and the signer reads its clock from a stand-in for `time` in its own module that answers the case's fixed
  instant. So each call the run observed was made on a middleware object whose `signer` attribute was assigned after
  construction; the statement takes the signer's answer as a parameter and says nothing of how the object came to hold
  it. Work that would establish it: Observation from the interpreter's own call and return events, with nothing put in
  a callable's place, under a call description that the base's own harness runs.
- Not established: A middleware that is an instance of a subclass of `SessionMiddleware`, or whose `session_cookie` is
  not a `str` of exact class as the constructor stored it: clause 0 leaves each out; the method reads both attributes
  anew at each line that names them. Work that would establish it: A statement over what each read gives, with cases.
- Not established: A callable at one of the four places that answers with another kind of value than clause 0 lists,
  or that changes the scope, the middleware or a name clause 0 fixes; a cited name bound again after import; and code
  that changes one of them while the call runs: clause 0 leaves each out, whatever it changes. Work that would
  establish it: A statement of the call over the state at each of its steps, with cases.
- Not established: That the model agrees with the release's method called with every cited name its own. In every call
  the recorded runs made, the sessions module's `HTTPConnection` stood replaced by a recording subclass, so each
  recorded call stands outside clause 0, and the runs' figures are figures of calls made with that replacement. Work
  that would establish it: A run that makes, beside each recorded call, a plain call with nothing in the place of a
  cited name, and writes its record only where the two outcomes are equal.
