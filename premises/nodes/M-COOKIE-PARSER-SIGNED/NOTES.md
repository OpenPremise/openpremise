# M-COOKIE-PARSER-SIGNED: a Lean model of cookie-parser `signedCookies`

File: `grammar/CookieParserSigned.lean` (module `grammar.CookieParserSigned`, namespace `Assure.CookieParserSigned`,
no imports: core only). Library and release: `CITATION.json` (npm `cookie-parser` 1.4.7, its registry tarball, the
cited file `package/index.js`, sha256 `d0689887ae03828781b75ff5578c6957aab0d827d8b9b33dc5304589411b8950`, 182
lines). Proposed row: `ROWS.json`.

Surface: what the exported function `signedCookies` (line 27) returns and what it leaves in its first argument,
with the helper `signedCookie` (line 26) that it calls once for each name: which names move from the object into the
returned object, what each moved name holds there, which names stay, and what leaves the call when the outside
signature check raises. The outside check is the function `unsign` of the module `cookie-signature`, which line 16
binds to the name `signature` and line 143 calls; it is the one parameter.

## The statement

Strings are JavaScript strings, read as their UTF-16 code units. Every range is of `package/index.js` at 1.4.7.

0. The statement speaks of a call signedCookies(obj, k) of the function the module exports under the name
   signedCookies, in the module as loaded, the module being in strict mode. obj is an object with no prototype, and no
   proxy over one, whose own properties are plain data properties, writable, enumerable and configurable, added in one
   order, with string names none of which is a run of one or more decimal digits alone (the empty name is a name like
   any other), so that Object.keys gives them in the order they were added; each value is a string, undefined, or
   another value that is not a string. k, the call's second argument, is undefined, a string, or an array of strings
   as an array literal makes one, no subclass's and no proxy, with a data element at every index below its length. A
   string, wherever this statement says one, is a primitive string value. From the start of the call to its return
   nothing but the call's own deletions of clause 10 changes obj, and nothing changes the array; a check, or other
   code, that changes either meanwhile is left out, whatever it changes. The outside check, the function unsign of the
   module the file binds to the name signature, is taken as given, and each of its answers is taken to be a string,
   the value false, or an exception it raises. It gives one string and one key one answer at each of its calls. The
   helper asks the check by calling that function with the string after the value's first two code units and one key
   of the list of clause 2, and the check's answer is what that call returns or the exception it raises. From the
   loading of the module to the return of the call, each built-in name the cited lines read is bound as the language
   binds it, Array.isArray, Object.keys and Object.create are the language's own functions, and the members substr and
   slice that those lines read on a string are the language's own methods of strings, each as the language made it.
   Clause 1 says how the call visits the names; clause 2 says which keys the helper tries, a reading it makes after
   the tests of clauses 3 and 4 and before the loop of clauses 5 to 7; clauses 3 to 7 say what the helper does for one
   value, in the order it runs its tests, and each of clauses 4 to 7 speaks only of a value that no earlier one of
   them has ended; clauses 8 to 10 say what the call returns and what it leaves in obj, and clause 11 what leaves the
   call in their place. Each sentence of this clause that says something is so of the call, of the process the call is
   made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the
   statement speaks only of calls of which each is so, and says nothing of any other call. (8-8, 26-27, 129-129,
   143-143, 163-163.)
1. The call reads the names of obj once, by Object.keys, before its loop, and visits each in that order, passing the
   value held under it to the helper signedCookie with the call's own second argument. (164-164, 170-173.)
2. For a string value whose first two code units are the letter s followed by a colon, and for no other value, the
   helper reads its second argument into a list of keys, anew at each such value: an argument whose truth value is
   false, undefined and the empty string among them, gives the empty list; an array gives itself, its elements in
   their order; any other value gives a list holding that one value. (138-140.)
3. When the value is not a string, the helper returns undefined. (130-132.)
4. Otherwise, when the value's first two code units are not the letter s followed by a colon, a string of fewer than
   two code units included, the helper returns the value itself. (134-136.)
5. Otherwise the helper asks the outside check, for the value after its first two code units and each key of the
   list in turn, and returns the first answer that is not false. (142-147.)
