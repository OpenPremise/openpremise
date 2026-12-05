# M-MSAL-NODE-BY-CODE: a Lean model of msal-node's checks on a code exchange, from the call to the state parse

File: `grammar/MsalNodeByCode.lean` (module `grammar.MsalNodeByCode`, namespace `Assure.MsalNodeByCode`, no
imports: core only). Library and release: `CITATION.json` (npm `@azure/msal-node` 5.6.0, the registry tarball; every
citation is of the member `package/lib/msal-node.cjs`, sha256
`92c8295ac06acd7368e2d1950eeb8c431010982381048d4f11543514ffd42711`, 13495 lines, the package's `main`, which carries
the msal-common 16.13.0 code the method calls). Proposed row: `ROWS.json`.

Surface: what a call of `ConfidentialClientApplication.acquireTokenByCode(request, authCodePayLoad)` rejects with
where it ends at or before the state parse, and the payload it hands on to the steps that build the cache record and
the result where it does not. `ConfidentialClientApplication` (class line 11632, body 11632-11855) defines a
constructor and the methods `SetAppTokenProvider`, `acquireTokenByClientCredential`, `acquireTokenOnBehalfOf` and
`acquireTokenByUserFederatedIdentityCredential` and nothing else, so the call runs `ClientApplication.acquireTokenByCode`
(10060-10098).

## The statement

The clause texts are those of `CITATION.json`; the line ranges below are each clause's citations in
`package/lib/msal-node.cjs` at 5.6.0.

0. The statement speaks of a call acquireTokenByCode(request, authCodePayLoad) on a ConfidentialClientApplication that its constructor returned, a new one for each call, from one fixed configuration of this kind: a clientId, a clientSecret and no other credential, an authority with knownAuthorities, authorityMetadata and cloudDiscoveryMetadata supplied so that no discovery request is made, a system.networkClient of the caller's own, and no cache plugin; that class defines no method of the name, so the call runs ClientApplication.acquireTokenByCode. The application's own members are those its constructors' lines set, none under the name of a method the cited lines call on it, and its prototype chain is ConfidentialClientApplication.prototype, ClientApplication.prototype and Object.prototype. request is an object whose own members are data members and are exactly these: scopes and redirectUri, which are fixed values, and any of code, state and nonce, each a string where it is there; its code holds no lone surrogate. authCodePayLoad is undefined or an object whose own members are data members, whose state and nonce are each absent or a string, and which has no member cloud_instance_host_name. The response and its body are objects whose own members are data members. None of these objects is a proxy, the prototype of each is Object.prototype, and request and the response body can each take a new member: the cited lines assign authenticationScheme to request and key_id to the response body. A string, here and in every clause, is a primitive string and no String object. The configured network client's sendPostRequestAsync answers with a response of status 200 whose body members error, error_description, suberror and id_token are each absent or a string, its other members being fixed values. A string is a sequence of UTF-16 code units; a lone surrogate is a code unit from 55296 to 56319 that is not followed at once by one from 56320 to 57343, or a code unit from 56320 to 57343 that does not follow at once one from 55296 to 56319; and a member counts as true exactly when it is a string that is not empty. From the start of the call to the settling of the promise it returns, the application, request and authCodePayLoad are as this clause says, and so are the response and its body from the moment the network client answers with them, each but for the member the cited lines assign to it; in that time Object.prototype has no member beyond those the platform gave it; and code that runs in that time and changes one of these objects, the network client's own code included, is left out, whatever it changes. From the loading of the module to that settling, each name the cited lines read from the module is bound as the module's own lines bind it and each built-in name those lines read as the platform binds it, and the classes and functions so bound are as those lines and the platform made them, but extractTokenClaims and parseRequestState, whose answers are taken as given. In that same time the language's own methods that the cited lines of extractTokenClaims, of getJWSPayload and of parseRequestState call on the id_token text, on the state, on the pattern and on the arrays those calls return, and JSON.parse, are as the platform made them, and every read they make of such a value, of the constructor such an array gives them, or of the "|" the cited lines hand them, gives what the platform gives for a primitive string, for that pattern, for such an array or for that constructor. It is taken as given, and no clause shows, that under that configuration initializeBaseRequest, createAuthority, buildOauthClientConfiguration and the request to the network client return for such a request; the request the method hands on has the caller's code, state and nonce. Two answers are taken as given, each of a call that handleServerTokenResponse makes at most once in a call of the method. The first is what the call extractTokenClaims(serverTokenResponse.id_token || "", this.cryptoObj.base64Decode, request.correlationId) gives for the id_token text: it raises; it returns null; or it returns a value on which the read of nonce does not raise and gives undefined, a string or another value. The second is whether the call parseRequestState(this.cryptoObj.base64Decode, authCodePayload.state, request.correlationId) returns or raises. The statement follows a call that gets past the state parse only to the call this.generateCacheRecord(...) in handleServerTokenResponse, whose seventh argument is the payload handed on. For an input of the domain nothing between the state parse and that call can end the call (serializeAttributeTokens returns undefined for an absent argument, and the other steps between make no call), so the outcome read at that call is the outcome of the surface as clause 9 states it. What the steps after the state parse return or raise from that call on, and so whether such a call resolves or rejects, is outside the statement. The method is async, so each exception named below rejects the promise it returns, and the method's own handler passes on the very exception it caught; ClientAuthError, InteractionRequiredAuthError and ServerError are subclasses of AuthError, whose errorCode is the code the exception was built with. Clauses 1 to 9 stand in the order the call runs them, and each of clauses 2 to 9 speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (11632-11855, 10060-10062, 10078-10098, 10319-10339, 6200-6207, 2163-2169, 480-493, 510-519, 6020-6030, 6066-6074, 6180-6181, 6193-6194, 6197-6198, 654-665, 690-707, 6083-6107.)

