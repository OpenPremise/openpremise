# M-PYYAML-CONSTRUCT: a Lean model of pyyaml's choice of constructor for a node's tag

File: `grammar/PyyamlConstruct.lean` (module `grammar.PyyamlConstruct`, namespace `Assure.PyyamlConstruct`, no
imports: core only). Library and release: `CITATION.json` (PyPI `pyyaml` 6.0.3, its sdist, the cited files
`pyyaml-6.0.3/lib/yaml/constructor.py`, `pyyaml-6.0.3/lib/yaml/error.py` and `pyyaml-6.0.3/lib/yaml/nodes.py`).
Proposed row: `ROWS.json`.

Surface: which function `BaseConstructor.construct_object` (`lib/yaml/constructor.py`) calls for a node's tag on an
instance of `SafeConstructor`, of `FullConstructor` or of `UnsafeConstructor`, and what the call then does with that
function's answer: the test of the tag against the class's table of exact tags, the loop over its table of tag
prefixes, the entry at the key None, the call with or without the suffix, and the first step of a generator the
function returns.

## The statement

A tag is a Python `str`, taken as its sequence of code points. In each parenthesis a range with no file named is of
`lib/yaml/constructor.py` (sha256 `90d8247da78b524c10618fd0e857f54f3d97570fe91b5c5513d024ef3faf88b0`, 748 lines);
`lib/yaml/error.py` is sha256 `021f73fada072546c4f63f8cf18a7181244ce4280b09cc15cc980b2d1176171a` (75 lines) and
`lib/yaml/nodes.py` is sha256 `80f28d8fca4a09d87677882bde021820d9cf39a3b11a12405226211919cf13ce` (49 lines). All
paths sit below the sdist's top directory `pyyaml-6.0.3/`, which `CITATION.json` writes in full.

0. The statement speaks of a call construct_object(node), with deep left out, on an instance of SafeConstructor, of
   FullConstructor, or of UnsafeConstructor or its subclass Constructor, which adds nothing, as the class's own
   constructor returns it, in the module as imported, with no entry added to any class's tables after import. Such an
   instance has empty constructed_objects and recursive_objects, an empty state_generators and deep_construct False,
   which is the state in which construct_document makes its root call on an instance's first document, and on a later
   one where every earlier call of construct_document on the instance returned, since it empties state_generators and
   sets the other three again before it returns. The node is of class exactly ScalarNode, SequenceNode or MappingNode,
   and its tag is of class exactly str, taken as its sequence of code points; its kind and its value reach only the
   chosen function. What the chosen function does when it is called, and what the first step of a generator it returns
   does, are taken as given; construct_undefined is stated. Clause 1 says what the call does before its choice,
   clauses 2 to 4 give the three classes' tables, clauses 5 to 7 stand in the order the call makes its choice, and
   clauses 8 to 11 say what the call does with the chosen function; each of clauses 6 to 11 speaks only of a call that
   no earlier one of clauses 5 to 11 has ended. Two halves of clauses stay in the statement though a case may not show
   them: that the first prefix in the table's order is the one chosen (clause 6), and a first step that raises
   StopIteration (clause 10). Each sentence of this clause that says something is so of the call, of the process the
   call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a
   condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (21-28;
   54-65; 67-67; 171-171; 482-482; 713-713; 747-748; lib/yaml/nodes.py 2-48.)
1. On such an instance the node is in neither constructed_objects nor recursive_objects, so the call passes the two
   tests at its start, marks the node in recursive_objects and goes on to its choice with no function chosen and no
   suffix. (68-78.)
2. The exact table of SafeConstructor holds the twelve tags tag:yaml.org,2002: followed by null, bool, int, float,
   binary, timestamp, omap, pairs, set, str, seq and map, each with the function construct_yaml_ followed by the
   same word, and at the key None the function construct_undefined; the class adds no prefix, so its prefix table is
   the empty one of BaseConstructor. (21-22; 159-169; 431-480.)
