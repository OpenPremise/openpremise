# M-BUFFER-EQUAL-CONSTANT-TIME: a Lean model of buffer-equal-constant-time `bufferEq`

File: `grammar/BufferEqualConstantTime.lean` (module `grammar.BufferEqualConstantTime`, namespace
`Assure.BufferEqualConstantTime`, no imports: core only). Library and release: `CITATION.json` (npm
`buffer-equal-constant-time` 1.0.1, its registry tarball, the cited file `package/index.js`, sha256
`873c585bc4b4373d4e9d8d39bd475f9a0816fb7c8fce0f20335f6897090eb068`, 41 lines). Proposed row: `ROWS.json`.

Surface: what `bufferEq(a, b)`, the function the package exports (`index.js` line 6), returns for each kind of its
two arguments: the test that each argument is a Buffer, the length test, and the loop that folds the two Buffers'
bytes into one number that the return tests against zero.

## The statement

Bytes are the bytes of a Node.js Buffer. Every range below is of `package/index.js` at 1.0.1.

0. The statement speaks of a call `bufferEq(a, b)` of the function the module exports, as the module defines it, in a
   Node.js process in which the module's load returned and the name `Buffer` it reads is the `Buffer` of Node.js's own
   `buffer` module. Each of `a` and `b` is either a Buffer of that module as that module's own functions make one
   (`Buffer.from`, `Buffer.alloc` and the like), an object whose prototype is that module's Buffer prototype and whose
   own members are exactly those its making gave it, or a value for which `Buffer.isBuffer` is false: undefined (which
   an argument left out is), null, a boolean, a number, a bigint, a string, a symbol, a plain array, a typed array that
   is no Buffer, or any other object that does not have the Buffer prototype on its prototype chain; an argument after
   the second is never read. From the call's first read of a Buffer to its return nothing changes that Buffer's bytes
   or its `length`: the call itself writes to neither, and a Buffer over memory shared with another thread that writes
   to it or grows it meanwhile is outside the statement. From the loading of the module to the return of the call,
   `Buffer.isBuffer` is the buffer module's own function and the prototypes a Buffer of this scope inherits from are as
   Node.js made them. Of Node.js the statement takes these, which no cited line carries: `Buffer.isBuffer(x)` is true
   of a Buffer and false of every other value in this scope; a Buffer's `length` is its count of bytes; for an index
   below that count the element read gives the byte there as a number from 0 to 255; `^` and `|` on two such numbers
   are the integers' XOR and OR, and give such a number again; `===` of that number with 0 and `!==` of the two lengths
   are the integers' equality and inequality; and `<` and `++` on the loop's index, which runs from 0 to the length,
   are the integers' strict order and adding of one. Clauses 1 to 4 stand in the order the call runs its tests, and
   each of clauses 2 to 4 speaks only of a call that no earlier clause has ended. (3-3, 6-6 and 8-28.)
1. When `a` is no Buffer, so that `Buffer.isBuffer(a)` is false, the call returns false, whatever `b` is. (11-13.)
2. Otherwise, when `b` is no Buffer, so that `Buffer.isBuffer(b)` is false, the call returns false. (11-13.)
3. Otherwise, when the two lengths differ (`a.length !== b.length`), the call returns false. (18-20.)
4. Otherwise the call returns `c === 0`, where `c` is 0 OR'd in turn with the XOR of the two bytes at each index
   from 0 to one below the common length, so that it returns true when the two Buffers hold the same byte at every
   index and false when they differ at some index. (22-27.)

### What was held against the cited lines

Each clause is held against these lines of `package/index.js` at 1.0.1 (sha256 above):

- Clause 0: line 3, the binding of the name `Buffer` to the `Buffer` of the `buffer` module; line 6, the export of
  `bufferEq`; and lines 8-28, the function `bufferEq`.
- Clauses 1 and 2: lines 11-13, the two tests of kind at line 11, `Buffer.isBuffer(a)` and `Buffer.isBuffer(b)`,
  each negated and joined by `||`, and their exit at lines 12-13.
