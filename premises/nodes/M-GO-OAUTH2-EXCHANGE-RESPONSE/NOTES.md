# M-GO-OAUTH2-EXCHANGE-RESPONSE: a Lean model of the response rule of golang.org/x/oauth2 `(*Config).Exchange`

The node is of the exported method `(*Config).Exchange` of golang.org/x/oauth2 at release v0.37.0. The decision it
states is made in the unexported function `doTokenRoundTrip` (`internal/token.go`), which `Exchange` reaches through
`retrieveToken` (`token.go`) and `internal.RetrieveToken`. `doTokenRoundTrip` and `RetrieveToken` live in the
module's `internal` package, which no code outside the module can import: the statement is of a call of the exported
`Exchange` at this release.

Lean file: `grammar/GoOauth2ExchangeResponse.lean`, namespace `Assure.GoOauth2ExchangeResponse`, importing nothing.

## The release and its files

The artefact is the registry's module zip of v0.37.0 (proxy.golang.org), sha256
`82b0472ff31d57867bfb95e28c2906acd54764949a215b6a01bda40f4ae4c3bd`; the registry's own digest is the `h1:` line the
Go checksum database holds for the release, a hash of the module's file tree, as CITATION.json gives it. Every
member sits under the directory `golang.org/x/oauth2@v0.37.0/`, and a citation's `file` names it with that
directory. The cited files, with their sha256 and line counts:

| file | sha256 | lines |
|---|---|---|
| `internal/token.go` | `98972e4d8b7a8807d2dc6ad760ad4bac346391b2d0bb155d6a7c62bfe6844a22` | 356 |
| `token.go` | `9715ac669ec1d80ae4549dd83379a95c7ea278542a9c96ad55e957e2e822c8db` | 213 |
| `oauth2.go` | `e6ccbbe51f721b73c65fe60597b024e01c2908353fb4d03919fd8899d3d3f968` | 423 |
| `internal/transport.go` | `20900bde7fa0057d3f688547754e664bd41497d76355c8eb79c30896cc842d47` | 28 |

The modelled function, `internal/token.go` lines 258-333 joined by line feeds with a line feed after the last, has
sha256 `a02598afc4ccfae8c1232bc22df7f5dc25f70b2d8e9bc500e95856a59c9898fd`.

Any release of the package but v0.37.0: the statement is written from the lines of v0.37.0 alone. Work that would
establish it: That release's own module zip pinned, its lines cited, and its own statement, in its own node.

## The statement

The clauses are CITATION.json's `statement`; each cites, for v0.37.0, the ranges below, each in the file named
before it (`internal/token.go`, `token.go`, `oauth2.go` or `internal/transport.go`, below the directory
`golang.org/x/oauth2@v0.37.0/`).

- C0, the scope: `oauth2.go` 95-99 (`AuthStyleAutoDetect` at 95 and `AuthStyleInParams` at 97-99, cited as one
  range; line 96 between them is empty), `oauth2.go` 222-234 (`(*Config).Exchange`: the form, `redirect_uri`, the
  options, the call), `oauth2.go` 339-341 (the `HTTPClient` key), `internal/transport.go` 12-28 (the context key and
  `ContextClient`), `token.go` 157-169 (`tokenFromInternal`), `token.go` 174-183 (`retrieveToken`), `token.go`
  185-199 (the exported `RetrieveError`), `internal/token.go` 64-84 (`tokenJSON` and `(*tokenJSON).expiry`),
  `internal/token.go` 112-113 (`AuthStyleUnknown` is 0, `AuthStyleInParams` is 1), `internal/token.go` 215-256
  (`RetrieveToken`: with an explicit style one request, no second attempt, the cache untouched), `internal/token.go`
  259-265 (the request sent and the body read), 269 (the read of `StatusCode`) and 277 (the read of the header by
  `r.Header.Get`), `internal/token.go` 335-342 (the internal `RetrieveError`).
- C1, the parser by media type: `internal/token.go` 277-281 and 302-304.
- C2, the failure status: `internal/token.go` 269-269.
- C3, query parse error with a failure status: `internal/token.go` 270-274 and 281-285; `token.go` 176-179 and
  185-199.
