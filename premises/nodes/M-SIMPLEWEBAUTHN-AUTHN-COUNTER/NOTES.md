# M-SIMPLEWEBAUTHN-AUTHN-COUNTER: a Lean model of @simplewebauthn/server's sign-in result, its flag tests and its counter rule

File: `grammar/SimplewebauthnAuthnCounter.lean` (module `grammar.SimplewebauthnAuthnCounter`, namespace
`Assure.SimplewebauthnAuthnCounter`, no imports: core only). Library and release: `CITATION.json` (npm
`@simplewebauthn/server` 13.3.3, the registry tarball, sha256 `1a41ed2adbae34321321ce4c02bc24e509e0a55ff73875d43224b2b435b107e8`). Proposed rows: `ROWS.json`.

Surface: @simplewebauthn/server verifyAuthenticationResponse, the part of the exported sign-in function that decides what a caller acts on: whether the call resolves, with verified true or false and which newCounter, or what it rejects with, from the decode and the parse of the response's authenticatorData to the return: the parse, the RP ID match, the user presence and user verification tests under the two rule sets, the counter rule against the stored credential.counter, the backup-flags test, and the signature check whose answer becomes verified; the front of the function is fixed by clause 0.

## The statement

Texts are JavaScript strings, taken as their UTF-16 code units. Clauses are written from the CommonJS build, the
one `package/package.json` names as `main` and as the `require` entry. Each clause's ranges follow it; a range with
no file named is of `package/script/authentication/verifyAuthenticationResponse.js` (sha256 `8e007e7b3c75e51ea44a8b11f370e013473532198fd89c9b4b52a9878299bea3`, 174 lines);
`package/script/helpers/parseBackupFlags.js` has sha256 `3210d252ca1b48aa181df7a3cc05e89b11cf52f4736a11c1a048b664417f1e2b` (30 lines).

0. The statement speaks of a call verifyAuthenticationResponse(options) of the function as the package's CommonJS entry exports it, whose returned promise settles; it speaks of how the promise settles, a throw in the function being a rejection with that exception. Of what the tests of the function's front read, everything but the two texts response.response.authenticatorData and response.response.signature is fixed for every call: response.id and response.rawId are one non-empty string, response.type is 'public-key', response.response.clientDataJSON is the base64url text of a UTF-8 JSON object whose type is 'webauthn.get', whose challenge is a string equal to expectedChallenge and whose origin is a string equal to expectedOrigin, with no tokenBinding member, and response.response.userHandle and expectedType are left out; credential.id, which the returned object carries, is a fixed string too. So every test of the front passes when the two texts pass its base64url test, which clause 0 takes of every text inside the domain. The free inputs are those two texts, each a string; expectedRPID, a string or an array of strings; requireUserVerification, a boolean or left out, in which case it is true; advancedFIDOConfig, left out or an object, of which only userVerification is read; credential.counter, a number that is a non-negative integer; and credential.publicKey, a Uint8Array. A string, here and in every clause, is a primitive string and no String object. The objects options, response, response.response and credential and, where it is given, advancedFIDOConfig have data members alone as their own members, none of them is a proxy and the prototype of each is Object.prototype, which has no member beyond those the platform gave it, so each read the cited lines make of a member gives the value the object holds; an array of strings is an array as an array literal makes one, with a primitive string at every index below its length. From the loading of the module to the settling of the returned promise, each name the cited lines read from the module is bound as the module's own lines bind it and each built-in name as the platform binds it, and the functions and classes so bound are as those lines and the platform made them, but the parse, the match and the check, whose answers are taken as given. The parse, the match and the check are taken as given. The parse raises or returns an object whose rpIdHash is a Uint8Array, whose flags holds up, uv, be and bs, each a boolean, and whose counter is a number that is a non-negative integer; the match rejects or resolves to a string; the check rejects or resolves to a boolean; and no read the cited lines make of those results raises. Five calls of the scope are taken as returning: the decode of the device data text before the parse, and, after the flag tests and before the counter rule, the decode of the client data text, the digest of its result, the concatenation of the device data with that digest, and the decode of the signature text. InvalidBackupFlags is the library's class of that name, a subclass of Error whose constructor sets name to 'InvalidBackupFlags', and the Error of clauses 4, 6, 7 and 8 is the engine's own class. Clauses 1 to 11 stand in the order the call runs them; clause 2 says how clause 3's list is formed, clause 5 names the setting under which no flag is tested, and each of clauses 3 to 11 speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (26-28; 30-103; 144-146; 164-164; package/script/helpers/parseBackupFlags.js 24-29.)

