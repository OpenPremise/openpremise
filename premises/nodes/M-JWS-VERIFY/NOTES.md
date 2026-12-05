# M-JWS-VERIFY: a Lean model of jws `verify`

File: `grammar/JwsVerify.lean` (module `grammar.JwsVerify`, namespace `Assure.JwsVerify`, no imports: core only).
Library and releases: `CITATION.json` (npm `jws` 4.0.1 and 3.2.2, each its own registry tarball; the cited files
are `package/lib/verify-stream.js`, `package/lib/tostring.js`, `package/index.js` and `package/package.json`).
Proposed rows: `ROWS.json`, one per release, both premised, neither with a refinement edge.

Surface: what the function the package exports as `verify` returns and throws. It is `jwsVerify` of
`lib/verify-stream.js` (lines 44-55), bound as `VerifyStream.verify` (line 123; 3.2.2: 118), exported by the
module (line 125; 3.2.2: 120), bound in `index.js` as `VerifyStream` (line 3) and exported there as `verify`
(line 14); `index.js` is the package's main module (`package.json` line 5). The other package's lookup (`jwa`,
bound at `lib/verify-stream.js` line 4) and the verifier it returns are parameters.

## The statement

Lines are of `lib/verify-stream.js` unless a file is named; they are the same in both releases except the two
bindings of clause 0 (4.0.1: 123 and 125; 3.2.2: 118 and 120). Lines 1-81 of `lib/verify-stream.js` are the same
text in both releases; `lib/tostring.js` and `index.js` are the same file in both.

0. The statement speaks of a call `verify(value, algorithm, key)` of the function the package exports as `verify`,
   which is its function `jwsVerify`. A text is a JavaScript primitive string, a value for which `typeof` gives
   `string`, read as the list of its UTF-16 code units, and a full stop is the code unit 46. `value` is a text.
   `algorithm` is a text, or a falsy value that is not a text: `undefined` (an omitted argument is `undefined`),
   `null`, `false`, `0`, `-0`, `NaN` or `0n`. `key` is any value: the function hands it on and never inspects it,
   and the statement names it by an index. What the lookup answers for an algorithm text (the lookup is the
   function the package `jwa` exports), and what the `verify` member of the object it returns answers, are taken
   as given, and the lookup, where it returns, is taken to return an object whose `verify` member is a function.
   Clauses 1 to 7 stand in the order the call runs them, and each of clauses 2 to 7 speaks only of a call that no
   earlier clause has ended; clause 8 speaks of the lines the call runs as a whole. Each sentence of this clause that
   says something is so of the call, of the process the call is made in, or of an answer the call is given, and that
   the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and
   says nothing of any other call. (`package.json` 5; `index.js` 3 and 14; 4; 44-55; 123 and 125, which are 118 and
   120 in 3.2.2.)
1. When `algorithm` is falsy, which among texts only the empty text is, the call throws a new `Error` whose message
   is "Missing algorithm parameter for jws.verify" and whose `code` property is "MISSING_ALGORITHM", and neither
   `value` nor `key` has been read. (45-49.)
2. Otherwise `value` is passed to the package's own `toString`, whose first test, `typeof obj === 'string'`, holds
   for a text and returns it as it is. (6 and 50; `lib/tostring.js` 4-6.)
3. That text is cut at each of its full stops into parts, which may be empty, and the signature is the third part,
   or is absent (the value `undefined`) when the text holds fewer than two full stops. (51; 30-32.)
4. The secured input is the first part alone when the text holds no full stop and otherwise the first two parts
   joined by one full stop, so it is the whole text when the text holds fewer than two full stops and otherwise the
   text before its second full stop. (52; 26-28.)
5. The lookup is then called with `algorithm` and nothing else, and an exception from it leaves `verify`
   unchanged. (4 and 53.)
6. When the lookup returns, the `verify` member of the object it returned is called with the secured input, the
   signature and `key`, in that order and each as it stands, and an exception from that call leaves `verify`
   unchanged. (54.)
