# M-PYDANTIC-MODEL-VALIDATE: the test before the validator in pydantic's `BaseModel.model_validate`

File: `grammar/PydanticModelValidate.lean` (module `grammar.PydanticModelValidate`, namespace
`Assure.PydanticModelValidate`, no imports: core only). Library and release: `CITATION.json` (PyPI `pydantic`
2.14.1, its sdist; every cited file is a member under `pydantic-2.14.1/`). Proposed row: `ROWS.json`.

Surface: when `BaseModel.model_validate` (`pydantic/main.py`) refuses its call itself and what it does otherwise:
the one test of its two keywords, `by_alias` by identity against the False object and `by_name` by identity
against the True object, the refusal that test ends in, and the hand-over of the call, with every argument
unchanged, to the class's validator, whose answer it passes on. The validator is the node's one parameter. This is
a first node below the entry, not the entry's node: the lax-mode coercions per type, strict mode and the
extra-fields policy are decided inside the validator, in the `pydantic-core` distribution, which is not among this
node's inputs, and they stay not established.

## The statement

Each clause cites `pydantic/main.py` or `pydantic/errors.py` of the 2.14.1 sdist; the sha256 of each file is in
`CITATION.json`. Line ranges are 1-based and inclusive.

0. The statement speaks of a call `M.model_validate(obj, strict=..., extra=..., from_attributes=..., context=..., by_alias=..., by_name=...)` made on a class `M` that a class statement made as a subclass of `BaseModel`, for which the attribute `model_validate` is the one `BaseModel` defines (neither `M`, nor a class before `BaseModel` in its method resolution order, nor its metaclass defines one) and whose `__pydantic_validator__` is the one the class's own construction left, in the module as imported. Each argument is any object, each keyword left out is None, and only `by_alias` and `by_name` are read, `by_alias` by identity against the False object and `by_name`, only where `by_alias` is the False object, by identity against the True object; the other five are passed on and never looked at. Before that test the body, after its docstring, does one thing: it binds the local name `__tracebackhide__` to the True object, and nothing in the function reads that name. What the validator's `validate_python` does with the call is taken as given: it returns an object or raises an exception. `PydanticUserError` is the module's name for a class that is a subclass of `PydanticErrorMixin` and of `RuntimeError` and adds nothing of its own, and whose constructor, the mixin's, stores the message and the code it is given as the attributes `message` and `code`. Clauses 1 to 4 stand in the order the call runs them, and each of clauses 2 to 4 speaks only of a call that clause 1 has not ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (pydantic/main.py 54-54; pydantic/main.py 746-757; pydantic/main.py 758-780; pydantic/main.py 782-782; pydantic/errors.py 82-92; pydantic/errors.py 101-102.)

1. When `by_alias` is the False object and `by_name` is not the True object, `PydanticUserError` is raised with the message 'At least one of `by_alias` or `by_name` must be set to True.' and the code 'validate-by-alias-and-name-false', and the validator is not called. (pydantic/main.py 784-788.)

2. Otherwise `__pydantic_validator__` is read from the class, then `validate_python` is read from the object that read gave, and, where neither read raises, what the second read gave is called once, with `obj` as its one positional argument and `strict`, `extra`, `from_attributes`, `context`, `by_alias` and `by_name` passed unchanged under their own names. (pydantic/main.py 784-784; pydantic/main.py 790-798.)

3. When that call returns, `model_validate` returns the very object it returned. (pydantic/main.py 790-798.)

4. When either read of clause 2 or that call raises, that exception leaves `model_validate` unchanged. (pydantic/main.py 790-798.)

### Where the statement differs from the draft it was written from

- Clause 0: the draft said that before the test the body does one thing, the binding of `__tracebackhide__`. The
  body's first statement is the method's docstring (`pydantic/main.py` 758-780), a constant expression that does
  nothing at call time; the clause now reads "after its docstring" and cites 758-780 beside 746-757 and 782.
- Clause 0: the draft named the class of `PydanticUserError` by its file and lines inside the sentence; the
  clause's text holds no file name or line, so it now describes the class (a subclass of `PydanticErrorMixin` and of
  `RuntimeError` that adds nothing of its own, whose constructor, the mixin's, stores the message and the code as
  `message` and `code`) and the file and lines are its citations (`pydantic/errors.py` 82-92 and 101-102).
- Clause 1: "the message written at line 786" and "the code written at line 787" are replaced by the two literals
  as those lines give them, quotes included: ``'At least one of `by_alias` or `by_name` must be set to True.'`` and
  `'validate-by-alias-and-name-false'`. `pydantic/errors.py` line 78 lists that code among the declared codes; it
  is cited by no clause, since no clause speaks of the declared list.