- C4, query parse error with no failure status: `internal/token.go` 281-287; `token.go` 176-180. The text is built at
  `internal/token.go` 286 from the format `oauth2: cannot parse response: %v`; the clause states its fixed beginning
  `oauth2: cannot parse response: `.
- C5, JSON parse error with a failure status: `internal/token.go` 270-274 and 303-307; `token.go` 176-179 and
  185-199.
- C6, JSON parse error with no failure status: `internal/token.go` 303-309; `token.go` 176-180. The text is built at
  `internal/token.go` 308 from the format `oauth2: cannot parse json: %v`; the clause states its fixed beginning
  `oauth2: cannot parse json: `.
- C7, the refusal after a parse: `internal/token.go` 288-290, 310-312 and 323-328; `token.go` 176-179 and 185-199.
- C8, the missing `access_token`: `internal/token.go` 329-331; `token.go` 176-180. The text is exactly `oauth2:
  server response missing access_token` (`internal/token.go` 330).
- C9, the returned token: `internal/token.go` 79-84, 250-255, 291-301, 313-320 and 332-332; `token.go` 157-169 and
  182-182; `oauth2.go` 223-233.

### What was held against the cited lines

Each clause was held against the ranges the list above gives for it: each test, each exit and each message text the
clause states stands in those lines. A clause's text holds no line number: its ranges are its citations, one entry
per range. A single line is cited as the range `N-N` (C2's `internal/token.go` 269-269, C9's `internal/token.go`
332-332 and `token.go` 182-182). C0's two constants of `oauth2.go`, `AuthStyleAutoDetect` at 95 and
`AuthStyleInParams` at 97-99, are cited as the one range 95-99, and line 96 between them is empty. The clauses are
numbered 0 to 9.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from oauth2@v0.37.0/oauth2.go 95-99, 222-234 and 339-341, internal/transport.go 12-28, internal/token.go 64-84, 112-113, 215-256, 259-265, 269-274, 277-320, 323-332 and 335-342 and oauth2@v0.37.0/token.go 157-169, 174-183 and 185-199 of the pinned v0.37.0 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `conf.Exchange(ctx, code)` with no option," | condition, explicit: what the call is handed | oauth2.go 222-234 is the method |
| 1, last part | "which answers the one request with one `*http.Response` and no error." | condition, what an answer is; the request is sent at internal/token.go 259-265 |  |
| 2, first part | "Three things of that response are the case's input, each as the function reads it:" | condition, what an answer is: the kinds this sentence allows the status, the header and the body; that the function reads the three so is shown by internal/token.go 259-265, 269-269 and 277-277 |  |
| 2, last part | "the bytes of the header and of the body are the ones the given definitions `ContentType.header` and `Body.bytes` compute." | definition |  |
| 3 | "A status the client may follow as a redirect, one of 301, 302, 303, 307 and 308, is outside the statement:" | condition, explicit |  |
| 4 | "With that style `RetrieveToken` sends one request and returns `doTokenRoundTrip`'s result," | shown, for a call as sentence 1 has it, whose style is not the one that makes the function try twice and whose form holds no member the function would add to the result | internal/token.go 112-113, 215-256, 335-342, oauth2@v0.37.0/token.go 174-183, 185-199, oauth2.go 95-99, 222-234 |
| 5 | "On the domain the model takes `mime.ParseMediaType`'s result as `mediaType`," | treatment |  |
| 6 | "Clause 1 says which parser is used; clause 2 says which status is a failure;" | treatment |  |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

The file's first block holds, with their bodies and doc comments: `Field` with `Field.name`,
`ContentType` with `ContentType.header`, the byte lists `formType`, `plainType`, `jsonType`, `htmlType` and
`charsetParam`, `mediaType`, `Body` with `joinWith`, `jsonMember`, `queryPair` and `Body.bytes`, `firstValue`,
`lastValue`, `parseQuery`, `parseJson`, `ParsedAs` and `Outcome`. Three of these are the model's own statement of a
standard-library step, exact on the domain, each beside the Not established item it bears on: `mediaType`
(`mime.ParseMediaType`), `parseQuery` (`url.ParseQuery` and `vals.Get`) and `parseJson` (`json.Unmarshal` into
`tokenJSON`). The other standard-library steps a call in the domain reaches give one answer on every such call, and
the clauses state that answer in words: the client's `Do` and the body read, which hand on the case's response and
its body whole; `(http.Header).Get`, which gives the header's text, or the empty text where there is none;
`strconv.Atoi`, which gives 0 for the empty text of an absent `expires_in`; `(url.Values).Get` in `RetrieveToken`,
which gives the empty text for a form with no `refresh_token`; and `fmt.Errorf` and `errors.New`, which build the
texts of clauses 4, 6 and 8. Each is named in the item on the smaller steps, on the client or on the error texts
below. `time.Now` (`internal/token.go` 81 and 300) is reached by no input in the domain.

