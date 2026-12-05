# M-FLASK-OPEN-SESSION: a Lean model of flask's `SecureCookieSessionInterface.open_session`

File: `grammar/FlaskOpenSession.lean` (module `grammar.FlaskOpenSession`, namespace `Assure.FlaskOpenSession`, no
imports: core only). Library and release: `CITATION.json` (PyPI `flask` 3.1.3, its sdist, the cited files under
`flask-3.1.3/src/flask/`). Proposed row: `ROWS.json`.

Surface: what `SecureCookieSessionInterface.open_session` (`src/flask/sessions.py`) returns and what leaves it
otherwise: the early return when the app has no usable signing key, the cookie jar's answer for the configured
cookie name, the age limit it computes from the configured session lifetime, what it does with the answer of the
serializer's `loads`, and what it does with the answer of the session class, called with no argument or on the
loaded value.

In these notes "the signing key" is the configuration entry `SECRET_KEY`, which the `ConfigAttribute` named
`secret_key` reads (line 216 of `src/flask/sansio/app.py`), and "the fallback keys" is the configuration entry
`SECRET_KEY_FALLBACKS`, which `get_signing_serializer` reads (line 309 of `src/flask/sessions.py`). The cookie name
is the entry `SESSION_COOKIE_NAME`, which `get_cookie_name` reads, and the session lifetime is the entry
`PERMANENT_SESSION_LIFETIME`, which the `ConfigAttribute` named `permanent_session_lifetime` reads through
`_make_timedelta`.

## The statement

Text is Python `str`. A range with no file named is of `flask-3.1.3/src/flask/sessions.py` (sha256
`7b2c11aa6cad4e66275ff102efcf980462684dce570ff951a61406e4b6cdd5dd`, 385 lines). The other cited files are
`flask-3.1.3/src/flask/sansio/app.py` (sha256 `c211944500e43748e6852e021ceec343de861a5652d2411390a9009284639785`,
964 lines), `flask-3.1.3/src/flask/config.py` (sha256
`3e2a85d033da9ba1d6d051f8087d61a574c17b7d0d4b38cf10ec2bcf56fa92dd`, 367 lines) and `flask-3.1.3/src/flask/app.py`
(sha256 `93bb56f0b1d14a57548baccab0528aec0c5afd62f8ceed5edb03cdb6122cbbba`, 1536 lines).

0. The statement speaks of a call `open_session(app, request)` on an instance of the class
   `SecureCookieSessionInterface` and of no subclass, whose own dictionary is empty, as calling the class with no
   argument leaves it, the class and its base `SessionInterface` being as the release's own lines made them, so that
   `open_session`, `get_signing_serializer`, `salt`, `serializer`, `key_derivation`, `digest_method` and
   `session_class` are what the lines of the class bind to those names and `get_cookie_name` is what the lines of the
   base bind to it, each object as those lines made it (so its `session_class` is `SecureCookieSession`), for an app
   that is an instance of the class `Flask` and of no subclass, whose `config` attribute is the mapping its
   constructor made, an instance of the release's `Config` class and of no subclass, and on which the two attributes
   that read the signing key and the session lifetime from that mapping resolve to the descriptor objects the
   release's own lines bind to those names, each as those lines made it, and whose config holds the signing key as
   None, a str of class exactly str or bytes of class exactly bytes, the fallback keys as None or a list of class
   exactly list whose members are each of class exactly str or exactly bytes, the cookie name as a str of class
   exactly str, and the session lifetime as an int of class exactly `int` or a `datetime.timedelta`, of class exactly
   `datetime.timedelta`, with no part below one second, so that the lifetime's whole seconds are an integer n with
   `timedelta(seconds=n)` inside the interpreter's range. Of the request the statement asks only that its `cookies`
   attribute gives an object whose `get` can be called on the cookie name; what that call answers, None or a str of
   class exactly str, what the `loads` of the serializer that `get_signing_serializer` returned does on a value and an
   age limit, and what the session class does when it is called are taken as given; the key list and the serializer
   that `get_signing_serializer` builds past its early return, and the cookie jar's lookup, are each taken to return.
   `BadSignature` is itsdangerous's class of that name, and the one handler of the `try` in `open_session` catches an
   instance of it, a subclass included, and nothing else. The names the cited lines read from their own modules and
   from the interpreter's builtins are bound as the release's own lines and the interpreter bind them, rebound by
   nobody, and the objects so bound are as those lines and the interpreter made them. Clauses 1 to 8 stand in the
   order the call runs them, and each of clauses 2 to 8 speaks only of a call that no earlier clause has ended. Each
   sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer
   the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of
   calls of which each is so, and says nothing of any other call. (10, 100, 171, 284, 291, 293, 296, 300, 301, 303,
   307-321 and 323-335; `sansio/app.py` 52-56, 196, 216, 225-228, 319 and 482-496; `config.py` 35-44, 46-47 and 50;
   `app.py` 183-185 and 190.)
