# M-JWT-DECODE: a Lean model of jwt-decode's `jwtDecode`, the outcome of a call

File: `grammar/JwtDecode.lean` (module `grammar.JwtDecode`, namespace `Assure.JwtDecode`, no imports: core only).
Library and release: `CITATION.json` (npm `jwt-decode` 4.0.0, the registry tarball, the cited files
`package/build/cjs/index.js`, `package/package.json` and `package/build/cjs/package.json`). Proposed rows:
`ROWS.json`.

Surface: when `jwtDecode` of the package's `require` entry, `build/cjs/index.js`, returns a value and what it
throws otherwise: the kind test of its first argument, the default of its second argument and the one member of it
that is read, the selection of one dot-separated part of the text, the two replacements and the length test with its
padding in the helper `base64UrlDecode`, the base64 decoding in the helper `b64DecodeUnicode` with its percent text
and the fallback to the plain decoding, and the JSON parse of what was decoded. The call checks no signature and
reads no part but the one it selects.

## The statement

A text is a JavaScript string, a list of UTF-16 code units. In the parenthesis that ends a clause, a range with no
file named is of `package/build/cjs/index.js` (sha256
`00c73a8f471d530b034d6337db03a0667ab8047a37bbd32e8130b9c49647bc42`, 62 lines); `package.json` is
`package/package.json` (sha256 `15cc76bd7effa3c5ce634c178e22cbfa76de58fa8ab7bef96d6ca2f53912df37`, 81 lines) and
`build/cjs/package.json` is `package/build/cjs/package.json` (sha256
`e78adbbbe5741f27e8d900be349911234c1ae45c20a3f2fa293e2c8e5abf3c31`, one line). The clause texts are exactly those
of `CITATION.json`.

0. The statement speaks of a call jwtDecode(token, options) of the function the package's require entry exports,
   loaded from the unpacked tarball into a Node.js process in which no global, no built-in prototype and no member
   of Object.prototype or Array.prototype has been added to or replaced; a recording function that stands in the
   place of `atob`, `decodeURIComponent` or `JSON.parse`, calls it with the arguments it was given and hands back
   what it returned or threw, is no replacement in this sense. The first argument is taken by its kind: a primitive
   string, or any value whose typeof is not "string". The second argument is taken by what the call reads of it: a
   value that counts as false (it is left out, or is undefined, null, false, a number zero of either sign, NaN, a
   BigInt zero or the empty string); a value whose member header, own or inherited, is exactly true; or a value that
   counts as true and whose member header is anything else, absent included; the member header is read once, and is
   the value's own data member where it has one and otherwise the data member of the nearest object of its prototype
   chain that has one, the read never going through a getter or a proxy. What the base64 decoder atob, the percent
   decoder decodeURIComponent and the JSON parser JSON.parse answer for a text is taken as given, each read by its
   global name at the call; the JSON parser's returned value is taken as `JSON.stringify` writes it. The base64 decoder gives one text one answer at each of its calls. The error class
   of clauses 1, 3, 5, 7 and 9 is the package's own InvalidTokenError, a subclass of Error with no constructor of
   its own whose prototype is given the name "InvalidTokenError", and the text of each such error is the message it
   is built with. Clauses 1 to 10 stand in the order the call runs them; each of clauses 2 to 10 speaks only of a
   call that no earlier clause has ended; clauses 2, 4, 6 and 8 end no call and say what a later clause reads. Each
   sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer
   the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of
   calls of which each is so, and says nothing of any other call. (4-7, 38, 42-43 and 61-62; `package.json` 6 and
   15-17; `build/cjs/package.json` 1.)
1. When the first argument's typeof is not "string", an InvalidTokenError is thrown with the message "Invalid token
   specified: must be a string", whatever the second argument is, and nothing else is read. (39-41.)
2. Otherwise a second argument that counts as false is replaced by an empty object, and the index of the part is 0
   when its member header is exactly true and 1 otherwise, the part's number in every later message being that
   index plus one. (42-43.)
