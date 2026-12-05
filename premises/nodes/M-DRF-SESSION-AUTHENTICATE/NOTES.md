# M-DRF-SESSION-AUTHENTICATE: a Lean model of Django REST framework's `SessionAuthentication.authenticate`

File: `grammar/DrfSessionAuthenticate.lean` (module `grammar.DrfSessionAuthenticate`, namespace
`Assure.DrfSessionAuthenticate`, no imports: core only). Library and release: `CITATION.json` (PyPI
`djangorestframework` 3.18.3, its sdist; the cited files are `djangorestframework-3.18.3/rest_framework/authentication.py`
and `djangorestframework-3.18.3/rest_framework/exceptions.py`). Proposed row: `ROWS.json`.

Surface: `rest_framework.authentication.SessionAuthentication.authenticate`, with the method `enforce_csrf` of the
same class that it calls: when a request gets a user and when the call returns None, and when the CSRF check is
applied or skipped.

## The statement

Ranges with no file named are of `rest_framework/authentication.py` (sha256
`cf9b669f80cc16c88cb9277883567718638763a2f3170a1b9df598fc8a7206fc`); ranges of `rest_framework/exceptions.py`
(sha256 `935e5ae7264f324e084f615b56620591e0111f5e672043514d7d9be41dcba062`) follow its name.

0. The statement speaks of a call authenticate(request), which a caller makes with one argument, of the method that
   the class SessionAuthentication of the package's authentication module defines under the name authenticate, on an
   instance of class exactly SessionAuthentication. The call, wherever this statement says it, is that call, and never
   the call of enforce_csrf that the lines of authenticate make nor a call that the lines of enforce_csrf make. The
   read the call makes of authenticate on the instance and the read that the lines of authenticate make of
   enforce_csrf on it each give the function that the package's own lines define under that name in the class
   SessionAuthentication, bound to the instance. The request is the call's one argument, and this statement fixes no
   class for it. The lines of authenticate evaluate getattr(request._request, 'user', None) once, which reads the
   attribute _request of the request and then, by getattr with the default None, the attribute user of what that read
   gives, and the only other use that the cited lines of authenticate and enforce_csrf make of the request is to hand
   it on, to enforce_csrf and from there to the calls of process_request and process_view. The read of clause 1,
   wherever this clause says it, is that one evaluation; Django's request, wherever this statement says it, is the
   object its read of _request gives; and the value clause 1 reads is what its getattr returns, the value of the
   attribute user or, where the read of user on that object raises AttributeError, None. The lines of authenticate
   test the truth of the value clause 1 reads once, and where that test gives True they read its attribute is_active
   once and test the truth of what that read gives once. The read of clause 1 returns, and the value clause 1 reads is
   None, or an object other than None whose truth test returns False, or an object whose truth test returns True and
   of which the read of is_active returns a value whose truth test returns. Code that the cited lines do not hold
   stands at these places: the attribute _request of the request and the attribute user of Django's request, as the
   read of clause 1 reads them; the truth test of the value clause 1 reads, its attribute is_active and the truth test
   of what the read of is_active gives; the CSRF check, at three places in the lines of enforce_csrf, which are the
   constructor that CSRFCheck, whose own lines define _reject alone, takes from its base, called with one argument,
   the inner function of enforce_csrf, which returns None, then the attribute process_request of what that call
   returns, called with the request alone, then the attribute process_view of that same object, called with the
   request, None, an empty tuple and an empty dict; and force_str, as the lines of _get_error_details evaluate it,
   called with one argument. To ask the CSRF check, wherever this statement says it, is to make those three calls in
   that order, and the check's answer is what the call of process_view returns. Where the truth value of the check's
   answer is True, the lines of enforce_csrf call PermissionDenied, read on exceptions, with one argument, the message
   of clause 5, and raise what that call returns. PermissionDenied is a subclass of APIException whose own lines
   define no method and assign the text permission_denied as default_code, a name under which the lines of
   APIException assign the text error; the __init__ of APIException, called with one argument that is not None and
   with no code, reads default_code on the new instance, which on an instance of PermissionDenied gives the text that
   class's own lines assign, permission_denied, and assigns as that instance's member detail what _get_error_details
   returns for the argument and that code; and for an argument of class exactly str that helper returns an
   ErrorDetail, a subclass of str, built from what force_str returns for the argument, whose member code is the code
   the helper was handed, assigned on the new object. From the import of the package to the return of the call, the
   names that the cited lines read in the course of the call, their own local names and those read at the places
   apart, are bound as follows, each replaced by nobody: enforce_csrf of the class SessionAuthentication, CSRFCheck
   and exceptions of the authentication module, exceptions being the package's exceptions module, and
   PermissionDenied, its default_code, _get_error_details and ErrorDetail of the exceptions module are what the
   package's own lines bound; getattr, isinstance, list, tuple, dict, super and the methods of str that those lines
   call are the interpreter's; and the same holds of four functions that the package's lines define and no cited line
   reads by name, authenticate of SessionAuthentication, _reject of CSRFCheck, __init__ of APIException and __new__ of
   ErrorDetail; and the classes and functions so bound are as those lines and the interpreter made them. At each place
   the statement speaks of whatever stands there during the call, through its answers alone, on these conditions: it
   is read and called as the cited lines read and call it; clauses 4 to 6 speak only of a call in which the three
   calls into the check each return and the first of them returns an instance of class exactly CSRFCheck; the check's
   answer is None or a str of class exactly str; force_str, where the call reaches it, returns a str of class exactly
   str that holds the code points of the str it is handed; and none changes the instance or a name this clause fixes.
   From the start of the call to its return, code that changes the instance or a name this clause fixes, another
   thread's included, is left out, whatever it changes. Clause 1 comes first; clauses 2 to 6 stand in the order the
   call runs its tests, and each of them speaks only of a call that no earlier one of them has ended. Each sentence of
   this clause that says something is so of the call, of the process the call is made in, or of an answer the call is
   given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which
   each is so, and says nothing of any other call. (8, 11, 27-30, 33-50, 112, 117-133 and 135-148;
   `rest_framework/exceptions.py` 10, 18-41, 63-72, 99-114 and 182-185.)
