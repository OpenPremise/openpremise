# M-COOKIE-PARSE: a Lean model of the header parse of the npm package cookie

File: `grammar/CookieParse.lean` (module `grammar.CookieParse`, namespace `Assure.CookieParse`, no imports: core
only). Library and release: `CITATION.json` (npm `cookie` 0.7.2, its registry tarball; the cited file
`package/index.js`). Proposed rows: `ROWS.json`.

Surface: what `parse(str, opt)`, the module's export, returns and what it throws: the test of the header's kind,
the short header, the choice of decoder, the search for each pair's `=` and `;`, the step back over a part with no
`=`, the trimming of the name and the value, the first assignment of a name and the skipping of every later one, the
removal of one pair of double quotes, what it does with the decoder's answer and with its throw, the name
`__proto__`, and the end of the loop.

## The statement

The lines in parentheses are lines of `package/index.js` in the 0.7.2 tarball (sha256
`a88f6d7257e3403b727b90a2f3f5c03591e14eaa0b217c501b7071074f080e42`, 335 lines); in CITATION.json they are the citations
and the clause texts carry no line.

0. The statement speaks of a call `parse(str, opt)` of the function the module's own lines define under that name and
   export, as the module is loaded with nothing on the module path but its own file, in a process in which, from the
   loading of the module to the end of the call, the names the cited lines read from the module and from the
   language's built-in names, `decodeURIComponent` apart, are bound as the release's own lines and the language bind
   them, and the objects so bound, `Object.prototype`, `String.prototype`, `Function.prototype` and the function the
   module holds as `__hasOwnProperty` among them, are as those lines and the language made them. Strings are
   JavaScript strings, taken as their UTF-16 code units, and every position is a code-unit index from 0. `str` is a
   string, or a value of any other kind, one whose `typeof` is not `'string'`, a `String` wrapper object among them.
   `opt` is left out or is another falsy value, of which nothing is read, or is a truthy value whose member `decode`,
   read once, is falsy, or is an object whose own data member `decode` is a function that, called with one string,
   returns a string or throws. The decoder asked on a value is one call: the call the module's `tryDecode` makes of
   the caller's `decode` function with that value, or the call the module's own `decode` makes, with that value, of
   what the global name `decodeURIComponent` holds when it is called; what that call returns or throws is taken as
   given. The decoder gives one value one answer at each of its calls in a call of parse. The returned object is read
   by its own properties, each a key with its value, listed with the keys ascending by code units, a proper prefix
   first. Clauses 1 and 2 stand first, in the order the call runs them, and clause 3 says which decoder clause 10
   asks; clauses 4 to 12 describe one iteration of the loop, from a start position that is 0 in the first iteration,
   in the order the iteration runs them; each clause speaks only of a call and an iteration that no earlier clause has
   ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or
   of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement
   speaks only of calls of which each is so, and says nothing of any other call. (15, 24, 100, 102, 105, 110, 111,
   115, 134, 304-308 and 329-335.)
1. When `str` is not a string, the call throws `TypeError` with the message "argument str must be a string" and
   reads nothing of `opt`. (101-103.)
2. Otherwise, when `str` has fewer than two code units, the call returns an object with no own property and asks no
   decoder. (105-108.)
3. Otherwise the decoder in effect is `opt.decode` when `opt` is truthy and that member is truthy, and is otherwise
   the module's own `decode`, which returns its argument unchanged when the argument holds no `%` and otherwise
   returns what `decodeURIComponent` returns for it, or throws what it throws. (110 and 304-308.)
4. Each iteration first finds the first `=` at or after the start, and when there is none the call returns the
   object built so far. (116-117 and 150.)
5. Otherwise the iteration finds the first `;` at or after the start, and when there is none the pair ends at the
   end of `str`, and otherwise at that `;`. (119-122.)
6. When that `;` stands before the `=`, the iteration assigns nothing and asks no decoder, and the next start is one
   after the last `;` that stands before the `=`. (123-126.)
7. Otherwise the name is the code units from the start up to the `=`, with every leading and every trailing space
   (code unit 32) and tab (code unit 9) removed. (129-131, 153-159 and 161-167.)