3. The text is split at every dot, the code unit 46, into the pieces between them, and when there is no piece at the
   index, which happens exactly when the index is 1 and the text holds no dot, an InvalidTokenError is thrown with
   the message "Invalid token specified: missing part #2". (44-47.)
4. The selected piece, the part, has every "-" (45) replaced by "+" (43) and every "_" (95) by "/" (47), and the
   length the next clause tests is that of the replaced text in code units. (17-19.)
5. When that length leaves remainder 1 on division by 4, base64UrlDecode throws an Error with the message "base64
   string is not of the correct length", jwtDecode catches it and throws in its place an InvalidTokenError with the
   message "Invalid token specified: invalid base64 for part #N (base64 string is not of the correct length)" for
   the part's number N, and no parameter is asked. (19-30 and 48-54.)
6. Otherwise the replaced text is padded with nothing for remainder 0, with "==" for remainder 2 and with "=" for
   remainder 3, and the padded text is the one question every later ask of the base64 decoder puts. (19-27.)
7. When the base64 decoder raises on the padded text, the handler in base64UrlDecode asks it the same question
   again, and when that raises too, its exception leaves base64UrlDecode and jwtDecode throws an InvalidTokenError
   with the message "Invalid token specified: invalid base64 for part #N (M)" for the part's number N and that
   exception's message M. (8-9, 31-36 and 48-54.)
8. When the base64 decoder returns a text, the percent decoder is asked the text b64DecodeUnicode builds from it, in
   which every code unit but a line terminator (10, 13, 8232 and 8233, which the pattern's dot does not match and
   which stay as they are) is written as "%" and its hexadecimal value in upper case with a zero in front where it
   has one digit, and the decoded text is the percent decoder's answer when it returns and, when it raises, the
   base64 decoder's answer to the same question asked again by the handler in base64UrlDecode. (8-15 and 31-36.)
9. When the JSON parser raises on the decoded text, an InvalidTokenError is thrown with the message "Invalid token
   specified: invalid json for part #N (M)" for the part's number N and the parser's message M. (55-60.)
10. Otherwise the call returns the JSON parser's value unchanged. (55-57.)

### The four fixed messages and the inner message, exactly as the cited lines give them

- line 40: `Invalid token specified: must be a string`
- line 46: `` `Invalid token specified: missing part #${pos + 1}` ``, which clause 3 reaches only with `pos` equal to 1
- line 53: `` `Invalid token specified: invalid base64 for part #${pos + 1} (${e.message})` ``
- line 59: `` `Invalid token specified: invalid json for part #${pos + 1} (${e.message})` ``
- and the inner message of line 29: `base64 string is not of the correct length`

### Where the statement differs from the draft it was written from

The draft was checked against the bytes of `build/cjs/index.js` and agrees with them on every behaviour; nothing in
the source contradicted it. The differences found are listed below:

- Each clause's text names no line: "the message of line 40", "the message built at line 46", "the message built at
  line 53", "the message built at line 59" and "the Error of line 29" are replaced by the class name
  (`InvalidTokenError`) and the quoted messages. Lines 40 and 29 give their text whole and the clauses quote it so.
  Lines 46, 53 and 59 give templates: where the template holds the part's number the clauses write `#2` (clause 3) or
  `#N` (clauses 5, 7 and 9), and where it holds the caught exception's message they write `(M)` (clauses 7 and 9) or
  the text of line 29 in brackets (clause 5). "The handler at line 34" (clause 7) becomes "the handler in
  base64UrlDecode", and "asked again at line 35" (clause 8) becomes "asked again by the handler in
  base64UrlDecode"; "the text lines 9-15 build" becomes "the text b64DecodeUnicode builds"; in clause 0, "what lines
  42-43 read" becomes "what the call reads", and the read of the member header is said once, without the line.
- Clause 5 names the two functions where the draft named the catch by its line: the throw at line 29 stands before
  the `try` of `base64UrlDecode` (lines 31-36), so it is not caught there, and is caught by the `try` of `jwtDecode`
  (lines 49-54).
