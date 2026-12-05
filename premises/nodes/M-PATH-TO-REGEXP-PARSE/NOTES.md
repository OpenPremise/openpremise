# M-PATH-TO-REGEXP-PARSE: a Lean model of path-to-regexp's reading of a route pattern

File: `grammar/PathToRegexpParse.lean` (module `grammar.PathToRegexpParse`, namespace `Assure.PathToRegexpParse`, no
imports: core only). Library and release: `CITATION.json` (npm `path-to-regexp` 8.4.2, its registry tarball, the cited
file `package/dist/index.js`, sha256 `f8e7946ca3a4dcc2ed1ea46e3bcffaef014e4abc359a7469a16817f1f79df62f`, 431 lines
counted on the line feed). Proposed row: `ROWS.json`.

Surface: the first decision of `match(path, options)` and of `pathToRegexp(path, options)` on a route pattern that is
a string. `match` calls `pathToRegexp` (line 225), which calls the exported function `parse(str, options)` (line 263)
before any regular expression is built. The statement says when `parse` raises `PathError`, which of its five
refusals it raises and at which index, and the list of parts it returns otherwise.

## The statement

A pattern is the list of its code points, each a natural. Each clause below is the `text` of that clause in
`CITATION.json`, word for word, followed by its ranges of `package/dist/index.js` at 8.4.2 in parentheses; the ranges
are those of the clause's entries under `citations`.

0. The statement speaks of a call parse(str, options) made with a str that is a primitive string value, either as pathToRegexp makes it, with the options that it and match were given, for a pattern that is a string, or as a caller makes it. str is taken as the list of its code points as the string iterator splits it. options is left out or undefined, so that the empty object of parse's default stands for it, or is a plain object, as an object literal makes one, whose members are data members and of which encodePath is no member or holds undefined; in each case the identity function stands in the place of encodePath, and parse reads no other option. The call is of the function the module's own lines define as parse, in a process in which, from the loading of the module to the end of the call, the names the cited lines read from the module and from the language's built-in names are bound as the release's own lines and the language bind them, and the objects so bound, the prototypes of plain objects, of strings, of arrays and of regular expressions among them, are as those lines and the language made them. Whether one code point passes the identifier-start test (ID_START) or the identifier-continue test (ID_CONTINUE) is taken as given. A code point passes the identifier-start test where the call ID_START.test that parse makes with the string of that one code point as its argument returns true, and the identifier-continue test where the call ID_CONTINUE.test that parse makes with that string returns true. Each of the two tests gives one code point one answer at each of its calls in a call of parse. A test the source makes past the pattern's end fails: its argument is then undefined, whose text has nine code points, and the anchors of either expression pass one code point only. PathError is a subclass of TypeError; its message is the given message, then a colon, a space and the pattern (no pattern that raises one is empty), then a fixed sentence, and its originalPath is the pattern. parse begins one reading at index 0, clause 8 begins another for each group, and all readings share one index into the one list. On each code point that a reading takes under clause 1 and does not take as a group's end, clauses 3 to 10 are tested in their order and the first that applies decides. A code point that clause 3 adds to the pending text after a backslash, and every code point that clause 4 or clause 5 reads after a marker (the name, the two quotes and a backslash between them), is not taken by a reading: clause 1 and clauses 3 to 10 are not tested on it. Each clause speaks only of a call that no earlier refusal has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (10-12, 29-34, 39-48, 53-58, 85, 88, 140, 223-225 and 252-263.)
1. A reading takes the code point at the index and moves the index past it, and a reading that clause 8 began ends when the code point it takes is the close brace, before any other test of that code point, while the top-level reading, whose end is the empty text, never ends in this way. (57, 69-74, 118 and 140.)
2. Each reading starts with an empty pending text, which becomes a text part holding the pending text unchanged, and is emptied, only where it is not empty, at each point where a named part or a group is added, where a group's reading ends and where the top-level reading reaches the pattern's end. (54, 59-68, 72, 110, 115 and 137.)
3. A backslash that a reading takes as the pattern's last code point raises PathError with the message "Unexpected end after \ at index N", N being the pattern's length, and any other backslash that a reading takes is dropped and adds the code point after it to the pending text with no test of that code point. (75-81.)
4. A colon or an asterisk that a reading takes is a marker, and when the code point after it passes the identifier-start test, the name is that code point followed by each later code point in turn while it passes the identifier-continue test, the index then pointing past the name. (82-89.)
5. Otherwise, when the code point after the marker is a double quote, the name is read from the code points after it up to the first double quote that is read in its turn: a backslash read in its turn is dropped and the code point after it is added with no test, and the index then points past the closing quote. (90-102.)
6. When the pattern ends before such a closing quote, PathError is raised with the message "Unterminated quote at index N", N being the index of the opening quote, whatever the name holds by then. (91-105.)
7. When the name is empty, because neither clause 4 nor clause 5 began it or because the quotes enclose nothing, PathError is raised with the message "Missing parameter name at index N", N being the index the reading has reached, and otherwise the named part is added with its name, a param for a colon and a wildcard for an asterisk. (83 and 107-112.)
8. An open brace that a reading takes adds a group whose parts are those of a reading of its own, begun at the next code point and ended by clause 1, and the enclosing reading goes on from the index that reading reached. (114-121.)
9. Each of the eight code points close brace, open and close parenthesis, open and close square bracket, plus sign, question mark and exclamation mark, when a reading takes it and clause 1 does not end that reading on it, raises PathError with the message "Unexpected c at index N", c being that code point and N its own index. (122-131.)
10. Every other code point that a reading takes is added to the pending text. (132.)
11. When the index reaches the pattern's end, a group's reading raises PathError with the message "Unexpected end at index N, expected }", N being the pattern's length, and the top-level reading ends, so that the call returns an instance of the class that holds the result, holding the parts and, as originalPath, the pattern. (29-34, 69, 134-138 and 140.)

