# M-OAUTHLIB-CALLBACK: oauthlib `parse_authorization_code_response`

File: `grammar/OauthlibCallback.lean` (module `grammar.OauthlibCallback`, namespace `Assure.OauthlibCallback`),
importing nothing beyond core. Library: pypi `oauthlib`, releases 4.0.0 and 3.3.1, each pinned by its own sdist in
`CITATION.json`. Surface: what `WebApplicationClient.parse_request_uri_response(uri, state)` accepts on a login flow's
callback, and in which order it refuses. Every cited function is byte-identical in both releases; one statement serves
both, each release with its own file hashes and line numbers (`parse_authorization_code_response` in
`parameters.py` sits one line lower in 3.3.1, and `clients/base.py`'s `populate_code_attributes` sits at 567-571 in
3.3.1 against 550-554 in 4.0.0).

Inputs: the URI (a `str`), the expected state (the call's `state` argument: `None` or a `str`), and the value
`os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')` returns (`None` when unset, otherwise a `str`). Every `str` is a list
of code points (`Text := List Nat`), since a Python `str` can hold code points a Lean `String` cannot (lone
surrogates). Class names are `String`.

## The statement

Each clause carries its own guard: a step is reached only when every earlier step did not refuse. Citations, per
release, are in `CITATION.json` (4.0.0 lines first; 3.3.1 where different in brackets).

0. The statement speaks of one call `client.parse_request_uri_response(uri, state)` in CPython, in the package as
   imported. `client` is of class exactly `WebApplicationClient`, made by the class's constructor, and its instance
   dictionary holds no name `parse_request_uri_response` and no name `populate_code_attributes`, so the method called
   and the method it calls on the client are the ones the class and its base class define. `uri` is of class exactly
   `str`. `state` is None or of class exactly `str`. The value `os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')` returns
   is None or of class exactly `str`. From the import of the package to the return of the call, those two methods,
   `parse_authorization_code_response`, `is_secure_transport`, `raise_from_error`, the exception classes the cited
   lines raise and the names `os`, `urlparse`, `inspect` and `sys` that those lines read are the ones the release's
   lines and the interpreter bind, replaced by nobody. From the start of the call to its return, code that changes
   `client`, the environment or one of those names, another thread's included, is left out, whatever it changes. What
   the three parameters answer (the lower-casing of the URI, the pairs of its query, the errors module's member list)
   is taken as given, and the cited lines ask each at one place and at most once in a call. The lower-casing is the
   interpreter's own method of a `str` of exact class. At the other two places, `urlparse.urlparse` with
   `urlparse.parse_qsl`, and `inspect.getmembers`, the statement speaks of whatever callable stands there during the
   call, through its answers alone, on these conditions: called as the cited lines call it, the parse raises or gives
   an object of class exactly `list` whose elements are each of class exactly `tuple` and of length two, both members
   of class exactly `str`; the member list is of class exactly `list`, its elements pairs whose second members are
   classes of the errors module; and neither callable changes an object this clause fixes. Steps 1 to 6 stand in the
   order the call runs. Each sentence of this clause that says something is so of the call, of the process the call is
   made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the
   statement speaks only of calls of which each is so, and says nothing of any other call.
   (`clients/web_application.py` 18, 39-41, 176, 220-222; `clients/base.py` 35, 550-554 [567-571]; `utils.py` 79-83;
   `parameters.py` 231 [232], 269-284 [270-285]; `errors.py` 390-399.)
1. Refuse with `InsecureTransportError` (insecure transport) unless the value
   `os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')` returns is a non-empty `str`, or the URI, as the interpreter's
   lower-casing returns it, starts with `https://`. (`parameters.py` 17-20, 22, 269-270 [270-271]; `utils.py` 8,
   79-83; `errors.py` 121-123.)
2. When step 1 did not refuse: take the pairs `parse_qsl(urlparse(uri).query)` returns, both calls with their default
   arguments, and build a dict from them, so that each name holds the value of its last pair; an exception from
   either call is not caught: it leaves the function as raised, and no later step runs. (`parameters.py` 12,
   272-273 [273-274].)
3. When steps 1 and 2 did not refuse and the expected state is a non-empty `str`: refuse with `MismatchingStateError`
   (state mismatch) unless the dict has a `state` entry equal to it; when the expected state is `None` or empty this
   step compares nothing, whatever the callback carries; the expected state is the call's `state` argument alone,
   passed through unchanged by `parse_request_uri_response`, and the client object's stored state is not read.
   (`parameters.py` 17-20, 231 [232], 275-276 [276-277]; `errors.py` 126-128; `clients/web_application.py` 176, 220.)
4. When steps 1 to 3 did not refuse and the dict has an `error` entry: refuse from `raise_from_error`, with the first
   class in the errors module's member list whose `error` attribute equals the entry's value, and with
   `CustomOAuth2Error` when no class's does; the custom class's initialiser sets the exception's `error` attribute to
   the callback's value, and a selected class's own attribute equals that value, which is the instance's attribute
   when the class is built by the base initialiser, since that initialiser assigns no `error`. (`parameters.py`
   17-20, 278-279 [279-280]; `errors.py` 9-10, 15-21, 44-73, 121-132, 380-387, 390-399.)
5. When steps 1 to 4 did not refuse and the dict has no `code` entry: refuse with `MissingCodeError` (missing code).
   (`parameters.py` 17-20, 281-282 [282-283]; `errors.py` 131-132.)
6. Otherwise return the dict, and the client's `populate_code_attributes`, finding a `code` entry in it, sets the
   client's `code` attribute to that entry; nothing else is tested, so the outcome is a function of the three inputs
   and the three parameters' answers alone: no host or path is compared with a redirect URI, and no state or code is
   compared with one seen before. (`parameters.py` 284 [285]; `clients/web_application.py` 11-15, 18, 220-222;
   `clients/base.py` 35, 550-554 [567-571].)

### Where this statement departs from the draft it started from

Every clause's words differ from the draft's. Each clause below gives the draft's wording, the statement's wording
and what changed.

- Clause 1. Draft: "Refuse (insecure transport: `InsecureTransportError`) unless the environment value is a non-empty
  `str`, or the URI, as the interpreter's lower-casing returns it, starts with `https://`." Statement: "Refuse with
  `InsecureTransportError` (insecure transport) unless the value `os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')`
  returns is a non-empty `str`, or the URI, as the interpreter's lower-casing returns it, starts with `https://`." The
  class name moves out of the bracket into the verb ("Refuse with `InsecureTransportError`"), the form clauses 3 and 5
  take too; the behaviour is unchanged. "the environment value" is replaced by the call that gives it,
  `os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')`, which `is_secure_transport` tests (`utils.py` line 81), so that the
  clause names the value it tests.
- Clause 2. Draft: "When step 1 did not refuse: take the pairs `parse_qsl(urlparse(uri).query)` returns, both calls
  with their default arguments, and build a dict from them, so that each name holds the value of its last pair. An
  exception from either call is not caught: it leaves the function as raised, and no later step runs." Statement:
  "When step 1 did not refuse: take the pairs `parse_qsl(urlparse(uri).query)` returns, both calls with their default
  arguments, and build a dict from them, so that each name holds the value of its last pair; an exception from either
  call is not caught: it leaves the function as raised, and no later step runs." The draft's two sentences are joined
  into the clause's one sentence by a semicolon ("pair. An" became "pair; an"); the behaviour is unchanged.
- Clause 3. Draft: "When steps 1 and 2 did not refuse and the expected state is a non-empty `str`: refuse (state
  mismatch: `MismatchingStateError`) unless the dict has a `state` entry equal to it. When the expected state is
  `None` or empty this step compares nothing, whatever the callback carries. The expected state is the call's argument
  alone: the client object's stored state is not read." Statement: "When steps 1 and 2 did not refuse and the expected
  state is a non-empty `str`: refuse with `MismatchingStateError` (state mismatch) unless the dict has a `state` entry
  equal to it; when the expected state is `None` or empty this step compares nothing, whatever the callback carries;
  the expected state is the call's `state` argument alone, passed through unchanged by `parse_request_uri_response`,
  and the client object's stored state is not read." The class name moves out of the bracket into the verb ("refuse
  with `MismatchingStateError`"), as in clauses 1 and 5, and the draft's three sentences are joined into one by
  semicolons; the behaviour is unchanged. "the call's argument" became "the call's `state` argument", which names it.
  The draft said the expected state is the call's argument alone; the sentence now also says that
  `parse_request_uri_response` passes it through unchanged (`clients/web_application.py` line 220,
  `parse_authorization_code_response(uri, state=state)`), which is the line that makes it so.
- Clause 4. Draft: "When steps 1 to 3 did not refuse and the dict has an `error` entry: refuse from
  `raise_from_error`, with the first class in the errors module's member list whose `error` attribute equals the
  entry's value, and with `CustomOAuth2Error` when no class's does. The custom class's initialiser sets the
  exception's `error` attribute to the callback's value. A selected class's own attribute equals that value, and it is
  the instance's attribute when the class is built by the base initialiser, which assigns no `error`." Statement:
  "When steps 1 to 3 did not refuse and the dict has an `error` entry: refuse from `raise_from_error`, with the first
  class in the errors module's member list whose `error` attribute equals the entry's value, and with
  `CustomOAuth2Error` when no class's does; the custom class's initialiser sets the exception's `error` attribute to
  the callback's value, and a selected class's own attribute equals that value, which is the instance's attribute when
  the class is built by the base initialiser, since that initialiser assigns no `error`." The draft's two sentences on
  the `error` attribute are joined into the clause's one sentence ("does. The" became "does; the", "value. A" became
  "value, and a", "and it is" became "which is", and "which assigns no `error`" became "since that initialiser assigns
  no `error`"); the behaviour is unchanged. The citation also names `errors.py` 121-132 for clause 4, since those
  classes, with codes of their own, are among the classes step 4 can select.
- Clause 5. Draft: "When steps 1 to 4 did not refuse and the dict has no `code` entry: refuse (missing code:
  `MissingCodeError`)." Statement: "When steps 1 to 4 did not refuse and the dict has no `code` entry: refuse with
  `MissingCodeError` (missing code)." The class name moves out of the bracket into the verb ("refuse with
  `MissingCodeError`"), as in clauses 1 and 3; the behaviour is unchanged.
