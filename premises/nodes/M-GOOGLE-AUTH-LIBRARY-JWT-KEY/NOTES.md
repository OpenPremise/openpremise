# M-GOOGLE-AUTH-LIBRARY-JWT-KEY: google-auth-library's form test and key choice for a signed JWT

File: `grammar/GoogleAuthLibraryJwtKey.lean` (module `grammar.GoogleAuthLibraryJwtKey`, namespace
`Assure.GoogleAuthLibraryJwtKey`, no imports: core only). Library and releases: `CITATION.json` (npm
`google-auth-library` 9.15.1 and 10.9.1, each its own registry tarball). Proposed rows: `ROWS.json`, one per release,
both premised, none with an edge.

Surface: the first decision of `OAuth2Client.verifySignedJwtWithCertsAsync` (`package/build/src/auth/oauth2client.js`):
the cut of the JWT at its full stops, the test that it has three parts, the decode and the parse of the header and
of the payload with the truth test of each, the conversion of the header's member `kid` to a property key, and the
choice of the certificate by that key among the own properties of `certs`, up to the test of the header's member
`alg`. The method's text is byte-identical in the two releases (9.15.1 lines 648-754, 10.9.1 lines 685-791, compared
with `diff`), and so are the cited lines of `package/build/src/crypto/crypto.js` (9.15.1 22-32, 10.9.1 43-53); each
release carries its own citations at its own lines.

Cited files (sha256 recomputed with `sha256sum` on the unpacked tarballs; line counts with CPython 3.14.8):

| release | file | sha256 | lines |
|---|---|---|---|
| 9.15.1 | `package/build/src/auth/oauth2client.js` | `a24cc3c3ea79c57f5f95c3fdc8f34d694b9d10b266f267af3d1136cd15aec2d6` | 794 |
| 9.15.1 | `package/build/src/crypto/crypto.js` | `e9c84794462d77c57c87a9868419ee0c7bf8e48ce3e643d5ea5114c5f1061943` | 47 |
| 10.9.1 | `package/build/src/auth/oauth2client.js` | `af1aeb78dcd8ac899f157686f07c7b492131605fbf940909890fe9a4eeb90fe1` | 820 |
| 10.9.1 | `package/build/src/crypto/crypto.js` | `6ad5f7a8cb78d5cb988eaa4232742f0614aef20ec694e91c04846d189288b715` | 54 |

Artefacts: 9.15.1 tarball sha256 `32fe2b64b2e8acebd08536935c13ce0c2a63e656f92964f74d1f5c93e5860d30`, 10.9.1 tarball
sha256 `499530b85428ea27785a8ea1772458d6b821d2c917cbc1ae8f8843dca9b5327a`; the URL and the registry's integrity
string of each are in `CITATION.json`, copied from the registry record's fields.

## The statement

Each clause is followed by its lines, 9.15.1 then 10.9.1, of `package/build/src/auth/oauth2client.js` unless a file
is named. In `CITATION.json` the lines are the citations.