1. The first action of the lines of authenticate is one read, `getattr(request._request, 'user', None)`, of the user
   that Django's request carries, None where it has none, and both tests and the returned pair use that one value.
   (124, 127 and 133.)
2. When that value's truth value is False, None among such values, the call returns None and the CSRF check is not
   asked. (127-128.)
3. Otherwise, when the truth value of its `is_active` is False, the call returns None and the CSRF check is not
   asked. (127-128.)
4. Otherwise the call asks the CSRF check once: `enforce_csrf` builds a `CSRFCheck`, whose `_reject` returns its
   reason in place of a response, calls its `process_request` with the request the call was given, and then its
   `process_view` with that same request, the one the call hands to `enforce_csrf`, and None, the empty tuple `()` and
   a new empty dict `{}`, so that the question is keyed by that request, and the answer of `process_view` is the one
   answer clauses 5 and 6 test. (27-30, 130 and 139-145.)
5. When that answer's truth value is True, `PermissionDenied` is raised with the message `'CSRF Failed: %s' % reason`,
   the text `CSRF Failed: ` followed by the answer, as the text of its `detail`, an `ErrorDetail` whose `code` is
   `permission_denied`. (146-148; `rest_framework/exceptions.py` 18-41, 63-72, 99-114 and 182-185.)
6. Otherwise `enforce_csrf` returns and the call returns the pair of the value clause 1 read and None. (133 and
   146.)

### The cited lines of each clause