1. When the signing key's truth value is false (None, the empty str or the empty bytes), `get_signing_serializer`
   returns None and `open_session` returns None, reading neither the cookie jar nor the lifetime. (303-305 and
   324-326; `sansio/app.py` 216; `config.py` 35-44.)
2. Otherwise the cookie jar is asked once for the configured cookie name, `request.cookies.get(name)`, and its
   answer, a str or None, is the cookie value that clause 3 tests. (171-173 and 327.)
3. When that value is None or the empty str, the session class is called with no argument, and what it returns is
   the call's result while an exception it raises leaves `open_session` unchanged, the call standing outside the
   `try`. (328-329; 57-80 and 301.)
4. Otherwise the age limit is `int(app.permanent_session_lifetime.total_seconds())`, which for a lifetime in the
   statement's scope is the lifetime's whole seconds n, an int config value being read through `timedelta(seconds=n)`
   first. (330; `sansio/app.py` 52-56 and 225-228; `config.py` 35-44.)
5. Then `loads(value, max_age=limit)` is called once inside the `try`, and an exception from it that is no instance
   of `BadSignature` leaves `open_session` unchanged. (10 and 331-335.)
6. When `loads` returns a value, the session class is called once on that value inside the `try`, and what it
   returns is the call's result. (332-333.)
7. When that call of the session class raises an exception that is no instance of `BadSignature`, the exception
   leaves `open_session` unchanged. (10 and 331-335.)
8. When `loads`, or the session class called on the loaded value, raises an instance of `BadSignature`, a subclass
   included, the session class is called with no argument inside the handler, and what it returns is the call's
   result while an exception it raises leaves `open_session`. (10 and 331-335.)

### What was held against the cited lines