0. The statement speaks of a call verifySignedJwtWithCertsAsync(jwt, certs, requiredAudience, issuers, maxExpiry) on an OAuth2Client as its constructor returns it from no argument, in a Node.js process with no global window, so that the method's call of createCrypto() returns a NodeCrypto. The method is async, so where a clause says an exception is raised or leaves the call, the promise the call returns is rejected with it. jwt is a string, taken as its UTF-16 code units; certs is a plain object whose own properties are data properties holding strings, as Object.fromEntries makes one from pairs of strings with distinct keys; requiredAudience, issuers and maxExpiry are any values, and no exit of this statement reads them, the method replacing a falsy maxExpiry by the default and nothing more. The decode (crypto.decodeBase64StringUtf8 on a part) and the parse (JSON.parse on a decoded text, with the reads the method makes of the value it returns: its truth value, and the conversion of its member kid to a property key) are taken as given, the decode is taken to return, and so is JSON.stringify of the header where clause 7 writes it. The decode gives one part one answer at both of its calls, and the parse gives one decoded text one answer at both of its calls. Clauses 1 to 8 stand in the order the call runs them, and each of clauses 2 to 8 speaks only of a call that no earlier clause has ended; the statement ends where the call reaches the test of the header's member alg, and what the method does from there is outside it. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (648-652; build/src/crypto/crypto.js 22-32; 10.9.1: 685-689; build/src/crypto/crypto.js 43-53.)
1. The JWT is cut at every full stop, as jwt.split('.') cuts a string at each code unit 46, and when that does not give exactly three parts an Error is raised whose message is 'Wrong number of segments in token: ' followed by the JWT. (653-656; 10.9.1: 690-693.)
2. Otherwise, when the parse of what the first part decodes to raises, that exception leaves the call, its message replaced, where it is an instance of Error, by the text "Can't parse token envelope: " followed by the first part, then a quote, a colon and a space, then the exception's own message. (661-669; 10.9.1: 698-706.)
3. Otherwise, when the parsed header is falsy (null, false, a zero or the empty string), an Error is raised whose message is "Can't parse token envelope: " followed by the first part. (670-672; 10.9.1: 707-709.)
4. Otherwise, when the parse of what the second part decodes to raises, that exception leaves the call, its message replaced, where it is an instance of Error, by the text "Can't parse token payload '" followed by the first part, which writes neither the second part nor the exception's own message. (673-681; 10.9.1: 710-718.)
5. Otherwise, when the parsed payload is falsy, an Error is raised whose message is "Can't parse token payload: " followed by the second part. (682-684; 10.9.1: 719-721.)
6. Otherwise, when converting the header's member kid to a property key raises, that exception leaves the call before certs is looked at, and it is a TypeError where the member is an object whose conversion to a primitive gets a primitive from neither its toString nor its valueOf, or an array holding such an object. (685; 10.9.1: 722.)
7. Otherwise, when certs has no own property of that key (a key undefined where the header has no member kid, a header that is a number, a string, true or an array included, and an inherited name such as constructor included), an Error is raised whose message is 'No pem found for envelope: ' followed by JSON.stringify of the header. (685-688; 10.9.1: 722-725.)
8. Otherwise the certificate is certs[envelope.kid], the value of that own property, and the call goes on to the test of the header's member alg with it, the third part, which the method takes as the signature, having decided no clause. (658 and 689; 10.9.1: 695 and 726.)

### Where the statement differs from the draft it was written from

- Every message is quoted as its source line gives it, where the draft named a line; no clause names a line.
  The six messages, 9.15.1 lines (10.9.1 lines):
  - clause 1, line 655 (692): `throw new Error('Wrong number of segments in token: ' + jwt);`
  - clause 2, line 666 (703): ``err.message = `Can't parse token envelope: ${segments[0]}': ${err.message}`;``
  - clause 3, line 671 (708): `throw new Error("Can't parse token envelope: " + segments[0]);`
  - clause 4, line 678 (715): ``err.message = `Can't parse token payload '${segments[0]}`;``
  - clause 5, line 683 (720): `throw new Error("Can't parse token payload: " + segments[1]);`
  - clause 7, line 687 (724): `throw new Error('No pem found for envelope: ' + JSON.stringify(envelope));`
- Clause 4: the draft said the replaced message "writes the first part and not the second". The source's template
  at line 678 (715) also drops the exception's own message (unlike line 666's, which keeps it after `': `), and
  writes a quote, not a colon, after the word payload. The clause now says it writes neither the second part nor
  the exception's own message.
- Clause 0: "the `createCrypto()` of line 649" is "the method's call of `createCrypto()`"; "lines 650-652 replacing"
  is "the method replacing"; "the call reaches line 690" is "the call reaches the test of the header's member alg";
  and "the reads the cited lines make" of the value the parse returns is "the reads the method makes", since a
  clause names no line.
- Clause 8: "goes on to line 690" is "goes on to the test of the header's member alg", and "which line 658 takes as
  the signature" is "which the method takes as the signature".
