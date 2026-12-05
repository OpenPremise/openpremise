# M-ZOD-OBJECT-KEYS: a Lean model of which input keys reach the output of zod's object parse

File: `grammar/ZodObjectKeys.lean` (module `grammar.ZodObjectKeys`, namespace `Assure.ZodObjectKeys`, no
imports: core only). Library and release: `CITATION.json` (npm `zod` 4.6.7, the registry tarball, sha256
`84efd155bed93270286e793fc951be270b536cbd5b0eeb111f0fa3967201d698`; the cited files are members of it under
`package/`). Proposed rows: `ROWS.json` (one row, `P-LIB-ZOD-OBJECT-KEYS-4-6-7`, premised, no edge).

Surface: zod's safeParse(input), with no second argument, on an object schema made by z.object(shape), z.strictObject(shape) or z.looseObject(shape), or by strict(), strip(), loose(), passthrough() or catchall(schema) on one, every declared field required: which input keys reach the output, under a catchall that is undefined, of type never, or any other schema.

The ECMAScript module files (`.js`) are cited, since they are what an import of `package/index.js` runs; the
TypeScript sources and the CommonJS files are other bytes and are not cited.

## The statement

Keys and strings are JavaScript strings, sequences of UTF-16 code units. Each clause's citations, every line
range 1-based and inclusive in the 4.6.7 tarball, follow it.

0. The statement speaks of a call `safeParse(input)` with no second argument on a schema made by `z.object(shape)`,
   `z.strictObject(shape)` or `z.looseObject(shape)`, or by `strict()`, `strip()`, `loose()`, `passthrough()` or
   `catchall(schema)` on one, on which `safeParse` resolves to the method the release's own lines define for a schema,
   as those lines made it, in a process whose global configuration, at the schema's construction and at the call,
   holds no `jitless` flag, no post-processor and no memoizer but the default one, which the object's constructor
   installs where none is set, and under an engine that lets `new Function` run and whose `navigator.userAgent`, where
   it has one, does not hold `Cloudflare`, so that `safeParse` gives the parse the context `{ async: false }` and the
   object's parse takes the generated fast pass, and the memoizer's wrapper, which takes itself out on the first parse
   where its walk of the schema finds no cycle and no edge it cannot follow, leaves the parse as it is, and its
   `alloc` gives the parse the fresh empty object it is handed. The schema holds no cycle and no edge the walk cannot
   follow (an accessor in a shape, a lazy schema not yet resolved) and has no check of its own. Each value of the
   shape is a zod schema (its `_zod.traits` holds `$ZodType`). The shape, the object the schema's definition holds,
   holds at the schema's first parse and at the call the own keys and the values it held when the schema was made. The
   shape's keys are strings, none of them an array index and none a name `Object.prototype` holds other than
   `__proto__`, and its schemas each have `_zod.optin` and `_zod.optout` undefined (a required field). The catchall is
   one of three kinds by the cited tests: undefined (what `z.object` and `strip()` give), a schema whose `def.type` is
   `never` (what `z.strictObject`, `strict()` and `catchall(z.never())` give), or any other schema (what
   `z.looseObject`, `loose()` and `passthrough()` give, `z.unknown()`, and `catchall(schema)` with any other schema).
   The input is not an object, or is a plain object, its prototype the engine's `Object.prototype`, whose own
   enumerable string keys are all its keys, none an array index and none an accessor, with no enumerable inherited
   property. The run of a declared schema is the call of that schema's `_zod.run` that the generated fast pass writes
   for its key, on a new payload that holds the input's value at the key and an empty list of issues, with the parse's
   context; the run of the catchall is the call of the catchall schema's `_zod.run` in `handleCatchall`, on such a
   payload for the undeclared key, with the context it was handed. What each run returns or throws is taken as given;
   each run answers synchronously. The catchall's run gives one value one answer at each undeclared key that holds it.
   Clause 1 comes first; clauses 2 to 5 stand in the order the shape phase runs them, for each declared key in turn;
   clause 6 ends the call where there is no catchall; clauses 7 to 11 stand in the order the catchall phase runs them,
   for each key of the input in turn; clause 12 says what `safeParse` returns once the parse has returned. Each clause
   speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of
   the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not
   themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any
   other call. (`package/v4/classic/schemas.js` 15-18; `package/v4/classic/schemas.js` 140-142;
   `package/v4/classic/schemas.js` 778-780; `package/v4/classic/schemas.js` 786-788; `package/v4/classic/schemas.js`
   849-855; `package/v4/classic/schemas.js` 859-874; `package/v4/classic/schemas.js` 900-925;
   `package/v4/classic/parse.js` 5-5; `package/v4/core/schemas.js` 26-32; `package/v4/core/schemas.js` 929-950;
   `package/v4/core/schemas.js` 1192-1199; `package/v4/core/schemas.js` 1211-1215; `package/v4/core/parse.js` 41-43;
   `package/v4/core/util.js` 218-235; `package/v4/core/memoizer.js` 25-69; `package/v4/core/memoizer.js` 114-119;
   `package/v4/core/memoizer.js` 162-170; `package/v4/core/memoizer.js` 194-203; `package/v4/core/memoizer.js`
   229-240; `package/v4/core/api.js` 459-470; `package/v4/core/core.js` 105-108; `package/v4/core/core.js` 135-140;
   `package/v4/core/schemas.js` 954-954; `package/v4/core/schemas.js` 979-979; `package/v4/core/schemas.js` 1097-1097;
   `package/v4/core/schemas.js` 1090-1090; `package/v4/core/schemas.js` 1114-1119; `package/v4/core/schemas.js`
   1200-1200; `package/v4/core/util.js` 33-46.)

