# M-REQUESTS-OAUTHLIB-FETCH-GATES: a Lean model of the opening of requests-oauthlib `OAuth2Session.fetch_token`

File: `grammar/RequestsOauthlibFetchGates.lean` (module `grammar.RequestsOauthlibFetchGates`, namespace
`Assure.RequestsOauthlibFetchGates`, no imports: core only). Library and release: `CITATION.json` (PyPI
`requests-oauthlib` 2.0.0, its sdist, the cited file `requests-oauthlib-2.0.0/requests_oauthlib/oauth2_session.py`,
sha256 `2b85ed769353894e83abc26f12c8fc694a4c75abd6482640b9339cff1859701c`, 587 lines). Proposed row: `ROWS.json`.

Surface: the opening of `requests_oauthlib.OAuth2Session.fetch_token` up to the end of line 280: the transport check
on `token_url` and its refusal (267-268), the hand-off of `authorization_response` to the session's client together
with the session's stored state (270-274), and the fallback to the client's own `code` attribute with its refusal
(275-280). The node says when that opening
refuses and with which code the call goes on otherwise. Everything after line 280 is outside this node, the refusals the
method still makes before any request is sent included (282-287, 301-311 and 366-373).

## The statement

Every range is of `requests_oauthlib/oauth2_session.py` at 2.0.0. The clause texts are those of `CITATION.json`.

0. The statement speaks of a call of the function the lines of the class `OAuth2Session` bind to the name
   `fetch_token`, with a session as its `self`, with the arguments `token_url`, `code` and `authorization_response`,
   and with every other argument left at its default. The session is an instance of the class `OAuth2Session` and of
   no subclass, the class being as the release's own lines made it, built with its constructor's `pkce` argument None;
   from the start of the call to the end of the `if` statement that settles the code, its own dictionary holds under
   `_client` what its constructor's own lines stored there and under `_state` what its constructor's own lines or a
   later call of `new_state` stored there, and each read `self._client` and the read `self._state` that the cited
   lines make gives what that dictionary holds under that name. In that call `token_url` is a str of class exactly
   `str`, `code` and `authorization_response` are each None or a str of class exactly `str`, and the session's
   `_state` is None or a str of class exactly `str`. In the process, from the loading of the module to the end of that
   `if` statement, the names the cited lines read from their own module and from the language's built-in names are
   bound as the release's own lines and the language bind them: `is_secure_transport`, `InsecureTransportError` and
   `WebApplicationClient` to what the module's own import lines bind them to from `oauthlib.oauth2`, and `isinstance`
   and `ValueError` to the language's own objects, which are as the language made them. Of the three imported objects
   the statement takes this: the call `is_secure_transport(token_url)` returns, and what it returns is a value of
   class exactly `bool`; `InsecureTransportError` is a class of exceptions whose call with no argument returns an
   instance of it; and the class test `isinstance(self._client, WebApplicationClient)`, where the call makes it,
   returns True or False. The client is the object those reads of `self._client` give. The statement names no class
   for it and says of it what the cited lines' reads, test and call of it give: in the callback branch the read
   `self._client.parse_request_uri_response` returns a callable object, and the call of that object with
   `authorization_response` and `state=self._state` returns or raises; and each of the two reads `code =
   self._client.code`, the one after that call and the one in the fallback branch, returns, where the call makes it,
   None or a str of class exactly `str`. Whether the client is an instance of `WebApplicationClient` is what that
   class test returns; the client's `code` attribute of clause 4 is what the read after that call returns, and the
   client's `code` attribute of clauses 5 and 6 is what the read in the fallback branch returns; and what the client's
   `parse_request_uri_response` does is what that call returns or raises. The session's state of clause 1 and the
   session's stored `_state` of clause 3 are one: what the read `self._state` gives, which the callback branch passes
   as the `state` argument of that call. The client is read where the cited lines read `self._client`: in that call,
   in that class test and in the two reads `code = self._client.code`; of the cited lines, only those two reads read
   the client's `code` attribute, and only that call reads its `parse_request_uri_response`. The transport check's
   answer is what the call `is_secure_transport(token_url)` returns, and the truth value of that answer is read by the
   test `not is_secure_transport(token_url)` that opens the call. The tests the call runs, it runs in this order: that
   test of the answer, the test `not code and authorization_response`, the test `not code and isinstance(self._client,
   WebApplicationClient)`, and the test `not code` of the code the fallback read returned. The truth test of None is
   false, and the truth test of a str of class exactly `str` is true exactly when the str is not empty. What the
   transport check answers, and what the client's `parse_request_uri_response` does, together with what the read after
   it returns, are taken as given. The statement covers the call from its start to the end of the `if` statement that
   settles the code, and says nothing of what the call does after that: "goes on with c" means that the call reaches
   the end of that `if` statement, having raised nothing, with c as its local `code`. Clause 1 comes first and the
   others stand in the order the call runs its tests; each of clauses 2 to 6 speaks only of a call that no earlier
   clause has ended or sent on. Each sentence of this clause that says something is so of the call, of the process the
   call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a
   condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (4, 6, 18,
   47, 77, 78, 83, 87, 120-128, 202-221, 267 and 270-277.)