1. After the decode isoBase64URL.toBuffer(authenticatorData) the scope's first step is the parse, parseAuthenticatorData on the decoded bytes, and an exception from the parse leaves the function as the rejection, unchanged; otherwise its result gives rpIdHash, flags and counter. (103-105.)

2. The list of expected RP IDs is [expectedRPID] when expectedRPID is a string and expectedRPID itself otherwise. (107-113.)

3. Then matchExpectedRPID(rpIdHash, expectedRPIDs) is awaited, before any flag is read, and an exception from it leaves the function unchanged; otherwise the RP ID it resolves to is kept. (114-114.)

4. When advancedFIDOConfig is not undefined and its userVerification is 'required', the call rejects with an Error whose message is 'User verification required, but user could not be verified' when flags.uv is false, and flags.up is not read. (115-125.)

5. When advancedFIDOConfig is not undefined and its userVerification is anything other than 'required', 'preferred' and 'discouraged' included, neither flags.up nor flags.uv is tested. (115-130.)

6. When advancedFIDOConfig is undefined and flags.up is false, the call rejects with an Error whose message is 'User not present during authentication'. (115-115; 131-138.)

7. Otherwise, when advancedFIDOConfig is undefined, requireUserVerification is true and flags.uv is false, the call rejects with an Error whose message is 'User verification required, but user could not be verified'. (115-115; 139-143.)

8. After the flag tests, when (counter > 0 || credential.counter > 0) && counter <= credential.counter, the call rejects with an Error whose message is the template `Response counter value ${counter} was lower than expected ${credential.counter}`, so a parsed counter of 0 passes against a stored counter of 0 and any other counter passes only above the stored one. (147-154.)

9. Otherwise parseBackupFlags(flags) rejects the call with InvalidBackupFlags and the message 'Single-device credential indicated that it was backed up, which should be impossible.' exactly when flags.be is false and flags.bs is true. (155-155; package/script/helpers/parseBackupFlags.js 13-29.)

10. Otherwise verifySignature({ signature, data: signatureBase, credentialPublicKey: credential.publicKey }) is awaited, and an exception from it leaves the function unchanged. (144-146; 156-161.)

11. Otherwise the call resolves with an object whose verified is the boolean the check resolved to, whose authenticationInfo.newCounter is the parsed counter, whose authenticationInfo.userVerified is flags.uv and whose authenticationInfo.rpID is the RP ID of clause 3, so a check that resolves to false gives a resolved call with verified false and no rejection. (156-173.)

### Points of the statement held against the cited lines