Each clause stands on the lines its parenthesis names, in the two files whose sha256 is given above: clause 0 on lines
8, 11, 27-30, 33-50, 112, 117-133 and 135-148 and `rest_framework/exceptions.py` 10, 18-41, 63-72, 99-114 and 182-185;
clause 1 on 124, 127 and 133; clauses 2 and 3 on 127-128; clause 4 on 27-30, 130 and 139-145; clause 5 on 146-148 and
`rest_framework/exceptions.py` 18-41, 63-72, 99-114 and 182-185; clause 6 on 133 and 146. No clause's text names a
line: where a clause speaks of the value of line 124 it says "the value clause 1 reads" (clause 0) or "the value
clause 1 read" (clause 6), and where it speaks of the request line 130 hands on it says "the one the call hands to
`enforce_csrf`" (clause 4). The parentheses with the ranges are kept here and live in `citations` in CITATION.json.
The message of line 148 is quoted as its source line gives it: `'CSRF Failed: %s' % reason`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from rest_framework/authentication.py 1-52 and 112-150 and rest_framework/exceptions.py 1-45, 60-75, 96-116 and 180-188 of the pinned 3.18.3 archive, blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call authenticate(request)," | condition, explicit: the call the statement speaks of; the class's head is at authentication.py 112-112 and the method at 117-133 |  |
| 2 | "The call, wherever this statement says it," | definition, the other calls are at authentication.py 130-130 and 142-148 |  |
| 3 | "The read the call makes of authenticate on the instance and the read that the lines of authenticate make of" | condition, the process: what the two reads give; the two functions are at authentication.py 117-133 and 135-148 and the read of enforce_csrf at 130-130 |  |
| 4 | "The request is the call's one argument," | treatment, that the request is the call's one argument is a definition |  |
| 5 | "The lines of authenticate evaluate getattr(request._request, 'user'," | shown, on sentence 13 for what getattr names; that getattr with a default gives the default where the read raises AttributeError is the interpreter's own | authentication.py 117-133 and 135-148 |
| 6 | "The read of clause 1, wherever this clause says it," | definition, the evaluation is at authentication.py 124-124 |  |
| 7 | "The lines of authenticate test the truth of the value clause 1 reads once," | shown | authentication.py 127-128 |
| 8 | "The read of clause 1 returns, and the value clause 1 reads is None," | condition, what the answers are |  |
| 9 | "Code that the cited lines do not hold stands at these places:" | shown, on sentence 13 for what CSRFCheck names; that these are the places is a definition | authentication.py 27-30, 124-124, 127-127 and 139-145 and exceptions.py 39-39 |
| 10 | "To ask the CSRF check, wherever this statement says it," | definition |  |
| 11 | "Where the truth value of the check's answer is True," | shown, on sentence 13 for what exceptions names | authentication.py 146-148 |
| 12 | "PermissionDenied is a subclass of APIException whose own lines define no method and assign the text permission_denied as default_code," | shown, on sentence 13 for the names and on sentence 14 for what force_str returns; that a read on an instance finds the subclass's assignment before the base's, and that a str of class exactly str is no list, tuple or dict and has no attribute code, are the interpreter's own | exceptions.py 18-41, 63-72, 99-114 and 182-185 |
| 13 | "From the import of the package to the return of the call," | condition, the process, and the interpreter's own; that the package's lines define the four functions, that no cited line reads them by name and that exceptions is the package's module are shown; the binding lines are authentication.py 11-11, 27-30, 112-112, 117-133 and 135-148 and exceptions.py 18-41, 63-72, 99-114 and 182-185 |  |
| 14 | "At each place the statement speaks of whatever stands there during the call," | condition, explicit: what an answer is |  |
| 15 | "From the start of the call to its return," | condition, the process, explicit in what it leaves out |  |
| 16 | "Clause 1 comes first; clauses 2 to 6 stand in the order the call runs its tests," | treatment |  |
| 17 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `User`: the value clause 1 reads, by kind: `none`, `falsy`, `truthy active`.
- `Params.reason : Nat → Option (List Nat)`: the CSRF check, the one parameter (below).
- `Outcome`: `returnedNone`, `csrfFailed detail`, `returnedUser`.
- `csrfFailedPrefix`: the code points of the text of line 148 before `%s`, `CSRF Failed: ` (13 code points).
- `Authenticates P req user : Outcome → Prop`, the Prop: five disjuncts for the three exits, in the statement's
  order (clause 2 twice, for None and for another false value; clause 3; clauses 4 and 5, the answer a list with a
  first element; clauses 4 and 6, the answer None or the empty list), each with its clause number beside it. It
  does not call the program.