1. When request.state counts as true and authCodePayLoad is given, validateState compares request.state with authCodePayLoad.state || "" by !==, and when they differ the call rejects with a ClientAuthError whose errorCode is "state_mismatch"; when either is absent or request.state is empty, no state comparison is made. (10063-10065, 10242-10249, 535-535.)

2. The payload the method hands on is authCodePayLoad with its state replaced by "" where clause 1's comparison ran, and then, when request.nonce counts as true, that payload, or an object with no state where none was given, with its code replaced by request.code and its nonce by request.nonce; otherwise it is the payload as it stood, which may be absent. (10066-10077.)

3. When request.code does not count as true, the call rejects with a ClientAuthError whose errorCode is "request_cannot_be_made", before the network client is called. (10089-10089, 6805-6808, 540-540.)

4. Otherwise, when the response body's error, error_description or suberror counts as true, the call rejects with an InteractionRequiredAuthError or a ServerError, the two branches that read the third argument of validateTokenResponse being skipped because acquireToken passes it two arguments. (6810-6814, 6819-6819, 6136-6171.)

5. Otherwise, acquireToken runs handleServerTokenResponse through the function invokeAsync returns, which calls it with the arguments it was given and, where it rejects, writes log lines, ends a measurement and throws again the exception it caught, and in that call, when the body's id_token counts as true, its claims are what extractTokenClaims returns for it, and where that raises the call rejects with a ClientAuthError whose errorCode is "token_parsing_error". (6820-6820, 1686-1716, 6177-6181, 654-665, 690-707, 528-528.)

6. In that same call of clause 5, when those claims are null and the payload handed on has a nonce that counts as true, reading idTokenClaims.nonce rejects the call with a TypeError. (6183-6184.)

7. In that same call of clause 5, when the claims are not null and the payload handed on has a nonce that counts as true, the call rejects with a ClientAuthError whose errorCode is "nonce_mismatch" unless the claims' nonce member is a string equal to that nonce; with no such nonce, or with no id_token that counts as true, no nonce comparison is made and the claims' nonce is not read. (6180-6188, 537-537.)

8. Otherwise, in that same call of clause 5, after generateHomeAccountId, which catches what its decode raises and raises nothing, when the payload handed on has a state that counts as true, parseRequestState decodes the text before its first "|" and parses the result as JSON, and the call rejects with a ClientAuthError whose errorCode is "invalid_state" when either raises. (6190-6190, 972-989, 6193-6195, 6083-6107, 231-231, 534-534.)

9. Otherwise the call goes on past the state parse, and the steps after it pass as authCodePayload, the seventh argument of the call this.generateCacheRecord(...) in handleServerTokenResponse, the payload clause 2 hands on, which acquireTokenByCode passes to acquireToken and acquireToken passes to handleServerTokenResponse through the function invokeAsync returns, which calls it with the arguments it was given. (10089-10089, 6805-6805, 6820-6820, 1686-1716, 6177-6177, 6197-6207.)


### What was held against the cited lines

Each clause was held against the lines of its own ranges above, in `package/lib/msal-node.cjs` at 5.6.0, and no
clause's text holds a line number. Clause 0: the class body of `ConfidentialClientApplication` (11632-11855);
`ClientApplication.acquireTokenByCode`, its head (10060-10062) and the request it builds, its forward and its handler
(10078-10098); `initializeBaseRequest` (10319-10339); the steps from the call `serializeAttributeTokens(request.attributeTokens)`
to the call `this.generateCacheRecord(...)` in `handleServerTokenResponse` (6200-6207) and `serializeAttributeTokens`
(2163-2169); the classes `AuthError` (480-493), `ClientAuthError` with `createClientAuthError` (510-519),
`InteractionRequiredAuthError` (6020-6030) and `ServerError` (6066-6074); the test of the `id_token` and the call
`extractTokenClaims(...)` (6180-6181), the test of the state handed on and the call `parseRequestState(...)`
(6193-6194), and the assignment of `key_id` on the response body (6197-6198). The assignment of
`authenticationScheme` on the request is at lines 10328-10329, inside the range of `initializeBaseRequest`. The three
functions whose calls of the language's methods clause 0 holds: `extractTokenClaims` (654-665), `getJWSPayload`
(690-707: the pattern and its `exec`, which stands outside the `try` of line 657) and `parseRequestState` (6083-6107:
the `split` of the state, the reads of the array it returns and that array's `slice` and `join`, the decoder's call and
`JSON.parse`, all inside the `try`). Clause 1: the state test of
`acquireTokenByCode` (10063-10065), `validateState` (10242-10249) and the code `stateMismatch` (535). Clause 2: the
state cleared and the nonce copied (10066-10077). Clause 3: the forward to `acquireToken` (10089), the head and the
code test of `AuthorizationCodeClient.acquireToken` (6805-6808) and the code `requestCannotBeMade` (540). Clause 4:
the cloud host test, the clock read and the request (6810-6814), the error test (6819) and
`ResponseHandler.validateTokenResponse` (6136-6171). Clause 5: the response handling of `acquireToken` (6820),
`invokeAsync` (1686-1716), the head of `handleServerTokenResponse` and its claims extraction (6177-6181),
`extractTokenClaims` (654-665), `getJWSPayload` (690-707) and the code `tokenParsingError` (528). Clause 6: the read
of `idTokenClaims.nonce` (6183-6184). Clause 7: the claims and the nonce comparison (6180-6188) and the code
`nonceMismatch` (537). Clause 8: the call of `generateHomeAccountId` (6190) and its body (972-989), the state parse
(6193-6195), `parseRequestState` (6083-6107), `RESOURCE_DELIM` (231) and the code `invalidState` (534). Clause 9: the
forward (10089), the head of `acquireToken` (6805) and its response handling (6820), `invokeAsync` (1686-1716), the
head of `handleServerTokenResponse` (6177) and the steps after the state parse up to the call
`this.generateCacheRecord(...)` (6197-6207).