- No clause was moved to Not established: clause 0 sets the scope and separates no outcome, and each of clauses 1
  to 8 separates outcomes that an input in the domain reaches.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from build/src/auth/oauth2client.js 648-656, 658-658 and 661-689 and build/src/crypto/crypto.js 22-32 of the pinned 9.15.1 archive, comment-only and blank lines apart; the lines given are that release's, and each range the node cites of it is cited at the like range of 10.9.1, where it is the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call verifySignedJwtWithCertsAsync(jwt, certs, requiredAudience, issuers, maxExpiry) on an OAuth2Client as its constructor returns it from no argument," | condition, explicit: what the call is handed, and the process (the Node runtime, with no global window) | oauth2client.js 648-652 opens the method |
| 1, last part | "so that the method's call of createCrypto() returns a NodeCrypto." | shown, for the lines; that the call returns a NodeCrypto follows from those lines together with this sentence's condition that the process has no global window | oauth2client.js 648-652, crypto.js 22-32 |
| 2, first part | "The method is async, so where a clause says an exception is raised or leaves the call, the promise the call returns is rejected with it." | shown, that the method is declared async; that a throw in such a function rejects its promise is the runtime's own | oauth2client.js 648-652 |
| 2, second part | "jwt is a string, taken as its UTF-16 code units;" | condition, what the call is handed |  |
| 2, last part | "requiredAudience, issuers and maxExpiry are any values, and no exit of this statement reads them," | shown, for the lines the node cites of the method up to the statement's end; of the three values it leaves no call out | oauth2client.js 648-652, 653-656, 661-669, 670-672, 673-681, 682-684, 685-688, 689-689 |
| 3 | "The decode (crypto.decodeBase64StringUtf8 on a part) and the parse (JSON.parse on a decoded text," | treatment, the calls are at oauth2client.js 661-669, 673-681 and 685-688 |  |
| 4 | "The decode gives one part one answer at both of its calls," | condition, what an answer is; the two calls of each are at oauth2client.js 661-669 and 673-681 |  |
| 5, first part | "Clauses 1 to 8 stand in the order the call runs them," | treatment |  |
| 5, last part | "the statement ends where the call reaches the test of the header's member alg," | treatment |  |
| 6 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- A string, a part, a decoded text, a key and a certificate are `List Nat`, UTF-16 code units; the full stop is 46.
  `certs` is `List (List Nat × List Nat)`, the (key, certificate) pairs in the order the case gives them.
- `Parsed` (`raised`, `value truthy kid`), `Params` (`decode`, `parse`), `Asks` (each as `Option`), `Outcome`
  (`wrongSegments`, `envelopeUnparsed first`, `envelopeFalsy first`, `payloadUnparsed first`, `payloadFalsy second`,
  `kidRaised`, `noPem`, `keyFound cert`), as signed; `Parsed` and `Outcome` derive `Repr` and `DecidableEq`.
- `Cut3 jwt a b c`: `jwt = a ++ 46 :: (b ++ 46 :: c) ∧ 46 ∉ a ∧ 46 ∉ b ∧ 46 ∉ c` (clause 1).
- The Prop `FindsPem P jwt certs : Outcome → Prop` is an inductive family with one constructor per exit, each with
  its clause number in its doc comment, each carrying that exit's test and the passing of every earlier test:
  `wrongSegments` (`¬ ∃ a b c, Cut3 jwt a b c`), `envelopeUnparsed`, `envelopeFalsy`, `payloadUnparsed`,
  `payloadFalsy`, `kidRaised`, `noPem` (`∀ e ∈ certs, e.1 ≠ k`), `keyFound`
  (`certs = pre ++ (k, cert) :: post ∧ ∀ e ∈ pre, e.1 ≠ k`). The decode of a part is `P.decode a` and the parse of
  the header `P.parse (P.decode a)`. Where the parse gave a false value its key is bound and not read. The Prop
  calls neither the program's cut nor its lookup.
- The program `findPem` follows lines 653-689 (10.9.1: 690-726) in their order: `splitDots` (the cut, structural
  recursion on the list, `[[]]` for the empty list), the match on exactly three parts (the count), the header's
  decode and parse, its truth test, the payload's decode and parse, its truth test, the key (`none` is the raise of
  clause 6), `certFor` (structural recursion, the first entry whose key equals the question: the own-property test
  and the read of the certificate), the certificate. The third part is matched and not read.
