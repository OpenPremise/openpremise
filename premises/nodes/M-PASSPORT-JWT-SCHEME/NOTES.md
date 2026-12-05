# M-PASSPORT-JWT-SCHEME: a Lean model of passport-jwt's extractor of a value from a request header under a named scheme

File: `grammar/PassportJwtScheme.lean` (module `grammar.PassportJwtScheme`, namespace `Assure.PassportJwtScheme`, no
imports: core only). Library and release: `CITATION.json` (npm `passport-jwt` 4.0.1, the registry tarball, the cited
files `package/lib/extract_jwt.js` and `package/lib/auth_header.js`). Proposed row: `ROWS.json`.

## The surface

`extractors.fromAuthHeaderWithScheme(auth_scheme)` (`lib/extract_jwt.js` lines 53-66) and the function it returns,
called once on a request: the factory's case mapping of its argument (line 54), the truth test of the value the
request's headers object holds under the header name `AUTH_HEADER` (line 58), the parse `parseAuthHeader` of `lib/auth_header.js`
(lines 7-13: its type test at 8-10 and its match against the pattern of line 3 at 11-12) called on that value
(line 59), the case mapping of the parsed scheme and the strict comparison (line 60), the value taken (line 61) and
the one return (line 64). The header name is `AUTH_HEADER`, the string constant `"authorization"` at
`lib/extract_jwt.js` line 8. The factory of no argument, `extractors.fromAuthHeaderAsBearerToken` at
`lib/extract_jwt.js` lines 70-72, calls the first with the constant `BEARER_AUTH_SCHEME` of line 10, `'bearer'`.

## The statement

Ranges with no file named are
of `package/lib/extract_jwt.js` (sha256 `2bb0f32f7f77b6e2b170da3ed2450e2ce1388c61b876e1200d9db1635d173a46`, 134
lines); `auth_header.js` is `package/lib/auth_header.js` (sha256
`448209b91c38a5667ae5bf37d9116cba5666217187b99f483cd84dbdcf47238d`, 19 lines). The clause texts are those of
`CITATION.json`; the ranges after each are its citations.