- Clause 0 says that each parameter is read by its global name at the call (line 9 calls `decodeURIComponent` and
  `atob`, line 35 `atob` and line 56 `JSON.parse`, each by its global name; those three lines stand in no range
  cited under clause 0 and are inside the ranges cited under clauses 7 to 10), and cites one more range than the
  draft named, line 1 of `build/cjs/package.json`, the file that makes the cited file a CommonJS module
  (`{"type": "commonjs"}`), since the draft's clause 0 rests on it.
- Clause 0 says the error's text "is the message it is built with": lines 4-5 give the class no constructor, so
  `Error`'s own takes the one argument as the message.
- Clause 0 names the first argument `token`, the name line 38 gives it, where the draft wrote `t`.
- Clause 0 drops the draft's words "the one that read finds" and "whatever a prototype of it holds under that name"
  from the sentence on the read of the member header; the sentence keeps that the read finds the value's own data
  member where it has one, and otherwise the data member of the nearest object of its prototype chain that has one.
- Clause 0 drops the draft's words "on the value or on that chain" after "a getter or a proxy", and joins that
  sentence to the one before it with a comma where the draft has a semicolon: the clause reads "that has one, the
  read never going through a getter or a proxy", with no place named, where the draft reads "that has one; the read
  never goes through".
- Clause 0 writes each parameter's global name beside it: the base64 decoder `atob`, the percent decoder
  `decodeURIComponent` and the JSON parser `JSON.parse`.
- Clause 0 names the error class `InvalidTokenError` and says what lines 4-7 make of it, a subclass of `Error` with
  no constructor of its own whose prototype is given the name "InvalidTokenError", where the draft said "the
  package's own, defined at lines 4-7".
- Clause 7 says that `jwtDecode` throws the `InvalidTokenError`, where the draft said that the exception "is caught
  at line 52": it is caught by the `try` of `jwtDecode` (lines 49-54), as in clause 5.
- Clauses 4, 6 and 8 put each single character or pair of characters in double quotes: "-", "+", "_", "/", "==",
  "=" and "%".
- No clause text holds a code mark (a backtick): each name or value the draft marks stands bare in the clause, or in
  double quotes as the item above says.
- Clauses 5, 7 and 9 add the letters N and M, which the draft's clauses do not hold: "for the part's number N" in
  all three, "that exception's message M" in clause 7 and "the parser's message M" in clause 9.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from build/cjs/index.js 4-15, 17-36 and 38-62 of the pinned 4.0.0 archive, with lines 1, 6 and 15 to 17 of the two package.json files the node cites.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call jwtDecode(token, options) of the function the package's require entry exports," | condition, explicit: the process (how the module is loaded, and that nothing of the platform is added to or replaced); the require entry is the one package.json names (its lines 15 to 17) | index.js 38-38 is the function's head; 61-62 its export |