- `authenticate P req user : Outcome`, the program: it follows the control flow of lines 124-133 and 142-148 (the
  user's truth value, its `is_active`, then the answer `P.reason req`, then the test of line 146 by a match on the
  list, then the refusal or the pair). It reads `P.reason req` only for `User.truthy true`.
- `authenticateAsked`, `Agrees`, `Params.asks`, `ask`, `authenticateRun`, `Covers`: the interface for a run.
- `inDomain _req _user := true`. The domain reads neither the request's identity nor the user value, and excludes no
  value of either that the input type holds. The input kinds the type cannot hold each have their Not established
  item below.

Hypotheses of the theorems (line numbers of `grammar/DrfSessionAuthenticate.lean`). On the user value: `csrf_skipped`
(line 197) carries `h : user ≠ User.truthy true`. On a table and a key: `authenticateRun_asks` (line 192) carries `h :
ask reason req = none`, on the table and the request's identity, and is stated of the user value `User.truthy true`
alone; `ask_mem` (line 164) carries `h : ask t k = some a`, on a table, a key and an answer of the types `K` and `A`
that the theorem binds. On what a program of the file gives: `authenticateAsked_sound` (line 131) carries `h :
authenticateAsked Q req user = some o`, on what `authenticateAsked` gives, and `authenticateRun_sound` (line 186)
carries `h : authenticateRun req user reason = some o`, on what the entry point gives. On the parameter's answers:
`authenticateAsked_sound` carries `hA : Agrees Q P` (line 132) and `authenticateRun_sound` carries `hC : Covers reason
P` (line 186). The other five theorems, `authenticate_iff` (the join), `authenticateAsked_total`, `returnedNone_iff`,
`returnedUser_iff` and `csrfFailed_iff`, carry no hypothesis: they are stated for every parameter, request identity,
user value and outcome their binders name.

The definitions the entry point `authenticateRun` reaches through other definitions of the file, in the file's order:
the types `User`, `Params`, `Asks` and `Outcome`, none of which names itself in a constructor or a field, and
`csrfFailedPrefix`, `authenticate`, `authenticateAsked`, `ask` and `authenticateRun` itself. Of these five, `ask`
calls itself on the tail of the list it matches; `csrfFailedPrefix`, `authenticate`, `authenticateAsked` and
`authenticateRun` do not call themselves. The file holds no `partial`, no `termination_by`, no `decreasing_by` and no
`let rec`. The file holds no double quote at all, so no character needed to be written by code point.

### The parameter

The CSRF check, `Params.reason`: the answer line 145 receives from `process_view`, after line 142 built a `CSRFCheck`
and line 144 called its `process_request`, for the request of that identity, None or a str by its code points.
`CsrfViewMiddleware`, which `CSRFCheck` extends, is Django's (line 8); no clause is written from Django's source. Two
theorems carry a hypothesis on the parameter's answers, `authenticateAsked_sound` (`hA : Agrees Q P`) and
`authenticateRun_sound` (`hC : Covers reason P`), each that `P` gives the answers `Q` or the table gives; no theorem
bounds an answer or assumes a property of an answer.

