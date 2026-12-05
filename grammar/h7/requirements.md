# Requirements: grammar/h7

This folder holds the lexical name-and-value resolution model for a synchronous Python subset: one Lean specification ([H7Lexical.lean](/grammar/H7Lexical.lean)), its Python transcription ([h7_lexical.py](/tools/h7_lexical.py)), and 17 pinned test cases ([PLANTS.json](PLANTS.json), [EXPECTED.json](EXPECTED.json)). Every claim below is tracked in [grammar/h7/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

## Claims Summary (`7` claims)

| Claim ID | Plain-English Requirement |
|---|---|
| `grammar/h7/lexical` | On any admitted module, a `credit` reading means the value used at the single use point was allocated by the designated verifier in every CPython 3.14.8 execution covered by `P-H7-REF-SEMANTICS`. |
| `grammar/h7/resolve-sound` | Whenever the static reader answers `credit`, no run reaches `outside` and every run reaching the use point uses a verifier-allocated identity. |
| `grammar/h7/fresh-identity-distinct` | Two verifier-allocation steps in the same run always produce distinct identities, even for identical arguments. |
| `grammar/h7/rebind-removes-credit` | Rebinding a cell removes prior verifier credit when a subsequent read of that cell reaches the use point. |
| `grammar/h7/namespace-store-unknown` | A computed-key store onto a namespace causes subsequent reads of that namespace to lose credit / read `unknown`. |
| `grammar/h7/compare-never-credits` | An identity allocated by a comparison result (or any non-verifier cause) never receives `credit`. |
| `grammar/h7/class-data-lookup-value` | Attribute reads on a class object respect slot stores and never confuse class data with a same-named function. |

---

The node of the lexical name-and-value model for a synchronous Python subset: one Lean file, which is the model, one tool that transcribes its static reader, and the pinned sources they are run on.

## 1. What this node is

grammar/H7Lexical.lean is one Lean file, namespace `Assure.H7Lexical`, whose only in-tree import is claims/Verdict.lean. It answers one question about one module of a synchronous Python subset: at the module's single use point, is the value used one that a call to a designated verifier allocated. The file has three parts. The neutral layer holds the terms of the subset, the machine state, the labels a step carries and accessors over that data; it states no Python rule. The reference semantics, namespace `Ref`, is a labelled small-step relation (`Step`, and `Steps` for a run) written from CPython 3.14.8's documented scoping and attribute rules: 126 rules over 19 classifiers and a static scope table. The static reader, namespace `Reader`, is the function `resolve`: it explores the states reachable from a program's initial state and answers `credit`, `noCredit` or `unknown`. Six theorems are the six leaf claims of this node: four relate the reader to the reference semantics and two are about the reference semantics alone. The tool tools/h7_lexical.py validates a source against the subset, reads it with a function-for-function transcription of the reader, and prints `credit`, `no_credit`, `unknown` or `refused`. grammar/h7/PLANTS.json holds 17 pinned sources and grammar/h7/EXPECTED.json their expected readings.

In this node the model is the Lean file: its terms, its reference semantics and its reader. The tool is no part of the model.

## 2. The subset

### The whitelist of the predecessor frontend

The subset is the set of Python modules whose AST uses only the 41 tags and satisfies all 13 predicates listed below.

The 41 tags, in the file's order:

Module, FunctionDef, ClassDef, arguments, arg, Return, Assign, Expr, Nonlocal, Pass, Name, Constant, Attribute, Subscript, Lambda, Call, BinOp, Add, Compare, Eq, NotEq, In, NotIn, Lt, LtE, Gt, GtE, Load, Store, List, Tuple, Set, Dict, UnaryOp, Not, USub, BoolOp, And, Or, If, IfExp.

The predicates:

- The source is text that `ast.parse` accepts.
- Await and AsyncFunctionDef refuse anywhere in the tree.
- No Name, def or class name, parameter or Nonlocal name begins with `_h14_`.
- Every node tag is one of the 41.
- No decorator on a def or a class.
- No return annotation and no parameter annotation.
- No def and no Name assignment target directly in a class body has a name that begins and ends with two underscores.
- No bases and no class keywords.
- Fixed positional parameters only: no `*args`, no `**kwargs`, no keyword-only parameter, no default.
- A constant is a str, an int, a float, a bool or None.
- An assignment target is a Name, an Attribute or a Subscript.
- No dict unpacking.
- No keyword argument in a call.

So decorators, inheritance, keyword calls, Import, Global, NamedExpr, Match and the `is` / `is not` comparisons (Is and IsNot are not among the tags) are outside the subset. The tool refuses a source that holds Await or AsyncFunctionDef and reads the whole module unknown when any other predicate fails.

### What the tool reads unknown although that frontend admits it

The tool applies ten predicates, in order, to the whole module before anything interprets it. Predicate 1 compares the sha256 of the source bytes with the pin before any decoding or parse; a mismatch is refused. Predicate 2 is the Await and AsyncFunctionDef refusal. Predicate 10 applies to the native run only: a source that reads a name other than `len`, `id`, `setattr`, `vars`, `use`, the verifier or a name of its own that no builtin has, or that binds a name the native prelude reads, is a setup error. Predicates 3 to 9 are below; each goes further than the whitelist above.

Predicates 1 to 9 are the ones the two premises of section 7 cite. They hold or fail of a source together with the pin and the verifier's name of the run. A source of which all nine hold is an admitted module; the tool admits a source when all nine pass, and run with no mode flag it hands an admitted source, and no other, to `to_program`. For a source that is not admitted, the outcome is that of the first predicate, in the order 1 to 9, that fails: refused for predicates 1 and 2, the third column of its row for the others. In row 5, "the predicates listed above" are the thirteen of the list in the whitelist subsection.

The predicates are read on the parse CPython 3.14.8 gives; the tool run by another interpreter is outside both premises. The parse is `ast.parse` of the bytes decoded as UTF-8, with its default arguments, under an interpreter started with no option and no environment variable that changes what parses (`-X int_max_str_digits` is one such option). Predicate 2 alone also reads the parse of the bytes decoded as another encoding that `tokenize.detect_encoding` reports for them, as they are or with universal line ends, behind a byte order mark or a coding declaration.

| n | the tool requires | when it fails | reason |
|---|---|---|---|
| 3 | The bytes decode as UTF-8, and `tokenize.detect_encoding` reports `utf-8` for them, as they are and with universal line ends: no byte order mark at the start, and no coding declaration but one it reads as utf-8. | unknown | CPython decodes a file by its declared encoding, so under another declaration it runs a different program than the one parsed. |
| 4 | Every field that only a tag outside the whitelist could fill holds its one value (type comments, type parameters, type ignores), and a node the tool does not know is a tag outside the whitelist. | unknown | The model's syntax has no place for these fields, and a `type` statement makes the predecessor frontend stop with an error instead of a refusal. |
| 5 | The predicates listed above hold, and every str constant encodes as UTF-8. | unknown | A str with a lone surrogate has no Lean `String`, so the constant has no term in the model. |
| 6 | No identifier (a Name, an attribute name, a def or class name, a parameter, a Nonlocal name) and no str constant begins with two underscores. The test reads the parsed values, never the source text. | unknown | Such names reach special methods, an object's `__dict__` and `__class__`, and private-name mangling; the model states none of them, and the predecessor frontend refuses them only directly in a class body. |
| 7 | The module is well-scoped. A Return is in a function's block (an `if` is transparent; a class body is no function's block). A Nonlocal is never in the module's block; it names a name that an enclosing function block binds as a local (a parameter, a Name store, a def or class name, not declared nonlocal there; a class body and the module supply no binding); it names no parameter of the block that directly holds it; and it names no name that occurs earlier directly in that block as a Name read or stored or as a def or class name (an occurrence in a nested def, class or lambda body does not count). No two parameters of one parameter list share a name. | unknown | CPython refuses to compile such a module while the parser accepts it, and the scope table gives it no meaning. |
| 8 | The module's last statement is `use(<one positional expression>)`, and its callee is the only Name `use` in the tree; neither `use` nor the verifier's name is bound as a name anywhere in the source (a Name store, a def or class name, a parameter, a Nonlocal name; an attribute of that spelling is no binding); the verifier's name is an identifier as the parser returns it, no hard keyword, and none of `len`, `id`, `setattr`, `vars`, `use`, `object`, `any`, `print`, `_live`. | setup error, exit 2 | The reading is defined at one use point. The model has no name `use`: its use point is `Program.useExpr`, and it is the tool that reserves the name. The verifier is an ambient name of the model. |
| 9 | The module is inside the tool's node budget and nesting budget. | unknown | The budgets bound the term builder. The tool's totality also rests on the reader's fuel and the exploration budget. |