3. The exact table of FullConstructor is a copy of that of SafeConstructor, made at its first addition, to which the
   twelve tags tag:yaml.org,2002:python/ followed by none, bool, str, unicode, bytes, int, long, float, complex,
   list, tuple and dict are added in that order with, in the same order, the functions construct_yaml_null,
   construct_yaml_bool, construct_python_str, construct_python_unicode, construct_python_bytes, construct_yaml_int,
   construct_python_long, construct_yaml_float, construct_python_complex, construct_yaml_seq, construct_python_tuple
   and construct_yaml_map, and its prefix table is a copy of the empty one of BaseConstructor holding the one prefix
   tag:yaml.org,2002:python/name: with construct_python_name. (21-22; 159-169; 482-482; 661-711.)
4. UnsafeConstructor adds no exact tag, so its exact table is that of FullConstructor, and its prefix table is a
   copy of that of FullConstructor to which the four prefixes tag:yaml.org,2002:python/ followed by module:,
   object:, object/new: and object/apply: are added in that order with, in the same order, the functions
   construct_python_module, construct_python_object, construct_python_object_new and construct_python_object_apply;
   Constructor adds nothing to either. (159-169; 713-713; 729-743; 747-748.)
5. When the tag is a key of the instance's exact table, the chosen function is the one stored at that key, and it is
   called with no suffix. (79-80; 99-100.)
6. Otherwise the prefixes are tried in the order of the prefix table, None not being among them, and the first that
   the tag starts with, a tag equal to the prefix included, is chosen, with the rest of the tag after that prefix as
   the suffix. (82-86; 101-102.)
7. Otherwise, since in each of the three classes None is no key of the prefix table and is a key of the exact table,
   the function stored at None, construct_undefined, is called with the node and raises ConstructorError with no
   context and as its problem the text "could not determine a constructor for the tag " followed by the tag's repr.
   (16-17; 87-92; 99-100; 426-429; lib/yaml/error.py 45-56.)
8. Any other chosen function is called with the instance and the node where no suffix was chosen, and with the
   instance, the suffix and the node where one was, and an exception from that call leaves construct_object
   unchanged. (99-102.)
9. When that call returns an object that is not a generator, and has left the node's mark in recursive_objects, the
   object is stored in constructed_objects for the node, the node's mark is removed from recursive_objects and the
   object is returned. (103-103; 111-115.)
10. When that call returns a generator, its first step is taken once by next, and an exception from that step,
   StopIteration included, leaves construct_object unchanged. (103-105.)
11. When that first step yields an object, and the call and the step have left deep_construct False and the node's
   mark in recursive_objects, the generator is appended to state_generators and not run further, and the yielded
   object is stored in constructed_objects for the node, the node's mark is removed and the object is returned.
   (103-106; 109-115.)

### Where the statement differs from the draft it was written from

The clauses were read against the bytes of the three cited files: every table entry (lines 431-480, 661-711 and
729-743), every line range and every claim about `nodes.py` and `error.py` holds as first written, so no clause
changed in substance. The changes are of form only:

- Clause 0 takes in the sentence, first written before the clauses, that a tag is a `str` taken as its sequence of
  code points, and its last sentence keeps only the two halves of clauses that stay in the statement (clause 6's
  first prefix in the table's order, and clause 10's `StopIteration`); the pointers from that sentence to the items
  below are dropped from the clause's text, since the items themselves stand under Not established.
- Clause 0's first sentence, first written as one sentence running on after "after import" with a semicolon, is two
  sentences here: the second begins "Such an instance has".
- The parentheses that ended the clauses as first written are the citations (`CITATION.json`, one entry per range, a
  single line N written `N-N`) and are not part of a clause's text.