1. When the input is not an object (its `typeof` is not `object`, or it is null, or it is an array), the parse pushes one issue with the code `invalid_type`, expected `object`, and returns, and neither phase runs.
   (`package/v4/core/schemas.js` 1199-1210; `package/v4/core/util.js` 215-217.)

2. Otherwise the shape phase takes the shape's own keys in the order `Object.keys` gives them, skips the key `__proto__`, and for each other key runs that key's schema once on the input's value at the key, undefined where the input has no own key of that name, and an exception from that run leaves `safeParse` unchanged before any later key is run.
   (`package/v4/core/schemas.js` 1097-1097; `package/v4/core/schemas.js` 1111-1128; `package/v4/core/schemas.js` 1129-1129; `package/v4/core/schemas.js` 930-934.)

3. Each issue that the run at a key returns is pushed onto the parse's issues in its own order, with the key put first in its path.
   (`package/v4/core/schemas.js` 1099-1106; `package/v4/core/schemas.js` 1146-1150.)

4. When the input has no own key of that name and the run returned no issue, one issue with the code `invalid_type`, expected `nonoptional`, and the path of that one key is pushed, and in either case nothing is written to the output for the key.
   (`package/v4/core/schemas.js` 1148-1148; `package/v4/core/schemas.js` 1151-1166.)

5. When the input has an own key of that name, the output's key of that name is set to the value the run returned, undefined included, whatever issues the run returned.
   (`package/v4/core/schemas.js` 1148-1148; `package/v4/core/schemas.js` 1164-1166; `package/v4/core/schemas.js` 1187-1187.)

6. With no catchall, the parse returns after the shape phase with the output and the issues as they stand.
   (`package/v4/core/schemas.js` 1187-1188; `package/v4/core/schemas.js` 1215-1217.)

7. With a catchall, the catchall phase takes the input's keys in the order `for...in` gives them, and a key the shape declares, `__proto__` included, is passed over with nothing pushed or written.
   (`package/v4/core/schemas.js` 946-946; `package/v4/core/schemas.js` 951-968; `package/v4/core/schemas.js` 1218-1218.)

8. An undeclared key `__proto__` is added to the list of unrecognized keys when the catchall's `def.type` is `never`, and is otherwise passed over, the catchall not being run and nothing being written.
   (`package/v4/core/schemas.js` 955-955; `package/v4/core/schemas.js` 969-974.)

9. When the catchall's `def.type` is `never`, any other undeclared key is added to the list of unrecognized keys, the catchall is not run, and nothing is written for the key.
   (`package/v4/core/schemas.js` 955-955; `package/v4/core/schemas.js` 975-978.)

10. With any other catchall, the catchall's schema is run once on the undeclared key's value, an exception from that run leaves `safeParse` unchanged, each issue it returns is pushed in its own order with the key put first in its path, and the output's key of that name is set to the value the run returned, undefined included.
   (`package/v4/core/schemas.js` 979-979; `package/v4/core/schemas.js` 980-985; `package/v4/core/schemas.js` 893-906; `package/v4/core/schemas.js` 918-925; `package/v4/core/util.js` 541-548.)

11. After the last key, when the list of unrecognized keys is not empty, one issue with the code `unrecognized_keys` and that list, in the order the keys were met, is pushed after every other issue, and the parse returns.
   (`package/v4/core/schemas.js` 987-998.)

12. When the parse has returned, `safeParse` returns success with the output as its data when no issue was pushed, and failure carrying the pushed issues in their order otherwise.
   (`package/v4/core/parse.js` 47-47; `package/v4/core/parse.js` 51-71.)

### What was held against the cited lines