- Clause 3: lines 18-20, the length test `a.length !== b.length` at line 18 and its exit at lines 19-20.
- Clause 4: lines 22-27, the accumulator `c` set to 0 at line 22, the loop at 23-26 whose one step at 25 is
  `c |= a[i] ^ b[i]`, and the return of `c === 0` at line 27.

A clause's text in CITATION.json and ROWS.json holds no line number: the ranges above are each clause's citations,
a single line N written `N-N`. Clause 0 holds, as its first sentence, the sentence on bytes that opens the
statement above. Clause 3 cites 18-20 only. Lines 15-17 are a comment above the length test of line 18; no clause
cites them, and these notes do not quote them.

- Lines 4 (the name `SlowBuffer` bound to the buffer module's member of that name) and 36-37 (the two prototypes'
  `equal` members read and kept) run when the module is loaded and not in a call: no clause cites them (see the
  item on the load below). Lines 30-41 (`bufferEq.install` and `bufferEq.restore`) are out of the surface (see
  their item below).
- The loop's test at line 23 reads `a.length` only, not `b.length`; since clause 3 has already ended every call
  whose lengths differ, the loop runs over the common length, as clause 4 says.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from index.js 1-29 of the pinned 1.0.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "Bytes are the bytes of a Node.js Buffer." | definition |  |