| 1, last part | "a recording function that stands in the place of atob, decodeURIComponent or JSON.parse," | definition |  |
| 2 | "The first argument is taken by its kind: a primitive string, or any value whose typeof is not "string"." | condition, what the call is handed; it leaves no call out |  |
| 3, first part | "The second argument is taken by what the call reads of it:" | treatment |  |
| 3, second part | "the member header is read once," | shown | index.js 42-43 |
| 3, last part | "and is the value's own data member where it has one and otherwise the data member of the nearest object of its prototype chain that has one," | condition, what the call is handed |  |
| 4 | "What the base64 decoder atob, the percent decoder decodeURIComponent and the JSON parser JSON.parse answer for a text is taken as given," | treatment, that each is read by its global name where it is called is shown by index.js 8-15, 31-36 and 55-57 |  |
| 5 | "The base64 decoder gives one text one answer at each of its calls." | condition, what an answer is; the calls are at index.js 8-9 and 31-36 |  |
| 6, first part | "The error class of clauses 1, 3, 5, 7 and 9 is the package's own InvalidTokenError," | shown, the class and the throws stand in one module scope, and no cited line binds the name again | index.js 4-7, 39-41, 44-47, 48-54, 55-60 |
| 6, second part | "a subclass of Error with no constructor of its own whose prototype is given the name "InvalidTokenError"," | shown | index.js 4-7 |
| 6, last part | "and the text of each such error is the message it is built with." | condition, the runtime's own: what `Error` makes of the one argument, the class having no constructor of its own |  |
| 7 | "Clauses 1 to 10 stand in the order the call runs them;" | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Arg` (`str units` / `other`), `Opts` (`falsy` / `headerTrue` / `otherwise`), `Dec` (`ok s` / `raised msg`),
  `Parse` (`ok written` / `raised msg`), `Params` (fields `atob`, `uri`, `parse`), `Asks` (the same over `Option`),
  `Outcome` (`notString`, `missingPart part`, `invalidBase64 part detail`, `invalidJson part detail`,
  `returned written`), and `lengthMsg`, `hexDigit`, `hexAux`, `hexUnits`, `percentOf` (clauses 5 and 8).
- The program, `jwtDecode P a o`, from lines 39-60 in their order, with helpers of its own: `splitDot` (`split`,
  line 44, by structural recursion on the text), `partIndex` (`pos`, line 43), `urlReplace` (the two `replace`
  calls of line 18, by `List.map`), `padOut` (the `switch` of lines 19-30, a match on the remainder; `none` where
  line 29 throws) and `decodeStep` (the `try` and `catch` of `base64UrlDecode`, lines 31-36, with
  `b64DecodeUnicode`, lines 8-16: the decoder, then the percent decoder on `percentOf` of its text, and the decoder
  asked again on either raise).
- The Prop, `JwtDecodes P a o r`, an inductive relation, declared `inductive JwtDecodes (P : Params) : Arg → Opts →
  Outcome → Prop`: `P` is its one parameter, and the argument, the option and the outcome are its indices, so that
  `JwtDecodes P a o` has the type `Outcome → Prop`. It has one constructor per exit (`notString`, `missing`,
  `badLength`, `badBase64`, `badJson`, `returned`), each with its clause numbers in its doc comment, and three helper
  relations: `SelectedPart u o n part` (clauses 2 and 3: with `headerTrue` the part is `u.takeWhile (· != 46)`,
  number 1; otherwise `u = x ++ 46 :: y` with no dot in `x`, number 2, the part `y.takeWhile (· != 46)`), `Padded r t`
  (clause 6, by the remainder) and `Decoded P t d` (clause 8, its two shapes). The Prop writes the replacement of
  clause 4 as its own `List.map` term and calls only `percentOf` and `lengthMsg` of the given functions; it calls no
  function of the program. Clause 7's two asks of the decoder are one answer in the Prop, since `P.atob` is a
  function.
- `jwtDecodeAsked Q a o` (over `decodeAsked Q out`) follows the program's control flow: `Q.atob` on the padded text,
  `Q.uri` only where that returned a text, `Q.atob` on the same text again where the first answer was a raise or the
  percent decoder's answer was a raise, `Q.parse` only where the decoding returned; `none` wherever an answer read is
  `none`. Clauses 1, 3 and 5 read no parameter, so on those paths it returns `some` on every `Q`.
- `ask` (the first row whose key equals the question; no row, `none`), `jwtDecodeRun` (the three tables read by `ask`,
  then `jwtDecodeAsked`) and `inDomain` (exactly as given).
- Every definition the entry point reaches is by structural recursion or is not recursive: `splitDot` and
  `percentOf` on the text, `hexAux` on its fuel, `ask` on the table. No `partial`, no measure.
- The entry point's signature is this node's own: it takes `Arg`, `Opts`, texts as `List Nat` and tables whose
  answers are `Dec`, `Option (List Nat)` and `Parse`, and decodes nothing. This differs from an entry point over plain
  data alone (lists of naturals, naturals, booleans, options, pairs and lists of them) in that it names this node's own
  small inductive kinds `Arg`, `Opts`, `Dec` and `Parse`, each deriving `Repr` and `DecidableEq`.

## Outcomes as the caller of the real function observes them

Read by exact class and message, never by subclass, and never from the recorded tables:

- `notString`: a thrown value whose constructor is exactly the `InvalidTokenError` the module exports, with the
  message `Invalid token specified: must be a string`.
- `missingPart n`: exactly that class, with the message `` `Invalid token specified: missing part #${pos + 1}` ``
  that line 46 builds, `n` the number it writes.