Each clause was read against the lines cited after it, in `package/v4/core/schemas.js` unless another member is
named. Clause 0: the default memoizer's install, the classic object schema's makers and its catchall's setters,
`safeParse` and the core's `_safeParse` with its context `{ async: false }`, the run of a schema with no check, `normalizeDef`, the fast pass's condition, `allowsEval`, the
memoizer's walk, `alloc` and the wrapper's removal, `z.unknown()` and `z.never()`, and the post-processor hook and
the global configuration. The fast pass is the function that `generateFastpass` (1092) builds, kept in
`fastpass` and called at 1215. Clause 1: the object test (1199-1210) and `isObject` (`v4/core/util.js` 215-217). Clause
2: `parseStr` (1097), which writes for a key the call of that key's schema's `_zod.run` on the input's value at the
key, with an empty issue list and the call's context; the fast pass's loop up to the run (1111-1128); the line
that writes that call into the generated source as a constant for the key (1129); and `normalizeDef`'s list of the
shape's keys (930-934). Clause 3: the issues' prefix (1099-1106) and the push in the branch for a required field
(1146-1150). Clause 4: the `in` test (1148) and the rest of that branch (1151-1166). Clause 5: the `in` test
(1148), the branch's write of a present key (1164-1166) and the write of the output (1187). Clause 6: the end of the fast pass (1187-1188) and the return with no catchall (1215-1217). Clause 7:
the declared keys (946), the start of `handleCatchall` with its `for...in` loop and the test for a declared key
(951-968) and the catchall phase's call (1218). Clauses 8 and 9: the catchall's type (955), the undeclared
`__proto__` (969-974) and the strict branch (975-978). Clause 10: the call of `_catchall.run` on the input's value
at the key, with an empty issue list and the call's context (979), the handling of its result (980-985),
`handlePropertyResult`'s path for a present key (893-906 and 918-925) and `prefixIssues` (`v4/core/util.js`
541-548). Clause 11: the issue for the unrecognized keys and the return (987-998). Clause 12: `_safeParse`'s split
and the failure's error (`v4/core/parse.js` 47 and 51-71). Lines 1097 and 1129 of clause 2 and line 979 of clause
10 are also where the two parameters are asked (below).

Two readings the sentences rest on: in clause 10 the catchall's result goes through `handlePropertyResult` with
the catchall's own `optin` and `optout`, and since the key came from `for...in` over the input it is present, so
none of the handler's three early returns (lines 898, 903 and 916, each under a test that the key is absent) is
taken and the value is written, undefined included, whatever the catchall's optionality;
and in clause 7 the declared keys are `keySet`, the set of the shape's string keys, which holds a declared
`__proto__`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from v4/classic/schemas.js 15-18, 140-142, 778-780, 786-788, 849-855, 859-874, 900-925, v4/classic/parse.js 5-5, v4/core/schemas.js 26-32, 929-950, 954-954, 979-979, 1090-1090, 1097-1097, 1114-1119, 1192-1200, 1211-1215, v4/core/parse.js 41-43, v4/core/util.js 33-46, 218-235, v4/core/memoizer.js 25-69, 114-119, 162-170, 194-203, 229-240, v4/core/api.js 459-470 and v4/core/core.js 105-108, 135-140 of the pinned 4.6.7 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `safeParse(input)` with no second argument on a schema made by `z.object(shape)`, `z.strictObject(shape)` or `z.looseObject(shape)`," | condition, explicit | classic/schemas.js 140-142 name the method; 900-925 and 859-874 the makers |
| 1, second part | "on which `safeParse` resolves to the method the release's own lines define for a schema, as those lines made it," | condition, the process |  |
| 1, third part | "in a process whose global configuration, at the schema's construction and at the call, holds no `jitless` flag, no post-processor and no memoizer but the default one," | condition, the process; that the object's constructor installs the default memoizer where none is set is shown by classic/schemas.js 15-18, 849-855 |  |
| 1, fourth part | "and under an engine that lets `new Function` run and whose `navigator.userAgent`, where it has one, does not hold `Cloudflare`," | condition, the process: the engine |  |
| 1, fifth part | "so that `safeParse` gives the parse the context `{ async: false }` and the object's parse takes the generated fast pass," | shown | core/parse.js 41-43; core/schemas.js 1192-1199, 1211-1215; util.js 218-235 |
| 1, sixth part | "and the memoizer's wrapper, which takes itself out on the first parse where its walk of the schema finds no cycle and no edge it cannot follow, leaves the parse as it is," | shown | memoizer.js 229-240, 25-69, 114-119, 162-170 |
| 1, last part | "and its `alloc` gives the parse the fresh empty object it is handed." | shown | memoizer.js 194-203; core/schemas.js 1114-1119 |
| 2 | "The schema holds no cycle and no edge the walk cannot follow" | condition, what the call is handed |  |
| 3 | "Each value of the shape is a zod schema (its `_zod.traits` holds `$ZodType`)." | condition, what the call is handed; the lines' own test of it is core/schemas.js 929-950 |  |
| 4 | "The shape, the object the schema's definition holds, holds at the schema's first parse and at the call" | condition, the process |  |
| 5 | "The shape's keys are strings, none of them an array index" | condition, what the call is handed |  |
| 6 | "The catchall is one of three kinds by the cited tests:" | condition, what the call is handed; it leaves no call out |  |
| 6, its brackets | "undefined (what `z.object` and `strip()` give)," | shown, what each maker gives as the catchall | classic/schemas.js 859-874, 900-925, 778-780, 786-788; api.js 459-470 |
| 7 | "The input is not an object, or is a plain object, its prototype the engine's `Object.prototype`," | condition, what the call is handed |  |
| 8, first half | "The run of a declared schema is the call of that schema's `_zod.run` that the generated fast pass writes for its key," | definition, the call the fast pass writes is core/schemas.js 1097-1097 |  |
| 8, second half | "the run of the catchall is the call of the catchall schema's `_zod.run` in `handleCatchall`," | definition, the call is core/schemas.js 979-979 |  |
| 9, first half | "What each run returns or throws is taken as given;" | treatment |  |
| 9, second half | "each run answers synchronously." | condition, what an answer is |  |
| 10 | "The catchall's run gives one value one answer at each undeclared key that holds it." | condition |  |
| 11 | "Clause 1 comes first; clauses 2 to 5 stand in the order the shape phase runs them," | treatment |  |
| 12 | "Each clause speaks only of a call that no earlier clause has ended." | treatment |  |
| 13 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## Parameters