6. Otherwise, when the check answered false for every key of the list, the empty list included, the helper returns
   false. (142-150.)
7. When the check raises for a key before any key's answer was other than false, that exception leaves the helper
   and the call, and no later key and no later name is asked. (142-143, 170-173.)
8. When every name has been visited, the call returns the object it created with no prototype at its start, holding
   exactly the names clause 10 sets, in the order they were set. (167-167, 181-181.)
9. A name whose value is strictly equal to the helper's answer for it, which is undefined for an undefined value and
   the same string for a string, stays in obj with its value and is not set in the returned object. (175-178.)
10. A name whose value is not strictly equal to the helper's answer is set in the returned object to that answer and
    deleted from obj, before the next name is visited. (175-178.)
11. When clause 7 ends the call at a name, nothing is returned, and obj holds every name it held at the start but
    those that clause 10 deleted at an earlier name, each with its value, in their order. (143-143, 172-177.)

### What was held against the cited lines

- Each clause was held against its own ranges: clause 0 against 8-8, 26-27, 129-129, 143-143, 163-163; clause 1
  against 164-164, 170-173; clause 2 against 138-140; clause 3 against 130-132; clause 4 against 134-136; clause 5
  against 142-147; clause 6 against 142-150; clause 7 against 142-143, 170-173; clause 8 against 167-167, 181-181;
  clause 9 against 175-178; clause 10 against 175-178; clause 11 against 143-143, 172-177.
- Clause 0's text names the export by its name, `signedCookies`, and the check by the function `unsign` and the name
  `signature` the file binds it to; it holds no line number. Line 143 is the call of `unsign` with the string after
  the first two code units and one key of the list, which clause 0 ties the words asks and answer to.
- Clauses 7 and 11 stand in the statement: lines 129-151 and 163-182 hold no handler, so a raise of the check leaves
  the helper and the call. The item on a raise of the check under Not established says what no cited line says of
  the check.
- Clause 8 says "in the order they were set": for the names clause 0 takes (none of them decimal digits alone)
  Object.keys on the returned object gives the order of assignment; the model's first list is in visiting order,
  which is that order.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 6-9, 24-28, 126-182 of the pinned 1.4.7 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call signedCookies(obj, k) of the function the module exports under the name signedCookies," | condition, explicit | index.js 163-163 names the function, 26-27 its export |
| 1, a phrase | "the module being in strict mode." | shown | index.js 8-8 |
| 1, second part | "obj is an object with no prototype, and no proxy over one," | condition, what the call is handed |  |
| 1, third part | "k, the call's second argument, is undefined, a string, or an array of strings as an array literal makes one," | condition, what the call is handed |  |
| 2 | "A string, wherever this statement says one, is a primitive string value." | definition |  |
| 3, first part | "From the start of the call to its return nothing but the call's own deletions of clause 10 changes obj," | condition, the process |  |
| 3, second part | "a check, or other code, that changes either meanwhile is left out, whatever it changes." | condition, explicit |  |
| 4, first part | "The outside check, the function unsign of the module the file binds to the name signature, is taken as given," | treatment |  |
| 4, second part | "and each of its answers is taken to be a string, the value false, or an exception it raises." | condition, what an answer is |  |
| 5 | "It gives one string and one key one answer at each of its calls." | condition |  |
| 6, first half | "The helper asks the check by calling that function with the string after the value's first two code units" | shown | index.js 143-143 |
| 6, second half | "and the check's answer is what that call returns or the exception it raises." | definition |  |
| 7 | "From the loading of the module to the return of the call, each built-in name the cited lines read is bound as the language binds it," | condition, the process |  |
| 8 | "Clause 1 says how the call visits the names;" | treatment |  |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types: `Val` (`text`, `undef`, `other`), `Keys` (`none`, `one`, `many`), `Answer` (`text`, `refused`, `raised`),
  `Dec` (`notText`, `plain`, `unsigned`, `refused`), `Step` (`gives`, `raised`), `Outcome` (`returned signed left`,
  `raised left`), each deriving `Repr` and `DecidableEq`; `Params` and `Asks` hold functions and derive nothing.
  `pfx := [115, 58]`. `keyList` is clause 2's reading.