Each clause was held against its cited lines of the sdist, whose files hash to the sha256 given above: clause 0 against
10, 100, 171, 284, 291, 293, 296, 300, 301, 303, 307-321 and 323-335, `sansio/app.py` 52-56, 196, 216, 225-228, 319 and
482-496, `config.py` 35-44, 46-47 and 50, and `app.py` 183-185 and 190; clause 1 against 303-305 and 324-326,
`sansio/app.py` 216 and `config.py` 35-44; clause 2 against 171-173 and 327; clause 3 against 328-329, 57-80 and 301;
clause 4 against 330, `sansio/app.py` 52-56 and 225-228 and `config.py` 35-44; clause 5 against 10 and 331-335; clause
6 against 332-333; clause 7 against 10 and 331-335; clause 8 against 10 and 331-335. Those lines hold the early return
of `get_signing_serializer` at 303-305 on the key's truth value, the calls of `open_session` in the order 324, 327, 329
(behind the test of 328), 330, 332, 333, the `try` at 331 with its one handler at 334, and the two calls of the session
class with no argument at 329 and 335, neither under a handler. No clause's text names a line; the lines are in each
clause's citations. The clauses are numbered 0 to 8, none is split, and none stands under Not established.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/flask/sessions.py 10-10, 57-80, 100-100, 171-173, 284-284, 291-291, 293-293, 296-296, 300-301, 303-305, 307-321 and 323-335, src/flask/sansio/app.py 52-56, 196-196, 216-216, 225-228, 319-319 and 482-496, src/flask/config.py 35-44, 46-47 and 50-50 and src/flask/app.py 183-185 and 190-190 of the pinned 3.1.3 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call open_session(app, request) on an instance of the class SecureCookieSessionInterface and of no subclass," | condition, explicit: what the call is handed, and the process (the class and its base as the release's lines made them) | sessions.py 284-284 names the class; 323-335 is the method |
| 1, a phrase | "so that open_session, get_signing_serializer, salt, serializer, key_derivation, digest_method and session_class are what the lines of the class bind to those names" | shown, for the bindings the lines make; that an instance reaches them follows from those lines together with this sentence's restriction of the instance and of the two classes | sessions.py 100-100, 171-171, 284-284, 291-291, 293-293, 296-296, 300-300, 301-301, 303-303, 323-323 |
| 1, third part | "for an app that is an instance of the class Flask and of no subclass," | condition, what the call is handed, and the process (the descriptor objects as the lines made them); that the constructor makes the mapping with the release's Config class is shown by sansio/app.py 196-196, 319-319, 482-496 and config.py 50-50, and that the two attributes are descriptors that read that mapping by sansio/app.py 216-216, 225-228 and config.py 35-44 |  |
| 1, fourth part | "and whose config holds the signing key as None, a str of class exactly str or bytes of class exactly bytes," | condition, what the call is handed |  |
| 1, last part | "so that the lifetime's whole seconds are an integer n with timedelta(seconds=n) inside the interpreter's range." | condition, what the call is handed; the lines that read the lifetime are sessions.py 330-330 and sansio/app.py 52-56 |  |
| 2, first part | "Of the request the statement asks only that its cookies attribute gives an object whose get can be called on the cookie name;" | condition, what the call is handed |  |
| 2, second part | "what that call answers, None or a str of class exactly str," | treatment, that the answer is None or a str of class exactly str is a condition on what an answer is |  |
| 2, last part | "the key list and the serializer that get_signing_serializer builds past its early return," | treatment, the lines are sessions.py 307-321 and 327-327 |  |
| 3, first part | "BadSignature is itsdangerous's class of that name," | shown, the import; that the name is still so bound at the call is sentence 4's condition | sessions.py 10-10 |
| 3, last part | "and the one handler of the try in open_session catches an instance of it, a subclass included, and nothing else." | shown | sessions.py 331-335 |
| 4 | "The names the cited lines read from their own modules and from the interpreter's builtins are bound as the release's own lines and the interpreter bind them," | condition, the process |  |
| 5 | "Clauses 1 to 8 stand in the order the call runs them," | treatment |  |
| 6 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Text and bytes are `List Nat` (code points, or byte values). The signing key is `Option (List Nat)`: `none` for
None, `some` of the key's code points (a str) or byte values (bytes); its truth value is false exactly for `none` and
`some []`. The cookie name is `List Nat`. The session lifetime and the age limit are `Int`, the lifetime's whole
seconds: clause 4's limit is the lifetime itself, unchanged.

- `Loads`: `returned value` (the run's text of the value `loads` returned), `refused` (an instance of `BadSignature`,
  a subclass included), `raised` (anything else).