Further readings of the cited lines: `validateState`'s first refusal (10243-10245) cannot be reached from
line 10065, which passes a `request.state` that counts as true; `parseRequestState`'s refusals at 6085 and 6088
cannot be reached from line 6194, which passes the crypto object's decoder and a state that counts as true;
`getJWSPayload`'s refusal at 692 needs a text that does not count as true, which line 6180 does not pass;
`generateHomeAccountId` (972-989) wraps its decode in a `try` with an empty handler and reads `idTokenClaims?.sub`,
so it raises nothing for claims that are `null`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from lib/msal-node.cjs 231-231, 480-493, 510-519, 528-528, 534-535, 537-537, 540-540, 654-665, 690-707, 972-989, 1686-1716, 2163-2169, 6020-6030, 6066-6074, 6083-6107, 6136-6171, 6177-6188, 6190-6190, 6193-6195, 6197-6207, 6805-6808, 6810-6814, 6819-6820, 10060-10098, 10242-10249, 10319-10339 and 11632-11680 of the pinned 5.6.0 archive, comment-only and blank lines apart; of the class body's lines after those, to its last, the method heads, by a program's listing.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call acquireTokenByCode(request, authCodePayLoad) on a ConfidentialClientApplication that its constructor returned," | condition, explicit: what the call is handed, the application and the configuration it was made from | msal-node.cjs 11632-11855 is the class; 10060-10062 opens the method |
| 1, last part | "that class defines no method of the name, so the call runs ClientApplication.acquireTokenByCode." | shown, for an application as sentence 2 has it; the class's body is the first range and the method's head the second | msal-node.cjs 11632-11855, 10060-10062 |
| 2, first part | "The application's own members are those its constructors' lines set, none under the name of a method the cited lines call on it," | condition, the process: what the application's own members and its prototype chain are at the call |  |
| 2, second part | "request is an object whose own members are data members and are exactly these:" | condition, what the call is handed |  |
| 2, last part | "authCodePayLoad is undefined or an object whose own members are data members," | condition, what the call is handed |  |
| 3 | "The response and its body are objects whose own members are data members." | condition, what an answer is |  |
| 4, first part | "None of these objects is a proxy, the prototype of each is Object.prototype," | condition, what the call is handed, and what an answer is |  |
| 4, last part | "the cited lines assign authenticationScheme to request and key_id to the response body." | shown | msal-node.cjs 10319-10339, 6197-6198 |
| 5 | "A string, here and in every clause, is a primitive string and no String object." | definition |  |
| 6 | "The configured network client's sendPostRequestAsync answers with a response of status 200" | condition, what an answer is |  |
| 7 | "A string is a sequence of UTF-16 code units; a lone surrogate is a code unit from 55296 to 56319" | definition, the last part is of a member this clause allows to be absent or a string; the truth test itself is the runtime's own |  |
| 8 | "From the start of the call to the settling of the promise it returns, the application, request and authCodePayLoad are as this clause says," | condition, the process, explicit in what it leaves out |  |
| 9 | "From the loading of the module to that settling, each name the cited lines read from the module is bound as the module's own lines bind it" | condition, the process; that the answers of the two functions it names last are taken as given is a treatment |  |
| 10 | "In that same time the language's own methods that the cited lines of extractTokenClaims, of getJWSPayload and of parseRequestState call" | condition, the runtime's own, and the process |  |
| 11, first part | "It is taken as given, and no clause shows, that under that configuration initializeBaseRequest, createAuthority, buildOauthClientConfiguration and the request to the network client return for such a request;" | treatment |  |
| 11, last part | "the request the method hands on has the caller's code, state and nonce." | shown | msal-node.cjs 10078-10098, 10319-10339 |
| 12 | "Two answers are taken as given, each of a call that handleServerTokenResponse makes at most once in a call of the method." | treatment, that the lines make each of the two calls at most once is shown by msal-node.cjs 6180-6181 and 6193-6194 |  |
| 13 | "The first is what the call extractTokenClaims(serverTokenResponse.id_token \|\| "", this.cryptoObj.base64Decode, request.correlationId) gives for the id_token text:" | condition, what an answer is: the kinds this sentence allows the first answer; the call is at msal-node.cjs 6180-6181 and the read of nonce at 6183-6184 |  |
| 14 | "The second is whether the call parseRequestState(this.cryptoObj.base64Decode, authCodePayload.state, request.correlationId) returns or raises." | definition, the call is at msal-node.cjs 6193-6194 |  |
| 15 | "The statement follows a call that gets past the state parse only to the call this.generateCacheRecord(...) in handleServerTokenResponse," | treatment, that the call's seventh argument is the payload handed on is shown by msal-node.cjs 6200-6207 |  |
| 16 | "For an input of the domain nothing between the state parse and that call can end the call" | shown, for an input of the domain, whose request has no member that the lines between read | msal-node.cjs 6197-6207, 2163-2169 |
| 17 | "What the steps after the state parse return or raise from that call on," | treatment |  |
| 18, first part | "The method is async, so each exception named below rejects the promise it returns," | shown, that the method is declared async; that a throw in such a function rejects its promise is the runtime's own | msal-node.cjs 10060-10062 |
| 18, second part | "and the method's own handler passes on the very exception it caught;" | shown, the handler's last step is the throw of what it caught; that its one call before that step returns is a condition, what an answer is | msal-node.cjs 10078-10098 |
| 18, last part | "ClientAuthError, InteractionRequiredAuthError and ServerError are subclasses of AuthError, whose errorCode is the code the exception was built with." | shown | msal-node.cjs 480-493, 510-519, 6020-6030, 6066-6074 |
| 19 | "Clauses 1 to 9 stand in the order the call runs them," | treatment |  |
| 20 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types. A string is `List Nat`, its UTF-16 code units; a member that is absent or a string is `Option (List Nat)`.
  `Request` has `code`, `state`, `nonce`; `Payload` has `state`, `nonce` (no field for the `code` that line 10074
  sets: no cited line reads it); `Body` has `error`, `errorDescription` (the member `error_description`), `suberror`
  and `idJwt` (the member `id_token`). `truthy`, `orEmpty` and `libPart` are clauses 0, 1 and 8 as functions.