- The Prop, `Exchanges status ct b : Outcome → Prop`, is an inductive relation with one constructor per exit,
  seven in all; each constructor's doc comment names its clauses and each hypothesis
  carries a comment with its clause number: `queryFailed` (1, 2, 3), `cannotParseResponse` (1, 2, 4), `jsonFailed`
  (1, 2, 5), `cannotParseJson` (1, 2, 6), `refused` (1, 2, 7), `missingAccess` (1, 2, 7, 8), `returned` (1, 2, 7,
  8, 9). The failure status is written `status < 200 ∨ 299 < status` and its negation `200 ≤ status ∧ status ≤ 299`.
- The program, `exchange status ct b : Outcome`, follows the source's control flow: the status test once
  (`failureStatus`, `internal/token.go` 269), the media-type switch (277-279 and 302), on each branch the parse and
  its failure exit by status (281-287, 303-309), and after a parse the steps after the switch, written once as
  `afterParse` and used on both branches, as `internal/token.go` 326-332 stand after the switch and serve both
  branches.
- The entry point, `exchangeRun status ct b : Option Outcome`, is `some (exchange status ct b)`. It takes the
  status as a natural, and the header and the body as this node's own tagged kinds (`ContentType`, `Body`), and
  decodes nothing: it takes no list of naturals for the bytes, which `ContentType.header` and `Body.bytes` compute
  from the kinds.
- The node has no parameter: it asks no outside function. So it has no asked program, no `Asks`, no lookup and no
  table, and CITATION.json leaves `asked`, `asked_sound` and `asked_total` out of `theorems`.
- The definitions of the file that `exchangeRun` reaches through other definitions of the file, in the file's order:
  `formType`, `plainType`, `jsonType`, `htmlType`, `mediaType`, `firstValue`, `lastValue`, `parseQuery`, `parseJson`,
  `failureStatus`, `afterParse` and `exchange`, with the types `Field`, `ContentType`, `Body` and `Outcome`. Of these,
  `firstValue` calls itself on the tail of the list it matches; none of the others calls itself. `lastValue` calls
  `firstValue` on `List.reverse` of its list. `inDomain` reaches `namesDistinct`, `valuesSafe` and, through
  `valuesSafe`, `safeByte`, with `List.contains`, `List.all` and `List.length`: `namesDistinct` calls itself on the
  tail of the list it matches, and `safeByte`, `valuesSafe` and `inDomain` do not call themselves. `ContentType.header`
  reaches `formType`, `plainType`, `jsonType`, `htmlType` and `charsetParam`, with `++`, and calls no list function by
  name; none of these calls itself. `Body.bytes` reaches `joinWith`, `jsonMember`, `queryPair` and, through the last
  two, `Field.name`, with `List.map` and `++`: `joinWith` calls itself on the tail of the list it matches, and
  `Body.bytes`, `jsonMember`, `queryPair` and `Field.name` do not call themselves. None of `inDomain`,
  `ContentType.header` and `Body.bytes` reaches `List.reverse`. The file holds no `partial`, no `termination_by`, no
  `decreasing_by` and no `let rec`.
- The double quote appears only as the natural 34 in `jsonMember`; the file has no character literal.

## Outcomes as the caller of `Exchange` observes them

The map from the library's observed outcome to a constructor, by dynamic type and text, never by a looser match:

- `retrieveError c d u` is exactly an error of dynamic type `*oauth2.RetrieveError` whose `ErrorCode`,
  `ErrorDescription` and `ErrorURI` are `c`, `d` and `u` (clauses 3, 5 and 7).