### What was held against the cited lines

- Clause 0 against `parse` and its options at lines 53-58 (the default `options = {}` at 53, the read of
  `encodePath` with the default `NOOP_VALUE` of line 10 at 54, the split `[...str]` at 55, the shared `index` at 56,
  `consumeUntil` at 57), the two expressions `ID_START` and `ID_CONTINUE` at lines 11-12 and their calls
  `ID_START.test(chars[index])` at line 85 and `ID_CONTINUE.test(chars[index])` at line 88, the class `TokenData` at
  29-34, the class `PathError` at 39-48, the return at 140, and the two callers `match` at 223-225 and `pathToRegexp`
  at 252-263.
- Clause 1 against `consumeUntil(end)` at 57, the loop and the test `value === end` at 69-74, the group's call
  `consumeUntil("}")` at 118 and the top-level call `consumeUntil("")` at 140; clause 2 against `writePath` at 59-68
  and its calls at 72, 110, 115 and 137; clause 3 against 75-81; clause 4 against 82-89; clause 5 against 90-102;
  clause 6 against 91-105; clause 7 against 83 and 107-112; clause 8 against 114-121; clause 9 against 122-131;
  clause 10 against 132; clause 11 against 29-34, 69, 134-138 and 140.
- Clause 5's "Otherwise" is read as the source reads it: the double-quote test of line 90 is made only where
  `ID_START.test` at line 85 fails on the code point after the marker. The model follows this: where the
  identifier-start table answers true for the double quote itself, the name begins with it (clause 4), and the
  quoted reading is not entered.
- Clause 6, lines 92-102: the loop's body reads `chars[index]` past the pattern's end (after `++index` at the end, or
  after a backslash that is the last code point) and adds the text of undefined to the name before the loop's test
  ends it. The refusal of line 104 follows whatever the name holds, as the clause says, so the model does not keep
  the name on this path.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from dist/index.js 10-12, 29-34, 39-48, 53-141, 223-225, 252-263 of the pinned 8.4.2 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call parse(str, options) made with a str that is a primitive string value," | condition, explicit | index.js 53-58 name the function |