- `invalidBase64 n d`: exactly that class, with the message
  `` `Invalid token specified: invalid base64 for part #${pos + 1} (${e.message})` `` that line 53 builds, `n` the
  number it writes and `d` the code units of the text inside its parenthesis.
- `invalidJson n d`: exactly that class, with the message
  `` `Invalid token specified: invalid json for part #${pos + 1} (${e.message})` `` that line 59 builds, the same
  reading.
- `returned w`: a returned value whose writing by `JSON.stringify` is the code units `w`.

From a call to the entry point's arguments: a first argument whose `typeof` is `"string"` is `Arg.str` of its code
units, and any other is `Arg.other`; a second argument that counts as false is `Opts.falsy`, one whose member
`header`, own or inherited, is exactly `true` is `Opts.headerTrue`, and any other is `Opts.otherwise`; each table is
the recorded rows of its parameter: for `atob` a returned text as `Dec.ok` of its code units and a raise as
`Dec.raised` of its message's code units; for `decodeURIComponent` a returned text as `some` of its code units and a
raise as `none`; for `JSON.parse` a returned value as `Parse.ok` of its writing's code units and a raise as
`Parse.raised` of its message's code units.

## Theorems (each over every input it names; the kernel's base set at most propext, Quot.sound, Classical.choice)

With `variable (P : Params) (Q : Asks) (a : Arg) (o : Opts)`:

```lean
theorem jwtDecode_iff (r : Outcome) : jwtDecode P a o = r ↔ JwtDecodes P a o r

theorem jwtDecodeAsked_sound (r : Outcome) (h : jwtDecodeAsked Q a o = some r) (hA : Agrees Q P) :
    jwtDecode P a o = r

theorem jwtDecodeAsked_total : jwtDecodeAsked P.asks a o = some (jwtDecode P a o)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem jwtDecodeRun_sound (atob : List (List Nat × Dec)) (uri : List (List Nat × Option (List Nat)))
    (parse : List (List Nat × Parse)) (r : Outcome) (h : jwtDecodeRun a o atob uri parse = some r)
    (hC : Covers atob uri parse P) : jwtDecode P a o = r

theorem notString_iff : jwtDecode P a o = Outcome.notString ↔ a = Arg.other

theorem missingPart_iff (n : Nat) :
    jwtDecode P a o = Outcome.missingPart n ↔
    n = 2 ∧ o ≠ Opts.headerTrue ∧ ∃ u, a = Arg.str u ∧ 46 ∉ u

theorem returned_parsed (w : List Nat) (h : jwtDecode P a o = Outcome.returned w) :
    ∃ d, P.parse d = Parse.ok w

theorem rest_ignored (x y c c' : List Nat) (hx : 46 ∉ x) (hy : 46 ∉ y) :
    jwtDecode P (Arg.str (x ++ 46 :: y ++ 46 :: c)) o = jwtDecode P (Arg.str (x ++ 46 :: y ++ 46 :: c')) o

theorem part_only (u u' : List Nat)
    (h : (o = Opts.headerTrue ∧ u.takeWhile (· != 46) = u'.takeWhile (· != 46)) ∨
      (o ≠ Opts.headerTrue ∧ ∃ x y x' y', 46 ∉ x ∧ 46 ∉ x' ∧ u = x ++ 46 :: y ∧ u' = x' ++ 46 :: y' ∧
        y.takeWhile (· != 46) = y'.takeWhile (· != 46))) :
    jwtDecode P (Arg.str u) o = jwtDecode P (Arg.str u') o
```