- `Params.field k v`: the run of the schema declared at key `k` on the value `v` (the input's value at `k`, or
  undefined), written by `parseStr` at `v4/core/schemas.js` 1097 and emitted for each key at 1129. Asked once for each declared key other than `__proto__`, in the
  shape's order, and not after a run threw. Its answer: `Ans.raised`, or `Ans.result n v'` (n issues, value v').
- `Params.catchall v`: the run of the catchall's schema on an undeclared key's value, the call of
  `_catchall.run` in `handleCatchall`, `v4/core/schemas.js` 979.
  Asked only under `Mode.other`, once for each entry whose key is neither declared nor `__proto__`, in the input's
  order, and not after any run threw.

Four theorems take a hypothesis on the parameters, each written in the theorem's own statement:
`shapeAsked_sound`, `catchAsked_sound` and `parseObjectAsked_sound` take `Agrees Q P` (`P` gives each answer
`Q` gives), and `parseObjectRun_sound` takes `Covers field catchall P` (`P` gives each row's answer). Each
parameter has its Not established item below.

## The model

- The Prop, `ParsesObject P shape mode input o`, is an inductive relation with one constructor per exit: the
  input not an object (clause 1); a declared key's run threw (clause 2); no catchall, splitting into `parsed` and
  `failed` (clauses 6 and 12); the catchall's run threw (clause 10); the catchall phase ended, splitting into
  `parsed` and `failed` (clauses 11 and 12). The two loops are the inductive relations `ShapeRun` (over the
  shape's keys: `done`, `proto`, `raisedPresent`, `raisedAbsent`, `present`, `absent`) and `CatchRun` (over the
  input's entries: `done`, `declared`, `protoNever`, `protoSkip`, `never`, `raised`, `run`), each constructor's
  doc comment naming its clause. The doc comment of `CatchRun` names clauses 7 to 10; its constructor `done`,
  which ends the loop, names clause 11. In the Prop a key is present where `entries.find?` finds a first entry
  with the key, and the run is given that entry's value; a key is absent where it is not in
  `entries.map Prod.fst`. The file's lemma `lookup_none_iff`, with `lookup_eq_find`, ties the two tests together.
- `ParsesObject` takes the input as an index, after the colon of its type, and not as a named binder. The nine
  theorems `parseObject_iff`, `parseObjectAsked_sound`, `parseObjectAsked_total`, `parseObjectRun_sound`,
  `parsed_declared_present`, `parsed_keys`, `proto_never_out`, `strict_unknown_not_parsed` and
  `strip_ignores_unknown` write out the binders a `variable` line would give, with the same hypotheses and
  conclusions.
- The program, `parseObject`, follows the cited control flow: the object test, then `shapePhase` over the shape
  in its order (skip `protoKey`; run on `input[k]`, here `valueOf (lookup input k)`; push the run's issues; the
  test `k in input`, here `(lookup input k).isSome`; the issue for a missing key; the copy of a present key), then
  the return where the mode is `strip`, or `catchPhase` over the entries (skip a declared key; the undeclared
  `protoKey`; the strict list; the catchall's run and copy), then the issue for the unrecognized keys and
  `finish`, the split by whether the issues are empty.
- The entry point `parseObjectRun` reaches, through other declarations of the file and in the file's order, the
  types `Val`, `Mode`, `Input`, `Ans`, `Issue`, `Outcome` and `Asks` and the definitions `protoKey`, `lookup`,
  `valueOf`, `pushIssues`, `shapeIssues`, `shapeOut`, `finish`, `withUnrecognized`, `shapeAsked`, `catchAsked`,
  `parseObjectAsked` and `ask`. Of these, `lookup`, `shapeAsked`, `catchAsked` and `ask` each call themselves on
  the tail of the list they match, `pushIssues` calls itself on the natural one below the one it matches, and no
  other calls itself. Of the program's own loops, `shapePhase` and `catchPhase` each call themselves on the tail of
  the list they match. The file holds no `partial`, no `termination_by`, no `decreasing_by` and no `let rec`.
- A write to the output appends one entry and never looks for the key already there, in both the Prop and the
  program: a list with a repeated key gives a repeated output key, and `parsed_keys` has no hypothesis that the
  keys differ, so it holds of such a list too.
- `parseObjectAsked` is the program over `Asks`: the same reads in the same order, `none` as soon as an answer it
  reads is absent. `parseObjectRun` is it over two tables read by `ask` (first row whose key equals the question;
  no row, no answer; no default).

### The entry point's arguments

The entry point takes keys and strings as `List Nat` (UTF-16 code units), the catchall's kind as `Mode`, the
input as `Input` and each table's answers as `Ans`. It decodes nothing. `Mode`, `Input`, `Val` and `Ans` are the
file's own small inductive kinds; each derives `Repr` and `DecidableEq`.

A call maps to the arguments as follows. `shape` is `Object.keys` of the schema's shape, each key by its code
units; `mode` is `Mode.strip` where `def.catchall` is undefined, `Mode.strict` where its `def.type` is `never` and
`Mode.other` otherwise; `input` is `Input.notObject` where the object test of clause 1 fails and otherwise
`Input.obj` of the input's own keys in the order `Object.keys` gives them, each with its value (a string by its
code units, undefined as `Val.undef`); each row of `field` is a recorded run of a declared key's schema, keyed by
that key and the value it was given; each row of `catchall` is a recorded run of the catchall's schema, keyed by
the value it was given.

### The library's outcome, mapped to `Outcome`

- A thrown exception that leaves `safeParse` is `Outcome.raised`: the very exception object a recorded run threw.
- A result with `success` true is `Outcome.parsed out`, `out` being the data's own keys in the order
  `Object.keys` gives them, each with its value, a string by its code units and undefined as `Val.undef`.
- A result with `success` false is `Outcome.failed issues`, `issues` being the error's issues in their order, each
  read by its code and path: `invalid_type` expected `object` with an empty path is `Issue.notObject`;
  `invalid_type` expected `nonoptional` with the path of one key that the recorded run at that key did not return
  is `Issue.nonoptional`; `unrecognized_keys` with an empty path is `Issue.unrecognized` of its keys in order; an
  issue whose path begins with a key and whose code and rest of path are those of the i-th issue (from 0) the
  recorded run at that key returned (a declared key's run or the catchall's), as the recorder copied them when the
  run returned, is `Issue.field` of that key and i. The message is not compared. No constructor is chosen from the
  recorded tables alone.

## The domain

`Assure.ZodObjectKeys.inDomain shape mode input` holds where the shape's keys are
distinct, at most 16, none a name `Object.prototype` holds other than `__proto__`; the input, where it is an
object, with distinct keys and at most 32 of them; every key at most 64 code units and not a run of one or more
decimal digits; every code unit below 65536; a string value at most 256 code units. The domain takes the mode and
does not read it, and excludes no value of it. The join carries no hypothesis on the input, and no theorem's
statement names `inDomain`. Each conjunct has its Not established item below.

## Theorems

Each is in the namespace `Assure.ZodObjectKeys`, closed with no open goal. Axioms: at most `propext`,
`Classical.choice` and `Quot.sound`.

```lean
theorem parseObject_iff (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input) (o : Outcome) :
    parseObject P shape mode input = o ↔ ParsesObject P shape mode input o