| 1, second part | "either as pathToRegexp makes it, with the options that it and match were given," | shown, how the package's own two functions make the call; a caller's own call is the other way the sentence names | index.js 223-225, 252-263 |
| 1, third part | "str is taken as the list of its code points as the string iterator splits it." | treatment, the split is in index.js 53-58 |  |
| 1, fourth part | "options is left out or undefined, so that the empty object of parse's default stands for it," | condition, what the call is handed; the default is shown by index.js 53-58 |  |
| 1, fifth part | "in each case the identity function stands in the place of encodePath, and parse reads no other option." | shown, that parse reads no other option is by a read of every line of the function | index.js 10-12, 53-58 |
| 2 | "The call is of the function the module's own lines define as parse," | condition, the process |  |
| 3 | "Whether one code point passes the identifier-start test (ID_START) or the identifier-continue test (ID_CONTINUE) is taken as given." | treatment |  |
| 4 | "A code point passes the identifier-start test where the call ID_START.test that parse makes" | definition, the two calls are index.js 85-85 and 88-88 |  |
| 5 | "Each of the two tests gives one code point one answer at each of its calls in a call of parse." | condition |  |
| 6 | "A test the source makes past the pattern's end fails:" | condition, the runtime's own: what `test` makes of an argument that is undefined; that each expression is anchored to one code point is shown by index.js 10-12 |  |
| 7, first part | "PathError is a subclass of TypeError; its message is the given message," | shown | index.js 39-48 |
| 7, second part | "parse begins one reading at index 0, clause 8 begins another for each group," | shown | index.js 53-58, 140-140, 114-121 |
| 8 | "On each code point that a reading takes under clause 1 and does not take as a group's end," | treatment |  |
| 9 | "A code point that clause 3 adds to the pending text after a backslash," | treatment |  |
| 10 | "Each clause speaks only of a call that no earlier refusal has ended." | treatment |  |
| 11 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Mark`, `Params`, `Asks`, `Outcome`: the parts are a flat list of marks; a group is `Mark.groupOpen`, its own
  marks, then `Mark.groupClose`.
- `flush` (clause 2, `writePath` at lines 59-68): the one helper the Prop and the program share.
- The Prop. `IdTail` (clause 4: the name's tail under the identifier-continue test), `Quoted` (clause 5: a quoted name,
  the count of code points read and those left), `Unclosed` (clause 6), and `Reads`, the relation of one reading over
  its end (`true`: the close brace, a group's reading; `false`: none, the top-level reading), the code points left, the
  index, the pending text and the marks so far, to a result: a refusal (`Sum.inl`) or the code points left, the index
  and the marks where the reading ends (`Sum.inr`). `Reads` has 15 constructors: six carry a further reading (`escape`,
  `named`, `quoted`, `group`, `groupRefused` and `text`) and nine end one (`groupEnd`, `topEnd`, `groupUnclosed`,
  `escapeLast`, `unclosedQuote`, `emptyQuoted`, `markerLast`, `noName` and `refuse`). Each constructor carries its
  clause's number in its doc comment and, for a code point taken, the failing of every earlier test on it in clause 0's
  order: not the reading's end, not a backslash, not a marker, not an open brace, not refused. `Parses P chars o` has
  two cases: `refusal`, where the top-level reading from index 0 with no pending text and no marks ends in a refusal of
  any of the five kinds, which is the outcome; and `returned`, where that reading ends and the outcome is
  `Outcome.parsed` of its marks.
- The program. `reading` follows `consumeUntil` at lines 69-138 in their order: the test `value === end` of line 71,
  the backslash (75-81), the marker with `ID_START.test`, the name (`nameTail`, lines 86-88) and the quote
  (`quoteTail`, lines 90-102), the missing name (107-108), the open brace (114-121), the eight refused code points
  (122-131), every other code point (132), and the pattern's end (134-138). `parse` is line 140 with fuel one more
  than the pattern's length. Where the fuel is spent, `reading` returns `Outcome.unexpectedEnd` at the index reached.
  `reading_sound` states: for every fuel, end, list of code points left, index, pending text and marks, where the
  length of the code points left is below the fuel, `Reads P g x i pend ms (reading P fuel g x i pend ms)`.
- What the entry point reaches, and how each definition recurses (from a program over the Lean file with its comments
  removed). `parseRun` reaches, through other definitions of the file and in the file's order, `refused`, `flush`,
  `quoteTail`, `markFor`, `finish`, `nameTailAsked`, `readingAsked`, `parseAsked` and `ask`. Of these, `quoteTail`
  calls itself on the tail of the list it matches, and, after a backslash, on the tail of that tail;
  `nameTailAsked` calls itself on the tail of the list it matches; `readingAsked` calls itself with the fuel one less
  than the fuel it matches; `ask` calls itself on the tail of the table it matches. `refused`, `flush`, `markFor`,
  `finish`, `parseAsked` and `parseRun` do not call themselves. The same program gives, for the definitions the entry
  point does not reach: `nameTail` calls itself on the tail of the list it matches, and `reading` calls itself with
  the fuel one less than the fuel it matches. The file holds `partial` 0 times, `termination_by` 0 times,
  `decreasing_by` 0 times and `let rec` 0 times.
- The definitions stand in the file in this order: `refused`, `special`, `flush`, `nameTail`, `quoteTail`, `markFor`,
  `reading`, `finish`, `parse`, `nameTailAsked`, `readingAsked`, `parseAsked`, `Agrees`, `Params.asks`, `ask`,
  `parseRun`, `Covers`, `inDomain`, `RefusalAt`. `inDomain` stands after every other definition but `RefusalAt`, which
  follows it and is used by `reads_refusal` and `parse_refusalAt`, and through the second by `refusal_index`.
- `markFor` gives `Mark.param` for 58, the colon, and `Mark.wildcard` for every other natural, 42, the asterisk,
  among them; `reading` and `readingAsked` call it only where the marker is 58 or 42.
- The indexes are written as the source writes them: clause 3's is the backslash's index plus one (the pattern's
  length), clause 6's the opening quote's (the marker's plus one), clause 7's the index after what was read (the
  marker's plus one, or past the closing quote), clause 9's the code point's own (line 130, `index - 1`) and clause
  11's the index at the end (the length).
- `parseAsked` follows the same control flow and reads `Q.idStart d` only for the code point `d` after a marker,
  where one exists and before the double-quote test (line 85), and `Q.idContinue c` only for each code point `c`
  after a name's last, while the test passes, where one exists (line 88). Where an answer it reads is `none`, it
  returns `none`.
- `parseRun chars idStart idContinue` is `parseAsked` over the two tables read by `ask` (the first row whose key
  equals the question; no row, no answer). It takes the pattern as its list of code points and each table as rows
  of a code point and the test's answer, and decodes nothing: it takes the pattern as code points, not bytes, and
  builds no structure.
- A table that holds one key twice: `ask` reads the first row whose key equals the question and never the later
  one, and where the two rows give two answers no `P` satisfies `Covers` for the table, so `parseRun_sound` says
  nothing of such a table; the file holds no check that refuses one.
- The rule for the list that follows: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a
  goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands. A line whose goal or
  hypothesis holds a variable is not listed, though `simp` may decide a test between numerals on the way to closing it.
  By the rule: lines 415 and 416 (`rfl`, then `simp` after a rewrite: `quoteTail` of the empty list and of the one
  backslash is `none`), in `quoteTail_of_unclosed`; line 422 (`rfl`: the empty list is two empty lists joined), in
  `idTail_suffix`; line 429 (the second `rfl`: the list of the one quote has length 1), in `quoted_suffix`; lines 488
  and 491 (`rfl`: 92 is 92), lines 504, 508 and 514 (`rfl`: 34 is 34), and lines 524 and 530 (`by decide` twice: 123 is
  not 92, and is neither 58 nor 42; then `rfl`: 123 is 123), in `reading_sound`; line 943 (the first `rfl`: 1 is 1), in
  `quoted_empty`; lines 989 and 995 (`simp`, once `c` is replaced by 58 or by 42: `some` of that numeral is `some 58`,
  `some 42` or `some 34`), in `reads_refusal`. That is 14 lines in six theorems. None of the six is named in the
  `theorems` block of `CITATION.json`, and each states its fact of every input. The join `parse_iff` names
  `reading_sound`, and through it and `reading_complete` rests on `quoteTail_of_unclosed`, `idTail_suffix` and
  `quoted_suffix`; no other theorem the block names rests on any of the six. Not listed, by the rule: lines 471 and 472
  (`markFor_cases`) and lines 570, 572, 581 and 583 (`reading_complete`), where `simp` is handed `markFor` or an
  equation of `c` with 58 or 42 and the goal it closes still holds a variable; a hypothesis that equates two different
  constructors of `Option` or of `Sum` whose arguments hold a variable, which `simp` closes at line 768 of
  `parseAsked_sound`, a theorem the block names, and in lemmas it does not name; and a `simp` after a rewrite by the
  equation of `reading`, `readingAsked`, `quoteTail`, `nameTail`, `nameTailAsked` or `ask`, which decides that
  definition's own tests on the way. The list was made by a read of every proof line of the file, lines 359 to 1040, by
  hand against the rule; no program of the tree makes it. Not established: that the list is whole. Work that would
  establish it: a listing by the checker itself, or a second read of the file against the rule.
- No character literal appears in the file: every code point is written by its number (92 the backslash, 58 the
  colon, 42 the asterisk, 34 the double quote, 123 and 125 the braces, 40 and 41 the parentheses, 91 and 93 the
  square brackets, 43 the plus sign, 63 the question mark, 33 the exclamation mark).

## The library's answer and the model's outcome (by exact class, never by subclass)

- A returned value of the class `TokenData` (lines 29-34) is `Outcome.parsed`, its `tokens` walked in order: a token
  of type text is `Mark.text` of its value's code points; a token of type param is `Mark.param` and a token of type
  wildcard `Mark.wildcard` of the name's code points; a token of type group is `Mark.groupOpen`, its own tokens
  walked, then `Mark.groupClose`.
- An exception of exactly the class `PathError` (lines 39-48), its message read after the known suffix (the colon,
  the space, the pattern and the fixed text of line 44) is taken off:
  "Unexpected end after \ at index N" is `Outcome.endAfterEscape N`; "Unterminated quote at index N" is
  `Outcome.unterminatedQuote N`; "Missing parameter name at index N" is `Outcome.missingName N`; "Unexpected c at
  index N" is `Outcome.unexpected c N` with c the one code point the message names; "Unexpected end at index N,
  expected }" is `Outcome.unexpectedEnd N`. N is the integer the message writes in decimal.
- Any other answer (another exception class, such as the engine's `RangeError` or `TypeError` from line 54 or 55)
  has no constructor: it is outside the statement (see Not established).

## A call and the entry point's arguments

- The pattern: `[...str]`, each element's code point.
- The table `idStart`: rows of a code point and the answer `ID_START.test` gives on the string of that one code
  point. The table `idContinue`: the same for `ID_CONTINUE.test`.
- A call of `ID_START.test` or `ID_CONTINUE.test` whose argument is undefined (a test past the pattern's end, clauses
  4 and 5) is no row: clause 0 holds its answer to be false.

## Theorems

All in namespace `Assure.PathToRegexpParse`. The file's one `variable` line, `variable (P : Params) (Q : Asks)
(chars : List Nat)`, stands at line 761 inside `section Named` (lines 759-832). Of the eight theorems below, four take
their `P`, `Q` or `chars` from that line: `parseAsked_sound`, `parseAsked_total`, `parseRun_sound` and
`plain_parsed`. `ask_mem` stands inside the section and writes all of its binders itself. Three write
`(P : Params) (chars : List Nat)` as binders of their own and stand outside the section: `parse_iff` (line 630),
`markerless_asks_nothing` (line 883) and `refusal_index` (line 1027). Every theorem closes; there is no open goal.
Axioms used: at most `propext`, `Classical.choice` and `Quot.sound`.

```lean
theorem parse_iff (P : Params) (chars : List Nat) (o : Outcome) : parse P chars = o ↔ Parses P chars o