- Helper lemmas (not among the acceptance names): `splitDots_ne_nil`, `splitDots_no46`, `joinDots_splitDots` (with
  `joinDots`, the parts joined by 46), `splitDots_of_no46`, `splitDots_append`, `splitDots_eq3`
  (`splitDots jwt = [a, b, c] ↔ Cut3 jwt a b c`), `splitDots_length` (`(splitDots l).length = l.count 46 + 1`),
  `certFor_some`, `certFor_none`, `ask_mem`.
- The file holds no double quote at all; the model needs none as a character. No `set_option`, no attribute, no
  instance declaration; every definition is by structural recursion or is non-recursive.

## Theorems (all in `Assure.GoogleAuthLibraryJwtKey`; binders `(P : Params) (Q : Asks) (jwt : List Nat) (certs : List (List Nat × List Nat))`)

All closed; none is left open. Axioms: none beyond propext, Quot.sound and Classical.choice (the gate's report lists
each certificate's axioms).

```lean
theorem findPem_iff (o : Outcome) : findPem P jwt certs = o ↔ FindsPem P jwt certs o
theorem findPemAsked_sound (o : Outcome) (h : findPemAsked Q jwt certs = some o) (hA : Agrees Q P) :
    findPem P jwt certs = o
theorem findPemAsked_total : findPemAsked P.asks jwt certs = some (findPem P jwt certs)
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
theorem findPemRun_sound (decode : List (List Nat × List Nat)) (parse : List (List Nat × Parsed)) (o : Outcome)
    (h : findPemRun jwt certs decode parse = some o) (hC : Covers decode parse P) :
    findPem P jwt certs = o
theorem wrongSegments_iff : findPem P jwt certs = Outcome.wrongSegments ↔ jwt.count 46 ≠ 2
theorem payloadUnparsed_first (s : List Nat) (h : findPem P jwt certs = Outcome.payloadUnparsed s) :
    ∃ b c, Cut3 jwt s b c
theorem keyFound_mem (cert : List Nat) (h : findPem P jwt certs = Outcome.keyFound cert) :
    ∃ k, (k, cert) ∈ certs
theorem keyFound_key (cert : List Nat) (h : findPem P jwt certs = Outcome.keyFound cert) :
    ∃ a b c k, Cut3 jwt a b c ∧ P.parse (P.decode a) = Parsed.value true (some k) ∧ (k, cert) ∈ certs
theorem signature_part_unread (a b c c' : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) (hc : 46 ∉ c) (hc' : 46 ∉ c') :
    findPem P (a ++ 46 :: (b ++ 46 :: c)) certs = findPem P (a ++ 46 :: (b ++ 46 :: c')) certs
```

`payloadUnparsed_first` and `keyFound_key` are proved through `findPem_iff`; `keyFound_mem` from `keyFound_key`.
`findPem_iff`, `findPemAsked_total` and `wrongSegments_iff` carry no hypothesis. `findPemAsked_sound` carries one
on the parameters, `hA : Agrees Q P`, and `findPemRun_sound` one, `hC : Covers decode parse P`, each written in
the theorem; `signature_part_unread` carries four on the parts it joins into its input, `ha`, `hb`, `hc` and
`hc'`, each that the part holds no 46; in the ten statements above every other hypothesis, each named `h`, is on
what `findPem`, `findPemAsked`, `findPemRun` or `ask` returns. No join or named theorem assumes `inDomain`.

## Interface for the conformance run

- `findPemAsked Q jwt certs : Option Outcome` reads `Q.decode` on the first part only after the count passed,
  `Q.parse` on that answer next, `Q.decode` on the second part only where the header's value is true, `Q.parse` on
  that answer next, and nothing after it. A read giving `none` gives `none`.
- `findPemRun jwt certs decode parse := findPemAsked { decode := ask decode, parse := ask parse } jwt certs`, exactly
  as signed; `ask` is the first row whose key equals the question, no row `none`, no default. Every definition it
  reaches (`findPemAsked`, `ask`, `splitDots`, `certFor`) is by structural recursion or is non-recursive.
- The entry point takes the JWT and the strings of `certs` as `List Nat` of UTF-16 code units and the parse's
  answers as this unit's `Parsed`, and decodes nothing. This differs from the shared list of plain data (lists of
  naturals, naturals, booleans, options, pairs and lists of them) only in `Parsed`, the unit's own small inductive
  kind for a parameter's answer, which the signature names.