To the entry point the check is a keyed table. Its key is a natural number that stands for the identity of the request
a case hands to `authenticate`; the entry point asks the table with `ask` for `req`. A row is a key and an answer: the
identity of the first argument of one call of `process_view`, with the answer that call gave, `none` for None and
`some cs` for a str by its code points.

The entry point `authenticateRun` takes one natural, `req`, for the request's identity; one value of the file's own
type `User`, `user`, for the user value; and one list, `reason`, of pairs of a natural and an optional list of
naturals, for the table; it decodes nothing.

### Map from the library's observed outcome to `Outcome` (by exact class, never by subclass)

- `returnedNone`: the call returned None.
- `returnedUser`: the call returned a tuple of two whose first member is the very object the read of clause 1 gave
  (`is`, not `==`) and whose second is None.
- `csrfFailed d`: the call raised exactly `PermissionDenied`, whose `detail` is an `ErrorDetail` of code
  `'permission_denied'` and whose text, as code points, is `d`.
- Any other exception, or a `detail` of another code, maps to no constructor.

### Map from a call to the entry point's arguments (by exact type)

- `user`: a value clause 1 reads that is None, the attribute absent included, is `User.none`; an object other than
  None whose truth test returns False (False, 0, an empty str and an empty list are such) is `User.falsy`; an object
  whose truth test returns True is `User.truthy a`, `a` the truth value of what the read of its `is_active` gives.
- `req`: a natural number that stands for the identity of the request a case hands to `authenticate`, one number for
  one request.
- `reason`: the table of a case's calls of `process_view`, empty where that case holds no such call, one row for each
  such call, keyed by the identity of its first argument (that case's `req` where that argument is the very object
  handed to `authenticate`, `is` and not `==`, and another number otherwise), with the answer `none` where
  `process_view` answered None and `some cs` where it answered a str of class exactly `str` whose code points are
  `cs`. An answer of any other class, a subclass of str among them, has no place in this map.

### Constants