- `Build`: `made contents` (a session; the run's text of its items, empty exactly when it holds none), `refused`,
  `raised`, classed as `Loads` is.
- `Params`: `cookie : List Nat → Option (List Nat)`, `loads : List Nat → Int → Loads`,
  `build : Option (List Nat) → Build` (`none` the call with no argument, `some d` the call on the loaded value `d`).
- `Asks`: the same three, each answer under `Option`.
- `Outcome`: `noSerializer` (clause 1), `session contents` (clauses 3, 6 and 8), `loadsRaised` (clause 5),
  `buildRaised` (clauses 3, 7 and 8).
- `fresh : Build → Outcome`: the session class called with no argument (329, 335): `made c` gives `session c`, and
  `refused` and `raised` both give `buildRaised`, since no handler stands over either line. `freshAsked` is the same
  over an absent answer. The program uses `fresh` and the asked program uses `freshAsked`.
- `openSession`: the program, nested matches from lines 324-335 in source order: the key (`none`, `some []`,
  `some (_ :: _)`), the cookie jar on the name, the value (`none`, `some []`, `some (c :: cs)`), `loads` on the value
  and the lifetime, the session class on the loaded value, the handler's call with no argument. It reads no parameter
  the source does not call on that path.
- `OpensSession`: the Prop, an inductive relation with one constructor per exit, each carrying its exit's test and
  the passing of every earlier test, with the clauses its doc comment in the Lean file names: `noKey` (clause 1),
  `noCookie` (clauses 1, 2 and 3), `noCookieRaised` (clauses 1, 2 and 3), `loaded` (clauses 1 to 6), `loadsRaised`
  (clauses 1, 2, 4 and 5), `buildRaised` (clauses 1, 2, 4, 6 and 7), `refused` (clauses 1, 2, 4 and 8) and
  `refusedRaised` (clauses 1, 2, 4 and 8); the refusal of clause 8 is `P.loads v lifetime = Loads.refused` or a
  returned `d` on which `P.build (some d) = Build.refused`.
  Each constructor's doc comment names the clauses that decide its exit, and the constructor also carries, as
  hypotheses, the tests of the earlier clauses the call passed.
  The eight exits of the source inside the scope are these: `noSerializer` for one (325-326), `session` for three (329,
  333, 335), `loadsRaised` for one (332), `buildRaised` for three (329, 333, 335). Three exits lie outside the scope
  and have no constructor, each with its Not established item: a raise from line 324, the call of
  `get_signing_serializer`, a raise from line 327, `request.cookies.get` on the name `get_cookie_name` gives, and the
  raise of line 330, `int(app.permanent_session_lifetime.total_seconds())`, on a lifetime outside the scope.
- `openSessionAsked`: the program over `Asks`. It reads `Q.cookie name` only where the key is true, `Q.loads v
  lifetime` only where the value is not empty, `Q.build (some d)` only after `loads` returned `d`, and `Q.build none`
  only at the two calls with no argument; where the key is false it returns `some Outcome.noSerializer` and reads
  nothing; where an answer it reads is absent it returns `none`.
- `ask`: a table's lookup, the first row whose key equals the question; no row, `none`; no default.
- `openSessionRun`: the entry point, `openSessionAsked` on the three tables read through `ask` (the loads table keyed
  by the pair of the value and the limit). Where a table holds two rows for one question, `ask` answers with the
  first, and the entry point does not refuse the table.
- `inDomain`: below.

The definitions the entry point `openSessionRun` reaches, itself or through other definitions of the file, are, in the
file's order, `fresh`, `freshAsked`, `openSessionAsked` and `ask`. `ask` calls itself on the tail of the list it
matches; `fresh`, `freshAsked`, `openSessionAsked` and `openSessionRun` do not call themselves. The file holds
`partial`, `termination_by`, `decreasing_by` and `let rec` 0 times each.

The entry point's arguments are lists of naturals, an integer, options and pairs of them. Of the table answers, the
cookie table answers an optional text, `Option (List Nat)`, and the other two tables answer in the file's own kinds
`Loads` and `Build`, each deriving `Repr` and `DecidableEq`. The key, the name and the table keys are `List Nat` and
the lifetime is `Int`, and it decodes nothing.

## The release's outcomes and the constructors they map to

The outcome of `open_session` is read by exact class, never by subclass, and no constructor is chosen from the
recorded tables alone.

- `noSerializer`: `open_session` returned None.
- `session c`: it returned an object of class exactly `SecureCookieSession`, the very object the session class's
  recorder returned, with `modified` False, whose items the run's writer writes as `c` (empty for a session that
  holds no item). A returned session with `modified` True maps to no constructor.
- `loadsRaised`: the exception that left the call is the very exception object `loads` raised, no instance of
  `BadSignature`.
- `buildRaised`: the exception that left the call is the very exception object the session class raised.

The recorded answers are classed as the handler at line 334 classes them, a subclass included: `Loads.refused` and
`Build.refused` for any instance of `BadSignature`, `Loads.raised` and `Build.raised` for any other exception,
`Loads.returned t` and `Build.made t` for a return, with `t` the run's text. Only the outcome of `open_session` is
read by exact class.

From a call to the entry point's arguments: the signing key None is `none`, a str is `some` of its code points and
bytes `some` of its byte values; the name is the configured str's code points; the lifetime is the configured int,
or the `timedelta`'s days times the 86,400 seconds of a day plus its seconds. The cookie table's key is the name
asked and its answer `none` for None or `some` of the value's code points; the loads table's key is the pair of the
value's code points and the `max_age` passed; the session class's key is `none` for a call with no argument and
`some` of the run's text of the value otherwise (a call on None is a call with one argument, keyed by the text of
None).

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