- `findPemAsked_sound`, `findPemAsked_total` and `findPemRun_sound` are closed.

### From a call to the entry point's arguments

- The JWT: its code units by `charCodeAt`. `certs`: the case's pairs, each string as its code units, in the order the
  case gives them (the call's object made by `Object.fromEntries` from them, so that a key `__proto__` is an own
  property).
- A decode row: the part and the text the class's own decode returned, each as code units.
- A parse row: the text, and `Parsed.raised` where the engine's parse raised; else `Parsed.value` with the value's
  truth value by `!` and, for a true value, `some` of the code units of `String(value.kid)`, or `none` where that
  conversion raised, the record keeping beside the row the class and the message of what it raised. For a false
  value the key is recorded `none` and is read by no clause.

### From the library's observed outcome to a constructor (by exact class and message, never by subclass; no constructor is chosen from the recorded tables alone)

- `wrongSegments`: exactly `Error` with the message `'Wrong number of segments in token: ' + jwt`.
- `envelopeUnparsed a`: the very exception the recorded parse raised (for `JSON.parse`, of class exactly
  `SyntaxError`), with the message ``Can't parse token envelope: ${a}': ${m}`` where m is the message the recorder saw.
- `envelopeFalsy a`: exactly `Error` with the message `"Can't parse token envelope: " + a`.
- `payloadUnparsed a`: the very exception the recorded parse of the second part raised, with the message
  ``Can't parse token payload '${a}`` for the first part a.
- `payloadFalsy b`: exactly `Error` with the message `"Can't parse token payload: " + b` for the second part b.
- `kidRaised`: an exception of exactly the class and the message that the parse recorder's own conversion of that
  member raised (in every class of clause 6, exactly `TypeError`), raised at line 685 (10.9.1: 722) as the record of
  the exception's own frame shows, with no call of the recorder of `verify`.
- `noPem`: exactly `Error` with the message `'No pem found for envelope: ' + JSON.stringify(header)`, the header
  written by the run's own `JSON.stringify` of the recorded value.
- `keyFound c`: one call of the recorder of `verify` whose first argument is c, preceded by one call of the recorder
  of `joseToDer` where the header's member `alg` is the text `ES256` and by none where it is not, after which the
  call is rejected with the `Error` of line 695 (10.9.1: 732), `'Invalid token signature: ' + jwt`. Any other
  observation is no constructor and no agreement.

## The domain

`inDomain jwt certs` is written as signed, with its doc comment: the JWT at most 8192 code units; `certs` at most 16
entries with distinct keys, each key at most 256 code units and each certificate at most 8192; every code unit below
65536. It reads the input alone. No join or named theorem assumes it: the theorems hold at every input, and the
domain is where agreement with the library is claimed. Each conjunct has its Not established item below. The
surface's one threshold is the count of full stops, two (cases at one, two and three are the case list's, a later
commit).

## Tools

- The full stop's code unit 46 and the bound 65536 (one past the largest UTF-16 code unit) were recomputed with
  CPython 3.14.8 (`python3.14`, version line `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`): `ord('.')` and
  `0x10000`; the same interpreter's `str.split` gave one empty part for the empty string and three for `..`, as
  `splitDots` does. The statement of `wrongSegments_iff` holds one more literal, 2, the count of full stops in a
  JWT of three parts, and the statement of the helper theorem `splitDots_length` holds the literal 1 (the count of
  parts is the count of 46 plus 1); these and the domain's bounds (8192, 16, 256) are given, not computed. By a
  search of the Lean file outside its comments, the numerals that stand as tokens of their own are 46, 8192, 65536,
  16, 256, 1 and 2 and no other; the field indices `.1` and `.2` and the digits inside names are not numerals of
  that kind and are not counted.