- One reading of `error.py` 50-51 made precise in these notes, not in a clause: each of the five arguments of
  `MarkedYAMLError` has the default None.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from lib/yaml/constructor.py 21-28, 54-116, 171-171, 482-482, 713-713, 747-748 and lib/yaml/nodes.py 2-48 of the pinned 6.0.3 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call construct_object(node), with deep left out, on an instance of SafeConstructor, of FullConstructor," | condition, explicit, its process condition included | constructor.py 67-67 names the method; 171-171, 482-482, 713-713 the classes |
| 1, a phrase | "or of UnsafeConstructor or its subclass Constructor, which adds nothing," | shown | constructor.py 747-748 |
| 2 | "Such an instance has empty constructed_objects and recursive_objects, an empty state_generators and deep_construct False," | shown | constructor.py 21-28, 54-65 |
| 3, first half | "The node is of class exactly ScalarNode, SequenceNode or MappingNode," | condition, what the call is handed; the classes are nodes.py 2-48 |  |
| 3, second half | "its kind and its value reach only the chosen function." | shown, by a read of the method's lines; its own tests of the node's class stand in a branch the call does not reach where the class's table holds an entry under None, which clauses 2 to 4 say it does | constructor.py 68-78, 79-80, 82-86, 87-92, 99-102, 103-106, 109-115 |
| 4 | "What the chosen function does when it is called," | treatment |  |
| 5 | "Clause 1 says what the call does before its choice," | treatment |  |
| 6 | "Two halves of clauses stay in the statement though a case may not show them:" | treatment |  |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Cls`: `safe` is `SafeConstructor` (line 171), `full` is `FullConstructor` (line 482), `wide` is
  `UnsafeConstructor` (line 713) and also `Constructor` (line 747), whose tables are its own by inheritance.
- `Ctor`: the twenty-three functions the tables hold other than `construct_undefined`; a constructor's name read
  with each capital as an underscore and the letter in lower case, after `construct_`, is the library's name
  (`yamlNull` is `construct_yaml_null`, `pythonObjectApply` is `construct_python_object_apply`).
- The tables, data written from the cited lines and checked entry by entry against 431-478, 661-711 and 729-743:
  `safeExact` (clause 2), `fullExtra` (clause 3), `exactTable` (`safe`: `safeExact`; `full` and `wide`:
  `safeExact ++ fullExtra`), `fullMulti` (clause 3), `wideExtra` (clause 4), `multiTable` (`safe`: empty; `full`:
  `fullMulti`; `wide`: `fullMulti ++ wideExtra`). The entry at the key None is no row of any table; clause 7 states
  it. These tables were transcribed by hand from the cited lines: they gain no ledger edge until a gate reads them
  against the bytes.
- The Prop `ConstructsObject P k tag o` is an inductive relation with one constructor per exit: `undefined`
  (clause 7: no exact key equals the tag, the tag starts with no prefix), `raised` (clause 8), `returned`
  (clause 9), `stepRaised` (clause 10) and `deferred` (clause 11); each of the last four carries the choice
  `Chosen k tag c s` and the parameter's answer. `Chosen` (a helper relation, not among the acceptance names) has
  two constructors: `byExact` (clause 5: `exactTable k = pre ++ (tag, c) :: rest` with no key in `pre` equal to the
  tag; no suffix) and `byPrefix` (clause 6: no exact key equal to the tag, `multiTable k = pre ++ (p, c) :: rest`
  with no key in `pre` a prefix of the tag in the sense of `<+:`, `p <+: tag`, suffix `tag.drop p.length`). Clause 1
  is the scope of every case and stands in the Prop's doc comment. The Prop calls no function of the program and
  neither `List.find?` nor `List.isPrefixOf`.
- The program `constructObject P k tag` follows lines 79-115: `lookupExact` (a structural loop over the exact
  table, lines 79-80), then `loopPrefix` (a structural loop over the prefix table with `List.isPrefixOf`, lines
  82-86), joined in `choose`, which is none where the entry at None is called (lines 87-92); then the one call
  `P.call c s` and its answer read by `readAnswer` (lines 99-115). It does not call `ask`.
- The condition clauses 9 and 11 put on the instance (the node's mark left in place, `deep_construct` left False)
  is no conjunct of the Prop and no test of the program: the model holds no state of the instance (see Not
  established).

## Parameters

One: `Params.call : Ctor → Option (List Nat) → Answer`, the call of the chosen function at line 100 (no suffix,
`none`) or line 102 (with the suffix), with the first step at line 105 of a generator it returns. Its answer is one
of four: `returned` (an object that is no generator), `raised`, `yielded` (a generator whose first step yielded),
`stepRaised` (a generator whose first step raised). No theorem assumes a property of it that its statement does not
write: `full_keeps_safe` writes one (`hP`), `constructObjectAsked_sound` one (`hA : Agrees Q P`) and
`constructObjectRun_sound` one (`hC : Covers calls P`). It is the first Not established item below, naming the model
that would close it.

## Theorems

Every theorem below is in the namespace `Assure.PyyamlConstruct`. The file declares
`variable (P : Params) (Q : Asks) (k : Cls) (tag : List Nat)` before the join, so in the statements from
`constructObject_call` on, `P`, `Q`, `k` and `tag` are explicit arguments wherever they occur (in `ask_mem` the name
`k` is that theorem's own binder, of another type). All close; there is no open goal. Each depends on the axioms `propext`, `Classical.choice` and `Quot.sound` at most (`ask_mem` on
`propext` alone).

The acceptance names: the join `constructObject_iff`; the interface `constructObjectAsked_sound`,
`constructObjectAsked_total`, `constructObjectRun_sound`; the named theorems `safe_undefined_iff`,
`safe_calls_table`, `object_calls_wide`, `full_keeps_safe`, `undefined_asks_nothing` and the stretch name
`suffix_of_prefix`. Helpers: `lookupExact_some`, `lookupExact_none`, `loopPrefix_some`, `loopPrefix_none`,
`choose_some` (the program's choice of a function and a suffix holds exactly when the Prop's `Chosen` does),
`choose_none` (the program's choice is none exactly when clause 7's case holds), `readAnswer_ne_undefined`,
`readAnswer_call`, `constructObject_call` (the call an outcome of the program follows is the program's choice),
`ask_mem` and `lookupExact_append`.

```lean
theorem lookupExact_some (t : List (List Nat × Ctor)) (x : List Nat) (c : Ctor) :
    lookupExact t x = some c ↔ ∃ pre rest, t = pre ++ (x, c) :: rest ∧ ∀ e ∈ pre, e.1 ≠ x