All in namespace `Assure.FlaskOpenSession`, with
`variable (P : Params) (Q : Asks) (key : Option (List Nat)) (name : List Nat) (lifetime : Int)`. Each of the nine
theorems below is closed in the Lean file; none is an open goal. Under Lean 4.35.0, `#print axioms` gives `propext`
alone for `openSession_iff`, `ask_mem`, `openSessionRun_sound`, `noSerializer_iff`, `refused_as_absent`,
`loadsRaised_iff` and `lifetime_unread`, and no axiom for `openSessionAsked_sound` and `openSessionAsked_total`.

- The join:
  `theorem openSession_iff (o : Outcome) : openSession P key name lifetime = o ↔ OpensSession P key name lifetime o`
  (from `openSession_opens : OpensSession P key name lifetime (openSession P key name lifetime)` and
  `opens_openSession (o : Outcome) (h : OpensSession P key name lifetime o) : openSession P key name lifetime = o`).
- `theorem openSessionAsked_sound (o : Outcome) (h : openSessionAsked Q key name lifetime = some o)
  (hA : Agrees Q P) : openSession P key name lifetime = o`
- `theorem openSessionAsked_total : openSessionAsked P.asks key name lifetime = some (openSession P key name lifetime)`
- `theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
  (k, a) ∈ t` (a helper)
- `theorem openSessionRun_sound (cookie : List (List Nat × Option (List Nat)))
  (loads : List ((List Nat × Int) × Loads)) (build : List (Option (List Nat) × Build)) (o : Outcome)
  (h : openSessionRun key name lifetime cookie loads build = some o)
  (hC : Covers cookie loads build P) : openSession P key name lifetime = o`
- `theorem noSerializer_iff :
  openSession P key name lifetime = Outcome.noSerializer ↔ (key = none ∨ key = some [])`
- `theorem refused_as_absent (v : List Nat) (hv : P.cookie name = some v) (hl : P.loads v lifetime = Loads.refused) :
  openSession P key name lifetime = openSession { P with cookie := fun _ => none } key name lifetime`
- `theorem loadsRaised_iff : openSession P key name lifetime = Outcome.loadsRaised ↔
  (∃ k, key = some k ∧ k ≠ []) ∧ ∃ v, P.cookie name = some v ∧ v ≠ [] ∧ P.loads v lifetime = Loads.raised`
- `theorem lifetime_unread (h : P.cookie name = none ∨ P.cookie name = some []) (l l' : Int) :
  openSession P key name l = openSession P key name l'`

Helpers in the file, each a theorem over all its inputs: `openSession_key` (past a true key the program is its
cookie-jar match, by `rfl` over variables), `key_cons`, `value_cons`, `freshAsked_sound`, `fresh_ne`, and the two
halves of the join named above. The file holds no `example`, and no proof in it uses `decide` (`decide` stands only
in the body of `inDomain`). Nine proof lines close a side fact about literals: lines 212 and 213 (`rfl`, that `none`
and `some []` equal themselves), 215 (`simp`, that `some (k :: ks)` is neither `none` nor `some []`) and 242 (`simp`,
that `c :: cs` is not `[]`), in `openSession_opens`; lines 297 and 298 (`rfl`, as at 212 and 213), in `key_cons`;
line 304 (`rfl`, that `[]` equals itself), in `value_cons`; line 474 (`simp`, that no outcome of `fresh` is
`noSerializer`), in `fresh_ne`; and line 510 (`simp`, that `k :: ks` is not `[]`), in `loadsRaised_iff`. Of these
five theorems none is named in the `theorems` block of `CITATION.json`; `openSession_opens` is one half of the join
`openSession_iff`, which is named there, and `loadsRaised_iff`, `key_cons`, `value_cons` and `fresh_ne` are not.
Every other `rfl` and `simp` in the file closes a goal in which a parameter or an input stays a variable.

## Parameters (each a Not established item below)

- `cookie`, the cookie jar's lookup (line 327).
- `loads`, the serializer's `loads` (line 332, over the serializer built at 307-321, with 273, 276-281 and 284-301).
- `build`, the session class (lines 329, 333 and 335; the class at 57-80 and the attribute at 301).