`csrfFailedPrefix` is the list of the code points of the text of line 148 of `rest_framework/authentication.py`
between the opening quote and `%s`, as the standard library of `python3.14` (version line
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`) gives them from the line's bytes, read as a file and not
imported. No other constant and no example is in the file.

## Theorems (all in `Assure.DrfSessionAuthenticate`, with `variable (P : Params) (Q : Asks) (req : Nat) (user : User)`)

All ten close; none is left open. Under `theorems` in CITATION.json: `prop` `Authenticates`, `function` `authenticate`,
`join` `authenticate_iff`, `domain` `inDomain`, `asked` `authenticateAsked`, `asked_sound` `authenticateAsked_sound`,
`asked_total` `authenticateAsked_total`, `entry` `authenticateRun`, `entry_sound` `authenticateRun_sound`. The other
theorems are `ask_mem`, `authenticateRun_asks`, `csrf_skipped`, `returnedNone_iff`, `returnedUser_iff` and
`csrfFailed_iff`.

```lean
theorem authenticate_iff (o : Outcome) :
    authenticate P req user = o ↔ Authenticates P req user o

theorem authenticateAsked_sound (o : Outcome) (h : authenticateAsked Q req user = some o)
    (hA : Agrees Q P) : authenticate P req user = o

theorem authenticateAsked_total :
    authenticateAsked P.asks req user = some (authenticate P req user)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem authenticateRun_sound (reason : List (Nat × Option (List Nat))) (o : Outcome)
    (h : authenticateRun req user reason = some o) (hC : Covers reason P) :
    authenticate P req user = o

theorem authenticateRun_asks (reason : List (Nat × Option (List Nat))) (h : ask reason req = none) :
    authenticateRun req (User.truthy true) reason = none

theorem csrf_skipped (h : user ≠ User.truthy true) (reason : List (Nat × Option (List Nat))) :
    authenticateRun req user reason = some Outcome.returnedNone

theorem returnedNone_iff :
    authenticate P req user = Outcome.returnedNone ↔ user ≠ User.truthy true

theorem returnedUser_iff :
    authenticate P req user = Outcome.returnedUser ↔
    user = User.truthy true ∧ (P.reason req = none ∨ P.reason req = some [])

theorem csrfFailed_iff (d : List Nat) :
    authenticate P req user = Outcome.csrfFailed d ↔
    user = User.truthy true ∧ ∃ c cs, P.reason req = some (c :: cs) ∧ d = csrfFailedPrefix ++ c :: cs
```

The last theorem the file proves is `csrfFailed_iff`.

Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
`omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands,
or where a term `rfl` proves an equation in which no variable stands. A line whose goal or hypothesis holds a variable
is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a hypothesis is
read by that hypothesis. The lines by that rule are 9, in 3 of the file's 10 theorems (line numbers are those of
`grammar/DrfSessionAuthenticate.lean`): in `authenticate_iff`, 85, 86 and 89 (of the two term `rfl` each of these
lines holds, one proves that a constructor of `User` equals itself, `User.none = User.none`, `User.falsy = User.falsy`
and `User.truthy false = User.truthy false` in that order of the lines, and the other proves an equation in which a
variable stands) and 93, 98 and 101 (a term `rfl` proves `User.truthy true = User.truthy true`); in `csrf_skipped`,
205 (a term `rfl` proves `User.truthy true = User.truthy true`, which the line hands to `absurd` with the theorem's
hypothesis); in `returnedNone_iff`, 218 (`simp` closes `¬Outcome.returnedUser = Outcome.returnedNone`) and 219 (`simp`
closes that same goal, and a second goal in which a variable stands). That is nine lines of the file's 263. Of those
theorems, the theorems block of `CITATION.json` names `authenticate_iff` and does not name `csrf_skipped` and
`returnedNone_iff`; the proofs that name `authenticate_iff` are those of no other theorem of the file; the proofs that
name `csrf_skipped` are those of no other theorem of the file; the proofs that name `returnedNone_iff` are those of no
other theorem of the file. Beside the list, a goal in which no variable stands closed otherwise: none; no step outside
the five words closes such a goal. Not listed: of the 65 lines that hold a tactic step of the five words (`simp` on
34, `rfl` on 12, `cases` on 22, three lines holding two of the words; no line holds a tactic `decide` or `omega`), the
other 63, each of which closes only goals or hypotheses in which a variable stands, is read by a hypothesis that holds
one, or closes nothing (`simp` on 32, of which 8 close nothing; `rfl` on 12; `cases` on 22, of which 1 closes nothing;
three lines holding two of the words); and of the 8 lines that hold a term `rfl`, the other one, 257, which proves an
equation in which a variable stands. The list was made from one listing of the file's proof steps by the checker
itself (Lean 4.35.0), held against the rule by a program; neither the listing nor the program is a file of the tree.
Not established: that the list is whole. Work that would establish it: the listing and the program that holds it kept
in the tree under the tree's own gate, or a second read of the file against the rule.

`authenticateRun_sound` is `authenticateAsked_sound` on `{ reason := ask reason }` with its agreement hypothesis from
`ask_mem` and `Covers`.

## Not established

Each item is one entry of `not_established` in CITATION.json, with its work, in the same words.

- Not established: the CSRF check (the parameter `reason`): what Django's `CsrfViewMiddleware`, through
  `process_request` and `process_view`, answers for a request, and what of the request and of the settings that answer
  rests on; neither method is modelled, and Django's source is not cited. Work that would establish it: a model of
  Django's `CsrfViewMiddleware` at a pinned Django release, with a cited reading of its source.
- Not established: an exception raised inside the CSRF check, by the constructor of `CSRFCheck`, by `process_request`
  or by `process_view`: it leaves `self.enforce_csrf(request)` at line 130, and then the call, of
  `rest_framework/authentication.py` and the model has no outcome for it. Work that would establish it: an outcome for
  an exception leaving the parameter, recorded by class, and cases.