- The Prop. `SignsCookies P obj keys o := ∃ ks, KeysRead keys ks ∧ Walk P ks obj o`. `KeysRead` (clause 2) has one
  constructor for undefined, one for the empty string, one for a string that is not empty and one for an array.
  `Helps P ks v st` (clauses 3 to 7) has one constructor per exit: `notText`, `plain`, `unsigned` (a split
  `ks = pre ++ k :: post`, every key of `pre` answered false, `k` answered a string), `refused` (every key answered
  false) and `raised` (such a split whose key raised). `Same v d` is clause 9's strict equality: undefined and
  undefined, a string and `Dec.plain` of the same string, a string and `Dec.unsigned` of the same string. `Walk`
  (clauses 1 and 8 to 11) has `nil`, `stay` and `stayRaised`, `move` and `moveRaised`, and `raised`, whose outcome
  holds that name and every name after it. Over the file with its comments removed, the declarations `SignsCookies`
  names, directly or through others, are `KeysRead`, `Helps`, `Same`, `Walk`, `pfx` and the types `Val`, `Keys`,
  `Answer`, `Dec`, `Step`, `Outcome` and `Params`: of the program it names `pfx` alone.
- The program, from the control flow of lines 129-182: `tryKeys` (the loop of 142-148 and the return at 150; it
  calls itself on the tail of the list it matches, and stops at the first answer that is not false),
  `signedCookie` (the string test by the match on `Val.text`, the prefix test by `List.take 2` against `pfx`, then
  `keyList`, then `tryKeys` on `List.drop 2`; it does not call itself), `differs` (the test at 175 as a Bool),
  `keep` and `put`, and `signedCookies` (it calls itself on the tail of the list of pairs it matches, and passes the
  second argument unchanged to the helper at each name, as line 173 does).
- `signedCookies` and `signedCookiesAsked` write their binders otherwise than a `variable` line would give: each
  takes the list of pairs and the second argument after the colon, as `List (List Nat × Val) → Keys → Outcome` and
  `List (List Nat × Val) → Keys → Option Outcome`, and matches on them, where the signatures of the theorems name them
  as the binders `(obj : List (List Nat × Val)) (keys : Keys)`; the type is the same.
- The program over answers that may be absent: `tryKeysAsked`, `signedCookieAsked`, `signedCookiesAsked`, which
  read `Q.unsign` where the program reads `P.unsign`, return `none` at an absent answer, and ask nothing for a later
  name once a name has raised. `ask` is the table lookup (first row whose key equals the question; no row, `none`);
  `signedCookiesRun` is the entry point.
- What the entry point reaches. The declarations
  `signedCookiesRun` names, directly or through other definitions of the file, in the file's order: the types `Val`,
  `Keys`, `Answer`, `Dec`, `Step`, `Outcome` and the structure `Asks`, and the definitions `pfx`, `keyList`,
  `differs`, `keep`, `put`, `tryKeysAsked`, `signedCookieAsked`, `signedCookiesAsked` and `ask`. Of these
  definitions, `tryKeysAsked` and `ask` each call themselves on the tail of the list they match, and
  `signedCookiesAsked` calls itself on the tail of the list of pairs it matches; `pfx`, `keyList`, `differs`,
  `keep`, `put` and `signedCookieAsked` do not call themselves. The file holds `partial` 0 times, `termination_by`
  0 times, `decreasing_by` 0 times and `let rec` 0 times. It holds 0 double quote characters and 0 attributes.
- Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
  `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
  which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
  test between literals on the way to closing it. By the rule: lines 284 and 285 (`rfl`: `keyList` at `Keys.none` and
  at `Keys.one []` is the empty list), in `read_keyList`; line 379 (`simp` at a hypothesis, on twelve goals: in three
  of them, for `Val.undef` with `Dec.refused` and for `Val.other` with `Dec.notText` and with `Dec.refused`, the
  hypothesis it closes holds no variable; the others name the string of a constructor or are not closed by it) and line
  384 (`simp`, on three goals: the one for `Val.undef` with `Dec.notText` holds no variable), in `differs_false_iff`;
  lines 433 and 439 (`rfl`: `true` is `true`), in `prog_walk`; and lines 603 and 606 (`rfl`, as one part of a term in
  angle brackets: `true` is `true`, and `false` is `false`), in `step_returned`. What the goals of lines 379 and 384
  hold is by a reading of `differs` and of the case splits before each `simp`, and by no run. That is 8 lines in four
  theorems. None of the four is named under `theorems` in `CITATION.json`, and each states its fact of every input it
  names. By a program over the file: the join `signedCookies_iff`, which is named there, rests on `read_keyList`,
  `differs_false_iff` and `prog_walk`; the other theorems named there rest on none of the four; and `step_returned` is
  used by `unprefixed_stays`, `plain_never_lands` and `refusal_lands`. Line 404 stands beside the rule: it closes the
  hypothesis that `false` is `true`, in which no variable stands, by `Bool.noConfusion`, which is none of the rule's
  five. Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines 287, 292, 361, 362,
  423, 516, 520, 522, 532, 533, 538, 543 and 546, where `rfl` closes a goal that holds a variable, at line 522 only in
  an arm of a `match` that the goal does not take (by a reading and by no run); lines 311, 315, 318, 360 and 599, where
  a term `rfl` proves that a term which names a variable is itself; lines 465, 496, 504, 509, 552, 578, 585, 625, 639,
  640, 641, 643, 644, 665 and 686, where `simp` closes a hypothesis that names a variable; and the other lines that
  hold `simp` or `simpa`, each on a goal or a hypothesis that names a variable, some closing it and some rewriting it
  for the tactic after: 279 in `keyList_read`; 286 in `read_keyList`; 295 in `tryKeys_skip`; 301 in `tryKeys_refused`;
  316, 319, 321, 328 and 333 in `tryKeys_cases`; 346 and 352 in `helps_prog`; 363, 365, 367, 369, 372 and 374 in
  `prog_helps`; 396, 400, 405 and 413 in `walk_prog`; 426, 429, 435, 441 and 443 in `prog_walk`; 461, 463, 467, 469 and
  472 in `tryKeysAsked_sound`; 479 to 480 and 482 to 485 in `signedCookieAsked_sound`; 491, 494, 498, 500, 506 and 511
  in `signedCookiesAsked_sound`; 518 in `tryKeysAsked_total`; 529 and 531 in `signedCookieAsked_total`; 541 and 545 in
  `signedCookiesAsked_total`; 555, 557 and 560 in `ask_mem`; 577 in `keep_returned`; 584 in `put_returned`; 594, 602
  and 605 in `step_returned`; 621 in `unprefixed_stays`; 636 and 642 in `signedCookie_plain`; 652 in
  `plain_never_lands`; 682 in `refusal_lands`; 697 in `first_key_wins`. No proof line of the file holds the word
  `decide`. The list was made by a read of every proof line of the file, lines 273 to 697, by hand against the rule; no
  program of the tree makes it. Not established: that the list is whole. Work that would establish it: a listing by the
  checker itself, or a second read of the file against the rule.
- Entry-point signature: `signedCookiesRun` takes the pairs, the second argument and the check's table in this
  node's own `Val`, `Keys` and `Answer` and decodes nothing. This differs from a signature over plain data alone: a
  case's literals are built with these constructors.

### From a call to the entry point's arguments, by exact type

- A value in obj: a string as `Val.text` of its UTF-16 code units, undefined as `Val.undef`, any other value as
  `Val.other`. The pairs are the names of obj by `Object.keys` before the call, each name as its code units.
- The second argument: undefined as `Keys.none`, a string as `Keys.one` of its code units, an array of strings as
  `Keys.many` of their code units in order.
- Each recorded question of the check: the pair of the code units of its two arguments (the string after the
  prefix, and the key), with the answer as `Answer.text` of the returned string's code units, `Answer.refused` for
  the returned false, `Answer.raised` for a raise.

### From the library's observed outcome to a constructor, by exact kind

- A call that returns is `Outcome.returned`. Its first list is the returned object's names by `Object.keys`, each
  with its value: undefined as `Dec.notText`, false as `Dec.refused`, a string as `Dec.unsigned` of its code units
  (a moved name never holds the value itself, which is `plain_never_lands`, so `Dec.plain` never stands in it).
  Its second list is the names obj holds after the call, by `Object.keys`, each with its value read as the input's
  kinds are.
- A call that raises is `Outcome.raised` only where the raised object is the very exception the recorder saw the
  check raise, with the names obj holds when the call has raised. Any other raise has no constructor and is a
  disagreement.

## Theorems (all closed; axioms at most propext, Quot.sound, Classical.choice)

In the Lean gate's report each theorem below depends on `propext` alone; one constant Lean generates for the file,
`ask.congr_simp`, depends on `Quot.sound`.

```lean
theorem signedCookies_iff (P : Params) (obj : List (List Nat × Val)) (keys : Keys) (o : Outcome) :
    signedCookies P obj keys = o ↔ SignsCookies P obj keys o

