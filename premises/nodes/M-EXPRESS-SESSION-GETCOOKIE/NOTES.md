# M-EXPRESS-SESSION-GETCOOKIE

express-session 1.19.0 (npm), the first decision of the `session(options)` middleware: how the incoming cookie
becomes the session identifier `req.sessionID`, by the function `getcookie(req, name, secrets)` of
`package/index.js` (lines 544-601) and its helper `unsigncookie(val, secrets)` (lines 690-700), as the middleware
calls it at line 228. Both functions are private to their module (line 39 exports the middleware `session` alone),
so the statement is of this release's text and of the call at line 228.

- Lean: `grammar/ExpressSessionGetCookie.lean`, namespace `Assure.ExpressSessionGetCookie`, importing nothing.
- Artefact: the registry tarball `express-session-1.19.0.tgz`, sha256
  `f6ee8192c20fcdbdc35e19959a15bb631ba74b95fa3224eae6a179c910765ce3`; cited file `package/index.js`, sha256
  `543a82c1b9088a69584eb7c58d7b33691ed2a01e8dfef62dee90b806cd9f3ce2`, 700 lines. `package/package.json` gives the
  dependency ranges (lines 16-25) and no clause cites it.
- Statement: the twelve clauses C0 to C11 of `CITATION.json`, each with its line ranges there.
- `validated_releases` is empty and each of the fifteen conformance fields holds its empty value.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 97-97, 115-115, 138-148, 210-213, 217-217, 228-228, 544-551, 553-567, 570-576, 579-597, 600-600 and 690-700 of the pinned 1.19.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `getcookie(req, name, secrets)` as the `session(options)` middleware makes it," | condition, explicit: what the call is handed | index.js 544-544 is the function's head; 228-228 the middleware's call of it |
| 1, a phrase | "in which `secrets` is the middleware's list of signing keys" | shown | index.js 115-115, 138-148, 210-213, 217-217 |
| 1, last part | "each key a string, null or undefined, and `name` is the middleware's one cookie name, a string." | condition, what the call is handed; that the middleware has one cookie name is shown by index.js 97-97 |  |
| 2 | "Where `secrets` is the option's array, it is an array as an array literal makes one," | condition, what the call is handed, and the process (the array unchanged from the making of the middleware to the return of the call); that the middleware refuses an empty one at its making is shown by index.js 138-148 |  |
| 3 | "A string, wherever this statement says one, is a primitive string value, read as its UTF-16 code units." | definition |  |
| 4, first part | "The read `req.headers` gives an object, and the read of `cookie` on that object gives undefined or a string;" | condition, what an answer is |  |
| 4, last part | "the cited lines make each once." | shown | index.js 545-550 |
| 5 | "The reads those lines make of `req.signedCookies`, two at most for one request, give one value," | condition, what an answer is; that the reads of `req.signedCookies` are two at most is shown by index.js 570-576 |  |
| 6 | "`req.signedCookies` and `req.cookies` each either count as false or are an object on which the one read at `name` does not raise" | condition, what the call is handed, and what an answer is; the one read of each at `name` is at index.js 570-576 and 580-583 |  |
| 7 | "A value counts as false exactly when it is undefined, null, false," | definition, the language's own truth test |  |
| 8 | "The parse's answer for the header, read at `name`, and each check's answer for a value under a key are taken as given:" | treatment, that the answers are of the kinds the sentence lists is a condition on what an answer is |  |
| 9 | "The check gives one value and one key one answer at each of its calls." | condition, what an answer is |  |
| 10 | "The parse is what `cookie.parse` returns or raises when `getcookie` calls it with the header," | definition, the calls are at index.js 550-551 and 690-700 |  |
| 11 | "Each call of the diagnostic function `debug` and of the deprecation notice function `deprecate` inside `getcookie` returns." | condition, what an answer is; the calls are at index.js 560-560, 564-564, 574-574, 587-587, 591-591 and 595-595 |  |
| 12 | "From the loading of the module to the return of the call, each built-in name the cited lines read is bound as the language binds it," | condition, the process, and the runtime's own |  |
| 13 | "Clauses 1 to 11 stand in the order the call runs them," | treatment |  |
| 14 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