theorem parseAsked_sound (o : Outcome) (h : parseAsked Q chars = some o) (hA : Agrees Q P) :
    parse P chars = o

theorem parseAsked_total : parseAsked P.asks chars = some (parse P chars)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem parseRun_sound (idStart idContinue : List (Nat × Bool)) (o : Outcome)
    (h : parseRun chars idStart idContinue = some o) (hC : Covers idStart idContinue P) :
    parse P chars = o

theorem plain_parsed (h : ∀ c ∈ chars, special c = false) :
    parse P chars = Outcome.parsed (if chars = [] then [] else [Mark.text chars])

theorem markerless_asks_nothing (P : Params) (chars : List Nat) (h : 58 ∉ chars ∧ 42 ∉ chars) :
    parseRun chars [] [] = some (parse P chars)

theorem refusal_index (P : Params) (chars : List Nat) (n : Nat) :
    (parse P chars = Outcome.endAfterEscape n → n = chars.length) ∧
    (parse P chars = Outcome.unterminatedQuote n → chars[n]? = some 34) ∧
    (parse P chars = Outcome.missingName n →
      ∃ m, n = m + 1 ∧ (chars[m]? = some 58 ∨ chars[m]? = some 42 ∨ chars[m]? = some 34)) ∧
    (∀ c, parse P chars = Outcome.unexpected c n → chars[n]? = some c ∧ refused c = true) ∧
    (parse P chars = Outcome.unexpectedEnd n → n = chars.length)