- **C0.** The statement speaks of a call fromAuthHeaderWithScheme(auth_scheme) of the function that the package's extractor module, as loaded, defines as the member of that name of its extractors object, the object the module exports, followed by one call, on a request, of the function that call returns; auth_scheme is a string, and a string, wherever this statement says one, is a JavaScript primitive string, read as its sequence of UTF-16 code units. The statement speaks also of that call as the module's factory of no argument makes it: called with no argument, that factory reads the property fromAuthHeaderWithScheme of the module's extractors object, a read that gives the function just named, and calls it with the module's constant scheme string, whose code units are 98, 101, 97, 114, 101 and 114, as auth_scheme. The returned function reads the member headers of the request and, on what that read gives, the member under the module's header name: each once where the value read under the header name counts as false, and each twice otherwise. None of those reads raises, the reads of headers give one object, and the reads under the header name give one value: undefined, a string, a value that is no string and counts as false (null, false, 0, -0, 0n, NaN), or a value that is no string and counts as true (an array, a function, any other object, a String object included, true, a symbol, a number other than 0, -0 and NaN, a BigInt other than 0n). In clauses 2 to 6 the call is the call of the returned function, and the factory's call is clause 1's. The case mapping is what the member toLowerCase, read on a string, returns when it is called on that string with no argument; the factory calls it so on auth_scheme and the returned function calls it so on the parsed scheme, and each answer is taken as given and taken to be a string; the case mapping gives one string one answer at both calls. The parse is the call the returned function makes of the member parse of the parse module, the module the extractor module loads for its header parse, with the value read under the header name; that call runs the parse module's own function on that value and returns what that function returns. From the loading of the two modules to the return of the returned function's call, the member match that the parse module's function reads on a string, the match method of the pattern that match calls and the exec that method reads are the language's own, each as the language made it, and every read that method and that exec make of the pattern gives what the language gives for a pattern written with no flag. The interpreter is one whose Unicode data gives the general category Zs to the code points 32, 160, 5760, 8192 to 8202, 8239, 8287 and 12288 and to no other, so that clause 4's list is its white-space class. Clause 1 comes first; clauses 2 to 6 stand in the order the call runs its tests, and each of them speaks only of a call that no earlier one of them has ended; clauses 4 and 5 say what the parse's match computes. Each sentence of this clause that says something is so of a call it names, of the process those calls are made in, or of an answer one of them is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of a call of fromAuthHeaderWithScheme, and the one call of the returned function that follows it, of which each is so, and says nothing of any other. (3-4; 8-8; 10-10; 13-13; 53-55; 58-60; 70-72; 134-134; auth_header.js 3-3; auth_header.js 7-13; auth_header.js 17-19.)
- **C1.** The first action is the factory's one case mapping of auth_scheme, made when the factory is called and before the request is looked at, and its answer is the one clause 6 compares. (54-54; 60-60.)
- **C2.** When the value read under the header name counts as false, which is undefined for an absent property, null, false, 0, -0, 0n, NaN or the empty string, the call returns null and calls neither the parse nor the case mapping, so that clause 1's is the one case mapping made. (57-58; 64-64.)
- **C3.** Otherwise, when the value is no primitive string, the parse returns null at its type test and the call returns null. (57-57; 59-60; 64-64; auth_header.js 7-10.)
- **C4.** Otherwise the parse matches the string against its pattern /(\S+)\s+(\S+)/, a literal with no flag, whose white-space class is the code units 9 to 13, 32, 160, 5760, 8192 to 8202, 8232, 8233, 8239, 8287, 12288 and 65279, and when the string holds no run of code units outside that class followed by white space and a second such run, the match is null, the parse returns it and the call returns null. (57-57; 60-60; 64-64; auth_header.js 3-3; auth_header.js 11-12.)
- **C5.** Otherwise the match is the leftmost one with greedy groups, so the parse's scheme is the string's first run of code units outside the white-space class, after any leading white space, and its value is the second such run, everything after the value being ignored. (auth_header.js 3-3; auth_header.js 11-12.)
- **C6.** With a match, the parsed scheme is case-mapped once and compared with clause 1's answer by strict equality, code unit by code unit, and when the two are equal the call returns the parse's value, and otherwise it returns null. (57-57; 60-61; 64-64.)

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of a call the clause names, of the process those calls are made in, or of an answer one of them is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer one of those calls is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the calls run them is shown by the clauses' own cited lines together. The lines were read from lib/extract_jwt.js 3-4, 8-8, 10-10, 13-13, 53-55, 57-61, 64-64, 70-72 and 134-134 and lib/auth_header.js 3-3, 7-13 and 17-19 of the pinned 4.0.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call fromAuthHeaderWithScheme(auth_scheme) of the function that the package's extractor module, as loaded, defines as the member of that name of its extractors object," | condition, explicit: the calls the statement speaks of, and the process (the module as loaded) | extract_jwt.js 53-55 is the function; 13-13 and 134-134 the object and its export |
| 1, last part | "auth_scheme is a string, and a string, wherever this statement says one, is a JavaScript primitive string," | condition, what the call is handed; what a string means here is a definition |  |
| 2, first part | "The statement speaks also of that call as the module's factory of no argument makes it:" | condition, explicit |  |
| 2, last part | "called with no argument, that factory reads the property fromAuthHeaderWithScheme of the module's extractors object," | shown, the factory's lines and the constant it hands on; that the read gives the function just named is a condition of the process (the member as the module's lines set it) | extract_jwt.js 70-72, 10-10 |
| 3 | "The returned function reads the member headers of the request and, on what that read gives, the member under the module's header name:" | shown | extract_jwt.js 8-8, 57-58, 59-60 |
| 4 | "None of those reads raises, the reads of headers give one object," | condition, what an answer is (no read raises, and each gives one answer); of the kind of the value read under the header name it leaves no call out |  |
| 5 | "In clauses 2 to 6 the call is the call of the returned function, and the factory's call is clause 1's." | definition |  |
| 6, first part | "The case mapping is what the member toLowerCase, read on a string, returns when it is called on that string with no argument;" | definition |  |
| 6, second part | "the factory calls it so on auth_scheme and the returned function calls it so on the parsed scheme," | shown, that each answer is taken as given and taken to be a string is a treatment | extract_jwt.js 53-55, 59-60 |
| 6, last part | "the case mapping gives one string one answer at both calls." | condition, what an answer is |  |
| 7 | "The parse is the call the returned function makes of the member parse of the parse module," | definition, that the member is the parse module's own function is shown by extract_jwt.js 3-4 and 59-60 and auth_header.js 7-13 and 17-19; that it is still so at the call is a condition of the process |  |
| 8 | "From the loading of the two modules to the return of the returned function's call, the member match that the parse module's function reads on a string," | condition, the process, and the runtime's own |  |
| 9 | "The interpreter is one whose Unicode data gives the general category Zs to the code points 32, 160, 5760, 8192 to 8202, 8239, 8287 and 12288 and to no other," | condition, the process: the interpreter and its Unicode data |  |
| 10 | "Clause 1 comes first; clauses 2 to 6 stand in the order the call runs its tests," | treatment |  |
| 11 | "Each sentence of this clause that says something is so of a call it names," | treatment |  |