Clause 4 reads no `flags.up` (lines 120-125 test `flags.uv` alone, and nothing after them reads `flags.up`); clause
5's `'preferred'` and `'discouraged'` branch is empty (lines 126-129) and any other value reaches no branch at all,
an `advancedFIDOConfig` of `{}` included; clause 7's test is `requireUserVerification && !flags.uv` (line 140),
read only after line 136 passed; the four calls of lines 144-146 stand between the flag tests and the counter rule;
`parseBackupFlags` reads `be` and `bs` alone and raises exactly when `be` is false and `bs` true
(`parseBackupFlags.js` 13-23); the check is awaited inside the object literal before `authenticationInfo` is built
(156-161), so its exception ends the call before any member is read.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from package/script/authentication/verifyAuthenticationResponse.js 26-28 and 30-174 and package/script/helpers/parseBackupFlags.js 1-30 of the pinned 13.3.3 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call verifyAuthenticationResponse(options) of the function as the package's CommonJS entry exports it," | condition, explicit: the function as the entry exports it, and a returned promise that settles | verifyAuthenticationResponse.js 26-28 is the function's head |
| 1, second part | "it speaks of how the promise settles," | treatment |  |
| 1, last part | "a throw in the function being a rejection with that exception." | condition, the runtime's own, of a function declared async; that it is declared so is shown by verifyAuthenticationResponse.js 26-26 |  |
| 2 | "Of what the tests of the function's front read, everything but the two texts" | condition, what the call is handed; the tests that read these members are at verifyAuthenticationResponse.js 30-102, and the returned object's member at 164-164 |  |
| 3, first part | "So every test of the front passes when the two texts pass its base64url test," | condition, what an answer is: that the decode the lines call at verifyAuthenticationResponse.js 47-47 gives the object its text encodes; with that and sentence 2's restriction, that each other test of 30-102 passes is shown by those lines |  |
| 3, last part | "which clause 0 takes of every text inside the domain." | treatment |  |
| 4, first part | "The free inputs are those two texts, each a string;" | condition, what the call is handed; that requireUserVerification left out is true is shown by verifyAuthenticationResponse.js 26-28 |  |
| 4, a phrase | "of which only userVerification is read;" | shown, for the lines the node cites of the function, which name the option at verifyAuthenticationResponse.js 26-28, 115-115 and 116-116 and nowhere else | verifyAuthenticationResponse.js 115-130 |
| 5 | "A string, here and in every clause, is a primitive string and no String object." | definition |  |
| 6 | "The objects options, response, response.response and credential and, where it is given, advancedFIDOConfig have data members alone as their own members," | condition, what the call is handed, and the process (what Object.prototype holds) |  |
| 7 | "From the loading of the module to the settling of the returned promise, each name the cited lines read from the module is bound as the module's own lines bind it" | condition, the process; that the answers of the three it names last are taken as given is a treatment |  |
| 8 | "The parse, the match and the check are taken as given." | treatment |  |
| 9 | "The parse raises or returns an object whose rpIdHash is a Uint8Array," | condition, what an answer is: the kinds of what the parse, the match and the check give |  |
| 10 | "Five calls of the scope are taken as returning:" | treatment, the five are one decode at verifyAuthenticationResponse.js 103-103, a decode and a digest at 144-144, the concatenation at 145-145 and a decode at 146-146 |  |
| 11, first part | "InvalidBackupFlags is the library's class of that name," | shown, the throw at parseBackupFlags.js 19-21 and the class at 24-29 stand in one module scope, and no line of 13-29 binds the name again; that the Error it extends is the engine's own is the next row's condition | parseBackupFlags.js 13-29 |
| 11, last part | "and the Error of clauses 4, 6, 7 and 8 is the engine's own class." | condition, the runtime's own: that the global name the lines throw at verifyAuthenticationResponse.js 123-123, 137-137, 141-141 and 153-153 is the engine's class |  |
| 12 | "Clauses 1 to 11 stand in the order the call runs them;" | treatment |  |
| 13 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types, as the statement's inputs: `Call` holds the inputs clause 0 leaves free (`authData` and `signature` as code
units, `rpID : RPIDArg`, `requireUV : Bool`, `fido : Option FidoUV`, `storedCounter : Nat`, `publicKey : List
UInt8`); `Parsed`, `Matched` and `Checked` are the answers of the three parameters; `Outcome` has one constructor
per exit, and `userVerificationRequired` stands for the two exits of clauses 4 and 7, which give one class and one
message. `CheckKey` is the check's question, `(signature, authData, publicKey)`, and `Call.checkKey` builds it.

Parameters (`Params`), each a total function, each one Not established item below:

- `parse : List Nat -> Parsed` (clause 1), keyed by the device data text, the decode before it taken as
  returning; read once, first.
- `rpMatch : List UInt8 -> List (List Nat) -> Matched` (clause 3), keyed by the parsed hash and the list of
  clause 2; read once, after the parse returned.
- `check : CheckKey -> Checked` (clauses 10 and 11), keyed by the signature text, the device data text and the
  public key; read at most once, after the counter rule and the backup-flags test passed.

No theorem assumes any property of a parameter.