A string is `List Nat`, its UTF-16 code units. `Member` is a value read from a member of a request object, by its
JavaScript kind (`absent` for undefined, `str`, `falsy` for another value that counts as false, `other` for a value
that counts as true and is not a string). Each of `req.signedCookies` and `req.cookies` is an `Option Member`:
`none` where the object counts as false, `some m` where it is an object whose member at the name is `m`. A key of
`secrets` is a `Key` (`null`, `undefined`, `text s`); the Lean file names the list `keys`. The two parameters
(`Params`) are the parse of a header read at the cookie's name (`parse : List Nat -> Parsed`, the call of
`cookie.parse` at line 551) and the check of a value under a key (`check : List Nat -> Key -> Checked`, the call of
`signature.unsign` at line 692).

- The Prop, `GetsCookie`, is an inductive relation in three stages that hand on the value so far: `HeaderStage`
  (clauses 1 to 5, ending the call with `Sum.inl` or giving the value so far with `Sum.inr`), `SignedStage`
  (clause 6) and `CookiesStage` (clauses 7 to 11). Clause 4's walk over the keys is the inductive relation `Walk`
  with four constructors (no key left: false; a string answer; an exception; false, then the rest). Clause 0's truth
  value is the inductive `IsTruthy` with two constructors, and "counts as false" is its negation. The 28
  constructors of `IsTruthy`, `Walk`, `HeaderStage`, `SignedStage`, `CookiesStage` and `GetsCookie` each carry a doc
  comment that names a clause, and the text of the six relations holds no read of `Member.truthy`. The prefix is the list `115 :: 58 :: rest`.
- The program, `getCookie`, follows lines 545-600 in their order through three functions (`headerPart`,
  `signedPart`, `cookiesPart`) and `unsign` for lines 690-700: one check per key in list order, stopping at the
  first answer that is not `Checked.refused`. It reads truth values through `Member.truthy` and the prefix through
  `decide (raw.take 2 = [115, 58])` and `List.drop 2`.
- `getCookieAsked` (with `unsignAsked`, `headerAsked`, `cookiesAsked`) is the same control flow over `Asks`, whose
  answers are `Option`s: it reads `Q.parse h` only where the header is `some h` with `h` not empty, and `Q.check v k`
  only where the program calls the check; where a read gives `none` it returns `none`.
- The entry point `getCookieRun` reads the two tables with `ask` (the first row whose key equals the question; no
  row, `none`; no default) and calls `getCookieAsked`. Beside lists of naturals and options, its signature takes the
  node's own kinds: `Member` for the two fall-back members, `Key` for keys, and `Parsed` and `Checked` for the
  tables' answers; it decodes nothing.
- The definitions `getCookieRun` reaches through other definitions of the file, in the file's order, are
  `Member.truthy`, `signedPart`, `unsignAsked`, `headerAsked`, `cookiesAsked`, `getCookieAsked` and `ask`, beside the
  types `Member`, `Parsed`, `Checked`, `Key`, `Asks` and `Outcome`. `unsignAsked` calls itself on the tail of the
  list it matches, and so does `ask`; the other five do not call themselves. `unsign`, which the entry point does not
  reach, calls itself on the tail of the list it matches. The file holds `partial`, `termination_by`,
  `decreasing_by` and `let rec` 0 times each, and no double quote character.

## The domain

`inDomain _header signed cookies keys`, as written in the Lean file with its doc comment: each string member of the
two fall-back objects and each key that is a string holds code units below 65536, and the key list is not empty.
The header is not read. The join carries no hypothesis on the input, so the domain has no theorem of its own. The
four conjuncts and the header have one Not established item each below.

## Theorems (all closed; axioms at most propext, Quot.sound, Classical.choice)