theorem lookupExact_none (t : List (List Nat × Ctor)) (x : List Nat) :
    lookupExact t x = none ↔ ∀ e ∈ t, e.1 ≠ x

theorem loopPrefix_some (t : List (List Nat × Ctor)) (x : List Nat) (c : Ctor) (s : List Nat) :
    loopPrefix t x = some (c, s) ↔
      ∃ pre rest p, t = pre ++ (p, c) :: rest ∧ (∀ e ∈ pre, ¬ e.1 <+: x) ∧ p <+: x ∧ s = x.drop p.length

theorem loopPrefix_none (t : List (List Nat × Ctor)) (x : List Nat) :
    loopPrefix t x = none ↔ ∀ e ∈ t, ¬ e.1 <+: x

theorem choose_some (k : Cls) (tag : List Nat) (c : Ctor) (s : Option (List Nat)) :
    choose k tag = some (c, s) ↔ Chosen k tag c s

theorem choose_none (k : Cls) (tag : List Nat) :
    choose k tag = none ↔ (∀ e ∈ exactTable k, e.1 ≠ tag) ∧ (∀ e ∈ multiTable k, ¬ e.1 <+: tag)

theorem readAnswer_ne_undefined (c : Ctor) (s : Option (List Nat)) (a : Answer) :
    readAnswer c s a ≠ Outcome.undefined