```

Names under `theorems` in `CITATION.json`: `prop` `Parses`, `function` `parse`, `join` `parse_iff`, `domain`
`inDomain`, `asked` `parseAsked`, `asked_sound` `parseAsked_sound`, `asked_total` `parseAsked_total`, `entry`
`parseRun`, `entry_sound` `parseRun_sound`. The other named theorems are `plain_parsed`, `markerless_asks_nothing`
and `refusal_index`; `ask_mem` is a helper.

How they are proved. `reading_sound` is a functional induction on `reading`; a group's continuation keeps the fuel
bound because a reading's end hands back a suffix of what it was given, `reads_suffix`. `reading_complete`: a `Reads`
derivation gives the program's result at every fuel above the length of the code points left (induction on the
derivation). `parse_iff` is the two together. The asked theorems are case splits along `readingAsked` and `reading`
at each read of `Q`. `plain_parsed` is an induction on the code points left. `markerless_asks_nothing` is a
functional induction on `reading` beside `readingAsked`, with the group's continuation kept marker-free by
`reads_suffix`. `refusal_index` is proved on the relation, through `parse_iff`: along a derivation, the code points
left are the pattern with its first `index` code points dropped, and the index plus their count is the pattern's
length (`reads_refusal`, with `reads_inr` for a group's end).

The join carries no hypothesis on the input. The domain, `inDomain`, reads the pattern alone and no theorem assumes
it.

## The domain's bounds

Three bounds, each a conjunct of `inDomain`: the length of 256 code points; the last code point 1114111; and the
surrogate range 55296 to 57343, whose neighbours outside it are 55295 and 57344.

## Tools

- The code points 92, 58, 42, 34, 123, 125, 40, 41, 91, 93, 43, 63, 33, 47, 36 and 95 and the bounds 1114111,
  55296, 57343, 55295 and 57344 are what CPython `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` gives by `ord`
  and by hexadecimal literals, its standard library only. No value comes from the library.
- No definition of the file holds a table taken from a data file.

## Not established

- Not established: The test of line 11, ID_START.test: that it passes exactly the dollar sign, the underscore and the code points with the Unicode property ID_Start in the engine's Unicode version; the model takes it as the parameter idStart (the expression at line 11 of package/dist/index.js, asked at line 85). Work that would establish it: a model of that property's table at a pinned Unicode version, composed with this node by a theorem that puts its function in this parameter's place.
- Not established: The test of line 12, ID_CONTINUE.test: that it passes exactly the dollar sign, the two joiners U+200C and U+200D and the code points with the Unicode property ID_Continue; the model takes it as the parameter idContinue (the expression at line 12, asked at line 88). Work that would establish it: a model of that property's table at a pinned Unicode version, composed as above.
- Not established: A test past the pattern's end: clause 0 holds that it fails, from the anchors of lines 11 and 12 and the text of undefined, and the model asks no question there. Work that would establish it: a cited reading of the engine's regular-expression test on an argument that is not a string, or a model of it; the record of a run lists each such call with its answer.
- Not established: A caller's own encodePath, and an options that is null: line 65 hands each non-empty pending text to the caller's function, and its answer and any exception it raises are not stated; on null the reading of line 54 raises the engine's own exception before any code point is read; and the model's input type holds no options. Work that would establish it: a parameter for the function, asked of each text, an outcome for the exception of line 54, and cases.
- Not established: A pattern that is not a string: pathToRegexp walks an array (258-262), hands every other value whose type the engine names object on without calling parse, an object of the class at lines 29-34, TokenData, and null among them (263), and hands every value of another type to parse, where line 55 spreads a value that is no string (a number or undefined, say), and the model's input type holds a list of code points. Work that would establish it: a node for the process at lines 257-273, with an input kind for each, and for parse an outcome for what line 55 does with a value that is no string.
- Not established: The message text: the model carries each refusal's kind, its index and, for clause 9, the code point, and not the text, its suffix with the pattern or the fixed sentence of line 44. Work that would establish it: the message forms as data, and a field on the outcome.
- Not established: The originalPath of the result and of each PathError: the model has no field for it, and clause 11 and clause 0 say it is the pattern. Work that would establish it: a field on the outcome and cases.
- Not established: The engine's own rules, which clauses 0 to 11 lean on and no cited line carries: that the string iterator yields the code points, a lone surrogate as one element; that === between two one-code-point strings compares their code points; that += on strings joins them; that a template literal writes an index in decimal. Work that would establish it: a cited reading of the engine's source or of the language standard for these steps; for another engine release, the run repeated on it.
- Not established: A process in which a name the cited lines read was rebound, or one of the prototypes clause 0 names was changed, before the call or while it runs (a member named encodePath put on the prototype of plain objects, which the default of line 53 then inherits and line 54 reads; the test method that both expressions inherit, the method of lines 63, 111 and 116 that adds to an array, or the string iterator of line 55 replaced), and a str or an options of any other kind than clause 0 gives (a String object; an instance of a class; an object with an accessor or an inherited member under encodePath): clause 0 leaves it out. Work that would establish it: a parameter for each, or a scope clause and cases.
- Not established: Nesting that passes the engine's stack: each open brace begins a reading of its own by a call, so a pattern deep enough in groups raises the engine's RangeError, and the model has no outcome for it. Work that would establish it: an outcome for it with the depth as a parameter, and cases near the engine's limit.
- Not established: What match and pathToRegexp do after parse returns: the expansion of groups and the limit of 256 combinations (264-272, 284-296), the regular-expression source of each part (300-386), the flags of lines 275-279, and the returned matcher with its decoding (226-247). Work that would establish it: a node for each, composed with this one over its output.
- Not established: compile and stringify, which also read patterns. Work that would establish it: a node for each.
- Not established: That the run observes the two tests by putting a recorder in the place of the regular-expression test method that both objects inherit, no argument of the call carrying either, which changes nothing only if the library's two tests go through that method. Work that would establish it: recording from the engine's own call events.
- Not established: A pattern above 256 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it bounds a pattern at 256 code points, and so the depth of clause 8's readings, one begun inside another, at 256, and no cited line states the engine's own limit on that depth. Work that would establish it: a run and a kernel replay with longer patterns.
- Not established: A natural above 1114111: no string holds such a code point, so no call can be made with one, and the type restriction excludes nothing the library takes. Work that would establish it: none.
- Not established: A surrogate code point: the string iterator yields a lone surrogate as one element, so a pattern can hold one, but a list in which a lead surrogate stands directly before a trail surrogate is the split of no string (the string built from it splits into one code point fewer, so every later index differs), and a backslash dropped under clause 3 or clause 5 can put a lead surrogate directly before a trail surrogate in one text or one name, which a reading of that part by the same iterator joins into one code point, so that the model's part and the library's are then not the same list of code points. Work that would establish it: a reading of the parts by UTF-16 code units where they hold a surrogate, and cases.
- Not established: an identifier test that gives one code point two answers at two of its calls: clause 0 leaves it out, each of the model's two parameters being one function of the code point, which the entry point reads from one table. Work that would establish it: a parameter for each call in its order, or a scope clause and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.

The two parameters are the tests `ID_START.test` and `ID_CONTINUE.test` of the expressions at lines 11 and 12, asked
at lines 85 and 88 (the first two items).