```lean
variable (P : Params) (Q : Asks) (header : Option (List Nat)) (signed cookies : Option Member)
  (keys : List Key)

theorem getCookie_iff (o : Outcome) :
    getCookie P header signed cookies keys = o ↔ GetsCookie P header signed cookies keys o

theorem getCookieAsked_sound (o : Outcome) (h : getCookieAsked Q header signed cookies keys = some o)
    (hA : Agrees Q P) : getCookie P header signed cookies keys = o

theorem getCookieAsked_total :
    getCookieAsked P.asks header signed cookies keys = some (getCookie P header signed cookies keys)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem getCookieRun_sound (parse : List (List Nat × Parsed))
    (check : List ((List Nat × Key) × Checked)) (o : Outcome)
    (h : getCookieRun header signed cookies keys parse check = some o) (hC : Covers parse check P) :
    getCookie P header signed cookies keys = o

theorem returned_str_source (s : List Nat)
    (h : getCookie P header signed cookies keys = Outcome.returned (Member.str s)) :
    (∃ v k, k ∈ keys ∧ P.check v k = Checked.ok s) ∨ signed = some (Member.str s)

theorem header_first_key_wins (h rest w : List Nat) (pre post : List Key) (k : Key)
    (hh : header = some h) (hne : h ≠ []) (hp : P.parse h = Parsed.value (some (115 :: 58 :: rest)))
    (hk : keys = pre ++ k :: post) (hpre : ∀ k', k' ∈ pre → P.check rest k' = Checked.refused)
    (hok : P.check rest k = Checked.ok w) (hw : w ≠ []) :
    getCookie P header signed cookies keys = Outcome.returned (Member.str w)

theorem unverified_never_str (hall : ∀ v k, k ∈ keys → P.check v k = Checked.refused)
    (hs : ∀ s, signed ≠ some (Member.str s)) (s : List Nat) :
    getCookie P header signed cookies keys ≠ Outcome.returned (Member.str s)

theorem parse_unread_without_header (f : List Nat → Parsed) (hh : header = none ∨ header = some []) :
    getCookie { P with parse := f } header signed cookies keys = getCookie P header signed cookies keys
```