theorem readAnswer_call (c : Ctor) (s : Option (List Nat)) (a : Answer) :
    (readAnswer c s a).call = some (c, s)

theorem constructObject_call : (constructObject P k tag).call = choose k tag

theorem constructObject_iff (o : Outcome) :
    constructObject P k tag = o ↔ ConstructsObject P k tag o

theorem constructObjectAsked_sound (o : Outcome) (h : constructObjectAsked Q k tag = some o)
    (hA : Agrees Q P) : constructObject P k tag = o

theorem constructObjectAsked_total :
    constructObjectAsked P.asks k tag = some (constructObject P k tag)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem constructObjectRun_sound (calls : List ((Ctor × Option (List Nat)) × Answer)) (o : Outcome)
    (h : constructObjectRun k tag calls = some o) (hC : Covers calls P) : constructObject P k tag = o

theorem safe_undefined_iff :
    constructObject P Cls.safe tag = Outcome.undefined ↔ ∀ e ∈ exactTable Cls.safe, e.1 ≠ tag

theorem safe_calls_table (c : Ctor) (s : Option (List Nat))
    (h : (constructObject P Cls.safe tag).call = some (c, s)) : s = none ∧ (tag, c) ∈ exactTable Cls.safe

theorem object_calls_wide (c : Ctor) (s : Option (List Nat))
    (h : (constructObject P k tag).call = some (c, s))
    (hc : c = Ctor.pythonModule ∨ c = Ctor.pythonObject ∨ c = Ctor.pythonObjectNew ∨ c = Ctor.pythonObjectApply) :
    k = Cls.wide

theorem lookupExact_append (t u : List (List Nat × Ctor)) (x : List Nat) (c : Ctor)
    (h : lookupExact t x = some c) : lookupExact (t ++ u) x = some c