The Prop, `VerifiesResponse P c : Outcome -> Prop`, is an inductive relation with one constructor per exit, nine
in all (`parseRaised`, `rpIDRaised`, `fidoUVRequired`, `notPresent`, `uvRequired`, `counter`, `backup`,
`checkRaised`, `returned`), each carrying its own test and the passing of every earlier one; the clause numbers
stand in each constructor's doc comment. It reads clause 2 through its own relation `ExpectedList : RPIDArg ->
List (List Nat) -> Prop` (a string gives the list of that one string, an array gives itself), with
`expectedList_iff : ExpectedList a l <-> a.list = l`, and the passing flag tests through `FlagsPass c up uv`, the
conjunction of clause 4's test under `some FidoUV.required` and clauses 6 and 7's under `none`; clause 5 is the
absence of a test under the other three values. The counter rule is `(0 < n \/ 0 < c.storedCounter) /\ n <=
c.storedCounter` for the rejection and its negation for the pass; the backup-flags test is `be = false /\ bs =
true`. The Prop states the check's question as the triple `(c.signature, c.authData, c.publicKey)`.

The program, `verifyResponse P c : Outcome`, follows lines 103-173 in their order: the parse, the match on
`c.rpID.list`, the flag tests, then the rest. Its helpers: `flagStop c up uv : Option Outcome` (the flag tests of
lines 115-143 as a match on `c.fido`, giving the rejection or `none` where they pass) and `afterFlags P c n uv be
bs r : Outcome` (the counter rule, the backup-flags test, the check and the return, lines 147-173). The proofs
use the lemmas `flagStop_none` (`flagStop c up uv = none <-> FlagsPass c up uv`), `flagStop_some` (the three
ways the flag tests reject), `verifyResponse_holds` (the program's outcome satisfies the Prop) and
`verifyResponse_unique` (an outcome the Prop relates the call to is the program's).

For the conformance run: `verifyResponseAsked Q c : Option Outcome` (helper `afterFlagsAsked`) follows the same
control flow over `Asks`, reading `Q.parse c.authData`, then `Q.rpMatch` on the parsed hash and `c.rpID.list`,
then `Q.check c.checkKey` only where the program reads it, and returning `none` wherever an answer it reads is
absent. `ask` reads a table: the first row whose key equals the question, and no row is no answer, with no
default. The entry point is `verifyResponseRun c parse rpMatch check`, `verifyResponseAsked` on the three tables
read by `ask`. Its arguments are the unit's `Call` and three tables whose answers are `Parsed`, `Matched` and
`Checked`, and it decodes nothing: that is where it differs from the shared list of plain data, and the signature
is the one the unit's design fixes. Every definition the entry point reaches (`verifyResponseRun`, `ask`,
`verifyResponseAsked`, `afterFlagsAsked`, `flagStop`, `RPIDArg.list`, `Call.checkKey`) is by structural
recursion or none: `ask` recurses structurally on the table; none uses `partial`, a measure or `decreasing_by`.

## Theorems (namespace `Assure.SimplewebauthnAuthnCounter`)

With `variable (P : Params) (Q : Asks) (c : Call)`. All closed; no open goal.

Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
`omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable
stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a test between
literals on the way to closing it. A step at a hypothesis is read by that hypothesis. The lines by that rule are 1,
in 1 of the file's 14 theorems (line numbers are those of `grammar/SimplewebauthnAuthnCounter.lean`): in
`flagStop_none`, 209 (`simp` closes two goals in which no variable stands, among the goals that line's case splits
leave). That is one line of the file's 548. This section names `flagStop_none`; of the theorems it names,
`verifyResponse_holds` and `verifyResponse_unique` name `flagStop_none` in their proofs, and `verifyResponse_iff`,
`returned_iff`, `returned_counter`, `fido_not_required_tests_no_flag` and `counterRejected_iff` rest on those two.
Beside the list, a goal in which no variable stands closed otherwise: lines 477 and 482 (`simp_all`, which reads
its context, closes `false = true ∨ false = false` and `¬(false = false ∧ false = true)`); lines 495, 496, 499 and
503 (`cases` closes the goal `False` at a hypothesis in which a variable stands, and is read by that hypothesis);
and line 502 (`exact` closes the goal `False` by hypotheses in which a variable stands, and is read by them). Not
listed: of the 69 lines that hold a step of the five words (`simp` 40, `rfl` 9, `cases` 21, `omega` 2, three lines
holding two of them; no line holds `decide`), the other 68, each of which closes only goals or hypotheses in which
a variable stands, is read by a hypothesis that holds one, or closes nothing (`simp` 39, of which 26 close nothing;
`rfl` 9; `cases` 21, of which 7 close nothing; `omega` 2); and the 4 lines of `simp_all` (220, 223, 477 and 482),
which reads its context. The list was made from one listing of the file's proof steps by the checker itself (Lean
4.35.0), held against the rule by a program; neither the listing nor the program is a file of the tree. Not
established: that the list is whole. Work that would establish it: the listing and the program that holds it kept
in the tree under the tree's own gate, or a second read of the file against the rule.

```lean
theorem verifyResponse_iff (o : Outcome) : verifyResponse P c = o ↔ VerifiesResponse P c o
```

```lean
theorem verifyResponseAsked_sound (o : Outcome) (h : verifyResponseAsked Q c = some o) (hA : Agrees Q P) :
    verifyResponse P c = o
```

```lean
theorem verifyResponseAsked_total : verifyResponseAsked P.asks c = some (verifyResponse P c)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem verifyResponseRun_sound (parse : List (List Nat × Parsed))
    (rpMatch : List ((List UInt8 × List (List Nat)) × Matched)) (check : List (CheckKey × Checked))
    (o : Outcome) (h : verifyResponseRun c parse rpMatch check = some o) (hC : Covers parse rpMatch check P) :
    verifyResponse P c = o
```