8. When the object already has an own property of that name, the iteration assigns nothing and asks no decoder.
   (133-134.)
9. Otherwise the trimmed value is the code units after the `=` up to the pair's end with every leading and every
   trailing space and tab removed, and the raw value is the trimmed value itself, or, when the trimmed value's first
   code unit and its last are both the double quote (code unit 34), the trimmed value with one code unit removed
   from each end, so that a trimmed value of one double quote alone gives an empty raw value. (135-143, 153-159 and
   161-167.)
10. The value assigned is what the decoder in effect returns for the raw value, or the raw value itself when the
    decoder throws, whatever it throws. (144 and 329-335.)
11. The assignment gives the object an own property of that name holding that value, except under the name
    `__proto__`, for which the setter the object inherits ignores a string and the object gains no own property, the
    decoder having been asked all the same. (24, 105, 134 and 144.)
12. After an iteration that reached clause 8, the next start is one after the pair's end, and the call returns the
    object built so far when that next start is not below the length of `str`, and otherwise the next iteration
    begins at it; after clause 6 the next iteration always begins at clause 6's next start, which is at most the
    position of the `=` and so is below the length. (125-126 and 147-150.)

### What was held against the cited lines

- Each clause was held against the lines of `package/index.js` in its parenthesis above: clause 0 against 15 (the
  export of `parse`), 24 (`__hasOwnProperty`, the captured `Object.prototype.hasOwnProperty`), 100 (the header of
  `parse`), 105, 111 (the start position, set to 0) and 115; clause 1 against 101-103; clause 2 against 105-108;
  clause 3 against 110 and 304-308 (`decode`); clause 4 against 116-117 and 150; clause 5 against 119-122; clause 6
  against 123-126; clause 7 against 129-131, 153-159 (`startIndex`) and 161-167 (`endIndex`); clause 8 against
  133-134; clause 9 against 135-143, 153-159 and 161-167; clause 10 against 144 and 329-335 (`tryDecode`); clause 11
  against 24, 105, 134 and 144; clause 12 against 125-126 and 147-150.
- In particular: `startIndex` (153-159) is a do-while that reads the code unit at its start before it tests the
  bound, which for the name meets the `=` itself and for the value meets the `;` or the end, neither a space nor a
  tab, so the plain "every leading space and tab removed" holds; a trimmed value of one double quote passes the
  `charCodeAt` test of line 138 with both ends at one code unit and gives `slice` a start past its end, the empty
  string, as clause 9 says; the `continue` of line 126 goes to the loop test `index < len` of line 148, as clause
  12 says.
- In CITATION.json and ROWS.json the clause texts carry no code markup and no line; the parentheses above are the
  citations, one entry per range, a single line N written N-N. The thirteen clauses above, C0 to C12, are
  CITATION.json's clause texts, character for character once the back-ticks and the parenthesis that ends each
  clause are removed.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 13-25, 96-136, 300-335 of the pinned 0.7.2 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call parse(str, opt) of the function the module's own lines define under that name and export," | condition, explicit, its process condition included | index.js 100-100 names the function, 15-15 its export |
| 2, first part | "Strings are JavaScript strings, taken as their UTF-16 code units," | definition |  |
| 2, second part | "str is a string, or a value of any other kind," | condition, what the call is handed; it leaves no call out |  |
| 2, third part | "opt is left out or is another falsy value," | condition, what the call is handed |  |
| 2, a phrase | "of which nothing is read, or is a truthy value whose member decode, read once," | shown | index.js 110-110 |
| 3, first part | "The decoder asked on a value is one call:" | definition |  |
| 3, second part | "the call the module's tryDecode makes of the caller's decode function with that value," | shown | index.js 110-110, 304-308, 329-335 |
| 3, third part | "what that call returns or throws is taken as given." | treatment |  |
| 4 | "The decoder gives one value one answer at each of its calls in a call of parse." | condition |  |
| 5 | "The returned object is read by its own properties, each a key with its value," | treatment |  |
| 6 | "Clauses 1 and 2 stand first, in the order the call runs them," | treatment |  |
| 6, a phrase | "from a start position that is 0 in the first iteration," | shown | index.js 111-111 |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- A string is `List Nat`, its UTF-16 code units. `Header` (`str units`, `notString`), `Opt` (`default`, `custom`),
  `Dec` (`ok v`, `raised`) and `Outcome` (`typeError`, `returned entries`) derive `Repr` and `DecidableEq`.
  `Params` holds the one parameter, `dec : List Nat → Dec`, the decoder asked on a value; `Asks` holds
  `dec : List Nat → Option Dec`. `protoName` and `keyLt` are given with their bodies. No character literal and no
  string literal is used: every code unit is written as its number (9, 32, 34, 37, 59, 61 and the nine of
  `protoName`).