```

```lean
theorem parseObjectAsked_sound (P : Params) (Q : Asks) (shape : List (List Nat)) (mode : Mode) (input : Input)
    (o : Outcome) (h : parseObjectAsked Q shape mode input = some o)
    (hA : Agrees Q P) : parseObject P shape mode input = o
```

```lean
theorem parseObjectAsked_total (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input) :
    parseObjectAsked P.asks shape mode input = some (parseObject P shape mode input)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem parseObjectRun_sound (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input)
    (field : List ((List Nat × Val) × Ans)) (catchall : List (Val × Ans)) (o : Outcome)
    (h : parseObjectRun shape mode input field catchall = some o) (hC : Covers field catchall P) :
    parseObject P shape mode input = o
```

```lean
theorem parsed_declared_present (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out)
    (k : List Nat) (hk : k ∈ shape) (hp : k ≠ protoKey) : k ∈ entries.map Prod.fst
```

```lean
theorem parsed_keys (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out) :
    out.map Prod.fst =
      shape.filter (fun k => decide (k ≠ protoKey) && decide (k ∈ entries.map Prod.fst)) ++
      (if mode = Mode.other then
         (entries.map Prod.fst).filter (fun k => decide (k ∉ shape) && decide (k ≠ protoKey))
       else [])
```

```lean
theorem proto_never_out (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out) :
    protoKey ∉ out.map Prod.fst