- `cannotParseResponse` is exactly an error that is no `*oauth2.RetrieveError` (by `errors.As`) and whose text begins
  `oauth2: cannot parse response: ` (clause 4).
- `cannotParseJson` is exactly an error that is no `*oauth2.RetrieveError` (by `errors.As`) and whose text begins
  `oauth2: cannot parse json: ` (clause 6).
- `missingAccess` is exactly an error that is no `*oauth2.RetrieveError` and whose text is
  `oauth2: server response missing access_token` (clause 8).
- `returned a t r` is exactly a non-nil `*oauth2.Token` and a nil error, whose `AccessToken`, `TokenType` and
  `RefreshToken` are `a`, `t` and `r`, with `Expiry.IsZero()` true and `ExpiresIn` zero (clause 9).
- Any other value of the returned pair is a disagreement.

The map from a call to the entry point's arguments: the status is the response's `StatusCode`; the header kind is
the one whose `ContentType.header` is the response's `Content-Type` bytes (`absent` where it has none); the body
kind is the one whose `Body.bytes` is the response's body. The call itself is the one clause 0 fixes: a `Config`
with `Endpoint.AuthStyle` set to `AuthStyleInParams`, one fixed `https` `TokenURL`, fixed `ClientID`, `ClientSecret`
and `RedirectURL`, a fixed `code`, no option, and a context made by `context.WithValue` with the key `HTTPClient` and
an `*http.Client` with no field set but its `Transport`, which answers the one request with the case's status,
header bytes and body bytes.

## The calls this node expects (a reading of the cited lines)

A node with no parameter names the calls it expects from the frames its statement is of. From `doTokenRoundTrip`'s
frame: `ContextClient`, `(*http.Client).Do`, `(*http.Request).WithContext`, `io.LimitReader`, `io.ReadAll`, the
body's `Close`, `(http.Header).Get`, `mime.ParseMediaType`, `url.ParseQuery`, `(url.Values).Get`, `strconv.Atoi`,
`json.Unmarshal`, `(*tokenJSON).expiry`, `fmt.Errorf` and `errors.New`, with `time.Now` reached by no input in the
domain. From `(*Config).Exchange`'s frame: `(url.Values).Set`, where `RedirectURL` is not empty, and
`retrieveToken`. From `retrieveToken`'s: `(*LazyAuthStyleCache).Get`, `internal.RetrieveToken` and, where a `*Token`
is returned, `tokenFromInternal`. From `RetrieveToken`'s: `newTokenRequest`, `doTokenRoundTrip` and, where a
`*Token` came back with an empty `RefreshToken`, `(url.Values).Get`; the calls `newTokenRequest` makes go with the
request, which is outside the statement. The item on the calls, below, says what of this list is not
established. No clock is read in the domain.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

All in namespace `Assure.GoOauth2ExchangeResponse`, with `variable (status : Nat) (ct : ContentType) (b : Body)`.
Every one is closed; there is no open goal.

```lean
theorem exchange_iff (o : Outcome) : exchange status ct b = o ↔ Exchanges status ct b o

theorem exchangeRun_sound (o : Outcome) (h : exchangeRun status ct b = some o) :
    exchange status ct b = o

theorem returned_iff (a t r : List Nat) :
    exchange status ct b = Outcome.returned a t r ↔
    200 ≤ status ∧ status ≤ 299 ∧
    ∃ v, ParsedAs ct b v ∧ v Field.error = [] ∧ v Field.access_token = a ∧ a ≠ [] ∧
      v Field.token_type = t ∧ v Field.refresh_token = r

theorem failing_refused (h : status < 200 ∨ 299 < status) :
    ∃ c d u, exchange status ct b = Outcome.retrieveError c d u

theorem errorField_refused (v : Field → List Nat) (hP : ParsedAs ct b v) (he : v Field.error ≠ []) :
    exchange status ct b =
      Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri)

theorem plainHeader_jsonBody (ms : List (Field × List Nat))
    (hq : mediaType ct = formType ∨ mediaType ct = plainType) (h1 : 200 ≤ status) (h2 : status ≤ 299) :
    exchange status ct (Body.json ms) = Outcome.missingAccess
```