theorem signedCookiesAsked_sound (Q : Asks) (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (o : Outcome) (h : signedCookiesAsked Q obj keys = some o) (hA : Agrees Q P) :
    signedCookies P obj keys = o

theorem signedCookiesAsked_total (P : Params) (obj : List (List Nat × Val)) (keys : Keys) :
    signedCookiesAsked P.asks obj keys = some (signedCookies P obj keys)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem signedCookiesRun_sound (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (unsign : List ((List Nat × List Nat) × Answer)) (o : Outcome)
    (h : signedCookiesRun obj keys unsign = some o) (hC : Covers unsign P) :
    signedCookies P obj keys = o

theorem unprefixed_stays (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val)) (n s : List Nat)
    (hm : (n, Val.text s) ∈ obj) (hp : s.take 2 ≠ pfx)
    (h : signedCookies P obj keys = Outcome.returned sg lf) : (n, Val.text s) ∈ lf

theorem plain_never_lands (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val))
    (h : signedCookies P obj keys = Outcome.returned sg lf) : ∀ n s, (n, Dec.plain s) ∉ sg

theorem refusal_lands (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val)) (n s : List Nat)
    (hm : (n, Val.text s) ∈ obj) (hp : s.take 2 = pfx)
    (hr : ∀ k, k ∈ keyList keys → P.unsign (s.drop 2) k = Answer.refused)
    (h : signedCookies P obj keys = Outcome.returned sg lf) : (n, Dec.refused) ∈ sg

theorem first_key_wins (P : Params) (keys : Keys) (k : List Nat) (ks : List (List Nat)) (s u : List Nat)
    (hl : keyList keys = k :: ks) (hp : s.take 2 = pfx) (hk : P.unsign (s.drop 2) k = Answer.text u) :
    signedCookie P keys (Val.text s) = Step.gives (Dec.unsigned u)