```lean
theorem returned_iff (v : Bool) (n : Nat) (u : Bool) (r : List Nat) :
    verifyResponse P c = Outcome.returned v n u r ↔
    ∃ hh up be bs, P.parse c.authData = Parsed.parsed hh up u be bs n ∧
      P.rpMatch hh c.rpID.list = Matched.matched r ∧
      (c.fido = some FidoUV.required → u = true) ∧
      (c.fido = none → up = true ∧ (c.requireUV = true → u = true)) ∧
      ((n = 0 ∧ c.storedCounter = 0) ∨ c.storedCounter < n) ∧
      (be = true ∨ bs = false) ∧
      P.check c.checkKey = Checked.returned v
```

```lean
theorem returned_counter (v : Bool) (n : Nat) (u : Bool) (r : List Nat)
    (h : verifyResponse P c = Outcome.returned v n u r) :
    (n = 0 ∧ c.storedCounter = 0) ∨ c.storedCounter < n
```

```lean
theorem fido_not_required_tests_no_flag (k : FidoUV) (hk : k ≠ FidoUV.required) (hf : c.fido = some k) :
    verifyResponse P c ≠ Outcome.userNotPresent ∧ verifyResponse P c ≠ Outcome.userVerificationRequired
```

```lean
theorem counterRejected_iff (n s : Nat) :
    verifyResponse P c = Outcome.counterRejected n s ↔
    ∃ hh up uv be bs r, P.parse c.authData = Parsed.parsed hh up uv be bs n ∧
      P.rpMatch hh c.rpID.list = Matched.matched r ∧
      (c.fido = some FidoUV.required → uv = true) ∧
      (c.fido = none → up = true ∧ (c.requireUV = true → uv = true)) ∧
      s = c.storedCounter ∧ (0 < n ∨ 0 < s) ∧ n ≤ s
```

```lean
theorem expectedList_iff (a : RPIDArg) (l : List (List Nat)) : ExpectedList a l ↔ a.list = l
```

```lean
theorem flagStop_none (c : Call) (up uv : Bool) : flagStop c up uv = none ↔ FlagsPass c up uv
```

```lean
theorem flagStop_some (c : Call) (up uv : Bool) (o : Outcome) (h : flagStop c up uv = some o) :
    (c.fido = some FidoUV.required ∧ uv = false ∧ o = Outcome.userVerificationRequired) ∨
    (c.fido = none ∧ up = false ∧ o = Outcome.userNotPresent) ∨
    (c.fido = none ∧ up = true ∧ c.requireUV = true ∧ uv = false ∧ o = Outcome.userVerificationRequired)
```

```lean
theorem verifyResponse_holds (P : Params) (c : Call) : VerifiesResponse P c (verifyResponse P c)
```

```lean
theorem verifyResponse_unique (P : Params) (c : Call) (o : Outcome) (h : VerifiesResponse P c o) :
    verifyResponse P c = o
```

`returned_iff`, `returned_counter`, `fido_not_required_tests_no_flag` and `counterRejected_iff` are the named
theorems beside those listed under `theorems` in CITATION.json; `ask_mem`, `expectedList_iff`, `flagStop_none`,
`flagStop_some`, `verifyResponse_holds` and `verifyResponse_unique` are helpers. No theorem rests on `decide`,
`rfl` or a compiled evaluation over a closed constant; the file holds no example.

## The domain

`inDomain c` (with `b64urlText` and `rpIDText`): the two texts are 1 to 4096 code units, of a length that is not
one more than a multiple of four, each unit a letter, a digit, the hyphen or the underscore; an RP ID is at most
255 code units, each below 65536, and an array holds at most 16; the stored counter is at most 9007199254740991;
the public key is at most 1024 bytes. The join carries no hypothesis on the input, so the domain has no theorem
of its own. Each conjunct has its Not established item below.

Thresholds inside the bounds, for the cases: the parsed counter against the stored counter (equal, and one above),
and each counter against zero (zero, and one). Bounds a case sits on: a text of 4096 code units and of 2; an RP
ID of 255 code units; an RP ID holding the code unit 65535; an array of 16 RP IDs; a stored counter of
9007199254740991; a public key of 1024 bytes.

## Map from the library's outcome to `Outcome`

The outcome is how the returned promise settles, read by exact class and message, never by subclass, and, for the
three exits that pass an outside exception on, by identity.