- The Prop states the clauses in its own words: `FirstFrom` (the first position at or after a start holding a
  code unit), `NoneFrom`, `LastBefore` (the last position before the `=` holding `;`), `Blank` (a space or a tab),
  `Trimmed` (a span with every leading and every trailing blank removed; a span of blanks alone leaves the empty span
  at its end), `PairEnd` (clause 5), `Owns` (clause 8, membership in the object built so far), `Unquote` (clause 9,
  by the list's head and last element) and `Decoded` (clauses 3 and 10). `Iterates P opt s i obj r` is the loop of
  clauses 4 to 12 from the start `i` and the object built so far `obj` (its own properties in the order of their
  first assignment) to the object `r`, with eight constructors: `noEquals` (clause 4), `stepBack` (clauses 6 and
  12, which always goes on), `skipEnds` and `skipGoes` (clause 8, ending or going on by clause 12), `assignEnds`
  and `assignGoes` (clause 11, an own property added), `protoEnds` and `protoGoes` (clause 11, the name `__proto__`,
  the decoder asked and no own property added). `Parses P opt header` has three constructors: `notString`
  (clause 1), `short` (clause 2) and `loop` (clauses 3 to 12 and clause 0's reading of the object: the entries are
  the members of the object the loop leaves, stated as membership, in `List.Pairwise` order by `keyLt`). The Prop
  calls none of the program's helpers.
- The program follows the source's control flow: `indexOf` and `lastIndexOf` (over `idxOf` and `lastIdx`, each
  of which calls itself on the tail of the list it matches), `isBlank`, `startIndex` and `endIndex` (lines
  153-167, `startIndex` and `endIndex` of `index.js`, each calling itself on a count of steps less one, given the
  length plus one), `slice`, `decode` (lines 304-308, the module's own `decode`), `decoderOf` (line 110, the choice
  of `dec` between `opt.decode` and `decode`), `tryDecode` (lines 329-335, `tryDecode`), `hasKey` (line 134, the
  call of `__hasOwnProperty` on `obj` and `key`), `assign` (line 144, the assignment to `obj[key]`, the `__proto__`
  setter ignoring a string), `pair` (lines 129-145), `iterate` (one pass of lines 116-147: `none` is the break of
  line 117, after `indexOf` finds no `=`, otherwise the next index and the object) and `loop` (the do-while of
  lines 115-148, calling itself on a count of iterations less one, given the length plus one). `sortKeys` lists
  the object's entries with the keys ascending by `keyLt` (insertion, a key given twice keeping its first entry).
  `parse` follows lines 100-151.
- The asked program: `decoderAsked`, `tryDecodeAsked`, `pairAsked`, `iterateAsked`, `loopAsked` and `parseAsked`
  follow the same control flow and read `Q.dec` exactly where the program asks its decoder: on the raw value of
  clause 9 (after the pair of double quotes is removed), under `Opt.custom` always and under `Opt.default` only when
  that value holds 37; nothing for a name clause 8 skips, nothing under clause 6, nothing under clauses 1 and 2. A
  `none` answer gives `none`.