- Clause 6. Draft: "Otherwise return the dict and set the client's `code` attribute to its `code` entry. The cited
  lines test nothing else, so the outcome is a function of the three inputs and the three parameters' answers alone:
  no host or path is compared with a redirect URI, and no state or code is compared with one seen before." Statement:
  "Otherwise return the dict, and the client's `populate_code_attributes`, finding a `code` entry in it, sets the
  client's `code` attribute to that entry; nothing else is tested, so the outcome is a function of the three inputs
  and the three parameters' answers alone: no host or path is compared with a redirect URI, and no state or code is
  compared with one seen before." The draft said "set the client's `code` attribute to its `code` entry". The source
  does this through `Client.populate_code_attributes` (`clients/base.py`), which assigns `self.code =
  response.get('code')` only under `if 'code' in response`; at step 6 the dict has a `code` entry (step 5 refused
  otherwise), so the assignment always happens. The sentence now names the method and its test. The draft's "The cited
  lines test nothing else" became "nothing else is tested": the clause says what is done, and its citations say
  where. Two changes of punctuation come with these: a comma after "return the dict", and the draft's two sentences
  joined by a semicolon.

No other difference was found between the draft and the bytes: `is_secure_transport` returns `True` on a truthy
environment value before it lower-cases anything (`utils.py` 81-83); `params.get('state') != state` is tested only
under `state and` (`parameters.py` 275 [276]); `raise_from_error` loops over
`inspect.getmembers(sys.modules[__name__], inspect.isclass)` and raises the first `cls` with `cls.error == error`,
else `CustomOAuth2Error(error=error, **kwargs)` (`errors.py` 396-399); the base initialiser (`errors.py` 20-73)
assigns `description`, `uri`, `state`, `status_code` and the request fields, never `error`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from oauthlib/oauth2/rfc6749/clients/web_application.py 18-18, 39-41, 176-176, 220-222, oauthlib/oauth2/rfc6749/clients/base.py 35-35, 550-554, oauthlib/oauth2/rfc6749/utils.py 79-83, oauthlib/oauth2/rfc6749/parameters.py 231-231, 269-284 and oauthlib/oauth2/rfc6749/errors.py 390-399 of the pinned 4.0.0 archive; the lines given are that release's, and for each of them the node's citations give the like range of 3.3.1, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of one call `client.parse_request_uri_response(uri, state)` in CPython, in the package as imported." | condition, explicit | web_application.py 176-176 names the method |
| 2 | "`client` is of class exactly `WebApplicationClient`, made by the class's constructor," | condition, what the call is made on; that the method called and the method it calls on the client are then the class's and its base class's is shown by web_application.py 176-176, 220-222 and base.py 550-554 |  |
| 3 | "`uri` is of class exactly `str`." | condition, what the call is handed |  |
| 4 | "`state` is None or of class exactly `str`." | condition, what the call is handed |  |
| 5 | "The value `os.environ.get('OAUTHLIB_INSECURE_TRANSPORT')` returns is None or of class exactly `str`." | condition, the process: what the environment answers |  |
| 6 | "From the import of the package to the return of the call, those two methods," | condition, the process |  |
| 7 | "From the start of the call to its return, code that changes `client`, the environment or one of those names," | condition, explicit, the process |  |
| 8, first half | "What the three parameters answer (the lower-casing of the URI, the pairs of its query, the errors module's member list) is taken as given," | treatment |  |
| 8, second half | "and the cited lines ask each at one place and at most once in a call." | shown | utils.py 79-83; parameters.py 269-284; errors.py 390-399 |
| 9 | "The lower-casing is the interpreter's own method of a `str` of exact class." | shown, for the call the lines make; that the method is the interpreter's own follows from those lines together with sentence 3's restriction of `uri` to class exactly `str` | utils.py 79-83 |
| 10, first part | "At the other two places, `urlparse.urlparse` with `urlparse.parse_qsl`, and `inspect.getmembers`," | treatment, the two places stand in parameters.py 269-284 and errors.py 390-399 |  |
| 10, second part | "called as the cited lines call it, the parse raises or gives an object of class exactly `list`" | condition, explicit, what each answers, to the end of the sentence |  |
| 11 | "Steps 1 to 6 stand in the order the call runs." | treatment |  |
| 12 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Text := List Nat`; `httpsPrefix`, `kState`, `kError`, `kCode`: the code points of `https://`, `state`, `error`,
  `code`, recomputed with CPython 3.14.8 (`python3.14 -I`, version line
  `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`) as `[ord(c) for c in s]`.