- The Prop, `ByCode P r p b : Outcome → Prop`, is an inductive relation with one constructor per outcome, each
  carrying its own test and the passing of every earlier one. Clause 2 is stated by `nonceOn` and `stateOn` (the
  nonce and the state handed on) and `PayloadOn` (absent exactly where no payload is given and the request's nonce
  does not count as true, else `some` of those two members); clause 1 by `StateRefused`, clause 4 by `ServerErr`,
  and the passing of clauses 5 to 7 by `ClaimsPass`.
- The program, `byCode`, follows lines 10063-10089, 6806-6820, 6138-6169 and 6180-6195 in their order: `stateOk`
  (10063-10065 with 10246), `handed` = `copyNonce` after `clearState` (10066-10077, record updates, the empty payload
  standing for the spread of an absent one), the code test, `errTest` (6138-6140), `claimsOf` on the extraction's
  answer (6180-6188), `stateOf` on the decode's answer (6193-6195), then `pastStateParse` of the payload it built. It
  reads `P.claims` only on a true `idJwt` and `P.libState` only on a true state handed on. It does not call
  `nonceOn`, `stateOn` or `PayloadOn`; the lemmas `pNonce_handed`, `pState_handed` and `payloadOn_handed` show that
  the payload it builds carries the same two members and is absent exactly where the Prop says.
- `byCodeAsked` is the same control flow over `Asks`; a refusal of clauses 1, 3 and 4 asks nothing, so the entry
  point gives `some` of it on empty tables. `byCodeRun` is `byCodeAsked` on the two tables read by `ask`.
- The entry point's signature: `byCodeRun` takes the file's `Request`, `Payload` and `Body` and the answers in the
  file's `IdClaims` and in `Bool`, and decodes nothing. This differs from a list of plain data only in that these
  structures and the file's own small inductive `IdClaims` stand in place of tuples; each field is plain data
  (`Option (List Nat)`).
- The steps after the state parse are no parameter, so the entry point takes no answer for them: clause 9's outcome
  carries the `state` and `nonce` members of `authCodePayload`, the seventh argument of the call
  `this.generateCacheRecord(...)` at line 6207, or `none` where that argument is `undefined`.
- The definitions the entry point `byCodeRun` reaches through other definitions of the file, in the file's order:
  `truthy`, `orEmpty`, `libPart`, `stateOk`, `clearState`, `copyNonce`, `handed`, `pNonce`, `pState`, `claimsOf`,
  `stateOf`, `errTest`, `byCodeAsked` and `ask`, with the types `NonceClaim`, `IdClaims`, `Request`, `Payload`, `Body`,
  `Asks` and `Outcome`. Of these `ask` calls itself on the tail of the list it matches, and no other calls itself.
  `paired`, which calls itself on the tail of the list it matches, is reached by `inDomain` through `codeOk` and not
  by the entry point. The file holds `partial` 0 times, `termination_by` 0 times, `decreasing_by` 0 times and
  `let rec` 0 times.

## Parameters

- `Params.claims`: the claims extraction of an `id_token` text, `extractTokenClaims` (654-665) with `getJWSPayload`
  (690-707), its decoder and `JSON.parse`. Asked at most once, only where the text counts as true and no earlier
  clause ended the call. The decoder is `EncodingUtils.base64Decode` at lines 8693-8695, which
  `CryptoProvider.base64Decode` at lines 8822-8824 forwards to; no clause cites those lines.
- `Params.libState`: the library-state decode of the text before the first "|", `true` where the decode and the
  JSON parse at lines 6097-6098 returned. Asked at most once, only where the state handed on counts as true and no
  earlier clause ended the call. The same decoder (8693-8695, forwarded by 8822-8824).
- By a program over each theorem's binders, with the comments removed: five of the twenty theorems take a hypothesis whose statement names `P`, `Q` or a table read for a parameter: `byCode_unique` (`h : ByCode P r p b o`, `h' : ByCode P r p b o'`); `byCodeAsked_sound` (`h : byCodeAsked Q r p b = some o`, `hA : Agrees Q P`); `byCodeRun_sound` (`h : byCodeRun r p b claims libState = some o`, `hC : Covers claims libState P`); `nonceMismatch_needs_expected` (`h : byCode P r p b = Outcome.nonceMismatch`); `pastStateParse_nonce` (`h : byCode P r p b = Outcome.pastStateParse q`). Of these, `hA : Agrees Q P` and `hC : Covers claims libState P` are hypotheses on the parameters themselves; each of the others is on what the Prop, the function, the asked program or the entry point gives under them. The other fifteen take no hypothesis that names them.

## Map from the library's observed outcome to a constructor (by exact class and errorCode, never by subclass)

- `stateMismatch`: exactly `ClientAuthError` with `errorCode` "state_mismatch".
- `codeMissing`: exactly `ClientAuthError` with `errorCode` "request_cannot_be_made".
- `serverRefused`: exactly `InteractionRequiredAuthError`, built and thrown at line 6167, or exactly `ServerError`,
  built at line 6145 and thrown at line 6169.