- The entry point is `parseRun opt header dec := parseAsked { dec := ask dec } opt header`, with `ask` the first row
  whose key equals the question and no default. The declarations it reaches through other declarations of the
  file, in the file's order, are 28: the types `Header`, `Opt`, `Dec`, `Asks` and `Outcome`, and the definitions
  `protoName`, `keyLt`, `Obj`, `idxOf`, `indexOf`, `lastIdx`, `lastIndexOf`, `isBlank`, `startIndex`, `endIndex`,
  `slice`, `hasKey`, `assign`, `insertKey`, `sortKeys`, `decoderAsked`, `tryDecodeAsked`, `pairAsked`,
  `iterateAsked`, `loopAsked`, `parseAsked`, `ask` and `parseRun`. Nine of them call themselves: `keyLt` on the
  tails of the two lists it matches; `idxOf`, `lastIdx`, `hasKey`, `insertKey` and `ask` on the tail of the list
  they match; `startIndex`, `endIndex` and `loopAsked` on the count they match, less one. The others do not call
  themselves. The file holds `partial`, `termination_by`, `decreasing_by` and `let rec` 0 times each, outside
  comments.
- Besides lists of naturals and their pairs, the entry point takes the file's own small inductive kinds: the header
  by its kind (`Header`), the decoder's choice by `Opt`, and the table's answers in `Dec`; it decodes nothing.

### How a real call maps to the entry point's arguments

- A string `str` is `Header.str` of its UTF-16 code units; every other value (a number, undefined, null, an object,
  a `String` wrapper object) is `Header.notString`.
- `opt` left out or falsy, or one whose member `decode` reads as falsy, is `Opt.default`; one whose own data member
  `decode` is a run's recording function is `Opt.custom`.
- The table `dec` is the recorded calls of the decoder asked (under `Opt.custom` the caller's function, under
  `Opt.default` the global `decodeURIComponent` called from line 306), each row its argument's code units with
  `Dec.ok` of the returned string's code units, or `Dec.raised` for a throw of any value, as the `catch` of line 332
  classes them.

### How a real outcome maps to an outcome constructor

- `Outcome.typeError` is exactly a thrown `TypeError` with the message "argument str must be a string".
- `Outcome.returned l` is a returned object whose prototype is `Object.prototype` and whose own properties are all
  enumerable data properties with string keys and string values, `l` being its `Object.keys` sorted by the engine's
  default sort (by code units), each with its value, all as code units.
- A returned object of any other shape, and any other throw, has no constructor in `Outcome`.

## Theorems

Section variables: `(P : Params) (Q : Asks) (opt : Opt) (header : Header)`. Every theorem below is closed in the
Lean file; none is an open goal.

```lean
theorem parse_iff (o : Outcome) : parse P opt header = o ↔ Parses P opt header o

theorem parseAsked_sound (o : Outcome) (hq : parseAsked Q opt header = some o) (hA : Agrees Q P) :
    parse P opt header = o

theorem parseAsked_total : parseAsked P.asks opt header = some (parse P opt header)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem parseRun_sound (dec : List (List Nat × Dec)) (o : Outcome) (hr : parseRun opt header dec = some o)
    (hC : Covers dec P) : parse P opt header = o

theorem typeError_iff : parse P opt header = Outcome.typeError ↔ header = Header.notString

theorem short_returns_empty (s : List Nat) (hs : s.length < 2) :
    parse P opt (Header.str s) = Outcome.returned []

theorem no_equals_returns_empty (s : List Nat) (hs : 61 ∉ s) :
    parse P opt (Header.str s) = Outcome.returned []

theorem returned_ascending (l : List (List Nat × List Nat)) (hl : parse P opt header = Outcome.returned l) :
    l.Pairwise (fun a b => keyLt a.1 b.1 = true)

theorem proto_never_own (l : List (List Nat × List Nat)) (hl : parse P opt header = Outcome.returned l)
    (v : List Nat) : (protoName, v) ∉ l

theorem raised_keeps_value :
    parse { dec := fun _ => Dec.raised } opt header = parse { dec := fun v => Dec.ok v } opt header

theorem default_without_percent (P' : Params) (s : List Nat) (hs : 37 ∉ s) :
    parse P Opt.default (Header.str s) = parse P' Opt.default (Header.str s)

theorem default_without_percent_unasked (s : List Nat) (hs : 37 ∉ s) :
    parseRun Opt.default (Header.str s) [] = some (parse P Opt.default (Header.str s))

theorem first_pair_wins (k v w : List Nat) (hk : ∀ c ∈ k, c ∉ [9, 32, 34, 37, 59, 61])
    (hv : ∀ c ∈ v, c ∉ [9, 32, 34, 37, 59, 61]) (hw : 59 ∉ w) (hp : k ≠ protoName) :
    parse P Opt.default (Header.str (k ++ [61] ++ v ++ [59] ++ k ++ [61] ++ w)) =
      Outcome.returned [(k, v)]

theorem quoted_value (k v : List Nat) (hk : ∀ c ∈ k, c ∉ [9, 32, 59, 61]) (hv : 59 ∉ v)
    (hp : k ≠ protoName) :
    parse { dec := fun w => Dec.ok w } opt (Header.str (k ++ [61, 34] ++ v ++ [34])) =
      Outcome.returned [(k, v)]
```