- `QueryAnswer`: `.fields fs` (the pairs, in order) or `.raised cls` (either call raised; the class name).
- `Outcome`: `.insecure` (C1), `.splitRaised cls` (C2), `.stateMismatch` (C3), `.errorResponse cls code` (C4),
  `.missingCode` (C5), `.accepted fields code` (C6).
- `lookup fs k`: the value of the last pair named `k` (structural recursion: the tail's answer wins, else the head).
- `classFor members e`: the name of the first member whose `error` attribute is `some e`, through `List.find?`, and
  `"CustomOAuth2Error"` when none is.
- `Secure lower env uri := (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri` (C1's pass) and
  `StatePass fs state := state = none ∨ state = some [] ∨ lookup fs kState = state` (C3's pass).
- `Callback lower query members env uri state o`: the Prop, six disjuncts, one per clause, each stating that every
  earlier step passed, so they exclude one another (`Callback_unique`).
- `callback lower query members env uri state`: the program, written from the source's control flow as a cascade of
  Boolean tests in line order (`isSecureTransport` from `is_secure_transport`, `utils.py` 81-83; `stateRefuses` from
  the test `state and params.get('state') != state` in `parse_authorization_code_response`, `parameters.py` 275
  [276]; then the `error` and `code` lookups).
- `callbackTable`: the conformance entry point, `lower` and `query` given as association lists with a default.
- `inDomain`: the domain of claimed agreement; it is a hypothesis of no theorem.

Parameters, each one Not established item below: `lower` (the interpreter's `str.lower`, step 1), `query`
(`parse_qsl(urlparse(uri).query)` of the interpreter's `urllib.parse`, step 2), `members` (the errors module's class
list as `inspect.getmembers` returns it, read as each class's name and its `error` attribute, step 4). Four theorems
assume a property of a parameter, each as a hypothesis written in the theorem and given in full below.
`insecure_first` assumes `h1 : ¬ ((env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)`: of the input `env`,
that it is `none` or `some []`, and of `lower`, that `httpsPrefix` is no prefix of `lower uri`.
`split_before_state`, `state_before_error` and `error_before_code` each
assume `h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri`: of `lower`, that `httpsPrefix` is a prefix of
`lower uri` unless `env` is `some` of a non-empty list. Of `query`, `split_before_state` assumes
`h2 : query uri = .raised cls`; `state_before_error` assumes `h2 : query uri = .fields fs` and, of those pairs,
`h3 : lookup fs kState ≠ some s` (`s` is the expected state: `hs : state = some s` and `hne : s ≠ []`, both on the
input `state`); `error_before_code` assumes `h2 : query uri = .fields fs` and, of those pairs,
`h3 : state = none ∨ state = some [] ∨ lookup fs kState = state` and `h4 : lookup fs kError = some e`.
`Callback_unique` assumes the Prop itself of two outcomes (`h₁`, `h₂`); the Prop is stated over all three parameters
and holds of the program's outcome whatever they are (`callback_sound`), so it is a hypothesis on the outcomes and is
not one of the four. No other theorem has a hypothesis that names a parameter: `noState_never_mismatch`'s hypothesis
is on the input `state` alone, and `callback_sound`, `callback_iff`, `lookup_spec`, `lookup_some_iff`,
`lookup_none_iff`, `classFor_spec`, `isSecureTransport_iff`, `stateRefuses_iff` and `stateRefuses_iff_exists` have no
hypothesis. Outside the Prop, no hypothesis names `members`.

## Theorems (each quantified over every parameter and every input its statement names)

With `variable (lower : Text → Text) (query : Text → QueryAnswer) (members : List (String × Option Text))
(env : Option Text) (uri : Text) (state : Option Text)`:

- `lookup_spec (fs : List (Text × Text)) (k : Text) : (∀ v : Text, lookup fs k = some v ↔ ∃ pre post, fs = pre ++
  (k, v) :: post ∧ ∀ p ∈ post, p.1 ≠ k) ∧ (lookup fs k = none ↔ ∀ p ∈ fs, p.1 ≠ k)` (from `lookup_some_iff` and
  `lookup_none_iff`, each by induction on the list).
- `classFor_spec (members : List (String × Option Text)) (e : Text) (c : String) : classFor members e = c ↔ (∃ pre
  post, members = pre ++ (c, some e) :: post ∧ ∀ m ∈ pre, m.2 ≠ some e) ∨ ((∀ m ∈ members, m.2 ≠ some e) ∧ c =
  "CustomOAuth2Error")` (from `List.find?_eq_some_iff_append` and `List.find?_eq_none`, with a fact proved inside
  that proof, that two first-match decompositions name the same element).
- `callback_sound : Callback lower query members env uri state (callback lower query members env uri state)`.
- `Callback_unique (o₁ o₂ : Outcome) (h₁ : Callback lower query members env uri state o₁) (h₂ : Callback lower query
  members env uri state o₂) : o₁ = o₂`.
- `callback_iff (o : Outcome) : callback lower query members env uri state = o ↔ Callback lower query members env
  uri state o` (the join, from the two above).
- `insecure_first (h1 : ¬ ((env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)) : callback lower query members
  env uri state = .insecure`.
- `split_before_state (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri) (cls : String) (h2 : query uri
  = .raised cls) : callback lower query members env uri state = .splitRaised cls`.
- `state_before_error (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri) (fs : List (Text × Text)) (h2
  : query uri = .fields fs) (s : Text) (hs : state = some s) (hne : s ≠ []) (h3 : lookup fs kState ≠ some s) :
  callback lower query members env uri state = .stateMismatch` (whatever `lookup fs kError` and `lookup fs kCode`
  are).
- `error_before_code (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri) (fs : List (Text × Text)) (h2 :
  query uri = .fields fs) (h3 : state = none ∨ state = some [] ∨ lookup fs kState = state) (e : Text) (h4 : lookup fs
  kError = some e) : callback lower query members env uri state = .errorResponse (classFor members e) e` (whatever
  `lookup fs kCode` is).
- `noState_never_mismatch (h : state = none ∨ state = some []) : callback lower query members env uri state ≠
  .stateMismatch`. This speaks of step 3, not of the class: a callback sending `error=mismatching_state` makes step 4
  raise `MismatchingStateError` whenever the member list selects that class for the code (`errors.py` 126-127 give
  the class its code; the conformance class for `mismatching_state` observes the selection), and the model reports it
  as `.errorResponse`, not as `.stateMismatch`.
- Helper lemmas, each with its full statement (the first two are the two halves `lookup_spec` is made from):
  - `lookup_some_iff (fs : List (Text × Text)) (k v : Text) : lookup fs k = some v ↔ ∃ pre post, fs = pre ++ (k, v) :: post ∧ ∀ p ∈ post, p.1 ≠ k`
  - `lookup_none_iff (fs : List (Text × Text)) (k : Text) : lookup fs k = none ↔ ∀ p ∈ fs, p.1 ≠ k`
  - `isSecureTransport_iff (lower : Text → Text) (env : Option Text) (uri : Text) : isSecureTransport lower env uri = true ↔ Secure lower env uri`
  - `stateRefuses_iff (state : Option Text) (fs : List (Text × Text)) : stateRefuses state fs = true ↔ ¬ StatePass fs state`
  - `stateRefuses_iff_exists (state : Option Text) (fs : List (Text × Text)) : ¬ StatePass fs state ↔ ∃ s, state = some s ∧ s ≠ [] ∧ lookup fs kState ≠ some s`

Axioms (`#print axioms`): `callback_iff` and the five order theorems use propext, Classical.choice and Quot.sound;
`lookup_spec` and `classFor_spec` use propext and Quot.sound. No theorem rests on `decide` or `rfl` over a closed
constant. Open goals: none.

Every definition `callbackTable` reaches is by structural recursion or is non-recursive: `lookup` (structural on the
list), `List.find?`, `List.lookup`, `List.isPrefixOf` and the `DecidableEq` instances of core.

## The conformance run: how a real outcome maps to a constructor

The exception's class alone does not decide the constructor: the classes steps 1, 3 and 5 raise each carry an `error`
code (`errors.py` 121-132), so step 4 may raise them too. The mapping is keyed on the class and on the function whose
frame raised it:

- raised in `parse_authorization_code_response`: `InsecureTransportError` is `.insecure`, `MismatchingStateError` is
  `.stateMismatch`, `MissingCodeError` is `.missingCode`;
- raised in `raise_from_error`: `.errorResponse cls code`, with `cls` the exception's class name and `code` its
  `error` attribute as code points;
- raised in neither (the exception left the split or the parse): `.splitRaised cls`, with `cls` the exception's class
  name;
- a returned dict `d`: `.accepted fs c`, compared through `lookup` (`d` holds `v` under `k` exactly when
  `lookup fs k = some v`), with `c` equal to `d`'s `code` entry and to the client's `code` attribute after the call.

The run records, for each case, the lower-casing of the URI and the split-and-parse answer for the URI by calling the
two functions itself (also on cases step 1 refuses, where the library never calls the split), and records the member
list once per release. The environment value is the case's `env` input, set or unset in the process environment
before the call.

## Not established

- Not established: agreement of the real library with the model beyond the listed cases. Work that would establish
  it: a model of the cited source with a proof against it, or a drawn case set of a stated size.
- Not established: what the interpreter's lower-casing (the parameter `lower`, `str.lower`) returns for any input,
  ASCII included; so it is not established that step 1 is a letter-case-blind test of the scheme, nor that no
  character outside ASCII lower-cases into the prefix. Work that would establish it: a model of `str.lower` at the
  pinned interpreter, from its case tables.
- Not established: which pairs the URL split and query parse (the parameter `query`,
  `parse_qsl(urlparse(uri).query)`) return for any URI, and when they raise: blank values, names with no value,
  percent and plus decoding (the state compared at step 3 is the decoded one), the fragment, malformed hosts. Work
  that would establish it: a model of `urllib.parse.urlparse` and `parse_qsl` at the pinned interpreter.
- Not established: which classes the member list (the parameter `members`, `inspect.getmembers` of the errors module
  filtered by `inspect.isclass`) holds and in what order; so which class any error code selects, whether one class
  names it or several, including that `insecure_transport`, `mismatching_state` and `missing_code` select the classes
  of steps 1, 3 and 5; and that every class in the list is built by the base initialiser from the three keyword
  arguments step 4 passes, on which clause 4's last sentence rests for a selected class. Work that would establish
  it: a model of `inspect.getmembers` at the pinned interpreter and a table of the errors module's classes that a
  gate reads against the bytes.
- Not established: that the language's own operations on these values (the truth of a `str`, `==` on `str`, `dict()`
  of a pair list, `in` and `.get` on a dict, `str.startswith`) are what the model takes them to be on code point
  lists and pair lists. Work that would establish it: a model of those operations at the pinned interpreter.
- Not established: the order of the returned dict's entries, and every attribute of an exception other than its
  class and its `error` (description, uri, state, message text). Work that would establish it: a canonical pair list
  with a proof that `lookup` agrees with it; an outcome type that carries those attributes.
- Not established: arguments of other types (a `bytes` URI; an expected state that is neither `None` nor a `str`):
  the Lean input type holds a URI as a code point list and the expected state as an optional code point list only.
  Work that would establish it: an input type with one constructor per kind, and cases for each.
- Not established: inputs outside `inDomain`: a URI above 2048 code points, an environment value above 256 or an
  expected state above 512 (the theorems hold at every size; the bound is where agreement with the library is
  claimed); and a list holding a number that is not a code point, which stands for no text and is no input of the
  library. Work that would establish it: a run and a kernel replay at larger sizes; none for a non-code-point list,
  which is no input of the library.
- Not established: interpreters other than CPython 3.14.8, which both releases admit (3.3.1 requires >=3.8, 4.0.0
  >=3.9). Work that would establish it: a run per interpreter.
- Not established: releases 4.0.1 and 3.2.2. Work that would establish it: each release's pin, citations and run.
- Not established: a client that is an instance of a subclass of `WebApplicationClient`, or whose instance dictionary
  holds the name `parse_request_uri_response` or `populate_code_attributes`: clause 0 leaves each out; the method
  calls `self.populate_code_attributes` by name (`clients/web_application.py` 221), so another function bound there is
  the one that runs. Work that would establish it: a statement over the function bound there, with cases.
- Not established: a URI or an expected state that is an instance of a subclass of `str`: clause 0 leaves each out;
  the release calls the URI's own `lower` (`utils.py` 83) and tests the state's own truth and comparison
  (`parameters.py` 275 in 4.0.0, 276 in 3.3.1). Work that would establish it: a statement over the value's own
  methods, with cases.
- Not established: a name the cited lines read bound again after import, and code that changes the client, the
  environment or such a name while the call runs: clause 0 leaves each out, whatever it changes. Work that would
  establish it: a statement of the call over the state at each of its steps, with cases.
- Not established: a callable at `urlparse.urlparse`, `urlparse.parse_qsl` or `inspect.getmembers` that answers with
  another kind of value than clause 0 lists (a mapping or pairs of other values from the parse; members that are not
  classes of the errors module), or that changes an object clause 0 fixes: clause 0 leaves it out. Work that would
  establish it: a statement over the kinds of value such a callable may give, with cases.

No table was transcribed by hand from a data file. The Lean file holds no `example`.