1. The first action is the call `is_secure_transport(token_url)`, and when its answer is false
   `InsecureTransportError()` is raised before `code`, `authorization_response`, the session's state or the client is
   read. (267-268.)
2. Otherwise, when `code` is true, the call goes on with that code, and neither the client's
   `parse_request_uri_response` nor its `code` attribute is read. (270 and 275.)
3. Otherwise, when `authorization_response` is true, the client's
   `parse_request_uri_response(authorization_response, state=self._state)` is called once, with the session's stored
   `_state` as its `state` argument, and an exception it raises leaves `fetch_token` unchanged. (270-273.)
4. When that call returns, the call goes on with the client's `code` attribute as it then stands, whether that value
   is true or false, since the only later tests of the code inside the cited lines stand in the other branch of the
   same `if` statement and are not run. (270-280.)
5. Otherwise, when the client is an instance of `WebApplicationClient`, a subclass included, and its `code`
   attribute is false, `ValueError` is raised with the message "Please supply either code or authorization_response
   parameters.". (275-280.)
6. Otherwise, the call goes on with the client's `code` attribute when the client is an instance of
   `WebApplicationClient`, and with `code` as passed, None or the empty str, when it is not. (275-277.)

### What was held against the cited lines

Each clause was read against the lines its citations name, and against the line before and the line after each range.

- Clause 0: lines 4 and 6 import `WebApplicationClient`, `InsecureTransportError` and `is_secure_transport` from
  `oauthlib.oauth2`; line 18 opens the class `OAuth2Session` on its one base `requests.Session`; line 47 is the
  constructor's `pkce` argument, default None, and line 87 stores it as `_pkce`; line 77 calls the base class's
  constructor; line 78 stores the client (`client or WebApplicationClient(client_id, token=token)`) as `_client`; line
  83 stores `state` as `_state`; lines 120-128 are `new_state`, whose two assignments to `self._state` (lines 123 and
  126) are the only other assignments to `_state` in the file; 202-221 is the signature of `fetch_token`, with `code`
  and `authorization_response` defaulting to None; line 267 is the test `not is_secure_transport(token_url)`; lines
  270-277 hold the test `not code and authorization_response` (270), the call of the client's
  `parse_request_uri_response` (271-273), the read `code = self._client.code` after it (274), the test `not code and
  isinstance(self._client, WebApplicationClient)` (275), the read `code = self._client.code` in the fallback branch
  (276) and the test `not code` (277). A program over the file's syntax tree (Python's own `ast` module) finds that the
  body of `OAuth2Session` binds `fetch_token` (line 202) and `new_state` (line 120) and binds neither `_client` nor
  `_state`; that `__init__` assigns twelve attributes of `self`, at lines 78 to 87, 94 and 98, among them
  `self._client` (line 78), `self.state` (line 82), `self._state` (line 83) and `self._pkce` (line 87), the one at line
  79, `self.token`, through a property of the class; that no method of the file but `__init__` and `new_state` assigns
  `self._client` or `self._state`; that lines 267-280 read `self._client` at lines 271, 274, 275 and 276 and
  `self._state` at line 272, and stand inside no `try` and no `with`; and that the names those lines read, beside
  `self` and the call's three arguments, are `is_secure_transport`, `InsecureTransportError`, `WebApplicationClient`,
  `isinstance` and `ValueError`. Line 5, the import of `LegacyApplicationClient`, is not cited: clause 0 does not name
  that class.
- Clause 1, 267-268: `if not is_secure_transport(token_url): raise InsecureTransportError()`, the method's first
  statement after its doc text.
- Clause 2, 270 and 275: the two tests of `code`; a true `code` makes both false.
- Clause 3, 270-273: the test `not code and authorization_response` and the call
  `self._client.parse_request_uri_response(authorization_response, state=self._state)`.
- Clause 4, 270-280: line 274 assigns `code = self._client.code`, and lines 275-280 are the `elif` branch of the same
  `if` statement.
- Clause 5, 275-280: the class test, the read of the client's `code` attribute, and the `ValueError` built from two
  adjacent str literals (line 279) when that code is false.
- Clause 6, 275-277: the class test and the read; when neither test of lines 270 and 275 holds, the local `code` is
  the argument as passed.