Three theorems take a hypothesis about every answer a parameter gives: `openSessionAsked_sound` takes `Agrees Q P`
and the helper `freshAsked_sound` takes it too, and `openSessionRun_sound` takes `Covers cookie loads build P`.
`refused_as_absent` takes the answers of `cookie` at `name` and of `loads` at `v` and `lifetime` (`hv`, `hl`), and
`lifetime_unread` the answer of `cookie` at `name` (`h`). The other theorems take no hypothesis about a parameter,
`opens_openSession` aside, which takes an instance of the Prop.

## Thresholds

The signing key's truth: None, the empty str or bytes, and one code point (`none`, `some []`, a list of one). The
cookie value's truth: absent, empty, and one character. This node's text has no numeric threshold: the age limit is
passed to `loads` unchanged.

## The domain

`inDomain key name lifetime` (named as `theorems.domain` in `CITATION.json`), read from the input alone: the
signing key, where set, is at most 256 code points or bytes, each below 1114112; the cookie name is at most 64 code
points, each below 1114112; the lifetime lies between minus and plus 2 to the 40 seconds. The join and every named
theorem carry no hypothesis that bounds the input, and `inDomain` appears in no theorem of the file, so the domain
has no theorem of its own. Each conjunct has its Not established item below (the lifetime's two ends share one
item). Six conjuncts bound a size or a value: the key's length, the key's code points, the name's length, the name's
code points, and the lifetime's lower and upper ends. The node holds no case.

Constants, each recomputed with CPython 3.14.8's standard library (`python3.14`, version line `Python 3.14.8`), not
with the modelled package: 2 to the 40 is 1099511627776; the code point bound is `0x110000` = 1114112; the default
lifetime of 31 days is 2678400 seconds; `datetime.timedelta.max` has 86399999999999 whole seconds and
`datetime.timedelta.min` minus 86399999913600; `int(timedelta(seconds=n).total_seconds())` is `n` at both ends of the
lifetime's bound, and `float(2**40) == 2**40` holds. This node holds no table taken from a data file.

## Not established

Each item is also in `CITATION.json`, in the same words.

- Not established: the cookie jar, the parameter `cookie` (`flask-3.1.3/src/flask/sessions.py` line 327, the
  request's cookies attribute, a werkzeug structure parsed from the request's Cookie header): what
  `request.cookies.get(name)` returns for a request's Cookie header (duplicate names, quoted values, text outside
  ASCII, a header that does not parse). Work that would establish it: a node for werkzeug's cookie parsing at the
  werkzeug release the run records.
- Not established: `loads`, the parameter `loads` (`flask-3.1.3/src/flask/sessions.py` line 332; the serializer that
  lines 307-321 build, with line 273 giving the payload serializer `session_json_serializer`, a
  `TaggedJSONSerializer`, lines 276-281 the digest function `_lazy_sha1` and lines 284-301 the class attributes salt,
  `digest_method`, `key_derivation`, serializer and `session_class`): that it returns exactly for a value signed
  under one of the key list (the fallback keys first, the signing key last), under the salt `cookie-session` and the
  key derivation (`key_derivation`, `hmac`) and the digest (`digest_method`, `_lazy_sha1`) of lines 291-296, whose
  timestamp's age is within the limit, and whose payload the tagged JSON serializer (`TaggedJSONSerializer`) reads;
  which of its failures are instances of `BadSignature` (a payload that verifies and does not decode is expected to
  raise an exception of another class, which clause 5 lets leave); that its answer is a function of the value and the
  limit only within one call, the keys the serializer holds and the clock it reads being no part of the question, so
  that a recorded row is what one call answered at one instant. Work that would establish it: a node for
  itsdangerous's `URLSafeTimedSerializer.loads`, composed over the nodes M-ITSDANGEROUS-UNSIGN and
  M-ITSDANGEROUS-TIMED by a theorem that puts its function in this parameter's place.