theorem full_keeps_safe (P' : Params) (h : constructObject P Cls.safe tag ≠ Outcome.undefined)
    (hP : ∀ c s, (constructObject P Cls.safe tag).call = some (c, s) → P'.call c s = P.call c s) :
    constructObject P' Cls.full tag = constructObject P Cls.safe tag ∧
    constructObject P' Cls.wide tag = constructObject P Cls.safe tag

theorem undefined_asks_nothing (h : constructObject P k tag = Outcome.undefined) :
    constructObjectAsked Q k tag = some Outcome.undefined

theorem suffix_of_prefix (c : Ctor) (s : List Nat) (h : (constructObject P k tag).call = some (c, some s)) :
    ∃ p, (p, c) ∈ multiTable k ∧ tag = p ++ s
```

## The interface for the conformance run

- `constructObjectAsked Q k tag : Option Outcome`: the same control flow as the program; where the choice is none
  it returns `some Outcome.undefined` and reads nothing; otherwise it reads `Q.call c s` once, with the function and
  the suffix the choice names, and returns `none` where that answer is absent.
- `ask` takes the first row whose key equals the question; no row, `none`; no default.
- The entry point `constructObjectRun (k : Cls) (tag : List Nat) (calls : List ((Ctor × Option (List Nat)) ×
  Answer)) : Option Outcome` is `constructObjectAsked` over the one table read with `ask`. It takes the file's own
  `Cls`, `Ctor` and `Answer` directly and decodes nothing.
- Every definition the entry point reaches (`constructObjectAsked`, `choose`, `lookupExact`, `loopPrefix`,
  `readAnswer`, `ask`, `exactTable`, `multiTable`, the tables, `cps`) is by structural recursion or none; there is
  no `partial`, no `termination_by` and no `decreasing_by` in the file.
- The map from a call to the entry point's arguments: the class is `Cls.safe` for `SafeConstructor`, `Cls.full` for
  `FullConstructor`, and `Cls.wide` for `UnsafeConstructor` and for `Constructor`; the tag is the list of the code
  points of the node's tag, `ord` of each character in order; the node's kind and value are no arguments, and the
  record gives them beside the case. A row's question is the function the table stores, named by its own name, and
  the suffix (`none` where the call passed the node alone).
- The map from the library's observed outcome to a constructor. The outcome of `construct_object` is read by exact
  class and by identity with the recorded objects, never by subclass, and no constructor is chosen from the
  recorded table alone.
  - `undefined` is exactly `ConstructorError` with `context` None and `problem` the text of clause 7 for the case's
    tag, with no row recorded.
  - After each of the three outcomes that raise (`undefined`, `raised`, `stepRaised`) the node is still a key of
    the instance's `recursive_objects`, which is clause 1's mark, and no key of its `constructed_objects`.
  - `raised c s` is the very exception object the recorded call `(c, s)` raised.
  - `stepRaised c s` is the very exception object the recorded first step of the generator the call `(c, s)`
    returned raised.
  - `returned c s` is the very object the recorded call `(c, s)` returned, no generator, with that object stored at
    the node in the instance's `constructed_objects` and the node no key of its `recursive_objects` after the call.
  - `deferred c s` is the very object the recorded first step yielded, with that object stored at the node in
    `constructed_objects`, the node no key of `recursive_objects` and the instance's `state_generators` holding one
    generator after the call.
  - A call that matches no constructor so read is a disagreement and not a case of the nearest one. The recorded
    answer is classed as line 103 classes it, by `isinstance` against `types.GeneratorType`, and the exception of a
    raise by identity, whatever its class.
- Each case has one row, or none where the call ends by clause 7; the parameter is read at most once in a case, so
  no row is expected to be unasked.

## The domain

`inDomain (_k : Cls) (tag : List Nat) : Bool`, as given: the tag has at most 1024 code points, each below 1114112.
The join carries no hypothesis on the input, so the domain has no theorem of its own; no named theorem carries a
hypothesis on the input either. Each conjunct has its Not established item below, and each input the real call
accepts that the Lean input type cannot hold (a node of another class, a tag of another type) has one too.

## Thresholds

None is numeric. The two tests of the choice each have an edge: for the exact test, the tag equal to a key, the key
with one code point more, and the key with one code point less; for the prefix test, the tag equal to a prefix (the
empty suffix), the prefix with a suffix, and the prefix less its last colon. Every other test has two sides: an
answer that is a generator or is not; a first step that yields or raises; a call that raises or returns. The
domain's two conjuncts each bound a size or a value: the length bound 1024 and the code point bound 1114112.

## Constants and their tool

The constants below were recomputed with the standard library of the host's interpreter, `python3.14 -VV`:
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, using `len`, `str.startswith` and `ord`, never the
package: the five prefixes `tag:yaml.org,2002:python/` followed by `name:`, `module:`, `object:`, `object/new:` and
`object/apply:` have 30, 32, 32, 36 and 38 code points; no one of them starts with another; a tag of 1024 code
points made of the prefix of clause 3 and a suffix has a suffix of 994 code points. The file holds no `example`.

## Independence

`ConstructsObject` and `Chosen` were written from the statement's clauses; `constructObject` with `lookupExact`,
`loopPrefix`, `choose` and `readAnswer` from the control flow of lines 79-115. Neither was written from the other,
and no existing model of this behaviour was read. The tables are data transcribed from the cited lines (see The
model).

## Conformance

No run has been made: the case list and the run's record are later commits by another author. So the run has not
observed the raise of `StopIteration` in the case of clause 10 whose suffix is `heapq.merge`, and the Not
established item on a first step that raises `StopIteration` stays. Every `conformance` field in `CITATION.json` is
empty and `validated_releases` is empty.

## Not established

- Not established: The chosen function (the one parameter, Params.call): what each of the twenty-three functions the
  tables hold, other than construct_undefined, builds from a node and when it raises, and so whether the twelve of
  SafeConstructor build plain data only and which of the others name, import or build an arbitrary Python object,
  and what the four methods UnsafeConstructor replaces change in them. These live at lib/yaml/constructor.py 220-414
  (the twelve of SafeConstructor, with the class attributes between them), 494-523 (the six of FullConstructor that
  hold no prefix), 565-577 and 614-659 (the five that the prefixes reach), 34-40, 117-145, 173-218, 486-492, 525-563
  and 579-612 (the helpers they call) and 715-727 (the four methods UnsafeConstructor replaces); no clause is
  written from them or cites them. Work that would establish it: A node for each function, the twelve of
  SafeConstructor first, each composed with this one by a theorem that puts its function in this parameter's place.
- Not established: The object the call returns: the model says which function's answer the outcome is, and does not
  carry the object returned, yielded or raised. Work that would establish it: The nodes of the item on the chosen
  function.
- Not established: The problem text of clause 7: the model says that construct_undefined raised, and does not carry
  the text or the tag's repr, which is the interpreter's; the run reads the text against the interpreter's own repr
  of the case's tag. Work that would establish it: The interpreter's repr of a text as data, and a field on the
  outcome.
- Not established: A node already in constructed_objects or still in recursive_objects, which an alias inside one
  document gives (the return at lib/yaml/constructor.py 68-69 and the refusal at 73-75), a call with deep true, an
  instance whose deep_construct is true before the call (the branch at 106-108), and the instance's containers after
  the call beyond the node's own entries in constructed_objects and recursive_objects and the count of
  state_generators, which the outcome map reads (what the nested calls of a chosen function leave there): the
  statement speaks of the root call on a fresh instance. Work that would establish it: A node over
  construct_document with the instance's state as an input.
- Not established: A chosen function, or a first step, that changes the instance under the call: clauses 9 and 11
  hold where it has left deep_construct False and the node's mark in recursive_objects, and no cited line says that
  a function does. By the functions' own lines, which no clause cites, a function sets deep_construct only through a
  nested call of construct_object with deep true, which sets it back at lib/yaml/constructor.py 113-114 before it
  returns and leaves it True only where it raises, and none of the twenty-three catches such an exception or writes
  to recursive_objects; where one did, the branch at 106-108 would run the generator to its end, or line 112 would
  raise KeyError, and the model has no outcome for either. The outcome map's reading of the node's entries and of
  state_generators shows such a case as a disagreement. Work that would establish it: The nodes for each function,
  each with the instance's state as an output.
- Not established: A node that is not of class exactly ScalarNode, SequenceNode or MappingNode (a restriction of the
  input type: the model's input holds the tag alone and no node): the call takes any object as its node, and an
  instance of a subclass with an equality, a hash or a tag of its own, or an object of another class, is not a key
  by identity or gives no tag as these do. Work that would establish it: An input kind for the node and cases.
- Not established: An instance of BaseConstructor, whose tables hold no entry at the key None, so that the kind
  fallbacks at lib/yaml/constructor.py 93-98 decide and a node of no listed kind would leave None to be called. Work
  that would establish it: A node for that class.
- Not established: A table changed after import: an entry added by the two class methods at lib/yaml/constructor.py
  159-169 to one of these classes or to a subclass, the package-level additions at lib/yaml/__init__.py 302-327
  (with no class named they add to three classes the package builds from these, not to these three), or a subclass
  of YAMLObject with a tag of its own, whose metaclass adds an entry at lib/yaml/__init__.py 347-360; the class
  itself has none at line 373 (YAMLObject and its metaclass at 347-381). lib/yaml/__init__.py is sha256
  b19dfcc333d6a75dfd73073901164507252f271b41d3b5f7d85510033a0547a7, 390 lines; no clause cites it. Work that would
  establish it: A scope clause with the tables as an input of the model, and cases on a class with added entries.
- Not established: The public calls: safe_load, full_load, unsafe_load and load (lib/yaml/__init__.py 74-83, 97-105,
  117-125 and 137-145, each passing load the class it names on its last line) build an instance of a class that
  joins the reading, the parsing, the composing and the resolving of tags to a constructor class, whose tables it
  inherits (for safe_load it is SafeConstructor, for full_load FullConstructor, for unsafe_load Constructor, and
  load takes the class as its second argument, which may join another constructor class, BaseConstructor among
  them), and the root call comes after the composing; this statement says nothing of which tag a parsed document
  gives its node, of the stream, or of that class's own constructor. Work that would establish it: A node for the
  tags the composer and the resolver give, and a theorem composing it, the public calls and this node.
- Not established: The classes of lib/yaml/cyaml.py, which join a compiled parser to BaseConstructor, to these three
  classes and to Constructor (CBaseLoader, CSafeLoader, CFullLoader, CUnsafeLoader and CLoader, at 16-44 of that
  file): the sdist carries that parser, yaml._yaml, as source only, its import at line 7 fails and is caught at
  lib/yaml/__init__.py 12-16, and the run imports the package without it. Work that would establish it: A run with
  the compiled module built from the sdist.
- Not established: A tag that is not of class exactly str (a restriction of the input type: the model's tag is a
  list of code points): None, a subclass of str with an equality or a startswith of its own, or another type; the
  composer gives a str. Work that would establish it: An input kind for it and cases.
- Not established: The interpreter's own rules, which clauses 1 and 5 to 11 lean on and no cited line carries: that
  in and the subscript find a key of a dict by hash and equality, which for two texts is equality of their code
  points and for two instances of a class that defines neither is identity; that startswith and the slice compare
  and take code points; that a dict, and its copy, keep the order in which keys were added; that the else of a for
  runs only when the loop did not break; that isinstance(data, types.GeneratorType) is true of a generator; that
  next takes one step. Work that would establish it: A cited reading of the interpreter's source for these types, or
  a model of them; for another interpreter release, the run repeated on it.
- Not established: The order of the prefix loop: no tag starts with two of the prefixes of any of the three tables
  at this release, so no case can show that the first prefix in the table's order is the one chosen. Work that would
  establish it: Cases on a class with an added prefix that overlaps one of these, under the item on a changed table.
- Not established: A first step that raises StopIteration: none of the six generator functions the tables hold
  returns before its first yield (lib/yaml/constructor.py 353-414 and 614-621, which no clause cites);
  construct_python_object_apply and construct_python_object_new hand back whatever the object the suffix names
  returns, a generator included, whose first step line 105 then takes, and such a generator may end before it
  yields, but only where the suffix names a generator function, and builtins holds none. The case of clause 10 whose
  suffix is heapq.merge is the one that can have the parameter give that answer; its reading is from the cited lines
  and was not observed when the model was written, and no run has been made. The model carries it under clause 10.
  Work that would establish it: A run that observes that raise, or cases on an instance whose table holds such a
  function in place.
- Not established: That the run observes the call by putting, on the fresh instance, two dicts in the place of the
  attributes yaml_constructors and yaml_multi_constructors, with the same keys in the same order and recording
  functions as their values but at the key None; this changes nothing only if the library reads the tables through
  the instance, as lib/yaml/constructor.py 79-92 do, and the generator left in state_generators under clause 11 is
  the recorder's, which steps the library's own. Work that would establish it: Recording from the interpreter's own
  call events.
- Not established: A tag above 1024 code points: the theorems hold at every length, and the bound is where agreement
  with the library is claimed; it holds every key of the three tables, the longest of which,
  tag:yaml.org,2002:python/object/apply:, has 38 code points, with a suffix of up to 986 more, and it keeps a case's
  equations small. Work that would establish it: A run and a kernel replay with longer tags.
- Not established: A code point at or above 1114112: the interpreter's text holds none, so no case can hold one, and
  the bound says the input is a text. Work that would establish it: None for a tag the interpreter can hold.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.