- `parseRaised`, `rpIDRaised`, `checkRaised`: a rejection with the very exception object the recorded parse,
  match or check raised or rejected with.
- `userVerificationRequired`: a rejection with an exception of class exactly `Error` and the message `'User
  verification required, but user could not be verified'` (lines 123 and 141).
- `userNotPresent`: class exactly `Error`, message `'User not present during authentication'` (line 137).
- `counterRejected n s`: class exactly `Error`, message the template at line 153 with `n` and `s` written in
  decimal, in that order.
- `backupFlagsInvalid`: class exactly `InvalidBackupFlags`, `name` `'InvalidBackupFlags'`, with the message at
  line 20 of `package/script/helpers/parseBackupFlags.js`.
- `returned v n u r`: a resolution with an object whose `verified` is v and whose `authenticationInfo.newCounter`,
  `authenticationInfo.userVerified` and `authenticationInfo.rpID` are n, u and r.
- A rejection that fits none of these, as one from the five calls clause 0 takes as returning would be, has no
  constructor: such a case is reported and is not counted as agreement.

## Map from a call to the entry point's arguments

The two texts as their UTF-16 code units; `expectedRPID` a string as `RPIDArg.one`, an array as `RPIDArg.many`;
`requireUserVerification` as itself, and `true` where the call leaves it out (the default is line 27's, and the
model does not carry it); `advancedFIDOConfig` left out as `none`, and an object as `some` of its
`userVerification`: `'required'`, `'preferred'` and `'discouraged'` as the constructors of those names, anything
else, absent included, as `FidoUV.other`; `credential.counter` as a `Nat`; `credential.publicKey` as its bytes.
A recorded parse answer is `Parsed.parsed` of `rpIdHash`'s bytes, `flags.up`, `flags.uv`, `flags.be`, `flags.bs`
and `counter`, or `Parsed.raised`; a recorded match answer is `Matched.matched` of the resolved RP ID or
`Matched.raised`; a recorded check answer is `Checked.returned` of the resolved boolean or `Checked.raised`. The
parse's row is keyed by the device data text; the match's by the recorded `rpIdHash` and the list of clause 2;
the check's by the signature text, the device data text and the public key.

## Tools and constants

The constants 9007199254740991 (2 to the 53 minus 1), 4294967295 (2 to the 32 minus 1), 65535 (2 to the 16 minus
1), 3072 (three quarters of 4096), 24576 (eight times 3072) and the code points 45, 48, 57, 61, 65, 90, 95, 97
and 122 (`-`, `0`, `9`, `=`, `A`, `Z`, `_`, `a`, `z`) were recomputed with CPython's own integer arithmetic and
`ord`, version line `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`. That the ES module build's function is
the cited text under the two rewritings and the added word was checked by a short CPython 3.14.8 program
comparing the two files line by line (148 lines each). No table was transcribed by hand from a data file. The
file holds no example.

## Not established