7. Otherwise `verify` returns the value that call returned, with no conversion. (54.)
8. No line of this package that the call runs, in `jwsVerify` or in the three functions of the package it calls
   (`toString`, `signatureFromJWS` and `securedInputFromJWS`), decodes any part of `value`, so none of them reads
   the algorithm named in the header, which the first part of a well-formed `value` encodes, and the only algorithm
   text the lookup is given is the argument, while what the verifier does with the secured input and the signature
   it is handed is taken as given. (44-55; 26-28; 30-32; `lib/tostring.js` 4-6.)

### The statement against the draft it was proposed with

The draft's nine clauses were read against the bytes of both tarballs (every cited file's sha256 and line count
recomputed with `sha256sum` and `wc -l`; lines 1-81 of `lib/verify-stream.js` compared between the releases with
`diff`, no difference). No clause disagreed with the source, so no clause's sense was changed. What changed is form
only: in CITATION.json and ROWS.json each clause's text is the sentence alone, without the parenthesis of lines
that ends it in the draft (those are the `citations`), and without code markup. The predicates `IsSignaturePart`
and `IsSecuredInput` were read against lines 26-32 and kept as drafted: `split('.')[2]` is the third part where
there are three or more and `undefined` otherwise; `split('.', 2).join('.')` keeps at most the first two parts and
joins them with one full stop.

The Not established items keep the draft's words, with the line references the draft writes inside them, and add
only words the source bears out, and two sentences on the model's own types that the Lean file bears out: in the lookup's item the name `jwa`, the ranges `package.json` line 27 and
`index.js` lines 5-12, the name `ALGORITHMS`, and that `lib/verify-stream.js` binds the lookup at line 4 and calls it
at line 53; in the verifier's item the range `lib/verify-stream.js` line 54; in the key's item the range lines 44 and
54 and the sentence on the model's key type; in the item on a truthy `algorithm` that is not a text the ranges line
45 and line 53 and the sentence on `AlgArg`; in the item on a well-formed `value` the name `JWS_REGEX`; in the stream
form's item the names `signature`, `key`, `DataStream` and `buffer`; in the engine's item the ranges
`lib/verify-stream.js` lines 27, 31 and 45-48 and `lib/tostring.js` line 5; in the item on an algorithm text above 64
code units the name `ALGORITHMS` and the range `index.js` lines 5-12. The draft's list ends with agreement beyond the
listed cases, and the five items of the domain's conjuncts were added to it; here they stand before that last item.

Points the source settles that the clauses rely on:

- Clause 1: the test is `!algorithm` (line 45); the `Error` is built and its `code` assigned (46-47) before the
  throw (48); neither `jwsSig` nor `secretOrKey` is read on that path.
- Clause 3 and 4: `signatureFromJWS` (30-32) is called before `securedInputFromJWS` (26-28) (lines 51 and 52); both
  are pure on a primitive string, so the order changes no outcome, and the model computes both before the lookup,
  as the source does.
- Clause 6: the verifier is called as a method of the object the lookup returned (`algo.verify(...)`, line 54).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 3-3 and 14-14, lib/verify-stream.js 4-4, 6-6, 26-28, 30-32, 44-55, 123-123 and 125-125 and lib/tostring.js 4-6 of the pinned 4.0.1 archive, with line 5 of its package.json; the lines given are that release's, and each range the node cites of it is cited at the like range of 3.2.2, where it is the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call verify(value, algorithm, key) of the function the package exports as verify," | condition, explicit | index.js 14-14 is the export |
| 1, last part | "which is its function jwsVerify." | shown, the bindings from the entry to the function, with the main entry of package.json (its line 5); that they still stand at the call is a condition of the process | index.js 3-3, 14-14, verify-stream.js 44-55, 123-123, 125-125 |
| 2, first part | "A text is a JavaScript primitive string, a value for which typeof gives string," | definition |  |
| 2, second part | "value is a text." | condition, what the call is handed |  |
| 2, third part | "algorithm is a text, or a falsy value that is not a text:" | condition, what the call is handed |  |
| 2, last part | "key is any value: the function hands it on and never inspects it," | shown, of the key it leaves no call out; that the statement names it by an index is a treatment | verify-stream.js 44-55 |
| 3 | "What the lookup answers for an algorithm text (the lookup is the function the package jwa exports)," | treatment, the lookup is bound at verify-stream.js 4-4 and called at 53-53; the member is called at 54-54 |  |
| 4 | "Clauses 1 to 7 stand in the order the call runs them," | treatment |  |
| 5 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `AlgArg`: `falsy` (the seven falsy values that are not texts and an omitted argument) or `text name` (the code
  units; `text []` is the empty text, which is falsy).