```

The join carries no hypothesis on the input, so `inDomain` has no theorem of its own. The lemmas the join comes
apart into are in the file: `keyList_read` and `read_keyList` (clause 2), `tryKeys_skip` (a run of keys all
answered false is skipped), `tryKeys_refused`, `tryKeys_cases`, `helps_prog` and `prog_helps` (the helper),
`differs_false_iff` (clause 9's equality against the test at 175), `walk_prog` and `prog_walk` (the walk). No open
goal. Under `theorems` in CITATION.json stand nine names: `prop`, `function`, `join`, `domain`, `asked`,
`asked_sound`, `asked_total`, `entry` and `entry_sound`; the other names are those above.

## The parameter

The outside check `Params.unsign`, on the value after its first two code units and one key (returned a string;
returned false; raised). It is asked only for a string value whose first two code units are the letter s and a
colon, for the keys of the list in order, up to and including the first whose answer is not false. Four of the
theorems above take a hypothesis on it: `signedCookiesAsked_sound` (`hA : Agrees Q P`), `signedCookiesRun_sound`
(`hC : Covers unsign P`), `refusal_lands` (`hr`, every key's answer false) and `first_key_wins` (`hk`, the first
key's answer a string); the other five take none. Its Not established item names line 16 (the binding) and line 143
(the call).

## The domain and its thresholds

`inDomain` stands in the file with `digitsOnly` and `unitsOk`. Its bounds: 32 names; a name of 256 code units; a
string value of 4096 code units; a code unit of 65535 in a name, in a value and in a key; an array of 8 keys; a key
of 256 code units (six bounds, the one on units in three places). Thresholds inside the surface: the prefix (a string
of no code unit, of one, of exactly the two of the prefix, of three with the prefix first; the letter in upper case;
the two units in the other order); the second argument's truth value (undefined, the empty string and a string of
one code unit; an empty array and an array holding the empty string).

## Constants

The prefix's code units 115 and 58, the digit bounds 48 and 57 and the bound 65536 are the values the standard
library of the pinned interpreter gives, `python3.14` reporting `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`
(`ord` on the letter s, the colon and the two digit characters, and `0x10000`). The file holds no table taken from a
data file and no `example`.

## Not established

- Not established: the outside check: what the function unsign of cookie-signature 1.0.6 computes, that is, for which
  value and key it returns a string and which string, for which it returns false, and for which arguments it raises;
  its distribution file is not among the cited files, no line of it is cited, and no sentence of this node says what it
  computes (the check is bound at package/index.js line 16 and called at line 143). Work that would establish it: a
  node for that function written from its own pinned file, over the tree's models of the digest and of the MAC that its
  lines call for, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: an answer of the check that is neither a string, nor false, nor a raise: clause 5's test is strict inequality with false, so any other value would be returned as the helper's answer, and the model's answer type cannot hold it. Work that would establish it: the check's node, which states its answers, or an answer kind and cases with a replaced check.
- Not established: a raise of the check, and an answer string equal to the whole value: the model carries both (clauses
  7 and 11, and under clause 9 a prefixed value that stays), and whether the check at 1.0.6 raises, or returns the
  whole value, for a string and a string key is read from no cited line; clauses 5, 7 and 11 state these exits for
  whatever answer the check gives, and no cited line says for which arguments it gives them. Work that would establish
  it: the check's node, which states for which arguments it raises and what it returns; the pinned release of the
  package that holds the check, cookie-signature 1.0.6, among the inputs of a run that records the check and never sets
  it; and the composition of this node with a node for that package's function unsign; or, where it raises only for a
  key that is not a string, an input kind for such a key, with cases.
- Not established: which key the check was asked with: the model asks the check with the key as the list gives it; that the library's key at line 143 is the list's element at the loop's index, and not a copy, is the program's reading of the cited lines. Work that would establish it: none beyond the recorded table, whose keys are the arguments the recorder received.
- Not established: a second argument that is neither undefined, nor a string, nor an array of strings: null, false, 0 and NaN give the empty list like undefined; a number other than 0 and NaN, the boolean true, an object that is no array, or a function is wrapped in a one-element list and passed to the check; an array whose elements are not all strings passes them to the check as they are; the model's input type Keys holds none of these. Work that would establish it: an input kind for each and cases.
- Not established: a second argument that is an array of strings of another make: one with an accessor at an index or
  with no element at an index below its length, an array of a subclass, or a proxy over an array (for each prefixed
  value, line 143 reads the element at each index the loop reaches, and an accessor's code would run there): clause 0
  leaves each out. Work that would establish it: a scope clause and cases for each.
- Not established: a value in obj that is neither a string nor undefined: the model holds it as one kind, Val.other, and does not carry which value it was; the helper returns undefined for it and clause 10 moves it, so the returned object holds undefined under that name. Work that would establish it: an input kind that carries the value, and cases.
- Not established: a first argument that is no object, or an array: for undefined and null the reading of the names by Object.keys at line 164 raises and the model has no outcome for it; another primitive is read by Object.keys at line 164 as an object (a string by its index names); an array's names are array indices; the model's input is a list of name and value pairs and holds none of these. Work that would establish it: an input kind and an outcome for each, and cases.
- Not established: an obj of another shape: one with a prototype, whose inherited properties are never visited but could be read; one whose properties are accessors, not writable, not enumerable, not configurable (whose deletion at line 177 raises under the strict mode of line 8), or named by symbols; a proxy; a frozen or sealed object; the model's input is a list of name and value pairs and holds none of these. Work that would establish it: an input kind for each and cases.
- Not established: a check, or other code, that changes `obj` or the array of keys between the start of the call and
  its return, whatever it changes, the call's own deletions apart: clause 0 leaves it out. Work that would establish
  it: a scope clause and cases.
- Not established: the order of the names: clause 1 visits them in the order Object.keys gives, which for the objects of clause 0 is the order they were added; the model takes the list in that order and does not model the engine's ordering of names that are array indices. Work that would establish it: a model of the ordering of own property keys, and cases with such names.
- Not established: the engine's own rules, which clauses 1 to 11 state or lean on and no cited line carries: that typeof gives the word string for a string value and for no other, a string object included; that substr(0, 2) gives a string's first two code units, or the whole string when it has fewer, and slice(2) the code units after them; that !== between two strings is false exactly when their code units are the same, is false between undefined and undefined, and is true between undefined or false and any value of another type; that the truth test is false for undefined and the empty string and true for a string that is not empty and for every array; that Array.isArray is true for an array; that Object.keys gives an object's own enumerable string names; that an object created with no prototype takes a new name by assignment as an own property, the name __proto__ included; that delete removes a configurable own property; and that a raise with no handler in the cited lines leaves the call. Work that would establish it: a cited reading of the language standard's sections for each, at the edition the run's engine implements, or a model of them.
- Not established: a process in which String.prototype.substr, String.prototype.slice, Object.keys, Object.create or
  Array.isArray was replaced between the loading of the module and the return of the call: the cited lines read each by
  name at each call that reaches its line, and clause 0 leaves such a process out. Work that would establish it: a
  scope clause and cases.
- Not established: the middleware cookieParser exported at line 23 (39-73): its early return when the request already holds parsed cookies in req.cookies, its empty cookie header, its reading of its own first argument at 40-42, its call of the header parser cookie.parse at 60 and the order at 63-69, in which the signed values then pass through the JSON step JSONCookies at 65. Work that would establish it: a node for the middleware cookieParser, composed with this one.
- Not established: the JSON step, JSONCookie and JSONCookies at 83-118: the prefix j and a colon, the call of JSON.parse and the truth test at 112. Work that would establish it: a node for them, with a JSON model.
- Not established: the header parser cookie.parse of the dependency cookie 0.7.2 called at 60, which gives the object the middleware cookieParser passes here. Work that would establish it: a node for it.
- Not established: that the run observes the check by replacing the function unsign on the module object the dependency exports, after the module is loaded, no argument of the call carrying it, which changes nothing only if the library reads it where the run replaced it: line 143 reads it through the name bound at line 16 at each call. Work that would establish it: recording from the engine's own call events.
- Not established: an outside check that answered one question two ways in one case: such a case is void. Work that would establish it: none in a model; the run counts it.
- Not established: more than 32 names: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with larger objects.
- Not established: two pairs with the same name: an object holds a name once, so no call can give the model such a list, and the model's list type can hold one. Work that would establish it: none for an object as clause 0 describes it.
- Not established: a name of decimal digits alone: the engine visits such names, where they are array indices, before the others and in numeric order, not in the order they were added, which the model's list does not follow; the conjunct is wider than the engine's rule and also leaves out a digit name that is no array index. Work that would establish it: a model of the ordering of own property keys, and cases with such names.
- Not established: a name above 256 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer names.
- Not established: a string value above 4096 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer values.
- Not established: a unit of 65536 or above in a name, a string value or a key: a JavaScript string holds no such code unit, so no call can give the model one, and the model's Nat can hold one. Work that would establish it: none for a string as the engine holds it.
- Not established: a recorded answer of the outside check that holds a code unit of 65536 or above: inDomain reads the pairs and the second argument alone and not the check's table, so a string the table gives as Answer.text, and so as Dec.unsigned, is held to no bound, and the model's Nat can hold such a unit. Work that would establish it: none for a string as the engine holds it.
- Not established: more than 8 keys in an array: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with more keys.
- Not established: a key above 256 code units, as the one key or in an array: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer keys.
- Not established: a check that gives one string and one key two answers at two of its calls: clause 0 leaves it out, the model's parameter being one function of the string and the key, which the entry point reads from one table. Work that would establish it: a parameter for each call in its order, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