- Not established: The parse: what parseAuthenticatorData returns for a buffer and when it raises (fewer than 37 bytes, leftover bytes and a CBOR item it cannot decode are among the ways, and the reads at its lines 37-40 stand behind no test of the length), and that isoBase64URL.toBuffer gives the buffer the text encodes (package/script/helpers/parseAuthenticatorData.js 10-103). The model takes the parse as the parameter parse. Work that would establish it: A node for parseAuthenticatorData at this release with the CBOR dependency pinned, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: The match: that matchExpectedRPID resolves to the first to fulfil of the expected RP IDs whose bytes have the SHA-256 digest rpIdHash, and rejects with UnexpectedRPIDHash when none has, an empty list included; an RP ID's bytes are those isoUint8Array.fromASCIIString makes of it, one for each UTF-16 code unit, which a Uint8Array keeps the low eight bits of, so for an RP ID holding a code unit above 127 they are not its UTF-8 bytes, and two different RP IDs can have the same bytes, in which case the one the match resolves to is the one the engine settles first (package/script/helpers/matchExpectedRPID.js 12-44; package/script/helpers/iso/isoUint8Array.js 81-83). The model takes the match as the parameter rpMatch. Work that would establish it: A node for matchExpectedRPID over the tree's SHA-256 model, M-SHA256, with the byte conversion and the order in which the engine settles the promises stated.
- Not established: The check: that verifySignature resolves to true exactly when the signature verifies over the device data followed by the SHA-256 digest of the client data's bytes under the COSE key credential.publicKey decodes to, and when it raises (package/script/helpers/verifySignature.js 11-32). The model takes the check as the parameter check. Work that would establish it: A node for verifySignature with the COSE decoding and each signature algorithm, the dependencies pinned.
- Not established: The five calls clause 0 takes as returning, isoBase64URL.toBuffer on the device data text and, after the flag tests, isoBase64URL.toBuffer on the client data text, toHash on its result, isoUint8Array.concat, and isoBase64URL.toBuffer on the signature text (package/script/authentication/verifyAuthenticationResponse.js 103 and 144-146; package/script/helpers/toHash.js 9-15; package/script/helpers/iso/isoBase64URL.js 27-30; package/script/helpers/iso/isoUint8Array.js 54-63): the model has no outcome for an exception from any of them; one on the device data text would end the call before the parse is called, and one of the four after the flag tests would end it after the flag tests and before the counter rule; the value of the first is the parse's argument and a part of the check's, the values of the other four reach only the check's argument, and the parse's question and the check's are keyed by the texts that fix those values. Work that would establish it: An outcome for an exception at each place with a case, a recorder on isoBase64URL.toBuffer, and the digest composed with M-SHA256.
- Not established: The front, package/script/authentication/verifyAuthenticationResponse.js lines 30-102: the scope fixes every value its tests read but the two texts, so fifteen of its seventeen throw statements are not reached, the two at lines 86 and 89 are not reached where the two texts pass the test of lines 85-90 (the next item), and the decode of the client data at line 47 runs at every call, on the one fixed text, and is taken as returning the object clause 0 describes; the model's input holds none of response.id, response.rawId, response.type, clientDataJSON, userHandle, expectedChallenge (a string or a function), expectedOrigin (a string or an array) or expectedType. Work that would establish it: A node for lines 30-102, composed with this one on the calls that pass it.
- Not established: The base64url test at lines 85-90 and the decodes at lines 103, 144 and 146 of package/script/authentication/verifyAuthenticationResponse.js hand the text to @hexagon/base64, a dependency the tarball does not carry (package/package.json lines 51-60): that its validate accepts every text b64urlText passes, so that every call in the domain passes lines 85-90, is the reading of this model and is not cited. Work that would establish it: Pin the dependency's release the run uses and cite its validate and toArrayBuffer.
- Not established: A response.response.authenticatorData or a response.response.signature that is not a string: the model's two texts are lists of code units and can hold no other value; line 85 or line 88 hands the value to isBase64URL, which calls its replace before the dependency sees it (package/script/helpers/iso/isoBase64URL.js 75-85). Work that would establish it: The node for lines 30-102, with an input kind for a value that is no string, and cases.
- Not established: The five other members of authenticationInfo, credentialID, credentialDeviceType, credentialBackedUp, authenticatorExtensionResults and origin: the outcome does not carry them. Work that would establish it: Outcome fields, a model of the parse's extension data, and cases.
- Not established: A requireUserVerification that is neither a boolean nor left out: line 140 reads its truth value, and null does not take the default of line 27; the model's Bool holds only the two booleans. Work that would establish it: An input kind for it with JavaScript's truth value stated, and cases.
- Not established: An advancedFIDOConfig that is null or not an object, whose userVerification cannot be read at line 116, or whose read runs code of its own; the model's Option FidoUV holds only an absent setting or an object's userVerification by its kind. Work that would establish it: An input kind for it and cases.
- Not established: An expectedRPID that is neither a string nor an array of strings: line 112 hands it to the match as it is; the model's RPIDArg holds only those two kinds. Work that would establish it: An input kind and the match's behaviour on it.
- Not established: A stored counter of another kind. Clause 0 takes credential.counter as a number that is a non-negative integer, and the model holds it as a natural number; a value of another kind is outside the input type. Work that would establish it: A wider input type for the stored counter, with its own statement.
- Not established: A credential.publicKey that is not a Uint8Array, or is absent: the model's List UInt8 holds only bytes. Work that would establish it: An input kind and the check's behaviour on it.
- Not established: The ES module build, which the package's import entry serves (package/esm/authentication/verifyAuthenticationResponse.js): its function's text equals the cited text once each call of the form (0, X_js_1.X) is read as X, the prefix index_js_1. is dropped and the word export is added before the function, by a reading made by program, and no run calls it. Work that would establish it: A run through the ES module build, whose imports a recorder cannot replace by name, observing from the engine's own call events.
- Not established: The engine's own rules, which clauses 0 to 11 lean on and no cited line carries: that typeof, !==, ===, !, &&, ||, > and <= act as the language states on the values the scope takes in, that the default at line 27 is taken exactly where the member is left out or is undefined, that a template writes a non-negative integer of at most 2 to the 53 minus 1 in decimal, and that a throw in an async function rejects its promise with that exception; the release the run names is the engine's, and package/package.json lines 38-40 ask for Node.js 20 or later. Work that would establish it: A cited reading of the engine's specification for these operations, or the run repeated on each engine release.
- Not established: That the run observes the parse, the match and the check by putting recorders in place of the exported names parseAuthenticatorData, matchExpectedRPID and verifySignature on their modules' export objects, no argument of the call carrying any of them, which changes nothing only if the function reads each name from the export object at the call, as the CommonJS lines 104, 114 and 157 do. Work that would establish it: Recording from the engine's own call events.
- Not established: The entry point's arguments are the unit's Call structure and three tables whose answers are the unit's Parsed, Matched and Checked, not lists of naturals decoded by the entry point; a checker drawing cases by input type draws them over those types. Work that would establish it: None needed for agreement; a decoding entry point over plain lists, with a theorem that it equals verifyResponseRun on the decoded values, if a checker needs one.
- Not established: An empty device data text or signature text (the domain's first conjunct of b64urlText): no non-empty byte string encodes to one, and what the dependency's validate says of it is not cited. Work that would establish it: A case with each, recorded, and an outcome for the rejection at line 86 or 89.
- Not established: A device data text or a signature text whose length is one more than a multiple of four (b64urlText's second conjunct): no byte string encodes to such a text, and what the dependency's validate and toArrayBuffer do with one is not cited. Work that would establish it: The dependency pinned and cited, and cases.
- Not established: A device data text or a signature text above 4096 code units (b64urlText's third conjunct): the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in device data far longer than the 37 bytes that come before its optional parts, and a signature of up to 3072 bytes, which is an RSA signature under a modulus of up to 24576 bits. Work that would establish it: A run and a kernel replay with longer texts.
- Not established: A device data text or a signature text holding a code unit outside the letters, the digits, the hyphen and the underscore (b64urlText's fourth conjunct), the padding = (code point 61) included, which isBase64URL removes before its test (package/script/helpers/iso/isoBase64URL.js 75-85): what the dependency accepts is not cited. Work that would establish it: The dependency pinned and cited, and cases with padding and with other units.
- Not established: An RP ID above 255 code units (rpIDText's first conjunct): the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in the longest domain name, of 253 characters. Work that would establish it: A run and a kernel replay with longer RP IDs.
- Not established: A code unit at or above 65536 in an RP ID (rpIDText's second conjunct): no JavaScript string holds one, since its units are 16-bit, and no case can. Work that would establish it: None.
- Not established: An expectedRPID array above 16 members (inDomain's bound on the array): the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer arrays.
- Not established: A credential.counter above 2 to the 53 minus 1 (9007199254740991, inDomain's bound on the stored counter): the theorems hold for every natural number, and the bound is where agreement with the library is claimed; up to it every integer is a JavaScript number exactly and the template at line 153 writes it in decimal, and above it a number need not be the integer the caller meant. Work that would establish it: An input kind for a JavaScript number with its comparisons and its decimal text stated, and cases above the bound.
- Not established: A credential.publicKey above 1024 bytes (inDomain's bound on the key): the theorems hold at every length, and the bound is where agreement with the library is claimed; it takes in an RSA key whose modulus is of 4096 bits and not one whose modulus is of 8192 bits or more, since an RSA key holds its modulus, which the check reads from it (package/script/helpers/iso/isoCrypto/verifyRSA.js line 17), and it takes in the far shorter EC2 and OKP keys. Work that would establish it: A run and a kernel replay with longer keys.
- Not established: A call that clause 0 leaves out by its conditions on the values and on the process: a value it calls a string that is a String object; an object among options, response, response.response, credential and advancedFIDOConfig that is a proxy, holds an accessor member or has a prototype other than Object.prototype; an Object.prototype that holds a member the platform did not give it; or a name of the module or a built-in name bound otherwise than the module's own lines and the platform bind it. Work that would establish it: A node whose clause 0 takes those calls, stated by the reads and the tests the cited lines make of such values.
- Not established: A call in which an answer of the parse, of the match or of the check is of another kind than clause 0 says, or in which a read the cited lines make of such an answer raises: clause 0 leaves such a call out. Work that would establish it: A node whose clause 0 takes those answers, stated by the reads and the tests the cited lines make of them.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