| 2 | "The statement speaks of a call bufferEq(a, b) of the function the module exports," | condition, explicit | index.js 8-28 name the function, 6-6 its export, 3-3 the name Buffer |
| 3, first part | "Each of a and b is either a Buffer of that module as that module's own functions make one" | condition, what the call is handed |  |
| 3, second part | "an argument after the second is never read." | shown | index.js 8-28 |
| 4, first part | "From the call's first read of a Buffer to its return nothing changes that Buffer's bytes or its length:" | condition, the process |  |
| 4, second part | "the call itself writes to neither," | shown | index.js 8-28 |
| 4, third part | "and a Buffer over memory shared with another thread that writes to it or grows it meanwhile is outside the statement." | condition, explicit |  |
| 5 | "From the loading of the module to the return of the call, Buffer.isBuffer is the buffer module's own function" | condition, the process |  |
| 6, first part | "Of Node.js the statement takes these, which no cited line carries:" | treatment |  |
| 6, second part | "Buffer.isBuffer(x) is true of a Buffer and false of every other value in this scope;" | condition, the runtime's own, each to the end of the sentence |  |
| 7 | "Clauses 1 to 4 stand in the order the call runs its tests," | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Arg`: `buffer (bytes : List UInt8)`, a Buffer of Node.js's own buffer module holding those bytes in order;
  `other`, any value for which `Buffer.isBuffer` is false, an argument left out included.
- `Outcome`: `returned (r : Bool)`, the boolean the call returns. One constructor stands for the three exits of
  `bufferEq`, its three `return` statements at lines 12, 19 and 27, since the returned value does not tell them
  apart.
- `orXor : Nat → List UInt8 → List UInt8 → Nat`: clause 4's fold, from the accumulator, the OR over the indices in
  order of the XOR of the two bytes there; it stops where either list ends. It calls itself on the tails of both
  lists it matches.
- `bufferEq (a b : Arg) : Outcome`, the program, which follows lines 11-27 in their order: the kind of `a`, the kind
  of `b`, the length test, then `orXor 0 x y` tested against zero. The length test comes first, so `orXor` is only
  ever given two lists of one length.
- `BufferEq (a b : Arg) : Outcome → Prop`, the Prop, which states the clauses: an inductive with five
  constructors for the three exits of `bufferEq` (its three `return` statements, at lines 12, 19 and 27), each
  constructor carrying its own test and the passing of every earlier test. `notBufferA` (clause 1) and `notBufferB`
  (clause 2) stand for the exit at line 12; `lengthDiffers` (clause 3) for the exit at line 19; `sameBytes` (clause
  4, true: `x[i] = y[i]` at every index below both lengths) and `byteDiffers` (clause 4, false: `x[i] ≠ y[i]` at
  some index below both lengths) for the exit at line 27. It does not mention the accumulator; the join proves that
  the two agree. `BufferEq` is a Prop-valued relation and derives nothing.
- `bufferEqRun (a b : Arg) : Option Outcome := some (bufferEq a b)`, the entry point.
- `inDomain (a b : Arg) : Bool`: each argument that is a Buffer holds at most 2048 bytes; an argument that is no
  Buffer is not bounded.

The node has no parameter. `Buffer.isBuffer`, the `length` of a Buffer and the element read are Node.js's own, and
clause 0 states what the statement takes of each. So there is no
asked program, no `Agrees`, no `Params`, no `Asks` and no `Covers`, no table and no lookup; the entry point is
`some` of the program, and `asked`, `asked_sound` and `asked_total` are left out of CITATION.json's `theorems`.

The entry point takes the node's own kind `Arg` for each argument and decodes nothing: this differs from a list of
plain data only in that an argument is one of the node's own two kinds, `Arg.buffer` of a list of bytes or
`Arg.other`. The two types `Arg` and `Outcome` each derive `Repr` and `DecidableEq`.

Through the other definitions of the file, the entry point `bufferEqRun` reaches the types `Arg` and `Outcome`
and the definitions `orXor` and `bufferEq`, in the file's order. `orXor` calls itself on the tails of both lists
it matches; `bufferEq` and `bufferEqRun` do not call themselves. The file, with its comments removed, holds
`partial` 0 times, `termination_by` 0 times, `decreasing_by` 0 times and `let rec` 0 times.

`decide` stands in two definitions only, `bufferEq` (line 41 of the Lean file, the test of the accumulator against
zero) and `inDomain` (lines 78 and 81, the two bounds), and in no proof line.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: lines 143 and 146 (`rfl`, as a term: `Arg.other` is
itself; line 146 hands two, and its other one proves that `Arg.buffer x` is itself, which names a variable), in
`bufferEq_iff`; line 227 (`rfl`: the program on `Arg.other` and `Arg.other` is `Outcome.returned false`), in
`not_buffer_false`; and lines 240 (`rfl`: `Outcome.returned false` is itself) and 241 (`rfl`, as a term:
`Outcome.returned true` is itself, set against the hypothesis that the outcome is not that), in
`returned_false_of_ne_true`. That is 5 lines in three theorems. `bufferEq_iff` is named under `theorems` in
CITATION.json, as the join; its two lines are cases inside the proof of a theorem that states its fact of every input.
`not_buffer_false` and `returned_false_of_ne_true` are not named there, and each states its fact of every input it
names. By a program over the file: `returned_false_of_ne_true` is used by `byte_differs_false` and `bufferEq_symm`; no
other theorem uses `not_buffer_false`; and `bufferEqRun_sound`, the other theorem named there, uses none of the three.
Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines 104, 107, 203, 206 and 214,
where `simp` closes a hypothesis that names a variable (two lengths of which one is a successor, at 104 and 107; the
program's outcome on an argument that is a variable, set equal to `Outcome.returned true`, at 203, 206 and 214); lines
103, 121, 152, 157, 166, 175, 180, 188, 218 and 232, where `simp` closes a goal that names a variable, and lines 109
and 210, where `simpa` does; lines 130, 171, 172, 223 and 228, where `rfl` closes a goal that holds a variable; and
lines 154, 159, 168, 213, 217 and 252, where a term `rfl` proves that a term which names a variable is itself. The list
was made by a read of every proof line of the file, lines 87 to 265, by hand against the rule; no program of the tree
makes it. Not established: that the list is whole. Work that would establish it: a listing by the checker itself, or a
second read of the file against the rule.

The Lean file, with its comments removed, holds the numerals 0 and 2048 and no other; 2048 is the domain's bound,
a chosen bound and not a value computed from the library. The file holds no `example`.

## Theorems (all closed; axioms at most propext, Quot.sound, Classical.choice)

In namespace `Assure.BufferEqualConstantTime`, with `variable (a b : Arg)`:

- `theorem bufferEq_iff (o : Outcome) : bufferEq a b = o ↔ BufferEq a b o` (the join, no hypothesis on the input)
- `theorem orXor_zero_iff (x y : List UInt8) (h : x.length = y.length) : orXor 0 x y = 0 ↔ x = y`
- `theorem bufferEqRun_sound (o : Outcome) (h : bufferEqRun a b = some o) : bufferEq a b = o`
- `theorem returns_true_iff : bufferEq a b = Outcome.returned true ↔ ∃ x, a = Arg.buffer x ∧ b = Arg.buffer x`
- `theorem not_buffer_false (h : a = Arg.other ∨ b = Arg.other) : bufferEq a b = Outcome.returned false`
- `theorem length_differs_false (x y : List UInt8) (h : x.length ≠ y.length) : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false`
- `theorem byte_differs_false (x y : List UInt8) (i : Nat) (hx : i < x.length) (hy : i < y.length) (hd : x[i] ≠ y[i]) : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false`
- `theorem bufferEq_symm : bufferEq a b = bufferEq b a` (the stretch)

Helpers, also closed:

- `theorem nat_xor_eq_zero_iff (m n : Nat) : m ^^^ n = 0 ↔ m = n`
- `theorem orXor_eq_zero_iff (c : Nat) (x y : List UInt8) (h : x.length = y.length) : orXor c x y = 0 ↔ c = 0 ∧ x = y`
- `theorem eq_iff_getElem (x y : List UInt8) (h : x.length = y.length) : x = y ↔ ∀ (i : Nat) (hx : i < x.length) (hy : i < y.length), x[i] = y[i]`
- `theorem returned_false_of_ne_true (o : Outcome) (h : o ≠ Outcome.returned true) : o = Outcome.returned false`

Open goals: none.

The join carries no hypothesis on the input, so the domain has no theorem of its own to prove: every input in the
domain is inside the join's scope, and the theorems stand at every length.

## For the conformance run

The map from the library's observed outcome to a constructor: the returned `true` is `Outcome.returned true` and the
returned `false` is `Outcome.returned false`, compared by strict equality with the boolean primitive. A call that
raised, or that returned anything else, has no constructor and is a disagreement.

The map from a call to the entry point's arguments, by how the case built each value and never by calling the
library: a Buffer that the case made with the buffer module's own functions is `Arg.buffer` of its bytes in order, a
slice of a longer Buffer included; every other value, and an argument left out, is `Arg.other`; an argument after
the second is dropped. A driver may record `Buffer.isBuffer` of each argument in a call of its own outside the
library's call, as a check of the map; that record is no input of the model.

The calls expected from `bufferEq`'s own frame: `Buffer.isBuffer`, called once where `a` is no Buffer and twice
otherwise (the `||` of the kind test does not call it on `b` when its test of `a` is already true); and, where the
recorder lists accessor calls, the typed-array `length` getter, read at no point where clause 1 or 2 ends the call,
twice in the length test otherwise, and, where clause 3 does not end the call, once more at each of the loop's tests,
that is the common length plus one times. A name off that list is a finding, and the node gets a parameter for it.
The element reads of the loop's step and the operators of the kind test, the length test, the loop and the return
are no calls.

The node has no outside step, so there is no table, `row_removed` and `rows_not_asked` are 0, and the planted check
is a planted disagreement only, with no planted wrong question.

Thresholds: the lengths of the two Buffers (equal, and one apart in each direction) and the domain's bound (a Buffer
of 2048 bytes, the bound of each of the two conjuncts of `inDomain`). Every other test has a class on each side: `a`
a Buffer or not; `b` a Buffer or not; the bytes the same at every index or different at one.

## Not established

Each item is also in CITATION.json's `not_established`.

- Not established: Node.js's own behaviour that clause 0 states: that `Buffer.isBuffer` is true exactly of a value
  with the Buffer prototype on its prototype chain (a test of the prototype chain, as this node takes it; Node.js's
  own buffer module, which defines it, is not among this node's inputs), that a Buffer's `length` is its count of
  bytes, that the element read gives a byte as a number from 0 to 255, and that the six operators clause 0 names
  (`^`, `|`, `===`, `!==`, `<` and `++`) are the integers' on the numbers it names for each. Work that would
  establish it: a cited reading of the buffer module of the Node.js release the run names, and of the ECMAScript
  rules for a typed array's elements and length and for the bitwise and equality operators, or a model of them.
- Not established: a value that `Buffer.isBuffer` calls a Buffer and that is not one as the buffer module makes it:
  an object made with the Buffer prototype as its prototype and no typed array, whose `length` read at line 18
  raises `TypeError`; a `Proxy` whose target is a Buffer; a Buffer given an own property named `length`, or whose
  prototype was changed after it was made; the model's input type has no kind for any of them and no outcome for a
  raise; this is the type restriction on the input. Work that would establish it: an input kind for each, an outcome
  for a raise, and cases.
- Not established: a Buffer whose bytes or `length` change while the call runs: a Buffer that the buffer module's
  own `Buffer.from` makes over a `SharedArrayBuffer` which another thread writes to, or grows, between the reads at
  lines 18, 23 and 25; the call reads each `length` and each byte at its own moment, the model's input is one list
  of bytes for each argument, and its type has no value for memory that changes, so this exclusion is of the type
  and has no conjunct in the domain. Work that would establish it: a model of the reads in their order over memory
  that may change between them, or cases run beside a writing thread with what they show stated as a clause.
- Not established: the kinds that are no Buffer: the model holds one kind, `Arg.other`, for every one of them, which
  is right for the outcome since clauses 1 and 2 return false whatever the kind, and the model does not carry which
  kind it was. Work that would establish it: none for the outcome; an input kind for each, should a later node need
  it.
- Not established: the load (lines 4 and 36-37): line 4 reads the buffer module's `SlowBuffer` and line 37 reads the
  member `equal` of its prototype when the module is loaded, so on a Node.js release whose buffer module exports no
  `SlowBuffer` the load raises `TypeError` at line 37 and no call of `bufferEq` is reached; the statement speaks
  only of a module whose load returned. Work that would establish it: a clause on the load, with the run's Node.js
  release and whether its buffer module exports `SlowBuffer` recorded.
- Not established: a process in which `Buffer.isBuffer` was replaced after the module was loaded (the function reads it
  at every call), or in which a prototype that a Buffer inherits from was changed, as by a member named `length` put on
  the Buffer prototype or on a prototype above it, or by the accessor of that name on the typed-array prototype above
  it being replaced (lines 18 and 23 read `length` through that chain at each call that reaches them), or in which the
  name `Buffer` of line 3 is a browser bundle's buffer module and not Node.js's own, as the comment on that line
  allows. Work that would establish it: a scope clause and cases for each.
- Not established: `bufferEq.install` and `bufferEq.restore` (lines 30-41): the `equal` member that `install` puts
  on the two prototypes, which calls `bufferEq` with the receiver as `a`, and what `restore` puts back. Work that
  would establish it: a node for each.
- Not established: the work a call does: the package's own description and its README call the comparison
  constant-time and say no more of what the time is constant in; what the cited lines show is that the loop runs
  over every index below the common length whatever the bytes hold, and that clause 3's exit reads no byte; the
  statement speaks of the returned value only, the model's steps are not the library's time, and a conformance run
  that compares outcomes observes neither. Work that would establish it: a model of the program's steps with a
  theorem that the loop's count of steps is the common length, and a timing measurement under the Node.js release
  the run names, whose compiler may change the loop.
- Not established: the call listing: the driver records the functions called from the function's own frame, and the
  record lists them for the cases of the run only; a builtin that the recorder does not list, an inlined one say, is
  not seen. Work that would establish it: recording from the interpreter's own call events, and the listing repeated
  on each new case list.
- Not established: a Buffer `a` above 2048 bytes (the first conjunct of `inDomain`): the theorems hold at every
  length, and the bound is where agreement with the library is claimed; the reason is the cost of evaluating a case
  in the kernel, and it is the bound the node M-ITSDANGEROUS-UNSIGN gives its bytes input. Work that would establish
  it: a run and a kernel replay at larger sizes.
- Not established: a Buffer `b` above 2048 bytes (the second conjunct of `inDomain`): the theorems hold at every
  length, and the bound is where agreement with the library is claimed; the reason is the cost of evaluating a case
  in the kernel. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.