- Not established: the session class, the parameter `build` (`flask-3.1.3/src/flask/sessions.py` lines 329, 333 and
  335, with the class `SecureCookieSession` at 57-80 and the attribute `session_class` at 301): that called with no
  argument it returns an empty session with `modified` False, and that called on a value other than None it returns a
  session holding the items `dict` makes of that value or raises the exception `dict` raises (a `TypeError` or a
  `ValueError`, neither an instance of `BadSignature`); called on None, which `loads` returns for a payload that is
  the JSON null, the constructor hands on what the call with no argument hands on (None is its parameter's default),
  so that call ends as the call with no argument ends, where `dict` on None raises. Work that would establish it: a
  node for werkzeug's `CallbackDict` constructor over the interpreter's `dict` constructor.
- Not established: a session class that raises an instance of `BadSignature` on a loaded value, or that raises at all
  with no argument: the model carries these answers and their exits under clauses 3, 7 and 8; whether the release's
  own session class ever answers so is not stated here. Work that would establish it: the node for the session
  class's constructor, which would say whether it raises so.
- Not established: the key list and the serializer's construction (`flask-3.1.3/src/flask/sessions.py` lines
  307-321): taken to return for the keys in scope; a str or bytes inside the fallback list is one key, as line 310
  extends the key list by the list's members; a fallback keys value outside clause 0's scope, neither None nor a list
  of class exactly list whose members are each of class exactly str or exactly bytes, has no input kind in the model,
  and one that is itself a str or bytes is spread by line 310 into one key for each character or one `int` for each
  byte; a key's effect is seen only through `loads`, and the fallback keys are no argument of the model's entry
  point. Work that would establish it: a node for `get_signing_serializer` with the serializer's constructor stated.
- Not established: the run's text of a value: the model carries the text the run writes for the value `loads`
  returned and for the items of the session the session class returned, not the values. Work that would establish it:
  a model of the tagged JSON serializer's value domain and of the session's items.
- Not established: the context an exception carries: an exception raised by the session class inside the handler at
  line 335 has the refused `BadSignature` as its context, and one raised at line 329 is raised in no handler of this
  call; the model has no field for it. Work that would establish it: a field on the outcome and cases.
- Not established: a signing key of a type other than None, str or bytes, or of a subclass of str or bytes, whose
  truth test is its class's own: the model's key type, a list of naturals or none, cannot hold it; a type
  restriction. Work that would establish it: an input kind for it and cases.
- Not established: a session lifetime that is None (line 330 raises `AttributeError`), a float, a `timedelta` with a
  part below one second (whose seconds `int` truncates toward zero), an `int` of class other than exactly `int`, a
  `timedelta` of a subclass (lines 53-54 of `flask-3.1.3/src/flask/sansio/app.py`, in `_make_timedelta`, test for it
  and return it as it is, and its `total_seconds` is its class's own), a value of any other type (a str raises
  `TypeError` at line 56 of that file), or an `int` whose `timedelta` is outside the interpreter's range
  (`OverflowError` at the same line): the model's input is the lifetime's whole seconds, an integer; a type
  restriction. Work that would establish it: an input kind for each with the interpreter's `timedelta` arithmetic
  stated, and cases.
- Not established: a cookie name that is not a str of class exactly str, or a config without one of the four entries
  the call reads (a `KeyError`): the app's constructor puts every default in place, and the model's name type, a list
  of naturals, holds only a str's code points; a type restriction. Work that would establish it: a scope clause and
  cases.
- Not established: a cookie jar whose lookup raises, at the request's cookies attribute or at its get: line 327
  stands outside the try, so the exception would leave `open_session`, and the model's cookie parameter has no answer
  for it and no outcome; likewise a raise from line 324 (the serializer's construction, or a config entry that is not
  there) has no outcome. Work that would establish it: an answer and an outcome for each, with a reading of
  werkzeug's cookie parsing for whether it can raise.
- Not established: an instance of a subclass of `SecureCookieSessionInterface`, or one whose own dictionary holds a
  name, or one made while the class or its base `SessionInterface` is not as the release's own lines made it (an
  attribute assigned on one of them, deleted from one of them, or changed in place, before or after the instance was
  made), other than by the run's recorders, which have their own item. Work that would establish it: a scope clause and
  a statement for each.
- Not established: an app of a subclass of `Flask`, an app whose config attribute was replaced or is of a subclass of
  the release's `Config` class, or one on which the attribute that reads the signing key or the one that reads the
  session lifetime does not resolve to the release's own descriptor object as the release's lines made it: clause 0
  leaves each out, since a cited line then runs code that is not the release's. Work that would establish it: a scope
  clause and a statement for each.