- Not established: an answer whose text holds a number no str can hold: the model's type for the answer can hold one
  and copies it into the refusal's detail, and no conjunct of the domain bounds it. Work that would establish it: a
  type for the answer that holds only numbers a str can hold, or a bound in the reader of a run's tables.
- Not established: a user whose truth value or `is_active` is computed by code of its own: the user object that
  Django's request carries as its attribute `user` (the comment at line 123 calls it the session-based user), whose
  class and truth test are not the library's and are not among the inputs; a class with `__bool__` or `__len__`; a
  property `is_active`; any of these raising: the model's input holds the two truth values. Work that would establish
  it: the two truth values as parameters with recorded answers, or a model of Django's user object and the session
  read behind it.
- Not established: a user value whose truth value is True and that has no attribute `is_active` (a restriction of the
  Lean input type `User`): line 127 raises `AttributeError`, and the model's input cannot hold such a value. Work that
  would establish it: an input kind and an outcome for it, and cases.
- Not established: a call in which the read `getattr(request._request, 'user', None)` of line 124 raises: reading
  `_request` from the request, or `user` from the object it holds, runs code of a class of its own (a property or a
  `__getattr__` of the class of the request or of Django's request) that raises an exception, and that exception
  leaves the call at line 124, save an `AttributeError` raised in the read of `user`, whatever code raised it, which
  the default of `getattr` turns into None; the model's input holds the value read and has no outcome for it. Lines
  156-164 of `rest_framework/request.py` (sha256 `4d3b8cf78f57a5308d8a11fcdeb902d8d162c5df5dc6be2a85fbbb950c6a7e16`;
  `Request.__init__` keeps its argument as `_request` after an `assert` on its class, which an interpreter started
  with assertions off does not run) and 423-432 (`Request.__getattr__`: an attribute a `Request` does not answer
  itself is read from `_request`) bear on it; no clause is written from them. Work that would establish it: an input
  kind and an outcome for it, and cases on a Django's request of a class of its own.
- Not established: an instance of a subclass of `SessionAuthentication`: line 130 reads `enforce_csrf` from the
  instance, and a subclass that replaces it skips or changes the check; the statement is of an instance of exactly
  this class. Work that would establish it: a node for each such subclass, with its own source cited.
- Not established: a call that clause 0 leaves out by its sentences on the instance and the two reads on it, on the
  read of clause 1 and the value it gives, on the names, on the places and on other code: an instance on which the
  read of `authenticate` or of `enforce_csrf` gives another function; a request of which the read of `_request`
  raises; a value whose truth test raises, or a true value of which the read of `is_active` raises or gives a value
  whose truth test raises; a constructor of the check that returns an object of another class; a name the clause fixes
  bound otherwise than the package's own lines and the interpreter bind it, or a class it fixes holding another
  member; and code, another thread's included, that changes the instance or such a name during the call. Work that
  would establish it: a node whose clause 0 takes such a call, stated by the reads and the calls the cited lines make.
- Not established: an answer of the check that is not None or a str of class exactly `str` (a str subclass, a lazy
  translation object, a tuple, which `%` reads as its arguments), a restriction of the Lean type of the answer: the
  model's answer holds None or the code points of a str. Work that would establish it: answer kinds for these with the
  interpreter's `%` stated, and cases.
- Not established: the empty str as the check's answer: line 146 reads it as False and the call returns the pair,
  which the model states; whether Django's check can give that answer is Django's and is not read here. Work that
  would establish it: a cited reading of Django's check that settles whether it can answer the empty str; or cases in
  which the answer is the empty str, with that answer obtained another way and the record saying so.
- Not established: that the text of the `detail` is the message: `_get_error_details` hands a str to Django's
  `force_str` (`rest_framework/exceptions.py` lines 10 and 39), which is taken to return a str of class exactly `str`
  unchanged, and Django's source is not cited. Work that would establish it: a cited reading of Django's `force_str`
  at a pinned Django release.
- Not established: that a run can observe the check and stay inside clause 0: a run that records the three calls of
  clause 4, the constructor, `process_request` and `process_view`, their arguments and their order, through a subclass
  of `CSRFCheck` put in the place of that name in the module, each of whose three methods records its call and hands
  it on to the inherited one unchanged, replaces a name that clause 0 fixes, so a call so recorded is one the
  statement does not speak of. Work that would establish it: recording from the interpreter's own call events, with no
  name replaced.
- Not established: that the check is left unasked under clauses 2 and 3, and that under clause 4 its constructor, its
  `process_request` and its `process_view` are each called once, with the arguments and in the order that clause
  gives: what the call returns or raises does not show it (a returned None does not show whether the check was asked,
  and a returned pair or a refusal shows neither the constructor's argument, nor the call of `process_request`, nor
  the order of the three), so each can be read only from a run's record of the three calls, and agreement on it is
  agreement with that reading of the library's inside at this release. Work that would establish it: recording from
  the interpreter's own call events, with no name replaced; for another release of the library, a node of its own.
- Not established: a process in which the module's names `CSRFCheck` or `exceptions` were replaced after import, or in
  which `enforce_csrf` was set on the instance or replaced on the class, or `_reject` was replaced on `CSRFCheck`: at
  each call that reaches its line, line 142 reads `CSRFCheck`, line 148 reads `exceptions` and line 130 reads
  `enforce_csrf` from the instance, and clause 0 fixes those names from the import of the package to the return of the
  call. Work that would establish it: a node whose clause 0 takes such a process, and cases.
- Not established: when the method is called: `Request._authenticate`, lines 386-403 of `rest_framework/request.py`,
  calls it at line 393, `authenticator.authenticate(self)`, for each instance of the request's `authenticators` in
  turn, stops at the first answer that is not None (lines 398-401), and hands an `APIException`, `PermissionDenied`
  among them, on after `self._not_authenticated()` at line 395, which sets the request's user to the settings'
  stand-in for no user or to None (`Request._not_authenticated`, lines 405-421, written back onto `_request` by the
  setter of `Request.user` at lines 239-250); a view builds that list, one new instance of each class of its own
  `authentication_classes` (`rest_framework/views.py`, sha256
  `07d663e11faac813dd0965c337ade1cf3d6596314a37a57a21dd8e30fa56b8be`, line 110, `get_authenticators` at lines 273-277
  and `initialize_request` at lines 390-402); the statement says nothing of them, and no clause is written from these
  lines. Work that would establish it: a model of `Request._authenticate` and of the view's dispatch at this release.
- Not established: django's release: the check's answers are Django's, this node pins no release of Django, and the
  library's metadata asks for Django 5.2 or later (`pyproject.toml` line 33). Work that would establish it: a model of
  the check, or cases, at each Django release named.
- Not established: the interpreter's own rules, which clauses 0 to 6 lean on and no cited line carries: that `getattr`
  with a default returns the default where the attribute is absent, that `not` and `or` read a truth value and stop at
  the first True, the truth value of None, of a str and of a user object, that `'%s' % reason` for a str of class
  exactly `str` is the text followed by the str and is itself of class exactly `str`, that a subclass of str built
  from a str, as `ErrorDetail` is at lines 69-72 of `rest_framework/exceptions.py`, holds that str's text, and that an
  exception no handler catches leaves `enforce_csrf` and then the call; their meaning is the interpreter's, this node
  pins no release of the interpreter, and the library's own metadata allows Python 3.10 and later (`pyproject.toml`
  line 12). Work that would establish it: a cited reading of that interpreter's source for these types, or a model of
  them; for another interpreter release, the same reading of its source.
- Not established: agreement of the release with the model on any input: the node lists no case and records no run.
  Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of
  a stated size.