- `parse_iff` is proved in both directions: `loop_iterates` (the program's loop is an `Iterates` derivation when the
  count of iterations exceeds the length less the start) and `iterates_loop` (every `Iterates` derivation is the
  program's loop at any such count), over lemmas that tie each helper to the Prop's own words (`indexOf_some`,
  `indexOf_none`, `lastIndexOf_back`, `trim_spec`, `trimmed_unique`, `unquote_spec`, `decoded_iff`, `hasKey_iff`)
  and that the entries are fixed by their members and their order (`sorted_unique`, with `loop_distinct`: no key
  twice in the object). The count suffices because each iteration that goes on moves the start forward by at least
  one (the step back of clause 6 lands at or after the first `;`, which is at or after the start) and every start
  that goes on is below the length. That the count suffices is not a lemma of its own: it is the hypothesis
  `s.length < n + i` of `loop_iterates` and of `iterates_loop`, with `lastBefore_ge` for the step back.
- `parseAsked_sound` is a case split along the program: on the header, on the length against two and on the answer
  of `loopAsked`, and it names `loopAsked_sound`, which names `iterateAsked_sound`, which names `pairAsked_sound`,
  which names `tryDecodeAsked_sound`, which names `decoderAsked_sound`; each of these five is a case split at the
  reads of `Q.dec` along its own definition, and `loopAsked_sound` an induction on the count.
- `parseAsked_total` names none of those five lemmas: it proves five steps of its own inside its proof (one for the
  decoder, one for `tryDecode`, one for a pair, one for an iteration, and an induction on the count for the loop),
  and then splits on the header and on the length against two.
- `parseRun_sound` is no case split: it is one term, `parseAsked_sound` applied to the table's answers, with
  `ask_mem` giving the agreement.
- The file holds no `example`. `decide` stands only inside `inDomain` (line 377), a definition. The list that follows
  is made by this rule: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a
  hypothesis, or one part of a term in angle brackets, in which no variable stands. A line whose goal or hypothesis
  holds a variable is not listed, though `simp` may decide a test between numerals on the way to closing it. By the
  rule: line 544 (after `split`, `simp` closes two goals, the first that `Outcome.returned []` is not
  `Outcome.typeError`), in `typeError_iff`; line 571 (`rfl`: `keyLt` of two empty lists is `false`), in `keyLt_irrefl`;
  line 595 (`simp`: the same fact, met as a hypothesis that says `true`), in `keyLt_trans`; line 991 (`omega`: a
  hypothesis that 0 is below 0), in `lastIdx_some`; line 1032 (`simp`: the case of `none`, whose goal holds `none`,
  `some 32` and `some 9`), in `isBlank_iff`; lines 1273, 1281 and 1285 (`cases`: a hypothesis `false = true`), in
  `sorted_unique`; line 1338 (`cases`: a hypothesis that `some 59` is `some 61`), in `iterate_cases`; line 1396
  (`simp`: `none` is not `some 61`), in `loop_iterates`; lines 1682 and 1683 (`simp`: 61 and 59 are members of the list
  `[9, 32, 59, 61]`), line 1690 (`omega`, three times: 59 is not 61 and, twice, 59 is not 34; `simp`: 59 is no member
  of the empty list) and line 1718 (`omega`, four times: 34 is not 32 and 34 is not 9, each twice), in `quoted_value`;
  lines 1767 to 1771 (`simp`: 61, 59, 59, 34 and 37 are members of the list `[9, 32, 34, 37, 59, 61]`), in
  `first_pair_wins`. That is 19 lines in ten theorems. None of the ten is named in the `theorems` block of
  CITATION.json, and each states its fact of every input. The join `parse_iff` rests on seven of them: it names
  `sorted_unique` and `loop_iterates`, and through other lemmas it rests on `keyLt_irrefl`, `keyLt_trans`,
  `lastIdx_some`, `isBlank_iff` and `iterate_cases`. No other declaration uses `typeError_iff`, `quoted_value` or
  `first_pair_wins`. Line 543 (`simp only` with `reduceCtorEq`) rewrites its goal and closes nothing: the two
  constructors it meets hold a variable. The list was made by reads of the file's proof lines by hand against the rule;
  no program of the tree makes it. Not established: that the list is whole. Work that would establish it: a listing by
  the checker itself, or a second read of the file against the rule.
- The domain `inDomain` is the definition at line 375. The join `parse_iff` carries no hypothesis on the input, so
  the domain has no theorem of its own; no theorem of the file takes `inDomain` as a hypothesis; and `parse_iff`
  carries no hypothesis about the decoder's answers, so the node has no second named predicate.
- Two definitions stand after `inDomain`: `NoProto` (line 696) and `KeysDistinct` (line 1562), each a helper of
  proofs.
- Of the theorems named above, `quoted_value` (line 1674) stands before `first_pair_wins` (line 1757), which is the
  file's last theorem; the lemma `trim_noBlank` (line 1738) stands between them.

## Constants

The code units 9 (tab), 32 (space), 34 (double quote), 37 (`%`), 59 (`;`), 61 (`=`) and the nine code units of
`__proto__` (95, 95, 112, 114, 111, 116, 111, 95, 95) are what `ord` of the standard library of `python3.14`,
version line `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, gives for each character. The node holds no
table taken from a data file and no example values.

## Thresholds

The node holds no case. The statement's thresholds:

- The length of `str` against two, clause 2: a string of fewer than two code units returns the empty object.
- The next start against the length, clause 12: the call returns when the next start is not below the length of
  `str`.
- The domain's bounds: a string header of at most 8192 code units, each code unit below 65536.

## The parameter

`Params.dec` is the decoder asked on a raw value. It is called at two lines of `index.js`: line 331 calls the
decoder in effect inside `tryDecode` (clause 10's range 329-335), and line 306 calls the interpreter's
`decodeURIComponent` inside the module's own `decode` (clause 3's range 304-308). The clauses state that the call
is made, on what value, and what is done with its answer or its throw; no clause states what the called function
computes. The function a caller passes as `opt.decode` has no line in the tarball. Its Not established item is the
first below.

## Not established

- Not established: The decoder asked (the parameter Params.dec): what the interpreter's decodeURIComponent returns or throws for a string holding % (called at line 306 of index.js, inside the module's own decode); what a caller's opt.decode does (called at line 331 of index.js, inside tryDecode) is the caller's own, has no line in the tarball, and no model closes it. Work that would establish it: For decodeURIComponent: a node for the interpreter's decodeURIComponent over M-UTF8, with the escapes it refuses stated. For a caller's opt.decode: none in a model; a run can only record it.
- Not established: A caller's decoder that returns something other than a string (a number, undefined, an object): the value is assigned as it is, and an object or null assigned under the name __proto__ replaces the prototype of the returned object, so that later assignments can meet the new prototype's setters; the model's answer holds a string or a throw. Work that would establish it: An answer kind for each such value, a field of the outcome for the prototype, and cases.
- Not established: An opt.decode that is truthy and not a function: every call of it throws inside tryDecode, so every value is kept raw, which the model gives for a decoder that throws on every question. Work that would establish it: An input kind for it and cases; a run cannot record the answers of a value that is not a function.
- Not established: An opt whose member decode is a getter, a member of a Proxy, or an inherited member: line 110 of index.js, in parse, reads it once, and a getter that throws leaves the call with its exception, which the model has no outcome for. Work that would establish it: An input kind for it and cases.
- Not established: A caller's decoder that is not a function of its argument, which can answer two pairs of one raw value two ways: the model asks one question for both. Work that would establish it: None in a model; a run counts such a case void.
- Not established: The engine's own rules, which the clauses lean on and no cited line carries: that typeof gives 'string' for a string and for no other value, a String wrapper object included, that && and || read undefined, null, false, zero, NaN and the empty string as falsy and every object and function as truthy, that length counts code units, that indexOf finds the first position at or after its second argument, and lastIndexOf the last position at or before its second argument, that holds the code unit, that charCodeAt past the end gives NaN and NaN equals no code unit, that slice with its start past its end gives the empty string, that hasOwnProperty sees own properties only, that the inherited __proto__ accessor's setter ignores a value that is no object and no null, and that a catch with a name catches every thrown value; the cited lines carry the calls, and their meaning is the engine's. Work that would establish it: A cited reading of the language's specification at the edition that engine implements, the engine being the release a run names, or a model of those operations.
- Not established: A process in which Object.prototype was changed (an accessor or a non-writable property under a name a header holds, or the __proto__ accessor removed or changed by a runtime option): the assignment of line 144 then meets that property; and a process in which String.prototype was changed (its indexOf, lastIndexOf, charCodeAt or slice replaced): lines 116, 119, 125, 131, 138, 143, 155, 163 and 305 read each of those by name at every call. Work that would establish it: A scope clause and cases for such a process.
- Not established: A process in which the member call that line 134 of index.js reads on the function the module took at line 24 is not the language's own (replaced on Function.prototype, or given to that function as an own member), or in which the global name TypeError that line 102 reads was rebound, or in which any of these, or one of the three prototypes clause 0 names, is changed while the call runs, by the caller's decoder or otherwise: clause 0 leaves it out. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: The prototype of the returned object: it is Object.prototype for every call in the statement's scope, and the model's outcome does not carry it. Work that would establish it: A field of the outcome and cases; a run checks it.
- Not established: The order of the object's own keys: the engine lists keys that are array indexes first, in ascending numeric order, and the rest in the order of their first assignment; the model lists the entries by key ascending in code units. Work that would establish it: An outcome that carries the assignment order, with the engine's key order stated; a run sorts what it observes by key ascending in code units.
- Not established: A str of any other kind, by kind: the model has one input kind for every value that is not a string (Header.notString). This is the type restriction of the header argument: an argument of any other type is one constructor. Work that would establish it: None; the call reads nothing else of it, and a run reads only the class and the message of the throw.
- Not established: The callers of parse, and serialize at line 185 of index.js, which writes a header and is not read here. Work that would establish it: A node for each.
- Not established: Any release of the package but 0.7.2: the statement is written from the lines of 0.7.2 alone. Work that would establish it: That release's own tarball pinned, its lines cited, and its own statement, in its own node.
- Not established: That the run observes the decoder by putting a recorder in the place of the global decodeURIComponent after the module is loaded, under the module's own decode: line 306 reads that global name at every call, so this changes nothing only if the engine reads it where the run replaced it. Work that would establish it: Recording from the engine's own call events.
- Not established: A header of more than 8192 code units (the domain's first conjunct): the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A code unit of 65536 or more (the domain's second conjunct): no JavaScript string holds one, and the model's List Nat can. Work that would establish it: None for a string; the bound is the type restriction stated as a conjunct.
- Not established: A decoder that gives one value two answers at two of its calls: clause 0 leaves it out, the model's parameter being one function of the value, which the entry point reads from one table. Work that would establish it: A parameter for each call in its order, or a scope clause and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

The node holds no case and no run's record: the conformance fields of CITATION.json are empty and
`validated_releases` is empty.