- Not established: a cookie jar whose answer is neither None nor a str of class exactly str (an instance of a
  subclass of str, whose truth test is its class's own, or bytes): the model's cookie answer, a list of naturals or
  none, cannot hold it; a type restriction. Work that would establish it: an input kind for it and cases.
- Not established: a process in which a name the cited lines read from their own module or from the interpreter's
  builtins (`BadSignature`, `URLSafeTimedSerializer`, `timedelta`, `int` and `isinstance` among them) was rebound, or
  in which the object so bound was changed in place: the model reads each as the release and the interpreter define it
  and has no parameter for it. Work that would establish it: a parameter for each, or a scope clause and cases.
- Not established: what the release's own caller of `open_session`, `RequestContext.push`, and `process_response` do
  with the result: it puts the `NullSession` that `make_null_session` returns in the place of None
  (`src/flask/ctx.py`), and `process_response` skips saving a session for which `is_null_session` is true
  (`src/flask/app.py`); nothing here states either. Work that would
  establish it: a node for each.
- Not established: `save_session`, `should_set_cookie`, `get_expiration_time` and the cookie attribute getters. Work
  that would establish it: a node for the saving side of the session interface.
- Not established: the interpreter's own rules, which clauses 1, 3, 4 and 8 lean on and no cited line carries: the
  truth value of None, a str and bytes, `timedelta(seconds=n).total_seconds()` and `int` on it, and the order in
  which a try with one handler runs; the library's own metadata allows Python 3.9 and later (`pyproject.toml` line
  22). Work that would establish it: a cited reading of that interpreter's source for these types; for another
  interpreter release, the run repeated on it.
- Not established: that the run observes the cookie jar, `loads` and the session class by putting recording functions
  in their place after construction, no argument of the constructor or of the call carrying any of them, which
  changes nothing only if the library reads them where the run replaced them. Work that would establish it: recording
  from the interpreter's own call events.
- Not established: a signing key above 256 code points or bytes: the theorems hold at every length, and only its
  truth value is read; the bound is where agreement with the library is claimed. Work that would establish it: a run
  and a kernel replay with longer keys.
- Not established: a signing key holding a number of 1114112 or above: no str and no bytes holds one, the model's
  list can, and the domain leaves it out; the bound is the code points' (a str), which takes in the byte values,
  since the model's key does not say whether it stands for a str or for bytes and only its truth value is read; the
  theorems hold for every list. Work that would establish it: none in the library, which has no such key; a key type
  that tells a str from bytes would bound a byte below 256.
- Not established: a cookie name above 64 code points: the theorems hold at every length, and the name is only the
  cookie jar's question; the bound is where agreement with the library is claimed. Work that would establish it: a
  run and a kernel replay with longer names.
- Not established: a cookie name holding a number of 1114112 or above: no str holds one, the model's list can, and
  the domain leaves it out; the theorems hold for every list. Work that would establish it: none in the library,
  which has no such name.
- Not established: a session lifetime below minus 2 to the 40 or above 2 to the 40 seconds: the theorems hold for
  every integer, and the bound is where agreement with the library is claimed; it lies inside the interpreter's
  `timedelta` range (whose largest count of whole seconds is 86399999999999 and whose least is minus 86399999913600)
  and inside the integers a float holds exactly, so that clause 4's limit is the lifetime itself. Work that would
  establish it: a run and a kernel replay up to the `timedelta` range, and an outcome for the `OverflowError` beyond
  it.
- Not established: a call of one of the three parameters that changes the app's config, the instance or the request
  before a later line reads it: line 327 reads the request's `cookies` attribute first, then the cookie name (lines
  171-173), then calls the jar's `get`; line 330 reads the lifetime after the jar has run; lines 332 to 335 call
  `loads` and the session class after both. The model's name and lifetime are the values at those reads, and it takes
  each parameter's call to change nothing a later line reads. Work that would establish it: a scope clause for such a
  call, or an outcome that carries what each later read gave, and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

## Conformance

The node holds no case list and no run record: every conformance field in `CITATION.json` is empty and
`validated_releases` is empty.