- `Lookup`: `found` (the lookup returned an object whose `verify` member is a function) or `threw`.
- `Params`: `lookup : List Nat → Lookup` and `verifier : List Nat → List Nat → Option (List Nat) → Nat → Option Bool`
  (the algorithm text, the secured input, the signature or its absence, the key's index; `none` when it threw).
- `Asks`: the same two over answers that may be absent.
- `Outcome`: `missingAlgorithm` (clause 1), `lookupThrew` (clause 5), `verifierThrew` (clause 6),
  `returned valid` (clause 7).
- `IsSignaturePart` (clause 3) and `IsSecuredInput` (clause 4): the two predicates, as quoted in the Lean file.
- The program: `splitStops` cuts a text at every full stop in one pass (structural recursion on the code units),
  as `split('.')` does; `joinStops` joins parts with one full stop, as `join('.')` does; `signaturePart` is the part
  at index 2 of the cut or nothing (line 31); `securedInput` is `joinStops` of the first two parts of the cut
  (line 27). `verify` follows lines 45-54 in their order: the truth test, the signature, the secured input, the
  lookup, the verifier's call. It was written from the source's control flow, not from `Verifies`.
- `Verifies`: one disjunct per exit, each carrying its own test and the passing of every earlier one, with clause
  numbers in comments beside the disjuncts; clause 0 is its doc comment.
- `verifyAsked`: the program over `Asks`; it reads nothing where clause 1 exits, then `Q.lookup` on the algorithm
  text, then `Q.verifier` only where the lookup's answer is `found`; an absent answer it reads gives `none`.
- `ask`, `verifyRun` (the entry point), `Agrees`, `Params.asks`, `Covers`, `handOff`, `inDomain`: as signed.

Every definition `verifyRun` reaches (`verifyAsked`, `ask`, `signaturePart`, `securedInput`, `splitStops`,
`joinStops`) is by structural recursion or is not recursive; `#print` of `splitStops`, `joinStops` and `ask` shows
each compiled through `List.brecOn`. No `partial`, no `termination_by`, no `decreasing_by`.

The Lean file holds no double quote character anywhere, and no character literal.

## Theorems (all closed; axioms at most `propext` and `Quot.sound`, read by `#print axioms` on a copy outside the tree)

With `variable (P : Params) (Q : Asks) (alg : AlgArg) (value : List Nat) (key : Nat)`:

```lean
theorem signaturePart_iff (t : List Nat) (g : Option (List Nat)) : signaturePart t = g ↔ IsSignaturePart t g
theorem securedInput_iff (t s : List Nat) : securedInput t = s ↔ IsSecuredInput t s
theorem verify_iff (o : Outcome) : verify P alg value key = o ↔ Verifies P alg value key o
theorem verifyAsked_sound (o : Outcome) (h : verifyAsked Q alg value key = some o)
    (hA : Agrees Q P) : verify P alg value key = o
theorem verifyAsked_total :
    verifyAsked P.asks alg value key = some (verify P alg value key)
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
theorem verifyRun_sound (lookup : List (List Nat × Lookup))
    (verifier : List ((List Nat × List Nat × Option (List Nat) × Nat) × Option Bool)) (o : Outcome)
    (h : verifyRun alg value key lookup verifier = some o) (hC : Covers lookup verifier P) :
    verify P alg value key = o
theorem verifyAsked_guard (h : alg = AlgArg.falsy ∨ alg = AlgArg.text []) :
    verifyAsked Q alg value key = some Outcome.missingAlgorithm
theorem verifyAsked_lookupThrew (name : List Nat) (hname : name ≠ [])
    (hl : Q.lookup name = some Lookup.threw) :
    verifyAsked Q (AlgArg.text name) value key = some Outcome.lookupThrew
theorem verifyAsked_verifierThrew (name : List Nat) (hname : name ≠ [])
    (hl : Q.lookup name = some Lookup.found)
    (hv : Q.verifier name (securedInput value) (signaturePart value) key = some none) :
    verifyAsked Q (AlgArg.text name) value key = some Outcome.verifierThrew
theorem verifyAsked_returned (name : List Nat) (hname : name ≠ []) (b : Bool)
    (hl : Q.lookup name = some Lookup.found)
    (hv : Q.verifier name (securedInput value) (signaturePart value) key = some (some b)) :
    verifyAsked Q (AlgArg.text name) value key = some (Outcome.returned b)
theorem verify_eq_handOff (name : List Nat) (hname : name ≠ []) :
    verify P (AlgArg.text name) value key =
      handOff P name (securedInput value) (signaturePart value) key
theorem same_cuts_same_outcome (w : List Nat) (hs : securedInput value = securedInput w)
    (hg : signaturePart value = signaturePart w) : verify P alg value key = verify P alg w key
theorem missingAlgorithm_iff :
    verify P alg value key = Outcome.missingAlgorithm ↔ (alg = AlgArg.falsy ∨ alg = AlgArg.text [])
theorem after_third_stop_ignored (r : List Nat) (h : 2 ≤ value.count 46) :
    verify P alg (value ++ 46 :: r) key = verify P alg value key
```

Helpers in the file (not among the names the node is read by): `splitStops_ne_nil` (the cut is never the empty
list); `splitStops_noStop`, `splitStops_stop` and `stop_cases` (the three facts about the cut: a list with no 46 is
its own one part; for `a ++ 46 :: r` with `46 ∉ a` the parts are `a` and then those of `r`; every list is of one of
these forms); `count_zero_of_noStop`, `signaturePart_noStop`, `signaturePart_oneStop`, `signaturePart_three`,
`securedInput_noStop`, `securedInput_oneStop`, `securedInput_two`, `isSignaturePart_signaturePart`,
`isSecuredInput_securedInput`, `two_stops_count`.

Their full statements, copied from the file:

```lean
theorem splitStops_ne_nil (t : List Nat) : splitStops t ≠ []
theorem splitStops_noStop (a : List Nat) (h : 46 ∉ a) : splitStops a = [a]
theorem splitStops_stop (a r : List Nat) (h : 46 ∉ a) : splitStops (a ++ 46 :: r) = a :: splitStops r
theorem stop_cases (t : List Nat) : 46 ∉ t ∨ ∃ a r, t = a ++ 46 :: r ∧ 46 ∉ a
theorem count_zero_of_noStop (a : List Nat) (h : 46 ∉ a) : a.count 46 = 0
theorem signaturePart_noStop (a : List Nat) (h : 46 ∉ a) : signaturePart a = none
theorem signaturePart_oneStop (a b : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) : signaturePart (a ++ 46 :: b) = none
theorem signaturePart_three (a b c r : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) (hc : 46 ∉ c) (hr : r = [] ∨ ∃ r', r = 46 :: r') : signaturePart (a ++ 46 :: (b ++ 46 :: (c ++ r))) = some c
theorem securedInput_noStop (a : List Nat) (h : 46 ∉ a) : securedInput a = a
theorem securedInput_oneStop (a b : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) : securedInput (a ++ 46 :: b) = a ++ 46 :: b
theorem securedInput_two (a b r : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) : securedInput (a ++ 46 :: (b ++ 46 :: r)) = a ++ 46 :: b
theorem isSignaturePart_signaturePart (t : List Nat) : IsSignaturePart t (signaturePart t)
theorem isSecuredInput_securedInput (t : List Nat) : IsSecuredInput t (securedInput t)
theorem two_stops_count (a b r : List Nat) : 2 ≤ (a ++ 46 :: (b ++ 46 :: r)).count 46
```

No theorem is left open. The join `verify_iff` carries no hypothesis on the input, so the domain has no theorem of
its own; no theorem carries `inDomain`. Some of the other theorems above carry a hypothesis on the input:
`verifyAsked_guard` on `alg` (`h`); `verifyAsked_lookupThrew`, `verifyAsked_verifierThrew`, `verifyAsked_returned`
and `verify_eq_handOff` on the algorithm text (`hname : name ≠ []`); `same_cuts_same_outcome` on `value` and `w`
(`hs`, `hg`); and `after_third_stop_ignored` on `value` (`h : 2 ≤ value.count 46`). A hypothesis that is not on
the input (on an answer of `Q`, on `Agrees` or on `Covers`, as in `verifyAsked_sound`, `verifyRun_sound`,
`verifyAsked_verifierThrew` and `verifyAsked_returned`) is in the theorem's statement above and is not listed here.
No theorem rests on a closed `decide`, `rfl` or other evaluation of a constant: each `rfl` step is one step inside a proof over variables, and
some of them close a goal that holds no variable, as the `nil` case of the induction in the helper
`splitStops_noStop` closes `splitStops [] = [[]]`, and as an equation of a constructor or of the empty list with
itself is closed inside the case splits of `verify_iff` and of `isSignaturePart_signaturePart`.

## The interface for the conformance run

### From a call to the entry point's arguments

- `algorithm`: a value for which `typeof` gives `string` is `AlgArg.text` of its code units, the empty text
  included (`AlgArg.text []`, never `AlgArg.falsy`); `undefined`, an omitted argument, `null`, `false`, `0`, `-0`,
  `NaN` and `0n` are `AlgArg.falsy`; no other value is a case.
- `value`, and every text in a table, is the list of `charCodeAt(i)` over the text's indices, never code points: a
  character outside the basic plane is two naturals.
- `key`: a key index names the JavaScript value the case's own data gives for it, inside that case only.
- The lookup's table: a row holds the algorithm text the lookup was given, with `found` where it returned an object
  whose `verify` member is a function and `threw` where it threw; where it returned anything else no row is
  written and the case is reported as a disagreement.
- The verifier's table: a row holds the algorithm text the lookup was given, the secured input and the signature
  as the verifier received them (an `undefined` signature is `none`) and the case's key index; it is written only
  where the third argument the verifier received is the very value the case passed. Its answer is `some true` or
  `some false` only for a returned value that is exactly `true` or exactly `false`, and `none` for a throw.

### From the library's observed outcome to a constructor

A thrown value is read first by which value it is.

- `lookupThrew`: a thrown value that is the very value the recorded lookup threw in this call (the same object, or
  for a primitive the same value by `Object.is`), whatever its constructor, message and code.
- `verifierThrew`: a thrown value that is the very value the recorded verifier threw in this call, likewise.
- `missingAlgorithm`: a thrown value met with no recorded function called, whose constructor is exactly `Error` and
  no subclass, whose message is exactly "Missing algorithm parameter for jws.verify" and whose own `code` is
  exactly "MISSING_ALGORITHM".
- `returned b`: the verifier's returned value, itself returned, where it is exactly `true` or exactly `false`.
- A thrown value that is none of the three, and a returned value that is neither `true` nor `false`, fit no
  constructor: no equation is written for the case, and it is reported as a disagreement, never forced onto a
  constructor. No constructor is chosen from the recorded tables alone.

## The domain and the thresholds

`inDomain` is written as given: an algorithm text of at most 64 code units, each below 2 to the 16; a value of at
most 4096 code units, each below 2 to the 16; a key index of at most 255; an algorithm of the kind falsy is not
bounded. It reads the input alone. Its five conjuncts are the last five size and value items below, besides
"agreement beyond the listed cases".

The surface's thresholds inside the bounds: the count of full stops in `value`, one against two (where the
signature becomes present and the secured input stops being the whole text) and two against three (where a further
full stop stops changing either cut); and the empty algorithm text against a text of one code unit (the guard).
Bound-sitting cases (a value of 4096 code units, an algorithm text of 64, the code unit 65535 in each, a key index
of 255) are the run's to list and count; no case list is part of this commit.