- `claimsRefused`: exactly `ClientAuthError` with `errorCode` "token_parsing_error" (thrown at 697 or 663).
- `claimsNull`: exactly `TypeError`, raised at line 6184.
- `nonceMismatch`: exactly `ClientAuthError` with `errorCode` "nonce_mismatch".
- `invalidState`: exactly `ClientAuthError` with `errorCode` "invalid_state".
- `pastStateParse`: the call reached the call `this.generateCacheRecord(...)` at line 6207, whatever it then
  resolves with or rejects with: `none` where its seventh argument `authCodePayload` is `undefined`, and otherwise
  `some` of the payload built from that argument's `state` and `nonce` members by the map below.

## Map from a call to the entry point's arguments

A member that is absent is `none`; a string is `some` of its UTF-16 code units in order; the payload absent is
`none`. The claims table's row for an `id_token` text t: `refused` where the call rejected with "token_parsing_error"
raised in `getJWSPayload` or `extractTokenClaims` under the call at line 6181; `null` where the call of
`JSON.parse` at line 660 under line 6181 returned `null`; otherwise `parsed` with the kind of the returned value's
`nonce` member: a claims value that is a JSON string, a number, a boolean or an array is `parsed absent`, and an
object's `nonce` member is `str` for a string, `other` for any other JSON kind, `absent` where it has none. The
library-state row for the text before the first "|" is `false` where the call rejected with "invalid_state" from
`parseRequestState`, and `true` where the call of `JSON.parse` at line 6098 returned.

The clock: the cited lines read it once, at line 6813, and only the steps after the state parse use that reading;
the model takes no reading of it.

## Constants and examples

The Lean file holds no example and no constant taken from the package beyond the code unit 124 of `RESOURCE_DELIM`
(line 231) and the bounds of the domain. It holds no table transcribed from a data file.

## Theorems

Every theorem below is closed in the Lean file. The join carries no hypothesis on the input, so the domain has no
theorem of its own. Helper lemmas (not acceptance
names): `truthy_some`, `stateOk_false_iff`, `pNonce_handed`, `pState_handed`, `payloadOn_handed`, `payloadOn_unique`,
`errTest_iff`, `byCode_sat`, `byCode_unique`, `ask_mem`.

- Proof lines that close a fact between literals.
  The rule: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or
  one part of a term in angle brackets, in which no variable stands. A line whose goal or hypothesis holds a variable
  is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a hypothesis is
  read by that hypothesis.
  The lines by that rule, 12 lines in 7 theorems, each with what it closes, by a reading of the proof and by no run
  (line numbers are those of `grammar/MsalNodeByCode.lean`):
  - line 232, in `truthy_some`: `simp [truthy] at h` closes the hypothesis `truthy none = true`;
  - line 272, in `payloadOn_handed`: the `rfl` of `⟨Or.inr rfl, ?_⟩` closes `true = true`, the request's nonce test
    once `cases hn` has set it to `true`;
  - lines 288 and 291, in `payloadOn_unique`: `cases f1` and `cases e1` each close a hypothesis `false = true`;
  - line 365, in `byCode_unique`: `rfl` closes the seven goals, of the 64 that line 364 opens, that set one of the
    outcomes `stateMismatch`, `codeMissing`, `serverRefused`, `claimsRefused`, `claimsNull`, `nonceMismatch` and
    `invalidState` equal to itself; it is tried on the other goals and closes none of them;
  - lines 568, 571 and 574, in `no_claims_exit_without_jwt`: `cases h5` closes the hypothesis `false = true`;
  - line 588, in `pastStateParse_nonce`: `cases h5` closes the hypothesis `true = false`; lines 589 and 590, in the
    same theorem: `cases hf` closes the hypothesis `true = false`;
  - line 603, in `nonce_ignored_without_expected`: `rfl` closes the goal that `truthy` of the `nonce` member read
    from no payload is `false`.
  None of these seven theorems is named in the theorems block of `CITATION.json`. What each proof names, by a
  program over the proofs with their comments removed: the proof of `truthy_some` names no theorem of the file; the
  proof of `stateOk_false_iff` names `truthy_some`; the proofs of `pNonce_handed` and `pState_handed` name no theorem
  of the file; the proof of `payloadOn_handed` names `pNonce_handed` and `pState_handed`; the proofs of
  `payloadOn_unique` and `errTest_iff` name no theorem of the file; the proof of `byCode_sat` names
  `stateOk_false_iff`, `pNonce_handed`, `pState_handed`, `payloadOn_handed` and `errTest_iff`; the proof of
  `byCode_unique` names `payloadOn_unique`; the proof of `byCode_iff` names `byCode_sat` and `byCode_unique`; the
  proofs of `byCodeAsked_sound`, `byCodeAsked_total` and `ask_mem` name no theorem of the file; the proof of
  `byCodeRun_sound` names `byCodeAsked_sound` and `ask_mem`; the proof of `stateMismatch_iff` names `byCode_iff`; the
  proof of `no_payload_no_stateMismatch` names `stateMismatch_iff`; the proofs of `nonceMismatch_needs_expected`,
  `no_claims_exit_without_jwt` and `pastStateParse_nonce` name `byCode_iff`; the proof of
  `nonce_ignored_without_expected` names `pNonce_handed`. So, of the theorems the block names, `byCode_iff` rests on
  listed lines: of `byCode_unique`, by name; of `payloadOn_unique`, through `byCode_unique`; of `payloadOn_handed`,
  through `byCode_sat`; and of `truthy_some`, through `byCode_sat` and `stateOk_false_iff`. `byCodeAsked_sound`,
  `byCodeAsked_total` and `byCodeRun_sound` rest on none of the listed lines.
  Beside the list, a goal or a hypothesis in which no variable stands, closed by something outside the five and by
  no hypothesis that names a variable: none found. The `simp_all [ClaimsPass]` of lines 366 and 369, in
  `byCode_unique`, closes the goals of line 364 that set two different outcomes among the seven above equal. No
  variable stands in such a goal, but `simp_all` reads the hypotheses of the context, which name variables, and a
  step that reads hypotheses it does not name is read by them: neither line is listed and neither stands beside the
  list. By a reading of the proof and by no run, which of the two lines closes each such goal is not said here. The
  other goals of line 364 name a variable (an outcome `pastStateParse` with its payload). A statement whose only
  names are bound by its own quantifier holds no variable and would be listed: none found.
  The lines not listed, by class: `rfl` closing a goal that holds a variable: lines 233, 250, 258, 262, 279 and 482
  (lines 258, 262 and 279 close every goal their `cases` chain opens, and each of those goals names a variable); a
  term `rfl` proving that a term which names a variable is itself: lines 246, 559 and 604; `cases` closing a
  hypothesis that names a variable, or substituting by it: lines 252, 447, 451, 464, 500 and 545; `simp` or
  `simp only` on a goal or hypothesis that names a variable: lines 239, 242, 243, 270, 273, 276, 296, 302, 305, 307,
  309, 311, 314, 326, 328, 331, 333, 336, 338, 341, 344, 346, 348, 351, 353, 355, 357, 359, 421, 424, 427, 429, 442,
  448, 459, 465, 472, 474, 476, 477, 480, 485, 486, 488, 489, 505, 508, 556, 558, 582, 601 and 606 (at line 558
  the hypothesis `hn` that `simp [truthy] at hn` closes still names `r.nonce`: the `simp only [e]` of line 556
  rewrites the test of the `if` and leaves the `if` standing with both its branches); a `cases` that only
  opens a split, with or without `with`: lines 231, 238, 241, 266, 268, 306, 325, 330, 335, 339, 345, 352, 364, 481,
  535, 551, 557, 567, 570, 573, 583 and 602. No theorem line holds `decide`, `simpa` or `omega`. The lines of
  definitions on which `decide` stands: line 167 (`stateOk`), line 614 (`unitOk`) and lines 620, 622 and 623
  (`paired`).
  The list was made by a read of every proof line of the file by hand against the rule; no program of the tree makes
  it. Not established: that the list is whole. Work that would establish it: a listing by the checker itself, or a
  second read of the file against the rule.