- Line counts and file digests: CPython 3.14.8 and `sha256sum` over the unpacked tarballs. Row ids: the tree's own
  `content_key` in `ci/tools/tree_check.py`, run under CPython 3.14.8 with `-I -B`.
- No table was transcribed by hand from a data file. Nothing in the Lean file or here was computed with the
  library's own runtime.

## Limits

- Not established: the decode (a parameter): what Node's Buffer.from(part, 'base64') accepts (both base64 alphabets, padding, characters it skips) and what toString('utf-8') makes of bytes that are not UTF-8; its body is build/src/crypto/node/crypto.js lines 37-39 in both releases, which no clause cites. Work that would establish it: a model of Node's lenient base64 decoder and of its UTF-8 text decode at a pinned Node release; the tree's base64 and UTF-8 nodes state the standards' forms, not this decoder.
- Not established: that the decode returns: a raise inside the decode would leave the call through the handler of build/src/auth/oauth2client.js lines 664-669 or 676-681 (10.9.1: 701-706 or 713-718), as a raise of the parse does, and clauses 2 and 4 speak of the parse alone, the model's decode answering a text and never raising; Buffer.from of a string inside the domain's size is not known to raise. Work that would establish it: a cited reading of Node's Buffer.from for strings at the pinned release, or an answer that raises and cases.
- Not established: the parse (a parameter): which texts JSON.parse refuses, the value it returns, that value's truth value, and the property key of its member kid (the engine's ToPropertyKey: a string as itself, a number in the engine's decimal form, null, true and false as their names, an absent member as undefined, an object or array through its conversion to a primitive); the cited lines call it at 662 and 674 (10.9.1: 699 and 711) and read its value at 670, 682, 685 and 689 (10.9.1: 707, 719, 722 and 726). Work that would establish it: a model of ECMA-262's JSON.parse over the tree's JSON nodes, and of ToPropertyKey over its values.
- Not established: the conversions and the truth value: the method converts the member kid to a key twice, at line 685 and again at line 689 (10.9.1: 722 and 726), and the run's recorder converts it a third time, when the parse returns, which is where a row's key comes from; a row's truth value is likewise the recorder's own ! of the value and no reading of lines 670 and 682 (10.9.1: 707 and 719); the model takes one conversion and one truth value, and for a value JSON.parse returns they all agree. Work that would establish it: a statement that ToPropertyKey of such a value is a function of the value, or recording from the engine's own call events.
- Not established: a key conversion that raises anything but that TypeError: an array nested deep enough can exhaust the engine's stack inside its own conversion, which raises a RangeError, and the model has one outcome for a raise, kidRaised, which the run reads by the class and message its recorder's conversion raised. Work that would establish it: an answer that carries the class of the raise, and cases at the depth where the pinned engine gives up.
- Not established: a parse exception that is not an instance of Error: its message is not replaced; JSON.parse raises a SyntaxError, and the model has one outcome for a raise. Work that would establish it: an answer for a raise of another kind and cases with a parse replaced.
- Not established: the message tails the model does not carry: the parse's own message at the end of clause 2's text, JSON.stringify of the header in clause 7's, and the engine's text of clause 6's TypeError. Work that would establish it: the parse's messages and the engine's serializer as data, and fields on the outcomes.
- Not established: that the serializer returns: JSON.stringify of the header at line 687 (10.9.1: 724) is taken to return a text; no cited line bounds the header's depth, and on a header nested deep enough the engine may raise a RangeError there in place of clause 7's Error. Work that would establish it: a cited reading of the pinned engine's serializer for a value JSON.parse returned inside the domain's size, or a case at the deepest header the domain's JWT can hold.
- Not established: a jwt that is not a string: the caller passes any truthy value, a value with no split raises TypeError at line 653 (10.9.1: 690), and the model's input type holds UTF-16 code units only (List Nat). Work that would establish it: an input kind for it and cases.
- Not established: a certs that is not a plain object of string data properties: an array, a Map, an object with accessor properties or with a prototype of its own, or values that are not strings, which the model's input type, a list of pairs of code-unit lists, cannot hold. Work that would establish it: an input kind for it and cases.
- Not established: the browser path: where a global window has a defined crypto.subtle, createCrypto returns a BrowserCrypto whose decode is not read (build/src/crypto/browser/crypto.js). Work that would establish it: a reading of that file in both releases and a second statement for that case.
- Not established: that the run observes the decode, the parse and clause 8's certificate by putting recording functions in the places of NodeCrypto.prototype.decodeBase64StringUtf8, the global JSON.parse, NodeCrypto.prototype.verify (build/src/crypto/node/crypto.js lines 25-30, called at build/src/auth/oauth2client.js line 693, 10.9.1: 730) and formatEcdsa.joseToDer, the joseToDer of the module ecdsa-sig-formatter that build/src/auth/oauth2client.js line 20 (10.9.1: 20) requires as formatEcdsa, after import, no argument of the constructor or of the call carrying any of them, which changes nothing only if the method reads them where the run replaced them; and a process in which any of them was replaced otherwise, or in which String.prototype.split or Object.prototype.hasOwnProperty was replaced. Work that would establish it: recording from the engine's own call events.
- Not established: the conversion at line 691 (10.9.1: 728), joseToDer of ecdsa-sig-formatter (another distribution, named in package.json line 21 of 9.15.1 and line 25 of 10.9.1), which a header whose member alg is the text ES256 sends the third part through before verify is called: its own behaviour, what it makes of the third part and whether it raises, is not modelled here, and the run's recorder in its place returns a fixed buffer and observes none of it. Work that would establish it: the node of the signature step, which states that conversion.
- Not established: a client built otherwise than from no argument, or an instance of a subclass that defines the method anew: lines 648-689 (10.9.1: 685-726) read no property of the instance (line 651, 10.9.1: 688, reads the static member OAuth2Client.DEFAULT_MAX_TOKEN_LIFETIME_SECS_ of the class), and every case builds the client from no argument. Work that would establish it: a cited reading of the constructor in both releases and cases on a client built from options.
- Not established: the caller, OAuth2Client.verifyIdTokenAsync at build/src/auth/oauth2client.js lines 503-510 (10.9.1: 536-543): its guard at 504-506 (10.9.1: 537-539), the certificate fetch at 507 (10.9.1: 540) and its cache, and the arguments it passes at 508 (10.9.1: 541). Work that would establish it: a node for the fetch and its cache, and a node for the caller composed with this one by a theorem that puts the fetched map in the place of certs.
- Not established: the rest of the method, from line 690 (10.9.1: 727): the conversion for ES256 and the signature check at 690-696, the claim tests at 697-752 and the value returned at 753 (10.9.1: 727-733, 734-789 and 790). Work that would establish it: a node for each, composed with this one at clause 8's outcome.
- Not established: the engine's own rules, which clauses 0 to 8 state or lean on and no cited line carries: that split with a one-unit separator cuts at every occurrence, that length counts the parts, that hasOwnProperty converts its argument to a key before it reads its receiver and sees own properties only, that ! reads a value's truth value, and how a template literal writes its parts; the library's own metadata allows Node 14 and later in 9.15.1 and Node 18 and later in 10.9.1 (package.json line 7 in each). Work that would establish it: a cited reading of ECMA-262 at the edition the pinned Node implements, or the run repeated on each Node release.
- Not established: a JWT above 8192 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: a code unit of 65536 or more, in the JWT, a key or a certificate: a JavaScript string holds none, and no case can hold one. Work that would establish it: none for a string; the model's type is wider than the input.
- Not established: a certs of more than 16 entries: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with more entries.
- Not established: a key above 256 code units, or a certificate above 8192: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: two entries of certs with one key: an object holds one own property of a key, Object.fromEntries keeps the last, and no case can hold two. Work that would establish it: none for an object; the model's list is wider than the input, and its lookup takes the first.
- Not established: a decode or a parse that gives one text two answers at its two calls: clause 0 leaves it out, each of the model's two parameters being one function of the text, which the entry point reads from one table. Work that would establish it: a parameter for each of the two calls, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