What stored the session's `_state` before the call lives at line 82 (the constructor's store of the session's
`state`), 120-128 (`new_state`) and 183 (`authorization_url`). Clause 0 cites lines 83 and 120-128 for the attribute
it reads; no clause cites lines 82 or 183. They are named beside the Not established item on how the session's state
was set.

The clause numbers 0 to 6 are kept, none split.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from requests_oauthlib/oauth2_session.py 4-4, 6-6, 18-18, 47-47, 77-78, 83-83, 87-87, 120-128, 202-221, 267-267, 270-277 of the pinned 2.0.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call of the function the lines of the class `OAuth2Session` bind to the name `fetch_token`," | condition, explicit | oauth2_session.py 202-221 name the function; 18-18 the class |
| 2 | "The session is an instance of the class `OAuth2Session` and of no subclass," | condition, the process, and what the call is made on; what the constructor's lines and `new_state` store under the two names is shown by oauth2_session.py 77-77, 78-78, 83-83, 120-128 |  |
| 3 | "In that call `token_url` is a str of class exactly `str`," | condition, what the call is handed |  |
| 4 | "In the process, from the loading of the module to the end of that `if` statement," | condition, the process; the import lines are oauth2_session.py 4-4, 6-6 |  |
| 5 | "Of the three imported objects the statement takes this:" | condition, explicit, what each answers |  |
| 6 | "The client is the object those reads of `self._client` give." | definition |  |
| 7, first part | "The statement names no class for it and says of it what the cited lines' reads, test and call of it give:" | treatment |  |
| 7, second part | "in the callback branch the read `self._client.parse_request_uri_response` returns a callable object," | condition, what each read and the call answer, to the end of the sentence |  |
| 8 | "Whether the client is an instance of `WebApplicationClient` is what that class test returns;" | definition |  |
| 9 | "The session's state of clause 1 and the session's stored `_state` of clause 3 are one:" | definition, that the callback branch passes it as the `state` argument is shown by oauth2_session.py 270-277 |  |
| 10 | "The client is read where the cited lines read `self._client`:" | shown | oauth2_session.py 270-277 |
| 11 | "The transport check's answer is what the call `is_secure_transport(token_url)` returns," | definition, the test that reads its truth value is oauth2_session.py 267-267 |  |
| 12 | "The tests the call runs, it runs in this order:" | shown | oauth2_session.py 267-267, 270-277 |
| 13 | "The truth test of None is false," | condition, the interpreter's own |  |
| 14 | "What the transport check answers, and what the client's `parse_request_uri_response` does," | treatment |  |
| 15, first half | "The statement covers the call from its start to the end of the `if` statement that settles the code," | treatment |  |
| 15, second half | ""goes on with c" means that the call reaches the end of that `if` statement," | definition |  |
| 16 | "Clause 1 comes first and the others stand in the order the call runs its tests;" | treatment |  |
| 17 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Parse`: what the callback parse did: `raised` (the client's `parse_request_uri_response` raised), or
  `returned k` (it returned, and the client's `code` attribute then held `k`).
- `Params`: the two parameters, `secure` (the transport check on a URL) and `parse` (the callback parse on the
  callback URL and the expected state). `Asks`: the same with `Option` answers.
- `Outcome`: `insecureTransport` (clause 1), `callbackRaised` (clause 3), `codeMissing` (clause 5), `proceeds c`
  (clauses 2, 4 and 6: the call goes on with the code `c`). The source has seven exits for these four constructors:
  `proceeds` stands for four of them (clause 2, clause 4 and the two halves of clause 6).
- `truthy`: the interpreter's truth test of None or a str, as the program reads it.
- `FetchGates`: the Prop, an inductive relation on outcomes with one constructor per exit, each carrying that exit's
  own test and the passing of every earlier test: `insecure` (1), `given` (2), `raised` (3), `returned` (4),
  `missing` (5), `stored` and `passed` (the two halves of 6). It states the truth test in its own words (a value is
  true when it is `some (c :: cs)`) and does not call `truthy`. The callback parse is asked at the callback URL `r`
  with `resp = some r`, `r ≠ []`, and at `st`.
- `fetchGates`: the program; its reads follow lines 267-280 in their order: the transport check on `url`; the truth test
  of `code`; the match of `resp` on a non-empty str and the callback parse at it and `st`; the class test; the truth
  test of the client's `code` attribute.
- `fetchGatesAsked`, `ask`, `fetchGatesRun`, `Agrees`, `Params.asks`, `Covers`: the interface for a conformance run.
  `fetchGatesAsked` reads `Q.secure url` first, before any other input, and is `none` when it is `none`; it reads
  `Q.parse r st` only where the check answered true, `code` is false and `resp` is `some r` with `r` not empty, and is
  `none` when that is `none`; it asks nothing else of `Q`. `ask` is the first row whose key equals the question, with
  no default. `fetchGatesRun` is `fetchGatesAsked` on the two tables read by `ask`; the callback parse's table is keyed
  by the pair of the callback URL and the expected state, the two arguments lines 271-273 pass.
- `inDomain`: the domain (below).

The helper lemmas `truthy_iff`, `truthy_false` and `truthy_resp` join the two readings of the truth test; they are
not named in the `theorems` block of `CITATION.json`, nor is `ask_mem`.

Read from the file with its comments removed, the entry point `fetchGatesRun` reaches six other declarations of the
file, in the file's order: the types `Parse`, `Asks` and `Outcome`, and the definitions `truthy`, `fetchGatesAsked` and
`ask`. Of these, `ask` calls itself on the tail of the list it matches; `truthy` and `fetchGatesAsked` do not call
themselves, nor does the entry point. The file's counts of `partial`, `termination_by`, `decreasing_by` and `let rec`
are 0 each. The file holds no double quote character: it has no string literal and no character literal.

### The arguments, against the library's names

| model | library |
|---|---|
| `url` | `token_url` |
| `code` | `code` |
| `resp` | `authorization_response` |
| `st` | the session's `_state` |
| `web` | what the class test `isinstance(self._client, WebApplicationClient)` returns, a subclass included |
| `clientCode` | what the read `code = self._client.code` of line 276, in the fallback branch, returns |
| `Params.secure` | `is_secure_transport` |
| `Params.parse` | the client's `parse_request_uri_response`, with the read of its `code` attribute after it |

### The entry point's arguments, from a call

`url` is `token_url`'s code points; `code`, `resp`, `st` and `clientCode` are `none` for None and `some` of the code
points for a str; `web` is what the class test of line 275 returns; `clientCode` is what the read of line 276 returns,
and the program reads it only under its test of `web` (line 99 of the Lean file; line 120 for the program over absent
answers), so on a call that does not reach line 276 no branch reads it; the `secure` table holds pairs of a URL and the
transport check's answer for it; the `parse` table holds pairs of the callback URL and the `state` argument, with
`Parse.raised` or `Parse.returned` of the client's `code` attribute after the call. The answers are classed as the
library reads them: the transport check by its truth value, the callback parse by whether it raised. The entry point
takes strs as `List Nat`, None or a str as `Option (List Nat)`, the class test as a `Bool`, and each table's answers as
`Bool` and this node's own small kind `Parse`; it decodes nothing.

## Outcomes, against what the real function returns or raises

By exact class and never by subclass, except where the statement itself tests a class:

- `insecureTransport`: exactly the `InsecureTransportError` that line 4 imports from `oauthlib.oauth2`, raised at line
  268 with no argument. An exception of the same class raised inside the callback parse is `callbackRaised`; the Not
  established item on two exits told apart says how the two are told apart.
- `callbackRaised`: the very exception object the callback parse raised, whatever its class.
- `codeMissing`: exactly `ValueError` with the message "Please supply either code or authorization_response
  parameters." (the two literals of line 279 joined).
- `proceeds c`: the call reaches the end of the `if` statement that settles the code, having raised nothing, with
  `c` as its local `code`, None as `none` and a str as `some` of its code points; the Not established item on
  `prepare_request_body` says where that code is handed on.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

All are closed in the Lean file; there is no open goal. The theorems after the `variable` line take these binders as the Lean file declares them:

```lean
variable (P : Params) (Q : Asks) (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
  (clientCode : Option (List Nat))
```

```lean
theorem fetchGates_iff (o : Outcome) :
    fetchGates P url code resp st web clientCode = o ↔ FetchGates P url code resp st web clientCode o
```

```lean
theorem fetchGatesAsked_sound (o : Outcome) (h : fetchGatesAsked Q url code resp st web clientCode = some o)
    (hA : Agrees Q P) : fetchGates P url code resp st web clientCode = o
```

```lean
theorem fetchGatesAsked_total :
    fetchGatesAsked P.asks url code resp st web clientCode =
      some (fetchGates P url code resp st web clientCode)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem fetchGatesRun_sound (secure : List (List Nat × Bool))
    (parse : List ((List Nat × Option (List Nat)) × Parse)) (o : Outcome)
    (h : fetchGatesRun url code resp st web clientCode secure parse = some o)
    (hC : Covers secure parse P) : fetchGates P url code resp st web clientCode = o
```

```lean
theorem fetchGatesRun_noTransport (secure : List (List Nat × Bool))
    (parse : List ((List Nat × Option (List Nat)) × Parse)) (h : ask secure url = none) :
    fetchGatesRun url code resp st web clientCode secure parse = none
```

```lean
theorem insecure_iff :
    fetchGates P url code resp st web clientCode = Outcome.insecureTransport ↔ P.secure url = false
```

```lean
theorem code_given (c : Nat) (cs : List Nat) (hc : code = some (c :: cs)) (hs : P.secure url = true) :
    fetchGates P url code resp st web clientCode = Outcome.proceeds code
```

```lean
theorem callback_state (P' : Params) (hs : P'.secure url = P.secure url)
    (hp : ∀ r, resp = some r → P'.parse r st = P.parse r st) :
    fetchGates P' url code resp st web clientCode = fetchGates P url code resp st web clientCode
```

```lean
theorem codeMissing_iff :
    fetchGates P url code resp st web clientCode = Outcome.codeMissing ↔
    P.secure url = true ∧ (∀ c cs, code ≠ some (c :: cs)) ∧ (∀ c cs, resp ≠ some (c :: cs)) ∧
      web = true ∧ (∀ c cs, clientCode ≠ some (c :: cs))
```

```lean
theorem callback_code_unchecked (r : List Nat) (hr : resp = some r) (hne : r ≠ [])
    (hc : ∀ c cs, code ≠ some (c :: cs)) (hs : P.secure url = true) (k : Option (List Nat))
    (hp : P.parse r st = Parse.returned k) :
    fetchGates P url code resp st web clientCode = Outcome.proceeds k
```

```lean
theorem truthy_iff (s : Option (List Nat)) : truthy s = true ↔ ∃ c cs, s = some (c :: cs)
```

```lean
theorem truthy_false (s : Option (List Nat)) (h : truthy s = false) : ∀ c cs, s ≠ some (c :: cs)
```

```lean
theorem truthy_resp (s : Option (List Nat)) (h : ∀ c cs, s ≠ some (c :: cs)) : truthy s = false
```

What each says: `fetchGates_iff` is the join, with no hypothesis on the input. `fetchGatesAsked_sound`,
`fetchGatesAsked_total` and `fetchGatesRun_sound` are the interface for a conformance run (all three closed; `ask_mem`
is the lookup lemma `fetchGatesRun_sound` rests on). `fetchGatesRun_noTransport`: with no row for the URL in the
transport check's table there is no outcome on any input, so the entry point with the one row for `token_url` removed
is `none` in every case. `insecure_iff`: the refusal of clause 1 holds exactly when the transport check answers false,
whatever the other inputs. `code_given`: a true `code` goes on unchanged once the check passes, whatever the callback
and the client. `callback_state`: the outcome depends on the callback parse only at the one question whose state is
the session's stored `_state`. `codeMissing_iff`: the refusal of clause 5 holds exactly when the check passes, `code`
and `authorization_response` are both false, the client is a `WebApplicationClient` and its `code` attribute is
false. `callback_code_unchecked` (the stretch): a returned callback parse sends the call on with whatever code the
client then holds, a false one included. `truthy_iff`, `truthy_false` and `truthy_resp` are helpers joining the
program's `truthy` to the Prop's reading of the truth test.

`insecure_iff`, `code_given`, `codeMissing_iff` and `callback_code_unchecked` are proved through the join, from the
Prop's constructors; `callback_state` and the interface theorems are proved on the program. The file has no `example`.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: lines 163 and 165 (`simp`: the cases of `none` and of
`some []`; each goal holds that literal and, bound by the goal's own quantifier, `c` and `cs`, and no other variable),
in `truthy_iff`; line 175 (`rfl`: `false` is `false`, after the case split on `truthy s`), in `truthy_resp`; lines 221
and 226 (`rfl`, as a term: the empty list is the empty list, set against the hypothesis that it is not), in
`fetchGates_iff`; and line 312 (`rfl` after the splits: by a reading of the two sides of the goal and by no run, the
goal the splits leave for a client whose code is false has `some Outcome.codeMissing` on both sides; whether `rfl` or
the split before it closes that goal is not established here), in `fetchGatesAsked_total`. That is 6 lines in four
theorems. `fetchGates_iff` is named under `theorems` in `CITATION.json` as `join` and `fetchGatesAsked_total` as
`asked_total`; each of the two states its fact of every input it names, and each of these lines closes one case inside
its proof. `truthy_iff` and `truthy_resp` are not named under `theorems`; the join uses both, and of the other three
theorems named there (`fetchGatesAsked_sound`, `fetchGatesAsked_total`, `fetchGatesRun_sound`) none rests on either, by
a program over the file. Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines 166,
171, 198, 202, 203, 212, 213, 216, 217, 222, 227, 259, 288, 318, 349 and 381, where `simp`, `simpa` or `simp only`
closes a goal or a hypothesis that names an input, 202 and 203 also holding a term `rfl` whose two sides name `c` and
`cs`; lines 235, 240, 242, 243, 247, 249, 250, 282, 284, 308, 311, 378 and 380, where `rfl` closes a goal that names an
input; and lines 232, 234, 304 and 374, where `rfl` closes a goal whose match stands on a literal and still holds
variables in an arm it does not take. Lines 270 and 279 to 280 hand `Bool.false_eq_true` to a `simp only` that rewrites
and closes nothing. Lines 357 and 392 are a `cases` of a hypothesis of the Prop, which names the inputs: it keeps one
constructor and drops the six whose outcome is another constructor of `Outcome`. Of the lines not listed, 259, 270, 279
to 280, 282, 284 and 288 stand in `fetchGatesAsked_sound` (`asked_sound`), 304, 308 and 311 in `fetchGatesAsked_total`,
the lines from 198 to 250 in the join, and 318 in `ask_mem`, which `fetchGatesRun_sound` (`entry_sound`) uses. The list
was made by a read of every proof line of the file, lines 161 to 403, by hand against the rule; no program of the tree
makes it. Not established: that the list is whole. Work that would establish it: a listing by the checker itself, or a
second read of the file against the rule.

## Parameters (each a Not established item below)

- `secure`: `is_secure_transport` on a URL, a Bool; asked once, first, for `token_url`, on every call. The model that
  would close it: one of `oauthlib.oauth2.is_secure_transport`, with every input it reads.
- `parse`: the client's `parse_request_uri_response` on the callback URL and the expected state, together with the
  read of the client's `code` attribute that follows it (it raised, or it returned and the attribute then held None
  or a str); asked at most once, only on clause 3's path. The model that would close it: one of oauthlib's
  `WebApplicationClient.parse_request_uri_response` and the parse of the authorization code response.

The theorems that take a hypothesis on a parameter: `code_given` (`P.secure url = true`), `callback_state` (`P'.secure
url = P.secure url` and the agreement of the two parses at the stored state) and `callback_code_unchecked` (`P.secure
url = true` and `P.parse r st = Parse.returned k`); `fetchGatesAsked_sound` takes `Agrees Q P` and
`fetchGatesRun_sound` takes `Covers secure parse P`; `fetchGatesRun_noTransport` takes `ask secure url = none`, a
hypothesis on the transport check's table, and `ask_mem` takes `ask t k = some a` of any table. By a program over the
fourteen theorem statements, the other seven (`truthy_iff`, `truthy_false`, `truthy_resp`, `fetchGates_iff`,
`fetchGatesAsked_total`, `insecure_iff` and `codeMissing_iff`) take no hypothesis that names a parameter, an `Asks` or
a table.

## The domain

`inDomain url code resp st _web clientCode`: each str (the URL, and the code, the callback URL, the expected state
and the client's code where each is a str) is at most 2048 code points, each at most 1114111. The domain does not
read the flag `web`, and no value of it is excluded. It reads no table. The join carries no hypothesis on the input,
so the domain has no theorem of its own. The function's text is the conjunction `&&` of five operands (line 158):
`str url`, `opt code`, `opt resp`, `opt st` and `opt clientCode`, one per str; `opt` is true for `none` and is `str`
of the list for `some`; `str` is itself the `&&` of two operands (line 153), the length bound `s.length ≤ 2048` and
the code point bound that every element is at most 1114111. Each of the two bounds has one item below; the type
restrictions of the input have their own items.

## Not established

- Not established: The transport check (the parameter secure): what `is_secure_transport`, which line 6 imports from `oauthlib.oauth2` and line 267 calls with `token_url`, answers for a URL; its answer is the parameter's. Work that would establish it: A model of `oauthlib.oauth2.is_secure_transport`, the name line 6 imports, at each `oauthlib` release co-installed with requests-oauthlib 2.0.0, with every input it reads.
- Not established: A transport check that raises: the model's answer for it is a Bool, so a call in which `is_secure_transport` raised for a str `token_url` has no outcome, and clause 0 takes the check to return. Work that would establish it: A cited reading of oauthlib's function at each co-installed release, or an answer kind and an outcome for the exception.
- Not established: A transport check whose answer is of a class other than exactly `bool`: line 267 runs that answer's own truth test, and clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: The callback parse (the parameter parse): what the client's `parse_request_uri_response`, which lines 271-273 call with `authorization_response` and `state=self._state`, returns or raises; its answer is the parameter's. Work that would establish it: A model of `WebApplicationClient.parse_request_uri_response` and of `oauthlib.oauth2.rfc6749.parameters.parse_authorization_code_response` at each co-installed `oauthlib` release, composed with this node by a theorem that puts its function in this parameter's place.
- Not established: The two reads of the client's `code` attribute, at line 274 after the callback parse, which this node folds into the parse's answer, and at line 276 in the fallback: a client whose `code` attribute is missing or raises when read raises there, and the model has no outcome for that. Work that would establish it: An outcome for the attribute read and cases with such a client.
- Not established: A client on which the read `self._client.parse_request_uri_response` of line 271 raises or returns what is not callable, or whose class test at line 275 raises: clause 0 leaves it out, and the model has no outcome for such a raise. Work that would establish it: An outcome for each of those raises and cases with such a client.
- Not established: A client `code` attribute that is neither None nor a str, at the read in the fallback branch or at the read after the callback parse: clause 0 leaves it out; its truth test is its own, and the model's input and the parse's answer hold None or a str (a type restriction of the input `clientCode` and of the answer `Parse.returned`). Work that would establish it: An input kind for it with its truth test, and cases.
- Not established: A `token_url`, a `code`, an `authorization_response`, a session `_state` or a client `code` attribute that is a str of a subclass of `str`: clause 0 leaves it out, and the model's type cannot hold it (a type restriction). The truth tests of lines 270, 275 and 277 would run the own code of such a `code`, of such an `authorization_response` and of such a code returned by the fallback read; no cited line runs code of a `token_url`, of a session `_state` or of the code the read after the callback parse returned. Work that would establish it: An input kind for it and cases.
- Not established: How the session's `_state` came to hold its value: under `_state` the constructor stores its `state` argument as it is (line 83), and under `state` it stores that argument when its truth test is true and `generate_token` when it is false (line 82); `new_state` stores under `_state` the result of calling the session's `state` or, on `TypeError`, the session's `state` itself (lines 120-128); and `authorization_url` calls `new_state` only when its own `state` argument is false (line 183), so a true `state` handed to it is not stored and the state the callback parse is asked with need not be the one `authorization_url` returned; this node takes `_state` as an input. Work that would establish it: A model of the constructor at lines 82-83, `new_state` at lines 120-128 and `authorization_url` at line 183, composed with this node.
- Not established: A session `_state` that is neither None nor a str: the constructor stores its `state` argument as it is, and its own doc text allows a callable, which is then handed to the callback parse as the expected state; the model's input `st` holds None or a str (a type restriction). Work that would establish it: An input kind for it and cases.
- Not established: A `code` or an `authorization_response` that is neither None nor a str (bytes, a number or another object), whose truth test is its own: the model's inputs hold None or a str (a type restriction). Work that would establish it: An input kind for each with its truth test, and cases.
- Not established: A `token_url` that is not a str: what the transport check does with it is the parameter's, and the model's input holds a str (a type restriction). Work that would establish it: An input kind for it and cases.
- Not established: A session built with its constructor's `pkce` argument set; a session of a subclass of `OAuth2Session`; a session whose own dictionary, at the start of the call or at any point up to the end of the `if` statement that settles the code, holds under `_client` or `_state` other than what its constructor's own lines and `new_state` stored there; and a session on which a read `self._client` or `self._state` of the cited lines gives another object than its own dictionary holds under that name (a class it inherits from that answers the read itself, for one; line 18 names `requests.Session` as the one base, and this node pins no release of `requests`): clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each, and for the last a pinned release of `requests` with a cited reading of its `Session`.
- Not established: A process in which a name the cited lines read from their own module or from the language's built-in names (`is_secure_transport`, `InsecureTransportError`, `WebApplicationClient`, `isinstance`, `ValueError`), or a name of the class `OAuth2Session`, was rebound or its object changed in place between the loading of the module and the end of the `if` statement that settles the code, the run's recorders included, which have their own item. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: A session whose client is an instance of `LegacyApplicationClient`: lines 267-280 make no test of that class, and the clauses speak of such a call up to the end of the `if` statement that settles the code; with `username` and `password` at their defaults a call that goes on raises at lines 301-311, before lines 352-358, where the code the call goes on with is handed to the client's `prepare_request_body`. Work that would establish it: An outcome for the checks at lines 301-311, or cases that give both arguments, or the observation of the local `code` from the interpreter's own line events.
- Not established: A call that gives any argument beyond `token_url`, `code` and `authorization_response`: lines 267-280 read none of the others, and clause 0 leaves each at its default. Work that would establish it: Cases that give each of them, or the observation of the local `code` from the interpreter's own line events.
- Not established: Everything `fetch_token` does after line 280: the code verifier check at 282-287, the `LegacyApplicationClient` checks at 301-311, the merge of `username` and `password` at 313-317, the client identity proof at 319-350, the body at 352-358, the default headers at 360-363, the emptying of the session's stored grant at 364, the method check at 366-373, the request hooks at 375-379, the request at 381-391, the log lines at 393-401, the response hooks and the response parse at 402-409, and the later requests of `OAuth2Session.request` at 502-568 that carry the result. Work that would establish it: One node for each of the request built and sent, the response parse, and the later requests.
- Not established: That the run observes "goes on with c" as the `code` keyword argument of the client's `prepare_request_body` call at lines 352-358, which the call's public result does not show: lines 282-351 assign no local `code` and, for a session with `pkce` None and a client that is no `LegacyApplicationClient`, raise nothing of their own, which is this node's reading of those lines and not a clause, so agreement on `proceeds c` is agreement with that reading of the library's inside at this release; where the client's `client_id` is true they call `requests.auth.HTTPBasicAuth`, which line 344 names; what it does is not among the cited lines. Work that would establish it: A model of lines 282-358, with a cited reading of that constructor.
- Not established: The `oauthlib` release under requests-oauthlib 2.0.0: the library's metadata requires `oauthlib>=3.0.0` (`setup.py` line 47, sha256 `4aaea076872babf22590aafe1f687396626db8f8ed39d7741e4e09c89a89837d`). The transport check is oauthlib's; the client is oauthlib's where the session's constructor made it (line 78) or was handed an object of one of oauthlib's classes; and the three objects lines 4 and 6 import are oauthlib's. Of those three clause 0 takes that the transport check returns a value of class exactly `bool`, that `InsecureTransportError` is a class of exceptions whose call with no argument returns an instance of it, and that the class test against `WebApplicationClient` returns True or False; an `oauthlib` in which one of these is not so is left out. Work that would establish it: Pin the `oauthlib` releases installed beside requests-oauthlib 2.0.0 and run the cases under each.
- Not established: That the run observes through recording functions put in three places: the name `is_secure_transport` in the module `requests_oauthlib.oauth2_session`, replaced after import, no argument of the constructor or of the call carrying it; and the methods `parse_request_uri_response` and `prepare_request_body` on the client instance, replaced before that client goes in through the constructor's `client` argument; this changes nothing only if the library reads each where the run replaced it, and a client that carries two replaced methods is not a client as its own class builds it. Work that would establish it: Recording from the interpreter's own call events.
- Not established: That two of the exits that raise are told apart from inside the call: where the callback parse raises an `InsecureTransportError`, the public outcome is an exception of the class clause 1's refusal raises, and the run tells the two apart, and reads `callbackRaised` at all, by the recorder on `parse_request_uri_response` (the very object it saw raised) and by the line the exception was raised at; agreement on `insecureTransport` and on `callbackRaised` is agreement with that reading of the library's inside at this release. Work that would establish it: A model of the client's parse that states what it raises, at each co-installed `oauthlib` release, or recording from the interpreter's own call events.
- Not established: The interpreter's own rules, which clauses 0 to 6 lean on and no cited line carries: the truth test of None and of a str; that `not` gives the opposite truth value, that `and` reads its right side only when its left side is true, and that an `elif` test is run only when the `if` test before it was false; `isinstance` with a subclass; that an exception raised in a called function leaves the caller unchanged when no handler surrounds the call; that two adjacent str literals are one str, and that the text of a `ValueError` built from one str is that str; and that a module's global name is read anew at each call; the library's own metadata allows Python 3.4 and later (`setup.py` line 46, sha256 `4aaea076872babf22590aafe1f687396626db8f8ed39d7741e4e09c89a89837d`). Work that would establish it: A cited reading of the pinned interpreter's source for these rules, or a model of them; for another interpreter release, the run repeated on it.
- Not established: Any release of the package but 2.0.0: the statement is written from the lines of 2.0.0 alone. Work that would establish it: That release's own sdist pinned, its lines cited, and its own statement, in its own node.
- Not established: A str above 2048 code points, for any of `token_url`, `code`, `authorization_response`, the session's `_state` and the client's `code` attribute: the theorems hold at every length, and the bound is where agreement with the library is claimed (the first operand of the local `str` inside `inDomain`, which the domain applies to each of the five that is a str). Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A list of naturals holding one above 1114111, for any of the five: no str of the language holds such a code point (the second operand of the local `str` inside `inDomain`, which the domain applies to each of the five that is a str). Work that would establish it: None; the input type is wider than the library's.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Tools and values

The Lean file holds no example and no constant taken from the package. The rows' ids are `tree_check.content_key` of
each row's `artefact.sha` and `statement`. No table of this node is transcribed from a data file.

## Conformance

Every conformance field of `CITATION.json` is empty and `validated_releases` is empty.