The reading has two bounds of its own: the reader's fuel, and the exploration budget that the tool's transcription counts beside it. The Lean reader has the fuel alone (section 10). The exploration budget is the tool's `EXPLORE_NODES`, which its comments call the node budget of explore; the node budget of row 9 is `NODE_BUDGET`. Exploration grows with the number of tests on a path, and for an admitted module whose exploration runs past either bound the tool prints `unknown` (section 6). They are bounds of the reading and no predicate of admission.

## 3. The five commitments

The commitments answer five shapes that per-shape reading rules credited wrongly: a Nonlocal rebinding inside a closure (Assure #8410 72391d94); a length comparison used as a guard (Assure #8421 e990a854); a store through a computed key (Assure #7870 048a4b9c); two equal-valued verifier results read as one; class data read as a same-named function. The plants hold seven bad shapes, seven controls and three rows that are refused.

**Commitment 1.**

> Environments with module, class-body and function scopes, Nonlocal, and closures as captured cells.

Where the model keeps it. A block is a `Ctx`: its `ScopeKind` (`module`, `function`, or `classBody` with the class namespace and the names the body binds and declares nonlocal) and its `Env`, the chain of function scopes it can see. A function local is a cell in `State.cells`; a module name is an entry of `State.globals`; a class-body name is a slot of the class namespace. The scope table (`Ref.fnLocals`, `Ref.classBinds`, `Ref.classNonlocals`) decides from the statement text which names a block binds. The classifiers `Ref.readName`, `Ref.readChain`, `Ref.readGlobal`, `Ref.chainCell` and `Ref.cellTarget` decide where a name is read and written. The rules are `eNameCell`, `eNameGlobal`, `eNameUnbound` and `eNameOut` for a read; `assignNameModule`, `assignNameFn`, `assignNameClass` and `assignNameClassNl` for a store; `xDef` and `eLambda`, which capture the chain the current block sees; `cFunc`, which opens one new cell per local on every call; `xClass`, whose block never enters the chain. A Nonlocal store is `assignNameFn` or `assignNameClassNl` reaching a cell of an enclosing scope. The reader's copies are `Reader.aFnLocals`, `Reader.aClassBinds`, `Reader.aClassNonlocals` and the classifiers `Reader.aAmbientOf` to `Reader.aCellTarget`.

**Commitment 2.**

> Value identity by allocation (a fresh id per allocation), never by payload value: two equal-valued verify results are two identities, and a copy of a verifier-allocated id survives the rebinding of another cell.

Where the model keeps it. An identity is an `Id`: the value of the allocation counter `State.nextId` when the object was allocated. `State.alloc` appends one heap entry and writes its `Origin` once: `ambient`, `verifier`, or `other` with a `Cause`. A verifier result is the object `Obj.vresult`, which carries no payload. The rule `cVerify` allocates it under the label `verifierAlloc id args`. Every value is a reference, and a step makes one store change (`Effect`), so a store to one cell leaves every other cell, global and slot as it was. The claim grammar/h7/fresh-identity-distinct states the first half. The plant verify_control_2 runs both halves.

**Commitment 3.**

> Attribute namespaces for module, class and instance objects. A computed-key store (setattr with a non-literal key, a vars() subscript store, a dict subscript store onto the namespace) makes every later read from that namespace `unknown`. A class-data lookup returns the bound value, not a same-named function from another scope.

Where the model keeps it. A class is `Obj.cls` and an instance is `Obj.inst`; each names a dictionary object (`Obj.dict`) that is its namespace. The module has no object in the model: its names are `State.globals`, and a reflective route to them (`globals`, `vars` with no argument) leaves the model. Loads go through `Ref.attrCase` and `Ref.subCase` (rules `rAttrInst`, `rAttrInstCls`, `rAttrInstMeth`, `rAttrInstMiss`, `rAttrCls`, `rAttrOut`, `rSub`, `rSubMiss`, `rSubOut`). Stores go through `Ref.nsTarget`, `Ref.subTarget` and `Ref.setattrTarget` (rules `rStoreattr`, `rStoresubLit`, `cSetattrLit`). `vars(i)` returns the instance namespace itself (`Ref.varsTarget`, rule `cVars`), so a subscript store through it is a store into that namespace. A literal-key store carries the label `slotStore ns key v`. A computed-key store is executed by the reference semantics under the label `computedStore ns` (rules `rStoresubComputed` and `cSetattrComputed`). The reader gives up at the computed-key store, before it consults any classifier (`Reader.asuccRetS` at a `storeSubK2` frame whose key is not a literal; `Reader.asuccCall` at `setattr` whose key is not a literal). Giving up is absorbing, so the model is coarser than the commitment: the whole program reads unknown from the store on, whichever namespace a later read consults. The class-data half is the classifier case `clsSlot`, the rule `rAttrCls` and the store rule `assignNameClass`; the claim grammar/h7/class-data-lookup-value states it.

The neutral layer carries one observation of the statement text: whether a key expression is a `str` literal (`Expr.isStrConst`, `keyLitOf`, and the `keyLit` field of `callArgsK`, `storeSubK2` and `Ctl.call`). The commitment defines a computed key by that text, so the bit is data of the term and belongs to neither side.

**Commitment 4.**

> A `credit` relation that holds only for a value whose allocation is a call to the designated strict verifier (a parameter of the model, named per plant, resolved by binding and never by spelling). A call to a function defined in the module is read through its body (its result is the reading of the returned expression at the return point; a recursive call reads unknown). Length compares, identity compares (`id(a) == id(b)`), equality guards and every other call result never credit; a rebinding of the cell before the use point removes credit.

Where the model keeps it. `Reader.leaf` answers `credit` at a use exactly when the allocation origin of the used identity is `verifier`; it reads `State.origin?`, never the object's kind. No rule and no classifier of the reference semantics reads the origin. The verifier is the parameter `V`, a name. `Ref.ambientOf` gives `V` its ambient meaning only after the cells, the class namespace and the module names have been searched, and a call dispatches on the callee object (`RuleCall`; `cVerify` requires the object `verifierFn`), so the verifier is found by binding under any spelling. A module-defined function is read through its body: `cFunc` enters it, `xRet` and `rRetk` evaluate the returned expression, and `mReturn` hands the identity back with no allocation. A recursive call is a call of a function that already has an activation on the continuation; the reader gives up there (`Reader.activeFns`, `Reader.asuccCall`). `len` allocates under the cause `builtin len` (`cLen`), `id` under `builtin id` (`cId`), a comparison under `compare` (`rCmpLast`, `rCmpStop`); none is the origin `verifier`. A guard selects a branch and never changes the origin of the identity that branch uses. A rebinding is a cell write (`assignNameFn`, label `cellWrite`), and a later read sees the cell's content at that moment.

**Commitment 5.**

> Every construct outside the subset is `unknown`, projected onto claims/Verdict.lean's Reading.notEstablished with Gap.representation (Verdict.lean:7-14), never onto holds.

Where the model keeps it. A construct outside the subset has no constructor in the Lean syntax; the tool reads the module unknown before any interpretation (section 2). Inside the syntax, 21 rules lead to the control `outside`, which no rule leaves, and the reader gives up there and at every state its table has no row for (`Reader.asuccR`, `Reader.orGiveUp`, lemma `Reader.asuccR_nil`). A give-up, exhausted fuel, paths that disagree and a program with no explored path to the use all make `Reader.resolve` answer `unknown`. `Reader.toReading` maps `unknown` to `notEstablished`, `Reader.toVerdict` gives it the gap `representation`, and `Reader.unknown_is_not_established` states both.

## 4. The six claims

Each statement is universal: over every verifier name, every program and every run of `Steps` from the program's initial state. The four that mention the reader are also over every fuel. A program is any term of the Lean syntax, well-scoped or not.

- `grammar/h7/lexical` (root; premised on P-H7-SUBSET and P-H7-REF-SEMANTICS, section 7): For a module the tool admits, the model's `credit` reading at the use means that in every CPython 3.14.8 execution of which P-H7-REF-SEMANTICS speaks that reaches the use with no ruleless state of the reference semantics on the way, the value used was allocated by a call to the designated verifier, and every other reading establishes nothing.
  - `grammar/h7/resolve-sound`, theorem `Assure.H7Lexical.resolve_sound`: If the reader answers `credit` for a program, then no run reaches the control `outside`, and every run that reaches the use of an identity contains an earlier step labelled as the verifier allocation of that identity, taken from a state whose control is a call on the verifier object and whose next identity is that identity.
  - `grammar/h7/fresh-identity-distinct`, theorem `Assure.H7Lexical.fresh_identity_distinct`: Two steps of one run that are labelled as verifier allocations carry different identities, whatever their argument lists, equal lists included.
  - `grammar/h7/rebind-removes-credit`, theorem `Assure.H7Lexical.rebind_removes_credit`: If a run writes a cell, later reads an identity from that cell with no write of the cell in between, and ends at the use of the identity read, and no step of the run is a verifier allocation of the identity written, then the identity read is the identity written and the reader answers `noCredit` or `unknown`; and a step that assigns to a name in a function block whose own scope holds the locals of a function body, where that body declares the name nonlocal, the name is no parameter, and the enclosing chain gives the name a cell that the cell store holds, is labelled as a write of that cell and leaves the value in it.
  - `grammar/h7/namespace-store-unknown`, theorem `Assure.H7Lexical.namespace_store_unknown`: If a run contains a step labelled as a computed-key store onto a namespace and a later step that reads from that namespace, or consults it and misses, the reader answers `unknown` for the program.
  - `grammar/h7/compare-never-credits`, theorem `Assure.H7Lexical.compare_never_credits`: If a run reaches the use of an identity that was allocated as a comparison result, or under any other cause that is not a verifier call, the reader does not answer `credit`; every step labelled as a verifier allocation is a call whose callee object is the verifier; a return from an activation hands the returned identity to the caller and allocates nothing; and if a run reaches a call of a function that already has an activation on the continuation, the reader answers `unknown`.
  - `grammar/h7/class-data-lookup-value`, theorem `Assure.H7Lexical.class_data_lookup_value`: An attribute read on a class object either leaves the model or returns a value, and then, when the run has a step labelled as a slot store (`slotStore`: a class-body binding, an attribute store, or a subscript or `setattr` store through a literal key) under that name into that class's namespace, and no computed-key store onto that namespace after the latest such step, the value returned is the one that step stored; and an assignment to a name in a class body that does not declare the name nonlocal is labelled as a slot store into the namespace of that class body.

What the statements leave to other statements:

- The root claim stops at a ruleless state because P-H7-REF-SEMANTICS does (section 7). resolve_sound rules out the control `outside` for a credited program. A ruleless state is ruled out by two lemmas of the same file that are not claims of this node: `Assure.H7Lexical.credit_never_ruleless` and `Assure.H7Lexical.no_credit_never_ruleless` state that when the reader answers `credit` or `noCredit`, every state a run reaches is a use, a raise, or has a step.
- fresh_identity_distinct and class_data_lookup_value are facts about the reference semantics alone, and so are the second clause of rebind_removes_credit and the callee and return clauses of compare_never_credits. They give no evidence about the reader; what they say of the model's reading comes only through resolve_sound.
- The two guard plants, length_guard and identity_guard, fall under resolve_sound read backwards: a run that uses an identity no verifier call of that run allocated rules out `credit`. That the tool prints no_credit for them is what the plant run shows; no theorem says which word the model reads for them. In `use(token if len(token) == 3 else None)` the identity used is `token`'s or the constant's, never the comparison's result, so compare_never_credits does not speak of them.
- A call that returns an existing identity allocates nothing: a module-defined function, a bound method, `vars(i)`. The allocation clauses of compare_never_credits do not speak of such a call; resolve_sound covers what it returns. That every instance namespace was allocated as an instance namespace is not proved.
- rebind_removes_credit states `noCredit` or `unknown`. It does not state `noCredit`.
- namespace_store_unknown states the answer for the program. The reader gives up at the store itself, so the answer does not depend on which read follows; the clause on the read stays in the statement so that a finer model can prove the same statement.
- class_data_lookup_value has no clause about the module's names. No hypothesis of it reads them, which is how it says that a module binding does not reach the read. That the tool prints no_credit for class_shadow is what the plant run shows; no theorem says which word the model reads for it.

## 5. What the theorems do and do not show

The theorems relate two things written in one file over one state datatype. This section states what that relation establishes and what it leaves to the premises and the runs.

The classifier and scope-table copies bridged by `rfl` are one specification written twice and add no evidence.

A copy bridged by a staged case proof is the same specification in another layout, and adds none either. Section 10 lists which bridges are which.

Every mirror row of the reader is the reference rule written a second time from the same table; the reader's abstract state is the concrete state, so the reader is an exhaustive explorer of the model.

The theorems give no evidence that any of the 126 rules matches CPython.

What vouches for the rules and the classifiers is the premise P-H7-REF-SEMANTICS (section 7), together with two kinds of run. The native run of the plants: CPython 3.14.8 executes each in-subset plant source after a fixed prelude that keeps every verifier result alive and compares by identity, and prints credit or no_credit. The differential runs: sources of the subset beyond the plants, each read by the tool and executed by CPython 3.14.8, where a reading of credit against a native no_credit, or of no_credit against a native credit, is a failure. Section 10 names each run and gives its counts. Both kinds of run are explored, partial: with the hand probes of section 10 added to them, 16 classifier branches and one raised line are still exercised by no source that has a native word. They are evidence on a premised node and move no debt. A run is evidence for the rules it exercises and for no others; section 10 lists every classifier branch and every `raised` rule that no native row or probe exercises. 15 of the 126 rules end in the control `raised`, and the reader treats a raising path as saying nothing about the use, so a `raised` rule that CPython does not always obey could let a wrong credit through.

What the theorems test is the reader's own work: its successor enumeration, its give-up points, its join and its credit reading.

The theorems are about the model's reading. No theorem and no premise of this node speaks of the word the tool prints for an admitted module: the tool tools/h7_lexical.py reads with a function-for-function transcription of the reader that is not formally proved and on which no claim rests. That the printed word is the model's reading needs a third premise, which this node does not state; it belongs to the first unit that serves the tool's word. The plant run shows the words the tool prints on the planted shapes. Section 10 holds the correspondence table.

A reader state with no row gives up; only a use and a raise are final.

The lemma `Assure.H7Lexical.Reader.asuccR_nil` pins it: if the reader's successor list at a state is empty, the state's control is `used` or `raised`. The exploration reads an empty successor list as the unit of its join, so an empty list at any other state would drop that path and let the other paths decide; the lemma rules that out.

The lemma `Assure.H7Lexical.reader_move_is_rule` states the other direction of the lock lemmas: every move the reader proposes at a state is the move of a rule that holds of that state. With the lock lemmas, the reader's proposals at a state are exactly the moves of the rules that hold there, or the reader gives up. It is a lemma of the file, not a claim of this node, and it adds no evidence that a rule matches CPython.

The two sides are kept apart by namespace. The reference semantics is `Assure.H7Lexical.Ref` and the reader is `Assure.H7Lexical.Reader`. Neither block mentions a definition of the other, and neither opens a namespace. Each is written over the neutral layer only, and the neutral layer holds no function that returns a classifier's result. The separation is measured by a read of each block for every name the other declares, for the other namespace's name and for `open`. Section 10 holds the read and its counts.

The separation is of the source text. Lean reuses a match eliminator it has already generated when a later `match` has the same shape, and the `Ref` block comes first, so some reader definitions compile onto eliminators that carry `Ref` names. No declaration written in the `Ref` block is reached from a compiled reader definition, and with the `Ref` block removed the reader compiles onto eliminators of its own. Section 10 gives the counts.

Two neutral definitions carry a fact about Python that both sides inherit and the theorems do not test: `keyLitOf` (the key of `setattr` is the call's second argument, and a key is literal when that expression is a str constant) and `Arguments.names` (positional-only parameters come before the others). The neutral layer also holds four definitions that nothing uses: `State.withCtl`, `State.push`, `verifierId` and `Builtin.ambientId`.

The theorems say nothing of a module the tool does not admit, and nothing of bytes, parsing or the predicates of section 2. The step from a module to its term is in the two premises (section 7) and in no theorem. The theorems do not show that any execution reaches the use.

## 6. The readings

The reader answers `credit`, `noCredit` or `unknown`; these are the model's readings, and the three paragraphs below are about them. The model's reading of an admitted module is the reader's answer on the module's term (section 7), under the verifier's name of which predicate 8 holds, at a given fuel; the claims hold at every fuel. The tool, run with no mode flag, prints `credit`, `no_credit`, `unknown`, and `refused` for a source that predicate 1 or 2 turns away; that word is what this node calls the tool's reading of a source. No claim of this node covers it; of a source that is not admitted, the last clause of P-H7-SUBSET says which words it can be (section 7). The tool's `--native` mode is for the pinned plants only. Its `--baseline` mode is the refuted per-shape rules, kept to show the plants red, and is for the pinned plants only as well; the word either mode prints is no reading.

**credit.** What the model's `credit` claims is resolve_sound: no run reaches the control `outside`, and every run that reaches the use uses an identity that a verifier call of that run allocated. Under P-H7-REF-SEMANTICS, within the limits section 7 states, the same holds of every CPython 3.14.8 execution of the module that reaches the use. It projects to `holds` with no gap.

**no_credit.** The model's `noCredit`, written here in the tool's spelling; this paragraph is about the model's reading and says nothing of the word the tool prints. It means: no execution that reaches the use carries a verifier allocation at it. It projects to `notEstablished` with the gap `missingPremise` (`Reader.toReading`, `Reader.toVerdict`). The premise it lacks is: an execution reaches the use. `fails` is a decided reading and needs that premise, and the model shows no execution that reaches the use. no_credit is never served as `fails`. Whether the meaning above is proved in the file, as the lemma `no_credit_sound`, is recorded in section 10; it is a lemma, not a claim of this node, and where it is absent the meaning is stated and not proved. The lemma speaks of runs of `Steps`; of CPython executions the meaning is claimed only under P-H7-REF-SEMANTICS and within the limits section 7 states, as for credit.

**unknown.** The model's `unknown`: the reader gave up, or the fuel ran out, or the explored paths disagree, or no explored path reaches the use. It projects to `notEstablished` with the gap `representation`, never to `holds` (`Reader.unknown_is_not_established`). The tool's `unknown` is its own word, and no claim says it is the model's (section 5). The tool prints it in these cases besides, none of them a reading of the model: for a source it does not admit where section 2 says `unknown`, for an admitted module whose exploration runs past the tool's exploration budget (section 2), and when its term builder or its transcription stops on Python's recursion limit.

Every projected verdict is well formed: a decided reading carries no gap and an undecided one carries exactly one (`Reader.toVerdict_wellFormed`).

A module whose every CPython execution raises before the use can still have the model's reading `credit` or `noCredit`. The model does not compute payloads, so it keeps a path on which the raising operation returns. The claims are over executions that reach the use; for such a module there is none, and the claims hold with nothing to hold of.

## 7. The two premises

The root claim rests on two premises. Both are entries of premises/PREMISES.json with status premised and no proof.

**P-H7-REF-SEMANTICS** (artefact grammar/H7Lexical.lean). Its statement:

> an admitted module is a source of which predicates 1 to 9 of grammar/h7/requirements.md section 2 hold; its term is the `Program` whose `body` is the module's statements before the final `use(...)` statement and whose `useExpr` is that statement's one argument, each node written as the constructor the file gives its tag, a Store-position expression as a `Target`; every CPython 3.14.8 execution of an admitted module, with the verifier's name of which predicate 8 holds bound to a strict verifier whose results define no `__get__`, `__set__` or `__delete__` and whose identity is its allocation, and with CPython's own `len`, `id`, `setattr` and `vars` in the builtins namespace, is a run of `Steps` under that name from `Program.initial` of the module's term, with the same verifier calls in the same order on the same argument objects and the same object at the use, up to the first `outside` or ruleless state

**P-H7-SUBSET** (artefact tools/h7_lexical.py). Its statement:

> the tool admits a source only when predicates 1 to 9 of grammar/h7/requirements.md section 2 hold of it; for an admitted source its `to_program` builds the module's term as P-H7-REF-SEMANTICS defines it; no other source reads `credit` or `no_credit`: it reads `unknown`, is refused, or is a setup error

No Lean statement speaks of the predicates of section 2. The step that turns a parsed module into a term of the model is carried by the two premises: P-H7-REF-SEMANTICS says which sources are admitted modules and what the term of one is, and P-H7-SUBSET says that the tool admits no other source and that its `to_program` builds that term.

The term. "The file" in the statement is the pinned artefact, grammar/H7Lexical.lean; its section "Terms" holds the constructors. A statement, an expression and an operator are each written as the constructor named after the tag in lower camel case, with the tag's field names for the fields it keeps. Four constructor names differ from that rule: `ret` for Return, `ifStmt` for If, `isIn` for In and `usub` for USub. A parameter list and a parameter are the structures `Arguments` and `Arg`, with the tags' field names, and Module is the structure `Program`. Load and Store are written as no constructor: an expression in Load position is an `Expr`, and one in Store position (an assignment target, the only Store position in the subset) is a `Target`, so Name, Attribute and Subscript have a constructor in each type. The value of a Constant is the `Const` of the value's own type, `bool` before `int`; a float is the unsigned integer of its binary64 pattern. The fields a constructor does not keep are those predicates 4 and 5 force to one value, and `ctx`, the `kind` of a Constant and the positions. The final `use(...)` statement is written as no statement: its one argument is `useExpr`.

What P-H7-SUBSET does not say. It carries the tool's frontend and its term builder. What a source reads, in its last clause, is the word of the run with no mode flag (section 6). It does not say that the word the tool prints for an admitted source is the model's reading of the module's term; no premise of this node says that. `to_program` builds the term in the encoding section 10 gives: nested tuples headed by the constructor names, an operator the bare name, the three structures headed by `program`, `arguments` and `arg`; that is the sense of "builds" in the statement.

The re-key rule. Both statements lean on text their own pins do not cover: each cites predicates 1 to 9 of section 2, and P-H7-SUBSET cites the term as P-H7-REF-SEMANTICS defines it. The cited text is the statement of P-H7-REF-SEMANTICS and predicates 1 to 9 in the first three columns of the table (the number, what a predicate requires and what happens when it fails). Predicates 1 and 2 have no row; for them it is the two sentences on predicates 1 and 2 in the paragraph that begins "The tool applies ten predicates". With those columns goes the text they are read by: the paragraph on the parse, and the text rows 4 and 5 cite, the 41 tags and the thirteen predicates of the whitelist subsection. The reason column is no part of the cited text. A change to the cited text (predicates 1 to 9 in those columns, or the statement of P-H7-REF-SEMANTICS) is made in one round with either a restatement of each premise that leans on it, or both reviewers' record that its words still say what is meant. A premise id is the key of a pin and a statement; it moves only when one of them does.

The last clause of P-H7-REF-SEMANTICS is containment. It does not say that every run of `Steps` is a CPython execution.

- May-branches. The model does not compute payloads: an object of kind `prim` has no value. Where CPython's outcome depends on a payload, the relation has one rule per outcome: the two branches of a truth test, a comparison that returns or raises, an operation on primitives that returns or raises, a verifier call that returns or raises. CPython's one execution is one of the runs, and the relation has runs that CPython does not have.
- What containment preserves. "The same verifier calls" in the statement are the calls that return a result; containment preserves them, in the same order, on the same argument objects, and the object at the use. These are what the labels `verifierAlloc` and `use` record and what the six theorems speak of; a verifier call that raises is labelled `tau`, not `verifierAlloc`.
- The `outside` state. 21 rules lead to the control `outside` and no rule leaves it. The premise says nothing of what CPython does after that point. For a program that reads credit, resolve_sound shows that no run reaches it.
- Ruleless states. A state is ruleless when it is no use, no raise and not `outside`, and no rule holds of it; an ill-shaped term and a return with no activation frame on top are two such states. The premise says nothing past such a state either. The reader gives up at every state its own table has no row for (`Reader.asuccR_nil`), and its table is the rule table written a second time. The lemma `reader_move_is_rule` states that the reader proposes a move only where a rule holds, and `credit_never_ruleless` and `no_credit_never_ruleless` that a program read credit or no_credit reaches no ruleless state; they are lemmas of the file, not claims of this node.
- The verifier. It is strict: a call returns a new result or raises, and returns nothing else. Its results define no `__get__`, `__set__` or `__delete__`, so a result stored on a class comes back as it is when read through an instance. Its identity is its allocation: two results are two objects for as long as the run holds them. In the model the verifier takes primitives only, and a truth test, a length, a call or any other dispatch on a verifier result leaves the model.
- The verifier's name. `Steps` takes the verifier's name `V`. The statement carries the two conditions on the execution: the name of which predicate 8 holds is bound to the strict verifier, and the builtins namespace holds CPython's own `len`, `id`, `setattr` and `vars`. The run it speaks of is the run under that name. `V` is a name with an ambient meaning. The tool requires that the module bind it nowhere (predicate 8).

## 8. The residue table

One line per binding form. The reading column holds three kinds of entry. For a form outside the subset, or one a predicate of section 2 turns away, `unknown` is the word the tool prints for a source it turns away at that tag or predicate (section 2); such a source has no term, and the model has no reading of it. For a form inside the syntax the entry is the model's reading. Where a row names plants, the word beside each name is the word the tool prints for that plant (section 10, per-plant table); no claim of this node covers that word, and the theorem named says what the model's reading of the form means, not which word a plant gets. "Decided" means the form is inside the model and the model's reading of it falls under the theorem named. "Unknown" names the tag, the predicate or the rule that refuses it.

| binding form | where it falls | reading | carried by |
|---|---|---|---|
| walrus | outside the subset | unknown | the tag NamedExpr |
| match capture | outside the subset | unknown | the tag Match |
| star import | outside the subset | unknown | the tag ImportFrom |
| `getattr` | inside the syntax, a call on a name the module does not bind | unknown | rule E-NAME-OUT (`eNameOut`): the name has no ambient meaning in the model |
| `attrgetter`, `partial` | outside the subset when imported; a bare unbound name otherwise | unknown | the tags Import and ImportFrom; rule E-NAME-OUT |
| getter alias: a module-defined function, a class, a bound method or the verifier under another name | inside, decided | the reading of the value the call returns | resolve_sound, and the callee and return clauses of compare_never_credits; a call dispatches on the callee object. No plant row calls through a second name; closure_control and closure_rebind call a getter by its own name |
| getter alias: a method of a builtin value (`d.get`) | inside the syntax | unknown | rule R-ATTR-OUT (`rAttrOut`) |
| getter alias: the verifier stored on a class and read through an instance | inside the syntax | unknown | rule R-ATTR-OUT (`rAttrOut`) |
| class-body scope | inside, decided | class_data credit, class_shadow no_credit | class_data_lookup_value; resolve_sound for a `credit` of the model |
| class attribute miss (the metaclass level, `C.mro`) | inside the syntax | unknown | rule R-ATTR-OUT (`rAttrOut`) |
| closure scope and Nonlocal | inside, decided | closure_control credit, closure_rebind no_credit | rebind_removes_credit; resolve_sound for a `credit` of the model |
| reflection: `setattr` with a computed key, a `vars(i)` subscript store with a computed key, a dict subscript store with a computed key | inside, read unknown by rule | computed_setattr, vars_store, dict_store: unknown | namespace_store_unknown; rules R-STORESUB-COMPUTED (`rStoresubComputed`) and C-SETATTR-COMPUTED (`cSetattrComputed`) execute the store, and the reader gives up at it |
| reflection: `setattr` with a literal key, a `vars(i)` subscript store with a literal key | inside, decided | the reading of the slot's latest store | resolve_sound; rules C-SETATTR-LIT (`cSetattrLit`), C-VARS (`cVars`), R-STORESUB-LIT (`rStoresubLit`). No plant row |
| reflection: `vars` with no argument, `vars` of a class | inside the syntax | unknown | rule C-VARS-OUT (`cVarsOut`) |
| reflection: `globals`, `locals`, `exec`, `type`, `delattr`, `property`, `object` | inside the syntax, names the module does not bind | unknown | rule E-NAME-OUT (`eNameOut`) |
| reflection: a name, an attribute or a str constant that begins with two underscores | admitted by the predecessor frontend, except a def or a Name target directly in a class body whose name also ends with two underscores | unknown | the tool's predicate 6 |
| Global | outside the subset | unknown | the tag Global |

`is` / `is not` (Is, IsNot): outside the subset, read unknown (the refusing tag)

Depth caps (kernel/vocab/CAPS.json: fastapi.walk_depth 4, django.walk_depth 4, django.symbol_resolve_depth 8, django.class_base_depth 6): none of the four binds the model, and the model has no depth cap of its own. It reads a call through the function's body and a name through its bindings at any depth, under the same theorems at every depth, so a chain longer than any of the four values reads as a shorter one does, `credit` included. The model's own bounds are the reader's fuel and its give-up at a recursive call; past either the model's reading is unknown, never credit. The tool adds its node and nesting budget (row 9 of section 2: a module past it is not admitted, and its outcome is that of the first predicate that fails, `unknown` when predicates 1 to 8 hold) and its exploration budget (section 2: for an admitted module past it the tool prints `unknown`); run with no mode flag, the tool prints `credit` past neither. A class with a base is outside the subset, so the reading is unknown at every class-base depth.

## 9. Where the rules come from

The model cites its sources by id. `S-Rn` is a rule about names, scopes, calls or evaluation order. `N-Rn` is a rule about attribute namespaces, identity or the reflective builtins. Each row gives the id, the section of the CPython Language Reference (LR) or Library Reference it rests on, how that text was obtained, and the rule in one line. Every rule was also measured on CPython 3.14.8 with small sources. Those measurements are observations on small sources: explored, partial, like the runs of section 10. They are evidence on a premised node and move no debt.

How the text was obtained:

- fetched: the governing sentence was found verbatim in the page as published for the 3.14 series. The pages were titled 3.14.10 on that day; section numbers are that page's.
- shipped: the sentence was found in the documentation text shipped inside the 3.14.8 interpreter.
- measured: the cited text does not state the rule, or that part of it; it rests on the measurement.
- recalled: cited from memory and not fetched. No id the model cites rests on a recalled citation.

### S ids

| id | rests on | text | rule |
|---|---|---|---|
| S-R1 | LR 4.2.1 Binding of names; LR 7.2 Assignment statements | fetched | A name bound at module level is a global held in the module namespace; a later binding replaces it, and a read yields the object bound at that moment. |
| S-R2 | LR 6.2.2 Identifiers (Names); LR 4.2.2 Resolution of names | fetched | Evaluating a name that no scope binds raises NameError, a module-level read before the binding included. |
| S-R3 | LR 8.7 Function definitions | fetched | Executing `def` binds the name to a function object and runs nothing of the body. |
| S-R4 | LR 4.2.2 Resolution of names; LR 4.2.1 Binding of names | fetched | A name that a function block binds anywhere is that function's local in the whole block; a read before the binding raises UnboundLocalError. |
| S-R5 | LR 7.2 Assignment statements | fetched | An assignment to a name in a function binds that function's local unless the name is declared nonlocal there. |
| S-R6 | LR 4.2.2 Resolution of names; LR 4.2.6 Interaction with dynamic features | fetched | A name that no enclosing function binds is read in the module namespace as it is at each read, then in builtins. |
| S-R7 | LR 4.2.2 Resolution of names; LR 8.7 Function definitions; LR 4.2.6 | fetched; the shared cell is measured | A free name refers to the nearest enclosing function that binds it; that variable is one cell shared by the defining activation and its closures, read at each read. |
| S-R8 | LR 8.7 Function definitions; LR 6.3.3 Calls | fetched; freshness per call is measured | Each call of a function allocates fresh cells, and a closure keeps its cells after the definer returns. |
| S-R9 | LR 4.2.2 Resolution of names | fetched; the exception type is measured | Reading a free variable whose cell holds no value raises NameError. |
| S-R10 | LR 7.13 The nonlocal statement; LR 4.2.2 Resolution of names | fetched | `nonlocal x` in a function or class body makes `x` the variable of the nearest enclosing function, and an assignment there rebinds that cell. |
| S-R11 | LR 7.13 The nonlocal statement; LR 4.2.2; LR 7.6 The return statement | fetched | CPython refuses at compile time a nonlocal at module level or with no binding in an enclosing function, a name that is both parameter and nonlocal, a name used before its nonlocal declaration, and a return outside a function. |
| S-R12 | LR 4.2.2 Resolution of names; LR 4.2.5 Builtins and restricted execution | fetched | A name found in neither the function chain nor the module is looked up in builtins at each read; a binding of the same spelling shadows the builtin. |
| S-R14 | LR 8.8 Class definitions | fetched | A class statement runs its body once, at that point, in a new namespace. |
| S-R15 | LR 8.8 Class definitions; LR 4.2.2 Resolution of names | fetched | A binding in a class body goes to the class namespace only; the class name is bound in the enclosing scope after the body ends. |
| S-R16 | LR 4.2.2 Resolution of names | fetched | A class-body read of a name the body binds looks in the class namespace, then the module, then builtins, and never in an enclosing function. |
| S-R17 | LR Data model, Executing the class body | fetched; the class-namespace-first step is measured | A class-body read of a name the body does not bind takes the class namespace, then the cell of an enclosing function that binds it, else the module and builtins. |
| S-R18 | LR 4.2.2 Resolution of names; LR Data model, Executing the class body | fetched | Functions, lambdas and classes nested in a class body do not see its names. |
| S-R19 | LR 8.8 Class definitions; LR 3.2.10 Custom classes; LR Data model, Creating the class object | fetched | The body's namespace becomes the class's attribute dictionary: `C.name` yields the last object the body bound to `name`. |
| S-R24 | LR 8.7 Function definitions | fetched | `def` binds a new function object each time it runs, and a call uses whatever object the callee expression evaluates to at that moment. |
| S-R25 | LR 6.3.3 Calls; LR 8.7 Function definitions | fetched | A call binds the parameters to the argument objects by position in a new frame with fresh locals. |
| S-R26 | LR 6.3.3 Calls; LR Data model, User-defined functions | fetched; the too-few case is measured | A call with the wrong number of positional arguments raises TypeError, and so does a call of an object that is not callable. |
| S-R27 | LR 7.6 The return statement; LR 6.3.3 Calls | fetched | `return e` ends the activation and yields the object `e` evaluated to; a bare return and the end of the body yield None. |
| S-R29 | LR 8.7 Function definitions | fetched | A function is a value: it can be passed, stored and called through any expression that holds it. |
| S-R30 | LR 6.14 Lambdas | fetched | A lambda is a function whose body is one returned expression. |
| S-R32 | LR 7.2 Assignment statements; LR 6.16 Evaluation order | fetched | The value is evaluated once, then assigned to each target from left to right, each target completing before the next. |
| S-R33 | LR 7.2 Assignment statements | fetched | An attribute store evaluates the value, then the primary, then stores; a subscript store evaluates the value, the primary, the subscript, then stores. |
| S-R34 | LR 6.16 Evaluation order; LR 6.3.3 Calls | fetched | The callee expression is evaluated first, then the arguments from left to right, then the call happens. |
| S-R35 | LR 6.16 Evaluation order; LR 6.7 Binary arithmetic operations | fetched | The left operand is evaluated before the right; `+` on two lists builds a new list that holds the same elements. |
| S-R36 | LR 6.10 Comparisons; LR 6.10.2 Membership test operations | fetched | Operands are evaluated from left to right, each at most once, and a chain stops at the first false link; on builtin operands the result is a bool and never an operand. |
| S-R37 | LR 6.11 Boolean operations | fetched | `and` and `or` return one of their operand objects and leave the unselected operand unevaluated. |
| S-R38 | LR 6.11 Boolean operations | fetched | False, None, zero and empty strings and containers are false; every other object is true. |
| S-R39 | LR 6.11 Boolean operations | fetched | `not x` returns a bool whatever `x` is. |
| S-R40 | LR 6.13 Conditional expressions | fetched | `x if c else y` evaluates `c`, then exactly one of `x` and `y`, and returns that object. |
| S-R41 | LR 8.1 The if statement | fetched | Exactly one suite runs; a suite is not a scope, and its bindings belong to the enclosing block. |
| S-R42 | LR 6.2.6 List displays; LR 6.2.7 Set displays; LR 6.2.8 Dictionary displays; LR 6.15 Expression lists; LR 6.16 Evaluation order | fetched | Display elements are evaluated from left to right, a dict key before its value; under equal keys the last value wins. |
| S-R43 | LR 6.3.2 Subscriptions and slicings; LR 7.2 Assignment statements | fetched; the exception types are measured | The primary is evaluated before the subscript; a dict lookup is by key equality and raises KeyError when the key is absent. |
| S-R44 | LR 7.1 Expression statements | fetched | An expression statement evaluates its expression and discards the result. |
| S-R45 | LR 4.2.2 Resolution of names; LR 8.7 Function definitions | fetched | The verifier, `use`, `len`, `id`, `setattr` and `vars` are ordinary names looked up at every read: a binding of the same spelling replaces the meaning, and another spelling bound to the same object has the same effect. |

### N ids

| id | rests on | text | rule |
|---|---|---|---|
| N-R1 | LR 3.2.11 Class instances | shipped; the TypeError is measured | Calling a class allocates a new instance on every call; with an argument it raises TypeError. |
| N-R2 | LR 3.2.11 Class instances | shipped | An attribute read on an instance looks in the instance namespace first, then the class namespace, else raises AttributeError. |
| N-R3 | LR 3.2.11 Class instances | shipped | An attribute store on an instance writes the instance namespace only. |
| N-R4 | LR 3.2.11 Class instances; LR 6.3.1 Attribute references; LR Data model, Instance methods | fetched; shipped; shipped; that two live reads are two objects is measured | A function found on the class through an instance comes back as a new bound method on every read, and calling it passes the instance first. |
| N-R5 | LR 3.2.10 Custom classes | shipped | The same attribute read through the class is the function object itself, the namespace entry. |
| N-R6 | LR Data model, Instance methods | shipped | Only a function found on the class is bound; a function in the instance namespace, and a class, a builtin or a bound method stored on the class, come back as they are. |
| N-R7 | LR 3.2.10 Custom classes | shipped | An attribute store on a class after the class statement updates the class namespace, and every instance with no attribute of that name sees it. |
| N-R8 | LR 8.8 Class definitions | shipped | The class body runs once in its own namespace, and a copy of that namespace becomes the class namespace. |
| N-R9 | LR Data model, User-defined functions; LR 3.2.9 Modules | shipped for functions and the module object; the other kinds are measured | Instances of module-defined classes, the classes, functions and the module object have writable attribute namespaces. |
| N-R10 | Library, built-in `object`; LR Data model, Instance methods; LR Data model, User-defined functions | fetched for `object` results; shipped for bound methods and builtin functions; measured for constants and containers | Constants, containers, verifier results, bound methods and builtin functions have no attribute namespace, and a store on one raises. |
| N-R11 | Library, built-in `vars` | fetched | `vars(i)` is the live instance namespace, the same dict on every call; a store through it is an attribute store. |
| N-R12 | Library, built-in `vars`; LR Data model, Custom classes, special attributes | fetched | `vars(C)` is a read-only live view of the class namespace, and a subscript store through it raises TypeError. |
| N-R14 | Library, built-in `vars` | fetched | `vars()` with no argument is `locals()`. |
| N-R16 | Library, built-in `setattr` | fetched; the raises are measured | `setattr(o, "a", v)` is `o.a = v` for every kind of object; an object with no namespace raises AttributeError and a name that is not a str raises TypeError. |
| N-R19 | LR 7.2 Assignment statements; LR 6.2.8 Dictionary displays | shipped; the KeyError is measured | A literal-key store followed by a read of that key returns the stored object; a key repeated in a display keeps the last value; a missing key raises KeyError. |
| N-R21 | N-R19 and key equality: LR Data model, Dictionaries | shipped | A computed key equal to a literal key names the same entry. |
| N-R33 | none found | measured | `setattr` with a computed key that begins with two underscores does what the literal store of that attribute does. |
| N-R36 | Library, built-in `id`; LR 3.1 Objects, values and types | fetched; shipped | Two live objects have different identities; each verifier call, each instance creation, each list or dict display and each function definition yields a new object. |
| N-R37 | LR 3.1 Objects, values and types | shipped; the cases are measured | Immutable values may be shared: equal constants of one module can be one object. |
| N-R39 | LR 3.1 Objects, values and types; LR 6.11 Boolean operations; LR 7.2 Assignment statements | shipped | Assignment, argument passing, return, container storage, `and` and `or`, conditional expressions and list concatenation move references and never copy. |
| N-R40 | Library, built-in `object` | fetched; the raises are measured | On a verifier result these raise: a read of an attribute it does not have, an attribute store, a call, a subscript, `len`, an ordering, `+`, unary minus, a membership test in it, `vars`, `setattr`. |

## 10. Measured tables and reads

Each table below is from runs on tools/h7_lexical.py and grammar/H7Lexical.lean at the bytes the two premises pin (premises/PREMISES.json), with grammar/h7/PLANTS.json and grammar/h7/EXPECTED.json as committed.

The native run, the differential runs and the probes quoted in this section are explored, partial: 16 classifier branches and one raised line are exercised by no source that has a native word. They are evidence on a premised node and move no debt.

### Correspondence table

The tool's resolver is the reader written a second time in Python: one function per Lean definition, the same name in snake case, the same case order. It is not formally proved and no claim rests on it. A structure of the machine state is a named tuple with the Lean field names; an inductive value is a tuple headed by its constructor name, or the bare name when no constructor of its type takes an argument; a `List` is a tuple, the continuation alone a chain of pairs ending in `()`; `Option` is `None` or the value, the result of `cell_q` alone `None` or `(content,)`. The terms are what `to_program` builds: plain tuples headed by the constructor name, an operator the bare name; the structures `Program`, `Arguments` and `Arg` are plain tuples as well, headed by `program`, `arguments` and `arg`. A name ending in `?` ends in `_q`, and `State.next` is `state_next`.

Neutral accessors the reader uses:

| Lean definition | Python function |
|---|---|
| `Entry` | `Entry` |
| `Ctx` | `Ctx` |
| `State` | `State` |
| `Arguments.names` | `arguments_names` |
| `Expr.isStrConst` | `is_str_const` |
| `keyLitOf` | `key_lit_of` |
| `State.nextId` | `next_id` |
| `State.obj?` | `obj_q` |
| `State.origin?` | `origin_q` |
| `dictOf` | `dict_of` |
| `strKey` | `str_key` |
| `State.cell?` | `cell_q` |
| `State.alloc` | `alloc` |
| `setObjAt` | `set_obj_at` |
| `State.setObj` | `set_obj` |
| `State.setCell` | `set_cell` |
| `assocPut` | `assoc_put` |
| `State.putGlobal` | `put_global` |
| `mkScope` | `mk_scope` |
| `State.applyEffect` | `apply_effect` |
| `State.next` | `state_next` |
| `single?` | `single_q` |
| `triple?` | `triple_q` |
| `ambientHeap` | `AMBIENT_HEAP` |
| `Program.initial` | `program_initial` |

The reader:

| Lean definition (namespace `Reader`) | Python function | form |
|---|---|---|
| `aTargetNames` | `a_target_names` | loop over the list |
| `aBinds` | `a_binds` |  |
| `aBindsList` | `a_binds_list` | loop over the list |
| `aNonlocals` | `a_nonlocals` |  |
| `aNonlocalsList` | `a_nonlocals_list` | loop over the list |
| `aFnLocals` | `a_fn_locals` |  |
| `aClassBinds` | `a_class_binds` |  |
| `aClassNonlocals` | `a_class_nonlocals` |  |
| `aAmbientOf` | `a_ambient_of` | K1 |
| `aReadGlobal` | `a_read_global` | K2 |
| `aChainCell` | `a_chain_cell` | K3; loop over the scope chain |
| `aReadChain` | `a_read_chain` | K4 |
| `aReadName` | `a_read_name` | K5 |
| `aCellTarget` | `a_cell_target` | K6 |
| `aIsPrimObj` | `a_is_prim_obj` | K7 |
| `aPlainObj` | `a_plain_obj` | K8 |
| `aAttrCase` | `a_attr_case` | K9 |
| `aNsTarget` | `a_ns_target` | K10 |
| `aSubCase` | `a_sub_case` | K11 |
| `aSubTarget` | `a_sub_target` | K12 |
| `aAddCase` | `a_add_case` | K13 |
| `aComparable` | `a_comparable` | K14 |
| `aElemOk` | `a_elem_ok` | K15 |
| `aAllPrims` | `a_all_prims` | K16 |
| `aSetattrTarget` | `a_setattr_target` | K17 |
| `aVarsTarget` | `a_vars_target` | K18 |
| `aNotCallable` | `a_not_callable` | K19 |
| `activeFns` | `active_fns` | loop over the continuation |
| `AState` |  | data: `('gaveUp',)` or `('run', s)` |
| `Move` | `Move` | named tuple, fields `eff ctl ctx kont`; a give-up proposal is `None` |
| `asuccEval` | `asucc_eval` |  |
| `asuccExec` | `asucc_exec` |  |
| `asuccAssign` | `asucc_assign` |  |
| `asuccReturning` | `asucc_returning` |  |
| `asuccRetA` | `asucc_ret_a` |  |
| `asuccRetB` | `asucc_ret_b` |  |
| `asuccRetS` | `asucc_ret_s` |  |
| `asuccRet` | `asucc_ret` |  |
| `asuccCall` | `asucc_call` | `aFnLocals ps body`, written twice in Lean, is computed once |
| `Summary` |  | data: `'noUse'`, `'credit'`, `'noCredit'`, `'unknown'` |
| `Summary.join` | `join` |  |
| `joinAll` | `join_all` | `foldr` as a loop from the last element |
| `leaf` | `leaf` |  |
| `Reading3` |  | data: `'credit'`, `'noCredit'`, `'unknown'` |
| `toReading` | `to_reading` | returns `'holds'` or `'notEstablished'`; resolve_program does not call it |
| `toVerdict` |  | not transcribed: the tool prints a word, not a verdict record |
| `orGiveUp` | `or_give_up` |  |
| `asuccR` | `asucc_r` |  |
| `asucc` | `asucc` |  |
| `explore` | `explore` | takes the exploration budget beside the fuel; the calls in progress are kept on a list (see below) |
| `resolve` | `resolve` | takes the exploration budget beside the fuel and hands it to explore |

`explore` keeps the calls in progress on a list where the Lean function recurses, and computes the same join in the same order; beside the fuel it counts its calls against a budget, and past either bound the answer is unknown. `toVerdict` is not transcribed: the tool prints one of its transcription's three words (`credit`, `no_credit`, `unknown`), not a verdict record. The transcription was compared with the Lean reader by evaluating both on the same programs; section 'Native and differential counts' gives the numbers.

### Branches and raised rules no run exercises

Measured on the tool's transcription of the reader at the pinned bytes. Every classifier branch and every successor row that proposes the raised state is one marked line of the transcription; the tool read each source under line tracing, and a line counts as reached when at least one source with a native word ran it. The sources: 40,812 with a native word (the 17 pinned rows inside a corpus of 724 hand-written sources, 100 adversarial sources, and 40,000 generated sources from two seeds). 109 branch lines: 86 reached, 23 not. 17 raised lines naming the 15 `raised` rules: 12 reached, 5 not. Reached is a statement about the transcription: it took that case at some state while it explored the source.

Classifier branches no source of that set reaches (23). The second column says whether one of 23 hand-written probes reaches it; the third, for a branch no probe reaches, why no admitted source can (read from the reader and the frontend, not measured).

| branch | reached by a hand probe | why no admitted source reaches it |
|---|---|---|
| `aReadChain.noCell` | no | a scope entry whose cell does not exist: the machine never builds one |
| `aReadName.classNoDict` | no | a class body whose namespace object is no dictionary: X-CLASS always allocates one |
| `aCellTarget.noCell` | no | a scope entry whose cell does not exist |
| `aCellTarget.noName` | no | a store in a function to a name its scope chain lacks: predicate 7 (well-scoped) excludes the source |
| `aPlainObj.none` | no | an identity with no object in the heap |
| `aAttrCase.clsNoDict` | no | a class whose namespace is no dictionary |
| `aAttrCase.valueMissing` | no | a class slot holding an identity with no object |
| `aAttrCase.instClassNoDict` | no | an instance whose class has no dictionary |
| `aAttrCase.instNoClass` | no | an instance whose class identity is no class object |
| `aAttrCase.instNoDict` | no | an instance whose namespace is no dictionary |
| `aNsTarget.instNoDict` | no | an instance whose namespace is no dictionary |
| `aNsTarget.clsNoDict` | no | a class whose namespace is no dictionary |
| `aSubTarget.keyNotStr` | no | a literal-key store whose key object is no str constant: the literal flag is set only for a str literal |
| `aAddCase.tuples` | yes |  |
| `aAddCase.sets` | yes |  |
| `aAddCase.mixedSeqs` | yes |  |
| `aSetattrTarget.twoUnderscores` | no | a literal setattr key beginning with two underscores: predicate 6 reads the module unknown first |
| `aSetattrTarget.keyNotStr` | no | a literal setattr key whose object is no str constant |
| `aNotCallable.constant` | yes |  |
| `aNotCallable.prim` | yes |  |
| `aNotCallable.dict` | yes |  |
| `aNotCallable.seq` | yes |  |
| `aNotCallable.other` | no | a callee that is none of the object shapes (asucc_call matches every shape before it) |

Raised rules with a line no source of that set reaches: `R-ADD-SEQ-RAISE` (its one line), `C-LEN-ARITY` (its one line), `C-SETATTR-ARITY` (its one line) and `R-CMP-RAISE` (two of its three lines). A hand probe reaches each of them except one `R-CMP-RAISE` line: a comparison chain with operators left and no comparator left, which no source parses to.

Of the 15 `raised` rules, 14 have a hand probe whose native run raises at that point. `C-VERIFY-RAISE` has none: the verifier of the native prelude never raises. Where a `raised` rule has no sibling rule that continues, the reader drops the raising path and reads the other paths; on the probes that is a credit where the native run raises before the use, never a credit against a native no_credit.

After the probes, 16 branches and 1 raised line are reached by no native source. Each of the 16 branches is a case the machine never builds from an initial state or one a predicate of section 2 excludes; they were compared with the Lean reader on hand-built states only. The traced runs and the probes are explored, partial; they are evidence on a premised node and move no debt.

### Per-plant table

Run with `python3.14 -I -B tools/h7_lexical.py --plants grammar/h7/PLANTS.json --expected grammar/h7/EXPECTED.json`, without a mode flag and with `--native` (CPython 3.14.8). The native word is explored, partial evidence on a premised node and moves no debt; the tool reading is the word the tool prints, which no claim of this node covers.

| id | expected | native word | tool reading |
|---|---|---|---|
| closure_rebind | no_credit | no_credit | no_credit |
| computed_setattr | unknown | no_credit | unknown |
| vars_store | unknown | no_credit | unknown |
| dict_store | unknown | no_credit | unknown |
| length_guard | no_credit | no_credit | no_credit |
| identity_guard | no_credit | no_credit | no_credit |
| class_shadow | no_credit | no_credit | no_credit |
| closure_control | credit | credit | credit |
| literal_store_control | credit | credit | credit |
| module_control | credit | credit | credit |
| dict_literal_control | credit | credit | credit |
| verify_control | credit | credit | credit |
| verify_control_2 | credit | credit | credit |
| class_data | credit | credit | credit |
| await_shape | refused | refused | refused |
| async_def_shape | refused | refused | refused |
| wrong_pin | refused | refused | refused |

Without a mode flag the tool prints `bad shapes credited 0/7, controls credited 7/7, refused 3/3` and exits 0. The wrong_pin row is refused before any parse.

### Native and differential counts

Explored, partial: the native and differential runs below, with the adversarial sources, reach 86 of 109 classifier branch lines and 12 of 17 raised lines, and the hand probes leave 16 branches and one raised line unexercised (subsection "Branches and raised rules no run exercises"). They are evidence on a premised node and move no debt.

- The native run of the plants (`--native`, CPython 3.14.8, the prelude that keeps every verifier result alive and compares by identity): `native agrees 14/14 in-subset rows`; credit where EXPECTED.json says credit, no_credit where it says no_credit or unknown. No row's word differs from the run under the earlier prelude, which recorded an address and dropped the object.
- Differential run 1: the corpus of 724 hand-written sources and 20,000 generated sources (seed 1), 20,724 in all. Native: credit 11,081, no_credit 8,068, raised 1,563. Tool: credit 4,060, no_credit 2,498, unknown 14,161, refused 2, setup error 3. Tool credit against native no_credit: 0. Tool no_credit against native credit: 0. Tool credit where the native run raises before the use: 3. Of the 11,081 natively credited sources the tool credits 4,057.
- Differential run 2: 20,000 generated sources (seed 20261110). Native: credit 10,771, no_credit 7,820, raised 1,409. Tool: credit 3,991, no_credit 2,445, unknown 13,564. Tool credit against native no_credit: 0. Tool no_credit against native credit: 0. Tool credit where the native run raises: 0.
- 100 adversarial sources written against the rule tables: tool credit 34, no_credit 31, unknown 35; wrong credit 0, wrong no_credit 0.
- The transcription against the Lean reader: 8,825 programs evaluated by both at four fuels each; 0 readings differ. A measurement on those programs; no claim rests on it (section 5).

In the differential runs the native word comes from a hardened form of the prelude (it keeps its own tables and builtins out of the source's reach), run on the same source text. The corpus, the adversarial sources, the generator and its outputs are kept outside the repository with the unit's hand-off record; the runs are not reproducible from the repository alone. The generator emits none of `globals`, `exec`, attribute names with two underscores, `property`, dict methods or set displays, and no comparison chain of two operators; rules reached only through those are exercised by the hand-written sources or not at all, as the table above records.

### Separation read

A script reads the committed bytes of grammar/H7Lexical.lean: it finds the three blocks, strips comments, collects the names each block declares, and counts mentions. At the pinned bytes:

- The `Reader` block against the 174 names the `Ref` block declares: the qualifier `Ref` 0 times, the word `open` 0 times, `export` 0 times, in code and in comments. 169 of the 174 words occur nowhere in the block. The other 5 (`assign`, `call`, `cons`, `eval`, `exec`) are constructor words that neutral types or Lean's `List` also declare; each occurrence is a neutral constructor.
- The `Ref` block against the 73 names the `Reader` block declares: the qualifier `Reader` 0 times, `open` 0 times, `export` 0 times. The 4 shared words (`ctl`, `ctx`, `eff`, `kont`) are fields of the state or binders.
- The neutral block: 0 mentions of either side in code.
- The file has one `open`, `open Ref Reader`, after `end Reader`, where the agreement lemmas and the theorems begin.
- By compilation: the file cut after `end Ref` compiles, and the file with the `Ref` block removed and cut after `end Reader` compiles.
- `origin?` is read by no rule premise and no classifier of `Ref` (0 occurrences in the block) and once in `Reader`, in `leaf`.
- No neutral definition has a classifier result type (`NameResult`, `AttrCase`, `SubCase`, `AddCase`) as its result.
- Compiled terms: 22 reader definitions compile onto 25 match eliminators that Lean generated for `Ref` definitions and reuses; no declaration written in the `Ref` block is reached from them.

### no_credit_sound

The lemma `Assure.H7Lexical.no_credit_sound` is proved in grammar/H7Lexical.lean: if the reader answers `noCredit`, then no run that reaches the use of an identity contains a verifier allocation of that identity. It is a lemma, not a claim of this node. `Assure.H7Lexical.no_credit_never_ruleless` is proved beside it.

### Bridges

All 27 bridge lemmas are proved. By `rfl` (12): `aIsPrimObj_eq`, `aPlainObj_eq`, `aAttrCase_eq`, `aNsTarget_eq`, `aSubCase_eq`, `aSubTarget_eq`, `aComparable_eq`, `aElemOk_eq`, `aAllPrims_eq`, `aSetattrTarget_eq`, `aVarsTarget_eq`, `aNotCallable_eq`. Staged (15): `aAmbientOf_eq`, `aCellTarget_eq` and `aAddCase_eq` (the two sides wrote a test in two forms); `aReadGlobal_eq`, `aChainCell_eq`, `aReadChain_eq`, `aReadName_eq` (the same text; recursion on a variable, or a call of a staged bridge); and the eight scope-table bridges `aTargetNames_eq`, `aBinds_eq`, `aBindsList_eq`, `aNonlocals_eq`, `aNonlocalsList_eq`, `aFnLocals_eq`, `aClassBinds_eq`, `aClassNonlocals_eq` (structural recursion over the statement text).