- No other change of words, and one of punctuation: in clause 0 a semicolon of the draft is a full stop here, and
  the word after it takes a capital. Every other sentence of the draft was checked against the cited bytes and
  holds (the signature at 747-757 has `obj` and six keyword-only arguments each defaulting to None; the test at 784 is
  `by_alias is False and by_name is not True`; the raise at 785-788; the return of the validator's call at 790-798,
  after which the method ends).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from pydantic/main.py 54-54, 746-800 and pydantic/errors.py 82-108 of the pinned 2.14.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `M.model_validate(obj, strict=..., extra=..., from_attributes=..., context=..., by_alias=..., by_name=...)` made on a class `M`" | condition, explicit, its process conditions included | main.py 746-757 name the method |
| 2, first part | "Each argument is any object, each keyword left out is None," | condition, what the call is handed; it leaves no call out; that a keyword left out is None is shown by main.py 746-757 |  |
| 2, second part | "and only `by_alias` and `by_name` are read, `by_alias` by identity against the False object" | shown | main.py 784-788, 790-798 |
| 3 | "Before that test the body, after its docstring, does one thing:" | shown, that nothing in the function reads the name is by a read of every line of the function | main.py 758-780, 782-782 |
| 4 | "What the validator's `validate_python` does with the call is taken as given:" | treatment, that it returns an object or raises leaves no answer out |  |
| 5 | "`PydanticUserError` is the module's name for a class that is a subclass of `PydanticErrorMixin` and of `RuntimeError` and adds nothing of its own," | shown | main.py 54-54; errors.py 82-92, 101-102 |
| 6 | "Clauses 1 to 4 stand in the order the call runs them," | treatment |  |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types. `Arg` (an argument by identity: `Arg.none`, `Arg.true`, `Arg.false`, `Arg.other label`), `Call` (the
  call's seven arguments, `obj` by a `Nat` label; it is also the one question asked of the validator), `Answer`
  (`returned v` or `raised e`, by the run's labels), `Outcome` (`userError`, `returned v`, `validatorRaised e`).
  `Params` and `Asks` hold the parameter as a total function and as an `Option`-valued one; they derive nothing.
- The Prop, `Validates P c : Outcome → Prop`, is an inductive with one constructor per exit of the call, written
  from the clauses: `refused` (clause 1: `c.byAlias = Arg.false` and `c.byName ≠ Arg.true`), `returned` (clauses 2
  and 3: the test failed, written `c.byAlias = Arg.false → c.byName = Arg.true`, and `P.validator c = Answer.returned
  v`), `raised` (clauses 2 and 4: the test failed and `P.validator c = Answer.raised e`). Clause 4's one exit covers
  a raise from either read of clause 2 and from the call, which the parameter's one answer carries together.
- The program, `modelValidate`, follows lines 784-798 in order: the test (`refuses`, written as a match on the two
  keywords as the source's `and` reads them: `by_alias` first, `by_name` only where `by_alias` is False), then one
  read of `P.validator c` on the call itself, unchanged, whose answer `passOn` turns into the outcome.
- `modelValidateAsked` is the same control flow over `Asks`: where the test refuses it returns
  `some Outcome.userError` and reads no parameter; otherwise it reads `Q.validator c` once and returns `none` where
  that is `none`.
- The entry point is `modelValidateRun obj strict extra fromAttributes context byAlias byName validator`, with the
  validator's table a `List (Call × Answer)` read by `ask` (the first row whose key equals the question; no row,
  `none`; no default). It differs from the shared list of plain data: it takes the label of `obj` as a `Nat`, each
  keyword in the model's own `Arg`, and the table's rows as pairs of the model's `Call` and `Answer`, and it decodes
  nothing; that is the signature given for this model. Every definition the entry point reaches (`ask`,
  `modelValidateAsked`, `refuses`, `passOn`) is by structural recursion or by no recursion.
- `inDomain` is `true` on every input: the surface reads no argument but `by_alias`, against the False object, and
  `by_name`, against the True object, so there is no size or value bound; every input left out is one the input
  type cannot express, each with its item below. The join carries no hypothesis on the input.
- Helpers in the file, not among the acceptance names: `refuses`, `passOn`, `refuses_iff`, `ask_mem`.
- Axioms: every theorem depends on `propext` only (read with `#print axioms` in a scratch file outside the tree).

### The map from the library's observed outcome to a constructor

By exact class and by identity, never by subclass:

- `Outcome.userError`: an exception of exactly the class `PydanticUserError` whose `message` is
  ``At least one of `by_alias` or `by_name` must be set to True.`` (the literal of `pydantic/main.py` line 786) and
  whose `code` is `validate-by-alias-and-name-false` (the literal of line 787), raised where the recorder saw no call.
- `Outcome.returned v`: a returned object that is the very object the recorder saw the validator return, labelled v.
- `Outcome.validatorRaised e`: a raised exception that is the very object the recorder saw the validator raise,
  labelled e, whatever its class, the class of clause 1 included.

### The map from a call to the entry point's arguments

`obj` is its label (a `Nat`), whatever the object is, None, True and False included. A keyword left out or given as
None is `Arg.none`; the True object and the False object are `Arg.true` and `Arg.false`, by identity, so 1 and 0
are not they; any other object is `Arg.other` with its label. A row of the validator's table is the recorded call's
seven arguments mapped the same way, with its answer.

### Constants and tools

The model holds no constant computed from data and no example; the two literals quoted above are copied from the
cited bytes and were checked against lines 786 and 787 by a short program on CPython 3.14.8's standard library
(`Python 3.14.8`), which also computed each cited file's sha256 (`hashlib`). `sha256sum (GNU coreutils) 9.4`
checked the inputs. No table was transcribed by hand.

## Theorems

Each in namespace `Assure.PydanticModelValidate`, with `variable (P : Params) (Q : Asks) (c : Call)`. All closed;
none is left as an open goal. `modelValidateAsked_sound`, `modelValidateAsked_total` and `modelValidateRun_sound`
closed.

```lean
theorem refuses_iff (a n : Arg) : refuses a n = Bool.true ↔ a = Arg.false ∧ n ≠ Arg.true
```

```lean
theorem modelValidate_iff (o : Outcome) : modelValidate P c = o ↔ Validates P c o
```

```lean
theorem modelValidateAsked_sound (o : Outcome) (h : modelValidateAsked Q c = some o)
    (hA : Agrees Q P) : modelValidate P c = o
```

```lean
theorem modelValidateAsked_total :
    modelValidateAsked P.asks c = some (modelValidate P c)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem modelValidateRun_sound (obj : Nat) (strict extra fromAttributes context byAlias byName : Arg)
    (validator : List (Call × Answer)) (o : Outcome)
    (h : modelValidateRun obj strict extra fromAttributes context byAlias byName validator = some o)
    (hC : Covers validator P) :
    modelValidate P ⟨obj, strict, extra, fromAttributes, context, byAlias, byName⟩ = o
```

```lean
theorem userError_iff :
    modelValidate P c = Outcome.userError ↔ c.byAlias = Arg.false ∧ c.byName ≠ Arg.true
```

```lean
theorem returned_iff (v : Nat) :
    modelValidate P c = Outcome.returned v ↔
    (c.byAlias = Arg.false → c.byName = Arg.true) ∧ P.validator c = Answer.returned v
```

```lean
theorem validatorRaised_iff (e : Nat) :
    modelValidate P c = Outcome.validatorRaised e ↔
    (c.byAlias = Arg.false → c.byName = Arg.true) ∧ P.validator c = Answer.raised e
```

```lean
theorem modelValidateRun_refuses (obj : Nat) (strict extra fromAttributes context byName : Arg)
    (validator : List (Call × Answer)) (hN : byName ≠ Arg.true) :
    modelValidateRun obj strict extra fromAttributes context Arg.false byName validator =
      some Outcome.userError
```

```lean
theorem modelValidateRun_asks (obj : Nat) (strict extra fromAttributes context byAlias byName : Arg)
    (validator : List (Call × Answer)) (h : ¬ (byAlias = Arg.false ∧ byName ≠ Arg.true))
    (hT : ask validator ⟨obj, strict, extra, fromAttributes, context, byAlias, byName⟩ = none) :
    modelValidateRun obj strict extra fromAttributes context byAlias byName validator = none
```

```lean
theorem asks_only_the_call (Q' : Asks) (h : Q.validator c = Q'.validator c) :
    modelValidateAsked Q c = modelValidateAsked Q' c
```

What they say: the join (`modelValidate_iff`) over every parameter, call and outcome; the refusal exactly when
`by_alias` is the False object and `by_name` is not the True object (`userError_iff`); the return of exactly the
object the validator returned and the raise of exactly the exception it raised where that test is false
(`returned_iff`, `validatorRaised_iff`, each proved on the program alone); on the entry point, a refused call has its
outcome on every table, the empty one included, so the refusal asks nothing (`modelValidateRun_refuses`), and a call
that clause 1 does not end has no outcome on a table with no row for it (`modelValidateRun_asks`); and the one
question asked is the call itself (`asks_only_the_call`).

## Open goals

None.

## Not established

- Not established: The validator: what validate_python of the class's __pydantic_validator__ returns or raises for an object, and so every lax-mode coercion, strict mode, the extra-fields policy, from_attributes and context. Its code, below the package's own wrapper where a plugin is installed, is the pydantic-core distribution's, at the one release pyproject.toml line 50 names (pydantic-core==2.50.1), which is not among this node's inputs. The parameter lives at pydantic/main.py lines 221, 63, 56, 257 and 790-798, and pydantic/plugin/_schema_validator.py lines 41-53, 56, 72 and 91; no clause is written from them. Work that would establish it: A node per behaviour over that distribution's pinned source, composed with this one by a theorem that puts its function in this parameter's place.

- Not established: The class's validator itself: that __pydantic_validator__ (pydantic/main.py line 221) is a SchemaValidator or a PluggableSchemaValidator built from the class's fields, or, for a class whose definition is not complete, the stand-in of pydantic/_internal/_mock_val_ser.py (lines 96-105), which, when its validate_python is read, tries a rebuild of the class, gives the rebuilt validator's method where the rebuild succeeds and raises where it does not; the rebuild reads the namespace of a frame it finds by a count of frames, five as the stand-in calls it (lines 171-172 there, the stand-in put on the class at line 183; pydantic/main.py 723-726) and assigns the class's __pydantic_validator__ anew (pydantic/_internal/_model_construction.py lines 611, 632 and 651). The model carries only the answer of the two reads and the call together. Work that would establish it: A node for the class's construction in pydantic/_internal/_model_construction.py, for the stand-in in pydantic/_internal/_mock_val_ser.py and for the wrapper in pydantic/plugin/_schema_validator.py.

- Not established: The content of every argument (a type restriction of the Lean input): the model takes obj by a label for the object's identity, whatever the object is, and each of the six keywords by its kind (None, True, False, or another object by label), and says nothing of what an object holds. Work that would establish it: None for this surface, which reads no more; a node of the validator states the rest.

- Not established: A call of another shape: a keyword the signature does not name, obj left out, or a keyword given by position, each of which the interpreter refuses with TypeError before the body runs; the model has no input for it. Work that would establish it: An input kind for the call's shape with the interpreter's rule for binding arguments stated, and cases.

- Not established: A class for which model_validate is not the one BaseModel defines (the class, a class before BaseModel in its method resolution order or its metaclass defines one), a call made through an instance of the class and not through the class, BaseModel itself, a class not made by a class statement, a __pydantic_validator__ replaced after the class was made (other than by the run's recorder, which has its own item), or a process in which the module's name PydanticUserError was replaced after import: the raise reads that name at every call. Work that would establish it: A scope clause and cases for each.

- Not established: The text of clause 1's exception: the model's outcome carries neither the message nor the code, and the run reads both from the exception's attributes; what the exception's text adds (pydantic/errors.py lines 94-98: a link built from the release) is not stated. Work that would establish it: A field on the outcome for the message and the code, and cases.

- Not established: The cause, the context and the traceback of each exception: clause 1's exception is raised with no cause, and clause 4's leaves as it was raised; the local __tracebackhide__ asks some tools to hide this frame from a traceback, and the model has no field for any of these. Work that would establish it: A field on the outcome and cases.

- Not established: That the run observes the validator by putting a recording object in the place of the class's __pydantic_validator__ after the class was made, no argument of the call carrying it, which changes nothing only if the library reads it where the run replaced it; for a class whose definition is not complete the recorder also adds a frame below the stand-in's rebuild, which counts frames, and the rebuild assigns the class's __pydantic_validator__ anew and so takes the recorder out of its place. Work that would establish it: Recording from the interpreter's own call events.

- Not established: That the run's labels are faithful: one label for one object and one object for one label, within a case, obj having a label whatever it is, so that the None, True or False object has a label where it stands as obj and its kind where it stands as a keyword; a label scheme that gave one object two labels or two objects one label would let the model answer for a call the library did not make. Work that would establish it: A reader program over the case's record that recomputes the labels from the objects' identities, named by sha256.

- Not established: A validator that answered one question two ways within a case, which makes the case void. Work that would establish it: None in a model; the run counts it.

- Not established: TypeAdapter.validate_python (pydantic/type_adapter.py), model_validate_json and model_validate_strings, which make the same test before their own validator calls. Work that would establish it: A node for each.

- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