## Example cuts

No `example` is in the Lean file. These cuts of fixed ASCII texts were recomputed with the host's CPython,
`3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, as `t.split('.')` for the parts, `parts[2]` for the signature
where there are three parts or more, and `'.'.join(parts[:2])` for the secured input (the slice, since the second
argument of Python's split does not drop the rest as JavaScript's does). They are illustration and certify nothing.

| text | signature | secured input |
|---|---|---|
| (empty) | absent | (empty) |
| `abc` | absent | `abc` |
| `a.b` | absent | `a.b` |
| `a.b.c` | `c` | `a.b` |
| `a.b.c.d` | `c` | `a.b` |
| `a.b.c.d.e.f` | `c` | `a.b` |
| `.a.b` | `b` | `.a` |
| `a.b.` | (empty) | `a.b` |
| `a..b` | `b` | `a.` |
| `..` | (empty) | `.` |

No table in this node is transcribed by hand from a data file.

## Not established

Each item is also in CITATION.json's `not_established`. The ranges each item speaks of are named beside it.

- Not established: the lookup: which algorithm texts the other package (`jwa`) answers with a verifier and for which
  it throws, and the class and message of what it throws; the tarball declares a range of that package's releases
  (`package.json` line 27) and does not fix the one an install resolves, and the name `none` and the names in the
  exported list `ALGORITHMS` of `index.js` (lines 5-12) are texts like any other to this function;
  `lib/verify-stream.js` binds the lookup at line 4 and calls it at line 53. Work that would establish it: a node for
  the other package's exported function at a pinned release, composed with this one by a theorem that puts its
  function in this parameter's place; the run records the release it loaded.
- Not established: a lookup that returns a value whose `verify` member is not a function: clause 0 takes the lookup,
  where it returns, to return an object whose `verify` member is a function, which is all the model's `Lookup` type
  holds beside a throw; for a returned `undefined` or `null` the read of that member at `lib/verify-stream.js` line
  54, and for a returned value whose `verify` member reads as a value that is not a function the call of it there,
  throws an engine-built `TypeError`, and where that member is an accessor the read there runs it, and a value it
  throws leaves `verify` as it was thrown: each is an exit at that line for which the outcome type has no constructor;
  the run records the other package's answers and sets none, so a listed case reaches such an exit only where the
  other package's own lookup returns such a value, and such a case is reported as a disagreement. Work that would
  establish it: the node for the other package's exported function at a pinned release, showing that it returns such
  an object or throws; or a third answer of the lookup with a fifth outcome, and cases in which a function the run
  supplies stands in the lookup's place.
- Not established: the verifier (`lib/verify-stream.js` line 54): whether a signature verifies under a key for an
  algorithm, what a verifier does with an absent signature or with a key of a kind it does not take, whether it
  decodes the signature or reads the header inside the secured input it is handed, that it returns only true or false,
  which is all the model's answer type holds beside a throw, and the class and the message of what a verifier throws,
  of which the model says only that the throw leaves `verify`. Work that would establish it: nodes for the other
  package's verifiers over the tree's SHA-256 and base64 models and the engine's own cryptography, each composed with
  this one by a theorem that puts its function in this parameter's place, on the inputs both nodes' domains hold.
- Not established: the key (`lib/verify-stream.js` lines 44 and 54): the statement names it by an index and says
  nothing of which values a verifier takes as a key; the model's key type is a natural, an index naming a JavaScript
  value inside one case, so a key of any kind enters only through that index. Work that would establish it: the
  verifier nodes, with the key as data.
- Not established: a `value` that is not a text: bytes (a `Buffer`) and a number are converted by their own
  `toString()` (`lib/tostring.js` 7-8) and any other value by `JSON.stringify` (line 9), which may give a text, may
  give `undefined`, on which the read of `split` at `lib/verify-stream.js` line 31 throws an engine-built `TypeError`
  before the lookup is called, or may throw; the model's input type holds a text. Work that would establish it: an
  input kind for each with its conversion as a parameter, two more outcomes, and cases.
- Not established: an `algorithm` that is truthy and not a text (a number, `true`, an array, an object, a `String`
  object): it passes clause 1 (`lib/verify-stream.js` line 45) and is handed to the lookup as it is (line 53), and
  what the lookup does with it is the other package's; the model's `AlgArg` type holds no such value. Work that would
  establish it: an input kind for it and the lookup's answer for it as a parameter.
- Not established: the kinds of a falsy `algorithm` that is not a text: one input kind stands for all seven values and
  for an omitted argument, as the test at `lib/verify-stream.js` line 45 tells none apart. Work that would establish
  it: cases over the kinds; the statement needs no more.
- Not established: that a `value` this function returns true for is well formed: the function applies neither the
  pattern `JWS_REGEX` at `lib/verify-stream.js` line 8 nor any decoding to it, and a text with empty parts, with more
  than three parts or with a first part that encodes no header takes the same path. Work that would establish it: the
  node for the package's `isValid` and `decode`, and a caller's own check.
- Not established: the stream form (`createVerify`, `VerifyStream`), which calls this function with what the stream's
  two data holders, its `signature` and its `key`, each a `DataStream`, hold in their `buffer` members in the places
  of `value` and `key` (`lib/verify-stream.js` line 107; 3.2.2: line 102); the statement says nothing of what they
  hold or of when the call is made. Work that would establish it: a model of `createVerify` and of the `VerifyStream`
  class at these releases.
- Not established: signing: the package's `sign` (`index.js` line 13) is its function `jwsSign` (`lib/sign-stream.js`
  lines 25-34, the same text in both releases, bound at line 81, which is line 76 in 3.2.2), which writes the secured
  input it builds from the header and the content it is given, a full stop and the signature the other package's
  signer gives for the algorithm that header names; nothing here says that a value it writes is one this function
  returns true for. Work that would establish it: a model of `jwsSign` at these releases and a round-trip theorem with
  this function, over nodes for the other package's signers and verifiers.
- Not established: the engine: the truth test and `typeof`, `split` on a primitive string, `join` and the index read
  on the array `split` returns, and the global `Error` with the assignment of its `code` (`lib/verify-stream.js` lines
  27, 31 and 45-48; `lib/tostring.js` line 5) are read as the language's definition gives them; no Node.js release is
  among the inputs; and a host program that replaces or extends these built-ins or their prototypes, or that replaces
  a binding of the module other than by the run's recorders, which have their own item below, is outside the
  statement. Work that would establish it: a cited reading of the language's definition for each; the run records the
  Node.js release's own version line.
- Not established: that a recorded call is the library's own call: the run puts a recording function in the place of
  the other package's export before the library is first loaded, and that function puts a second one in the place of
  the `verify` member of each object the export returns, which changes nothing only if lines 4, 53 and 54 of
  `lib/verify-stream.js` read the export and the member where the run put its recorders, and the recorders hand on
  every argument, returned value and thrown value as it is. Work that would establish it: recording from the engine's
  own call events.
- Not established: any other release of the package: the statement is written from the lines of 4.0.1 and 3.2.2 alone.
  Work that would establish it: a pin of the release and a comparison of its cited lines with these.
- Not established: an algorithm text above 64 code units: the theorems hold at every length, and the bound is where
  agreement with the library is claimed; each name in the package's exported list `ALGORITHMS` (`index.js` lines 5-12)
  is five code units and `none` is four, so the bound leaves room for texts the lookup refuses while a row of a case's
  table stays short. Work that would establish it: a run and a kernel replay with longer texts.
- Not established: an algorithm text holding a natural of 2 to the 16 or more: it is the code units of no text. Work
  that would establish it: none: the input type is wider than the texts.
- Not established: a `value` above 4096 code units: the theorems hold at every length, and the bound is where
  agreement with the library is claimed; it bounds the cost of the kernel's replay of one case, and no listed class
  needs a longer text. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: a `value` holding a natural of 2 to the 16 or more: it is the code units of no text. Work that
  would establish it: none: the input type is wider than the texts.
- Not established: a key index above 255: the index only names a key inside its case, so the bound shuts out no kind
  of key, and no listed case needs as many keys. Work that would establish it: none: a larger index names no other
  kind of key.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

Ranges named here and cited by no clause: `package.json` lines 27 and 28 (the declared ranges of the other package
and of safe-buffer; line 27 is the one line named here whose text differs between the releases); `index.js` lines
2, 5-12 and 13; `lib/tostring.js` lines 7-9; `lib/verify-stream.js` lines 2, 3, 8 and 107 (3.2.2: 102);
`lib/sign-stream.js` lines 2-4, 25-34 and 81 (3.2.2: 76); `lib/data-stream.js` line 2. `lib/verify-stream.js` line
4 binds the other package's export once, when the module loads: clauses 0 and 5 cite it for which function the
lookup is, and no clause says from it what that function does.

## Conformance

Every `conformance` field in CITATION.json is empty and `validated_releases` is empty: the case list and the run's
record are later commits by another author.