All of them close, the two stretch theorems included; there is no open goal. Helpers in the file: `splitDot_head`,
`splitDot_nodot`, `splitDot_append`, `dot_split`, `select_some`, `select_none`, `selected_spec`, `missing_spec`,
`padOut_none`, `padOut_some`, `decodeStep_ok`, `decodeStep_raised`, `jwtDecodes_of`, `jwtDecode_of`,
`decodeAsked_sound`, `decodeAsked_total` and `jwtDecode_piece` (the call on a string reads the text only through the
piece at the index). The join carries no hypothesis on the input, so the domain needs no theorem of its own. The
join carries no hypothesis about a parameter either. The hypotheses about the parameters are written in the
theorems that need them: `hA : Agrees Q P` in `jwtDecodeAsked_sound` and in its helper `decodeAsked_sound`, and
`hC : Covers atob uri parse P` in `jwtDecodeRun_sound`. No join carries a hypothesis about a parameter's table, so
there is no second named predicate.

## Parameters (each a Not established item below)

`Params.atob` (the platform's `atob`, asked in `b64DecodeUnicode` and again in the handler of `base64UrlDecode`),
`Params.uri` (`decodeURIComponent`, asked only after the decoder returned) and `Params.parse` (`JSON.parse`, asked
only after the decoding returned). Their own source is the platform's; no file of the tarball holds it.

## The domain

`inDomain a o`: a string first argument has at most 4096 code units, each below 65536; a first argument that is not
a string, and the second argument, are not bounded. It reads the input alone. Two conjuncts, each with its Not
established item below. The thresholds of the surface inside the domain: the replaced part's length against the
multiples of 4 (clause 5 against clause 6), the member header against exactly `true` (clause 2), and the length of a
code unit's hexadecimal text (15, written `0F`, against 16, written `10`, clause 8). No case list is written by this
commit.

## Constants and tools

`lengthMsg` was recomputed with Python 3.14.8 (`python3.14 --version`: `Python 3.14.8`), standard library only, as
`list(b'base64 string is not of the correct length')`, and equals the given list. The hexadecimal texts named
above (15 as `0F`, 16 as `10`) were recomputed with the same interpreter, `format(c, 'X').zfill(2)`. No
table in this node is transcribed by hand from a data file. The Lean file holds no character literal and no example.

## Not established

- Not established: the base64 decoder: that atob returns, for a padded text, the text whose code units are the bytes
  the forgiving base64 decoding of the HTML standard gives, and raises exactly where that decoding fails, and with
  which message. Work that would establish it: a model of that decoding as the run's Node.js release implements it,
  composed with the tree's M-B64 for its canonical inputs.
- Not established: the percent decoder: that decodeURIComponent returns, for the percent text of clause 8, the UTF-16
  text of the UTF-8 decoding of the bytes, and raises exactly where those bytes are no UTF-8. Work that would
  establish it: a model of the ECMAScript Decode operation over the tree's M-UTF8, which would also give the
  fallback of clause 8 as a theorem about bytes.
- Not established: the JSON parser: for which texts JSON.parse returns and which value, and with which message it
  raises. Work that would establish it: a model of ECMAScript JSON.parse over UTF-16 text, with the tree's M-K1-JSON
  where its grammar is the same.
- Not established: the base64 decoder asked one question twice: on the paths of clause 7 and of clause 8's fallback
  the library asks the same padded text in b64DecodeUnicode and again in the handler of base64UrlDecode, and the
  model asks it twice too; the table holds one row for the question, so the model's two reads get one answer, and a
  case in which the library's two calls were answered differently is void. Work that would establish it: none in a
  model; the void count shows it.
- Not established: the returned value: the model carries the JSON parser's answer as the run's writing of it, so
  two values with one writing (zero and minus zero; a value of a member order the writer does not keep) are one
  outcome, and the value's identity is not compared. Work that would establish it: a JSON value type as the parser's
  answer and the outcome, with the engine's equality stated.
- Not established: the message texts: the model carries the part's number and the inner message of clauses 5, 7 and
  9, not the fixed text around them in the four messages of clauses 1, 3, 5, 7 and 9, which the map of outcomes
  reads. Work that would establish it: the four message forms as data in the model.
- Not established: a base64 decoder's answer holding a code unit above 255: clause 8 and percentOf say what
  b64DecodeUnicode writes for every code unit, the line terminators 8232 and 8233 kept as they are and a hexadecimal
  text of three or four digits included, and the recorded answers are the platform decoder's own, so where that
  decoder returns only code units below 256, as the HTML standard's decoding does, no case reaches that part of
  clause 8. Work that would establish it: the model of the base64 decoder named in the first item, with a theorem
  that bounds its answer's code units; then clause 8 narrowed to them, or kept with that theorem beside it.
- Not established: the percent decoder's own exception: the handler in base64UrlDecode drops it, so neither its
  class nor its message reaches any outcome, and the model's answer for it is only that it raised. Work that would
  establish it: none; the outcome cannot show it.
- Not established: a first argument that is not a string: the model keeps one kind for every such value, a String
  wrapper object included, and the call reads nothing of it (a type restriction of the model's input, `Arg.other`).
  Work that would establish it: input kinds and cases, should a later release read it.
- Not established: a second argument whose member header is a getter or a proxy trap: the call reads the member
  once, the model's input is what that read and the truth test decide of a data member, own or inherited, and a
  getter that raises has no outcome (a type restriction of the model's input, `Opts`). Work that would establish it:
  an input kind for an object whose member read raises, and cases.
- Not established: a process in which a built-in was replaced or a built-in prototype was given a member: a header
  member on Object.prototype decides the index for a second argument that counts as false, an indexed member on
  Array.prototype can give a piece where clause 3 finds none, and a replaced String.prototype method or global
  changes clauses 3 to 10. Work that would establish it: a scope clause and cases for such a process.
- Not established: the engine's own rules, which clauses 0 to 10 lean on and no cited line carries: that the nearest
  package.json decides whether a .js file is read as a CommonJS module, typeof, the truth test, strict equality with
  true, split with a one-unit text separator, the read of an array index past the last piece, which gives
  undefined, the global replace in b64DecodeUnicode and base64UrlDecode, the pattern dot's line terminators,
  charCodeAt, toString(16), toUpperCase, the joining of two texts by + and +=, length in code units, the remainder,
  switch, try and catch, template literals, the message that an Error, or a subclass with no constructor of its own,
  takes from its one argument, and the message member of a caught value; the cited lines carry the operators and the
  calls, and their meaning is the engine's at the release the run names. Work that would establish it: a cited
  reading of the ECMAScript edition the engine implements, or a model of these operations; for another Node.js
  release, the run repeated on it.
- Not established: the other entry, `build/esm/index.js`: an import of the package loads that file, whose function
  bodies are the cited text at other lines; the statement is of the require entry. Work that would establish it:
  citations of that file and a run through its entry.
- Not established: that the run observes the three parameters by putting recorders in the place of the globals atob
  and decodeURIComponent and of the member parse of JSON after the module is loaded, no argument of the call
  carrying any of them, which changes nothing only if the library reads them by those names at the call, as the
  cited lines do. Work that would establish it: recording from the engine's own call events.
- Not established: a string first argument of more than 4096 code units: the theorems hold at every length, and the
  bound is where agreement with the library is claimed; it keeps each case's recorded tables small (the conjunct
  `u.length ≤ 4096` of `inDomain`). Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: a code unit of 65536 or more: the model's text is a list of naturals and can hold one, and no
  JavaScript string can, so no case can hold it (the conjunct of `inDomain` that every code unit is below 65536).
  Work that would establish it: none for a call of the library; a type of code units would remove the conjunct.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

Beside the item on the other entry: `build/esm/index.js` has sha256
`ed3e96056fb676bbdebd1cb2b082f7f87bc6d2262401d18adfa65a5f820f6837` and 57 lines, and is named by the `import` entry
of `exports`, `package.json` lines 11-13.

## Conformance

Not run. Every conformance field of `CITATION.json` is empty and `validated_releases` is empty; the case list and
the run's record are later commits.