The join `exchange_iff` carries no hypothesis on the input, so the domain has no theorem of its own. Helper lemmas,
each over all its inputs: `failureStatus_true_iff`, `failureStatus_false_iff`, `select_true_iff`, `select_false_iff`,
`exchange_parsed` (after a parse that returned `v`, the program is `afterParse (failureStatus status) v`),
`afterParse_spec`, `exchange_spec` (the program's outcome satisfies `Exchanges`) and `exchange_of_Exchanges` (an
outcome `Exchanges` relates is the program's).

Proof lines that close a side fact about literals by `simp` or `rfl` (line numbers of the Lean file): 247, 283, 287,
299, 321, 325 and 329, where `simp only` uses `Bool.false_eq_true` (`false` is not `true`), in `exchange_parsed` (247),
`exchange_spec` (283, 287, 299) and `exchange_of_Exchanges` (321, 325, 329); 271, where `simp` uses that `true || x` is
`true`, in `afterParse_spec`; 386 and 388, where `rfl` closes `Outcome.retrieveError [] [] [] = Outcome.retrieveError
[] [] []`, in `failing_refused`; and 410, where `simp` uses that the empty list equals itself for the members of `fun _
=> []`, in `plainHeader_jsonBody`. Eight more `simp` calls unfold `afterParse`, an `if` on a Boolean `||`, under their
hypotheses, and use facts of the same kind about `true` and `false` on the way: 255, 260 and 265 in `afterParse_spec`,
334, 335, 339 and 343 in `exchange_of_Exchanges` (334 the fact 271 is listed for), and 400 in `errorField_refused`.
None of these theorems is named in the theorems block of CITATION.json; the join `exchange_iff`, which is named there,
is proved from `exchange_spec` and `exchange_of_Exchanges`, and `exchange_parsed` and `afterParse_spec` are used by
those. No proof line is closed by `decide`. At 387, 389, 391 and 392 of `failing_refused`, `omega` closes a case that
cannot arise: the two hypotheses on `status` contradict each other there.

The names under CITATION.json's `theorems` are `Exchanges`,
`exchange`, `exchange_iff`, `inDomain`, `exchangeRun` and `exchangeRun_sound`; the other named theorems are
`returned_iff`, `failing_refused`, `errorField_refused` and `plainHeader_jsonBody`.

## The domain

`inDomain status b`, with its doc comment: the status lies between 100 and 599 and is
none of 301, 302, 303, 307 and 308; a body's members are named once each (`namesDistinct`), and each value is at
most 256 bytes of ASCII letters, digits, hyphen, full stop, low line and tilde (`valuesSafe`, `safeByte`). It reads
the status and the body only; the header kind is not read, and no value of its seven is excluded. Each conjunct has
its Not established item below: the status's range, the five codes, a name given twice, a value's length, a value's
alphabet. The two input kinds that cannot hold every input the real call accepts (the header's seven kinds, the
body's three) each have an item as a type restriction, and so does a negative status, which the natural-number
status cannot hold.

The domain's bounds: the status at 100 and at 599, and a value of 256 bytes in a JSON body and in a query body (the
malformed body carries no value). The count of a JSON or a query body's members has a bound too, 6: `namesDistinct`
lets each of the six names of `Field` stand once. No other size in the domain has a bound. The thresholds the statement
states inside the bounds: the status between 199 and 200, and between 299 and 300 (clause 2); the `error` member empty
or not (clause 7); the `access_token` member empty or not (clauses 8 and 9).

## Constants and their tool

Each byte list of the file's first block equals what CPython, version line
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, gives from its standard library only (`str.encode` and
`ord`): each `Field.name` from the member name its constructor spells; `formType`,
`plainType`, `jsonType`, `htmlType` and `charsetParam` from the header texts in `ContentType`'s comments,
`charsetParam` being the text from the semicolon to the end; the single bytes as ASCII codes (the double quote 34,
the colon 58, the braces 123 and 125, the comma 44, the ampersand 38, the equals sign 61, the percent sign 37, the
letter z 122, and in `safeByte` the digits 48 to 57, the capitals 65 to 90, the small letters 97 to 122, the hyphen
45, the full stop 46, the low line 95 and the tilde 126). No table was transcribed by hand from a data file. The
file holds no `example`.

## Not established

- Not established: The media type: that `mime.ParseMediaType` at the run's toolchain returns, its error ignored, the empty text for an absent header and the type with its parameter removed for the six texts, as `mediaType` states; the model states this step itself and cites no standard-library line. Work that would establish it: A cited reading of the toolchain's `mime` package source for these texts, or a model of the function.
- Not established: The query parse: that `url.ParseQuery` at the run's toolchain returns an error on `%zz`, returns a body of query kind as its pairs, and returns a JSON body of the domain as one key with an empty value, and that `vals.Get` gives the first value of a name and the empty text for an absent one, as `parseQuery` states. Work that would establish it: A cited reading of the toolchain's `net/url` source for these bodies, or a model of the parse.
- Not established: The JSON parse: that `json.Unmarshal` into `tokenJSON` at the run's toolchain fails on a body of query kind and on `%zz`, and on a JSON body of the domain sets each named string member exactly, a later member over an earlier one, leaving the others empty and `ExpiresIn` zero, as `parseJson` states and clause 9 says of `ExpiresIn`; and that the second `json.Unmarshal` at `internal/token.go` line 321, into the token's raw map, whose error is ignored, changes no outcome. Work that would establish it: A cited reading of the toolchain's `encoding/json` source, or a model of its decoding into a struct.
- Not established: The client: that `(*http.Client).Do` at the run's toolchain, on a client with no field set but a `Transport` that answers with a response and no error, hands that response back unchanged for every status in the domain, 1xx included, and that a status it would follow as a redirect is outside the domain; a client with another field set (`CheckRedirect`, `Jar` or `Timeout`) is outside the statement. Work that would establish it: A cited reading of the toolchain's `net/http` client source.
- Not established: The smaller standard-library steps a call in the domain reaches and no given definition states: that the read of the body at `internal/token.go` line 263, `io.ReadAll` over `io.LimitReader`, returns a body below the limit whole; that `(http.Header).Get` at line 277 returns the header's text, and the empty text where the response has none; that `strconv.Atoi` at line 298 returns 0 for the empty text of an absent `expires_in`, so that `Expiry` stays the zero time on the query path; that `(url.Values).Get` at line 253, on the request's form, returns the empty text for a form with no `refresh_token`; and that the text `fmt.Errorf` builds at lines 286 and 308, for clauses 4 and 6, begins with its format's fixed text and the text of `errors.New` at line 330, for clause 8, is its argument. Work that would establish it: A cited reading of the toolchain's `io`, `net/http`, `strconv`, `net/url`, `fmt` and `errors` sources for these calls.
- Not established: A `Content-Type` header other than the six texts and absence: the model's input holds one of seven kinds (a type restriction of the Lean input), and what `mime.ParseMediaType` gives for other texts (other parameters, other case, malformed text) is not stated. The domain does not read the header kind: no value of its seven is excluded, and each is a case class. Work that would establish it: An input kind for the header's bytes, with a model of the media type parse.
- Not established: A body of another form: bytes not of the three kinds, a member or pair with another name (`expires_in`, `scope`, `id_token` among them), a JSON value that is not a string, an escape or a byte outside the domain's alphabet in a value: the model's input holds three kinds (a type restriction of the Lean input). Work that would establish it: An input kind for the body's bytes, with models of the two parses; for `expires_in` and `Expiry`, a model of their decoding at `internal/token.go` 79-106 (`(*tokenJSON).expiry` and `(*expirationTime).UnmarshalJSON`) and 297-301 (the query path) with the clock's reading as a parameter.
- Not established: A status below 100 or above 599 (the domain's status range): the theorems hold for every natural number, and the bound is where agreement with the library is claimed; it takes in every code of HTTP's five classes, 1xx to 5xx. A negative status, which Go's `int` can hold, is outside the Lean input type. Work that would establish it: A run and a kernel replay with statuses outside the range.
- Not established: A status of 301, 302, 303, 307 or 308 (the domain's five codes): the theorems hold for these too, and clause 0 leaves them outside the statement; they are the codes the client may follow as a redirect, after which the response the function tests may not be the case's. Work that would establish it: A cited reading of the client's redirect rule and cases.
- Not established: A body that names a member or a pair twice (the domain's distinct-names conjunct): `parseJson` keeps the last and `parseQuery` the first, and the domain leaves both out. Work that would establish it: Cases with repeated names, with the standard-library readings above.
- Not established: A value longer than 256 bytes (the domain's length conjunct): the theorems hold for a value of every length, and the bound is where agreement with the library is claimed; it keeps every body below the 1<<20 bytes `internal/token.go` line 263 reads (the body read). Work that would establish it: A run and a kernel replay with longer values.
- Not established: A value holding a byte other than an ASCII letter or digit, a hyphen, a full stop, a low line or a tilde (the domain's alphabet conjunct): the alphabet keeps every value the same text in both parses, with no escape of either. Work that would establish it: An input kind for a value's bytes with the two parses' escapes, and cases.
- Not established: A body of 1<<20 bytes or more, which `internal/token.go` line 263 (the body read) cuts to its first 1<<20 bytes: no body in the domain comes near it. Work that would establish it: A body kind of a stated length beyond the limit, and cases.
- Not established: The two exits before the decision: an error from the client's `Do` at `internal/token.go` 259-262, which the function hands back unchanged, and an error reading the body at 263-267: the domain's client always answers and its body is read whole, and no outcome of this node names them. Work that would establish it: An outcome that names the call and carries its arguments, observed by a recorder at the call, so that a wrong argument is a disagreement.
- Not established: The exit before any request: an error from `newTokenRequest`, which `RetrieveToken` hands back unchanged at `internal/token.go` 225-228 when `http.NewRequest` refuses the `TokenURL`; clause 0's URL is one fixed `https` URL that it takes, and no outcome of this node names that exit. Work that would establish it: An input for the URL with a cited reading of `http.NewRequest`'s refusals, and an outcome for the error.
- Not established: Every other configuration of the call: `Endpoint.AuthStyle` left at `AuthStyleAutoDetect`, under which, with no style in the cache, a first request whose round trip returns any error is sent a second time in the other style, and the style of a round trip that returned no error is written to the cache (`internal/token.go` 216-224, 230-249), or set to `AuthStyleInHeader`; any option, `VerifierOption` and a `SetAuthURLParam` of `refresh_token` among them; a context with no client, under which `http.DefaultClient` is used. Work that would establish it: A model of `RetrieveToken`'s two attempts and of the request form, each its own unit.
- Not established: The request the library sends: its method, URL, header and form, `ClientID` and `ClientSecret` included: the statement says only that one request is sent and what is made of its answer. Work that would establish it: A model of `Exchange`'s form and of `newTokenRequest` at `internal/token.go` 186-205 with `cloneURLValues` at 207-213.
- Not established: What the caller sees beyond the outcome: the `*Token`'s extra members as `Extra` returns them, the `*RetrieveError`'s `Response` and `Body` fields, and the text its `Error` method builds. Work that would establish it: Outcomes that carry them, and cases.
- Not established: The text of the errors of clauses 4 and 6 after their fixed beginning, which is the standard library's own error text, and the dynamic type of the errors of clauses 4, 6 and 8, which `fmt.Errorf` and `errors.New` build: the model says the text's beginning and that the error is no `*RetrieveError`. Work that would establish it: The standard library's error texts as data, cited, and the type as the run records it.
- Not established: Which of clauses 3, 5 and 7 returned a `*RetrieveError` with three empty fields: the caller sees the same value from each, so one outcome stands for the three, and agreement on it is agreement with the library's public return, not with the exit inside. Work that would establish it: A recorder of the exit inside, under an instrumented build.
- Not established: The calls the cited functions make: the run cannot record, from a built Go program, the names of the functions called from the frames of `Exchange`, `retrieveToken`, `RetrieveToken` and `doTokenRoundTrip`, so the list this node expects rests on a reading of the cited lines alone. Work that would establish it: A build with coverage or tracing that records, per case, the blocks run and the calls made from each of the four frames.
- Not established: The toolchain: the statement is of this release's text under the run's Go toolchain; under another toolchain the standard-library steps may differ. Work that would establish it: The run repeated on that toolchain.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