The join, `getCookie_iff`, is proved from `getCookie_holds` in one direction and from `headerStage_part`,
`signedStage_part` and `cookiesStage_part` in the other. `getCookie_holds` rests on `headerPart_holds`,
`signedPart_holds` and `cookiesPart_holds`. Of the lemmas below them: `headerPart_holds` uses `prefix_iff` and
`unsign_walk`; `cookiesPart_holds` uses `truthy_iff`, `falsy_iff`, `prefix_iff` and `unsign_walk`;
`headerStage_part` uses `prefix_iff` and `walk_unsign`; `cookiesStage_part` uses `truthy_iff`, `falsy_iff`,
`prefix_iff` and `walk_unsign`; `signedPart_holds` and `signedStage_part` use `truthy_iff` and `falsy_iff`; and
`falsy_iff` uses `truthy_iff`. The lemma `unsign_iff` is declared in the file, and no proof uses it.
`getCookieAsked_sound` closes by a split at each read with `headerAsked_sound` and `cookiesAsked_sound`, which use
`unsignAsked_sound`; `getCookieAsked_total` with `headerAsked_total` and `cookiesAsked_total`, which use
`unsignAsked_total`; `unsignAsked_sound` and `unsignAsked_total` are by induction on the key list.
`getCookieRun_sound` follows from `getCookieAsked_sound` and `ask_mem`. `returned_str_source` rests on
`headerPart_holds`, `headerPart_str`, `signedPart_str` and `cookiesPart_str`, and the two `_str` lemmas of the
header and the cookies on `unsign_ok_mem` (a string the walk answers is one listed key's answer);
`header_first_key_wins` on `unsign_first` (by induction on `pre`), `getCookie_iff` and its local lemma
`walk_unsign_inv`, which uses `unsign_walk`;
`unverified_never_str` on `returned_str_source`. No open goal remains.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: lines 344, 347 and 349 (`cases`: a hypothesis that
`IsTruthy` holds of `Member.absent`, of `Member.str []` and of `Member.falsy`), in `truthy_iff`; line 363 (`simp` at a
hypothesis: the first two units of the empty list are not `[115, 58]`), in `prefix_iff`; lines 437, 442, 447, 452, 455,
467, 472 and 477 (`rfl`, as a term: the empty list is the empty list, set against the hypothesis that it is not), in
`headerStage_part`; line 485 (`rfl`, as a term: `none` is `none`), in `signedPart_holds`; lines 502 (`rfl`, as a term:
`none` is `none`), 510 and 511 (`simp` at a hypothesis: `Member.absent` and `Member.falsy` do not count as true), 512
(`rfl`, as a term: `some Member.other` is itself) and 525 (`simp` at a hypothesis: `Member.str []` does not count as
true), in `cookiesPart_holds`; line 552 (`rfl`, as a term: the empty list is the empty list), in `cookiesStage_part`;
lines 655 (`rfl` after `cases`, on three goals: in the two for the answers `refused` and `raised` no variable stands
but the name that an arm of a `match` binds; the goal for the answer `ok` names that answer's string), 656, 657 and 658
(`rfl` after a split: each goal has `some (Sum.inr Member.absent)` on both sides), in `headerAsked_total`; line 708
(`rfl` after `cases`, as line 655: its two goals for the answers `refused` and `raised`), in `cookiesAsked_total`; and
line 864 (`rfl`, as a term: the empty list is the empty list), in `header_first_key_wins`. What the goals of lines 655
to 658 and of line 708 hold is by a reading of the definitions and of the tactics before each line, and by no run. That
is 25 lines in nine theorems. None of the nine is named under `theorems` in `CITATION.json`, and each states its fact
of every input it names. By a program over the file: the join `getCookie_iff`, which is named there, rests on
`truthy_iff`, `prefix_iff`, `headerStage_part`, `signedPart_holds`, `cookiesPart_holds` and `cookiesStage_part`;
`getCookieAsked_total`, named there, rests on `headerAsked_total` and `cookiesAsked_total`; `getCookieAsked_sound` and
`getCookieRun_sound`, named there, rest on none of the nine; and no other theorem uses `header_first_key_wins`. Line
350 stands beside the rule: its goal holds no variable (`Member.other` counts as true exactly when `IsTruthy` holds of
it), its `simp` rewrites that goal and the `exact` after it closes it, which is none of the rule's five. Not listed, by
the rule, since the goal or hypothesis each closes holds a variable: line 364, where `simp` closes the test of the
first two units of a one-unit list against `[115, 58]`; lines 588, 615, 627, 679, 721, 739, 761, 768, 774, 777, 778,
786, 787, 788, 789, 790, 815, 816 and 818, where `simp` closes a hypothesis whose right side is a constructor applied
to a variable of the theorem's statement (`some a`, `some r`, `some o`, `Checked.ok s`, `Sum.inr (Member.str s)` or
`Outcome.returned (Member.str s)`); lines 365, 397, 427 and 553, where `simp` closes, of a list built by `::` from
variables, that it is not empty (397 and 427, and 553 through `Member.truthy`) or that its first two units are `[115,
58]` (365); lines 380, 432, 433, 463, 596, 601, 602, 638, 644, 647, 699, 709, 710, 711, 712, 713, 714, 730 and 890,
where `rfl` closes a goal that holds a variable, in lines 602, 638, 644, 647, 710, 711 and 712 only in an arm of a
`match` that the goal does not take (by a reading and by no run); lines 362, 486, 507, 518, 519, 520, 528 and 687,
where a term `rfl` proves that a term which names a variable is itself; lines 833 and 878, where `cases` closes a
hypothesis that names a variable; lines 361, 515 and 884, where `rfl` stands only in a pattern of `obtain` or `rcases`,
which substitutes and closes nothing; and the other lines that hold `simp` or `simpa`, each on a goal or a hypothesis
that names a variable, some closing it and some rewriting it for the tactic after: 348 in `truthy_iff`; 353 in
`falsy_iff`; 360 in `prefix_iff`; 381 to 383 in `walk_unsign`; 399, 402, 405, 413, 416, 419 and 424 to 425 in
`headerPart_holds`; 438, 443, 448, 461, 468, 473 and 478 in `headerStage_part`; 482 in `signedPart_holds`; 491 to 493
in `signedStage_part`; 498, 506, 524 and 526 to 527 in `cookiesPart_holds`; 533 to 534, 536, 538, 540, 542 to 543 and
554 to 555 in `cookiesStage_part`; 576 to 577 in `getCookie_iff`; 584 and 589 to 591 in `unsignAsked_sound`; 598 in
`unsignAsked_total`; 609, 613, 616 to 617, 619, 622, 625 and 628 to 633 in `headerAsked_sound`; 640, 642, 649 and 653
in `headerAsked_total`; 666, 668, 672, 677, 680 to 683, 685 and 688 to 692 in `cookiesAsked_sound`; 701 and 705 in
`cookiesAsked_total`; 722 to 723 in `getCookieAsked_sound`; 744 in `ask_mem`; 767 in `unsign_ok_mem`; 783 in
`headerPart_str`; 798 in `signedPart_str`; 806, 812, 817 and 819 to 820 in `cookiesPart_str`; 845 and 848 in
`unsign_first`; 885 to 886 and 891 in `parse_unread_without_header`. No goal is closed by the `decide` tactic: `decide`
stands on 11 lines of the file outside its comments, 8 inside the definitions `headerPart`, `cookiesPart`,
`headerAsked`, `cookiesAsked` and `inDomain`, one in the statement of `prefix_iff` and two in `by_cases` tests (lines
407 and 514). The list was made by a read of every proof line of the file, lines 342 to 891, by hand against the rule;
no program of the tree makes it. Not established: that the list is whole. Work that would establish it: a listing by
the checker itself, or a second read of the file against the rule.

Of the theorems named under `theorems` in `CITATION.json`, `getCookie_iff` uses `truthy_iff`, `prefix_iff`,
`headerPart_holds`, `headerStage_part`, `cookiesPart_holds` and `cookiesStage_part` through its lemmas;
`getCookieAsked_sound` holds line 721 and uses `unsignAsked_sound`, `headerAsked_sound` and `cookiesAsked_sound`;
`getCookieRun_sound` uses `ask_mem`, `getCookieAsked_sound` and the three lemmas `getCookieAsked_sound` uses.

## The map from the library to the model

Arguments of the entry point: an undefined `req.headers.cookie` is `none` and a string one is `some` of its code
units; an object of the two fall-backs that counts as false is `none`, and one that is an object is `some` of its
member at the name, by the map below; each key of `secrets` is `Key.text` of its code units where it is a string,
`Key.null` where it is null and `Key.undefined` where it is undefined, in the list's order. A parse row is keyed by
the header and holds `Parsed.value` of the member at the name (`none` for undefined, `some` of a string's code units)
or `Parsed.raised`; a check row is keyed by the value and the key and holds `Checked.ok` of a string,
`Checked.refused` for false, or `Checked.raised`.

Outcomes, by exact class and identity and never by subclass:

- `Outcome.parseRaised`: the very exception object `cookie.parse` raised, leaving the middleware's call.
- `Outcome.checkRaised`: the very exception object `signature.unsign` raised, leaving it (line 557 or line 584).
- `Outcome.substrRaised`: an exception whose class is exactly `TypeError`, raised by the call of `substr` on the
  member of `req.cookies` (line 583), that leaves the middleware's call before the store's `get`, `generateId` and
  `next` are called.
- `Outcome.returned m`: the value `getcookie` returned, which line 228 sets as `req.sessionID`, with undefined as
  `Member.absent`, a string as `Member.str` of its UTF-16 code units, false, null, a number that is zero (0 or -0),
  NaN and the BigInt zero as `Member.falsy`, and any other value, each of which counts as true, as `Member.other`.

The options and messages are quoted as the source gives them: the identifier generator `generateId` is read from the
option `genid` (line 94), the store from the option `store` (line 100), the option `resave` at line 106 and the
option `saveUninitialized` at line 112, which lines 121 and 126 test through the variables `resaveSession` and
`saveUninitializedSession`, and the key list from the option `secret` (line 115) or `req.secret` (line 217). The
deprecation notice of `deprecate` at lines 574 and 587 is `cookie should be available in req.headers.cookie`; the
diagnostic messages of `debug` are `cookie signature invalid` (lines 560 and 591) and `cookie unsigned` (lines 564
and 595).

## What was held against the cited lines

Each clause was read against these lines of `package/index.js` at the sha256 above, as `CITATION.json` cites them:
- C0: lines 544, 228, 97, 115, 138-148, 210-213, 217, 560, 564, 574, 587, 591, 595, 551 and 692.
- C1: lines 545-550.
- C2: lines 550-551.
- C3: lines 546-547, 553-556 and 563-567.
- C4: lines 556-557 and 690-700.
- C5: lines 557-562.
- C6: lines 570-576.
- C7: line 579.
- C8: lines 580-583.
- C9: lines 583-593.
- C10: lines 580-582 and 594-597.
- C11: line 600.
No clause text names a line, a file or a release.

## Constants

The numerals the Lean file writes outside its comments are 2 (18 times, the count of code units `take` and `drop`
take for the prefix), 58 (23 times), 115 (23 times) and 65536 (3 times); the digits 1 and 2 also stand there as
the projections `.1` (13 times) and `.2` (17 times). 115 is `ord('s')`, 58 is `ord(':')` and 65536 is `2**16` in CPython, version line
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`. The Lean file holds no table of data and no `example`.

## Not established

Each item stands in `CITATION.json` under `not_established`, in the same order and in the same words.

- Not established: the parse (parameter `parse`): what `parse`, the function of the `cookie` module that `index.js` binds to `cookie` at line 17 and reads by property at line 551, at a release inside the range `package.json` line 17 gives, returns for a header: its split into pairs, its treatment of a name that occurs twice, and its decoding of a value. Work that would establish it: a node for that function at the release the run loads, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: the check (parameter `check`): that `unsign`, the function of the `cookie-signature` module that `index.js` binds to `signature` at line 23 and reads by property at line 692, at a release inside the range `package.json` line 18 gives, returns the value exactly when the signature it carries is the keyed digest of the value under the key, and false otherwise. Work that would establish it: a node for that function over M-SHA256, with a keyed-digest and base64 model, composed with this one in the same way.
- Not established: an exception from the parse: no cited line shows when `cookie.parse` raises, the dependency's bytes not being among the cited files; the half of clause 2 on that exception stays in the statement and in the model, with `Parsed.raised` and `Outcome.parseRaised`, as what the parse's parameter can answer, since the parameter has to answer for every outcome the call at line 551 can have. Work that would establish it: a cited reading of the dependency's parse at the release the run loads, or a case on a request whose header member is no string.
- Not established: a check that raises for a key that is a string: clauses 4 and 9 state an exception from the check, and no cited line shows for which keys `signature.unsign` raises, the dependency's bytes not being among the cited files. Work that would establish it: the check's node, which states when it raises.
- Not established: a key that is neither a string nor null nor undefined (a Buffer, a number, an object): the model's `Key` holds null, undefined or a string, a type restriction of the entry point, and the check's answer for such a key is the dependency's. Work that would establish it: an input kind for it and cases.
- Not established: a header that is neither undefined nor a string: the model's input holds a string or nothing, a type restriction of the entry point. Work that would establish it: an input kind and a case on a request built by hand.
- Not established: a value in the place of `req.signedCookies` or of `req.cookies` that counts as true and is not an object (a string, a number, true): clause 0 leaves it out, and the model's `some` holds a member read from an object. Work that would establish it: a scope clause for the member read of such a value, and cases.
- Not established: a parse answer whose member at `name` is neither undefined nor a string, as for a name that reads a member of the returned object's prototype chain: the model's answer holds undefined or a string. Work that would establish it: an answer kind for it and cases with such names.
- Not established: a check answer that is neither a string nor false. Work that would establish it: an answer kind for it; the check's node would show it is never given.
- Not established: a member of `req.cookies` that counts as true, is not a string and has a member `substr`, its own or inherited (a String object, say, or an object that defines one): the model's `other` has none. Work that would establish it: an input kind with that member's answer as a parameter.
- Not established: a request whose `headers` read gives no object, a request on which a read the cited lines make raises, and one on which the two reads of `signedCookies`, of `cookies` or of `secret` give two values, as an accessor member or a proxy may (one member is read twice at lines 210 and 217, at 570 and 571, and at 579 and 580): clause 0 leaves each out. Line 545 and the member reads at 553, 571 and 580 are the language's own. Work that would establish it: a scope clause and cases.
- Not established: a process in which, between the loading of the module and the return of the call, a built-in name the cited lines read was rebound, `Array.isArray` was replaced, or `substr` or `slice` was assigned or deleted on the prototype of strings: clause 0 leaves it out. Work that would establish it: a parameter for each, or a scope clause and cases.
- Not established: the diagnostic output of `debug` at lines 560, 564, 591 and 595 and the deprecation notices of `deprecate` at lines 574 and 587: `debug` is the function line 19 makes by the `debug` module and `deprecate` the function line 20 makes by the `depd` module, whose bytes are not among the cited files, so when either raises is not stated here; their answers are not used and they are no parameters: clause 0 takes each call to return, and the model has no outcome for an exception from one. Work that would establish it: a cited reading of the two dependencies at the releases the run loads, saying when each raises, then either that no call in scope does or an outcome for it with a case.
- Not established: the cookie name: the model does not carry it, the parse's answer and the two members being read at it. Line 97 takes as the name any value of the option that counts as true; a name that is not a string is left out by clause 0. Work that would establish it: none for one call with a string as the name; for another kind of name, a scope clause and cases; a name of the prototype chain falls under the item on the parse's answer.
- Not established: that the run observes the parse and the check by replacing the property `parse` of the `cookie` module object and the property `unsign` of the `cookie-signature` module object, which lines 551 and 692 read, before the middleware is constructed, which changes nothing only if the library reads them where the run replaced them. Work that would establish it: recording from the engine's own call events.
- Not established: that the outcome is the function's: `getcookie` is not exported (line 39 exports the middleware `session` alone) and the middleware's own return gives no value on any path, so the run reads its answer one step later, through recorders on the store's `get`, on the identifier generator `generateId` (the option `genid`) and on the middleware's third argument `next`: as the identifier the middleware hands to the store's `get` (line 500) when it counts as true and as `req.sessionID` at the call of `generateId` (lines 491-493, 379 and 159) when it counts as false, an exception as the one leaving the middleware's call, and the exit of clause 8 from the run's record of calls, as a `TypeError` that left before any of the three recorders was called; agreement on an exit is agreement with that reading of the library's inside at this release, which leans on line 228 and line 159 being the only lines that set `req.sessionID`, on lines 229 to 490 raising nothing for the request and the response the run builds, and on the calls of `debug` at lines 492 and 499 returning. Work that would establish it: recording from the engine's own call events at line 228.
- Not established: the language's own rules, which clauses 0 to 10 state or lean on and no cited line carries: which values count as false, that `substr(0, 2)` and `slice(2)` act on UTF-16 code units, that `===` between two strings compares them unit by unit, that a member read of an object with no such member gives undefined, and that `substr` called on a value that is not a string and has no such method raises `TypeError`; the cited lines carry the operators and the calls, and their meaning is the engine's. Work that would establish it: a cited reading of the language specification for these steps, or a model of them; for another engine release, the run repeated on it.
- Not established: what the middleware does with the answer: the store lookup, the generation of a new identifier, the setting of the cookie and every later step of the middleware. Work that would establish it: a node for each, the store lookup first.
- Not established: a string member of `req.signedCookies` holding a number of 65536 or more (a conjunct of `inDomain`): the theorems hold for every natural, and a string of the language holds UTF-16 code units, each below 65536, so no value has one. Work that would establish it: none for a string of the language.
- Not established: a string member of `req.cookies` holding a number of 65536 or more (a conjunct of `inDomain`): the theorems hold for every natural, and a string of the language holds UTF-16 code units, each below 65536, so no value has one. Work that would establish it: none for a string of the language.
- Not established: an empty key list (a conjunct of `inDomain`): the theorems hold for it, the walk over the keys answering false; the constructor refuses an empty array as the option `secret` (lines 138-140) and one value is wrapped in a list (lines 142-144 and 217), and clause 0 takes the option's array to have at the call the length and the elements it had when the middleware was made; an array emptied or otherwise changed in place after that making, an array of a subclass, a proxy over one, and an array with an accessor element or with no element at an index below its length are left out by clause 0. Work that would establish it: none for a middleware as its constructor returns it with its option's array untouched; for the others, a scope clause and cases.
- Not established: a key that is a string holding a number of 65536 or more (a conjunct of `inDomain`): the theorems hold for every natural, and a string of the language holds UTF-16 code units, each below 65536, so no key has one. Work that would establish it: none for a string of the language.
- Not established: the header: the domain does not read it, and no value of it is excluded; a list holding a number of 65536 or more stands for no header, since a string of the language holds UTF-16 code units, each below 65536, and it is inside the domain all the same: no request can carry it. Work that would establish it: none; no line of `getcookie` reads a unit of the header, which line 550 tests whole and line 551 hands whole to the parse.
- Not established: A check that gives one value and one key two answers at two of its calls: clause 0 leaves it out, the model's parameter being one function of the value and the key, which the entry point reads from one table. Work that would establish it: A parameter for each call in its order, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