## What was held against the cited lines

Each clause was read against the lines of the 4.0.1 tarball that its citations name: C0 against `lib/extract_jwt.js`
lines 3-4 (the loads of `url` and of `./auth_header` as `auth_hdr`), 8 (`AUTH_HEADER`), 10 (`BEARER_AUTH_SCHEME`), 13
(the object `extractors`), 53-55 (`extractors.fromAuthHeaderWithScheme`, its case mapping and the function it returns),
58-60 (the reads of `request.headers` and of the member under `AUTH_HEADER`, the call of `auth_hdr.parse`, and the case
mapping of the parsed scheme), 70-72 (`extractors.fromAuthHeaderAsBearerToken`) and 134 (the export of `extractors`),
and `auth_header.js` lines 3 (the pattern), 7-13 (`parseAuthHeader`) and 17-19 (the export of `parseAuthHeader` as
`parse`); C1 against lines 54 and 60; C2 against lines 57-58 and 64; C3 against lines 57, 59-60 and 64 and
`auth_header.js` lines 7-10; C4 against lines 57, 60 and 64 and `auth_header.js` lines 3 and 11-12; C5 against
`auth_header.js` lines 3 and 11-12; C6 against lines 57, 60-61 and 64. The pattern is `/(\S+)\s+(\S+)/` with no flag
(`auth_header.js` line 3), the type test is `typeof hdrValue !== 'string'` (`auth_header.js` line 8), the truth test is
the bare `if (request.headers[AUTH_HEADER])` of `lib/extract_jwt.js` line 58, and the comparison is `auth_scheme_lower
=== auth_params.scheme.toLowerCase()` guarded by `auth_params &&` (line 60). Each clause text names no file and no
line: those stand in the citations. Clause 0 says "the package's extractor module", "the parse module", "the module's
factory of no argument", "the module's constant scheme string" and "the module's header name" for `lib/extract_jwt.js`,
`lib/auth_header.js`, `extractors.fromAuthHeaderAsBearerToken`, `BEARER_AUTH_SCHEME` and `AUTH_HEADER`, and "the reads
of headers" and "the reads under the header name" for the reads of lines 58 and 59; clause 4 writes the pattern itself,
"a literal with no flag".

## The model

- `Header`: the value the headers object holds under the header name, by its JavaScript kind: `absent`,
  `falsyOther`, `truthyOther`, `text s` with `s` its code units.
- `Params` (one field, `lower`, the case mapping as code units) and `Asks` (the same, `Option` of the answer).
- `Outcome`: `noHeader`, `notText`, `noMatch`, `otherScheme`, `found v`.
- `spaceUnits`, `isSpace` and `Words`: `Words s w v` is clauses 4 and 5 as a relation.
- `Extracts` (the Prop): an inductive relation with seven constructors for the five outcomes, in the order the call
  runs its tests: `absent`, `falsy` and `empty` give `noHeader`, and `notText`, `noMatch`, `otherScheme` and `found`
  give the outcome of their own name. Each holds its own test as a hypothesis, and the passing of every earlier
  test: in `notText` by the header's kind it fixes, in `noMatch` by `hdr = Header.text s` and `s ≠ []`, and in
  `otherScheme` and `found` by those two and `Words s w v`. Clause numbers stand in the constructors' doc comments.
  Clauses 4 and 5 enter it only through `Words`; it never calls the program's parse.
- `extract` (the program): it follows lines 54-64 of `lib/extract_jwt.js` and lines 7-13 of `lib/auth_header.js`
  in their order. Its parse is `parse`, over two helpers that each call themselves on the tail of the list they
  match: `dropSpace` (the leading white space skipped) and `takeWord` (a greedy run outside the class and what follows it);
  `parse` takes the first run after leading white space, then the white space after it, then the second run, and
  answers `none` where either run is empty. The empty string goes to the outcome `noHeader` before the parse, as the
  truth test of line 58 sends it.