- `byCode_iff`:

```lean
theorem byCode_iff (P : Params) (r : Request) (p : Option Payload) (b : Body) (o : Outcome) :
    byCode P r p b = o ↔ ByCode P r p b o
```

- `byCodeAsked_sound`:

```lean
theorem byCodeAsked_sound (P : Params) (Q : Asks) (r : Request) (p : Option Payload) (b : Body)
    (o : Outcome) (h : byCodeAsked Q r p b = some o) (hA : Agrees Q P) :
    byCode P r p b = o
```

- `byCodeAsked_total`:

```lean
theorem byCodeAsked_total (P : Params) (r : Request) (p : Option Payload) (b : Body) :
    byCodeAsked P.asks r p b = some (byCode P r p b)
```

- `ask_mem`:

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A)
    (h : ask t k = some a) : (k, a) ∈ t
```

- `byCodeRun_sound`:

```lean
theorem byCodeRun_sound (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (claims : List (List Nat × IdClaims)) (libState : List (List Nat × Bool))
    (o : Outcome) (h : byCodeRun r p b claims libState = some o)
    (hC : Covers claims libState P) : byCode P r p b = o
```

- `stateMismatch_iff`:

```lean
theorem stateMismatch_iff (P : Params) (r : Request) (p : Option Payload) (b : Body) :
    byCode P r p b = Outcome.stateMismatch ↔
    truthy r.state = true ∧ ∃ q, p = some q ∧ r.state ≠ some (orEmpty q.state)
```

- `no_payload_no_stateMismatch`:

```lean
theorem no_payload_no_stateMismatch (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : p = none) : byCode P r p b ≠ Outcome.stateMismatch
```

- `nonceMismatch_needs_expected`:

```lean
theorem nonceMismatch_needs_expected (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : byCode P r p b = Outcome.nonceMismatch) :
    truthy r.nonce = true ∨ ∃ q, p = some q ∧ truthy q.nonce = true
```

- `no_claims_exit_without_jwt`:

```lean
theorem no_claims_exit_without_jwt (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : truthy b.idJwt = false) :
    byCode P r p b ≠ Outcome.claimsRefused ∧ byCode P r p b ≠ Outcome.claimsNull ∧
    byCode P r p b ≠ Outcome.nonceMismatch
```

- `pastStateParse_nonce`:

```lean
theorem pastStateParse_nonce (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (q : Option Payload) (h : byCode P r p b = Outcome.pastStateParse q)
    (ht : truthy b.idJwt = true)
    (hn : truthy r.nonce = true) :
    P.claims (orEmpty b.idJwt) = IdClaims.parsed (NonceClaim.str (orEmpty r.nonce))
```

- `nonce_ignored_without_expected` (the stretch):

```lean
theorem nonce_ignored_without_expected (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (hn : truthy r.nonce = false)
    (hp : ∀ q, p = some q → truthy q.nonce = false) (n n' : NonceClaim) :
    byCode { P with claims := fun _ => IdClaims.parsed n } r p b =
    byCode { P with claims := fun _ => IdClaims.parsed n' } r p b
```

Open goals: none.

## Not established

- Not established: the claims extraction (a parameter): what getJWSPayload's pattern, the lax base64 decoder Buffer.from(str, "base64").toString("utf8") and JSON.parse accept, and what value they return for a text; the decoder EncodingUtils.base64Decode (lines 8693-8695 of package/lib/msal-node.cjs), which CryptoProvider.base64Decode (lines 8822-8824) forwards to, is reached by extractTokenClaims. Work that would establish it: models of the three-part pattern, of Node's lax base64 decoder over the tree's base64 model, of UTF-8 decoding, and of ECMAScript JSON.parse, composed by a theorem that puts the composite in this parameter's place.
- Not established: that the claims are never checked beyond the nonce: the header and signature parts are held only to the pattern of getJWSPayload at line 694 (no "." and no white space) and are not otherwise read, no signature is verified, and iss, aud, exp, nbf and tid are compared with nothing in the cited lines; the steps after the state parse, which copy the claims into the cache record and the result, are outside the statement, and no clause states what they compare. Work that would establish it: a node for generateCacheRecord, saveCacheRecord and generateAuthenticationResult stating what they compare.
- Not established: the library-state decode in parseRequestState (a parameter): which texts the lax base64 decoder and JSON.parse accept; the decoder EncodingUtils.base64Decode (lines 8693-8695), which CryptoProvider.base64Decode (lines 8822-8824) forwards to, is reached by parseRequestState. Work that would establish it: the same models as for the claims, composed in this parameter's place.
- Not established: the steps after the state parse, from the call this.generateCacheRecord(...) at line 6207 to line 6257 (generateCacheRecord from line 6265, the cache write, generateAuthenticationResult from line 6353): the statement stops at that call, so what generateCacheRecord, the cache write and generateAuthenticationResult return or raise, whether the call then resolves or rejects, and the result's account and claims are outside it. Work that would establish it: the node M-MSAL-NODE-BY-CODE-RESULT, for lines 6207-6257 and the functions they call, whose input is the payload handed on, of which those steps read no member but cloud_graph_host_name and msgraph_host, at lines 6464-6465, and so neither the state nor the nonce that clause 9's outcome carries, together with the claims, the parsed library state, the request, the body, the authority, the clock's reading of line 6813, the response's request id and the application's cache.
- Not established: which of InteractionRequiredAuthError and ServerError clause 4 raises, which isInteractionRequiredError (lines 6037-6049) decides from the three members by list membership. Work that would establish it: a clause and an outcome for each, with the two lists at their lines as data.
- Not established: whether the steps after the state parse raise, and the classes and errorCodes of what they raise: the model says nothing of it, and a call that passes line 6207 and then rejects has clause 9's outcome; for example a body for which isKmsi (lines 671-684), called at line 6241, raises after the call at line 6207. Work that would establish it: the node M-MSAL-NODE-BY-CODE-RESULT.
- Not established: a request with members beyond code, state, nonce, scopes and redirectUri (an authority, azureCloudOptions, correlationId, clientInfo, a code verifier, extraParameters and the rest), a configuration other than the run's, a payload with cloud_instance_host_name, and an application used for more than one call, whose cache and throttling state carry over: the statement says nothing of them. Work that would establish it: scope clauses and cases for each, with updateTokenEndpointAuthority at line 7023 and ThrottlingUtils read.
- Not established: that under the run's configuration initializeBaseRequest, createAuthority, buildOauthClientConfiguration, createTokenRequestBody (lines 6866-6988), the request to the network client (executeTokenRequest at lines 6841-6861 and sendPostRequest at lines 6727-6765) and every other call the cited lines make before the error test return for every request in the domain: this is the run's reading of its configuration, not a clause, and it is known to fail outside the domain for a code with a lone surrogate, which has its own item. Work that would establish it: a node for each, or cases that record that each returned.
- Not established: that the other steps of the function invokeAsync returns, at lines 1686-1716, return and raise nothing of their own: it writes log lines through the logger it was given (1688, 1696, 1703, 1705 and 1708), starts, counts and ends a measurement through the performance client it was given (1689-1693, 1697-1699 and 1710-1712), and catches what the wrapped call rejects with and throws it again at line 1713; no clause cites the logger's or the performance client's methods, and it is taken as given that none of those calls raises, so that the exception the call of clauses 5 to 8 rejects with is the one line 1713 throws again. Work that would establish it: a reading of the logger's trace and of the performance client the code client is built with at line 10087, with their lines, or cases that record that each returned.
- Not established: ECMAScript's own rules, which the clauses state or lean on and no cited line carries: that an absent member does not count as true and a string does exactly when it is not empty; that !== on two strings compares their code units; that x || "" is x where x counts as true and "" otherwise; that an object spread copies an object's own enumerable members, that a member written after it replaces one of the same name, and that the spread of undefined copies nothing; that split cuts a string at each "|"; that reading a member of null raises TypeError, and that reading a member that a string, a number, a boolean or an array does not have gives undefined; that an exception thrown in an async method rejects its promise; and that encodeURIComponent raises URIError exactly for a string with a lone surrogate; the cited lines carry the operators and the calls, and their meaning is the interpreter's at the release the run names. Work that would establish it: a cited reading of the ECMAScript standard at the edition that release implements, or a model of these operations; for another interpreter release, the run repeated on it.
- Not established: a request, a payload, a response or a response body other than clause 0's, which is an object that is no proxy, whose prototype is Object.prototype and whose own members are data members; clause 0 leaves each of these out: a request that cannot take a new member (frozen, sealed or not extensible), on which the assignment at lines 10328-10329 raises TypeError in this file's strict mode before any test of clauses 3 to 9; a response body that cannot take a new member, on which the assignment at lines 6197-6198 raises TypeError in the same strict mode after the state parse and before the call at line 6207, so that a call no clause has ended makes no such call and the model has no outcome for it; a member that is inherited or not enumerable, which the test at lines 10063-10065 reads and the spreads at lines 10067 and 10073 do not copy; a member with a getter. Work that would establish it: an input kind for each with its reads stated, and cases.
- Not established: code that runs between the start of the call and the settling of its promise and changes the application, request, authCodePayLoad, the response or its body, the network client's own code included, and a member put on Object.prototype in that time: the method reads request after its first await and reads the payload it was handed, where it made no copy of it, after the network client has answered; clause 0 leaves each of these out. Work that would establish it: a scope clause and a statement for each.
- Not established: a process in which, between the loading of the module and that settling, a name the cited lines read from the module or a built-in name those lines read is bound to another object, or a class or function so bound is changed, or a method of the language that the lines of extractTokenClaims, getJWSPayload or parseRequestState call on the id_token text, on the state, on the pattern or on an array those calls return, or JSON.parse, is not the platform's own, or a read such a method makes of one of those values, of the constructor such an array gives it, or of the "|" handed to it gives other than the platform gives, the caller's network client being code that runs before those lines: clause 0 leaves it out. Work that would establish it: a parameter for each, or a scope clause and cases.
- Not established: that the decoder returns a primitive string, the value JSON.parse is handed at lines 660 and 6098: the decoder's lines (8693-8695 and 8822-8824) are cited under no clause, so clause 0's sentence on built-in names does not reach the name Buffer that they read; handed another value, JSON.parse raises or returns, and the two answers taken as given cover both. Work that would establish it: citing the decoder's lines under clause 0 with a sentence on what Buffer.from and its toString give, or the models that the items on the claims extraction and on the library-state decode ask for.
- Not established: an application with an own member under the name of a method the cited lines call on it, or with another prototype chain, among them an instance of a subclass of ConfidentialClientApplication: clause 0 leaves it out. Work that would establish it: a scope clause and a statement for each.
- Not established: the model's input type: a request member, a payload member or a body member that is present and not a string (a number, a boolean, null, an object), and a payload or a body that is not an object: the model's input holds a string or nothing, these are inputs the real entry point accepts and the model's Option (List Nat) members and Option Payload cannot hold, and JavaScript truthiness and !== on other kinds are not stated. Work that would establish it: an input kind for each with its truthiness and comparison, and cases.
- Not established: a response whose status is not 200, or a network client that raises. Work that would establish it: a clause for sendPostRequest's handler at lines 6740-6762 and cases.
- Not established: PublicClientApplication.acquireTokenByCode at line 10968, which calls the same method, and the ESM entry under dist/, which imports msal-common as a separate package not pinned here. Work that would establish it: a node for the first; pinning msal-common 16.13.0 and comparing its text with the copy in package/lib/msal-node.cjs for the second.
- Not established: any release of the package but 5.6.0: the statement is written from the lines of 5.6.0 alone. Work that would establish it: that release's own tarball pinned, its lines cited, and its own statement, in its own node.
- Not established: that the run observes the claims extraction, the library-state decode and the payload handed on, reading the extraction and the decode through a recorder put in place of the global JSON.parse and the payload through a breakpoint set by Node's own inspector module at line 6207: neither function can be replaced inside the bundled file, and the frame that holds the payload belongs to a method of ResponseHandler, a class the file does not export. Work that would establish it: recording from the interpreter's own call events, or a build of the library whose internal functions take recorders.
- Not established: that agreement on clause 9's outcome is agreement with a reading of the library's inside at 5.6.0: the public return alone does not tell that exit apart, since a call that passes line 6207 can still resolve or reject, and the payload it carries is read in the frame of handleServerTokenResponse at line 6207 of package/lib/msal-node.cjs by the run's recorder, so that agreement holds for this file's text at this release and for no other. Work that would establish it: the node M-MSAL-NODE-BY-CODE-RESULT, for the steps after the state parse, which states what the public return then is.
- Not established: the members of the payload handed on other than state and nonce: the code that line 10074 sets where the request's nonce counts as true, a member no line of the file reads, and any other member the caller's payload has, of which the steps after the state parse read no member but cloud_graph_host_name and msgraph_host, at lines 6464-6465 (buildAccountToCache, lines 6440-6479, called at line 6276, reads them): the model's Payload has no field for them, clause 9's outcome does not carry them and the recorder does not copy them, so a payload handed on with a wrong code, or without a member the caller gave, does not show as a disagreement. Work that would establish it: a field of Payload and a recorder reading for each, in this node or in the node M-MSAL-NODE-BY-CODE-RESULT.
- Not established: that agreement on clause 6's outcome is agreement with a reading of the library's inside at 5.6.0: the public return is a TypeError with no errorCode, and the run tells it apart from a TypeError raised anywhere else by the line the rejection's own stack names, 6184 of package/lib/msal-node.cjs, so that agreement holds for this file's text at this release and for no other. Work that would establish it: a reading of every line the call runs before the call at line 6207 which shows that no other of them raises a TypeError for an input in the domain, so that the class and the recorder's count tell the exit; or the raise read from the interpreter's own exception events.
- Not established: the clock: the cited lines read it once, at line 6813 (nowSeconds, lines 1840-1843), and only the steps after the state parse use that reading; the logger reads it at lines 4034 and 4152; no clause cites those lines and the model takes no reading. Work that would establish it: none for this statement; the node M-MSAL-NODE-BY-CODE-RESULT, for the steps after the state parse, states what the reading changes.
- Not established: a string member of 4097 code units or more: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: a list element of 65536 or more: a JavaScript string holds UTF-16 code units, each below 65536, so no call can hold it, and the model's type can. Work that would establish it: none for a real call; the conjunct keeps the model's inputs to what a call can pass.
- Not established: a request.code holding a lone surrogate: createTokenRequestBody puts the code among the values that mapToQueryString hands to encodeURIComponent (lines 6895, 6987 and 3921-3927), which raises URIError for a string with a lone surrogate, so such a call, where clause 1 does not end it, rejects with that error before the network client is called, and the model has no outcome for it; the theorems hold of the model for every code, and codeOk is where agreement with the library is claimed. Work that would establish it: a clause and an outcome for that refusal between clauses 3 and 4, with paired as its test, and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