```

```lean
theorem strict_unknown_not_parsed (P : Params) (shape : List (List Nat))
    (entries : List (List Nat × Val)) (k : List Nat) (v : Val)
    (hm : (k, v) ∈ entries) (hk : k ∉ shape) (out : List (List Nat × Val)) :
    parseObject P shape Mode.strict (Input.obj entries) ≠ Outcome.parsed out
```

```lean
theorem strip_ignores_unknown (P : Params) (shape : List (List Nat)) (entries : List (List Nat × Val)) :
    parseObject P shape Mode.strip (Input.obj entries) =
      parseObject P shape Mode.strip (Input.obj (entries.filter (fun e => decide (e.1 ∈ shape))))
```

`parseObject_iff` is the join, with no hypothesis on any argument. `ask_mem` is the helper for
`parseObjectRun_sound`. Lemmas the named theorems use, not among the names: `shapePhase_iff` and `catchPhase_iff` (each loop of the program computes its loop relation),
`shapeAsked_sound`, `shapeAsked_total`, `catchAsked_sound`, `catchAsked_total`, `shape_empty_present`,
`shape_keys`, `catch_prefix`, `catch_keys_other`, `catch_keys_strict`, `parsed_cases`, `shape_reads_declared`.

Open goals: none.

Proof lines that close a side fact about literals by `rfl` or `simp`, 28 in all: `rfl` on a closed term at lines
483 and 487 (`catchPhase_run`: `protoKey` equals itself), 583, 585, 610 and 612 (`parseObject_iff`: the empty
list equals itself), 832 (`shape_empty_present`: `true` equals itself), 973 (`finish_parsed`) and 979
(`withUnrecognized_nil`) (the empty list equals itself), and 1049, 1050 and 1051 (`parsed_keys`: a constructor of
`Mode` equals itself); `simp` closing a hypothesis that equates two different constructors at 388
(`lookup_some`), 772 (`ask_mem`), 837 (`shape_empty_present`), 974 (`finish_parsed`) and 980
(`withUnrecognized_nil`); and `simp` with `Bool.false_eq_true` (`false` is not `true`) at 672, 673, 679 and 680
(`catchAsked_sound`), 706 and 711 (`catchAsked_total`), 841 (`shape_empty_present`), 897 and 903
(`catch_prefix`), and 930 and 933 (`catch_keys_other`). Of these theorems only `parseObject_iff` is named in the
theorems block of CITATION.json. No proof line is closed by `decide`.

## Constants and tools

The code units of `protoKey` (`__proto__`) and of the eleven inherited names in `inDomain` are those the
standard library of CPython 3.14.8 (`python3.14 -VV`: `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC
13.3.0]`) gives when each name is encoded as UTF-16 little-endian and read two bytes at a time. The file holds no
table taken from a data file. The node has no `example`.

## Limits

- Not established: the run of a declared field's schema: what a string schema, a number schema, a transform, a coercing schema or any other schema returns for a value, and with how many issues (the parameter `field`, asked where `parseStr` at `v4/core/schemas.js` 1097 writes the run and 1129 emits it). Work that would establish it: a node for each schema kind's run, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: the run of the catchall's schema: for `loose()`, `passthrough()` and `z.looseObject` the catchall is `z.unknown()`, whose parse returns its payload unchanged with no issue (`v4/core/schemas.js` 764-767), and for `catchall(schema)` it is that schema's run (the parameter `catchall`, asked at the call of `_catchall.run` in `handleCatchall`, `v4/core/schemas.js` 979). Work that would establish it: a node for `z.unknown()`'s run, which closes the parameter for the third kind's default, and one for each other catchall schema.
- Not established: a run whose answer is the same in every case of a class: under `loose()` the catchall returns the value it is given with no issue in every case, so those cases do not show that the outcome depends on that answer; the classes with `catchall(schema)` give it issues and other values. Work that would establish it: none beyond those classes.
- Not established: a run that answers with a pending result: under the synchronous context of clause 0 the library's own transform throws `$ZodAsyncError` in place of returning one (`v4/core/schemas.js` 2090-2092), which the model takes as the answer `raised`; a run that returned one all the same would have the fast pass read the length of an `issues` field the pending result does not have, and `safeParse` raises `$ZodAsyncError` when the parse itself returns one (`v4/core/parse.js` 44-46); the parameters' answers hold no pending result, and the model has no outcome for it. Work that would establish it: an answer kind and an outcome for it, and cases.
- Not established: a field that is optional-in or optional-out (`optional()`, `default()`, `prefault()`, `catch()`, `nullish()` and others): the fast pass's other two branches (1130-1145 and 1170-1185) and their rules for an absent key are not stated; the model's shape is a list of keys and cannot hold a field's kind. Work that would establish it: a field kind in the shape and the clauses of the two branches.
- Not established: the interpreted parse, which the fast pass replaces in scope (1044-1084, with `handlePropertyResult` at 893-926 for the shape phase): it is reached under a `jitless` configuration, under an engine that refuses `new Function` or whose `navigator.userAgent` holds `Cloudflare` (`v4/core/util.js` 224-226), in an asynchronous parse and on a context carrying `jitless`; the statement is of the fast pass, and the two are neither run against each other nor proved to agree on the clauses of this scope. Work that would establish it: a second case set run under `z.config({ jitless: true })`, and a node for the interpreted parse.
- Not established: `abortEarly` and any second argument of `safeParse`: the fast pass returns early on an aborting issue when the context asks (1107-1110 and 1158-1161), and the catchall phase stops (961-965); neither is in scope. Work that would establish it: an argument kind for the context and cases.
- Not established: the other ways in: `parse`, which throws the error in place of a failure, `parseAsync`, `safeParseAsync`, `spa`, `decode` and `encode`. Work that would establish it: a node for each, composed with this one.
- Not established: a value that is neither undefined nor a string (a number, a boolean, null, a bigint, a symbol, an object, an array, a function): the model never reads a value but to hand it to a run and to copy the run's answer, and its type of values, which the input's values and a run's answer share, holds undefined and strings alone, so the model holds no run's answer of another kind of value (a coercing schema's number) either. Work that would establish it: a value kind for each, in the input and in the answers, and cases.
- Not established: an input object of another kind than the statement's plain object: a class instance, a `Date`, a `Map`, an object with an enumerable inherited property, a non-enumerable own property, an accessor, a symbol key or a prototype that is not `Object.prototype`, or a `Proxy`: `for...in` and the `in` operator read inherited and non-enumerable properties, and an accessor runs code; the model's input type holds the own keys and values alone. Work that would establish it: input kinds and cases for each.
- Not established: a symbol key in the shape: `normalizeDef` adds the shape's own symbols after its string keys (931-934) and the fast pass reads each by its index (1123); the model's keys are strings. Work that would establish it: a key kind for a symbol, and cases.
- Not established: a run that changes the input or the shape: the fast pass tests whether the key is in the input after the key's run (1129 and 1148), and `for...in` passes over a key deleted before it is met; the model reads the input as it was given. Work that would establish it: a scope clause and cases with a run that writes to its input.
- Not established: a check on the object schema itself (`refine`, `superRefine`, `check`) and the memoizer on a schema in which its walk finds a cycle or an edge it cannot follow, an accessor in a shape or a lazy schema not yet resolved (`v4/core/memoizer.js` 229-300): the wrapper then stays in place, keeps a record of each input it has visited under the call's context and answers a second visit from it; the statement speaks of an object schema with no check in which the walk finds neither. Work that would establish it: a node for the checks' run after the parse, clauses for the wrapper that stays, and cases with a recursive schema, a shape holding an accessor and a lazy field.
- Not established: a shape holding a value that is not a zod schema: the first parse throws an `Error` before the object test, whatever the input (`v4/core/schemas.js` 935-939 and 1200); the model's shape is a list of keys and has no outcome for it. Work that would establish it: a kind for the shape's values, an outcome and cases.
- Not established: another configuration and another maker: a memoizer other than the default one or none (the object schema of the package's `mini` entry calls no installer and runs the interpreted parse alone, `v4/mini/schemas.js` 445-449), a post-processor (the one `compile.js` installs puts another function in the place of the schema's `_zod.run`, `compile.js` 15-52 and `v4/core/core.js` 105-108), and an object schema made by `extend`, `safeExtend`, `merge`, `pick`, `omit`, `partial`, `exactPartial` or `required` (`v4/classic/schemas.js` 875-898) or with a second argument to `z.object`: the statement holds no clause for any of them. Work that would establish it: a scope clause and cases for each.
- Not established: the issues' content: the message, the `input` and `inst` fields and the finalized form `safeParse` builds on the first read of `error`; the model carries each issue's code, its key and, for an issue a run returned, its index among that run's issues. Work that would establish it: the issue's fields as data, and a model of `finalizeIssue`.
- Not established: the engine's own rules, which the clauses lean on and no cited line carries: that `Object.keys` and `for...in` give a plain object's own string keys that are not array indices in the order they were made, that `in` finds an own key, that a fresh object's keys enumerate in the order they were written, and that `util.esc`, which is `JSON.stringify` (`v4/core/util.js` 203-205), writes a key into the generated source as a literal of the same string. Work that would establish it: a cited reading of the ECMAScript specification for these operations, or the run repeated on each engine release named.
- Not established: that the run observes each declared field's run and the catchall's run by putting a recorder in the place of each schema instance's `_zod.run` after construction, which changes nothing only if the generated fast pass and `handleCatchall` read `_zod.run` at each call, as lines 1097 and 979 do. Work that would establish it: recording from the engine's own call events, an inspector session.
- Not established: the exits read from the call records: what `safeParse` returns does not alone tell an issue a run returned from the parse's own issue for a missing key, the i-th issue of a run from another, or a run's exception from any other exception, so the run reads these from the recorders' records, and agreement on those exits is agreement with that reading of the library's inside at 4.6.7. Work that would establish it: recording from the engine's own call events, an inspector session, or a node for each field schema's run, which gives its issues and its exception as data.
- Not established: the order of two issues of one run that are alike in code and path: the map reads an issue's index from its code and the rest of its path, which do not tell two such issues apart, so a case whose run returns them is not counted and clause 3's order is shown only between issues that differ. Work that would establish it: the issue's other fields as data in a run's answer, and cases.
- Not established: the output of a call that fails: the failure `safeParse` returns carries the error and no data (`v4/core/parse.js` 51-71), so what it returns on a call where an issue was pushed does not show what clauses 4, 5, 6 and 10 say is written to the output, or left out of it: that an absent key is not written, that a present key is written whatever issues its run returned, and that the catchall's value is written beside its issues; the model's `failed` outcome carries the issues alone. Work that would establish it: a recorder on the object schema's own `_zod.run`, whose returned payload holds the output beside the issues, with the sentence and the item that a recorder on a stated function needs, and cases.
- Not established: an answer whose count of issues is very large: the model's count is a natural with no bound, the program builds that many issues, and no conjunct of the domain bounds it. Work that would establish it: a bound in the domain, or in the reader of a run's tables.
- Not established: a shape with a repeated key: an object's keys are distinct, so no schema holds one; the Lean list can, and the theorems hold of it. Work that would establish it: none for a schema `z.object` makes.
- Not established: a shape of more than 16 keys: the theorems hold of every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with larger shapes.
- Not established: a declared key that names one of the eleven properties other than `__proto__` that `Object.prototype` holds on the run's engine (`constructor`, `__defineGetter__`, `__defineSetter__`, `hasOwnProperty`, `__lookupGetter__`, `__lookupSetter__`, `isPrototypeOf`, `propertyIsEnumerable`, `toString`, `valueOf`, `toLocaleString`): the fast pass's `in` test (1148) finds the inherited property, so for every plain object that lacks the key as its own the key counts as present and the run is given the inherited function, which the model's input does not hold; the list is the engine's. Work that would establish it: the inherited names as an input of the model, and cases with such keys, the run recording `Object.getOwnPropertyNames(Object.prototype)` once and comparing it with these names.
- Not established: an input object with a repeated key: an object's keys are distinct, so no input holds one; the Lean list can, and the program and the Prop read the first entry. Work that would establish it: none for an object input.
- Not established: an input of more than 32 keys: the theorems hold of every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with larger inputs.
- Not established: a key of more than 64 code units, in the shape or in the input: the theorems hold of every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer keys.
- Not established: a key that is a run of one or more decimal digits, in the shape or in the input: a key that is an array index is given by `Object.keys` and `for...in`, and written to the output, before the other keys and in ascending numeric order, so the order of the lists is not the order the keys were made; the conjunct refuses every run of digits, which is wider than the array indices (a run with a leading zero, or one of 2 to the 32 less 1 and above, is ordered as any other key), so it leaves out some keys the model states rightly. Work that would establish it: the engine's order of array-index keys as a clause, and cases.
- Not established: a code unit of 65536 or above: no JavaScript string holds one. Work that would establish it: none.
- Not established: a string value of more than 256 code units: the theorems hold of every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer values.
- Not established: a schema on which `safeParse` does not resolve to the release's own method as the release's lines made it (a function assigned under that name on the schema or on an object it inherits from, the method deleted, or changed in place): clause 0 leaves it out. Work that would establish it: a scope clause and a statement for each.
- Not established: a shape object changed after the schema was made, a key added to it, taken from it or given another schema: the list of keys and the generated pass are made once, at the schema's first parse, and kept (`v4/core/schemas.js` 1090, 1114-1119, 1200 and 1213-1214, with `v4/core/util.js` 33-46), and the pass reads each kept key's schema from the shape afresh at each call (1097); clause 0 takes the shape as it was when the schema was made. Work that would establish it: a scope clause for a changed shape, with a statement of what each of those lines then reads, and cases.
- Not established: a catchall whose run gives one value two answers at two undeclared keys: clause 0 leaves it out, the model's parameter being one function of the value alone, which the entry point reads from one table. Work that would establish it: a parameter keyed by the key and the value, or a scope clause and cases.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