- `extractAsked`: the program over `Asks`; it reads `Q.lower scheme` first, on every header (clause 1, line 54),
  and `Q.lower w` only where the parse gave `some (w, v)` (line 60), and answers `none` where a read answer is
  `none`.
- `ask` (a table read: the first row whose key equals the question; no row, `none`; no default), `extractRun` (the
  entry point: `extractAsked` with `ask` on the case mapping's table), `Agrees`, `Params.asks`, `Covers`.
- `inDomain`: the domain, with its doc comment.

The entry point `extractRun` takes the scheme argument as code units (`List Nat`), the header's value in this node's
own inductive kind `Header`, and the case mapping's table as pairs of code-unit lists (`List (List Nat × List Nat)`),
and it returns `Option Outcome`. It decodes nothing: `Header` is passed as it stands.

The definitions the entry point `extractRun` reaches through other definitions of the file, in the file's order:
the types `Header`, `Asks` and `Outcome`, and `spaceUnits`, `isSpace`, `dropSpace`, `takeWord`, `parse`,
`extractAsked` and `ask`; `isSpace` calls `List.contains` of the core library. `dropSpace` and `takeWord` each call
themselves on the tail of the list they match, and `ask` calls itself on the tail of the table it matches;
`spaceUnits`, `isSpace`, `parse`, `extractAsked` and `extractRun` do not call themselves. The file holds 0
`partial`, 0 `termination_by`, 0 `decreasing_by` and 0 `let rec`, counted over the file with its comments removed.
The file holds 0 character literals, so no double quote by code point either, and 0 `set_option`, 0 attributes,
0 `instance` declarations and 0 `example`s.

## Theorems (full statements, as in the Lean file)

The parse lemma and its helpers:

```lean
theorem dropSpace_spec (s : List Nat) :
    ∃ pre, s = pre ++ dropSpace s ∧ (∀ c ∈ pre, isSpace c = true) ∧
      (∀ c r, dropSpace s = c :: r → isSpace c = false)

theorem takeWord_spec (s : List Nat) :
    (takeWord s).1 ++ (takeWord s).2 = s ∧ (∀ c ∈ (takeWord s).1, isSpace c = false) ∧
      (∀ c r, (takeWord s).2 = c :: r → isSpace c = true)

theorem dropSpace_unique (pre t : List Nat) (hp : ∀ c ∈ pre, isSpace c = true)
    (ht : ∀ c r, t = c :: r → isSpace c = false) : dropSpace (pre ++ t) = t

theorem takeWord_unique (w t : List Nat) (hw : ∀ c ∈ w, isSpace c = false)
    (ht : ∀ c r, t = c :: r → isSpace c = true) : takeWord (w ++ t) = (w, t)

theorem parse_some (s w v : List Nat) (h : parse s = some (w, v)) : Words s w v

theorem parse_of_words (s w v : List Nat) (h : Words s w v) : parse s = some (w, v)

theorem parse_iff (s w v : List Nat) : parse s = some (w, v) ↔ Words s w v

theorem words_ne_nil (s w v : List Nat) (h : Words s w v) : s ≠ []

theorem extract_text (s : List Nat) (hs : s ≠ []) :
    extract P scheme (Header.text s) =
      match parse s with
      | none => Outcome.noMatch
      | some (w, v) => if P.lower scheme = P.lower w then Outcome.found v else Outcome.otherScheme
```

The signed theorems:

```lean
variable (P : Params) (Q : Asks) (scheme : List Nat) (hdr : Header)

theorem extract_iff (o : Outcome) :
    extract P scheme hdr = o ↔ Extracts P scheme hdr o

theorem extractAsked_sound (o : Outcome) (h : extractAsked Q scheme hdr = some o)
    (hA : Agrees Q P) : extract P scheme hdr = o

theorem extractAsked_total :
    extractAsked P.asks scheme hdr = some (extract P scheme hdr)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem extractRun_sound (lower : List (List Nat × List Nat)) (o : Outcome)
    (h : extractRun scheme hdr lower = some o) (hC : Covers lower P) :
    extract P scheme hdr = o

theorem extractRun_first (lower : List (List Nat × List Nat)) (h : ask lower scheme = none) :
    extractRun scheme hdr lower = none

theorem noHeader_iff :
    extract P scheme hdr = Outcome.noHeader ↔
    hdr = Header.absent ∨ hdr = Header.falsyOther ∨ hdr = Header.text []

theorem notText_iff :
    extract P scheme hdr = Outcome.notText ↔ hdr = Header.truthyOther

theorem found_iff (v : List Nat) :
    extract P scheme hdr = Outcome.found v ↔
    ∃ s w, hdr = Header.text s ∧ Words s w v ∧ P.lower scheme = P.lower w

theorem noMatch_iff :
    extract P scheme hdr = Outcome.noMatch ↔
    ∃ s, hdr = Header.text s ∧ s ≠ [] ∧ ∀ w v, ¬ Words s w v

theorem otherScheme_iff :
    extract P scheme hdr = Outcome.otherScheme ↔
    ∃ s w v, hdr = Header.text s ∧ Words s w v ∧ P.lower scheme ≠ P.lower w

theorem found_word (v : List Nat) (h : extract P scheme hdr = Outcome.found v) :
    v ≠ [] ∧ ∀ c ∈ v, isSpace c = false

theorem leading_space (c : Nat) (s : List Nat) (hc : isSpace c = true) (hs : s ≠ []) :
    extract P scheme (Header.text (c :: s)) = extract P scheme (Header.text s)
```

- Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
  `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
  which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
  test between literals on the way to closing it. By the rule, at the Lean file's line numbers: line 176 (`rfl`, as one
  part of a term in angle brackets: `[] = [] ++ dropSpace []`), in `dropSpace_spec`; line 223 (`rfl`: `dropSpace ([] ++
  []) = []`), in `dropSpace_unique`; line 237 (`rfl`: `takeWord ([] ++ []) = ([], [])`), in `takeWord_unique`; line 272
  (`rfl`: `[] = []`, against the hypothesis `hv0`, which its case has made `¬[] = []`), in `parse_some`; lines 287, 296
  and 304 (`rfl`: `[] = []`, against `hw`, `hsep` and `hv`, each made so by its case), in `parse_of_words`; line 324
  (`rfl`: `[] = []`, against `hw`), in `words_ne_nil`; line 453 (`rfl`: `[] = []`, against `hs`), in `extract_text`;
  and line 507 (`rfl`: `Outcome.noMatch = Outcome.noMatch`), in `noMatch_iff`. The six lines against a hypothesis are
  vacuous cases: the hypothesis says that the empty list is not the empty list. That is 10 lines in eight theorems.
  None of the eight is named under `theorems` in `CITATION.json`. By a program over the file, which reads which
  theorems of the file each proof names: of the theorems named there, the join `extract_iff` rests on all eight, and
  `extractAsked_sound`, `extractAsked_total` and `extractRun_sound` rest on none of them; the proof of `extract_iff`
  names `words_ne_nil`, `noHeader_iff`, `notText_iff`, `found_iff`, `noMatch_iff` and `otherScheme_iff`; those of
  `found_iff` and `otherScheme_iff` name `extract_text`, `parse_some`, `parse_of_words` and `words_ne_nil`; that of
  `noMatch_iff` names `extract_text`, `parse_some` and `parse_of_words`; that of `parse_some` names `dropSpace_spec`
  and `takeWord_spec`; that of `parse_of_words` names `dropSpace_unique` and `takeWord_unique`; and those of
  `noHeader_iff`, `notText_iff` and `extract_text` name no theorem of the file. Beside the rule stand two kinds of
  line. First, a statement whose only names are bound by its own quantifier, closed by `simp`: on line 176 two more
  parts of the same term (`∀ c ∈ [], isSpace c = true` and `∀ c r, dropSpace [] = c :: r → isSpace c = false`) and on
  line 188 one part (`∀ c ∈ [], isSpace c = true`), both in `dropSpace_spec`, and on line 199 the goal of the empty
  list in `takeWord_spec`, whose first conjunct holds no name and whose other two hold only such names; no name of the
  proof's context stands in them, and by the rule's letter a variable does. Second, a hypothesis in which no variable
  stands, closed by a `noConfusion` term, which is none of the rule's five: line 278 (`true = false`), in `parse_some`;
  and lines 425 and 426 in `noHeader_iff`, 443 and 444 in `notText_iff`, 503 in `noMatch_iff` and 526 in
  `otherScheme_iff`, each an equation between two different constructors of `Outcome` that carry no field (on lines
  426, 444 and 503 it is one of the two hypotheses the line closes, and the other names the value of `Outcome.found`).
  The other lines that hold a `noConfusion` term, lines 462 to 464, 467, 471, 478, 489 to 491, 494, 517 to 519, 522 and
  529, each close a hypothesis that names a variable. What a hypothesis reads after a `split` or a `rw` is by a reading
  of the proof and by no run. Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines
  367, 368, 369, 372, 376, 380 and 454, where `rfl` closes a goal that holds a variable (on lines 367, 368, 369, 372
  and 376, in `extractAsked_total`, the names `P` and `scheme` stand in arms of a `match` that the case does not take,
  by a reading and by no run); lines 225, 239, 477, 499 and 531, where a term `rfl` proves that a term which names a
  variable is itself; lines 335, 351 and 502, where `cases` closes a hypothesis that names a variable; and the other
  lines that hold `simp` or `simpa`, each on a goal or a hypothesis that names a variable, some closing it and some
  rewriting it for the tactic after: 181, 183, 187, 189, 191 and 193 in `dropSpace_spec`; 204 to 205, 207, 210, 212,
  214 and 216 in `takeWord_spec`; 226 and 228 to 230 in `dropSpace_unique`; 240 and 242 to 244 in `takeWord_unique`;
  261, 263 to 264, 268, 274 and 276 in `parse_some`; 289 to 291, 298 to 299, 306 to 307, 311 and 313 in
  `parse_of_words`; 325 in `words_ne_nil`; 341 to 344, 348, 356 to 357 and 359 to 360 in `extractAsked_sound`; 386 and
  392 in `ask_mem`; 414 to 416, 419 and 421 in `noHeader_iff`; 433 to 435, 438 and 440 in `notText_iff`; 469, 475 and
  481 in `found_iff`; 496 in `noMatch_iff`; 524 and 534 in `otherScheme_iff`; 578 to 579 in `leading_space`. No proof
  line of the file holds the word `decide` or the word `omega`; `decide` stands on lines 165 and 167, inside the
  definition `inDomain`. The list was made by a read of every proof line of the file, lines 172 to 579, by hand against
  the rule; no program of the tree makes it. Not established: that the list is whole. Work that would establish it: a
  listing by the checker itself, or a second read of the file against the rule.

The file holds 22 theorems, each closed: no open goal is delivered. `extractAsked_sound`, `extractAsked_total`
and `extractRun_sound` closed, and so did the stretch `leading_space`. The axioms each of the 22 rests on, as the
Lean gate's report gives them for this file, all within propext, Quot.sound and Classical.choice: propext and Quot.sound: `dropSpace_spec`, `takeWord_spec`, `parse_some`, `parse_iff`, `found_iff`, `noMatch_iff`, `otherScheme_iff`, `found_word` and `extract_iff`; propext alone: `dropSpace_unique`, `takeWord_unique`, `parse_of_words`, `words_ne_nil`, `extractAsked_sound`, `ask_mem`, `extractRun_sound`, `noHeader_iff`, `notText_iff` and `leading_space`; no axiom: `extractAsked_total`, `extractRun_first` and `extract_text`.

Theorem names beside those under `theorems` in `CITATION.json`: `extractRun_first`, `noHeader_iff`, `notText_iff`,
`found_iff`, `noMatch_iff`, `otherScheme_iff`, `found_word`, `leading_space`; helpers `ask_mem`, `dropSpace_spec`,
`takeWord_spec`, `dropSpace_unique`, `takeWord_unique`, `parse_some`, `parse_of_words`, `parse_iff`,
`words_ne_nil`, `extract_text`.

## The parameter

The case mapping `String.prototype.toLowerCase` on a primitive string (`Params.lower`), asked once at line 54 for the
scheme argument on every call, and once at line 60 for the parsed scheme only where clause 6 is reached. Of the 22
theorems, `extractAsked_sound` and `extractRun_sound` take a hypothesis that `P` gives the answers `Q` or the table
gives (`hA : Agrees Q P`, `hC : Covers lower P`), and `found_word` takes one on the program's outcome under `P`
(`h : extract P scheme hdr = Outcome.found v`); none of the 22 takes a hypothesis on what `P.lower` computes.
`found_iff` and `otherScheme_iff` compare `P.lower scheme` and `P.lower w` as answers.
The entry point `extractRun` takes it as a table of rows, each a string and its answer as code units, read by `ask`.

## The library's observed outcome, mapped to a constructor

Read from the returned value and the record of the parse, never from the case mapping's table alone:

- `found v`: a returned string, whose code units are `v`;
- `noHeader`: a returned null where the parse was not called;
- `notText`: a returned null where the parse was called on a value that is no primitive string and answered null;
- `noMatch`: a returned null where the parse was called on a string and answered null;
- `otherScheme`: a returned null where the parse answered an object.

A returned value of any other kind, or a returned null whose parse record fits none of these, maps to no
constructor. An exception raised by the call (a `TypeError` at line 54 or line 58) lies outside the
statement's scope (clause 0 and the Not established items on the scheme argument and the request) and has no
constructor.

## A case, mapped to the entry point's arguments

- A header name that the read finds neither on the headers object nor on its prototype chain, or finds with the
  value undefined: `Header.absent`.
- null, false, 0, -0, 0n and NaN: `Header.falsyOther`.
- Any other value that is no primitive string (a String object included): `Header.truthyOther`.
- A primitive string: `Header.text` of its code units, the empty string included.
- The scheme argument: its code units; `extractors.fromAuthHeaderAsBearerToken` (`lib/extract_jwt.js` lines 70-72)
  enters with the code units of `BEARER_AUTH_SCHEME` (line 10), 98, 101, 97, 114, 101 and 114.
- The table: the case mapping's recorded rows, each string asked and its answer, as code units.

## Constants and their tool

Both recomputed with the interpreter `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`
(`python3.14 -VV`), its standard library's `unicodedata` reporting `unidata_version` 16.0.0, never the modelled
package:

- `spaceUnits`: the code points of general category Zs over the whole code space (32, 160, 5760, 8192 to 8202, 8239,
  8287, 12288), together with the fixed members of the language's white space and line terminators (9, 11, 12, 65279;
  10, 13, 8232, 8233), sorted: 25 code units, equal to the list in the Lean file. The same run gave the category Cf
  to the code units 6158 and 8203.
- The code units of `BEARER_AUTH_SCHEME`, `lib/extract_jwt.js` line 10: 98, 101, 97, 114, 101, 114.

No table in the file is transcribed by hand from a data file: `spaceUnits` was recomputed as above.

## Not established

- Not established: The case mapping (the parameter `lower`): that `String.prototype.toLowerCase` returns, for a string, the language's full lower-case mapping of its code points under the Unicode data of the interpreter's release, the final sigma rule included, and that a pair of strings that differ only in case maps alike. The model takes it as a parameter and states nothing of what it computes. Work that would establish it: A model of the language's lower-case conversion over a pinned release of the Unicode data's case mappings and special casings, which would close this parameter.
- Not established: The white-space class: the language's class is its fixed members (the code units 9 to 13, 8232, 8233 and 65279) and every code point of the Unicode general category Zs in the Unicode release the interpreter carries; the list in clause 4 takes Zs as Python 3.14.8 `unicodedata` gives it at Unicode 16.0.0, where the code unit 6158 has the category Cf and is outside the class; an interpreter that carries another Unicode release could have a class with a member more or a member fewer than the list, and no interpreter is pinned. Work that would establish it: The interpreter's own Unicode release, cited from its version line, and a case for each member of the class on that interpreter.
- Not established: The language's own rules, which clauses 0 and 2 to 6 state or lean on and no cited line carries: which values count as false, what `typeof` gives a primitive string and a String object, that `&&` returns its left operand where that operand counts as false, that `===` between two strings compares their code units, and that `String.prototype.match` with a pattern of no flag returns the leftmost match, greedy groups backtracking as the language's pattern semantics say, over code units and not code points. Work that would establish it: A cited reading of the ECMAScript edition the pinned interpreter implements, or a model of the pattern matcher for this one pattern with a proof against it.
- Not established: An `auth_scheme` that is no primitive string: null or undefined, on which `lib/extract_jwt.js` line 54 raises `TypeError` before any function is returned, a value with no case mapping method, which raises the same, an object with a method of that name of its own, whose answer the factory keeps, or a String object, which reaches the builtin through its prototype; the model's input holds code units, a type restriction. Work that would establish it: An input kind for it and cases.
- Not established: A request that is undefined or null, or whose `headers` property is undefined or null, on which `lib/extract_jwt.js` line 58 raises `TypeError`; a `headers` property that holds a value of another kind that is no object; a request whose `headers` property is a getter, or a request that is a proxy, so that the two reads of that property at lines 58 and 59 can give two objects; and a headers object whose property under the header name is a getter, on itself or on its prototype chain, or that is a proxy, so that the reads at lines 58 and 59 can give two different values or raise. The model's input holds the one value the two reads give. Work that would establish it: A scope clause, an input kind for two reads and cases.
- Not established: A value that is no string, by its own kind: the model keeps one kind for those that count as false and one for those that count as true, and carries no field of either, a type restriction. Work that would establish it: The kinds as input kinds, and cases for each.
- Not established: The header's value as the interpreter's HTTP parser puts it on the request: how that parser writes header names, which of several lines that carry this header it keeps, and how it decodes a line's bytes to code units are read from no cited line (the library's own comment at lines 6-7 of `lib/extract_jwt.js` says that header names arrive in lower case, and no more); the model's input holds the value as the read of the request object gives it. Work that would establish it: A node of the interpreter's incoming header handling at a pinned release.
- Not established: A process in which, at some moment between the loading of the two modules and the return of the returned function's call, `String.prototype.match`, the pattern's own match method or the `exec` method that method reads is not the language's own, or a read that method or that `exec` makes of the pattern, the read by which the method learns the pattern's flags among them, gives other than the language gives for a pattern written with no flag; one in which the read of the property `fromAuthHeaderWithScheme` by `extractors.fromAuthHeaderAsBearerToken` (`lib/extract_jwt.js` lines 70-72) gives another function; one in which the call of the `parse` property of the module `lib/auth_header.js` does not run that module's own function, or returns another value than that function returns; and a case mapping that raises, or whose answer is no string: the cited lines read each by name at each call that reaches its line, and clause 0 leaves each out. Work that would establish it: A scope clause and cases.
- Not established: A case mapping that gives one string two answers at its two calls, the factory's call on `auth_scheme` and the returned function's call on the parsed scheme, which are made at two times: clause 0 leaves it out, the model's parameter being one function of the string, which the entry point reads from one table. Work that would establish it: A parameter for each of the two calls, or a scope clause and cases.
- Not established: That the run observes the case mapping by putting a recorder in the place of `String.prototype.toLowerCase`, and the parse by putting a recorder in the place of the `parse` property of the module the function captured as `auth_hdr` at `lib/extract_jwt.js` line 4, which changes nothing only if the library reads them there. Work that would establish it: Recording from the interpreter's own call events.
- Not established: The caller: the strategy's request method `JwtStrategy.prototype.authenticate` at `lib/strategy.js` 90-132, which calls this function at line 93 through the option `jwtFromRequest` that the constructor `JwtStrategy` stores at line 53 and tests at lines 54-56, tests the result at line 95 and refuses at line 96, by `self.fail`, a result that counts as false; the key step, `this._secretOrKeyProvider`, called at line 99; the verification, `JwtStrategy.JwtVerifier`, called at line 104 with the options the constructor gathers at lines 59-68; and the callback `verify` that the constructor stores at line 48. This node states where the value is taken from and nothing of the strategy's request method or of the options that reach verification, and no node in the tree at this base states them. Work that would establish it: A second node, of `JwtStrategy.prototype.authenticate` with the options its constructor gathers at lines 33-46 and 59-68 that reach verification at line 104, at this release.
- Not established: The module's other extractors (`extractors.fromHeader`, `extractors.fromBodyField`, `extractors.fromUrlQueryParameter`, `extractors.fromExtractors` and `extractors.versionOneCompatibility`, at `lib/extract_jwt.js` lines 16-24, 28-36, 40-49, 75-89 and 106-127), the last of which calls this factory at every call of the function it returns. Work that would establish it: A node for each.
- Not established: A scheme argument above 256 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer arguments.
- Not established: A header string above 8192 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer strings.
- Not established: A code unit of 65536 or above in the scheme argument: no JavaScript string holds one, clause 0 takes `auth_scheme` to be a primitive string read as its UTF-16 code units, and the conjunct keeps the Lean input to what a string holds. The entry point `extractRun` does not read `inDomain`: it puts such a code unit only into the question it asks of the case mapping's table, and no outcome carries it. Work that would establish it: None for a string; the item stands so that the conjunct has its reason.
- Not established: A code unit of 65536 or above in the header string: no JavaScript string holds one, clause 0 takes a string to be a primitive string read as its UTF-16 code units, and the conjunct keeps the Lean input to what a string holds. The entry point `extractRun` does not read `inDomain`, and where such a code unit stands in the second run that the parse takes and the outcome is `found`, that outcome holds it unchanged. Work that would establish it: None for a string; the item stands so that the conjunct has its reason.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
